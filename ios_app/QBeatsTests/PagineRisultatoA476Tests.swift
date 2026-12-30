import XCTest

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1, TAPPA 2 (30/12/2026) — IL RISULTATO A PAGINE: IL BANCO ===
// Mandato A476, par. 5.1, 5.2, 5.3 e 5.6. L'import si fa coi pezzi puri (`A476.importing`). I testi attesi sono scritti per
// intero.
final class PagineRisultatoA476Tests: XCTestCase {

    private func texts(_ lines: [BackupPageLine]) -> [String] { lines.map(\.text) }

    /// Il riassunto, come lo riempie `ImportResult.summary(isRestore:)`.
    private func summary(_ done: A476.Done, settings: ImportedSettingsLine? = nil, isRestore: Bool = false,
                         notSaved: Bool = false) -> ImportResultSummary {
        ImportResultSummary(isRestore: isRestore, notSavedToDevice: notSaved, rejectedSongs: done.plan.rejected,
                            shortenedShows: done.report.shortenedShows, songsWithBaseNotImported: done.notImported,
                            settingsLine: settings, songsImported: done.report.songsAdded.count,
                            songsReplaced: done.report.songsReplaced.count, songsKept: done.plan.songCounts.kept,
                            songsSame: done.plan.songCounts.same, showsImported: done.report.setlistsAdded.count,
                            showsReplaced: done.report.setlistsReplaced.count, showsKept: done.plan.setlistCounts.kept,
                            showsSame: done.plan.setlistCounts.same, basesImported: done.basesArrived)
    }

    private func result(_ backup: A476.Backup, _ choices: ImportSheetChoices? = nil, settings: ImportedSettingsLine? = nil,
                        isRestore: Bool = false, notSaved: Bool = false) -> ImportResultPages {
        let done = A476.importing(backup, choices ?? backup.opening)
        return ImportResultPages(summary: summary(done, settings: settings, isRestore: isRestore, notSaved: notSaved),
                                 items: ImportResultItems.make(plan: done.plan, report: done.report))
    }

    // MARK: 5.6 — il passo 5 del collaudo di A475

    func testIlPassoCinqueDelCollaudo() throws {
        let m = A476.misto(), pages = result(m.backup, m.stepFive, settings: .imported), page = pages.firstPage()
        XCTAssertEqual(page.heading, .importComplete)
        XCTAssertNil(page.notSaved)
        XCTAssertEqual(page.imported?.spoken, "Imported, 4 songs, 2 shows, 1 incomplete show")
        XCTAssertEqual(page.replaced, BackupSummaryRow(title: "Replaced", detail: .written("1 song \u{00B7} 1 show")))
        XCTAssertEqual(page.keptYours, BackupSummaryRow(title: "Kept yours", detail: .written("1 song \u{00B7} 1 show")))
        XCTAssertEqual(page.notImported, BackupSummaryRow(title: "Not imported", detail: .written("1 song"), isAmber: true))
        XCTAssertEqual(page.alreadyHere?.text, "2 songs \u{00B7} 1 show already on this device")
        XCTAssertEqual(page.appSettings, BackupSummaryRow(title: "App settings", detail: .written("Imported")))
        XCTAssertEqual(page.audio?.spoken, "Audio, 1 backing track, 1 backing track not imported")
        XCTAssertTrue(page.audioOpens)

        let imported = pages.imported()
        XCTAssertNil(imported.note)
        XCTAssertEqual([imported.songs?.title, imported.songs?.spokenTitle], ["Songs (4)", "Songs, 4"])
        XCTAssertNil(imported.songs?.isAllOn)
        XCTAssertEqual(imported.songs?.rows.map(\.spoken), ["A475 Nuova con la base, 88 to 92.5 BPM, 4/4",
                                                            "A475 Senza file, 105 BPM, 4/4, Without backing track",
                                                            "Untitled song, 130 BPM, 4/4",
                                                            "A475 Una canzone col nome davvero molto lungo, 140 BPM, 4/4"])
        XCTAssertEqual(imported.shows?.rows.map(\.spoken),
                       ["A475 Gran festa di fine anno in piazza, Without #2 A475 Fast One", "A475 Breve, 1 song"])
        XCTAssertEqual(pages.items.showsImported.first?.show.songIDs.count, 3, "com'e' entrato")

        let replaced = pages.replaced()
        XCTAssertEqual(replaced.note?.text, "The backup version is now on this device.")
        XCTAssertEqual(replaced.songs?.rows.map(\.spoken), ["A475 Cambia, 126.5 BPM, 4/4"], "i valori di adesso")
        XCTAssertEqual(replaced.shows?.rows.map(\.spoken), ["A475 Serata, 4 songs"])

        let kept = pages.keptYours()
        XCTAssertEqual(kept.note?.text, "Your version stayed on this device.")
        XCTAssertEqual(kept.songs?.rows.map(\.spoken), ["A475 Resta, 90 BPM, 4/4"], "i valori del telefono")
        XCTAssertEqual(kept.shows?.rows.map(\.spoken), ["A475 Prove, 2 songs"])

        XCTAssertEqual(pages.notImported().map(\.spoken), ["A475 Fast One, BPM 640, allowed 20 to 500"])
        let audio = try XCTUnwrap(pages.audio())
        XCTAssertEqual(audio.note.text, "1 backing track not imported")
        XCTAssertEqual(audio.rows.map(\.spoken), ["A475 Senza file, 105 BPM, 4/4"])
    }

