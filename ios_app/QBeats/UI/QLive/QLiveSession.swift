import Foundation
import Combine
import os

/// Contenitore-sessione della stanza Q-Live — forma B, ratificata in
/// `LIBRO_MASTRO_QBEATS.md:285 @ 40f099bb28ad87627e3c6df926993a3df297df90`.
///
/// Possiede lo SLOT del runner, non il runner. All'ingresso nella stanza lo
/// slot è VUOTO, perché nessuna scaletta è ancora stata scelta; il runner
/// nasce allo Start con la setlist SCELTA, sopravvive alla navigazione INTERNA
/// della stanza e muore all'uscita dalla stanza.
///
/// In ⟦S4R⟧ lo slot resta VUOTO e nessuno lo riempie: il mutatore MANCA
/// APPOSTA, così lo slot è strutturalmente non riempibile invece che vuoto per
/// convenzione. Chi costruisce lo Start (⟦S5⟧) aggiunge qui il mutatore, ed è
/// il solo posto in cui il runner può nascere.
///
/// ⚠️ MARCATURA 23/08 — LA CONDIZIONE QUI SOPRA SI È AVVERATA IL 19/08/2026.
/// Il mutatore c'è: `install(_:)`, più sotto in questo stesso file,
/// introdotto dal commit `7c04bea` («S5b: Start del dettaglio show»).
/// ⛔ NON leggere al presente «il mutatore MANCA APPOSTA»: descrive perché lo
/// slot NACQUE senza mutatore, ed è ancora la ragione per cui `install(_:)` è
/// il solo posto in cui il runner può nascere.
/// ⚠️ Chi arriva qui per ⟦S-EXIT⟧ — «lo stato dello show appartiene allo show,
/// non alla schermata» — legga: la stanza PUÒ tenere lo stato. Lo tiene già.
///
/// VINCOLO DI PROPAGAZIONE — verbatim da
/// `BOX3_QBEATS.md:34 @ 0a6ebafa72dfc8a4ebed6dd5474a99161955d7e3`:
/// «Un `ObservableObject` ANNIDATO dentro un altro NON propaga:
/// `QLiveSession.@Published runner` notifica solo APPARIZIONE/SCOMPARSA del
/// runner, NON i suoi cambi interni (canzone/sezione/BPM). I figli devono
/// osservare IL RUNNER (`@ObservedObject`/`@EnvironmentObject` sul runner), NON
/// la sessione — pena UI metronomo CONGELATA che sembrerebbe un bug del DSP.»
///
/// Conseguenza operativa, che è anche il solo modo corretto di usare questa
/// classe: la si osserva SOLO per sapere se il runner c'è — apparizione e
/// scomparsa sono l'unico segnale che sa dare. ⛔ Nessun figlio legga MAI
/// il runner ATTRAVERSO il contenitore-sessione: compila, SEMBRA GIUSTA, ed è
/// il difetto descritto sopra.
@MainActor
final class QLiveSession: ObservableObject {

    /// Slot del runner. `nil` = nessuna scaletta in esecuzione.
    /// `private(set)`: da ⟦S5b⟧ si riempie SOLO da `install(_:)` qui sotto.
    @Published private(set) var runner: SetlistRunner? = nil

    /// ⚠️ CARTELLO A242 (28/08/2026) — LA MEMORIA DELLO SCHERMO È DELLA STANZA.
    /// Prima mossa di due (⟦S-EXIT⟧: «lo stato dello show appartiene allo show,
    /// non alla schermata» — l'invito è nel doc di questa classe, più sopra).
    /// Fino ad A242 la `LiveSession` nasceva `@StateObject` dentro `LiveView` e
    /// MORIVA a ogni uscita dal player: i sedici campi (censimento A229) e
    /// l'ascoltatore del Play del Direttore morivano con lei — è il meccanismo
    /// dietro `TD-rientro-senza-stop-sgancia-audio-e-grafica` 🚨 e
    /// `TD-follower-parte-cieco-a-player-chiuso` 🚨 (BUGS v68).
    ///
    /// COSA SOPRAVVIVE ORA all'uscita dal player (restando nella stanza):
    /// TUTTI i sedici campi — di proposito. I tredici che descrivono lo show
    /// (stato, nomi, posizione, BPM, time-sig, ProMode) SONO la memoria che si
    /// voleva salvare; i due morti (`isBacktrackLocked`, `accentPattern` —
    /// A229 famiglia D) sopravvivono inerti, invariati.
    /// COSA NO: `showMixer` è mobilio della schermata, azzerato ESPLICITAMENTE
    /// a ogni ingresso (`LiveView`, onAppear — l'unico azzeramento del giro);
    /// gli otto `@State` di `LiveView` (ancora del bar counter, finestre di
    /// fade, mirror seamless) restano della vista e muoiono con lei PER
    /// SCELTA: sono ritmo di rendering, non stato dello show.
    ///
    /// ⚠️ EFFETTO SECONDARIO DICHIARATO: la closure di fine-sezione del runner
    /// tiene la sessione con `weak`; finché la sessione moriva, fuori dal
    /// player la closure usciva al guard e lo show NON avanzava. Ora avanza
    /// anche a player chiuso (standby a fine canzone compreso). È il
    /// comportamento voluto — la memoria vive — ma NESSUN device l'ha visto.
    ///
    /// ⛔ LA MOSSA (b) NON È FATTA: l'ascoltatore del Play del Direttore
    /// (`.onReceive(audioEngine.linkStartedSubject)`) vive ANCORA in `LiveView`
    /// e muore ANCORA con la schermata. `TD-follower-parte-cieco` NON è chiuso
    /// da questa mossa: serve il mandato successivo.
    /// ⚠️ MARCATURA A337 (09/09/2026) — LA MOSSA (b) E' FATTA: l'ascoltatore vive
    ///    qui, `attachDirectorPlay(audioEngine:)`, nel cassetto della stanza, e
    ///    muore con lei. Le tre righe qui sopra restano come storia: si marcano,
    ///    non si riscrivono. `TD-follower-parte-cieco` resta da collaudare su device.
    ///
    /// Il VINCOLO DI PROPAGAZIONE qui sopra vale identico per questo campo:
    /// `let` NON pubblicato — il contenitore continua a notificare solo la
    /// comparsa del runner. I figli osservano la `LiveSession` DIRETTAMENTE
    /// (`@ObservedObject`, passata esplicita al montaggio), MAI attraverso il
    /// contenitore.
    let liveSession = LiveSession()

