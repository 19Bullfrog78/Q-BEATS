import SwiftUI
import UIKit
import os

// === IL FOGLIO «EXPORT BACKUP» ===
// ⚠️ CORRETTO A478 (31/12/2026; mandato A478, par. 2 e 5; Fase 1, mandato 6, parte C, pezzo E3) — riscritto, a pagine (CD025 _7),
// gemello di `ImportView`. Prima: il foglio di sistema (NavigationStack, Form), «Export» nella barra, le liste intere di Songs e
// Shows, nessun nome, il rifiuto solo dopo «Export», nessuna risposta dalla condivisione.
// Qui solo lo stato, i tocchi e l'ordine dei pezzi. Che cosa dicono la prima pagina e le due dietro lo rende `ExportPages`; se il
// foglio e' aperto, se aspetta o se rifiuta, le scelte di partenza, la fine della condivisione e che cosa resta dell'ultimo export
// ExportSheetState.swift; il nome `BackupName` (Models). I pezzi sono in UI/Components (BackupPageKit, BackupPageRows,
// BackupNameField).
struct BackupView: View {
    @ObservedObject var store: QBeatsStore
    // Un ObservableObject dentro un altro non avvisa chi osserva quello di fuori: il foglio osserva questi due da se'.
    @ObservedObject private var alerts: CatalogAlertQueue
    @ObservedObject private var testData: CatalogTestDataState
    @Environment(\.dismiss) private var dismiss
    /// «Riduci movimento» (https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducemotion,
    /// iOS 13).
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// nil finche' lo stato non e' stato aperto una volta: prima la libreria puo' non esserci ancora (par. 5.2).
    @State private var choices: ExportSheetChoices? = nil
    /// Il nome come lo ha scritto l'utente: resta finche' il foglio e' aperto (par. 5.5).
    @State private var name = ""
    @State private var disk: DiskFacts? = nil
    /// Il contenuto com'era al tocco su «Export»: finche' c'e' il foglio e' «al lavoro».
    /// ⚠️ CORRETTO A481 (01/01/2027; mandato A481, par. 3) — prima: «finche' l'export gira». Se l'export riesce resta finche'
    /// il foglio di iOS non e' salito (`shareShown`) o non c'e' piu' (`shareClosed`).
    @State private var frozen: ExportPages? = nil
    /// L'export gira davvero: solo allora il foglio non si puo' trascinare giu'.
    @State private var isExporting = false
    /// Che cosa resta dell'ultimo export (par. 3 g).
    @State private var lastExport: ExportLast? = nil
    @State private var exportError: String? = nil
    /// Il foglio di condivisione aperto, e l'attesa della sua fine (par. 5.4).
    @State private var shared: SharedFile? = nil
    @State private var shareWait = ExportShareWait()
    @State private var loggedState: String? = nil
    /// La pagina dietro aperta; si vede solo se `pageSection` ha che cosa metterci.
    @State private var opened: OpenPage? = nil
    @State private var isInfoShown = false
    /// Le due altezze che la tastiera non cambia (`BackupSheetSpace`): il foglio da bordo a bordo, e il contenuto senza di lei.
    @State private var wholeHeight: CGFloat? = nil
    @State private var heightWithoutKeyboard: CGFloat? = nil
    @FocusState private var isNameFocused: Bool
    /// La barra della prima pagina e quella di una pagina dietro, per VoiceOver.
    @AccessibilityFocusState private var isFirstTitleFocused: Bool
    @AccessibilityFocusState private var isPageTitleFocused: Bool

    init(store: QBeatsStore) {
        self.store = store
        _alerts = ObservedObject(wrappedValue: store.alerts)
        _testData = ObservedObject(wrappedValue: store.testData)
    }

    // MARK: Che cosa si vede (par. 5.2)

    private enum Phase {
        case exporting(ExportPages)
        case waiting
        case refused(CatalogAccessError)
        case open(ExportPages)

