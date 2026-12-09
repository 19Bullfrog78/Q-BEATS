import Foundation
import Combine
import os

/// Layer 3 orchestrator per navigazione multi-section setlist (L1.b).
///
/// Lo SLOT che lo ospita vive in `QLiveSession`, posseduta da `QLiveRootView`
/// come `@StateObject` (⟦S4R⟧): il runner nasce allo Start (⟦S5⟧) con la
/// setlist scelta e vive quanto la stanza Q-Live — vita = durata performance.
/// AudioEngine ignora il setlist: SetlistRunner è il callsite di
/// `loadSection(onEnd:)` e decide tra i 3 rami end-of-section:
///   - `avanza`      — sezione successiva nella stessa canzone
///   - `standby`     — fine canzone, prossima canzone esiste
///   - `fineSetlist` — fine ultima sezione di ultima canzone della setlist
///
/// La closure end-of-section è costruita UNA VOLTA in
/// `prepareAndStartCurrentSection` e riusata identica in ogni `loadSection`
/// successivo (autopropagante). Cattura `[weak self, weak audioEngine,
/// weak session]` e legge `currentSongIdx`/`currentSectionIdx` al momento
/// dell'esecuzione, non della costruzione.
///
/// Specifica vincolante: BOX5 V22 "Fade scatta SOLO a fine vera".
/// Memoria correlata: `project_qbeats_l1b_fade_rule.md`.
@MainActor
final class SetlistRunner: ObservableObject {

    // MARK: - Stato interno

    private let catalog: [Song]
    @Published private(set) var currentSongIdx: Int = 0
    @Published private(set) var currentSectionIdx: Int = 0

    // === A386 · FASE B2A (2D) — LA CANZONE CHIUSA, E QUANTE SONO ===
    /// Vero da quando la canzone corrente è stata chiusa (armata la successiva, o riarmata la
    /// stessa per una falsa partenza) fino al prossimo avvio. È il cartello che rende
    /// `armNextSong` idempotente nella corsa di fine canzone: il drain proprio e lo Stop del
    /// Direttore arrivano in un ordine qualsiasi, e il secondo trova la canzone già chiusa
    /// (Q21: cartello nel runner E `songClosed` nel tipo `FollowerSyncState`). Solo main.
    /// ⚠️ CORRETTO A435 · SEGUITO 3 (16/11/2026; seguito 3 di A435, par. 2). «fino al prossimo avvio» non è più tutto: sul
    /// Follower il cartello si abbassa anche senza avvio, quando la band dà un Play che qui non parte perché il tempo
    /// non combacia (`openArmedSongWithoutStart`, più sotto).
    private(set) var songClosed: Bool = false
    /// Quante canzoni ha la scaletta (`DirectorSongCloseDecision`, `RientraProposal`).
    var songCount: Int { catalog.count }
    /// B2b — i nomi della scaletta intera, nell'ordine della serata, per la lista del Follower
    /// (Join / RIENTRA, D4: anche le canzoni già suonate).
    var songNames: [String] { catalog.map { $0.name } }
    /// B2b — la misura della PRIMA sezione di una canzone della scaletta, per l'armamento del
    /// Follower (il motore la scrive nello stesso passo in cui accetta il tocco). `nil` fuori
    /// catalogo o senza sezioni.
    func firstBeatsPerBar(ofSongAt index: Int) -> UInt32? {
        guard index >= 0, index < catalog.count else { return nil }
        return catalog[index].sections.first?.beatsPerBar
    }

    /// A435 (la (b); seguito 1 di A435, par. 3: P2-1) — il tempo della PRIMA sezione di una canzone della scaletta,
    /// accanto alla misura qui sopra: la stanza lo porta al motore con l'armamento del RIENTRA (`followerArm`), per il
    /// confronto del Play dopo un conto non certo. `nil` fuori catalogo o senza sezioni.
    func firstBpm(ofSongAt index: Int) -> Double? {
        guard index >= 0, index < catalog.count else { return nil }
        return catalog[index].sections.first?.bpm
    }

    // Costruita lazy al primo `prepareAndStartCurrentSection`. Riusata
    // identica per tutta la vita del runner (autopropagante).
    private var sectionEndedClosure: (() -> Void)?

    // MARK: - Display update segnale (TD #41 fix, 17/05/2026)

    /// Subscription al `beatTickSubject` di AudioEngine. Subscribed UNA VOLTA
    /// in `prepareAndStartCurrentSection` (guard `beatTickSubscribed`), vive
    /// per la durata del runner. Sink: se `pendingDisplayUpdate == true`,
    /// chiama `updateSessionDisplay` e azzera il flag.
    private var cancellables = Set<AnyCancellable>()

    /// Guard esplicito per la sottoscrizione lazy. NON usare
    /// `cancellables.isEmpty` come guard: è fragile se altre subscription
    /// venissero aggiunte/rimosse in seguito.
    private var beatTickSubscribed = false

