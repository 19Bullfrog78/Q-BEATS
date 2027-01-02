import SwiftUI
import UIKit
import os

// === IL FOGLIO «IMPORT BACKUP» ===
// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 3 e 4; Fase 1, mandato 6, parte C, pezzo D2) — riscritto: prima era il
// foglio di sistema (NavigationStack, Form, i cerchi e i colori di iOS), sapeva del rifiuto solo dopo «Import» e il
// risultato leggeva `ImportResultLines`.
// ⚠️ CORRETTO A477 (31/12/2026; mandato A477, par. 4; Fase 1, mandato 6, parte C, pezzo E2) — il foglio e' a pagine
// (CD025 _7). Prima: «Che cosa dice il foglio lo rende `ImportSheetContent`»; «i pezzi sono in UI/Components
// (BackupSheetKit, BackupSheetNotices, ImportSheetPieces)».
// Qui solo lo stato, i tocchi e l'ordine dei pezzi. Che cosa dicono la prima pagina e le tre dietro lo rende `ImportPages`,
// il risultato e le sue `ImportResultPages`, se il foglio e' aperto, se aspetta o se rifiuta `ImportSheetGate`, le regole
// della vista `BackupSheetRules` (Models); i pezzi sono in UI/Components (BackupPageKit, BackupPageRows, ImportPageViews,
// ImportResultSheet).
struct ImportView: View {
    let manifest: BackupManifest
    @ObservedObject var store: QBeatsStore
    // Un ObservableObject dentro un altro non avvisa chi osserva quello di fuori: il foglio osserva questi due da se'.
    @ObservedObject private var alerts: CatalogAlertQueue
    @ObservedObject private var testData: CatalogTestDataState
    /// A464 (par. 2.1 a, 2.4) — il ripristino in corso e il suo risultato.
    @ObservedObject private var restoreSession = LibraryRestoreSession.shared
    @Environment(\.dismiss) private var dismiss
    /// «Riduci movimento» (https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducemotion,
    /// iOS 13).
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// I nomi dei file delle basi del backup, letti una volta (par. 2.3); nil: le scelte di partenza non ci sono ancora.
    @State private var baseFiles: Set<String>? = nil
    @State private var choices = ImportSheetChoices()
    /// Il contenuto com'era al tocco su «Import», finche' l'import gira (par. 3.2 c): la libreria cambia prima che finisca, e
    /// le canzoni appena entrate passerebbero fra le uguali sotto gli occhi dell'utente.
    @State private var frozen: ImportPages? = nil
    @State private var importResult: ImportResult? = nil
    @State private var importError: String? = nil
    @State private var loggedState: String? = nil
    /// La pagina dietro aperta (par. 4.2 e 5.1); si vede solo se `pageContent` ha che cosa metterci.
    @State private var opened: OpenPage? = nil
    @State private var isInfoShown = false
    /// La barra della prima pagina e quella di una pagina dietro, per VoiceOver.
    @AccessibilityFocusState private var isFirstTitleFocused: Bool
    @AccessibilityFocusState private var isPageTitleFocused: Bool

    private let moment: BackupMoment
    private let name: String?

    init(manifest: BackupManifest, store: QBeatsStore) {
        self.manifest = manifest
        self.store = store
        _alerts = ObservedObject(wrappedValue: store.alerts)
        _testData = ObservedObject(wrappedValue: store.testData)
        moment = BackupMoment.written(in: manifest, phoneTimeZone: .current)
        name = BackupName.shown(manifest.backupName)
    }

    // MARK: Che cosa si vede (par. 3.2)

    private enum Phase {
        case result(ImportResultPages)
        /// Il ripristino di questo backup in corso: il foglio del rifiuto com'era. La libreria diventa scrivibile prima della
        /// fine: le liste non devono comparire.
        case restoring
        case importing(ImportPages)
        case waiting
        case refused(CatalogAccessError)
        case open(ImportPages)

        /// Dove ci sono le righe.
        var pages: ImportPages? {
            switch self {
            case .importing(let pages), .open(let pages): return pages
            case .result, .restoring, .waiting, .refused: return nil
            }
        }
    }

