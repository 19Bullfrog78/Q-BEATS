import SwiftUI
import UIKit
import os

private let songEditorLogger = Logger(subsystem: "com.bullfrog.qbeats", category: "SongEditorView")

/// Q-Stage › Songs › Editor Canzone (F2.5, prima fetta).
/// Edita una COPIA (draft); commit unico su SAVE via updateSong (un solo punto di salvataggio).
/// ⚠️ CORRETTO A454 (08/12/2026; mandato A454, par. 2.2 e 2.8; LIBRO, riga 2026-11-27, punto (3)). Qui sopra «commit
/// unico su SAVE» e «un solo punto di salvataggio» non valgono piu': l'editor salva da solo, sempre dal cancello
/// (`updateSong`) e solo se la copia e' diversa dalla canzone nella libreria (`EditorSaveRule`), con la freccia, con
/// SAVE, al ritorno dalla sezione, quando la scena lascia .active e per ogni altra uscita. La copia sta in
/// `SongEditorSession`, qui sotto.
/// ⚠️ CORRETTO A456 (08/12/2026; mandato A456, par. 2.7 e 2.9; 145 A, DECISIONI_MAURO_2026-12-08, par. 4; CD008 _2 §3.1).
/// SAVE non c'e' piu': si esce con la freccia, che salva. Dove i commenti di questo file nominano SAVE (qui sopra «con
/// SAVE», e piu' sotto), valgono come storia; il punto `EditorSavePoint.save` resta in Models e nessuno lo chiama piu'.
/// Modello INVARIATO — nessun campo nuovo.
struct SongEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var store = QBeatsStore.shared
    // A454 — la copia e i punti di salvataggio stanno nella sessione (un oggetto: chi la legge legge la copia di adesso).
    @StateObject private var session: SongEditorSession
    @State private var editMode: EditMode = .inactive
    @State private var pushNewSection = false
    /// A454 (par. 2.2 e) — la canzone e' ancora nella pila di Songs? Lo dice `SongListView`, che ha la pila.
    private let isInStack: () -> Bool

    init(song: Song, isInStack: @escaping () -> Bool) {
        _session = StateObject(wrappedValue: SongEditorSession(song: song))
        self.isInStack = isInStack
    }

    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            ZStack {
                QStageTheme.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    // A456 (mandato A456, par. 2.7; 145 A) — via SAVE: resta la freccia, che salva.
                    QStageNavBar(backTitle: "SONGS",
                                 onBack: leaveWithArrow,
                                 crumb: "EDIT SONG",
                                 sf: sf)
                    // A445 (29/11/2026; mandato A445, par. 2.5; CD006 _3, 3.3; il foglio, E1) — con la bozza fuori
                    // dall'ammissibile, la testata «Unavailable»; segue la bozza e sparisce appena la bozza e' ammessa. Il
                    // SAVE resta com'e': una canzone ancora fuori misura si salva e resta non disponibile.
                    // A456 (par. 2.5; CD008 _2 §2.4 b) — la regola «suona»: la canzone ammessa senza sezioni ha la testata
                    // col titolo «Unavailable» e la riga «Add a section.», senza la riga del dettaglio; compare appena si
                    // toglie l'ultima sezione e sparisce appena se ne aggiunge una (segue la bozza).
                    if let first = SectionAdmissibility.summary(of: session.draft)?.first {
                        UnavailableBanner(line: AdmissibilityText.fixIt, detail: AdmissibilityText.editorDetail(first), sf: sf)
                    } else if !ShowResolution.plays(session.draft) {
                        UnavailableBanner(line: AdmissibilityText.addASection, detail: nil, sf: sf)
                    }
                    List {
                        Section {
                            TextField("Song name", text: $session.draft.name)
                                .font(.custom("JetBrainsMono-SemiBold", size: 17 * sf))
                                .foregroundColor(QStageTheme.text)
                            // A454 (par. 2.5) — il legame nella forma del Picker del metro (`CountInChoice`): con un
                            // count-in fuori da 0-2 nessun segmento e' scelto, e il Picker scrive solo 0, 1 o 2.
                            // A456 (mandato A456, par. 2.8; CD008 _2 §3.2) — sotto il selettore, nella stessa riga della
                            // lista, il triangolo e «Count-in not valid» in ambra, JetBrains Mono Regular 12 per sf, il
                            // triangolo alla misura del testo; sparisce appena si sceglie un segmento. Legge e basta.
                            VStack(alignment: .leading, spacing: 6 * sf) {
                                Picker(selection: countInBinding) {
                                    Text("Off").tag(0)
                                    Text("1 bar").tag(1)
                                    Text("2 bars").tag(2)
                                } label: {
                                    Text("Count-in").font(.jbMono(.medium, size: 15 * sf))
                                }
                                .pickerStyle(.segmented)
                                if CountInChoice.showsNotValid(session.draft.countIn) {
                                    HStack(alignment: .firstTextBaseline, spacing: 6 * sf) {
                                        Image(systemName: "exclamationmark.triangle")
                                        Text(CountInChoice.notValid)
                                    }
                                    .font(.jbMono(.regular, size: 12 * sf))
                                    .foregroundColor(QStageTheme.amber)
                                }
                            }
                        }
                        .listRowBackground(QStageTheme.surface)

                        Section {
                            ForEach($session.draft.sections) { $section in
                                NavigationLink {
                                    SectionEditorView(section: $section, session: session)
                                } label: {
                                    SectionRow(section: section, sf: sf)
                                }
                                .listRowBackground(QStageTheme.surface)
                                // A458 SEGUITO-1 (10/12/2026; mandato A458, par. 2.2; seguito 1, 2.1, la strada S1; CD009
                                // _2 §2.2, A2) — lo slide sulla riga di una sezione mostra un solo tasto «Delete»
                                // (`CatalogText.deleteButton`) tinto `QStageTheme.stop`, nella forma di Songs
                                // (UI/QStage/SongListView.swift, `swipeActions`). Il comportamento non cambia: il tasto e
                                // lo slide lungo (`allowsFullSwipe: true`, il primo tasto si esegue da solo) tolgono la
                                // sezione dalla bozza con l'azione di prima (`remove(atOffsets:)`), senza conferma
                                // (BUGS, TD-slide-lungo-toglie-una-sezione-senza-conferma, Fase 10). Con le azioni dello
                                // slide SwiftUI non crea piu' il Delete di `onDelete` e quello lo si fa da se'
                                // (https://developer.apple.com/documentation/swiftui/view/swipeactions(edge:allowsfullswipe:content:)).
                                // `.onDelete` resta, per il segno rosso di sistema in «Reorder»: se quel segno resta con
                                // le azioni dello slide la pagina non lo dice, lo guarda il collaudo (seguito 1, 2.1).
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button {
                                        if let index = session.draft.sections.firstIndex(where: { $0.id == section.id }) {
                                            session.draft.sections.remove(atOffsets: IndexSet(integer: index))
                                        }
                                    } label: {
                                        Text(CatalogText.deleteButton)
                                    }
                                    .tint(QStageTheme.stop)
                                }
                            }
                            .onDelete { session.draft.sections.remove(atOffsets: $0) }
                            .onMove { session.draft.sections.move(fromOffsets: $0, toOffset: $1) }

                            Button {
                                session.draft.sections.append(SongSection.makeDefault())
                                pushNewSection = true   // auto-enter: apri subito l'editor della nuova sezione
                            } label: {
                                Label("Add Section", systemImage: "plus.circle")
                                    .font(.jbMono(.medium, size: 15 * sf))
                                    .foregroundColor(QStageTheme.accent)
                            }
                            .listRowBackground(QStageTheme.surface)
                        } header: {
                            HStack {
                                Text("Sections").font(.jbMono(.medium, size: 10 * sf)).textCase(.uppercase).foregroundColor(QStageTheme.text2)
                                Spacer()
                                if !session.draft.sections.isEmpty {
                                    Button(editMode == .active ? "Done" : "Reorder") {
                                        withAnimation { editMode = editMode == .active ? .inactive : .active }
                                    }
                                    .font(.custom("JetBrainsMono-Medium", size: 12 * sf))
                                    .foregroundColor(QStageTheme.accent)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, $editMode)
                    // auto-enter: dopo "Add Section" entra nell'editor della sezione appena creata.
                    // NB binding PER-INDICE (.last): sicuro QUI perché l'append precede immediatamente
                    // pushNewSection=true, quindi .last è sempre la nuova sezione. Se l'editor evolve
                    // (append multipli / riordino concorrente / delete durante il push) va spostato a
                    // binding per-ID. (debito annotato — referee 29/06)
                    .navigationDestination(isPresented: $pushNewSection) {
                        if let last = session.draft.sections.indices.last {
                            SectionEditorView(section: $session.draft.sections[last], session: session)
                        }
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // A446 (143 A, CD007 _2 §2.6; mandato A446, par. 2.5) — negli editor la barra in basso Songs · Shows · Media non
        // c'e'; torna nelle liste. Lo stesso modificatore della barra in alto, sulla barra delle schede (`toolbar(_:for:)`,
        // iOS 16.0+: la visibilita' sale al contenitore piu' vicino che disegna quella barra, qui il `TabView` di
        // `QStageRootView`; https://developer.apple.com/documentation/swiftui/view/toolbar(_:for:)).
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        // A454 (par. 2.2 d) — la scena che lascia .active: la sessione salva una volta sola per uscita. La legge anche
        // `SectionEditorView` (la vista a schermo), e la sessione non fa niente la seconda volta.
        .onChange(of: scenePhase) { phase in
            session.sceneChanged(phase)
        }
        // A472 (22/12/2026; mandato A472, par. 2.7) — il segno «editor aperto», per il file da fuori. Anche al ritorno da
        // SECTION, e li' e' gia' alzato: niente.
        .onAppear {
            session.isInStack = isInStack
            SongEditorPresence.shared.editorShown(session)
        }
        // A454 (par. 2.2 e) — un'uscita da EDIT SONG che non e' la freccia ne' SAVE (per esempio il gesto di scorrere
        // indietro, se c'e'): la vista sparisce e la canzone non e' piu' nella pila di Songs. Il controllo si fa al giro
        // dopo sul filo principale, quando la pila e' gia' cambiata. Con una sezione aperta sopra la canzone e' ancora
        // nella pila: non e' un'uscita.
        .onDisappear {
            Task { @MainActor in
                session.lowerSignIfEditorEnded()   // A472 (par. 2.7): con SECTION aperta sopra il segno resta
                guard !session.songExitHandled, !isInStack() else { return }
                session.songExitHandled = true
                session.otherExit(at: .altraUscitaCanzone)
            }
        }
    }

    /// A454 (par. 2.5) — il count-in: in lettura un segmento o nessuno, in scrittura solo un segmento.
    private var countInBinding: Binding<Int> {
        Binding(
            get: { CountInChoice.shown(session.draft.countIn) },
            set: { picked in
                if let value = CountInChoice.toWrite(picked) { session.draft.countIn = value }
            }
        )
    }

    /// A454 (par. 2.2 a) — la freccia: salva ed esce sempre, anche con un rifiuto o un salvataggio fallito (lo dice
    /// l'avviso di oggi). La copia si prende adesso; il salvataggio va avanti anche dopo l'uscita.
    private func leaveWithArrow() {
        session.songExitHandled = true
        session.saveInBackground(at: .freccia)
        dismiss()
    }

}

// MARK: - A454 · la sessione dell'editor (mandato A454, par. 2.2, 2.3, 2.9)

/// La copia della canzone e i punti di salvataggio, per EDIT SONG e per SECTION. Ogni punto passa dalla regola
/// «c'e' da salvare» (`EditorSaveRule`, Models) e, se c'e', dal cancello (`QBeatsStore.updateSong`); ogni punto scrive
/// la sua riga «[Q-STAGE][EDITOR] salvataggio …» (`EditorSaveLog`). Gira sul filo principale.
@MainActor
final class SongEditorSession: ObservableObject {
    @Published var draft: Song
    /// EDIT SONG e' gia' uscito da un punto che ha deciso da se' (la freccia, SAVE, un'altra uscita).
    var songExitHandled = false
    /// A472 (22/12/2026; mandato A472, par. 2.7) — la canzone e' ancora nella pila di Songs? Lo stesso controllo della vista
    /// (`SongEditorView.isInStack`), qui per quando a schermo c'e' SECTION. Nil finche' l'editor non e' andato a schermo.
    var isInStack: (() -> Bool)?
    /// A472 — il segno «editor aperto» e' alzato per questa sessione (lo scrive `SongEditorPresence`).
    fileprivate(set) var hasSign = false
    private var sceneGate = EditorSceneExitGate()
    /// Il campo BPM della sezione aperta (`commitBPM`), registrato da `SectionEditorView` col suo id.
    private var openSectionField: (id: UUID, commit: () -> Void)?

    init(song: Song) {
        draft = song
    }

    /// Il salvataggio di un punto: la regola, poi il cancello se serve; la riga di registro.
    @discardableResult
    func save(_ snapshot: Song, at point: EditorSavePoint) async -> EditorSaveResult {
        let store = QBeatsStore.shared
        let result: EditorSaveResult
        switch EditorSaveRule.decide(draft: snapshot, library: store.songs) {
        case .nothingToSave:
            result = .nothingToSave
        case .toSave:
            result = .gate(await store.updateSong(snapshot))
        }
        log(EditorSaveLog.line(point: point, songID: snapshot.id, result: result))
        return result
    }

    /// Un punto che non aspetta: la copia di adesso, il salvataggio in un Task.
    func saveInBackground(at point: EditorSavePoint) {
        let snapshot = draft
        Task { @MainActor in
            await self.save(snapshot, at: point)
        }
    }

    /// Un'altra uscita (par. 2.2 e): come la freccia; ma se la canzone non e' piu' nella libreria e' la pila di A448,
    /// che torna da sola alla lista e non salva (la decisione di A448).
    func otherExit(at point: EditorSavePoint) {
        guard QBeatsStore.shared.songs.contains(where: { $0.id == draft.id }) else {
            log(EditorSaveLog.line(point: point, songID: draft.id, result: .songGoneStackTrimmed))
            return
        }
        saveInBackground(at: point)
    }

    func registerSectionField(id: UUID, commit: @escaping () -> Void) {
        openSectionField = (id, commit)
    }

    func unregisterSectionField(id: UUID) {
        if openSectionField?.id == id { openSectionField = nil }
        // A472 (par. 2.7) — SECTION ha lasciato lo schermo: o si torna in EDIT SONG (la canzone e' nella pila, il segno
        // resta), o la pila si e' accorciata sotto (la canzone cancellata) e l'editor e' finito. EDIT SONG era gia' fuori
        // dallo schermo, sotto SECTION, e il suo `onDisappear` puo' non tornare: per questo si guarda anche da qui. Al giro
        // dopo sul filo principale, quando la pila e' gia' cambiata.
        Task { @MainActor in self.lowerSignIfEditorEnded() }
    }

    /// A472 (par. 2.7) — abbassa il segno «editor aperto» se l'editor e' finito: uscito con la freccia, o la canzone non e'
    /// piu' nella pila. La chiamano solo le viste che hanno appena lasciato lo schermo, mai il tocco sulla freccia: finche'
    /// l'editor e' a schermo la sua copia e' viva, e il segno resta.
    func lowerSignIfEditorEnded() {
        guard songExitHandled || isInStack?() == false else { return }
        SongEditorPresence.shared.editorEnded(self)
    }

    /// A472 — la sessione che finisce col segno ancora alzato (la stanza tolta sotto l'editor): il segno e' gia' caduto,
    /// perche' `SongEditorPresence` non la trattiene; qui solo la riga di registro.
    deinit {
        if hasSign { SongEditorPresence.logLowered("sessione-finita") }
    }

    /// La scena (par. 2.2 d e 2.3). Alla prima fase fuori da .active di un'uscita: prima il campo BPM della sezione
    /// aperta, con la regola di `commitBPM`, poi la copia, poi il salvataggio col tempo chiesto a iOS. L'ordine lo da'
    /// questa funzione, una riga dopo l'altra, non l'ordine dei gestori `onChange` delle due viste.
    func sceneChanged(_ phase: ScenePhase) {
        let editorPhase: EditorScenePhase
        switch phase {
        case .active: editorPhase = .active
        case .inactive: editorPhase = .inactive
        case .background: editorPhase = .background
        @unknown default: return
        }
        let point: EditorSavePoint = editorPhase == .background ? .scenaBackground : .scenaInactive
        switch sceneGate.step(editorPhase) {
        case .save:
            openSectionField?.commit()
            let snapshot = draft
            let time = EditorBackgroundTime(point: point)
            time.begin()
            Task { @MainActor in
                await self.save(snapshot, at: point)
                time.end(reason: "fine-salvataggio")
            }
        case .alreadySavedThisExit:
            log(EditorSaveLog.line(point: point, songID: draft.id, result: .sceneAlreadySaved))
        case .sameAsBefore, .backActive:
            break
        }
    }

    private func log(_ line: String) {
        songEditorLogger.notice("\(line, privacy: .public)")
    }
}

/// A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026; mandato A472, par. 2.7) — «l'editor di una canzone e' aperto», in
/// sola lettura per chi sta fuori da Q-Stage: lo legge `QBeatsApp.externalFileBlock`. Nel modo di `QLiveShowPresence`
/// (UI/QLive/QLiveSession.swift): un oggetto solo, che tiene la sessione dell'editor senza trattenerla (`weak`): una sessione
/// che non c'e' piu' non e' un editor aperto. Si alza quando EDIT SONG va a schermo; si abbassa quando l'editor finisce,
/// comunque finisca (`SongEditorSession.lowerSignIfEditorEnded`, o la fine della sessione). SECTION e' lo stesso editor:
/// aprirla o tornarne non cambia niente. Una canzone nuova apre lo stesso editor. Solo sul filo principale.
@MainActor
final class SongEditorPresence {
    static let shared = SongEditorPresence()

    private weak var session: SongEditorSession?

    private init() {}

    var isEditorOpen: Bool {
        session != nil
    }

    func editorShown(_ session: SongEditorSession) {
        guard self.session !== session else { return }
        self.session?.hasSign = false
        self.session = session
        session.hasSign = true
        songEditorLogger.notice("[Q-STAGE][EDITOR-APERTO] segno alzato canzone:\(session.draft.id.uuidString, privacy: .public)")
    }

    func editorEnded(_ session: SongEditorSession) {
        guard self.session === session else { return }
        self.session = nil
        session.hasSign = false
        Self.logLowered("editor-finito")
    }

    nonisolated static func logLowered(_ reason: String) {
        songEditorLogger.notice("[Q-STAGE][EDITOR-APERTO] segno abbassato (\(reason, privacy: .public))")
    }
}

/// A454 (par. 2.3) — il tempo che si chiede a iOS perche' il salvataggio della scena finisca anche con l'app in sfondo:
/// `UIApplication.beginBackgroundTask(withName:expirationHandler:)` (Apple: «call this method before writing data to a
/// file to prevent the system from suspending your app while the operation is in progress», da chiamare il prima
/// possibile, meglio prima che l'app vada in sfondo; ogni chiamata va chiusa con `endBackgroundTask(_:)`, e il gestore
/// della scadenza la chiude prima che il tempo finisca: https://developer.apple.com/documentation/uikit/uiapplication/beginbackgroundtask(withname:expirationhandler:),
/// https://developer.apple.com/documentation/uikit/uiapplication/endbackgroundtask(_:)). Il tempo si restituisce alla
/// fine del salvataggio e nel gestore della scadenza, una volta sola; una riga di registro all'inizio e alla fine.
@MainActor
final class EditorBackgroundTime {
    private var identifier: UIBackgroundTaskIdentifier = .invalid
    private let point: EditorSavePoint

    init(point: EditorSavePoint) {
        self.point = point
    }

    func begin() {
        identifier = UIApplication.shared.beginBackgroundTask(withName: "Q-BEATS editor save") { [weak self] in
            self?.end(reason: "scadenza")
        }
        songEditorLogger.notice("[Q-STAGE][EDITOR] tempo in sfondo chiesto punto:\(self.point.rawValue, privacy: .public) id:\(self.identifier.rawValue, privacy: .public) valido:\(self.identifier != .invalid, privacy: .public)")
    }

    func end(reason: String) {
        guard identifier != .invalid else { return }
        let ended = identifier
        identifier = .invalid
        UIApplication.shared.endBackgroundTask(ended)
        songEditorLogger.notice("[Q-STAGE][EDITOR] tempo in sfondo restituito punto:\(self.point.rawValue, privacy: .public) id:\(ended.rawValue, privacy: .public) motivo:\(reason, privacy: .public)")
    }
}

private struct SectionRow: View {
    let section: SongSection
    let sf: CGFloat
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3 * sf) {
                // A458 (par. 2.5) — un nome vuoto o di soli spazi e' «Untitled section» (Models/SoloNextDecision.swift).
                Text(SectionNameDecision.outsidePlayer(section.name))
                    .font(.custom("JetBrainsMono-SemiBold", size: 15 * sf))
                    .foregroundColor(QStageTheme.text)
                Text(meta)
                    .font(.custom("JetBrainsMono-Medium", size: 11 * sf))
                    .foregroundColor(QStageTheme.text3)
            }
            Spacer()
        }
        .padding(.vertical, 4 * sf)
    }
    // A445 (par. 2.5, 2.7) — il tempo: per un valore ammesso come prima (`Int(section.bpm)`, troncato), con `ScreenNumber`;
    // per un tempo fuori dall'ammissibile il valore della violazione (non sembra mai ammesso: 500,4 → «500.4», 1e19 →
    // «1e+19»), senza conversioni a intero (`SectionEditorView.bpmText`). Le ripetizioni: «∞» per il loop (-1), come
    // prima; un altro valore sotto zero, fuori dall'ammissibile (-2), da A445 si scrive «×-2» (prima «∞»).
    // ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.1 e 2.6; seguito 1 del referee, par. 3.3). Qui sopra «per un
    // valore ammesso come prima (`Int(section.bpm)`, troncato)» e «1e19 → «1e+19»» non valgono piu': un tempo ammesso si
    // scrive al decimo (499,5 → «499.5 BPM»), e un campo «not valid» col nome del campo e «not valid» («BPM not valid»,
    // «Meter not valid», «Repeat not valid»). La riga sta in Models, `SectionEditorSteps.sectionRowLine` (per il banco).
    private var meta: String {
        SectionEditorSteps.sectionRowLine(section)
    }
}

