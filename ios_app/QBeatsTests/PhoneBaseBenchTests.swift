import XCTest

// === A462 SEGUITO-1 (14/12/2026) — IL BANCO «BASI SUL TELEFONO» (mandato A462 SEGUITO-1, par. 3) ===
// La logica pura di Models/PhoneBaseBench.swift: il confronto fra le canzoni del catalogo e i file della cartella delle
// basi, il testo a schermo, le righe di registro, la lettura di una cartella vera (temporanea). La sezione del Debug e le
// righe di registro dell'import non sono nel banco (compila solo Models).

final class PhoneBaseBenchTests: XCTestCase {

    private let buona = PhoneBaseSong(name: "Base buona", filename: "prova_a462_base.wav")
    private let buonaFile = PhoneBaseFile(name: "prova_a462_base.wav", bytes: 48044)

    private func song(_ name: String, base: String?) -> Song {
        Song(id: UUID(), name: name, sections: [], countIn: 0, backtrackFilename: base)
    }

    private func temporaryFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("phone_base_bench_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        return folder
    }

    func testOnlySongsWithABaseNameAreListedInCatalogOrder() {
        let songs = PhoneBaseBench.songs([song("Uno", base: "b.wav"), song("Due", base: nil), song("Tre", base: "a.wav")])
        XCTAssertEqual(songs, [PhoneBaseSong(name: "Uno", filename: "b.wav"), PhoneBaseSong(name: "Tre", filename: "a.wav")])
    }

    func testSongWithItsFile() {
        let report = PhoneBaseBench.report(folder: .files([buonaFile]), songs: [buona])
        XCTAssertEqual(report.rows, [PhoneBaseRow(song: buona, file: buonaFile)])
        XCTAssertEqual(report.missing, [])
        XCTAssertEqual(report.orphans, [])
        XCTAssertEqual(PhoneBaseBench.statusText(report), """
            cartella delle basi: c'e', file: 1
            Base buona: prova_a462_base.wav · c'e', 48044 byte
            canzoni con la base: 1 · file presenti: 1 · mancanti: 0 · orfani: 0
            """)
        XCTAssertEqual(PhoneBaseBench.logLines(report),
                       ["[Q-BEATS][PROVA-A462] basi cartella:si file:1 canzoni-con-base:1 mancanti:0 orfani:0"])
    }

    func testSongWithoutItsFileAndAnOrphan() {
        let altra = PhoneBaseFile(name: "altra.wav", bytes: 12)
        let report = PhoneBaseBench.report(folder: .files([altra]), songs: [buona])
        XCTAssertEqual(report.missing, [PhoneBaseRow(song: buona, file: nil)])
        XCTAssertEqual(report.orphans, [altra])
        XCTAssertEqual(report.presentFileCount, 0)
        XCTAssertEqual(PhoneBaseBench.statusText(report), """
            cartella delle basi: c'e', file: 1
            Base buona: prova_a462_base.wav · MANCA
            orfano (nessuna canzone lo nomina): altra.wav · 12 byte
            canzoni con la base: 1 · file presenti: 0 · mancanti: 1 · orfani: 1
            """)
        XCTAssertEqual(PhoneBaseBench.logLines(report), [
            "[Q-BEATS][PROVA-A462] basi cartella:si file:1 canzoni-con-base:1 mancanti:1 orfani:1",
            "[Q-BEATS][PROVA-A462] base mancante canzone:Base buona file:prova_a462_base.wav",
            "[Q-BEATS][PROVA-A462] base orfana file:altra.wav byte:12",
        ])
    }

    /// Dopo la cancellazione della canzone il file resta sul telefono: il banco lo dice orfano.
    func testFileOfADeletedSongIsAnOrphan() {
        let report = PhoneBaseBench.report(folder: .files([buonaFile]), songs: [])
        XCTAssertEqual(report.orphans, [buonaFile])
        XCTAssertEqual(PhoneBaseBench.statusText(report), """
            cartella delle basi: c'e', file: 1
            nessuna canzone ha una base
            orfano (nessuna canzone lo nomina): prova_a462_base.wav · 48044 byte
            canzoni con la base: 0 · file presenti: 0 · mancanti: 0 · orfani: 1
            """)
    }

