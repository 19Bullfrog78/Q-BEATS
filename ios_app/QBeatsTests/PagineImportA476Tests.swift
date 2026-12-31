import XCTest

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1, TAPPA 1 (30/12/2026) — L'IMPORT A PAGINE: IL BANCO ===
// Mandato A476, par. 4.9. `RegoleImportA476Tests`: ogni regola da 4.1 a 4.8 col suo caso e col caso accanto che non la fa
// scattare, i due backup del collaudo di A475, i valori assurdi e il tempo. `PagineEImportA476Tests`: le pagine e l'import
// insieme. I testi attesi sono scritti per intero.

final class RegoleImportA476Tests: XCTestCase {

    /// La stessa voce, cambiata sul telefono.
    private func mine(_ song: Song, base: String? = nil) -> Song { A476.song("Mia", id: song.id, bpm: 77, base: base) }
    private func mine(_ show: Setlist) -> Setlist { A476.show("Mio", show.songIDs, id: show.id) }

    private func texts(_ lines: [BackupPageLine]) -> [String] { lines.map(\.text) }

    private func versions(_ pages: ImportPages) -> ImportVersionsPage { pages.versions(phoneTimeZone: A476.italy) }

    /// Una canzone diversa sola: la sua riga in «Versions».
    private func version(phone: Song, backup: Song) throws -> ImportVersionRow {
        let pages = A476.backup(A476.manifest([backup]), A476.Phone(songs: [phone])).pages()
        return try XCTUnwrap(versions(pages).songs?.rows.first)
    }

    private func version(phone: Setlist, backup: Setlist, songs: [Song] = [], timeZone: TimeZone = A476.italy) throws
        -> ImportVersionRow {
        let pages = A476.backup(A476.manifest(songs, [backup]), A476.Phone(songs: songs, shows: [phone])).pages()
        return try XCTUnwrap(pages.versions(phoneTimeZone: timeZone).shows?.rows.first)
    }

    // MARK: 4.1 a — «To import»

    func testToImportColContoDelleScelte() {
        let songs = (0..<4).map { A476.song("\($0)") }, show = A476.show("Sagra", [songs[0].id])
        let b = A476.backup(A476.manifest(songs, [show]))
        XCTAssertEqual(b.pages().firstPage().toImport,
                       BackupSummaryRow(title: "To import", detail: .written("4 songs \u{00B7} 1 show")))
        var choices = b.opening
        choices.songIDs.remove(songs[3].id)
        XCTAssertEqual(b.pages(choices).firstPage().toImport?.detail?.text, "3 of 4 songs \u{00B7} 1 show")
        XCTAssertEqual(b.pages(ImportSheetChoices()).firstPage().toImport?.detail?.text, "0 of 4 songs \u{00B7} 0 of 1 show",
                       "la riga resta anche se non e' scelta nessuna")
        let here = A476.backup(A476.manifest([songs[0]]), A476.Phone(songs: [mine(songs[0])]))
        XCTAssertNil(here.pages().firstPage().toImport, "una diversa non e' nuova")
    }

    func testGliShowIncompletiDiToImport() {
        let a = A476.song("A"), out = A476.song("Fuori", bpm: 900)
        let whole = A476.show("Intero", [a.id]), broken = A476.show("Rotto", [a.id, out.id])
        let empty = A476.show("Nessuna", [out.id]), none = A476.show("Vuoto", [])
        let b = A476.backup(A476.manifest([a, out], [whole, broken, empty, none]))
        func amber(_ choices: ImportSheetChoices) -> [String] { texts(b.pages(choices).firstPage().toImport?.notices ?? []) }
        XCTAssertEqual(amber(b.opening), ["2 incomplete shows"], "anche quello che resta senza nessuna; uno show vuoto no")
        var choices = b.opening
        choices.setlistIDs = [whole.id, broken.id]
        XCTAssertEqual(amber(choices), ["1 incomplete show"], "solo gli scelti")
        choices.setlistIDs = [whole.id]
        XCTAssertEqual(amber(choices), [])
        choices.songIDs = []
        XCTAssertEqual(amber(choices), ["1 incomplete show"], "manca perche' non e' scelta")
    }

    // MARK: 4.1 b — «Versions»

    func testVersionsConLaSceltaADestra() {
        let a = A476.song("A"), c = A476.song("C"), show = A476.show("Sagra", [])
        let b = A476.backup(A476.manifest([a, c], [show]), A476.Phone(songs: [mine(a), mine(c)], shows: [mine(show)]))
        func row(_ songs: Set<UUID>, _ shows: Set<UUID>) -> BackupSummaryRow? {
            b.pages(ImportSheetChoices(replaceSongIDs: songs, replaceSetlistIDs: shows)).firstPage().versions
        }
        XCTAssertEqual(row([], []), BackupSummaryRow(title: "Versions", detail: .written("2 songs \u{00B7} 1 show"),
                                                     choice: "This device"))
        XCTAssertEqual(row([a.id, c.id], [show.id])?.choice, "Backup")
        XCTAssertEqual(row([a.id], [])?.choice, "Mixed")
        XCTAssertEqual(row([a.id, c.id], [])?.choice, "Mixed", "canzoni e show insieme")
        XCTAssertEqual(row([a.id], [])?.detail?.text, "2 songs \u{00B7} 1 show", "conto semplice")
        XCTAssertNil(A476.backup(A476.manifest([a])).pages().firstPage().versions)
    }

    func testGliShowIncompletiDiVersionsSoloSuBackup() {
        let out = A476.song("Fuori", bpm: 900), a = A476.song("A")
        let broken = A476.show("Rotto", [out.id]), whole = A476.show("Intero", [a.id])
        let b = A476.backup(A476.manifest([out, a], [broken, whole]),
                            A476.Phone(songs: [a], shows: [mine(broken), mine(whole)]))
        func amber(_ shows: Set<UUID>) -> [String] {
            texts(b.pages(ImportSheetChoices(replaceSetlistIDs: shows)).firstPage().versions?.notices ?? [])
        }
        XCTAssertEqual(amber([]), [], "su «This device» no")
        XCTAssertEqual(amber([whole.id]), [])
        XCTAssertEqual(amber([broken.id, whole.id]), ["1 incomplete show"])
    }

