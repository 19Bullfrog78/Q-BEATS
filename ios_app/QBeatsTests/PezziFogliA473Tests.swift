import XCTest

// === A473 · FASE 1, MANDATO 6, PARTE C, PEZZO C (23/12/2026) — I PEZZI DEI DUE FOGLI DEL BACKUP: IL BANCO ===
// La riga grigia di una canzone (`SongMetaLine`, mandato A473, par. 2.4). Le stringhe attese sono scritte per intero, col
// trattino U+2013 e il punto U+00B7 scritti col loro codice. Le viste non si provano qui: il banco compila solo
// QBeats/Models e QBeatsTests.
final class PezziFogliA473Tests: XCTestCase {

    private func section(_ bpm: Double, _ beatsPerBar: UInt32 = 4, _ beatUnit: UInt32 = 4) -> SongSection {
        SongSection(name: "Verse", bpm: bpm, beatsPerBar: beatsPerBar, beatUnit: beatUnit, repetitions: 1, notes: "",
                    accentPattern: [], subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    private func song(_ sections: [SongSection], base: String? = nil) -> Song {
        Song(id: UUID(), name: "Highway Star", sections: sections, countIn: 0, backtrackFilename: base)
    }

    private func line(_ sections: [SongSection]) -> String {
        SongMetaLine.text(for: song(sections), addsBackingTrack: false)
    }

    // MARK: la riga grigia (2.1, 2.4)

    func testUnaSezioneEPiuSezioni() {
        XCTAssertEqual(line([section(172)]), "1 section \u{00B7} 172 BPM \u{00B7} 4/4")
        XCTAssertEqual(line([section(172), section(172)]), "2 sections \u{00B7} 172 BPM \u{00B7} 4/4")
    }

    func testNessunaSezione() {
        XCTAssertEqual(line([]), "0 sections")
    }

    func testTempoInteroEColDecimale() {
        XCTAssertEqual(line([section(120)]), "1 section \u{00B7} 120 BPM \u{00B7} 4/4")
        XCTAssertEqual(line([section(92.5)]), "1 section \u{00B7} 92.5 BPM \u{00B7} 4/4")
    }

    func testDueTempiDiversi() {
        // Il piu' basso prima, anche se nella canzone viene dopo; fra i due il trattino U+2013.
        XCTAssertEqual(line([section(92.5), section(88)]),
                       "2 sections \u{00B7} 88\u{2013}92.5 BPM \u{00B7} 4/4")
    }

    func testDueTempiUgualiAlDecimo() {
        XCTAssertEqual(line([section(120.04), section(120)]), "2 sections \u{00B7} 120 BPM \u{00B7} 4/4")
    }

    func testUnTempoEnormeNonFermaLApp() {
        XCTAssertEqual(line([section(1e19)]), "1 section \u{00B7} 1e+19 BPM \u{00B7} 4/4")
    }

    func testMetriDiversiValeIlPrimo() {
        XCTAssertEqual(line([section(120, 7, 8), section(120, 4, 4), section(120, 3, 4)]),
                       "3 sections \u{00B7} 120 BPM \u{00B7} 7/8")
    }

    func testConESenzaBackingTrack() {
        let withBase = song([section(80)], base: "kashmir.m4a")
        XCTAssertEqual(SongMetaLine.text(for: withBase, addsBackingTrack: true),
                       "1 section \u{00B7} 80 BPM \u{00B7} 4/4 \u{00B7} backing track")
        // Lo decide chi chiama, non la canzone: in Songs l'aggiunta non c'e' anche se la base c'e', e al contrario.
        XCTAssertEqual(SongMetaLine.text(for: withBase, addsBackingTrack: false), "1 section \u{00B7} 80 BPM \u{00B7} 4/4")
        XCTAssertEqual(SongMetaLine.text(for: song([section(80)]), addsBackingTrack: true),
                       "1 section \u{00B7} 80 BPM \u{00B7} 4/4 \u{00B7} backing track")
        // Anche senza sezioni.
        XCTAssertEqual(SongMetaLine.text(for: song([]), addsBackingTrack: true), "0 sections \u{00B7} backing track")
    }

    // MARK: l'attesa (3.9)

    func testLAttesa() {
        // A schermo coi puntini in un carattere solo (U+2026); la voce dice la frase senza puntini.
        XCTAssertEqual(CatalogText.loadingLibrary, "Loading library\u{2026}")
        XCTAssertEqual(CatalogText.loadingLibrarySpoken, "Loading library")
    }
}