    // === A386 · FASE B2A (2D) — LA PROPOSTA DI RIENTRA, per il velo (B2b) ===
    /// Ricalcolata una volta a ogni transizione della macchina del Follower — dopo l'azione sul
    /// runner, quando il motore pubblica stato e ragione insieme (`followerSync`, B2b-BIS) — e
    /// all'installazione del runner (`RientraProposal.propose`, coi numeri della stanza: indice,
    /// quante canzoni, scaletta finita). `.none` quando non c'è niente da proporre (D4) e da
    /// FUORI armato (la riga evidenziata è quella armata). Solo main. È un valore della stanza,
    /// non del runner: chi la legge osserva la stanza per QUESTO campo e basta (`LiveView`,
    /// `room.rientraProposal`).
    @Published private(set) var rientraProposal: RientraProposal = .none

    // === SOLO-G1-PEZZO-1-M1 · A394 (05/10/2026) — IL NOME DELLO SHOW E IL RICORDO DEI COLLEGATI ===
    /// Il nome dello show in corso, preso a `install` (lo passa `QLiveRootView` dalla `Setlist`
    /// scelta) e lasciato a `endShow`. Il runner non lo tiene (risolve solo le canzoni, A393 §4.2):
    /// lo tiene la stanza, come il resto della memoria dello show. `nil` = nessuno show. Solo main.
    @Published private(set) var showName: String? = nil
    /// A458 SEGUITO-1 (10/12/2026; mandato A458, par. 2.7; seguito 1, 2.2) — i numeri di riga del dettaglio dello show
    /// delle canzoni che suonano, nell'ordine del runner (`ShowResolution.playingRowNumbers`; l'elemento k e' il numero
    /// della k-esima canzone che suona): li calcola `QLiveRootView` una volta sola, all'apertura dello show, dagli stessi
    /// dati da cui nasce il runner, e non si ricalcolano (l'import puo' cambiare il catalogo a show aperto). Presi a
    /// `install`, lasciati a `endShow`, come `showName`. Li legge il player del Solo per «Untitled song N». [] = nessuno
    /// show. Solo main.
    @Published private(set) var songRowNumbers: [Int] = []
    /// «Visto collegato in questo show» per Link, Wi-Fi e MIDI (`ShowConnectionMemory`, Models/,
    /// col suo banco): azzerato a `install` e a `endShow`, alimentato dagli specchi del motore
    /// (`attachConnectionMemory`). Lo leggono le spie (`StatusLightsDecision`); in M1 nessuna vista.
    @Published private(set) var connectionMemory: ShowConnectionMemory = .none
    /// Guardia ESPLICITA della sottoscrizione — modello `directorPlaySubscribed`.
    private var connectionMemorySubscribed = false

    // === A429 (08/11/2026) — IL BIVIO A TRE VIE, nella stanza (mandato A429, par. 2.3, ultimo punto) ===
    /// Il bivio «SHOW STOPPED» e' aperto. Era `@State private var bivioAperto` di `QLiveRootView`: si sposta qui perche'
    /// la porta del pedale del player lo legga viva (il bivio copre il player fermo, e col bivio aperto il Play/Pause del
    /// pedale non fa niente). Gli stessi scrittori negli stessi momenti, tutti in `QLiveRootView`: lo alza solo
    /// `leavePlayer()` a `.stopped` per chi comanda il trasporto; lo abbassano la X, SHOW DETAILS, END SHOW e `navigate`
    /// verso una pagina che non e' il player. Solo main.
    @Published var bivioAperto = false

    // MARK: - A337 — L'ascolto del Play del Direttore vive nella STANZA

    /// ⟦A337⟧ (09/09/2026) — Cassetto delle iscrizioni della stanza. Fino a
    /// questo mandato il contenitore non aveva sottoscrizioni proprie (misura
    /// A336 §2.6). Vive quanto `QLiveSession`, cioe' quanto la stanza
    /// (`@StateObject` di `QLiveRootView`): all'uscita dalla stanza il `Set`
    /// muore e cancella la sottoscrizione. Nessun `AnyCancellable` manuale.
    private var cancellables = Set<AnyCancellable>()

    /// Guardia ESPLICITA della sottoscrizione — modello `beatTickSubscribed`
    /// (`SetlistRunner.swift`). ⛔ NON usare `cancellables.isEmpty` come
    /// guardia: e' fragile se domani il cassetto ospita altro.
    private var directorPlaySubscribed = false