    /// Una pagina dietro, e l'ordine delle sue righe deciso quando si e' aperta (187 A).
    private struct OpenPage {
        let page: ImportSheetPage
        /// nil dove l'ordine e' quello della regola.
        let order: BackupListOrder?

        func arranged(_ list: BackupListPage) -> BackupListPage { order?.arranged(list) ?? list }
    }

    /// Che cosa c'e' in una pagina dietro.
    private enum PageContent {
        case toImport(BackupListPage)
        case versions(ImportVersionsPage, ImportPages)
        /// «Can't import» e «Not imported»: solo le righe.
        case rows([BackupPageRow])
        /// Il risultato: non si sceglie.
        case result(BackupListPage)
        case audio(ImportResultAudioPage)
    }

    private var gate: ImportSheetGate {
        ImportSheetGate.state(hasTestData: testData.isLoaded, writeMode: store.catalogWriteMode,
                              isLoadBusy: alerts.isLoadBusy)
    }

    private var phase: Phase {
        if let restored = restoreSession.result(for: manifest) {
            return .result(ImportResultPages(summary: restored.summary(isRestore: true), items: restored.items))
        }
        if let importResult {
            return .result(ImportResultPages(summary: importResult.summary(isRestore: false), items: importResult.items))
        }
        if restoreSession.isRestoring(manifest) { return .restoring }
        if let frozen { return .importing(frozen) }
        switch gate {
        case .refused(let error): return .refused(error)
        case .waiting: return .waiting
        case .open:
            guard let baseFiles else { return .waiting }
            return .open(ImportPages(manifest: manifest, phoneSongs: store.songs, phoneSetlists: store.setlists,
                                     choices: choices, backupBaseFiles: baseFiles))
        }
    }

    /// Se a decidere che cosa si vede e' lo stato: non c'e' un risultato, un ripristino o un import in corso.
    private var isGateShown: Bool {
        importResult == nil && frozen == nil && restoreSession.result(for: manifest) == nil
            && !restoreSession.isRestoring(manifest)
    }

