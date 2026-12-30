import SwiftUI
import os

// === IL FOGLIO «IMPORT BACKUP» ===
// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 3 e 4; Fase 1, mandato 6, parte C, pezzo D2) — riscritto: prima era il
// foglio di sistema (NavigationStack, Form, i cerchi e i colori di iOS), sapeva del rifiuto solo dopo «Import» e il
// risultato leggeva `ImportResultLines`.
// Qui solo lo stato, i tocchi e l'ordine dei pezzi. Che cosa dice il foglio lo rende `ImportSheetContent`, se e' aperto, se
// aspetta o se rifiuta `ImportSheetGate`, il risultato `ImportResultSummary` (Models); i pezzi sono in UI/Components
// (BackupSheetKit, BackupSheetNotices, ImportSheetPieces).
struct ImportView: View {
    let manifest: BackupManifest
    @ObservedObject var store: QBeatsStore
    // Un ObservableObject dentro un altro non avvisa chi osserva quello di fuori: il foglio osserva questi due da se'.
    @ObservedObject private var alerts: CatalogAlertQueue
    @ObservedObject private var testData: CatalogTestDataState
    /// A464 (par. 2.1 a, 2.4) — il ripristino in corso e il suo risultato.
    @ObservedObject private var restoreSession = LibraryRestoreSession.shared
    @Environment(\.dismiss) private var dismiss