    // MARK: 4.1 c — «Can't import»

    func testCantImportInAmbra() {
        let out = A476.song("Fuori", bpm: 900), other = A476.song("Altra", bpm: 1), good = A476.song("Buona")
        let one = A476.backup(A476.manifest([out, good])).pages().firstPage().cantImport
        XCTAssertEqual(one, BackupSummaryRow(title: "Can't import", detail: .written("1 song"), isAmber: true))
        XCTAssertEqual(A476.backup(A476.manifest([out, other])).pages().firstPage().cantImport?.detail?.text, "2 songs")
        XCTAssertNil(A476.backup(A476.manifest([good])).pages().firstPage().cantImport)
    }

    // MARK: 4.2 e 4.5 — le uguali, e tutto uguale

    func testLeUgualiSottoIlRiquadro() {
        let a = A476.song("A"), c = A476.song("C"), new = A476.song("Nuova"), show = A476.show("Sagra", [])
        let phone = A476.Phone(songs: [a, c], shows: [show])
        let page = A476.backup(A476.manifest([a, c, new], [show]), phone).pages().firstPage()
        XCTAssertEqual(page.alreadyHere?.text, "2 songs \u{00B7} 1 show already on this device")
        XCTAssertEqual(page.alreadyHere?.spoken, "2 songs, 1 show already on this device")
        XCTAssertEqual(page.allHere, [])
        XCTAssertNil(A476.backup(A476.manifest([new])).pages().firstPage().alreadyHere)
    }

    func testTuttoUgualeINumeriGrandi() {
        let songs = (0..<24).map { A476.song("\($0)") }, shows = (0..<22).map { A476.show("\($0)", []) }
        func page(_ m: BackupManifest) -> ImportFirstPage {
            A476.backup(m, A476.Phone(songs: songs, shows: shows)).pages().firstPage()
        }
        let all = page(A476.manifest(songs, shows, settings: true))
        XCTAssertEqual(all.allHere, [BackupBigNumber(number: "24", word: "songs"), BackupBigNumber(number: "22", word: "shows")])
        XCTAssertNil(all.toImport)
        XCTAssertNil(all.versions)
        XCTAssertNil(all.cantImport)
        XCTAssertNil(all.alreadyHere)
        XCTAssertEqual(all.appSettings?.detail?.text, "Yours stay")
        XCTAssertFalse(all.isImportOn)
        XCTAssertEqual(page(A476.manifest([songs[0]])).allHere, [BackupBigNumber(number: "1", word: "song")], "lo zero no")
        XCTAssertEqual(page(A476.manifest([songs[0], A476.song("Fuori", bpm: 900)])).allHere, [], "con una fuori misura no")
        XCTAssertEqual(page(A476.manifest([])).allHere, [])
    }

    // MARK: 4.3 — «App settings»

    func testAppSettings() {
        let b = A476.backup(A476.manifest([A476.song("A")], settings: true))
        let on = b.pages().firstPage()
        XCTAssertEqual([on.appSettings?.title, on.appSettings?.detail?.text], ["App settings", "Replace yours"])
        XCTAssertEqual(on.appSettings?.spoken, "App settings, replace yours")
        var choices = b.opening
        choices.importSettings = false
        let off = b.pages(choices).firstPage()
        XCTAssertEqual(off.appSettings?.detail?.text, "Yours stay")
        XCTAssertEqual(off.appSettings?.spoken, "App settings, yours stay")
        XCTAssertNil(A476.backup(A476.manifest([A476.song("A")])).pages().firstPage().appSettings, "il backup non le ha")
    }

    // MARK: 4.4 — «Audio»

    func testAudioConLaLevetta() {
        let a = A476.song("A", base: "a.wav"), c = A476.song("C", base: "c.wav")
        let b = A476.backup(A476.manifest([a, c]))
        let on = b.pages().firstPage()
        XCTAssertEqual(on.audio, BackupSummaryRow(title: "Audio", detail: .written("2 backing tracks")))
        XCTAssertTrue(on.audioHasSwitch)
        var choices = b.opening
        choices.songIDs = [a.id]
        XCTAssertEqual(b.pages(choices).firstPage().audio?.detail?.text, "1 backing track", "solo quelle che entrano")
        choices.songIDs = []
        XCTAssertEqual(b.pages(choices).firstPage().audio, BackupSummaryRow(title: "Audio"), "a zero niente conto")
        choices = b.opening
        choices.includeAudio = false
        let off = b.pages(choices).firstPage()
        XCTAssertEqual(off.audio, BackupSummaryRow(title: "Audio"), "a levetta spenta niente conto")
        XCTAssertTrue(off.audioHasSwitch)
        let missing = A476.backup(A476.manifest([a, c]), files: ["a.wav"]).pages().firstPage()
        XCTAssertEqual(missing.audio, BackupSummaryRow(title: "Audio", detail: .written("1 backing track"),
                                                       notices: [.written("1 backing track left out")]))
    }

    func testAudioSenzaLevettaESenzaRiga() {
        XCTAssertNil(A476.backup(A476.manifest([A476.song("Nuda")])).pages().firstPage().audio)
        let same = A476.song("Uguale", base: "a.wav")
        XCTAssertNil(A476.backup(A476.manifest([same]), A476.Phone(songs: [same])).pages().firstPage().audio)
        let left = A476.basePersa().pages().firstPage()
        XCTAssertEqual(left.audio, BackupSummaryRow(title: "Audio", notices: [.written("1 backing track left out")]))
        XCTAssertFalse(left.audioHasSwitch)
    }

