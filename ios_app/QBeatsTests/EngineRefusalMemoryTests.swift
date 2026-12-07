import XCTest

// === A452 · FASE 1 — banco della memoria dei rifiuti del motore (mandato A452, B.9 e par. 5 b; banco Models) ===
// La regola di `EngineRefusalMemory`: la riga «[Q-BEATS][DOMINIO]» esce solo al primo rifiuto di un valore.
// Gli attesi sono scritti uno per uno dal testo della regola (mandato A452, B.9), non ricavati dal tipo:
//  · il primo rifiuto di un valore: riga;
//  · lo stesso valore di nuovo: niente;
//  · un valore diverso: riga (la memoria tiene solo l'ultimo: tornando al valore di prima la riga esce ancora);
//  · un «accettato» in mezzo non cambia niente;
//  · due NaN di fila: una riga sola (uguali bit per bit);
//  · le quattro grandezze non si toccano fra loro.
// I valori sono scelti a mano e la regola non li guarda: questo banco non conosce il dominio del motore
// (core_engine/EngineDomain.h), e l'esito («accettato» o «rifiutato») lo riceve già deciso, scritto riga per riga.
// Nella sequenza lunga alcuni valori (1000, 17, 0, −1) sono anche fuori dal dominio vero, per somigliare a un
// registro reale: il banco non ne dipende, e passerebbe uguale con qualunque altro numero.

final class EngineRefusalMemoryTests: XCTestCase {

    private let quantities: [EngineRefusalMemory.Quantity] = [.tempo, .meter, .sampleRate, .startBeat]

    // MARK: - Le quattro grandezze e i loro nomi

    func testTheFourQuantitiesAndTheirLogNames() {
        XCTAssertEqual(EngineRefusalMemory.Quantity.allCases.count, 4)
        XCTAssertEqual(EngineRefusalMemory.Quantity.tempo.rawValue, "tempo")
        XCTAssertEqual(EngineRefusalMemory.Quantity.meter.rawValue, "metro")
        XCTAssertEqual(EngineRefusalMemory.Quantity.sampleRate.rawValue, "frequenza")
        XCTAssertEqual(EngineRefusalMemory.Quantity.startBeat.rawValue, "inizio")
    }

    // MARK: - Il primo rifiuto, lo stesso valore, un valore diverso