    /// ⟦A337⟧ — TRASLOCO: l'ascolto del Play del Direttore era
    /// `.onReceive(audioEngine.linkStartedSubject)` in `LiveView`, legato alla
    /// vita della SCHERMATA (cartello A242 qui sopra, «LA MOSSA (b)»): col
    /// player chiuso moriva, il Play del Direttore avviava l'audio del Follower
    /// (`AudioEngine`, callback Link: `engine.start()` poi `send()`) e nessuno
    /// consegnava la struttura al motore — `TD-follower-parte-cieco-a-player-
    /// chiuso`. Da oggi l'ascolto vive QUI e muore con la STANZA.
    ///
    /// Il motore entra come PARAMETRO, idioma di `endShow(audioEngine:)`: la
    /// stanza non lo conserva. Chiamata idempotente: la guardia booleana la
    /// rende inerte dalla seconda volta in poi. Chiamante unico:
    /// `QLiveRootView`, closure `onStart` del dettaglio — sincrona, senza
    /// attese, come impone ⟦S5b⟧ `Cond (a)`.
    ///
    /// ⚠️ LA GUARDIA `session.playbackState != .playing` NON E' STATA
    ///    TRASLOCATA, ed e' una scelta misurata (referto A337, §2):
    ///    (1) la deduplica «una orchestrazione per Play» e' gia' garantita dal
    ///    gate del motore `_linkStartEmitInFlight`, alzato prima del `send()`
    ///    e abbassato nello stesso `main.async` che fa `isPlaying = true` —
    ///    senza buco; (2) a player chiuso quella guardia era INERTE (il mirror
    ///    di `$playbackState` vive in `LiveView`) e DANNOSA: da A242 la
    ///    sessione sopravvive al player, e un `.playing` stantio avrebbe
    ///    bloccato la ri-orchestrazione dopo uno stop/play del Direttore.
    ///    La sola condizione sotto cui orchestrare e' sbagliato e' «nessuno
    ///    show in stanza»: e' la guardia in `orchestrateDirectorPlay`.
    /// ⛔ Non basare mai questa guardia su «il motore sta suonando»: al
    ///    `send()` `engine.start()` e' gia' stato chiamato, ritornerebbe
    ///    sempre in anticipo.
    func attachDirectorPlay(audioEngine: AudioEngine) {
        guard !directorPlaySubscribed else { return }
        audioEngine.linkStartedSubject
            .sink { [weak self, weak audioEngine] _ in
                guard let self, let audioEngine else { return }
                self.orchestrateDirectorPlay(audioEngine: audioEngine)
            }
            .store(in: &cancellables)
        // A386 · FASE B2A (2D) — tre iscrizioni in più, stesse regole di vita del cassetto:
        //  · la macchina del Follower chiede al runner di armare (`armNext`, `rearmSame`);
        //  · il Direttore si è fermato a canzone in corso (D3/D7-bis): decide
        //    `DirectorSongCloseDecision.onStop` coi numeri del runner;
        //  · stato e ragione della macchina cambiano (insieme, B2b-BIS): si ricalcola la
        //    proposta di RIENTRA, una volta per transizione.
        audioEngine.followerRunnerActionSubject
            .sink { [weak self, weak audioEngine] action in
                guard let self, let audioEngine else { return }
                self.handleFollowerRunnerAction(action, audioEngine: audioEngine)
            }
            .store(in: &cancellables)
        audioEngine.directorStoppedSubject
            .sink { [weak self, weak audioEngine] falseStart in
                guard let self, let audioEngine else { return }
                self.handleDirectorStopped(falseStart: falseStart, audioEngine: audioEngine)
            }
            .store(in: &cancellables)
        audioEngine.$followerSync
            .sink { [weak self, weak audioEngine] sync in
                guard let self, let audioEngine else { return }
                // B2b-BIS: stato e ragione arrivano INSIEME, in un valore solo, una volta per
                // transizione e DOPO l'azione sul runner (`AudioEngine.followerApply`, su main).
                // Era `$followerSyncState.combineLatest($followerOutReason)`: due emissioni per
                // transizione, la prima con lo stato nuovo e la ragione vecchia, e una proposta
                // falsa nel log. Consegna sincrona, senza `receive(on:)`: il motore pubblica già
                // su main, e così la proposta è scritta prima che lo schermo legga lo stato nuovo.
                // Il valore viene dal soggetto (un `@Published` emette PRIMA di scrivere la
                // proprietà); il ruolo si legge dal motore, non cambia in quell'istante.
                // ⚠️ A386 · B2c — `followerSync` porta ora anche il segnale («sento il Direttore»,
                //    «Searching…», «band playing»): emette anche quando cambia solo quello, senza
                //    transizione. Qui si leggono stato e ragione e basta; la proposta ricalcolata
                //    con gli stessi ingressi è la stessa, e si scrive e si logga solo se cambia.
                self.refreshRientraProposal(state: sync.state, reason: sync.outReason,
                                            isFollower: audioEngine.followerDecision.isFollower)
            }
            .store(in: &cancellables)
        // A412 · DIRETTORE IN CRISI, PASSO 2 (18/10/2026) — due iscrizioni in più, stesse regole di vita del
        // cassetto:
        //  · il Direttore muto in canzone chiede al runner: la sezione d'arrivo del rientro (senza avvio), la
        //    canzone finita durante il silenzio (arma la successiva), il velo della stessa canzone (T6);
        //  · l'esito del tasto della fascia col Direttore muto, portato nella sessione
        //    (`LiveSession.directorSilence`, mandato §2.5): la fascia lo legge dalla sessione, non dal motore.
        //    Consegna sincrona, senza `receive(on:)`: il motore pubblica su main; il valore dal soggetto.
        audioEngine.directorRunnerActionSubject
            .sink { [weak self, weak audioEngine] action in
                guard let self, let audioEngine else { return }
                self.handleDirectorRunnerAction(action, audioEngine: audioEngine)
            }
            .store(in: &cancellables)
        audioEngine.$directorSilence
            .sink { [weak self] silence in
                guard let self, self.liveSession.directorSilence != silence else { return }
                self.liveSession.directorSilence = silence
                os_log("[Q-BEATS][DIR-TASTO] sessione - tasto:%{public}@",
                       log: .default, type: .default,
                       silence.map { $0.showsPlay ? "play" : "stop" } ?? "come-oggi")
            }
            .store(in: &cancellables)
        directorPlaySubscribed = true
        os_log("[Q-BEATS][A337] ascolto Play-Direttore ATTACCATO alla stanza - runner:%{public}@",
               log: .default, type: .default, runner == nil ? "nil" : "presente")
    }

    // MARK: - SOLO-G1-PEZZO-1-M1 · A394 — il ricordo dei collegati vive nella STANZA

    /// L'ascolto degli specchi del motore per il ricordo «visto collegato in questo show»: Link
    /// collegato, Wi-Fi collegato, MIDI collegato (`midiDeviceConnected`, secondo commit del ramo)
    /// e i due interruttori di Link (dell'utente e dell'app), che distinguono lo spegnimento fatto
    /// dall'app (`ShowConnectionMemory`). Il motore entra
    /// per parametro (idioma di `attachDirectorPlay`); gli specchi sono scritti su main, la consegna
    /// è sincrona, senza `receive(on:)`, e i valori si leggono dal soggetto (un `@Published` emette
    /// PRIMA di scrivere la proprietà). Idempotente: la guardia booleana la rende inerte dalla
    /// seconda volta; muore col cassetto della stanza.
    func attachConnectionMemory(audioEngine: AudioEngine) {
        guard !connectionMemorySubscribed else { return }
        Publishers.CombineLatest3(audioEngine.$linkIsConnected, audioEngine.$wifiConnected, audioEngine.$midiDeviceConnected)
            .combineLatest(audioEngine.$linkUserEnabled, audioEngine.$linkEnabled)
            .sink { [weak self] connected, user, app in
                guard let self else { return }
                let (link, wifi, midi) = connected
                self.noteConnections(linkConnected: link, wifiConnected: wifi, midiConnected: midi,
                                     linkUserEnabled: user, linkAppEnabled: app)
            }
            .store(in: &cancellables)
        connectionMemorySubscribed = true
        os_log("[Q-BEATS][SOLO-M1][RICORDO] ascolto dei collegati ATTACCATO alla stanza",
               log: .default, type: .default)
    }