    /// True quando il ramo `avanza` ha incrementato `currentSectionIdx` ma
    /// il display non è ancora stato aggiornato. Il subscriber a
    /// `beatTickSubject` applica `updateSessionDisplay` al primo tick
    /// post-transition (= primo beat nuova sezione audio Strada A).
    /// Reset esplicito ai entry points (`startSetlist`, `startCurrentSong`,
    /// `startCurrentSection` — ⚠️ A240)
    /// per evitare update spurio al replay dopo Stop manuale durante
    /// transizione SEAMLESS (TD #41 lifecycle).
    @Published private(set) var pendingDisplayUpdate: Bool = false

    // MARK: - Init

    init(setlist: Setlist, store: QBeatsStore) {
        let resolved = store.resolve(setlist)
        self.catalog = resolved.songs
        os_log("[Q-BEATS][L1.b] SetlistRunner init — songs:%d missing:%d non-suonano:%d",
               log: .default, type: .default,
               resolved.songs.count, resolved.missingIDs.count, setlist.songIDs.count - resolved.songs.count - resolved.missingIDs.count)
    }

    // MARK: - Derivati

    var currentSong: Song? {
        guard currentSongIdx >= 0, currentSongIdx < catalog.count else { return nil }
        return catalog[currentSongIdx]
    }

    var currentSection: SongSection? {
        guard let song = currentSong,
              currentSectionIdx >= 0,
              currentSectionIdx < song.sections.count else { return nil }
        return song.sections[currentSectionIdx]
    }

    var nextSection: SongSection? {
        guard let song = currentSong else { return nil }
        let nextIdx = currentSectionIdx + 1
        guard nextIdx < song.sections.count else { return nil }
        return song.sections[nextIdx]
    }

    var nextSong: Song? {
        let nextIdx = currentSongIdx + 1
        guard nextIdx < catalog.count else { return nil }
        return catalog[nextIdx]
    }

    var isLastSectionInSong: Bool {
        guard let song = currentSong else { return true }
        return currentSectionIdx + 1 >= song.sections.count
    }

    var isLastSongInSetlist: Bool {
        return currentSongIdx + 1 >= catalog.count
    }

    // MARK: - Entry points pubblici

    /// Primo Play della setlist — resetta indici a 0 e carica la prima sezione.
    /// Chiamato dal pulsante Play del transport quando da `.stopped`.
    /// ⚠️ A240 (28/08) — NON PIÙ: il Play del transport chiama ora
    /// `startCurrentSection`, che conserva il punto. Questa partenza resta come
    /// reset esplicito e al 28/08 ha ZERO chiamanti nel prodotto (misura A240):
    /// chi la richiama sappia che azzera ENTRAMBI gli indici.
    func startSetlist(audioEngine: AudioEngine, session: LiveSession) {
        // Reset esplicito pendingDisplayUpdate: se l'utente ha fatto Stop
        // durante una transizione SEAMLESS (flag true) e ora replay, evita
        // updateSessionDisplay spurio al primo tick post-replay (TD #41).
        pendingDisplayUpdate = false
        songClosed = false
        currentSongIdx = 0
        currentSectionIdx = 0
        os_log("[Q-BEATS][L1.b] startSetlist — reset a songIdx:0 sectionIdx:0",
               log: .default, type: .default)
        prepareAndStartCurrentSection(audioEngine: audioEngine, session: session)
    }

    /// Avvio canzone corrente dopo standby — presuppone `currentSongIdx`
    /// già avanzato dal ramo standby della closure end-of-section.
    /// Chiamato dal tap su `StandbyOverlayView`.
    // ⚠️ CARTELLO A228 (misura, non ratifica) — questa funzione CONSERVA
    // `currentSongIdx` e azzera solo `currentSectionIdx` (riga sotto). È così anche
    // quando `startCurrentSong` è il primo tocco dopo un rientro nel player (uscita
    // con la freccia e rientro, Link spento): riparte dalla canzone dove si era,
    // ma dalla PRIMA sezione, non da quella in cui si era usciti. Nessuno ha mai
    // ratificato esplicitamente questa asimmetria canzone-conservata/sezione-azzerata
    // per il caso rientro — è così perché la funzione è condivisa col ramo standby
    // fra due canzoni (dove azzerare la sezione è corretto per costruzione), non
    // per una decisione presa sul rientro. Misura completa: `HANDOFF/
    // MISURE_CC_2026-08-27_A228-VELO-STANDBY.md`.
    // ⚠️ MARCATURA A267 (30/08) — il caso rientro descritto qui sopra è RISOLTO
    //    A MONTE: il tap sul velo (LiveView, overlay standby) instrada su
    //    `startCurrentSection` quando la sezione conservata è >0, e arriva qui
    //    solo con sezione 0 (ratifica Mauro 30/08). L'asimmetria di QUESTA
    //    funzione — canzone conservata / sezione azzerata — resta, ed è
    //    corretta per costruzione nel ramo standby fra due canzoni, che azzera
    //    la sezione prima di armare. Testo sopra invariato.
    func startCurrentSong(audioEngine: AudioEngine, session: LiveSession) {
        // Reset esplicito coerente con startSetlist (TD #41 lifecycle).
        pendingDisplayUpdate = false
        songClosed = false
        currentSectionIdx = 0
        os_log("[Q-BEATS][L1.b] startCurrentSong — songIdx:%d sectionIdx:0",
               log: .default, type: .default, currentSongIdx)
        prepareAndStartCurrentSection(audioEngine: audioEngine, session: session)
    }