    func testAudioSpentaDiceLeBasiCheIlTelefonoPerde() {
        let song = A476.song("A", base: "a.wav"), new = A476.song("Nuova", base: "n.wav")
        let b = A476.backup(A476.manifest([song, new]), A476.Phone(songs: [mine(song, base: "mia.wav")]))
        var choices = b.opening
        choices.includeAudio = false
        XCTAssertEqual(b.pages(choices).firstPage().audio?.notices, [], "la nuova senza base e' quello che si e' chiesto")
        choices.replaceSongIDs = [song.id]
        XCTAssertEqual(texts(b.pages(choices).firstPage().audio?.notices ?? []), ["1 backing track left out"])
    }

    // MARK: «Import» acceso e le scelte che valgono

    func testImportAccesoELeScelteCheValgono() {
        let same = A476.song("Uguale"), other = A476.song("Diversa"), new = A476.song("Nuova")
        let b = A476.backup(A476.manifest([same, other, new], settings: true), A476.Phone(songs: [same, mine(other)]))
        func page(_ choices: ImportSheetChoices) -> ImportFirstPage { b.pages(choices).firstPage() }
        XCTAssertFalse(page(ImportSheetChoices()).isImportOn)
        XCTAssertTrue(page(ImportSheetChoices(songIDs: [new.id])).isImportOn)
        XCTAssertTrue(page(ImportSheetChoices(replaceSongIDs: [other.id])).isImportOn)
        XCTAssertTrue(page(ImportSheetChoices(importSettings: true)).isImportOn)
        let stale = page(ImportSheetChoices(songIDs: [same.id, other.id], replaceSongIDs: [same.id, new.id]))
        XCTAssertFalse(stale.isImportOn)
        XCTAssertEqual(stale.effectiveChoices, ImportSheetChoices())
    }

    // MARK: 4.6 — la pagina «To import»

    func testLaPaginaToImport() throws {
        let a = A476.song("A", [A476.section(bpm: 88), A476.section(bpm: 92.5)], base: "a.wav")
        let c = A476.song("C", base: "manca.wav"), here = A476.song("Qui")
        let b = A476.backup(A476.manifest([a, c, here], [A476.show("Sagra", [a.id, c.id, here.id])]),
                            A476.Phone(songs: [mine(here)]), files: ["a.wav"])
        let page = b.pages().toImport()
        XCTAssertNil(page.note)
        let songs = try XCTUnwrap(page.songs), shows = try XCTUnwrap(page.shows)
        XCTAssertEqual(songs.title, "Songs (2)", "la diversa non c'e'")
        XCTAssertEqual(songs.isAllOn, true)
        XCTAssertEqual(songs.rows.map(\.name), ["A", "C"])
        XCTAssertEqual(songs.rows.map { $0.detail?.text }, ["88\u{2013}92.5 BPM \u{00B7} 4/4", "120 BPM \u{00B7} 4/4"])
        XCTAssertEqual(songs.rows.map { texts($0.notices) }, [[], ["Without backing track"]])
        XCTAssertEqual(songs.rows.map(\.isChosen), [true, true])
        XCTAssertEqual(shows.title, "Shows (1)")
        XCTAssertEqual(shows.rows.first?.detail?.text, "3 songs")
        XCTAssertEqual(shows.rows.first?.notices, [])
    }

    func testLaPaginaToImportConUnaCanzoneTolta() throws {
        let a = A476.song("A"), c = A476.song("C", base: "manca.wav"), lonely = A476.song("Sola")
        let both = A476.show("Sagra", [a.id, c.id]), only = A476.show("Breve", [c.id])
        let b = A476.backup(A476.manifest([a, c, lonely], [both, only]), files: [])
        var choices = b.opening
        choices.songIDs = [a.id]
        let page = b.pages(choices).toImport()
        let songs = try XCTUnwrap(page.songs), shows = try XCTUnwrap(page.shows)
        XCTAssertEqual([songs.title, songs.spokenTitle], ["Songs (1 of 3)", "Songs, 1 of 3 selected"])
        XCTAssertEqual(songs.isAllOn, false)
        XCTAssertEqual(songs.rows.map(\.isChosen), [true, false, false])
        XCTAssertEqual(songs.rows.map { texts($0.notices) }, [[], ["Sagra and Breve will be without it"], []],
                       "non scelta: niente base persa; nessuno show la nomina: niente")
        XCTAssertEqual(shows.rows.map { $0.detail?.text }, [nil, nil])
        XCTAssertEqual(shows.rows.map { texts($0.notices) }, [["Without #2 C"], ["no songs", "Without #1 C"]])
        choices.setlistIDs = [only.id]
        let less = b.pages(choices).toImport()
        XCTAssertEqual(less.songs?.rows.map { texts($0.notices) }, [[], ["Breve will be without it"], []],
                       "solo gli show che entrano")
        XCTAssertEqual(less.shows?.rows.map { texts($0.notices) }, [["Without #2 C"], ["no songs", "Without #1 C"]],
                       "scelto o no")
        XCTAssertEqual(less.shows?.title, "Shows (1 of 2)")
    }

    func testToImportSenzaUnaParte() {
        let song = A476.song("A"), show = A476.show("Sagra", [])
        XCTAssertNil(A476.backup(A476.manifest([song])).pages().toImport().shows)
        XCTAssertNil(A476.backup(A476.manifest([], [show])).pages().toImport().songs)
        XCTAssertEqual(A476.backup(A476.manifest([song]), A476.Phone(songs: [song])).pages().toImport(),
                       BackupListPage(note: nil, songs: nil, shows: nil))
    }

    // MARK: 4.7 — «Versions»: «For all:» e l'ordine

