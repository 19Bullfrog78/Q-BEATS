import XCTest

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1, TAPPA 2 (28/12/2026) — CHE COSA ENTRA CON UN IMPORT: IL BANCO ===
// Mandato A474, par. 3.14. `FoglioImportA474Tests`: le scelte di partenza, che cosa entra, le basi, gli show accorciati, col
// caso accanto che non fa scattare la regola. `FoglioEImportA474Tests`: le pagine e l'import insieme, su backup misti con piu'
// scelte: quello che le pagine dicono e' quello che succede. I testi attesi sono scritti per intero.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 3) — prima le stesse regole si leggevano nel foglio vecchio
// (`ImportSheetContent.make`): adesso in `ImportPages`, coi dati di BackupPagineA476Fixtures.swift. Le prove che guardavano
// solo come si scriveva quel foglio non ci sono piu'.

final class FoglioImportA474Tests: XCTestCase {

    private typealias Phone = A476.Phone

    /// La stessa canzone, o lo stesso show, cambiato sul telefono.
    private func changed(_ song: Song, base: String? = nil) -> Song {
        A476.song("Sul telefono", id: song.id, bpm: 77, base: base)
    }

    private func changed(_ show: Setlist) -> Setlist {
        A476.show("Sul telefono", show.songIDs, id: show.id)
    }

    /// Senza `files` ci sono tutti i file che il manifesto nomina.
    private func backup(_ songs: [Song], _ shows: [Setlist] = [], phone: Phone = Phone(), audio: Bool = true,
                        settings: Bool = false, files: Set<String>? = nil) -> A476.Backup {
        A476.backup(A476.manifest(songs, shows, audio: audio, settings: settings), phone, files: files)
    }

    private func texts(_ row: BackupPageRow?) -> [String]? { row?.notices.map(\.text) }

    private func audioNotices(_ pages: ImportPages) -> [String] { (pages.firstPage().audio?.notices ?? []).map(\.text) }

    // MARK: 3.4, 3.5, 3.8, 3.10 — le scelte di partenza

    func testLeScelteDiPartenza() {
        let a = A476.song("A"), c = A476.song("C"), here = A476.song("Qui"), out = A476.song("Fuori", bpm: 900)
        let other = A476.song("Diversa", base: "d.wav"), mine = changed(other)
        let new = A476.show("Nuovo", []), otherShow = A476.show("Diverso", []), same = A476.show("Uguale", [])
        let b = backup([a, here, other, out, c], [new, otherShow, same],
                       phone: Phone(songs: [here, mine], shows: [changed(otherShow), same]), settings: true)
        XCTAssertEqual(b.opening, ImportSheetChoices(songIDs: [a.id, c.id], setlistIDs: [new.id], includeAudio: true,
                                                     importSettings: true),
                       "le nuove tutte spuntate; le diverse su «This device»; audio e impostazioni accese")
        XCTAssertEqual(backup([here], phone: Phone(songs: [changed(here)])).opening, ImportSheetChoices(),
                       "una diversa sola, senza base: niente")
    }

    // MARK: 3.3 — le fuori misura

    func testLaFuoriMisuraCheIlTelefonoHaNonContaComePresente() {
        let out = A476.song("Fuori", bpm: 900)
        for phone in [out, A476.song("La mia", id: out.id)] {
            let page = backup([out], phone: Phone(songs: [phone])).pages().firstPage()
            XCTAssertEqual(page.cantImport?.detail?.text, "1 song")
            XCTAssertNil(page.toImport)
            XCTAssertNil(page.versions)
            XCTAssertNil(page.alreadyHere)
            XCTAssertEqual(page.allHere, [])
        }
    }

    // MARK: 3.6 — «Sagra will be without it»

