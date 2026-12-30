import XCTest

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1, TAPPA 2 (28/12/2026) — IL RISULTATO DELL'IMPORT: IL BANCO ===
// Mandato A474, par. 4.5: i tre esiti della testata coi casi di CD021 _2 §2, l'ordine con tutte le righe insieme, ogni riga
// al singolare e al plurale, nessuna riga a zero, il conto di CD021 _2. I testi attesi sono scritti per intero.
final class RisultatoImportA474Tests: XCTestCase {

    private func summary(isRestore: Bool = false, notSaved: Bool = false, rejected: [ImportRejectedSong] = [],
                         shortened: [ImportShortenedShow] = [], withoutBase: [String] = [],
                         settings: ImportedSettingsLine? = nil, songs: Int = 0, songsReplaced: Int = 0,
                         songsKept: Int = 0, songsSame: Int = 0, shows: Int = 0, showsReplaced: Int = 0,
                         showsKept: Int = 0, showsSame: Int = 0, bases: Int = 0) -> ImportResultSummary {
        ImportResultSummary(isRestore: isRestore, notSavedToDevice: notSaved, rejectedSongs: rejected,
                            shortenedShows: shortened, songsWithBaseNotImported: withoutBase.map(song),
                            settingsLine: settings, songsImported: songs, songsReplaced: songsReplaced,
                            songsKept: songsKept, songsSame: songsSame, showsImported: shows,
                            showsReplaced: showsReplaced, showsKept: showsKept, showsSame: showsSame,
                            basesImported: bases)
    }

    private func song(_ name: String) -> Song {
        Song(id: UUID(), name: name, sections: [], countIn: 0, backtrackFilename: "x.wav")
    }

    private func rejected(_ name: String, bpm: Double) -> ImportRejectedSong {
        ImportRejectedSong(name: name, firstViolation: AdmissibilityViolation(sectionIndex: 0, sectionName: "Verse",
                                                                              value: .bpm(bpm)), otherViolations: 0)
    }

    private let sagra = ImportShortenedShow(name: "Sagra", originalCount: 12, remainingCount: 10,
                                            removed: [ImportRemovedSong(position: 5, name: "Highway Star"),
                                                      ImportRemovedSong(position: 9, name: "Odd Song")])

    // MARK: 4.2 — la testata

    func testITreEsitiCoiCasiDelBrief() {
        // Le righe della tabella «I casi del brief» in cui «Import» si puo' toccare.
        XCTAssertEqual(summary(settings: .imported, songsSame: 48, showsSame: 6).heading, .importComplete,
                       "tutto uguale, impostazioni accese a mano")
        XCTAssertEqual(summary(settings: .notImported, songsKept: 17, songsSame: 12).heading, .nothingChanged,
                       "lo stesso, impostazioni non valide")
        XCTAssertEqual(summary(songsReplaced: 1, songsKept: 16).heading, .importComplete, "una con «Replace»")
        XCTAssertEqual(summary(songs: 1, songsSame: 47).heading, .importComplete, "qualcosa di nuovo")
        XCTAssertEqual(summary(settings: .imported).heading, .importComplete, "solo impostazioni")
        XCTAssertEqual(summary().heading, .nothingImported, "niente e niente")
    }

    func testOgnunaDaSolaBastaPerLaTestata() {
        for entered in [summary(songs: 1), summary(songsReplaced: 1), summary(shows: 1), summary(showsReplaced: 1),
                        summary(bases: 1), summary(settings: .imported), summary(settings: .importedWithSkipped(2))] {
            XCTAssertEqual(entered.heading, .importComplete)
        }
        for here in [summary(songsKept: 1), summary(songsSame: 1), summary(showsKept: 1), summary(showsSame: 1)] {
            XCTAssertEqual(here.heading, .nothingChanged)
        }
        // Una fuori misura, o le impostazioni non valide, non sono ne' entrate ne' presenti.
        XCTAssertEqual(summary(rejected: [rejected("X", bpm: 900)], settings: .notImported).heading, .nothingImported)
        XCTAssertEqual(summary(rejected: [rejected("X", bpm: 900)], songsSame: 1).heading, .nothingChanged)
        // Dopo un ripristino.
        XCTAssertEqual(summary(isRestore: true, songs: 5).heading, .libraryRestored)
        XCTAssertEqual(summary(isRestore: true).heading, .nothingImported)
    }

