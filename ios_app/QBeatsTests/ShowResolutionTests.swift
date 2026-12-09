import XCTest

// === A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — banco delle righe del dettaglio e della testata (par. 5 e) ===
// Uno show con canzoni ammesse, non ammesse e id mancanti nel mezzo: `resolve` mette in `songs` solo le ammesse e in
// `missingIDs` solo le mancanti; le righe del dettaglio tengono le non ammesse al loro posto e saltano le mancanti; la
// testata conta le non ammesse come le mancanti; i minuti non le contano.

final class ShowResolutionTests: XCTestCase {

    private func song(_ name: String, bpm: Double, reps: Int = 2) -> Song {
        Song(id: UUID(), name: name,
             sections: [SongSection(name: "Verse", bpm: bpm, beatsPerBar: 4, beatUnit: 4, repetitions: reps,
                                    notes: "", accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1,
                                    swingRatio: 0.5)],
             countIn: 0, backtrackFilename: nil)
    }

    func testResolveKeepsOnlyAdmittedAndOnlyMissing() {
        let a = song("A", bpm: 120), b = song("B", bpm: 640), c = song("C", bpm: 100), d = song("D", bpm: 12)
        let gone = UUID()
        let ids = [a.id, b.id, gone, c.id, d.id]
        let r = ShowResolution.resolve(songIDs: ids, catalog: [a, b, c, d])
        XCTAssertEqual(r.songs.map(\.id), [a.id, c.id])
        XCTAssertEqual(r.missingIDs, [gone])
    }

    func testDetailRowsInOrderWithNotAdmittedInPlaceAndMissingSkipped() {
        let a = song("A", bpm: 120), b = song("B", bpm: 640), c = song("C", bpm: 100)
        let gone = UUID()
        let rows = ShowResolution.detailRows(songIDs: [a.id, gone, b.id, c.id], catalog: [a, b, c])
        XCTAssertEqual(rows.map(\.song.id), [a.id, b.id, c.id])
        XCTAssertEqual(rows.map(\.number), [1, 2, 3])
        XCTAssertEqual(rows.map(\.plays), [true, false, true])   // A456: il campo `isAdmissible` si chiama `plays`
        XCTAssertTrue(ShowResolution.showsDimmedListWhenNothingPlays(rows: rows))
        XCTAssertFalse(ShowResolution.showsDimmedListWhenNothingPlays(
            rows: ShowResolution.detailRows(songIDs: [gone], catalog: [a])))
    }

    func testHeadlineAllNotAdmitted() {
        let b = song("B", bpm: 640), d = song("D", bpm: 12), e = song("E", bpm: 1e19)
        let ids = [b.id, d.id, e.id]
        let catalog = [b, d, e]
        let playable = ShowResolution.resolve(songIDs: ids, catalog: catalog).songs.count
        let unavailable = ShowResolution.unavailableCount(songIDs: ids, catalog: catalog)
        XCTAssertEqual(playable, 0)
        XCTAssertEqual(unavailable, 3)
        XCTAssertEqual(ShowResolution.detailHeadline(songIDsCount: ids.count, playable: playable,
                                                    unavailable: unavailable, minutes: { 0 }),
                       "0 playable \u{00B7} 3 unavailable")
    }

    func testHeadlineTwoNotAdmittedAndOneMissing() {
        let b = song("B", bpm: 640), d = song("D", bpm: 12)
        let ids = [b.id, UUID(), d.id]
        let catalog = [b, d]
        let playable = ShowResolution.resolve(songIDs: ids, catalog: catalog).songs.count
        let unavailable = ShowResolution.unavailableCount(songIDs: ids, catalog: catalog)
        XCTAssertEqual(unavailable, 3)
        XCTAssertEqual(ShowResolution.detailHeadline(songIDsCount: ids.count, playable: playable,
                                                    unavailable: unavailable, minutes: { 0 }),
                       "0 playable \u{00B7} 3 unavailable")
    }

    func testHeadlineWithOneAdmittedIsTodays() {
        let a = song("A", bpm: 120, reps: 60), b = song("B", bpm: 640)
        let ids = [a.id, b.id, UUID()]
        let catalog = [a, b]
        let r = ShowResolution.resolve(songIDs: ids, catalog: catalog)
        XCTAssertEqual(r.songs.count, 1)
        // Oggi: «1 song · N min», coi minuti delle sole canzoni che suonano.
        let seconds = r.songs.reduce(0.0) { $0 + $1.estimatedDurationSeconds }
        XCTAssertEqual(seconds, 120.0, accuracy: 1e-9)   // 60 battute di 4/4 a 120 = 2 minuti
        let minutes = Int((seconds / 60).rounded())
        XCTAssertEqual(ShowResolution.detailHeadline(songIDsCount: ids.count, playable: r.songs.count,
                                                    unavailable: ShowResolution.unavailableCount(songIDs: ids,
                                                                                                catalog: catalog),
                                                    minutes: { minutes }),
                       "1 song \u{00B7} 2 min")
        XCTAssertNil(ShowResolution.detailHeadline(songIDsCount: 0, playable: 0, unavailable: 0, minutes: { 0 }))
        // Tutte mancanti: la testata di oggi, «0 playable · N unavailable» con le sole mancanti.
        XCTAssertEqual(ShowResolution.detailHeadline(songIDsCount: 2, playable: 0,
                                                    unavailable: ShowResolution.unavailableCount(
                                                        songIDs: [UUID(), UUID()], catalog: catalog),
                                                    minutes: { 0 }),
                       "0 playable \u{00B7} 2 unavailable")
    }

    func testMinutesWithoutNotAdmitted() {
        let a = song("A", bpm: 120, reps: 30), b = song("B", bpm: 640, reps: 999), c = song("C", bpm: 0, reps: 8)
        let r = ShowResolution.resolve(songIDs: [a.id, b.id, c.id], catalog: [a, b, c])
        let seconds = r.songs.reduce(0.0) { $0 + $1.estimatedDurationSeconds }
        XCTAssertEqual(seconds, 60.0, accuracy: 1e-9)
        XCTAssertEqual(b.estimatedDurationSeconds, 0)
        XCTAssertEqual(c.estimatedDurationSeconds, 0)
    }
}
