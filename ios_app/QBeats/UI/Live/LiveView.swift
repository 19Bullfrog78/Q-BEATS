import SwiftUI
import os

struct LiveView: View {
    @EnvironmentObject var audioEngine: AudioEngine
    @EnvironmentObject var runner: SetlistRunner
    /// Nodo A — seam di RITORNO fornito dal presenter (AppRootView →
    /// QLiveRootView, gate .metronome — back INTERNO, non uscita-stanza). Ai 2 leaf:
    /// LiveHeaderView (back) e WaitingForDirectorView (CANCEL).
    /// ⚠️ MARCATURA A360 (16/09/2026) — il leaf è UNO: `WaitingForDirectorView` (e il suo
    ///    CANCEL) è uscita dal codice. Resta `LiveHeaderView` (back).
    let onExit: () -> Void
    /// ⟦PORTA-RIENTRO⟧ ② — seam di FINE SHOW, distinto da `onExit`.
    ///
    /// ⚠️ PERCHÉ NON BASTAVA `onExit`: fino a oggi END SHOW lo riusava — il
    /// commento del ramo `.fineSetlist` più sotto lo chiama «TERZO inoltro dello
    /// stesso seam» — e con un canale solo il presentatore non può distinguere
    /// «me ne vado dal player» da «lo show è finito». Sono due fatti diversi e ora
    /// hanno due fili diversi: il primo lascia lo show vivo in stanza, il secondo
    /// lo chiude.
    ///
    /// ⛔ QUESTA VISTA NON SVUOTA NULLA e non deve: non possiede lo slot, non sa
    ///    che esiste, e lo spegnimento non va appeso al gesto. Qui si SEGNALA il
    ///    fatto; chi lo raccoglie è la stanza (`QLiveRootView.endShowAndLeave()`),
    ///    che è anche l'unica a poterlo fare.
    let onEndShow: () -> Void
    // ⚠️ A242 — era `@StateObject private var session = LiveSession()`: la
    //    sessione nasceva e MORIVA con questa vista, e con lei i sedici campi
    //    (censimento A229). Ora la possiede la STANZA (`QLiveSession.liveSession`,
    //    cartello A242 lì) e questa vista la OSSERVA soltanto. ⛔ Nessun
    //    default: ogni sito di montaggio dichiara quale sessione passa.
    @ObservedObject var session: LiveSession
    // ⚠️ RISCRITTO A429, c'era «per DUE cose e basta»: per tre; la terza è il bivio (`room.bivioAperto`), che la porta
    // del pedale legge viva (`pedalScreen`, in fondo). Il resto del cartello vale com'è.
    // A386 · B2b (30/09/2026) — LA STANZA, per DUE cose e basta: la proposta di RIENTRA
    // (`rientraProposal`, un `@Published` della stanza — «chi la legge osserva la stanza per
    // QUESTO campo e basta», referto B2A §8) e le due porte del Follower (`armRientra`,
    // `followerMusicianStop`). ⛔ Il runner NON si legge attraverso di lei: arriva dal gate di
    // `QLiveRootView` come `@EnvironmentObject`, qui sopra (VINCOLO DI PROPAGAZIONE,
    // `QLiveSession.swift:26-38`). Osservarla per la sua apparizione/scomparsa del runner è
    // l'unico altro segnale che sa dare, e qui non serve.
    @ObservedObject var room: QLiveSession
    // L1.b — Tick di riferimento per il bar counter relativo alla sezione corrente.
    // beatTickCounter di AudioEngine cresce monotono dalla partenza; per resettare
    // il display "Battuta X di Y" ad ogni cambio sezione manteniamo qui in Layer 3
    // il primo tick della sezione corrente, e calcoliamo `currentBar` come tick relativo.
    @State private var sectionStartTick: Int = 1
    @State private var pendingSectionStart: Bool = false
    // ⟦DISPLAY-FIRMA-A⟧ A5+C1 (28-29/08) — L'ANCORA HA UN CICLO DI VITA, non solo
    // un valore. `sectionStartTick` da solo non distingue «ancora conquistata» da
    // «valore di init mai ancorato»: al RIENTRO su uno show che suona, il tick
    // handler calcolava comunque col valore di init (1) — o peggio, con una
    // FALSA ancora (vedi `lastSeenSectionIdx` sotto) — e il contatore ripartiva
    // da capo nella sezione. È il disallineamento visto sul device il 29/08.
    // ⇒ Finché l'ancora non è CONQUISTATA (avvio fresco tickN==1, o primo tick
    //   dopo un VERO cambio di sezione), contatore e LED restano SPENTI:
    //   0 = trattini/nessun LED, la semantica che `beatActive` dichiara già
    //   («0 = nessuno», LiveSession.swift:27). Verdetto CD firmato 28/08:
    //   «trattini finché la sezione non cambia, poi i numeri veri».
    // ⛔ Il motore NON pubblica una posizione dentro la sezione (misurato:
    //   `beatTickSubject` porta un contatore monotono dalla partenza,
    //   `currentBeat` è timeline assoluta Link/MIDI) ⇒ NON esiste una fonte da
    //   cui «leggere» la battuta al rientro. Spento non è prudenza: è l'unica
    //   resa onesta.
    @State private var barAnchorValid: Bool = false
    // ⟦DISPLAY-FIRMA-A⟧ — FILTRO DELLA FALSA ANCORA. `runner.$currentSectionIdx`
    // emette il valore corrente ALLA SOTTOSCRIZIONE (fatto sorgentato: vedi ⓘ
    // Apple-doc più sotto, :~326-331): al montaggio quell'emissione armava
    // `pendingSectionStart` e il PRIMO tick del rientro diventava l'ancora —
    // falsa: currentBar=1 col motore a metà sezione. Qui si ricorda l'ultimo
    // indice VISTO e si arma solo su un CAMBIO reale.
    @State private var lastSeenSectionIdx: Int? = nil
    // ⟦DISPLAY-FIRMA-A⟧ A7+C3 — FILTRO DELL'EMISSIONE INIZIALE dei mirror motore.
    // Stessa radice: al subscribe i @Published del motore emettono il valore
    // CORRENTE, che al rientro è stantio rispetto alla posizione (il runner può
    // essere avanzato mentre la vista era smontata) e sovrascriveva ciò che
    // `primeDisplay` aveva appena ricalcolato dalla sezione — il 140 e il 3/4
    // del video del 28/08. Si scarta la SOLA emissione di sottoscrizione; ogni
    // cambio successivo passa identico a prima.
    // ⛔ NON si è usata la guardia `audioEngine.isPlaying` (pattern TD#38),
    //   e la ragione è misurata: `setBPM` pubblica `currentBPM` A MOTORE FERMO
    //   nel cambio canzone (prepare gira PRIMA di start) — quella guardia
    //   avrebbe mangiato il BPM della canzone nuova.
    @State private var bpmMirrorPrimed: Bool = false
    @State private var bpbMirrorPrimed: Bool = false
    @State private var repsMirrorPrimed: Bool = false
    // P2 — Finestra "fade post-sezione naturale": acceso fra l'autostop L1.a e
    // lo spegnimento sincronizzato di segmento+LED, durata = un beat al BPM corrente.
    @State private var sectionHold: Bool = false
    // SOLO-G1-PEZZO-1-M2 · A397 (06/10/2026) — il lampo della spia MIDI (punto 98: lo spegnimento breve del pallino
    // quando il pedale fa fare davvero qualcosa; il segnale è `midiActionLampSubject` di M1, già sul main, e il
    // gettone scarta la riaccensione di un lampo superato da uno nuovo), la causa dell'ultimo cambio del pannello
    // del mixer (per la riga di log: i gesti della fascia di Direttore e Follower vivono in `TransportView`, che non
    // cambia, e qui se ne vede solo l'effetto), e se l'area di K è già stata scritta nel log.
    @State private var midiLampOff: Bool = false
    @State private var midiLampToken: Int = 0
    // SOLO-G1-PEZZO-1-M3 · A398 (07/10/2026) — LE CAUSE DEL REGISTRO DEL MIXER SONO QUELLE VERE (`MixerCause`, Models/):
    //    ogni apertura e chiusura passa da `openMixer`/`closeMixer` e nomina la sua causa; se una riga arrivasse senza
    //    causa si scrive «sconosciuta», nessuna causa di riserva (decisione g del cancello A397: «montaggio» restava
    //    impostata e nominava la prima apertura col dito; il tocco sul pannello si registrava «gesto-fascia»).
    @State private var mixerCause: String = MixerCause.unknown.rawValue
    @State private var soloAreaLogged: Bool = false
    // SOLO-G1-PEZZO-1-M3 · A398 — se la riga dei caratteri del pezzo del testo è già stata scritta nel log.
    @State private var soloFontsLogged: Bool = false
    // A429 (08/11/2026) — il gettone della porta del pedale del player (`AudioEngine.openPedalDoor`); ⚠️ RISCRITTO A429 ·
    // SEGUITO 3, c'era «`nil` = chiusa.»: `nil` = chiusa da questa vista; a un cambio di pagina della stanza la porta si
    // chiude anche col gettone ancora qui (`AudioEngine.closeAllPedalDoors`), e la `closePedalDoor` di dopo non trova niente.
    @State private var pedalDoorToken: Int? = nil

    // MARK: - Mirror UI per cambi sezione SEAMLESS (TD #38(a) + #40 fix, 17/05/2026)
    //
    // I @Published `audioEngine.beatsPerBar`, `currentAccentPattern`,
    // `currentSectionRepetitions` vengono dispatchati su main dal ramo
    // SEAMLESS di `scheduleNextBuffer` (step h) durante l'ULTIMO beat della
    // sezione precedente — 1 beat PRIMA del cambio audio effettivo (atomic
    // exchange DSP al downbeat nuova sezione).
    //
    // Senza buffering, la UI vedeva il nuovo BPB / accent / total subito al
    // beat finale sezione precedente, causando 3 sintomi:
    //   - TD #38(a) Sez 5/4 ultimo slot MetSlotStripView non illuminato
    //   - TD #40 flash microbar al cambio sezione (cambio BPM, BPB invariato)
    //   - TD #41 risolto separatamente in SetlistRunner via beatTickSubject
    //
    // Strategia: mirror @State (`display*`) usati dal body. Su arrivo @Published,
    // se `audioEngine.isPlaying == true` siamo in finestra SEAMLESS → bufferizza
    // in `pending*`. Altrimenti (setup, post-Stop, Q-Stage→LiveView return)
    // applica subito al mirror. Il handler `beatTickSubject` applica i pending
    // al primo tick post-arrivo (= primo beat nuova sezione audio).
    @State private var displayBpb: UInt32 = 4
    @State private var displayAccentPattern: [UInt8] = [2, 1, 1, 1]
    @State private var pendingBpb: UInt32? = nil
    @State private var pendingAccentPattern: [UInt8]? = nil
    @State private var pendingReps: Int? = nil

    // MARK: - Computed UI helpers

    /// Badge HEAD CD-Q1=B (libro mastro v14, 27/05/2026) propagato a
    /// `LiveHeaderView`. Nil se Link disabilitato (nessun badge visibile —
    /// coerente con i LED di connessione che pure scompaiono quando
    /// `linkIsConnected == false`).
    ///
    /// `audioEngine.currentLinkMode` è il mirror `@Published` su AudioEngine
    /// (Q-D1 ratificato libro mastro v15: AppSettings è `struct`, non
    /// `ObservableObject` → mirror obbligatorio; nome `currentLinkMode`
    /// invece di `linkMode` per evitare collisione del backing field
    /// sintetizzato `_linkMode: Published<...>` con `_linkMode: LinkMode`
    /// audio-queue privato — CI failure run 26581236612). SwiftUI
    /// ri-renderizza LiveView quando `currentLinkMode` o `linkEnabled`
    /// cambiano → questa computed viene ricalcolata automaticamente.
    ///
    /// Caveat R3-α: in Fase 6-7 implementiamo solo il badge HEAD
    /// (Bug 2.a). Il counter offset "bar 2 di N" (Bug 2.b) è rimandato a
    /// Fase 6-7-bis.
    private var linkRoleBadge: String? {
        // A411 · SOLO-INERTE — la visibilità passa dalla regola delle facce del Solo
        // (`SoloInertDecision.roleBadgeVisible`): per Direttore e Follower è lo specchio
        // `linkEnabled` di sempre; nel Solo mai (e la testata col badge nel Solo non si disegna).
        guard SoloInertDecision.roleBadgeVisible(role: audioEngine.currentLinkMode,
                                                 userLinkEnabled: audioEngine.linkUserEnabled,
                                                 linkActive: audioEngine.linkEnabled) else { return nil }
        // A360 — la PAROLA «FOLLOWER» la decide la regola (`FollowerDecision`: ruolo E Link
        // acceso dall'utente), come la fascia e il velo; la VISIBILITÀ del badge resta
        // quella di sempre (`linkEnabled`, la veste) per Direttore e Follower. Un ruolo Follower
        // con Link spento dall'utente si comporta da Solo e si chiamava SOLO.
        // ⚠️ A411 — i due «SOLO» qui sotto non escono più: nel Solo la guardia sopra rende `nil`.
        if audioEngine.followerDecision.isFollower { return "FOLLOWER" }
        switch audioEngine.currentLinkMode {
        case .direttore:     return "DIRECTOR"
        case .collaborativa: return "SOLO"   // A360: Follower senza Link dell'utente = Solo
        case .standalone:    return "SOLO"   // naming Decisione 2 CD; fino ad A410 visibile se linkEnabled
        }
    }