    func testLeTestateScritte() {
        let all: [ImportResultHeading] = [.importComplete, .libraryRestored, .nothingChanged, .nothingImported]
        XCTAssertEqual(all.map(\.title), ["Import complete", "Library restored", "Nothing changed", "Nothing imported"])
        XCTAssertEqual(all.map(\.systemIcon), ["checkmark", "checkmark", "equal", "exclamationmark.triangle"])
        XCTAssertEqual(all.map(\.tone), [.green, .green, .neutral, .amber])
    }

    // MARK: 4.3 — le righe

    private func row(_ text: String, sub: String? = nil, amber: Bool = false, icon: String?,
                     indented: Bool = false) -> ImportResultRow {
        ImportResultRow(text: text, sub: sub, isAmber: amber, systemIcon: icon, isIndented: indented)
    }

    /// Il conto e' quello di CD021 _2 §2: 2 + 14 + 3 + 17 + 12 = 48.
    func testLOrdineConTutteLeRighe() {
        let triangle = "exclamationmark.triangle"
        let skipped = summary(notSaved: true, rejected: [rejected("Highway Star", bpm: 900), rejected("", bpm: 640)],
                              shortened: [sagra], withoutBase: ["Three"], settings: .importedWithSkipped(2), songs: 14,
                              songsReplaced: 3, songsKept: 17, songsSame: 12, shows: 6, showsReplaced: 1, showsKept: 2,
                              showsSame: 4, bases: 9)
        XCTAssertEqual(skipped.rejectedSongs.count + skipped.songsImported + skipped.songsReplaced + skipped.songsKept
                       + skipped.songsSame, 48)
        let problems = [
            row("Not saved yet. Saved with your next change. Lost if Q-BEATS closes first.", amber: true, icon: triangle),
            row("2 songs not imported", amber: true, icon: triangle),
            row("Highway Star", sub: "BPM 900 \u{00B7} allowed 20\u{2013}500", icon: nil, indented: true),
            row("Untitled song", sub: "BPM 640 \u{00B7} allowed 20\u{2013}500", icon: nil, indented: true),
            row("Sagra \u{00B7} 10 of 12 songs", sub: "Without #5 Highway Star, #9 Odd Song", amber: true, icon: triangle),
            row("1 backing track not imported", sub: "Three", amber: true, icon: triangle)
        ]
        let good = [
            row("14 songs imported", icon: "music.note"),
            row("3 songs replaced", icon: "arrow.left.arrow.right"),
            row("6 shows imported", icon: "list.bullet"),
            row("1 show replaced", icon: "arrow.left.arrow.right"),
            row("9 backing tracks imported", icon: "waveform"),
            row("17 songs different, yours kept", icon: "person.circle"),
            row("12 songs already here, the same", icon: "equal.circle"),
            row("2 shows different, yours kept", icon: "person.circle"),
            row("4 shows already here, the same", icon: "equal.circle")
        ]
        XCTAssertEqual(skipped.rows, problems
                       + [row("Settings imported \u{00B7} 2 not valid, skipped", amber: true, icon: triangle)] + good)
        // Le impostazioni tutte valide: la riga e' bianca, e sta fra quelle buone, per prima.
        let valid = summary(rejected: [rejected("Highway Star", bpm: 900)], settings: .imported, songs: 1)
        XCTAssertEqual(valid.rows, [row("1 song not imported", amber: true, icon: triangle), problems[2],
                                    row("Settings imported", icon: "gearshape.fill"),
                                    row("1 song imported", icon: "music.note")])
        XCTAssertEqual(summary(settings: .notImported, songsSame: 1).rows,
                       [row("Settings not imported: not valid", amber: true, icon: triangle),
                        row("1 song already here, the same", icon: "equal.circle")])
    }

