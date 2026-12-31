import XCTest

// === A475 · FASE 1, MANDATO 6, PARTE C, PEZZO D2, TAPPA 2 (28/12/2026) — LA SFUMATURA DEL FOGLIO: IL BANCO ===
// Mandato A475, par. 3.3.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 3.2) — prima anche il tempo di `ImportSheetContent.make`, che non c'e' piu': il
// tempo delle pagine lo misura PagineImportA476Tests.swift.
final class FoglioImportTempoA475Tests: XCTestCase {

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
