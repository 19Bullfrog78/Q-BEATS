import XCTest

// === A467 · FASE 1, MANDATO 6, PARTE C, PEZZO A (17/12/2026) — GLI SPICCIOLI, LE PROVE DEL BANCO ===
// Mandato A467, par. 4: a) gli accenti di partenza (par. 2.1; 152 B con 154 A); b) la regola della lista che continua
// sotto (par. 2.4 c; CD012 C6). Gli angoli di «Reset accents» (2.2), il tasto sicuro delle schede (2.3) e la vista di
// Q-Live › Shows (2.4) non stanno in Models: nel referto, «letto».

private func spiccioliSection(bpb: UInt32, accents: [UInt8]) -> SongSection {
    SongSection(name: "Verse", bpm: 120, beatsPerBar: bpb, beatUnit: 4, repetitions: 1, notes: "",
                accentPattern: accents, subdivisionMultiplier: 1, swingRatio: 0.5)
}

// MARK: - a) gli accenti di partenza (par. 2.1)

final class SpiccioliAccentiDiPartenzaTests: XCTestCase {

    func testA01ANewSectionHasTheAccentOnlyOnTheOne() {
        XCTAssertEqual(SongSection.makeDefault().accentPattern, [2, 1, 1, 1])
        XCTAssertEqual(SongSection.makeDefault().beatsPerBar, 4, "il metro di partenza non cambia")
        XCTAssertTrue(SectionAdmissibility.isAdmissible(SongSection.makeDefault()))
    }

    func testA02TheFirstSectionOfANewSongHasTheAccentOnlyOnTheOne() {
        let song = Song.makeDefault()
        XCTAssertEqual(song.sections.count, 1)
        XCTAssertEqual(song.sections.first?.accentPattern, [2, 1, 1, 1])
        XCTAssertTrue(SectionAdmissibility.isAdmissible(song))
    }

    func testA03EveryResetAccentsValueIsAdmittedWithTheAccentOnlyOnTheOne() {
        for beats in UInt32(1)...16 {
            let reset = SectionAdmissibility.resetAccents(beatsPerBar: beats)
            XCTAssertEqual(reset.count, Int(beats), "metro \(beats)")
            XCTAssertTrue(SectionAdmissibility.isAdmissibleAccents(reset, beatsPerBar: beats), "metro \(beats)")
            XCTAssertTrue(SectionAdmissibility.isAdmissible(spiccioliSection(bpb: beats, accents: reset)), "metro \(beats)")
            // L'accento (2) solo sull'uno, gli altri battiti normali (1): nessuna suddivisione (0).
            XCTAssertEqual(reset.first, 2, "metro \(beats)")
            XCTAssertEqual(reset.filter { $0 == 2 }.count, 1, "metro \(beats)")
            XCTAssertTrue(reset.dropFirst().allSatisfy { $0 == 1 }, "metro \(beats)")
        }
    }

    func testA04ASavedSectionKeepsItsOwnAccents() throws {
        // Le sezioni gia' salvate non passano da makeDefault(): si leggono col loro campo degli accenti.
        let saved = spiccioliSection(bpb: 4, accents: [1, 0, 0, 0])
        let data = try JSONEncoder().encode(saved)
        let decoded = try JSONDecoder().decode(SongSection.self, from: data)
        XCTAssertEqual(decoded.accentPattern, [1, 0, 0, 0])
    }

    func testA05TheSavedKeysOfANewSectionDoNotChange() throws {
        // Il formato dei dati non cambia: le chiavi di una sezione nuova sono quelle di sempre.
        let data = try JSONEncoder().encode(SongSection.makeDefault())
        let object = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(Set(object.keys), ["id", "name", "bpm", "beatsPerBar", "beatUnit", "repetitions", "notes",
                                          "accentPattern", "subdivisionMultiplier", "swingRatio"])
        XCTAssertEqual(object["accentPattern"] as? [Int], [2, 1, 1, 1])
    }
}

// MARK: - b) la lista che continua sotto (par. 2.4 c)

final class SpiccioliListaCheContinuaTests: XCTestCase {

    /// Una lista di altezza `content` in una parte visibile alta `viewport` che comincia a y = `top`, scorsa di `offset`
    /// punti (il contenuto sale di `offset`): i due fondi nello stesso spazio, come li misura la vista.
    private func continues(content: Double, viewport: Double, offset: Double, top: Double = 200) -> Bool {
        ListContinuesBelow.continuesBelow(contentBottom: top - offset + content, viewportBottom: top + viewport)
    }

    func testB01AListShorterThanTheScreenDoesNotContinue() {
        XCTAssertFalse(continues(content: 300, viewport: 500, offset: 0))
        // Una lista corta tirata giu' (rimbalzo in cima): no.
        XCTAssertFalse(continues(content: 300, viewport: 500, offset: -40))
    }

    func testB02ALongListAtTheTopContinues() {
        XCTAssertTrue(continues(content: 1200, viewport: 500, offset: 0))
        // Tirata giu' in cima (rimbalzo): continua lo stesso.
        XCTAssertTrue(continues(content: 1200, viewport: 500, offset: -40))
    }

    func testB03ALongListHalfWayContinues() {
        XCTAssertTrue(continues(content: 1200, viewport: 500, offset: 350))
    }

    func testB04ALongListAtTheBottomDoesNotContinue() {
        XCTAssertFalse(continues(content: 1200, viewport: 500, offset: 700))
        // Oltre il fondo (rimbalzo in fondo): no.
        XCTAssertFalse(continues(content: 1200, viewport: 500, offset: 740))
    }

    func testB05TheLimitsWithTheTolerance() {
        XCTAssertEqual(ListContinuesBelow.tolerance, 1)
        // Una lista alta quanto lo schermo: no.
        XCTAssertFalse(continues(content: 500, viewport: 500, offset: 0))
        // Mezzo punto (il resto di un pixel) sotto il fondo: no; esattamente un punto: no; un punto e mezzo: si'.
        XCTAssertFalse(continues(content: 1200, viewport: 500, offset: 699.5))
        XCTAssertFalse(continues(content: 1200, viewport: 500, offset: 699))
        XCTAssertTrue(continues(content: 1200, viewport: 500, offset: 698.5))
        // Le stesse misure con la parte visibile in un altro punto dello schermo: conta solo la differenza.
        XCTAssertFalse(continues(content: 1200, viewport: 500, offset: 700, top: 0))
        XCTAssertTrue(continues(content: 1200, viewport: 500, offset: 0, top: -300))
    }

    func testB06WithoutAMeasureThereIsNoFade() {
        XCTAssertFalse(ListContinuesBelow.continuesBelow(contentBottom: -.infinity, viewportBottom: 700))
        XCTAssertFalse(ListContinuesBelow.continuesBelow(contentBottom: .infinity, viewportBottom: 700))
        XCTAssertFalse(ListContinuesBelow.continuesBelow(contentBottom: .nan, viewportBottom: 700))
        XCTAssertFalse(ListContinuesBelow.continuesBelow(contentBottom: 1200, viewportBottom: .nan))
    }
}
