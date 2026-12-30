import XCTest

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — LE PAROLE E I PEZZI COMUNI DELLE PAGINE: IL BANCO ===
// Mandato A476, par. 2 e 3. I testi attesi sono scritti per intero.

final class PaginePezziA476Tests: XCTestCase {

    private typealias Words = BackupPageText

    private func tally(_ chosen: Int, _ total: Int) -> BackupTally { BackupTally(chosen: chosen, of: total) }

    // MARK: 2.1-2.8 — le parole

    func testLeParoleFisse() {
        XCTAssertEqual([Words.toImport, Words.versions, Words.cantImport, Words.audio, Words.songsTitle, Words.showsTitle],
                       ["To import", "Versions", "Can't import", "Audio", "Songs", "Shows"])
        XCTAssertEqual([Words.imported, Words.replaced, Words.keptYours, Words.notImported, Words.all, Words.back],
                       ["Imported", "Replaced", "Kept yours", "Not imported", "All", "Back"])
        XCTAssertEqual([ImportSheetText.appSettings, ImportSheetText.forAll, ImportSheetText.alreadyOnThisDevice],
                       ["App settings", "For all:", "Already on this device"])
        XCTAssertEqual([Words.choice(.keep), Words.choice(.replace), Words.choice(nil)], ["This device", "Backup", "Mixed"])
        XCTAssertEqual([Words.somethingElse, Words.differentBackingTrack],
                       ["Something else is different", "Different backing track"])
        XCTAssertEqual([Words.settings(replacingYours: true), Words.settings(replacingYours: false), Words.settingsInfo],
                       ["Replace yours", "Yours stay", "Volumes, click mute, reminders"])
        XCTAssertEqual([Words.settingsResult(.imported), Words.settingsResult(.importedWithSkipped(2)),
                        Words.settingsResult(.notImported)],
                       ["Imported", "Imported \u{00B7} 2 not valid, skipped", "Not imported: not valid"])
        XCTAssertEqual([Words.backupIsHere, Words.yoursStayed],
                       ["The backup version is now on this device.", "Your version stayed on this device."])
    }

    func testIConti() {
        XCTAssertEqual(Words.counts(songs: tally(4, 4), shows: tally(3, 3)), "4 songs \u{00B7} 3 shows")
        XCTAssertEqual(Words.counts(songs: tally(4, 4), shows: tally(0, 0)), "4 songs", "una parte senza voci non si scrive")
        XCTAssertEqual(Words.counts(songs: tally(0, 0), shows: tally(1, 1)), "1 show")
        XCTAssertEqual(Words.counts(songs: tally(3, 4), shows: tally(2, 2)), "3 of 4 songs \u{00B7} 2 shows")
        XCTAssertEqual(Words.counts(songs: tally(1, 1), shows: tally(1, 2)), "1 song \u{00B7} 1 of 2 shows")
        XCTAssertEqual(Words.counts(songs: tally(0, 1), shows: tally(0, 1)), "0 of 1 song \u{00B7} 0 of 1 show")
        XCTAssertEqual(Words.counts(songs: tally(0, 4), shows: tally(0, 0)), "0 of 4 songs", "zero scelte si scrive")
        XCTAssertNil(Words.counts(songs: tally(0, 0), shows: tally(0, 0)))
    }

    func testLeTestate() {
        XCTAssertEqual([Words.songsHeading(tally(4, 4)), Words.songsHeading(tally(3, 4)), Words.songsHeading(tally(0, 1))],
                       ["Songs (4)", "Songs (3 of 4)", "Songs (0 of 1)"])
        XCTAssertEqual([Words.showsHeading(tally(1, 1)), Words.showsHeading(tally(1, 2))], ["Shows (1)", "Shows (1 of 2)"])
        XCTAssertEqual([Words.exportHeading(tally(47, 48)), Words.exportHeading(tally(48, 48))], ["47 of 48", "48 of 48"])
    }

    func testLeUguali() {
        XCTAssertEqual(Words.alreadyHere(songs: 2, shows: 1), "2 songs \u{00B7} 1 show already on this device")
        XCTAssertEqual(Words.alreadyHere(songs: 24, shows: 0), "24 songs already on this device")
        XCTAssertEqual(Words.alreadyHere(songs: 0, shows: 1), "1 show already on this device")
        XCTAssertNil(Words.alreadyHere(songs: 0, shows: 0))
    }

