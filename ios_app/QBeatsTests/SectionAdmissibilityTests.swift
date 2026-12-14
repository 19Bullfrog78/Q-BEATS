import XCTest

// === A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — banco dell'ammissibile (mandato, par. 5 a, b, c, f) ===
// L'ammissibile campo per campo (gli estremi e appena fuori), l'ordine delle violazioni e il «+N more», la durata 0 di
// una sezione non ammessa; i testi di CD006 _3 a byte; la funzione dei numeri a schermo; i passi dell'editor.

final class SectionAdmissibilityTests: XCTestCase {

    // A462 (13/12/2026; mandato A462, par. 2.5 e 4) — gli accenti sono il sesto campo dell'ammissibile: una sezione e'
    // ammessa solo con tanti accenti quanti i battiti. Prima questo aiuto dava sempre [2, 1, 1, 1], anche col metro 1 e
    // col metro 16 (`testMeterBounds`, che li vuole ammessi): ora da' un accento e poi battiti, della lunghezza del
    // metro, quando il metro e' dentro i limiti; col metro fuori resta [2, 1, 1, 1] (D1: conta solo il metro). Con 4
    // battiti il motivo e' quello di prima.
    private func sec(name: String = "Verse", bpm: Double = 120, bpb: UInt32 = 4, unit: UInt32 = 4, reps: Int = 4,
                     subdiv: UInt8 = 1, swing: Double = 0.5) -> SongSection {
        let accents: [UInt8] = SectionAdmissibility.isAdmissibleBeatsPerBar(bpb)
            ? [2] + Array(repeating: 1, count: Int(bpb) - 1)
            : [2, 1, 1, 1]
        return SongSection(name: name, bpm: bpm, beatsPerBar: bpb, beatUnit: unit, repetitions: reps, notes: "",
                           accentPattern: accents, subdivisionMultiplier: subdiv, swingRatio: swing)
    }

    private func song(_ name: String, _ sections: [SongSection]) -> Song {
        Song(id: UUID(), name: name, sections: sections, countIn: 0, backtrackFilename: nil)
    }

    private func fields(_ s: SongSection) -> [AdmissibleField] {
        SectionAdmissibility.violations(of: s).map(\.field)
    }

    // MARK: - a) BPM