    /// Un passo del ricordo (`ShowConnectionMemory.updated`): si scrive e si logga solo se cambia.
    /// SOLO-G1-PEZZO-1-M2 · A397 (06/10/2026) — il ricordo vale solo a SHOW APERTO (BOX5 V54, decisione 4):
    /// «show aperto» è il runner nello slot della stanza, lo stesso confine di `install` (lo slot si riempie
    /// in testa, prima della lettura di adesso) e di `endShow` (lo slot si svuota prima dell'azzeramento).
    /// Non lo specchio `_showOpenQ` del motore: vive su audioQueue e qui, su main, non si legge. A show chiuso
    /// ogni passo rende `.none`, quindi niente cambia e niente si logga: le righe [RICORDO] fra due show non
    /// mentono più. Lo spegnimento di Link fatto dall'UTENTE azzera ora il ricordo di Link come quello
    /// dell'app (decisione 3): la regola sta nel tipo puro, col suo banco.
    private func noteConnections(linkConnected: Bool, wifiConnected: Bool, midiConnected: Bool,
                                 linkUserEnabled: Bool, linkAppEnabled: Bool) {
        let next = connectionMemory.updated(linkConnected: linkConnected,
                                            wifiConnected: wifiConnected,
                                            midiConnected: midiConnected,
                                            linkUserEnabled: linkUserEnabled,
                                            linkAppEnabled: linkAppEnabled,
                                            showOpen: runner != nil)
        guard next != connectionMemory else { return }
        connectionMemory = next
        os_log("[Q-BEATS][SOLO-M1][RICORDO] visto link:%d wifi:%d midi:%d (collegati link:%d wifi:%d midi:%d - link utente:%d app:%d)",
               log: .default, type: .default,
               next.linkSeen ? 1 : 0, next.wifiSeen ? 1 : 0, next.midiSeen ? 1 : 0,
               linkConnected ? 1 : 0, wifiConnected ? 1 : 0, midiConnected ? 1 : 0,
               linkUserEnabled ? 1 : 0, linkAppEnabled ? 1 : 0)
    }

    /// ⟦A337⟧ — L'ORCHESTRAZIONE, copiata dal CODICE VIVO di `LiveView` (non
    /// dal suo cartello, che descriveva ancora due rami con `startSetlist`):
    /// TRE rami, A240 + A267-rev2. ⛔ I rami NON si unificano: con sezione 0 e
    /// `currentSection` irrisolvibile `startCurrentSong` porta a fineSetlist
    /// immediato e `startCurrentSection` al fallback 0/0 — divergono, e la
    /// decisione non e' di questo file. ⛔ `startSetlist` non si chiama: zero
    /// chiamanti dal 28/08.
    /// Legge `runner` e `liveSession` ALL'ATTO DI AGIRE, come `leavePlayer()`
    /// in `QLiveRootView`: non e' un'osservazione, il VINCOLO DI PROPAGAZIONE
    /// in testa a questo file non e' toccato.
    private func orchestrateDirectorPlay(audioEngine: AudioEngine) {
        let session = liveSession
        guard let runner else {
            os_log("[Q-BEATS][A337] Play-Direttore ricevuto - GUARDIA BLOCCA: runner nil (nessuno show in stanza) - sessione:%{public}@",
                   log: .default, type: .default, String(describing: session.playbackState))
            return
        }
        os_log("[Q-BEATS][A337] Play-Direttore ricevuto - GUARDIA PASSA: runner presente - sessione:%{public}@ songIdx:%d sectionIdx:%d",
               log: .default, type: .default,
               String(describing: session.playbackState), runner.currentSongIdx, runner.currentSectionIdx)
        let ramo: String
        if case .standby = session.playbackState {
            if runner.currentSectionIdx > 0 {
                ramo = "standby+sezione>0 -> startCurrentSection"
                runner.startCurrentSection(audioEngine: audioEngine, session: session)
            } else {
                ramo = "standby+sezione0 -> startCurrentSong"
                runner.startCurrentSong(audioEngine: audioEngine, session: session)
            }
        } else {
            ramo = "altrimenti -> startCurrentSection"
            runner.startCurrentSection(audioEngine: audioEngine, session: session)
        }
        let sezione = runner.currentSection
        os_log("[Q-BEATS][A337] ramo:%{public}@ - struttura: canzone:%{public}@ sezione:%{public}@ battute:%d bpb:%d",
               log: .default, type: .default, ramo,
               session.currentSongName, session.currentSectionName,
               Int(sezione?.repetitions ?? 0), Int(sezione?.beatsPerBar ?? 0))
    }

    // MARK: - A386 · FASE B2A (2D) — armare, chiudere, proporre

    /// ⚠️ B2b (A1, Mauro 25/09/2026) — `armFollowerAtStartShow` È USCITA: START SHOW sul Follower
    ///    non arma più la canzone 1, apre la lista d'ingresso («Join») e il tocco su una riga arma
    ///    con la porta di RIENTRA qui sotto — una porta sola per armarsi, con R1 lì e solo lì.

