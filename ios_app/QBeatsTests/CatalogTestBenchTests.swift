#if DEBUG
import XCTest

// === A443 SEGUITO-1 — IL BANCO DELLO STRUMENTO DI PROVA DEI FILE DEL CATALOGO (mandato par. 4) ===
// In una cartella temporanea per prova (CatalogTestFolder), mai la cartella dei dati vera. Dopo ogni rottura i file
// passano dal codice vero di A443 (CatalogDiskIO.readCycle e CatalogLoadDecision.decide). Prove sincrone.

final class CatalogTestBenchTests: XCTestCase {

    // A448, commit 0: la misura dei tempi (CatalogTiming).
    override func setUp() {
        super.setUp()
        CatalogTiming.shared.begin(name)
    }

    override func tearDown() {
        CatalogTiming.shared.end()
        super.tearDown()
    }

    private typealias D = CatalogTestData
    private typealias B = CatalogTestBench

    private func folderWithTwoFiles() throws -> CatalogTestFolder {
        let folder = try CatalogTestFolder()
        try folder.write(.songs, D.bytes(songs: [D.song("Una"), D.song("Due")]))
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Show")]))
        return folder
    }

    private func plan(_ folder: CatalogTestFolder) -> CatalogLoadPlan {
        let snapshot = CatalogDiskIO.readCycle(base: folder.data, io: .live)
        return CatalogLoadDecision.decide(songs: snapshot.songs.status, setlists: snapshot.setlists.status,
                                          backtracks: snapshot.backtracks.status)
    }

    private func copyBytes(_ folder: CatalogTestFolder) -> [String: Data] {
        let copy = B.copyFolder(folder.data)
        var out: [String: Data] = [:]
        for name in (try? FileManager.default.contentsOfDirectory(atPath: copy.path)) ?? [] {
            out[name] = try? Data(contentsOf: copy.appendingPathComponent(name))
        }
        return out
    }

    // MARK: METTI DA PARTE