    func testNamesMustMatchLetterByLetterCaseIncluded() {
        let report = PhoneBaseBench.report(folder: .files([PhoneBaseFile(name: "PROVA_A462_BASE.WAV", bytes: 1)]),
                                           songs: [buona])
        XCTAssertEqual(report.missing.count, 1)
        XCTAssertEqual(report.orphans.count, 1)
    }

    func testEmptyFolder() {
        let report = PhoneBaseBench.report(folder: .files([]), songs: [buona])
        XCTAssertEqual(report.missing.count, 1)
        XCTAssertEqual(PhoneBaseBench.logLines(report).first,
                       "[Q-BEATS][PROVA-A462] basi cartella:si file:0 canzoni-con-base:1 mancanti:1 orfani:0")
    }

    func testAbsentFolder() {
        let report = PhoneBaseBench.report(folder: .absent, songs: [buona])
        XCTAssertEqual(report.missing.count, 1)
        XCTAssertTrue(PhoneBaseBench.statusText(report).hasPrefix("cartella delle basi: non c'e'\n"))
        XCTAssertEqual(PhoneBaseBench.logLines(report).first,
                       "[Q-BEATS][PROVA-A462] basi cartella:no file:0 canzoni-con-base:1 mancanti:1 orfani:0")
    }

    /// Se l'elenco non si legge il banco non dice «MANCA»: non lo sa.
    func testUnreadableFolderNeverSaysMissing() {
        let report = PhoneBaseBench.report(folder: .unreadable, songs: [buona])
        XCTAssertEqual(report.missing, [])
        let text = PhoneBaseBench.statusText(report)
        XCTAssertFalse(text.contains("MANCA"))
        XCTAssertTrue(text.contains("non si sa"))
        XCTAssertEqual(PhoneBaseBench.logLines(report),
                       ["[Q-BEATS][PROVA-A462] basi cartella:si non-si-legge canzoni-con-base:1"])
    }

    func testTwoSongsWithTheSameFileName() {
        let doppia = PhoneBaseSong(name: "Doppia", filename: buona.filename)
        let there = PhoneBaseBench.report(folder: .files([buonaFile]), songs: [buona, doppia])
        XCTAssertEqual(there.rows.map(\.file), [buonaFile, buonaFile])
        XCTAssertEqual(there.presentFileCount, 1)
        XCTAssertEqual(there.orphans, [])
        let gone = PhoneBaseBench.report(folder: .files([]), songs: [buona, doppia])
        XCTAssertEqual(gone.missing.map(\.song.name), ["Base buona", "Doppia"])
    }

    func testTestDataInMemoryIsSaid() {
        let report = PhoneBaseBench.report(folder: .files([]), songs: [], testDataLoaded: true)
        XCTAssertTrue(PhoneBaseBench.statusText(report).hasPrefix("ATTENZIONE: in memoria ci sono i dati di prova"))
        XCTAssertEqual(PhoneBaseBench.logLines(report).first?.hasSuffix(" in-memoria:dati-di-prova"), true)
    }

    func testReadFolderFromDisk() throws {
        let folder = try temporaryFolder()
        XCTAssertEqual(PhoneBaseFiles.readFolder(folder), .files([]))
        try Data(count: 7).write(to: folder.appendingPathComponent("b.wav"))
        try Data(count: 3).write(to: folder.appendingPathComponent(".nascosto"))
        try FileManager.default.createDirectory(at: folder.appendingPathComponent("cartella"),
                                                withIntermediateDirectories: false)
        XCTAssertEqual(PhoneBaseFiles.readFolder(folder),
                       .files([PhoneBaseFile(name: ".nascosto", bytes: 3), PhoneBaseFile(name: "b.wav", bytes: 7)]))
        XCTAssertEqual(PhoneBaseFiles.bytes(at: folder.appendingPathComponent("b.wav")), 7)
        XCTAssertNil(PhoneBaseFiles.bytes(at: folder.appendingPathComponent("assente.wav")))
    }

    func testReadFolderThatIsNotThere() throws {
        let folder = try temporaryFolder()
        XCTAssertEqual(PhoneBaseFiles.readFolder(nil), .absent)
        XCTAssertEqual(PhoneBaseFiles.readFolder(folder.appendingPathComponent("assente")), .absent)
        let file = folder.appendingPathComponent("un_file")
        try Data(count: 1).write(to: file)
        XCTAssertEqual(PhoneBaseFiles.readFolder(file), .absent)
    }
}
