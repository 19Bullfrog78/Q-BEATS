import XCTest

// === A467 SEGUITO 2 (18/12/2026) — IL NUMERO DEI TROVATI SOTTO «SHOWS», LE PROVE DEL BANCO ===
// Seguito 2 di A467, par. 5: a) la riga sotto «Shows» (par. 2.2 a; CD016 §2.1; punto 163, Mauro 18/12 16:26: «A»),
// `CatalogTotalText.shows(_:found:searchText:libraryNotLoaded:)`; b) i trovati presi da `ShowSearch.filter`, come la
// lista (par. 2.2 b). La tastiera in Q-Live › Shows (2.1) e le viste (2.2 c, d, f) stanno nelle viste: nel referto,
// «letto». Le prove del totale di oggi restano dove sono (ShowSenzaNomeETotaliTests, A464Seguito3Tests), invariate.

private func seguito2Show(_ name: String) -> Setlist {
    Setlist(id: UUID(), name: name, date: Date(timeIntervalSince1970: 1_700_000_000), songIDs: [])
}

// MARK: - a) la riga sotto «Shows» (par. 2.2 a)

final class ShowCountLineTests: XCTestCase {

    private func line(_ total: Int, found: Int, searchText: String, libraryNotLoaded: Bool = false) -> String? {
        CatalogTotalText.shows(total, found: found, searchText: searchText, libraryNotLoaded: libraryNotLoaded)
    }

    func testT01WithAnEmptyFieldTheLineIsTheTotalSignedOnDecember12() {
        XCTAssertEqual(line(18, found: 18, searchText: ""), "18 shows")
        XCTAssertEqual(line(1, found: 1, searchText: ""), "1 show")
        XCTAssertEqual(line(0, found: 0, searchText: ""), "0 shows")
    }

    func testT02WithTextInTheFieldTheLineIsTheFoundOverTheTotal() {
        XCTAssertEqual(line(18, found: 5, searchText: "unti"), "5 of 18 shows")
        XCTAssertEqual(line(18, found: 1, searchText: "sagra d"), "1 of 18 shows")
        XCTAssertEqual(line(18, found: 0, searchText: "zzz"), "0 of 18 shows")
    }

    func testT03WithOneShowInAllThePluralIsDecidedByTheTotal() {
        XCTAssertEqual(line(1, found: 1, searchText: "fes"), "1 of 1 show")
        XCTAssertEqual(line(1, found: 0, searchText: "zzz"), "0 of 1 show")
    }

    func testT04WithTheLibraryNotLoadedThereIsNoLine() {
        for text in ["", "unti"] {
            XCTAssertNil(line(0, found: 0, searchText: text, libraryNotLoaded: true), "campo «\(text)»")
            XCTAssertNil(line(18, found: 5, searchText: text, libraryNotLoaded: true), "campo «\(text)»")
        }
    }

    func testT05TheLineIsTheTotalOfTodayWhenTheFieldIsEmpty() {
        for count in [0, 1, 2, 16, 18] {
            XCTAssertEqual(line(count, found: count, searchText: ""),
                           CatalogTotalText.shows(count, libraryNotLoaded: false), "totale \(count)")
        }
    }
}

// MARK: - b) i trovati sono le schede della lista (par. 2.2 b)

final class ShowCountLineFollowsTheListTests: XCTestCase {

    private let shows = [seguito2Show(""), seguito2Show("   "), seguito2Show("Festa")]

    /// La riga come la compongono le due viste: i trovati contati sulla lista filtrata da `ShowSearch.filter`.
    private func lineAsTheViewsDo(_ searchText: String) -> String? {
        let visible = ShowSearch.filter(shows, searchText: searchText)
        return CatalogTotalText.shows(shows.count, found: visible.count, searchText: searchText, libraryNotLoaded: false)
    }

    func testT06TheFoundAreTheCardsOfTheFilteredList() {
        XCTAssertEqual(lineAsTheViewsDo("unti"), "2 of 3 shows")
        XCTAssertEqual(lineAsTheViewsDo("fes"), "1 of 3 shows")
        XCTAssertEqual(lineAsTheViewsDo("zzz"), "0 of 3 shows")
    }

    func testT07WithAnEmptyFieldTheListIsWholeAndTheLineIsTheTotal() {
        XCTAssertEqual(ShowSearch.filter(shows, searchText: "").count, 3)
        XCTAssertEqual(lineAsTheViewsDo(""), "3 shows")
    }

    func testT08AFieldOfOnlySpacesIsNotEmptyAndTheLineSaysWhatTheListSays() {
        // Verifica del referee su CD016, R3: gli spazi contano. Uno spazio: i due «Untitled show» (la scheda ha uno
        // spazio nel nome), non «Festa». Tre spazi: nessuno.
        XCTAssertEqual(ShowSearch.filter(shows, searchText: " ").count, 2)
        XCTAssertEqual(lineAsTheViewsDo(" "), "2 of 3 shows")
        XCTAssertEqual(ShowSearch.filter(shows, searchText: "   ").count, 0)
        XCTAssertEqual(lineAsTheViewsDo("   "), "0 of 3 shows")
    }
}