    var body: some View {
        // Una volta per disegno.
        let phase = self.phase
        let first = phase.pages?.firstPage()
        let content = pageContent(phase, first)
        let shown = content == nil ? nil : opened?.page
        let isInfoOpen = isInfoShown && shown == nil && frozen == nil && first?.appSettings != nil
        let stateLabel = isGateShown ? gate.logLabel : nil
        let mustOpen = isGateShown && gate == .open && baseFiles == nil
        GeometryReader { geo in
            let sf = geo.size.width / 390      // scaleFactor, come negli altri schermi
            let safeBottom = geo.safeAreaInsets.bottom
            let isLow = BackupSheetRules.isLow(height: Double(geo.size.height + geo.safeAreaInsets.top + safeBottom),
                                               sf: Double(sf))
            ZStack {
                // Resta montata sotto la pagina dietro: al ritorno e' dov'era. Coperta, non si tocca e non si legge
                // (https://developer.apple.com/documentation/swiftui/view/allowshittesting(_:) e
                // https://developer.apple.com/documentation/swiftui/view/accessibilityhidden(_:), iOS 14).
                Group {
                    // Il risultato e' un'altra vista: comincia dall'alto (par. 5.4).
                    if case .result(let pages) = phase {
                        ImportResultSheet(page: pages.firstPage(), titleFocus: $isFirstTitleFocused, safeBottom: safeBottom,
                                          isLow: isLow, sf: sf, onOpen: { open($0, pages) }, onClose: { dismiss() })
                    } else {
                        firstLayer(phase, first, isInfoOpen: isInfoOpen, isLow: isLow, safeBottom: safeBottom, sf: sf)
                    }
                }
                .allowsHitTesting(shown == nil)
                .accessibilityHidden(shown != nil)
                // Si muove solo la pagina: la prima sta in un altro strato.
                ZStack {
                    if let shown, let content {
                        pageLayer(shown, content, sf)
                            .transition(.move(edge: .trailing))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(reduceMotion ? nil : .easeInOut(duration: Self.pageSeconds), value: shown)
            }
            .backupPageTextLimit()
        }
        // Una pagina che non c'e' piu' non torna da sola se la sua riga ricompare (par. 4.2).
        .onChange(of: opened != nil && shown == nil) { isGone in
            if isGone { opened = nil }
        }
        .onChange(of: isInfoShown && !isInfoOpen) { isGone in
            if isGone { isInfoShown = false }
        }
        .onChange(of: shown) { page in moveVoice(toPage: page != nil) }
        // A448: la striscia dei dati di prova, da qualunque parte si apra il foglio; dietro, il fondo del foglio.
        .testDataStrip(on: .appSheet, backdrop: QStageTheme.bg)
        // La maniglia e' quella di iOS (https://developer.apple.com/documentation/swiftui/view/presentationdragindicator(_:),
        // iOS 16).
        .presentationDragIndicator(.visible)
        // La prima volta che lo stato e' aperto: i nomi dei file, poi le scelte di partenza. Fino a quel momento e' attesa.
        .task(id: mustOpen) {
            guard mustOpen else { return }
            let files = await QBeatsBackupManager.baseFiles(in: manifest)
            guard !Task.isCancelled else { return }
            choices = ImportSheetChoices.atOpening(manifest: manifest, phoneSongs: store.songs,
                                                   phoneSetlists: store.setlists)
            baseFiles = files
        }
        // Il registro (par. 3.9): una riga per cambio.
        .task(id: stateLabel) {
            guard let stateLabel, stateLabel != loggedState else { return }
            loggedState = stateLabel
            os_log("[Q-BEATS][IMPORT] foglio stato:%{public}@", log: .default, type: .default, stateLabel)
        }
        // A443 (par. 2.7) — mentre l'import gira il foglio non si chiude trascinandolo in giu' («a user can dismiss a
        // sheet by dragging it down», iOS 15.0 e dopo,
        // https://developer.apple.com/documentation/swiftui/view/interactivedismissdisabled(_:)), cosi' il risultato
        // non si perde chiudendo il foglio a meta'.
        .interactiveDismissDisabled(frozen != nil || restoreSession.isRestoring(manifest))
        // A464 (mandato A464, par. 2.4) — la cartella estratta vive quanto il foglio: si toglie quando il foglio si chiude,
        // in ogni modo («Cancel», trascinandolo, «Close» dopo il risultato). Prima la toglieva `importSelected`, anche
        // dopo I1, e quel backup non si poteva piu' rimettere dal foglio.
        .onDisappear {
            QBeatsBackupManager.removeExtracted(manifest, where: "foglio-chiuso")
            restoreSession.sheetClosed(manifest)
        }
    }

    // MARK: La prima pagina (mandato A477, par. 4.3-4.6)

    private static let pageSeconds: Double = 0.25
    private static let noticeID = "notice"

    private func firstLayer(_ phase: Phase, _ first: ImportFirstPage?, isInfoOpen: Bool, isLow: Bool, safeBottom: CGFloat,
                            sf: CGFloat) -> some View {
        var isWaiting = false
        var isCancelOn = true
        switch phase {
        case .waiting: isWaiting = true
        case .importing, .restoring: isCancelOn = false
        case .result, .refused, .open: break
        }
        return VStack(spacing: 0) {
            BackupPageBar(title: ImportSheetText.sheetTitle, left: .text(ImportSheetText.cancel), isLeftOn: isCancelOn,
                          showsRule: false, titleFocus: $isFirstTitleFocused, sf: sf) { dismiss() }
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    BackupFirstPageScroll(sf: sf) {
                        firstContent(phase, first, isLow: isLow, sf: sf)
                            // Mentre l'import gira le righe non rispondono e non cambiano aspetto: `disabled` le sbiadirebbe.
                            .allowsHitTesting(frozen == nil)
                    }
                    // Un import non riuscito: il testo e' in cima, e il foglio ci torna, se no in fondo non si vede
                    // (https://developer.apple.com/documentation/swiftui/scrollviewproxy/scrollto(_:anchor:), iOS 14).
                    .task(id: importError) {
                        if importError != nil { proxy.scrollTo(Self.noticeID, anchor: .top) }
                    }
                }
                footer(phase, first, isLow: isLow, safeBottom: safeBottom, sf: sf)
            }
            // Al centro fra la barra e il fondo del foglio, non dello spazio che resta sotto il conto.
            .overlay {
                if isWaiting {
                    BackupPageWaiting(sf: sf)
                        .ignoresSafeArea(.container, edges: .bottom)
                        .allowsHitTesting(false)
                }
            }
        }
        .backupInfoBubble(BackupPageText.settingsInfo, isShown: isInfoOpen, sf: sf) { isInfoShown = false }
    }

