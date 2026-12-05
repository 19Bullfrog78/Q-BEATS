import XCTest

// === A448 · SEGUITO 2 (05/12/2026) — banco della pila dell'editor delle canzoni (Models/SongEditorStack.swift) ===
// La regola: dalla pila si tengono gli id fino al primo che non e' nella libreria, escluso. Le prove del mandato
// (par. 3): pila vuota, canzone presente, canzone assente, libreria vuota, due id col secondo assente, due id col primo
// assente, un id due volte nella pila; piu' l'ordine della libreria e un id presente sopra uno assente.

final class SongEditorStackTests: XCTestCase {

    private let a = UUID(uuidString: "00000000-0000-0000-0000-00000000000A")!
    private let b = UUID(uuidString: "00000000-0000-0000-0000-00000000000B")!
    private let c = UUID(uuidString: "00000000-0000-0000-0000-00000000000C")!

    // La pila resta uguale.

    func testEmptyStackStaysEmpty() {
        XCTAssertEqual(SongEditorStack.kept([], library: [a, b]), [])
        XCTAssertEqual(SongEditorStack.kept([], library: []), [])
    }

    func testSongStillInTheLibraryKeepsTheStack() {
        XCTAssertEqual(SongEditorStack.kept([a], library: [a, b]), [a])
    }

    func testSameIdTwiceStillInTheLibraryKeepsTheStack() {
        XCTAssertEqual(SongEditorStack.kept([a, a], library: [a]), [a, a])
    }

    func testTheOrderOfTheLibraryDoesNotCount() {
        XCTAssertEqual(SongEditorStack.kept([a, b], library: [b, a]), [a, b])
    }

    // La pila cambia.

    func testSongNoLongerInTheLibraryEmptiesTheStack() {
        XCTAssertEqual(SongEditorStack.kept([a], library: [b]), [])
    }

    func testEmptyLibraryEmptiesTheStack() {
        XCTAssertEqual(SongEditorStack.kept([a], library: []), [])
    }

    func testSecondIdMissingKeepsTheFirst() {
        XCTAssertEqual(SongEditorStack.kept([a, b], library: [a]), [a])
    }

    func testFirstIdMissingEmptiesTheStack() {
        XCTAssertEqual(SongEditorStack.kept([a, b], library: [b]), [])
    }

    func testSameIdTwiceMissingLeavesWhatIsBelow() {
        XCTAssertEqual(SongEditorStack.kept([b, a, a], library: [b]), [b])
    }

    func testAPresentIdAboveAMissingOneGoesToo() {
        XCTAssertEqual(SongEditorStack.kept([a, b, c], library: [a, c]), [a])
    }
}
