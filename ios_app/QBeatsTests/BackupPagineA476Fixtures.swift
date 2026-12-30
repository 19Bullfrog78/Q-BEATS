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

        /// Il foglio di oggi, con le stesse scelte.
        func sheet(_ choices: ImportSheetChoices) -> ImportSheetContent {
            ImportSheetContent.make(manifest: manifest, phoneSongs: phone.songs, phoneSetlists: phone.shows,
                                    choices: choices, backupBaseFiles: files)
        }

        func plan(_ choices: ImportSheetChoices) -> BackupImportPlan {
            BackupImportPlan.make(manifest: manifest, songIDs: choices.songIDs, setlistIDs: choices.setlistIDs,
                                  replaceSongIDs: choices.replaceSongIDs, replaceSetlistIDs: choices.replaceSetlistIDs,
                                  phoneSongs: phone.songs, phoneSetlists: phone.shows)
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

    // MARK: Tutti i casi insieme (i nomi e i casi di `everything` in FoglioImportA474Tests)

    static func everything() -> Backup {
        func mine(_ song: Song, base: String?) -> Song { A476.song("Mia " + song.name, id: song.id, bpm: 77, base: base) }
        let same = song("Uguale", base: "uguale.wav")
        let keepsBase = song("Stessa base", base: "Stessa.wav"), otherBase = song("Altra base", base: "sua.wav")
        let otherMissing = song("Altra base che manca", base: "sua-manca.wav"), noBase = song("Nessuna base")
        let new = song("Nuova", base: "nuova.wav"), missing = song("Nuova senza file", base: "manca.wav")
        let taken = song("Base di un'altra", base: "ALTRA.wav"), bare = song("Nuda")
        let out = song("Fuori", bpm: 900, base: "fuori.wav"), outHere = song("Fuori ma qui", bpm: 901)
        let twinA = song("Gemella A", base: "due.wav"), twinB = song("Gemella B", base: "DUE.wav")
        let path = song("Percorso", base: "../songs.json")
        let songs = [same, keepsBase, otherBase, otherMissing, noBase, new, missing, taken, bare, out, outHere, twinA, twinB, path]
        let sameShow = show("Show uguale", [same.id]), otherShow = show("Show diverso", [same.id, new.id, out.id])
        let shows = [sameShow, otherShow, show("Tutte", songs.map(\.id)), show("Solo fuori", [out.id]),
                     show("", [missing.id, UUID(), bare.id, missing.id]), show("Vuoto", [])]
        let phone = Phone(songs: [same, mine(keepsBase, base: "stessa.wav"), mine(otherBase, base: "mia.wav"),
                                  mine(otherMissing, base: "mia2.wav"), mine(noBase, base: "persa.wav"),
                                  song("Altra del telefono", base: "altra.wav"), song("Mia", id: outHere.id),
                                  mine(twinB, base: "mia3.wav")],
                          shows: [sameShow, show("Mio", [], id: otherShow.id)])
        return backup(manifest(songs, shows, settings: true), phone,
                      files: ["uguale.wav", "Stessa.wav", "sua.wav", "nuova.wav", "ALTRA.wav", "fuori.wav", "due.wav", "DUE.wav"],
                      name: "tutto insieme")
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
        return [misto().backup, basePersa(), everything(),
                backup(empty.manifest, Phone(), files: empty.files, name: "tutto insieme, telefono vuoto")]
    }

    // MARK: Il file assurdo (i valori di `testUnBackupAssurdoNonFermaLApp`, FoglioImportA474Tests)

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

    /// La strada di `QBeatsBackupManager.importSelected` coi pezzi puri (come in FoglioImportA474Tests).
    static func importing(_ backup: Backup, _ choices: ImportSheetChoices) -> Done {
        let plan = backup.plan(choices)
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: choices.includeAudio,
                                              phoneBaseNames: Set(backup.phone.songs.compactMap(\.backtrackFilename)),
                                              replacedBaseNames: plan.replacedBaseNames)
        let copied = Set(decisions.indices.filter { index in
            decisions[index].filename.map { backup.files.contains($0) } ?? false
        })
        var contents = CatalogContents(songs: backup.phone.songs, setlists: backup.phone.shows, backtracks: [])
        let report = CatalogImportStep.apply(CatalogImportRequest(
            songs: BackupBaseRule.songs(plan.songsToAdd, decisions: decisions, copied: copied),
            replacingSongIDs: plan.replacingSongIDs, setlists: plan.setlistsToImport,
            replacingSetlistIDs: plan.replacingSetlistIDs, backupSongNames: plan.backupSongNames, backtracks: []), to: &contents)
        let notImported = BackupBaseRule.songsWithBaseNotImported(plan.songsToAdd, decisions: decisions,
                                                                  includeAudio: choices.includeAudio,
                                                                  replacedBaseNames: plan.replacedBaseNames,
                                                                  report: report, inPlace: copied)
        return Done(plan: plan, report: report, contents: contents, basesArrived: copied.count, notImported: notImported)
    }
}