    /// I nomi dei file delle basi del backup, letti una volta (par. 2.3); nil: le scelte di partenza non ci sono ancora.
    @State private var baseFiles: Set<String>? = nil
    @State private var choices = ImportSheetChoices()
    /// Il contenuto com'era al tocco su «Import», finche' l'import gira (par. 3.2 c): la libreria cambia prima che finisca, e
    /// le canzoni appena entrate passerebbero fra le uguali sotto gli occhi dell'utente.
    @State private var frozen: ImportSheetContent? = nil
    @State private var importResult: ImportResult? = nil
    @State private var importError: String? = nil
    @State private var loggedState: String? = nil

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
        case result(ImportResultSummary)
        /// Il ripristino di questo backup in corso: il foglio del rifiuto com'era. La libreria diventa scrivibile prima della
        /// fine: le liste non devono comparire.
        case restoring
        case importing(ImportSheetContent)
        case waiting
        case refused(CatalogAccessError)
        case open(ImportSheetContent)
    }

    private var gate: ImportSheetGate {
        ImportSheetGate.state(hasTestData: testData.isLoaded, writeMode: store.catalogWriteMode,
                              isLoadBusy: alerts.isLoadBusy)
    }

    private var phase: Phase {
        if let restored = restoreSession.result(for: manifest) { return .result(restored.summary(isRestore: true)) }
        if let importResult { return .result(importResult.summary(isRestore: false)) }
        if restoreSession.isRestoring(manifest) { return .restoring }
        if let frozen { return .importing(frozen) }
        switch gate {
        case .refused(let error): return .refused(error)
        case .waiting: return .waiting
        case .open:
            guard let baseFiles else { return .waiting }
            return .open(ImportSheetContent.make(manifest: manifest, phoneSongs: store.songs,
                                                 phoneSetlists: store.setlists, choices: choices,
                                                 backupBaseFiles: baseFiles))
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
        let stateLabel = isGateShown ? gate.logLabel : nil
        let mustOpen = isGateShown && gate == .open && baseFiles == nil
        GeometryReader { geo in
            let sf = geo.size.width / 390      // scaleFactor, come negli altri schermi
            if case .result(let summary) = phase {
                ImportSheetResult(summary: summary, bottomInset: geo.safeAreaInsets.bottom, sf: sf) { dismiss() }
            } else {
                sheetBody(phase, sf)
            }
        }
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

    // MARK: Il foglio prima del risultato

    private func sheetBody(_ phase: Phase, _ sf: CGFloat) -> some View {
        var isWaiting = false
        if case .waiting = phase { isWaiting = true }
        return VStack(spacing: 0) {
            bar(phase, sf)
                .padding(.top, ImportSheetMetrics.aboveBar * sf)
            ScrollViewReader { proxy in
                ImportSheetScroll(sf: sf) {
                    // Le schede si creano man mano che si scorre
                    // (https://developer.apple.com/documentation/swiftui/lazyvstack, iOS 14).
                    LazyVStack(spacing: 0) {
                        ForEach(rows(phase)) { row in
                            view(row.item, sf)
                                .padding(.top, row.space * sf)
                        }
                    }
                    .padding(.bottom, BackupSheetSpacing.belowCard * sf)
                    // Mentre l'import gira le liste non rispondono e non cambiano aspetto: `disabled` le sbiadirebbe.
                    .allowsHitTesting(frozen == nil)
                }
                // Un import non riuscito: il testo e' in cima, e il foglio ci torna, se no in fondo alla lista non si vede
                // (https://developer.apple.com/documentation/swiftui/scrollviewproxy/scrollto(_:anchor:), iOS 14).
                .task(id: importError) {
                    if importError != nil { proxy.scrollTo(ImportSheetRows.errorID, anchor: .top) }
                }
            }
            // Al centro fra la barra e il fondo del foglio, non dello spazio che resta sotto il conto (par. 3.5).
            .overlay {
                if isWaiting {
                    BackupSheetWaiting(sf: sf)
                        .ignoresSafeArea(.container, edges: .bottom)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private func bar(_ phase: Phase, _ sf: CGFloat) -> some View {
        var isCancelOn = true
        var state = BackupSheetActionState.off
        switch phase {
        case .restoring: isCancelOn = false
        case .importing:
            isCancelOn = false
            state = .busy
        case .open(let content): state = content.isImportOn ? .on : .off
        case .result, .waiting, .refused: break
        }
        return BackupSheetBar(title: ImportSheetText.sheetTitle, leftTitle: ImportSheetText.cancel, isLeftOn: isCancelOn,
                              onLeft: { dismiss() }, actionTitle: ImportSheetText.importAction, actionState: state,
                              onAction: {
                                  if case .open(let content) = phase { doImport(content) }
                              }, sf: sf)
    }

    private func rows(_ phase: Phase) -> [ImportSheetRow] {
        switch phase {
        case .result: return []
        case .waiting: return ImportSheetRows.waiting(hasName: name != nil)
        // «Restore from this backup» c'e' solo sotto I1: chi ripristina da qui aveva quel rifiuto.
        case .restoring: return ImportSheetRows.refused(.importRefused)
        case .refused(let error): return ImportSheetRows.refused(error)
        case .importing(let content), .open(let content):
            return ImportSheetRows.open(content, error: importError, hasName: name != nil)
        }
    }

    @ViewBuilder
    private func view(_ item: ImportSheetRow.Item, _ sf: CGFloat) -> some View {
        switch item {
        case .refusal(let text):
            BackupSheetRefusal(text: text, sf: sf)
        case .restoreButton:
            // A464 (mandato A464, par. 2.1; CD006 _3, I1, 131 A) — dritto alla conferma, col file gia' aperto.
            CardButton(title: CatalogText.restoreFromThisBackup, role: .normal, sf: sf) {
                store.askRestore(manifest: manifest, origin: .importSheet)
            }
            .disabled(restoreSession.isRestoring(manifest))
            .padding(.horizontal, BackupSheetMetrics.side * sf)
        case .problem(let text, let sub, let showsRule):
            BackupSheetLine(systemIcon: ImportResultRow.triangle, text: text, sub: sub, tone: .amber, isIndented: false,
                            showsRule: showsRule, sf: sf)
        case .rule:
            BackupSheetRule(sf: sf)
        case .identity:
            ImportSheetIdentity(name: name, moment: moment,
                                totals: ImportSheetText.totals(songs: manifest.songs.count, shows: manifest.setlists.count),
                                sf: sf)
        case .allHere:
            ImportSheetHeadline(systemIcon: ImportResultHeading.nothingChanged.systemIcon,
                                title: ImportSheetText.alreadyOnThisDevice, tone: .neutral, sf: sf)
        case .allHereLine(let text, let showsRule):
            BackupSheetLine(systemIcon: "equal.circle", text: text, sub: nil, tone: .normal, isIndented: false,
                            showsRule: showsRule, sf: sf)
        case .appSettings:
            BackupSheetToggleCard(title: ImportSheetText.appSettings, detail: nil, isOn: toggle(\.importSettings), sf: sf)
        case .includeAudio:
            BackupSheetToggleCard(title: ImportSheetText.includeAudio, detail: nil, isOn: toggle(\.includeAudio), sf: sf)
        case .note(let text):
            BackupSheetNote(text: text, sf: sf)
        case .header(let title):
            BackupSheetHeader(title: title, sf: sf)
        case .forAll(let kind, let different):
            BackupSheetForAllRow(label: ImportSheetText.forAll, choice: keepOrReplace(different.forAll, sf) { choice in
                touch { $0[keyPath: Self.replaces(kind)] = choice == .replace ? Set(different.cards.map(\.id)) : [] }
            }, sf: sf)
        case .same(let text):
            ImportSheetSameRow(text: text, sf: sf)
        case .all(let kind, let new):
            BackupSheetAllRow(isOn: new.isAllOn, sf: sf) {
                touch {
                    let picks = Self.picks(kind)
                    $0[keyPath: picks] = BackupSongSelection.tappingAll(selected: $0[keyPath: picks],
                                                                        songs: new.cards.map(\.id))
                }
            }
        case .outOfRangeCard(let shown):
            card(shown, .none, sf)
        case .newCard(let kind, let shown):
            card(shown, .circle(isOn: shown.isChosen, onTap: {
                touch {
                    let picks = Self.picks(kind)
                    $0[keyPath: picks] = BackupSongSelection.tappingSong(shown.id, selected: $0[keyPath: picks])
                }
            }), sf)
        case .differentCard(let kind, let shown):
            card(shown, .choice(keepOrReplace(shown.isChosen ? .replace : .keep, sf) { choice in
                touch {
                    if choice == .replace {
                        $0[keyPath: Self.replaces(kind)].insert(shown.id)
                    } else {
                        $0[keyPath: Self.replaces(kind)].remove(shown.id)
                    }
                }
            }), sf)
        }
    }

    private func card(_ shown: ImportSheetContent.Card, _ control: BackupSheetCardControl, _ sf: CGFloat) -> some View {
        BackupSheetCard(name: shown.name, detail: shown.detail, notices: shown.notices.map { notice -> BackupSheetCardNotice in
            switch notice {
            case .whole(let line): return .whole(line)
            case .cut(let name, let tail): return .cut(name: name, tail: tail)
            }
        }, showsTriangle: shown.showsTriangle, control: control, sf: sf)
    }

    private func keepOrReplace(_ selected: ImportSheetChoice?, _ sf: CGFloat,
                               onSelect: @escaping (ImportSheetChoice) -> Void) -> BackupSheetChoice {
        BackupSheetChoice(first: ImportSheetText.keep, second: ImportSheetText.replace,
                          selected: selected.map { $0 == .keep ? .first : .second }, sf: sf) { side in
            onSelect(side == .first ? .keep : .replace)
        }
    }

    // MARK: I tocchi (par. 3.7)

    /// Ogni cambio delle scelte passa di qui; mentre l'import gira niente cambia, nemmeno da VoiceOver.
    private func touch(_ change: (inout ImportSheetChoices) -> Void) {
        guard frozen == nil else { return }
        change(&choices)
    }

    private func toggle(_ path: WritableKeyPath<ImportSheetChoices, Bool>) -> Binding<Bool> {
        Binding(get: { choices[keyPath: path] }, set: { isOn in touch { $0[keyPath: path] = isOn } })
    }

    private static func picks(_ kind: ImportSheetContent.Kind) -> WritableKeyPath<ImportSheetChoices, Set<UUID>> {
        kind == .songs ? \.songIDs : \.setlistIDs
    }

    private static func replaces(_ kind: ImportSheetContent.Kind) -> WritableKeyPath<ImportSheetChoices, Set<UUID>> {
        kind == .songs ? \.replaceSongIDs : \.replaceSetlistIDs
    }

    private func doImport(_ content: ImportSheetContent) {
        guard frozen == nil else { return }
        frozen = content
        importError = nil
        let picked = content.effectiveChoices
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

// MARK: - Il risultato (par. 4.1; CD021 _2 §2, CD013 _3 A3)

/// Niente barra. La testata e le righe scorrono sopra «Close», che sta fermo.
private struct ImportSheetResult: View {
    let summary: ImportResultSummary
    /// Il fondo sicuro del telefono, in punti.
    let bottomInset: CGFloat
    let sf: CGFloat
    let onClose: () -> Void

    var body: some View {
        let heading = summary.heading
        let rows = summary.rows
        VStack(spacing: 0) {
            ImportSheetScroll(sf: sf) {
                VStack(spacing: 0) {
                    ImportSheetHeadline(systemIcon: heading.systemIcon, title: heading.title, tone: heading.tone, sf: sf)
                        .padding(.top, ImportSheetMetrics.aboveResult * sf)
                        .padding(.bottom, ImportSheetMetrics.belowHeadline * sf)
                    ForEach(rows.indices, id: \.self) { index in
                        let row = rows[index]
                        BackupSheetLine(systemIcon: row.systemIcon, text: row.text, sub: row.sub,
                                        tone: row.isAmber ? .amber : .normal, isIndented: row.isIndented,
                                        showsRule: index > 0, sf: sf)
                    }
                }
            }
            CardButton(title: ImportSheetText.close, role: .safe, sf: sf, action: onClose)
                .padding(.horizontal, BackupSheetMetrics.side * sf)
                .padding(.top, BackupSheetSpacing.belowCard * sf)
                .padding(.bottom, closeBottom - bottomInset)
        }
    }

    /// Dal fondo dello schermo: 34, mai sotto il fondo sicuro e mai meno di 16.
    private var closeBottom: CGFloat {
        max(ImportSheetMetrics.closeBottom * sf, bottomInset, ImportSheetMetrics.closeBottomMin)
    }
}
