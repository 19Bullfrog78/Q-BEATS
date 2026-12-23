import XCTest

// === A456 · FASE 1, MANDATO 5 (08/12/2026) — il banco di eliminare e della canzone senza sezioni (mandato A456, par. 5) ===
// a) la cancellazione di una canzone; b) l'eliminazione di uno show; c) il messaggio della conferma; d) il blocco dello show
// aperto; e) l'ordine dei rifiuti; f) «suona»; g) il segno del count-in. In piu' le schede (la conferma e A3) e il file di
// prova del telefono (`EliminareFixtures.prova`). Le stringhe attese sono copiate da CD008 _2 e CD006 _3.

final class CatalogDeletionTests: XCTestCase {

    // MARK: Aiuti

    private func section(bpm: Double = 120) -> SongSection {
        SongSection(name: "Verse", bpm: bpm, beatsPerBar: 4, beatUnit: 4, repetitions: 4, notes: "",
                    accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    private func song(_ name: String, bpm: Double = 120, sections: Int = 1) -> Song {
        Song(id: UUID(), name: name, sections: (0..<sections).map { _ in section(bpm: bpm) }, countIn: 0,
             backtrackFilename: nil)
    }

    private func show(_ name: String, _ songs: [Song] = []) -> Setlist {
        Setlist(id: UUID(), name: name, date: Date(timeIntervalSince1970: 1_700_000_000), songIDs: songs.map(\.id))
    }

    /// Un confronto che guarda tutto quello che conta di uno show.
    private func shape(_ s: Setlist) -> String {
        "\(s.id)|\(s.name)|\(s.date.timeIntervalSince1970)|\(s.songIDs.map(\.uuidString).joined(separator: ","))"
    }

    private func shape(_ s: Song) -> String {
        "\(s.id)|\(s.name)|\(s.sections.count)|\(s.countIn)"
    }

    // MARK: a) la cancellazione di una canzone

    func testA_LaCanzoneEsceDalCatalogoEDaTuttiGliShow() {
        let hs = song("Highway Star"), x = song("X"), y = song("Y")
        let doppio = Setlist(id: UUID(), name: "Doppio", date: Date(timeIntervalSince1970: 1_700_000_000),
                             songIDs: [hs.id, x.id, hs.id, y.id])
        let solo = show("Solo", [hs])
        let altro = show("Altro", [y, x])
        var contents = CatalogContents(songs: [x, hs, y], setlists: [doppio, solo, altro], backtracks: [])
        CatalogDeletion.removeSong(hs.id, from: &contents)
        XCTAssertEqual(contents.songs.map(\.id), [x.id, y.id], "esce dal catalogo, le altre nell'ordine di prima")
        XCTAssertEqual(contents.songs.map(shape), [x, y].map(shape), "le altre canzoni identiche")
        XCTAssertEqual(contents.setlists.map(\.id), [doppio.id, solo.id, altro.id], "nessuno show esce")
        XCTAssertEqual(contents.setlists[0].songIDs, [x.id, y.id], "esce ogni volta che compare, l'ordine degli altri uguale")
        XCTAssertEqual(contents.setlists[1].songIDs, [], "lo show che resta vuoto resta")
        XCTAssertEqual(contents.setlists[1].name, "Solo")
        XCTAssertEqual(shape(contents.setlists[2]), shape(altro), "lo show senza la canzone identico")
    }

    func testA_UnaCanzoneInNessunoShowLasciaGliShowIdentici() {
        let alone = song("Alone"), x = song("X")
        let a = show("A", [x]), b = show("B", [])
        var contents = CatalogContents(songs: [alone, x], setlists: [a, b], backtracks: [])
        CatalogDeletion.removeSong(alone.id, from: &contents)
        XCTAssertEqual(contents.songs.map(shape), [x].map(shape))
        XCTAssertEqual(contents.setlists.map(shape), [a, b].map(shape))
    }

    func testA_UnaCanzoneCheNonCePiuNonCambiaNiente() {
        let x = song("X")
        let a = show("A", [x])
        var contents = CatalogContents(songs: [x], setlists: [a], backtracks: [])
        CatalogDeletion.removeSong(UUID(), from: &contents)
        XCTAssertEqual(contents.songs.map(shape), [x].map(shape))
        XCTAssertEqual(contents.setlists.map(shape), [a].map(shape))
    }

    // MARK: b) l'eliminazione di uno show

    func testB_EliminareUnoShowNonToccaLeCanzoni() {
        let x = song("X"), y = song("Y")
        let sagra = show("Sagra", [x, y, x]), festa = show("Festa", [y])
        var contents = CatalogContents(songs: [x, y], setlists: [sagra, festa], backtracks: [])
        CatalogDeletion.removeShow(sagra.id, from: &contents)
        XCTAssertEqual(contents.songs.count, 2, "il numero delle canzoni uguale")
        XCTAssertEqual(contents.songs.map(shape), [x, y].map(shape), "le canzoni identiche")
        XCTAssertEqual(contents.setlists.map(shape), [festa].map(shape), "gli altri show identici")
    }

    // MARK: c) il messaggio della conferma

    func testC_NessunoShowUnoDueTre() {
        let sagra = show("Sagra"), mat = show("Matrimonio Rossi"), festa = show("Festa")
        XCTAssertEqual(CatalogDeletion.songMessage(shows: []), "Not in any show.")
        XCTAssertEqual(CatalogDeletion.songMessage(shows: [sagra]), "It's also removed from 1 show: Sagra.")
        XCTAssertEqual(CatalogDeletion.songMessage(shows: [sagra, mat]),
                       "It's also removed from 2 shows: Sagra, Matrimonio Rossi.")
        XCTAssertEqual(CatalogDeletion.songMessage(shows: [sagra, mat, festa]),
                       "It's also removed from 3 shows: Sagra, Matrimonio Rossi, Festa.")
    }

    func testC_QuattroEDodiciShow() {
        let first = [show("Sagra"), show("Matrimonio Rossi"), show("Festa")]
        let quattro = first + [show("Show 04")]
        XCTAssertEqual(CatalogDeletion.songMessage(shows: quattro),
                       "It's also removed from 4 shows: Sagra, Matrimonio Rossi, Festa and 1 more.")
        let dodici = first + (4...12).map { show(String(format: "Show %02d", $0)) }
        XCTAssertEqual(dodici.count, 12)
        XCTAssertEqual(CatalogDeletion.songMessage(shows: dodici),
                       "It's also removed from 12 shows: Sagra, Matrimonio Rossi, Festa and 9 more.")
    }

    func testC_LaStessaCanzoneDueVolteInUnoShowContaUno() {
        let hs = song("Highway Star"), x = song("X")
        let sagra = Setlist(id: UUID(), name: "Sagra", date: Date(timeIntervalSince1970: 1_700_000_000),
                            songIDs: [hs.id, x.id, hs.id])
        let festa = show("Festa", [x])
        XCTAssertEqual(CatalogDeletion.showsContaining(songID: hs.id, in: [sagra, festa]).map(\.id), [sagra.id])
        let prompt = CatalogDeletion.songPrompt(song: hs, orderedShows: [sagra, festa])
        XCTAssertEqual(prompt.message, "It's also removed from 1 show: Sagra.")
        XCTAssertEqual(prompt.title, "Delete \u{201C}Highway Star\u{201D}?")
        XCTAssertEqual(prompt.target, .song(hs.id))
    }

    func testC_NomeDiVentiCaratteriIntero() {
        let venti = show("Matrimonio Rossi-Bia")
        XCTAssertEqual(venti.name.count, 20)
        XCTAssertEqual(CatalogDeletion.shortShowName(venti), "Matrimonio Rossi-Bia")
    }

    func testC_NomeDiVentunoCaratteriTagliato() {
        let ventuno = show("Matrimonio Rossi-Bian")
        XCTAssertEqual(ventuno.name.count, 21)
        XCTAssertEqual(CatalogDeletion.shortShowName(ventuno), "Matrimonio Rossi-Bia\u{2026}")
        XCTAssertEqual(CatalogDeletion.songMessage(shows: [show("Matrimonio Rossi-Bianchi Verdi")]),
                       "It's also removed from 1 show: Matrimonio Rossi-Bia\u{2026}.")
    }

    func testC_NomeConCaratteriCompostiTagliatoAVentiCharacter() {
        let accent = "e\u{301}"                      // una lettera accentata composta: un Character, due scalari
        let family = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}"   // una famiglia: un Character, cinque scalari
        let name = String(repeating: accent, count: 10) + String(repeating: family, count: 15)
        XCTAssertEqual(name.count, 25)
        XCTAssertGreaterThan(name.unicodeScalars.count, 21)
        XCTAssertGreaterThan(name.utf16.count, 21)
        let expected = String(repeating: accent, count: 10) + String(repeating: family, count: 10) + "\u{2026}"
        XCTAssertEqual(CatalogDeletion.shortShowName(show(name)), expected)
    }

    func testC_LoShowSenzaNomeEIlTitolo() {
        let untitled = show("")
        XCTAssertEqual(CatalogDeletion.songMessage(shows: [untitled]), "It's also removed from 1 show: Untitled show.")
        XCTAssertEqual(CatalogDeletion.showPrompt(show: untitled).title, "Delete \u{201C}Untitled show\u{201D}?")
        let sagra = CatalogDeletion.showPrompt(show: show("Sagra"))
        XCTAssertEqual(sagra.title, "Delete \u{201C}Sagra\u{201D}?")
        XCTAssertEqual(sagra.message, "Its songs stay.")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: song(""), orderedShows: []).title,
                       "Delete \u{201C}Untitled song\u{201D}?")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: song(""), orderedShows: []).message, "Not in any show.")
    }

    func testC_LOrdineDatoInIngressoRispettato() {
        let hs = song("Highway Star")
        let sagra = show("Sagra", [hs]), festa = show("Festa", [hs]), altro = show("Altro")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: hs, orderedShows: [sagra, altro, festa]).message,
                       "It's also removed from 2 shows: Sagra, Festa.")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: hs, orderedShows: [festa, altro, sagra]).message,
                       "It's also removed from 2 shows: Festa, Sagra.")
    }

    // MARK: d) il blocco dello show aperto

    func testD_IlBloccoDelloShowAperto() {
        let hs = song("Highway Star"), alone = song("Alone")
        let aperto = show("Sagra", [hs]), altro = show("Festa", [alone])
        let shows = [aperto, altro]
        for target in [CatalogDeletionPrompt.Target.show(aperto.id), .show(altro.id), .song(hs.id), .song(alone.id)] {
            XCTAssertFalse(CatalogDeletion.blockedByOpenShow(target, openShowID: nil, shows: shows),
                           "nessuno show aperto: mai bloccato")
        }
        XCTAssertTrue(CatalogDeletion.blockedByOpenShow(.show(aperto.id), openShowID: aperto.id, shows: shows),
                      "lo show aperto")
        XCTAssertTrue(CatalogDeletion.blockedByOpenShow(.song(hs.id), openShowID: aperto.id, shows: shows),
                      "una canzone dello show aperto")
        XCTAssertFalse(CatalogDeletion.blockedByOpenShow(.song(alone.id), openShowID: aperto.id, shows: shows),
                       "una canzone che non c'e' nello show aperto")
        XCTAssertFalse(CatalogDeletion.blockedByOpenShow(.show(altro.id), openShowID: aperto.id, shows: shows),
                       "un altro show")
        XCTAssertNil(CatalogDeletion.inQStageNoShowIsOpen, "seguito 1, 1.1: in Q-Stage nessuno show e' aperto")
    }

    // MARK: e) l'ordine dei rifiuti

    func testE_LOrdineDeiRifiuti() {
        // (dati di prova, scrittura, show aperto) -> la scheda al posto della conferma
        let table: [(Bool, CatalogWriteMode, Bool, CatalogAlertKind?)] = [
            (true, .tutto, false, .testData),
            (true, .tutto, true, .testData),
            (true, .senzaBasi, false, .testData),
            (true, .senzaBasi, true, .testData),
            (true, .niente, false, .testData),
            (true, .niente, true, .testData),
            (false, .niente, false, .r1),
            (false, .niente, true, .r1),
            (false, .tutto, true, .notDeleted),
            (false, .senzaBasi, true, .notDeleted),
            (false, .tutto, false, nil),
            (false, .senzaBasi, false, nil),
        ]
        for (testData, mode, blocked, expected) in table {
            let gate = CatalogDeletion.gateRefusal(testDataLoaded: testData, writeMode: mode)
            XCTAssertEqual(CatalogDeletion.refusalBeforeConfirmation(gate: gate, blockedByOpenShow: blocked), expected,
                           "dati di prova \(testData), scrittura \(mode.rawValue), show aperto \(blocked)")
        }
        XCTAssertNil(CatalogDeletion.gateRefusal(testDataLoaded: false, writeMode: .senzaBasi),
                     "con senza-basi e nient'altro, nessun rifiuto")
    }

    // MARK: f) «suona»

    func testF_SuonaSoloAmmessaConUnaSezione() {
        XCTAssertFalse(ShowResolution.plays(song("Empty", sections: 0)), "senza sezioni no")
        XCTAssertTrue(ShowResolution.plays(song("One")), "ammessa con una sezione si'")
        XCTAssertFalse(ShowResolution.plays(song("Fast", bpm: 640)), "non ammessa no")
        XCTAssertTrue(SectionAdmissibility.isAdmissible(song("Empty", sections: 0)), "ammessa resta vero")
    }

    func testF_ResolveSaltaLaCanzoneSenzaSezioniEDetailRowsLaMostraSpenta() {
        let one = song("One"), empty = song("Empty", sections: 0), three = song("Three")
        let ids = [one.id, empty.id, three.id]
        let catalog = [three, empty, one]
        let r = ShowResolution.resolve(songIDs: ids, catalog: catalog)
        XCTAssertEqual(r.songs.map(\.id), [one.id, three.id], "salta la vuota, l'ordine delle altre uguale")
        XCTAssertEqual(r.missingIDs, [])
        let rows = ShowResolution.detailRows(songIDs: ids, catalog: catalog)
        XCTAssertEqual(rows.map(\.song.id), ids, "al suo posto")
        XCTAssertEqual(rows.map(\.plays), [true, false, true], "spenta")
        XCTAssertEqual(rows.map(\.number), [1, 2, 3])
        XCTAssertEqual(ShowResolution.unavailableCount(songIDs: ids, catalog: catalog), 1, "contata")
    }

    func testF_LeRigheAmbraDellaListaDiSongs() {
        XCTAssertEqual(AdmissibilityText.listLine(for: song("Empty", sections: 0)), "Unavailable: no sections")
        XCTAssertNil(AdmissibilityText.listLine(for: song("One")))
        let fast = song("Fast", bpm: 640)
        XCTAssertEqual(AdmissibilityText.listLine(for: fast),
                       AdmissibilityText.listLine(SectionAdmissibility.summary(of: fast)!.first))
        XCTAssertEqual(AdmissibilityText.addASection, "Add a section.")
        XCTAssertEqual(AdmissibilityText.unavailable, "Unavailable")
    }

    // MARK: g) il segno del count-in

    func testG_IlSegnoDelCountIn() {
        for value in [0, 1, 2] {
            XCTAssertFalse(CountInChoice.showsNotValid(value), "\(value)")
        }
        for value in [-1, 3, 5, Int.max, Int.min] {
            XCTAssertTrue(CountInChoice.showsNotValid(value), "\(value)")
        }
        XCTAssertEqual(CountInChoice.notValid, "Count-in not\u{00A0}valid")
    }

    // MARK: Le schede: la conferma e il rifiuto A3

    @MainActor
    func testLaSchedaDellaConfermaEDelRifiuto() {
        let queue = CatalogAlertQueue()
        let prompt = CatalogDeletion.showPrompt(show: show("Sagra"))
        queue.enqueueDeletion(prompt)
        queue.enqueueDeletion(prompt)
        XCTAssertEqual(queue.items.map(\.kind), [.deleteConfirm], "una uguale all'ultima non si aggiunge")
        let item = queue.items[0]
        XCTAssertEqual(queue.visible?.id, item.id)
        XCTAssertEqual(item.deletion, prompt)
        XCTAssertEqual(item.card.icon.systemName + " " + item.card.icon.colorHex, "trash #ff8a80")
        XCTAssertEqual(item.card.title, "Delete \u{201C}Sagra\u{201D}?")
        XCTAssertEqual(item.card.message, "Its songs stay.")
        XCTAssertEqual(item.card.buttons.map { $0.title + " " + $0.role.rawValue }, ["Delete destructive", "Cancel safe"])
        XCTAssertEqual(item.actions, [.delete, .cancel])
        queue.confirm(item.id)
        XCTAssertTrue(queue.items.isEmpty)

        queue.enqueue(.deleteConfirm)
        XCTAssertTrue(queue.items.isEmpty, "la conferma entra solo coi suoi testi")

        queue.enqueue(.notDeleted)
        let card = CatalogAlertKind.notDeleted.card
        XCTAssertEqual(card.title, "Not deleted")
        XCTAssertEqual(card.message, "End the show in Q-Live first.")
        XCTAssertEqual(card.icon.systemName + " " + card.icon.colorHex, "nosign #ff8a80")
        XCTAssertEqual(card.buttons.map { $0.title + " " + $0.role.rawValue }, ["OK safe"])
        XCTAssertEqual(queue.visible?.kind, .notDeleted)
    }

    // MARK: Il file di prova del telefono

    private func fixture() throws -> BackupManifest {
        try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self, from: Data(EliminareFixtures.prova.utf8))
    }

    /// f) il piano dell'import accetta la canzone senza sezioni e lo show che la contiene la tiene.
    func testF_IlFileDiProvaEntraConLaCanzoneSenzaSezioni() throws {
        let m = try fixture()
        XCTAssertEqual(m.songs.map(\.song.name), ["Highway Star", "Alone", "Twice", "One", "Three", "Empty"])
        let plan = BackupImportPlan.make(manifest: m, songIDs: Set(m.songs.map(\.song.id)),
                                         setlistIDs: Set(m.setlists.map(\.setlist.id)), replaceSongIDs: [], replaceSetlistIDs: [],
                                         phoneSongs: [], phoneSetlists: [])
        XCTAssertTrue(plan.rejected.isEmpty)
        XCTAssertTrue(plan.shortenedShows.isEmpty)
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["Highway Star", "Alone", "Twice", "One", "Three", "Empty"])
        let byName = Dictionary(uniqueKeysWithValues: plan.songsToAdd.map { ($0.name, $0) })
        let empty = try XCTUnwrap(byName["Empty"])
        XCTAssertTrue(empty.sections.isEmpty)
        XCTAssertFalse(ShowResolution.plays(empty))
        for name in ["Highway Star", "Alone", "Twice", "One", "Three"] {
            let s = try XCTUnwrap(byName[name])
            XCTAssertEqual(s.sections.count, 1, name)
            XCTAssertEqual(s.sections[0].bpm, 120, name)
            XCTAssertEqual(s.sections[0].beatsPerBar, 4, name)
            XCTAssertEqual(s.sections[0].beatUnit, 4, name)
            XCTAssertEqual(s.sections[0].repetitions, 4, name)
            XCTAssertEqual(s.countIn, 0, name)
            XCTAssertTrue(ShowResolution.plays(s), name)
        }
        XCTAssertEqual(plan.setlists.count, 14)
        let buco = try XCTUnwrap(plan.setlists.first { $0.name == "Buco" })
        XCTAssertEqual(buco.songIDs, [byName["One"]!.id, empty.id, byName["Three"]!.id], "lo show tiene la vuota")
        let r = ShowResolution.resolve(songIDs: buco.songIDs, catalog: plan.songsToAdd)
        XCTAssertEqual(r.songs.map(\.name), ["One", "Three"], "e suonano le altre due")
    }

    /// c) il file di prova: «Highway Star» in dodici show, «Alone» in nessuno, nell'ordine della lista di Shows per nome.
    func testC_IlFileDiProvaIlMessaggioDiHighwayStar() throws {
        let m = try fixture()
        let shows = m.setlists.map(\.setlist)
        XCTAssertEqual(shows.map(\.name), ["Buco", "Sagra", "Festa", "Matrimonio Rossi-Bianchi Verdi", "Show 04", "Show 05",
                                           "Show 06", "Show 07", "Show 08", "Show 09", "Show 10", "Show 11", "Show 12", ""])
        let songs = Dictionary(uniqueKeysWithValues: m.songs.map { ($0.song.name, $0.song) })
        // L'ordine della lista di Shows senza ricerca (nome, dalla A alla Z, `QBeatsStore.sortedSetlists`).
        let byName = shows.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        let hs = try XCTUnwrap(songs["Highway Star"])
        XCTAssertEqual(CatalogDeletion.showsContaining(songID: hs.id, in: byName).count, 12)
        XCTAssertEqual(CatalogDeletion.songPrompt(song: hs, orderedShows: byName).message,
                       "It's also removed from 12 shows: Festa, Matrimonio Rossi-Bia\u{2026}, Sagra and 9 more.")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: try XCTUnwrap(songs["Alone"]), orderedShows: byName).message,
                       "Not in any show.")
        XCTAssertEqual(CatalogDeletion.songPrompt(song: try XCTUnwrap(songs["Twice"]), orderedShows: byName).message,
                       "It's also removed from 2 shows: Festa, Sagra.")
    }
}
