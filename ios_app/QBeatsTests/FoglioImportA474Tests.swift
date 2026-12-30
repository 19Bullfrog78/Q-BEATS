import XCTest

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1, TAPPA 2 (28/12/2026) — CHE COSA DICE IL FOGLIO DELL'IMPORT: IL BANCO ===
// Mandato A474, par. 3.14. `FoglioImportA474Tests`: ogni regola da 3.3 a 3.12 col suo caso e col caso accanto che non la fa
// scattare, e i casi assurdi (seguito 1, par. 2). `FoglioEImportA474Tests`: il foglio e l'import insieme, su backup misti con
// piu' scelte: quello che il foglio dice e' quello che succede. I testi attesi sono scritti per intero.

private func a474Section(bpm: Double = 120) -> SongSection {
    SongSection(name: "Verse", bpm: bpm, beatsPerBar: 4, beatUnit: 4, repetitions: 2, notes: "",
                accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
}

private func a474Song(_ name: String, id: UUID = UUID(), bpm: Double = 120, base: String? = nil) -> Song {
    Song(id: id, name: name, sections: [a474Section(bpm: bpm)], countIn: 0, backtrackFilename: base)
}

private func a474Show(_ name: String, _ songIDs: [UUID], id: UUID = UUID()) -> Setlist {
    Setlist(id: id, name: name, date: Date(timeIntervalSince1970: 1_700_000_000), songIDs: songIDs)
}

private func a474Manifest(_ songs: [Song], _ shows: [Setlist] = [], audio: Bool = true,
                          settings: Bool = false) -> BackupManifest {
    BackupManifest(exportedAt: Date(timeIntervalSince1970: 1_700_000_000), hasSettings: settings,
                   songs: songs.map { BackupSongEntry(song: $0, audioFilename: audio ? $0.backtrackFilename : nil) },
                   setlists: shows.map { BackupSetlistEntry(setlist: $0) }, backtracks: nil)
}

/// A475 — un backup che nomina la base di `song` ma non ne porta l'audio; quello delle altre c'e'.
private func a475Manifest(_ others: [Song], withoutAudioOf song: Song, _ shows: [Setlist] = []) -> BackupManifest {
    var m = a474Manifest(others, shows)
    m.songs.append(BackupSongEntry(song: song, audioFilename: nil))
    return m
}

/// Il telefono.
private struct A474Phone {
    var songs: [Song] = []
    var shows: [Setlist] = []
}

private func a474Opening(_ m: BackupManifest, _ phone: A474Phone = A474Phone()) -> ImportSheetChoices {
    ImportSheetChoices.atOpening(manifest: m, phoneSongs: phone.songs, phoneSetlists: phone.shows)
}

/// Il foglio; senza `choices` com'e' appena aperto, senza `files` ci sono tutti i file che il manifesto nomina.
private func a474Sheet(_ m: BackupManifest, _ phone: A474Phone = A474Phone(), _ choices: ImportSheetChoices? = nil,
                       files: Set<String>? = nil) -> ImportSheetContent {
    ImportSheetContent.make(manifest: m, phoneSongs: phone.songs, phoneSetlists: phone.shows,
                            choices: choices ?? a474Opening(m, phone),
                            backupBaseFiles: files ?? Set(m.songs.compactMap(\.audioFilename)))
}

final class FoglioImportA474Tests: XCTestCase {

    private typealias Notice = ImportSheetContent.Notice

    private let withoutBase: Notice = .whole("Without backing track")

    /// La stessa canzone, o lo stesso show, cambiato sul telefono.
    private func changed(_ song: Song, base: String? = nil) -> Song {
        a474Song("Sul telefono", id: song.id, bpm: 77, base: base)
    }

    private func changed(_ show: Setlist) -> Setlist {
        a474Show("Sul telefono", show.songIDs, id: show.id)
    }

    // MARK: 3.3 — le fuori misura

    func testLeFuoriMisuraInUnGruppoLoro() throws {
        var two = a474Song("Highway Star", bpm: 900)
        two.sections[0].repetitions = 5000
        let good = a474Song("Buona")
        let blank = a474Song("  ", bpm: 640)
        let sheet = a474Sheet(a474Manifest([two, good, blank]))
        let group = try XCTUnwrap(sheet.outOfRange)
        XCTAssertEqual(group.title, "Can't be imported (2)")
        XCTAssertEqual(group.cards.map(\.name), ["Highway Star", "Untitled song"], "nell'ordine del backup")
        XCTAssertEqual(group.cards.map(\.notices), [[.whole("BPM 900 \u{00B7} allowed 20\u{2013}500 \u{00B7} +1 more")],
                                                    [.whole("BPM 640 \u{00B7} allowed 20\u{2013}500")]])
        XCTAssertEqual(group.cards.map(\.detail), [nil, nil])
        XCTAssertEqual(group.cards.map(\.showsTriangle), [false, false], "il triangolo sta sulla riga sopra")
        XCTAssertEqual(group.cards.map(\.isChosen), [false, false])
        XCTAssertEqual(sheet.songs.new?.title, "Songs (1)", "non contano fra le nuove")
        XCTAssertNil(a474Sheet(a474Manifest([good])).outOfRange, "senza fuori misura il gruppo non c'e'")
    }

    func testLaFuoriMisuraCheIlTelefonoHaNonContaComePresente() {
        let out = a474Song("Fuori", bpm: 900)
        for phone in [out, a474Song("La mia", id: out.id)] {
            let sheet = a474Sheet(a474Manifest([out]), A474Phone(songs: [phone]))
            XCTAssertEqual(sheet.outOfRange?.title, "Can't be imported (1)")
            XCTAssertEqual(sheet.songs, ImportSheetContent.Part(different: nil, same: nil, new: nil))
            XCTAssertFalse(sheet.isAlreadyAllHere)
        }
    }

    // MARK: 3.4 — le diverse e le uguali

    func testLeDiverseUnaSchedaOgnunaEPerTutte() throws {
        let a = a474Song("A"), b = a474Song("B"), show = a474Show("Sagra", [])
        let m = a474Manifest([a, b], [show])
        let phone = A474Phone(songs: [changed(a), changed(b)], shows: [changed(show)])
        var choices = a474Opening(m, phone)
        let opened = a474Sheet(m, phone, choices)
        XCTAssertEqual(opened.songs.different?.title, "Already on this device (2)")
        XCTAssertEqual(opened.shows.different?.title, "Shows already on this device (1)")
        XCTAssertEqual(opened.songs.different?.cards.map(\.name), ["A", "B"], "la scheda descrive quella del backup")
        XCTAssertEqual(opened.songs.different?.cards.map(\.isChosen), [false, false], "«Keep» di partenza")
        XCTAssertEqual(opened.songs.different?.forAll, .keep)
        XCTAssertEqual(opened.shows.different?.forAll, .keep)

        choices.replaceSongIDs = [b.id]
        let mixed = a474Sheet(m, phone, choices)
        XCTAssertEqual(mixed.songs.different?.cards.map(\.isChosen), [false, true])
        let songs = try XCTUnwrap(mixed.songs.different)
        XCTAssertNil(songs.forAll, "miste: nessuna delle due")
        XCTAssertEqual(mixed.shows.different?.forAll, .keep, "gli show hanno il loro")

        choices.replaceSongIDs = [a.id, b.id]
        XCTAssertEqual(a474Sheet(m, phone, choices).songs.different?.forAll, .replace)
        XCTAssertEqual(a474Sheet(m, phone, choices).shows.different?.forAll, .keep)
        choices.replaceSetlistIDs = [show.id]
        XCTAssertEqual(a474Sheet(m, phone, choices).shows.different?.forAll, .replace)

        let none = a474Sheet(m)
        XCTAssertNil(none.songs.different, "zero diverse: niente testata e niente «For all:»")
        XCTAssertNil(none.shows.different)
    }

    func testLeUgualiConLaTestataESenza() {
        let songs = [a474Song("A"), a474Song("B"), a474Song("C")]
        let shows = [a474Show("S1", []), a474Show("S2", []), a474Show("S3", [])]
        let m = a474Manifest(songs, shows)
        func lines(_ phoneSongs: [Song], _ phoneShows: [Setlist]) -> [String?] {
            let sheet = a474Sheet(m, A474Phone(songs: phoneSongs, shows: phoneShows))
            return [sheet.songs.same, sheet.shows.same]
        }
        XCTAssertEqual(lines([], []), [nil, nil], "zero: niente riga")
        XCTAssertEqual(lines([songs[0]], [shows[0]]), ["1 song already here, the same", "1 show already here, the same"])
        XCTAssertEqual(lines([songs[0], songs[1]], [shows[0], shows[1]]),
                       ["2 songs already here, the same", "2 shows already here, the same"])
        XCTAssertEqual(lines([songs[0], songs[1], changed(songs[2])], [shows[0], changed(shows[1])]),
                       ["2 already here, the same", "1 already here, the same"], "con la testata sopra")
        XCTAssertEqual(lines([songs[0], changed(songs[2])], [shows[0]]),
                       ["1 already here, the same", "1 show already here, the same"], "ognuna guarda la sua testata")
    }

    func testLaRigaDellaSceltaUnaVoltaSola() {
        let song = a474Song("A"), show = a474Show("S", [])
        let m = a474Manifest([song], [show])
        XCTAssertEqual(ImportSheetText.keepOrReplace, "Keep yours, or replace it with the backup's.")
        XCTAssertEqual(a474Sheet(m, A474Phone(songs: [changed(song)], shows: [changed(show)])).keepOrReplaceUnder, .songs)
        XCTAssertEqual(a474Sheet(m, A474Phone(songs: [changed(song)])).keepOrReplaceUnder, .songs)
        XCTAssertEqual(a474Sheet(m, A474Phone(songs: [song], shows: [changed(show)])).keepOrReplaceUnder, .shows)
        XCTAssertNil(a474Sheet(m, A474Phone(songs: [song], shows: [show])).keepOrReplaceUnder)
    }

    // MARK: 3.5 — le nuove

    func testLeNuoveTutteSpuntateEAll() {
        let a = a474Song("A"), b = a474Song("B"), here = a474Song("Qui")
        let shows = [a474Show("S1", []), a474Show("S2", [])]
        let m = a474Manifest([a, here, b], shows)
        let phone = A474Phone(songs: [here])
        var choices = a474Opening(m, phone)
        let opened = a474Sheet(m, phone, choices)
        XCTAssertEqual(opened.songs.new?.title, "Songs (2)")
        XCTAssertEqual(opened.shows.new?.title, "Shows (2)")
        XCTAssertEqual(opened.songs.new?.cards.map(\.name), ["A", "B"])
        XCTAssertEqual(opened.songs.new?.cards.map(\.isChosen), [true, true])
        XCTAssertEqual(opened.songs.new?.isAllOn, true)
        XCTAssertEqual(opened.shows.new?.isAllOn, true)

        choices.songIDs.remove(a.id)
        choices.setlistIDs = []
        let less = a474Sheet(m, phone, choices)
        XCTAssertEqual(less.songs.new?.cards.map(\.isChosen), [false, true])
        XCTAssertEqual(less.songs.new?.isAllOn, false, "niente stato a meta'")
        XCTAssertEqual(less.shows.new?.isAllOn, false)
        XCTAssertEqual(less.songs.new?.title, "Songs (2)", "la testata conta le nuove, non le spunte")

        let nothing = a474Sheet(m, A474Phone(songs: [a, here, b], shows: shows))
        XCTAssertNil(nothing.songs.new, "zero nuove: niente sezione")
        XCTAssertNil(nothing.shows.new)
    }

    func testLaSchedaDescriveLaCanzoneDelBackup() {
        let new = a474Song("Nuova", bpm: 92.5, base: "n.wav")
        let other = a474Song("Dal backup", bpm: 99)
        let m = a474Manifest([new, other])
        let sheet = a474Sheet(m, A474Phone(songs: [changed(other)]))
        XCTAssertEqual(sheet.songs.new?.cards.map(\.detail), ["1 section \u{00B7} 92.5 BPM \u{00B7} 4/4 \u{00B7} backing track"])
        XCTAssertEqual(sheet.songs.different?.cards.map(\.name), ["Dal backup"])
        XCTAssertEqual(sheet.songs.different?.cards.map(\.detail), ["1 section \u{00B7} 99 BPM \u{00B7} 4/4"], "senza base")
        // Il file non c'e' davvero nel backup: non si dice «backing track», nemmeno senza la spunta.
        var none = a474Opening(m)
        none.songIDs = []
        XCTAssertEqual(a474Sheet(m, A474Phone(), none, files: []).songs.new?.cards.first?.detail,
                       "1 section \u{00B7} 92.5 BPM \u{00B7} 4/4")
    }

    // MARK: 3.6 — «Sagra will be without it»

    func testSagraSaraSenzaLaCanzoneTolta() {
        let song = a474Song("Odd Song"), other = a474Song("Altra")
        func notices(_ shows: [Setlist], chosen: Set<UUID>? = nil, songChosen: Bool = false) -> [Notice]? {
            let m = a474Manifest([song, other], shows)
            var choices = a474Opening(m)
            if !songChosen { choices.songIDs.remove(song.id) }
            if let chosen { choices.setlistIDs = chosen }
            let card = a474Sheet(m, A474Phone(), choices).songs.new?.cards.first
            XCTAssertEqual(card?.showsTriangle, card?.notices.isEmpty == false)
            return card?.notices
        }
        let sagra = a474Show("Sagra", [song.id, other.id, song.id]), prove = a474Show("Prove", [song.id])
        let festa = a474Show("Festa", [song.id]), untitled = a474Show(" ", [song.id])
        let without = a474Show("Senza", [other.id])
        XCTAssertEqual(notices([sagra]), [.cut(name: "Sagra", tail: "will be without it")],
                       "uno show solo, anche se la nomina due volte")
        XCTAssertEqual(notices([sagra, without, prove]), [.cut(name: "Sagra and Prove", tail: "will be without it")])
        XCTAssertEqual(notices([sagra, prove, festa]), [.cut(name: "Sagra", tail: "and 2 more will be without it")])
        XCTAssertEqual(notices([prove, festa, sagra]), [.cut(name: "Prove", tail: "and 2 more will be without it")],
                       "nell'ordine del backup")
        XCTAssertEqual(notices([untitled]), [.cut(name: "Untitled show", tail: "will be without it")])
        XCTAssertEqual(notices([sagra, prove], chosen: [prove.id]), [.cut(name: "Prove", tail: "will be without it")],
                       "contano gli show che entrano")
        XCTAssertEqual(notices([sagra], chosen: []), [], "nessuno show che entra")
        XCTAssertEqual(notices([without]), [], "nessuno la nomina")
        XCTAssertEqual(notices([sagra], songChosen: true), [], "spuntata: entra")
        XCTAssertNil(ImportSheetText.willBeWithout(showNames: []))
    }

    func testSagraSaraSenzaLaFuoriMisura() {
        let out = a474Song("Fuori", bpm: 900), show = a474Show("Sagra", [out.id])
        let m = a474Manifest([out], [show])
        let value: Notice = .whole("BPM 900 \u{00B7} allowed 20\u{2013}500")
        let line: Notice = .cut(name: "Sagra", tail: "will be without it")
        XCTAssertEqual(a474Sheet(m).outOfRange?.cards.first?.notices, [value, line])
        // Il telefono ha quell'id: lo show tiene la sua.
        XCTAssertEqual(a474Sheet(m, A474Phone(songs: [a474Song("Mia", id: out.id)])).outOfRange?.cards.first?.notices, [value])
        // Lo show e' gia' sul telefono, diverso: conta solo con «Replace».
        let phone = A474Phone(shows: [changed(show)])
        var choices = a474Opening(m, phone)
        XCTAssertEqual(a474Sheet(m, phone, choices).outOfRange?.cards.first?.notices, [value])
        choices.replaceSetlistIDs = [show.id]
        XCTAssertEqual(a474Sheet(m, phone, choices).outOfRange?.cards.first?.notices, [value, line])
        // Uguale: non entra, quindi non perde niente.
        XCTAssertEqual(a474Sheet(m, A474Phone(shows: [show])).outOfRange?.cards.first?.notices, [value])
    }

    // MARK: 3.7 — la scheda dello show

    func testLaSchedaDelloShowIntero() {
        let songs = (1...12).map { a474Song("Song \($0)") }
        let m = a474Manifest(songs, [a474Show("Sagra", songs.map(\.id)), a474Show("", [songs[0].id]), a474Show("Vuoto", [])])
        let cards = a474Sheet(m).shows.new?.cards
        XCTAssertEqual(cards?.map(\.name), ["Sagra", "Untitled show", "Vuoto"])
        XCTAssertEqual(cards?.map(\.detail), ["12 songs", "1 song", "0 songs"])
        XCTAssertEqual(cards?.map(\.notices), [[], [], []])
        XCTAssertEqual(cards?.map(\.showsTriangle), [false, false, false])
    }

    func testLaSchedaDelloShowAccorciato() {
        var songs = (1...12).map { a474Song("Song \($0)") }
        songs[4] = a474Song("Highway Star", bpm: 900)
        songs[8].name = "Odd Song"
        let sagra = a474Show("Sagra", songs.map(\.id))
        let m = a474Manifest(songs, [sagra])
        let short: [Notice] = [.whole("10 of 12 songs"), .whole("Without #5 Highway Star, #9 Odd Song")]
        var choices = a474Opening(m)
        choices.songIDs.remove(songs[8].id)
        func card(_ phone: A474Phone = A474Phone()) -> ImportSheetContent.Card? {
            let sheet = a474Sheet(m, phone, choices)
            return sheet.shows.new?.cards.first ?? sheet.shows.different?.cards.first
        }
        XCTAssertEqual(card()?.notices, short)
        XCTAssertNil(card()?.detail, "le due righe stanno al posto della riga grigia")
        XCTAssertEqual(card()?.showsTriangle, true)
        choices.setlistIDs = []
        XCTAssertEqual(card()?.notices, short, "anche senza la spunta")
        XCTAssertEqual(card(A474Phone(shows: [changed(sagra)]))?.notices, short, "anche con «Keep»")
        // Una delle due c'e' gia' sul telefono.
        XCTAssertEqual(card(A474Phone(songs: [songs[8]]))?.notices,
                       [.whole("11 of 12 songs"), .whole("Without #5 Highway Star")])
        XCTAssertEqual(card(A474Phone(songs: [songs[8], a474Song("Mia", id: songs[4].id)]))?.detail, "12 songs")
        // Non ne resta nessuna; una canzone che nel backup non c'e' ha solo il posto.
        let alone = a474Manifest([songs[4]], [a474Show("Sola", [songs[4].id]), a474Show("Ignota", [UUID()])])
        XCTAssertEqual(a474Sheet(alone).shows.new?.cards.map(\.notices),
                       [[.whole("no songs"), .whole("Without #1 Highway Star")], [.whole("no songs"), .whole("Without #1")]])
    }

    /// Le parole della scheda sono quelle del risultato, senza il nome.
    func testLeParoleDelloShowSonoQuelleDelRisultato() {
        for (remaining, original) in [(11, 12), (1, 12), (0, 12), (0, 1)] {
            XCTAssertEqual("Sagra \u{00B7} " + ImportSheetText.songsLeft(remaining, of: original),
                           AdmissibilityText.showShortened(name: "Sagra", remaining: remaining, original: original))
        }
    }

    // MARK: 3.8 — le basi

    /// Le righe della tabella di CD014 _2 §3.2: la riga in cima e quella sulla scheda vanno sempre insieme.
    func testLeBasiCheNonArrivano() {
        func line(phone: Song? = nil, others: [Song] = [], _ backup: Song, replace: Bool = false, audio: Bool = true,
                  carries: Bool = true, files: Set<String>? = nil) -> String? {
            let m = a474Manifest([backup], audio: carries)
            let onPhone = A474Phone(songs: others + (phone.map { [$0] } ?? []))
            var choices = a474Opening(m, onPhone)
            choices.includeAudio = audio
            if replace { choices.replaceSongIDs = [backup.id] }
            let sheet = a474Sheet(m, onPhone, choices, files: files)
            let card = sheet.songs.new?.cards.first ?? sheet.songs.different?.cards.first
            XCTAssertEqual(card?.notices, sheet.basesLeftOut == nil ? [] : [withoutBase])
            XCTAssertEqual(card?.showsTriangle, sheet.basesLeftOut != nil)
            if sheet.basesLeftOut != nil { XCTAssertEqual(card?.detail?.hasSuffix("backing track"), false) }
            return sheet.basesLeftOut.map { "\($0.title) / \($0.names)" }
        }
        let left = "1 backing track left out / Highway Star"
        let song = a474Song("Highway Star", base: "hs.wav")
        // Nuova.
        XCTAssertNil(line(song), "arriva")
        XCTAssertEqual(line(song, files: []), left, "il file non c'e' nel backup")
        XCTAssertEqual(line(others: [a474Song("Altra", base: "hs.wav")], song), left, "e' la base di un'altra")
        XCTAssertEqual(line(a474Song("Highway Star", base: "../songs.json")), left, "il nome non e' semplice")
        XCTAssertNil(line(song, audio: false, files: []), "audio spento: una nuova non ha righe")
        XCTAssertNil(line(song, carries: false), "backup senza nessun audio: la levetta non c'e' e vale spenta")
        // Diversa.
        let mine = changed(song, base: "mia.wav"), sameBase = changed(song, base: "HS.wav"), noBase = changed(song)
        XCTAssertNil(line(phone: mine, song, files: []), "con «Keep» niente")
        XCTAssertNil(line(phone: sameBase, song, replace: true, files: []), "la stessa base resta quella del telefono")
        XCTAssertNil(line(phone: sameBase, song, replace: true, audio: false))
        XCTAssertNil(line(phone: mine, song, replace: true), "un'altra base, e arriva")
        XCTAssertEqual(line(phone: mine, song, replace: true, files: []), left)
        XCTAssertEqual(line(phone: mine, song, replace: true, audio: false), left, "audio spento: perde la sua")
        XCTAssertEqual(line(phone: mine, song, replace: true, carries: false), left, "backup senza audio")
        XCTAssertNil(line(phone: noBase, song, replace: true, audio: false), "non ne aveva: non perde niente")
        let bare = a474Song("Highway Star", id: song.id)
        XCTAssertEqual(line(phone: mine, bare, replace: true), left, "il backup non ne nomina nessuna")
        XCTAssertNil(line(phone: noBase, bare, replace: true))
    }

    func testLeBasiInCimaCoiNomi() {
        let songs = ["Highway Star", " ", "Odd Song", "Three"].enumerated().map { a474Song($1, base: "\($0).wav") }
        let m = a474Manifest(songs)
        var choices = a474Opening(m)
        XCTAssertEqual(a474Sheet(m, A474Phone(), choices, files: []).basesLeftOut,
                       BackupLeftOutBases.Line(title: "4 backing tracks left out", names: "Highway Star, Untitled song and 2 more"))
        choices.songIDs = [songs[2].id, songs[3].id]
        XCTAssertEqual(a474Sheet(m, A474Phone(), choices, files: ["3.wav"]).basesLeftOut,
                       BackupLeftOutBases.Line(title: "1 backing track left out", names: "Odd Song"), "solo le spuntate")
    }

    func testLaLevettaIncludeAudio() {
        let song = a474Song("A", base: "a.wav"), out = a474Song("Fuori", bpm: 900, base: "f.wav"), bare = a474Song("B")
        XCTAssertTrue(a474Sheet(a474Manifest([song])).showsIncludeAudio)
        XCTAssertTrue(a474Opening(a474Manifest([song])).includeAudio, "parte accesa")
        XCTAssertTrue(a474Sheet(a474Manifest([song]), A474Phone(songs: [changed(song)])).showsIncludeAudio, "di una diversa")
        // Dove la levetta c'e' vale la scelta dell'utente.
        for isOn in [true, false] {
            let asked = ImportSheetChoices(songIDs: [song.id], includeAudio: isOn)
            XCTAssertEqual(a474Sheet(a474Manifest([song]), A474Phone(), asked).effectiveChoices.includeAudio, isOn)
        }
        // ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 2.1) — prima: senza la levetta valeva sempre spenta. Ora vale
        // accesa se il backup porta l'audio di una canzone qualunque; quello che era scelto prima non conta.
        for (why, m, phone, holds) in [("uguale", a474Manifest([song]), A474Phone(songs: [song]), true),
                                       ("fuori misura", a474Manifest([out, bare]), A474Phone(), true),
                                       ("senza base", a474Manifest([bare]), A474Phone(), false),
                                       ("backup senza audio", a474Manifest([song], audio: false), A474Phone(), false)] {
            var choices = a474Opening(m, phone)
            XCTAssertEqual(choices.includeAudio, holds, why)
            for left in [true, false] {
                choices.includeAudio = left
                let sheet = a474Sheet(m, phone, choices)
                XCTAssertFalse(sheet.showsIncludeAudio, why)
                XCTAssertEqual(sheet.effectiveChoices.includeAudio, holds, why)
            }
        }
    }

    /// A475 (mandato A475, par. 2.1) — la levetta non c'e', ma una nuova nomina una base che il backup non porta: si dice,
    /// se il backup porta l'audio di qualche altra canzone. Se non ne porta nessuno sta zitto.
    func testSenzaLaLevettaLaBaseCheMancaSiDice() {
        let missing = a474Song("Highway Star", base: "hs.wav"), same = a474Song("Uguale", base: "u.wav")
        let out = a474Song("Fuori", bpm: 900, base: "f.wav"), bare = a474Song("Nuda")
        func check(_ others: [Song], _ phone: A474Phone, says: Bool, _ why: String) {
            let sheet = a474Sheet(a475Manifest(others, withoutAudioOf: missing), phone)
            XCTAssertFalse(sheet.showsIncludeAudio, why)
            XCTAssertEqual(sheet.effectiveChoices.includeAudio, says, why)
            XCTAssertEqual(sheet.basesLeftOut, says ? BackupLeftOutBases.Line(title: "1 backing track left out",
                                                                              names: "Highway Star") : nil, why)
            let card = sheet.songs.new?.cards.last
            XCTAssertEqual(card?.notices, says ? [withoutBase] : [], why)
            XCTAssertEqual(card?.detail, "1 section \u{00B7} 120 BPM \u{00B7} 4/4", why)
        }
        check([same], A474Phone(songs: [same]), says: true, "l'audio solo di una uguale")
        check([out], A474Phone(), says: true, "l'audio solo di una fuori misura")
        check([bare], A474Phone(), says: false, "nessun audio nel backup")
        check([], A474Phone(), says: false, "nessun audio, lei sola")
    }

    // MARK: 3.9 — il blocco grande

    func testTuttoGiaSulTelefono() {
        XCTAssertEqual(ImportSheetText.alreadyOnThisDevice, "Already on this device")
        let song = a474Song("A", base: "a.wav"), show = a474Show("S", []), new = a474Song("B")
        let out = a474Song("Fuori", bpm: 900), here = A474Phone(songs: [song], shows: [show])
        let all = a474Sheet(a474Manifest([song], [show], settings: true), here)
        XCTAssertTrue(all.isAlreadyAllHere)
        XCTAssertFalse(all.isImportOn)
        XCTAssertEqual(all.songs, ImportSheetContent.Part(different: nil, same: "1 song already here, the same", new: nil))
        XCTAssertEqual(all.shows, ImportSheetContent.Part(different: nil, same: "1 show already here, the same", new: nil))
        XCTAssertTrue(a474Sheet(a474Manifest([song]), here).isAlreadyAllHere, "solo canzoni")
        XCTAssertTrue(a474Sheet(a474Manifest([], [show]), here).isAlreadyAllHere, "solo show")
        XCTAssertFalse(a474Sheet(a474Manifest([song, new], [show]), here).isAlreadyAllHere, "una nuova")
        XCTAssertFalse(a474Sheet(a474Manifest([song, out], [show]), here).isAlreadyAllHere, "una fuori misura")
        XCTAssertFalse(a474Sheet(a474Manifest([changed(song)], [show]), here).isAlreadyAllHere, "una diversa")
        XCTAssertFalse(a474Sheet(a474Manifest([song], [changed(show)]), here).isAlreadyAllHere, "uno show diverso")
        XCTAssertFalse(a474Sheet(a474Manifest([song], [show, a474Show("N", [])]), here).isAlreadyAllHere, "uno show nuovo")
        XCTAssertFalse(a474Sheet(a474Manifest([], [], settings: true), here).isAlreadyAllHere, "solo impostazioni")
    }

    // MARK: 3.10 — «App settings» all'apertura (174 A)

    func testAppSettingsComeParte() {
        let song = a474Song("A"), show = a474Show("S", []), out = a474Song("Fuori", bpm: 900)
        let here = A474Phone(songs: [song], shows: [show])
        func starts(_ songs: [Song], _ shows: [Setlist] = [], settings: Bool = true, phone: A474Phone? = nil) -> Bool {
            let m = a474Manifest(songs, shows, settings: settings)
            XCTAssertEqual(a474Sheet(m, phone ?? here).showsAppSettings, settings)
            return a474Opening(m, phone ?? here).importSettings
        }
        XCTAssertFalse(starts([song], [show]), "tutto uguale")
        XCTAssertFalse(starts([changed(song)]), "una diversa")
        XCTAssertFalse(starts([], [changed(show)]), "uno show diverso")
        XCTAssertFalse(starts([song, out], [show]), "tutto uguale piu' una fuori misura")
        XCTAssertTrue(starts([song, a474Song("Nuova")], [show]), "una nuova")
        XCTAssertTrue(starts([song], [show, a474Show("Nuovo", [])]), "uno show nuovo")
        XCTAssertTrue(starts([]), "solo impostazioni")
        XCTAssertTrue(starts([out]), "solo fuori misura")
        XCTAssertTrue(starts([out], phone: A474Phone(songs: [a474Song("Mia", id: out.id)])), "una fuori misura non e' presente")
        XCTAssertFalse(starts([song, a474Song("Nuova")], settings: false), "il backup non le ha")
    }

    // MARK: 3.11 — «Import» acceso

    func testImportAcceso() {
        let same = a474Song("Uguale"), other = a474Song("Diversa"), new = a474Song("Nuova")
        let show = a474Show("Nuovo", []), otherShow = a474Show("Diverso", [])
        let phone = A474Phone(songs: [same, changed(other)], shows: [changed(otherShow)])
        let m = a474Manifest([same, other, new], [show, otherShow], settings: true)
        func isOn(_ choices: ImportSheetChoices, _ manifest: BackupManifest? = nil) -> Bool {
            a474Sheet(manifest ?? m, phone, choices).isImportOn
        }
        XCTAssertFalse(isOn(ImportSheetChoices()))
        XCTAssertTrue(isOn(ImportSheetChoices(songIDs: [new.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(setlistIDs: [show.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(replaceSongIDs: [other.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(replaceSetlistIDs: [otherShow.id])))
        XCTAssertTrue(isOn(ImportSheetChoices(importSettings: true)))
        XCTAssertFalse(isOn(ImportSheetChoices(includeAudio: true)), "l'audio da solo non e' niente da importare")
        // Il backup non ha le impostazioni.
        XCTAssertFalse(isOn(ImportSheetChoices(importSettings: true), a474Manifest([same])))
        // Scelte rimaste su voci che non sono in quel caso: non contano, e non vanno all'import.
        let stale = ImportSheetChoices(songIDs: [same.id, other.id, UUID()], setlistIDs: [otherShow.id],
                                       replaceSongIDs: [same.id, new.id], replaceSetlistIDs: [show.id, UUID()])
        XCTAssertFalse(isOn(stale))
        XCTAssertEqual(a474Sheet(m, phone, stale).effectiveChoices, ImportSheetChoices())
    }

    func testLeScelteDopoNonMuovonoAppSettings() {
        let other = a474Song("Diversa")
        let m = a474Manifest([other], settings: true), phone = A474Phone(songs: [changed(other)])
        var choices = a474Opening(m, phone)
        for replace in [Set([other.id]), Set<UUID>()] {
            choices.replaceSongIDs = replace
            XCTAssertFalse(a474Sheet(m, phone, choices).effectiveChoices.importSettings)
        }
    }

    // MARK: 3.12 — il conto sotto il giorno

    func testIlConto() {
        func totals(_ songs: Int, _ shows: Int) -> String {
            a474Sheet(a474Manifest((0..<songs).map { a474Song("\($0)", bpm: $0 == 0 ? 900 : 120) },
                                   (0..<shows).map { a474Show("\($0)", []) })).totals
        }
        XCTAssertEqual(totals(48, 6), "48 songs \u{00B7} 6 shows", "anche le fuori misura")
        XCTAssertEqual(totals(1, 1), "1 song \u{00B7} 1 show")
        XCTAssertEqual(totals(0, 2), "0 songs \u{00B7} 2 shows")
    }

    // MARK: Il seguito 1, par. 2 — quello che viene dal file non ferma l'app

    func testUnBackupAssurdoNonFermaLApp() {
        var songs: [Song] = []
        for bpm in [Double.nan, .infinity, -.infinity, 1e308, -0.0] { songs.append(a474Song("x", bpm: bpm, base: "")) }
        for repetitions in [Int.min, Int.max] {
            var song = a474Song("r")
            song.sections[0].repetitions = repetitions
            songs.append(song)
        }
        var meter = a474Song("m")
        meter.sections[0].beatsPerBar = .max
        meter.sections[0].beatUnit = .max
        meter.sections[0].accentPattern = []
        var unit = a474Song("u")
        unit.sections[0].beatUnit = .max
        var empty = a474Song("vuota", base: String(repeating: "b", count: 100_000))
        empty.sections = []
        let long = a474Song(String(repeating: "e\u{0301}\n", count: 100_000), base: "../../songs.json")
        songs += [meter, unit, empty, long, long]
        let many = (0..<20_000).map { _ in UUID() }
        var shows = [a474Show(String(repeating: "S", count: 100_000), many + songs.map(\.id)), a474Show("", [])]
        shows[1].date = .distantFuture
        shows.append(a474Show("doppio", [long.id, long.id], id: shows[0].id))
        shows[2].date = .distantPast
        let m = a474Manifest(songs, shows, settings: true)
        for phone in [A474Phone(), A474Phone(songs: [changed(long), changed(long)], shows: [shows[2], shows[0]])] {
            let opening = a474Opening(m, phone)
            let all = ImportSheetChoices(songIDs: Set(songs.map(\.id)), setlistIDs: Set(shows.map(\.id)),
                                         replaceSongIDs: Set(songs.map(\.id)), replaceSetlistIDs: Set(shows.map(\.id)),
                                         includeAudio: true, importSettings: true)
            for choices in [opening, all, ImportSheetChoices()] {
                let sheet = a474Sheet(m, phone, choices, files: ["", "../../songs.json"])
                XCTAssertEqual(sheet.totals, "12 songs \u{00B7} 3 shows")
                XCTAssertEqual(sheet.outOfRange?.cards.count, 8)
            }
        }
        let nothing = a474Sheet(a474Manifest([]), A474Phone(), all(of: many))
        XCTAssertFalse(nothing.isImportOn)
        XCTAssertFalse(nothing.isAlreadyAllHere)
    }

    private func all(of ids: [UUID]) -> ImportSheetChoices {
        ImportSheetChoices(songIDs: Set(ids), setlistIDs: Set(ids), replaceSongIDs: Set(ids), replaceSetlistIDs: Set(ids),
                           includeAudio: true, importSettings: true)
    }

    func testIConteggiAssurdiNonFermanoLApp() {
        for count in [Int.min, -1, Int.max] {
            for text in [ImportSheetText.cantBeImported(count), ImportSheetText.sameSongs(count),
                         ImportSheetText.totals(songs: count, shows: count),
                         ImportSheetText.songsLeft(count, of: count), ImportSheetText.sameUnderHeader(count)] {
                XCTAssertTrue(text.contains("\(count)"), text)
            }
        }
        let names = (0..<50_000).map { "\($0)" }
        XCTAssertEqual(ImportSheetText.willBeWithout(showNames: names)?.tail, "and 49999 more will be without it")
    }
}

// MARK: - Il foglio e l'import insieme

final class FoglioEImportA474Tests: XCTestCase {

    private struct Done {
        let plan: BackupImportPlan
        let report: CatalogImportReport
        let contents: CatalogContents
        /// Le canzoni sotto «backing tracks not imported».
        let notImported: [Song]
    }

    /// La strada di `QBeatsBackupManager.importSelected`, coi pezzi puri (come `importing` in ImportRulesA472Tests, con gli
    /// show). `copyFails`: i file la cui copia non riesce; `swapFails`: quelli il cui scambio non riesce.
    private func importing(_ m: BackupManifest, _ phone: A474Phone, _ choices: ImportSheetChoices, files: Set<String>,
                           copyFails: Set<String> = [], swapFails: Set<String> = []) -> Done {
        let plan = BackupImportPlan.make(manifest: m, songIDs: choices.songIDs, setlistIDs: choices.setlistIDs,
                                         replaceSongIDs: choices.replaceSongIDs,
                                         replaceSetlistIDs: choices.replaceSetlistIDs,
                                         phoneSongs: phone.songs, phoneSetlists: phone.shows)
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: choices.includeAudio,
                                              phoneBaseNames: Set(phone.songs.compactMap(\.backtrackFilename)),
                                              replacedBaseNames: plan.replacedBaseNames)
        let copied = Set(decisions.indices.filter { index in
            decisions[index].filename.map { files.contains($0) && !copyFails.contains($0) } ?? false
        })
        let inPlace = copied.filter { !swapFails.contains(decisions[$0].filename ?? "") }
        var contents = CatalogContents(songs: phone.songs, setlists: phone.shows, backtracks: [])
        let report = CatalogImportStep.apply(CatalogImportRequest(
            songs: BackupBaseRule.songs(plan.songsToAdd, decisions: decisions, copied: copied),
            replacingSongIDs: plan.replacingSongIDs, setlists: plan.setlistsToImport,
            replacingSetlistIDs: plan.replacingSetlistIDs, backupSongNames: plan.backupSongNames,
            backtracks: BackupBaseRule.backtracks(m.backtracks, decisions: decisions, copied: copied)), to: &contents)
        let notImported = BackupBaseRule.songsWithBaseNotImported(plan.songsToAdd, decisions: decisions,
                                                                  includeAudio: choices.includeAudio,
                                                                  replacedBaseNames: plan.replacedBaseNames,
                                                                  report: report, inPlace: inPlace)
        return Done(plan: plan, report: report, contents: contents, notImported: notImported)
    }

    /// Le scelte da provare su ogni backup: com'e' aperto, l'audio spento, niente, tutto «Replace», meta' e meta', e ogni id
    /// in ogni insieme (anche dove non conta).
    private func variants(_ m: BackupManifest, _ phone: A474Phone) -> [(String, ImportSheetChoices)] {
        let opening = a474Opening(m, phone)
        let songs = m.songs.map(\.song.id), shows = m.setlists.map(\.setlist.id)
        var silent = opening
        silent.includeAudio = false
        var replacing = opening
        replacing.replaceSongIDs = Set(songs)
        replacing.replaceSetlistIDs = Set(shows)
        var silentReplacing = replacing
        silentReplacing.includeAudio = false
        func half(_ ids: [UUID], _ rest: Int) -> Set<UUID> {
            Set(ids.enumerated().filter { $0.offset % 2 == rest }.map(\.element))
        }
        var out = [("aperto", opening), ("audio spento", silent), ("niente", ImportSheetChoices()),
                   ("tutto Replace", replacing), ("tutto Replace, audio spento", silentReplacing),
                   ("ogni id dappertutto", ImportSheetChoices(songIDs: Set(songs), setlistIDs: Set(shows),
                                                              replaceSongIDs: Set(songs), replaceSetlistIDs: Set(shows),
                                                              includeAudio: true, importSettings: true))]
        for rest in [0, 1] {
            out.append(("meta' \(rest)", ImportSheetChoices(songIDs: half(songs, rest), setlistIDs: half(shows, rest),
                                                            replaceSongIDs: half(songs, rest),
                                                            replaceSetlistIDs: half(shows, 1 - rest), includeAudio: true)))
        }
        return out
    }

    private struct Backup {
        let name: String
        let manifest: BackupManifest
        let phone: A474Phone
        let files: Set<String>
    }

    /// Il file del collaudo di A472, PROVA_A472_1_BACKUP.qbeats: sei canzoni, una fuori misura e senza nome, una base che
    /// c'e' e una il cui file manca, due show, uno senza nome.
    private func deviceBackup() -> (manifest: BackupManifest, files: Set<String>) {
        let uno = a474Song("A472 Uno", bpm: 100), due = a474Song("A472 Due", bpm: 110), tre = a474Song("A472 Tre")
        let base = a474Song("A472 Base", base: "a472_base.wav"), missing = a474Song("A472 Senza file", base: "a472_manca.wav")
        let songs = [uno, due, tre, base, missing, a474Song("", bpm: 640)]
        return (a474Manifest(songs, [a474Show("A472 Show", songs.map(\.id)), a474Show("", [uno.id, due.id])]),
                ["a472_base.wav"])
    }

    private func backups() throws -> [Backup] {
        var out: [Backup] = []
        // Il collaudo di A472, passo 3: lo stesso backup riaperto. Prima su un telefono vuoto, tolta la spunta a «A472 Due»;
        // poi con quello che ne e' uscito; poi con «A472 Uno» portata a 101.
        let device = deviceBackup()
        out.append(Backup(name: "A472 file 1, telefono vuoto", manifest: device.manifest, phone: A474Phone(), files: device.files))
        var first = a474Opening(device.manifest)
        first.songIDs.remove(device.manifest.songs[1].song.id)
        let once = importing(device.manifest, A474Phone(), first, files: device.files).contents
        var phone = A474Phone(songs: once.songs, shows: once.setlists)
        XCTAssertEqual(phone.songs.count, 4)
        out.append(Backup(name: "A472 passo 3, riaperto", manifest: device.manifest, phone: phone, files: device.files))
        phone.songs[0].sections[0].bpm = 101
        out.append(Backup(name: "A472 passo 3, Uno a 101", manifest: device.manifest, phone: phone, files: device.files))
        // Il passo 4: due show diversi con lo stesso id, come li rende `BackupDoubles`, prima e dopo il primo import.
        let quattro = a474Song("A472 Quattro"), a = a474Show("A472 Doppio A", [quattro.id])
        let doubled = a474Manifest([quattro], [a, a474Show("A472 Doppio B", [quattro.id], id: a.id)])
        guard case .accepted(let cleaned) = BackupDoubles.check(doubled) else {
            XCTFail("il file va accettato")
            return out
        }
        XCTAssertEqual(Set(cleaned.manifest.setlists.map(\.setlist.id)).count, 2)
        out.append(Backup(name: "A472 passo 4, prima", manifest: cleaned.manifest, phone: A474Phone(), files: []))
        let twice = importing(cleaned.manifest, A474Phone(), a474Opening(cleaned.manifest), files: []).contents
        out.append(Backup(name: "A472 passo 4, dopo", manifest: cleaned.manifest,
                          phone: A474Phone(songs: twice.songs, shows: twice.setlists), files: []))
        out.append(everything())
        // A475 (mandato A475, par. 2.1) — la levetta non c'e': l'audio solo di una uguale, o solo di una fuori misura, e una
        // nuova che nomina una base che il backup non porta; poi lo stesso backup senza nessun audio.
        let same = a474Song("Uguale con la base", base: "uguale.wav"), fuori = a474Song("Fuori", bpm: 900, base: "fuori.wav")
        let missing = a474Song("Base non portata", base: "assente.wav"), silent = a474Song("Zitta", base: "assente.wav")
        let show = a474Show("Con le due", [missing.id, fuori.id])
        out.append(Backup(name: "A475, audio di una uguale", manifest: a475Manifest([same], withoutAudioOf: missing, [show]),
                          phone: A474Phone(songs: [same]), files: ["uguale.wav"]))
        out.append(Backup(name: "A475, audio di una fuori misura",
                          manifest: a475Manifest([fuori], withoutAudioOf: missing, [show]), phone: A474Phone(),
                          files: ["fuori.wav"]))
        out.append(Backup(name: "A475, nessun audio", manifest: a474Manifest([silent, a474Song("Nuda")], audio: false),
                          phone: A474Phone(), files: []))
        return out
    }

    /// Tutti i casi insieme.
    private func everything() -> Backup {
        func mine(_ song: Song, base: String?) -> Song { a474Song("Mia " + song.name, id: song.id, bpm: 77, base: base) }
        let same = a474Song("Uguale", base: "uguale.wav")
        let keepsBase = a474Song("Stessa base", base: "Stessa.wav"), otherBase = a474Song("Altra base", base: "sua.wav")
        let otherMissing = a474Song("Altra base che manca", base: "sua-manca.wav"), noBase = a474Song("Nessuna base")
        let new = a474Song("Nuova", base: "nuova.wav"), missing = a474Song("Nuova senza file", base: "manca.wav")
        let taken = a474Song("Base di un'altra", base: "ALTRA.wav"), bare = a474Song("Nuda")
        let out = a474Song("Fuori", bpm: 900, base: "fuori.wav"), outHere = a474Song("Fuori ma qui", bpm: 901)
        let twinA = a474Song("Gemella A", base: "due.wav"), twinB = a474Song("Gemella B", base: "due.wav")
        let path = a474Song("Percorso", base: "../songs.json")
        let songs = [same, keepsBase, otherBase, otherMissing, noBase, new, missing, taken, bare, out, outHere, twinA, twinB, path]
        let sameShow = a474Show("Show uguale", [same.id]), otherShow = a474Show("Show diverso", [same.id, new.id, out.id])
        let shows = [sameShow, otherShow, a474Show("Tutte", songs.map(\.id)), a474Show("Solo fuori", [out.id]),
                     a474Show("", [missing.id, UUID(), bare.id, missing.id]), a474Show("Vuoto", [])]
        let phone = A474Phone(songs: [same, mine(keepsBase, base: "stessa.wav"), mine(otherBase, base: "mia.wav"),
                                      mine(otherMissing, base: "mia2.wav"), mine(noBase, base: "persa.wav"),
                                      a474Song("Altra del telefono", base: "altra.wav"), a474Song("Mia", id: outHere.id)],
                              shows: [sameShow, a474Show("Mio", [], id: otherShow.id)])
        return Backup(name: "tutto insieme", manifest: a474Manifest(songs, shows, settings: true), phone: phone,
                      files: ["uguale.wav", "Stessa.wav", "sua.wav", "nuova.wav", "ALTRA.wav", "fuori.wav", "due.wav"])
    }

    private func chosen(_ part: ImportSheetContent.Part) -> (new: [UUID], replaced: [UUID], kept: Int) {
        let different = part.different?.cards ?? []
        return ((part.new?.cards ?? []).filter(\.isChosen).map(\.id), different.filter(\.isChosen).map(\.id),
                different.filter { !$0.isChosen }.count)
    }

    /// (a) Quello che il foglio dice di far entrare e' quello che entra.
    func testQuelloCheIlFoglioDiceEQuelloCheEntra() throws {
        for backup in try backups() {
            let m = backup.manifest
            for (name, choices) in variants(m, backup.phone) {
                let why = "\(backup.name), \(name)"
                let sheet = a474Sheet(m, backup.phone, choices, files: backup.files)
                // Le canzoni e gli show con le scelte com'erano, anche dove non contano; le levette come valgono.
                var asked = choices
                asked.includeAudio = sheet.effectiveChoices.includeAudio
                let done = importing(m, backup.phone, asked, files: backup.files)
                let songs = chosen(sheet.songs), shows = chosen(sheet.shows)
                XCTAssertEqual(songs.new, done.report.songsAdded, why)
                XCTAssertEqual(songs.replaced, done.report.songsReplaced, why)
                XCTAssertEqual(songs.kept, done.plan.songCounts.kept, why)
                XCTAssertEqual(shows.new, done.report.setlistsAdded, why)
                XCTAssertEqual(shows.replaced, done.report.setlistsReplaced, why)
                XCTAssertEqual(shows.kept, done.plan.setlistCounts.kept, why)
                XCTAssertEqual((sheet.outOfRange?.cards ?? []).map(\.name), done.plan.rejected.map(\.displayName), why)
                let entered = songs.new + songs.replaced + shows.new + shows.replaced
                XCTAssertEqual(sheet.isImportOn, !entered.isEmpty || sheet.effectiveChoices.importSettings, why)
                // Con le scelte che valgono succede la stessa cosa.
                let effective = importing(m, backup.phone, sheet.effectiveChoices, files: backup.files)
                XCTAssertEqual(effective.report, done.report, why)

                // Gli show che entrano: il conto sulla scheda e' quello dello show arrivato.
                var arrived: [(show: Setlist, after: Set<UUID>)] = []
                for show in m.setlists.map(\.setlist) where (shows.new + shows.replaced).contains(show.id) {
                    let after = try XCTUnwrap(done.contents.setlists.first { $0.id == show.id }, why)
                    arrived.append((show, Set(after.songIDs)))
                    let cards = (sheet.shows.new?.cards ?? []) + (sheet.shows.different?.cards ?? [])
                    let card = try XCTUnwrap(cards.first { $0.id == show.id }, why)
                    if after.songIDs.count == show.songIDs.count {
                        XCTAssertEqual(card.detail, ImportSheetText.songs(after.songIDs.count), why)
                    } else {
                        let line = ImportSheetText.songsLeft(after.songIDs.count, of: show.songIDs.count)
                        XCTAssertEqual(card.notices.first, .whole(line), why)
                    }
                }
                // «Sagra will be without it»: su ogni canzone che uno show arrivato ha perso, e su nessun'altra.
                let cards = (sheet.outOfRange?.cards ?? []) + (sheet.songs.new?.cards ?? []) + (sheet.songs.different?.cards ?? [])
                for card in cards {
                    let lost = arrived.filter { $0.show.songIDs.contains(card.id) && !$0.after.contains(card.id) }
                    let expected = ImportSheetText.willBeWithout(showNames: lost.map(\.show.name))
                        .map { [ImportSheetContent.Notice.cut(name: $0.name, tail: $0.tail)] } ?? []
                    let cuts = card.notices.filter { if case .cut = $0 { return true } else { return false } }
                    XCTAssertEqual(cuts, expected, "\(why), \(card.name)")
                }
            }
        }
    }

    /// (b) Le basi dette prima sono quelle di `songsWithBaseNotImported` dopo, salvo le due eccezioni del par. 3.8.
    func testLeBasiDettePrimaSonoQuelleDiDopo() throws {
        var seen: Set<String> = []
        var onlyAfter = 0
        for backup in try backups() {
            let m = backup.manifest
            for (name, choices) in variants(m, backup.phone) {
                let why = "\(backup.name), \(name)"
                let sheet = a474Sheet(m, backup.phone, choices, files: backup.files)
                let effective = sheet.effectiveChoices
                let done = importing(m, backup.phone, effective, files: backup.files)
                let cards = (sheet.songs.new?.cards ?? []) + (sheet.songs.different?.cards ?? [])
                let before = Set(cards.filter { $0.notices.contains(.whole("Without backing track")) }.map(\.id))
                let songsBefore = m.songs.map(\.song).filter { before.contains($0.id) }
                XCTAssertEqual(sheet.basesLeftOut, BackupLeftOutBases.line(for: songsBefore), "\(why): in cima e sulle schede")
                // Solo prima: la sostituita che nel backup non nomina nessuna base.
                XCTAssertEqual(songsBefore.filter { $0.backtrackFilename != nil }.map(\.id), done.notImported.map(\.id), why)
                seen.formUnion(songsBefore.map(\.name))
                // Nella libreria dopo: chi ha la riga e' senza base; chi dice «backing track», con l'audio acceso, ce l'ha.
                for card in cards where card.isChosen {
                    let after = try XCTUnwrap(done.contents.songs.first { $0.id == card.id }, why)
                    if before.contains(card.id) {
                        XCTAssertNil(after.backtrackFilename, "\(why), \(card.name)")
                    } else if effective.includeAudio, card.detail?.hasSuffix("backing track") == true {
                        XCTAssertNotNil(after.backtrackFilename, "\(why), \(card.name)")
                    }
                }
                // Solo dopo: la copia o lo scambio che falliscono.
                guard effective.includeAudio else { continue }
                for failing in [importing(m, backup.phone, effective, files: backup.files, copyFails: backup.files),
                                importing(m, backup.phone, effective, files: backup.files, swapFails: backup.files)] {
                    let more = Set(failing.notImported.map(\.id)).subtracting(before)
                    let arrivedBefore = cards.filter { $0.isChosen && !before.contains($0.id) }.map(\.id)
                    XCTAssertTrue(more.isSubset(of: arrivedBefore), why)
                    onlyAfter += more.count
                    XCTAssertTrue(Set(done.notImported.map(\.id)).isSubset(of: failing.notImported.map(\.id)), why)
                }
            }
        }
        // A475: «Base non portata»; «Zitta», di un backup senza nessun audio, no.
        XCTAssertEqual(seen, ["A472 Senza file", "Altra base", "Altra base che manca", "Nessuna base", "Nuova senza file",
                              "Base di un'altra", "Gemella A", "Gemella B", "Percorso", "Base non portata"],
                       "ogni motivo si e' visto almeno una volta")
        XCTAssertGreaterThan(onlyAfter, 0, "e anche i guasti che si sanno solo dopo")
    }
}
