import XCTest

// === A446 · CD007 NEL CODICE (01/12/2026) — il banco del mandato A446, par. 5 a-f, e del seguito 1, par. 3 ===
// «not valid» a schermo e il numero vero nel registro dell'import; «no songs»; il tempo al decimo; il campo BPM che
// scrive solo se l'utente ha cambiato il testo; le caselle o la riga; i pezzi degli a capo; la riga delle sezioni di
// EDIT SONG. I testi a byte. Tutte le prove sono sincrone: nessuna attesa.

final class CD007NelCodiceTests: XCTestCase {

    private func utf8(_ s: String) -> [UInt8] { Array(s.utf8) }

    private func screen(_ value: AdmissibilityValue) -> String { AdmissibilityText.screenLine(value) }

    private func violation(_ value: AdmissibilityValue, section: String = "Verse") -> AdmissibilityViolation {
        AdmissibilityViolation(sectionIndex: 0, sectionName: section, value: value)
    }

    private func sec(bpm: Double = 120, bpb: UInt32 = 4, unit: UInt32 = 4, reps: Int = 4) -> SongSection {
        SongSection(name: "Verse", bpm: bpm, beatsPerBar: bpb, beatUnit: unit, repetitions: reps, notes: "",
                    accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    // MARK: - I testi di CD007 _2, a byte

    func testCD007TextsBytes() {
        XCTAssertEqual(utf8(AdmissibilityText.notValid), [0x6E, 0x6F, 0x74, 0x20, 0x76, 0x61, 0x6C, 0x69, 0x64])
        XCTAssertEqual(utf8(AdmissibilityText.noSongs), [0x6E, 0x6F, 0x20, 0x73, 0x6F, 0x6E, 0x67, 0x73])
        XCTAssertEqual(utf8(AdmissibilityText.pickAMeter), utf8("Pick a meter to see the accents."))
        XCTAssertEqual(utf8(AdmissibilityText.notValidField(.bpm)), utf8("BPM not valid"))
        XCTAssertEqual(utf8(AdmissibilityText.notValidField(.swing)), utf8("Swing not valid"))
        XCTAssertEqual(utf8(AdmissibilityText.notValidField(.meter)), utf8("Meter not valid"))
        XCTAssertEqual(utf8(AdmissibilityText.notValidField(.repetitions)), utf8("Repeat not valid"))
        XCTAssertEqual(utf8(AdmissibilityText.notValidField(.subdivision)), utf8("Subdivision not valid"))
    }

    /// I nomi dei campi sono le parole con cui comincia la riga di oggi.
    func testFieldNamesAreTheFirstWordOfTheViolationLines() {
        let values: [AdmissibilityValue] = [.bpm(640), .meter(beatsPerBar: 19, beatUnit: 4), .repetitions(0),
                                            .subdivision(6), .swing(0.9)]
        for value in values {
            let line = AdmissibilityText.violationLine(value)
            XCTAssertTrue(line.hasPrefix(AdmissibilityText.fieldName(value.field) + " "), line)
        }
    }

    // MARK: - a) «not valid»

    func testBPMNotValidFromFiveDigits() {
        XCTAssertEqual(utf8(screen(.bpm(9999.999))), utf8("BPM 9999.999 \u{00B7} allowed 20\u{2013}500"))
        XCTAssertFalse(AdmissibilityText.isNotValid(.bpm(9999.999)))
        for v in [10000, -10000, 1e19, Double.greatestFiniteMagnitude, Double.infinity, -Double.infinity, Double.nan] {
            XCTAssertEqual(utf8(screen(.bpm(v))), utf8("BPM not valid \u{00B7} allowed 20\u{2013}500"), "bpm \(v)")
            XCTAssertTrue(AdmissibilityText.isNotValid(.bpm(v)), "bpm \(v)")
        }
        XCTAssertEqual(utf8(screen(.bpm(640))), utf8("BPM 640 \u{00B7} allowed 20\u{2013}500"))
        XCTAssertFalse(AdmissibilityText.isNotValid(.bpm(640)))
    }

    func testSwingNotValidFromFiveDigits() {
        XCTAssertEqual(utf8(screen(.swing(99.99))), utf8("Swing 9999% \u{00B7} allowed 50\u{2013}75%"))
        XCTAssertEqual(utf8(screen(.swing(100))), utf8("Swing not valid \u{00B7} allowed 50\u{2013}75%"))
        XCTAssertEqual(utf8(screen(.swing(Double.nan))), utf8("Swing not valid \u{00B7} allowed 50\u{2013}75%"))
        XCTAssertEqual(utf8(screen(.swing(0.9))), utf8("Swing 90% \u{00B7} allowed 50\u{2013}75%"))
    }

    func testMeterNotValidFromFiveDigits() {
        XCTAssertEqual(utf8(screen(.meter(beatsPerBar: 9999, beatUnit: 4))),
                       utf8("Meter 9999/4 \u{00B7} allowed 1\u{2013}16 beats"))
        for beats in [10000, UInt32.max] as [UInt32] {
            XCTAssertEqual(utf8(screen(.meter(beatsPerBar: beats, beatUnit: 4))),
                           utf8("Meter not valid \u{00B7} allowed 1\u{2013}16 beats"), "beatsPerBar \(beats)")
        }
        // Per il metro contano tutti e due i numeri (scelta di CC, nel referto).
        XCTAssertEqual(utf8(screen(.meter(beatsPerBar: 19, beatUnit: 10000))),
                       utf8("Meter not valid \u{00B7} allowed 1\u{2013}16 beats"))
        XCTAssertEqual(utf8(screen(.meter(beatsPerBar: 19, beatUnit: 4))),
                       utf8("Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats"))
    }

    func testRepeatAndSubdivisionNotValidFromFiveDigits() {
        XCTAssertEqual(utf8(screen(.repetitions(9999))),
                       utf8("Repeat \u{00D7}9999 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999"))
        for n in [10000, Int.max, Int.min, -10000] {
            XCTAssertEqual(utf8(screen(.repetitions(n))),
                           utf8("Repeat not valid \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999"), "repetitions \(n)")
        }
        XCTAssertEqual(utf8(screen(.repetitions(-2))),
                       utf8("Repeat \u{00D7}-2 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999"))
        // Con un UInt8 non capita: il numero resta.
        XCTAssertEqual(utf8(screen(.subdivision(255))),
                       utf8("Subdivision \u{00D7}255 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}4"))
        XCTAssertFalse(AdmissibilityText.isNotValid(.subdivision(UInt8.max)))
    }

    func testNotValidInTheListTheEditorHeaderAndTheImportResult() {
        let huge = violation(.bpm(1e19))
        XCTAssertEqual(utf8(AdmissibilityText.listLine(huge)),
                       utf8("Unavailable: BPM not valid \u{00B7} allowed 20\u{2013}500"))
        XCTAssertEqual(utf8(AdmissibilityText.editorDetail(huge)),
                       utf8("Verse \u{00B7} BPM not valid \u{00B7} allowed 20\u{2013}500"))
        let rejected = ImportRejectedSong(name: "Huge", firstViolation: huge, otherViolations: 1)
        XCTAssertEqual(utf8(rejected.line), utf8("BPM not valid \u{00B7} allowed 20\u{2013}500 \u{00B7} +1 more"))
        let meter = violation(.meter(beatsPerBar: UInt32.max, beatUnit: 4), section: "")
        XCTAssertEqual(utf8(AdmissibilityText.editorDetail(meter)),
                       utf8("Untitled section \u{00B7} Meter not valid \u{00B7} allowed 1\u{2013}16 beats"))
        // Un valore sbagliato che non e' «not valid» resta com'e'.
        XCTAssertEqual(utf8(AdmissibilityText.listLine(violation(.bpm(640)))),
                       utf8("Unavailable: BPM 640 \u{00B7} allowed 20\u{2013}500"))
    }

    /// Il registro dell'import tiene il numero vero (seguito 1, par. 3.2): `violationLine` non cambia.
    func testTheImportLogKeepsTheTrueNumber() {
        XCTAssertEqual(AdmissibilityText.violationLine(violation(.bpm(1e19))), "BPM 1e+19 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(AdmissibilityText.violationLine(.bpm(10000)), "BPM 10000 \u{00B7} allowed 20\u{2013}500")
        XCTAssertEqual(AdmissibilityText.violationLine(.repetitions(Int.max)),
                       "Repeat \u{00D7}\(Int.max) \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999")
        XCTAssertEqual(AdmissibilityText.violationLine(.meter(beatsPerBar: UInt32.max, beatUnit: 4)),
                       "Meter 4294967295/4 \u{00B7} allowed 1\u{2013}16 beats")
    }

    // MARK: - b) «no songs»

    func testAnEmptyShowSaysNoSongs() {
        XCTAssertEqual(utf8(AdmissibilityText.showShortened(name: "Sagra", remaining: 0, original: 1)),
                       utf8("Sagra \u{00B7} no songs"))
        XCTAssertEqual(utf8(AdmissibilityText.showShortened(name: "Sagra", remaining: 0, original: 8)),
                       utf8("Sagra \u{00B7} no songs"))
        XCTAssertEqual(utf8(AdmissibilityText.showShortened(name: "Sagra", remaining: 11, original: 12)),
                       utf8("Sagra \u{00B7} 11 of 12 songs"))
        let empty = ImportShortenedShow(name: "Sagra", originalCount: 8, remainingCount: 0,
                                        removed: [ImportRemovedSong(position: 1, name: "Highway Star")])
        XCTAssertEqual(empty.headline, "Sagra \u{00B7} no songs")
        XCTAssertEqual(empty.without, "Without #1 Highway Star")
    }

    // MARK: - c) Il tempo al decimo

    func testTheTempoAtTheTenth() {
        let cases: [(Double, String)] = [(20, "20"), (120, "120"), (500, "500"), (92.5, "92.5"), (120.37, "120.4"),
                                         (499.5, "499.5"), (499.96, "500"), (120.04, "120"), (-0.04, "0"),
                                         (180.5, "180.5")]
        for (value, expected) in cases {
            XCTAssertEqual(ScreenNumber.text(value, .tenth), expected, "tempo \(value)")
        }
    }

    func testTheTenthNeverStopsTheApp() {
        XCTAssertEqual(ScreenNumber.text(1e19, .tenth), "1e+19")
        XCTAssertEqual(ScreenNumber.text(Double.infinity, .tenth), "inf")
        XCTAssertEqual(ScreenNumber.text(-Double.infinity, .tenth), "-inf")
        XCTAssertEqual(ScreenNumber.text(Double.nan, .tenth), "nan")
        // I decimi oltre il campo di Int: come col modo arrotondato.
        XCTAssertEqual(ScreenNumber.text(1e18, .tenth), "1000000000000000000")
        XCTAssertEqual(ScreenNumber.text(-1e18, .tenth), "-1000000000000000000")
    }

    func testTheTwoModesOfTodayAreUnchanged() {
        XCTAssertEqual(ScreenNumber.text(180.5, .rounded), "181")
        XCTAssertEqual(ScreenNumber.text(180.5, .truncated), "180")
        XCTAssertEqual(ScreenNumber.text(499.96, .rounded), "500")
        XCTAssertEqual(ScreenNumber.text(499.96, .truncated), "499")
        XCTAssertEqual(ScreenNumber.text(1e19, .rounded), "1e+19")
    }

    // MARK: - d) Il campo BPM scrive solo se l'utente ha cambiato il testo

    func testTheBPMFieldText() {
        XCTAssertEqual(SectionEditorSteps.bpmFieldText(499.5), "499.5")
        XCTAssertEqual(SectionEditorSteps.bpmFieldText(120), "120")
        XCTAssertEqual(SectionEditorSteps.bpmFieldText(120.04), "120")
        XCTAssertEqual(SectionEditorSteps.bpmFieldText(640), "640")
        XCTAssertEqual(SectionEditorSteps.bpmFieldText(500.4), "500.4")
        XCTAssertEqual(SectionEditorSteps.bpmFieldText(19.9999), "19.999")
        for v in [1e19, -1e19, Double.infinity, Double.nan] {
            XCTAssertEqual(SectionEditorSteps.bpmFieldText(v), "", "bpm \(v)")
        }
    }

    func testTheFieldWritesOnlyWhenTheUserChangedTheText() {
        // Testo uguale a quello mostrato: nessuna scrittura, con qualunque valore.
        for bpm in [499.5, 640, 1e19, 120.04, 120] {
            let shown = SectionEditorSteps.bpmFieldText(bpm)
            XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: shown, shown: shown), "bpm \(bpm), testo \(shown)")
        }
        // Testo cambiato: un intero ammesso si scrive; il resto no.
        XCTAssertEqual(SectionEditorSteps.typedBPMToWrite(text: "200", shown: "499.5"), 200)
        XCTAssertEqual(SectionEditorSteps.typedBPMToWrite(text: "499", shown: "499.5"), 499)
        XCTAssertEqual(SectionEditorSteps.typedBPMToWrite(text: " 200 ", shown: "640"), 200)
        for typed in ["600", "", "abc", "92.5", "19"] {
            XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: typed, shown: "640"), "testo \(typed)")
        }
    }

    // MARK: - e) Le caselle o la riga

    func testCellsOrTheLineFromTheMeter() {
        for beats in [0, 17, 19, UInt32.max] as [UInt32] {
            XCTAssertEqual(SectionEditorSteps.accentArea(beatsPerBar: beats), .pickAMeter, "beatsPerBar \(beats)")
        }
        for beats in [1, 4, 16] as [UInt32] {
            XCTAssertEqual(SectionEditorSteps.accentArea(beatsPerBar: beats), .cells, "beatsPerBar \(beats)")
        }
        XCTAssertEqual(utf8(AdmissibilityText.pickAMeter),
                       [0x50, 0x69, 0x63, 0x6B, 0x20, 0x61, 0x20, 0x6D, 0x65, 0x74, 0x65, 0x72, 0x20, 0x74, 0x6F, 0x20,
                        0x73, 0x65, 0x65, 0x20, 0x74, 0x68, 0x65, 0x20, 0x61, 0x63, 0x63, 0x65, 0x6E, 0x74, 0x73, 0x2E])
    }

    // MARK: - f) I pezzi degli a capo

    func testWrapPiecesRejoinToTheLine() {
        let lines = [
            AdmissibilityText.listLine(violation(.meter(beatsPerBar: 19, beatUnit: 4))),
            AdmissibilityText.listLine(violation(.bpm(1e19))),
            AdmissibilityText.rejectedSongLine(first: violation(.bpm(640)), others: 2),
            AdmissibilityText.rejectedSongLine(first: violation(.repetitions(Int.max)), others: 0),
            AdmissibilityText.editorDetail(violation(.bpm(640), section: "Chorus")),
            AdmissibilityText.editorDetail(violation(.swing(100), section: "")),
            AdmissibilityText.editorDetail(violation(.bpm(640), section: "A \u{00B7} B")),
        ]
        for line in lines {
            let pieces = AdmissibilityText.wrapPieces(line)
            XCTAssertEqual(utf8(pieces.joined(separator: " \u{00B7} ")), utf8(line), line)
            XCTAssertFalse(pieces.contains { $0.contains(" \u{00B7} ") }, line)
        }
        XCTAssertEqual(AdmissibilityText.wrapPieces("Unavailable: Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats"),
                       ["Unavailable: Meter 19/4", "allowed 1\u{2013}16 beats"])
        XCTAssertEqual(AdmissibilityText.wrapPieces("BPM 640 \u{00B7} allowed 20\u{2013}500 \u{00B7} +2 more"),
                       ["BPM 640", "allowed 20\u{2013}500", "+2 more"])
        XCTAssertEqual(AdmissibilityText.wrapPieces(""), [""])
    }

    // MARK: - La riga delle sezioni di EDIT SONG (seguito 1, par. 3.3)

    func testTheSectionRowLine() {
        XCTAssertEqual(utf8(SectionEditorSteps.sectionRowLine(sec())), utf8("120 BPM \u{00B7} 4/4 \u{00B7} \u{00D7}4"))
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(bpm: 499.5)), "499.5 BPM \u{00B7} 4/4 \u{00B7} \u{00D7}4")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(bpm: 640)), "640 BPM \u{00B7} 4/4 \u{00B7} \u{00D7}4")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(bpm: 1e19)), "BPM not valid \u{00B7} 4/4 \u{00B7} \u{00D7}4")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(bpb: 19)), "120 BPM \u{00B7} 19/4 \u{00B7} \u{00D7}4")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(bpb: UInt32.max)),
                       "120 BPM \u{00B7} Meter not valid \u{00B7} \u{00D7}4")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(reps: -1)), "120 BPM \u{00B7} 4/4 \u{00B7} \u{221E}")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(reps: -2)), "120 BPM \u{00B7} 4/4 \u{00B7} \u{00D7}-2")
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(reps: Int.max)), "120 BPM \u{00B7} 4/4 \u{00B7} Repeat not valid")
        // Un metro ammesso fuori dalla lista resta come prima, anche con un'unita' lunga.
        XCTAssertEqual(SectionEditorSteps.sectionRowLine(sec(unit: 40000)), "120 BPM \u{00B7} 4/40000 \u{00B7} \u{00D7}4")
    }
}