    private func firstContent(_ phase: Phase, _ first: ImportFirstPage?, isLow: Bool, sf: CGFloat) -> some View {
        let notice = self.notice(phase)
        return VStack(spacing: 0) {
            if let notice {
                BackupPageNotice(text: notice, tone: .refused, sf: sf)
                    .padding(.top, ImportPageMetrics.aboveNotice * sf)
                    .id(Self.noticeID)
            }
            // Il conto di tutto il backup solo dove le righe non ci sono: rifiuto, ripristino e attesa.
            ImportPageIdentity(name: name, moment: moment,
                               counts: first == nil ? BackupPageText.counts(songs: BackupTally(all: manifest.songs.count),
                                                                            shows: BackupTally(all: manifest.setlists.count))
                                   : nil,
                               isUnderNotice: notice != nil, sf: sf)
            if let first, let pages = phase.pages {
                firstRows(first, pages, isLow: isLow, sf: sf)
            }
        }
    }

    /// La scheda rossa.
    private func notice(_ phase: Phase) -> String? {
        switch phase {
        case .refused(let error): return error.localizedDescription
        // «Restore from this backup» c'e' solo sotto I1: chi ripristina da qui aveva quel rifiuto.
        case .restoring: return CatalogAccessError.importRefused.localizedDescription
        case .open, .importing: return importError
        case .result, .waiting: return nil
        }
    }

    @ViewBuilder
    private func firstRows(_ first: ImportFirstPage, _ pages: ImportPages, isLow: Bool, sf: CGFloat) -> some View {
        let cases = caseEntries(first, pages)
        BackupSummaryBox(entries: cases, sf: sf)
        if let alreadyHere = first.alreadyHere {
            BackupPageCaption(line: alreadyHere, sf: sf)
                .padding(.top, (cases.isEmpty ? BackupPageMetrics.aboveBox : BackupPageMetrics.aboveCaption) * sf)
        }
        if !first.allHere.isEmpty {
            ImportAllHere(numbers: first.allHere, isLow: isLow, sf: sf)
        }
        BackupSummaryBox(entries: switchEntries(first), sf: sf)
    }

    private func caseEntries(_ first: ImportFirstPage, _ pages: ImportPages) -> [BackupSummaryBox.Entry] {
        let rows: [(BackupSummaryRow?, ImportSheetPage)] = [(first.toImport, .toImport), (first.versions, .versions),
                                                            (first.cantImport, .cantImport)]
        return rows.compactMap { row, page in
            row.map { BackupSummaryBox.Entry(row: $0, side: .opens { open(page, pages) }) }
        }
    }

    private func switchEntries(_ first: ImportFirstPage) -> [BackupSummaryBox.Entry] {
        var entries: [BackupSummaryBox.Entry] = []
        if let row = first.appSettings {
            entries.append(.init(row: row, side: .toggle(toggle(\.importSettings, first.effectiveChoices), onInfo: {
                if frozen == nil { isInfoShown = true }
            })))
        }
        if let row = first.audio {
            let isOn = toggle(\.includeAudio, first.effectiveChoices)
            entries.append(.init(row: row, side: first.audioHasSwitch ? .toggle(isOn, onInfo: nil) : .none))
        }
        return entries
    }