    func testSagraSaraSenzaLaCanzoneTolta() {
        let song = A476.song("Odd Song"), other = A476.song("Altra")
        func notices(_ shows: [Setlist], chosen: Set<UUID>? = nil, songChosen: Bool = false) -> [String]? {
            let b = backup([song, other], shows)
            var choices = b.opening
            if !songChosen { choices.songIDs.remove(song.id) }
            if let chosen { choices.setlistIDs = chosen }
            return texts(b.pages(choices).toImport().songs?.rows.first)
        }
        let sagra = A476.show("Sagra", [song.id, other.id, song.id]), prove = A476.show("Prove", [song.id])
        let festa = A476.show("Festa", [song.id]), untitled = A476.show(" ", [song.id])
        let without = A476.show("Senza", [other.id])
        XCTAssertEqual(notices([sagra]), ["Sagra will be without it"], "uno show solo, anche se la nomina due volte")
        XCTAssertEqual(notices([sagra, without, prove]), ["Sagra and Prove will be without it"])
        XCTAssertEqual(notices([sagra, prove, festa]), ["Sagra and 2 more will be without it"])
        XCTAssertEqual(notices([prove, festa, sagra]), ["Prove and 2 more will be without it"], "nell'ordine del backup")
        XCTAssertEqual(notices([untitled]), ["Untitled show will be without it"])
        XCTAssertEqual(notices([sagra, prove], chosen: [prove.id]), ["Prove will be without it"], "contano gli show che entrano")
        XCTAssertEqual(notices([sagra], chosen: []), [], "nessuno show che entra")
        XCTAssertEqual(notices([without]), [], "nessuno la nomina")
        XCTAssertEqual(notices([sagra], songChosen: true), [], "spuntata: entra")
        XCTAssertNil(ImportSheetText.willBeWithout(showNames: []))
    }

    func testSagraSaraSenzaLaFuoriMisura() {
        let out = A476.song("Fuori", bpm: 900), show = A476.show("Sagra", [out.id])
        let value = "BPM 900 \u{00B7} allowed 20\u{2013}500", line = "Sagra will be without it"
        func notices(_ phone: Phone, replacing: Set<UUID> = []) -> [String]? {
            let b = backup([out], [show], phone: phone)
            var choices = b.opening
            choices.replaceSetlistIDs = replacing
            return texts(b.pages(choices).cantImport().first)
        }
        XCTAssertEqual(notices(Phone()), [value, line])
        // Il telefono ha quell'id: lo show tiene la sua.
        XCTAssertEqual(notices(Phone(songs: [A476.song("Mia", id: out.id)])), [value])
        // Lo show e' gia' sul telefono, diverso: conta solo su «Backup».
        XCTAssertEqual(notices(Phone(shows: [changed(show)])), [value])
        XCTAssertEqual(notices(Phone(shows: [changed(show)]), replacing: [show.id]), [value, line])
        // Uguale: non entra, quindi non perde niente.
        XCTAssertEqual(notices(Phone(shows: [show])), [value])
    }

    // MARK: 3.7 — lo show accorciato

    func testLaSchedaDelloShowAccorciato() throws {
        var songs = (1...12).map { A476.song("Song \($0)") }
        songs[4] = A476.song("Highway Star", bpm: 900)
        songs[8].name = "Odd Song"
        let sagra = A476.show("Sagra", songs.map(\.id))
        var choices = backup(songs, [sagra]).opening
        choices.songIDs.remove(songs[8].id)
        func row(_ phone: Phone = Phone()) -> BackupPageRow? {
            backup(songs, [sagra], phone: phone).pages(choices).toImport().shows?.rows.first
        }
        XCTAssertEqual(texts(row()), ["Without #5 Highway Star, #9 Odd Song"])
        XCTAssertNil(row()?.detail, "la riga ambra sta al posto di quella grigia")
        choices.setlistIDs = []
        XCTAssertEqual(texts(row()), ["Without #5 Highway Star, #9 Odd Song"], "anche senza la spunta")
        // Gia' sul telefono, diverso: anche su «This device».
        let pages = backup(songs, [sagra], phone: Phone(shows: [changed(sagra)])).pages(choices)
        let different = try XCTUnwrap(pages.versions(phoneTimeZone: A476.italy).shows?.rows.first)
        XCTAssertEqual(different.choice, .keep)
        XCTAssertEqual(different.note?.text, "Backup: without #5 Highway Star, #9 Odd Song")
        XCTAssertTrue(different.isNoteAmber)
        XCTAssertEqual(different.backupValues.map(\.text), ["Sagra", "10 of 12 songs"])
        // Una delle due c'e' gia' sul telefono; poi tutte e due.
        XCTAssertEqual(texts(row(Phone(songs: [songs[8]]))), ["Without #5 Highway Star"])
        let eleven = backup(songs, [sagra], phone: Phone(songs: [songs[8]], shows: [changed(sagra)])).pages(choices)
        XCTAssertEqual(eleven.versions(phoneTimeZone: A476.italy).shows?.rows.first?.backupValues.map(\.text),
                       ["Sagra", "11 of 12 songs"])
        let whole = row(Phone(songs: [songs[8], A476.song("Mia", id: songs[4].id)]))
        XCTAssertEqual(whole?.detail?.text, "12 songs")
        XCTAssertEqual(texts(whole), [])
        // Non ne resta nessuna; una canzone che nel backup non c'e' ha solo il posto.
        let alone = backup([songs[4]], [A476.show("Sola", [songs[4].id]), A476.show("Ignota", [UUID()])])
        XCTAssertEqual(alone.pages().toImport().shows?.rows.map { $0.notices.map(\.text) },
                       [["no songs", "Without #1 Highway Star"], ["no songs", "Without #1"]])
    }

