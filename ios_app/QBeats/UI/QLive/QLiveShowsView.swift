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

    // A467 (17/12/2026; mandato A467, par. 2.4 b, decisione del referee) — il fondo dello schermo in un valore solo: lo
    // usano il fondo nel `body` e la sfumatura in fondo alla lista (`showList`), cosi' i due non si separano.
    // ⚠️ CORRETTO A467 — prima: «Color(hex: "#0e0e10")» scritto nel `body`.
    private let screenBackground = Color(hex: "#0e0e10")

    // A467 SEGUITO 4 (19/12/2026; seguito 4, 2.2) — fuori da tutto, la misura della tastiera (`keyboardExtent`): il
    // `GeometryReader` (iOS 13.0+, https://developer.apple.com/documentation/swiftui/geometryreader) finisce dove comincia
    // la tastiera, perche' SwiftUI dispone le viste fuori dall'area sicura, tastiera compresa
    // (https://developer.apple.com/documentation/swiftui/view/ignoressafearea(_:edges:)).
    // Col cursore nel campo la schermata finisce li', come prima: la barra «Done» sta sulla tastiera. Senza cursore la
    // schermata e' alta come se la tastiera non ci fosse, anche mentre sta ancora scendendo: la linea e il tondo sono
    // subito al loro posto, e della tastiera tiene conto solo la lista (`ListAboveKeyboard`). Prima, per un momento,
    // linea e tondo prendevano posto sopra la tastiera ancora alta e la lista partiva da li', piu' in alto della loro
    // altezza (iPhone 13: 393,7 invece di 516): poi faceva la stessa corsa della tastiera, ma 122 punti indietro
    // (fotogrammi del 19/12, build #984).
    // ⚠️ CORRETTO A467 seguito 5 (19/12/2026; seguito 5, 2.1 e 2.3) — prima: «della tastiera tiene conto solo la lista
    // (`ListAboveKeyboard`)» e «Prima, per un momento, linea e tondo prendevano posto sopra la tastiera ancora alta e la
    // lista partiva da li'». Il registro della build #985 dice altro: in undici chiusure su undici lo spazio della
    // tastiera va via per primo, col cursore ancora nel campo (la lista arriva a 764,0, sopra la barra «Done» in fondo
    // allo schermo), e il cursore va via da 2 a 30 ms dopo (687,7). Il 393,7 del video e' 687,7 − 294: il riquadro della
    // lista continua il movimento che il primo passo gli ha dato (294 punti, quanto copriva la tastiera) anche dopo che
    // il secondo l'ha spostato (`showList`). `ListAboveKeyboard` non c'e' piu': non riceveva valori intermedi.
    // L'altezza piena senza cursore resta per l'ordine contrario (il cursore che va via prima dello spazio della
    // tastiera, mai visto nel registro): linea e tondo sarebbero comunque al loro posto, dietro la tastiera. Il bordo
    // alto della tastiera (`keyboardExtent`) serve alla sfumatura che la accompagna (`keyboardFade`).
    var body: some View {
        GeometryReader { outer in
            let keyboard = Self.keyboardExtent(outer)
            screen(keyboardTop: keyboard.top)
                .frame(width: outer.size.width,
                       height: outer.size.height + (searchFieldFocused ? 0 : keyboard.covered),
                       alignment: .top)
        }
    }

    // A467 SEGUITO 4 (seguito 4, 2.2) — la tastiera vista da SwiftUI: `top`, il suo bordo alto nello spazio dello schermo
    // (il fondo dello schermo quando non c'e'); `covered`, quanto copre sopra l'area sicura del telefono (0 quando non
    // c'e'). `safeAreaInsets` di SwiftUI (iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/geometryproxy/safeareainsets) comprende la tastiera; quella della
    // finestra (`UIView.safeAreaInsets`, iOS 11.0+, https://developer.apple.com/documentation/uikit/uiview/safeareainsets;
    // `UIWindowScene.keyWindow`, iOS 15.0+, https://developer.apple.com/documentation/uikit/uiwindowscene/keywindow) no: la
    // differenza e' la tastiera. Senza finestra: come se la tastiera non ci fosse.
    @MainActor
    private static func keyboardExtent(_ outer: GeometryProxy) -> (top: CGFloat, covered: CGFloat) {
        let safeBottom = globalFrame(outer).maxY
        let inset = outer.safeAreaInsets.bottom
        let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first
        let covered = max(0, inset - (window?.safeAreaInsets.bottom ?? inset))
        return (top: covered > 0.5 ? safeBottom : safeBottom + inset, covered: covered)
    }

    private func screen(keyboardTop: CGFloat) -> some View {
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

                // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.2) — `content` rende piu' viste (lista, linea, tondo) e un
                // modificatore messo su un gruppo va a ogni vista del gruppo, non al gruppo («The modifier applies to all
                // members of the group — and not to the group itself», https://developer.apple.com/documentation/swiftui/group,
                // iOS 13.0+). Nel `VStack` le tre sono un blocco solo, e `.ignoresSafeArea(.keyboard, …)` vale per il
                // blocco: quando il cursore va via e la tastiera sta ancora scendendo, la lista prende subito il suo
                // posto finale, sopra la linea. Prima la lista, che non tocca il fondo, finiva per un momento dove la
                // linea sarebbe stata sopra la tastiera, e la sfumatura scendeva da li' (fotogrammi del 19/12).
                // ⚠️ CORRETTO A467 seguito 3 — prima: «content» senza il `VStack`.
                // ⚠️ CORRETTO A467 seguito 4 (19/12/2026; seguito 4, 2.1) — prima: «la lista prende subito il suo posto
                // finale, sopra la linea», smentito dal video delle 12:53 (build #984): alla chiusura la lista partiva
                // ancora da 393,7, come senza il blocco. A giudicare dai fotogrammi, qui dentro, sotto il
                // `safeAreaInset` della barra, il modificatore non ha effetto ne' con la barra ne' senza. Il posto
                // finale lo da' ora l'altezza della schermata (`body`); il blocco resta, il modificatore no.
                // ⚠️ CORRETTO A467 seguito 5 (19/12/2026; seguito 5, 2.1) — prima: «Il posto finale lo da' ora l'altezza
                // della schermata (`body`)»: quando il cursore va via lo spazio della tastiera non c'e' gia' piu'
                // (registro della #985), e il posto finale lo da' la disposizione di sempre. Che cosa si vede mentre
                // la tastiera scende lo decide `showList`.
                VStack(spacing: 0) {
                    content(keyboardTop: keyboardTop)
                }
                    // Q20 §4/§6: spostato qui, non più su tutto il `body` — `.keyboard`
                    // è una SafeAreaRegions distinta da `.container` (Apple, doc
                    // SafeAreaRegions: case separati). NON cancella l'inset della barra
                    // sotto (§7 qui sotto), che contribuisce alla regione `.container`,
                    // non a `.keyboard`.
                    // ⚠️ CORRETTO A467 seguito 2 (18/12/2026; seguito 2, 2.1 h) — prima: «Occlude MetroFAB/lista
                    // sotto la tastiera». Alla prova breve del 18/12 (build #980, iPhone 13, passo 4) con la tastiera
                    // aperta la linea e il metronomo tondo stavano sopra la barra «Done» e alla lista restava una
                    // scheda: la barra e' un `safeAreaInset` del `body` (qui sotto) e il contenuto finisce sopra di
                    // lei; questo modificatore non lo impedisce. La regola nuova: mentre il campo di ricerca ha il
                    // cursore la linea e il tondo non ci sono e la lista arriva alla barra «Done» (`content`).
                    // ⚠️ CORRETTO A467 seguito 3 (19/12/2026; seguito 3, 2.2) — prima non era detto: con la barra
                    // presente il modificatore non cambia niente; conta quando la barra non c'e' piu' e la tastiera
                    // sta ancora scendendo (il blocco qui sopra).
                    // ⚠️ CORRETTO A467 seguito 4 (19/12/2026; seguito 4, 2.2) — prima:
                    // «.ignoresSafeArea(.keyboard, edges: .bottom)»: tolto, non contava nemmeno li' (qui sopra).
            }
        }
        // Q20 §1: barra propria — non più `ToolbarItemGroup(.keyboard)`, scartato dal
        // referee (bug riprodotti su forum sviluppatori Apple, thread 709227 e 736040;
        // e comunque uno slot dentro una barra dipinta dal SISTEMA, non da noi).
        // `safeAreaInset` compone con la safe-area automatica da tastiera: mostrata
        // solo a fuoco, si posiziona sopra di essa senza calcoli manuali.
        // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.1) — `spacing: 0`: la lista, e con lei la sfumatura, finisce sul
        // bordo alto della barra. Senza, SwiftUI mette fra le due la distanza di sistema («or nil to use the default
        // amount of spacing», https://developer.apple.com/documentation/swiftui/view/safeareainset(edge:alignment:spacing:content:)-4s51l,
        // iOS 15.0+): 8 punti sulla foto del 19/12 (iPhone 13, build #983), la striscia dove la scheda tornava piena.
        // ⚠️ CORRETTO A467 seguito 3 — prima: «.safeAreaInset(edge: .bottom) {».
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if searchFieldFocused {
                keyboardDoneBar
            }
        }
        // Seguito 3, 2.3 — nel registro, il momento in cui la tastiera comincia a chiudersi: all'uscita deve stare fra le
        // due righe di `leave`.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            os_log("[Q-BEATS][A467-S3] tastiera in chiusura", log: .default, type: .default)
        }
        // A467 SEGUITO 4 (19/12/2026; seguito 4, 2.3) — nel registro, il movimento della tastiera come lo annuncia iOS.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
            Self.logKeyboard("apre", note)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { note in
            Self.logKeyboard("chiude", note)
            // A467 SEGUITO 5 (19/12/2026; seguito 5, 2.4) — una riga per chiusura: il campo ha ancora il cursore quando
            // iOS annuncia che la tastiera se ne va? Atteso «si» (registro della #985: lo spazio della tastiera va via
            // prima del cursore). «no» vuol dire l'ordine contrario, quello per cui resta l'altezza piena del `body`.
            os_log("[Q-BEATS][A467-S5] tastiera chiude cursore:%{public}@", log: .default, type: .default,
                   searchFieldFocused ? "si" : "no")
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

    // Q20 §1: gesto canonico — «Done» su barra propria pinnata sopra la tastiera,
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
        .frame(height: 46)
        // .kbtoolbar (§CSS Q20): bg #1c1c20 + hairline superiore .13.
        .background(QLiveTheme.kbbar)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.13)).frame(height: 1)
        }
        .background { topEdgeLog(of: "barra-Done", on: UIResponder.keyboardDidShowNotification) }
    }

    // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.1 c) — una riga di registro col bordo alto di una vista nello spazio dello
    // schermo, quando la tastiera ha finito di aprirsi o di chiudersi: la barra «Done» con la tastiera aperta, la linea
    // con la tastiera chiusa. Deve essere uguale al «fondo» della riga «sfumatura» (`showList`). Non disegna niente.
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

    private var searchRow: some View {
        HStack(spacing: 9) {
            SearchIconShape()
                .stroke(QStageTheme.text3,
                        style: StrokeStyle(lineWidth: 1.8 * 15 / 24, lineCap: .round, lineJoin: .round))
                .frame(width: 15, height: 15)
            // Placeholder colorato --text3 (SwiftUI non stila il placeholder nativo): ZStack esplicito.
            ZStack(alignment: .leading) {
                if searchText.isEmpty {
                    Text("Search shows")
                        .font(.jbMono(.regular, size: 12))
                        .tracking(0.3)
                        .foregroundColor(QStageTheme.text3)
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
        // .qlive .search (§CSS): bg --qlive-surf, bordo --qlive-bd.
        .background(QLiveTheme.surf, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(QLiveTheme.bd, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 2)
        .padding(.bottom, 12)
    }

    // .xclear (§CSS Q20): cerchio 20×20, bg white .22, icona 9×9 colore --qlive-bg (#0e0e10).
    // Posizionato a fine HStack: il TextField davanti si espande da sé (margin-left:auto).
    private var xclearButton: some View {
        Button {
            searchText = ""
        } label: {
            XClearIconShape()
                .stroke(Color(hex: "#0e0e10"),
                        style: StrokeStyle(lineWidth: 2 * 9 / 12, lineCap: .round))
                .frame(width: 9, height: 9)
        }
        .frame(width: 20, height: 20)
        .background(Color.white.opacity(0.22), in: Circle())
    }

    // MARK: - Corpo (lista / empty Ⓔ / no-match) + MetroFAB in coda (.metrofab margin-top:auto)

    @ViewBuilder
    private func content(keyboardTop: CGFloat) -> some View {
        if store.setlists.isEmpty {
            // Frame Ⓔ (FROZEN): include già CTA «Go to Q-Stage» + MetroFAB in coda (S2).
            // EmptyStateLayout si espande da sé (maxHeight .infinity) → MetroFAB resta in fondo.
            NoShowsToPlayEmptyState(onGoToQStage: onSwitchToStage)
        } else {
            // A467 SEGUITO 4 (19/12/2026; seguito 4, 2.2) — la lista (o «No shows match your search.») finisce sul primo
            // bordo che incontra: il fondo del suo posto (la barra «Done», o la linea) o la tastiera che scende.
            // ⚠️ CORRETTO A467 seguito 4 — prima: lista e scritta senza `ListAboveKeyboard`.
            // ⚠️ CORRETTO A467 seguito 5 (19/12/2026; seguito 5, 2.2 e 2.3) — prima: lista e scritta dentro un
            // `GeometryReader` e `ListAboveKeyboard`, che doveva fermare la lista sul bordo della tastiera a ogni
            // fotogramma e non riceveva valori intermedi (registro della #985: «tastiera» da 516 a 844 in un passo solo).
            // Tolti: lista e scritta stanno di nuovo nel blocco come al seguito 3; con la tastiera in movimento se ne
            // occupa `showList`.
            if visibleShows.isEmpty {
                noMatchHint
            } else {
                showList(keyboardTop: keyboardTop)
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
            if !searchFieldFocused {
                // A467 SEGUITO 1 (18/12/2026; seguito 1, 2.3 b; CD015 _2 §3.2; punto 162, Mauro 18/12 09:37) — la
                // linea fra la zona della lista e la zona del metronomo tondo: 1 punto, `QStageTheme.line2` (bianco
                // .14, la stessa linea in tutta l'app), da bordo a bordo dello schermo, al fondo della lista (o di
                // «No shows match your search.»). C'e' quando la lista c'e' e il campo di ricerca non ha il cursore;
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

    private func showList(keyboardTop: CGFloat) -> some View {
        ScrollView {
            // .list (§CSS): padding 0 16, gap 11.
            LazyVStack(spacing: 11) {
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
        // A467 (par. 2.4 b, c; CD012 C6, punto 2) — la sfumatura in fondo alla lista: larga quanto la lista,
        // dal trasparente al fondo dello schermo (`screenBackground`). Sta sopra la lista, che finisce sopra la linea e il
        // metronomo tondo (`MetroFAB`, fuori da questa vista che scorre): non li copre. Solo quando la lista continua
        // sotto (`ListContinuesBelow`, Models); in fondo, in cima a una lista corta, o senza misura: niente. Non prende i
        // tocchi, VoiceOver non la legge. Il fondo del contenuto arriva con `overlayPreferenceValue(_:_:)` (iOS 13.0+,
        // https://developer.apple.com/documentation/swiftui/view/overlaypreferencevalue(_:_:)); il fondo della parte che
        // si vede e' quello del `GeometryReader` della sfumatura, che ha la misura della vista che scorre.
        // A467 SEGUITO 1 (18/12/2026; seguito 1, 2.3 a; CD015 _2 §3.1) — alta il minore fra 80 e quanto manca alla fine
        // della lista (`ListContinuesBelow.fadeHeight`): si accorcia con quello che manca, fino a sparire. Il colore in
        // tre punti: `screenBackground` a 0 in cima, a .7 a meta' altezza, pieno in fondo; fra i punti, lineare
        // (`Gradient(stops:)`, iOS 13.0+, https://developer.apple.com/documentation/swiftui/gradient/init(stops:);
        // `LinearGradient(gradient:startPoint:endPoint:)`, iOS 13.0+,
        // https://developer.apple.com/documentation/swiftui/lineargradient/init(gradient:startpoint:endpoint:)).
        // ⚠️ CORRETTO A467 seguito 1 — prima: «alta 40», due colori (`screenBackground` da 0 a pieno), `.frame(height: 40)`.
        // A467 SEGUITO 3 (19/12/2026; seguito 3, 2.1 e 2.2) — `clipped()` (iOS 13.0+,
        // https://developer.apple.com/documentation/swiftui/view/clipped(antialiased:)): la lista si vede solo dentro il
        // riquadro della vista che scorre, lo stesso della sfumatura. Quando il riquadro tocca l'area sicura (la barra
        // «Done» e la tastiera) una `ScrollView` disegna le schede anche sotto, fino al fondo dello schermo, e la
        // sfumatura non ci arriva. Cosi' il fondo della lista che si vede e quello della sfumatura sono lo stesso bordo,
        // anche mentre la tastiera si muove. La sfumatura c'e' sempre, alta 0 quando la regola dice «niente»: se
        // comparisse e sparisse, sparendo resterebbe per un momento dov'era, a meta' pagina, con la lista corta.
        // ⚠️ CORRETTO A467 seguito 3 — prima: nessun `clipped()`, e «il fondo della parte che si vede e' quello del
        // `GeometryReader` della sfumatura», falso con la tastiera aperta; «if let fadeHeight = …», la sfumatura solo
        // quando la lista continua.
        // A467 SEGUITO 5 (19/12/2026; seguito 5, 2.1 e 2.2) — alla chiusura della tastiera succedono due cose, una dopo
        // l'altra e prima che lo schermo si ridisegni (registro della #985): 1) lo spazio della tastiera va via, col
        // cursore ancora nel campo, e la lista si allunga fino alla barra «Done» in fondo allo schermo (da 470,0 a
        // 764,0 sull'iPhone 13): questo passo viaggia col movimento della tastiera; 2) il cursore va via, la barra
        // sparisce, linea e tondo tornano, e la lista si accorcia a 687,7: questo passo e' immediato. Le viste che
        // c'erano gia' al passo 1 continuano il loro movimento anche dopo il passo 2, spostato di quanto il passo 2 le
        // ha spostate: il riquadro della lista si vedeva partire da 393,7 (687,7 − 294) e arrivare a 687,7 in 0,38 s,
        // mentre la tastiera scendeva da 516 a 844, fino a 142 punti piu' giu' (fotogrammi a 60 al secondo del 19/12,
        // #985: le stesse frazioni di strada della tastiera, come alla #984). Le viste nate al passo 2 (la linea, il
        // tondo) stanno invece subito al loro posto. Che solo le viste che disegnano applichino il movimento al
        // proprio riquadro lo scrive Apple («only views that draw something (known as leaf views) apply the current
        // animation to their frame rectangle», `geometryGroup()`, iOS 17.0+,
        // https://developer.apple.com/documentation/swiftui/view/geometrygroup()); che il movimento continui dopo
        // uno spostamento immediato non e' documentato: e' misurato sui fotogrammi.
        // Da qui il rimedio, senza tempi ne' curve scritti a mano e senza chiedere a nessuno dov'e' la tastiera a
        // meta' corsa:
        // a) quello che ritaglia la lista e la sfumatura sopra la linea nascono di nuovo quando il cursore arriva o va
        //    via (`id(_:)`, iOS 13.0+, https://developer.apple.com/documentation/swiftui/view/id(_:): «When the proxy
        //    value specified by the `id` parameter changes, the identity of the view — for example, its state — is
        //    reset»), come la linea e il tondo: stanno subito al posto finale, senza un movimento ereditato. Nascono
        //    senza una comparsa loro (`AnyTransition.identity`, iOS 13.0+,
        //    https://developer.apple.com/documentation/swiftui/anytransition/identity). La lista arriva subito alla
        //    linea, e la parte ancora sotto la tastiera la copre la tastiera stessa: il bordo che si vede e' il suo,
        //    a ogni fotogramma;
        // b) il ritaglio e' una maschera (`mask(alignment:_:)`, iOS 15.0+,
        //    https://developer.apple.com/documentation/swiftui/view/mask(alignment:_:)) e non piu' `clipped()`, perche'
        //    solo cosi' puo' nascere di nuovo senza far nascere di nuovo la lista, che perderebbe il punto dove e'
        //    scorsa. Da iOS 17 la vista che scorre non ritaglia piu' da se' (`ScrollClipOff`): il suo riquadro c'era
        //    gia' al passo 1, e il suo ritaglio resterebbe indietro. Apple indica questa coppia: «Create custom
        //    clipping by using the clipShape(_:style:) modifier» (`scrollClipDisabled(_:)`, iOS 17.0+,
        //    https://developer.apple.com/documentation/swiftui/view/scrollclipdisabled(_:));
        // c) una seconda sfumatura uguale accompagna la tastiera (`keyboardFade`), dentro la stessa maschera.
        // ⚠️ CORRETTO A467 seguito 5 — prima: «.clipped()» qui, prima della sfumatura, e «Cosi' il fondo della lista che
        // si vede e quello della sfumatura sono lo stesso bordo, anche mentre la tastiera si muove»: vero all'apertura,
        // falso alla chiusura (qui sopra).
        .modifier(ScrollClipOff())
        .overlayPreferenceValue(ShowListContentBottomKey.self) { contentBottom in
            GeometryReader { geo in
                let viewport = Self.globalFrame(geo)
                let viewportBottom = Double(viewport.maxY)
                let fadeHeight = ListContinuesBelow.fadeHeight(contentBottom: Double(contentBottom),
                                                               viewportBottom: viewportBottom) ?? 0
                // ⚠️ CORRETTO A467 seguito 5 (seguito 5, 2.2) — prima: il `LinearGradient` scritto qui, senza
                // `id(_:)`: a meta' lista restava indietro insieme al ritaglio (chiusura a 45,2 s del video del 19/12).
                listFade(strength: 1)
                    .frame(height: CGFloat(fadeHeight))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    // Seguito 3, 2.1 c — le misure nel registro, a tastiera aperta e chiusa: il «fondo» deve essere
                    // uguale al bordo alto della barra «Done», o della linea (`topEdgeLog`).
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                        Self.logFade(keyboard: "aperta", bottom: viewportBottom, height: fadeHeight)
                    }
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
                        Self.logFade(keyboard: "chiusa", bottom: viewportBottom, height: fadeHeight)
                    }
                    .id(searchFieldFocused)
                    .transition(.identity)
                keyboardFade(shown: !searchFieldFocused && fadeHeight > 0, keyboardTop: keyboardTop,
                             listTop: viewport.minY)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .mask {
            Rectangle()
                .id(searchFieldFocused)
                .transition(.identity)
        }
    }

    // A467 SEGUITO 5 (19/12/2026; seguito 5, 2.2) — i colori della sfumatura in un posto solo, per quella sopra la linea
    // (o sopra la barra «Done») e per quella che accompagna la tastiera (`keyboardFade`): `screenBackground` a 0 in
    // cima, a .7 a meta' altezza, pieno in fondo (CD015 _2 §3.1). `strength` 0: tutta trasparente, c'e' e non si vede.
    // ⚠️ CORRETTO A467 seguito 5 — prima: i tre colori scritti dentro `showList`.
    private func listFade(strength: Double) -> LinearGradient {
        LinearGradient(gradient: Gradient(stops: [
                           .init(color: screenBackground.opacity(0), location: 0),
                           .init(color: screenBackground.opacity(0.7 * strength), location: 0.5),
                           .init(color: screenBackground.opacity(strength), location: 1)
                       ]),
                       startPoint: .top, endPoint: .bottom)
    }

    // A467 SEGUITO 5 (19/12/2026; seguito 5, 2.2) — la sfumatura che accompagna la tastiera: la stessa della lista, alta
    // `ListContinuesBelow.fadeMaxHeight`, col fondo sul bordo alto della tastiera (`keyboardTop`, nello spazio dello
    // schermo: il fondo dello schermo quando la tastiera non c'e'). Il suo posto cambia solo al passo 1 della chiusura
    // (`showList`), da 516 a 844 sull'iPhone 13, cioe' dagli stessi due punti della tastiera: il movimento che ne
    // eredita e' quello della tastiera, e il passo 2 non la sposta. Mentre la tastiera scende la lista finisce sul suo
    // bordo con la sfumatura; quando la tastiera passa la linea questa sfumatura esce dalla maschera della lista e
    // resta quella sopra la linea. A tastiera chiusa sta sotto la linea, fuori dalla maschera: non si vede.
    // Il posto e' dato con le misure (`frame(width:height:alignment:)`, iOS 13.0+,
    // https://developer.apple.com/documentation/swiftui/view/frame(width:height:alignment:)), non con uno spostamento
    // del disegno: e' il riquadro delle viste che disegnano a ricevere il movimento.
    // `shown`: col cursore nel campo no (la lista finisce sulla barra «Done» con la sua sfumatura), e nemmeno quando
    // alla fine sopra la linea non c'e' sfumatura (lista corta, o arrivata in fondo). Si accende e si spegne coi
    // colori, non con le misure: deve esserci gia' al passo 1 per ereditarne il movimento.
    // Sotto, una fascia piena alta uguale: se la sfumatura restasse indietro di qualche punto rispetto alla tastiera
    // (alla #984 e alla #985 il riquadro della lista era indietro di 2-7 punti), fra le due non si vedrebbe un filo di
    // scheda. Quando non c'e' ritardo sta dietro la tastiera.
    private func keyboardFade(shown: Bool, keyboardTop: CGFloat, listTop: CGFloat) -> some View {
        let height = CGFloat(ListContinuesBelow.fadeMaxHeight)
        return VStack(spacing: 0) {
            listFade(strength: shown ? 1 : 0)
                .frame(height: height)
            screenBackground.opacity(shown ? 1 : 0)
                .frame(height: height)
        }
        .frame(height: max(2 * height, keyboardTop - listTop + height), alignment: .bottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        // Seguito 5, 2.4 — una riga per movimento, a tastiera ferma: dove sta il fondo di questa sfumatura e se e' accesa.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
            Self.logKeyboardFade(keyboard: "aperta", bottom: Double(keyboardTop), shown: shown)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            Self.logKeyboardFade(keyboard: "chiusa", bottom: Double(keyboardTop), shown: shown)
        }
    }

    // A467 SEGUITO 5 (seguito 5, 2.4) — la riga di registro della sfumatura che accompagna la tastiera.
    private static func logKeyboardFade(keyboard: String, bottom: Double, shown: Bool) {
        os_log("[Q-BEATS][A467-S5] sfumatura-tastiera tastiera:%{public}@ fondo:%.1f accesa:%{public}@",
               log: .default, type: .default, keyboard, bottom, shown ? "si" : "no")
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

// A467 SEGUITO 5 (19/12/2026; seguito 5, 2.2) — da iOS 17 la vista che scorre non ritaglia il suo contenuto
// (`scrollClipDisabled(_:)`, iOS 17.0+, https://developer.apple.com/documentation/swiftui/view/scrollclipdisabled(_:)): il
// ritaglio lo fa la maschera di `showList`. Su iOS 16, il minimo del progetto (ios_app/project.yml), il modificatore non
// c'e' e la vista che scorre ritaglia come prima.
// ⚠️ CORRETTO A467 seguito 5 — prima, qui: `ListAboveKeyboard`, un `Layout` che doveva fermare la lista sul bordo alto
// della tastiera a ogni fotogramma con `animatableData`. Tolto: i valori intermedi arrivano quando il valore cambia
// dentro `withAnimation` o sotto `animation(_:value:)` («When an animatable value changes inside a withAnimation(_:_:)
// block (or is affected by an animation(_:value:) modifier)», `Animatable`, iOS 13.0+,
// https://developer.apple.com/documentation/swiftui/animatable), e il movimento della tastiera non e' ne' l'uno ne'
// l'altro; nel registro della #985 «tastiera» passava da 516 a 844 in un passo solo. Tolta con lui la riga di registro
// «A467-S4 lista».
private struct ScrollClipOff: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.scrollClipDisabled()
        } else {
            content
        }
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