    private func footer(_ phase: Phase, _ first: ImportFirstPage?, isLow: Bool, safeBottom: CGFloat,
                        sf: CGFloat) -> some View {
        var title = ImportSheetText.importAction
        var role = BackupPageButton.Role.primary
        var mode = BackupPageButton.Mode.off
        switch phase {
        case .open:
            mode = first?.isImportOn == true ? .on : .off
        case .importing:
            mode = .busy
        case .refused(.importRefused), .restoring:
            title = CatalogText.restoreFromThisBackup
            role = .quiet
            mode = restoreSession.isRestoring(manifest) ? .busy : .on
        case .result, .refused, .waiting:
            break
        }
        return BackupPageFooter(title: title, role: role, mode: mode, safeBottom: safeBottom, isLow: isLow, sf: sf) {
            switch phase {
            case .open(let pages): doImport(pages)
            // A464 (mandato A464, par. 2.1; CD006 _3, I1, 131 A) — dritto alla conferma, col file gia' aperto.
            case .refused(.importRefused): store.askRestore(manifest: manifest, origin: .importSheet)
            case .result, .restoring, .importing, .waiting, .refused: break
            }
        }
    }

    // MARK: Le pagine dietro (mandato A477, par. 4.2, 4.7-4.9 e 5.2)

    /// La pagina aperta; nil se non ce n'e' o se non c'e' piu'. Prima di «Import» vale finche' lo stato e' «aperto» e la prima
    /// pagina ha la sua riga; quelle del risultato solo col risultato, che non cambia piu'.
    private func pageContent(_ phase: Phase, _ first: ImportFirstPage?) -> PageContent? {
        guard let opened else { return nil }
        switch phase {
        case .open(let pages):
            guard let first, opened.page.isThere(in: first) else { return nil }
            switch opened.page {
            case .toImport: return .toImport(opened.arranged(pages.toImport()))
            case .versions: return .versions(pages.versions(phoneTimeZone: .current), pages)
            case .cantImport: return .rows(pages.cantImport())
            case .imported, .replaced, .kept, .notImported, .audio: return nil
            }
        case .result(let pages):
            switch opened.page {
            case .imported: return .result(opened.arranged(pages.imported()))
            case .replaced: return .result(opened.arranged(pages.replaced()))
            case .kept: return .result(pages.keptYours())
            case .notImported: return .rows(pages.notImported())
            case .audio: return pages.audio().map { .audio($0) }
            case .toImport, .versions, .cantImport: return nil
            }
        case .restoring, .importing, .waiting, .refused:
            return nil
        }
    }

    private func pageLayer(_ page: ImportSheetPage, _ content: PageContent, _ sf: CGFloat) -> some View {
        BackupPageFrame(title: page.title, titleFocus: $isPageTitleFocused, sf: sf, onBack: { opened = nil }) {
            switch content {
            case .toImport(let list):
                BackupListPageRows(page: list, onTap: { kind, id in
                    touch {
                        let picks = Self.picks(kind)
                        $0[keyPath: picks] = BackupSongSelection.tappingSong(id, selected: $0[keyPath: picks])
                    }
                }, onTapAll: { kind in
                    let rows = (kind == .songs ? list.songs : list.shows)?.rows ?? []
                    touch {
                        let picks = Self.picks(kind)
                        $0[keyPath: picks] = BackupSongSelection.tappingAll(selected: $0[keyPath: picks],
                                                                            songs: rows.map(\.id))
                    }
                }, sf: sf)
            case .versions(let versions, let pages):
                ImportVersionsRows(page: versions, sf: sf, onForAll: { choice in
                    touch { $0 = pages.choosingForAll(choice, from: $0) }
                }, onSelect: { kind, id, choice in
                    touch {
                        if choice == .replace {
                            $0[keyPath: Self.replaces(kind)].insert(id)
                        } else {
                            $0[keyPath: Self.replaces(kind)].remove(id)
                        }
                    }
                })
            case .rows(let rows):
                BackupPageSpace(height: BackupRowMetrics.aboveRowsAlone, sf: sf)
                BackupPageRowsView(rows: rows, onTap: nil, sf: sf)
            case .result(let list):
                BackupListPageRows(page: list, onTap: nil, onTapAll: nil, sf: sf)
            case .audio(let audio):
                BackupPageNote(line: audio.note, sf: sf)
                BackupPageSpace(height: BackupRowMetrics.belowNote, sf: sf)
                BackupPageRowsView(rows: audio.rows, onTap: nil, sf: sf)
            }
        }
    }