    func testForAll() {
        let a = A476.song("A"), c = A476.song("C"), new = A476.song("Nuova"), show = A476.show("Sagra", [])
        let b = A476.backup(A476.manifest([a, c, new], [show], settings: true),
                            A476.Phone(songs: [mine(a), mine(c)], shows: [mine(show)]))
        let opened = versions(b.pages())
        XCTAssertEqual(opened.forAll, .keep)
        XCTAssertEqual([opened.songs?.title, opened.songs?.spokenTitle], ["Songs (2)", "Songs, 2"])
        XCTAssertEqual([opened.shows?.title, opened.shows?.spokenTitle], ["Shows (1)", "Shows, 1"])

        let all = b.pages().choosingForAll(.replace, from: b.opening)
        var expected = b.opening
        expected.replaceSongIDs = [a.id, c.id]
        expected.replaceSetlistIDs = [show.id]
        XCTAssertEqual(all, expected, "tutte le diverse, e il resto non cambia")
        XCTAssertEqual(versions(b.pages(all)).forAll, .replace)
        XCTAssertEqual(versions(b.pages(all)).songs?.rows.map(\.choice), [.replace, .replace])
        XCTAssertEqual(b.pages(all).choosingForAll(.keep, from: all), b.opening)

        var mixed = b.opening
        mixed.replaceSongIDs = [c.id]
        XCTAssertNil(versions(b.pages(mixed)).forAll)
        XCTAssertEqual(versions(b.pages(mixed)).songs?.rows.map(\.choice), [.keep, .replace], "nell'ordine del backup")
        XCTAssertNil(versions(A476.backup(A476.manifest([new])).pages()).songs)
        XCTAssertNil(versions(A476.backup(A476.manifest([new])).pages()).shows)
    }

    // MARK: 4.7 a, b — il titolo e i valori

    func testIValoriDiUnaCanzone() throws {
        let phone = A476.song("Live 1\u{2013}2", bpm: 120)
        var backup = A476.song("Sua", id: phone.id, [A476.section(bpm: 88, beats: 7, unit: 8), A476.section(bpm: 92.5)])
        let every = try version(phone: phone, backup: backup)
        XCTAssertEqual(every.name, "Live 1\u{2013}2", "il nome sul telefono")
        XCTAssertEqual(texts(every.phoneValues), ["Live 1\u{2013}2", "120 BPM", "4/4", "1 section"])
        XCTAssertEqual(texts(every.backupValues), ["Sua", "88\u{2013}92.5 BPM", "7/8", "2 sections"])
        XCTAssertNil(every.note)
        XCTAssertEqual(every.spoken, "Live 1\u{2013}2")
        XCTAssertEqual(every.spokenThisDevice, "This device, Live 1\u{2013}2, 120 BPM, 4/4, 1 section")
        XCTAssertEqual(every.spokenBackup, "Backup, Sua, 88 to 92.5 BPM, 7/8, 2 sections")

        backup = phone
        backup.sections[0].bpm = 126.5
        let bpm = try version(phone: phone, backup: backup)
        XCTAssertEqual([texts(bpm.phoneValues), texts(bpm.backupValues)], [["120 BPM"], ["126.5 BPM"]], "solo quello diverso")

        backup.sections = []
        let empty = try version(phone: phone, backup: backup)
        XCTAssertEqual([texts(empty.phoneValues), texts(empty.backupValues)], [["1 section"], ["0 sections"]],
                       "senza sezioni BPM e tempo non si confrontano")
    }

    func testIValoriDiUnoShow() throws {
        let songs = (0..<4).map { A476.song("\($0)") }
        let phone = A476.show("Mio", [songs[0].id])
        let late = Date(timeInterval: 11.5 * 3600, since: A476.noon)   // le 23:30 GMT: in Italia e' gia' il 29
        var backup = A476.show("Suo", songs.map(\.id), id: phone.id, date: late)
        let every = try version(phone: phone, backup: backup, songs: songs)
        XCTAssertEqual(every.name, "Mio")
        XCTAssertEqual(texts(every.phoneValues), ["Mio", "1 song", "28 Dec 2026"])
        XCTAssertEqual(texts(every.backupValues), ["Suo", "4 songs", "29 Dec 2026"])
        let greenwich = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        XCTAssertEqual(texts(try version(phone: phone, backup: backup, songs: songs, timeZone: greenwich).backupValues),
                       ["Suo", "4 songs"], "nel fuso del telefono: lo stesso giorno non si scrive")
        backup = phone
        backup.name = "Suo"
        XCTAssertEqual(texts(try version(phone: phone, backup: backup, songs: songs).backupValues), ["Suo"])
    }

    func testLeCanzoniDiUnoShowIncompleto() throws {
        let songs = (0..<3).map { A476.song("\($0)") }, out = A476.song("Fuori", bpm: 900)
        let show = A476.show("Sagra", songs.map(\.id) + [out.id]), alone = A476.show("Sola", [out.id])
        let b = A476.backup(A476.manifest(songs + [out], [show, alone]),
                            A476.Phone(songs: songs, shows: [mine(show), A476.show("Sola", [], id: alone.id)]))
        for replaced in [Set<UUID>(), [show.id, alone.id]] {
            let rows = try XCTUnwrap(versions(b.pages(ImportSheetChoices(replaceSetlistIDs: replaced))).shows?.rows)
            XCTAssertEqual(texts(rows[0].phoneValues), ["Mio", "4 songs"])
            XCTAssertEqual(texts(rows[0].backupValues), ["Sagra", "3 of 4 songs"])
            XCTAssertEqual(texts(rows[1].phoneValues), ["0 songs"])
            XCTAssertEqual(texts(rows[1].backupValues), ["no songs"])
            XCTAssertEqual(rows.map { $0.note?.text }, ["Backup: without #4 Fuori", "Backup: without #1 Fuori"],
                           "su «This device» e su «Backup»")
            XCTAssertEqual(rows.map(\.isNoteAmber), [true, true])
        }
    }

    // MARK: 4.7 c — la riga sotto il nome

