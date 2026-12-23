import XCTest

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — IL BANCO DELLA GUARDIA DEI DATI DI PROVA (mandato par. 5) ===
// Le lettere nei nomi sono quelle del par. 5. File veri in una cartella temporanea nuova per ogni prova; la memoria e'
// un contenitore di prova (CatalogTestMemory). Ogni attesa ha un tempo massimo (catalogTimed, catalogValue).

final class CatalogGuardTests: XCTestCase {

    // A448 (par. 2.11): la preparazione unica, fuori dal tempo delle prove.
    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    private typealias D = CatalogTestData

    /// Le canzoni e le scalette di prova di una prova: due canzoni e uno show.
    private struct Fake {
        let songs = [CatalogTestData.song("Prova 1"), CatalogTestData.song("Prova 2")]
        let setlists = [CatalogTestData.setlist("Show di prova")]
    }

    private struct Scene {
        let folder: CatalogTestFolder
        let disk: CatalogTestDisk
        let memory: CatalogTestMemory
        let alerts: CatalogAlertQueue
        let log: CatalogTestLog
        let store: CatalogPersistence
    }

    @MainActor
    private func scene(songs: Data? = nil, setlists: Data? = nil, backtracks: Data? = nil) throws -> Scene {
        let folder = try CatalogTestFolder()
        if let songs { try folder.write(.songs, songs) }
        if let setlists { try folder.write(.setlists, setlists) }
        if let backtracks { try folder.write(.backtracks, backtracks) }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let log = CatalogTestLog()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory, alerts: alerts, log: log)
        return Scene(folder: folder, disk: disk, memory: memory, alerts: alerts, log: log, store: store)
    }

    /// Tre file buoni: una canzone, uno show, una base.
    @MainActor
    private func goodScene() throws -> Scene {
        let song = D.song("Alba")
        return try scene(songs: D.bytes(songs: [song]),
                         setlists: D.bytes(setlists: [D.setlist("Show vero", songIDs: [song.id])]),
                         backtracks: D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
    }

    /// La libreria che non si legge: scrittura niente.
    @MainActor
    private func brokenScene() throws -> Scene {
        try scene(songs: D.brokenJSON, setlists: D.bytes(setlists: []))
    }

    @MainActor
    private func load(_ scene: Scene) async {
        await catalogTimed("store.load", nil) { await scene.store.load() }
    }

    @MainActor
    private func loadFake(_ scene: Scene, _ fake: Fake = Fake()) async {
        await catalogTimed("store.loadTestData", ()) {
            await scene.store.loadTestData(songs: fake.songs, setlists: fake.setlists)
        }
    }

    @MainActor
    private func perform(_ scene: Scene, _ change: CatalogChange) async -> CatalogGateResponse {
        await catalogTimed("store.perform", CatalogTestData.timedOut) { await scene.store.perform(change) }
    }

    /// I byte dei tre cataloghi in memoria, nella forma che andrebbe su disco.
    private func memoryBytes(_ contents: CatalogContents) -> [Data] {
        CatalogFile.allCases.map { (try? CatalogDiskIO.encode($0, from: contents)) ?? Data() }
    }

    private func diskBytes(_ folder: CatalogTestFolder) -> [Data?] {
        CatalogFile.allCases.map { folder.bytes($0) }
    }

    @MainActor
    private func rejections(_ log: CatalogTestLog) -> [String] {
        log.events.compactMap { event in
            if case .rejected(let gesture, let reason) = event { return gesture + ":" + reason.rawValue }
            return nil
        }
    }

    @MainActor
    private func saveFailures(_ log: CatalogTestLog) -> [String] {
        log.events.compactMap { event in
            if case .saveFailed(let failure) = event { return failure.file }
            return nil
        }
    }

    /// I dieci metodi del negozio, ognuno col suo nome di gesto e il suo tipo. I due «move» usano in app un metodo di
    /// SwiftUI che in Models non c'e': qui un cambio con lo stesso nome di gesto.
    private func tenChanges() -> [CatalogChange] {
        let applied: @MainActor (inout CatalogContents) -> CatalogChangeVerdict = { contents in
            contents = CatalogContents()
            return .applied
        }
        let songsAndShows = ["addSong", "updateSong", "deleteSong", "moveSongs",
                             "addSetlist", "updateSetlist", "deleteSetlist", "moveSetlists"]
        return songsAndShows.map { CatalogChange(gesture: $0, kind: .songsAndShows, apply: applied) }
            + ["upsertBacktrack", "deleteBacktrack"].map { CatalogChange(gesture: $0, kind: .backtracks, apply: applied) }
    }

    // MARK: a) ogni metodo del cancello e il passo dell'import

    @MainActor
    func testGuardA_OgniModificaRifiutata() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        let filesBefore = diskBytes(scene.folder)
        let namesBefore = scene.folder.names()
        await loadFake(scene)
        XCTAssertTrue(scene.store.testData.isLoaded)
        let memoryBefore = memoryBytes(scene.memory.contents)
        var expected: [String] = []
        for change in tenChanges() {
            let response = await perform(scene, change)
            XCTAssertEqual(response, .rifiutato(.datiDiProva), change.gesture)
            expected.append(change.gesture + ":dati-di-prova")
        }
        let imported = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) {
            await scene.store.performImport(songs: [CatalogTestData.song("Importata")], setlists: [],
                                            incomingBacktracks: [CatalogTestData.analyzedBacktrack("b.mp3")])
        }
        XCTAssertEqual(imported.response, .rifiutato(.datiDiProva))
        XCTAssertEqual(imported.report.backtracksMerged, 0)
        expected.append("import:dati-di-prova")
        XCTAssertEqual(memoryBytes(scene.memory.contents), memoryBefore, "la memoria non cambia")
        XCTAssertEqual(diskBytes(scene.folder), filesBefore, "i tre file hanno i byte di prima")
        XCTAssertEqual(scene.folder.names(), namesBefore, "nessun file in piu'")
        XCTAssertEqual(scene.disk.writes.count, 0)
        XCTAssertEqual(rejections(scene.log), expected, "una riga di registro per rifiuto")
        XCTAssertEqual(saveFailures(scene.log), [])
    }

    /// Le basi in memoria restano quelle vere; la scrittura permessa non cambia; la riga di registro coi numeri.
    @MainActor
    func testGuardA2_CheCosaCambiaCaricando() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        let backtracks = scene.memory.contents.backtracks
        let fake = Fake()
        await loadFake(scene, fake)
        XCTAssertEqual(scene.memory.contents.songs.map(\.id), fake.songs.map(\.id))
        XCTAssertEqual(scene.memory.contents.setlists.map(\.id), fake.setlists.map(\.id))
        XCTAssertEqual(scene.memory.contents.backtracks, backtracks)
        XCTAssertEqual(scene.store.writeMode, .tutto)
        guard case .testDataLoaded(let songs, let setlists)? = scene.log.events.last else {
            return XCTFail("la riga di registro dei dati di prova")
        }
        XCTAssertEqual(songs, 2)
        XCTAssertEqual(setlists, 1)
    }

    // MARK: b) l'ordine dei motivi

    @MainActor
    func testGuardB_DatiDiProvaPrimaDiLibreriaNonCaricata() async throws {
        let scene = try brokenScene()
        defer { scene.folder.remove() }
        await load(scene)
        XCTAssertEqual(scene.store.writeMode, .niente)
        await loadFake(scene)
        let response = await perform(scene, D.addSong(D.song("Nuova")))
        XCTAssertEqual(response, .rifiutato(.datiDiProva))
        let missing = await perform(scene, D.missing(.canzoneAssente))
        XCTAssertEqual(missing, .rifiutato(.datiDiProva))
    }

    @MainActor
    func testGuardB2_DatiDiProvaPrimaDiBasiNonCaricate() async throws {
        // A464 (mandato A464, par. 2.3): «senza-basi» nasce ora solo da una lettura di backtracks.json che fallisce; un
        // JSON rotto si mette da parte da solo. Prima: «backtracks: D.brokenJSON».
        let scene = try self.scene(songs: D.bytes(songs: [D.song("Alba")]), setlists: D.bytes(setlists: []),
                              backtracks: D.bytes(backtracks: []))
        defer { scene.folder.remove() }
        scene.disk.setReadFails([CatalogFile.backtracks.rawValue])
        await load(scene)
        XCTAssertEqual(scene.store.writeMode, .senzaBasi)
        await loadFake(scene)
        let response = await perform(scene, D.addBacktrack(D.analyzedBacktrack("b.mp3")))
        XCTAssertEqual(response, .rifiutato(.datiDiProva))
    }

    // MARK: c) il salvataggio in fila

    @MainActor
    func testGuardC_IlSalvataggioInFilaFinisceCoiDatiVeri() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        let fake = Fake()
        let first = D.song("Vera prima")
        let second = D.song("Vera seconda")
        let gate = scene.disk.armWriteGate("il salvataggio della modifica vera")
        let firstTask = Task { await scene.store.perform(CatalogTestData.addSong(first)) }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        let fakeTask = Task { await scene.store.loadTestData(songs: fake.songs, setlists: fake.setlists) }
        await catalogLetRun()
        XCTAssertFalse(scene.store.testData.isLoaded, "i dati di prova aspettano il salvataggio in fila")
        XCTAssertTrue(scene.memory.contents.songs.contains { $0.id == first.id })
        let secondTask = Task { await scene.store.perform(CatalogTestData.addSong(second)) }
        await catalogLetRun()
        XCTAssertTrue(scene.memory.contents.songs.contains { $0.id == second.id },
                      "una modifica vera entrata mentre aspettano passa")
        gate.release()
        let firstResponse = await catalogValue(of: firstTask, "prima modifica")
        let secondResponse = await catalogValue(of: secondTask, "seconda modifica")
        _ = await catalogValue(of: fakeTask, "i dati di prova")
        XCTAssertEqual(firstResponse, .salvato)
        XCTAssertEqual(secondResponse, .salvato)
        XCTAssertTrue(scene.store.testData.isLoaded)
        let saved = scene.folder.decodedSongs()?.map(\.name) ?? []
        XCTAssertEqual(saved, ["Alba", "Vera prima", "Vera seconda"], "su disco le modifiche vere, nessuna di prova")
        XCTAssertEqual(scene.memory.contents.songs.map(\.id), fake.songs.map(\.id))
        XCTAssertEqual(saveFailures(scene.log), [], "la seconda linea non scatta mai")
        for write in scene.disk.writes where write.file == CatalogFile.songs.rawValue {
            let names = (try? CatalogTestData.decoder().decode([Song].self, from: write.data))?.map(\.name) ?? []
            XCTAssertFalse(names.contains("Prova 1") || names.contains("Prova 2"), "nessuna scrittura porta dati di prova")
        }
    }

    /// Caricati prima della fine del caricamento: aspettano, e i dati messi da parte sono quelli del disco.
    @MainActor
    func testGuardC2_AspettanoIlCaricamento() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        let gate = scene.disk.armReadGate("la lettura del caricamento")
        let loadTask = Task { await scene.store.load() }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        let fake = Fake()
        let fakeTask = Task { await scene.store.loadTestData(songs: fake.songs, setlists: fake.setlists) }
        await catalogLetRun()
        XCTAssertFalse(scene.store.testData.isLoaded)
        gate.release()
        _ = await catalogValue(of: loadTask, "il caricamento")
        _ = await catalogValue(of: fakeTask, "i dati di prova")
        XCTAssertEqual(scene.store.testData.setAside?.songs.map(\.name), ["Alba"])
        XCTAssertEqual(scene.memory.contents.songs.map(\.id), fake.songs.map(\.id))
    }

    // MARK: d) «Back to my data»

    @MainActor
    func testGuardD_TornaTuttoComEra() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        let before = memoryBytes(scene.memory.contents)
        let filesBefore = diskBytes(scene.folder)
        await loadFake(scene)
        XCTAssertNotEqual(memoryBytes(scene.memory.contents), before)
        scene.store.returnToRealData()
        XCTAssertFalse(scene.store.testData.isLoaded)
        XCTAssertEqual(memoryBytes(scene.memory.contents), before)
        XCTAssertEqual(diskBytes(scene.folder), filesBefore)
        XCTAssertEqual(scene.disk.reads(.songs), 1, "il disco non si rilegge")
        XCTAssertEqual(scene.disk.writes.count, 0)
        XCTAssertEqual(scene.alerts.items.map(\.kind), [], "con la scrittura tutto nessun avviso")
        guard case .realDataBack(let songs, let setlists, let backtracks)? = scene.log.events.last else {
            return XCTFail("la riga di registro del ritorno")
        }
        XCTAssertEqual([songs, setlists, backtracks], [1, 1, 1])
        let events = scene.log.events.count
        scene.store.returnToRealData()
        XCTAssertEqual(scene.log.events.count, events, "senza dati di prova non fa niente")
        let response = await perform(scene, D.addSong(D.song("Dopo")))
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(scene.folder.decodedSongs()?.map(\.name), ["Alba", "Dopo"])
    }

    /// «Alba» modificata e non salvata (S1): dati di prova, ritorno, «Alba» e' quella modificata e si salva alla modifica
    /// dopo.
    @MainActor
    func testGuardD2_LaModificaNonSalvataTorna() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        guard var alba = scene.memory.contents.songs.first else { return XCTFail("Alba") }
        alba.name = "Alba modificata"
        let changed = alba
        scene.disk.setReplaceFails([CatalogFile.songs.rawValue])
        let response = await perform(scene, CatalogChange(gesture: "updateSong", kind: .songsAndShows) { contents in
            contents.songs[0] = changed
            return .applied
        })
        guard case .nonSalvato = response else { return XCTFail("atteso non-salvato, ricevuto \(response)") }
        let before = memoryBytes(scene.memory.contents)
        await loadFake(scene)
        scene.store.returnToRealData()
        XCTAssertEqual(memoryBytes(scene.memory.contents), before)
        XCTAssertEqual(scene.memory.contents.songs.map(\.name), ["Alba modificata"])
        XCTAssertEqual(scene.folder.decodedSongs()?.map(\.name), ["Alba"], "su disco c'e' ancora quella di prima")
        scene.disk.setReplaceFails([])
        let after = await perform(scene, D.addSong(D.song("Dopo")))
        XCTAssertEqual(after, .salvato)
        XCTAssertEqual(scene.folder.decodedSongs()?.map(\.name), ["Alba modificata", "Dopo"])
    }

    // MARK: e) dati di prova due volte

    @MainActor
    func testGuardE_DueVoltePoiITornanoIDatiVeri() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        let before = memoryBytes(scene.memory.contents)
        await loadFake(scene)
        let second = [D.song("Altra prova")]
        await catalogTimed("store.loadTestData", ()) {
            await scene.store.loadTestData(songs: second, setlists: [])
        }
        XCTAssertEqual(scene.memory.contents.songs.map(\.id), second.map(\.id))
        XCTAssertEqual(scene.memory.contents.setlists.count, 0)
        scene.store.returnToRealData()
        XCTAssertEqual(memoryBytes(scene.memory.contents), before, "tornano i dati veri, non i primi di prova")
    }

    // MARK: f) la scrittura niente e il nuovo tentativo

    @MainActor
    func testGuardF_IlTentativoAspettaIlRitorno() async throws {
        let scene = try brokenScene()
        defer { scene.folder.remove() }
        await load(scene)
        guard let first = scene.alerts.visible else { return XCTFail("L1 a schermo") }
        scene.alerts.confirm(first.id)
        let fake = Fake()
        await loadFake(scene, fake)
        scene.store.sceneEnteredBackground()
        scene.store.sceneBecameActive()
        await catalogLetRun()
        XCTAssertEqual(scene.store.completedCycles, 1, "nessun nuovo tentativo")
        XCTAssertFalse(scene.store.isCycleRunning)
        XCTAssertTrue(scene.store.isRetryWaitingForRealData)
        XCTAssertFalse(scene.store.isActiveRemembered)
        XCTAssertFalse(scene.alerts.isLoadBusy, "la fila non e' ferma")
        XCTAssertEqual(scene.memory.contents.songs.map(\.id), fake.songs.map(\.id))
        let response = await perform(scene, D.addSong(D.song("Nuova")))
        XCTAssertEqual(response, .rifiutato(.datiDiProva))
        XCTAssertEqual(scene.alerts.visible?.kind, .testData, "4.2 va a schermo anche col tentativo ricordato")
        guard let shown = scene.alerts.visible else { return }
        scene.store.returnToRealData()
        scene.alerts.confirm(shown.id)
        XCTAssertEqual(scene.alerts.items.map(\.kind), [.l1])
        XCTAssertTrue(scene.store.isCycleRunning, "il tentativo ricordato parte")
        XCTAssertNil(scene.alerts.visible, "L1 aspetta la fine del tentativo")
        XCTAssertFalse(scene.store.isRetryWaitingForRealData)
        XCTAssertTrue(scene.memory.contents.songs.isEmpty)
        await catalogTimed("store.waitUntilReady", ()) { await scene.store.waitUntilReady() }
        XCTAssertEqual(scene.store.completedCycles, 2)
        XCTAssertEqual(scene.alerts.visible?.kind, .l1)
        XCTAssertEqual(scene.alerts.items.count, 1)
    }

    /// Il tentativo al ritorno trova i file buoni: i dati entrano e L1 sparisce senza comparire.
    @MainActor
    func testGuardF2_IlTentativoAlRitornoRiesce() async throws {
        let scene = try brokenScene()
        defer { scene.folder.remove() }
        await load(scene)
        guard let first = scene.alerts.visible else { return XCTFail("L1 a schermo") }
        scene.alerts.confirm(first.id)
        await loadFake(scene)
        scene.store.sceneEnteredBackground()
        scene.store.sceneBecameActive()
        try scene.folder.write(.songs, D.bytes(songs: [D.song("Ritrovata")]))
        scene.store.returnToRealData()
        XCTAssertEqual(scene.alerts.items.map(\.kind), [.l1])
        XCTAssertNil(scene.alerts.visible)
        await catalogTimed("store.waitUntilReady", ()) { await scene.store.waitUntilReady() }
        XCTAssertEqual(scene.store.writeMode, .tutto)
        XCTAssertEqual(scene.alerts.items.map(\.kind), [])
        XCTAssertEqual(scene.memory.contents.songs.map(\.name), ["Ritrovata"])
    }

    /// Senza un tentativo ricordato L1 va in fila subito, una volta sola.
    @MainActor
    func testGuardF3_SenzaTentativoL1SubitoEUnaVolta() async throws {
        let scene = try brokenScene()
        defer { scene.folder.remove() }
        await load(scene)
        guard let first = scene.alerts.visible else { return XCTFail("L1 a schermo") }
        await loadFake(scene)
        scene.store.returnToRealData()
        XCTAssertEqual(scene.alerts.items.map(\.id), [first.id], "L1 gia' in fila: nessun altro")
        scene.alerts.confirm(first.id)
        await loadFake(scene)
        scene.store.returnToRealData()
        XCTAssertEqual(scene.alerts.visible?.kind, .l1, "subito a schermo")
        XCTAssertEqual(scene.alerts.items.count, 1)
        XCTAssertEqual(scene.store.completedCycles, 1)
    }

    /// Con senza-basi il ritorno non mette niente in fila.
    @MainActor
    func testGuardF4_SenzaBasiNienteDiNuovo() async throws {
        // A464 (par. 2.3): «senza-basi» da una lettura che fallisce. Prima: «backtracks: D.brokenJSON».
        let scene = try self.scene(songs: D.bytes(songs: [D.song("Alba")]), setlists: D.bytes(setlists: []),
                              backtracks: D.bytes(backtracks: []))
        defer { scene.folder.remove() }
        scene.disk.setReadFails([CatalogFile.backtracks.rawValue])
        await load(scene)
        guard let first = scene.alerts.visible else { return XCTFail("L2 a schermo") }
        XCTAssertEqual(first.kind, .l2)
        scene.alerts.confirm(first.id)
        await loadFake(scene)
        scene.store.returnToRealData()
        XCTAssertEqual(scene.alerts.items.map(\.kind), [])
        XCTAssertEqual(scene.memory.contents.songs.map(\.name), ["Alba"])
    }

    // MARK: g) import ed export

    @MainActor
    func testGuardG_ImportEdExport() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        await loadFake(scene)
        let refusal = await catalogTimed("store.importRefusal", nil) { await scene.store.importRefusal() }
        XCTAssertEqual(refusal, .datiDiProva)
        let permission = await catalogTimed("store.exportPermission", CatalogExportPermission.full) {
            await scene.store.exportPermission()
        }
        XCTAssertEqual(permission, .refusedTestData)
        XCTAssertEqual(rejections(scene.log), ["import:dati-di-prova", "export:dati-di-prova"])
        scene.store.returnToRealData()
        let refusalAfter = await catalogTimed("store.importRefusal", CatalogRejection.datiDiProva) {
            await scene.store.importRefusal()
        }
        XCTAssertNil(refusalAfter)
        let permissionAfter = await catalogTimed("store.exportPermission", CatalogExportPermission.refused) {
            await scene.store.exportPermission()
        }
        XCTAssertEqual(permissionAfter, .full)
    }

    @MainActor
    func testGuardG2_DatiDiProvaPrimaDeglAltriMotivi() async throws {
        let scene = try brokenScene()
        defer { scene.folder.remove() }
        await load(scene)
        await loadFake(scene)
        let refusal = await catalogTimed("store.importRefusal", nil) { await scene.store.importRefusal() }
        XCTAssertEqual(refusal, .datiDiProva)
        let permission = await catalogTimed("store.exportPermission", CatalogExportPermission.full) {
            await scene.store.exportPermission()
        }
        XCTAssertEqual(permission, .refusedTestData)
        scene.store.returnToRealData()
        let refusalAfter = await catalogTimed("store.importRefusal", nil) { await scene.store.importRefusal() }
        XCTAssertEqual(refusalAfter, .libreriaNonCaricata)
        let permissionAfter = await catalogTimed("store.exportPermission", CatalogExportPermission.full) {
            await scene.store.exportPermission()
        }
        XCTAssertEqual(permissionAfter, .refused)
    }

    /// Ogni motivo ha il suo errore, e ogni rifiuto dell'import tiene «Import» spento.
    func testGuardG3_IlMotivoDentroLErrore() {
        XCTAssertEqual(CatalogAccessError.importRefusal(.datiDiProva), .importRefusedTestData)
        XCTAssertEqual(CatalogAccessError.importRefusal(.basiNonCaricate), .importRefusedBacktracks)
        XCTAssertEqual(CatalogAccessError.importRefusal(.libreriaNonCaricata), .importRefused)
        XCTAssertEqual(CatalogAccessError.exportRefusal(.refusedTestData), .exportRefusedTestData)
        XCTAssertEqual(CatalogAccessError.exportRefusal(.refused), .exportRefused)
        XCTAssertNil(CatalogAccessError.exportRefusal(.full))
        XCTAssertNil(CatalogAccessError.exportRefusal(.withoutBacktrackAnalysis))
        for error: CatalogAccessError in [.importRefused, .importRefusedBacktracks, .importRefusedTestData] {
            XCTAssertTrue(error.isImportRefusal)
        }
        XCTAssertFalse(CatalogAccessError.exportRefused.isImportRefusal)
        XCTAssertFalse(CatalogAccessError.exportRefusedTestData.isImportRefusal)
    }

    /// Par. 2.10, la parte del banco: dopo il ritorno uno show di prova ancora aperto nel dettaglio non trova piu' le sue
    /// canzoni (tutte mancanti, nessuna riga), e niente si scrive.
    @MainActor
    func testGuardK_LoShowDiProvaDopoIlRitorno() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        let filesBefore = diskBytes(scene.folder)
        let fake = Fake()
        await loadFake(scene, fake)
        let songIDs = fake.songs.map(\.id)
        XCTAssertEqual(ShowResolution.resolve(songIDs: songIDs, catalog: scene.memory.contents.songs).missingIDs, [])
        scene.store.returnToRealData()
        let resolved = ShowResolution.resolve(songIDs: songIDs, catalog: scene.memory.contents.songs)
        XCTAssertTrue(resolved.songs.isEmpty)
        XCTAssertEqual(resolved.missingIDs, songIDs)
        XCTAssertTrue(ShowResolution.detailRows(songIDs: songIDs, catalog: scene.memory.contents.songs).isEmpty)
        XCTAssertEqual(ShowResolution.unavailableCount(songIDs: songIDs, catalog: scene.memory.contents.songs), 2)
        XCTAssertEqual(diskBytes(scene.folder), filesBefore)
    }

    // MARK: h) la scelta degli avvisi

    func testGuardH_LaScelta() {
        XCTAssertEqual(CatalogAlertChoice.forGate(.rifiutato(.datiDiProva), origin: .screen), .testData)
        XCTAssertNil(CatalogAlertChoice.forGate(.rifiutato(.datiDiProva), origin: .importStep))
    }

    @MainActor
    func testGuardH2_IlRitornoToglieI42NonAScermo() {
        let shown = CatalogAlertQueue()
        shown.receive(.rifiutato(.datiDiProva), origin: .screen)
        shown.receive(.rifiutato(.canzoneAssente), origin: .screen)
        shown.receive(.rifiutato(.datiDiProva), origin: .screen)
        XCTAssertEqual(shown.items.map(\.kind), [.testData, .r2, .testData])
        let first = shown.visible
        XCTAssertEqual(first?.kind, .testData)
        shown.receiveReturnToRealData(mode: .tutto)
        XCTAssertEqual(shown.items.map(\.kind), [.testData, .r2], "quello a schermo resta")
        XCTAssertEqual(shown.visible?.id, first?.id)

        let hidden = CatalogAlertQueue()
        hidden.setInQLive(true)
        hidden.receive(.rifiutato(.datiDiProva), origin: .screen)
        hidden.receiveReturnToRealData(mode: .tutto)
        XCTAssertEqual(hidden.items.map(\.kind), [], "quello mai mostrato esce")

        let library = CatalogAlertQueue()
        library.receiveLoad(mode: .niente, isRetry: false)
        library.receive(.rifiutato(.datiDiProva), origin: .screen)
        library.receiveReturnToRealData(mode: .niente)
        XCTAssertEqual(library.items.map(\.kind), [.l1], "L1 gia' in fila: nessun altro")
    }

    /// Le modifiche rifiutate dalle schermate mettono 4.2 in fila; il passo dell'import no.
    @MainActor
    func testGuardH3_AttraversoLaClasse() async throws {
        let scene = try goodScene()
        defer { scene.folder.remove() }
        await load(scene)
        await loadFake(scene)
        _ = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) {
            await scene.store.performImport(songs: [CatalogTestData.song("Importata")], setlists: [],
                                            incomingBacktracks: [])
        }
        XCTAssertEqual(scene.alerts.items.map(\.kind), [])
        _ = await perform(scene, D.addSong(D.song("Nuova")))
        _ = await perform(scene, D.addSong(D.song("Nuova")))
        XCTAssertEqual(scene.alerts.items.map(\.kind), [.testData], "due di fila: uno solo")
    }

    // MARK: i) i testi, i tasti, le icone

    func testGuardI_TestiDegliAvvisi() {
        let expected: [(CatalogAlertKind, String, String, String, [String])] = [
            // A464 (mandato A464, par. 2.1): L1 porta le sue tre strade. Prima: ["OK safe"].
            (.l1, "Library not loaded", "Your songs and shows can't be read. Q-BEATS won't change them.",
             "exclamationmark.triangle #f5b820",
             ["Restore from backup normal", "Start new library normal", "Not now safe"]),
            (.l2, "Backing track data not loaded", "Songs and shows are saved as usual. Import is off until it loads.",
             "exclamationmark.triangle #f5b820", ["OK safe"]),
            (.r1, "Not saved", "Library not loaded.", "nosign #ff8a80", ["OK safe"]),
            (.r2, "Not saved", "This song is no longer in your library.", "nosign #ff8a80", ["OK safe"]),
            (.s1, "Not saved yet", "Saved with your next change. Lost if Q-BEATS closes first.",
             "exclamationmark.triangle #f5b820", ["OK safe"]),
            (.testData, "Not saved", "Test data is loaded.", "nosign #ff8a80", ["Back to my data normal", "OK safe"]),
        ]
        for (kind, title, message, icon, buttons) in expected {
            let card = kind.card
            XCTAssertEqual(Array(card.title.utf8), Array(title.utf8), kind.rawValue)
            XCTAssertEqual(Array((card.message ?? "").utf8), Array(message.utf8), kind.rawValue)
            XCTAssertEqual(card.icon.systemName + " " + card.icon.colorHex, icon, kind.rawValue)
            XCTAssertEqual(card.buttons.map { $0.title + " " + $0.role.rawValue }, buttons, kind.rawValue)
            XCTAssertEqual(card.buttons.last?.role, .safe, "quello sicuro in fondo")
            XCTAssertEqual(card.buttons.count, kind.actions.count)
        }
        XCTAssertEqual(CatalogAlertKind.testData.actions, [.backToMyData, .ok])
    }

    func testGuardI2_TestiDelleRigheEDellaStriscia() {
        let rows: [(String?, String)] = [
            (CatalogAccessError.importRefused.errorDescription,
             "Nothing imported: library not loaded. Your backup is unchanged."),
            (CatalogAccessError.importRefusedBacktracks.errorDescription,
             "Nothing imported: backing track data not loaded. Your backup is unchanged."),
            (CatalogAccessError.importRefusedTestData.errorDescription, "Nothing imported: test data is loaded."),
            (CatalogText.importNotSaved, "Not saved yet. Saved with your next change. Lost if Q-BEATS closes first."),
            (CatalogAccessError.exportRefused.errorDescription, "Backup not made: library not loaded."),
            (CatalogAccessError.exportRefusedTestData.errorDescription, "Backup not made: test data is loaded."),
            (TestDataStripText.label, "Test data \u{00B7} not saved"),
            (TestDataStripText.backButton, "Back to my data"),
            (TestDataStripText.iconName, "testtube.2"),
        ]
        for (text, expected) in rows {
            XCTAssertEqual(Array((text ?? "").utf8), Array(expected.utf8))
        }
    }

    // Che i nomi delle icone esistano nel set di iOS l'ha detto testGuardI3 (`UIImage(systemName:)`) sul simulatore della
    // CI, verde nelle run 921 t2 e 922; tolta perche' la prima richiesta di un'icona li' ha preso fino a 87,8 s (run 922).

    // MARK: j) la striscia

    func testGuardJ_LaStriscia() {
        for place in TestDataStripPlace.allCases {
            XCTAssertFalse(TestDataStripRule.isShown(hasTestData: false, on: place), place.rawValue)
            XCTAssertEqual(TestDataStripRule.isShown(hasTestData: true, on: place), place != .player, place.rawValue)
        }
        XCTAssertFalse(TestDataStripRule.isShown(hasTestData: true, on: .player), "nel player niente (137 B)")
        XCTAssertEqual(TestDataStripPlace.allCases.count, 7)
    }
}