    private func open(_ page: ImportSheetPage, _ pages: ImportPages) {
        open(page, order: page == .toImport ? BackupListOrder(opening: pages.toImport()) : nil)
    }

    private func open(_ page: ImportSheetPage, _ pages: ImportResultPages) {
        switch page {
        case .imported: open(page, order: BackupListOrder(opening: pages.imported()))
        case .replaced: open(page, order: BackupListOrder(opening: pages.replaced()))
        case .kept, .notImported, .audio, .toImport, .versions, .cantImport: open(page, order: nil)
        }
    }

    private func open(_ page: ImportSheetPage, order: BackupListOrder?) {
        guard frozen == nil, opened == nil else { return }
        opened = OpenPage(page: page, order: order)
        os_log("[Q-BEATS][IMPORT] foglio pagina:%{public}@", log: .default, type: .default, page.rawValue)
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

    // MARK: I tocchi (par. 3.7)

    /// Ogni cambio delle scelte passa di qui; mentre l'import gira niente cambia, nemmeno da VoiceOver.
    private func touch(_ change: (inout ImportSheetChoices) -> Void) {
        guard frozen == nil else { return }
        change(&choices)
    }

    /// Accesa se lo dicono le scelte che valgono (`ImportFirstPage.effectiveChoices`).
    private func toggle(_ path: WritableKeyPath<ImportSheetChoices, Bool>, _ effective: ImportSheetChoices) -> Binding<Bool> {
        Binding(get: { effective[keyPath: path] }, set: { isOn in touch { $0[keyPath: path] = isOn } })
    }

    private static func picks(_ kind: BackupPageSection.Kind) -> WritableKeyPath<ImportSheetChoices, Set<UUID>> {
        kind == .songs ? \.songIDs : \.setlistIDs
    }

    private static func replaces(_ kind: BackupPageSection.Kind) -> WritableKeyPath<ImportSheetChoices, Set<UUID>> {
        kind == .songs ? \.replaceSongIDs : \.replaceSetlistIDs
    }

    private func doImport(_ pages: ImportPages) {
        guard frozen == nil else { return }
        frozen = pages
        importError = nil
        let picked = pages.effectiveChoices
        os_log("[Q-BEATS][IMPORT] foglio import nuove:%d sostituire:%d show-nuovi:%d show-sostituire:%d audio:%d impostazioni:%d",
               log: .default, type: .default, picked.songIDs.count, picked.replaceSongIDs.count, picked.setlistIDs.count,
               picked.replaceSetlistIDs.count, picked.includeAudio ? 1 : 0, picked.importSettings ? 1 : 0)
        Task {
            do {
                let result = try await QBeatsBackupManager.importSelected(
                    manifest: manifest,
                    importSettings: picked.importSettings,
                    songIDs: picked.songIDs,
                    setlistIDs: picked.setlistIDs,
                    replaceSongIDs: picked.replaceSongIDs,
                    replaceSetlistIDs: picked.replaceSetlistIDs,
                    includeAudio: picked.includeAudio,
                    store: store
                )
                importResult = result
                os_log("[ImportView] Importazione completata: %d songs, %d setlists",
                       log: .default, type: .default, result.songsImported, result.setlistsImported)
            } catch {
                // Un rifiuto che lo stato dice gia' si vede li' (par. 3.8); se no il testo va in cima e si puo' riprovare.
                var isSaidByState = false
                if let refusal = error as? CatalogAccessError, refusal.isImportRefusal, case .refused = gate {
                    isSaidByState = true
                }
                if !isSaidByState { importError = error.localizedDescription }
                os_log("[ImportView] Import error: %{public}@", log: .default, type: .error,
                       error.localizedDescription)
            }
            frozen = nil
        }
    }
}