    func testLeRigheInAmbra() {
        XCTAssertEqual([Words.incompleteShows(1), Words.incompleteShows(2)], ["1 incomplete show", "2 incomplete shows"])
        XCTAssertEqual([Words.songsCantBeImported(1), Words.songsCantBeImported(2)],
                       ["1 song can't be imported", "2 songs can't be imported"])
        XCTAssertEqual(Words.ifBackup("Without backing track"), "Backup: without backing track")
        XCTAssertEqual(Words.ifBackup("Without #2 A475 Fast One"), "Backup: without #2 A475 Fast One")
        XCTAssertNil(Words.usedIn(showNames: []))
        XCTAssertEqual(Words.usedIn(showNames: ["Sagra"]), "Used in Sagra")
        XCTAssertEqual(Words.usedIn(showNames: ["Sagra", "Prove"]), "Used in Sagra and Prove")
        XCTAssertEqual(Words.usedIn(showNames: ["Sagra", "Prove", "Festa"]), "Used in Sagra and 2 more")
        XCTAssertEqual(Words.usedIn(showNames: [" "]), "Used in Untitled show")
        XCTAssertNil(Words.willBeWithout(showNames: []))
        XCTAssertEqual(Words.willBeWithout(showNames: ["A475 Breve"]), "A475 Breve will be without it")
        XCTAssertEqual(Words.willBeWithout(showNames: ["A", "B", "C"]), "A and 2 more will be without it")
    }

    // MARK: 2.9 — per la voce

    func testLaVoceDeiPezziScrittiDallApp() {
        XCTAssertEqual(Words.spoken(written: "88\u{2013}92.5 BPM \u{00B7} 7/8"), "88 to 92.5 BPM, 7/8")
        XCTAssertEqual(Words.spoken(written: "BPM 640 \u{00B7} allowed 20\u{2013}500"), "BPM 640, allowed 20 to 500")
        XCTAssertEqual(Words.spokenHeading("Songs", tally(3, 4)), "Songs, 3 of 4 selected")
        XCTAssertEqual(Words.spokenHeading("Songs", tally(4, 4)), "Songs, 4 of 4 selected")
        XCTAssertEqual(Words.spokenHeading("Songs", count: 4), "Songs, 4")
        XCTAssertEqual(Words.spokenSettingsInfo, "App settings, more info")
    }

    func testLaVoceDiUnaRigaDellaPrimaPagina() {
        let toImport = BackupSummaryRow(title: "To import", detail: .written("3 of 4 songs \u{00B7} 2 shows"),
                                        notices: [.written("1 incomplete show")])
        XCTAssertEqual(toImport.spoken, "To import, 3 of 4 songs, 2 shows, 1 incomplete show")
        let songs = BackupSummaryRow(title: "Songs", detail: .written("48 songs"),
                                     notices: [.written("1 song can't be imported")])
        XCTAssertEqual(songs.spoken, "Songs, 48 songs, 1 song can't be imported")
        XCTAssertEqual(BackupSummaryRow(title: "Versions", detail: .written("2 songs"), choice: "Mixed",
                                        notices: [.written("1 incomplete show")]).spoken,
                       "Versions, 2 songs, Mixed, 1 incomplete show")
        XCTAssertEqual(BackupSummaryRow(title: "Audio").spoken, "Audio")
    }

    func testINomiSiDiconoComeSonoScritti() {
        let live = BackupPageRow.song(A476.song("Live 1\u{2013}2", [A476.section(bpm: 88), A476.section(bpm: 92.5)]))
        XCTAssertEqual(live.spoken, "Live 1\u{2013}2, 88 to 92.5 BPM, 4/4")
        XCTAssertEqual(BackupPageRow.song(A476.song("Intro \u{00B7} Outro")).spoken, "Intro \u{00B7} Outro, 120 BPM, 4/4")
        let left = A476.song("Live 1\u{2013}2", bpm: 640), show = A476.show("Sagra", [left.id])
        let outcome = ImportShowTrim.trim(show, phoneSongIDs: [], backupSongNames: [left.id: left.name])
        XCTAssertEqual(BackupPageRow.show(show, shortened: outcome.shortened).spoken,
                       "Sagra, no songs, Without #1 Live 1\u{2013}2")
    }

