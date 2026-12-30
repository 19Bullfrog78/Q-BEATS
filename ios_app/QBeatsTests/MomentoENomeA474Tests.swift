import XCTest

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1, TAPPA 1 (28/12/2026) — IL MOMENTO, IL NOME, LA CONFERMA: IL BANCO ===
// Mandato A474, par. 2.5. I testi attesi sono scritti per intero, col punto U+00B7 e i puntini U+2026 scritti col loro codice.
final class MomentoENomeA474Tests: XCTestCase {

    private func zone(_ seconds: Int) -> TimeZone { TimeZone(secondsFromGMT: seconds)! }

    /// 17/12/2026, 20:40:05 UTC: alle 21:40:05 in Italia.
    private let evening = Date(timeIntervalSince1970: 1797540005)

    private func manifest(_ date: Date, offset: Int?, name: String? = nil) -> BackupManifest {
        BackupManifest(exportedAt: date, hasSettings: false, songs: [], setlists: [], backtracks: [],
                       exportedAtSecondsFromGMT: offset, backupName: name)
    }

    /// Gli stessi modi dell'export e dell'import (`QBeatsBackupManager.makeEncoder`, `BackupImportPlan.makeManifestDecoder`).
    private func written(_ manifest: BackupManifest) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(manifest)
    }

    private func reread(_ manifest: BackupManifest) throws -> BackupManifest {
        try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self, from: written(manifest))
    }

    private func text(_ seconds: TimeInterval, offset: Int = 0) -> String {
        BackupMoment(date: Date(timeIntervalSince1970: seconds), timeZone: zone(offset)).text
    }

    private func spoken(_ seconds: TimeInterval, offset: Int = 0) -> String {
        BackupMoment(date: Date(timeIntervalSince1970: seconds), timeZone: zone(offset)).spoken
    }

    // MARK: 2.2 — un istante solo

    func testIDecimaliDelSecondoSiTaglianoUnaVoltaSola() throws {
        for decimals in [0, 0.3, 0.7, 0.999] {
            let now = Date(timeIntervalSince1970: 1797540005 + decimals)
            let moment = BackupMoment.taken(at: now, timeZone: zone(3600))
            XCTAssertEqual(BackupFileName.make(date: moment.date, timeZone: moment.timeZone),
                           "QBeats_2026-12-17_21-40-05.qbeats", "\(decimals)")
            let bytes = try written(manifest(moment.date, offset: moment.secondsFromGMT))
            let json = try XCTUnwrap(JSONSerialization.jsonObject(with: bytes) as? [String: Any])
            XCTAssertEqual(json["exportedAt"] as? String, "2026-12-17T20:40:05Z", "\(decimals)")
            XCTAssertEqual(json["exportedAtSecondsFromGMT"] as? Int, 3600)
            let opened = BackupMoment.written(in: try reread(manifest(moment.date, offset: moment.secondsFromGMT)),
                                              phoneTimeZone: zone(0))
            XCTAssertEqual(opened.text, "17 Dec 2026 \u{00B7} 21:40:05", "\(decimals)")
        }
    }

    func testUnIstantePrimaDel2001SiTagliaAllIndietro() {
        // Il secondo intero e' quello gia' passato, anche dove il numero di `Date` e' sotto zero.
        let moment = BackupMoment.taken(at: Date(timeIntervalSinceReferenceDate: -0.3), timeZone: zone(0))
        XCTAssertEqual(moment.text, "31 Dec 2000 \u{00B7} 23:59:59")
    }

    func testGliScartiPositiviNegativiEDiMezzOra() {
        let cases: [(Int, String)] = [(3600, "17 Dec 2026 \u{00B7} 21:40:05"),
                                      (-18000, "17 Dec 2026 \u{00B7} 15:40:05"),
                                      (19800, "18 Dec 2026 \u{00B7} 02:10:05"),
                                      (-12600, "17 Dec 2026 \u{00B7} 17:10:05"),
                                      (50_400, "18 Dec 2026 \u{00B7} 10:40:05"),
                                      (-43_200, "17 Dec 2026 \u{00B7} 08:40:05"),
                                      (0, "17 Dec 2026 \u{00B7} 20:40:05")]
        for (offset, expected) in cases {
            let moment = BackupMoment.written(in: manifest(evening, offset: offset), phoneTimeZone: zone(7200))
            XCTAssertEqual(moment.text, expected)
            XCTAssertEqual(moment.secondsFromGMT, offset)
        }
    }

    func testLOraEQuellaDelNomeDelFileSuOgniTelefono() throws {
        // D'inverno e d'estate: lo scarto e' quello di quel giorno (CET 3600, CEST 7200).
        let rome = try XCTUnwrap(TimeZone(identifier: "Europe/Rome"))
        let newYork = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        for (seconds, offset, name, expected) in [
            (1797540005, 3600, "QBeats_2026-12-17_21-40-05.qbeats", "17 Dec 2026 \u{00B7} 21:40:05"),
            (1783197605, 7200, "QBeats_2026-07-04_22-40-05.qbeats", "4 Jul 2026 \u{00B7} 22:40:05")] {
            let made = BackupMoment.taken(at: Date(timeIntervalSince1970: TimeInterval(seconds)), timeZone: rome)
            XCTAssertEqual(made.secondsFromGMT, offset)
            XCTAssertEqual(BackupFileName.make(date: made.date, timeZone: made.timeZone), name)
            let opened = BackupMoment.written(in: try reread(manifest(made.date, offset: made.secondsFromGMT)),
                                              phoneTimeZone: newYork)
            XCTAssertEqual(opened.text, expected)
        }
    }

    func testSenzaScartoOConUnoImpossibileValeIlTelefono() {
        for offset in [nil, 100 * 3600, -100 * 3600, 86_401, -86_401, Int.max, Int.min] {
            let moment = BackupMoment.written(in: manifest(evening, offset: offset), phoneTimeZone: zone(-18000))
            XCTAssertEqual(moment.text, "17 Dec 2026 \u{00B7} 15:40:05", "\(String(describing: offset))")
        }
    }

    func testUnaDataLontanissimaNonFermaLApp() throws {
        // Le due date estreme che la forma ISO 8601 del manifesto sa scrivere con quattro cifre.
        let cases: [(String, String?)] = [("9999-12-31T23:59:59Z", "31 Dec 9999 \u{00B7} 23:59:59"),
                                          ("0001-01-03T00:00:00Z", nil)]
        for (written, expected) in cases {
            let literal = Data("""
            { "exportedAt" : "\(written)", "hasSettings" : false, "setlists" : [], "songs" : [], "version" : 1 }
            """.utf8)
            let read = try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self, from: literal)
            let moment = BackupMoment.written(in: read, phoneTimeZone: zone(0))
            XCTAssertFalse(moment.text.isEmpty)
            XCTAssertFalse(moment.spoken.isEmpty)
            if let expected { XCTAssertEqual(moment.text, expected) }
        }
    }

    // MARK: 2.2 — il testo a schermo e quello per la voce

    func testLeFormeASchermo() {
        XCTAssertEqual(text(1796720707), "8 Dec 2026 \u{00B7} 09:05:07")
        XCTAssertEqual(text(1788393600), "3 Sep 2026 \u{00B7} 00:00:00")
        XCTAssertEqual(text(1798761599), "31 Dec 2026 \u{00B7} 23:59:59")
    }

    func testIDodiciMesi() {
        let expected = ["Jan January", "Feb February", "Mar March", "Apr April", "May May", "Jun June", "Jul July",
                        "Aug August", "Sep September", "Oct October", "Nov November", "Dec December"]
        let starts: [TimeInterval] = [1767225600, 1769904000, 1772323200, 1775001600, 1777593600, 1780272000, 1782864000, 1785542400, 1788220800, 1790812800, 1793491200, 1796083200]
        let read = starts.map { start -> String in
            let short = text(start).split(separator: " ")[1]
            let full = spoken(start).split(separator: " ")[1]
            return "\(short) \(full)"
        }
        XCTAssertEqual(read, expected)
    }

    func testLeTreFormeDeiSecondiAVoce() {
        XCTAssertEqual(spoken(1797540005, offset: 3600), "17 December 2026, 21:40 and 5 seconds")
        XCTAssertEqual(spoken(1797540001, offset: 3600), "17 December 2026, 21:40 and 1 second")
        XCTAssertEqual(spoken(1797540000, offset: 3600), "17 December 2026, 21:40 and 0 seconds")
        XCTAssertEqual(spoken(1796720707), "8 December 2026, 09:05 and 7 seconds")
        XCTAssertEqual(BackupMoment(date: evening, timeZone: zone(3600)).spokenInSheet,
                       "Exported on 17 December 2026, 21:40 and 5 seconds")
    }

    // MARK: 2.2 — il manifesto, nei due versi

    func testUnBackupGiaFattoSiLeggeComePrima() throws {
        let literal = Data("""
        { "exportedAt" : "2026-12-17T20:40:05Z", "hasSettings" : true, "setlists" : [], "songs" : [], "version" : 1,
          "backtracks" : [] }
        """.utf8)
        let old = try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self, from: literal)
        XCTAssertNil(old.exportedAtSecondsFromGMT)
        XCTAssertNil(old.backupName)
        XCTAssertEqual(old.exportedAt, evening)
        XCTAssertTrue(old.hasSettings)
        XCTAssertEqual(BackupMoment.written(in: old, phoneTimeZone: zone(3600)).text, "17 Dec 2026 \u{00B7} 21:40:05")
    }

    /// Il manifesto di un'app di prima di A474: solo i campi che conosceva.
    private struct ManifestBeforeA474: Codable {
        var version: Int = 1
        var exportedAt: Date
        var hasSettings: Bool
        var songs: [BackupSongEntry]
        var setlists: [BackupSetlistEntry]
        var backtracks: [BacktrackFile]? = nil
    }

    func testUnAppDiPrimaLeggeUnBackupNuovo() throws {
        let song = CatalogTestData.song("Kashmir")
        var new = manifest(evening, offset: 3600, name: "Milano")
        new.songs = [BackupSongEntry(song: song, audioFilename: nil)]
        XCTAssertEqual(new.version, 1)
        let read = try CatalogTestData.decoder().decode(ManifestBeforeA474.self, from: written(new))
        XCTAssertEqual(read.version, 1)
        XCTAssertEqual(read.exportedAt, evening)
        XCTAssertEqual(read.songs.map(\.song.id), [song.id])
        XCTAssertEqual(read.backtracks?.count, 0)
    }

    func testINuoviCampiTornanoESenzaValoreNonSiScrivono() throws {
        let read = try reread(manifest(evening, offset: -12600, name: "Milano"))
        XCTAssertEqual(read.exportedAtSecondsFromGMT, -12600)
        XCTAssertEqual(read.backupName, "Milano")
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: written(manifest(evening, offset: nil)))
                                    as? [String: Any])
        XCTAssertEqual(json.keys.sorted(), ["backtracks", "exportedAt", "hasSettings", "setlists", "songs", "version"])
    }

    // MARK: 2.3 — il nome

    func testIlNomeVuotoNonCE() {
        for written in [nil, "", "   ", "\n", " \r\n\t "] {
            XCTAssertNil(BackupName.shown(written), String(describing: written))
        }
    }

    func testIlNomeSuUnaRigaSenzaSpaziAiLati() {
        XCTAssertEqual(BackupName.shown("Milano"), "Milano")
        XCTAssertEqual(BackupName.shown("  Milano "), "Milano")
        XCTAssertEqual(BackupName.shown("Milano\nBergamo"), "Milano Bergamo")
        XCTAssertEqual(BackupName.shown("Milano\r\nBergamo\n"), "Milano Bergamo", "CR e LF insieme sono un a capo solo")
        XCTAssertEqual(BackupName.spokenInSheet("Milano"), "Backup name, Milano")
    }

    func testIlNomeATrentaEATrentuno() {
        let thirty = String(repeating: "a", count: 30)
        XCTAssertEqual(BackupName.shown(thirty), thirty)
        XCTAssertEqual(BackupName.shown(thirty + "b"), thirty + "\u{2026}")
        XCTAssertEqual(BackupName.shown("  " + thirty + "  "), thirty, "gli spazi ai lati non contano fra i trenta")
        // Un'emoji composta (sette scalari) al trentesimo posto e' un carattere solo e non si spezza.
        let family = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}\u{200D}\u{1F466}"
        let withFamily = String(repeating: "a", count: 29) + family
        XCTAssertEqual(BackupName.shown(withFamily), withFamily)
        XCTAssertEqual(BackupName.shown(withFamily + "b"), withFamily + "\u{2026}")
        // Un nome smisurato, da un file toccato a mano.
        XCTAssertEqual(BackupName.shown(String(repeating: "a", count: 200_000)), thirty + "\u{2026}")
    }

    // MARK: 2.4 — la conferma «Restore this backup?»

    private func card(_ manifest: BackupManifest) -> AlertCardContent {
        let prompt = LibraryRestorePrompt(id: UUID(), manifest: manifest, phoneTimeZone: zone(0))
        return CatalogAlertItem(id: prompt.id, kind: .restoreConfirm, restore: prompt).card
    }

    func testLaConfermaColNome() {
        var named = manifest(evening, offset: 3600, name: " Milano\n")
        named.songs = [BackupSongEntry(song: CatalogTestData.song("Kashmir"), audioFilename: nil)]
        XCTAssertEqual(card(named).title, "Restore this backup?")
        XCTAssertEqual(card(named).message, "Milano\n17 Dec 2026 \u{00B7} 21:40:05\n"
                       + "1 song, 0 shows. Your unreadable library is set aside, not deleted.")
        XCTAssertEqual(card(named).spokenMessage, "Milano, 17 December 2026, 21:40 and 5 seconds, "
                       + "1 song, 0 shows. Your unreadable library is set aside, not deleted.")
    }

    func testLaConfermaSenzaNome() {
        for name in [nil, "  "] {
            let unnamed = card(manifest(evening, offset: 3600, name: name))
            XCTAssertEqual(unnamed.message, "17 Dec 2026 \u{00B7} 21:40:05\n"
                           + "0 songs, 0 shows. Your unreadable library is set aside, not deleted.")
            XCTAssertEqual(unnamed.spokenMessage, "17 December 2026, 21:40 and 5 seconds, "
                           + "0 songs, 0 shows. Your unreadable library is set aside, not deleted.")
        }
    }

    func testGliAltriAvvisiNonHannoUnMessaggioDaDire() {
        let kinds: [CatalogAlertKind] = [.l1, .l2, .r1, .r2, .s1, .testData, .notDeleted, .deleteConfirm, .fileShowOpen,
                                         .fileEditorOpen, .fileBackupOpen, .fileUnreadable, .settingsReset, .pedalReset,
                                         .settingsAndPedalReset, .restoreFailed, .newLibraryConfirm, .newLibraryReady,
                                         .newLibraryFailed]
        for kind in kinds {
            XCTAssertNil(kind.card.spokenMessage, kind.rawValue)
        }
    }

    // MARK: 2.1 d — «For all» per la voce

    func testForAllPerLaVoce() {
        XCTAssertEqual(ImportSheetText.forAllSpoken(isMixed: false), "For all")
        XCTAssertEqual(ImportSheetText.forAllSpoken(isMixed: true), "For all, mixed")
    }
}