    /// ⚠️ CARTELLO A240 (28/08/2026) — DECISIONE IN CHAT, NON ANCORA NEI CANONICI.
    /// Mauro ha scelto l'opzione (B) del bivio posto dal referee: dopo uno STOP,
    /// il play riparte dalla CANZONE dove si era E dalla SEZIONE dove si era.
    /// La (A) — canzone giusta, sezione dall'inizio — è SCARTATA come rimedio
    /// parziale. ⛔ BOX5 (V35, capitolo MODELLO DI SESSIONE, blocco 3) dice solo
    /// «si riparte da dov'eri», SENZA scomporre in canzone e sezione: l'incisione
    /// nei canonici è un atomo doc successivo, e finché non atterra questo
    /// cartello è la sede provvisoria della decisione. Ticket:
    /// `TD-stop-perde-il-punto` (BUGS v67). Misura: referto A239 (chat, 28/08).
    ///
    /// Terza partenza — CONSERVA `currentSongIdx` E `currentSectionIdx`.
    /// Le altre due restano: `startSetlist` azzera tutto; `startCurrentSong`
    /// conserva la canzone e azzera la sezione (ramo standby fra due canzoni).
    /// Chiamanti — i tre siti che RIPRENDONO, dal censimento A239: Play del
    /// transport da `.stopped` · START LOCAL dall'attesa Direttore · segnale
    /// Link ramo else. ⚠️ Per START LOCAL e ramo else la conservazione è RULING
    /// del referee («si riparte da dov'eri» non cambia a seconda di chi preme),
    /// non decisione esplicita di Mauro.
    func startCurrentSection(audioEngine: AudioEngine, session: LiveSession) {
        // Reset esplicito coerente con startSetlist/startCurrentSong (TD #41
        // lifecycle).
        pendingDisplayUpdate = false
        songClosed = false
        // 🚨 GUARDIA A240, obbligatoria da mandato — da A239: se `currentSection`
        // non si risolve, `prepareAndStartCurrentSection` degenera e nessun campo
        // display si rinfresca. Con la conservazione l'indice non è più garantito
        // a 0 per costruzione: se non si risolve, fallback ESPLICITO a 0/0 —
        // mai fallire in silenzio.
        if currentSection == nil {
            os_log("[Q-BEATS][L1.b] startCurrentSection — indici non validi (songIdx:%d sectionIdx:%d songs:%d) → fallback 0/0",
                   log: .default, type: .error,
                   currentSongIdx, currentSectionIdx, catalog.count)
            currentSongIdx = 0
            currentSectionIdx = 0
        }
        os_log("[Q-BEATS][L1.b] startCurrentSection — songIdx:%d sectionIdx:%d",
               log: .default, type: .default, currentSongIdx, currentSectionIdx)
        prepareAndStartCurrentSection(audioEngine: audioEngine, session: session)
    }

    // MARK: - Core orchestration

