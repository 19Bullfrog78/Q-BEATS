import SwiftUI
import os

// MARK: - QLiveShowDetailView — Q-Live › Show Detail (frame ③, read-only) · ⟦S5a⟧
//
// Contratto vivo (freeze CD): DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html @ 9994bc0 — Frame 3
// "Show detail / read-only" (§1.2), Frame F "Empty show detail" (§1.5), Frame G "Show
// all-orphan" (§1.5). Riferimenti per SELETTORE (R7, LIBRO v31): il freeze cresce, le righe
// slittano.
// ⚠️ RESO MAI VISTO A SCHERMO (nessun Xcode in ambiente CC). «CI-verde ≠ chiuso».
//
// REGOLA DI COSTRUZIONE DI QUESTO ATOMO (rilavorazione A53): se un pezzo esiste già costruito
// e ratificato in questa stanza, SI RIUSA; costruirlo a mano è l'eccezione, e va dichiarata.
//   · `.seg-mini` della navbar → `RoomSwitchBar(variant: .segMini)`, come prescrive la scheda
//     dell'atomo (`HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md:300`). Usato, MAI modificato.
//   · Ⓕ show vuoto → `ThisShowIsEmptyState` · Ⓖ tutto-orfano → `NoPlayableSongsEmptyState`
//     (`QLiveEmptyStates.swift`), finora vive solo nel loro PreviewProvider: questo atomo le
//     aggancia per la prima volta a una vista reale. Usate, MAI modificate.
//
// ⛔ ECCEZIONE DICHIARATA — il badge `.ro` è RICOSTRUITO qui, non riusato, e NON per scelta:
//    l'implementazione corretta esiste (`QLiveShowsView.swift:154-172` `roBadge`) ma è una
//    `private var` DENTRO quella struct, e la sua icona (`LockIconShape`, `:353`) è una
//    `private struct` file-scope: nessuna delle due è raggiungibile da un altro file, e
//    renderle internal è fuori dal perimetro autorizzato di questo atomo. Il rimedio durevole
//    è l'ESTRAZIONE in `UI/Components/`, esattamente come fu fatto in S2d per
//    `EmptyStateKit.swift` (stesso identico problema: «duplicarli avrebbe creato due copie
//    destinate a divergere → estratti qui, neutri», `EmptyStateKit.swift:6-8`). Serve un file
//    nuovo in `UI/Components/` = decisione del referee, non di questo atomo. Fino ad allora
//    queste ~20 righe sono una SECONDA COPIA della stessa specifica: se cambia il freeze,
//    cambiano in due posti.
//
// ⚠️ `.songlist` SCORRE (`overflow-y:auto`), NON `overflow:hidden` come il CSS del freeze:
// `LIBRO_MASTRO_QBEATS.md:342` (ratificato 01/08, tre settimane dopo il freeze) VINCE —
// `Setlist.songIDs` è `[UUID]` senza vincolo di cardinalità per costruzione, nessuna altezza
// fissa basta mai. Padding e gap del freeze restano invece in vigore (16pt / 2pt): LIBRO:342
// deroga al SOLO `overflow`.
//
// ⚠️ Caso misto (alcune canzoni orfane, alcune no): SKIP silenzioso delle orfane
// (`resolve(_:).missingIDs`), NESSUN conteggio a schermo — il conteggio «N unavailable» vive
// SOLO nel caso tutto-orfano (`metaText`), dove distingue «show vuoto» da «show con tutte le
// canzoni cancellate», due stati altrimenti identici a schermo. Il badge del misto resta in
// Q-Stage. Semantica di N = RISOLTO (decisione referee D3, A53): questa vista e la lista
// (`QLiveShowsView.showMeta`) contano entrambe i risolti.
// ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.6 e 2.10; Mauro 29/11 D5 punto 138 A; domanda 142). Qui sopra
// «SKIP silenzioso delle orfane», «NESSUN conteggio a schermo — il conteggio «N unavailable» vive SOLO nel caso
// tutto-orfano» e «N = RISOLTO» vanno letti cosi' da A445: le mancanti si saltano ancora (gli orfani sono del mandato 5);
// una canzone presente ma fuori dall'ammissibile resta al suo posto, spenta (numero e nome all'opacita' .4 del «disabled»),
// col triangolo ambra e «Unavailable» al posto di «640 · 4/4», e non suona; i risolti sono le canzoni che suonano (solo le
// ammesse, `QBeatsStore.resolve`); «N unavailable» conta le mancanti PIU' le non ammesse e compare quando nessuna canzone
// suona (`ShowResolution.detailHeadline`). Le righe vengono da `QBeatsStore.detailRows(for:)`; il numero e' la posizione
// fra le righe mostrate.
//
// ⚠️ Tag-rail «R1-pending SOLO LAYOUT»: nessun modello dati tag esiste oggi (stesso stato di
// `isPick` in QLiveShowsView). Lo spazio del rail è riservato (`.crail`, larghezza fissa) ma
// reso SEMPRE trasparente — niente evidenza finta. Il chip `.stag` non ha equivalente onesto
// senza un modello: OMESSO, dichiarato qui.
// ⚠️ `.warn` / `.songrow.warned` (badge «⚠ FILE MISSING») OMESSI: DIFFERITI per mandato
// (scheda ⟦S5⟧, «OPEN … DIFFERITO»). Dichiarati qui perché il freeze del frame ③ li porta.
// ⚠️ `.viewtoggle` (Q-Live view / List view) OMESSO: precedente ratificato Q7
// (`LIBRO_MASTRO_QBEATS.md:272`) — zero canonici prescrivono il comportamento di «List view»,
// e due pillole di cui una accesa sono un interruttore, non un'etichetta. Rientra con l'atomo
// che lo definisce.
//
// ⛔ START INERTE — closure vuota. Eccezione consapevole e dichiarata al divieto CD-Q7 sui
// bottoni morti (LIBRO v31), a vita brevissima: il cablaggio verso `SetlistRunner` è ⟦S5b⟧ —
// stessa forma con cui ⟦S4R⟧ ha lasciato lo slot di `QLiveSession` senza mutatore APPOSTA
// (`QLiveSession.swift:12-15`). Lo stato VISIVO abilitato/disabilitato (token DS opacity 0.4)
// è invece cablato oggi, gattato sul RISOLTO-non-vuoto, non sul numero di righe.
//
// ⚠️ MARCATURA 23/08 — «START INERTE» NON È PIÙ VERO DAL 19/08/2026.
// Lo Start costruisce e consegna il runner: cerca `onStart(SetlistRunner(` più
// sotto in questo file. Commit `7c04bea`. Collaudo su device di Mauro il 23/08:
// da questo pulsante si entra nel player in standby.
// Il testo sopra resta come fu scritto — dichiarava la propria scadenza
// («a vita brevissima») e la scadenza è arrivata.
// ⚠️ Vale anche per il rimando a `QLiveSession.swift:12-15`: quel commento è
// scaduto per lo stesso motivo, ed è marcato in loco.
//
// ⚠️ CARTELLO ⟦PORTA-RIENTRO⟧ (28/08/2026) — L'ISTRUZIONE DI RICERCA DI :62 NON
// TROVA PIÙ NULLA, e va corretta perché è un'istruzione, non un'opinione: la
// stringa `onStart(SetlistRunner(` in questo file NON ESISTE PIÙ. Da oggi il
// runner nasce nella STANZA (`QLiveRootView`, ramo `.detail`) e questa vista
// chiama `onStart()` e basta. ⇒ Cerca `onStart()`, non `onStart(SetlistRunner(`.
// ⛔ Il resto della marcatura del 23/08 REGGE INTATTO: lo Start non è inerte, e
//    da questo pulsante si entra nel player. Cambia CHI costruisce, non che
//    succeda.
//
// ⚠️ `scaleFactor` (D2) — APPLICATO, ma la copertura è PARZIALE PER COSTRUZIONE e va saputo.
// Applicato dove la regola arriva: `BOX5_QBEATS.md:68` scala «font/spacing ≥ 20pt», e in questo
// file l'unico valore ≥20 è il titolo `.dhead .nm` (29pt — A129, era 23pt). Tutto il resto è
// < 20pt e resta assoluto per `BOX5:458`, che esenta anche i 56pt dello Start (hit-target).
// ⛔ COSA NON PUÒ SEGUIRE, e non per mia scelta: i due componenti che questo atomo ha l'ordine
// di USARE-e-NON-MODIFICARE non ricevono `scaleFactor` perché non lo espongono —
// `RoomSwitchBar` (font 10,5pt — A129, era 9pt — tutti < 20: nessun effetto pratico) e soprattutto
// `EmptyStateLayout`, il cui titolo è `Inter-ExtraBold 20pt` (`EmptyStateKit.swift:47`), cioè
// ESATTAMENTE sulla soglia: nelle due empty-state Ⓕ/Ⓖ quel titolo NON scala. Darglielo
// significherebbe modificarli, che è vietato qui.
// ⚠️ Misura di contesto, non alibi: l'intera stanza Q-Live ha oggi ZERO `scaleFactor`
// (QLiveShowsView, QLiveEmptyStates, QLiveKit, MetroFAB, QLiveRootView, RoomSwitchBar,
// EmptyStateKit: 0 occorrenze ciascuno), mentre la Vista LIVE lo usa ovunque (LiveView 14,
// LiveHeaderView 10, FineSetlistView 4). Questo file è quindi il PRIMO della stanza a
// rispettare `BOX5:68`, e la lista fratello (`QLiveShowsView`) resta indietro: debito
// PRE-ESISTENTE, non introdotto qui, da aprire in BUGS al prossimo giro doc.
struct QLiveShowDetailView: View {
    /// A472 (22/12/2026; mandato A472, par. 2.12) — lo show toccato sulla lista, com'era al tocco.
    let chosenSetlist: Setlist
    /// A472 — lo show da mostrare: quello del negozio, se un import l'ha sostituito (`ShowDetailRule`, Models). Si rilegge a
    /// ogni disegno e, per la porta del pedale, all'atto del pedale. ⚠️ CORRETTO A472 — prima: «let setlist: Setlist», la
    /// copia presa al tocco.
    private var setlist: Setlist {
        ShowDetailRule.current(chosen: chosenSetlist, in: store.setlists)
    }
    let onBack: () -> Void