    func testSomethingElseSoloSenzaValori() throws {
        var backup = A476.song("A", bpm: 120.01), phone = backup
        phone.sections[0].bpm = 120.04
        phone.sections[0].notes = "piano"
        let row = try version(phone: phone, backup: backup)
        XCTAssertEqual(row.note?.text, "Something else is different", "al decimo si leggono uguali")
        XCTAssertFalse(row.isNoteAmber)
        XCTAssertEqual(row.phoneValues, [])
        XCTAssertEqual(row.backupValues, [])
        XCTAssertEqual(row.spokenBackup, "Backup")
        backup.name = "B"
        XCTAssertNil(try version(phone: phone, backup: backup).note)
        let show = A476.show("Sagra", [UUID(), UUID()])
        let turned = A476.show("Sagra", show.songIDs.reversed(), id: show.id)
        let songs = show.songIDs.map { A476.song("x", id: $0) }
        XCTAssertEqual(try version(phone: show, backup: turned, songs: songs).note?.text, "Something else is different")
    }

    func testDifferentBackingTrack() throws {
        let phone = A476.song("A", base: "mia.wav")
        var backup = phone
        backup.backtrackFilename = "sua.wav"
        let only = try version(phone: phone, backup: backup)
        XCTAssertEqual(only.note?.text, "Different backing track", "prima di «Something else is different»")
        XCTAssertFalse(only.isNoteAmber)
        backup.sections[0].bpm = 99
        let both = try version(phone: phone, backup: backup)
        XCTAssertEqual(both.note?.text, "Different backing track", "anche coi valori diversi")
        XCTAssertEqual(texts(both.backupValues), ["99 BPM"])
        backup.backtrackFilename = "MIA.wav"
        XCTAssertNil(try version(phone: phone, backup: backup).note, "la stessa base")
        var bare = phone
        bare.backtrackFilename = nil
        bare.sections[0].bpm = 99
        XCTAssertNil(try version(phone: bare, backup: phone).note, "il telefono non ne ha, e quella del backup arriva")
    }

    /// 157 A, tutti i casi: la riga su «This device», e quella dopo aver scelto «Backup».
    func testLaBasePersaSuThisDeviceEQuellaDopoBackup() throws {
        struct Case {
            let name: String
            var phone: String? = "mia.wav"
            var backup: String? = "sua.wav"
            var audio = true
            var files: Set<String> = ["sua.wav", "mia.wav", "MIA.wav"]
            /// Una nuova, scelta, che nel backup porta questa base.
            var alsoNew: String? = nil
            /// Un'altra canzone del telefono con questa base.
            var alsoOnPhone: String? = nil
            let loses: Bool
        }
        let cases = [
            Case(name: "stessa base", backup: "MIA.wav", loses: false),
            Case(name: "stessa base, il file manca", backup: "MIA.wav", files: [], loses: false),
            Case(name: "stessa base, levetta spenta", backup: "MIA.wav", audio: false, loses: false),
            Case(name: "altra base", loses: false),
            Case(name: "altra base, il file manca", files: [], loses: true),
            Case(name: "altra base, levetta spenta", audio: false, loses: true),
            Case(name: "nessuna base nel backup", backup: nil, loses: true),
            Case(name: "nessuna base nel backup, levetta spenta", backup: nil, audio: false, loses: true),
            Case(name: "nome doppio", alsoNew: "SUA.wav", loses: true),
            Case(name: "nome non doppio", alsoNew: "terza.wav", loses: false),
            Case(name: "stessa base, nome doppio", backup: "MIA.wav", alsoNew: "mia.WAV", loses: false),
            Case(name: "base di un'altra del telefono", alsoOnPhone: "SUA.WAV", loses: true),
            Case(name: "il telefono non ne ha", phone: nil, loses: false),
            Case(name: "il telefono non ne ha, il file manca", phone: nil, files: [], loses: true),
            Case(name: "il telefono non ne ha, levetta spenta", phone: nil, audio: false, loses: false),
            Case(name: "nessuna da nessuna parte", phone: nil, backup: nil, loses: false)
        ]
        for one in cases {
            let song = A476.song("A", base: one.backup)
            var songs = [song], phone = [mine(song, base: one.phone)]
            if let base = one.alsoNew { songs.append(A476.song("Nuova", base: base)) }
            if let base = one.alsoOnPhone { phone.append(A476.song("Del telefono", base: base)) }
            let b = A476.backup(A476.manifest(songs), A476.Phone(songs: phone), files: one.files)
            var choices = b.opening
            if !one.audio { choices.includeAudio = false }
            for replaced in [Set<UUID>(), [song.id]] {
                choices.replaceSongIDs = replaced
                let row = try XCTUnwrap(versions(b.pages(choices)).songs?.rows.first, one.name)
                XCTAssertEqual(row.isNoteAmber, one.loses, "\(one.name), \(replaced.count)")
                XCTAssertEqual(row.note?.text == "Backup: without backing track", one.loses, "\(one.name), \(replaced.count)")
            }
            // La scelta vera: e' fra quelle che restano senza.
            let losing = b.losingBase(b.plan(choices), includeAudio: b.pages(choices).effectiveChoices.includeAudio)
            XCTAssertEqual(losing.contains { $0.id == song.id }, one.loses, one.name)
        }
    }

    func testIlNomeDoppioContaSoloSeLAltraEntra() throws {
        let song = A476.song("A", base: "sua.wav"), new = A476.song("Nuova", base: "SUA.wav")
        let b = A476.backup(A476.manifest([song, new]), A476.Phone(songs: [mine(song, base: "mia.wav")]))
        var choices = b.opening
        XCTAssertEqual(versions(b.pages(choices)).songs?.rows.first?.isNoteAmber, true)
        choices.songIDs = []
        XCTAssertEqual(versions(b.pages(choices)).songs?.rows.first?.isNoteAmber, false)
    }

    // MARK: 4.8 — «Can't import»

