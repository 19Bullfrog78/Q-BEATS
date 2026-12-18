import XCTest

// === A467 SEGUITO 1 (18/12/2026) — LA FINE DELLA LISTA E LA RICERCA, LE PROVE DEL BANCO ===
// Seguito 1 di A467, par. 5: a) la ricerca degli show cerca il nome che si legge sulla scheda (par. 2.1;
// DECISIONI_MAURO_2026-12-18, 3.1); b) l'altezza della sfumatura in fondo alla lista di Q-Live › Shows (par. 2.3 a;
// CD015 _2 §3.1). Il colore in tre punti, la linea, il metronomo e i commenti (2.2; 2.3 b-e) stanno nelle viste: nel
// referto, «letto».

private func seguito1Show(_ name: String) -> Setlist {
    Setlist(id: UUID(), name: name, date: Date(timeIntervalSince1970: 1_700_000_000), songIDs: [])
}

// MARK: - a) la ricerca degli show (par. 2.1)

final class ShowSearchTests: XCTestCase {

    private let empty = seguito1Show("")
    private let blank = seguito1Show("   ")
    private let festa = seguito1Show("Festa")

    func testS01AShowWithoutANameIsFoundByTheNameOnItsCard() {
        for text in ["untitle", "Untitled show", "UNTITLED", "show"] {
            XCTAssertTrue(ShowSearch.matches(empty, searchText: text), "nome vuoto, «\(text)»")
            XCTAssertTrue(ShowSearch.matches(blank, searchText: text), "nome di soli spazi, «\(text)»")
        }
    }

    func testS02ANamedShowIsFoundByItsOwnName() {
        XCTAssertTrue(ShowSearch.matches(festa, searchText: "fes"))
        XCTAssertFalse(ShowSearch.matches(festa, searchText: "untitled"))
    }

    func testS03AnEmptySearchKeepsEveryShow() {
        let shows = [empty, blank, festa]
        XCTAssertEqual(ShowSearch.filter(shows, searchText: "").map(\.id), shows.map(\.id))
        for show in shows {
            XCTAssertTrue(ShowSearch.matches(show, searchText: ""))
        }
    }

    func testS04TheFilterKeepsOnlyTheShowsFoundInTheirOrder() {
        let shows = [festa, empty, blank]
        XCTAssertEqual(ShowSearch.filter(shows, searchText: "untitle").map(\.id), [empty.id, blank.id])
        XCTAssertEqual(ShowSearch.filter(shows, searchText: "fes").map(\.id), [festa.id])
        XCTAssertEqual(ShowSearch.filter(shows, searchText: "zzz").map(\.id), [])
    }

    func testS05TheSavedNameDoesNotChange() {
        _ = ShowSearch.filter([empty, blank], searchText: "untitle")
        XCTAssertEqual(empty.name, "")
        XCTAssertEqual(blank.name, "   ")
    }
}

// MARK: - b) l'altezza della sfumatura (par. 2.3 a)

final class ListFadeHeightTests: XCTestCase {

    // Il fondo della parte che si vede, fisso; il fondo del contenuto = questo + quanto manca.
    private let viewportBottom: Double = 696

    private func height(missing: Double) -> Double? {
        ListContinuesBelow.fadeHeight(contentBottom: viewportBottom + missing, viewportBottom: viewportBottom)
    }

    func testF01TheMostIsTheStepOfACard() {
        XCTAssertEqual(ListContinuesBelow.fadeMaxHeight, 80)
    }

    func testF02HalfWayDownTheListTheFadeIs80() {
        XCTAssertEqual(height(missing: 500), 80)
        XCTAssertEqual(height(missing: 80), 80)
    }

    func testF03TheFadeShortensWithWhatIsMissing() {
        XCTAssertEqual(height(missing: 30), 30)
        XCTAssertEqual(height(missing: 16), 16)
    }

    func testF04WithinTheToleranceThereIsNoFade() {
        XCTAssertNil(height(missing: 1))
        XCTAssertNil(height(missing: 0.5))
        XCTAssertNil(height(missing: 0))
        XCTAssertNil(height(missing: -40), "lista corta: il contenuto finisce sopra il fondo")
    }

    func testF05WithoutAMeasureThereIsNoFade() {
        XCTAssertNil(ListContinuesBelow.fadeHeight(contentBottom: -.infinity, viewportBottom: viewportBottom))
        XCTAssertNil(ListContinuesBelow.fadeHeight(contentBottom: .nan, viewportBottom: viewportBottom))
        XCTAssertNil(ListContinuesBelow.fadeHeight(contentBottom: 1000, viewportBottom: .infinity))
    }

    func testF06TheFadeIsThereExactlyWhenTheListContinues() {
        for missing in [-40.0, 0, 0.5, 1, 1.5, 16, 30, 80, 500] {
            XCTAssertEqual(height(missing: missing) != nil,
                           ListContinuesBelow.continuesBelow(contentBottom: viewportBottom + missing,
                                                             viewportBottom: viewportBottom),
                           "manca \(missing)")
        }
    }
}