    /// Setup audio engine per la sezione corrente, aggiorna session, parte audio.
    /// Ordine ratificato delle chiamate ad AudioEngine:
    ///   1. setBeatsPerBar  2. setAccentPattern  3. loadSection  4. setBPM  5. start
    /// loadSection PRIMA di setBPM: registra la nuova sezione e la closure
    /// (race-safe rispetto al drain della sezione precedente).
    /// ⚠️ MARCATURA RIENTRO-P1 (17/09/2026) — il passo 4 oggi si chiama `setSectionBPM`:
    ///    stesso posto nell'ordine e stessi effetti locali di `setBPM`, ma sul Follower il
    ///    tempo NON viene scritto su Link (cartello in `AudioEngine.setSectionBPM`). Le
    ///    righe qui sopra restano come scritte: si marca, non si riscrive.
    private func prepareAndStartCurrentSection(audioEngine: AudioEngine,
                                                session: LiveSession) {
        guard let section = currentSection else {
            // Stato degenerato: setlist vuota o currentSongIdx fuori range.
            // Trattato come fineSetlist immediato.
            os_log("[Q-BEATS][L1.b] prepareAndStartCurrentSection — currentSection nil → fineSetlist",
                   log: .default, type: .default)
            audioEngine.sectionEndedSubject.send()
            session.playbackState = .fineSetlist
            return
        }

        // TD #41 fix v2 (17/05/2026) — Lazy subscribe a `session.$beatActive`
        // filter ==1, UNA VOLTA per la vita del runner. Sink applica
        // `updateSessionDisplay` al primo beat di una battuta SE
        // `pendingDisplayUpdate == true`.
        //
        // Motivazione cambio v1 → v2: il sink originale su `beatTickSubject`
        // con `.receive(on: DispatchQueue.main)` soffriva di race FIFO main
        // queue. L'operator `.receive(on:)` faceva sì che il sink ricevesse
        // il tick_ULTIMO sezione precedente DOPO la closure step (i) avesse
        // settato `pendingDisplayUpdate = true` → updateSessionDisplay
        // applicato all'ULTIMO beat sezione precedente anziché al PRIMO beat
        // nuova sezione (TD #41 ROSSO sul device 17/05 test L1.b: testo
        // teleprompter + macrobar cambiavano al 4° beat sez prec).
        //
        // `session.beatActive` è invece settato da LiveView handler
        // `beatTickSubject` DOPO aver applicato i mirror pending e resettato
        // `sectionStartTick`. Al tick_PRIMO nuova sezione, beatActive=1
        // (= ((1-1) % bpb) + 1). Filter ==1 garantisce sink solo al primo
        // beat di battuta.
        //
        // `.receive(on:)` rimosso: `LiveSession` è @MainActor e
        // `session.beatActive` è scritto solo dal main (LiveView handler),
        // quindi il sink scatta sincrono sul main thread senza scheduler
        // intermedio. Codice più pulito e zero ambiguità di timing.
        //
        // Guard esplicito `beatTickSubscribed` (NON `cancellables.isEmpty`).
        if !beatTickSubscribed {
            session.$beatActive
                .filter { $0 == 1 }
                .sink { [weak self, weak session] _ in
                    guard let self,
                          let session,
                          self.pendingDisplayUpdate else { return }
                    self.updateSessionDisplay(session: session)
                    self.pendingDisplayUpdate = false
                }
                .store(in: &cancellables)
            beatTickSubscribed = true
        }

        // Lazy build closure end-of-section (autopropagante, costruita una
        // sola volta per la vita del runner).
        if sectionEndedClosure == nil {
            sectionEndedClosure = makeSectionEndedClosure(audioEngine: audioEngine, session: session)
        }
        guard let closure = sectionEndedClosure else { return }

        // A386 · FASE B2A (2D) — la misura della PRIMA sezione della canzone che parte: il
        // motore la usa per la mezza battuta (Q10) e per il margine della falsa partenza
        // (D7-bis), sui due ruoli. Prima del setup, così è già lì quando parte il click.
        // A435 (la (b), mandato A435 par. 4 e) — e il tempo della stessa prima sezione, per il Play dopo un conto non
        // certo sul Follower.
        audioEngine.setSongFirstBeatsPerBar(currentSong?.sections.first?.beatsPerBar ?? section.beatsPerBar,
                                            firstBpm: currentSong?.sections.first?.bpm ?? section.bpm)
        // A410 — e la mappa della canzone, per il conteggio in silenzio (`ShowClock`): le sezioni,
        // l'indice della canzone e la sezione da cui parte il click. Nel motore diventa una copia di
        // coda. ⚠️ RISCRITTO A412: qui si diceva «nel passo 1 la leggono solo le righe di registro del
        // Direttore in crisi»; da A412 la legge il coordinatore del rientro, che agisce, e la consegna porta le
        // sezioni stesse (la mappa la fa il motore): al rientro il motore carica da lì la sezione d'arrivo.
        if let song = currentSong {
            audioEngine.setSongMap(sections: song.sections,
                                   songIdx: currentSongIdx,
                                   startSection: currentSectionIdx)
        }

        // 1-4: ordine ratificato setup audio.
        audioEngine.setBeatsPerBar(section.beatsPerBar)
        audioEngine.setAccentPattern(section.accentPattern)
        // W1 (wiring subdivision/swing → Live): il valore authoring della
        // sezione (SectionEditorView) finalmente arriva al DSP anche a Play
        // — prima lo consumava solo DebugView. Setter secco RT-safe (hop su
        // audioQueue in AudioEngine.setSubdivision): qui l'audio è fermo o
        // in setup, nessuna finestra seamless in corso.
        audioEngine.setSubdivision(multiplier: section.subdivisionMultiplier,
                                   swingRatio: section.swingRatio)
        audioEngine.loadSection(beatsPerBar: section.beatsPerBar,
                                repetitions: section.repetitions,
                                onEnd: closure)
        // RIENTRO-P1 (e) — W1: era `setBPM`. Il tempo di sezione all'avvio orchestrato passa
        // da `setSectionBPM`: identico per Direttore e Solo; sul Follower resta locale e non
        // viene scritto su Link (la regola sta nel motore, non qui).
        audioEngine.setSectionBPM(section.bpm)

        // Strada A — Seed del meccanismo seamless: pre-load sezione N+1
        // SOLO se esiste nella stessa canzone. Se nextSection == nil
        // (canzone con una sola sezione, o ultima sezione della canzone),
        // il primo cambio passa per drain + standby (corretto).
        if let n1 = self.nextSection {
            audioEngine.preloadNextSection(bpm: n1.bpm,
                                           beatsPerBar: n1.beatsPerBar,
                                           accentPattern: n1.accentPattern,
                                           subdivisionMultiplier: n1.subdivisionMultiplier,
                                           swingRatio: n1.swingRatio,
                                           repetitions: n1.repetitions,
                                           forSection: self.currentSectionIdx + 1,
                                           onEnd: closure)
        }

        // 5: display LiveSession (siamo già su main, @Published direct).
        updateSessionDisplay(session: session)

        // 6: parte la catena audio.
        // L1.b v1: niente count-in tra canzoni. Da aggiungere in iterazione successiva.
        // A429 · SEGUITO 1 (par. 2.1) — era `audioEngine.start()`: la stessa partenza, col segno «partenza chiesta» che il
        // pedale legge (sul Follower solo `start()`, come prima).
        audioEngine.startRequestedByRunner()
    }