    func testLaPaginaCantImport() {
        var two = A476.song("Highway Star", bpm: 900)
        two.sections[0].repetitions = 5000
        let blank = A476.song("  ", bpm: 640), show = A476.show("Sagra", [blank.id])
        let b = A476.backup(A476.manifest([two, A476.song("Buona"), blank], [show]))
        let rows = b.pages().cantImport()
        XCTAssertEqual(rows.map(\.name), ["Highway Star", "Untitled song"], "nell'ordine del backup")
        XCTAssertEqual(rows.map { texts($0.notices) }, [["BPM 900 \u{00B7} allowed 20\u{2013}500 \u{00B7} +1 more"],
                                                        ["BPM 640 \u{00B7} allowed 20\u{2013}500", "Sagra will be without it"]])
        XCTAssertEqual(rows.map(\.detail), [nil, nil])
        XCTAssertEqual(rows.map(\.isChosen), [nil, nil])
        XCTAssertEqual(rows.last?.spoken, "Untitled song, BPM 640, allowed 20 to 500, Sagra will be without it")
        var choices = b.opening
        choices.setlistIDs = []
        XCTAssertEqual(b.pages(choices).cantImport().map(\.notices.count), [1, 1], "lo show non entra")
        let here = A476.backup(b.manifest, A476.Phone(songs: [mine(blank)]))
        XCTAssertEqual(here.pages().cantImport().map(\.notices.count), [1, 1], "il telefono ce l'ha")
        XCTAssertEqual(A476.backup(A476.manifest([A476.song("Buona")])).pages().cantImport(), [])
    }

    // MARK: 4.9 — i due backup del collaudo di A475

    func testIlBackupMistoDelCollaudo() throws {
        let m = A476.misto(), b = m.backup
        let page = b.pages().firstPage()
        XCTAssertEqual(page.toImport?.spoken, "To import, 4 songs, 2 shows, 1 incomplete show")
        XCTAssertEqual(page.versions?.spoken, "Versions, 2 songs, 2 shows, This device")
        XCTAssertEqual(page.cantImport?.spoken, "Can't import, 1 song")
        XCTAssertEqual(page.alreadyHere?.text, "2 songs \u{00B7} 1 show already on this device")
        XCTAssertEqual(page.audio?.spoken, "Audio, 1 backing track, 1 backing track left out")
        XCTAssertTrue(page.audioHasSwitch)
        XCTAssertNotNil(page.appSettings)
        XCTAssertTrue(page.isImportOn)

        let songs = try XCTUnwrap(b.pages().toImport().songs), shows = try XCTUnwrap(b.pages().toImport().shows)
        XCTAssertEqual(songs.rows.map(\.spoken), ["A475 Nuova con la base, 88 to 92.5 BPM, 4/4",
                                                  "A475 Senza file, 105 BPM, 4/4, Without backing track",
                                                  "Untitled song, 130 BPM, 4/4",
                                                  "A475 Una canzone col nome davvero molto lungo, 140 BPM, 4/4"])
        XCTAssertEqual(BackupPageOrder.opening(songs.rows), [m.noFile.id, m.new.id, m.untitled.id, m.long.id])
        XCTAssertEqual(shows.rows.map(\.spoken), ["A475 Gran festa di fine anno in piazza, Without #2 A475 Fast One",
                                                  "A475 Breve, 1 song"])
        XCTAssertEqual(b.pages().cantImport().map(\.spoken),
                       ["A475 Fast One, BPM 640, allowed 20 to 500, A475 Gran festa di fine anno in piazza will be without it"])

        let page2 = versions(b.pages())
        XCTAssertEqual(page2.songs?.rows.map(\.name), ["A475 Cambia", "A475 Resta"])
        XCTAssertEqual(page2.songs?.rows.map(\.spokenThisDevice), ["This device, 120 BPM", "This device, 90 BPM"])
        XCTAssertEqual(page2.songs?.rows.map(\.spokenBackup), ["Backup, 126.5 BPM", "Backup, 92.5 BPM"])
        XCTAssertEqual(page2.shows?.rows.map(\.spokenBackup), ["Backup, 4 songs", "Backup"])
        XCTAssertEqual(page2.shows?.rows.map { $0.note?.text }, [nil, "Something else is different"])

        // Senza «A475 Nuova con la base» e senza la canzone senza nome.
        var fewer = b.opening
        fewer.songIDs.subtract([m.new.id, m.untitled.id])
        fewer.replaceSetlistIDs = [m.evening.id]
        let less = b.pages(fewer)
        XCTAssertEqual(less.firstPage().toImport?.spoken, "To import, 2 of 4 songs, 2 shows, 2 incomplete shows")
        XCTAssertEqual(less.firstPage().versions?.spoken, "Versions, 2 songs, 2 shows, Mixed, 1 incomplete show")
        XCTAssertEqual(less.toImport().songs?.rows[2].spoken, "Untitled song, 130 BPM, 4/4, A475 Breve will be without it")
        XCTAssertEqual(less.toImport().shows?.rows[1].spoken, "A475 Breve, no songs, Without #1")
        XCTAssertEqual(versions(less).shows?.rows[0].spoken, "A475 Serata, Backup: without #4 A475 Nuova con la base")
        XCTAssertEqual(versions(less).shows?.rows[0].spokenBackup, "Backup, 3 of 4 songs")
    }

    func testIlBackupConLaBaseNonPortata() {
        let b = A476.basePersa(), page = b.pages().firstPage()
        XCTAssertEqual(page.toImport?.detail?.text, "1 song")
        XCTAssertNil(page.versions)
        XCTAssertNil(page.cantImport)
        XCTAssertEqual(page.alreadyHere?.text, "1 song already on this device")
        XCTAssertNil(page.appSettings)
        XCTAssertEqual(page.audio?.spoken, "Audio, 1 backing track left out")
        XCTAssertFalse(page.audioHasSwitch, "l'avviso senza la levetta")
        XCTAssertEqual(b.pages().toImport().songs?.rows.map(\.spoken),
                       ["A475 Base non portata, 115 BPM, 4/4, Without backing track"])
    }

