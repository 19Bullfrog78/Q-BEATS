import SwiftUI
import os

// MARK: - QLiveShowsView — Q-Live › Shows (frame ②, read-only) · S4a
//
// Contratto vivo (freeze CD): DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html @ 9994bc0, frame
// "Shows / Q-Live (read-only) [FROZEN]" + frame "No shows to play / Q-Live [FROZEN]".
// Riferimenti per SELETTORE (R7, LIBRO v31): il freeze cresce, le righe slittano.
// ⚠️ RESO MAI VISTO A SCHERMO (nessun Xcode in ambiente CC). «CI-verde ≠ chiuso».
//
// S4a = nato DEAD CODE (ratifica referee 18/07, specchio N1a): file NUOVO, allora non
// referenziato. Da S4b il flip della root è ESEGUITO: questa vista è la root di
// QLiveRootView, referenziata e a schermo. 🔴 Chiusura visiva = gate device S4b.
//
// DECISIONI (ratificate, con fonte):
//  · READ-ONLY: nessuna scrittura su QBeatsStore. Il badge .ro «Read-only» sta a destra del titolo; il totale
//    degli show sta sotto il titolo, come in Q-Stage › Shows (A467, CD012 C6).
//    ⚠️ CORRETTO A467 (17/12/2026; mandato A467, par. 2.4 a) — prima: «Il badge .ro «Read-only» sostituisce
//    il conteggio .cnt di Q-Stage (§markup frame ②: scrhead ha .ro, NON .cnt).»
//  · SORT EREDITATO da Q-Stage in sola lettura (Q15): NESSUN .sortbtn qui; l'ordine è
//    riletto da `store.sortedSetlists` (stato condiviso). La SEARCH invece è LOCALE
//    (@State qui), come in ShowsListView (Q15: solo l'ordine è condiviso).
//  · «+» create show OMESSO (CD-Q7, LIBRO v31): §8 differito, nessun bottone morto.
//  · RIGHE INERTI con chevron (§markup frame ②: .showrow CON <svg> chevron — a
//    differenza di Q-Stage/S3 che le ha senza): il tap-riga arriva a S5 (push detail).
//    Finestra S4b→S5 con chevron inerte = ratificata (referee: «device gate S4 conferma
//    no-crash su tap-riga nella finestra pre-S5», SCALETTA ⟦S4⟧).
//  · MetroFAB in coda SOLO PIAZZATO (S2F riusato; dest = S6 stub, SCALETTA ⟦S4⟧/⟦S6⟧).
//    Vincolo REGISTRO RESI sul no-op silenzioso: documentato in QLiveEmptyStates (CTA).
//  · NESSUNO stop audio agganciato alla navigazione (decisione CD 18/07: navigazione e
//    transport sono cose separate; lo stop è SOLO esplicito). Questa vista non tocca
//    AudioEngine in alcun modo.
//
// ⚠️ DEFAULT CC — FLAG PER RATIFICA (dichiarati anche in PIANO_S4b_REV_2026-07-18):
//  · .pick (last-opened, §CSS .qlive .showrow.pick): COSMETICO e ancora SENZA MODELLO —
//    nessun dato "ultimo aperto" esiste (verificato a fonte, grep store/modelli). Il ramo
//    di stile è implementato ma `isPick` resta false per OGNI riga: niente evidenza finta.
//  · Caret della search: il freeze non specifica il colore del cursore; specchio di
//    ShowsListView (accento stanza): qui orange Q-Live. Cosmetico.
//  · Search senza risultati (show esistenti, zero match): il freeze non copre lo stato;
//    specchio del 9° punto di ShowsListView («No shows match your search.»).
struct QLiveShowsView: View {
    /// Seam d'uscita verso Home (Cond A): a S4b sarà l'`onExit` di QLiveRootView.
    let onExit: () -> Void
    /// Switch di stanza verso Q-Stage: closure DISTINTA da onExit (RoomSwitchBar.onSwitch).
    /// A S4b sarà iniettata da AppRootView (`screen` resta private, E2).
    let onSwitchToStage: () -> Void
    /// Tap-riga → dettaglio show (⟦S5a⟧). Default no-op: solo questo atomo aggiunge la
    /// chiamata al tap; nessun altro comportamento di questo file cambia.
    /// ⚠️ `{ _ in }`, NON `{}`: il tipo prende un argomento, e una closure-letterale senza
    /// parametri su un tipo che ne dichiara uno non compila («Contextual closure type
    /// '(Setlist) -> Void' expects 1 argument»). Gli altri default no-op del progetto
    /// (`MetroFAB.swift:20`, `QLiveEmptyStates.swift:108`) sono `() -> Void`, zero argomenti:
    /// `{}` lì è corretto, qui no — non è lo stesso caso.
    var onSelectShow: (Setlist) -> Void = { _ in }

    @ObservedObject private var store = QBeatsStore.shared

    // LOCALE (Q15: solo l'ordine è condiviso; la search NO). Specchio ShowsListView.
    @State private var searchText = ""
    // Q20 (congedo tastiera): stato di focus del campo — pilota «Done», tap-fuori, Return.
    @FocusState private var searchFieldFocused: Bool

    // Lista visibile = filtrata (search locale) POI ordinata (ordine condiviso, sola lettura).
    // A467 SEGUITO 1 (18/12/2026; seguito 1, 2.1) — la ricerca cerca il nome che si legge sulla scheda (`ShowSearch`,
    // Models), lo stesso di Q-Stage › Shows: uno show senza nome si trova con «untitle».
    // ⚠️ CORRETTO A467 seguito 1 — prima: «$0.name.localizedCaseInsensitiveContains(searchText)», solo il nome salvato.
    private var visibleShows: [Setlist] {
        let filtered = ShowSearch.filter(store.setlists, searchText: searchText)
        return store.sortedSetlists(filtered)
    }

    // A467 SEGUITO 7 (19/12/2026; seguito 7, 2.3) — le schede a schermo, nel loro ordine: l'identita' della lista
    // (`content`). Cambiano quando cambiano i trovati; non cambiano se una lettera in piu' trova gli stessi show.
    private var shownShowIDs: [Setlist.ID] { visibleShows.map(\.id) }

    // A467 (17/12/2026; mandato A467, par. 2.4 b, decisione del referee) — il fondo dello schermo in un valore solo: lo
    // usano il fondo nel `body` e la sfumatura in fondo alla lista (`showList`), cosi' i due non si separano.
    // ⚠️ CORRETTO A467 — prima: «Color(hex: "#0e0e10")» scritto nel `body`.
    // A467 SEGUITO 6 (19/12/2026; seguito 6, 2.2; CD017 §3) — lo usa anche la copertura della tastiera (`keyboardCover`):
    // e' il fondo che si vede dietro la tastiera ferma.
    private let screenBackground = Color(hex: "#0e0e10")

    // A467 SEGUITO 6 (19/12/2026; seguito 6, 2.2 e 2.3; CD017 §2 e §4) — che cosa la tastiera fa a questa schermata lo
    // dice la copertura (`keyboardCover`, UI/QLive/QLiveKeyboardCover.swift): se la tastiera e' a schermo e quanto copre.
    @State private var keyboard = QLiveKeyboardState()

    // A467 SEGUITO 6 (seguito 6, 2.2 e 2.3 b; CD017 §4) — la schermata e' «in ricerca» quando il campo ha il cursore e la
    // tastiera e' a schermo: allora la linea e il tondo non ci sono e la lista arriva alla barra «Done» (CD016 §4). Col
    // cursore ma senza tastiera a schermo (dopo che il dito l'ha tirata giu' del tutto, o con una tastiera fisica) la
    // barra non c'e' («La barra «Done» senza tastiera sotto non si vede mai», CD017 §4) e la schermata e' quella di
    // sempre, con la linea a fare da confine.
    // ⚠️ CORRETTO A467 seguito 6 — prima: bastava il cursore («if !searchFieldFocused», «if searchFieldFocused»): dopo
    // la chiusura col trascinamento la barra restava in fondo allo schermo, senza tastiera, finche' iOS non toglieva il
    // cursore (quattro fotogrammi nel video del 19/12 15:09, build #985).
    private var searching: Bool { searchFieldFocused && keyboard.isUp }