    /// A412 · DIRETTORE IN CRISI, PASSO 2 (18/10/2026) — IL RIENTRO DEL DIRETTORE (mandato §2.2). Il motore è
    /// rientrato a metà canzone e il runner va alla sezione d'arrivo SENZA avvio: niente `setSongMap`, niente
    /// W1, niente `loadSection` né `start()` — la sezione l'ha già caricata il motore, nello stesso passo del
    /// fuoco, con la chiusura di fine sezione di questo runner (`sectionEndedClosure`, la stessa per tutte le
    /// sezioni: legge gli indici al momento dell'esecuzione). La sessione si aggiorna come a un avvio di sezione
    /// (`updateSessionDisplay`). Solo per la canzone in corso e una sezione che esiste: altrimenti un rifiuto con
    /// la riga, e niente si scrive. Chiamante unico: la stanza (`QLiveSession`, azione `.rejoin` del motore).
    func moveToSection(songIdx: Int, sectionIdx: Int, session: LiveSession) {
        guard songIdx == currentSongIdx, let song = currentSong,
              sectionIdx >= 0, sectionIdx < song.sections.count else {
            os_log("[Q-BEATS][DIR-RIENTRO] runner - sezione d'arrivo RIFIUTATA songIdx:%d sectionIdx:%d - corrente songIdx:%d",
                   log: .default, type: .error, songIdx, sectionIdx, currentSongIdx)
            return
        }
        pendingDisplayUpdate = false
        songClosed = false
        currentSectionIdx = sectionIdx
        os_log("[Q-BEATS][DIR-RIENTRO] runner - sezione d'arrivo songIdx:%d sectionIdx:%d - nessun avvio",
               log: .default, type: .default, songIdx, sectionIdx)
        updateSessionDisplay(session: session)
    }

    /// Aggiorna i campi `@Published` di LiveSession per il display Vista LIVE.
    /// Chiamato all'inizio sezione (start*, ramo avanza).
    private func updateSessionDisplay(session: LiveSession) {
        guard let song = currentSong, let section = currentSection else { return }
        session.currentSongName    = song.name
        session.currentSectionName = section.name
        session.nextSectionName    = nextSection?.name
        session.nextSongName       = isLastSectionInSong ? nextSong?.name : nil
        session.macroBarCurrent    = currentSectionIdx + 1
        session.macroBarTotal      = song.sections.count
    }

    // MARK: - Problema A fix (27/05/2026) — Display init pre-Play device locale
    //
    // NB nomenclatura: NON confondere con "Bug 1" del RECAP 24/05 (Follower no
    // update quando Director fa Play cross-device — Problema B, fuori scope).
    // Questo è Problema A: display vuoto pre-Play su singolo device.