    // MARK: 4.9 — il file assurdo

    func testUnBackupAssurdoNonFermaLePagine() {
        let (songs, shows) = A476.absurd()
        let m = A476.manifest(songs, shows, settings: true)
        let long = songs[songs.count - 1]
        for phone in [A476.Phone(), A476.Phone(songs: [mine(long), mine(long)], shows: [shows[2], shows[0]])] {
            let b = A476.backup(m, phone, files: ["", "../../songs.json"])
            let ids = Set(songs.map(\.id)), showIDs = Set(shows.map(\.id))
            let all = ImportSheetChoices(songIDs: ids, setlistIDs: showIDs, replaceSongIDs: ids, replaceSetlistIDs: showIDs,
                                         includeAudio: true, importSettings: true)
            for choices in [b.opening, all, ImportSheetChoices()] {
                let pages = b.pages(choices), first = pages.firstPage()
                XCTAssertEqual(first.cantImport?.detail?.text, "8 songs")
                XCTAssertEqual(pages.cantImport().count, 8)
                XCTAssertFalse(pages.cantImport().contains { $0.spoken.isEmpty })
                let new = pages.toImport(), different = versions(pages)
                let newRows = (new.songs?.rows ?? []) + (new.shows?.rows ?? [])
                let differentRows = (different.songs?.rows ?? []) + (different.shows?.rows ?? [])
                XCTAssertFalse(newRows.contains { $0.spoken.isEmpty } || differentRows.contains { $0.spoken.isEmpty })
                XCTAssertTrue(differentRows.allSatisfy { $0.phoneValues.count == $0.backupValues.count })
                XCTAssertEqual(newRows.isEmpty, first.toImport == nil)
                XCTAssertEqual(differentRows.isEmpty, first.versions == nil)
                XCTAssertEqual(BackupPageOrder.arranged(newRows, by: BackupPageOrder.opening(newRows)).count, newRows.count)
            }
        }
        XCTAssertFalse(A476.backup(A476.manifest([])).pages().firstPage().isImportOn)
    }

    // MARK: 4.9 — il tempo

    /// 200 canzoni diverse da otto sezioni, tutte con la base, e 30 show diversi da 25 canzoni. Il foglio rifa' `ImportPages` a
    /// ogni tocco e chiede una pagina: il tempo di ognuna va nel registro della run, senza soglia.
    func testIlTempoDellaPrimaPaginaEDiVersions() {
        let songs = (0..<200).map { index in
            A476.song("Song \(index)", (0..<8).map { A476.section(bpm: 120 + Double($0)) }, base: "base\(index).wav")
        }
        let shows = (0..<30).map { index in
            A476.show("Show \(index)", (0..<25).map { songs[(index * 7 + $0) % 200].id })
        }
        let phoneSongs = songs.enumerated().map { index, song in
            A476.song("Mia \(index)", id: song.id, (0..<8).map { A476.section(bpm: 90 + Double($0)) }, base: "mia\(index).wav")
        }
        let phone = A476.Phone(songs: phoneSongs, shows: shows.map { mine($0) })
        let b = A476.backup(A476.manifest(songs, shows, settings: true), phone)
        let choices = b.opening
        func measure(_ name: String, _ page: () -> Int) {
            var times: [Double] = []
            for _ in 0..<30 {
                let begin = DispatchTime.now().uptimeNanoseconds
                let count = page()
                times.append(Double(DispatchTime.now().uptimeNanoseconds - begin) / 1_000_000)
                XCTAssertEqual(count, 200, name)
            }
            times.sort()
            print("[A476] \(name), 200 canzoni diverse e 30 show, 30 volte: "
                  + String(format: "minimo %.2f ms, mediana %.2f ms, massimo %.2f ms", times[0], times[15], times[29]))
        }
        measure("prima pagina") { b.pages(choices).firstPage().versions?.detail?.text == "200 songs \u{00B7} 30 shows" ? 200 : 0 }
        measure("Versions") { b.pages(choices).versions(phoneTimeZone: A476.italy).songs?.rows.count ?? 0 }
    }
}

// MARK: - Le pagine e l'import insieme

final class PagineEImportA476Tests: XCTestCase {

    private func each(_ check: (A476.Backup, ImportSheetChoices, String) throws -> Void) rethrows {
        for backup in A476.backups() {
            for (name, choices) in A476.variants(backup) { try check(backup, choices, "\(backup.name), \(name)") }
        }
    }

    private func incompleteNotice(_ count: Int) -> [BackupPageLine] {
        count > 0 ? [BackupPageLine.written(BackupPageText.incompleteShows(count))] : []
    }