    func testOgniRigaAlSingolareEAlPlurale() {
        let expected: [(ImportResultSummary, ImportResultSummary, String, String)] = [
            (summary(songs: 1), summary(songs: 2), "1 song imported", "2 songs imported"),
            (summary(songsReplaced: 1), summary(songsReplaced: 2), "1 song replaced", "2 songs replaced"),
            (summary(shows: 1), summary(shows: 2), "1 show imported", "2 shows imported"),
            (summary(showsReplaced: 1), summary(showsReplaced: 2), "1 show replaced", "2 shows replaced"),
            (summary(bases: 1), summary(bases: 2), "1 backing track imported", "2 backing tracks imported"),
            (summary(songsKept: 1), summary(songsKept: 2), "1 song different, yours kept", "2 songs different, yours kept"),
            (summary(songsSame: 1), summary(songsSame: 2), "1 song already here, the same",
             "2 songs already here, the same"),
            (summary(showsKept: 1), summary(showsKept: 2), "1 show different, yours kept", "2 shows different, yours kept"),
            (summary(showsSame: 1), summary(showsSame: 2), "1 show already here, the same",
             "2 shows already here, the same"),
            (summary(withoutBase: ["A"]), summary(withoutBase: ["A", "B"]), "1 backing track not imported",
             "2 backing tracks not imported"),
            (summary(rejected: [rejected("A", bpm: 900)]), summary(rejected: [rejected("A", bpm: 900), rejected("B", bpm: 9)]),
             "1 song not imported", "2 songs not imported")
        ]
        for (one, two, singular, plural) in expected {
            XCTAssertEqual(one.rows.filter { !$0.isIndented }.map(\.text), [singular])
            XCTAssertEqual(two.rows.filter { !$0.isIndented }.map(\.text), [plural])
        }
        XCTAssertEqual(summary(withoutBase: ["Highway Star", " ", "Odd Song", "Three"]).rows.map(\.sub),
                       ["Highway Star, Untitled song and 2 more"])
    }

    func testNessunaRigaAZero() {
        XCTAssertEqual(summary().rows, [])
        XCTAssertEqual(summary(isRestore: true, songs: 5, shows: 2).rows.map(\.text), ["5 songs imported", "2 shows imported"],
                       "dopo un ripristino niente righe di quello che c'era")
        XCTAssertEqual(summary(songsSame: 1).rows.map(\.text), ["1 song already here, the same"], "niente «0 songs imported»")
    }

    /// A475 (28/12/2026; mandato A475, par. 4.2) — quello che coprivano solo le prove tolte: due nomi soli, senza «and N more»;
    /// due nomi vuoti di fila; i conti uguali a quelli di `CatalogTotalText`.
    func testINomiDelleBasiEIConti() {
        XCTAssertEqual(summary(withoutBase: ["Highway Star", "Odd Song"], bases: 1).rows,
                       [row("2 backing tracks not imported", sub: "Highway Star, Odd Song", amber: true,
                            icon: "exclamationmark.triangle"),
                        row("1 backing track imported", icon: "waveform")])
        XCTAssertEqual(summary(withoutBase: ["Highway Star", "", "  ", "Odd Song", "E"]).rows.map(\.sub),
                       ["Highway Star, Untitled song and 3 more"])
        for count in [1, 2, 9] {
            XCTAssertEqual(CatalogTotalText.songs(count), ImportSheetText.songs(count))
            XCTAssertEqual(CatalogTotalText.shows(count), ImportSheetText.shows(count))
        }
    }

    /// Seguito 1, par. 2 — quello che viene dal file non ferma l'app.
    func testUnRisultatoAssurdoNonFermaLApp() {
        let long = String(repeating: "x", count: 200_000)
        let out = [Double.nan, .infinity, -1e308, 1e19].map { rejected(long, bpm: $0) }
        let show = ImportShortenedShow(name: long, originalCount: .max, remainingCount: .min,
                                       removed: [ImportRemovedSong(position: .max, name: long)])
        let extreme = summary(rejected: out, shortened: [show], withoutBase: Array(repeating: long, count: 100),
                              settings: .importedWithSkipped(.max), songs: .max, songsReplaced: .max, songsKept: .max,
                              songsSame: .max, shows: .max, showsReplaced: .max, showsKept: .max, showsSame: .max,
                              bases: .max)
        XCTAssertEqual(extreme.heading, .importComplete)
        XCTAssertEqual(extreme.rows.count, 1 + 4 + 1 + 1 + 1 + 9)
        let negative = summary(songs: .min, songsKept: -1, showsSame: -1, bases: .min)
        XCTAssertEqual(negative.heading, .nothingImported)
        XCTAssertEqual(negative.rows, [])
    }
}