    /// Popola il display LiveSession con la prima sezione della setlist
    /// caricata, SENZA avviare l'audio. Chiamato dall'`onAppear` di LiveView
    /// per evitare che la videata appaia "vuota" (nome canzone/sezione/next
    /// blank) al primo ingresso prima del tap Play.
    ///
    /// ⚠️ MARCATURA ⟦S5b⟧ — LE TRE RIGHE QUI SOTTO SONO SCADUTE: si marcano, non si
    /// riscrivono. Da ⟦S5b⟧ l'ingresso in uno show NON è più `.stopped`, è ARMA +
    /// STANDBY sulla prima canzone — `BOX5_QBEATS.md:331` (QL-SHOWS-07).
    /// L'obiezione storica non si applica: TD #28 tolse lo standby d'ingresso
    /// (`Models/LiveSession.swift:30-34`) perché mostrava un EM-DASH, cioè uno
    /// standby SENZA NOME VERO, con nessuna setlist caricata. Con un runner
    /// armato il nome c'è, ed è quello della canzone che partirà al tocco.
    ///
    /// Coerente con TD #28 (17/05/2026): stato iniziale Vista LIVE è `.stopped`,
    /// nessun overlay standby — la videata deve mostrare i dati della setlist
    /// caricata già in stato `.stopped`.
    ///
    /// Sicuro chiamarlo più volte: idempotente quando il runner è in stato
    /// iniziale (currentSongIdx=0, currentSectionIdx=0). NON tocca AudioEngine,
    /// NON modifica `pendingDisplayUpdate` né `sectionEndedClosure`.
    ///
    /// In aggiunta a `updateSessionDisplay` (che popola solo nomi + macrobar),
    /// setta anche `currentBPM` e `totalBarsInSection` dalla prima sezione
    /// del catalogo runner — così il display pre-Play è coerente con la
    /// setlist caricata, non con i default LiveSession (120 BPM, 4 battute).
    func primeDisplay(session: LiveSession) {
        guard let section = currentSection else { return }
        updateSessionDisplay(session: session)
        session.currentBPM         = section.bpm
        session.totalBarsInSection = Int(section.repetitions)
        // ⟦S5b⟧ `Cond (b)` — ARMAMENTO D'INGRESSO. Il player si monta FERMO e ARMATO:
        // titolo della prima canzone che pulsa sopra il player oscurato
        // (`LiveView.swift:129` opacità 0,10 · `:132-138` overlay + tap-ovunque ·
        // `StandbyOverlayView.swift:18-24` e `:31-35`). Il click NON parte qui: parte al
        // tocco successivo, che va a `startCurrentSong` e suona QUESTA canzone, perché
        // `currentSongIdx` è ancora 0.
        //
        // IL NOME GIUSTO È `currentSong`, NON `nextSong`. `.standby(nextSongName:)`
        // significa «la canzone che partirà al prossimo tap»: nel ramo standby fra due
        // canzoni quel nome è letto DOPO `currentSongIdx += 1` (:343-345), quindi è
        // sempre la corrente-dopo-l'avanzamento. All'ingresso, con indice 0, è la PRIMA.
        // Usare `nextSong` qui darebbe la SECONDA canzone.
        //
        // ⛔ `Cond (c)` — LISTA DI PERMESSI, NON DI DIVIETI (correzione del referee).
        //    Si arma SOLO da `.stopped`. `primeDisplay` gira a OGNI `onAppear`, non solo
        //    al primo (unico chiamante: `LiveView.swift:231`), e `LivePlaybackState` ha
        //    OTTO casi (`Models/LivePlaybackState.swift:3-19`): .standby .countIn
        //    .playing .stopped .loopActive .overlayStop .fineSetlist .waitingForDirector.
        //    Un divieto scritto al contrario («arma a meno che stia suonando») ne
        //    coprirebbe uno e calpesterebbe gli altri: rimetterebbe l'overlay sopra
        //    END SHOW, sopra la pausa a metà sezione e sopra l'attesa del Direttore.
        //    L'elenco dei permessi ha un solo membro, e così resta corretto anche se
        //    domani se ne aggiunge un nono.
        //    ⚠️ MARCATURA A345 (10/09/2026) — IL NONO E' ARRIVATO: `.starting` (avvio
        //    comandato, motore non ancora in moto — `Models/LivePlaybackState.swift`,
        //    cartello li'). I casi sono NOVE; «OTTO casi» sopra resta come storia. La
        //    lista di permessi qui sotto NON cambia, ed e' esattamente il motivo per cui
        //    fu scritta come permessi: da `.starting` non si arma, e il velo non copre
        //    un click che sta partendo (RESUME dalla terza faccia, a player chiuso).
        //    ⚠️ MARCATURA A360 (16/09/2026) — `.waitingForDirector` E' USCITO col PLAY del
        //    Follower: i casi tornano OTTO (con `.starting`). La lista di permessi non cambia.
        if case .stopped = session.playbackState, let song = currentSong {
            session.playbackState = .standby(nextSongName: song.name)
        }
    }

    // MARK: - Closure end-of-section (autopropagante)