    // MARK: 5.2 — la prima pagina

    func testSoloLeImpostazioniSuUnBackupTuttoUguale() {
        let song = A476.song("A"), show = A476.show("Sagra", [song.id])
        let b = A476.backup(A476.manifest([song], [show], settings: true), A476.Phone(songs: [song], shows: [show]))
        let page = result(b, settings: .imported).firstPage()
        XCTAssertEqual(page.heading, .importComplete)
        for row in [page.imported, page.replaced, page.keptYours, page.notImported, page.audio] { XCTAssertNil(row) }
        XCTAssertEqual(page.alreadyHere?.text, "1 song \u{00B7} 1 show already on this device", "ci sono anche senza riquadro")
        XCTAssertEqual(page.appSettings?.detail?.text, "Imported")
        XCTAssertFalse(page.audioOpens)
        XCTAssertEqual(result(b).firstPage().heading, .nothingChanged)
        XCTAssertNil(result(b).firstPage().appSettings, "senza la riga delle impostazioni")
    }

    func testIlRipristino() {
        let m = A476.misto()
        let b = A476.backup(m.backup.manifest, A476.Phone(), files: m.backup.files)
        let pages = result(b, settings: .imported, isRestore: true), page = pages.firstPage()
        XCTAssertEqual(page.heading, .libraryRestored)
        XCTAssertEqual(page.imported?.spoken, "Imported, 8 songs, 5 shows, 1 incomplete show")
        XCTAssertNil(page.replaced)
        XCTAssertNil(page.keptYours)
        XCTAssertNil(page.alreadyHere)
        XCTAssertEqual(page.notImported?.detail?.text, "1 song")
        XCTAssertEqual(pages.keptYours().songs, nil)
        XCTAssertEqual(pages.keptYours().shows, nil)
    }

    func testLeFrasiDelleImpostazioni() {
        let b = A476.backup(A476.manifest([A476.song("A")]))
        func row(_ line: ImportedSettingsLine) -> BackupSummaryRow? { result(b, settings: line).firstPage().appSettings }
        XCTAssertEqual(row(.imported)?.detail?.text, "Imported")
        XCTAssertEqual(row(.imported)?.notices, [])
        XCTAssertNil(row(.importedWithSkipped(2))?.detail)
        XCTAssertEqual(row(.importedWithSkipped(2))?.notices.map(\.text), ["Imported \u{00B7} 2 not valid, skipped"])
        XCTAssertEqual(row(.importedWithSkipped(2))?.spoken, "App settings, Imported, 2 not valid, skipped")
        XCTAssertEqual(row(.notImported)?.notices.map(\.text), ["Not imported: not valid"])
    }

    func testNonAncoraSalvato() {
        let b = A476.backup(A476.manifest([A476.song("A")]))
        XCTAssertNil(result(b).firstPage().notSaved)
        XCTAssertEqual(result(b, notSaved: true).firstPage().notSaved?.text,
                       "Not saved yet. Saved with your next change. Lost if Q-BEATS closes first.")
    }

    func testAudioDelRisultato() {
        let a = A476.song("A", base: "a.wav"), c = A476.song("C", base: "c.wav"), m = A476.manifest([a, c])
        let both = result(A476.backup(m))
        XCTAssertEqual(both.firstPage().audio, BackupSummaryRow(title: "Audio", detail: .written("2 backing tracks")))
        XCTAssertFalse(both.firstPage().audioOpens, "non ne manca nessuna: la riga non si apre")
        XCTAssertNil(both.audio())
        XCTAssertEqual(both.imported().songs?.rows.map(\.notices), [[], []])
        let none = result(A476.backup(m, files: []))
        XCTAssertEqual(none.firstPage().audio,
                       BackupSummaryRow(title: "Audio", notices: [.written("2 backing tracks not imported")]))
        XCTAssertTrue(none.firstPage().audioOpens)
        XCTAssertEqual(none.audio()?.rows.map(\.name), ["A", "C"])
        XCTAssertNil(result(A476.backup(A476.manifest([A476.song("Nuda")]))).firstPage().audio)
    }