    /// Il tocco su una riga della scaletta — lista d'ingresso di START SHOW (A1) o RIENTRA (D4):
    /// l'UNICA porta per armarsi, con R1 lì e solo lì. B2b (decisione del referee): la macchina
    /// decide PRIMA, su audioQueue (`AudioEngine.followerArm`); se accetta, il motore scrive la
    /// misura della canzone scelta nello stesso passo e chiede al runner di armarla con l'azione
    /// `armSong` (`handleFollowerRunnerAction`, su main); se rifiuta o ignora, il runner e la
    /// misura non si toccano — la canzone toccata di un rifiuto la porta la ragione. Un indice
    /// fuori catalogo si rifiuta qui, prima del motore. Un tocco arma, non parte.
    func armRientra(songIdx: Int, audioEngine: AudioEngine) {
        guard let runner else {
            os_log("[Q-BEATS][2D][STANZA] RIENTRA senza runner - ignorato",
                   log: .default, type: .default)
            return
        }
        guard case .arm(_) = DirectorSongCloseDecision.armSong(index: songIdx, songCount: runner.songCount),
              let bpb = runner.firstBeatsPerBar(ofSongAt: songIdx) else {
            os_log("[Q-BEATS][2D][STANZA] tocco lista RIFIUTATO index:%d songs:%d - fuori catalogo",
                   log: .default, type: .error, songIdx, runner.songCount)
            return
        }
        // «join» dalla lista d'ingresso (ragione nulla o `reset`), «rejoin» da RIENTRA: la stessa
        // regola del velo (`FollowerVeilDecision.isEntry`), solo per la riga di log del tocco.
        let entry = FollowerVeilDecision.isEntry(reason: audioEngine.followerSync.outReason) ? "join" : "rejoin"
        // A435 (seguito 1 di A435, par. 3: P2-1) — col tempo della prima sezione della canzone scelta, accanto alla
        // misura: senza, dopo un RIENTRA il confronto del Play si farebbe col tempo di un'altra canzone.
        audioEngine.followerArm(songIdx: songIdx, songFirstBeatsPerBar: bpb,
                                songFirstBpm: runner.firstBpm(ofSongAt: songIdx), entry: entry)
    }

    /// Lo Stop del musicista sulla fascia DA SOLO (B2b: lo Stop a pressione, `HoldToStopButton`):
    /// il solo punto d'ingresso. La macchina chiude la canzone sul runner (`stopAndArmNext`).
    func followerMusicianStop(audioEngine: AudioEngine) {
        audioEngine.followerMusicianStop()
    }

    private func handleFollowerRunnerAction(_ action: FollowerRunnerAction, audioEngine: AudioEngine) {
        guard let runner else {
            os_log("[Q-BEATS][2D][STANZA] azione del Follower senza runner - ignorata",
                   log: .default, type: .default)
            return
        }
        switch action {
        case .armNext:
            runner.armNextSong(audioEngine: audioEngine, session: liveSession)
        case .rearmSame:
            runner.armSong(index: runner.currentSongIdx, session: liveSession)
        case .armSong(let songIdx):
            // B2b: l'armamento accettato dalla macchina; la misura l'ha già scritta il motore.
            runner.armSong(index: songIdx, session: liveSession)
        case .openSong:
            // A435 · SEGUITO 3 (seguito 3 di A435, par. 2) — il Play della band che non combacia, in IN SYNC: la canzone
            // armata si apre sul runner senza avvio. Sessione, schermo e motore non si toccano: resta il velo armato.
            runner.openArmedSongWithoutStart()
        }
        // B2b-BIS: qui la proposta NON si ricalcola più. Ogni azione arriva dal passo su main di
        // `AudioEngine.followerApply`, che subito dopo pubblica stato e ragione insieme
        // (`followerSync`): è lì, e solo lì, che la stanza la ricalcola — coi numeri del runner
        // appena avanzato. Ricalcolarla anche qui la calcolava con stato e ragione VECCHI (gli
        // specchi non erano ancora scritti) e la scriveva due volte per transizione.
    }

    /// A412 · DIRETTORE IN CRISI, PASSO 2 — le richieste del Direttore muto in canzone al runner
    /// (`DirectorRunnerAction`): la sezione d'arrivo del rientro (`moveToSection`, nessun avvio); la canzone
    /// finita durante il silenzio, con lo Stop di fine canzone già uscito (`armNextSong`, come a fine canzone
    /// propria); la sessione ferma da altri (T6: il velo della stessa canzone, `armSong`).
    private func handleDirectorRunnerAction(_ action: DirectorRunnerAction, audioEngine: AudioEngine) {
        guard let runner else {
            os_log("[Q-BEATS][DIR-RIENTRO] azione del Direttore senza runner - ignorata",
                   log: .default, type: .default)
            return
        }
        switch action {
        case .rejoin(let songIdx, let sectionIdx):
            runner.moveToSection(songIdx: songIdx, sectionIdx: sectionIdx, session: liveSession)
        case .songEndedArmNext:
            runner.armNextSong(audioEngine: audioEngine, session: liveSession)
        case .rearmSame:
            runner.armSong(index: runner.currentSongIdx, session: liveSession)
        }
    }

    /// D3 / D7-bis — il Direttore ha fermato: chiude la canzone (o riarma la stessa se falsa
    /// partenza), solo se la canzone era in corso. `songInProgress` = la sessione era
    /// `.playing`, `.countIn` o `.starting`: a fine canzone propria il runner ha già messo
    /// `.standby` PRIMA dello `stop()`, quindi qui non avanza una seconda volta (e
    /// `armNextSong` è comunque idempotente).
    /// A412 — e il Direttore muto in canzone (`liveSession.directorSilence`): la canzone è in corso anche
    /// a click fermo (mandato §2.4). Il motore manda questo avviso PRIMA di togliere il silenzio.
    private func handleDirectorStopped(falseStart: Bool, audioEngine: AudioEngine) {
        guard let runner else { return }
        var inProgress: Bool
        switch liveSession.playbackState {
        case .playing, .countIn, .starting:
            inProgress = true
        default:
            inProgress = false
        }
        if liveSession.directorSilence != nil {
            inProgress = true
        }
        let outcome = DirectorSongCloseDecision.onStop(role: audioEngine.currentLinkMode,
                                                       userLinkEnabled: audioEngine.linkUserEnabled,
                                                       songInProgress: inProgress,
                                                       falseStart: falseStart,
                                                       currentSongIdx: runner.currentSongIdx,
                                                       songCount: runner.songCount)
        os_log("[Q-BEATS][2D][DIRETTORE] stop - canzoneInCorso:%d falsaPartenza:%d songIdx:%d esito:%{public}@",
               log: .default, type: .default,
               inProgress ? 1 : 0, falseStart ? 1 : 0, runner.currentSongIdx, String(describing: outcome))
        switch outcome {
        case .closeAndArmNext, .closeAndFinishSetlist:
            runner.armNextSong(audioEngine: audioEngine, session: liveSession)
        case .rearmSame(let songIdx):
            runner.armSong(index: songIdx, session: liveSession)
        case .none:
            break
        }
    }