    /// ⟦PORTA-RIENTRO⟧ ③ — l'UNICO bit da cui dipende la PAROLA del bottone:
    /// c'è uno show vivo in stanza, sì o no.
    ///
    /// ⛔ NON dice QUALE show, e non è una semplificazione: `SetlistRunner` non
    /// conserva la setlist — il suo `init` (`SetlistRunner.swift:62-68`) tiene
    /// solo il catalogo risolto — quindi il prodotto, oggi, non sa quale show
    /// stia suonando. Nominarlo esigerebbe una proprietà nuova sul runner, che
    /// questo mandato non tocca. Forma (iii-a), sciolta dal mandato.
    ///
    /// ⚠️ CONSEGUENZA NOTA E GIRATA A CD, non risolta qui: leggendo il dettaglio
    /// dello show B mentre suona lo show A, il bottone dirà «rientra» e porterà
    /// ad A senza dirlo.
    ///
    /// ⚠️ POSIZIONE NON CASUALE: sta PRIMA di `onStart` perché l'ordine di
    /// dichiarazione È la firma dell'init memberwise, e il sito di montaggio
    /// (`QLiveRootView`, ramo `.detail`) passa gli argomenti in quest'ordine.
    let isShowLive: Bool

    /// ⟦S5b⟧ — Start. Il runner si costruisce QUI: questa vista possiede già i due
    /// soli ingredienti che servono, `setlist` (:78) e `store` (:81), e
    /// `SetlistRunner.init(setlist:store:)` non chiede altro
    /// (`SetlistRunner.swift:61`). Il presentatore lo installa nello slot di
    /// stanza e naviga, nella stessa closure sincrona — ⟦S5b⟧ `Cond (a)`.
    ///
    /// ⚠️ DIVERGENZA DALLA LETTERA DELLA SCHEDA, DICHIARATA E NON RISOLTA DA ME.
    /// La scheda scrive «closure `() -> Void` … nella forma di `onBack`», e nello
    /// stesso elenco prescrive che il runner nasca IN QUESTO FILE, citandone le
    /// righe :78 e :81. Le due prescrizioni stanno insieme solo se la closure
    /// TRASPORTA il runner: una `() -> Void` obbligherebbe a costruirlo nella
    /// root, contro la riga che lo assegna qui. Forma adottata:
    /// `(SetlistRunner) -> Void`. Rilievo #1 del referto A125 — se il referee
    /// vuole la lettera, il cambio è meccanico e sta in un solo giro.
    ///
    /// ⚠️ CARTELLO ⟦PORTA-RIENTRO⟧ (28/08/2026) — IL GIRO È ARRIVATO, ED È
    /// QUESTO. Il testo sopra resta come fu scritto: dichiarava la propria
    /// scadenza («se il referee vuole la lettera, il cambio è meccanico») e la
    /// scadenza è arrivata per una ragione che allora non c'era.
    /// ⛔ COSA CAMBIA: la closure torna alla LETTERA della scheda, `() -> Void`,
    /// e il runner NON nasce più qui. Non è un ripensamento di stile: la FIRMA B
    /// di Mauro (28/08) dispone che a slot pieno la porta si RIATTACCHI e non
    /// costruisca mai, e «costruire o riattaccarsi» è una decisione di SESSIONE.
    /// Questa vista conosce la SUA setlist e non sa nulla della stanza: non è il
    /// posto dove quella decisione può essere presa. Ora costruisce la stanza
    /// (`QLiveRootView.swift`, ramo `.detail`), e questa foglia dice soltanto
    /// «l'utente ha premuto».
    /// ⇒ Con ciò il rilievo #1 del referto A125 è CHIUSO, e la divergenza
    ///   dichiarata sopra non esiste più.
    /// ⚠️ A429 (08/11/2026) — era «let onStart: () -> Void»: porta l'origine (il tasto «start-show», il pedale «pedale»);
    /// la funzione la scrive la stanza (`QLiveRootView.startShowPressed`).
    let onStart: (String) -> Void

    /// A253 — il SECONDO innesco di END SHOW (terza faccia del dettaglio, fogli
    /// CD 27/08 §② e 29/08 §B). Stessa forma di `onStart`, per la stessa
    /// ragione: la foglia dice soltanto «l'utente ha premuto END SHOW»; chi
    /// chiude — stop del motore, slot, stato — è la stanza
    /// (`QLiveRootView.endShowAndLeave()` → `QLiveSession.endShow(audioEngine:)`).
    let onEndShow: () -> Void

    /// ⟦A345⟧ (10/09/2026) — LA TERZA FACCIA (BOX5 «MODELLO DI SESSIONE Q-LIVE» §2(b): dal
    /// bivio, show fermo). Due valori semplici risolti alla PORTA (`QLiveRootView`,
    /// `onShowDetails` del bivio): la faccia la decide da dove si entra, non una rilettura
    /// del motore qui. `resumeSectionName` e' il nome della sezione corrente del runner
    /// all'atto di aprire la faccia; vuoto se non si risolve ⇒ RESUME non si costruisce
    /// (garanzia contro la bugia, foglio CD 30/08 :369, applicata al tasto: mai «from»
    /// vuoto, mai RESUME nudo) e resta il BACK TO SHOW di oggi.
    /// ⚠️ POSIZIONE: in coda, dopo `onEndShow` — l'ordine di dichiarazione E' la firma
    /// dell'init memberwise (vedi `isShowLive`), e il sito di montaggio passa gli argomenti
    /// in quest'ordine.
    let isThirdFace: Bool
    let resumeSectionName: String
    /// ⟦A345⟧ — RESUME: la foglia dice soltanto «l'utente ha premuto RESUME»; chi riparte
    /// (stato, runner, motore) e chi naviga e' la stanza (`QLiveRootView`, `onResume`),
    /// come per `onStart` e `onEndShow`.
    /// ⚠️ A429 (08/11/2026) — era «let onResume: () -> Void»: porta l'origine (il tasto «resume», il pedale «pedale»);
    /// la funzione la scrive la stanza (`QLiveRootView.resumePressed`).
    let onResume: (String) -> Void

    /// A253 — il motore, DICHIARATO e non iniettato: arriva da
    /// `AppRootView.swift:53`, iniettato su `QLiveRootView` un livello sopra
    /// (catena provata nel cartello del gate `.metronome` di quel file). Serve
    /// SOLO alla sottoriga della voce END SHOW, per i suoi due segnali:
    /// `linkIsConnected` (SE la riga compare — R4 del foglio 27/08) e
    /// `isPlaying` (QUALE stato dice — §B del foglio 29/08).
    /// ⚠️ COSTO DICHIARATO: osservare l'intero `AudioEngine` ridisegna questa
    ///    vista a ogni @Published del motore (`currentBeat` compreso, a show
    ///    vivo). È l'idioma di casa (`LiveView.swift:5`, `LiveHeaderView`), non
    ///    un'invenzione di questo atomo.
    @EnvironmentObject private var audioEngine: AudioEngine

    @ObservedObject private var store = QBeatsStore.shared

    /// A429 — il gettone della porta del pedale di questa vista (`AudioEngine.openPedalDoor`); ⚠️ RISCRITTO A429 ·
    /// SEGUITO 3, c'era «`nil` = porta chiusa.»: `nil` = porta chiusa da questa vista; a un cambio di pagina della stanza
    /// la porta si chiude anche col gettone ancora qui (`AudioEngine.closeAllPedalDoors`), e la `closePedalDoor` di dopo
    /// non trova niente.
    @State private var pedalDoorToken: Int? = nil