    func testBPMLowerBoundAndBelow() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(bpm: 20)))
        for bad in [19.999, 0, -1] {
            XCTAssertFalse(SectionAdmissibility.isAdmissible(sec(bpm: bad)), "bpm \(bad)")
            XCTAssertEqual(fields(sec(bpm: bad)), [.bpm], "bpm \(bad)")
        }
    }

    func testBPMUpperBound500IsAdmitted() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(bpm: 500)))
        XCTAssertTrue(SectionAdmissibility.isAdmissibleBPM(500))
        XCTAssertEqual(fields(sec(bpm: 500)), [])
    }

    func testBPMAboveUpperBoundAndNotFinite() {
        for bad in [500.001, 1e19, Double.greatestFiniteMagnitude, Double.nan, Double.infinity, -Double.infinity] {
            XCTAssertFalse(SectionAdmissibility.isAdmissible(sec(bpm: bad)), "bpm \(bad)")
            XCTAssertEqual(fields(sec(bpm: bad)), [.bpm], "bpm \(bad)")
        }
    }

    func testBPMNonIntegerInsideIsAdmitted() {
        for good in [110.5, 20.0001, 499.5, 120] {
            XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(bpm: good)), "bpm \(good)")
        }
    }

    // MARK: - a) Meter, Repeat, Subdivision

    func testMeterBounds() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(bpb: 1)))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(bpb: 16)))
        for bad in [0, 17, UInt32.max] as [UInt32] {
            XCTAssertEqual(fields(sec(bpb: bad)), [.meter], "beatsPerBar \(bad)")
        }
        // beatUnit non si controlla.
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(unit: 0)))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(unit: 17)))
    }

    func testRepeatBoundsAndLoop() {
        for good in [-1, 1, 999] {
            XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(reps: good)), "repetitions \(good)")
        }
        for bad in [Int.min, -2, 0, 1000, Int.max] {
            XCTAssertEqual(fields(sec(reps: bad)), [.repetitions], "repetitions \(bad)")
        }
    }

    func testSubdivisionBounds() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(subdiv: 1)))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(subdiv: 4)))
        for bad in [0, 5, 255] as [UInt8] {
            XCTAssertEqual(fields(sec(subdiv: bad)), [.subdivision], "subdivision \(bad)")
        }
    }

    // MARK: - a) Swing, con suddivisione 1 e 2

    func testSwingBoundsWithSubdivisionTwo() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(subdiv: 2, swing: 0.5)))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(subdiv: 2, swing: 0.75)))
        for bad in [0.4999, 0.7501, -1, 1e19] {
            XCTAssertEqual(fields(sec(subdiv: 2, swing: bad)), [.swing], "swing \(bad)")
        }
    }

    func testSwingOutsideIsRejectedWithSubdivisionOne() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(subdiv: 1, swing: 0.5)))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(sec(subdiv: 1, swing: 0.75)))
        for bad in [0.4999, 0.7501, -1, 1e19, 0.9] {
            XCTAssertFalse(SectionAdmissibility.isAdmissible(sec(subdiv: 1, swing: bad)), "swing \(bad)")
            XCTAssertEqual(fields(sec(subdiv: 1, swing: bad)), [.swing], "swing \(bad)")
        }
    }

    // MARK: - a) L'ordine delle violazioni, il «+N more», la canzone

    func testViolationOrderAcrossThreeSectionsAndMoreCount() throws {
        let s0 = sec(name: "Intro", bpm: 120)                                        // ammessa
        let s1 = sec(name: "Verse", bpm: 640, bpb: 19, reps: 0, subdiv: 6, swing: 0.9)   // tutte e cinque
        let s2 = sec(name: "Chorus", bpm: 12, subdiv: 5)                             // BPM, Subdivision
        let s = song("Three", [s0, s1, s2])
        let all = SectionAdmissibility.violations(of: s)
        XCTAssertEqual(all.map(\.field), [.bpm, .meter, .repetitions, .subdivision, .swing, .bpm, .subdivision])
        XCTAssertEqual(all.map(\.sectionIndex), [1, 1, 1, 1, 1, 2, 2])
        XCTAssertEqual(all.first?.sectionName, "Verse")
        let summary = try XCTUnwrap(SectionAdmissibility.summary(of: s))
        XCTAssertEqual(summary.first.value, .bpm(640))
        XCTAssertEqual(summary.others, 6)
        XCTAssertFalse(SectionAdmissibility.isAdmissible(s))
        XCTAssertEqual(AdmissibilityText.rejectedSongLine(first: summary.first, others: summary.others),
                       "BPM 640 \u{00B7} allowed 20\u{2013}500 \u{00B7} +6 more")
    }

    func testSongWithoutSectionsAndAllAdmittedSong() {
        XCTAssertTrue(SectionAdmissibility.isAdmissible(song("Empty", [])))
        XCTAssertNil(SectionAdmissibility.summary(of: song("Empty", [])))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(song("Ok", [sec(), sec(bpm: 500), sec(reps: -1)])))
        XCTAssertEqual(SectionAdmissibility.notAdmittedCount([song("Ok", [sec()]), song("No", [sec(bpm: 640)]),
                                                              song("No2", [sec(), sec(bpb: 0)])]), 2)
    }

    func testDurationOfANotAdmittedSectionIsZero() {
        XCTAssertEqual(sec(bpm: 120, bpb: 4, reps: 2).estimatedDurationSeconds, 4.0, accuracy: 1e-9)
        XCTAssertEqual(sec(bpm: 0).estimatedDurationSeconds, 0)
        XCTAssertEqual(sec(bpm: 640).estimatedDurationSeconds, 0)
        XCTAssertEqual(sec(bpm: 1e-9).estimatedDurationSeconds, 0)
        XCTAssertEqual(sec(bpb: 17).estimatedDurationSeconds, 0)
        XCTAssertEqual(sec(reps: Int.max).estimatedDurationSeconds, 0)
        XCTAssertEqual(sec(subdiv: 2, swing: 0.9).estimatedDurationSeconds, 0)
        let mixed = song("Mixed", [sec(bpm: 120, bpb: 4, reps: 2), sec(bpm: 640)])
        XCTAssertEqual(mixed.estimatedDurationSeconds, 4.0, accuracy: 1e-9)
    }

    // MARK: - b) I testi a byte

    private func line(_ value: AdmissibilityValue) -> String {
        AdmissibilityText.violationLine(value)
    }

    private func utf8(_ s: String) -> [UInt8] { Array(s.utf8) }

    func testGroupTextsBytes() {
        XCTAssertEqual(utf8(AdmissibilityText.songsNotImported(1)), utf8("1 song not imported"))
        XCTAssertEqual(utf8(AdmissibilityText.songsNotImported(2)), utf8("2 songs not imported"))
        XCTAssertEqual(utf8(AdmissibilityText.nothingImported), utf8("Nothing imported"))
    }

    func testViolationLinesBytes() {
        // Il trattino U+2013 e' E2 80 93; il punto U+00B7 e' C2 B7; il segno U+00D7 e' C3 97.
        XCTAssertEqual(utf8(line(.bpm(640))), utf8("BPM 640 \u{00B7} allowed 20\u{2013}500"))
        let head: [UInt8] = [0x42, 0x50, 0x4D, 0x20, 0x36, 0x34, 0x30, 0x20, 0xC2, 0xB7, 0x20]
        let dash: [UInt8] = [0xE2, 0x80, 0x93]
        let expected: [UInt8] = head + utf8("allowed 20") + dash + utf8("500")
        XCTAssertEqual(utf8(line(.bpm(640))), expected)
        XCTAssertEqual(utf8(line(.bpm(12))), utf8("BPM 12 \u{00B7} allowed 20\u{2013}500"))
        XCTAssertEqual(utf8(line(.meter(beatsPerBar: 19, beatUnit: 4))),
                       utf8("Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats"))
        XCTAssertEqual(utf8(line(.subdivision(6))), utf8("Subdivision \u{00D7}6 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}4"))
        XCTAssertEqual(utf8(line(.subdivision(6))).filter { $0 == 0xC3 }.count, 3)
        XCTAssertEqual(utf8(line(.swing(0.9))), utf8("Swing 90% \u{00B7} allowed 50\u{2013}75%"))
        XCTAssertEqual(utf8(line(.repetitions(0))), utf8("Repeat \u{00D7}0 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999"))
        XCTAssertEqual(utf8(AdmissibilityText.moreSuffix(2)), utf8(" \u{00B7} +2 more"))
        XCTAssertEqual(AdmissibilityText.moreSuffix(0), "")
    }

    func testShowTextsBytes() {
        XCTAssertEqual(utf8(AdmissibilityText.showShortened(name: "Sagra", remaining: 11, original: 12)),
                       utf8("Sagra \u{00B7} 11 of 12 songs"))
        XCTAssertEqual(utf8(AdmissibilityText.showWithout([(position: 5, name: "Highway Star")])),
                       utf8("Without #5 Highway Star"))
        XCTAssertEqual(utf8(AdmissibilityText.showWithout([(position: 5, name: "Highway Star"),
                                                           (position: 9, name: "Odd Song")])),
                       utf8("Without #5 Highway Star, #9 Odd Song"))
        XCTAssertEqual(utf8(AdmissibilityText.showWithout([(position: 5, name: "Highway Star"),
                                                           (position: 9, name: "Odd Song"),
                                                           (position: 11, name: "Slow One")])),
                       utf8("Without #5 Highway Star and 2 more"))
    }

    func testUnavailableTextsBytes() {
        let chorus = AdmissibilityViolation(sectionIndex: 1, sectionName: "Chorus", value: .bpm(640))
        let untitled = AdmissibilityViolation(sectionIndex: 0, sectionName: "", value: .bpm(640))
        XCTAssertEqual(utf8(AdmissibilityText.listLine(chorus)), utf8("Unavailable: BPM 640 \u{00B7} allowed 20\u{2013}500"))
        XCTAssertEqual(utf8(AdmissibilityText.unavailable), utf8("Unavailable"))
        XCTAssertEqual(utf8(AdmissibilityText.fixIt), utf8("Fix it to play this song."))
        XCTAssertEqual(utf8(AdmissibilityText.editorDetail(chorus)), utf8("Chorus \u{00B7} BPM 640 \u{00B7} allowed 20\u{2013}500"))
        XCTAssertEqual(utf8(AdmissibilityText.editorDetail(untitled)),
                       utf8("Untitled section \u{00B7} BPM 640 \u{00B7} allowed 20\u{2013}500"))
    }

    /// Il valore di una violazione non sembra mai ammesso; 1e19 si scrive senza chiudere l'app.
    func testViolationValueNeverLooksAdmitted() {
        XCTAssertEqual(line(.bpm(19.999)), "BPM 19.999 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.bpm(500.4)), "BPM 500.4 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.bpm(19.9999)), "BPM 19.999 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.bpm(500.0004)), "BPM 500.001 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.bpm(500.001)), "BPM 500.001 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.swing(0.7501)), "Swing 75.01% \u{00B7} allowed 50\u{2013}75%")
        XCTAssertEqual(line(.swing(0.4999)), "Swing 49.99% \u{00B7} allowed 50\u{2013}75%")
        XCTAssertEqual(line(.bpm(1e19)), "BPM 1e+19 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.bpm(-1)), "BPM -1 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(line(.bpm(0)), "BPM 0 \u{00B7} allowed 20\u{2013}500")
        // Nessuno di questi testi ha come valore un numero dentro i limiti.
        for v in [19.999, 19.9999, 19.99999999, 500.0000001, 500.4, 1e19, Double.greatestFiniteMagnitude,
                  Double.nan, Double.infinity, -1e19] {
            let text = line(.bpm(v))
            let valuePart = text.dropFirst(4).prefix { $0 != " " }
            if let n = Double(String(valuePart)) {
                XCTAssertFalse(SectionAdmissibility.bpmRange.contains(n), "bpm \(v) scritto \(valuePart)")
            }
        }
        XCTAssertEqual(line(.repetitions(Int.min)), "Repeat \u{00D7}\(Int.min) \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999")
        XCTAssertEqual(line(.meter(beatsPerBar: UInt32.max, beatUnit: 4)),
                       "Meter 4294967295/4 \u{00B7} allowed 1\u{2013}16 beats")
    }

    // MARK: - c) La funzione dei numeri a schermo

    func testScreenNumberSameAsTodayForAdmittedValues() {
        for v in [20.0, 120, 180.5, 499.5, 500, 110.5, 20.4, 499.9] {
            XCTAssertEqual(ScreenNumber.text(v, .rounded), "\(Int(v.rounded()))", "rounded \(v)")
            XCTAssertEqual(ScreenNumber.text(v, .truncated), "\(Int(v))", "truncated \(v)")
        }
        XCTAssertEqual(ScreenNumber.text(180.5, .rounded), "181")
        XCTAssertEqual(ScreenNumber.text(180.5, .truncated), "180")
        XCTAssertEqual(ScreenNumber.text(20, .rounded), "20")
        XCTAssertEqual(ScreenNumber.text(500, .rounded), "500")
        XCTAssertEqual(ScreenNumber.text(120, .truncated), "120")
        // Lo swing ×100 come oggi (SectionEditorView: `Int(swingRatio * 100)`).
        XCTAssertEqual(ScreenNumber.text(0.66 * 100, .truncated), "\(Int(0.66 * 100))")
    }

    func testScreenNumberNeverStopsTheApp() {
        XCTAssertEqual(ScreenNumber.text(1e19, .rounded), "1e+19")
        XCTAssertEqual(ScreenNumber.text(-1e19, .truncated), "-1e+19")
        XCTAssertEqual(ScreenNumber.text(Double.greatestFiniteMagnitude, .rounded), "\(Double.greatestFiniteMagnitude)")
        XCTAssertEqual(ScreenNumber.text(Double.infinity, .truncated), "inf")
        XCTAssertEqual(ScreenNumber.text(-Double.infinity, .rounded), "-inf")
        XCTAssertEqual(ScreenNumber.text(Double.nan, .rounded), "nan")
        // Ai bordi del campo di Int.
        XCTAssertEqual(ScreenNumber.text(9_223_372_036_854_775_808.0, .truncated), "9.223372036854776e+18")
        XCTAssertEqual(ScreenNumber.text(-9_223_372_036_854_775_808.0, .truncated), "\(Int.min)")
        XCTAssertEqual(ScreenNumber.text(1e18, .rounded), "1000000000000000000")
    }

    // MARK: - f) I passi dell'editor

    func testBPMStepsFromOutsideWriteTheNearestLimit() {
        XCTAssertEqual(SectionEditorSteps.steppedBPM(640, by: -1), 500)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(640, by: 1), 500)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(12, by: 1), 20)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(12, by: -1), 20)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(1e19, by: -1), 500)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(-1, by: 1), 20)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(.nan, by: 1), 20)
    }

    func testBPMStepsInsideTheLimits() {
        XCTAssertEqual(SectionEditorSteps.steppedBPM(120, by: 1), 121)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(120, by: -1), 119)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(500, by: 1), 500)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(499.5, by: 1), 500)
        XCTAssertEqual(SectionEditorSteps.steppedBPM(20, by: -1), 20)
        XCTAssertTrue(SectionEditorSteps.acceptsTypedBPM(500))
        XCTAssertTrue(SectionEditorSteps.acceptsTypedBPM(20))
        XCTAssertFalse(SectionEditorSteps.acceptsTypedBPM(501))
        XCTAssertFalse(SectionEditorSteps.acceptsTypedBPM(19))
    }

    func testRepeatSteps() {
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(1500, by: 1), 999)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(1500, by: -1), 999)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(Int.max, by: -1), 999)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(70, by: 1), 70)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(70, by: -1), 69)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(999, by: 1), 999)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(-1, by: 1), 1)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(-1, by: -1), 1)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(0, by: 1), 1)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(64, by: 1), 64)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(1, by: -1), 1)
        XCTAssertEqual(SectionEditorSteps.steppedRepetitions(8, by: 1), 9)
    }
}