    // A467 SEGUITO 6 (seguito 6, 2.2) — in ricerca, lo spazio in fondo alla lista (e a «No shows match your search.»)
    // che tastiera e barra coprono: la lista scorre fin sopra la barra, la scritta sta al centro di quello che si vede.
    private var keyboardInset: CGFloat { searching ? keyboard.covered : 0 }

    // .kbtoolbar (§CSS Q20): alta 46. La stessa misura alla barra e alla copertura che la tiene sulla tastiera.
    private static let doneBarHeight: CGFloat = 46

    // A467 SEGUITO 6 (19/12/2026; seguito 6, 2.1 c e 2.2; CD017 §2) — LA TENDA. La schermata ignora lo spazio della
    // tastiera (`ignoresSafeArea(_:edges:)`, iOS 14.0+,
    // https://developer.apple.com/documentation/swiftui/view/ignoressafearea(_:edges:): «To extend your content into
    // these regions, you can ignore safe areas on specific edges»; `SafeAreaRegions.keyboard`, iOS 14.0+: «The safe
    // area matching the current extent of any software keyboard displayed over the view content»): lista, linea e
    // tondo sono disposti come se la tastiera non ci fosse, e quando la tastiera si apre o si chiude niente di loro
    // cambia posto per causa sua. La tastiera, e con lei la barra «Done» (`keyboardCover`), ci passa sopra.
    // Perche': alla chiusura iOS toglie prima lo spazio della tastiera, col cursore ancora nel campo, e solo dopo, da 2
    // a 30 ms, il cursore (registro della #985). Quello che cambia posto al primo passo si porta dietro il movimento
    // della tastiera anche dopo il secondo: il ritaglio della lista partiva da 393,7 invece che da 687,7 e inseguiva la
    // tastiera, con una fascia scura in mezzo (fotogrammi del 19/12, build #984, #985 e #986). Quello che al primo
    // passo non cambia posto, al secondo va al posto finale di colpo: la barra spariva subito, linea e tondo erano
    // subito al loro posto (stessi fotogrammi). Ora al primo passo non cambia posto niente di quello che resta.
    // Il modificatore sta fuori da tutto, sul bordo della schermata. Al seguito 3, messo sul blocco della lista, sotto
    // la barra, non aveva effetto: fra il blocco e la tastiera c'era la barra.
    // ⚠️ CORRETTO A467 seguito 6 — prima: un `GeometryReader` misurava la tastiera (`keyboardExtent`) e dava alla
    // schermata l'altezza piena solo senza cursore («height: outer.size.height + (searchFieldFocused ? 0 :
    // keyboard.covered)»); col cursore la schermata finiva sulla tastiera, ed era quel passo a muovere la lista.
    // `keyboardExtent` non c'e' piu'.
    // A467 SEGUITO 7 (19/12/2026; seguito 7, 2.1 a e 2.2) — LA PARTE ALTA FERMA. La schermata sta dentro un
    // `GeometryReader`, che qui non misura niente: serve perche' a chi lo contiene risponde sempre «la misura che mi
    // dai» («This view returns a flexible preferred size to its parent layout», iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/geometryreader). `ignoresSafeArea(_:edges:)` allarga il posto
    // della vista verso la tastiera, ma la misura che la vista dichiara al contenitore viene chiesta con lo spazio
    // senza la zona della tastiera (iPhone 13: 516 − 47 = 469). La schermata, da sola, in ricerca ha un'altezza minima
    // (la parte alta, 187,4, piu' lo spazio vuoto in fondo alla lista, 340: 527,4; con «No shows match your search.»
    // 559,4): piu' di 469. Il contenitore centrava quello che avanzava, meta' sopra e meta' sotto, e tutta la parte
    // alta saliva di 29,2 punti (45,2 con la scritta), per riscendere alla chiusura (prova della #988, 19/12 20:57;
    // nel registro «spazio-swiftui fondo:545.2» e «561.2» con la tastiera a 516.0). Sull'iPad il minimo stava sopra la
    // tastiera e non succedeva. Il `GeometryReader` non ha un minimo: viene posato in cima al posto che c'e', da li'
    // si allarga fino in fondo, e dentro la schermata ha sempre la stessa altezza, con la tastiera e senza. Il suo
    // contenuto parte dall'angolo in alto a sinistra e riceve tutta la misura: lo riempie il fondo di `screen`.
    // ⚠️ CORRETTO A467 seguito 7 — prima: «screen.ignoresSafeArea(.keyboard, edges: .bottom)», il modificatore
    // direttamente sulla schermata (seguito 6): il fondo della schermata non dipendeva piu' dalla tastiera, la cima si'.
    var body: some View {
        GeometryReader { _ in
            screen
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background { keyboardSpaceLog }
    }

    // A467 SEGUITO 6 (seguito 6, 2.2 e 2.3; CD017 §3 e §4) — quello che sta attaccato alla tastiera: la barra «Done»,
    // sopra di lei la sfumatura della lista (alta quanto dice `ListContinuesBelow`, come prima), sotto il fondo dello
    // schermo. Lo tiene sulla tastiera UIKit (`QLiveKeyboardCover`): in apertura, mentre il dito la tira giu', iPhone e
    // iPad. Si vede solo in ricerca; alla chiusura sparisce al primo fotogramma e sotto c'e' gia' la lista. Sta sopra
    // il blocco della lista (`screen`) e arriva fino in fondo allo schermo (`ignoresSafeArea()`): quel posto non cambia
    // con la ricerca ne' con la tastiera, e la parte alta della schermata (campo, ×, casetta) non le sta mai sotto. I
    // tocchi li prende solo la barra, e fuori dalla ricerca nessuno (`allowsHitTesting(_:)`, iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/view/allowshittesting(_:)). La sfumatura e' un disegno:
    // VoiceOver non la legge.
    private func keyboardCover(listContentBottom: CGFloat) -> some View {
        GeometryReader { geo in
            QLiveKeyboardCover(isActive: searchFieldFocused,
                               top: Self.globalFrame(geo).minY,
                               listContentBottom: listContentBottom,
                               barHeight: Self.doneBarHeight,
                               backdrop: screenBackground,
                               onChange: { keyboard = $0 }) {
                VStack(spacing: 0) {
                    listFade
                        .frame(maxHeight: .infinity)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    keyboardDoneBar
                }
                // La barra sta sul fondo della sua vista anche quando la tastiera, tirata dal dito, e' quasi fuori dallo
                // schermo: l'area sicura in fondo non la stacca dalla tastiera.
                .ignoresSafeArea(.all, edges: .bottom)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(searching)
    }

    // A467 SEGUITO 6 (seguito 6, 2.3 a e 2.6) — nel registro, il fondo dello spazio che SwiftUI lascia sopra la tastiera,
    // ogni volta che cambia: la schermata non lo usa piu', ma dice se su quell'apparecchio SwiftUI segue la tastiera
    // mentre il dito la tira giu' (iPhone con iOS 27.2: si', registro della #985; iPad della prova: no, video del 19/12).
    // `task(id:)` (iOS 15.0+, https://developer.apple.com/documentation/swiftui/view/task(id:name:priority:file:line:_:)):
    // «a task to perform before this view appears or when a specified value changes». Non disegna niente.
    // A467 SEGUITO 7 (19/12/2026; seguito 7, 2.5) — e' anche la riga che prova la parte alta ferma: il valore e' il
    // fondo del posto che la schermata dichiara al contenitore. A tastiera aperta deve essere il bordo alto della
    // tastiera (iPhone 13: 516.0; iPad della prova: 760.0). Alla #988 sull'iPhone era 545.2: i 29,2 punti in piu'
    // erano la meta' di quello che non ci stava, e l'altra meta' era la salita della parte alta (`body`).
    private var keyboardSpaceLog: some View {
        GeometryReader { geo in
            let bottom = Double(Self.globalFrame(geo).maxY)
            Color.clear
                .task(id: bottom) {
                    os_log("[Q-BEATS][A467-S6] spazio-swiftui fondo:%.1f", log: .default, type: .default, bottom)
                }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var screen: some View {
        ZStack {
            // --qlive-bg #0e0e10: resta inline nelle viste Q-Live (QLiveKit, nota di testa).
            screenBackground
                .ignoresSafeArea()
                // Q20 §2, gesto perdonante: tap fuori dal campo congeda (non il canonico).
                .onTapGesture { searchFieldFocused = false }

            VStack(spacing: 0) {
                // ⚠️ CORRETTO A467 seguito 3 (19/12/2026; seguito 3, 2.3) — prima: «onHome: onExit» e «onSwitch:
                // onSwitchToStage»: con la tastiera aperta la schermata di arrivo compariva schiacciata (`leave`).
                RoomSwitchBar(
                    active: .qLive,
                    onHome: { leave(to: "home", onExit) },
                    variant: .full,
                    onSwitch: { leave(to: "q-stage", onSwitchToStage) }
                )

                scrhead

                if !store.setlists.isEmpty {
                    searchRow
                }

                // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.2) — `content` rende piu' viste (lista, linea, tondo): nel
                // `VStack` le tre sono un blocco solo.
                // ⚠️ CORRETTO A467 seguito 6 (19/12/2026; seguito 6, 2.4) — prima, qui: la storia di
                // `.ignoresSafeArea(.keyboard, edges: .bottom)` sul blocco (seguiti 3, 4 e 5), che sotto la barra non aveva
                // effetto, e «Che cosa si vede mentre la tastiera scende lo decide `showList`». Ora lo spazio della
                // tastiera lo ignora tutta la schermata (`body`), e mentre la tastiera scende la lista e' gia' ferma al
                // posto finale. Q20 §4/§6 resta vero: `.keyboard` e' una regione distinta da `.container`.
                VStack(spacing: 0) {
                    content
                }
                // A467 SEGUITO 6 (seguito 6, 2.2 e 2.3) — sopra il blocco, quello che sta attaccato alla tastiera
                // (`keyboardCover`). Il fondo del contenuto della lista (`showList`) sale fin qui: lo usa la sfumatura
                // sulla barra «Done».
                .overlayPreferenceValue(ShowListContentBottomKey.self) { contentBottom in
                    keyboardCover(listContentBottom: contentBottom)
                }
            }
        }
        // Q20 §1: barra propria — non più `ToolbarItemGroup(.keyboard)`, scartato dal
        // referee (bug riprodotti su forum sviluppatori Apple, thread 709227 e 736040;
        // e comunque uno slot dentro una barra dipinta dal SISTEMA, non da noi).
        // ⚠️ CORRETTO A467 seguito 6 (19/12/2026; seguito 6, 2.2 e 2.3) — prima: la barra stava qui, in un
        // «.safeAreaInset(edge: .bottom, spacing: 0) { if searchFieldFocused { keyboardDoneBar } }», sopra lo spazio della
        // tastiera di SwiftUI. Ora sta sulla tastiera per mano di UIKit (`keyboardCover`, qui sopra): la barra e la
        // lista non hanno piu' niente fra loro (la sfumatura finisce sul filo della barra, come dal seguito 3), e fra la
        // barra e la tastiera non si apre mai una fascia (CD017 §4).
        // Seguito 3, 2.3 — nel registro, il momento in cui la tastiera comincia a chiudersi: all'uscita deve stare fra le
        // due righe di `leave`.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            os_log("[Q-BEATS][A467-S3] tastiera in chiusura", log: .default, type: .default)
        }
        // A467 SEGUITO 4 (19/12/2026; seguito 4, 2.3) — nel registro, il movimento della tastiera come lo annuncia iOS.
        // ⚠️ CORRETTO A467 seguito 6 (seguito 6, 2.4) — prima, alla chiusura, anche la riga «A467-S5 tastiera chiude
        // cursore:…»: tolta, la schermata non dipende piu' da chi va via per primo.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
            Self.logKeyboard("apre", note)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { note in
            Self.logKeyboard("chiude", note)
        }
    }

    // A467 SEGUITO 4 (seguito 4, 2.3) — durata, curva e bordo alto della tastiera prima e dopo il movimento, dall'avviso
    // di iOS (`keyboardAnimationDurationUserInfoKey` e `keyboardAnimationCurveUserInfoKey`, iOS 3.0+,
    // https://developer.apple.com/documentation/uikit/uiresponder/keyboardanimationdurationuserinfokey e
    // https://developer.apple.com/documentation/uikit/uiresponder/keyboardanimationcurveuserinfokey;
    // `keyboardFrameBeginUserInfoKey` e `keyboardFrameEndUserInfoKey`, iOS 3.2+,
    // https://developer.apple.com/documentation/uikit/uiresponder/keyboardframebeginuserinfokey e
    // https://developer.apple.com/documentation/uikit/uiresponder/keyboardframeenduserinfokey). −1: il dato manca. Solo
    // registro: nessuna misura della schermata viene da qui.
    private static func logKeyboard(_ movement: String, _ note: Notification) {
        let info = note.userInfo ?? [:]
        let duration = (info[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? -1
        let curve = (info[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber)?.intValue ?? -1
        let begin = (info[UIResponder.keyboardFrameBeginUserInfoKey] as? NSValue)?.cgRectValue.minY ?? -1
        let end = (info[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue.minY ?? -1
        os_log("[Q-BEATS][A467-S4] tastiera %{public}@ durata:%.3f curva:%ld da:%.1f a:%.1f", log: .default, type: .default,
               movement, duration, curve, Double(begin), Double(end))
    }

    // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.3) — le tre uscite (la casetta, la pillola Q-STAGE, il tocco su uno show)
    // con la tastiera aperta: prima si chiude la tastiera, poi, nello stesso tocco e senza attese, cambia la schermata.
    // Se la schermata cambiasse per prima, quella di arrivo nascerebbe con lo spazio della tastiera ancora occupato,
    // schiacciata. Si passa da UIKit perche' agisce subito: `sendAction(_:to:from:for:)` senza destinatario va al primo
    // responder (iOS 2.0+, https://developer.apple.com/documentation/uikit/uiapplication/sendaction(_:to:from:for:)),
    // cioe' il campo di ricerca, e `resignFirstResponder()` (iOS 2.0+,
    // https://developer.apple.com/documentation/uikit/uiresponder/resignfirstresponder()) gli toglie il cursore;
    // `searchFieldFocused = false` varrebbe solo al disegno dopo, quando il campo non c'e' gia' piu'. Senza cursore nel
    // campo: solo il passaggio, come prima.
    @MainActor
    private func leave(to destination: String, _ go: () -> Void) {
        if searchFieldFocused {
            os_log("[Q-BEATS][A467-S3] uscita verso:%{public}@ - chiudo la tastiera", log: .default, type: .default,
                   destination)
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            os_log("[Q-BEATS][A467-S3] uscita verso:%{public}@ - cambio schermata", log: .default, type: .default,
                   destination)
        }
        go()
    }

    // Q20 §1: gesto canonico — «Done» su barra propria pinnata sopra la tastiera (`keyboardCover`),
    // sempre visibile, ≥44pt, arancio = accento Q-Live, unica azione della barra.
    private var keyboardDoneBar: some View {
        HStack {
            Spacer()
            Button {
                searchFieldFocused = false
            } label: {
                Text("Done")
                    .font(.jbMono(.bold, size: 15))
                    .tracking(0.4)
                    .foregroundColor(QLiveTheme.accent)
            }
            .frame(minWidth: 56, minHeight: 44, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .frame(height: Self.doneBarHeight)
        // .kbtoolbar (§CSS Q20): bg #1c1c20 + hairline superiore .13.
        .background(QLiveTheme.kbbar)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.13)).frame(height: 1)
        }
        // ⚠️ CORRETTO A467 seguito 6 (seguito 6, 2.6) — prima: «.frame(height: 46)» e, in coda, la riga di registro
        // «barra-Done bordo-alto» (`topEdgeLog`). La barra ora e' ospitata dalla copertura, e la riga la scrive lei, con
        // la stessa forma (`QLiveKeyboardCoverController.measure`).
    }

    // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.1 c) — una riga di registro col bordo alto di una vista nello spazio dello
    // schermo, quando la tastiera ha finito di chiudersi: la linea. Deve essere uguale al «fondo» della riga «sfumatura»
    // (`showList`). Non disegna niente.
    // ⚠️ CORRETTO A467 seguito 6 (seguito 6, 2.6) — prima: «quando la tastiera ha finito di aprirsi o di chiudersi: la
    // barra «Done» con la tastiera aperta, la linea con la tastiera chiusa». La riga della barra la scrive la copertura.
    private func topEdgeLog(of name: String, on notification: Notification.Name) -> some View {
        GeometryReader { geo in
            let top = Double(Self.globalFrame(geo).minY)
            Color.clear
                .onReceive(NotificationCenter.default.publisher(for: notification)) { _ in
                    os_log("[Q-BEATS][A467-S3] %{public}@ bordo-alto:%.1f", log: .default, type: .default, name, top)
                }
        }
    }

    // MARK: - Header (.scrhead §CSS) — h1 col totale sotto + badge .ro a destra del titolo
    // ⚠️ CORRETTO A467 (17/12/2026; mandato A467, par. 2.4 a) — prima: «h1 + badge .ro (NON .cnt: Q-Live è read-only)».

    private var scrhead: some View {
        HStack(alignment: .firstTextBaseline) {
            // A467 (par. 2.4 a; CD012 C6, punto 1) — il totale sotto il titolo, nella veste di Q-Stage › Shows
            // (UI/QStage/ShowsListView.swift, `scrhead`): JetBrains Mono medium 12, tracking 0.5, `text2`, 3 sotto il
            // titolo. «Read-only» resta nella riga del titolo: la prima linea di base del blocco e' quella di «Shows».
            VStack(alignment: .leading, spacing: 3) {
                Text("Shows")
                    .font(.custom("Inter-ExtraBold", size: 29))
                    .tracking(-0.6)
                    .foregroundColor(.white)
                if let showCountLabel {
                    Text(showCountLabel)
                        .font(.jbMono(.medium, size: 12))
                        .tracking(0.5)
                        .foregroundColor(QStageTheme.text2)
                }
            }
            Spacer(minLength: 0)
            roBadge
        }
        .padding(.top, 8)
        .padding(.horizontal, 18)
        .padding(.bottom, 12)
    }

    // A467 (par. 2.4 a) — la riga sotto «Shows»; nil con la libreria non caricata (la riga non c'e'). La stessa
    // regola e lo stesso testo di Q-Stage › Shows (Models/CatalogTotalText.swift).
    // A467 SEGUITO 2 (18/12/2026; seguito 2, 2.2; CD016 §2 e §3; punto 163, Mauro 18/12 16:26) — col campo di ricerca
    // vuoto il totale («18 shows»); con del testo nel campo i trovati sul totale («5 of 18 shows»). I trovati sono le
    // schede a schermo: `visibleShows`, la stessa lista filtrata che la vista mostra.
    // ⚠️ CORRETTO A467 seguito 2 — prima: «il totale di tutti gli show, anche con la ricerca attiva» e
    // «CatalogTotalText.shows(store.setlists.count, libraryNotLoaded: store.isLibraryNotLoaded)».
    private var showCountLabel: String? {
        CatalogTotalText.shows(store.setlists.count, found: visibleShows.count, searchText: searchText,
                               libraryNotLoaded: store.isLibraryNotLoaded)
    }

    // .ro (§CSS): lucchetto 11×11 + «Read-only» JetBrains Mono 9.5/700, ls 1, UPPERCASE,
    // colore --live-l, bg live .12, bordo live .32, padding 4/8, radius 7, gap 5.
    private var roBadge: some View {
        HStack(spacing: 5) {
            LockIconShape()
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

    // MARK: - Search row (.searchrow / .search §CSS) — SENZA .sortbtn (Q15); omessa nell'empty

    // A467 SEGUITO 7 (19/12/2026; seguito 7, 2.1 c e 2.4) — IL CAMPO AL PRIMO TOCCO. Un tocco dovunque nel riquadro
    // (i 40 punti di altezza, la lente compresa) mette il cursore nel campo: dietro il contenuto c'e' un bersaglio
    // grande quanto il riquadro (`searchBoxTapTarget`). La lente, la scritta «Search shows» e il bordo sono disegni e
    // non fermano i tocchi (`allowsHitTesting(_:)`, iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/view/allowshittesting(_:)). Il `TextField` e la × restano
    // davanti al bersaglio e ricevono i loro tocchi come prima: nessun gesto nuovo sta sopra o intorno a loro. La ×
    // svuota il campo e non tocca il cursore (Q20 §5), come prima.
    // ⚠️ CORRETTO A467 seguito 7 — prima: il cursore lo metteva solo un tocco sul `TextField`, che e' alto quanto la
    // sua riga di testo (circa 16 punti dei 40 del riquadro) e comincia dopo la lente; sopra, sotto, sulla lente e
    // sui margini il tocco cadeva sul fondo del riquadro e non succedeva niente («pur toccandolo non sempre si
    // attiva», Mauro, 19/12 21:19). Era cosi' da master.
    // ⚠️ CORRETTO A467 seguito 8 (20/12/2026; seguito 8, 2.2) — prima, qui sopra: «Il `TextField` e la × restano
    // davanti al bersaglio e ricevono i loro tocchi come prima: nessun gesto nuovo sta sopra o intorno a loro». Il
    // `TextField` si'. La × ora prende il tocco su 44 × 44 punti intorno al suo centro (`xclearButton`): quel quadrato
    // sta davanti agli ultimi 3 punti del `TextField` e al bersaglio, ed esce dal riquadro di 2 punti sopra e sotto.
    private var searchRow: some View {
        HStack(spacing: 9) {
            SearchIconShape()
                .stroke(QStageTheme.text3,
                        style: StrokeStyle(lineWidth: 1.8 * 15 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: 15, height: 15)
                .allowsHitTesting(false)   // seguito 7, 2.4: un disegno, il tocco passa al riquadro
            // Placeholder colorato --text3 (SwiftUI non stila il placeholder nativo): ZStack esplicito.
            ZStack(alignment: .leading) {
                if searchText.isEmpty {
                    Text("Search shows")
                        .font(.jbMono(.regular, size: 12))
                        .tracking(0.3)
                        .foregroundColor(QStageTheme.text3)
                        .allowsHitTesting(false)   // seguito 7, 2.4: un disegno, il tocco passa al campo o al riquadro
                }
                TextField("", text: $searchText)
                    .font(.jbMono(.regular, size: 12))
                    .foregroundColor(QStageTheme.text)
                    // ⚠️ default CC (flag in testa): caret = accento stanza, specchio ShowsListView.
                    .tint(QStageTheme.orange)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .focused($searchFieldFocused)
                    .submitLabel(.search)
                    .onSubmit {
                        // Q20 §6: Return = «Search» conferma il filtro E congeda, query conservata.
                        searchFieldFocused = false
                    }
            }
            // Q20 §5: a svuotare è SOLO la «×» — azione esplicita e separata, riporta la lista
            // completa. Non tocca il focus: il congedo resta un evento distinto.
            if !searchText.isEmpty {
                xclearButton
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity)
        .frame(height: 40)
        // Seguito 7, 2.4 — il bersaglio del tocco: dietro il contenuto del riquadro, davanti al suo fondo
        // (`background(alignment:content:)`, iOS 15.0+,
        // https://developer.apple.com/documentation/swiftui/view/background(alignment:content:)).
        .background { searchBoxTapTarget }
        // .qlive .search (§CSS): bg --qlive-surf, bordo --qlive-bd.
        .background(QLiveTheme.surf, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(QLiveTheme.bd, lineWidth: 1)
                .allowsHitTesting(false)   // seguito 7, 2.4: un disegno, il tocco sul bordo passa al riquadro
        )
        .padding(.horizontal, 16)
        .padding(.top, 2)
        .padding(.bottom, 12)
    }

    // A467 SEGUITO 7 (19/12/2026; seguito 7, 2.4 e 2.5) — il bersaglio del tocco del campo di ricerca: trasparente,
    // grande quanto il riquadro (`searchRow`). Al tocco mette il cursore nel campo: «Setting the property's value
    // programmatically has the reverse effect, causing focus to move to the view associated with the updated value»
    // (`FocusState`, iOS 15.0+, https://developer.apple.com/documentation/swiftui/focusstate). Una vista trasparente
    // prende i tocchi su tutta la sua misura con `contentShape(_:eoFill:)` («Defines the content shape for hit
    // testing», iOS 13.0+, https://developer.apple.com/documentation/swiftui/view/contentshape(_:eofill:));
    // `onTapGesture(count:perform:)`, iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/view/ontapgesture(count:perform:). VoiceOver non lo legge: il
    // campo resta l'unica voce.
    // Nel registro tre righe, per la prova breve: dove sta il riquadro nello spazio dello schermo, ogni volta che
    // cambia (la parte alta ferma, 2.2: un valore solo per tutta la prova, con la tastiera e senza); il tocco arrivato
    // al riquadro fuori dal `TextField`; il cursore che entra nel campo o ne esce. `task(id:)`: `keyboardSpaceLog`.
    private var searchBoxTapTarget: some View {
        GeometryReader { geo in
            let frame = Self.globalFrame(geo)
            let top = (Double(frame.minY) * 10).rounded() / 10
            let bottom = (Double(frame.maxY) * 10).rounded() / 10
            let focused = searchFieldFocused
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    os_log("[Q-BEATS][A467-S7] campo tocco-riquadro", log: .default, type: .default)
                    searchFieldFocused = true
                }
                .task(id: "\(top) \(bottom)") {
                    os_log("[Q-BEATS][A467-S7] campo alto:%.1f basso:%.1f", log: .default, type: .default, top, bottom)
                }
                .task(id: focused) {
                    os_log("[Q-BEATS][A467-S7] campo cursore:%{public}@", log: .default, type: .default,
                           focused ? "si" : "no")
                }
        }
        .accessibilityHidden(true)
    }

    // .xclear (§CSS Q20): cerchio 20×20, bg white .22, icona 9×9 colore --qlive-bg (#0e0e10).
    // Posizionato a fine HStack: il TextField davanti si espande da sé (margin-left:auto).
    // A467 SEGUITO 8 (20/12/2026; seguito 8, 2.2) — LA × AL PRIMO TOCCO. Il tasto prende il tocco su un quadrato di
    // 44 × 44 punti col centro nel centro del cerchio («Create controls that measure at least 44 points x 44 points so
    // they can be accurately tapped with a finger», https://developer.apple.com/design/tips, «Hit Targets»): e'
    // l'etichetta del `Button` ad avere quella misura, e la sua area di tocco e' dichiarata con `contentShape(_:eoFill:)`
    // («Defines the content shape for hit testing», iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/view/contentshape(_:eofill:)). Quello che si vede non cambia: il
    // segno resta 9 × 9 al centro, il riquadro del tasto nella riga resta 20 × 20 (l'etichetta ne esce di 12 punti per
    // lato, senza spostare niente) e il cerchio resta il suo fondo. Il quadrato arriva a destra fino al bordo del
    // riquadro del campo; a sinistra copre i 9 punti fra il campo e la × e gli ultimi 3 del `TextField`; sopra e sotto
    // esce dal riquadro del campo (alto 40) di 2 punti, dentro i margini della riga (`searchRow`: 2 sopra, 12 sotto). La
    // × sta davanti al `TextField` e al bersaglio del riquadro (`searchBoxTapTarget`): in quel quadrato il tocco e' suo.
    // Svuota e non tocca il cursore (Q20 §5), come prima; a campo vuoto non c'e' (`searchRow`), e la sua area con lei.
    // Nel registro, per la prova breve, una riga a ogni volta che la × svuota il campo.
    // ⚠️ CORRETTO A467 seguito 8 — prima: l'etichetta del `Button` era il solo segno, «.frame(width: 9, height: 9)», e
    // il tocco lo prendeva al piu' quel quadratino: i colpi sul cerchio o accanto cadevano sul bersaglio del riquadro
    // («la x devo schiacciarla più volte prima che funzioni», Mauro, 20/12 08:42; nei registri della #989 24 e 17 righe
    // «campo tocco-riquadro» di fila). Era cosi' da master.
    private var xclearButton: some View {
        Button {
            os_log("[Q-BEATS][A467-S8] x svuota lettere:%ld", log: .default, type: .default, searchText.count)
            searchText = ""
        } label: {
            XClearIconShape()
                .stroke(Color(hex: "#0e0e10"),
                        style: StrokeStyle(lineWidth: 2 * 9 / 12, lineCap: .round))
                .frame(width: 9, height: 9)
                .frame(width: Self.clearTapSide, height: Self.clearTapSide)
                .contentShape(Rectangle())
        }
        .frame(width: 20, height: 20)
        .background(Color.white.opacity(0.22), in: Circle())
    }

    // Seguito 8, 2.2 — il lato dell'area di tocco della ×, in punti.
    private static let clearTapSide: CGFloat = 44

    // MARK: - Corpo (lista / empty Ⓔ / no-match) + MetroFAB in coda (.metrofab margin-top:auto)

    @ViewBuilder
    private var content: some View {
        if store.setlists.isEmpty {
            // Frame Ⓔ (FROZEN): include già CTA «Go to Q-Stage» + MetroFAB in coda (S2).
            // EmptyStateLayout si espande da sé (maxHeight .infinity) → MetroFAB resta in fondo.
            NoShowsToPlayEmptyState(onGoToQStage: onSwitchToStage)
        } else {
            // A467 SEGUITO 6 (19/12/2026; seguito 6, 2.2 e 2.5) — la lista, o «No shows match your search.», prende
            // tutto il posto fino alla linea; in ricerca, senza linea e tondo, fino in fondo, dietro la barra «Done» e la
            // tastiera. La scritta, in ricerca, lascia libero quello che tastiera e barra coprono (`keyboardInset`) e sta
            // al centro di quello che si vede, come prima; quando la tastiera comincia a chiudersi torna al centro
            // finale in un passo solo.
            // ⚠️ CORRETTO A467 seguito 6 — prima: «la lista (o «No shows match your search.») finisce sul primo bordo che
            // incontra: il fondo del suo posto (la barra «Done», o la linea) o la tastiera che scende», e nei seguiti 4 e
            // 5 un `ListAboveKeyboard` messo e poi tolto; il posto finiva sulla barra, e alla chiusura scritta e lista ci
            // arrivavano col movimento della tastiera.
            if visibleShows.isEmpty {
                noMatchHint
                    .padding(.bottom, keyboardInset)
            } else {
                // A467 SEGUITO 7 (19/12/2026; seguito 7, 2.1 b e 2.3) — LA LISTA MAI OLTRE LA SUA FINE. Quando le schede a
                // schermo cambiano (una lettera scritta o cancellata, la ×), la lista nasce di nuovo e parte dalla prima
                // scheda: `id(_:)` con le schede a schermo come valore (`shownShowIDs`), «When the proxy value specified by
                // the `id` parameter changes, the identity of the view — for example, its state — is reset» (iOS 13.0+,
                // https://developer.apple.com/documentation/swiftui/view/id(_:)). Dove la lista e' scorsa e' stato suo.
                // Finche' le schede restano le stesse (una lettera che non cambia i trovati, la tastiera che si apre o si
                // chiude) la lista resta dov'e'. Il cambio non e' animato: `transition(_:)` con `identity` («A transition
                // that returns the input view, unmodified, as the output view», iOS 13.0+,
                // https://developer.apple.com/documentation/swiftui/anytransition/identity) lo tiene tale anche se
                // capitasse dentro un movimento della tastiera.
                // ⚠️ CORRETTO A467 seguito 7 — prima: «showList» e basta. Con la lista scorsa in fondo (18 schede, circa
                // 1028 punti dall'inizio) e i trovati scesi a 6 (contenuto alto circa 497), la lista restava dov'era, oltre
                // la sua fine, vuota, finche' un dito non la toccava (prova della #988, 19/12 21:07: da 26,8 a 33,1 s).
                // La `LazyVStack` crea solo le schede che cadono nella parte che si vede, e li' non ne cadeva nessuna.
                // A467 SEGUITO 8 (20/12/2026; seguito 8, 2.3) — dal seguito 8 la lista e' una `VStack` (`showList`): le
                // schede ci sono tutte dalla nascita. L'`id` resta: che una lista piu' corta della sua posizione torni
                // indietro da sola, Apple non lo scrive.
                showList
                    // Seguito 7, 2.5 — nel registro, ogni volta che la lista nasce: all'ingresso e a ogni cambio dei trovati.
                    .onAppear {
                        os_log("[Q-BEATS][A467-S7] lista nuova trovati:%ld", log: .default, type: .default,
                               visibleShows.count)
                    }
                    .id(shownShowIDs)
                    .transition(.identity)
            }
            // A467 SEGUITO 2 (18/12/2026; seguito 2, 2.1; CD016 §4; DECISIONI_MAURO_2026-12-18, 1.8 e 8.4) — mentre
            // il campo di ricerca ha il cursore (`searchFieldFocused`) la linea e il metronomo tondo non ci sono: la
            // lista (o «No shows match your search.») arriva fino alla barra «Done», il cui filo in alto fa da
            // confine; la sfumatura resta, con la sua regola, e finisce sulla barra. Tornano, nello stesso posto,
            // appena il campo perde il cursore: «Done», Return, il tocco fuori dal campo, il trascinamento della
            // lista. La × svuota il campo e lascia il cursore: restano via. Nessuna animazione loro. Con una tastiera
            // fisica (iPad) il campo puo' avere il cursore senza la tastiera a schermo: la regola e' la stessa, come
            // per la barra «Done» (`body`).
            // ⚠️ CORRETTO A467 seguito 2 — prima: la linea e il tondo sempre, anche col cursore nel campo (sopra la
            // barra «Done», alla prova breve del 18/12).
            // ⚠️ CORRETTO A467 seguito 6 (19/12/2026; seguito 6, 2.3 b; CD017 §4) — prima: «if !searchFieldFocused», e qui
            // sopra «Con una tastiera fisica (iPad) il campo puo' avere il cursore senza la tastiera a schermo: la regola
            // e' la stessa, come per la barra «Done»». La barra senza tastiera sotto non si vede piu' mai, e senza la
            // barra il confine torna a farlo la linea: linea e tondo mancano solo in ricerca (`searching`), cioe' col
            // cursore e con la tastiera a schermo. Tornano quando la tastiera comincia a chiudersi (o quando il dito
            // l'ha tirata giu' del tutto), nati al loro posto: e' la tenda di CD017 §2.
            if !searching {
                // A467 SEGUITO 1 (18/12/2026; seguito 1, 2.3 b; CD015 _2 §3.2; punto 162, Mauro 18/12 09:37) — la
                // linea fra la zona della lista e la zona del metronomo tondo: 1 punto, `QStageTheme.line2` (bianco
                // .14, la stessa linea in tutta l'app), da bordo a bordo dello schermo, al fondo della lista (o di
                // «No shows match your search.»). C'e' quando la lista c'e' e la schermata non e' in ricerca (`searching`;
                // ⚠️ CORRETTO A467 seguito 6 — prima: «e il campo di ricerca non ha il cursore»);
                // nello stato vuoto Ⓔ (sopra) no. Un disegno: non prende i tocchi (`allowsHitTesting(_:)`, iOS 13.0+,
                // https://developer.apple.com/documentation/swiftui/view/allowshittesting(_:)), VoiceOver non la
                // legge (`accessibilityHidden(_:)`, iOS 14.0+,
                // https://developer.apple.com/documentation/swiftui/view/accessibilityhidden(_:)). `Rectangle` (iOS
                // 13.0+, https://developer.apple.com/documentation/swiftui/rectangle).
                // ⚠️ CORRETTO A467 seguito 2 — prima: «C'e' sempre quando la lista c'e'».
                Rectangle()
                    .fill(QStageTheme.line2)
                    .frame(maxWidth: .infinity)
                    .frame(height: 1)
                    .background { topEdgeLog(of: "linea", on: UIResponder.keyboardDidHideNotification) }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                // .metrofab (§CSS): margin-top:auto (qui: dopo lo scroll greedy). A467 SEGUITO 1 (18/12/2026; seguito
                // 1, 2.3 c; CD015 _2 §3.3; punto 162, Mauro 18/12 09:37 e 09:49) — 20 fra la linea e il bordo alto
                // del tondo, 16 sotto la scritta «METRONOME», sopra l'area sicura come prima. Lo stesso posto dello
                // stato vuoto Ⓔ (UI/QLive/QLiveEmptyStates.swift): il tondo non salta quando la lista si svuota.
                // ⚠️ CORRETTO A467 seguito 1 — prima: «padding-bottom 30» e `.padding(.bottom, 30)`, 0 fra la lista e
                // il tondo.
                MetroFAB()
                    .padding(.top, 20)
                    .padding(.bottom, 16)
            }
        }
    }

    // A467 SEGUITO 8 (20/12/2026; seguito 8, 2.1 e 2.3) — NIENTE SCHEDE VOLANTI. Le schede stanno in una `VStack`: nascono
    // tutte insieme alla lista, ognuna gia' al suo posto («a `VStack` renders the views all at once, regardless of
    // whether they are on- or offscreen. Use the regular `VStack` when you have a small number of subviews or don't want
    // the delayed rendering behavior of the "lazy" version», iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/vstack). La lista nasce all'ingresso nella schermata e quando
    // cambiano i trovati (`content`), a tastiera ferma o assente: quando la tastiera si apre non c'e' nessuna scheda da
    // creare. E' la scelta che Apple indica come partenza: «always start with a standard stack view and only switch to
    // a lazy stack if profiling your code shows a worthwhile performance improvement»
    // (https://developer.apple.com/documentation/swiftui/picking-container-views-for-your-content).
    // Il costo: tutte le schede vengono costruite alla nascita della lista e ricalcolate a ogni ridisegno della
    // schermata (`showMeta` chiede al negozio le canzoni di ogni show). Con le decine di show di una libreria non pesa;
    // con centinaia non e' misurato.
    // ⚠️ CORRETTO A467 seguito 8 — prima: «LazyVStack(spacing: 11)», che crea una scheda solo quando deve disegnarla
    // («the stack view doesn't create items until it needs to render them onscreen», iOS 14.0+,
    // https://developer.apple.com/documentation/swiftui/lazyvstack). All'apertura della tastiera il riquadro della lista
    // cresce da sopra la linea fino in fondo allo schermo (iPhone 13: da 687,7 a 810), e la prima scheda che stava tutta
    // sotto il bordo vecchio veniva creata in quel momento, dentro il movimento della tastiera: per cinque fotogrammi il
    // suo posto restava vuoto, poi la scheda entrava dall'alto, disegnata sopra le altre, e scendeva al suo posto col
    // passo della tastiera (prova della #989, 20/12: «Test Setlist L1.b» sopra «Show 07», fotogrammi 813-816 del video
    // delle 08:40; «Show 12» fra «Show 06» e «Show 07», 1982-1985 del video delle 10:13). Dove la scheda di sotto era
    // gia' creata, o con la lista in cima, non volava niente.
    private var showList: some View {
        ScrollView {
            // .list (§CSS): padding 0 16, gap 11.
            VStack(spacing: 11) {
                ForEach(visibleShows) { show in
                    showCard(show)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)   // inset di scroll (come ShowsListView)
            // A467 (17/12/2026; mandato A467, par. 2.4 c) — il fondo del contenuto, inset compreso, nello spazio dello
            // schermo: `GeometryReader` (iOS 13.0+, https://developer.apple.com/documentation/swiftui/geometryreader) e
            // `preference(key:value:)` (iOS 13.0+,
            // https://developer.apple.com/documentation/swiftui/view/preference(key:value:)), dietro la lista con
            // `background(alignment:content:)` (iOS 15.0+,
            // https://developer.apple.com/documentation/swiftui/view/background(alignment:content:)).
            .background {
                GeometryReader { geo in
                    Color.clear.preference(key: ShowListContentBottomKey.self, value: Self.globalFrame(geo).maxY)
                }
            }
        }
        // Q20 §2, gesto perdonante: swipe giù interattivo. iOS 16.0+ confermato a fonte
        // (Apple Developer Documentation, scrolldismisseskeyboard(_:).json → introduced 16.0),
        // combacia col minimo del progetto: nessun margine, ma nessuna specifica cade.
        .scrollDismissesKeyboard(.interactively)
        // A467 SEGUITO 6 (19/12/2026; seguito 6, 2.2; CD017 §2) — in ricerca la lista e' lunga fino in fondo allo schermo e
        // tastiera e barra «Done» le stanno sopra: questo spazio vuoto in fondo, alto quanto coprono (`keyboardInset`),
        // fa scorrere l'ultima scheda fin sopra la barra, e tiene li' anche la barretta dello scorrimento
        // (`safeAreaInset(edge:alignment:spacing:content:)`, iOS 15.0+,
        // https://developer.apple.com/documentation/swiftui/view/safeareainset(edge:alignment:spacing:content:)-4s51l).
        // Quando la tastiera comincia a chiudersi lo spazio va via in un passo solo: se la lista era scorsa fino in
        // fondo le schede scendono tutte insieme, al primo fotogramma, e poi la tastiera le scopre (CD017 §2).
        // ⚠️ CORRETTO A467 seguito 6 — prima: in ricerca la lista finiva sul bordo alto della barra «Done», e a muoverla
        // era lo spazio della tastiera.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if searching {
                Color.clear
                    .frame(height: keyboardInset)
                    .allowsHitTesting(false)
            }
        }
        // A467 (par. 2.4 b, c; CD012 C6, punto 2) — la sfumatura in fondo alla lista: larga quanto la lista,
        // dal trasparente al fondo dello schermo (`screenBackground`). Sta sopra la lista, che finisce sopra la linea e il
        // metronomo tondo (`MetroFAB`, fuori da questa vista che scorre): non li copre. Solo quando la lista continua
        // sotto (`ListContinuesBelow`, Models); in fondo, in cima a una lista corta, o senza misura: niente. Non prende i
        // tocchi, VoiceOver non la legge. Il fondo del contenuto arriva con `overlayPreferenceValue(_:_:)` (iOS 13.0+,
        // https://developer.apple.com/documentation/swiftui/view/overlaypreferencevalue(_:_:)); il fondo della parte che
        // si vede e' quello del `GeometryReader` della sfumatura, che ha la misura della vista che scorre.
        // A467 SEGUITO 1 (18/12/2026; seguito 1, 2.3 a; CD015 _2 §3.1) — alta il minore fra 80 e quanto manca alla fine
        // della lista (`ListContinuesBelow.fadeHeight`): si accorcia con quello che manca, fino a sparire. I colori:
        // `listFade`.
        // ⚠️ CORRETTO A467 seguito 6 (19/12/2026; seguito 6, 2.2 e 2.4) — prima, da qui in giu', i pezzi dei seguiti 3, 4
        // e 5, tolti: `clipped()`, poi la maschera con `id(searchFieldFocused)` e `ScrollClipOff` al suo posto; la
        // sfumatura sempre presente, anche alta 0, con `id(searchFieldFocused)`; una seconda sfumatura che doveva
        // accompagnare la tastiera (`keyboardFade`, `listFade(strength:)`, `logKeyboardFade`, righe «A467-S5»). Alla
        // #986 la maschera restava indietro come il ritaglio di prima (fotogrammi del 19/12 16:18: fine della lista a
        // 403 con la tastiera a 528) e la seconda sfumatura, dentro la maschera, non si vedeva. Ora non serve niente di
        // tutto questo: fuori dalla ricerca il riquadro della lista finisce sulla linea e la lista ritaglia da se';
        // quando la tastiera comincia a chiudersi il riquadro ci torna in un passo solo (`body`). Questa sfumatura c'e'
        // solo fuori dalla ricerca, sopra la linea, e nasce al suo posto; in ricerca la sfumatura sta sulla barra «Done»
        // ed e' della copertura (`keyboardCover`).
        .overlayPreferenceValue(ShowListContentBottomKey.self) { contentBottom in
            GeometryReader { geo in
                let viewportBottom = Double(Self.globalFrame(geo).maxY)
                let fadeHeight = ListContinuesBelow.fadeHeight(contentBottom: Double(contentBottom),
                                                               viewportBottom: viewportBottom) ?? 0
                // Seguito 6, 2.6 — nel registro, ogni volta che cambia: se la schermata e' in ricerca e dove finisce
                // il riquadro della lista. La prova della tenda: fra l'avviso «tastiera chiude» e la tastiera chiusa una
                // riga sola, col valore finale (iPhone 13: 687.7; iPad della prova: 959.0), e nessun valore in mezzo.
                // `task(id:)`: `keyboardSpaceLog`.
                let room = searching ? "si" : "no"
                Color.clear
                    .task(id: "\(room) \(viewportBottom)") {
                        os_log("[Q-BEATS][A467-S6] stanza ricerca:%{public}@ lista-fondo:%.1f", log: .default,
                               type: .default, room, viewportBottom)
                    }
                if !searching {
                    listFade
                        .frame(height: CGFloat(fadeHeight))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        // Seguito 3, 2.1 c — le misure nel registro, a tastiera chiusa: il «fondo» deve essere uguale
                        // al bordo alto della linea (`topEdgeLog`). A tastiera aperta la riga la scrive la copertura.
                        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
                            Self.logFade(keyboard: "chiusa", bottom: viewportBottom, height: fadeHeight)
                        }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    // A467 SEGUITO 5 (19/12/2026; seguito 5, 2.2) — i colori della sfumatura in un posto solo, per quella sopra la linea
    // (`showList`) e per quella sopra la barra «Done» (`keyboardCover`): `screenBackground` a 0 in cima, a .7 a meta'
    // altezza, pieno in fondo (CD015 _2 §3.1); fra i punti, lineare (`Gradient(stops:)`, iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/gradient/init(stops:);
    // `LinearGradient(gradient:startPoint:endPoint:)`, iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/lineargradient/init(gradient:startpoint:endpoint:)).
    // ⚠️ CORRETTO A467 seguito 6 (seguito 6, 2.4) — prima: «listFade(strength:)», con una forza per spegnerla senza
    // toglierla: serviva solo alla sfumatura che accompagnava la tastiera, tolta.
    private var listFade: LinearGradient {
        LinearGradient(gradient: Gradient(stops: [
                           .init(color: screenBackground.opacity(0), location: 0),
                           .init(color: screenBackground.opacity(0.7), location: 0.5),
                           .init(color: screenBackground, location: 1)
                       ]),
                       startPoint: .top, endPoint: .bottom)
    }

    // A467 SEGUITO 3 (seguito 3, 2.1 c) — la riga di registro della sfumatura.
    private static func logFade(keyboard: String, bottom: Double, height: Double) {
        os_log("[Q-BEATS][A467-S3] sfumatura tastiera:%{public}@ fondo:%.1f altezza:%.1f",
               log: .default, type: .default, keyboard, bottom, height)
    }

    // A467 (par. 2.4 c) — il riquadro di una vista nello spazio dello schermo, lo stesso per la lista e per la parte che
    // si vede. Da iOS 17 `frame(in:)` con un `CoordinateSpaceProtocol` (iOS 17.0+, non deprecato,
    // https://developer.apple.com/documentation/swiftui/geometryproxy/frame(in:)) e `GlobalCoordinateSpace` (iOS 17.0+,
    // https://developer.apple.com/documentation/swiftui/globalcoordinatespace). Su iOS 16, il minimo del progetto
    // (ios_app/project.yml), la sola strada e' `frame(in:)` con `CoordinateSpace` (iOS 13.0+, segnato deprecato da iOS
    // 27.3 nella documentazione, https://developer.apple.com/documentation/swiftui/geometryproxy/frame(in:)-4d7dw):
    // solo nel ramo per iOS 16, dietro `#available`.
    private static func globalFrame(_ geo: GeometryProxy) -> CGRect {
        if #available(iOS 17.0, *) {
            let space: GlobalCoordinateSpace = .global
            return geo.frame(in: space)
        } else {
            return geo.frame(in: CoordinateSpace.global)
        }
    }

    // .showrow (§CSS): radius 15, padding 15/16, bg --qlive-surf, bordo --qlive-bd,
    // inset-top 1px .04; variante .pick: bg --qlive-pick, bordo live .45. Chevron A DESTRA
    // (§markup frame ②) — riga tap-abile da ⟦S5a⟧: naviga al dettaglio via `onSelectShow`.
    private func showCard(_ show: Setlist) -> some View {
        // ⚠️ default CC (flag in testa): nessun modello last-opened → pick MAI attivo per ora.
        // A405 — la regola sta in una funzione e non nella costante `false`: con la costante il compilatore vede morti i
        // rami `.pick` qui sotto e lo dice (F1, «will never be executed»). Lo stile resta costruito e spento.
        func isLastOpened(_ show: Setlist) -> Bool { false }
        let isPick = isLastOpened(show)
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                // «Untitled show» = fallback per name vuoto (specchio ShowsListView, 10° punto:
                // raggiungibile via import/restore che non valida il nome).
                // A458 (par. 2.5) — anche un nome di soli spazi e' «Untitled show» (Models/CatalogDeletion.swift).
                Text(CatalogDeletion.showName(show))
                    .font(.custom("Inter-SemiBold", size: 16))
                    .tracking(-0.2)
                    .foregroundColor(.white)
                Text(showMeta(show))
                    .font(.jbMono(.regular, size: 10.5))
                    .tracking(0.3)
                    .foregroundColor(QStageTheme.text2)
            }
            Spacer(minLength: 0)
            // Chevron §markup frame ②: viewBox 8×14, stroke 1.8, reso a 8×14 pt (scala 1:1).
            // Colore: pick = live-l @ .85 · plain = white .3 (§markup, due varianti verbatim).
            RowChevronShape()
                .stroke(isPick ? QStageTheme.orangeTint.opacity(0.85) : Color.white.opacity(0.3),
                        style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                .frame(width: 8, height: 14)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .background(isPick ? QLiveTheme.pick : QLiveTheme.surf,
                    in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(isPick ? QStageTheme.orange.opacity(0.45) : QLiveTheme.bd, lineWidth: 1)
        )
        .overlay(
            // box-shadow:inset 0 1px 0 rgba(255,255,255,0.04) (§CSS .showrow) — riga 1px SOLO
            // in cima, tecnica mask-su-strip-2pt (ShowsListView / RoomSwitchBar FIX 3).
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(Color.white.opacity(0.04), lineWidth: 1)
                .mask(VStack(spacing: 0) { Rectangle().frame(height: 2); Spacer(minLength: 0) })
        )
        // ⚠️ CORRETTO A467 seguito 3 (19/12/2026; seguito 3, 2.3) — prima: «onSelectShow(show)».
        .onTapGesture { leave(to: "dettaglio") { onSelectShow(show) } }
    }

    // .mt (§CSS): «N songs» + « · M min» SOLO se la durata stimata dà minuti > 0
    // (§markup frame ②: la terza riga «Prove giovedì» è «5 songs» SENZA « · »).
    // ⚠️ D3 (referee, A53) — N = canzoni RISOLTE, non `songIDs` grezzi: la semantica di casa è
    // già il risolto (lo Start è gattato sul «risolto-non-vuoto», non sul numero di righe) e
    // sul palco la verità utile è «quante ne suono». Allinea questa riga al dettaglio
    // (`QLiveShowDetailView.metaText`), che contava i risolti mentre questa contava i grezzi:
    // stesso show, due numeri a un tap di distanza.
    // ⚠️ Sana anche un'incoerenza PRE-ESISTENTE di questa stessa riga: il conteggio veniva da
    // `songIDs` (orfani inclusi) mentre i minuti venivano già da `estimatedDuration(for:)`, che
    // è `resolve(...).songs.reduce(...)` (`QBeatsStore.swift:166-168`, risolti soltanto) — «5
    // songs · 12 min» dove i 12 minuti erano di 3 canzoni.
    // ⚠️ CORRETTO A456 (08/12/2026; mandato A456, par. 2.9; BUGS, `TD-commenti-falsi-e-nomi-dopo-a445-e-a446` e
    // `TD-commenti-falsi-e-codice-morto-dopo-a443`). Qui sopra «`QBeatsStore.swift:166-168`» rimanda a righe vecchie:
    // `estimatedDuration(for:)` e' in Store/QBeatsStore.swift (a 7421a08ea15fd3729508058fd391fed5c2353bb0, :255-256). E
    // «risolti soltanto» dice meno del vero: i risolti sono le sole canzoni che suonano (`ShowResolution.plays`: ammesse e
    // con almeno una sezione, da A445 e A456); le non ammesse e le senza sezioni non stanno ne' nel numero ne' nei minuti.
    // ⛔ Toccato il SOLO conteggio. Il colore resta `QStageTheme.text2` (`:293`): è uno dei
    // quattro elementi del ticket aperto `TD-qlive-token-text2r-non-onorato`, da fare in quel
    // giro insieme agli altri tre, non qui.
    private func showMeta(_ show: Setlist) -> String {
        let s = store.resolve(show).songs.count
        let songs = "\(s) \(s == 1 ? "song" : "songs")"
        let minutes = Int((store.estimatedDuration(for: show) / 60).rounded())
        guard minutes > 0 else { return songs }
        return "\(songs) · \(minutes) min"   // · = MIDDLE DOT U+00B7 (verbatim dal freeze)
    }

    // 9° punto ShowsListView (default CC, specchiato — flag in testa): show esistenti,
    // search senza match. Il MetroFAB resta visibile (è l'uscita costante della stanza), salvo mentre il campo di
    // ricerca ha il cursore (`content`).
    // ⚠️ CORRETTO A467 seguito 2 (18/12/2026; seguito 2, 2.1 a) — prima: «Il MetroFAB resta visibile (è l'uscita
    // costante della stanza).»
    // ⚠️ CORRETTO A467 seguito 6 (19/12/2026; seguito 6, 2.3 b) — prima: «salvo mentre il campo di ricerca ha il
    // cursore»: ora salvo in ricerca, cioe' col cursore e con la tastiera a schermo (`searching`).
    private var noMatchHint: some View {
        VStack {
            Spacer()
            Text("No shows match your search.")
                .font(.jbMono(.regular, size: 11))
                .tracking(0.2)
                .foregroundColor(QStageTheme.text3)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// A467 (17/12/2026; mandato A467, par. 2.4 c) — il fondo del contenuto della lista degli show, nello spazio dello
// schermo (`QLiveShowsView.globalFrame`). `PreferenceKey` (iOS 13.0+,
// https://developer.apple.com/documentation/swiftui/preferencekey). Senza misura: −∞, che `ListContinuesBelow` legge
// come «nessuna sfumatura».
private struct ShowListContentBottomKey: PreferenceKey {
    static let defaultValue: CGFloat = -.infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - Icon Shapes (path SVG verbatim dal freeze) — pattern ShowsListView/EmptyStateKit

// .ro lucchetto (§markup): rect x5 y11 w14 h9 rx2 + arco M8 11V8a4 4 0 018 0v3, stroke
// unico 1.9, viewBox 24×24. Arco: semicerchio superiore centro (12,8) r4 — in coordinate
// SwiftUI (y verso il basso) 180°→360° con clockwise:false passa dall'alto (270°).
private struct LockIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var p = Path()
        p.addRoundedRect(in: CGRect(x: rect.minX + 5 * s, y: rect.minY + 11 * s, width: 14 * s, height: 9 * s),
                         cornerSize: CGSize(width: 2 * s, height: 2 * s))
        p.move(to: pt(8, 11))
        p.addLine(to: pt(8, 8))
        p.addArc(center: pt(12, 8), radius: 4 * s,
                 startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        p.addLine(to: pt(16, 11))
        return p
    }
}

// .search magnifier (§markup): circle cx11 cy11 r7 + line M16.5 16.5 L21 21, stroke 1.8.
// (Copia privata: la gemella in ShowsListView è `private` di quel file — pattern per-file.)
private struct SearchIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var p = Path()
        p.addEllipse(in: CGRect(x: rect.minX + 4 * s, y: rect.minY + 4 * s, width: 14 * s, height: 14 * s)) // cx11 cy11 r7
        p.move(to: pt(16.5, 16.5)); p.addLine(to: pt(21, 21))
        return p
    }
}

// Chevron riga (§markup frame ②): viewBox 0 0 8 14, path M1 1l6 6-6 6 — scala su base 8.
private struct RowChevronShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 8
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var p = Path()
        p.move(to: pt(1, 1))
        p.addLine(to: pt(7, 7))
        p.addLine(to: pt(1, 13))
        return p
    }
}

// .xclear icona (§markup Q20): viewBox 0 0 12 12, due segmenti a X, path M2 2l8 8M10 2l-8 8.
private struct XClearIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 12
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var p = Path()
        p.move(to: pt(2, 2)); p.addLine(to: pt(10, 10))
        p.move(to: pt(10, 2)); p.addLine(to: pt(2, 10))
        return p
    }
}