    /// B2b: la proposta nelle tre forme del foglio (`RientraProposal.Form`); da FUORI armato è
    /// `.none` (la riga evidenziata è quella armata, `FollowerSyncState.out(armed:)`); «dopo
    /// l'ultima canzone» = la sessione è `.fineSetlist`. Solo sul Follower: su chi comanda il
    /// trasporto (Direttore, Solo) la macchina non gira e la proposta non esiste — senza la
    /// guardia, a START SHOW la stanza proporrebbe la 1 anche lì (una riga di log senza senso).
    /// Log al cambio, con la forma.
    private func refreshRientraProposal(state: FollowerSyncState, reason: FollowerOutReason?, isFollower: Bool) {
        guard isFollower, case .out(let armed) = state, armed == nil, let runner else {
            if rientraProposal != .none { rientraProposal = .none }
            return
        }
        var afterLastSong = false
        if case .fineSetlist = liveSession.playbackState { afterLastSong = true }
        let proposal = RientraProposal.propose(reason: reason,
                                               currentSongIdx: runner.currentSongIdx,
                                               songCount: runner.songCount,
                                               afterLastSong: afterLastSong)
        if proposal != rientraProposal {
            rientraProposal = proposal
            os_log("[Q-BEATS][2D][STANZA] proposta RIENTRA songIdx:%{public}@ forma:%{public}@ ragione:%{public}@ dopoUltima:%d corrente:%d",
                   log: .default, type: .default,
                   proposal.songIdx.map { String($0) } ?? "nessuna", String(describing: proposal.form),
                   String(describing: reason), afterLastSong ? 1 : 0, runner.currentSongIdx)
        }
    }

    /// ⟦S5b⟧ — MUTATORE DELLO SLOT: la porta che ⟦S4R⟧ aveva lasciato mancante
    /// APPOSTA (:12-15). È il solo punto in cui il runner entra nella stanza.
    ///
    /// ⛔ SOSTITUISCE SEMPRE, ANCHE A SLOT PIENO — ed è una scelta, non una
    /// distrazione. Un `if runner == nil` qui riuserebbe il runner del PRIMO show
    /// quando la band ne apre un SECONDO nella stessa serata: partirebbe la
    /// scaletta sbagliata. L'assegnazione secca è l'unica forma che non sa
    /// sbagliare. Il vecchio runner perde qui il suo ultimo riferimento forte.
    ///
    /// ⛔ INSTALLA E BASTA: non avvia l'audio, non arma nulla, non tocca
    /// AudioEngine. Contratto `BOX5_QBEATS.md:331` (QL-SHOWS-07) e
    /// `BOX5_QBEATS.md:354` (§3): l'ingresso in uno show è SEMPRE arma + standby,
    /// il click parte al SECONDO tap. L'armamento vive in
    /// `SetlistRunner.primeDisplay(session:)`, che gira nell'`onAppear` del player.
    ///
    /// ⚠️ L'INVARIANTE DEL CHIAMANTE È LA SINCRONIA, non l'ordine (⟦S5b⟧ `Cond (a)`,
    /// come corretta dal referee): questa chiamata e la `navigate(to: .metronome)`
    /// che la segue devono stare nella STESSA closure e SENZA alcuna attesa in
    /// mezzo — niente `Task`, niente `async`, niente `asyncAfter`. SwiftUI non
    /// ridisegna fra due assegnazioni sincrone, quindi il ramo `else` del gate
    /// `if let runner` non può apparire. Basta un'attesa a spezzare la garanzia:
    /// lì il ramo `else` diventa visibile. L'ordine si rispetta comunque — costa
    /// nulla — ma non è lui a proteggere.
    ///
    /// ⚠️ CARTELLO ⟦PORTA-RIENTRO⟧ (28/08/2026) — LA CLAUSOLA «SOSTITUISCE SEMPRE,
    /// ANCHE A SLOT PIENO» (:87-91) È SUPERATA DALLA FIRMA B DI MAURO. Si marca e
    /// NON si riscrive: come descrizione di QUESTO metodo resta vera — continua
    /// ad assegnare e basta — ed è la storia di perché lo slot nacque con
    /// un'assegnazione secca.
    /// ⛔ COSA CAMBIA: il caso che quella clausola voleva coprire — «la band apre
    /// un SECONDO show nella stessa serata» — non passa più di qui. La decisione
    /// è salita al chiamante, cioè alla STANZA: `QLiveRootView` costruisce e
    /// installa SOLO a slot vuoto, e a slot pieno si riattacca senza toccare lo
    /// slot. Il secondo show ora esige `endShow()` prima, ed è la firma a dirlo.
    /// ⇒ A slot pieno questo metodo non è più raggiungibile dal prodotto.
    /// ⛔ Resta assegnazione secca DI PROPOSITO: un `guard runner == nil` qui
    ///   metterebbe la stessa decisione in due posti, e due posti divergono. Il
    ///   posto è uno solo, ed è la stanza.
    /// ⚠️ COSA NON CAMBIA: il prezzo dichiarato in :91 — «il vecchio runner perde
    ///   qui il suo ultimo riferimento forte» — è ancora esatto. È il meccanismo
    ///   con cui lo show vivo restava orfano al rientro, e non è stato tolto: è
    ///   stato reso irraggiungibile a monte.
    /// ⚠️ A386 · B2b (30/09/2026) — DUE COSE IN PIÙ, e il motore entra dalla firma (invariante 2 di
    ///    CLAUDE.md): (1) «show aperto» si alza QUI, dove il runner entra nello slot — è il dato
    ///    che dice al Direttore di ripetere il proprio stato (A2: solo a show aperto), e si
    ///    abbassa dove la sessione si chiude (`endShow`, e l'uscita dalla stanza in `AppRootView`),
    ///    non nei bottoni e non alla morte dell'oggetto; (2) la proposta di RIENTRA si ricalcola
    ///    col runner nuovo: alla riapertura di uno show nella stessa stanza la macchina non
    ///    cambia (è già FUORI da `reset`), e senza questo la lista d'ingresso non proporrebbe la 1.
    ///    «Installa e basta» resta vero per l'audio: non avvia, non arma.
    func install(_ newRunner: SetlistRunner, showName: String, songRowNumbers: [Int], audioEngine: AudioEngine) {
        runner = newRunner
        // A462 (mandato A462, par. 2.6) — il segno «show aperto» per chi sta fuori dalla stanza (`QLiveShowPresence`, in
        // fondo a questo file): si alza qui, dove il runner entra nello slot. Solo il segno: nessuna scrittura nella
        // macchina a stati.
        QLiveShowPresence.shared.showOpened(in: self)
        // SOLO-G1-PEZZO-1-M1 · A394 — lo show ha un nome e un ricordo nuovo dei collegati. Il ricordo
        // riparte da zero, prende subito la lettura di adesso (gli specchi del motore, su main) e poi
        // segue gli specchi finché la stanza vive (iscrizione idempotente: al secondo show nella
        // stessa stanza l'ascolto c'è già, e la lettura di adesso è ciò che lo rimette in pari).
        self.showName = showName
        // A458 SEGUITO-1 (seguito 1, 2.2) — i numeri del player, accanto al nome dello show.
        self.songRowNumbers = songRowNumbers
        connectionMemory = .none
        os_log("[Q-BEATS][SOLO-M1][STANZA] show installato nome:%{public}@ - ricordo azzerato",
               log: .default, type: .default, showName)
        noteConnections(linkConnected: audioEngine.linkIsConnected,
                        wifiConnected: audioEngine.wifiConnected,
                        midiConnected: audioEngine.midiDeviceConnected,
                        linkUserEnabled: audioEngine.linkUserEnabled,
                        linkAppEnabled: audioEngine.linkEnabled)
        attachConnectionMemory(audioEngine: audioEngine)
        audioEngine.setShowOpen(true, origin: "install")
        refreshRientraProposal(state: audioEngine.followerSync.state, reason: audioEngine.followerSync.outReason,
                               isFollower: audioEngine.followerDecision.isFollower)
    }