    func testQuanteCanzoniRestanoAUnoShow() {
        for (remaining, original, expected) in [(11, 12, "11 of 12 songs"), (1, 12, "1 of 12 songs"), (0, 12, "no songs"),
                                                (0, 1, "no songs")] {
            XCTAssertEqual(ImportSheetText.songsLeft(remaining, of: original), expected)
        }
    }

    // MARK: 3.8 — le basi

    /// I casi della tabella di CD014 _2 §3.2: la riga sotto «Audio» e quella sulla canzone vanno sempre insieme.
    func testLeBasiCheNonArrivano() {
        func line(phone: Song? = nil, others: [Song] = [], _ song: Song, replace: Bool = false, audio: Bool = true,
                  carries: Bool = true, files: Set<String>? = nil) -> String? {
            let b = backup([song], phone: Phone(songs: others + (phone.map { [$0] } ?? [])), audio: carries, files: files)
            var choices = b.opening
            choices.includeAudio = audio
            if replace { choices.replaceSongIDs = [song.id] }
            let pages = b.pages(choices), notices = audioNotices(pages)
            if let new = pages.toImport().songs?.rows.first {
                XCTAssertEqual(texts(new), notices.isEmpty ? [] : ["Without backing track"])
            } else if replace {
                let row = pages.versions(phoneTimeZone: A476.italy).songs?.rows.first
                XCTAssertEqual(row?.note?.text == "Backup: without backing track", !notices.isEmpty)
            }
            XCTAssertLessThan(notices.count, 2)
            return notices.first
        }
        let left = "1 backing track left out"
        let song = A476.song("Highway Star", base: "hs.wav")
        // Nuova.
        XCTAssertNil(line(song), "arriva")
        XCTAssertEqual(line(song, files: []), left, "il file non c'e' nel backup")
        XCTAssertEqual(line(others: [A476.song("Altra", base: "hs.wav")], song), left, "e' la base di un'altra")
        XCTAssertEqual(line(A476.song("Highway Star", base: "../songs.json")), left, "il nome non e' semplice")
        XCTAssertNil(line(song, audio: false, files: []), "audio spento: una nuova non ha righe")
        XCTAssertNil(line(song, carries: false), "backup senza nessun audio: la levetta non c'e' e vale spenta")
        // Diversa.
        let mine = changed(song, base: "mia.wav"), sameBase = changed(song, base: "HS.wav"), noBase = changed(song)
        XCTAssertNil(line(phone: mine, song, files: []), "su «This device» niente")
        XCTAssertNil(line(phone: sameBase, song, replace: true, files: []), "la stessa base resta quella del telefono")
        XCTAssertNil(line(phone: sameBase, song, replace: true, audio: false))
        XCTAssertNil(line(phone: mine, song, replace: true), "un'altra base, e arriva")
        XCTAssertEqual(line(phone: mine, song, replace: true, files: []), left)
        XCTAssertEqual(line(phone: mine, song, replace: true, audio: false), left, "audio spento: perde la sua")
        XCTAssertEqual(line(phone: mine, song, replace: true, carries: false), left, "backup senza audio")
        XCTAssertNil(line(phone: noBase, song, replace: true, audio: false), "non ne aveva: non perde niente")
        let bare = A476.song("Highway Star", id: song.id)
        XCTAssertEqual(line(phone: mine, bare, replace: true), left, "il backup non ne nomina nessuna")
        XCTAssertNil(line(phone: noBase, bare, replace: true))
    }