    func testGliIncompletiSottoReplaced() {
        let out = A476.song("Fuori", bpm: 900), good = A476.song("Buona")
        let broken = A476.show("Rotto", [good.id, out.id]), empty = A476.show("Nessuna", [out.id])
        let b = A476.backup(A476.manifest([out, good], [broken, empty]),
                            A476.Phone(songs: [good], shows: [A476.show("Mio", [], id: broken.id)]))
        var choices = b.opening
        choices.replaceSetlistIDs = [broken.id]
        let pages = result(b, choices)
        XCTAssertEqual(pages.firstPage().imported?.spoken, "Imported, 1 show, 1 incomplete show")
        XCTAssertEqual(pages.firstPage().replaced?.spoken, "Replaced, 1 show, 1 incomplete show")
        XCTAssertEqual(pages.imported().shows?.rows.map(\.spoken), ["Nessuna, no songs, Without #1 Fuori"])
        XCTAssertEqual(pages.replaced().shows?.rows.map(\.spoken), ["Rotto, Without #2 Fuori"])
        XCTAssertNil(pages.imported().songs)
        let kept = result(b)
        XCTAssertNil(kept.firstPage().replaced)
        XCTAssertEqual(kept.firstPage().keptYours?.spoken, "Kept yours, 1 show", "le tenute senza ambra")
        XCTAssertEqual(kept.keptYours().shows?.rows.map(\.spoken), ["Mio, 0 songs"])
    }

    func testLeRifiutateHannoOgnunaLaSuaRiga() {
        let songs = (0..<20).map { _ in A476.song("  ", bpm: 640) }
        let pages = result(A476.backup(A476.manifest(songs))), rows = pages.notImported()
        XCTAssertEqual(rows.count, 20)
        XCTAssertEqual(Set(rows.map(\.id)).count, 20, "anche con lo stesso nome")
        XCTAssertEqual(rows, pages.notImported(), "gli stessi id a ogni richiesta")
        XCTAssertEqual(rows.first?.name, "Untitled song")
        XCTAssertEqual(rows.first.map { texts($0.notices) }, ["BPM 640 \u{00B7} allowed 20\u{2013}500"])
        XCTAssertEqual(result(A476.backup(A476.manifest([A476.song("A")]))).notImported(), [])
    }

    // MARK: 5.1 — le voci

    /// Le voci sono tante quanti i conti, e sono quelle che il telefono ha dopo.
    func testLeVociSonoTanteQuantiIConti() throws {
        for backup in A476.backups() {
            for (name, choices) in A476.variants(backup) {
                let why = "\(backup.name), \(name)"
                let done = A476.importing(backup, choices)
                let items = ImportResultItems.make(plan: done.plan, report: done.report)
                XCTAssertEqual(items.songsImported.map(\.id), done.report.songsAdded, why)
                XCTAssertEqual(items.songsReplaced.map(\.id), done.report.songsReplaced, why)
                XCTAssertEqual(items.showsImported.map(\.show.id), done.report.setlistsAdded, why)
                XCTAssertEqual(items.showsReplaced.map(\.show.id), done.report.setlistsReplaced, why)
                XCTAssertEqual(items.songsKept.count, done.plan.songCounts.kept, why)
                XCTAssertEqual(items.showsKept.count, done.plan.setlistCounts.kept, why)
                for song in items.songsImported + items.songsReplaced + items.songsKept {
                    let after = try XCTUnwrap(done.contents.songs.first { $0.id == song.id }, why)
                    XCTAssertEqual(BackupPageRow.song(song), BackupPageRow.song(after), why)
                }
                let entered = items.showsImported + items.showsReplaced
                for show in entered.map(\.show) + items.showsKept {
                    let after = try XCTUnwrap(done.contents.setlists.first { $0.id == show.id }, why)
                    XCTAssertTrue(ShowSaveRule.sameSaved(show, after), why)
                }
                XCTAssertEqual(entered.compactMap(\.shortened).count, done.report.shortenedShows.count, why)
            }
        }
    }