    /// ⟦PORTA-RIENTRO⟧ ② — IL SECONDO MUTATORE: lo slot si SVUOTA.
    ///
    /// **[M] Prima di oggi non esisteva UNA SOLA istruzione, in tutto il
    /// prodotto, che riportasse `runner` a `nil`** — misurato per enumerazione:
    /// `install` era l'unico scrittore, e assegnava sempre un valore non-nil. È
    /// il difetto che CD ha chiamato «il bit *show aperto* non si spegne mai»
    /// (politica del rientro, §1b): dentro la stanza, dopo il primo Start, quel
    /// bit diceva **sì per sempre**.
    ///
    /// ⛔ NON È UN BOTTONE, ED È IL PUNTO. Si chiama DOVE LA SESSIONE SI CHIUDE,
    /// non dentro il gesto che la chiude. Appendere lo spegnimento al bottone di
    /// END SHOW significherebbe che il SECONDO innesco di END SHOW nasce già
    /// dimenticandolo — ed è testuale in CD: «se lo si attacca al bottone, il
    /// secondo innesco lo dimentica».
    ///
    /// DUE EFFETTI, e il secondo non è un di più:
    ///  1. lo slot torna vuoto ⇒ la porta ricomincia a COSTRUIRE, e la band può
    ///     aprire il secondo show della serata. Senza questo, il gate della
    ///     porta da solo incatenerebbe la stanza al primo show — ed è la ragione
    ///     per cui ① e ② sono indivisibili per firma.
    ///  2. `liveSession.playbackState` torna a `.stopped`. ⛔ Senza (2) la (1) è
    ///     una trappola: da A242 la sessione SOPRAVVIVE alla schermata, e uno
    ///     stato `.fineSetlist` rimasto addosso farebbe aprire lo show NUOVO
    ///     direttamente sulla schermata di END SHOW (`LiveView.swift:149`),
    ///     perché `primeDisplay` arma lo standby SOLO da `.stopped`
    ///     (`SetlistRunner.swift:361`). ⚠️ La riga NON è nuova e non è una
    ///     decisione mia: è la stessa che viveva dentro la closure del bottone
    ///     in `LiveView`, con la sua motivazione già scritta lì — qui è
    ///     SPOSTATA, perché è al chiudersi della sessione che appartiene.
    ///
    /// ⛔ NON azzera i tredici campi di show della `liveSession`: non è chiesto,
    ///    e cosa lo schermo legge al rientro è materia della FIRMA A (le sedici
    ///    voci), che non è questo mandato. Qui si chiude la sessione, non si
    ///    pulisce la vetrina.
    /// ⚠️ CARTELLO A253 (29/08/2026) — TERZO EFFETTO: LO STOP DEL MOTORE, e la
    /// firma cambia APPOSTA. L'etichetta di CD promette «this will stop other
    /// devices too» (fogli 27/08 R4 e 29/08 §B): chiudere lo show DEVE fermare
    /// il click, o l'etichetta mente — la categoria che il §D del rev3 esiste
    /// per vietare. Fino ad A253 questo metodo non chiamava nessuno stop.
    ///
    /// ⛔ LO STOP STA QUI E NON NEI BOTTONI, per la stessa ragione di :139-143:
    ///    ogni innesco di END SHOW passa di qui. E il motore entra come
    ///    PARAMETRO — idioma di casa: `SetlistRunner` lo riceve per parametro e
    ///    non lo conserva (`startSetlist(audioEngine:session:)`) — così
    ///    l'obbligo è strutturale: il prossimo innesco non può nascere senza,
    ///    non compila.
    ///
    /// ✅ A MOTORE GIÀ FERMO LA CHIAMATA È INERTE, misurato a fonte:
    ///    `stopSync()` esce al `guard self.isRunning` (`AudioEngine.swift:1694`)
    ///    PRIMA di `link_engine_stop` (`:1701`) ⇒ nessun evento alla band. È ciò
    ///    che rende lo stop INCONDIZIONATO qui: sul ramo `.fineSetlist` (motore
    ///    già fermato dal runner, `SetlistRunner.swift:466`) non fa nulla.
    /// ⚠️ A412 (18/10/2026) — UNA ECCEZIONE, VOLUTA: col Direttore muto in canzone (il click fermo da una
    ///    crisi, la canzone aperta) il motore è fermo ma lo Stop NON è inerte: `stopSync` manda lo Stop a Link
    ///    prima del `guard` e la canzone si chiude (mandato «DIRETTORE-IN-CRISI-PASSO-2», §2.4: END SHOW
    ///    durante il silenzio ferma la band, come dice l'etichetta). Sul ramo `.fineSetlist` resta inerte: lì il
    ///    silenzio è già finito.
    ///
    /// ⚠️ ORDINE: lo stop PRIMA di svuotare lo slot — prima si zittisce la
    ///    stanza, poi si chiude la sessione.
    ///
    /// ⚠️ CORREZIONE A254 (29/08/2026) — LA FRASE CHE SEGUIVA QUI ERA VERA MA
    ///    INDICAVA LA PROTEZIONE SBAGLIATA. `stop()` dispatcha `.stopped`
    ///    SUL MOTORE (`AudioEngine.playbackState`, un `@Published` diverso da
    ///    quello di questa sessione) async su main SENZA CONDIZIONE —
    ///    `AudioEngine.swift:1100-1101` sta FUORI dal `guard self.isRunning`
    ///    di `stopSync()` (:1694): parte a OGNI `stop()`, motore già fermo
    ///    compreso. Quella scrittura può arrivare TARDI: se nel frattempo si
    ///    è aperto un secondo show e `primeDisplay` ha già armato
    ///    `liveSession.playbackState = .standby`, un `.stopped` dell'ENGINE
    ///    in ritardo la scavalcherebbe. La scrittura sincrona di questo
    ///    metodo non protegge da questo: è un evento successivo, indipendente,
    ///    su un campo diverso.
    ///
    ///    CIÒ CHE LO IMPEDISCE è la GUARDIA in `LiveView.swift:461-466`
    ///    (`case .standby, .fineSetlist: return`, dentro
    ///    `.onReceive(audioEngine.$playbackState)`) — non un ordine scritto
    ///    qui. Quella stessa guardia è dichiarata (`LiveView.swift:442-460`)
    ///    come ciò che tiene in piedi l'ARMAMENTO D'INGRESSO DI ⟦S5b⟧, e
    ///    `:459-460` avverte già, da PRIMA di A253, che togliere `.standby`
    ///    da quella lista «romperebbe ⟦S5b⟧ senza toccarne una riga». A253
    ///    non crea questa dipendenza: la EREDITA — e senza questa riga
    ///    restava una protezione che nessuno sapeva di dover difendere.
    ///    (Righe citate sul file DOPO A253.)
    func endShow(audioEngine: AudioEngine) {
        audioEngine.stop()
        runner = nil
        // A462 (mandato A462, par. 2.6) — il segno «show aperto» si abbassa qui, dove lo slot si svuota.
        QLiveShowPresence.shared.showClosed(in: self)
        // SOLO-G1-PEZZO-1-M1 · A394 — lo show finisce: via il nome e il ricordo dei collegati.
        os_log("[Q-BEATS][SOLO-M1][STANZA] show chiuso nome:%{public}@ - ricordo azzerato",
               log: .default, type: .default, showName ?? "nil")
        showName = nil
        // A458 SEGUITO-1 (seguito 1, 2.2) — via i numeri del player, col nome dello show.
        songRowNumbers = []
        connectionMemory = .none
        // A386 · B2b (A2) — lo show si chiude QUI: il Direttore smette di ripetere il proprio stato
        // e, allo scadere della soglia, i Follower vanno FUORI (foglio 2D-QUATER, L5).
        audioEngine.setShowOpen(false, origin: "end-show")
        liveSession.playbackState = .stopped
        // A412 — lo show chiuso non ha silenzio del Direttore: il tasto torna com'è oggi anche se lo specchio del
        // motore arriva dopo (lo Stop qui sopra lo toglie, con un `main.async`).
        liveSession.directorSilence = nil
        // A386 · FASE B2A (2D) — END SHOW chiude lo show: la macchina del Follower si azzera
        // (`reset`, Q12), dopo lo stop e a slot già vuoto.
        audioEngine.followerReset(reason: "end-show")
    }
}