        /// Dove ci sono le righe.
        var pages: ExportPages? {
            switch self {
            case .exporting(let pages), .open(let pages): return pages
            case .waiting, .refused: return nil
            }
        }
    }

    /// Una pagina dietro, e l'ordine delle sue righe deciso quando si e' aperta (187 A).
    private struct OpenPage {
        let page: ExportSheetPage
        let order: [UUID]
    }

    /// Quello che si legge dal disco, e a quale domanda risponde (par. 5.3).
    private struct DiskFacts {
        let question: ExportDiskQuestion
        /// nil a zero.
        let sizeText: String?
        let songsWithoutBase: [Song]
    }

    private struct SharedFile: Identifiable {
        /// Il numero della condivisione (`ExportShareWait.begin`).
        let id: Int
        let url: URL
    }

    private var gate: ExportSheetGate {
        ExportSheetGate.state(hasTestData: testData.isLoaded, writeMode: store.catalogWriteMode,
                              isLoadBusy: alerts.isLoadBusy)
    }

    private var phase: Phase {
        // «Al lavoro» lo stato della libreria non conta: il foglio resta com'era al tocco.
        // ⚠️ CORRETTO A481 — prima: «Finche' l'export gira».
        if let frozen { return .exporting(frozen) }
        switch gate {
        case .waiting: return .waiting
        case .refused(let error): return .refused(error)
        case .open(let withoutBacktrackData):
            guard let choices else { return .waiting }
            return .open(pages(choices, withoutBacktrackData: withoutBacktrackData, last: lastExport))
        }
    }

    /// Prima di «Export» le basi che mancano sul telefono e il permesso di adesso; dopo, quelli di quell'export (par. 5.3).
    private func pages(_ choices: ExportSheetChoices, withoutBacktrackData: Bool, last: ExportLast?) -> ExportPages {
        ExportPages(songs: store.songs, shows: store.setlists, selectedSongIDs: choices.songIDs,
                    selectedShowIDs: choices.showIDs, includeSettings: choices.includeSettings,
                    includeAudio: choices.includeAudio, sizeText: disk?.sizeText,
                    songsWithoutBase: last?.basesLeftOut ?? disk?.songsWithoutBase ?? [],
                    leavesOutBacktrackData: last?.leavesOutBacktrackData ?? withoutBacktrackData)
    }

