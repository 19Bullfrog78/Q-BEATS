import XCTest

// === A475 · FASE 1, MANDATO 6, PARTE C, PEZZO D2, TAPPA 2 (28/12/2026) — IL TEMPO DEL FOGLIO E LA SUA SFUMATURA: IL BANCO ===
// Mandato A475, par. 3.3 e 3.10.
final class FoglioImportTempoA475Tests: XCTestCase {

    private func song(_ index: Int, bpm: Double, id: UUID = UUID()) -> Song {
        let sections = (0..<8).map { part in
            SongSection(name: "Part \(part)", bpm: bpm + Double(part), beatsPerBar: 4, beatUnit: 4, repetitions: 8,
                        notes: "", accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
        }
        return Song(id: id, name: "Song \(index)", sections: sections, countIn: 0,
                    backtrackFilename: index % 2 == 0 ? "base\(index).wav" : nil)
    }

    /// 200 canzoni da otto sezioni, una su due con la base, e 30 show da 25: meta' diverse, meta' nuove. `make` si rifa' a ogni
    /// tocco: il tempo va nel registro della run, senza soglia.
    func testIlTempoDiMakeConMolteCanzoni() {
        let songs = (0..<200).map { song($0, bpm: 120) }
        let shows = (0..<30).map { index in
            Setlist(id: UUID(), name: "Show \(index)", date: Date(timeIntervalSince1970: 1_700_000_000),
                    songIDs: (0..<25).map { songs[(index * 7 + $0) % 200].id })
        }
        let manifest = BackupManifest(exportedAt: Date(timeIntervalSince1970: 1_700_000_000), hasSettings: true,
                                      songs: songs.map { BackupSongEntry(song: $0, audioFilename: $0.backtrackFilename) },
                                      setlists: shows.map { BackupSetlistEntry(setlist: $0) }, backtracks: nil)
        let phoneSongs = (0..<100).map { song($0, bpm: 90, id: songs[$0].id) }
        let phoneShows = shows.prefix(15).map { Setlist(id: $0.id, name: "Mio", date: $0.date, songIDs: []) }
        let choices = ImportSheetChoices.atOpening(manifest: manifest, phoneSongs: phoneSongs, phoneSetlists: phoneShows)
        let files = Set(songs.compactMap(\.backtrackFilename))
        var times: [Double] = []
        for _ in 0..<30 {
            let begin = DispatchTime.now().uptimeNanoseconds
            let sheet = ImportSheetContent.make(manifest: manifest, phoneSongs: phoneSongs, phoneSetlists: phoneShows,
                                                choices: choices, backupBaseFiles: files)
            times.append(Double(DispatchTime.now().uptimeNanoseconds - begin) / 1_000_000)
            XCTAssertEqual(sheet.songs.different?.cards.count, 100)
            XCTAssertEqual(sheet.songs.new?.cards.count, 100)
            XCTAssertEqual(sheet.shows.different?.cards.count, 15)
            XCTAssertEqual(sheet.shows.new?.cards.count, 15)
        }
        times.sort()
        print("[A475] make, 200 canzoni e 30 show, 30 volte: "
              + String(format: "minimo %.2f ms, mediana %.2f ms, massimo %.2f ms", times[0], times[15], times[29]))
    }

    func testLaSfumaturaDelFoglioAltaAlPiuQuaranta() {
        func height(_ missing: Double) -> Double? {
            ListContinuesBelow.fadeHeight(contentBottom: 700 + missing, viewportBottom: 700, maxHeight: 40)
        }
        XCTAssertEqual(height(500), 40)
        XCTAssertEqual(height(40), 40)
        XCTAssertEqual(height(25), 25, "si accorcia con quello che manca")
        XCTAssertNil(height(1), "a fine corsa non c'e'")
        XCTAssertNil(height(-34), "il contenuto finisce sopra il fondo sicuro")
        XCTAssertEqual(ListContinuesBelow.fadeHeight(contentBottom: 1200, viewportBottom: 700), 80, "Q-Live resta com'era")
    }
}