    /// ⟦A345⟧ — QUANDO RESUME C'E': terza faccia · sezione nominabile · l'apparecchio comanda
    /// il trasporto. Il terzo termine e' il predicato del PLAY (`TransportView.swift:59`,
    /// `currentLinkMode == .collaborativa` ⇒ Follower): RESUME e' un PLAY e obbedisce alla
    /// stessa regola — letto qui a render per decidere la veste (idioma di `endShowRow`, che
    /// gia' legge `audioEngine` per i suoi due segnali) e RILETTO all'atto di agire nella
    /// stanza. In pratica il Follower non arriva mai a questa faccia (il bivio non gli si
    /// apre, `QLiveRootView.leavePlayer()`): questa e' la seconda serratura, non la prima.
    /// ⚠️ A360 (16/09/2026) — il terzo termine è la regola `FollowerDecision` (ruolo E Link
    ///    acceso dall'utente), la stessa della fascia e del velo: il testo sopra resta.
    private var showsResume: Bool {
        isThirdFace && !resumeSectionName.isEmpty && !audioEngine.followerDecision.isFollower
    }

    var body: some View {
        // `scaleFactor` — pattern ratificato `BOX5_QBEATS.md:47`, identico a `LiveView.swift:87`:
        // calcolato nel `GeometryReader` e PASSATO come parametro, mai catturato implicitamente.
        GeometryReader { geo in
            let scaleFactor: CGFloat = geo.size.width / 390
            // `resolve(_:)` calcolata UNA VOLTA per passata di render e passata ai sotto-blocchi:
            // è una scansione lineare su `songIDs`, non un valore cached.
            let resolved = store.resolve(setlist)
            VStack(spacing: 0) {
                navbar
                dhead(resolved, scaleFactor: scaleFactor)
                content(resolved)
                // ⟦A345⟧ — la lamella: nella terza faccia con RESUME, `resumeFoot`; altrimenti
                //    `startfoot`, INVARIATO (facce 1 e 2; e la terza senza sezione nominabile o
                //    su un Follower: resta il BACK TO SHOW di oggi).
                if showsResume {
                    resumeFoot
                } else {
                    startfoot(resolved)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // ⟦A345⟧ strumentazione (2), passiva: quale faccia si e' montata, se RESUME c'e' e
            //    con quale sezione. Faccia 3 = dal bivio · 2 = show vivo dal player · 1 = dalle
            //    card.
            .onAppear {
                os_log("[Q-BEATS][A345] dettaglio montato - faccia:%{public}@ resume:%{public}@ sezione:%{public}@",
                       log: .default, type: .default,
                       isThirdFace ? "3" : (isShowLive ? "2" : "1"),
                       showsResume ? "SI" : "NO", resumeSectionName)
            }
        }
        .background(Color(hex: "#0e0e10").ignoresSafeArea())
        // A429 (08/11/2026) — la porta del pedale dei dettagli: ⚠️ RISCRITTO A429 · SEGUITO 3, c'era «aperta quando la vista
        // compare, chiusa quando sparisce.»: aperta quando la vista compare, chiusa quando sparisce, oppure prima, a ogni
        // cambio di pagina della stanza (`QLiveRootView.navigate(to:)`, che le chiude tutte: `AudioEngine.closeAllPedalDoors`).
        .onAppear { pedalDoorOpened() }
        .onDisappear { pedalDoorClosed() }
    }

    // MARK: - A429 — la porta del pedale dei dettagli (mandato A429, par. 2.3; seguito 1, par. 2.4)

    /// Due comandi, uno per faccia: col RESUME a schermo il RESUME, con lo `startfoot` START SHOW o BACK TO SHOW se il
    /// tasto e' acceso (la «A» di Mauro dell'08/11), niente se e' spento. Lo schermo si legge all'atto del pedale: il
    /// foglio dell'import (`ImportSheetPresence`), il motore (`showsResume` legge il Follower dal motore), il catalogo
    /// (`store`, per il tasto acceso). `isThirdFace`, `resumeSectionName` e `isShowLive` sono gli ingressi di questa vista:
    /// non cambiano finche' la vista e' a schermo (la faccia la decide la porta d'ingresso, `QLiveRootView.navigate`; il
    /// runner si installa e si toglie solo insieme a una navigazione, `QLiveSession.install` ed `endShow`).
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

    private func pedalScreen() -> PedalScreen {
        if ImportSheetPresence.shared.isOpen { return .covered(.importSheet) }
        if showsResume { return .detail(.resume) }
        return .detail(.startFoot(enabled: Self.startEnabled(isShowLive: isShowLive,
                                                             songsEmpty: store.resolve(setlist).songs.isEmpty)))
    }

    private func pedalPress(_ command: PedalCommand, origin: String) -> String {
        switch command {
        case .resume:
            onResume(origin)
            return "onResume"
        case .startShow:
            onStart(origin)
            return "onStart"
        case .directorSilenceTap, .handleStopInSilence, .stop, .directorVeil, .soloVeil, .consoleCenter, .directorStrip, .backToShows:
            return "comando-di-un-altro-schermo"
        }
    }

    /// A429 — il tasto START SHOW / BACK TO SHOW e' acceso: la condizione di `startButton` (cartello ⟦PORTA-RIENTRO⟧ ③
    /// li'), in un posto solo per il tasto e per la porta del pedale.
    static func startEnabled(isShowLive: Bool, songsEmpty: Bool) -> Bool {
        isShowLive || !songsEmpty
    }

    // MARK: - Navbar (§CSS `.frame.v4 .navbar`: height 54, padding 0 14, seg centrato)

    // A139 — NAVBAR CENTRATA A 54 (freeze rev4 :124-125, che SUPERSEDE rev3 :150).
    // Il difetto riparato è del DISEGNO, non del codice: rev3 prescriveva
    // `justify-content:space-between` con DUE soli figli ⇒ il segmento finiva a destra, mentre
    // è centrale nelle altre due schermate. CD lo dichiara ⓐ nel pannello di rev4.
    // ⛔ MECCANISMO RIUSATO, NON REINVENTATO: è il ramo `.full` di RoomSwitchBar
    //    (`RoomSwitchBar.swift:40-64`) esteso alla sua TERZA schermata, e così l'ha dichiarato
    //    CD. Ne è copiato anche l'ORDINE dei modificatori, la cui ragione vive per intero in
    //    `RoomSwitchBar.swift:50-61` e NON si duplica qui: `.frame(maxWidth:.infinity)` fa
    //    reclamare al contenuto i (W−28) proposti dal `.padding`, che DEVE restare l'ULTIMO
    //    (esterno). Invertendo, il contenuto galleggerebbe centrato con 14 di minimo ma senza
    //    ANCORAGGIO a 14, e il back non starebbe al bordo. `.frame(height:54)` è asse indipendente.
    //    Precondizione VERIFICATA (è l'avvertenza di `RoomSwitchBar.swift:50-53`): il genitore
    //    — `body` :106-112, VStack con `.frame(maxWidth:.infinity)` — propone la larghezza
    //    piena, quindi lo ZStack non collassa sulla larghezza intrinseca.
    // ⚠️ L'ORDINE DEI FIGLI DELLO ZStack NON È ARBITRARIO, ed è lo stesso di `.full`: prima
    //    il segmento, POI il back. In uno ZStack vince il sibling SUCCESSIVO, quindi in
    //    qualunque sovrapposizione il tocco va al back — l'unica uscita della schermata — e
    //    mai al segmento INERTE. Invertendo i due figli si regalerebbe l'uscita della
    //    schermata a un componente che non fa nulla.
    private var navbar: some View {
        ZStack {
            // Componente prescritto dalla scheda dell'atomo: `.segMini[active:.qLive]` INERTE.
            // `onHome` non è usato dalla variante `.segMini` (il suo `body` rende il solo
            // `segment`, RoomSwitchBar.swift:65-66) ma è un parametro non-opzionale: passata
            // una closure vuota. `onSwitch` resta al suo default no-op ⇒ INERTE come richiesto.
            RoomSwitchBar(active: .qLive, onHome: {}, variant: .segMini)
            // ⟦A341⟧ (09/09/2026) — PORTA UNO: A SHOW VIVO LA FRECCIA NON C'E'.
            //    Ratifiche: BOX5 decisione 8 («nel dettaglio entrato dal player la
            //    freccia non c'e'», REGGE), BOX5 §(e) 27/08 («la via di ritorno non
            //    e' la freccia: e' il comando di ripresa»), Mauro 09/09 al referee
            //    («una stanza, due entrate, mobili diversi»). A show vivo la via di
            //    ritorno e' il tasto BACK TO SHOW che gia' esiste piu' sotto; a show
            //    morto resta «‹ Shows» → lista, com'e'. `onBack`, `backButton`,
            //    `minHeight: 44` e `.contentShape` NON sono toccati. L'ordine dei
            //    figli dello ZStack (segmento, POI back) e' invariato: quando il back
            //    manca resta il solo segmento inerte, che non riceve alcuna uscita.
            if !isShowLive {
                HStack {
                    backButton
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 54)
        .padding(.horizontal, 14)
        // ⟦A341⟧ strumentazione (2), passiva, solo os_log: al montaggio della navbar
        //    dice se la freccia c'e'. Controllo positivo del collaudo: a show morto
        //    deve leggersi «freccia:SI».
        .onAppear {
            os_log("[Q-BEATS][A341] dettaglio navbar montata - isShowLive:%{public}@ freccia:%{public}@",
                   log: .default, type: .default,
                   isShowLive ? "true" : "false", isShowLive ? "NO" : "SI")
        }
    }

    // ⚠️ MARCATURA A341 (09/09/2026) — «unica uscita» vale a SHOW MORTO: a show vivo
    //    la navbar non monta questo back (vedi `navbar`), e l'uscita dalla schermata
    //    e' il tasto BACK TO SHOW. Il blocco sotto resta come scritto: si marca.
    // Back «Shows» — unica uscita dalla schermata. Hit-area ≥44pt (vincolo globale): il
    // padding verticale sta DENTRO la label del Button, così il GESTO lo copre — lezione del
    // gate device S3 fallito su `RoomSwitchBar` (`RoomSwitchBar.swift:152-164`: un
    // `.contentShape` fuori dal Button appartiene a una vista senza gesto e resta inerte).
    // Il chrome visivo non cambia: il padding aggiunto è trasparente. Navbar 54pt (A139) ⇒ i
    // 44 ci stanno senza sfondare, ora con 5pt di margine per lato invece di 3.
    // ⛔ QUESTO BLOCCO NON SI CONFORMA AL DISEGNO VECCHIO, E NON È UNA SVISTA. CD ha RITIRATO
    //    PER ISCRITTO (rev5, «Ritiro 2») la diagnosi «il back è alto 16pt, serve una riga
    //    BUGS», verbatim: «Il codice era giusto: era il DISEGNO della rev3 a essere sbagliato.
    //    Il punto 2 è un allineamento di spec al codice, non un cambio di codice. Nessun
    //    ticket.» La rev4 :125 ora prescrive essa stessa `min-height:44px` sul `.back`.
    // ⚠️ IL RISCHIO È INVERSO, e CD chiede che sia inciso: chi avesse «conformato» il
    //    codice alla rev3 avrebbe ROTTO l'unica uscita della schermata. `minHeight: 44` e
    //    `.contentShape` NON si toccano.
    private var backButton: some View {
        Button(action: onBack) {
            HStack(spacing: 5) {
                BackChevronShape()
                    .stroke(QLiveTheme.accent,
                            style: StrokeStyle(lineWidth: 2 * 16 / 24, lineCap: .round, lineJoin: .round))
                    .frame(width: 16, height: 16)
                Text("Shows")
                    .font(.jbMono(.semibold, size: 12))
                    .tracking(0.4)
                    .foregroundColor(QLiveTheme.accent)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Dhead (§CSS `.dhead` padding 8/18/14 · `.dhrow` gap 10 · `.mt` / `.mt.a`)

    private func dhead(_ resolved: (songs: [Song], missingIDs: [UUID]), scaleFactor: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            // A144 — ANCORAGGIO DEL `.dhrow` AL BASELINE (freeze rev6, citata per
            // SELETTORE `.dhrow` e mai per riga: il foglio cresce a ogni taglio).
            // ⛔ NON È UN VALORE NUOVO: è la STESSA espressione del livello 1, citata per
            //    simbolo — `QLiveShowsView.swift`, `scrhead`, che porta già
            //    `HStack(alignment: .firstTextBaseline)`. Riletta a fonte prima di scrivere
            //    questa riga: si copia il meccanismo di casa, non se ne inventa un secondo.
            // ⚠️ LA RAGIONE PORTANTE DI CD, ed è l'unica cosa da ricordare: con lo stesso
            //    ancoraggio sulle due schermate il badge «Read-only» **NON SI MUOVE** quando
            //    il titolo va a due righe. Prima si spostava, e a spostarlo era il CONTENUTO
            //    — l'allineamento predefinito `.center` ricentra il badge sull'altezza del
            //    titolo, che a due righe raddoppia. Col baseline il badge si aggancia alla
            //    PRIMA riga di testo e resta fermo.
            // ✅ L'esito è ZERO movimento, e **non dipende da nessuna delle cifre che CD ha
            //    ritirato** nella stessa rev6 (origine y · movimento Ⓓ 13,97 · lh 1.05→1.12):
            //    si cancellano fra loro. Il risultato regge anche senza di esse.
            // ⛔ `spacing: 10` INVARIATO (= `.dhrow` gap 10). Non toccati: il titolo, il
            //    `readOnlyBadge`, la riga `.mt` sotto. Il `padding:0 4px` sul `.back` che la
            //    rev4 prescriveva è **RITIRATO** dalla rev6: non si costruisce.
            // ⚠️ DEBITO, dichiarato e NON riparato qui: `readOnlyBadge` è una SECONDA COPIA
            //    della specifica (l'originale in `QLiveShowsView` è `private` — vedi la nota
            //    sopra la sua dichiarazione). Da oggi anche la REGOLA DI ANCORAGGIO vive in
            //    due punti e può divergere: chi ne cambia uno cambi l'altro.
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                // A129 — 23→29pt, ratificato nel freeze 06/08 (rev3-NORMATIVA, pannello ③,
                // tabella `.dhead .nm`): «pari a `.scrhead h1`: è un titolo di schermata come gli
                // altri». Non era una gerarchia voluta: era una taratura difensiva contro l'a-capo,
                // pagata in leggibilità sul dato più costoso da sbagliare della schermata — quale
                // show sto per far partire.
                // `.dhead .nm`: Inter 800 29pt, tracking −0.6 — CSS rev3 riga 153, verbatim:
                // `font-size:29px;font-weight:800;letter-spacing:-0.6px`. Il vecchio valore (23pt,
                // tracking −0.5, §CSS :248) veniva dal freeze SUPERATO 07/11: quella citazione è
                // oggi la colonna «Era» della stessa tabella, non più la fonte corrente.
                // 29 ≥ 20 ⇒ scala (`BOX5_QBEATS.md:68`), come già il 23. Resta l'UNICO valore di
                // questo file che la regola raggiunge: tutti gli altri font/spacing sono < 20pt e
                // restano assoluti (`BOX5:458`), e i 56pt dello Start sono hit-target, esenti per
                // la stessa riga.
                // ⛔ MAX 2 RIGHE, POI TRONCAMENTO IN CODA (freeze rev3 :153, `-webkit-line-clamp:2`):
                // `.lineLimit(1)` da solo avrebbe reso PEGGIORE il taglio dei nomi lunghi a 29pt —
                // servivano ENTRAMBE le cose. `.truncationMode(.tail)` esplicito per coerenza con
                // l'idioma già in uso nel corpus (`LiveHeaderView.swift:53-54`): `.tail` è comunque
                // il default SwiftUI, l'esplicito qui dichiara l'intento invece di ereditarlo.
                // ⛔ INTERLINEA — NESSUN `.lineSpacing` APPLICATO, E NON È UNA DIMENTICANZA.
                // La rev4 :127 alza `.dhead .nm` da `line-height:1.05` a `1.12`.
                //   bersaglio CSS di CD = 29 × 1,12 = 32,48pt
                // Riga NATURALE del carattere, MISURATA a fonte in A139 leggendo le tabelle di
                // `Fonts/Inter-ExtraBold.ttf` (sha256 1b9fab96…):
                //   unitsPerEm 2048 · hhea ascender 1984, descender −494, lineGap 0
                //   ⇒ somma 2478 ⇒ fattore 2478/2048 = 1,209961
                //   ⇒ riga naturale = 29 × 1,209961 = 35,09pt
                // ⇒ 32,48 − 35,09 = −2,61pt: IL NATURALE SUPERA GIÀ IL BERSAGLIO. SwiftUI sa
                //   solo AGGIUNGERE spazio con `.lineSpacing`, mai SOTTRARRE sotto il naturale
                //   ⇒ il valore corretto da applicare è NESSUNO.
                // ⚠️ E NON È UN LIMITE SUBÌTO: il difetto che CD ripara — a 1,05 le due righe si
                //   sfiorano, 2,34pt di interlinea ottica — SU iOS NON È MAI ESISTITO. Il CSS può
                //   COMPRIMERE la riga sotto il naturale del font; iOS no. Qui la riga è sempre
                //   stata a 35,09pt, cioè PIÙ larga dei 32,48 che CD chiede adesso: il freeze si
                //   sta muovendo verso ciò che iOS già faceva.
                // ⚠️ Il fattore 1,209961 > 1,12 NON dipende dal corpo: il size si semplifica, e lo
                //   scarto resta negativo A QUALUNQUE dimensione, `scaleFactor` compreso.
                // PRECEDENTE: `EmptyStateKit.swift:37-43` stabilisce esattamente questo pattern
                // («NESSUN .lineSpacing applicato, DICHIARATO non dimenticato») sulla STESSA
                // Inter-ExtraBold. Nessun terzo meccanismo introdotto: niente NSParagraphStyle,
                // niente AttributedString, niente UIViewRepresentable.
                // ✅ SCIOLTO il dubbio lasciato aperto da `EmptyStateKit.swift:41-43` («se CoreText
                //   usa hhea o OS/2 typo»): misurate ENTRAMBE le tabelle, sono IDENTICHE
                //   (sTypo 1984 / −494 / 0) e `fsSelection` = 0x00C0 ha il bit 7 USE_TYPO_METRICS
                //   ACCESO. Qualunque tabella scelga CoreText, il numero non cambia. Vale anche
                //   per JetBrainsMono-Regular (1020 / −300 / 0 su upem 1000, pure identiche)
                //   ⇒ il `.lineSpacing(3.08)` di `EmptyStateKit.swift:63` è ESATTO su entrambe
                //   le ipotesi, non più l'«APPROSSIMAZIONE» dichiarata a :56. Quel file NON è
                //   toccato qui: la rettifica del suo commento è fuori dal perimetro di A139.
                // A458 (par. 2.5) — anche un nome di soli spazi e' «Untitled show» (Models/CatalogDeletion.swift).
                Text(CatalogDeletion.showName(setlist))
                    .font(.custom("Inter-ExtraBold", size: 29 * scaleFactor))
                    .tracking(-0.6)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                readOnlyBadge
            }
            if let text = metaText(resolved) {
                Text(text)
                    .font(.jbMono(.regular, size: 11))
                    .tracking(0.3)
                    .foregroundColor(resolved.songs.isEmpty ? QStageTheme.amber : QStageTheme.text2)
            }
        }
        // A139 — RITMO DELLA TESTATA (freeze rev4 :126, che SUPERSEDE rev3 :152).
        // · sopra 6→8 — è lo STESSO valore di `.scrhead`: così smette di essere un numero e
        //   diventa una regola («testata di schermata: 8 sopra»). Due valori quasi uguali per
        //   la stessa classe di oggetto erano un invito al refuso.
        // · sotto 10→14 — +2 rispetto ai 12 del livello 1, e il +2 è il prezzo della riga
        //   `.mt` impilata: compensazione di una differenza STRUTTURALE, non simmetria
        //   decorativa.
        // · ai fianchi 18 — INVARIATO: i due erano già d'accordo.
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    // `.ro` (§CSS :192, verbatim): gap 5 · JetBrains Mono 700 9.5 · tracking 1 · UPPERCASE ·
    // colore --live-l · bg rgba(212,63,0,0.12) · bordo 1px rgba(212,63,0,0.32) · padding 4/8 ·
    // radius 7. ⛔ SECONDA COPIA della stessa specifica — vedi l'eccezione dichiarata in testa
    // al file: l'originale (`QLiveShowsView.swift:154-172`) è `private` e non raggiungibile.
    private var readOnlyBadge: some View {
        HStack(spacing: 5) {
            LockShape()
                .stroke(QStageTheme.orangeTint,
                        style: StrokeStyle(lineWidth: 1.9 * 11 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: 11, height: 11)
            Text("Read-only")
                .font(.jbMono(.bold, size: 9.5))
                .tracking(1)
                .textCase(.uppercase)
        }
        .foregroundColor(QStageTheme.orangeTint)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(QStageTheme.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(QStageTheme.orange.opacity(0.32), lineWidth: 1)
        )
    }

    // `.mt` (show con risolti) / `.mt.a` (tutto-orfano). Assente per setlist genuinamente
    // vuota: §markup Frame F porta un `.dhead` col solo `.dhrow`, nessuna riga meta.
    // D3 (A53): N = canzoni RISOLTE, non `songIDs` grezzi.
    // ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.6; domanda 142). Qui sopra «N = canzoni RISOLTE» vale per la
    // testata con canzoni che suonano (i risolti sono ora le sole ammesse); con nessuna canzone che suona la testata e'
    // «0 playable · N unavailable» con N = mancanti + non ammesse. La regola, con le stesse stringhe di prima, sta in
    // Models/ShowResolution.swift (`detailHeadline`, per il banco).
    private func metaText(_ resolved: (songs: [Song], missingIDs: [UUID])) -> String? {
        ShowResolution.detailHeadline(songIDsCount: setlist.songIDs.count,
                                      playable: resolved.songs.count,
                                      unavailable: store.unavailableCount(for: setlist),
                                      minutes: { Int((store.estimatedDuration(for: setlist) / 60).rounded()) })
    }

    // MARK: - Corpo — songlist scorrevole, o una delle due empty-state già costruite.

    @ViewBuilder
    private func content(_ resolved: (songs: [Song], missingIDs: [UUID])) -> some View {
        if setlist.songIDs.isEmpty {
            ThisShowIsEmptyState()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if resolved.songs.isEmpty
                    && !ShowResolution.showsDimmedListWhenNothingPlays(rows: store.detailRows(for: setlist)) {
            // A445 (par. 2.6) — solo se sono TUTTE mancanti: con almeno una presente e non ammessa la scritta di
            // NoPlayableSongsEmptyState («Every song in this show was deleted from the catalog...») sarebbe falsa, e si
            // mostra la lista con le righe spente.
            NoPlayableSongsEmptyState()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            songList(store.detailRows(for: setlist))
        }
    }

    // `.songlist` (§CSS :252): padding 2px 16px 0, gap 2. `overflow` derogato da LIBRO:342
    // (scorre); padding e gap NO.
    // A445 (par. 2.6) — le righe del dettaglio (`QBeatsStore.detailRows`): in ordine, le non ammesse al loro posto, le
    // mancanti saltate; il numero e' la posizione fra le righe mostrate. Prima la lista prendeva `resolve(...).songs`, con
    // l'id della canzone come identita' della riga; ora l'identita' e' il numero.
    private func songList(_ rows: [ShowDetailRow]) -> some View {
        ScrollView {
            LazyVStack(spacing: 2) {
                ForEach(rows) { row in
                    songRow(row)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // `.songrow` (§CSS :253-259): gap 12, padding 12/6, border-bottom 1px white .05.
    // `.crail` → SEMPRE trasparente (vedi nota di testa). `.nm` è `flex:1` nel freeze: qui
    // `.frame(maxWidth:.infinity, alignment:.leading)`, NON uno `Spacer`, così il divario col
    // blocco `.met` resta esattamente il gap 12 anche quando il nome tronca.
    // A445 (par. 2.6; CD006 _3, 3.3; il foglio, E3; 138 · A) — una riga non ammessa: numero e nome all'opacita' .4 del
    // «disabled» del Design System (lo stesso valore del tasto START spento, `startButton`), e a destra, al posto di
    // «640 · 4/4», il triangolo ambra e «Unavailable», accesi, in JetBrains Mono 12 (`QStageTheme.amber` = #f5b820). La riga
    // non ha gesti, come prima. Il tempo delle righe ammesse con `ScreenNumber` (arrotondato come prima).
    // ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.6; 144 A, DECISIONI_MAURO_2026-12-01). Qui sopra «(arrotondato
    // come prima)» non vale piu': il tempo si scrive al decimo (`ScreenNumber` `.tenth`: 92,5 → «92.5 · 4/4»), uguale
    // dappertutto.
    private func songRow(_ row: ShowDetailRow) -> some View {
        let song = row.song
        let section = song.sections.first
        let dim: Double = row.plays ? 1.0 : 0.4   // token DS --disabled: 0.4
        return HStack(spacing: 12) {
            Color.clear
                .frame(width: 4)
            Text("\(row.number)")
                .font(.jbMono(.bold, size: 12))
                .foregroundColor(QLiveTheme.accent)
                .frame(width: 18, alignment: .trailing)
                .opacity(dim)
            // `.songrow .nm` (§CSS :257): 16pt, weight 600, tracking −0.2, white .9 — e
            // font-family ereditata da `body{font-family:'Inter'}` (:129), che `.nm` non
            // sovrascrive mentre i suoi fratelli `.idx`/`.met`/`.stag`/`.warn` dichiarano
            // tutti mono esplicitamente. ⇒ Inter-SemiBold 16, identico al fratello
            // `QLiveShowsView.swift:288`. ⛔ NON `Font.system` (= SF Pro, vietato da
            // `DESIGN_SYSTEM_QBEATS.md:107`) e NON la regola `BOX5_QBEATS.md:162`
            // (JetBrains Mono 700 28pt), che vale per il nome-brano del TELEPROMPTER della
            // Vista LIVE, non per una riga di lista.
            // A458 (mandato A458, par. 2.5; CD009 _2 §9 a) — una canzone senza nome, o di soli spazi, dentro lo show e'
            // «Untitled song N», N = il numero della riga, lo stesso della colonna a sinistra (`row.number`).
            Text(SongNameDecision.displayName(song.name, numberInShow: row.number))
                .font(.custom("Inter-SemiBold", size: 16))
                .tracking(-0.2)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(dim)
            if !row.plays {
                HStack(spacing: 5) {
                    Image(systemName: "exclamationmark.triangle")
                    Text(AdmissibilityText.unavailable)
                }
                .font(.jbMono(.regular, size: 12))
                .foregroundColor(QStageTheme.amber)
                .lineLimit(1)
            } else if let section {
                Text("\(ScreenNumber.text(section.bpm, .tenth)) · \(section.beatsPerBar)/\(section.beatUnit)")
                    .font(.jbMono(.regular, size: 12))
                    .tracking(0.3)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 6)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.white.opacity(0.05))
                .frame(height: 1)
        }
    }

    // MARK: - Startfoot (§CSS `.startfoot` :265 · `.startbtn` :270-273) — sempre in fondo,
    // presente in TUTTI e tre gli stati (Frame 3/F/G lo portano tutti).

    // A253 — DA OGGI IL PIEDE È UN CONTENITORE A DUE POSTI, non più il solo
    // bottone: a show vivo porta SOPRA la voce END SHOW («in alto quella che
    // chiude, in basso quella che prendi» — regola delle facce, foglio 27/08
    // frame ③). `spacing: 10` = gap del `.vstack` del freeze 27/08; paddings e
    // gradiente sono gli stessi che il piede aveva già, spostati dal bottone al
    // contenitore perché ora sfumano le righe sotto ENTRAMBE le voci.
    // ⛔ RESUME NON C'È E NON È UNA DIMENTICANZA: bloccato dal §D del rev3
    //    (28/08) — «finché l'esecutore non onora la sezione, Resume from
    //    [section] non va a schermo. Non "con copy più prudente": assente» — e
    //    «la terza faccia eredita il blocco». Costruirlo è un difetto.
    // ⚠️ MARCATURA A345 (10/09/2026) — LA CONDIZIONE DEL §D E' CADUTA, E RESUME C'E' — nella
    //    SOLA terza faccia (`resumeFoot`, piu' sotto). Il §D bloccava «finche' l'esecutore non
    //    onora la sezione»: da A240 (28/08) la ripartenza e' `startCurrentSection`, che conserva
    //    canzone E sezione; la sezione nasce da UN solo indice (`SetlistRunner`
    //    `currentSongIdx`/`currentSectionIdx`) e il nome e la ripartenza leggono lo stesso —
    //    congedo referee 10/09 §5; prova device di Mauro 10/09, giro 3, verbatim: «mi sono
    //    fermato a meta' del BRIDGE 3/4, riparte dal primo beat del BRIDGE 3/4». BOX5 «MODELLO
    //    DI SESSIONE Q-LIVE» §2(b): la terza faccia offre lista + salto + RESUME + END SHOW; la
    //    marcatura A322 sotto quella tabella dice che il blocco era una CONDIZIONE, non un
    //    ritiro. Le quattro righe qui sopra restano come storia: si marcano, non si riscrivono.
    //    `startfoot` qui sotto e' INVARIATO: e' la lamella delle facce 1 e 2.
    private func startfoot(_ resolved: (songs: [Song], missingIDs: [UUID])) -> some View {
        VStack(spacing: 10) {
            if isShowLive {
                endShowRow
            }
            startButton(resolved)
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 20)
        // §CSS `.startfoot` :265 — `linear-gradient(to top, var(--qlive-bg) 66%,
        // rgba(14,14,16,0))`. NON è decorazione: con `.songlist` che scorre (LIBRO:342) è ciò
        // che fa SFUMARE le righe sotto il footer; senza, le canzoni spuntano di netto da sotto
        // lo Start. CSS `to top` = asse dal basso verso l'alto ⇒ `.bottom → .top`; opaco da 0%
        // a 66%, poi dissolvenza ad alpha 0.
        .background(
            LinearGradient(
                stops: [
                    .init(color: Color(hex: "#0e0e10"), location: 0.0),
                    .init(color: Color(hex: "#0e0e10"), location: 0.66),
                    .init(color: Color(hex: "#0e0e10").opacity(0), location: 1.0)
                ],
                startPoint: .bottom,
                endPoint: .top
            )
        )
    }

    // A253 — LA VOCE END SHOW, il secondo innesco (fogli CD 27/08 §② e 29/08 §B).
    // Veste dal freeze 27/08, `.vrow`/`.vrow.end` verbatim: h 56 (64 con
    // sottoriga) · radius 15 · gap 11 · padding 0/16 · JB Mono 700 13.5 ls 2.2
    // UPPERCASE · bordo 1px rgba(255,59,48,0.52) · testo #ff8a80 · sottoriga
    // (`em`) JB Mono 600 10 ls 1.1, ambra #ffd35a, col triangolo d'avviso.
    // (Coincidenza di valore col token `QStageTheme.stop` #ff3b30: NON riusato —
    // stanze separate, hex verbatim dal freeze come per `accent` in QLiveKit.)
    //
    // I DUE SEGNALI, e perché proprio loro:
    //  · la sottoriga COMPARE con `audioEngine.linkIsConnected` — R4 del 27/08:
    //    «Link acceso e almeno un apparecchio collegato. Senza, la riga non c'è
    //    e la voce torna a 56 pt». Senza apparecchi, «this will stop other
    //    devices too» sarebbe un'etichetta che mente — la categoria che il §D
    //    esiste per vietare. Stesso segnale del chip Link (`LiveHeaderView`,
    //    per simbolo: `if audioEngine.linkIsConnected`).
    //  · lo STATO della sottoriga è `audioEngine.isPlaying` — lo stato REALE del
    //    motore, @Published, scritto solo dal motore stesso. ⛔ NON `isShowLive`:
    //    quel bit dice «uno show è APERTO» (runner != nil), e uno show aperto
    //    può essere muto — agganciarlo lì produrrebbe un'altra etichetta che
    //    mente. ⚠️ Limite NOTO di `isPlaying` (rev3.1 §2): non vede
    //    l'esaurimento della coda («il terzo interruttore che a isPlaying
    //    manca»). Le due finestre in cui mentiva: lo show orfano è reso
    //    irraggiungibile da ⟦PORTA-RIENTRO⟧, e a fine scaletta il runner ferma
    //    il motore (`SetlistRunner.swift:466`) che spegne `isPlaying`.
    //
    // COPY: dal §B del foglio 29/08, verbatim — «This will stop other devices
    // too» / «The show is playing now · this will stop other devices too»
    // (· = MIDDLE DOT U+00B7). ⚠️ DIVERGENZA FRA I DUE FOGLI, dichiarata: il
    // markup del 27/08 porta «the other devices»; il §B del 29/08 — posteriore,
    // ed È la spec dei due stati — lo scrive senza «the». Vince il 29/08.
    // ⚠️ Lo stato 2 non ha un frame disegnato (il 29/08 dà solo la copy): a
    //    390pt la riga lunga non sta in una riga da 10pt ⇒ `.lineLimit(2)`,
    //    dentro i 64pt (17,8+3+2×13,2 = 47,4). Scelta dichiarata, attende CD.
    //
    // UN TAP, NESSUNA CONFERMA (§C del 29/08): la sottoriga È il dato che manca,
    // non una domanda. E nessun RESUME qui (§D rev3, vedi cartello sopra).
    // ⚠️ EREDITA la conseguenza (iii-a) dichiarata su `isShowLive` (:99-110):
    //    dal dettaglio dello show B con lo show A vivo, END SHOW chiude lo show
    //    DI STANZA — cioè A — senza dirlo. Stesso limite del bottone BACK TO
    //    SHOW, girato a CD, non risolto qui.
    // ⚠️ A360 (16/09/2026) — SUL FOLLOWER LA SOTTORIGA NON COMPARE: dopo A360 il Follower
    //    non manda STOP a Link da nessuna porta (`AudioEngine.stopSync`), quindi il suo END
    //    SHOW ferma solo il proprio apparecchio e «this will stop other devices too»
    //    direbbe il falso — la categoria che il §D del rev3 esiste per vietare. La riga
    //    resta com'è a chi comanda il trasporto. Il testo sopra resta come scritto.
    private var endShowRow: some View {
        let subline: String? = (audioEngine.linkIsConnected && !audioEngine.followerDecision.isFollower)
            ? (audioEngine.isPlaying
                ? "The show is playing now \u{00B7} this will stop other devices too"
                : "This will stop other devices too")
            : nil
        return Button(action: onEndShow) {
            HStack(spacing: 11) {
                EndShowGlyphShape()
                    .stroke(Color(hex: "#ff8a80"),
                            style: StrokeStyle(lineWidth: 2 * 15 / 24, lineCap: .round, lineJoin: .round))
                    .frame(width: 15, height: 15)
                VStack(alignment: .leading, spacing: 3) {
                    Text("END SHOW")
                        .font(.jbMono(.bold, size: 13.5))
                        .tracking(2.2)
                        .foregroundColor(Color(hex: "#ff8a80"))
                    if let subline {
                        HStack(spacing: 5) {
                            LinkWarnTriangleShape()
                                .stroke(Color(hex: "#ffd35a"),
                                        style: StrokeStyle(lineWidth: 1.4 * 11 / 12, lineCap: .round, lineJoin: .round))
                                .frame(width: 11, height: 10)
                            Text(subline)
                                .font(.jbMono(.semibold, size: 10))
                                .tracking(1.1)
                                .foregroundColor(Color(hex: "#ffd35a"))
                                .lineLimit(2)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .frame(height: subline == nil ? 56 : 64)
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(Color(hex: "#ff3b30").opacity(0.52), lineWidth: 1)
            )
            // Hit-area: il GESTO copre l'intera riga (56/64 ≥ 44) — lezione del
            // gate device S3: il `.contentShape` sta DENTRO la label del Button
            // (`RoomSwitchBar.swift:152-164`).
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - ⟦A345⟧ Lamella della TERZA FACCIA — frame ③ del foglio CD 30/08
    // (`DESIGN/QLive_Nav/2026-08-30_QLive-Player_IL-VELO-DICE-DA-DOVE__END-SHOW-sullo-scaffale-e-sei-decisioni-incise__390x844.html`,
    // 59.659 byte, sha256 0b11c2263e977bde1d5665feabb10e0953a227f4837d8462683518e8558e5c3f;
    // `.vstack` :115 · markup :267-271 · MISURE :353). END SHOW — scaffale — RESUME. Solo qui:
    // `startfoot` (facce 1 e 2) e' INVARIATO.

    /// `.vstack` (:115): padding 12 18 20 · gap 10 · lo stesso gradiente di `startfoot`.
    /// ⚠️ Il top e' 12, non i 14 di `startfoot` (che vengono dal freeze `.startfoot :265`): CD ha
    ///    disegnato due contenitori diversi, si costruiscono diversi. Ordine (:268-270): END SHOW
    ///    (`endShowRow`, INVARIATO — stessa voce, stessa sottoriga a una gamba, ticket doc gia'
    ///    aperto) · `.gsep.shelfv` · RESUME (`.vrow.res`). Nessun BACK TO SHOW e nessun START:
    ///    nel frame ③ non ci sono, e RESUME stesso riporta al player.
    private var resumeFoot: some View {
        VStack(spacing: 10) {
            endShowRow
            resumeShelf
            resumeRow
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 20)
        .background(
            LinearGradient(
                stops: [
                    .init(color: Color(hex: "#0e0e10"), location: 0.0),
                    .init(color: Color(hex: "#0e0e10"), location: 0.66),
                    .init(color: Color(hex: "#0e0e10").opacity(0), location: 1.0)
                ],
                startPoint: .bottom,
                endPoint: .top
            )
        )
    }

    /// `.gsep.shelfv` (:125, :128) — 1px · rgba(255,255,255,0.13) · margin 10 −18. Full-bleed
    /// fuori dal padding 18 del contenitore: l'idioma della mensola del bivio
    /// (`QLiveBivioView.swift:180-186`, padding negativo, compilato dalla CI di A343). Salto
    /// **41** = gap 10 + margin 10 + linea 1 + margin 10 + gap 10. ⚠️ MISURE :352-353 scrivono
    /// «39»: vince il CSS, che e' cio' che CD ha disegnato; la discordanza va al giro CD.
    private var resumeShelf: some View {
        Rectangle()
            .fill(Color.white.opacity(0.13))
            .frame(height: 1)
            .padding(.horizontal, -18)
            .padding(.vertical, 10)
    }

    /// `.vrow.res` (:116, :120) — h 66 · radius 15 · gap 11 · padding 0/16 · JB Mono 13.5 700
    /// ls 2.2 UPPERCASE · gradiente 150° #e8571c→#c8360a · bianco · ombra 0 8 24 rgba(212,63,0,
    /// .42) · inset 0 1 0 rgba(255,180,140,.3). Sottoriga `.vrow em` (:122): JB Mono 10 600
    /// ls 1.1 · rgba(255,255,255,0.80) · `text-transform:none` ⇒ il nome della sezione com'e'
    /// (l'ambra di :124 e' SOLO `.vrow.end em`). Copy dal markup :270: «Resume» (reso maiuscolo
    /// da `.vrow`) e «from ⟨sezione⟩». Si costruisce SOLO con `resumeSectionName` non vuoto
    /// (`showsResume`): mai «from» vuoto.
    private var resumeRow: some View {
        // A429 — con l'origine del tasto: la stessa funzione la chiama il pedale (`pedalPress`).
        Button(action: { onResume("resume") }) {
            HStack(spacing: 11) {
                // glifo (:270): viewBox 24, «M7 4.5l12 7.5-12 7.5z», riempito currentColor
                // (bianco), reso 17×17. ⛔ NON `PlayGlyphShape` (:773-785, «M7 5l12 7-12 7z»,
                // 16×16): CD li ha disegnati diversi.
                ResumeGlyphShape()
                    .fill(Color.white)
                    .frame(width: 17, height: 17)
                VStack(alignment: .leading, spacing: 3) {
                    Text("RESUME")
                        .font(.jbMono(.bold, size: 13.5))
                        .tracking(2.2)
                        .foregroundColor(.white)
                    Text("from \(resumeSectionName)")
                        .font(.jbMono(.semibold, size: 10))
                        .tracking(1.1)
                        .foregroundColor(Color.white.opacity(0.80))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .frame(height: 66)
            // Gradiente e inset-highlight: la STESSA resa del tasto grande (:684-711) e del SHOW
            // DETAILS del bivio (`QLiveBivioView.swift:159-169`); 150° → topLeading/bottomTrailing
            // e' l'approssimazione gia' dichiarata a :699-702. L'ombra e' piu' profonda del
            // `.ret`: 0 8px 24px .42 → `radius: 12, y: 8` (convenzione blur/2 di :703 e
            // `QLiveBivioView.swift:100-102`), colore `QStageTheme.orange` = #d43f00 = rgba(212,63,0).
            .background(
                LinearGradient(colors: [Color(hex: "#e8571c"), Color(hex: "#c8360a")],
                               startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .shadow(color: QStageTheme.orange.opacity(0.42), radius: 12, x: 0, y: 8)
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(Color(hex: "#ffb48c").opacity(0.3), lineWidth: 1)
                    .mask(VStack(spacing: 0) { Rectangle().frame(height: 2); Spacer(minLength: 0) })
            )
            // Hit-area: 66 ≥ 44; il `.contentShape` sta DENTRO la label del Button
            // (`RoomSwitchBar.swift:152-164`).
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func startButton(_ resolved: (songs: [Song], missingIDs: [UUID])) -> some View {
        // ⟦PORTA-RIENTRO⟧ ③ — ⚠️ È L'UNICO PUNTO IN CUI HO ESTESO OLTRE LA LETTERA
        // DEL MANDATO, e va guardato per primo. Prima era `!resolved.songs.isEmpty`
        // secco. A slot pieno il bottone NON avvia questo show: riporta a quello
        // VIVO ⇒ la vuotezza della setlist che si ha davanti non è più una ragione
        // per chiudere il tocco. Con la condizione vecchia, aprire il dettaglio di
        // uno show vuoto o tutto-orfano MENTRE un altro show suona darebbe un
        // bottone SPENTO e nessuna strada per rientrare — un vicolo cieco creato
        // dal cambiamento stesso.
        // ⛔ Cambia la CONDIZIONE, non il trattamento visivo dello spento (opacità
        //    0,4 · bordo · ombra): quello è pelle, e la pelle non si tocca.
        // A429 — la stessa condizione, da `startEnabled` (la legge anche la porta del pedale).
        let isEnabled = Self.startEnabled(isShowLive: isShowLive, songsEmpty: resolved.songs.isEmpty)
        return Button {
            // ⟦S5b⟧ — ARMA, NON SUONA. Qui non si tocca l'audio: si costruisce il runner
            // con la setlist SCELTA e lo si consegna al presentatore.
            // ⛔ NON si chiama `startSetlist`: farebbe partire il click al PRIMO tocco,
            //    contro `BOX5_QBEATS.md:331` (QL-SHOWS-07 — «l'ingresso in uno show è
            //    SEMPRE arma + standby, qualunque sia il flag standby della prima
            //    canzone») e `BOX5_QBEATS.md:354` (§3 — «il click parte al secondo tap,
            //    schermo ovunque, o via MIDI»). Il secondo tap è già cablato e non si
            //    tocca: `LiveView.swift:134-137`.
            //
            // ⚠️ CARTELLO ⟦PORTA-RIENTRO⟧ (28/08/2026) — «si costruisce il runner»
            //    QUI NON È PIÙ VERO: il runner nasce nella STANZA (firma B). Il
            //    resto del testo sopra vale IDENTICO e non è mai stato in
            //    discussione — ARMA-NON-SUONA e il divieto su `startSetlist` sono
            //    esattamente ciò che questa porta continua a rispettare: anche il
            //    ramo di RIENTRO naviga e basta, senza toccare il transport.
            // A429 — con l'origine del tasto: la stessa funzione la chiama il pedale (`pedalPress`).
            onStart("start-show")
        } label: {
            HStack(spacing: 10) {
                // ⟦PORTA-RIENTRO⟧ ③ — IL GLIFO SPARISCE NELLO STATO DI RIENTRO. Un
                // triangolo di play accanto a una parola che non avvia niente è una
                // seconda bugia, più piccola della prima e della stessa specie.
                // ⚠️ INFERITO, NON DECISO — ATTENDE CD. Nascondere è il minimo che
                //    non mente; QUALE segno vada al suo posto è disegno, e non lo
                //    invento. Quando CD consegna la veste, questo `if` è il posto.
                if !isShowLive {
                    PlayGlyphShape()
                        .fill(Color.white)
                        .frame(width: 16, height: 16)
                }
                // ⟦PORTA-RIENTRO⟧ ③ — LA PAROLA, e dipende dal solo bit `isShowLive`.
                // `BACK TO SHOW` è parola di CD (decisione della porta, 28/08): non è
                // copy inventata qui.
                // ⚠️ VESTE MANCANTE, DICHIARATA: il rientro indossa la livrea
                //    arancione dell'avvio — gradiente, glow, geometria e stato
                //    disabilitato restano quelli dello Start, per mandato. È
                //    un'approssimazione visiva nota, non una svista: la skin è di CD
                //    e non è arrivata.
                Text(isShowLive ? "BACK TO SHOW" : "START SHOW")
                    .font(.jbMono(.bold, size: 15))
                    .tracking(2.5)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(
                isEnabled
                    ? AnyShapeStyle(LinearGradient(colors: [Color(hex: "#e8571c"), Color(hex: "#c8360a")],
                                                    startPoint: .topLeading, endPoint: .bottomTrailing))
                    : AnyShapeStyle(Color.white.opacity(0.05)),
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(isEnabled ? Color.clear : QStageTheme.line, lineWidth: 1)
            )
            // `.startbtn.live` (§CSS :271) porta anche `box-shadow:0 6px 20px rgba(212,63,0,0.4)`
            // (glow) e `inset 0 1px 0 rgba(255,180,140,0.3)` (highlight in cima). Il glow è reso
            // con `.shadow`; l'inset-highlight con la tecnica mask-su-strip-2pt già in uso in
            // `RoomSwitchBar.swift:182-204` e `QLiveShowsView.swift:305-309`.
            // ⚠️ APPROSSIMAZIONE DICHIARATA: il freeze è `linear-gradient(150deg, …)`; 150°
            // CSS non ha conversione lineare esatta in `UnitPoint` SwiftUI —
            // `.topLeading → .bottomTrailing` (≈135°) è la stessa approssimazione già
            // dichiarata e in uso in `QLiveEmptyStates.swift:210-217`. Non è un valore sourced.
            .shadow(color: isEnabled ? QStageTheme.orange.opacity(0.4) : .clear, radius: 10, x: 0, y: 6)
            .overlay(
                Group {
                    if isEnabled {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .strokeBorder(Color(hex: "#ffb48c").opacity(0.3), lineWidth: 1)
                            .mask(VStack(spacing: 0) { Rectangle().frame(height: 2); Spacer(minLength: 0) })
                    }
                }
            )
            .opacity(isEnabled ? 1.0 : 0.4)   // token DS --disabled: 0.4
        }
        .buttonStyle(.plain)
        // ⟦S5b⟧ `Cond (d)` — IL TOCCO SI CHIUDE su show vuoto o tutto-orfano. Fino a
        // qui `isEnabled` pilotava SOLO l'aspetto — ombra (:323), bordo (:326-331),
        // opacità (:333) — e il bottone SEMBRAVA spento restando tappabile: `.disabled(`
        // rendeva 0 occorrenze in questo file, mentre il corpus lo usa in 6 file. Senza
        // questa riga un tocco su una scaletta orfana costruisce un runner a catalogo
        // VUOTO, `primeDisplay` esce al primo `guard` (`SetlistRunner.swift:272`) e il
        // player si monta BIANCO.
        // ⚠️ DA GUARDARE AL GATE DEVICE, e non ho modo di vederlo io: `.disabled` agisce
        //    anche sull'ambiente. Se lo stile `.plain` applicasse un proprio smorzamento
        //    allo stato disabilitato, lo Start spento risulterebbe più scuro dello 0,4
        //    prescritto (:333). Confronto: Frame F/G del freeze,
        //    `DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html`.
        .disabled(!isEnabled)
        // A253 — paddings e gradiente del piede sono SALITI al contenitore
        // (`startfoot` qui sopra): coprono ora anche la voce END SHOW.
    }
}

// MARK: - Glifi (path SVG verbatim dal freeze, viewBox 24×24)
// Pattern ratificato dal referee (`RoomSwitchBar.swift:71-73`): glifo del contratto = `Shape`
// col path verbatim, NON SF Symbol — un glifo diverso da CD, e senza dimensione fissa, si
// scalerebbe col Dynamic Type. Stroke-width in unità viewBox(24), reso a Npt ⇒ `w * N / 24`.

// `.back` chevron (§markup :439): "M15 5l-7 7 7 7", stroke 2, reso 16×16.
private struct BackChevronShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale) }
        var path = Path()
        path.move(to: pt(15, 5))
        path.addLine(to: pt(8, 12))
        path.addLine(to: pt(15, 19))
        return path
    }
}

// Lucchetto `.ro` (§markup :443): rect x5 y11 w14 h9 rx2 + arco "M8 11V8a4 4 0 018 0v3",
// stroke 1.9, reso 11×11. ⛔ Duplicato di `QLiveShowsView.swift:353` `LockIconShape`
// (`private`, non raggiungibile) — vedi l'eccezione dichiarata in testa al file.
private struct LockShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale) }
        var path = Path()
        path.addRoundedRect(in: CGRect(x: rect.minX + 5 * scale, y: rect.minY + 11 * scale,
                                       width: 14 * scale, height: 9 * scale),
                            cornerSize: CGSize(width: 2 * scale, height: 2 * scale))
        // Arco della staffa: da (8,11) sale a y=8, semicerchio r=4 fino a (16,8), poi giù a (16,11).
        path.move(to: pt(8, 11))
        path.addLine(to: pt(8, 8))
        path.addArc(center: pt(12, 8), radius: 4 * scale,
                    startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: pt(16, 11))
        return path
    }
}

// `.startbtn` play (§markup :458): "M7 5l12 7-12 7z", riempito, reso 16×16.
private struct PlayGlyphShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale) }
        var path = Path()
        path.move(to: pt(7, 5))
        path.addLine(to: pt(19, 12))
        path.addLine(to: pt(7, 19))
        path.closeSubpath()
        return path
    }
}

// ⟦A345⟧ — glifo `.vrow.res` (foglio CD 30/08, markup :270, viewBox 24×24, reso 17×17):
// «M7 4.5l12 7.5-12 7.5z», riempito. ⛔ Path DIVERSO da `PlayGlyphShape` qui sopra
// («M7 5l12 7-12 7z»): CD li ha disegnati diversi, si costruiscono diversi.
private struct ResumeGlyphShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale) }
        var path = Path()
        path.move(to: pt(7, 4.5))
        path.addLine(to: pt(19, 12))
        path.addLine(to: pt(7, 19.5))
        path.closeSubpath()
        return path
    }
}

// A253 — glifo `.vrow.end` (§markup del freeze 27/08, viewBox 24×24, reso 15×15):
// porta con freccia in uscita — "M15 4h3a2 2 0 012 2v12a2 2 0 01-2 2h-3" +
// "M10 8l-4 4 4 4M6 12h9", stroke 2. I due raccordi r2 sono resi con `addArc`
// nella STESSA convenzione di `LockShape` qui sopra (`clockwise: false`, angoli
// crescenti nello spazio y-in-giù), che è collaudata su device.
private struct EndShowGlyphShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale) }
        var path = Path()
        // Telaio della porta: M15 4h3, raccordo r2 → (20,6), v12, raccordo r2 → (18,20), h-3.
        path.move(to: pt(15, 4))
        path.addLine(to: pt(18, 4))
        path.addArc(center: pt(18, 6), radius: 2 * scale,
                    startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: pt(20, 18))
        path.addArc(center: pt(18, 18), radius: 2 * scale,
                    startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: pt(15, 20))
        // Freccia in uscita: M10 8l-4 4 4 4 + M6 12h9.
        path.move(to: pt(10, 8))
        path.addLine(to: pt(6, 12))
        path.addLine(to: pt(10, 16))
        path.move(to: pt(6, 12))
        path.addLine(to: pt(15, 12))
        return path
    }
}

// A253 — triangolo d'avviso della sottoriga di END SHOW (§markup del freeze
// 27/08: viewBox 12×11, reso 11×10): "M6 1l5 9H1z" + barra "M6 4.4v2",
// stroke 1.4. ⚠️ La scala è sul viewBox 12, non 24 come i fratelli.
private struct LinkWarnTriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 12
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale) }
        var path = Path()
        path.move(to: pt(6, 1))
        path.addLine(to: pt(11, 10))
        path.addLine(to: pt(1, 10))
        path.closeSubpath()
        path.move(to: pt(6, 4.4))
        path.addLine(to: pt(6, 6.4))
        return path
    }
}
