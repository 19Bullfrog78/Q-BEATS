import XCTest

// === A475 · FASE 1, MANDATO 6, PARTE C, PEZZO D2 (28/12/2026) — LO STATO DEL FOGLIO DELL'IMPORT: IL BANCO ===
// Mandato A475, par. 2.2 e 2.6. Ogni combinazione dei tre valori; il confronto uno per uno con
// `CatalogPersistence.importRefusal`, su un negozio di prova coi file veri; i testi della barra e delle levette.
final class ImportSheetGateA475Tests: XCTestCase {

    private typealias D = CatalogTestData

    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    func testOgniCombinazione() {
        let modes: [CatalogWriteMode?] = [nil, .niente, .senzaBasi, .tutto]
        for isLoadBusy in [false, true] {
            for mode in modes {
                XCTAssertEqual(ImportSheetGate.state(hasTestData: true, writeMode: mode, isLoadBusy: isLoadBusy),
                               .refused(.importRefusedTestData), "i dati di prova subito, senza aspettare")
            }
        }
        func state(_ mode: CatalogWriteMode?, busy: Bool = false) -> ImportSheetGate {
            ImportSheetGate.state(hasTestData: false, writeMode: mode, isLoadBusy: busy)
        }
        XCTAssertEqual(modes.map { state($0) },
                       [.waiting, .refused(.importRefused), .refused(.importRefusedBacktracks), .open])
        XCTAssertEqual(modes.map { state($0, busy: true) }, [.waiting, .waiting, .waiting, .waiting], "in corso: attesa")
    }

    func testINomiNelRegistro() {
        let states: [ImportSheetGate] = [.waiting, .open, .refused(.importRefused), .refused(.importRefusedBacktracks),
                                         .refused(.importRefusedTestData)]
        XCTAssertEqual(states.map(\.logLabel), ["attesa", "aperto", "rifiuto-I1", "rifiuto-I3", "rifiuto-4.2"])
    }

    /// Le tre scritture, coi dati di prova e senza: lo stato del foglio e' il motivo di `importRefusal`. I valori arrivano
    /// al foglio come nell'app: la scrittura da `stateChanged` (`QBeatsStore.catalogWriteMode`), «in corso» dalla fila.
    @MainActor
    func testGliStessiMotiviDiImportRefusal() async throws {
        let cases: [(CatalogWriteMode, CatalogAccessError?)] = [(.tutto, nil), (.niente, .importRefused),
                                                                (.senzaBasi, .importRefusedBacktracks)]
        for (mode, expected) in cases {
            let folder = try CatalogTestFolder()
            defer { folder.remove() }
            try folder.write(.songs, mode == .niente ? D.brokenJSON : D.bytes(songs: [D.song("Alba")]))
            try folder.write(.setlists, D.bytes(setlists: []))
            try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
            let disk = CatalogTestDisk()
            if mode == .senzaBasi { disk.setReadFails([CatalogFile.backtracks.rawValue]) }
            let memory = CatalogTestMemory()
            let alerts = CatalogAlertQueue()
            let told = CatalogTestBox<CatalogWriteMode>()
            let store = CatalogPersistence(folderProvider: { folder.data }, io: disk.io, memory: memory.access,
                                           alerts: alerts, diskPriority: .userInitiated, log: { _ in },
                                           stateChanged: { told.value = $0 })
            @MainActor func gate() -> ImportSheetGate {
                ImportSheetGate.state(hasTestData: store.testData.isLoaded, writeMode: told.value,
                                      isLoadBusy: alerts.isLoadBusy)
            }
            @MainActor func refusal() async -> CatalogAccessError? {
                let reason = await catalogTimed("store.importRefusal", nil) { await store.importRefusal() }
                return reason.map { CatalogAccessError.importRefusal($0) }
            }
            XCTAssertEqual(gate(), .waiting, "\(mode): prima del caricamento")
            await catalogTimed("store.load", nil) { await store.load() }
            XCTAssertEqual(told.value, mode)
            let plain = await refusal()
            XCTAssertEqual(plain, expected, "\(mode)")
            XCTAssertEqual(gate(), plain.map { .refused($0) } ?? .open, "\(mode)")

            await catalogTimed("store.loadTestData", ()) { await store.loadTestData(songs: [D.song("Prova")], setlists: []) }
            let withTestData = await refusal()
            XCTAssertEqual(withTestData, .importRefusedTestData, "\(mode), dati di prova")
            XCTAssertEqual(gate(), .refused(.importRefusedTestData), "\(mode), dati di prova")

            // «Back to my data» col foglio aperto: torna lo stato di prima.
            store.returnToRealData()
            let after = await refusal()
            XCTAssertEqual(after, expected, "\(mode), tornati i dati veri")
            XCTAssertEqual(gate(), after.map { .refused($0) } ?? .open, "\(mode), tornati i dati veri")
        }
    }

    func testITestiDellaBarraEDelleLevette() {
        XCTAssertEqual([ImportSheetText.sheetTitle, ImportSheetText.cancel, ImportSheetText.importAction,
                        ImportSheetText.close, ImportSheetText.appSettings, ImportSheetText.includeAudio,
                        ImportSheetText.exportedOn],
                       ["Import backup", "Cancel", "Import", "Close", "App settings", "Include audio", "Exported on"])
        XCTAssertEqual(ImportSheetText.appSettingsNote,
                       "Volumes, click mute, reminders. On: the backup's replace yours. Off: yours stay.")
    }
}