    /// Closure passata a `loadSection(onEnd:)`. Eseguita su main thread
    /// (drain dispatch usa `DispatchQueue.main.async`). Legge indici al
    /// momento dell'esecuzione: ad ogni transizione trova `currentSongIdx`
    /// e `currentSectionIdx` aggiornati dal ramo precedente. Pubblica per
    /// testabilità.
    func makeSectionEndedClosure(audioEngine: AudioEngine,
                                  session: LiveSession) -> () -> Void {
        return { [weak self, weak audioEngine, weak session] in
            guard let self, let audioEngine, let session else { return }
            os_log("[Q-BEATS][DRAIN] endClosure executing",
                   log: .default, type: .default)

            if !self.isLastSectionInSong {
                // === RAMO AVANZA — Strada A (seamless) ===
                // Lo swap audio (BPM/BPB/accent/totalBeats) è già avvenuto
                // nel beat callback di AudioEngine (ramo SEAMLESS). Qui:
                //   1. avanza currentSectionIdx
                //   2. aggiorna session display
                //   3. pre-load sezione N+2 SE esiste nella stessa canzone
                // NESSUNA chiamata a setBeatsPerBar/setAccentPattern/
                // loadSection/scheduleBPMChange/kickScheduling — tutto
                // gestito dallo swap nel beat callback.
                self.currentSectionIdx += 1
                guard let closure = self.sectionEndedClosure else {
                    os_log("[Q-BEATS][L1.b] avanza — closure nil, abort",
                           log: .default, type: .error)
                    return
                }
                os_log("[Q-BEATS][L1.b] avanza (seamless) — songIdx:%d sectionIdx:%d",
                       log: .default, type: .default,
                       self.currentSongIdx, self.currentSectionIdx)
                // ATOM C — il setter-post-confine di W1 è stato RIMOSSO: la
                // subdivision della sezione entrante ora viaggia col preload
                // (preloadNextSection) e si arma al downbeat nel ramo
                // SEAMLESS di AudioEngine via metronome_schedule_subdivision,
                // sample-accurate come bpm/bpb/accent. Qui non serve altro.
                // TD #41 fix: rinvia updateSessionDisplay al primo beat tick
                // della nuova sezione. Senza rinvio, il display si aggiornava
                // all'ULTIMO beat sezione precedente (dispatch step (i) di
                // AudioEngine.scheduleNextBuffer ramo SEAMLESS su main),
                // mostrando il testo della sezione successiva 1 beat prima
                // del cambio audio. Il subscriber a `beatTickSubject` in
                // `prepareAndStartCurrentSection` chiamerà
                // `updateSessionDisplay` al primo tick post-transition.
                self.pendingDisplayUpdate = true
                // Pre-load sezione N+2 SOLO se esiste nella stessa canzone.
                // Se nextSection == nil dopo l'avanzamento: l'attuale è
                // l'ultima della canzone — il prossimo cambio passerà per
                // drain + standby (passaggio inter-canzone), il prossimo
                // swap vedrà _pendingNext* == nil → ramo DRAIN.
                if let n2 = self.nextSection {
                    audioEngine.preloadNextSection(bpm: n2.bpm,
                                                   beatsPerBar: n2.beatsPerBar,
                                                   accentPattern: n2.accentPattern,
                                                   subdivisionMultiplier: n2.subdivisionMultiplier,
                                                   swingRatio: n2.swingRatio,
                                                   repetitions: n2.repetitions,
                                                   forSection: self.currentSectionIdx + 1,
                                                   onEnd: closure)
                }
                // NESSUN sectionEndedSubject.send() — transizione intermedia.

            } else {
                // === RAMO STANDBY / FINE SCALETTA ===
                // A386 · FASE B2A (2D) — la chiusura della canzone è UN metodo, `armNextSong`:
                // lo stesso che chiamano lo Stop del Direttore (D3, via la stanza) e la macchina
                // del Follower. Qui, a fine canzone propria, arma la successiva (o chiude la
                // scaletta) e alza `songClosed`; poi ferma il motore come prima e avvisa la
                // macchina del Follower (`ownSongEnded`: D2, a fine canzone DA SOLO -> FUORI).
                // L'ordine resta quello di sempre: prima `.standby`, poi `stop()` — lo specchio
                // di `LiveView` scarta il `.stopped` del motore su `.standby`. Il corpo dei due
                // rami di prima (standby: avanza, `.standby`, campi azzerati; fineSetlist:
                // `sectionEndedSubject` PRIMA del cambio di stato) vive in `armNextSong`.
                self.armNextSong(audioEngine: audioEngine, session: session)
                audioEngine.stop()
                audioEngine.followerOwnSongEnded()
            }
        }
    }

    // MARK: - A386 · FASE B2A (2D) — chiudere la canzone, armare la successiva o una scelta

    /// Chiude la canzone corrente e arma la successiva: `currentSongIdx += 1`, sezione 0,
    /// `.standby(nextSongName:)`, campi del display azzerati — il corpo di sempre del ramo
    /// standby di fine canzone. Se era l'ultima, chiude la scaletta (`.fineSetlist`, con
    /// `sectionEndedSubject` PRIMA del cambio di stato, come prima). Idempotente: a canzone già
    /// chiusa (`songClosed`) non avanza — è la corsa di fine canzone nei due ordini.
    /// ⛔ NON ferma il motore: chi chiama decide se e quando (`stop()`).
    func armNextSong(audioEngine: AudioEngine, session: LiveSession) {
        guard !songClosed else {
            os_log("[Q-BEATS][2D][RUNNER] armNextSong - canzone gia' chiusa (songIdx:%d) - nessun avanzamento",
                   log: .default, type: .default, currentSongIdx)
            return
        }
        songClosed = true
        pendingDisplayUpdate = false
        if !isLastSongInSetlist {
            currentSongIdx += 1
            currentSectionIdx = 0
            let nextSongName = currentSong?.name ?? "—"
            os_log("[Q-BEATS][L1.b] standby — nextSong:%{public}@",
                   log: .default, type: .default, nextSongName)
            os_log("[Q-BEATS][2D][RUNNER] arma la successiva songIdx:%d",
                   log: .default, type: .default, currentSongIdx)
            session.playbackState = .standby(nextSongName: nextSongName)
            session.beatActive = 0
            // L1.b Fix 7 — Azzera i campi display per non far apparire i dati della canzone
            // precedente in secondo piano sotto lo standby overlay (la canzone successiva NON
            // è ancora caricata, arriva al tap su StandbyOverlay → runner.startCurrentSong).
            session.currentSongName = ""
            session.currentSectionName = ""
            session.nextSectionName = nil
            session.nextSongName = nil
            session.macroBarCurrent = 0
            session.macroBarTotal = 1
            audioEngine.setSongFirstBeatsPerBar(currentSong?.sections.first?.beatsPerBar ?? 4,
                                                firstBpm: currentSong?.sections.first?.bpm)
        } else {
            os_log("[Q-BEATS][L1.b] fineSetlist — performance terminata",
                   log: .default, type: .default)
            audioEngine.sectionEndedSubject.send()   // PRIMA del cambio stato
            session.playbackState = .fineSetlist
        }
    }