    func testMettiDaParte_CopiaUgualeEAssenti() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        let outcome = B.setAside(dataFolder: folder.data, writeMode: .tutto)
        XCTAssertTrue(outcome.done, outcome.text)
        let copy = copyBytes(folder)
        XCTAssertEqual(copy["songs.json"], folder.bytes(.songs))
        XCTAssertEqual(copy["setlists.json"], folder.bytes(.setlists))
        XCTAssertNil(copy["backtracks.json"])
        XCTAssertEqual(copy["assenti.txt"], Data("backtracks.json\n".utf8))
        XCTAssertTrue(B.snapshot(dataFolder: folder.data).equalsCopy)
        XCTAssertEqual(plan(folder).mode, .tutto, "la sottocartella non cambia la lettura")
    }

    func testMettiDaParte_TuttiPresentiAssentiVuoto() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        XCTAssertEqual(copyBytes(folder)["assenti.txt"], Data())
    }

    func testMettiDaParte_RifiutoSeLaCopiaCeGia() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        let before = copyBytes(folder)
        try folder.write(.songs, D.bytes(songs: [D.song("Cambiata")]))
        let again = B.setAside(dataFolder: folder.data, writeMode: .tutto)
        XCTAssertFalse(again.done)
        XCTAssertEqual(copyBytes(folder), before, "la copia non cambia")
    }

    func testMettiDaParte_RifiutoConNienteESenzaBasi() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        for mode: CatalogWriteMode in [.niente, .senzaBasi] {
            let outcome = B.setAside(dataFolder: folder.data, writeMode: mode)
            XCTAssertFalse(outcome.done, mode.rawValue)
            XCTAssertFalse(FileManager.default.fileExists(atPath: B.copyFolder(folder.data).path),
                           "nessuna copia creata con \(mode.rawValue)")
        }
    }

    // MARK: ROMPI e RIMETTI

    private func checkBreakAndRestore(_ kind: CatalogTestBenchCase, expect: (CatalogLoadPlan) -> Void) throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        let broken = B.breakFile(kind, dataFolder: folder.data)
        XCTAssertTrue(broken.done, broken.text)
        XCTAssertTrue(broken.text.hasSuffix(B.afterBreakHint))
        expect(plan(folder))
        XCTAssertFalse(B.snapshot(dataFolder: folder.data).equalsCopy)
        let restored = B.restore(dataFolder: folder.data)
        XCTAssertTrue(restored.done, restored.text)
        XCTAssertTrue(restored.text.hasSuffix(B.afterRestoreHint))
        XCTAssertTrue(B.snapshot(dataFolder: folder.data).equalsCopy, "file uguali alla copia, assenza compresa")
        XCTAssertNil(folder.bytes(.backtracks), "backtracks.json, assente nella copia, non c'e'")
        XCTAssertEqual(plan(folder).mode, .tutto)
        XCTAssertNotNil(B.readCopy(folder.data), "la copia resta")
    }

    func testRompi2a_SongsVuoto() throws {
        try checkBreakAndRestore(.songsEmpty) { plan in
            XCTAssertEqual(plan.songs, .illeggibile(.vuoto))
            XCTAssertEqual(plan.mode, .niente)
        }
    }

    func testRompi2b_SongsRotto() throws {
        try checkBreakAndRestore(.songsBroken) { plan in
            XCTAssertEqual(plan.songs, .illeggibile(.decodifica))
            XCTAssertEqual(plan.mode, .niente)
        }
    }

    func testRompi2c_SetlistsTolto() throws {
        try checkBreakAndRestore(.setlistsRemoved) { plan in
            XCTAssertEqual(plan.setlists, .illeggibile(.mancante))
            XCTAssertEqual(plan.mode, .niente)
        }
    }

    func testRompi2d_BasiRotte() throws {
        try checkBreakAndRestore(.backtracksBroken) { plan in
            XCTAssertEqual(plan.backtracks, .illeggibile(.decodifica))
            XCTAssertEqual(plan.mode, .senzaBasi)
        }
    }

    func testRompi_RifiutoSenzaCopia() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        for kind in CatalogTestBenchCase.allCases {
            XCTAssertFalse(B.breakFile(kind, dataFolder: folder.data).done, kind.rawValue)
        }
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    func testRompi_RifiutoConIFileDiversiDallaCopia() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        try folder.write(.songs, D.bytes(songs: [D.song("Cambiata")]))
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        for kind in CatalogTestBenchCase.allCases {
            XCTAssertFalse(B.breakFile(kind, dataFolder: folder.data).done, kind.rawValue)
        }
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    func testRompi2d_RifiutoSenzaSetlists() throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Una")]))
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        XCTAssertFalse(B.breakFile(.backtracksBroken, dataFolder: folder.data).done)
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    func testRompi2c_RifiutoSenzaSongs() throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Show")]))
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        XCTAssertFalse(B.breakFile(.setlistsRemoved, dataFolder: folder.data).done)
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    func testRimetti_RifiutoSenzaCopia() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        XCTAssertFalse(B.restore(dataFolder: folder.data).done)
    }

    // MARK: TOGLI LA COPIA

    func testTogliLaCopia_RifiutoConIFileDiversiERiuscitaConIFileUguali() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        XCTAssertTrue(B.breakFile(.songsBroken, dataFolder: folder.data).done)
        XCTAssertFalse(B.removeCopy(dataFolder: folder.data).done)
        XCTAssertNotNil(B.readCopy(folder.data))
        XCTAssertTrue(B.restore(dataFolder: folder.data).done)
        XCTAssertTrue(B.removeCopy(dataFolder: folder.data).done)
        XCTAssertFalse(FileManager.default.fileExists(atPath: B.copyFolder(folder.data).path))
    }

    // MARK: STATO e tasti

    func testStato_RigheETasti() throws {
        let folder = try folderWithTwoFiles()
        defer { folder.remove() }
        let before = B.snapshot(dataFolder: folder.data)
        let text = B.statusText(before)
        XCTAssertTrue(text.contains("backtracks.json: assente"))
        XCTAssertTrue(text.contains("copia: nessuna copia"))
        let songs = folder.bytes(.songs) ?? Data()
        XCTAssertEqual(B.shortHash(songs).count, 12)
        XCTAssertTrue(text.contains("songs.json: \(songs.count) B · sha256 \(B.shortHash(songs))"))
        let off = B.availability(before, writeMode: .tutto)
        XCTAssertTrue(off.setAside)
        XCTAssertFalse(off.restore || off.removeCopy || (off.breaks[.songsEmpty] ?? true))
        XCTAssertEqual(B.availability(nil, writeMode: .tutto), .allOff, "prima del caricamento ogni tasto e' spento")
        XCTAssertFalse(B.availability(before, writeMode: .senzaBasi).setAside)
        XCTAssertTrue(B.setAside(dataFolder: folder.data, writeMode: .tutto).done)
        let after = B.snapshot(dataFolder: folder.data)
        XCTAssertTrue(B.statusText(after).contains("uguale ai file di adesso: si"))
        let on = B.availability(after, writeMode: .tutto)
        XCTAssertFalse(on.setAside)
        XCTAssertTrue(on.restore && on.removeCopy && (on.breaks[.backtracksBroken] ?? false))
    }
}
#endif
