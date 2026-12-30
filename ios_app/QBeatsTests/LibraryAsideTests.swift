import XCTest

// === A464 · FASE 1, MANDATO 6, PARTE B (15/12/2026) — IL BANCO DEL MANDATO A464 (par. 4, a-g) ===
// File veri in una cartella temporanea nuova per ogni prova (CatalogTestFolder), tolta alla fine. Gli spostamenti che
// falliscono a comando passano da un `LibraryFileSystem` di prova; i salvataggi che falliscono da un `CatalogDiskIO` col
// `writeTemporary` che lancia. Il punto g (l'export con «Include audio») non e' nel banco: l'export sta in
// QBeatsBackupManager.swift, fuori da Models (letto, non provato).

/// Un registro con lucchetto: le chiusure del disco girano anche fuori dal filo principale.
final class LibraryAsideRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var _events: [String] = []

    func add(_ event: String) {
        lock.lock(); defer { lock.unlock() }
        _events.append(event)
    }

    var events: [String] {
        lock.lock(); defer { lock.unlock() }
        return _events
    }
}

final class LibraryAsideTests: XCTestCase {

    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    private typealias D = CatalogTestData

    /// Il disco delle messe da parte, vero, con lo spostamento di `failingName` che fallisce a comando.
    private func failingFiles(_ failingName: String) -> LibraryFileSystem {
        var fs = LibraryFileSystem.live
        let live = LibraryFileSystem.live
        fs.moveItem = { from, to in
            if from.lastPathComponent == failingName {
                throw NSError(domain: "QBeatsTests.move", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: "spostamento fallito a comando"])
            }
            try live.moveItem(from, to)
        }
        return fs
    }

    private func asideFolders(_ folder: CatalogTestFolder) -> [String] {
        let parent = folder.data.appendingPathComponent(LibraryAsideRule.parentFolderName, isDirectory: true)
        return ((try? FileManager.default.contentsOfDirectory(atPath: parent.path)) ?? []).sorted()
    }

    private func asideContents(_ folder: CatalogTestFolder, _ name: String) -> [String] {
        let url = folder.data.appendingPathComponent(LibraryAsideRule.parentFolderName, isDirectory: true)
            .appendingPathComponent(name, isDirectory: true)
        return ((try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? []).sorted()
    }

    /// songs.json illeggibile e setlists.json buono: la scrittura «niente», L1.
    private func brokenLibrary(withBases: Bool) throws -> CatalogTestFolder {
        let folder = try CatalogTestFolder()
        try folder.write(.songs, D.brokenJSON)
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Sagra")]))
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        if withBases {
            let bases = folder.data.appendingPathComponent(LibraryAsideRule.backtracksFolderName, isDirectory: true)
            try FileManager.default.createDirectory(at: bases, withIntermediateDirectories: true)
            try Data("audio".utf8).write(to: bases.appendingPathComponent("a.mp3"))
        }
        return folder
    }

    // MARK: a) 2.1 e 2.2 — la messa da parte, le due strade, i tasti

    func testA1_CheCosaSiSpostaENellOrdine() {
        let all = Set(["songs.json", "setlists.json", "backtracks.json", "Backtracks", "altro.txt"])
        XCTAssertEqual(LibraryAsideRule.items(present: all, files: CatalogFile.allCases, includeBacktracksFolder: true),
                       ["songs.json", "setlists.json", "backtracks.json", "Backtracks"])
        XCTAssertEqual(LibraryAsideRule.items(present: ["setlists.json"], files: CatalogFile.allCases,
                                              includeBacktracksFolder: true), ["setlists.json"])
        XCTAssertEqual(LibraryAsideRule.items(present: ["songs.json", "setlists.json"], files: CatalogFile.allCases,
                                              includeBacktracksFolder: true), ["songs.json", "setlists.json"])
        XCTAssertEqual(LibraryAsideRule.items(present: all, files: [.backtracks], includeBacktracksFolder: false),
                       ["backtracks.json"])
    }

    func testA2_IlNomeDellaCartellaConIlNumero() {
        XCTAssertEqual(LibraryAsideRule.folderName(stamp: "20261215-101500Z", existing: []), "20261215-101500Z")
        XCTAssertEqual(LibraryAsideRule.folderName(stamp: "20261215-101500Z", existing: ["20261215-101500Z"]),
                       "20261215-101500Z-2")
        XCTAssertEqual(LibraryAsideRule.folderName(stamp: "20261215-101500Z",
                                                   existing: ["20261215-101500Z", "20261215-101500Z-2"]),
                       "20261215-101500Z-3")
    }

    func testA3_MessaDaParteDiTreFileEDelleBasi() throws {
        let folder = try brokenLibrary(withBases: true)
        defer { folder.remove() }
        let items = ["songs.json", "setlists.json", "backtracks.json", "Backtracks"]
        let first = LibraryAside.perform(base: folder.data, items: items, stamp: "20261215-101500Z", fs: .live)
        guard case .done(let created, let moves) = first else { return XCTFail("attesa fatta, ricevuta \(first)") }
        XCTAssertEqual(created?.lastPathComponent, "20261215-101500Z")
        XCTAssertEqual(moves.map(\.name), items)
        XCTAssertEqual(folder.names(), [LibraryAsideRule.parentFolderName], "nella cartella dei dati resta MessiDaParte")
        XCTAssertEqual(asideContents(folder, "20261215-101500Z"), ["Backtracks", "backtracks.json", "setlists.json",
                                                                   "songs.json"])
        // Una seconda messa da parte con la stessa data: «-2».
        try folder.write(.songs, D.bytes(songs: []))
        let second = LibraryAside.perform(base: folder.data, items: ["songs.json"], stamp: "20261215-101500Z", fs: .live)
        XCTAssertTrue(second.isDone)
        XCTAssertEqual(asideFolders(folder), ["20261215-101500Z", "20261215-101500Z-2"])
    }

    func testA4_UnoSpostamentoCheFallisceRimetteGliAltri() throws {
        let folder = try brokenLibrary(withBases: true)
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let outcome = LibraryAside.perform(base: folder.data,
                                           items: ["songs.json", "setlists.json", "backtracks.json", "Backtracks"],
                                           stamp: "20261215-101500Z", fs: failingFiles("backtracks.json"))
        guard case .failed(let step, _, let undone, let notUndone) = outcome else {
            return XCTFail("attesa non riuscita, ricevuta \(outcome)")
        }
        XCTAssertEqual(step, "backtracks.json")
        XCTAssertEqual(undone, ["setlists.json", "songs.json"], "all'indietro")
        XCTAssertEqual(notUndone, [])
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "i file sono al loro posto, uguali")
        XCTAssertTrue(FileManager.default.fileExists(
            atPath: folder.data.appendingPathComponent("Backtracks/a.mp3").path))
        XCTAssertEqual(asideContents(folder, "20261215-101500Z"), [], "la cartella resta, vuota: mai tolta")
    }

    @MainActor
    func testA5_RipristinoTuttoEMemoriaDelBackup() async throws {
        let folder = try brokenLibrary(withBases: true)
        defer { folder.remove() }
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .niente)
        let start = await catalogTimed("store.beginRestore", LibraryRoadStart.notNeeded) { await store.beginRestore() }
        XCTAssertEqual(start, .ready)
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertTrue(memory.contents.songs.isEmpty && memory.contents.setlists.isEmpty)
        XCTAssertEqual(folder.names(), [LibraryAsideRule.parentFolderName], "i tre file e le basi sono da parte")
        // Il passo dell'import di oggi (le canzoni ammesse dal piano dell'import, BackupImportPlan, gia' nel banco).
        let restored = D.song("Dal backup")
        let outcome = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) {
            await store.performImport(songs: [restored], setlists: [D.setlist("Show", songIDs: [restored.id])],
                                      incomingBacktracks: [])
        }
        XCTAssertEqual(outcome.response, .salvato)
        XCTAssertEqual(memory.contents.songs.map(\.id), [restored.id])
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), [restored.id])
        XCTAssertEqual(alerts.items.map(\.kind), [.l1], "l'L1 a schermo resta fino al suo tasto")
    }

    @MainActor
    func testA6_ConIDatiDiProvaLeStradeSonoRifiutatePrimaDiSpostare() async throws {
        let folder = try brokenLibrary(withBases: false)
        defer { folder.remove() }
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        await store.loadTestData(songs: [D.song("Prova")], setlists: [])
        let names = folder.names()
        let restore = await catalogTimed("store.beginRestore", LibraryRoadStart.notNeeded) { await store.beginRestore() }
        XCTAssertEqual(restore, .refused(.datiDiProva))
        let newLibrary = await catalogTimed("store.startNewLibrary", LibraryNewOutcome.notNeeded) {
            await store.startNewLibrary()
        }
        XCTAssertEqual(newLibrary, .refused(.datiDiProva))
        XCTAssertEqual(folder.names(), names, "nessun file spostato")
        XCTAssertTrue(alerts.items.contains { $0.kind == .testData }, "4.2")
    }

    @MainActor
    func testA7_LibreriaNuovaRiuscita() async throws {
        let folder = try brokenLibrary(withBases: true)
        defer { folder.remove() }
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, alerts: CatalogAlertQueue())
        await catalogTimed("store.load", nil) { await store.load() }
        let outcome = await catalogTimed("store.startNewLibrary", LibraryNewOutcome.notNeeded) {
            await store.startNewLibrary()
        }
        XCTAssertEqual(outcome, .done)
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(folder.decodedSongs()?.count, 0)
        XCTAssertEqual(folder.decodedSetlists()?.count, 0)
        XCTAssertEqual(folder.decodedBacktracks()?.count, 0)
        let aside = asideFolders(folder)
        XCTAssertEqual(aside.count, 1)
        XCTAssertEqual(asideContents(folder, aside.first ?? "-"),
                       ["Backtracks", "backtracks.json", "setlists.json", "songs.json"])
        XCTAssertEqual(folder.temporaryFiles(), [])
    }

    @MainActor
    func testA8_LibreriaNuovaCheNonSiSalvaTornaComEra() async throws {
        let folder = try brokenLibrary(withBases: true)
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        var io = CatalogDiskIO.live
        io.writeTemporary = { _, _ in
            throw NSError(domain: "QBeatsTests.temporaneo", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "temporaneo fallito a comando"])
        }
        let store = makeCatalogPersistence(folder: folder.data, io: io, memory: CatalogTestMemory(),
                                           alerts: CatalogAlertQueue())
        await catalogTimed("store.load", nil) { await store.load() }
        let outcome = await catalogTimed("store.startNewLibrary", LibraryNewOutcome.notNeeded) {
            await store.startNewLibrary()
        }
        XCTAssertEqual(outcome, .failed(complete: true))
        XCTAssertEqual(store.writeMode, .niente)
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "tutto torna com'era")
        XCTAssertTrue(FileManager.default.fileExists(
            atPath: folder.data.appendingPathComponent("Backtracks/a.mp3").path))
        XCTAssertEqual(folder.temporaryFiles(), [])
    }

    @MainActor
    func testA9_RipristinoConLaMessaDaParteCheFallisce() async throws {
        let folder = try brokenLibrary(withBases: false)
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: CatalogAlertQueue(),
                                           files: failingFiles("setlists.json"))
        await catalogTimed("store.load", nil) { await store.load() }
        let start = await catalogTimed("store.beginRestore", LibraryRoadStart.notNeeded) { await store.beginRestore() }
        guard case .asideFailed = start else { return XCTFail("attesa la messa da parte non riuscita, ricevuto \(start)") }
        XCTAssertEqual(store.writeMode, .niente, "niente e' cambiato")
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    @MainActor
    func testA10_ConLaLibreriaCheSiLeggeNienteDaMettereDaParte() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Una")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let names = folder.names()
        let start = await catalogTimed("store.beginRestore", LibraryRoadStart.ready) { await store.beginRestore() }
        XCTAssertEqual(start, .notNeeded)
        XCTAssertEqual(folder.names(), names, "niente si sposta")
        XCTAssertFalse(folder.names().contains(LibraryAsideRule.parentFolderName))
    }

    func testA11_ITastiNellOrdineGiusto() {
        func titles(_ card: AlertCardContent) -> [String] { card.buttons.map { $0.title + " " + $0.role.rawValue } }
        XCTAssertEqual(titles(CatalogAlertKind.l1.card),
                       ["Restore from backup normal", "Start new library normal", "Not now safe"])
        // ⚠️ CORRETTO A474 (28/12/2026; mandato A474, par. 2.4) — la conferma dice anche il giorno e l'ora
        // del backup, e il nome se c'e'; prima il messaggio era la sola riga dei conti.
        let moment = BackupMoment(date: Date(timeIntervalSince1970: 1_797_331_325), timeZone: TimeZone(secondsFromGMT: 0)!)
        let prompt = LibraryRestorePrompt(id: UUID(), name: nil, moment: moment, songs: 48, shows: 6)
        let restore = CatalogAlertItem(id: UUID(), kind: .restoreConfirm, restore: prompt)
        XCTAssertEqual(restore.card.title, "Restore this backup?")
        XCTAssertEqual(restore.card.message,
                       "15 Dec 2026 \u{00B7} 10:42:05\n48 songs, 6 shows. Your unreadable library is set aside, not deleted.")
        XCTAssertEqual(titles(restore.card), ["Restore normal", "Cancel safe"])
        XCTAssertEqual(restore.card.icon, .restore)
        XCTAssertEqual(CatalogText.restoreConfirmMessage(songs: 1, shows: 1),
                       "1 song, 1 show. Your unreadable library is set aside, not deleted.")
        let newLibrary = CatalogAlertKind.newLibraryConfirm.card
        XCTAssertEqual(newLibrary.title, "Start a new library?")
        XCTAssertEqual(newLibrary.message, "It starts empty. Your unreadable library is set aside, not deleted.")
        XCTAssertEqual(titles(newLibrary), ["Start new library normal", "Cancel safe"])
        XCTAssertEqual(newLibrary.icon, .newLibrary)
        let ready = CatalogAlertKind.newLibraryReady.card
        XCTAssertEqual(ready.title, "New library ready")
        XCTAssertNil(ready.message, "senza messaggio")
        XCTAssertEqual(titles(ready), ["OK safe"])
        XCTAssertEqual(ready.icon, .done)
        for kind in [CatalogAlertKind.restoreFailed, .newLibraryFailed] {
            XCTAssertEqual(kind.card.message, "Nothing changed. Try again.")
            XCTAssertEqual(kind.card.icon, .refused)
            XCTAssertEqual(titles(kind.card), ["OK safe"])
        }
        XCTAssertEqual(CatalogAlertKind.restoreFailed.title, "Couldn't restore")
        XCTAssertEqual(CatalogAlertKind.newLibraryFailed.title, "Couldn't start a new library")
        for kind in [CatalogAlertKind.restoreConfirm, .restoreFailed, .newLibraryConfirm, .newLibraryReady,
                     .newLibraryFailed] {
            XCTAssertTrue(kind.isImmediate, kind.rawValue)
        }
        XCTAssertEqual(AlertCardIcon.restore.systemName + " " + AlertCardIcon.restore.colorHex,
                       "clock.arrow.circlepath #dbffffff")
        XCTAssertEqual(AlertCardIcon.newLibrary.systemName + " " + AlertCardIcon.newLibrary.colorHex,
                       "plus.circle #dbffffff")
        XCTAssertEqual(AlertCardIcon.done.systemName + " " + AlertCardIcon.done.colorHex,
                       "checkmark.circle.fill #28cd41")
        XCTAssertEqual(CatalogText.restoreFromThisBackup, "Restore from this backup")
        XCTAssertEqual(CatalogText.libraryRestoredTitle, "Library restored")
        XCTAssertEqual(CatalogText.fixItInQStage, "Fix it in Q-Stage. Or just start the metronome below.")
        XCTAssertEqual(CatalogText.exportWithoutBacktrackData, "This backup leaves out the backing track data.")
    }

    @MainActor
    func testA12_LaConfermaDelRipristinoASchermoSubito() {
        let alerts = CatalogAlertQueue()
        alerts.setImportSheetOpen(true)
        let moment = BackupMoment(date: Date(timeIntervalSince1970: 1_797_331_325), timeZone: TimeZone(secondsFromGMT: 0)!)
        alerts.showRestoreConfirm(LibraryRestorePrompt(id: UUID(), name: nil, moment: moment, songs: 2, shows: 1))
        XCTAssertEqual(alerts.visible?.kind, .restoreConfirm, "anche col foglio dell'import aperto")
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertNil(alerts.visible)
    }

    // MARK: b) 2.3 — backtracks.json che non si legge

    @MainActor
    private func checkBacktracksSetAside(_ bytes: Data, expected: CatalogFileStatus) async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Alba")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, bytes)
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, alerts: alerts)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.backtracks, expected)
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(alerts.items.map(\.kind), [], "nessun L2")
        XCTAssertEqual(memory.contents.songs.map(\.name), ["Alba"])
        XCTAssertTrue(memory.contents.backtracks.isEmpty)
        XCTAssertNil(folder.bytes(.backtracks), "messo da parte")
        let aside = asideFolders(folder)
        XCTAssertEqual(aside.count, 1)
        XCTAssertEqual(asideContents(folder, aside.first ?? "-"), ["backtracks.json"])
        // Il salvataggio dopo scrive di nuovo backtracks.json, con le analisi vuote.
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) {
            await store.perform(D.addSong(D.song("Nuova")))
        }
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(folder.decodedBacktracks()?.count, 0)
    }

    @MainActor
    func testB1_BasiVuoteMesseDaParte() async throws {
        try await checkBacktracksSetAside(Data(), expected: .illeggibile(.vuoto))
    }

    @MainActor
    func testB2_BasiRotteMesseDaParte() async throws {
        try await checkBacktracksSetAside(D.brokenJSON, expected: .illeggibile(.decodifica))
    }

    @MainActor
    func testB3_LetturaCheFallisceRestaSenzaBasiEL2() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Alba")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        let disk = CatalogTestDisk()
        disk.setReadFails([CatalogFile.backtracks.rawValue])
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory(), alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .senzaBasi)
        XCTAssertEqual(alerts.items.map(\.kind), [.l2])
        XCTAssertNotNil(folder.bytes(.backtracks), "non si tocca")
        XCTAssertEqual(asideFolders(folder), [])
    }

    func testB4_LaRegolaDellaMessaDaParte() {
        let letto = CatalogFileStatus.letto
        XCTAssertTrue(CatalogBacktracksAsideRule.setsAside(songs: letto, setlists: letto, backtracks: .illeggibile(.vuoto)))
        XCTAssertTrue(CatalogBacktracksAsideRule.setsAside(songs: letto, setlists: letto,
                                                           backtracks: .illeggibile(.decodifica)))
        XCTAssertFalse(CatalogBacktracksAsideRule.setsAside(songs: letto, setlists: letto,
                                                            backtracks: .illeggibile(.lettura)))
        XCTAssertFalse(CatalogBacktracksAsideRule.setsAside(songs: letto, setlists: letto,
                                                            backtracks: .illeggibile(.coordinatore)))
        XCTAssertFalse(CatalogBacktracksAsideRule.setsAside(songs: .illeggibile(.decodifica), setlists: letto,
                                                            backtracks: .illeggibile(.decodifica)),
                       "con la scrittura «niente» backtracks.json non si tocca da solo")
    }

    // MARK: c) 2.5 — la fila e la rilettura di backtracks.json

    @MainActor
    func testC1_R1EL1NonASchermoEsconoQuelloASchermoResta() {
        let shown = CatalogAlertQueue()
        shown.receiveLoad(mode: .niente, isRetry: false)
        shown.receive(.rifiutato(.libreriaNonCaricata), origin: .screen)
        XCTAssertEqual(shown.items.map(\.kind), [.l1, .r1])
        XCTAssertEqual(shown.visible?.kind, .l1)
        shown.receiveLoad(mode: .tutto, isRetry: true)
        XCTAssertEqual(shown.items.map(\.kind), [.l1], "R1 esce, l'L1 a schermo resta")

        let hidden = CatalogAlertQueue()
        hidden.setImportSheetOpen(true)
        hidden.receiveLoad(mode: .niente, isRetry: false)
        hidden.receive(.rifiutato(.libreriaNonCaricata), origin: .screen)
        hidden.receiveLibraryBack()
        XCTAssertEqual(hidden.items.map(\.kind), [], "non a schermo: escono tutti e due")

        let l2 = CatalogAlertQueue()
        l2.setImportSheetOpen(true)
        l2.receiveLoad(mode: .senzaBasi, isRetry: false)
        l2.receiveBacktracksBack()
        XCTAssertEqual(l2.items.map(\.kind), [], "L2 non a schermo esce")
    }

    @MainActor
    func testC2_RiletturaCheLegge() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Alba")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        let disk = CatalogTestDisk()
        disk.setReadFails([CatalogFile.backtracks.rawValue])
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory, alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .senzaBasi)
        guard let l2 = alerts.visible else { return XCTFail("L2 a schermo") }
        alerts.confirm(l2.id)
        disk.setReadFails([])
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await waitForBacktracksRereads(store, 1)
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(memory.contents.backtracks.map(\.filename), ["a.mp3"])
        XCTAssertEqual(memory.contents.songs.map(\.name), ["Alba"], "canzoni e show non si toccano")
        XCTAssertEqual(disk.reads(.songs), 1)
        XCTAssertEqual(alerts.items.map(\.kind), [])
        XCTAssertEqual(store.completedCycles, 1, "non e' un nuovo giro")
    }

    @MainActor
    func testC3_RiletturaIlleggibileMessaDaParte() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Alba")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        let disk = CatalogTestDisk()
        disk.setReadFails([CatalogFile.backtracks.rawValue])
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory, alerts: CatalogAlertQueue())
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .senzaBasi)
        try folder.write(.backtracks, D.brokenJSON)
        disk.setReadFails([])
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await waitForBacktracksRereads(store, 1)
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertTrue(memory.contents.backtracks.isEmpty)
        XCTAssertNil(folder.bytes(.backtracks), "messo da parte")
        XCTAssertEqual(asideFolders(folder).count, 1)
    }

    // MARK: d) 2.6 — i salvataggi e i temporanei

    func testD1_TuttiITemporaneiPrimaDeiReplace() throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let recorder = LibraryAsideRecorder()
        var io = CatalogDiskIO.live
        let live = CatalogDiskIO.live
        io.writeTemporary = { data, temporary in
            recorder.add("temporaneo " + temporary.lastPathComponent.components(separatedBy: ".json.").first!)
            try live.writeTemporary(data, temporary)
        }
        io.writeFile = { data, destination, temporary, removable, replace in
            recorder.add("replace " + destination.lastPathComponent)
            return live.writeFile(data, destination, temporary, removable, replace)
        }
        let outcome = CatalogDiskIO.writeAll(CatalogContents(songs: [D.song("Una")]), mode: .tutto, base: folder.data,
                                             removableIfGone: Set(CatalogFile.allCases), io: io)
        XCTAssertNil(outcome.failure)
        XCTAssertEqual(recorder.events, ["temporaneo .songs", "temporaneo .setlists", "temporaneo .backtracks",
                                         "replace songs.json", "replace setlists.json", "replace backtracks.json"])
        XCTAssertEqual(folder.temporaryFiles(), [])
        XCTAssertEqual(folder.decodedSongs()?.map(\.name), ["Una"])
    }

    func testD2_UnTemporaneoCheFallisceNonToccaLeDestinazioni() throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Prima")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, D.bytes(backtracks: []))
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        var io = CatalogDiskIO.live
        let live = CatalogDiskIO.live
        io.writeTemporary = { data, temporary in
            if temporary.lastPathComponent.hasPrefix(".setlists.json.") {
                throw NSError(domain: "QBeatsTests.temporaneo", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: "temporaneo fallito a comando"])
            }
            try live.writeTemporary(data, temporary)
        }
        let outcome = CatalogDiskIO.writeAll(CatalogContents(songs: [D.song("Dopo")]), mode: .tutto, base: folder.data,
                                             removableIfGone: [], io: io)
        XCTAssertEqual(outcome.written, [])
        XCTAssertEqual(outcome.failure?.file, "setlists.json")
        XCTAssertTrue(outcome.failure?.error.hasPrefix("temporaneo non scritto: ") ?? false)
        XCTAssertNil(outcome.failure?.temporaryLeft)
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "nessuna destinazione toccata")
        XCTAssertEqual(folder.temporaryFiles(), [], "i temporanei gia' scritti si tolgono")
    }

    func testD3_LaRegolaDeiTemporaneiRimasti() {
        let id = "0E4F4B9A-7C1D-4E1B-9B0A-3C5D6E7F8A90"
        XCTAssertEqual(CatalogTemporaryRule.name(for: .songs, id: UUID(uuidString: id)!), ".songs.json.\(id).tmp")
        XCTAssertEqual(CatalogTemporaryRule.form(of: ".songs.json.\(id).tmp"), .new(.songs))
        XCTAssertEqual(CatalogTemporaryRule.form(of: ".\(id).tmp"), .old)
        XCTAssertNil(CatalogTemporaryRule.form(of: "songs.json"))
        XCTAssertNil(CatalogTemporaryRule.form(of: ".altro.json.\(id).tmp"))
        XCTAssertNil(CatalogTemporaryRule.form(of: ".\(id).base.wav.import.tmp"))
        let decisions = CatalogTemporaryRule.decide(names: [
            "setlists.json", ".songs.json.\(id).tmp", ".setlists.json.\(id).tmp", ".\(id).tmp",
            ".songs.json.FFFFFFFF-7C1D-4E1B-9B0A-3C5D6E7F8A90.tmp", "MessiDaParte",
        ])
        XCTAssertEqual(decisions.map { $0.name }, [
            ".\(id).tmp", ".setlists.json.\(id).tmp", ".songs.json.\(id).tmp",
            ".songs.json.FFFFFFFF-7C1D-4E1B-9B0A-3C5D6E7F8A90.tmp",
        ])
        XCTAssertEqual(decisions.map { $0.action }, [.setAside, .setAside, .takesPlace(.songs), .setAside],
                       "forma vecchia da parte; destinazione presente da parte; assente: al suo posto, il primo")
    }

    @MainActor
    func testD4_IlTemporaneoRimastoTornaAlSuoPostoSenzaL1() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let song = D.song("Salvata nel temporaneo")
        try folder.write(.setlists, D.bytes(setlists: []))
        try D.bytes(songs: [song]).write(to: folder.data.appendingPathComponent(CatalogTemporaryRule.name(for: .songs)))
        try Data("vecchio".utf8).write(to: folder.data.appendingPathComponent(".\(UUID().uuidString).tmp"))
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(alerts.items.map(\.kind), [], "nessun L1")
        XCTAssertEqual(memory.contents.songs.map(\.id), [song.id])
        XCTAssertEqual(folder.temporaryFiles(), [])
        let aside = asideFolders(folder)
        XCTAssertEqual(aside.count, 1, "il temporaneo vecchio e' messo da parte")
        XCTAssertEqual(asideContents(folder, aside.first ?? "-").count, 1)
    }

    // MARK: e) 2.8 — il nome del backup

    func testE_IlNomeDelBackupConLOra() {
        let date = Date(timeIntervalSince1970: 1_797_331_325)   // 2026-12-15 10:42:05 UTC
        XCTAssertEqual(BackupFileName.make(date: date, timeZone: TimeZone(secondsFromGMT: 3600)!),
                       "QBeats_2026-12-15_11-42-05.qbeats")
        XCTAssertEqual(BackupFileName.make(date: date, timeZone: TimeZone(secondsFromGMT: 0)!),
                       "QBeats_2026-12-15_10-42-05.qbeats")
    }

    // MARK: f) 2.10 — le impostazioni salvate controllate alla lettura

    final class Defaults: SavedStateStore {
        var values: [String: Data] = [:]
        func savedData(forKey key: String) -> Data? { values[key] }
        func setSavedData(_ data: Data, forKey key: String) { values[key] = data }
        func removeSavedData(forKey key: String) { values[key] = nil }
    }

    private func settingsBytes(beatVolume: Double) -> Data {
        Data("{\"beatVolume\": \(beatVolume)}".utf8)
    }

    func testF_UnVolumeFuoriMisuraVaComeUnSalvataggioIlleggibile() {
        for value in [-0.1, 1.1, 1e300] {
            let store = Defaults()
            store.values[SavedStateRecovery.settingsKey] = settingsBytes(beatVolume: value)
            let notice = StartupResetNotice()
            let settings = SavedStateRecovery.loadSettings(from: store, at: Date(), notice: notice)
            XCTAssertEqual(settings.beatVolume, AppSettings().beatVolume, "\(value): di fabbrica")
            XCTAssertTrue(notice.takeReset().settings, "\(value): 6.6")
            XCTAssertNil(store.values[SavedStateRecovery.settingsKey], "\(value): messo da parte")
            XCTAssertEqual(store.values.keys.filter { $0.contains(SavedStateRecovery.asideMarker) }.count, 1)
            XCTAssertTrue(notice.takeLogLines().contains { $0.hasPrefix("impostazioni fuori misura campo:beatVolume") })
        }
        for value in [0.0, 1.0] {
            let store = Defaults()
            store.values[SavedStateRecovery.settingsKey] = settingsBytes(beatVolume: value)
            let notice = StartupResetNotice()
            let settings = SavedStateRecovery.loadSettings(from: store, at: Date(), notice: notice)
            XCTAssertEqual(settings.beatVolume, value, "\(value): letto")
            XCTAssertFalse(notice.takeReset().settings)
        }
    }

    // MARK: Il banco del Debug (par. 2.9)

    func testBanco_ImpostazioniFuoriMisuraELaListaDeiByte() {
        let store = Defaults()
        _ = SavedStateTestBench.perform(.setAside, in: store)
        XCTAssertTrue(SavedStateTestBench.perform(.outOfRangeSettings, in: store).done)
        guard case .unreadable = SavedStateRecovery.readSettings(store.values[SavedStateRecovery.settingsKey]) else {
            return XCTFail("fuori misura: non si legge")
        }
        let key = SavedStateRecovery.settingsKey + SavedStateRecovery.asideMarker + "20261215-101500Z"
        store.values[key] = Data("1234567".utf8)
        store.values["altra"] = Data("x".utf8)
        XCTAssertEqual(SavedStateTestBench.asideLines(keys: Array(store.values.keys)) { store.values[$0] },
                       ["\(key) · 7 B · 20261215-101500Z"])
    }

    func testBanco_TemporaneoRimastoELaCartellaDelleBasi() throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Una")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, D.bytes(backtracks: []))
        let bases = folder.data.appendingPathComponent("Backtracks", isDirectory: true)
        try FileManager.default.createDirectory(at: bases, withIntermediateDirectories: true)
        try Data("audio".utf8).write(to: bases.appendingPathComponent("a.mp3"))
        let messi = folder.data.appendingPathComponent("MessiDaParte", isDirectory: true)
        try FileManager.default.createDirectory(at: messi.appendingPathComponent("prima"),
                                                withIntermediateDirectories: true)
        let songs = folder.bytes(.songs)
        XCTAssertTrue(CatalogTestBench.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        // 2e
        let broken = CatalogTestBench.breakFile(.leftoverTemporary, dataFolder: folder.data)
        XCTAssertTrue(broken.done, broken.text)
        XCTAssertNil(folder.bytes(.songs))
        XCTAssertEqual(folder.temporaryFiles().count, 1)
        // Le basi e MessiDaParte cambiano dopo «1».
        try Data("altro".utf8).write(to: bases.appendingPathComponent("b.mp3"))
        try FileManager.default.createDirectory(at: messi.appendingPathComponent("dopo"),
                                                withIntermediateDirectories: true)
        let restored = CatalogTestBench.restore(dataFolder: folder.data)
        XCTAssertTrue(restored.done, restored.text)
        XCTAssertTrue(restored.text.contains("Stato uguale a quello registrato a «1»: si"))
        XCTAssertEqual(folder.bytes(.songs), songs)
        XCTAssertEqual(((try? FileManager.default.contentsOfDirectory(atPath: bases.path)) ?? []).sorted(), ["a.mp3"])
        XCTAssertEqual(asideFolders(folder), ["prima"], "tolta solo quella nata dopo «1»")
        // Il temporaneo del 2e non e' un file del catalogo: resta finche' la riapertura non lo rimette (par. 2.6).
        XCTAssertEqual(folder.temporaryFiles().count, 1)
    }
}