    func testLeBasiCheRestanoFuoriSiContano() {
        let songs = ["Highway Star", " ", "Odd Song", "Three"].enumerated().map { A476.song($1, base: "\($0).wav") }
        let none = backup(songs, files: [])
        XCTAssertEqual(audioNotices(none.pages()), ["4 backing tracks left out"])
        XCTAssertEqual(none.pages().toImport().songs?.rows.map { texts($0) }, Array(repeating: ["Without backing track"], count: 4))
        let one = backup(songs, files: ["3.wav"])
        var choices = one.opening
        choices.songIDs = [songs[2].id, songs[3].id]
        XCTAssertEqual(audioNotices(one.pages(choices)), ["1 backing track left out"], "solo le spuntate")
        XCTAssertEqual(one.pages(choices).toImport().songs?.rows.map { texts($0) }, [[], [], ["Without backing track"], []])
    }

    func testLaLevettaDellAudio() {
        let song = A476.song("A", base: "a.wav"), out = A476.song("Fuori", bpm: 900, base: "f.wav"), bare = A476.song("B")
        XCTAssertTrue(backup([song]).pages().firstPage().audioHasSwitch)
        XCTAssertTrue(backup([song]).opening.includeAudio, "parte accesa")
        XCTAssertTrue(backup([song], phone: Phone(songs: [changed(song)])).pages().firstPage().audioHasSwitch, "di una diversa")
        // Dove la levetta c'e' vale la scelta dell'utente.
        for isOn in [true, false] {
            let asked = ImportSheetChoices(songIDs: [song.id], includeAudio: isOn)
            XCTAssertEqual(backup([song]).pages(asked).effectiveChoices.includeAudio, isOn)
        }
        // Senza la levetta vale accesa se il backup porta l'audio di una canzone qualunque (A475, par. 2.1); quello che era
        // scelto prima non conta.
        for (why, b, holds) in [("uguale", backup([song], phone: Phone(songs: [song])), true),
                                ("fuori misura", backup([out, bare]), true),
                                ("senza base", backup([bare]), false),
                                ("backup senza audio", backup([song], audio: false), false)] {
            var choices = b.opening
            XCTAssertEqual(choices.includeAudio, holds, why)
            for left in [true, false] {
                choices.includeAudio = left
                XCTAssertFalse(b.pages(choices).firstPage().audioHasSwitch, why)
                XCTAssertEqual(b.pages(choices).effectiveChoices.includeAudio, holds, why)
            }
        }
    }

    /// A475 (mandato A475, par. 2.1) — la levetta non c'e', ma una nuova nomina una base che il backup non porta: si dice,
    /// se il backup porta l'audio di qualche altra canzone. Se non ne porta nessuno sta zitto.
    func testSenzaLaLevettaLaBaseCheMancaSiDice() {
        let missing = A476.song("Highway Star", base: "hs.wav"), same = A476.song("Uguale", base: "u.wav")
        let out = A476.song("Fuori", bpm: 900, base: "f.wav"), bare = A476.song("Nuda")
        func check(_ others: [Song], _ phone: Phone, says: Bool, _ why: String) {
            var m = A476.manifest(others)
            m.songs.append(BackupSongEntry(song: missing, audioFilename: nil))
            let pages = A476.backup(m, phone).pages()
            XCTAssertFalse(pages.firstPage().audioHasSwitch, why)
            XCTAssertEqual(pages.effectiveChoices.includeAudio, says, why)
            XCTAssertEqual(audioNotices(pages), says ? ["1 backing track left out"] : [], why)
            let row = pages.toImport().songs?.rows.last
            XCTAssertEqual(row?.name, "Highway Star", why)
            XCTAssertEqual(texts(row), says ? ["Without backing track"] : [], why)
        }
        check([same], Phone(songs: [same]), says: true, "l'audio solo di una uguale")
        check([out], Phone(), says: true, "l'audio solo di una fuori misura")
        check([bare], Phone(), says: false, "nessun audio nel backup")
        check([], Phone(), says: false, "nessun audio, lei sola")
    }