    func testFirstRefusalOfAValueWritesTheLine() {
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false), "\(quantity): il primo rifiuto scrive la riga")
        }
    }

    func testFirstRefusalOfZeroWritesTheLine() {
        // La memoria vuota non è «zero»: anche il primo rifiuto di 0 scrive la riga.
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 0.0, accepted: false), "\(quantity)")
        }
    }

    func testSameValueAgainWritesNothing() {
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false))
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: false), "\(quantity): lo stesso valore, niente")
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: false), "\(quantity): e nemmeno la terza volta")
        }
    }

    func testDifferentValueWritesTheLine() {
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false))
            XCTAssertTrue(memory.note(quantity, value: 8.5, accepted: false), "\(quantity): un valore diverso, riga")
            XCTAssertFalse(memory.note(quantity, value: 8.5, accepted: false), "\(quantity): di nuovo il secondo, niente")
        }
    }

    func testTheMemoryKeepsOnlyTheLastRefusedValue() {
        // 7,5 poi 8,5 poi di nuovo 7,5: la memoria tiene l'ultimo (8,5), quindi 7,5 è «diverso» e la riga esce.
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false))
            XCTAssertTrue(memory.note(quantity, value: 8.5, accepted: false))
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false), "\(quantity): tornando al primo, riga")
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: false), "\(quantity)")
        }
    }

    // MARK: - Un «accettato» non tocca la memoria

    func testAcceptedNeverWritesTheLine() {
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertFalse(memory.note(quantity, value: 120.0, accepted: true), "\(quantity): un accettato non scrive")
            XCTAssertFalse(memory.note(quantity, value: 120.0, accepted: true), "\(quantity)")
        }
    }

    func testAcceptedInBetweenChangesNothing() {
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false))
            // un accettato di un altro valore, e uno dello stesso valore: la memoria resta a 7,5
            XCTAssertFalse(memory.note(quantity, value: 120.0, accepted: true))
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: true))
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: false), "\(quantity): dopo un accettato lo stesso rifiuto non riscrive")
            XCTAssertTrue(memory.note(quantity, value: 8.5, accepted: false), "\(quantity): un valore diverso scrive ancora")
        }
    }

    func testAcceptedDoesNotBecomeTheRememberedValue() {
        // Un accettato di 120 non entra in memoria: il primo rifiuto di 120 scrive la riga.
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertFalse(memory.note(quantity, value: 120.0, accepted: true))
            XCTAssertTrue(memory.note(quantity, value: 120.0, accepted: false), "\(quantity)")
        }
    }

    // MARK: - Uguali bit per bit

    func testTwoNaNInARowWriteOneLine() {
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: Double.nan, accepted: false), "\(quantity): il primo NaN, riga")
            XCTAssertFalse(memory.note(quantity, value: Double.nan, accepted: false), "\(quantity): il secondo NaN, niente")
            XCTAssertFalse(memory.note(quantity, value: Double.nan, accepted: false), "\(quantity)")
        }
    }

    func testNaNWithDifferentBitsAreDifferentValues() {
        // Due NaN coi bit diversi non sono «lo stesso valore»: la regola è bit per bit.
        let first = Double(bitPattern: 0x7FF8_0000_0000_0000)
        let second = Double(bitPattern: 0x7FF8_0000_0000_0001)
        XCTAssertTrue(first.isNaN)
        XCTAssertTrue(second.isNaN)
        var memory = EngineRefusalMemory()
        XCTAssertTrue(memory.note(.tempo, value: first, accepted: false))
        XCTAssertTrue(memory.note(.tempo, value: second, accepted: false))
        XCTAssertFalse(memory.note(.tempo, value: second, accepted: false))
    }

    func testPositiveAndNegativeZeroAreDifferentValues() {
        // +0 e −0 sono uguali per `==` ma non bit per bit: due righe.
        var memory = EngineRefusalMemory()
        XCTAssertTrue(memory.note(.sampleRate, value: 0.0, accepted: false))
        XCTAssertTrue(memory.note(.sampleRate, value: -0.0, accepted: false))
        XCTAssertFalse(memory.note(.sampleRate, value: -0.0, accepted: false))
    }

    func testInfinitiesAndHugeValues() {
        var memory = EngineRefusalMemory()
        XCTAssertTrue(memory.note(.startBeat, value: Double.infinity, accepted: false))
        XCTAssertFalse(memory.note(.startBeat, value: Double.infinity, accepted: false))
        XCTAssertTrue(memory.note(.startBeat, value: -Double.infinity, accepted: false))
        XCTAssertTrue(memory.note(.startBeat, value: Double.greatestFiniteMagnitude, accepted: false))
        XCTAssertFalse(memory.note(.startBeat, value: Double.greatestFiniteMagnitude, accepted: false))
    }

    // MARK: - Le quattro grandezze non si toccano

    func testTheFourQuantitiesDoNotTouchEachOther() {
        var memory = EngineRefusalMemory()
        // lo stesso valore rifiutato per le quattro grandezze: quattro righe
        for quantity in quantities {
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false), "\(quantity): la sua prima riga")
        }
        // di nuovo: nessuna
        for quantity in quantities {
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: false), "\(quantity)")
        }
        // un valore nuovo sul tempo non riapre le altre tre
        XCTAssertTrue(memory.note(.tempo, value: 8.5, accepted: false))
        XCTAssertFalse(memory.note(.meter, value: 7.5, accepted: false))
        XCTAssertFalse(memory.note(.sampleRate, value: 7.5, accepted: false))
        XCTAssertFalse(memory.note(.startBeat, value: 7.5, accepted: false))
        // e il valore nuovo del tempo non è in memoria per le altre: lì è un primo rifiuto
        XCTAssertTrue(memory.note(.meter, value: 8.5, accepted: false))
        XCTAssertTrue(memory.note(.sampleRate, value: 8.5, accepted: false))
        XCTAssertTrue(memory.note(.startBeat, value: 8.5, accepted: false))
        XCTAssertFalse(memory.note(.tempo, value: 8.5, accepted: false))
    }

    func testEachQuantityAloneLeavesTheOthersEmpty() {
        // Per ogni grandezza: dopo i suoi rifiuti, il primo rifiuto di ognuna delle altre tre scrive ancora la riga.
        for quantity in quantities {
            var memory = EngineRefusalMemory()
            XCTAssertTrue(memory.note(quantity, value: 7.5, accepted: false))
            XCTAssertFalse(memory.note(quantity, value: 7.5, accepted: false))
            for other in quantities where other != quantity {
                XCTAssertTrue(memory.note(other, value: 7.5, accepted: false), "\(quantity) non tocca \(other)")
            }
        }
    }

    // MARK: - Una sequenza lunga, riga per riga

    func testASequenceLineByLine() {
        // (grandezza, valore, accettato, riga attesa)
        let steps: [(EngineRefusalMemory.Quantity, Double, Bool, Bool)] = [
            (.tempo,      1000.0, false, true),    // primo rifiuto
            (.tempo,      1000.0, false, false),   // lo stesso
            (.tempo,       120.0, true,  false),   // accettato
            (.tempo,      1000.0, false, false),   // lo stesso di prima dell'accettato
            (.tempo,         5.0, false, true),    // un altro
            (.meter,        17.0, false, true),    // un'altra grandezza
            (.tempo,         5.0, false, false),
            (.meter,        17.0, false, false),
            (.meter,         4.0, true,  false),
            (.meter,         0.0, false, true),
            (.sampleRate,    0.0, false, true),
            (.startBeat,    -1.0, false, true),
            (.startBeat,    -1.0, false, false),
            (.startBeat,    -2.0, false, true),
            (.startBeat,    -1.0, false, true),    // la memoria teneva -2
            (.sampleRate,    0.0, false, false),
        ]
        var memory = EngineRefusalMemory()
        for (index, step) in steps.enumerated() {
            XCTAssertEqual(memory.note(step.0, value: step.1, accepted: step.2), step.3, "passo \(index)")
        }
    }
}
