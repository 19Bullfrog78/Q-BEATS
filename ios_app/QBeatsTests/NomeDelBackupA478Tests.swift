import XCTest

// === A478 · FASE 1, MANDATO 6, PARTE C, PEZZO E3, TAPPA 1 (31/12/2026) — IL NOME DEL BACKUP CHE SI SCRIVE: IL BANCO ===
// Mandato A478, par. 3 b, 3 c, 3 d, 4 e 6. I nomi dei file attesi sono scritti per intero.
final class NomeDelBackupA478Tests: XCTestCase {

    private let thirty = "Matrimonio Rossi Bianchi 22/12"
    /// Quattro persone e tre giunti: un carattere solo, 25 byte.
    private let family = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}\u{200D}\u{1F466}"

    /// 22/12/2026, 08:57:10 GMT.
    private let morning = Date(timeIntervalSince1970: 1_797_929_830)
    private let stamp = "2026-12-22_08-57-10.qbeats"

    private func file(_ name: String?) -> String {
        BackupFileName.make(date: morning, timeZone: TimeZone(secondsFromGMT: 0)!, name: name)
    }

    /// I byte di un nome nella forma piu' lunga.
    private func bytes(_ name: String) -> Int {
        max(name.utf8.count, name.decomposedStringWithCanonicalMapping.utf8.count)
    }

    // MARK: b) mentre si scrive

    func testFinoATrentaRestaComEScritto() {
        XCTAssertEqual(thirty.count, 30)
        XCTAssertEqual(BackupName.typed(thirty, after: String(thirty.dropLast())), thirty)
        XCTAssertEqual(BackupName.typed("", after: thirty), "", "la × svuota")
        XCTAssertEqual(BackupName.typed("  Milano ", after: ""), "  Milano ", "gli spazi non si toccano mentre si scrive")
        XCTAssertEqual(BackupName.typed(String(thirty.dropFirst()), after: thirty), String(thirty.dropFirst()), "si cancella")
    }

    func testLaTrentunesimaLetteraNonEntra() {
        XCTAssertEqual(BackupName.typed(thirty + "x", after: thirty), thirty, "in coda")
        let middle = "Matrimonio Rossi xBianchi 22/12"
        XCTAssertEqual(middle.count, 31)
        XCTAssertEqual(BackupName.typed(middle, after: thirty), thirty, "in mezzo: l'ultima lettera non si perde")
        XCTAssertEqual(BackupName.typed("x" + thirty, after: thirty), thirty, "in testa")
        // Una lettera uguale alla vicina: da che parte sia entrata non si sa, e non cambia niente.
        XCTAssertEqual(BackupName.typed("Matrimonio Rosssi Bianchi 22/12", after: thirty), thirty)
        // A ventinove il posto per una c'e'.
        let short = String(thirty.dropLast())
        XCTAssertEqual(BackupName.typed("x" + short, after: short), "x" + short)
    }

    func testUnIncollatoLungo() {
        let long = "Sagra di San Giovanni, piazza grande, sera"
        let first = "Sagra di San Giovanni, piazza "
        XCTAssertEqual(first.count, 30)
        XCTAssertEqual(BackupName.typed(long, after: ""), first, "su un nome vuoto")
        XCTAssertEqual(BackupName.typed("Milano " + long, after: "Milano "), "Milano Sagra di San Giovanni, ", "su uno corto")
        XCTAssertEqual(BackupName.typed(long, after: thirty), first, "al posto di uno pieno")
        XCTAssertEqual(BackupName.typed("Matrimonio " + long + "Rossi Bianchi 22/12", after: thirty), thirty,
                       "dentro uno pieno: qualcosa aggiunto")
        XCTAssertEqual(BackupName.typed("Matrimonio " + long, after: thirty), "Matrimonio Sagra di San Giovan",
                       "al posto della coda di uno pieno")
    }

    func testUnACapoValeUnoSpazio() {
        XCTAssertEqual(BackupName.typed("Milano\nBergamo", after: ""), "Milano Bergamo")
        XCTAssertEqual(BackupName.typed("Milano\r\nBergamo", after: ""), "Milano Bergamo", "CR e LF insieme sono uno")
        XCTAssertEqual(BackupName.typed(thirty + "\n", after: thirty), thirty)
    }

    func testUnaEmojiVale1() {
        let withFamily = String(repeating: "a", count: 29) + family
        XCTAssertEqual(withFamily.count, 30)
        XCTAssertEqual(BackupName.typed(withFamily, after: ""), withFamily)
        XCTAssertEqual(BackupName.typed(withFamily + "b", after: withFamily), withFamily)
        XCTAssertEqual(BackupName.typed(withFamily + "b", after: "a"), withFamily)
        let families = String(repeating: family, count: 30)
        XCTAssertEqual(BackupName.typed(families + family, after: families), families)
        XCTAssertEqual(BackupName.typed(families + family, after: ""), families)
    }

    /// Una bandiera messa in testa a trenta bandiere cambia i caratteri intorno: resta comunque un'aggiunta.
    func testUnPezzoCheSiUnisceAlVicino() {
        let flags = String(repeating: "\u{1F1EE}\u{1F1F9}", count: 30)
        XCTAssertEqual(flags.count, 30)
        XCTAssertEqual(BackupName.typed("\u{1F1EB}" + flags, after: flags), flags)
    }

    // MARK: c) il nome che si scrive nel backup

    func testIlNomeCheSiSalva() {
        for typed in [nil, "", " ", "    ", "\u{00A0} "] {
            XCTAssertNil(BackupName.saved(typed), String(describing: typed))
        }
        XCTAssertEqual(BackupName.saved("  Milano  backup "), "Milano  backup", "in mezzo gli spazi restano")
        XCTAssertEqual(BackupName.saved(thirty), thirty, "coi suoi segni")
        XCTAssertEqual(BackupName.saved("???"), "???")
        XCTAssertEqual(BackupName.saved(" .Milano\tdue "), ".Milano\tdue")
    }

    // MARK: 4 — il manifesto

    private func json(name: String?) throws -> (keys: [String], read: BackupManifest) {
        let manifest = BackupManifest(exportedAt: morning, hasSettings: true, songs: [], setlists: [], backtracks: [],
                                      exportedAtSecondsFromGMT: 3600, backupName: BackupName.saved(name))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(manifest)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        return (object.keys.sorted(), try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self, from: data))
    }

    func testIlManifestoSenzaNomeEQuelloDiPrima() throws {
        let before = ["backtracks", "exportedAt", "exportedAtSecondsFromGMT", "hasSettings", "setlists", "songs", "version"]
        for name in [nil, "", "   "] {
            let written = try json(name: name)
            XCTAssertEqual(written.keys, before, "nessuna chiave «backupName»")
            XCTAssertNil(written.read.backupName)
        }
        let named = try json(name: " Milano ")
        XCTAssertEqual(named.keys, (before + ["backupName"]).sorted())
        XCTAssertEqual(named.read.backupName, "Milano")
    }

    func testIlNomeTornaUgualeESiVedeNellImport() throws {
        for name in [thirty, "Caffè \u{1F941} \"live\"", String(repeating: family, count: 30), "???"] {
            let read = try json(name: name).read
            XCTAssertEqual(read.backupName, name)
            XCTAssertEqual(BackupName.shown(read.backupName), name)
        }
    }

    // MARK: d) il nome del file

    func testLaTabellaDiCD020() {
        let table: [(String?, String)] = [
            (nil, "QBeats_2026-12-22_08-57-10.qbeats"),
            ("", "QBeats_2026-12-22_08-57-10.qbeats"),
            ("   ", "QBeats_2026-12-22_08-57-10.qbeats"),
            ("Milano", "Milano - 2026-12-22_08-57-10.qbeats"),
            ("Milano backup", "Milano backup - 2026-12-22_08-57-10.qbeats"),
            ("Matrimonio Rossi Bianchi 22/12", "Matrimonio Rossi Bianchi 22-12 - 2026-12-22_08-57-10.qbeats"),
            ("Pronti?", "Pronti - 2026-12-22_08-57-10.qbeats"),
            ("???", "QBeats_2026-12-22_08-57-10.qbeats")]
        for (name, expected) in table {
            XCTAssertEqual(file(name), expected, String(describing: name))
        }
    }

    func testISegni() {
        XCTAssertEqual(file("AC/DC"), "AC-DC - \(stamp)")
        XCTAssertEqual(file("a/b\\c:d|e"), "a-b-c-d-e - \(stamp)")
        XCTAssertEqual(file("a*b?c\"d<e>f"), "abcdef - \(stamp)")
        XCTAssertEqual(file("*?\"<>"), "QBeats_\(stamp)", "i soli segni tolti")
        XCTAssertEqual(file("/"), "- - \(stamp)", "un segno sostituito resta")
        XCTAssertEqual(file("Milano\tdue"), "Milanodue - \(stamp)", "una tabulazione e' un carattere di controllo")
        XCTAssertEqual(file("Mi\u{0000}la\u{007F}no\u{0085}"), "Milano - \(stamp)")
        XCTAssertEqual(file("Festa \(family)"), "Festa \(family) - \(stamp)", "i giunti delle emoji restano")
    }

    func testPuntiESpazi() {
        XCTAssertEqual(file(".Milano"), "Milano - \(stamp)")
        XCTAssertEqual(file(". .Milano"), "Milano - \(stamp)", "due punti e uno spazio in mezzo")
        XCTAssertEqual(file("  ..  Milano  "), "Milano - \(stamp)")
        XCTAssertEqual(file("?.Milano ?"), "Milano - \(stamp)", "quello che resta in testa e in coda tolti i segni")
        XCTAssertEqual(file("... ."), "QBeats_\(stamp)")
        XCTAssertEqual(file("St. Moritz."), "St. Moritz. - \(stamp)", "in mezzo e in coda i punti restano")
        XCTAssertEqual(file("Milano  due"), "Milano  due - \(stamp)")
    }

    func testTrentaLettereAccentateCiStanno() {
        let accented = String(repeating: "\u{00E8}", count: 30)
        XCTAssertEqual(file(accented), "\(accented) - \(stamp)")
        XCTAssertEqual(bytes(file(accented)), 119, "90 e la parte fissa, 29")
    }

    func testTrentaEmojiCompostePerdonoLaCodaMaNonSiSpezzano() {
        let name = file(String(repeating: family, count: 30))
        XCTAssertEqual(name, String(repeating: family, count: 9) + " - \(stamp)", "9 × 25 + 29 = 254")
        XCTAssertLessThanOrEqual(bytes(name), 255)
    }

    /// Una sillaba coreana e' 3 byte scritta e 9 scomposta: 30 stanno nel limite solo nella forma scritta.
    func testContaLaFormaPiuLunga() {
        let written = String(repeating: "\u{AC01}", count: 30)
        XCTAssertLessThanOrEqual("\(written) - \(stamp)".utf8.count, 255)
        XCTAssertEqual(file(written), String(repeating: "\u{AC01}", count: 25) + " - \(stamp)", "25 × 9 + 29 = 254")
    }

    func testDopoIlTaglioNienteSpazioInCoda() {
        // Nove famiglie stanno giuste; con uno spazio dopo l'ottava, la nona non ci sta piu' e lo spazio resta in coda.
        let name = String(repeating: family, count: 8) + "  " + family + family
        XCTAssertEqual(file(name), String(repeating: family, count: 8) + " - \(stamp)")
    }

    func testUnCarattereSoloTroppoLungo() {
        let huge = "a" + String(repeating: "\u{0301}", count: 200)
        XCTAssertEqual(huge.count, 1)
        XCTAssertEqual(file(huge), "QBeats_\(stamp)")
    }
}
