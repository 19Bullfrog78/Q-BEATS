import XCTest

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — il Picker del count-in con un valore fuori (mandato A454, par. 5 b, 3 f e 6) ===
// `CountInChoice`: in lettura il valore se e' 0, 1 o 2, se no un'etichetta che non e' fra i segmenti; in scrittura solo 0,
// 1 o 2. E il file di prova del telefono (`CountInFixtures.prova`, il manifest.json di PROVA_A454_COUNT-IN.qbeats): l'import
// di oggi lo accetta, con le due canzoni ammesse e il count-in com'e' nel file.

final class CountInChoiceTests: XCTestCase {

    func testInLetturaISegmentiEIValoriFuori() {
        XCTAssertEqual(CountInChoice.segments, [0, 1, 2])
        for value in [0, 1, 2] {
            XCTAssertEqual(CountInChoice.shown(value), value)
        }
        for value in [-1, 3, 5, Int.max, Int.min] {
            XCTAssertEqual(CountInChoice.shown(value), CountInChoice.noSegment, "\(value)")
        }
        XCTAssertFalse(CountInChoice.segments.contains(CountInChoice.noSegment), "l'etichetta non e' un segmento")
    }

    func testInScritturaSoloISegmenti() {
        for value in [0, 1, 2] {
            XCTAssertEqual(CountInChoice.toWrite(value), value)
        }
        XCTAssertNil(CountInChoice.toWrite(CountInChoice.noSegment), "l'etichetta fuori non scrive")
        for value in [-1, 3, 5, Int.max, Int.min] {
            XCTAssertNil(CountInChoice.toWrite(value), "\(value)")
        }
    }

    /// Il file di prova: due canzoni, nessuno show, nessuna base; l'import di oggi le prende tutte e due, ammesse, col
    /// count-in del file (5 e -1).
    func testIlFileDiProvaEntraColCountInFuori() throws {
        let manifest = try BackupImportPlan.makeManifestDecoder()
            .decode(BackupManifest.self, from: Data(CountInFixtures.prova.utf8))
        XCTAssertEqual(manifest.version, 1)
        XCTAssertFalse(manifest.hasSettings)
        XCTAssertEqual(manifest.setlists.count, 0)
        XCTAssertEqual(manifest.songs.map(\.song.name), ["Count 5", "Count -1"])
        XCTAssertEqual(manifest.songs.map(\.song.countIn), [5, -1])
        let plan = BackupImportPlan.make(manifest: manifest,
                                         songIDs: Set(manifest.songs.map(\.song.id)),
                                         setlistIDs: [],
                                         replaceSongIDs: [], replaceSetlistIDs: [],
                                         phoneSongs: [], phoneSetlists: [])
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["Count 5", "Count -1"])
        XCTAssertEqual(plan.songsToAdd.map(\.countIn), [5, -1])
        XCTAssertTrue(plan.rejected.isEmpty)
        for song in plan.songsToAdd {
            XCTAssertTrue(SectionAdmissibility.isAdmissible(song), song.name)
            XCTAssertEqual(song.sections.count, 1)
            XCTAssertEqual(song.sections[0].bpm, 120)
            XCTAssertEqual(song.sections[0].beatsPerBar, 4)
            XCTAssertEqual(song.sections[0].beatUnit, 4)
            XCTAssertEqual(song.sections[0].repetitions, 4)
            XCTAssertEqual(CountInChoice.shown(song.countIn), CountInChoice.noSegment, "nessun segmento scelto")
        }
    }
}
