import XCTest

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — I DUE FOGLI DEL BACKUP A PAGINE: I DATI DEL BANCO ===
// Mandato A476, par. 4.9 e 5.6. Canzoni, show, manifesti e telefoni per le prove delle pagine; i due backup del collaudo di
// A475 rifatti come dati (`misto`, `basePersa`); la strada dell'import coi pezzi puri.
enum A476 {

    static func section(bpm: Double = 120, beats: UInt32 = 4, unit: UInt32 = 4) -> SongSection {
        SongSection(name: "Verse", bpm: bpm, beatsPerBar: beats, beatUnit: unit, repetitions: 8, notes: "",
                    accentPattern: [2] + Array(repeating: 1, count: Int(beats) - 1), subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    static func song(_ name: String, id: UUID = UUID(), _ sections: [SongSection], base: String? = nil) -> Song {
        Song(id: id, name: name, sections: sections, countIn: 0, backtrackFilename: base)
    }

    static func song(_ name: String, id: UUID = UUID(), bpm: Double = 120, base: String? = nil) -> Song {
        song(name, id: id, [section(bpm: bpm)], base: base)
    }

    /// Il 28/12/2026 alle 12:00 GMT, la data degli show del collaudo di A475.
    static let noon = Date(timeIntervalSince1970: 1_798_459_200)
    static let italy = TimeZone(secondsFromGMT: 3600) ?? .current

    static func show(_ name: String, _ songIDs: [UUID], id: UUID = UUID(), date: Date = noon) -> Setlist {
        Setlist(id: id, name: name, date: date, songIDs: songIDs)
    }

    static func manifest(_ songs: [Song], _ shows: [Setlist] = [], audio: Bool = true, settings: Bool = false) -> BackupManifest {
        BackupManifest(exportedAt: noon, hasSettings: settings,
                       songs: songs.map { BackupSongEntry(song: $0, audioFilename: audio ? $0.backtrackFilename : nil) },
                       setlists: shows.map { BackupSetlistEntry(setlist: $0) }, backtracks: nil)
    }

    struct Phone {
        var songs: [Song] = []
        var shows: [Setlist] = []
    }

    struct Backup {
        let name: String
        var manifest: BackupManifest
        var phone: Phone
        var files: Set<String>

        var opening: ImportSheetChoices {
            ImportSheetChoices.atOpening(manifest: manifest, phoneSongs: phone.songs, phoneSetlists: phone.shows)
        }

        /// Le pagine; senza `choices` com'e' appena aperto.
        func pages(_ choices: ImportSheetChoices? = nil) -> ImportPages {
            ImportPages(manifest: manifest, phoneSongs: phone.songs, phoneSetlists: phone.shows,
                        choices: choices ?? opening, backupBaseFiles: files)
        }

        func plan(_ choices: ImportSheetChoices) -> BackupImportPlan {
            BackupImportPlan.make(manifest: manifest, songIDs: choices.songIDs, setlistIDs: choices.setlistIDs,
                                  replaceSongIDs: choices.replaceSongIDs, replaceSetlistIDs: choices.replaceSetlistIDs,
                                  phoneSongs: phone.songs, phoneSetlists: phone.shows)
        }

        /// Le canzoni che entrano con questo piano e restano senza base (A479: prima lo diceva `songsLosingBase`).
        func losingBase(_ plan: BackupImportPlan, includeAudio: Bool) -> [Song] {
            ImportSheetContent.bases(entering: plan.admittedEntries, includeAudio: includeAudio,
                                     phoneBaseNames: Set(phone.songs.compactMap(\.backtrackFilename)),
                                     replacedBaseNames: plan.replacedBaseNames, backupBaseFiles: files).losing
        }

        /// Lo stesso backup, riaperto dopo averlo importato con queste scelte.
        func reopened(after choices: ImportSheetChoices, name: String) -> Backup {
            let contents = A476.importing(self, choices).contents
            return Backup(name: name, manifest: manifest, phone: Phone(songs: contents.songs, shows: contents.setlists),
                          files: files)
        }
    }

    /// Senza `files` ci sono tutti i file che il manifesto nomina.
    static func backup(_ manifest: BackupManifest, _ phone: Phone = Phone(), files: Set<String>? = nil,
                       name: String = "") -> Backup {
        Backup(name: name, manifest: manifest, phone: phone, files: files ?? Set(manifest.songs.compactMap(\.audioFilename)))
    }

    // MARK: I due backup del collaudo di A475

    /// Quello che il telefono ha dopo PROVA_A475_1_PRIMA, e i nomi delle voci di PROVA_A475_2_MISTO.
    struct Misto {
        let backup: Backup
        let changes: Song, stays: Song
        let new: Song, noFile: Song, untitled: Song, fast: Song, long: Song
        let evening: Setlist, rehearsal: Setlist, party: Setlist, short: Setlist

        /// Il passo 5 del collaudo: «A475 Cambia» e «A475 Serata» su «Backup», il resto com'e' all'apertura.
        var stepFive: ImportSheetChoices {
            var choices = backup.opening
            choices.replaceSongIDs = [changes.id]
            choices.replaceSetlistIDs = [evening.id]
            return choices
        }
    }

    static func misto() -> Misto {
        let same = song("A475 Uguale", bpm: 100, base: "a475_uguale.wav"), other = song("A475 Altra uguale", bpm: 110)
        let phoneChanges = song("A475 Cambia", bpm: 120), phoneStays = song("A475 Resta", bpm: 90)
        let sagra = show("A475 Sagra", [same.id, other.id])
        let phoneEvening = show("A475 Serata", [same.id, phoneChanges.id, phoneStays.id])
        let phoneRehearsal = show("A475 Prove", [phoneChanges.id, phoneStays.id])

        var changes = phoneChanges, stays = phoneStays
        changes.sections[0].bpm = 126.5
        stays.sections[0].bpm = 92.5
        let new = song("A475 Nuova con la base", [section(bpm: 88), section(bpm: 92.5)], base: "a475_nuova.wav")
        let noFile = song("A475 Senza file", bpm: 105, base: "a475_manca.wav"), untitled = song("", bpm: 130)
        let fast = song("A475 Fast One", bpm: 640), long = song("A475 Una canzone col nome davvero molto lungo", bpm: 140)
        let evening = show("A475 Serata", phoneEvening.songIDs + [new.id], id: phoneEvening.id)
        let rehearsal = show("A475 Prove", [stays.id, changes.id], id: phoneRehearsal.id)
        let party = show("A475 Gran festa di fine anno in piazza", [new.id, fast.id, long.id, same.id])
        let short = show("A475 Breve", [untitled.id])
        let m = manifest([same, changes, stays, other, new, noFile, untitled, fast, long],
                         [evening, sagra, rehearsal, party, short], settings: true)
        let phone = Phone(songs: [same, phoneChanges, phoneStays, other], shows: [phoneEvening, sagra, phoneRehearsal])
        return Misto(backup: backup(m, phone, files: ["a475_uguale.wav", "a475_nuova.wav"], name: "A475 misto"),
                     changes: changes, stays: stays, new: new, noFile: noFile, untitled: untitled, fast: fast, long: long,
                     evening: evening, rehearsal: rehearsal, party: party, short: short)
    }

    /// PROVA_A475_5_BASE-NON-PORTATA: l'audio solo di una uguale, e una nuova che nomina una base che il backup non porta.
    static func basePersa() -> Backup {
        let same = song("A475 Uguale", bpm: 100, base: "a475_uguale.wav")
        var m = manifest([same])
        m.songs.append(BackupSongEntry(song: song("A475 Base non portata", bpm: 115, base: "a475_assente.wav"),
                                       audioFilename: nil))
        return backup(m, Phone(songs: [same]), name: "A475 base non portata")
    }

    // MARK: Tutti i casi insieme (A479: prima c'era anche in FoglioImportA474Tests)

    /// `sameTwinNames`: com'era nelle prove di A474. Le due gemelle nominano la base con le stesse lettere, e la seconda sul
    /// telefono non c'e'.
    static func everything(sameTwinNames: Bool = false) -> Backup {
        func mine(_ song: Song, base: String?) -> Song { A476.song("Mia " + song.name, id: song.id, bpm: 77, base: base) }
        let same = song("Uguale", base: "uguale.wav")
        let keepsBase = song("Stessa base", base: "Stessa.wav"), otherBase = song("Altra base", base: "sua.wav")
        let otherMissing = song("Altra base che manca", base: "sua-manca.wav"), noBase = song("Nessuna base")
        let new = song("Nuova", base: "nuova.wav"), missing = song("Nuova senza file", base: "manca.wav")
        let taken = song("Base di un'altra", base: "ALTRA.wav"), bare = song("Nuda")
        let out = song("Fuori", bpm: 900, base: "fuori.wav"), outHere = song("Fuori ma qui", bpm: 901)
        let twinA = song("Gemella A", base: "due.wav"), twinB = song("Gemella B", base: sameTwinNames ? "due.wav" : "DUE.wav")
        let path = song("Percorso", base: "../songs.json")
        let songs = [same, keepsBase, otherBase, otherMissing, noBase, new, missing, taken, bare, out, outHere, twinA, twinB, path]
        let sameShow = show("Show uguale", [same.id]), otherShow = show("Show diverso", [same.id, new.id, out.id])
        let shows = [sameShow, otherShow, show("Tutte", songs.map(\.id)), show("Solo fuori", [out.id]),
                     show("", [missing.id, UUID(), bare.id, missing.id]), show("Vuoto", [])]
        var phone = Phone(songs: [same, mine(keepsBase, base: "stessa.wav"), mine(otherBase, base: "mia.wav"),
                                  mine(otherMissing, base: "mia2.wav"), mine(noBase, base: "persa.wav"),
                                  song("Altra del telefono", base: "altra.wav"), song("Mia", id: outHere.id)],
                          shows: [sameShow, show("Mio", [], id: otherShow.id)])
        if !sameTwinNames { phone.songs.append(mine(twinB, base: "mia3.wav")) }
        return backup(manifest(songs, shows, settings: true), phone,
                      files: ["uguale.wav", "Stessa.wav", "sua.wav", "nuova.wav", "ALTRA.wav", "fuori.wav", "due.wav", "DUE.wav"],
                      name: sameTwinNames ? "tutto insieme, A474" : "tutto insieme")
    }

    // MARK: I backup di `FoglioEImportA474Tests` (A479: prima stavano la')

    /// Il file del collaudo di A472, PROVA_A472_1_BACKUP.qbeats: sei canzoni, una fuori misura e senza nome, una base che c'e'
    /// e una il cui file manca, due show, uno senza nome. Poi il passo 3: lo stesso backup riaperto, dopo averlo importato
    /// senza «A472 Due»; e con «A472 Uno» portata a 101 sul telefono.
    static func stepThree() -> [Backup] {
        let uno = song("A472 Uno", bpm: 100), due = song("A472 Due", bpm: 110), tre = song("A472 Tre")
        let base = song("A472 Base", base: "a472_base.wav"), missing = song("A472 Senza file", base: "a472_manca.wav")
        let songs = [uno, due, tre, base, missing, song("", bpm: 640)]
        let first = backup(manifest(songs, [show("A472 Show", songs.map(\.id)), show("", [uno.id, due.id])]),
                           files: ["a472_base.wav"], name: "A472 file 1, telefono vuoto")
        var choices = first.opening
        choices.songIDs.remove(due.id)
        let again = first.reopened(after: choices, name: "A472 passo 3, riaperto")
        XCTAssertEqual(again.phone.songs.map(\.name), ["A472 Uno", "A472 Tre", "A472 Base", "A472 Senza file"])
        var phone = again.phone
        phone.songs[0].sections[0].bpm = 101
        return [first, again, Backup(name: "A472 passo 3, Uno a 101", manifest: first.manifest, phone: phone, files: first.files)]
    }

    /// Il passo 4: due show diversi con lo stesso id, come li rende `BackupDoubles`, prima e dopo il primo import.
    static func stepFour() -> [Backup] {
        let quattro = song("A472 Quattro"), a = show("A472 Doppio A", [quattro.id])
        let doubled = manifest([quattro], [a, show("A472 Doppio B", [quattro.id], id: a.id)])
        guard case .accepted(let cleaned) = BackupDoubles.check(doubled) else {
            XCTFail("il file va accettato")
            return []
        }
        XCTAssertEqual(Set(cleaned.manifest.setlists.map(\.setlist.id)).count, 2)
        let before = backup(cleaned.manifest, files: [], name: "A472 passo 4, prima")
        return [before, before.reopened(after: before.opening, name: "A472 passo 4, dopo")]
    }

    /// A475 (mandato A475, par. 2.1) — la levetta non c'e': l'audio solo di una uguale, o solo di una fuori misura, e una nuova
    /// che nomina una base che il backup non porta; poi un backup senza nessun audio.
    static func withoutSwitch() -> [Backup] {
        let same = song("Uguale con la base", base: "uguale.wav"), out = song("Fuori", bpm: 900, base: "fuori.wav")
        let missing = song("Base non portata", base: "assente.wav"), silent = song("Zitta", base: "assente.wav")
        let both = show("Con le due", [missing.id, out.id])
        func carrying(_ other: Song) -> BackupManifest {
            var m = manifest([other], [both])
            m.songs.append(BackupSongEntry(song: missing, audioFilename: nil))
            return m
        }
        return [backup(carrying(same), Phone(songs: [same]), name: "A475, audio di una uguale"),
                backup(carrying(out), name: "A475, audio di una fuori misura"),
                backup(manifest([silent, song("Nuda")], audio: false), name: "A475, nessun audio")]
    }

    /// Le scelte da provare su ogni backup: com'e' aperto, l'audio spento, niente, tutto «Backup», meta' e meta', e ogni id in
    /// ogni insieme (anche dove non conta).
    static func variants(_ backup: Backup) -> [(String, ImportSheetChoices)] {
        let songs = backup.manifest.songs.map(\.song.id), shows = backup.manifest.setlists.map(\.setlist.id)
        var silent = backup.opening
        silent.includeAudio = false
        var replacing = backup.opening
        replacing.replaceSongIDs = Set(songs)
        replacing.replaceSetlistIDs = Set(shows)
        var silentReplacing = replacing
        silentReplacing.includeAudio = false
        let everywhere = ImportSheetChoices(songIDs: Set(songs), setlistIDs: Set(shows), replaceSongIDs: Set(songs),
                                            replaceSetlistIDs: Set(shows), includeAudio: true, importSettings: true)
        func half(_ ids: [UUID], _ rest: Int) -> Set<UUID> {
            Set(ids.enumerated().filter { $0.offset % 2 == rest }.map(\.element))
        }
        var out = [("aperto", backup.opening), ("audio spento", silent), ("niente", ImportSheetChoices()),
                   ("tutto Backup", replacing), ("tutto Backup, audio spento", silentReplacing),
                   ("ogni id dappertutto", everywhere)]
        for rest in [0, 1] {
            out.append(("meta' \(rest)", ImportSheetChoices(songIDs: half(songs, rest), setlistIDs: half(shows, rest),
                                                            replaceSongIDs: half(songs, rest),
                                                            replaceSetlistIDs: half(shows, 1 - rest), includeAudio: true)))
        }
        return out
    }

    /// I backup su cui girano le prove che mettono insieme le pagine e l'import.
    static func backups() -> [Backup] {
        let empty = everything()
        var out = [misto().backup, basePersa(), everything(),
                   backup(empty.manifest, Phone(), files: empty.files, name: "tutto insieme, telefono vuoto"),
                   everything(sameTwinNames: true)]
        out += stepThree()
        out += stepFour()
        out += withoutSwitch()
        return out
    }

    // MARK: Il file assurdo (i valori del seguito 1 di A474)

    static func absurd() -> (songs: [Song], shows: [Setlist]) {
        var songs: [Song] = []
        for bpm in [Double.nan, .infinity, -.infinity, 1e308, -0.0] { songs.append(song("x", bpm: bpm, base: "")) }
        for repetitions in [Int.min, Int.max] {
            var one = song("r")
            one.sections[0].repetitions = repetitions
            songs.append(one)
        }
        var meter = song("m")
        meter.sections[0].beatsPerBar = .max
        meter.sections[0].beatUnit = .max
        meter.sections[0].accentPattern = []
        var unit = song("u")
        unit.sections[0].beatUnit = .max
        var empty = song("vuota", base: String(repeating: "b", count: 100_000))
        empty.sections = []
        let long = song(String(repeating: "e\u{0301}\n", count: 100_000), base: "../../songs.json")
        songs += [meter, unit, empty, long, long]
        let many = (0..<20_000).map { _ in UUID() }
        let first = show(String(repeating: "S", count: 100_000), many + songs.map(\.id))
        let shows = [first, show("", [], date: .distantFuture),
                     show("doppio", [long.id, long.id], id: first.id, date: .distantPast)]
        return (songs, shows)
    }

    // MARK: L'import

    struct Done {
        let plan: BackupImportPlan
        let report: CatalogImportReport
        let contents: CatalogContents
        let basesArrived: Int
        let notImported: [Song]
    }

    /// La strada di `QBeatsBackupManager.importSelected` coi pezzi puri. `copyFails`: i file la cui copia non riesce;
    /// `swapFails`: quelli il cui scambio non riesce (A479: prima in FoglioImportA474Tests).
    static func importing(_ backup: Backup, _ choices: ImportSheetChoices, copyFails: Set<String> = [],
                          swapFails: Set<String> = []) -> Done {
        let plan = backup.plan(choices)
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: choices.includeAudio,
                                              phoneBaseNames: Set(backup.phone.songs.compactMap(\.backtrackFilename)),
                                              replacedBaseNames: plan.replacedBaseNames)
        let copied = Set(decisions.indices.filter { index in
            decisions[index].filename.map { backup.files.contains($0) && !copyFails.contains($0) } ?? false
        })
        let inPlace = copied.filter { !swapFails.contains(decisions[$0].filename ?? "") }
        var contents = CatalogContents(songs: backup.phone.songs, setlists: backup.phone.shows, backtracks: [])
        let report = CatalogImportStep.apply(CatalogImportRequest(
            songs: BackupBaseRule.songs(plan.songsToAdd, decisions: decisions, copied: copied),
            replacingSongIDs: plan.replacingSongIDs, setlists: plan.setlistsToImport,
            replacingSetlistIDs: plan.replacingSetlistIDs, backupSongNames: plan.backupSongNames, backtracks: []), to: &contents)
        let notImported = BackupBaseRule.songsWithBaseNotImported(plan.songsToAdd, decisions: decisions,
                                                                  includeAudio: choices.includeAudio,
                                                                  replacedBaseNames: plan.replacedBaseNames,
                                                                  report: report, inPlace: inPlace)
        return Done(plan: plan, report: report, contents: contents, basesArrived: inPlace.count, notImported: notImported)
    }
}
