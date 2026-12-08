import XCTest

// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — le caselle degli accenti dell'editor (mandato, par. 5 f) ===
// `SectionAdmissibility.accentCellCount(beatsPerBar:)`: quante caselle di accento disegna l'editor di una sezione.
// Il metro se sta fra 0 e il massimo ammesso (16), se no il massimo: 0 → 0, 1 → 1, 16 → 16, 17 → 16,
// 4294967295 → 16. La vista (`AccentDisplay` in UI/QStage/SectionEditorView.swift) disegna quel numero; la vista
// non e' nel banco (il banco compila solo Models).
// ⚠️ CORRETTO A454 (08/12/2026; mandato A454, par. 2.8; BUGS, `TD-commenti-falsi-e-nomi-dopo-a445-e-a446`). Qui sopra
// «quante caselle di accento disegna l'editor di una sezione» e «La vista ... disegna quel numero» non valgono piu' da
// A446 per un metro fuori dai limiti: l'editor non disegna caselle (`SectionEditorSteps.accentArea`) e scrive «Pick a
// meter to see the accents.». Il numero resta il tetto delle caselle di `AccentDisplay`, come protezione.

final class AccentCellCountTests: XCTestCase {

    private func sec(bpb: UInt32) -> SongSection {
        SongSection(name: "Verse", bpm: 120, beatsPerBar: bpb, beatUnit: 4, repetitions: 4, notes: "",
                    accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    /// Dentro il metro ammesso (e lo 0): le caselle sono il metro.
    func testAccentCellCountInsideTheAdmittedMeterIsTheMeter() {
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: 0), 0)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: 1), 1)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: 16), 16)
        for beats in 0...16 {
            XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: beats), beats, "metro \(beats)")
        }
    }

    /// Sopra il massimo: le caselle sono il massimo, mai una per battito.
    func testAccentCellCountAboveTheMaximumIsTheMaximum() {
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: 17), 16)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: 4294967295), 16)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: Int.max), 16)
    }

    /// Il massimo e' quello dell'ammissibile, letto da `beatsPerBarRange` (il numero non si ripete nella funzione).
    func testAccentCellCountMaximumIsTheAdmissibleMeterUpperBound() {
        let limit = Int(SectionAdmissibility.beatsPerBarRange.upperBound)
        XCTAssertEqual(limit, 16)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: limit), limit)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: limit + 1), limit)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: 1_000), limit)
        // un negativo non arriva dall'editor (il metro e' UInt32): per la regola non sta fra 0 e il massimo
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: -1), limit)
    }

    /// Come lo chiama l'editor: `Int(section.beatsPerBar)` di una sezione, anche fuori misura.
    func testAccentCellCountFromASectionAsTheEditorCallsIt() {
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: Int(sec(bpb: 4).beatsPerBar)), 4)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: Int(sec(bpb: 0).beatsPerBar)), 0)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: Int(sec(bpb: 17).beatsPerBar)), 16)
        XCTAssertEqual(SectionAdmissibility.accentCellCount(beatsPerBar: Int(sec(bpb: 4294967295).beatsPerBar)), 16)
        // la sezione non cambia: e' solo quante caselle si vedono
        XCTAssertEqual(sec(bpb: 4294967295).beatsPerBar, 4294967295)
        XCTAssertFalse(SectionAdmissibility.isAdmissibleBeatsPerBar(sec(bpb: 4294967295).beatsPerBar))
    }
}