    var body: some View {
        GeometryReader { geo in
            // TD #23 (17/05/2026) — scaleFactor responsive iPad v1.
            // Baseline 390pt = larghezza geo.size.width reale su iPhone 13
            // portrait, misurata empiricamente con log Fase 1 (commit adfcc39):
            //   "[QBEATS][ScaleFactor] geo.size.width = 390.000000".
            // Su iPad Mini (~744pt) scaleFactor ≈ 1.91; su iPad Pro 12.9"
            // (~1024pt portrait) ≈ 2.63. Tutti i 24 callsite font in UI/Live/
            // moltiplicano la loro pt size per scaleFactor. Spacing/padding
            // restano pt assoluti per non destabilizzare il layout esistente.
            // Unica fonte di verità: ricalcolato qui, propagato come parametro
            // CGFloat a tutti i sub-view che ne hanno bisogno.
            let scaleFactor: CGFloat = geo.size.width / 390
            // SOLO-G1-PEZZO-1-M2 · A397 (06/10/2026) — LA COMPOSIZIONE LA SCEGLIE LA REGOLA DEL RUOLO (A393 §12.2):
            //    il Solo di `PlayerRoleDecision` (M1) vede K (`SoloPlayerView`, foglio Solo REV18; misure di K in
            //    moto dalla REV9), Direttore e Follower il player di oggi. Un solo `LiveView`: specchi del motore,
            //    ancora del battito, veli e tocchi restano qui, una volta. La geometria di K (`SoloPlayerGeometry`,
            //    decisione D4: cornice 390 x 766, fattore unico, centrata) si calcola dall'area utile che vede questo
            //    `GeometryReader`; il fattore entra nelle misure come parametro, non come trasformazione.
            let playerRole = PlayerRoleDecision.playerRole(role: audioEngine.currentLinkMode,
                                                           userLinkEnabled: audioEngine.linkUserEnabled)
            let isSolo = playerRole == .solo
            let soloGeometry = SoloPlayerGeometry(usableWidth: Double(geo.size.width),
                                                  usableHeight: Double(geo.size.height))
            // Le spie (M1: `StatusLightsDecision` sugli specchi del motore e sul ricordo della stanza, osservata qui
            // per `connectionMemory`) e le facce della console (`SoloConsoleDecision`: `isPlaying` è l'ingresso
            // dell'azione del tasto centrale, D5; la base nel player non suona, A387 §2.2, quindi
            // `backtrackPlaying: false` con lo stesso motivo del lampo di M1).
            // A411 · SOLO-INERTE — il Solo passa alla regola della spia la levetta spenta
            // (`SoloInertDecision.statusLightsUserLinkEnabled`): la riga di stato del player del Solo non mostra né la
            // spia «Link» né la striscia «Link lost», come a Link spento. Direttore e Follower passano la levetta com'è.
            let statusLights = StatusLightsDecision.lights(linkUserEnabled: SoloInertDecision.statusLightsUserLinkEnabled(
                                                               role: audioEngine.currentLinkMode,
                                                               userLinkEnabled: audioEngine.linkUserEnabled),
                                                           linkConnected: audioEngine.linkIsConnected,
                                                           wifiConnected: audioEngine.wifiConnected,
                                                           midiConnected: audioEngine.midiDeviceConnected,
                                                           memory: room.connectionMemory)
            // A429 — le stesse facce, da `liveConsoleFaces()` (le legge anche la porta del pedale).
            let consoleFaces = liveConsoleFaces()
            // A386 · B2b (30/09/2026) — IL VELO DEL FOLLOWER: una decisione sola
            //    (`FollowerVeilDecision`, Models/, testata), letta qui dal motore (stato,
            //    ragione, segnale, Start Stop Sync, sessione Link in moto), dalla stanza (la
            //    proposta) e dal runner (la scaletta). Sul Follower FUORI — Join, Out, Ready —
            //    il player mostra la faccia del foglio CD 2D-QUATER (`FollowerOutView`) QUALUNQUE
            //    sia lo stato della sessione dietro, `.fineSetlist` compreso (L5); IN SYNC fermo
            //    è il velo di sempre con lo slot E (L1); in moto la fascia, grigia IN SYNC e
            //    ambra DA SOLO (L3, `TransportView`). `nil` a chi comanda il trasporto.
            //    Sta QUI, un livello sopra lo `ZStack`, perché la leggono sia il contenuto sia i
            //    modificatori di strumentazione in coda allo `ZStack` (stesso ambito).
            let followerVeil = followerVeilDecision()
            let followerOutFace: Bool = {
                guard let face = followerVeil?.face else { return false }
                return face == .join || face == .out || face == .ready
            }()
            ZStack {
                // SOLO-G1-PEZZO-1-M2 · A397 — nel Solo il fondo del foglio (`--bg`), anche fuori dalla cornice (D4).
                (isSolo ? QLiveSolo.background : Color(hex: "#0e0e10")).ignoresSafeArea(.all)

                let isStandby: Bool = {
                    if case .standby = session.playbackState { return true }
                    return false
                }()

                // A355 (15/09/2026) — L'ALTEZZA DELLA TESTATA È UNA: la usa la testata,
                // e la usa il velo per fermarsi sotto di lei (decisione 13, BOX5
                // «MODELLO DI SESSIONE Q-LIVE» §1).
                let headerHeight = geo.size.height * 0.08
                // A355 — in attesa il corpo scende al 10% come prima; la testata riceve
                // lo stesso valore e lo applica SOLO al centro e ai LED: freccia e muto
                // restano pieni e toccabili (`LiveHeaderView.contentOpacity`).
                // B2b — la stessa testata al 10% sopra la faccia FUORI del Follower (`.qb-hd.v`).
                let standbyOpacity: Double = (isStandby || followerOutFace) ? 0.10 : 1.0

                if isSolo {
                    // SOLO-G1-PEZZO-1-M2 · A397 — LO SCHERMO K DEL SOLO (foglio Solo REV18; misure di K in moto dalla
                    //    REV9): testata, riga di stato, spie, battuta e BPM, barra delle battute, sezione, Next, barra
                    //    della canzone, console B. Sotto il velo di oggi (fino a M3) la composizione si attenua con
                    //    `standbyOpacity` e il velo prende i tocchi, come la composizione vecchia; a `.stopped` è K
                    //    fermo col Play (provvisorio fino a M3). Le azioni della console sono quelle di oggi della
                    //    fascia di chi comanda (`consoleKeyTouched`); freccia e muto quelle della testata. Le battute
                    //    delle sezioni per la barra della canzone si leggono dal runner in sola lettura (`currentSong`).
                    //    Via, solo qui: frecce di sezione, Loop, EMERG, maniglia e trascinamenti del mixer (BOX5 V54,
                    //    decisione 5; LIBRO 2026-10-04 «NEL SOLO, A CANZONE IN CORSO, NESSUNA MOSSA»).
                    // ⚠️ SOLO-G1-PEZZO-1-M3 · A398 (07/10/2026) — QUALE SCHERMO VEDE IL SOLO LO DECIDE `SoloScreenDecision`
                    //    (Models/, col suo banco; mandato M3 §3.1): V1/V2 (`SoloVeilView`) in `.standby` con sezione 0; H
                    //    senza la fila (`SoloResumeView`) in `.standby` con sezione conservata e a `.stopped`; V4
                    //    (`EndShowView`) a `.fineSetlist`; K (`SoloPlayerView`) in moto; a `.overlayStop` K col pannello
                    //    superato sopra, com'è (pezzo 2). I veli prendono il posto di K: sotto di loro K non si vede e non
                    //    prende tocchi. «Sotto il velo di oggi (fino a M3) la composizione si attenua» e «a `.stopped` è K
                    //    fermo col Play (provvisorio fino a M3)» qui sopra sono storia: si marcano. Le parole, il tocco e
                    //    il tasto escono dalla stessa regola; righe e corpi dal pezzo del testo (`TextFitter`).
                    // A401 (10/10/2026) — Solo REV20, punto 116: il posto nello show della canzone del runner, da 1, per
                    //    «Song N» dove il player del Solo scrive una canzone senza nome (`SongNameDecision`).
                    // ⚠️ CORRETTO A458 SEGUITO-1 (mandato A458, par. 2.7; seguito 1, 2.2) — non piu' il posto del runner + 1:
                    //    il numero della riga della canzone nel dettaglio dello show, dai numeri che la stanza ha fissato
                    //    all'apertura (`room.songRowNumbers`), all'indice del runner; e quello della canzone dopo,
                    //    all'indice dopo. Fuori dall'elenco nil: «Untitled song», senza numero.
                    let soloSongNumber = SongNameDecision.numberInShow(playingIndex: runner.currentSongIdx,
                                                                      rowNumbers: room.songRowNumbers)
                    let soloNextSongNumber = SongNameDecision.numberInShow(playingIndex: runner.currentSongIdx + 1,
                                                                          rowNumbers: room.songRowNumbers)
                    // A429 — lo stesso schermo, da `liveSoloScreen()` (lo leggono anche la riga dello schermo e la porta
                    //    del pedale), con gli stessi ingressi di prima.
                    let soloScreen = liveSoloScreen()
                    Group {
                        switch soloScreen.kind {
                        case .playing, .overlayStop:
                            SoloPlayerView(session: session,
                                           geometry: soloGeometry,
                                           displayAccentPattern: displayAccentPattern,
                                           sectionHold: sectionHold,
                                           lights: statusLights,
                                           midiLampOff: midiLampOff,
                                           faces: consoleFaces,
                                           clickMuted: audioEngine.appSettings.clickMuted,
                                           barsPerSection: runner.currentSong?.sections.map { $0.repetitions } ?? [],
                                           songNumber: soloSongNumber,
                                           nextSongNumber: soloNextSongNumber,
                                           contentOpacity: 1.0,
                                           onExit: onExit,
                                           onToggleMute: { audioEngine.appSettings.clickMuted.toggle() },
                                           onConsoleKey: { key in _ = consoleKeyTouched(key, faces: consoleFaces, origin: "console") })
                                .onAppear { soloAreaShown(soloGeometry) }
                        case .veil:
                            SoloVeilView(screen: soloScreen,
                                         geometry: soloGeometry,
                                         lights: statusLights,
                                         midiLampOff: midiLampOff,
                                         clickMuted: audioEngine.appSettings.clickMuted,
                                         onExit: onExit,
                                         onToggleMute: { audioEngine.appSettings.clickMuted.toggle() },
                                         onTap: { _ = soloVeilTapped(soloScreen, origin: "velo") },
                                         onShown: { texts in soloScreenShown(soloScreen, texts: texts) })
                        case .resume:
                            SoloResumeView(screen: soloScreen,
                                           geometry: soloGeometry,
                                           lights: statusLights,
                                           midiLampOff: midiLampOff,
                                           clickMuted: audioEngine.appSettings.clickMuted,
                                           faces: consoleFaces,
                                           onExit: onExit,
                                           onToggleMute: { audioEngine.appSettings.clickMuted.toggle() },
                                           onConsoleKey: { key in _ = consoleKeyTouched(key, faces: consoleFaces, origin: "console") },
                                           onDeadTap: { _ = soloVeilTapped(soloScreen, origin: "velo") },
                                           onShown: { texts in soloScreenShown(soloScreen, texts: texts) })
                        case .endShow:
                            EndShowView(geometry: soloGeometry,
                                        title: SoloScreenDecision.endShowHeaderTitle(role: playerRole, showName: room.showName),
                                        statusRow: SoloScreenDecision.endShowStatusRow(role: playerRole),
                                        lights: statusLights,
                                        midiLampOff: midiLampOff,
                                        clickMuted: audioEngine.appSettings.clickMuted,
                                        onExit: { leaveEndShow(onExit) },
                                        onToggleMute: { audioEngine.appSettings.clickMuted.toggle() },
                                        onBackToShows: { leaveEndShow(onEndShow) })
                                .onAppear {
                                    endShowShown(role: playerRole,
                                                 title: SoloScreenDecision.endShowHeaderTitle(role: playerRole, showName: room.showName))
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear {
                        soloFontsChecked()
                        if soloScreen.kind != .veil && soloScreen.kind != .resume { soloScreenShown(soloScreen, texts: nil) }
                    }
                    .onChange(of: soloScreen.kind) { kind in
                        if kind != .veil && kind != .resume { soloScreenShown(soloScreen, texts: nil) }
                    }
                } else {
                VStack(spacing: 0) {
                    LiveHeaderView(session: session, onExit: onExit, scaleFactor: scaleFactor, linkRoleBadge: linkRoleBadge, contentOpacity: standbyOpacity)
                        .frame(height: headerHeight)
                        .padding(.horizontal, 16)
                    if followerOutFace, let followerVeil {
                        // B2b — Join / Out / Ready con la scaletta (`.qb-ou`): dal bordo dello
                        // schermo, coi margini del foglio (`--m:22px`), non coi 16 del player.
                        FollowerOutView(decision: followerVeil,
                                        songNames: runner.songNames,
                                        scaleFactor: scaleFactor,
                                        onTapSong: { idx in songTapped(idx) })
                    } else {
                    // B2b-BIS — IL MARGINE DI 16 STA SUI FIGLI, NON SULLA COLONNA: lo sfondo ambra
                    //    della fascia DA SOLO (lastra L3, `.qb-fa.so`) va da bordo a bordo come nel
                    //    foglio (`.qb-pl` non ha margini laterali; dentro la fascia valgono i suoi:
                    //    `padding:0 18px 24px`). Il corpo del player tiene i 16 di sempre (il
                    //    `Group` li dà a ognuno dei quattro); la fascia del Direttore e quella
                    //    IN SYNC del Follower li tengono uguali (16 quando non è DA SOLO): stessa
                    //    cornice di prima, (larghezza − 32) × 21% allo stesso posto. Solo in DA SOLO
                    //    la fascia riceve la larghezza intera.
                    let followerAlone = followerVeil?.face == .alone
                    VStack(spacing: 0) {
                        Group {
                            MetSlotStripView(pattern: accentPatternToStrings(displayAccentPattern), beatActive: session.beatActive)
                                .frame(height: geo.size.height * 0.10)
                            BarCounterView(current: session.currentBar, total: session.totalBarsInSection, state: session.playbackState, scaleFactor: scaleFactor)
                                .frame(height: geo.size.height * 0.08)
                            MicroSegBarView(current: session.currentBar, total: session.totalBarsInSection, state: session.playbackState, sectionHold: sectionHold)
                                .frame(height: geo.size.height * 0.04)
                            VStack(spacing: 0) {
                                TeleprompterCapsuleView(session: session, scaleFactor: scaleFactor)
                                    .frame(height: geo.size.height * 0.35)
                                MacroBarView(current: session.macroBarCurrent, total: session.macroBarTotal, state: session.playbackState)
                                    .frame(height: geo.size.height * 0.02)
                                POIView(nextSection: session.nextSectionName, nextSong: session.nextSongName, scaleFactor: scaleFactor)
                                    .frame(height: geo.size.height * 0.10)
                                HandleStripView()
                                    .frame(height: geo.size.height * 0.02)
                            }
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 10)
                                    .onEnded { value in
                                        if value.translation.height > 15 {
                                            // A398 — apertura col cancello di stato e con la causa (M3 §3.9).
                                            openMixer(cause: .dragDown, gatedByState: true)
                                        }
                                    }
                            )
                        }
                        .padding(.horizontal, 16)
                        // B2b — la fascia DA SOLO (L3) la decide la macchina, letta qui e passata
                        // come valore: la fascia resta `let audioEngine` (A361). Lo Stop a
                        // pressione va alla stanza, l'unica porta dello Stop del musicista.
                        TransportView(session: session, audioEngine: audioEngine, scaleFactor: scaleFactor,
                                      followerAlone: followerAlone,
                                      onHoldStop: { holdStopFired() },
                                      onOpenMixer: { cause in openMixer(cause: cause, gatedByState: true) },
                                      onListMode: { listModeTouched() })
                            .frame(height: geo.size.height * 0.21)
                            .padding(.horizontal, followerAlone ? 0 : 16)
                    }
                    .opacity(standbyOpacity)
                    .animation(.easeInOut(duration: 0.3), value: isStandby)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                // B2b — sul Follower FUORI la faccia del foglio vince sul velo di standby, sul velo
                // UX-3 e sulla schermata di fine scaletta (L5): `!followerOutFace` sui tre.
                // SOLO-G1-PEZZO-1-M3 · A398 — il velo di oggi resta a Direttore e Follower: nel Solo i veli V1/V2 e H
                //    stanno nel ramo `isSolo` qui sopra (`SoloVeilView`, `SoloResumeView`).
                if case .standby(let nextSong) = session.playbackState, !followerOutFace, !isSolo {
                    // ⚠️ A267 (30/08/2026) — IL TOCCO RIPARTE DALLA SEZIONE
                    // CONSERVATA. Ratifica: Mauro 30/08 «sezione 8 battito 2 →
                    // riparte da sezione 8 battito 1» (= opzione B di A240;
                    // foglio CD 27/08 «alla sezione, non alla battuta»).
                    // Uno standby con sezione conservata >0 esiste SOLO al
                    // rientro dopo uno STOP a metà canzone: `primeDisplay`
                    // arma da .stopped SENZA toccare gli indici. L'ingresso
                    // fresco (runner appena installato, indici 0/0) e lo
                    // standby fra due canzoni (il ramo standby di
                    // `makeSectionEndedClosure` azzera la sezione PRIMA di
                    // armare) hanno sempre sezione 0 e restano sul ramo che
                    // azzera — comportamento invariato per costruzione.
                    // L'observer `linkStartedSubject` più sotto segue la
                    // STESSA regola dal 30/08 (decisione Mauro: Direttore
                    // e Follower INSIEME, A267-rev2, ⟦SOL-C⟧) — il limite
                    // strutturale dell'allineamento è dichiarato nel
                    // cartello lì.
                    // ⚠️ A337 (09/09/2026): quell'observer non e' piu' in
                    //    questa vista — vive in `QLiveSession.attachDirectorPlay`.
                    // ⚠️ A355 (15/09/2026) — IL RAMO NON SI DECIDE PIÙ QUI, E NON SI
                    //    DECIDE DA SOLO. `runner.currentSectionIdx > 0` lo leggeva il
                    //    tocco e basta, e il velo non diceva niente: ora indice e nome
                    //    della sezione corrente, nome della canzone e ruolo entrano UNA
                    //    volta in `StandbyOverlayDecision` (Models/, testato nel banco),
                    //    e da lì escono sia le tre righe a schermo sia il ramo del tocco
                    //    (`veilTapped`, sotto). La regola A267 qui sopra vale identica:
                    //    è solo letta da un posto solo. Il ruolo è la regola incisa
                    //    `currentLinkMode == .collaborativa` (BOX5 «Chi comanda il
                    //    trasporto», = `TransportView`), SENZA `linkEnabled`: l'app
                    //    spegne Link da sola in background a click fermo (`QBeatsApp`,
                    //    ramo `.background`) e al rientro un Follower leggerebbe «Tap
                    //    anywhere». Il nome della sezione viene dal runner, lo stesso
                    //    oggetto che `startCurrentSection` fa suonare.
                    // ⚠️ A360 (16/09/2026) — IL RUOLO NON È PIÙ IL SOLO `currentLinkMode`: è
                    //    `FollowerDecision` (ruolo E Link acceso DALL'UTENTE — l'interruttore
                    //    dell'app, quello del background, entra per essere ignorato). La
                    //    clausola «SENZA linkEnabled» qui sopra resta rispettata nel motivo:
                    //    al rientro dal background un Follower legge ancora «The director
                    //    starts». Con Link spento dall'utente l'apparecchio è Solo in tutto:
                    //    «Tap anywhere» e il tocco fa partire. `nobodyConnected` porta al velo
                    //    le due righe della lastra ⑧ (Follower senza nessuno collegato).
                    // ⚠️ A386 · B2b (30/09/2026) — `nobodyConnected` NON ENTRA PIÙ nel velo: il
                    //    collegato di Link non decide niente sul velo del Follower. Le due righe
                    //    della lastra ⑧ sono uscite; al loro posto lo slot E del foglio 2D-QUATER
                    //    (L1: solo «Director signal OK»), deciso da `FollowerVeilDecision` e passato
                    //    alla vista (`followerVeil`). Sul Follower il velo dice sempre «Next:»
                    //    (2D-D6): lo decide `StandbyOverlayDecision`.
                    let rule = audioEngine.followerDecision
                    // A398 — tempo e metrica della sezione che parte (`.qb-mt`, SYNC REV8 schermi 1, 1b e 9): lo
                    //    stesso dato e la stessa scritta dei veli del Solo (M3 §3.5 b).
                    // A429 — lo stesso velo, da `standbyVeil(nextSong:)` (lo legge anche la porta del pedale).
                    let veil = standbyVeil(nextSong: nextSong)
                    VStack(spacing: 0) {
                        // Il velo si ferma SOTTO la testata (decisione 13): la fascia
                        // resta scoperta e freccia e muto arrivano ai loro `Button`.
                        // Uno `Spacer` non intercetta i tocchi; sotto la testata il
                        // velo li prende tutti (`contentShape`), anche sul Follower,
                        // perché i tasti al 10% non devono riceverli. La testata entra
                        // anche nel velo, che ne toglie l'altezza al proprio spazio in
                        // alto: le tre righe restano dove stavano col velo intero (A356).
                        Spacer().frame(height: headerHeight)
                        StandbyOverlayView(decision: veil, followerVeil: followerVeil,
                                           scaleFactor: scaleFactor, headerHeight: headerHeight)
                            .contentShape(Rectangle())
                            .onTapGesture { _ = veilTapped(veil, origin: "velo") }
                    }
                    .onAppear { veilShown(veil, rule) }
                    // ⚠️ B2b — la strumentazione A360 sullo slot E «nessuno collegato» è uscita con
                    //    le sue righe; il cambio di faccia dello slot E del foglio lo logga
                    //    `followerFaceChanged`, sotto.
                }

                if case .overlayStop(let sec, let song) = session.playbackState, !followerOutFace {
                    OverlayStopView(sectionName: sec, songName: song, audioEngine: audioEngine, scaleFactor: scaleFactor)
                }

                // SOLO-G1-PEZZO-1-M3 · A398 — nel Solo la fine scaletta è V4 (`EndShowView`, nel ramo `isSolo`).
                if case .fineSetlist = session.playbackState, !followerOutFace, !isSolo {
                    // ⟦S5x⟧ (A64) — BACK TO SHOWS, ratifica LIBRO:154 «torna alla
                    // libreria SHOWS». ORDINE OBBLIGATO, ratificato nel mandato:
                    //  (a) sessione a .stopped — il rilascio del sottoalbero al flip
                    //      di `page` è NON SORGENTATO (QLiveRootView.swift:64-67): se
                    //      LiveView NON si smontasse, senza questo reset il prossimo
                    //      ingresso al player si aprirebbe direttamente su END SHOW.
                    //      Scrittura INERTE a motore già fermo (SetlistRunner:378):
                    //      `LiveSession.playbackState` è @Published nudo, zero didSet
                    //      (LiveSession.swift:35); la guardia `case .standby, .fineSetlist:
                    //      return` più sotto NON è su questo percorso — ascolta il MOTORE
                    //      (audioEngine.$playbackState), non la sessione.
                    //  (b) onExit — il seam del presentatore (QLiveRootView.swift:157,
                    //      `navigate(to: .shows)`): stesso identico canale già usato
                    //      da LiveHeaderView (back) e WaitingForDirectorView (CANCEL).
                    //      TERZO inoltro dello stesso seam, nessun percorso nuovo.
                    // ⚠️ CARTELLO ⟦PORTA-RIENTRO⟧ (28/08/2026) — L'ORDINE OBBLIGATO
                    //    DESCRITTO QUI SOPRA NON VIVE PIÙ IN QUESTA CLOSURE, e le due
                    //    righe (a) e (b) non sono state tolte: sono state SPOSTATE
                    //    nella stanza, dentro `QLiveSession.endShow()` +
                    //    `QLiveRootView.endShowAndLeave()`, e lì stanno insieme e
                    //    nello stesso ordine.
                    //    · (a) il reset a `.stopped` è la riga 1 di `endShow()`, con
                    //      la sua motivazione ripresa per intero — ed è diventata più
                    //      necessaria, non meno: da A242 la sessione sopravvive di
                    //      sicuro alla schermata, quindi il caso che (a) temeva non è
                    //      più solo possibile, è certo.
                    //    · (b) la navigazione è la riga 2, sullo stesso seam del
                    //      presentatore.
                    // ⇒ PERCHÉ SPOSTATE: qui erano dentro il GESTO. Lo spegnimento
                    //   dello slot deve stare dove la sessione si chiude, o il
                    //   secondo innesco di END SHOW — quello del dettaglio, disegnato
                    //   da CD il 27/08 e OGGI NON COSTRUITO — nascerebbe già
                    //   dimenticandolo.
                    //   ⚠️ MARCATURA A253 (29/08/2026) — «OGGI NON COSTRUITO» È
                    //     SCADUTO: il secondo innesco esiste (voce END SHOW del
                    //     dettaglio, `QLiveShowDetailView`) ed è agganciato a
                    //     `endShowAndLeave()`, come queste righe prevedevano. E la
                    //     chiusura ha preso una riga in più IN TESTA: `endShow`
                    //     ora si chiama `endShow(audioEngine:)` e ferma il motore
                    //     PRIMA di svuotare lo slot — il reset a `.stopped` di (a)
                    //     non è più la prima riga del corpo, ed è sempre lì.
                    // ⛔ RESTART SETLIST di `FineSetlistView` NON è toccato da questo
                    //    giro: resta inerte com'era. Una decisione ratificata il
                    //    07/08 (`LIBRO_MASTRO_QBEATS.md:353`) dispone di TOGLIERLO da
                    //    END SHOW, e il mandato ha sciolto che non è di questo giro.
                    //    Lo si incontra per forza lavorando qui: è lasciato intatto
                    //    di proposito, non per svista.
                    // ⚠️ SOLO-G1-PEZZO-1-M3 · A398 (07/10/2026) — `FineSetlistView` È USCITA: la fine scaletta è V4 per
                    //    tutti i ruoli (`EndShowView`, BOX5 V54 decisione 5), sulla cornice D4; per Direttore e Follower
                    //    la testata senza il nome dello show e senza riga di stato. Il cartello RESTART SETLIST qui sopra
                    //    resta come storia: quel bottone era già uscito (A309) e con la vista è uscito anche il suo file.
                    // ⚠️ A401 · SOLO REV20 (10/10/2026) — il cartello qui sopra è SUPERATO in parte: per Direttore
                    //    e Follower la testata di V4 ora porta il nome dello show, come nel Solo (punto 117,
                    //    SoloScreenDecision.endShowHeaderTitle; LIBRO, riga 2026-10-10). Resta vero che la riga di
                    //    stato è del solo Solo.
                    EndShowView(geometry: soloGeometry,
                                title: SoloScreenDecision.endShowHeaderTitle(role: playerRole, showName: room.showName),
                                statusRow: SoloScreenDecision.endShowStatusRow(role: playerRole),
                                lights: statusLights,
                                midiLampOff: midiLampOff,
                                clickMuted: audioEngine.appSettings.clickMuted,
                                onExit: { leaveEndShow(onExit) },
                                onToggleMute: { audioEngine.appSettings.clickMuted.toggle() },
                                onBackToShows: { leaveEndShow(onEndShow) })
                        .onAppear {
                            endShowShown(role: playerRole,
                                         title: SoloScreenDecision.endShowHeaderTitle(role: playerRole, showName: room.showName))
                        }
                }

                // CD-6 (libro mastro v14, 27/05/2026) — Vista WAITING FOR
                // DIRECTOR per Follower Collaborativo in attesa che il
                // Director cross-device prema Play. Entry da TransportView
                // tap Play con `linkMode == .collaborativa`. Uscite:
                //  (a) Director starta → callback Link → linkStartedSubject
                //      → observer più sotto → runner.startSetlist →
                //      session.playbackState = .playing (via runner →
                //      audioEngine.start → audioEngine.$playbackState
                //      observer riga ~165) → questa view scompare;
                //      ⚠️ A337 (09/09/2026): l'«observer più sotto» e' TRASLOCATO
                //      in `QLiveSession` — vedi la marcatura in fondo a questo body.
                //  (b) tap START LOCAL → callback `onStartLocal` qui sotto
                //      → runner.startSetlist standalone;
                //  (c) tap CANCEL → `onExit()` in WaitingForDirectorView
                //      (seam Nodo A, fornito dal presenter) → AppRootView
                //      commuta `screen = .home` → ritorno a Home
                //      (deviazione esplicita da CD-Q2=B "→ Select Setlist"
                //      — Select Setlist non esiste ancora, F2.3 aperto;
                //      ratificata 28/05/2026).
                // ⛔ A360 (16/09/2026) — LA VISTA WAITING FOR DIRECTOR NON SI MONTA PIÙ, E NON
                //    ESISTE PIÙ: `WaitingForDirectorView.swift` è cancellato, START LOCAL e
                //    CANCEL con lui, e `.waitingForDirector` è uscito da `LivePlaybackState`.
                //    Il Follower non ha PLAY (`TransportView`, fascia del Follower), quindi
                //    nessuno arriva più all'attesa; il velo dice «The director starts» e, senza
                //    nessun apparecchio collegato, «No device connected · nothing will start
                //    from here» (lastra ⑧). LIBRO `2026-09-10` «NIENTE START LOCAL»: a
                //    collegamento caduto il Follower aspetta, informato, o chiude con END SHOW.
                //    Il cartello CD-6 qui sopra resta come storia: si marca, non si riscrive.
                //    Qui stava: `if case .waitingForDirector = session.playbackState {
                //    WaitingForDirectorView(...) { runner.startCurrentSection(...) } }`.

                if isSolo {
                    // SOLO-G1-PEZZO-1-M2 · A397 — IL PANNELLO DEL MIXER NEL SOLO (punto 111; decisioni D1 e D2 del
                    //    referee, 06/10): si apre e si chiude solo col tasto Mixer, e da sé quando la console sparisce
                    //    (`mixerAutoClose`). Nessuna zona di chiusura: il tocco fuori dal pannello arriva a ciò che c'è
                    //    sotto (freccia, muto e console funzionano; altrove non succede niente). Il tocco sul fondo del
                    //    pannello non fa niente (`closesOnTap: false`; A398: `onPanelTap: nil`); i cursori funzionano come oggi. Sta dove lo
                    //    mette la geometria: bordo in basso a 622, alto 160 (l'altezza non si misura più sullo schermo),
                    //    largo quanto la cornice. Il pannello resta quello di oggi (Mauro, 04/10: «3. ESATTO. OK»).
                    if session.showMixer {
                        MixerOverlayView(session: session, audioEngine: audioEngine, scaleFactor: scaleFactor,
                                         height: CGFloat(soloGeometry.mixerPanel.height), onPanelTap: nil)
                            .frame(width: CGFloat(soloGeometry.mixerPanel.width),
                                   height: CGFloat(soloGeometry.mixerPanel.height))
                            .offset(x: CGFloat(soloGeometry.mixerPanel.x), y: CGFloat(soloGeometry.mixerPanel.y))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                } else {
                VStack(spacing: 0) {
                    Spacer()
                    if session.showMixer {
                        Color.clear
                            .frame(height: geo.size.height * 0.49)
                            .contentShape(Rectangle())
                            .onTapGesture { closeMixer(cause: .zoneAbove) }
                        // SOLO-G1-PEZZO-1-M2 · A397 — decisione D2 (b): per Direttore e Follower il pannello è alto il
                        //    21 % dell'altezza UTILE (BUGS, `TD-mixer-copre-endshow`, voce (a)), non dello schermo; i
                        //    gesti non cambiano (apertura a trascinamento e a maniglia, chiusura con la zona sopra il
                        //    pannello e col tocco sul pannello).
                        MixerOverlayView(session: session, audioEngine: audioEngine, scaleFactor: scaleFactor,
                                         height: geo.size.height * 0.21, onPanelTap: { closeMixer(cause: .panelTap) })
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(session.showMixer)
                }

            }
            // A386 · B2b — una riga di log a ogni cambio di faccia del Follower, e alla prima.
            .onAppear { followerFaceChanged(followerVeil) }
            .onChange(of: followerVeil) { newVeil in followerFaceChanged(newVeil) }
            // SOLO-G1-PEZZO-1-M2 · A397 — la composizione scelta, alla prima e a ogni cambio; le spie alla prima e a
            //    ogni cambio di faccia o di striscia; il pannello del mixer a ogni apertura e chiusura, con la causa;
            //    la chiusura da sé del pannello (D2 (a): a ogni ingresso in `.standby` e in `.fineSetlist`, dove velo e
            //    fine scaletta coprono console e fascia, e quando la fascia del Follower lascia il posto alle facce
            //    FUORI, dove la fascia non è nell'albero); il lampo della spia MIDI.
            .onAppear { compositionChanged(playerRole) }
            .onChange(of: playerRole) { role in compositionChanged(role) }
            .onAppear { statusLightsChanged(statusLights) }
            .onChange(of: statusLights) { lights in statusLightsChanged(lights) }
            .onChange(of: session.showMixer) { open in mixerChanged(open: open) }
            .onChange(of: session.playbackState) { state in mixerAutoClose(for: state) }
            .onChange(of: followerOutFace) { out in
                if out { closeMixer(cause: .followerOut) }
            }
            .onReceive(audioEngine.midiActionLampSubject) { _ in midiLampFired() }
        }
        .onAppear {
            // Sincronizzazione iniziale mirror UI con stato corrente AudioEngine.
            // Necessario quando l'utente entra in Vista LIVE dopo aver modificato
            // BPB/AccentPattern in altre schermate (es. ContentView Q-Beats Studio).
            // Senza questo, i mirror restano sui valori @State init (4, [2,1,1,1])
            // fino al primo beat tick.
            displayBpb = audioEngine.beatsPerBar
            displayAccentPattern = audioEngine.currentAccentPattern
            // Problema A fix (27/05/2026) — Popola il display LiveSession dalla
            // prima sezione della setlist caricata, così al primo ingresso in
            // Vista LIVE l'utente vede subito nome canzone, sezione corrente,
            // next sezione, macrobar — senza dover tappare Play. Prima di questo
            // fix la videata appariva "vuota" finché non partiva il playback
            // (updateSessionDisplay veniva chiamato solo in
            // prepareAndStartCurrentSection, dentro Play).
            //
            // NB nomenclatura: questo NON è il "Bug 1" del RECAP 24/05 (Follower
            // no update cross-device — Problema B). Questo è Problema A locale.
            // ⚠️ CORRETTO DA ⟦S5b⟧ — le due righe qui sotto NON valgono più come
            // scritte. Da ⟦S5b⟧ `primeDisplay` non lascia più la videata in
            // `.stopped`: se e SOLO se lo stato è `.stopped`, la porta in
            // `.standby(nextSongName:)` sulla PRIMA canzone — arma + standby
            // d'ingresso, `BOX5_QBEATS.md:331` (QL-SHOWS-07). Il click non parte:
            // parte al tocco sull'overlay, :134-137. Resta vero il resto: la
            // videata mostra i dati della setlist caricata già prima del Play.
            // (Storia, da leggere come tale:)
            // Coerente con TD #28 (17/05/2026): stato iniziale `.stopped`, no
            // overlay standby, videata deve mostrare dati setlist caricata.
            // ⚠️ A242 — AZZERAMENTO ESPLICITO, l'unico del giro: il mixer è
            //    mobilio della schermata, non memoria dello show. Fino a oggi si
            //    chiudeva da solo perché la sessione MORIVA con la vista; da
            //    A242 la sessione è della stanza e sopravvive all'uscita — senza
            //    questa riga si rientrerebbe col mixer aperto senza capire come.
            //    Ogni ALTRO campo della sessione sopravvive DI PROPOSITO: vedi
            //    il cartello A242 in `QLiveSession.swift`.
            // A398 — «montaggio» solo se all'ingresso il pannello era aperto e si chiude (M3 §3.9 b): prima la causa
            //    restava impostata anche a pannello chiuso e nominava la prima apertura col dito (collaudo P3-1).
            if session.showMixer {
                mixerCause = MixerCause.mount.rawValue
                session.showMixer = false
            }
            // ⟦DISPLAY-FIRMA-A⟧ A5+C1+C2 — SPENTO AL MONTAGGIO. Da A242 la
            // sessione sopravvive alla schermata, quindi `currentBar` e
            // `beatActive` arrivano qui con i valori dell'ULTIMA volta — e a
            // motore muto nessun tick li correggerà mai: è l'accento verde
            // acceso a click spento del video del 28/08 (C2, il verdetto più
            // validato dal campo). Si azzerano SEMPRE al montaggio: se il motore
            // suona, i numeri veri tornano alla conquista dell'ancora (primo
            // confine di sezione); se è muto, spento È la resa giusta.
            // 0 = trattini (BarCounterView) / nessun LED (MetSlotStripView).
            session.currentBar = 0
            session.beatActive = 0
            // ⟦A345⟧ strumentazione (4), passiva: lo stato della sessione al montaggio, PRIMA
            //    che `primeDisplay` possa armare. Dopo RESUME deve leggersi `starting` o
            //    `playing`, MAI `stopped`: e' il criterio di collaudo di A345.
            os_log("[Q-BEATS][A345] player montato - sessione PRIMA di primeDisplay:%{public}@ isPlaying:%{public}@",
                   log: .default, type: .default,
                   String(describing: session.playbackState), audioEngine.isPlaying ? "true" : "false")
            playerMounted()
            runner.primeDisplay(session: session)
            // Sync displayBpb/displayAccentPattern dalla prima sezione del runner.
            // Override il sync da audioEngine sopra: la setlist caricata è "verità"
            // di display, lo stato pendente in audioEngine può essere stale
            // (es. utente ha aperto Q-Stage dopo aver caricato la setlist).
            if let section = runner.currentSection {
                displayBpb = section.beatsPerBar
                displayAccentPattern = section.accentPattern
                // ⟦DISPLAY-FIRMA-A⟧ C3 — il time-sig dell'header è la FACCIA di
                // displayBpb e fin qui non aveva un ricalcolo al montaggio: lo
                // scrivevano solo il mirror motore e il tick handler, quindi al
                // rientro restava quello sopravvissuto della sessione — il 3/4
                // del video del 28/08. Stessa fonte delle due righe sopra: la
                // sezione della posizione, non il motore.
                // SOLO-G1-PEZZO-1-M1 · A394 — la metrica dai due numeri della STESSA sezione
                // (`MeterLabel`): i battiti applicati qui sopra sono i suoi.
                session.currentTimeSig = MeterLabel.text(beatsPerBar: section.beatsPerBar, beatUnit: section.beatUnit)
            }
            // ⟦SYNC-ISTANTANEA⟧ A247 (29/08) — L'ANCORA SI CONQUISTA SUBITO, se
            // il motore sa dov'è. Collaudo Mauro 29/08 su ⟦DISPLAY-FIRMA-A⟧:
            // trattini corretti ma «resta tutto cieco fino al cambio — la
            // sincronizzazione deve avvenire ALL'ISTANTE». La fonte c'è:
            // l'asse CONTATORE del motore (`snapshotSectionPosition`, cartello
            // A247 in AudioEngine). Da esso l'ancora è una sottrazione:
            //   sectionStartTick = tick − sectionBeat + 1
            // — la stessa identità che il ramo tickN==1 produce al join del
            // Follower (tick=1, sectionBeat=offset+1 ⇒ 1−offset), verificata
            // per coincidenza algebrica, non per analogia.
            //
            // TRE GUARDIE, ognuna con la sua ragione misurata:
            //  · !barAnchorValid — un tick può aver già ancorato (o ancorerà
            //    meglio: al confine `pendingSectionStart` sovrascrive comunque
            //    questa ancora con quella vera). Mai retrocedere un'ancora.
            //  · sectionTotal > 0 — ⛔ A248: il non-lo-so VERO è il TOTALE a
            //    zero, non il contatore a zero. Sezione in LOOP (rischio
            //    accettato da Mauro 29/08: i loop restano ciechi ma ONESTI)
            //    o nessuna sezione caricata ⇒ niente ancora: restano i
            //    trattini di 6deea52, che non si butta — si estende.
            //    Il contatore a zero, da solo, NON è non-lo-so: vedi sotto.
            //  · audioEngine.isPlaying — misurato: l'INTERRUZIONE AUDIO
            //    (`.began`, AudioEngine ~:2680-2708) ferma il motore SENZA
            //    azzerare il contatore («clock running»). Senza questa guardia,
            //    rientrare durante un'interruzione aggancerebbe numeri
            //    congelati su un motore muto — il valore vecchio che C1 vieta.
            //
            // ⚠️ A248 — IL CONFINE È UN BEAT LUNGO, e zero ci abita: lo swap
            //    SEAMLESS azzera il contatore DENTRO il beat che chiude la
            //    sezione vecchia (totale nuovo già caricato) ⇒ per un beat
            //    intero (0,6 s a 100 BPM, 3 s a 20) il contatore vale 0 con
            //    l'audio che suona. Chi montava lì restava CIECO FINO AL
            //    CONFINE SUCCESSIVO: la guardia A247 `sectionBeat > 0`
            //    scartava, e il filtro della falsa ancora aveva già consumato
            //    l'emissione di sottoscrizione — nessun arming di riserva.
            //    (Trovata da CD per ragionamento, misurata dal referee.)
            //    ⇒ Con totale > 0 e contatore a 0 la posizione SI CONOSCE:
            //    è l'inizio. L'ancora si conquista con la STESSA formula
            //    (tick − 0 + 1 = il prossimo tick è il beat 1); i numeri NON
            //    si scrivono qui — il beat in corso è l'ultimo della sezione
            //    VECCHIA, e il suo dato è perso: scrivere «Bar 1» adesso
            //    anticiperebbe di un beat una sezione non ancora suonata.
            //    Trattini per ≤1 beat, poi il primo tick scrive Bar 1 da sé.
            //
            // Nel caso normale (contatore > 0) i numeri si scrivono QUI, non
            // al prossimo tick: a 20 BPM il prossimo tick dista 3 secondi, e
            // il mandato chiede l'istante.
            // ⚠️ Il LED si riaccende per CONSEGUENZA della stessa ancora —
            //    stessa aritmetica del tick handler, nessun disegno nuovo
            //    (ratificato da CD 29/08: «contatore e LED sono lo stesso
            //    dato a due granularità»). L'allineamento accento↔contatore
            //    resta quello di oggi (materia Bug 2.b): non lo promette.
            audioEngine.snapshotSectionPosition { sectionBeat, sectionTotal, tick in
                guard !barAnchorValid, sectionTotal > 0, audioEngine.isPlaying else { return }
                sectionStartTick = tick - sectionBeat + 1
                barAnchorValid = true
                // A248 — inizio-sezione (contatore 0): ancora sì, numeri al
                // primo tick della sezione nuova, ≤1 beat da adesso.
                guard sectionBeat > 0 else { return }
                let bpb = max(1, Int(displayBpb))
                session.beatActive = ((sectionBeat - 1) % bpb) + 1
                session.currentBar = ((sectionBeat - 1) / bpb) + 1
            }
        }
        // A429 (08/11/2026) — la porta del pedale del player: ⚠️ RISCRITTO A429 · SEGUITO 2, c'era «aperta quando il player
        // compare, chiusa quando sparisce.»: ⚠️ RISCRITTO A429 · SEGUITO 3, c'era «aperta quando il player compare, chiusa
        // quando sparisce, oppure prima, quando la fine scaletta chiude lo show (`leaveEndShow`).»: aperta quando il player
        // compare, chiusa quando sparisce, oppure prima: a ogni cambio di pagina della stanza (`QLiveRootView.navigate(to:)`,
        // che le chiude tutte) e, un passo prima ancora, quando la fine scaletta chiude lo show (`leaveEndShow`).
        .onAppear { pedalDoorOpened() }
        .onDisappear { pedalDoorClosed() }
        // MARK: - AudioEngine → LiveSession sync
        .onReceive(audioEngine.$playbackState) { state in
            switch state {
            case .stopped:
                // ⛔ QUESTA GUARDIA HA DUE MOTIVI, NON UNO. Chi ne togliesse uno solo
                //    romperebbe l'altro in silenzio: non è codice difensivo ridondante.
                //
                //  (1) L1.b, motivo storico: il runner gestisce .standby e .fineSetlist
                //      impostando session.playbackState PRIMA di chiamare
                //      audioEngine.stop(). Lo stop() dispatcha .stopped su main qualche
                //      ms dopo — NON sovrascrivere stati già impostati dal runner.
                //
                //  (2) ⟦S5b⟧ — È CIÒ CHE TIENE IN PIEDI L'ARMAMENTO D'INGRESSO. Da ⟦S5b⟧
                //      `primeDisplay` (:231) lascia la sessione in `.standby` quando si
                //      entra in uno show. Questa guardia impedisce a QUALSIASI `.stopped`
                //      proveniente dal motore — in qualunque momento arrivi, e qualunque
                //      ne sia la causa — di scrivere sopra quello standby. Senza il
                //      `case .standby` qui sotto l'overlay verrebbe cancellato e lo Start
                //      sembrerebbe non fare nulla.
                //      ⛔ La protezione NON dipende da QUANDO il motore parli: vale per
                //      ogni `.stopped`, il primo compreso. Non c'è alcun assunto sul
                //      momento della prima consegna — se anche non ne arrivasse nessuna
                //      al montaggio, la guardia resterebbe necessaria per tutte le altre.
                //      ⓘ Fatto SORGENTATO, che spiega perché il rischio si presenta già
                //      al montaggio e non solo a show avviato: la documentazione Apple di
                //      `Published` mostra un sottoscrittore che riceve il valore corrente
                //      all'atto della sottoscrizione — nel suo esempio la `sink` stampa
                //      «Temperature now: 20.0» prima di qualunque cambio della proprietà.
                //      https://developer.apple.com/documentation/combine/published
                //      ⚠️ Una pulizia futura che togliesse `.standby` da questa lista
                //      romperebbe ⟦S5b⟧ senza toccarne una riga.
                switch session.playbackState {
                case .standby, .fineSetlist:
                    return
                //  (3) ⟦A345⟧ (10/09/2026) — IL TERZO MOTIVO: L'AVVIO COMANDATO DA FUORI DAL
                //      PLAYER. RESUME (terza faccia del dettaglio) scrive `.starting` sulla
                //      sessione e chiama `startCurrentSection` a player CHIUSO; il motore
                //      pubblica `.playing` in un `main.async` dalla coda audio
                //      (`AudioEngine.swift:1034-1036`), quindi al montaggio questa
                //      sottoscrizione riceve ancora `.stopped`. Senza questa riga quel
                //      `.stopped` scriverebbe sopra `.starting` e, se `onAppear` arriva dopo,
                //      `primeDisplay` (:375) armerebbe il velo per un fotogramma sopra un
                //      click che sta partendo. Stessa protezione di (2), per uno stato in
                //      piu': `.playing` arrivera' da questo stesso `onReceive` (`case .playing`
                //      sotto) e chiudera' lo stato. Il log e' passivo: segnale (5) di A345.
                case .starting:
                    os_log("[Q-BEATS][A345] guardia specchio: scartato .stopped del motore su sessione .starting",
                           log: .default, type: .default)
                    return
                default:
                    break
                }
                //  (4) A412 (18/10/2026) — IL DIRETTORE MUTO IN CANZONE (mandato «DIRETTORE-IN-CRISI-PASSO-2»,
                //      §2.5): la sessione resta `.playing` per tutto il silenzio, e un `.stopped` del motore in
                //      quel tempo non la porta a fermo (il player si vede come oggi a click in moto; il tasto lo
                //      decide `session.directorSilence`). Il silenzio finisce col rientro, con lo Stop voluto (la
                //      stanza chiude la canzone e arma il velo PRIMA del `.stopped`) o con lo Stop di fine canzone.
                //      ⚠️ CORRETTO A437 (18/11/2026; referto A427, Aperto B). Qui sopra «Il silenzio finisce col
                //      rientro» dice meno del vero per questa guardia: da A427 `session.directorSilence` resta non
                //      `nil` anche dopo il fuoco del rientro, finché il suo primo click non è uscito (la faccia
                //      «rientro in arrivo», col Direttore non più muto e il motore in moto). La guardia dura quindi
                //      oltre il rientro, fino all'«uno» uscito: lì la faccia torna `nil` e un `.stopped` del motore
                //      passa di nuovo.
                if session.directorSilence != nil {
                    os_log("[Q-BEATS][DIR-TASTO] guardia specchio: scartato .stopped del motore col Direttore muto in canzone",
                           log: .default, type: .default)
                    return
                }
                session.playbackState = .stopped
                // P2 sync stop manuale: spegnimento all'unisono LED+trattini.
                // Se sectionHold=false → stop manuale (o overlay) → reset beatActive
                // subito (LED metronomo si spegne insieme ai trattini gia gestiti
                // dal gate state==.playing in MicroSegBarView).
                // Se sectionHold=true → autostop in corso → NON toccare beatActive:
                // ci pensa l'asyncAfter di sectionEndedSubject a fare il reset
                // sincronizzato dopo durata-beat (mantiene il fade di ~500ms).
                // Ordine eventi su main: sectionEndedSubject.send() viene processato
                // PRIMA di playbackState=.stopped (dispatch async successivo dalla
                // stop()), quindi quando arrivo qui sectionHold e' gia' true se
                // siamo in autostop.
                if !sectionHold {
                    session.beatActive = 0
                }
            case .countIn:
                session.playbackState = .countIn(countdown: 4)
            case .playing:
                session.playbackState = .playing
                // P2: chiusura della finestra fade se l'utente preme Play durante
                // i ~500ms post-autostop (asyncAfter pendente sara' poi no-op via guard).
                sectionHold = false
                pendingSectionStart = false
            case .pausedAwaitingChoice(let sec, let song):
                session.playbackState = .overlayStop(sectionName: sec, songName: song)
                session.beatActive = 0
                sectionHold = false
            }
        }
        .onReceive(audioEngine.$currentBPM) { bpm in
            // ⟦DISPLAY-FIRMA-A⟧ A7 — RICALCOLA dalla sezione: il valore del
            // montaggio lo scrive `primeDisplay` (SetlistRunner.swift, sezione
            // della posizione); l'emissione di sottoscrizione del motore — che
            // può essere stantia rispetto alla posizione — si scarta. Ogni
            // cambio successivo (setBPM al cambio canzone, tempo-callback Link,
            // swap al downbeat) passa identico a prima.
            if !bpmMirrorPrimed { bpmMirrorPrimed = true; return }
            session.currentBPM = bpm
        }
        .onReceive(audioEngine.$beatsPerBar) { beats in
            // ⟦DISPLAY-FIRMA-A⟧ C3 — stessa forma di A7 qui sopra: il montaggio
            // lo copre l'onAppear (sezione della posizione), l'emissione di
            // sottoscrizione si scarta. I rami sotto restano INTATTI per ogni
            // cambio vero, playing o no.
            if !bpbMirrorPrimed { bpbMirrorPrimed = true; return }
            // TD #38(a) fix: durante setlist playing bufferizza al next tick
            // (finestra SEAMLESS). Fuori playing (setup, Stop, Q-Stage→LiveView
            // return) applica subito al mirror.
            if audioEngine.isPlaying {
                pendingBpb = beats
                // Bug 2.b fix: in playing currentTimeSig NON è più applicato
                // subito (anticipava la barretta di 1 beat → desync visivo
                // cross-device). È differito al primo beat della nuova sezione
                // nell'handler beatTickSubject, nello stesso blocco di displayBpb.
            } else {
                displayBpb = beats
                // Pre-Play / setup / Stop / Q-Stage→LiveView: applica subito,
                // display coerente fuori dalla finestra SEAMLESS.
                // SOLO-G1-PEZZO-1-M1 · A394 — fuori dal moto l'unico scrittore di `beatsPerBar` è
                // `setBeatsPerBar`, chiamato da `prepareAndStartCurrentSection` con la sezione del
                // runner (indici già scritti, stesso giro di main): il denominatore viene da lei.
                // Lo swap SEAMLESS non arriva qui a motore fermo: `isPlaying` scende con un
                // `main.async` accodato DOPO il suo, da `stopSync` (referto A394).
                session.currentTimeSig = MeterLabel.text(beatsPerBar: beats,
                                                         beatUnit: runner.currentSection?.beatUnit ?? MeterLabel.defaultBeatUnit)
            }
        }
        .onReceive(audioEngine.$currentAccentPattern) { ap in
            // TD #38(a) fix: stesso pattern di $beatsPerBar.
            if audioEngine.isPlaying {
                pendingAccentPattern = ap
            } else {
                displayAccentPattern = ap
            }
        }
        .onReceive(audioEngine.$currentSectionRepetitions) { reps in
            // ⚠️ ⟦DISPLAY-FIRMA-A⟧ — ESTENSIONE OLTRE LA LETTERA DEL MANDATO,
            // dichiarata: il mandato nomina A5+C1 come «il contatore di battuta»,
            // e questo publisher ne governa la metà «of Y». Senza il filtro,
            // l'emissione di sottoscrizione (motore, stantio al rientro)
            // sovrascriveva il totale che `primeDisplay` aveva appena ricalcolato
            // dalla sezione: «Bar — of ⟨vecchio⟩» non è invisibile. Stessa forma
            // dei due filtri sopra; prima candidata a bocciatura se il referee
            // la legge fuori perimetro.
            if !repsMirrorPrimed { repsMirrorPrimed = true; return }
            // TD #40 fix: stesso pattern di $beatsPerBar.
            if audioEngine.isPlaying {
                pendingReps = reps
            } else {
                session.totalBarsInSection = reps
            }
        }
        .onReceive(audioEngine.beatTickSubject) { tickN in
            // Bug 2.b — ancora deterministica del 1° beat di un avvio fresco.
            // tickN==1 identifica intrinsecamente il primo beat dopo start()
            // (beatTickCounter azzerato in start(), AudioEngine.swift:635): nessun
            // flag armato in .playing, nessuna corsa col primo tick. L'offset è
            // già finale qui (work item SHARED pubblica startBeatOffset PRIMA del
            // 1° scheduleNextBuffer). Director/standalone: startBeatOffset=0 →
            // sectionStartTick=1. Follower: startBeatOffset = bar d'ingresso →
            // sectionStartTick = 1 - offset. Un avvio fresco supera SEMPRE il marker
            // di cambio sezione (un avanzamento mid-canzone NON riavvia il motore
            // → tickN!=1) → azzera pendingSectionStart.
            if tickN == 1 {
                sectionStartTick = 1 - audioEngine.startBeatOffset
                pendingSectionStart = false
                barAnchorValid = true
            } else if pendingSectionStart {
                // L1.b — avanzamento sezione mid-canzone (seamless): il 1° tick
                // della nuova sezione diventa l'ancora → currentBar=1.
                sectionStartTick = tickN
                pendingSectionStart = false
                barAnchorValid = true
            }
            // TD #38(a) + #40 fix: applica i mirror bufferizzati al primo
            // tick post-arrivo @Published (= primo beat nuova sezione audio).
            if let bpb = pendingBpb {
                displayBpb = bpb
                // Bug 2.b fix: il time-sig dell'header flippa QUI, sullo stesso
                // tick della barretta (displayBpb) e del cambio audio (downbeat
                // Link-synced) → header e barretta condividono un unico punto di
                // applicazione e non possono più divergere per costruzione.
                // SOLO-G1-PEZZO-1-M1 · A394 — al tick che applica `pendingBpb` il runner è già
                // sulla sezione nuova: lo swap accoda su main prima lo specchio (`beatsPerBar`) e
                // subito dopo la closure che avanza `currentSectionIdx`, dalla stessa coda audio da
                // cui parte questo tick (referto A394; Bug 2.b e TD #41 invariati).
                session.currentTimeSig = MeterLabel.text(beatsPerBar: bpb,
                                                         beatUnit: runner.currentSection?.beatUnit ?? MeterLabel.defaultBeatUnit)
                pendingBpb = nil
            }
            if let ap = pendingAccentPattern {
                displayAccentPattern = ap
                pendingAccentPattern = nil
            }
            if let reps = pendingReps {
                session.totalBarsInSection = reps
                pendingReps = nil
            }
            // ⟦DISPLAY-FIRMA-A⟧ A5+C1+C2 — SENZA ANCORA NON SI CONTA. Al rientro
            // su uno show che suona i tick arrivano ma nessuno sa a quale battuta
            // della sezione appartengano (il motore non pubblica quella
            // posizione): calcolare con un'ancora non conquistata è come
            // inventarla. Spento — trattini e LED muto — finché il primo confine
            // di sezione non consegna l'ancora vera; da lì i numeri veri, da
            // soli. ⛔ I mirror bufferizzati qui sopra si applicano COMUNQUE:
            // sono valori di sezione, non derivati dell'ancora.
            guard barAnchorValid else {
                session.beatActive = 0
                session.currentBar = 0
                return
            }
            let bpb = max(1, Int(displayBpb))
            // Tick relativo alla sezione corrente (1-based dentro la sezione).
            let relativeTick = tickN - sectionStartTick + 1
            session.beatActive = ((relativeTick - 1) % bpb) + 1
            session.currentBar = ((relativeTick - 1) / bpb) + 1
        }
        // L1.b — Marker per il cambio sezione: alla transizione di
        // currentSectionIdx (ramo avanza o ramo standby), il prossimo tick
        // generato dall'audio engine sarà il primo della nuova sezione e
        // diventerà sectionStartTick. Il ramo standby chiama audioEngine.stop()
        // → nessun tick fino al prossimo startCurrentSong, che farà partire
        // l'engine fresh (beatTickCounter=0); il primo tick=1 sarà catturato
        // qui come sectionStartTick.
        // ⚠️ ⟦DISPLAY-FIRMA-A⟧ (29/08) — SI ARMA SOLO SU UN CAMBIO REALE. Prima
        //    il marker si armava anche sull'emissione di SOTTOSCRIZIONE (un
        //    @Published emette il valore corrente al subscribe — ⓘ sorgentato
        //    più sopra): al rientro su uno show che suona, il primo tick
        //    diventava così una FALSA ancora e il contatore ripartiva da capo
        //    nella sezione — il disallineamento visto sul device il 29/08.
        //    L'emissione iniziale ora REGISTRA l'indice senza armare; ogni
        //    transizione vera arma identica a prima.
        .onReceive(runner.$currentSectionIdx) { idx in
            if let last = lastSeenSectionIdx, last != idx {
                pendingSectionStart = true
            }
            lastSeenSectionIdx = idx
        }
        // A432 · PARTE 2b (P10; referto A424 par. 3.3 b, passo 4) — IL RIALLINEO DEL FOLLOWER. Dopo un buco il motore
        // può rinominare i suoi battiti sul conto della band, anche in un'altra sezione e senza un confine di sezione
        // suo: manda qui la sezione, il prossimo tick e il battito della sezione che quel tick porta. L'ancora della
        // battuta si rifà con l'identità di sempre (`sectionStartTick = tick − sectionBeat + 1`, come all'ancora del
        // montaggio): il prossimo tick mostra la battuta e il battito della band. Senza questo passo il primo tick dopo
        // il cambio di `currentSectionIdx` diventerebbe «battuta 1» (il marker qui sopra). L'ultima scrittura rende
        // innocuo l'ordine con cui arriva il cambio dell'indice del runner: se arriva dopo, l'indice è già quello e il
        // marker non si arma; se è arrivato prima, il marker si abbassa qui. Solo stato della vista: nessun disegno nuovo.
        .onReceive(audioEngine.sectionRealignSubject) { realign in
            sectionStartTick = realign.sectionStartTick
            pendingSectionStart = false
            barAnchorValid = true
            lastSeenSectionIdx = realign.sectionIdx
        }
        .onReceive(audioEngine.$audioMode) { mode in
            session.isProMode = mode == .pro
        }
        // RIENTRO-P1 (b) — il contatore durante il giro d'attesa d'ingresso: vedi
        // `joinWaitChanged`, fuori dal body.
        .onReceive(audioEngine.$isWaitingForLinkDownbeat) { waiting in
            joinWaitChanged(waiting)
        }
        // P2 — Fade SINCRONIZZATO segmento+LED a fine sezione NATURALE (autostop L1.a).
        // sectionHold=true tiene acceso il segmento durante la finestra di fade
        // (override del gate state==.playing). Dopo durata-beat al BPM corrente,
        // sectionHold=false E beatActive=0 dispatchati nello stesso istante:
        // segmento e LED si spengono INSIEME, esattamente quello che serve a fine
        // sezione naturale ("metronomo e segmento si comportano insieme").
        // Stop manuale: NON emette il subject — segmento si spegne subito al
        // .stopped (Test 4 verde) e LED resta da TD#10.
        // Guard su .stopped: se l'utente preme Play durante il fade, lo switch
        // su .playing ha gia' resettato sectionHold; questo asyncAfter diventa
        // un no-op silenzioso.
        .onReceive(audioEngine.sectionEndedSubject) { _ in
            sectionHold = true
            let beatDurationSeconds = 60.0 / max(audioEngine.currentBPM, 1)
            DispatchQueue.main.asyncAfter(deadline: .now() + beatDurationSeconds) {
                if case .stopped = session.playbackState {
                    sectionHold = false
                    session.beatActive = 0
                }
            }
        }
        // ⚠️ MARCATURA A337 (09/09/2026) — L'OBSERVER DESCRITTO NEL CARTELLO QUI
        //    SOTTO NON VIVE PIU' IN QUESTA VISTA. `.onReceive(audioEngine.
        //    linkStartedSubject)` e la sua closure a tre rami sono TRASLOCATE
        //    nella stanza — `QLiveSession.attachDirectorPlay(audioEngine:)` —
        //    e muoiono con lei, non con la schermata: col player chiuso il Play
        //    del Direttore ora trova chi consegna la struttura al motore
        //    (`TD-follower-parte-cieco-a-player-chiuso`). La guardia
        //    `session.playbackState != .playing` NON e' stata traslocata: a
        //    player chiuso il mirror di `$playbackState` qui sopra non gira, e
        //    da A242 la sessione sopravvive — un `.playing` stantio avrebbe
        //    bloccato la ri-orchestrazione. Deduplica: gate del motore
        //    `_linkStartEmitInFlight` (referto A337 §1). Il cartello sotto resta
        //    come storia: si marca, non si riscrive. Il mirror `$playbackState`
        //    (`.onReceive` piu' sopra) NON e' toccato — atomo a se'.
        // CD-6 / Bug 4 fix (28/05/2026) — Observer Opzione C orchestrazione
        // cross-device. AudioEngine emette `linkStartedSubject` dal callback
        // Link `set_start_stop_callback` (chiamata a `link_engine_set_start_stop_callback` in AudioEngine.swift)
        // DOPO `engine.start()` quando un Director peer ha premuto Play e
        // il nostro engine flippa da non-playing a starting. Qui orchestriamo
        // la sezione corrente: in `.standby` `runner.startCurrentSong(...)`
        // (preserva `currentSongIdx`), altrimenti `runner.startSetlist(...)` che
        // resetta indici a 0 e fa il setup completo (setBeatsPerBar,
        // setAccentPattern, loadSection, setBPM) — senza questo il Follower
        // partirebbe audio ma `_sectionTotalBeats=0` → counter all'infinito
        // + nome canzone vuoto (Problema B / Bug 4).
        //
        // Gate idempotenza Q-D3 ratificato: se siamo già in `.playing` —
        // o perché un precedente callback ha già orchestrato (transizione
        // .waitingForDirector → .playing tramite startSetlist →
        // audioEngine.start → `.onReceive(audioEngine.$playbackState)`
        // riga ~165 mirrora su session), o perché Q-B è sorgente Direttore
        // (in quel caso il callback non arriva neanche: guard early-return
        // AudioEngine.swift riga ~432) — return silenzioso per evitare
        // doppio reset indici runner (ramo `else`: `startSetlist` resetta
        // `currentSongIdx=0` `currentSectionIdx=0` — Q-D3 Read).
        //
        // SwiftUI `.onReceive(...)` gestisce automaticamente il cancellable
        // (subscription legata al lifetime della view), nessun
        // `AnyCancellable` manuale necessario.
    }

    // MARK: - RIENTRO-P1 (b) — il contatore durante il giro d'attesa d'ingresso

    /// Collaudo del 17/09/2026 su `c21fbef`, giro G2 e (parole di Mauro): il Direttore ferma
    /// a «8 di 12» e riparte; per tutto il giro d'attesa l'iPad mostra ancora «8 di 12», poi
    /// entra e mostra «2 di 12». Causa, misurata (referto A364, §5.k): durante l'attesa
    /// d'ingresso non arrivano tick, e `session.currentBar` conserva l'ultimo valore — lo
    /// specchio di `.stopped` qui sopra spegne solo `beatActive`.
    /// ⇒ Quando il motore dichiara l'attesa (`isWaitingForLinkDownbeat` vero, scritto da
    /// `AudioEngine.armSharedJoin`) contatore e LED si SPENGONO e l'ancora si invalida:
    /// trattini, cioè la resa «spento» che questa vista usa già (⟦DISPLAY-FIRMA-A⟧, verdetto
    /// CD 28/08: `current == 0` ⇒ «—»). Al primo tick dell'ingresso il ramo `tickN == 1` del
    /// tick handler riconquista l'ancora con `startBeatOffset` e scrive il numero vero.
    /// Solo Layer 3: nessuna riga del motore cambia per questo. L'emissione di
    /// sottoscrizione e il ritorno a falso non fanno niente.
    private func joinWaitChanged(_ waiting: Bool) {
        guard waiting else { return }
        os_log("[Q-BEATS][RIENTRO-P1] giro d'attesa d'ingresso - contatore e LED spenti (era battuta:%d)",
               log: .default, type: .default, session.currentBar)
        session.currentBar = 0
        session.beatActive = 0
        barAnchorValid = false
    }

    // MARK: - A386 · B2b — il velo del Follower: decisione, tocco sulla lista, Stop, strumentazione

    /// La decisione del velo del Follower, dallo stesso ingresso per tutte le facce: il motore
    /// (stato e ragione della macchina, insieme in `followerSync`; «sento il Direttore»,
    /// «Searching…», Start Stop Sync,
    /// sessione Link in moto — tutti `@Published` osservati da questa vista), la stanza (la
    /// proposta) e il runner (la scaletta). «Show aperto» è la presenza del runner nello slot:
    /// l'unico segnale che la stanza sa dare, e dentro il player è sempre vero (gate
    /// `.metronome`). `nil` a chi comanda il trasporto: velo e fascia di sempre.
    /// ⚠️ A386 · B2c (§3.f) — stato, ragione, «sento il Direttore», «Searching…» e «band playing»
    ///    si leggono da UN valore solo (`followerSync`), letto UNA volta qui: il motore lo scrive
    ///    una volta per passo, e la faccia non si calcola più con uno di loro nuovo e gli altri
    ///    vecchi (collaudo, log A1: «ready … signalOKBandPlaying» un fotogramma prima di «inSync»).
    ///    Start Stop Sync resta a parte: è un interruttore dell'utente, non cambia con la macchina.
    private func followerVeilDecision() -> FollowerVeilDecision? {
        guard audioEngine.followerDecision.isFollower else { return nil }
        let sync = audioEngine.followerSync
        return FollowerVeilDecision(state: sync.state,
                                    reason: sync.outReason,
                                    showOpen: room.runner != nil,
                                    directorHeard: sync.directorHeard,
                                    searching: sync.directorSearching,
                                    startStopSyncEnabled: audioEngine.linkStartStopSyncEnabled,
                                    linkSessionPlaying: sync.linkSessionPlaying,
                                    proposal: room.rientraProposal,
                                    songNames: runner.songNames)
    }

    /// Il tocco su una riga della scaletta (Join o RIENTRA): arma, non parte. Va alla stanza,
    /// l'unica porta per armarsi (`QLiveSession.armRientra` → `AudioEngine.followerArm` →
    /// macchina, R1). ⛔ Nessuna chiamata a `start()`, `startCurrentSong` o `startCurrentSection`:
    /// la partenza resta il Play del Direttore attraverso la macchina. La riga di log del tocco
    /// (canzone, Join/Rejoin, esito) la scrive il motore, dove si decide.
    private func songTapped(_ idx: Int) {
        room.armRientra(songIdx: idx, audioEngine: audioEngine)
    }

    /// Lo Stop a pressione della fascia DA SOLO è scattato (0,6 s): alla stanza, l'unica porta
    /// dello Stop del musicista. La macchina chiude la canzone sul runner (`stopAndArmNext`).
    private func holdStopFired() {
        room.followerMusicianStop(audioEngine: audioEngine)
    }

    /// Una riga a ogni cambio di faccia del Follower: faccia, stato, ragione, slot E, proposta
    /// con la sua forma (o la canzone armata).
    private func followerFaceChanged(_ veil: FollowerVeilDecision?) {
        guard let veil else { return }
        let proposal = room.rientraProposal
        os_log("[Q-BEATS][2D][VELO] faccia:%{public}@ stato:%{public}@ ragione:%{public}@ slotE:%{public}@ proposta:%{public}@ forma:%{public}@ evidenziata:%{public}@ intestazione:%{public}@",
               log: .default, type: .default,
               String(describing: veil.face),
               String(describing: audioEngine.followerSync.state),
               String(describing: audioEngine.followerSync.outReason),
               veil.slotE.map { String(describing: $0) } ?? "nessuno",
               proposal.songIdx.map { String($0) } ?? "nessuna",
               String(describing: proposal.form),
               veil.highlightedRow.map { String($0) } ?? "nessuna",
               veil.headingLine ?? "-")
    }

    // MARK: - A355 — il velo: strumentazione passiva e tocco, fuori dal body

    /// A ogni comparsa del velo: ruolo, caso, indice di sezione, nome vuoto sì/no.
    /// A360 — e la regola con i suoi quattro ingressi, così il collaudo legge da dove
    /// viene il ruolo (ruolo scelto, Link dell'utente, interruttore dell'app, collegato).
    private func veilShown(_ veil: StandbyOverlayDecision, _ rule: FollowerDecision) {
        os_log("[Q-BEATS][A355] velo - ruolo:%{public}@ caso:%{public}@ sectionIdx:%d nomeVuoto:%{public}@",
               log: .default, type: .default,
               veil.isFollower ? "follower" : "comanda",
               veil.hasResumePoint ? "ripresa" : "partenza",
               runner.currentSectionIdx,
               veil.sectionNameIsBlank ? "si" : "no")
        os_log("[Q-BEATS][A360] velo - regola: ruolo:%{public}@ linkUtente:%{public}@ linkApp:%{public}@ collegato:%{public}@ -> follower:%{public}@ nessunoCollegato:%{public}@",
               log: .default, type: .default,
               String(describing: rule.role),
               rule.userLinkEnabled ? "acceso" : "spento",
               rule.appLinkEnabled ? "acceso" : "spento",
               rule.anyPeerConnected ? "si" : "no",
               rule.isFollower ? "si" : "no",
               rule.nobodyConnected ? "si" : "no")
    }

    /// Al tocco sul velo. Chi comanda il trasporto (Direttore, Solo) riparte dal
    /// ramo che il punto di ripresa decide — nessuna seconda condizione. Il
    /// Follower non fa partire niente: il tocco sul velo gli è tolto (LIBRO
    /// 2026-09-11 «CRITERIO GENERALE DEL PERIMETRO DEL FOLLOWER»), la sua uscita è
    /// la freccia (LIBRO 2026-09-09/11 «PERIMETRO DEL FOLLOWER A SHOW ATTIVO») e il
    /// RESUME glielo dà il Direttore (LIBRO 2026-09-09/11 «IL COMANDO DEL DIRETTORE
    /// FA RIPARTIRE ANCHE IL FOLLOWER»; il ramo sta in `QLiveSession.orchestrateDirectorPlay`).
    /// A429 — `origin`: quella del tocco («velo») o del pedale («pedale», dalla porta del player): la riga [A355] esce
    /// come prima, e chiamata dal pedale porta in coda « origine:pedale». Torna l'esito per la riga [PEDALE].
    @discardableResult
    private func veilTapped(_ veil: StandbyOverlayDecision, origin: String) -> String {
        let ramo: String
        if veil.isFollower {
            ramo = "nessuna azione"
        } else if veil.hasResumePoint {
            ramo = "sezione"
        } else {
            ramo = "canzone"
        }
        os_log("[Q-BEATS][A355] tocco sul velo - ruolo:%{public}@ ramo:%{public}@ sectionIdx:%d%{public}@",
               log: .default, type: .default,
               veil.isFollower ? "follower" : "comanda", ramo, runner.currentSectionIdx,
               PedalPressDecision.originSuffix(origin))
        guard !veil.isFollower else { return "nessuna azione" }
        if veil.hasResumePoint {
            runner.startCurrentSection(audioEngine: audioEngine, session: session)
            return "runner.startCurrentSection"
        } else {
            runner.startCurrentSong(audioEngine: audioEngine, session: session)
            return "runner.startCurrentSong"
        }
    }

    // MARK: - SOLO-G1-PEZZO-1-M2 · A397 — la composizione, la console, il pannello del mixer, le spie, il lampo

    /// La composizione scelta dalla regola del ruolo, alla prima comparsa e a ogni cambio.
    private func compositionChanged(_ role: PlayerRole) {
        os_log("[Q-BEATS][SOLO-M2][COMPOSIZIONE] ruolo:%{public}@ composizione:%{public}@",
               log: .default, type: .default, role.rawValue, role == .solo ? "K" : "oggi")
    }

    /// Area utile e fattore alla prima comparsa di K (decisione D4).
    private func soloAreaShown(_ g: SoloPlayerGeometry) {
        guard !soloAreaLogged else { return }
        soloAreaLogged = true
        os_log("[Q-BEATS][SOLO-M2][AREA] area utile:%.1fx%.1f fattore:%.4f cornice:%.1fx%.1f origine:%.1f,%.1f",
               log: .default, type: .default,
               g.usableWidth, g.usableHeight, g.scale, g.frame.width, g.frame.height, g.frame.x, g.frame.y)
    }

    /// Un tocco sulla console B: l'azione viene dalle stesse facce che il tocco ha visto (D5); le chiamate sono
    /// quelle di oggi della fascia di chi comanda (`TransportView`): Stop → `audioEngine.stop()`, Play →
    /// `runner.startCurrentSection`; il Mixer apre e chiude il pannello (D1); Kill spento e List mode non fanno
    /// niente (Kill acceso chiamerebbe `stopBacktrack`, come oggi, ma nel Giro 1 la base nel player non suona).
    /// A429 — `origin`: quella del tocco («console») o del pedale («pedale», solo il tasto centrale a Play, dalla porta
    /// del player): la riga [SOLO-M2][CONSOLE] esce come prima, e chiamata dal pedale porta in coda « origine:pedale».
    /// Torna l'esito per la riga [PEDALE].
    @discardableResult
    private func consoleKeyTouched(_ key: SoloConsoleKey, faces: SoloConsoleFaces, origin: String) -> String {
        let action = SoloConsoleDecision.action(for: key, faces: faces)
        let keyName: String
        switch key {
        case .center: keyName = faces.center == .stop ? "stop" : "play"
        case .mixer: keyName = "mixer"
        case .kill: keyName = "kill"
        case .listMode: keyName = "list-mode"
        }
        let outcome: String
        switch action {
        case .stop:
            audioEngine.stop()
            outcome = "audioEngine.stop()"
        case .start:
            runner.startCurrentSection(audioEngine: audioEngine, session: session)
            outcome = "runner.startCurrentSection"
        case .toggleMixer:
            // Il tasto sta nella console, che c'è solo in K e in H: il cancello di stato è la console stessa.
            if session.showMixer {
                closeMixer(cause: .key)
            } else {
                openMixer(cause: .key, gatedByState: false)
            }
            outcome = session.showMixer ? "pannello aperto" : "pannello chiuso"
        case .killBacktrack:
            audioEngine.stopBacktrack()
            outcome = "audioEngine.stopBacktrack()"
        case .none:
            outcome = "nessuna azione"
        }
        os_log("[Q-BEATS][SOLO-M2][CONSOLE] tocco:%{public}@ esito:%{public}@%{public}@",
               log: .default, type: .default, keyName, outcome, PedalPressDecision.originSuffix(origin))
        return outcome
    }

    /// Il pannello del mixer si è aperto o chiuso: una riga con la causa vera (`MixerCause`: tasto, zona-sopra,
    /// tocco-pannello, maniglia, trascinamento-giu, trascinamento-su, montaggio, standby, fine-scaletta,
    /// follower-fuori; «sconosciuta» se nessuno l'ha nominata). Dopo la riga la causa torna «sconosciuta».
    /// ⚠️ A398 — «gesto-fascia» non esiste più: la maniglia e i trascinamenti della fascia passano da `openMixer`.
    private func mixerChanged(open: Bool) {
        os_log("[Q-BEATS][SOLO-M2][MIXER] pannello:%{public}@ causa:%{public}@",
               log: .default, type: .default, open ? "aperto" : "chiuso", mixerCause)
        mixerCause = MixerCause.unknown.rawValue
    }

    /// D2 (a): il pannello si chiude da sé a ogni ingresso in `.standby` e in `.fineSetlist`, dove velo e fine
    /// scaletta coprono console e fascia. In `.overlayStop` resta com'è (decisione b del cancello A397).
    private func mixerAutoClose(for state: LivePlaybackState) {
        switch state {
        case .standby: closeMixer(cause: .standby)
        case .fineSetlist: closeMixer(cause: .endOfSetlist)
        default: break
        }
    }

    /// SOLO-G1-PEZZO-1-M3 · A398 — L'UNICA PORTA CHE APRE IL PANNELLO. Decisione del referee (M3 §3.9 a): il pannello
    /// non si apre dove non si può chiudere. Le aperture di Direttore e Follower (il trascinamento in giù, la
    /// maniglia, il trascinamento in su) passano dal cancello di stato (`MixerOpenDecision`: non in `.standby` né in
    /// `.fineSetlist`; in `.overlayStop` resta tutto com'è); il tasto Mixer del Solo sta nella console, che c'è solo
    /// in K e in H, e la console è il suo cancello. Un'apertura rifiutata si scrive nel log.
    private func openMixer(cause: MixerCause, gatedByState: Bool) {
        if gatedByState && !MixerOpenDecision.canOpen(in: session.playbackState) {
            os_log("[Q-BEATS][SOLO-M3][MIXER] apertura rifiutata causa:%{public}@ stato:%{public}@",
                   log: .default, type: .default, cause.rawValue, String(describing: session.playbackState))
            return
        }
        guard !session.showMixer else { return }
        mixerCause = cause.rawValue
        session.showMixer = true
    }

    /// L'unica porta che chiude il pannello, con la causa vera.
    private func closeMixer(cause: MixerCause) {
        guard session.showMixer else { return }
        mixerCause = cause.rawValue
        session.showMixer = false
    }

    /// Il tocco su List mode di Direttore e Follower: nessuna azione (come EMERG oggi), una riga nel log.
    private func listModeTouched() {
        let role = PlayerRoleDecision.playerRole(role: audioEngine.currentLinkMode, userLinkEnabled: audioEngine.linkUserEnabled)
        os_log("[Q-BEATS][SOLO-M3][LIST-MODE] ruolo:%{public}@ esito:%{public}@",
               log: .default, type: .default, role.rawValue, "nessuna azione")
    }

    /// Lo stato dell'apparecchio al montaggio del player, per il copione del collaudo (M3 §3.12): ruolo scelto, Link
    /// dell'utente, Link dell'app, Start Stop Sync, composizione (K oppure oggi). `CFBundleVersion` è fisso a 142: le
    /// righe [SOLO-M3] sono il segno che sul telefono c'è l'app nuova.
    private func playerMounted() {
        let role = PlayerRoleDecision.playerRole(role: audioEngine.currentLinkMode, userLinkEnabled: audioEngine.linkUserEnabled)
        os_log("[Q-BEATS][SOLO-M3][MONTAGGIO] ruolo:%{public}@ linkUtente:%{public}@ linkApp:%{public}@ startStopSync:%{public}@ composizione:%{public}@",
               log: .default, type: .default,
               audioEngine.currentLinkMode.rawValue,
               audioEngine.linkUserEnabled ? "acceso" : "spento",
               audioEngine.linkEnabled ? "acceso" : "spento",
               audioEngine.linkStartStopSyncEnabled ? "acceso" : "spento",
               role == .solo ? "K" : "oggi")
    }

    /// Le spie: una riga alla prima comparsa e a ogni cambio di faccia o di striscia.
    private func statusLightsChanged(_ lights: StatusLights) {
        os_log("[Q-BEATS][SOLO-M2][SPIE] link:%{public}@ wifi:%{public}@ midi:%{public}@ striscia:%{public}@",
               log: .default, type: .default,
               lights.link.map { String(describing: $0) } ?? "nascosta",
               String(describing: lights.wifi),
               String(describing: lights.midi),
               lights.strip ?? "-")
    }

    /// Il lampo della spia MIDI (punto 98): il pallino si spegne per `QLiveSolo.Status.lampOffSeconds` e torna.
    /// Un impulso per azione del pedale che agisce (`MIDILampDecision`, dal motore); il gettone scarta la
    /// riaccensione di un lampo superato da uno nuovo. Niente sul thread di CoreMIDI né su audioQueue: il segnale
    /// arriva già sul main, e lo spegnimento è un rinvio sul main, come il lampo di KILL BASE di oggi.
    private func midiLampFired() {
        midiLampToken += 1
        let token = midiLampToken
        midiLampOff = true
        DispatchQueue.main.asyncAfter(deadline: .now() + QLiveSolo.Status.lampOffSeconds) {
            if midiLampToken == token { midiLampOff = false }
        }
    }

    // MARK: - SOLO-G1-PEZZO-1-M3 · A398 — gli schermi del Solo: il tocco sul velo, le righe di log

    /// Il tocco sul velo: su V1/V2 fa partire la canzone con la chiamata di oggi (`runner.startCurrentSong`, come
    /// `veilTapped`); su H non fa niente (punto 87) e si scrive solo nel log. L'esito lo decide `SoloScreen.tap`.
    /// A429 — `origin`: quella del tocco («velo») o del pedale («pedale», solo V1/V2, dalla porta del player): le righe
    /// [SOLO-M3][VELO] escono come prima, e chiamate dal pedale portano in coda « origine:pedale». Torna l'esito per la
    /// riga [PEDALE].
    @discardableResult
    private func soloVeilTapped(_ screen: SoloScreen, origin: String) -> String {
        switch screen.tap {
        case .startSong:
            os_log("[Q-BEATS][SOLO-M3][VELO] tocco schermo:%{public}@ esito:%{public}@%{public}@",
                   log: .default, type: .default, Self.screenName(screen.kind), "runner.startCurrentSong",
                   PedalPressDecision.originSuffix(origin))
            runner.startCurrentSong(audioEngine: audioEngine, session: session)
            return "runner.startCurrentSong"
        case .none:
            os_log("[Q-BEATS][SOLO-M3][VELO] tocco schermo:%{public}@ esito:%{public}@%{public}@",
                   log: .default, type: .default, Self.screenName(screen.kind), "nessuna azione",
                   PedalPressDecision.originSuffix(origin))
            return "nessuna azione"
        }
    }

    /// Ogni schermo del Solo che compare: lo schermo (V, H, K, V4, overlayStop), l'indice e il nome della sezione
    /// come è scritta, corpo e righe del nome sui veli (0 dove il nome non c'è), tempo e metrica, la testata.
    /// ⚠️ A405 (15/10/2026) — LO SCHERMO DELLA RIGA SI RIFÀ QUI, dallo stato di adesso, con gli stessi ingressi del
    ///    blocco `soloScreen` del body: quello che arriva da chi chiama può essere vecchio, e non si legge. Misurato nei
    ///    registri del collaudo A403: `onChange(of: soloScreen.kind)` consegna lo schermo di prima (all'arrivo di K la
    ///    riga diceva V o H con `nomeCorpo:0`; alla fine scaletta K invece di V4); il primo H dopo il montaggio
    ///    consegna l'H del montaggio (tempo 121 della prima canzone, mentre a schermo c'era il 120 della terza). Corpo,
    ///    righe e puntini del nome restano quelli del velo che li ha misurati, e solo se lo schermo di adesso è un velo.
    private func soloScreenShown(_ fromCaller: SoloScreen, texts: SoloVeilTexts?) {
        // A429 — gli stessi ingressi di prima, da `liveSoloScreen()`.
        let screen = liveSoloScreen()
        let veilTexts = (screen.kind == .veil || screen.kind == .resume) ? texts : nil
        let sectionWritten: String = screen.relationSection
            ?? SectionNameDecision.displayName(runner.currentSection?.name ?? "", numberInSong: runner.currentSectionIdx + 1)
        os_log("[Q-BEATS][SOLO-M3][SCHERMO] schermo:%{public}@ sezioneIdx:%d sezione:%{public}@ nomeCorpo:%d nomeRighe:%d puntini:%{public}@ tempo:%{public}@ testata:%{public}@",
               log: .default, type: .default,
               Self.screenName(screen.kind),
               runner.currentSectionIdx,
               sectionWritten,
               veilTexts.map { Int($0.name.size.rounded()) } ?? 0,
               veilTexts?.name.lineCount ?? 0,
               (veilTexts?.name.truncated ?? false) ? "si" : "no",
               screen.tempoLine.isEmpty ? "-" : screen.tempoLine,
               screen.headerTitle.isEmpty ? "-" : screen.headerTitle)
    }

    private static func screenName(_ kind: SoloScreenKind) -> String {
        switch kind {
        case .veil: return "V"
        case .resume: return "H"
        case .playing: return "K"
        case .endShow: return "V4"
        case .overlayStop: return "overlayStop"
        }
    }

    /// La fine scaletta, col ruolo e con la testata (col nome dello show o senza).
    private func endShowShown(role: PlayerRole, title: String) {
        os_log("[Q-BEATS][SOLO-M3][FINE-SCALETTA] ruolo:%{public}@ testata:%{public}@",
               log: .default, type: .default, role.rawValue, title.isEmpty ? "vuota" : "show:" + title)
    }

    /// Una volta per montaggio: i cinque caratteri del pezzo del testo si risolvono in CoreText (il nome PostScript
    /// chiesto torna; `CoreTextWidthMeasurer.resolves`).
    private func soloFontsChecked() {
        guard !soloFontsLogged else { return }
        soloFontsLogged = true
        let measurer = CoreTextWidthMeasurer.shared
        let report = SoloFonts.all.map { "\($0):\(measurer.resolves($0) ? "ok" : "MANCA")" }.joined(separator: " ")
        os_log("[Q-BEATS][SOLO-M3][CARATTERI] %{public}@", log: .default, type: .default, report)
    }

    // MARK: - A429 (08/11/2026) — lo schermo di adesso e la porta del pedale del player (mandato A429, par. 2.3; seguito 1)

    /// Lo schermo del Solo: la regola dello schermo (`SoloScreenDecision`) con gli ingressi letti adesso, gli stessi che
    /// il body usava (e la riga dello schermo, A405). Lo leggono il body, `soloScreenShown` e la porta del pedale.
    private func liveSoloScreen() -> SoloScreen {
        SoloScreenDecision.screen(state: session.playbackState,
                                  sectionIndex: runner.currentSectionIdx,
                                  sectionName: runner.currentSection?.name,
                                  currentSongName: runner.currentSong?.name,
                                  showName: room.showName,
                                  songNameInMotion: session.currentSongName,
                                  songNumber: SongNameDecision.numberInShow(playingIndex: runner.currentSongIdx,
                                                                            rowNumbers: room.songRowNumbers),
                                  displayWritten: session.macroBarCurrent > 0,
                                  sectionBPM: runner.currentSection?.bpm,
                                  sectionBeatsPerBar: runner.currentSection?.beatsPerBar,
                                  sectionBeatUnit: runner.currentSection?.beatUnit)
    }

    /// Le facce della console del Solo (`SoloConsoleDecision`), con gli ingressi di prima: `isPlaying` (D5), la base che
    /// nel player non suona (A387 §2.2), il pannello del mixer. Le leggono il body e la porta del pedale.
    private func liveConsoleFaces() -> SoloConsoleFaces {
        // A437 (mandato A437, par. 2.2; P22, la (b)) — nella pausa della ripresa del Solo la faccia resta Stop: il tocco
        // ferma e chiude la ripresa.
        SoloConsoleDecision.faces(transportRunning: audioEngine.isPlaying || audioEngine.soloResumePending,
                                  backtrackPlaying: false,
                                  mixerOpen: session.showMixer)
    }

    /// Il velo di Direttore e Follower in `.standby` (`StandbyOverlayDecision`), con gli ingressi di prima. Lo leggono il
    /// body e la porta del pedale.
    private func standbyVeil(nextSong: String) -> StandbyOverlayDecision {
        StandbyOverlayDecision(
            currentSectionIdx: runner.currentSectionIdx,
            currentSectionName: runner.currentSection?.name ?? "",
            songName: nextSong,
            isFollower: audioEngine.followerDecision.isFollower,
            tempoLine: SoloScreenDecision.tempoLine(bpm: runner.currentSection?.bpm,
                                                    beatsPerBar: runner.currentSection?.beatsPerBar,
                                                    beatUnit: runner.currentSection?.beatUnit))
    }

    /// ⚠️ RISCRITTO A429 · SEGUITO 2, c'era «La porta si apre quando il player compare (col gettone che la chiude) e si
    /// chiude quando sparisce.»: ⚠️ RISCRITTO A429 · SEGUITO 3, c'era «la porta si apre quando il player compare (col
    /// gettone che la chiude) e si chiude quando sparisce, oppure prima, quando la fine scaletta chiude lo show
    /// (`leaveEndShow`, sotto).»: la porta si apre quando il player compare (col gettone che la chiude) e si chiude quando
    /// sparisce, oppure prima: a ogni cambio di pagina della stanza (`QLiveRootView.navigate(to:)` →
    /// `AudioEngine.closeAllPedalDoors`) e, un passo prima ancora, quando la fine scaletta chiude lo show (`leaveEndShow`,
    /// sotto). Un `onAppear`
    /// ripetuto senza `onDisappear` chiude prima la porta di prima.
    private func pedalDoorOpened() {
        if let old = pedalDoorToken { audioEngine.closePedalDoor(old) }
        pedalDoorToken = audioEngine.openPedalDoor(AudioEngine.PedalDoor(
            screen: { pedalScreen() },
            press: { command, origin in pedalPress(command, origin: origin) }))
    }

    private func pedalDoorClosed() {
        guard let token = pedalDoorToken else { return }
        audioEngine.closePedalDoor(token)
        pedalDoorToken = nil
    }

    /// A429 · SEGUITO 2 (08/11/2026) — l'uscita dalla fine scaletta (V4, `EndShowView`): chiude prima la porta del pedale
    /// del player e poi chiama la chiusura data: `onEndShow` (BACK TO SHOWS, col dito e col pedale) o `onExit` (la freccia
    /// «<»). Sulla fine scaletta tutte e due chiudono lo show (`QLiveRootView.endShowAndLeave`; `leavePlayer`, ramo
    /// `.fineSetlist`), che mette la sessione a `.stopped` e toglie il runner alla stanza: ⚠️ RISCRITTO A429 · SEGUITO 3,
    /// c'era «da li' all'`onDisappear` la porta aperta leggerebbe `.stopped` (la fascia sul Direttore, lo schermo H con la
    /// console a Play sul Solo), e un secondo colpo di pedale farebbe partire il click sul runner che la vista tiene
    /// ancora.»: senza una porta chiusa, da li' all'`onDisappear` la porta aperta leggerebbe `.stopped` (la fascia sul
    /// Direttore, lo schermo H con la console a Play sul Solo), e un secondo colpo di pedale farebbe partire il click sul
    /// runner che la vista tiene ancora. Da A429 · seguito 3 le porte le chiude tutte `QLiveRootView.navigate(to:)`, a ogni
    /// cambio di pagina (`AudioEngine.closeAllPedalDoors`): questa e' una seconda serratura, un passo prima di
    /// `navigate(to:)`, e resta. Con la porta chiusa il pedale
    /// trova «schermo:nessuna-porta»; l'`onDisappear` dopo non trova piu' il gettone. Per il dito non cambia niente di
    /// visibile: le chiusure sono le stesse di prima.
    private func leaveEndShow(_ close: () -> Void) {
        pedalDoorClosed()
        close()
    }

    /// Cosa mostra adesso il player, letto all'atto del pedale da fonti vive (nessuna copia presa all'apertura): il bivio
    /// della stanza, il foglio dell'import, il ruolo, e poi lo schermo del Solo con le sue facce, oppure — per Direttore
    /// (e Follower, che qui non arriva) — il pannello del mixer, che copre la fascia, e lo stato della sessione col velo.
    /// Nel Solo il pannello del mixer non copre la console (BOX5, decisione 9) e non conta.
    private func pedalScreen() -> PedalScreen {
        if room.bivioAperto { return .covered(.bivio) }
        if ImportSheetPresence.shared.isOpen { return .covered(.importSheet) }
        let role = PlayerRoleDecision.playerRole(role: audioEngine.currentLinkMode,
                                                 userLinkEnabled: audioEngine.linkUserEnabled)
        if role == .solo {
            return .solo(screen: liveSoloScreen(), faces: liveConsoleFaces())
        }
        if session.showMixer { return .covered(.mixer) }
        let state = session.playbackState
        if case .standby(let nextSong) = state {
            return .director(state: state, veil: standbyVeil(nextSong: nextSong))
        }
        return .director(state: state, veil: nil)
    }

    /// Preme il comando con la funzione del tocco, col comando che porta lo schermo letto adesso (il velo, lo schermo, le
    /// facce). Torna l'esito per la riga [PEDALE].
    private func pedalPress(_ command: PedalCommand, origin: String) -> String {
        switch command {
        case .directorVeil(let veil):
            return veilTapped(veil, origin: origin)
        case .soloVeil(let screen):
            return soloVeilTapped(screen, origin: origin)
        case .consoleCenter(let faces):
            return consoleKeyTouched(.center, faces: faces, origin: origin)
        case .directorStrip:
            return TransportView.commandStripTapped(audioEngine: audioEngine, runner: runner, session: session)
        case .backToShows:
            leaveEndShow(onEndShow)
            return "onEndShow"
        case .directorSilenceTap, .handleStopInSilence, .stop, .resume, .startShow:
            return "comando-di-un-altro-schermo"
        }
    }

    private func accentPatternToStrings(_ pattern: [UInt8]) -> [String] {
        pattern.map { value in
            switch value {
            case 2:  return "accent"
            case 1:  return "beat"
            default: return "subdiv"
            }
        }
    }

    // SOLO-G1-PEZZO-1-M1 · A394 — `timeSigString(for:)` è uscita: ricavava la metrica dal solo numero
    // di battiti e scriveva 6/4 come «6/8» e 5/8, 7/8, 9/8, 11/8 con «/4» (A393 §2.3). La metrica la
    // scrive `MeterLabel` (Models/, col suo banco) dai due numeri della sezione, nei tre punti di sempre.


}

private struct HandleStripView: View {
    var body: some View {
        VStack {
            Spacer()
            RoundedRectangle(cornerRadius: 1.5)
                .fill(Color.white.opacity(0.20))
                .frame(width: 32, height: 3)
            Spacer()
        }
    }
}