    /// Quello che «To import» e «Versions» dicono di far entrare e' quello che entra. A479: le scelte che valgono, «Import»,
    /// «App settings» e la levetta dell'audio si confrontano col manifesto, coi casi e col rapporto; prima col foglio vecchio.
    func testQuelloCheLePagineDiconoEQuelloCheEntra() throws {
        try each { backup, choices, why in
            let pages = backup.pages(choices), first = pages.firstPage()
            let done = A476.importing(backup, pages.effectiveChoices)
            let new = pages.toImport(), different = pages.versions(phoneTimeZone: A476.italy)
            func chosen(_ section: BackupPageSection?) -> [UUID] {
                (section?.rows ?? []).filter { $0.isChosen == true }.map(\.id)
            }
            func replaced(_ section: ImportVersionsPage.Section?) -> [UUID] {
                (section?.rows ?? []).filter { $0.choice == .replace }.map(\.id)
            }
            XCTAssertEqual(chosen(new.songs), done.report.songsAdded, why)
            XCTAssertEqual(chosen(new.shows), done.report.setlistsAdded, why)
            XCTAssertEqual(replaced(different.songs), done.report.songsReplaced, why)
            XCTAssertEqual(replaced(different.shows), done.report.setlistsReplaced, why)
            XCTAssertEqual((different.songs?.rows.count ?? 0) - done.report.songsReplaced.count, done.plan.songCounts.kept, why)
            XCTAssertEqual((different.shows?.rows.count ?? 0) - done.report.setlistsReplaced.count,
                           done.plan.setlistCounts.kept, why)
            XCTAssertEqual(pages.cantImport().map(\.name), done.plan.rejected.map(\.displayName), why)

            // Che cosa entra con le scelte com'erano, anche dove non contano.
            let raw = A476.importing(backup, choices).report, m = backup.manifest
            // L'audio di una canzone nuova o diversa: ne' fuori misura ne' uguale.
            let offersAudio = m.songs.contains { entry in
                let onPhone = backup.phone.songs.filter { $0.id == entry.song.id }
                switch BackupImportPlan.songCase(entry.song, onPhone: onPhone) {
                case .outOfRange, .admitted(.same): return false
                case .admitted(.new), .admitted(.different(_)): return entry.audioFilename != nil
                }
            }
            let audio = offersAudio ? choices.includeAudio : m.songs.contains { $0.audioFilename != nil }
            let settings = choices.importSettings && m.hasSettings
            XCTAssertEqual(first.effectiveChoices,
                           ImportSheetChoices(songIDs: Set(raw.songsAdded), setlistIDs: Set(raw.setlistsAdded),
                                              replaceSongIDs: Set(raw.songsReplaced),
                                              replaceSetlistIDs: Set(raw.setlistsReplaced), includeAudio: audio,
                                              importSettings: settings), why)
            let entered = raw.songsAdded + raw.songsReplaced + raw.setlistsAdded + raw.setlistsReplaced
            XCTAssertEqual(first.isImportOn, !entered.isEmpty || settings, why)
            XCTAssertEqual(first.appSettings != nil, m.hasSettings, why)
            XCTAssertEqual(first.audioHasSwitch, offersAudio, why)

            // Gli show che entrano: il conto e' quello dello show arrivato, e gli incompleti sono quelli del rapporto.
            var incomplete = 0
            for id in done.report.setlistsAdded + done.report.setlistsReplaced {
                let after = try XCTUnwrap(done.contents.setlists.first { $0.id == id }, why)
                let before = try XCTUnwrap(backup.manifest.setlists.first { $0.setlist.id == id }, why).setlist
                let isWhole = after.songIDs.count == before.songIDs.count
                if !isWhole { incomplete += 1 }
                if let row = new.shows?.rows.first(where: { $0.id == id }) {
                    XCTAssertEqual(row.detail?.text, isWhole ? ImportSheetText.songs(after.songIDs.count) : nil, why)
                    XCTAssertEqual(row.notices.isEmpty, isWhole, why)
                }
                if let row = different.shows?.rows.first(where: { $0.id == id }) {
                    XCTAssertEqual(row.isNoteAmber, !isWhole, why)
                }
            }
            XCTAssertEqual(incomplete, done.report.shortenedShows.count, why)
            let added = new.shows?.rows.filter { $0.isChosen == true && !$0.notices.isEmpty }.count ?? 0
            XCTAssertEqual(first.toImport?.notices ?? [],
                           incompleteNotice(added), why)
            let left = incomplete - added
            XCTAssertEqual(first.versions?.notices ?? [],
                           incompleteNotice(left), why)
        }
    }

    /// Le basi dette sotto «Audio» sono quelle di `losingBase`, e quelle arrivate quelle che arrivano.
    func testLeBasiDetteSottoAudio() {
        var losses = 0, arrivals = 0
        each { backup, choices, why in
            let pages = backup.pages(choices), first = pages.firstPage(), effective = pages.effectiveChoices
            let done = A476.importing(backup, effective)
            let losing = backup.losingBase(done.plan, includeAudio: effective.includeAudio)
            XCTAssertEqual((first.audio?.notices ?? []).map(\.text),
                           losing.isEmpty ? [] : [BackupLeftOutBases.title(count: losing.count)], why)
            XCTAssertEqual(losing.filter { $0.backtrackFilename != nil }.map(\.id), done.notImported.map(\.id), why)
            let rows = (pages.toImport().songs?.rows ?? []).filter { $0.notices.map(\.text) == ["Without backing track"] }
            let replaced = (pages.versions(phoneTimeZone: A476.italy).songs?.rows ?? [])
                .filter { $0.choice == .replace && $0.isNoteAmber }
            XCTAssertEqual(Set(rows.map(\.id) + replaced.map(\.id)), Set(losing.map(\.id)), why)
            let arrived = first.audioHasSwitch && effective.includeAudio ? done.basesArrived : 0
            XCTAssertEqual(first.audio?.detail?.text, arrived > 0 ? ImportSheetText.bases(arrived) : nil, why)
            losses += losing.count
            arrivals += arrived
        }
        XCTAssertGreaterThan(losses, 0)
        XCTAssertGreaterThan(arrivals, 0)
    }

    /// Per ogni canzone diversa, con ogni scelta: la base persa detta adesso e' quella di `losingBase` dopo «Backup».
    func testLaBasePersaDettaAdessoEQuellaDopo() {
        var seen: Set<String> = []
        each { backup, choices, why in
            for row in backup.pages(choices).versions(phoneTimeZone: A476.italy).songs?.rows ?? [] {
                var after = backup.pages(choices).effectiveChoices
                after.replaceSongIDs.insert(row.id)
                let losing = backup.losingBase(backup.plan(after), includeAudio: after.includeAudio)
                XCTAssertEqual(row.isNoteAmber, losing.contains { $0.id == row.id }, "\(why), \(row.name)")
                if row.isNoteAmber, row.choice == .keep { seen.insert(row.name) }
            }
        }
        // A479: «A472 Senza file» viene dai backup di A472, passo 3: sul telefono e' entrata senza la base.
        XCTAssertEqual(seen, ["Mia Altra base", "Mia Altra base che manca", "Mia Nessuna base", "Mia Gemella B", "A472 Senza file"])
    }
}