    var body: some View {
        // Una volta per disegno.
        let phase = self.phase
        let first = phase.pages?.firstPage()
        let section = pageSection(phase, first)
        let shown = section == nil ? nil : opened?.page
        let isInfoOpen = isInfoShown && shown == nil && frozen == nil && first != nil
        let stateLabel = frozen == nil ? gate.logLabel : nil
        let mustOpen = frozen == nil && gate.isOpen && choices == nil
        let question = frozen == nil && gate.isOpen ? choices.map { ExportDiskQuestion(songs: store.songs, choices: $0) } : nil
        GeometryReader { geo in
            let sf = geo.size.width / 390      // scaleFactor, come negli altri schermi
            let space = BackupSheetSpace(content: Double(geo.size.height), top: Double(geo.safeAreaInsets.top),
                                         bottom: Double(geo.safeAreaInsets.bottom), whole: wholeHeight.map { Double($0) },
                                         withoutKeyboard: heightWithoutKeyboard.map { Double($0) })
            ZStack {
                // Resta montata sotto la pagina dietro: al ritorno e' dov'era. Coperta, non si tocca e non si legge
                // (https://developer.apple.com/documentation/swiftui/view/allowshittesting(_:) e
                // https://developer.apple.com/documentation/swiftui/view/accessibilityhidden(_:), iOS 14).
                firstLayer(phase, first, isInfoOpen: isInfoOpen, space: space, sf: sf)
                    .allowsHitTesting(shown == nil)
                    .accessibilityHidden(shown != nil)
                // Si muove solo la pagina: la prima sta in un altro strato.
                ZStack {
                    if let shown, let section {
                        pageLayer(shown, section, sf)
                            .transition(.move(edge: .trailing))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(reduceMotion ? nil : .easeInOut(duration: Self.pageSeconds), value: shown)
            }
            .backupPageTextLimit()
        }
        // La tastiera accorcia lo spazio di sopra e non questi due: la differenza e' lei
        // (https://developer.apple.com/documentation/swiftui/view/ignoressafearea(_:edges:) e
        // https://developer.apple.com/documentation/swiftui/safearearegions/keyboard, iOS 14).
        .background { heightProbe { wholeHeight = $0 }.ignoresSafeArea() }
        .background { heightProbe { heightWithoutKeyboard = $0 }.ignoresSafeArea(.keyboard) }
        // Una pagina che non c'e' piu' non torna da sola se la sua riga ricompare.
        .onChange(of: opened != nil && shown == nil) { isGone in
            if isGone { opened = nil }
        }
        .onChange(of: isInfoShown && !isInfoOpen) { isGone in
            if isGone { isInfoShown = false }
        }
        .onChange(of: shown) { page in moveVoice(toPage: page != nil) }
        // Il disco si rilegge solo quando cambia quello da cui dipende (par. 5.3).
        .onChange(of: question) { question in
            if let question, question != disk?.question { readDisk(question) }
        }
        // A448: la striscia dei dati di prova; dietro, il fondo del foglio.
        .testDataStrip(on: .appSheet, backdrop: QStageTheme.bg)
        // La maniglia e' quella di iOS (https://developer.apple.com/documentation/swiftui/view/presentationdragindicator(_:),
        // iOS 16).
        .presentationDragIndicator(.visible)
        // La prima volta che lo stato e' aperto: le scelte di partenza (par. 3 h). Fino a quel momento e' attesa.
        .task(id: mustOpen) {
            guard mustOpen else { return }
            let start = ExportSheetChoices.atOpening(songs: store.songs, shows: store.setlists)
            readDisk(ExportDiskQuestion(songs: store.songs, choices: start))
            choices = start
        }
        // Il registro (par. 5.6): una riga per cambio.
        .task(id: stateLabel) {
            guard let stateLabel, stateLabel != loggedState else { return }
            loggedState = stateLabel
            os_log("[Q-BEATS][BACKUP] foglio stato:%{public}@", log: .default, type: .default, stateLabel)
        }
        // Finche' l'export gira il foglio non si chiude trascinandolo
        // (https://developer.apple.com/documentation/swiftui/view/interactivedismissdisabled(_:), iOS 15). Appena e' finito si',
        // anche se e' ancora «al lavoro»: se il foglio di iOS non salisse mai, si esce di qui (A481).
        .interactiveDismissDisabled(isExporting)
        // La risposta di iOS e questo foglio chiuso arrivano in un ordine non misurato: che cosa fare, e quando, lo dice
        // `ExportShareWait` (par. 5.4).
        .sheet(item: $shared, onDismiss: shareClosed) { file in
            ActivitySheet(items: [file.url], onEnd: { activityType, completed, error in
                finish(shareWait.answered(ExportShareAnswer(outcome: ExportShareOutcome(completed: completed, error: error),
                                                            activityType: activityType?.rawValue), round: file.id))
            }, onShown: { shareShown(file.id) })
        }
    }

    private func heightProbe(_ found: @escaping (CGFloat) -> Void) -> some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { found(geo.size.height) }
                .onChange(of: geo.size.height) { found($0) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: La prima pagina (par. 2.1)

    private static let pageSeconds: Double = 0.25
    private static let noticeID = "notice"

    private func firstLayer(_ phase: Phase, _ first: ExportFirstPage?, isInfoOpen: Bool, space: BackupSheetSpace,
                            sf: CGFloat) -> some View {
        var isWaiting = false
        if case .waiting = phase { isWaiting = true }
        // «Close» dopo una condivisione finita bene che ha qualcosa da dire (par. 3 f), e solo dove lo si legge: nell'attesa e nel
        // rifiuto e' «Cancel» (par. 5.2).
        let leave = first != nil && lastExport?.isShared == true ? ImportSheetText.close : ImportSheetText.cancel
        return VStack(spacing: 0) {
            BackupPageBar(title: BackupPageText.exportBackup, left: .text(leave), isLeftOn: frozen == nil, showsRule: false,
                          titleFocus: $isFirstTitleFocused, sf: sf) { dismiss() }
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    BackupFirstPageScroll(sf: sf) {
                        firstContent(phase, first, sf: sf)
                            // «Al lavoro» niente risponde e niente cambia aspetto: `disabled` sbiadirebbe.
                            // ⚠️ CORRETTO A481 — prima: «Mentre l'export gira».
                            // ⚠️ CORRETTO A482 (01/01/2027; mandato A482, par. 4) — prima: `.allowsHitTesting(frozen == nil)`
                            // sul contenuto, e le levette si staccavano dalle righe. Il perche' sopra `backupPageVeil`.
                            .backupPageVeil(isOn: frozen != nil)
                    }
                    // https://developer.apple.com/documentation/swiftui/scrolldismisseskeyboardmode/immediately, iOS 16
                    .scrollDismissesKeyboard(.immediately)
                    // Un export o una condivisione non riusciti: il testo e' in cima, e il foglio ci torna
                    // (https://developer.apple.com/documentation/swiftui/scrollviewproxy/scrollto(_:anchor:), iOS 14).
                    .task(id: exportError) {
                        if exportError != nil { proxy.scrollTo(Self.noticeID, anchor: .top) }
                    }
                }
                footer(phase, first, space: space, sf: sf)
            }
            // Al centro fra la barra e il fondo del foglio, come nell'import.
            .overlay {
                if isWaiting {
                    BackupPageWaiting(sf: sf)
                        .ignoresSafeArea(.container, edges: .bottom)
                        .allowsHitTesting(false)
                }
            }
        }
        // Un tocco dove non c'e' niente da toccare chiude la tastiera (mandato A481, par. 2).
        .backupNameTapAway(focus: $isNameFocused)
        .backupInfoBubble(BackupPageText.settingsInfo, isShown: isInfoOpen, sf: sf) { isInfoShown = false }
    }

    private func firstContent(_ phase: Phase, _ first: ExportFirstPage?, sf: CGFloat) -> some View {
        let notice = self.notice(phase)
        return VStack(spacing: 0) {
            if let notice {
                BackupPageNotice(text: notice, tone: .refused, sf: sf)
                    .padding(.top, ImportPageMetrics.aboveNotice * sf)
                    .id(Self.noticeID)
            }
            if let first {
                BackupNameField(name: nameBinding, isLocked: frozen != nil, focus: $isNameFocused, sf: sf)
                    .padding(.top, (notice == nil ? BackupNameFieldMetrics.belowBar : BackupNameFieldMetrics.belowNotice) * sf)
                BackupSummaryBox(entries: listEntries(first), sf: sf)
                BackupSummaryBox(entries: switchEntries(first), sf: sf)
            }
        }
    }

    /// La scheda rossa.
    private func notice(_ phase: Phase) -> String? {
        switch phase {
        case .refused(let error): return error.localizedDescription
        case .open: return exportError
        case .exporting, .waiting: return nil
        }
    }

    private func listEntries(_ first: ExportFirstPage) -> [BackupSummaryBox.Entry] {
        let rows: [(BackupSummaryRow?, ExportSheetPage)] = [(first.songs, .songs), (first.shows, .shows)]
        return rows.compactMap { row, page in
            row.map { BackupSummaryBox.Entry(row: $0, side: .opens { open(page) }) }
        }
    }

    private func switchEntries(_ first: ExportFirstPage) -> [BackupSummaryBox.Entry] {
        [.init(row: first.appSettings, side: .toggle(toggle(\.includeSettings), onInfo: {
            guard frozen == nil else { return }
            isNameFocused = false
            isInfoShown = true
        })),
         .init(row: first.audio, side: .toggle(toggle(\.includeAudio), onInfo: nil))]
    }

    private func footer(_ phase: Phase, _ first: ExportFirstPage?, space: BackupSheetSpace, sf: CGFloat) -> some View {
        var mode = BackupPageButton.Mode.off
        switch phase {
        case .open: mode = first?.isExportOn == true ? .on : .off
        case .exporting: mode = .busy
        case .waiting, .refused: break
        }
        return BackupPageFooter(title: BackupPageText.export, role: .primary, mode: mode, safeBottom: CGFloat(space.safeBottom),
                                isLow: BackupSheetRules.isLow(height: space.height, sf: Double(sf)),
                                keyboard: CGFloat(space.keyboard), sf: sf) { doExport() }
    }

    // MARK: Le pagine dietro (par. 2.6 e 5.1)

    /// La pagina aperta; nil se non ce n'e' o se non c'e' piu': vale finche' lo stato e' «aperto» e la prima pagina ha la sua
    /// riga.
    private func pageSection(_ phase: Phase, _ first: ExportFirstPage?) -> BackupPageSection? {
        guard let opened, case .open(let pages) = phase, let first, opened.page.isThere(in: first) else { return nil }
        return Self.section(opened.page, of: pages)
    }

    private static func section(_ page: ExportSheetPage, of pages: ExportPages) -> BackupPageSection? {
        switch page {
        case .songs: return pages.songsPage()
        case .shows: return pages.showsPage()
        }
    }

    private func pageLayer(_ page: ExportSheetPage, _ section: BackupPageSection, _ sf: CGFloat) -> some View {
        let picks = Self.picks(page)
        return BackupPageFrame(title: page.title, titleFocus: $isPageTitleFocused, sf: sf, onBack: { opened = nil }) {
            BackupPageHeading(title: section.title, spoken: section.spokenTitle, isAllOn: section.isAllOn, onTapAll: {
                touch {
                    $0[keyPath: picks] = BackupSongSelection.tappingAll(selected: $0[keyPath: picks],
                                                                        songs: section.rows.map(\.id))
                }
            }, isFirst: true, sf: sf)
            BackupPageRowsView(rows: BackupPageOrder.arranged(section.rows, by: opened?.order ?? []), onTap: { id in
                touch { $0[keyPath: picks] = BackupSongSelection.tappingSong(id, selected: $0[keyPath: picks]) }
            }, sf: sf)
        }
    }

    private func open(_ page: ExportSheetPage) {
        guard case .open(let pages) = phase, opened == nil, let section = Self.section(page, of: pages) else { return }
        isNameFocused = false
        opened = OpenPage(page: page, order: BackupPageOrder.opening(section.rows))
        os_log("[Q-BEATS][BACKUP] foglio pagina:%{public}@", log: .default, type: .default, page.rawValue)
    }

    /// Aprendo e chiudendo una pagina VoiceOver va sulla barra nuova: la notifica dice che lo schermo e' cambiato
    /// (https://developer.apple.com/documentation/uikit/uiaccessibility/notification/screenchanged), il posto lo da' il titolo
    /// (https://developer.apple.com/documentation/swiftui/accessibilityfocusstate, iOS 15), dopo che la barra c'e'.
    private func moveVoice(toPage: Bool) {
        UIAccessibility.post(notification: .screenChanged, argument: nil)
        Task {
            if toPage {
                isPageTitleFocused = true
            } else {
                isFirstTitleFocused = true
            }
        }
    }

    // MARK: I tocchi

    /// Ogni cambio delle scelte passa di qui: «al lavoro» niente cambia, nemmeno da VoiceOver; dopo, quello che si diceva
    /// dell'ultimo export non vale piu' (par. 3 g). ⚠️ CORRETTO A481 — prima: «mentre l'export gira».
    private func touch(_ change: (inout ExportSheetChoices) -> Void) {
        guard frozen == nil, var next = choices else { return }
        change(&next)
        choices = next
        lastExport = lastExport?.kept(choices: next, name: name)
    }

    private var nameBinding: Binding<String> {
        Binding(get: { name }, set: { typed in
            guard frozen == nil, let choices else { return }
            name = typed
            lastExport = lastExport?.kept(choices: choices, name: typed)
        })
    }

    private func toggle(_ path: WritableKeyPath<ExportSheetChoices, Bool>) -> Binding<Bool> {
        Binding(get: { choices?[keyPath: path] ?? false }, set: { isOn in
            isNameFocused = false
            touch { $0[keyPath: path] = isOn }
        })
    }

    private static func picks(_ page: ExportSheetPage) -> WritableKeyPath<ExportSheetChoices, Set<UUID>> {
        page == .songs ? \.songIDs : \.showIDs
    }

    /// Il peso, scritto come prima di A478, e le canzoni la cui base non c'e' sul telefono.
    private func readDisk(_ question: ExportDiskQuestion) {
        let ids = Set(question.songs.map(\.id))
        let songs = store.songs.filter { ids.contains($0.id) }
        let size = question.includeAudio ? QBeatsBackupManager.estimatedAudioSize(for: songs, store: store) : 0
        disk = DiskFacts(question: question,
                         sizeText: size > 0 ? ByteCountFormatter.string(fromByteCount: size, countStyle: .file) : nil,
                         songsWithoutBase: QBeatsBackupManager.songsWithMissingBase(
                            for: songs, includeAudio: question.includeAudio, store: store))
    }

    // MARK: «Export»

    private func doExport() {
        guard frozen == nil, let choices, case .open(let withoutBacktrackData) = gate else { return }
        isNameFocused = false
        // Il nome che c'era al tocco.
        let name = self.name
        exportError = nil
        lastExport = nil
        shareWait.forget()
        frozen = pages(choices, withoutBacktrackData: withoutBacktrackData, last: nil)
        isExporting = true
        os_log("[Q-BEATS][BACKUP] foglio export canzoni:%d show:%d audio:%d impostazioni:%d nome:%d",
               log: .default, type: .default, store.songs.filter { choices.songIDs.contains($0.id) }.count,
               store.setlists.filter { choices.showIDs.contains($0.id) }.count, choices.includeAudio ? 1 : 0,
               choices.includeSettings ? 1 : 0, BackupName.saved(name) == nil ? 0 : 1)
        Task { @MainActor in
            do {
                // A448 (03/12/2026, par. 2.3) — il permesso prima di leggere canzoni e show, sul filo principale: coi dati
                // di prova in memoria non si legge niente.
                let permission = await store.exportPermission()
                if let refusal = CatalogAccessError.exportRefusal(permission) {
                    throw refusal
                }
                // A464 (mandato A464, par. 2.7) — le impostazioni che entrano nel backup sono quelle che il motore usa
                // adesso, solo lette; non una nuova lettura del salvataggio: una lettura a meta' sessione potrebbe mettere
                // da parte il salvataggio e chiedere un 6.6 che non arriva mai.
                let settings: AppSettings? = choices.includeSettings ? AudioEngine.shared.appSettings : nil
                let phoneSongs = store.songs, phoneShows = store.setlists
                let result = try await QBeatsBackupManager.export(
                    settings: settings,
                    songs: phoneSongs.filter { choices.songIDs.contains($0.id) },
                    setlists: phoneShows.filter { choices.showIDs.contains($0.id) },
                    includeAudio: choices.includeAudio,
                    name: name,
                    store: store
                )
                // Se di quel backup c'e' qualcosa da dire lo dice la prima pagina, coi fatti di quell'export.
                let leavesOutBacktrackData = permission == .withoutBacktrackAnalysis
                let exported = ExportPages(songs: phoneSongs, shows: phoneShows, selectedSongIDs: choices.songIDs,
                                           selectedShowIDs: choices.showIDs, includeSettings: choices.includeSettings,
                                           includeAudio: choices.includeAudio, sizeText: nil,
                                           songsWithoutBase: result.basesLeftOut,
                                           leavesOutBacktrackData: leavesOutBacktrackData)
                lastExport = ExportLast(basesLeftOut: result.basesLeftOut, leavesOutBacktrackData: leavesOutBacktrackData,
                                        hasNotices: exported.firstPage().hasNotices, choices: choices, name: name)
                // `frozen` resta: lo tolgono `shareShown` e `shareClosed`.
                shared = SharedFile(id: shareWait.begin(), url: result.url)
                os_log("[BackupView] Export completato: %{public}@", log: .default, type: .default,
                       result.url.lastPathComponent)
            } catch {
                // Un rifiuto che lo stato dice gia' si vede li' (par. 5.2); se no il testo va in cima e si puo' riprovare.
                var isSaidByState = false
                if error is CatalogAccessError, case .refused = gate { isSaidByState = true }
                if !isSaidByState { exportError = error.localizedDescription }
                os_log("[BackupView] Export error: %{public}@", log: .default, type: .error,
                       error.localizedDescription)
                // Nessuna condivisione da aspettare.
                frozen = nil
            }
            isExporting = false
        }
    }

    /// Il foglio di iOS e' salito e copre questo: «al lavoro» finisce qui, dove non si vede (mandato A481, par. 3). Puo'
    /// arrivare piu' volte (per esempio tornando da «Salva su File»): dalla seconda non fa niente.
    private func shareShown(_ round: Int) {
        guard frozen != nil, !isExporting, shared?.id == round else { return }
        frozen = nil
        os_log("[Q-BEATS][BACKUP] condivisione aperta", log: .default, type: .default)
    }

    /// Il foglio di iOS non c'e' piu'. Se si e' chiuso prima di salire del tutto «al lavoro» finisce qui, prima della risposta; ma
    /// non se intanto gira un export nuovo.
    private func shareClosed() {
        if !isExporting { frozen = nil }
        finish(shareWait.closed())
    }

    /// La fine della condivisione, quando `ExportShareWait` dice che e' il momento; nil: niente. Se il file sia salvato l'app non
    /// lo sa, e non lo dice.
    private func finish(_ answer: ExportShareAnswer?) {
        guard let answer else { return }
        os_log("[Q-BEATS][BACKUP] condivisione esito:%{public}@ tipo:%{public}@", log: .default, type: .default,
               answer.outcome.logLabel, answer.activityType ?? "-")
        switch ExportShareEnding.of(answer.outcome, last: lastExport) {
        case .closes:
            dismiss()
        case .stays(let last, let error):
            lastExport = last
            exportError = error
        }
    }
}

// MARK: - Il foglio di condivisione

/// Lo usa anche il registro del Debug, che non ascolta ne' la fine ne' la salita.
struct ActivitySheet: UIViewControllerRepresentable {
    let items: [Any]
    /// A478 (mandato A478, par. 5.4) — la strada scelta, se e' andata in fondo, l'errore
    /// (https://developer.apple.com/documentation/uikit/uiactivityviewcontroller/completionwithitemshandler-swift.property).
    var onEnd: ((UIActivity.ActivityType?, Bool, Error?) -> Void)? = nil
    /// A481 (mandato A481, par. 3.2) — il foglio di iOS e' salito; puo' arrivare piu' volte.
    var onShown: (() -> Void)? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller: UIActivityViewController
        if let onShown {
            let told = ActivityShownController(activityItems: items, applicationActivities: nil)
            told.onShown = onShown
            controller = told
        } else {
            controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        }
        if let onEnd {
            controller.completionWithItemsHandler = { activityType, completed, _, error in
                onEnd(activityType, completed, error)
            }
        }
        return controller
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

/// Il foglio di iOS che dice quando e' salito. `onAppear` di SwiftUI arriva troppo presto: «the action closure completes before
/// the first rendered frame appears» (https://developer.apple.com/documentation/swiftui/view/onappear(perform:), iOS 13).
private final class ActivityShownController: UIActivityViewController {
    var onShown: (() -> Void)?

    /// «you must call super at some point in your implementation»
    /// (https://developer.apple.com/documentation/uikit/uiviewcontroller/viewdidappear(_:), iOS 2).
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        onShown?()
    }
}