    // MARK: 3.9 — tutto uguale

    func testTuttoGiaSulTelefono() {
        let song = A476.song("A", base: "a.wav"), show = A476.show("S", []), new = A476.song("B")
        let out = A476.song("Fuori", bpm: 900), here = Phone(songs: [song], shows: [show])
        func isAll(_ songs: [Song], _ shows: [Setlist] = [], settings: Bool = false) -> Bool {
            !backup(songs, shows, phone: here, settings: settings).pages().firstPage().allHere.isEmpty
        }
        let all = backup([song], [show], phone: here, settings: true).pages().firstPage()
        XCTAssertEqual(all.allHere, [BackupBigNumber(number: "1", word: "song"), BackupBigNumber(number: "1", word: "show")])
        XCTAssertFalse(all.isImportOn)
        XCTAssertNil(all.toImport)
        XCTAssertNil(all.versions)
        XCTAssertTrue(isAll([song]), "solo canzoni")
        XCTAssertTrue(isAll([], [show]), "solo show")
        XCTAssertFalse(isAll([song, new], [show]), "una nuova")
        XCTAssertFalse(isAll([song, out], [show]), "una fuori misura")
        XCTAssertFalse(isAll([changed(song)], [show]), "una diversa")
        XCTAssertFalse(isAll([song], [changed(show)]), "uno show diverso")
        XCTAssertFalse(isAll([song], [show, A476.show("N", [])]), "uno show nuovo")
        XCTAssertFalse(isAll([], [], settings: true), "solo impostazioni")
    }

    // MARK: 3.10 — «App settings» all'apertura (174 A)

    func testAppSettingsComeParte() {
        let song = A476.song("A"), show = A476.show("S", []), out = A476.song("Fuori", bpm: 900)
        let here = Phone(songs: [song], shows: [show])
        func starts(_ songs: [Song], _ shows: [Setlist] = [], settings: Bool = true, phone: Phone? = nil) -> Bool {
            let b = backup(songs, shows, phone: phone ?? here, settings: settings)
            XCTAssertEqual(b.pages().firstPage().appSettings != nil, settings)
            return b.opening.importSettings
        }
        XCTAssertFalse(starts([song], [show]), "tutto uguale")
        XCTAssertFalse(starts([changed(song)]), "una diversa")
        XCTAssertFalse(starts([], [changed(show)]), "uno show diverso")
        XCTAssertFalse(starts([song, out], [show]), "tutto uguale piu' una fuori misura")
        XCTAssertTrue(starts([song, A476.song("Nuova")], [show]), "una nuova")
        XCTAssertTrue(starts([song], [show, A476.show("Nuovo", [])]), "uno show nuovo")
        XCTAssertTrue(starts([]), "solo impostazioni")
        XCTAssertTrue(starts([out]), "solo fuori misura")
        XCTAssertTrue(starts([out], phone: Phone(songs: [A476.song("Mia", id: out.id)])), "una fuori misura non e' presente")
        XCTAssertFalse(starts([song, A476.song("Nuova")], settings: false), "il backup non le ha")
    }

    func testLeScelteDopoNonMuovonoAppSettings() {
        let other = A476.song("Diversa")
        let b = backup([other], phone: Phone(songs: [changed(other)]), settings: true)
        var choices = b.opening
        for replace in [Set([other.id]), Set<UUID>()] {
            choices.replaceSongIDs = replace
            XCTAssertFalse(b.pages(choices).effectiveChoices.importSettings)
        }
    }

    // MARK: 3.11 — «Import» acceso