/// A445 (CD006 _3, 3.3; il foglio, E1, `.q-banner`) — la testata ambra dell'editor della canzone: ambra al 12% con bordo al
/// 32%, raggio 13, margini 6/16/12, dentro 12/14; titolo col triangolo, JetBrains Mono 700 14 ambra; riga JetBrains Mono 12
/// bianco .86; dettaglio JetBrains Mono 12 ambra. Tutto in JetBrains Mono (Design System §4.1).
/// A456 (par. 2.5; CD008 _2 §2.4 b) — la riga arriva da fuori («Fix it to play this song.» o «Add a section.»); il
/// dettaglio puo' mancare (la canzone senza sezioni): allora la testata ha il titolo e la riga.
private struct UnavailableBanner: View {
    let line: String
    let detail: String?
    let sf: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 4 * sf) {
            HStack(spacing: 7 * sf) {
                Image(systemName: "exclamationmark.triangle")
                Text(AdmissibilityText.unavailable)
            }
            .font(.jbMono(.bold, size: 14 * sf))
            .foregroundColor(QStageTheme.amber)
            Text(line)
                .font(.jbMono(.regular, size: 12 * sf))
                .foregroundColor(Color.white.opacity(0.86))
            // A446 (CD007 _2 §2.5; mandato A446, par. 2.4) — il dettaglio va a capo solo dopo un «·».
            if let detail {
                AdmissibilityWrappedLine(line: detail)
                    .font(.jbMono(.regular, size: 12 * sf))
                    .foregroundColor(QStageTheme.amber)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12 * sf)
        .padding(.horizontal, 14 * sf)
        .background(QStageTheme.amber.opacity(0.12), in: RoundedRectangle(cornerRadius: 13 * sf, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13 * sf, style: .continuous)
                .strokeBorder(QStageTheme.amber.opacity(0.32), lineWidth: 1)
        )
        .padding(.horizontal, 16 * sf)
        .padding(.top, 6 * sf)
        .padding(.bottom, 12 * sf)
    }
}
