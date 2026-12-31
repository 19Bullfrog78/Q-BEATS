import XCTest

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1, TAPPA 2 (28/12/2026) — IL RISULTATO DELL'IMPORT: IL BANCO ===
// Mandato A474, par. 4.5: i tre esiti della testata coi casi di CD021 _2 §2. I testi attesi sono scritti per intero.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 3) — prima anche l'ordine e i testi delle righe (`ImportResultSummary.rows`),
// che non ci sono piu': le pagine del risultato le guarda PagineRisultatoA476Tests.swift.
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

    // MARK: 4.2 — la testata

    func testITreEsitiCoiCasiDelBrief() {
        // Le righe della tabella «I casi del brief» in cui «Import» si puo' toccare.
        XCTAssertEqual(summary(settings: .imported, songsSame: 48, showsSame: 6).heading, .importComplete,
                       "tutto uguale, impostazioni accese a mano")
        XCTAssertEqual(summary(settings: .notImported, songsKept: 17, songsSame: 12).heading, .nothingChanged,
                       "lo stesso, impostazioni non valide")
        XCTAssertEqual(summary(songsReplaced: 1, songsKept: 16).heading, .importComplete, "una su «Backup»")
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

    // MARK: 4.3 — i conti

    /// I conti delle pagine sono quelli della libreria (`CatalogTotalText`).
    func testIContiSonoQuelliDellaLibreria() {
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
        let entered = ImportResultShow(show: A476.show(long, []), shortened: show)
        let items = ImportResultItems(songsImported: [], songsReplaced: [], songsKept: [], showsImported: [entered],
                                      showsReplaced: [], showsKept: [])
        let pages = ImportResultPages(summary: extreme, items: items), first = pages.firstPage()
        for row in [first.imported, first.replaced, first.keptYours] {
            XCTAssertEqual(row?.detail?.text, "\(Int.max) songs \u{00B7} \(Int.max) shows")
        }
        XCTAssertEqual(first.imported?.notices.map(\.text), ["1 incomplete show"])
        XCTAssertEqual(first.alreadyHere?.text, "\(Int.max) songs \u{00B7} \(Int.max) shows already on this device")
        XCTAssertEqual(first.appSettings?.notices.map(\.text), ["Imported \u{00B7} \(Int.max) not valid, skipped"])
        XCTAssertEqual(first.audio?.detail?.text, "\(Int.max) backing tracks")
        XCTAssertEqual(pages.notImported().count, 4)
        XCTAssertEqual(pages.audio()?.rows.count, 100)
        XCTAssertEqual(pages.imported().shows?.rows.first?.spoken.isEmpty, false)
        let negative = summary(songs: .min, songsKept: -1, showsSame: -1, bases: .min)
        XCTAssertEqual(negative.heading, .nothingImported)
        let none = ImportResultPages(summary: negative, items: ImportResultItems(
            songsImported: [], songsReplaced: [], songsKept: [], showsImported: [], showsReplaced: [], showsKept: []))
        for row in [none.firstPage().imported, none.firstPage().keptYours, none.firstPage().audio] { XCTAssertNil(row) }
        XCTAssertNil(none.firstPage().alreadyHere)
    }
}