    // MARK: 3.1 — la riga corta

    func testLaRigaCorta() {
        let two = A476.song("Due", [A476.section(bpm: 88), A476.section(bpm: 92.5, beats: 7, unit: 8)], base: "due.wav")
        XCTAssertEqual(SongMetaLine.short(for: two), "88\u{2013}92.5 BPM \u{00B7} 4/4", "il tempo della prima sezione")
        XCTAssertEqual(SongMetaLine.short(for: A476.song("Una", bpm: 120.04)), "120 BPM \u{00B7} 4/4", "al decimo")
        XCTAssertEqual(SongMetaLine.short(for: A476.song("Vuota", [])), "0 sections")
        XCTAssertEqual(SongMetaLine.text(for: two, addsBackingTrack: true),
                       "2 sections \u{00B7} 88\u{2013}92.5 BPM \u{00B7} 4/4 \u{00B7} backing track", "la riga di Songs non cambia")
        XCTAssertEqual(SongMetaLine.text(for: A476.song("Vuota", []), addsBackingTrack: false), "0 sections")
    }

    func testIlGiorno() {
        XCTAssertEqual(BackupMoment(date: A476.noon, timeZone: A476.italy).day, "28 Dec 2026")
        XCTAssertEqual(BackupMoment(date: A476.noon, timeZone: A476.italy).text, "28 Dec 2026 \u{00B7} 13:00:00")
    }

    // MARK: 3.2 — l'ordine 187 A

    private func row(_ name: String, id: UUID = UUID(), amber: Bool = false) -> BackupPageRow {
        BackupPageRow(id: id, name: name, detail: nil, notices: amber ? [.named("!")] : [], isChosen: true)
    }

    func testLeRigheConUnAvvisoStannoPrima() {
        let a = row("a"), b = row("b", amber: true), c = row("c"), d = row("d", amber: true)
        XCTAssertEqual(BackupPageOrder.opening([a, b, c, d]), [b.id, d.id, a.id, c.id])
        XCTAssertEqual(BackupPageOrder.opening([a, c]), [a.id, c.id], "senza avvisi l'ordine e' quello di oggi")
        XCTAssertEqual(BackupPageOrder.opening([]), [])
    }

    func testLOrdineDecisoNonSiMuove() {
        let a = row("a"), b = row("b", amber: true), c = row("c")
        let order = BackupPageOrder.opening([a, b, c])
        // Un tocco toglie l'avviso a b e lo mette a c.
        let later = [a, row("b", id: b.id), row("c", id: c.id, amber: true)]
        XCTAssertEqual(BackupPageOrder.arranged(later, by: order).map(\.name), ["b", "a", "c"])
        // Gli id che nell'ordine non ci sono vanno in fondo; quelli che non ci sono piu' non lasciano niente.
        let new = row("nuova", amber: true), other = row("altra")
        XCTAssertEqual(BackupPageOrder.arranged([new, a, other, c], by: order).map(\.name), ["a", "c", "nuova", "altra"])
        XCTAssertEqual(BackupPageOrder.arranged([a, b], by: []).map(\.name), ["a", "b"])
        XCTAssertEqual(BackupPageOrder.arranged([a, b], by: [b.id, b.id, a.id]).map(\.name), ["b", "a"])
    }

    func testDueVociConLoStessoIDNonSiPerdono() {
        let twin = UUID()
        let rows = [row("a"), row("prima", id: twin), row("c"), row("seconda", id: twin, amber: true)]
        let order = BackupPageOrder.opening(rows)
        XCTAssertEqual(order, [twin, rows[0].id, rows[2].id])
        XCTAssertEqual(BackupPageOrder.arranged(rows, by: order).map(\.name), ["prima", "seconda", "a", "c"])
        XCTAssertEqual(BackupPageOrder.arranged(rows, by: []).map(\.name), ["a", "prima", "c", "seconda"])
    }

    // MARK: 3.3 — le righe e le testate