    func testImportAcceso() {
        let same = A476.song("Uguale"), other = A476.song("Diversa"), new = A476.song("Nuova")
        let show = A476.show("Nuovo", []), otherShow = A476.show("Diverso", [])
        let phone = Phone(songs: [same, changed(other)], shows: [changed(otherShow)])
        let full = backup([same, other, new], [show, otherShow], phone: phone, settings: true)
        func isOn(_ choices: ImportSheetChoices, _ b: A476.Backup? = nil) -> Bool {
            (b ?? full).pages(choices).firstPage().isImportOn
        }
        XCTAssertFalse(isOn(ImportSheetChoices()))
        XCTAssertTrue(isOn(ImportSheetChoices(songIDs: [new.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(setlistIDs: [show.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(replaceSongIDs: [other.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(replaceSetlistIDs: [otherShow.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(importSettings: true)))
        XCTAssertFalse(isOn(ImportSheetChoices(includeAudio: true)), "l'audio da solo non e' niente da importare")
        // Il backup non ha le impostazioni.
        XCTAssertFalse(isOn(ImportSheetChoices(importSettings: true), backup([same], phone: phone)))
        // Scelte rimaste su voci che non sono in quel caso: non contano, e non vanno all'import.
        let stale = ImportSheetChoices(songIDs: [same.id, other.id, UUID()], setlistIDs: [otherShow.id],
                                       replaceSongIDs: [same.id, new.id], replaceSetlistIDs: [show.id, UUID()])
        XCTAssertFalse(isOn(stale))
        XCTAssertEqual(full.pages(stale).effectiveChoices, ImportSheetChoices())
        // Un backup vuoto, con ventimila scelte che non sono di nessuno.
        let many = Set((0..<20_000).map { _ in UUID() })
        XCTAssertFalse(isOn(ImportSheetChoices(songIDs: many, setlistIDs: many, replaceSongIDs: many, replaceSetlistIDs: many,
                                               includeAudio: true, importSettings: true), backup([])))
    }

    // MARK: Il seguito 1, par. 2 — quello che viene dal file non ferma l'app

    func testIConteggiAssurdiNonFermanoLApp() {
        for count in [Int.min, -1, Int.max] {
            for text in [ImportSheetText.songs(count), ImportSheetText.shows(count), ImportSheetText.bases(count),
                         ImportSheetText.basesNotImported(count), ImportSheetText.songsLeft(count, of: count),
                         BackupLeftOutBases.title(count: count)] {
                XCTAssertTrue(text.contains("\(count)"), text)
            }
        }
        let names = (0..<50_000).map { "\($0)" }
        XCTAssertEqual(ImportSheetText.willBeWithout(showNames: names)?.tail, "and 49999 more will be without it")
    }
}

// MARK: - Le pagine e l'import insieme

final class FoglioEImportA474Tests: XCTestCase {

    private func each(_ check: (A476.Backup, ImportSheetChoices, String) throws -> Void) rethrows {
        for backup in A476.backups() {
            for (name, choices) in A476.variants(backup) { try check(backup, choices, "\(backup.name), \(name)") }
        }
    }

    /// (a) Con le scelte com'erano e con quelle che valgono succede la stessa cosa; e «Sagra will be without it» sta su ogni
    /// canzone che uno show arrivato ha perso, e su nessun'altra. Che cosa entra, e i conti degli show, li guarda
    /// `PagineEImportA476Tests` sugli stessi backup.
    func testQuelloCheIlFoglioDiceEQuelloCheEntra() throws {
        var lostSongs = 0
        try each { backup, choices, why in
            let pages = backup.pages(choices)
            // Le canzoni e gli show con le scelte com'erano, anche dove non contano; l'audio come vale.
            var asked = choices
            asked.includeAudio = pages.effectiveChoices.includeAudio
            let done = A476.importing(backup, asked)
            XCTAssertEqual(A476.importing(backup, pages.effectiveChoices).report, done.report, why)

            let entered = Set(done.report.setlistsAdded + done.report.setlistsReplaced)
            var arrived: [(show: Setlist, after: Set<UUID>)] = []
            for show in backup.manifest.setlists.map(\.setlist) where entered.contains(show.id) {
                let after = try XCTUnwrap(done.contents.setlists.first { $0.id == show.id }, why)
                arrived.append((show: show, after: Set(after.songIDs)))
            }
            func losing(_ id: UUID) -> [String] {
                arrived.filter { $0.show.songIDs.contains(id) && !$0.after.contains(id) }.map { $0.show.name }
            }
            for row in pages.cantImport() + (pages.toImport().songs?.rows ?? []) {
                let expected = BackupPageText.willBeWithout(showNames: losing(row.id)).map { [$0] } ?? []
                let said = row.notices.map(\.text).filter { $0.hasSuffix("will be without it") }
                XCTAssertEqual(said, expected, "\(why), \(row.name)")
                lostSongs += expected.count
            }
            for row in pages.versions(phoneTimeZone: A476.italy).songs?.rows ?? [] {
                XCTAssertEqual(losing(row.id), [], "\(why), \(row.name): il telefono ce l'ha")
            }
        }
        XCTAssertGreaterThan(lostSongs, 0)
    }

    /// (b) Le basi dette prima sono quelle di `songsWithBaseNotImported` dopo, salvo le due eccezioni del par. 3.8.
    func testLeBasiDettePrimaSonoQuelleDiDopo() throws {
        var seen: Set<String> = []
        var onlyAfter = 0
        try each { backup, choices, why in
            let pages = backup.pages(choices), effective = pages.effectiveChoices
            let done = A476.importing(backup, effective)
            let new = pages.toImport().songs?.rows ?? []
            let replaced = (pages.versions(phoneTimeZone: A476.italy).songs?.rows ?? []).filter { $0.choice == .replace }
            let newWithout = new.filter { $0.notices.map(\.text) == ["Without backing track"] }.map(\.id)
            let replacedWithout = replaced.filter { $0.note?.text == "Backup: without backing track" }.map(\.id)
            let before = Set(newWithout + replacedWithout)
            let songsBefore = backup.manifest.songs.map(\.song).filter { before.contains($0.id) }
            XCTAssertEqual((pages.firstPage().audio?.notices ?? []).map(\.text),
                           songsBefore.isEmpty ? [] : [BackupLeftOutBases.title(count: songsBefore.count)],
                           "\(why): sotto «Audio» e sulle righe")
            // Solo prima: la sostituita che nel backup non nomina nessuna base.
            XCTAssertEqual(songsBefore.filter { $0.backtrackFilename != nil }.map(\.id), done.notImported.map(\.id), why)
            seen.formUnion(songsBefore.map(\.name))
            // Nella libreria dopo: chi ha la riga e' senza base; chi non l'ha, con l'audio acceso, ha quella che il backup nomina.
            let entering = Set(new.filter { $0.isChosen == true }.map(\.id) + replaced.map(\.id))
            for song in backup.manifest.songs.map(\.song) where entering.contains(song.id) {
                let after = try XCTUnwrap(done.contents.songs.first { $0.id == song.id }, why)
                if before.contains(song.id) {
                    XCTAssertNil(after.backtrackFilename, "\(why), \(song.name)")
                } else if effective.includeAudio, song.backtrackFilename != nil {
                    XCTAssertNotNil(after.backtrackFilename, "\(why), \(song.name)")
                }
            }
            // Solo dopo: la copia o lo scambio che falliscono.
            guard effective.includeAudio else { return }
            for failing in [A476.importing(backup, effective, copyFails: backup.files),
                            A476.importing(backup, effective, swapFails: backup.files)] {
                let more = Set(failing.notImported.map(\.id)).subtracting(before)
                XCTAssertTrue(more.isSubset(of: entering.subtracting(before)), why)
                onlyAfter += more.count
                XCTAssertTrue(Set(done.notImported.map(\.id)).isSubset(of: failing.notImported.map(\.id)), why)
            }
        }
        // «Zitta», di un backup senza nessun audio, no.
        XCTAssertEqual(seen, ["A472 Senza file", "Altra base", "Altra base che manca", "Nessuna base", "Nuova senza file",
                              "Base di un'altra", "Gemella A", "Gemella B", "Percorso", "Base non portata", "A475 Senza file",
                              "A475 Base non portata"],
                       "ogni motivo si e' visto almeno una volta")
        XCTAssertGreaterThan(onlyAfter, 0, "e anche i guasti che si sanno solo dopo")
    }
}