    func testLeTenuteConDueVociDelTelefonoConLoStessoID() {
        let song = A476.song("Backup"), show = A476.show("Backup", [])
        let first = A476.song("Prima", id: song.id, bpm: 77), second = A476.song("Seconda", id: song.id, bpm: 78)
        let firstShow = A476.show("Primo", [], id: show.id), secondShow = A476.show("Secondo", [], id: show.id)
        let other = A476.song("Altra"), mineOther = A476.song("Mia altra", id: other.id)
        let m = A476.manifest([other, song], [show])
        let two = A476.backup(m, A476.Phone(songs: [first, second, mineOther], shows: [firstShow, secondShow]))
        let plan = two.plan(two.opening)
        XCTAssertEqual(plan.keptSongs.map(\.name), ["Mia altra", "Prima"], "la prima con quell'id, nell'ordine del backup")
        XCTAssertEqual(plan.keptSetlists.map(\.name), ["Primo"])
        let same = A476.backup(m, A476.Phone(songs: [first, song], shows: [firstShow, show]))
        XCTAssertEqual(same.plan(same.opening).keptSongs.count, 0, "una delle due e' uguale: non e' tenuta")
        XCTAssertEqual(same.plan(same.opening).keptSetlists.count, 0)
        var choices = two.opening
        choices.replaceSongIDs = [song.id]
        XCTAssertEqual(two.plan(choices).keptSongs.map(\.name), ["Mia altra"])
    }

    func testDueVociDelBackupConLoStessoID() {
        let one = A476.song("Prima"), two = A476.song("Seconda", id: one.id), out = UUID()
        let whole = A476.show("Intero", [one.id]), broken = A476.show("Rotto", [one.id, out], id: whole.id)
        let m = A476.manifest([one, two], [whole, broken])
        func items(_ phone: A476.Phone, _ choices: ImportSheetChoices) -> ImportResultItems {
            let done = A476.importing(A476.backup(m, phone), choices)
            return ImportResultItems.make(plan: done.plan, report: done.report)
        }
        let new = items(A476.Phone(), ImportSheetChoices(songIDs: [one.id], setlistIDs: [whole.id]))
        XCTAssertEqual(new.songsImported.map(\.name), ["Prima"], "la seconda non e' entrata")
        XCTAssertEqual(new.showsImported.map(\.show.name), ["Intero"])
        XCTAssertNil(new.showsImported.first?.shortened)
        let phone = A476.Phone(songs: [A476.song("Mia", id: one.id)], shows: [A476.show("Mio", [], id: whole.id)])
        let replaced = items(phone, ImportSheetChoices(replaceSongIDs: [one.id], replaceSetlistIDs: [whole.id]))
        XCTAssertEqual(replaced.songsReplaced.map(\.name), ["Seconda", "Seconda"], "tante quanti i conti, quella che c'e' adesso")
        XCTAssertEqual(replaced.showsReplaced.map(\.show.name), ["Rotto", "Rotto"])
        XCTAssertEqual(replaced.showsReplaced.map(\.show.songIDs), [[one.id], [one.id]])
        XCTAssertEqual(replaced.showsReplaced.compactMap(\.shortened).count, 2)
    }

    func testChiNonEntraNonEFraLeVoci() {
        let a = A476.song("A"), c = A476.song("C")
        let b = A476.backup(A476.manifest([a, c]))
        var report = CatalogImportReport()
        XCTAssertEqual(ImportResultItems.make(plan: b.plan(b.opening), report: report).songsImported.count, 0)
        report.songsAdded = [c.id, UUID()]
        XCTAssertEqual(ImportResultItems.make(plan: b.plan(b.opening), report: report).songsImported.map(\.name), ["C"])
    }

    func testIlRapportoPerID() throws {
        let a = A476.song("A"), whole = A476.show("Intero", [a.id]), broken = A476.show("Rotto", [UUID(), a.id])
        let done = A476.importing(A476.backup(A476.manifest([a], [whole, broken])),
                                  ImportSheetChoices(songIDs: [a.id], setlistIDs: [whole.id, broken.id]))
        let shortened = try XCTUnwrap(done.report.shortenedShows.first)
        XCTAssertEqual(done.report.shortenedByID, [broken.id: shortened])
        XCTAssertEqual(CatalogImportReport().shortenedByID, [:])
    }

    // MARK: 5.6 — il file assurdo

    func testUnBackupAssurdoNonFermaIlRisultato() {
        let (songs, shows) = A476.absurd()
        let b = A476.backup(A476.manifest(songs, shows, settings: true), files: ["", "../../songs.json"])
        for settings in [ImportedSettingsLine.importedWithSkipped(.max), .importedWithSkipped(.min), .notImported] {
            let pages = result(b, settings: settings), page = pages.firstPage()
            XCTAssertEqual(page.notImported?.detail?.text, "8 songs")
            XCTAssertEqual(pages.notImported().count, 8)
            let rows = (pages.imported().songs?.rows ?? []) + (pages.imported().shows?.rows ?? []) + (pages.audio()?.rows ?? [])
            XCTAssertFalse(rows.isEmpty)
            XCTAssertFalse(rows.contains { $0.spoken.isEmpty })
        }
    }
}
