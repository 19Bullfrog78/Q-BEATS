import XCTest

// === A458 · L'UNIFORMITA' DI CD009 (10/12/2026) — il banco delle regole di Models (mandato A458, par. 5; seguito 1) ===
// a) il nome vuoto: una regola sola (`SectionNameDecision.isBlank`) per canzoni, show e sezioni, fuori e dentro uno show;
// b) i nomi di ripiego; c) l'etichetta di VoiceOver del segno rosso; d) il numero della canzone nel player del Solo, cioe'
// il numero della sua riga nel dettaglio dello show (`ShowResolution.playingRowNumbers`, `SongNameDecision.numberInShow`);
// e) «Count-in not valid» con lo spazio che non va a capo. Il teleprompter coi caratteri veri (f) sta in
// TextFitterRealFontTests.swift. Le stringhe attese sono copiate da CD009 _2 (§3.5, §3.6, §9) e da
// DECISIONI_MAURO_2026-12-10 (par. 2 e 4), parola per parola. Nessuna attesa asincrona: le regole sono pure.

final class UniformitaCD009Tests: XCTestCase {

    // MARK: Gli aiuti

    private func section(_ name: String = "Verse", bpm: Double = 120) -> SongSection {
        SongSection(name: name, bpm: bpm, beatsPerBar: 4, beatUnit: 4, repetitions: 1, notes: "",
                    accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    private func song(_ name: String, sections: [SongSection]? = nil) -> Song {
        Song(id: UUID(), name: name, sections: sections ?? [section()], countIn: 0, backtrackFilename: nil)
    }

    private func show(_ name: String, _ songs: [Song] = []) -> Setlist {
        Setlist(id: UUID(), name: name, date: Date(timeIntervalSince1970: 1_700_000_000), songIDs: songs.map(\.id))
    }

    private let blanks = ["", " ", "\t\n", "   "]

    // MARK: a) Il nome vuoto

    func testA_IlNomeVuotoEUnaRegolaSola() {
        for name in blanks {
            XCTAssertTrue(SectionNameDecision.isBlank(name), "\(name.debugDescription)")
        }
        XCTAssertFalse(SectionNameDecision.isBlank("  a  "))
        XCTAssertFalse(SectionNameDecision.isBlank("\u{2014}"), "la lineetta del runner non e' un nome vuoto")
    }

    func testA_LaCanzoneFuoriEDentroUnoShow() {
        for name in blanks {
            XCTAssertEqual(CatalogDeletion.songName(song(name)), "Untitled song", "\(name.debugDescription)")
            XCTAssertEqual(SongNameDecision.displayName(name, numberInShow: 3), "Untitled song 3", "\(name.debugDescription)")
        }
        XCTAssertEqual(CatalogDeletion.songName(song("  a  ")), "  a  ", "il nome si scrive come e' scritto")
        XCTAssertEqual(SongNameDecision.displayName("  a  ", numberInShow: 3), "  a  ")
    }

    func testA_LoShowFuoriEDentroUnoShow() {
        for name in blanks {
            XCTAssertEqual(CatalogDeletion.showName(show(name)), "Untitled show", "\(name.debugDescription)")
            XCTAssertEqual(CatalogDeletion.showName(name), "Untitled show", "\(name.debugDescription)")
            // Dentro il player la testata dello show vuoto resta vuota (fuori da questo mandato, par. 7): non cambia.
            // ⚠️ CORRETTO A461 (12/12/2026; A1 di CD010): qui sopra «resta vuota» non vale piu', dice «Untitled show».
            XCTAssertEqual(SoloScreenDecision.showTitle(name), "Untitled show", "\(name.debugDescription)")
        }
        XCTAssertEqual(CatalogDeletion.showName(show("  a  ")), "  a  ")
        XCTAssertEqual(CatalogDeletion.showName("  a  "), "  a  ")
    }

    func testA_LaSezioneFuoriEDentroIlPlayer() {
        for name in blanks {
            XCTAssertEqual(SectionNameDecision.outsidePlayer(name), "Untitled section", "\(name.debugDescription)")
            XCTAssertEqual(SectionNameDecision.displayName(name, numberInSong: 12), "Untitled section 12",
                           "\(name.debugDescription)")
            let v = AdmissibilityViolation(sectionIndex: 0, sectionName: name, value: .bpm(640))
            XCTAssertEqual(AdmissibilityText.editorDetail(v), "Untitled section \u{00B7} BPM 640 \u{00B7} allowed 20\u{2013}500",
                           "\(name.debugDescription)")
        }
        XCTAssertEqual(SectionNameDecision.outsidePlayer("  a  "), "  a  ")
        XCTAssertEqual(SectionNameDecision.displayName("  a  ", numberInSong: 12), "  a  ")
    }

    // MARK: b) I nomi di ripiego

    func testB_IRipieghi() {
        XCTAssertEqual(SongNameDecision.untitled, "Untitled song")
        XCTAssertEqual(CatalogDeletion.untitledSong, "Untitled song")
        XCTAssertEqual(CatalogDeletion.untitledShow, "Untitled show")
        XCTAssertEqual(SectionNameDecision.untitled, "Untitled section")
        XCTAssertEqual(AdmissibilityText.untitledSection, "Untitled section")
        XCTAssertEqual(SongNameDecision.displayName("", numberInShow: 3), "Untitled song 3")
        XCTAssertEqual(SectionNameDecision.displayName("", numberInSong: 12), "Untitled section 12")
        XCTAssertEqual(SongNameDecision.displayName("", numberInShow: nil), "Untitled song", "senza numero, senza cifra")
    }

    func testB_LaConfermaEIlMessaggio() {
        let untitled = song("")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: untitled, orderedShows: []).title, "Delete \u{201C}Untitled song\u{201D}?")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: song("   "), orderedShows: []).title,
                       "Delete \u{201C}Untitled song\u{201D}?")
        let empty = show("", [untitled])
        let spaces = show("   ", [untitled])
        XCTAssertEqual(CatalogDeletion.songPrompt(song: untitled, orderedShows: [empty, spaces]).message,
                       "It's also removed from 2 shows: Untitled show, Untitled show.")
        XCTAssertEqual(CatalogDeletion.showPrompt(show: spaces).title, "Delete \u{201C}Untitled show\u{201D}?")
    }

    // MARK: c) L'etichetta di VoiceOver del segno rosso (B5)

    func testC_LEtichettaDelSegnoRosso() {
        XCTAssertEqual(CatalogDeletion.deleteLabel(name: "Highway Star"), "Delete \u{201C}Highway Star\u{201D}")
        XCTAssertEqual(CatalogDeletion.songDeleteLabel(song("Highway Star")), "Delete \u{201C}Highway Star\u{201D}")
        XCTAssertEqual(CatalogDeletion.songDeleteLabel(song("")), "Delete \u{201C}Untitled song\u{201D}")
        XCTAssertEqual(CatalogDeletion.songDeleteLabel(song(" \t")), "Delete \u{201C}Untitled song\u{201D}")
        // Il titolo della conferma e' l'etichetta col «?».
        let s = song("Highway Star")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: s, orderedShows: []).title, CatalogDeletion.songDeleteLabel(s) + "?")
    }

    // MARK: d) Il numero della canzone nel player del Solo (par. 2.7)

    /// I numeri del player, uno per canzone che suona; e per ognuno la riga del dettaglio con quel numero e' la canzone
    /// che il runner suona a quell'indice.
    private func assertSameSongs(_ ids: [UUID], _ catalog: [Song], file: StaticString = #filePath, line: UInt = #line) {
        let numbers = ShowResolution.playingRowNumbers(songIDs: ids, catalog: catalog)
        let played = ShowResolution.resolve(songIDs: ids, catalog: catalog).songs
        let rows = ShowResolution.detailRows(songIDs: ids, catalog: catalog)
        XCTAssertEqual(numbers.count, played.count, file: file, line: line)
        for (k, n) in numbers.enumerated() where k < played.count {
            XCTAssertEqual(rows[n - 1].number, n, file: file, line: line)
            XCTAssertEqual(rows[n - 1].song.id, played[k].id, "indice \(k), numero \(n)", file: file, line: line)
            XCTAssertTrue(rows[n - 1].plays, file: file, line: line)
        }
    }

    func testD_LEsempioDelMandatoLaTerzaRigaE3NelDettaglioENelPlayer() {
        // Lo show «One», «Empty» (senza sezioni), una canzone senza nome.
        let one = song("One"), empty = song("Empty", sections: []), untitled = song("")
        let catalog = [one, empty, untitled]
        let ids = [one.id, empty.id, untitled.id]
        let rows = ShowResolution.detailRows(songIDs: ids, catalog: catalog)
        XCTAssertEqual(rows.map(\.number), [1, 2, 3])
        XCTAssertEqual(SongNameDecision.displayName(rows[2].song.name, numberInShow: rows[2].number), "Untitled song 3")
        let numbers = ShowResolution.playingRowNumbers(songIDs: ids, catalog: catalog)
        XCTAssertEqual(numbers, [1, 3])
        // Il runner suona la senza nome all'indice 1: nel player «Untitled song 3», non piu' «2».
        let n = SongNameDecision.numberInShow(playingIndex: 1, rowNumbers: numbers)
        XCTAssertEqual(n, 3)
        XCTAssertEqual(SongNameDecision.titleInMotion("", numberInShow: n, displayWritten: true), "Untitled song 3")
        assertSameSongs(ids, catalog)
    }

    func testD_UnaCanzoneCheNonSuonaInTestaInMezzoEInFondo() {
        let a = song("A"), b = song("B")
        let empty = song("Empty", sections: [])
        let odd = song("Odd", sections: [section(bpm: 640)])   // non ammessa: non suona, la riga c'e'
        let catalog = [a, b, empty, odd]
        XCTAssertEqual(ShowResolution.playingRowNumbers(songIDs: [empty.id, a.id, b.id], catalog: catalog), [2, 3])
        XCTAssertEqual(ShowResolution.playingRowNumbers(songIDs: [a.id, odd.id, b.id], catalog: catalog), [1, 3])
        XCTAssertEqual(ShowResolution.playingRowNumbers(songIDs: [a.id, b.id, empty.id], catalog: catalog), [1, 2])
        for ids in [[empty.id, a.id, b.id], [a.id, odd.id, b.id], [a.id, b.id, empty.id], [odd.id, empty.id, a.id]] {
            assertSameSongs(ids, catalog)
        }
    }

    func testD_UnOrfanoInMezzoSiSaltaComeNelDettaglio() {
        let a = song("A"), b = song("")
        let orphan = UUID()
        let ids = [a.id, orphan, b.id]
        XCTAssertEqual(ShowResolution.detailRows(songIDs: ids, catalog: [a, b]).map(\.number), [1, 2])
        XCTAssertEqual(ShowResolution.playingRowNumbers(songIDs: ids, catalog: [a, b]), [1, 2])
        XCTAssertEqual(SongNameDecision.displayName(b.name,
                                                    numberInShow: SongNameDecision.numberInShow(playingIndex: 1,
                                                                                                rowNumbers: [1, 2])),
                       "Untitled song 2")
        assertSameSongs(ids, [a, b])
    }

    func testD_LaStessaCanzoneDueVolteOgniVoltaIlSuoNumero() {
        let untitled = song(""), empty = song("Empty", sections: [])
        let ids = [untitled.id, empty.id, untitled.id, untitled.id]
        let numbers = ShowResolution.playingRowNumbers(songIDs: ids, catalog: [untitled, empty])
        XCTAssertEqual(numbers, [1, 3, 4])
        XCTAssertEqual(numbers.map { SongNameDecision.displayName("", numberInShow: $0) },
                       ["Untitled song 1", "Untitled song 3", "Untitled song 4"])
        assertSameSongs(ids, [untitled, empty])
    }

    func testD_LaCanzoneDopoSaltaUnaCheNonSuona() {
        // Suona «A» (indice 0); dopo c'e' «Empty», che non suona, poi una senza nome: Next dice «Untitled song 3».
        let a = song("A"), empty = song("Empty", sections: []), untitled = song("")
        let numbers = ShowResolution.playingRowNumbers(songIDs: [a.id, empty.id, untitled.id], catalog: [a, empty, untitled])
        XCTAssertEqual(SongNameDecision.numberInShow(playingIndex: 0, rowNumbers: numbers), 1)
        let next = SoloNextDecision.next(nextSectionName: nil, nextSectionNumber: 2, nextSongName: "",
                                         nextSongNumber: SongNameDecision.numberInShow(playingIndex: 1, rowNumbers: numbers))
        XCTAssertEqual(next, SoloNext(label: "Next song", value: "Untitled song 3"))
    }

    func testD_LUltimaCanzoneNessunaDopo() {
        let a = song("A"), untitled = song("")
        let numbers = ShowResolution.playingRowNumbers(songIDs: [a.id, untitled.id], catalog: [a, untitled])
        XCTAssertEqual(SongNameDecision.numberInShow(playingIndex: 1, rowNumbers: numbers), 2)
        XCTAssertNil(SongNameDecision.numberInShow(playingIndex: 2, rowNumbers: numbers), "dopo l'ultima, nessun numero")
        XCTAssertNil(SongNameDecision.numberInShow(playingIndex: -1, rowNumbers: numbers))
        XCTAssertNil(SongNameDecision.numberInShow(playingIndex: 0, rowNumbers: []))
        // All'ultima sezione dell'ultima canzone il runner non scrive una canzone dopo: «END SHOW».
        XCTAssertEqual(SoloNextDecision.next(nextSectionName: nil, nextSectionNumber: 2, nextSongName: nil, nextSongNumber: nil),
                       SoloNext(label: "Next", value: "END SHOW"))
        // Fuori dall'elenco (non deve succedere) il nome si scrive senza numero.
        XCTAssertEqual(SongNameDecision.titleInMotion("", numberInShow: nil, displayWritten: true), "Untitled song")
    }

    // MARK: Il file di prova del telefono (par. 6)

    func testD_IlFileDiProvaEntraEDodiciHaIlSuoNumero() throws {
        let m = try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self,
                                                                  from: Data(UniformitaFixtures.prova.utf8))
        let plan = BackupImportPlan.make(manifest: m, songIDs: Set(m.songs.map(\.song.id)),
                                         setlistIDs: Set(m.setlists.map(\.setlist.id)), replaceSongIDs: [], replaceSetlistIDs: [],
                                         phoneSongs: [], phoneSetlists: [])
        XCTAssertTrue(plan.rejected.isEmpty, "\(plan.rejected)")
        XCTAssertTrue(plan.shortenedShows.isEmpty)
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["One", "Empty", "", "   ", "Twelve", "Count"])
        XCTAssertEqual(plan.songsToAdd.map(\.countIn), [0, 0, 0, 0, 0, 3])
        XCTAssertEqual(plan.setlists.map(\.name), ["Dodici", "   ", ""])
        XCTAssertEqual(plan.songsToAdd.map { CatalogDeletion.songName($0) },
                       ["One", "Empty", "Untitled song", "Untitled song", "Twelve", "Count"])
        XCTAssertEqual(plan.setlists.map { CatalogDeletion.showName($0) }, ["Dodici", "Untitled show", "Untitled show"])
        let dodici = plan.setlists[0]
        XCTAssertEqual(dodici.songIDs.count, 12)
        let rows = ShowResolution.detailRows(songIDs: dodici.songIDs, catalog: plan.songsToAdd)
        XCTAssertEqual(rows.map { SongNameDecision.displayName($0.song.name, numberInShow: $0.number) },
                       ["One", "Empty", "Untitled song 3"] + Array(repeating: "One", count: 8) + ["Untitled song 12"])
        let numbers = ShowResolution.playingRowNumbers(songIDs: dodici.songIDs, catalog: plan.songsToAdd)
        XCTAssertEqual(numbers, [1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
        XCTAssertEqual(SongNameDecision.displayName("", numberInShow: SongNameDecision.numberInShow(playingIndex: 1,
                                                                                                   rowNumbers: numbers)),
                       "Untitled song 3", "la terza riga e' 3 anche nel player")
        assertSameSongs(dodici.songIDs, plan.songsToAdd)
        // Le sezioni di «Twelve»: la dodicesima senza nome, nel player «Untitled section 12».
        let twelve = try XCTUnwrap(plan.songsToAdd.first { $0.name == "Twelve" })
        XCTAssertEqual(twelve.sections.count, 12)
        XCTAssertEqual(SectionNameDecision.displayName(twelve.sections[11].name, numberInSong: 12), "Untitled section 12")
        let spaces = try XCTUnwrap(plan.songsToAdd.first { $0.name == "   " })
        XCTAssertEqual(spaces.sections.enumerated().map { SectionNameDecision.displayName($0.element.name,
                                                                                          numberInSong: $0.offset + 1) },
                       ["Verse", "Untitled section 2", "Untitled section 3"])
        XCTAssertEqual(spaces.sections.map { SectionNameDecision.outsidePlayer($0.name) },
                       ["Verse", "Untitled section", "Untitled section"])
    }

    // MARK: e) «Count-in not valid» (B6)

    func testE_NotValidNonSiSpezzaELeLettereSonoLeStesse() {
        let text = CountInChoice.notValid
        XCTAssertEqual(text, "Count-in not\u{00A0}valid")
        XCTAssertEqual(text.replacingOccurrences(of: "\u{00A0}", with: " "), "Count-in not valid", "a schermo le stesse lettere")
        XCTAssertEqual(text.unicodeScalars.filter { $0 == "\u{00A0}" }.count, 1)
        XCTAssertEqual(text.unicodeScalars.filter { $0 == " " }.count, 1, "l'unico a capo possibile e' dopo «Count-in»")
        XCTAssertTrue(text.hasPrefix("Count-in "))
        XCTAssertEqual(Array(text.utf8), [0x43, 0x6F, 0x75, 0x6E, 0x74, 0x2D, 0x69, 0x6E, 0x20, 0x6E, 0x6F, 0x74, 0xC2, 0xA0,
                                          0x76, 0x61, 0x6C, 0x69, 0x64])
    }
}