/// A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026; mandato A462, par. 2.6) — «uno show e' aperto in Q-Live», in sola
/// lettura per chi sta fuori dalla stanza: lo legge `QBeatsApp.onOpenURL`, che la stanza (`roomSession.runner`) non la
/// vede. Nel modo di `ImportSheetPresence` (QBeatsApp.swift): un oggetto solo, scritto negli stessi punti in cui oggi lo
/// show si apre e si chiude, `QLiveSession.install` e `QLiveSession.endShow`. Non tiene una copia dello stato: tiene la
/// stanza che ha aperto lo show, senza trattenerla in vita (`weak`), e risponde leggendo il suo runner. Cosi' il terzo
/// punto in cui uno show si chiude, l'uscita da Q-Live senza END SHOW (UI/AppRootView.swift: la stanza muore col cambio
/// di schermata), non ha bisogno di una scrittura: una stanza che non c'e' piu' non ha uno show aperto. Chi legge
/// aggiunge un secondo segno, la schermata (`ExternalFileDecision.block`: fuori da Q-Live nessuno show e' aperto), perche'
/// che SwiftUI rilasci la stanza subito al cambio di schermata e' non misurato. Solo sul filo principale.
@MainActor
final class QLiveShowPresence {
    static let shared = QLiveShowPresence()

    private weak var room: QLiveSession?

    private init() {}

    /// Vero se la stanza che ha aperto lo show e' viva e ha ancora il runner nello slot.
    var isShowOpen: Bool {
        room?.runner != nil
    }

    func showOpened(in room: QLiveSession) {
        self.room = room
        os_log("[Q-BEATS][SHOW-APERTO] segno alzato (install)", log: .default, type: .default)
    }

    func showClosed(in room: QLiveSession) {
        guard self.room === room else { return }
        self.room = nil
        os_log("[Q-BEATS][SHOW-APERTO] segno abbassato (end-show)", log: .default, type: .default)
    }
}