    /// === A435 · SEGUITO 3 (16/11/2026) — LA CANZONE ARMATA SI APRE SENZA AVVIO (seguito 3 di A435, par. 2;
    /// VERIFICA_REFEREE_A435_PEZZO-INTERO par. 3.1) ===
    /// Sul Follower zittito dal conto non certo, il Play della band col tempo che non combacia non fa partire niente
    /// (la (b), decisione 9.5): la band suona una canzone che qui non parte. Perché allo Stop del Direttore il runner
    /// passi alla canzone dopo (`armNextSong`, dalla macchina: `.armNext`), la canzone armata deve risultare APERTA:
    /// prima di questo seguito il cartello restava alto dalla fine della canzone di prima (lo abbassavano solo gli avvii
    /// e `moveToSection`), `armNextSong` usciva alla sua guardia e l'iPad restava indietro di una canzone per tutto lo
    /// show. Qui si abbassa il cartello, e NIENT'ALTRO: nessun avvio, nessuna scrittura della misura o del tempo,
    /// nessun indice, sessione e schermo come sono (il velo armato resta).
    /// L'idempotenza di `armNextSong` per la corsa di fine canzone non cambia: quella corsa nasce da una canzone
    /// PARTITA (il cartello l'aveva già abbassato l'avvio), e fra la fine propria e lo Stop del Direttore non può
    /// arrivare un'apertura: a motore in moto il Play della band è ignorato, e a motore fermo l'apertura arriva con un
    /// passo su main accodato dopo ogni chiusura già consegnata. Dopo l'apertura: lo Stop del Direttore oltre la prima
    /// battuta arma la successiva, una volta sola (il secondo trova di nuovo il cartello alto); la falsa partenza riarma
    /// la stessa (`armSong`, che rialza il cartello); se il Follower va FUORI il cartello resta basso fino al RIENTRA
    /// (`armSong`) o al prossimo avvio, e da FUORI nessuno chiede `armNextSong`.
    /// Chiamante unico: la stanza (`QLiveSession.handleFollowerRunnerAction`, azione `.openSong` della macchina del
    /// Follower), sul principale, nello stesso passo delle altre azioni della macchina.
    func openArmedSongWithoutStart() {
        let wasClosed = songClosed
        songClosed = false
        os_log("[Q-BEATS][2D][RUNNER] canzone aperta senza avvio songIdx:%d eraChiusa:%d - il Play della band non combacia, nessun avvio: lo Stop del Direttore arma la successiva",
               log: .default, type: .default, currentSongIdx, wasClosed ? 1 : 0)
    }

    /// RIENTRA / lista d'ingresso (D4, A1) e falsa partenza (D7-bis): arma l'INIZIO di una canzone
    /// scelta, qualsiasi indice del catalogo, anche già suonato. Sezione 0, `.standby(nextSongName:)`,
    /// canzone chiusa. Indice fuori dal catalogo: rifiuto con log, nessuna scrittura.
    /// ⛔ Non parte niente: la partenza è il Play (del Direttore via `orchestrateDirectorPlay`,
    /// o il tocco sul velo di chi comanda), che passa da `startCurrentSong`.
    /// ⚠️ B2b — NON scrive più la misura sul motore, e il motore è uscito dalla firma: sul
    ///    Follower la misura della canzone scelta la scrive il motore nello stesso passo in cui
    ///    accetta il tocco (`AudioEngine.followerArm`), PRIMA di questa chiamata; una scrittura
    ///    da qui, asincrona su audioQueue, potrebbe scavalcare quella di un secondo tocco già
    ///    accettato. Per il riarmo della stessa canzone (D7-bis, Direttore e Follower) la misura
    ///    è già quella giusta: è la canzone in corso.
    @discardableResult
    func armSong(index: Int, session: LiveSession) -> Bool {
        guard case .arm(_) = DirectorSongCloseDecision.armSong(index: index, songCount: catalog.count) else {
            os_log("[Q-BEATS][2D][RUNNER] armSong RIFIUTATO index:%d songs:%d",
                   log: .default, type: .error, index, catalog.count)
            return false
        }
        pendingDisplayUpdate = false
        songClosed = true
        currentSongIdx = index
        currentSectionIdx = 0
        let songName = currentSong?.name ?? "—"
        os_log("[Q-BEATS][2D][RUNNER] armSong songIdx:%d nome:%{public}@",
               log: .default, type: .default, index, songName)
        session.playbackState = .standby(nextSongName: songName)
        session.beatActive = 0
        session.currentSongName = ""
        session.currentSectionName = ""
        session.nextSectionName = nil
        session.nextSongName = nil
        session.macroBarCurrent = 0
        session.macroBarTotal = 1
        return true
    }
}