    func testLaRigaDiUnoShow() {
        let a = A476.song("Uno"), b = A476.song("Due"), names = [a.id: a.name, b.id: b.name]
        let show = A476.show("  ", [a.id, b.id])
        func row(_ here: Set<UUID>) -> BackupPageRow {
            BackupPageRow.show(show, shortened: ImportShowTrim.trim(show, phoneSongIDs: here, backupSongNames: names).shortened,
                               isChosen: true)
        }
        XCTAssertEqual(row([a.id, b.id]).name, "Untitled show")
        XCTAssertEqual(row([a.id, b.id]).detail?.text, "2 songs")
        XCTAssertEqual(row([a.id, b.id]).notices, [])
        XCTAssertNil(row([a.id]).detail)
        XCTAssertEqual(row([a.id]).notices.map(\.text), ["Without #2 Due"])
        XCTAssertNil(row([]).detail)
        XCTAssertEqual(row([]).notices.map(\.text), ["no songs", "Without #1 Uno, #2 Due"])
        XCTAssertEqual(row([]).isChosen, true)
    }

    func testLeTreTestate() throws {
        func rows(_ chosen: [Bool]) -> [BackupPageRow] {
            chosen.map { BackupPageRow(id: UUID(), name: "x", detail: nil, notices: [], isChosen: $0) }
        }
        let some = try XCTUnwrap(BackupPageSection.choosing(.songs, rows([true, false, true])))
        XCTAssertEqual([some.title, some.spokenTitle], ["Songs (2 of 3)", "Songs, 2 of 3 selected"])
        XCTAssertEqual(some.isAllOn, false)
        let every = try XCTUnwrap(BackupPageSection.choosing(.shows, rows([true, true])))
        XCTAssertEqual([every.title, every.spokenTitle], ["Shows (2)", "Shows, 2 of 2 selected"])
        XCTAssertEqual(every.isAllOn, true)
        let export = try XCTUnwrap(BackupPageSection.exporting(.songs, rows([true, true])))
        XCTAssertEqual([export.title, export.spokenTitle], ["2 of 2", "Songs, 2 of 2 selected"])
        let list = try XCTUnwrap(BackupPageSection.listing(.songs, rows([true, false])))
        XCTAssertEqual([list.title, list.spokenTitle], ["Songs (2)", "Songs, 2"])
        XCTAssertNil(list.isAllOn, "dove non si sceglie «All» non c'e'")
        XCTAssertNil(BackupPageSection.choosing(.songs, []))
        XCTAssertNil(BackupPageSection.exporting(.shows, []))
        XCTAssertNil(BackupPageSection.listing(.shows, []))
    }

    func testINumeriGrandi() {
        XCTAssertEqual(BackupBigNumber.make(24, counted: "24 songs"), BackupBigNumber(number: "24", word: "songs"))
        XCTAssertEqual(BackupBigNumber.make(1, counted: "1 show"), BackupBigNumber(number: "1", word: "show"))
        XCTAssertEqual(BackupBigNumber.make(24, counted: "24 songs")?.spoken, "24 songs")
        XCTAssertNil(BackupBigNumber.make(0, counted: "0 songs"))
    }

    // MARK: 4.9 — i conteggi assurdi (come `testIConteggiAssurdiNonFermanoLApp`)

    func testIConteggiAssurdi() {
        for count in [Int.min, -1, Int.max] {
            let some = tally(count, count), other = tally(count, 3)
            var texts = [Words.songs(some), Words.shows(some), Words.songs(other), Words.songsHeading(some)]
            texts += [Words.showsHeading(other), Words.exportHeading(some), Words.incompleteShows(count)]
            texts += [Words.songsCantBeImported(count), Words.settingsResult(.importedWithSkipped(count))]
            texts += [Words.spokenHeading("Songs", some), Words.spokenHeading("Songs", count: count)]
            for text in texts { XCTAssertTrue(text.contains("\(count)"), text) }
        }
        XCTAssertNil(BackupBigNumber.make(Int.min, counted: ImportSheetText.songs(Int.min)))
        XCTAssertEqual(BackupBigNumber.make(Int.max, counted: ImportSheetText.songs(Int.max))?.word, "songs")
        let names = (0..<50_000).map { "\($0)" }
        XCTAssertEqual(Words.usedIn(showNames: names), "Used in 0 and 49999 more")
        XCTAssertEqual(Words.lowercasedFirst(""), "")
    }
}
