import XCTest

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — IL BANCO DELLE REGOLE DELL'IMPORT ===
// Mandato A472, par. 4. a) i casi e «uguale» (2.1, 2.2: BackupImportPlan, ShowSaveRule); b) il passo unico vero
// (2.3: CatalogPersistence.performImport); c) nessuno show con canzoni che non ci sono (2.4: ImportShowTrim); d) le basi
// con «Backup» e quelle «not imported» (2.5, 2.8 d: BackupBaseRule); e) gli id doppi in un file (2.6: BackupDoubles);
// f) la scheda dell'editor aperto (2.7; l'ordine dei controlli e i testi sono in PortaImportTests, E01, E02 e E05);
// g) i nomi vuoti (2.9) e le righe del risultato (2.8, 2.10: ImportResultLines, ReplacedSongBase); h) lo show del dettaglio
// di Q-Live (2.12: ShowDetailRule). Le viste e `QBeatsBackupManager` non sono nel banco.

private typealias D = CatalogTestData

private func a472Section(bpm: Double = 120) -> SongSection {
    SongSection(name: "Verse", bpm: bpm, beatsPerBar: 4, beatUnit: 4, repetitions: 2, notes: "",
                accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
}

private func a472Song(_ name: String, id: UUID = UUID(), bpm: Double = 120, base: String? = nil) -> Song {
    Song(id: id, name: name, sections: [a472Section(bpm: bpm)], countIn: 0, backtrackFilename: base)
}

private func a472Show(_ name: String, _ songIDs: [UUID], id: UUID = UUID(),
                      seconds: TimeInterval = 1_700_000_000) -> Setlist {
    Setlist(id: id, name: name, date: Date(timeIntervalSince1970: seconds), songIDs: songIDs)
}

private func a472Manifest(_ songs: [Song], _ shows: [Setlist] = [], audio: Bool = true,
                          backtracks: [BacktrackFile]? = nil) -> BackupManifest {
    BackupManifest(exportedAt: Date(timeIntervalSince1970: 1_700_000_000), hasSettings: false,
                   songs: songs.map { BackupSongEntry(song: $0, audioFilename: audio ? $0.backtrackFilename : nil) },
                   setlists: shows.map { BackupSetlistEntry(setlist: $0) }, backtracks: backtracks)
}

/// Il piano; senza `chosen` tutto e' spuntato, come all'apertura del foglio.
private func a472Plan(_ m: BackupManifest, chosen: Set<UUID>? = nil, chosenShows: Set<UUID>? = nil,
                      replace: Set<UUID> = [], phoneSongs: [Song] = [], phoneShows: [Setlist] = []) -> BackupImportPlan {
    BackupImportPlan.make(manifest: m, songIDs: chosen ?? Set(m.songs.map(\.song.id)),
                          setlistIDs: chosenShows ?? Set(m.setlists.map(\.setlist.id)),
                          replaceSongIDs: replace, replaceSetlistIDs: replace,
                          phoneSongs: phoneSongs, phoneSetlists: phoneShows)
}

private func a472Request(_ plan: BackupImportPlan) -> CatalogImportRequest {
    CatalogImportRequest(songs: plan.songsToAdd, replacingSongIDs: plan.replacingSongIDs,
                         setlists: plan.setlistsToImport, replacingSetlistIDs: plan.replacingSetlistIDs,
                         backupSongNames: plan.backupSongNames, backtracks: plan.incomingBacktracks)
}

private func a472SameSongs(_ a: [Song], _ b: [Song]) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { EditorSaveRule.sameSaved($0, $1) }
}

private func a472SameShows(_ a: [Setlist], _ b: [Setlist]) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { ShowSaveRule.sameSaved($0, $1) }
}

// MARK: - a) i casi e «uguale»

final class A472PianoTests: XCTestCase {

    func testA1_IQuattroCasiDelleCanzoniConMineEConBackup() {
        let same = a472Song("Uguale")
        let changed = a472Song("Cambiata nel backup")
        var onPhone = changed
        onPhone.name = "Cambiata sul telefono"
        let newOne = a472Song("Nuova")
        let notChosen = a472Song("Nuova non spuntata")
        let out = a472Song("Fuori misura", bpm: 900)
        let m = a472Manifest([same, changed, newOne, notChosen, out])
        // Per le canzoni che il telefono ha gia' la spunta non conta: qui sono spuntate solo la nuova e la fuori misura.
        for chosen in [Set([newOne.id, out.id]), Set([newOne.id, out.id, same.id, changed.id])] {
            let mine = a472Plan(m, chosen: chosen, phoneSongs: [same, onPhone])
            XCTAssertEqual(mine.songsToAdd.map(\.id), [newOne.id], "la nuova entra col suo id")
            XCTAssertEqual(mine.songsToAdd.map(\.name), ["Nuova"], "e col suo nome")
            XCTAssertEqual(mine.replacingSongIDs, [])
            XCTAssertEqual(mine.songCounts, ImportCounts(new: 1, replaced: 0, kept: 1, same: 1))
            XCTAssertEqual(mine.rejected.map(\.name), ["Fuori misura"])

            let backup = a472Plan(m, chosen: chosen, replace: [same.id, changed.id], phoneSongs: [same, onPhone])
            XCTAssertEqual(backup.songsToAdd.map(\.name), ["Cambiata nel backup", "Nuova"], "nell'ordine del backup")
            XCTAssertEqual(backup.replacingSongIDs, [changed.id])
            XCTAssertEqual(backup.songCounts, ImportCounts(new: 1, replaced: 1, kept: 0, same: 1),
                           "l'uguale resta uguale anche con «Backup»")
        }
    }

    func testA2_LaFuoriMisuraNonEntraMaiEIlTelefonoTieneLaSua() {
        let out = a472Song("Fuori misura", bpm: 900)
        let show = a472Show("Sagra", [out.id])
        let m = a472Manifest([out], [show])
        for chosen in [Set([out.id]), Set<UUID>()] {
            // Il telefono non ce l'ha: fra le non importate, e lo show entra senza.
            let without = a472Plan(m, chosen: chosen)
            XCTAssertEqual(without.songsToAdd.count, 0)
            XCTAssertEqual(without.rejected.map(\.name), ["Fuori misura"], "spuntata o no")
            XCTAssertEqual(without.shortenedShows.map(\.headline), ["Sagra \u{00B7} no songs"])
            // Il telefono ce l'ha, uguale o diversa: resta la sua, anche con «Backup», e lo show la tiene.
            for phone in [out, a472Song("La mia", id: out.id)] {
                let with = a472Plan(m, chosen: chosen, replace: [out.id], phoneSongs: [phone])
                XCTAssertEqual(with.songsToAdd.count, 0)
                XCTAssertEqual(with.replacingSongIDs, [])
                XCTAssertEqual(with.rejected.map(\.name), ["Fuori misura"])
                XCTAssertEqual(with.songCounts, ImportCounts())
                XCTAssertEqual(with.setlists.map(\.songIDs), [[out.id]])
                XCTAssertEqual(with.shortenedShows, [])
            }
        }
    }

    func testA3_ITreCasiDegliShowConMineEConBackup() {
        let song = a472Song("Uno")
        let same = a472Show("Uguale", [song.id])
        let changed = a472Show("Cambiato nel backup", [song.id])
        var onPhone = changed
        onPhone.songIDs = []
        let newOne = a472Show("Nuovo", [song.id])
        let notChosen = a472Show("Nuovo non spuntato", [song.id])
        let m = a472Manifest([song], [same, changed, newOne, notChosen])
        let phone = [same, onPhone]
        let mine = a472Plan(m, chosenShows: [newOne.id], phoneSongs: [song], phoneShows: phone)
        XCTAssertEqual(mine.setlistsToImport.map(\.id), [newOne.id])
        XCTAssertEqual(mine.replacingSetlistIDs, [])
        XCTAssertEqual(mine.setlistCounts, ImportCounts(new: 1, replaced: 0, kept: 1, same: 1))
        let backup = a472Plan(m, chosenShows: [newOne.id], replace: [same.id, changed.id], phoneSongs: [song],
                              phoneShows: phone)
        XCTAssertEqual(backup.setlistsToImport.map(\.name), ["Cambiato nel backup", "Nuovo"])
        XCTAssertEqual(backup.replacingSetlistIDs, [changed.id])
        XCTAssertEqual(backup.setlistCounts, ImportCounts(new: 1, replaced: 1, kept: 0, same: 1))
    }

    /// Il telefono ha gia' due show con lo stesso id (un import di prima): uguale se uno dei due e' uguale.
    func testA4_DueShowDelloStessoIdSulTelefonoUgualeSeUnoDeiDueLoE() {
        let first = a472Show("Primo", [])
        let second = a472Show("Secondo", [], id: first.id)
        for backup in [first, second] {
            let p = a472Plan(a472Manifest([], [backup]), replace: [first.id], phoneShows: [first, second])
            XCTAssertEqual(p.setlistCounts, ImportCounts(same: 1), backup.name)
            XCTAssertEqual(p.setlistsToImport.count, 0, backup.name)
        }
        let other = a472Show("Terzo", [], id: first.id)
        XCTAssertEqual(a472Plan(a472Manifest([], [other]), phoneShows: [first, second]).setlistCounts, ImportCounts(kept: 1))
    }

    func testA5_LaDataSiConfrontaComeLaScriveIlFile() throws {
        let base: TimeInterval = 1_700_000_000
        for (a, b) in [(0.7, 0.0), (0.2, 0.0), (0.999, 0.0), (0.4, 0.6), (0.0, 1.0), (0.9, 1.1), (0.0, 0.0)] {
            let x = a472Show("X", [], seconds: base + a)
            let y = a472Show("X", [], id: x.id, seconds: base + b)
            let written = try D.bytes(setlists: [x]) == D.bytes(setlists: [y])
            XCTAssertEqual(ShowSaveRule.sameSaved(x, y), written, "\(a) e \(b): come i byte del catalogo")
        }
        // Uno show appena creato (con le frazioni) contro lo stesso passato dal file.
        let fresh = a472Show("Nuovo", [UUID()], seconds: base + 0.734)
        let stored = try D.decoder().decode([Setlist].self, from: D.bytes(setlists: [fresh]))[0]
        XCTAssertNotEqual(fresh.date, stored.date, "in memoria le due date sono diverse")
        XCTAssertTrue(ShowSaveRule.sameSaved(fresh, stored))
        let p = a472Plan(a472Manifest([], [stored]), phoneShows: [fresh])
        XCTAssertEqual(p.setlistCounts, ImportCounts(same: 1))
    }

    func testA6_UnCampoDiversoAllaVoltaFaCadereUguale() {
        let saved = a472Show("Sagra", [UUID(), UUID()])
        XCTAssertTrue(ShowSaveRule.sameSaved(saved, saved))
        var changes: [(String, Setlist)] = []
        var s = saved
        s.id = UUID(); changes.append(("id", s))
        s = saved; s.name = "Sagra "; changes.append(("name", s))
        s = saved; s.date = saved.date.addingTimeInterval(1); changes.append(("date", s))
        s = saved; s.songIDs.reverse(); changes.append(("songIDs", s))
        XCTAssertEqual(changes.map(\.0), ShowSaveRule.comparedShowFields, "un cambio per ogni campo")
        for (field, changed) in changes {
            XCTAssertFalse(ShowSaveRule.sameSaved(saved, changed), field)
        }
        // Le canzoni: un campo di una sezione basta (la regola e' EditorSaveRule.sameSaved, gia' nel suo banco).
        let song = a472Song("Uno")
        var other = song
        other.sections[0].notes = "nota"
        XCTAssertEqual(a472Plan(a472Manifest([other]), phoneSongs: [song]).songCounts, ImportCounts(kept: 1))
    }

    func testA7_UnCampoNuovoDiSetlistFaCadereLaProva() {
        let fields = Mirror(reflecting: a472Show("Sagra", [])).children.compactMap { $0.label }
        XCTAssertEqual(fields.count, 4)
        XCTAssertEqual(Set(fields), Set(ShowSaveRule.comparedShowFields))
        XCTAssertEqual(ShowSaveRule.comparedShowFields.count, fields.count)
    }
}

// MARK: - b) il passo unico vero, e c) sul passo unico

final class A472PassoUnicoTests: XCTestCase {

    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    @MainActor
    private func loaded(_ folder: CatalogTestFolder, songs: [Song], shows: [Setlist], backtracks: [BacktrackFile] = [],
                        disk: CatalogTestDisk, memory: CatalogTestMemory) async throws -> CatalogPersistence {
        try folder.write(.songs, D.bytes(songs: songs))
        try folder.write(.setlists, D.bytes(setlists: shows))
        try folder.write(.backtracks, D.bytes(backtracks: backtracks))
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        return store
    }

    @MainActor
    private func run(_ store: CatalogPersistence, _ request: CatalogImportRequest) async -> CatalogImportOutcome {
        await catalogTimed("store.performImport", CatalogTestData.timedOutImport) { await store.performImport(request) }
    }

    @MainActor
    func testB1_LaSostituzioneAlSuoPostoLeNuoveInCodaUnSalvataggioSolo() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let phone = [a472Song("A"), a472Song("B"), a472Song("C")]
        let shows = [a472Show("S1", [phone[0].id]), a472Show("S2", [phone[1].id]), a472Show("S3", [phone[2].id])]
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = try await loaded(folder, songs: phone, shows: shows, disk: disk, memory: memory)

        let newB = a472Song("B del backup", id: phone[1].id, bpm: 99)
        let n1 = a472Song("N1"), n2 = a472Song("N2")
        let newS2 = a472Show("S2 del backup", [n1.id, phone[0].id], id: shows[1].id)
        let sn = a472Show("Nuovo", [n2.id])
        let plan = a472Plan(a472Manifest([n1, newB, n2], [sn, newS2]), replace: [newB.id, newS2.id], phoneSongs: phone,
                            phoneShows: shows)
        let outcome = await run(store, a472Request(plan))
        XCTAssertEqual(outcome.response, .salvato)
        XCTAssertEqual(disk.saveCount, 1, "un salvataggio solo")
        XCTAssertEqual(memory.contents.songs.map(\.name), ["A", "B del backup", "C", "N1", "N2"])
        XCTAssertEqual(memory.contents.songs[1].sections[0].bpm, 99)
        XCTAssertEqual(memory.contents.setlists.map(\.name), ["S1", "S2 del backup", "S3", "Nuovo"])
        XCTAssertTrue(a472SameShows([memory.contents.setlists[0], memory.contents.setlists[2]], [shows[0], shows[2]]),
                      "gli show non importati uguali a prima")
        XCTAssertEqual(outcome.report.songsAdded, [n1.id, n2.id])
        XCTAssertEqual(outcome.report.songsReplaced, [newB.id])
        XCTAssertEqual(outcome.report.setlistsAdded, [sn.id])
        XCTAssertEqual(outcome.report.setlistsReplaced, [newS2.id])
        XCTAssertEqual(folder.decodedSongs()?.map(\.name), ["A", "B del backup", "C", "N1", "N2"], "anche sul disco")
        XCTAssertEqual(folder.decodedSetlists()?.map(\.name), ["S1", "S2 del backup", "S3", "Nuovo"])
    }

    /// Rimettere lo stesso backup: niente entra, niente cambia, nemmeno con «Backup».
    @MainActor
    func testB2_LoStessoBackupDueVolteNonCambiaNiente() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let songs = [a472Song("A"), a472Song("B")]
        let shows = [a472Show("S1", songs.map(\.id)), a472Show("S2", [songs[1].id])]
        let memory = CatalogTestMemory()
        let store = try await loaded(folder, songs: [], shows: [], disk: CatalogTestDisk(), memory: memory)
        let m = a472Manifest(songs, shows)
        let first = await run(store, a472Request(a472Plan(m)))
        XCTAssertEqual(first.report.songsAdded.count, 2)
        XCTAssertEqual(first.report.setlistsAdded.count, 2)
        for replace in [Set<UUID>(), Set(songs.map(\.id) + shows.map(\.id))] {
            let plan = a472Plan(m, replace: replace, phoneSongs: memory.contents.songs,
                                phoneShows: memory.contents.setlists)
            XCTAssertEqual(plan.songCounts, ImportCounts(same: 2))
            XCTAssertEqual(plan.setlistCounts, ImportCounts(same: 2))
            let again = await run(store, a472Request(plan))
            XCTAssertEqual(again.report, CatalogImportReport())
            XCTAssertTrue(a472SameSongs(memory.contents.songs, songs))
            XCTAssertTrue(a472SameShows(memory.contents.setlists, shows))
        }
    }

    @MainActor
    func testB3_IlRifiutoNonCambiaNiente() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.brokenJSON)
        try folder.write(.setlists, D.bytes(setlists: []))
        try folder.write(.backtracks, D.bytes(backtracks: []))
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let song = a472Song("Importata", base: "a.wav")
        let plan = a472Plan(a472Manifest([song], [a472Show("Show", [song.id])],
                                         backtracks: [D.analyzedBacktrack("a.wav")]))
        let outcome = await run(store, a472Request(plan))
        XCTAssertEqual(outcome.response, .rifiutato(.libreriaNonCaricata))
        XCTAssertEqual(outcome.report, CatalogImportReport(), "il rapporto resta vuoto")
        XCTAssertTrue(memory.contents.songs.isEmpty && memory.contents.setlists.isEmpty
                      && memory.contents.backtracks.isEmpty)
        XCTAssertEqual(folder.bytes(.songs), D.brokenJSON)
    }

    /// I due casi «nel frattempo»: il catalogo e' cambiato fra il piano e il passo unico.
    @MainActor
    func testB4_NessunIdDoppioSeIlCatalogoCambiaNelFrattempo() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let gone = a472Song("Da sostituire"), kept = a472Song("Resta")
        let goneShow = a472Show("Show da sostituire", [])
        let memory = CatalogTestMemory()
        let store = try await loaded(folder, songs: [gone, kept], shows: [goneShow], disk: CatalogTestDisk(), memory: memory)
        let arriving = a472Song("Nuova nel piano", base: "n.wav"), arrivingShow = a472Show("Show nuovo nel piano", [])
        let m = a472Manifest([a472Song("Dal backup", id: gone.id), arriving],
                             [a472Show("Show dal backup", [], id: goneShow.id), arrivingShow],
                             backtracks: [D.analyzedBacktrack("n.wav")])
        let plan = a472Plan(m, replace: [gone.id, goneShow.id], phoneSongs: [gone, kept], phoneShows: [goneShow])
        // Nel frattempo: le due da sostituire non ci sono piu', le due nuove ci sono gia'.
        var phoneArriving = arriving
        phoneArriving.name = "Quella del telefono"
        var phoneArrivingShow = arrivingShow
        phoneArrivingShow.name = "Quello del telefono"
        memory.contents.songs = [kept, phoneArriving]
        memory.contents.setlists = [phoneArrivingShow]
        let outcome = await run(store, a472Request(plan))
        XCTAssertEqual(memory.contents.songs.map(\.name), ["Resta", "Quella del telefono", "Dal backup"])
        XCTAssertEqual(memory.contents.setlists.map(\.name), ["Quello del telefono", "Show dal backup"])
        XCTAssertEqual(Set(memory.contents.songs.map(\.id)).count, 3)
        XCTAssertEqual(outcome.report.songsAdded, [gone.id], "quella che non c'era piu' conta come aggiunta")
        XCTAssertEqual(outcome.report.songsReplaced, [])
        XCTAssertEqual(outcome.report.setlistsAdded, [goneShow.id])
        XCTAssertEqual(outcome.report.setlistsReplaced, [])
        XCTAssertFalse(outcome.report.enteredSongIDs.contains(arriving.id), "la sua base non va al suo posto")
        XCTAssertEqual(memory.contents.backtracks.count, 0, "e la sua analisi non entra")
    }

    @MainActor
    func testB5_DueShowDelloStessoIdSiSostituisceIlPrimo() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let first = a472Show("Primo", []), between = a472Show("In mezzo", [])
        let second = a472Show("Secondo", [], id: first.id)
        let memory = CatalogTestMemory()
        let store = try await loaded(folder, songs: [], shows: [first, between, second], disk: CatalogTestDisk(),
                                     memory: memory)
        let plan = a472Plan(a472Manifest([], [a472Show("Dal backup", [], id: first.id)]), replace: [first.id],
                            phoneShows: [first, between, second])
        let outcome = await run(store, a472Request(plan))
        XCTAssertEqual(memory.contents.setlists.map(\.name), ["Dal backup", "In mezzo", "Secondo"])
        XCTAssertEqual(outcome.report.setlistsReplaced, [first.id])
    }

    /// c) motivi mescolati nello stesso show, la stessa canzone due volte; il piano e il passo unico dicono la stessa cosa.
    @MainActor
    func testC1_IPostiGiustiEIlPianoUgualeAlPassoUnico() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let good = a472Song("Buona"), out = a472Song("Fuori", bpm: 900), unticked = a472Song("Non spuntata")
        let phoneUnticked = a472Song("Mia non spuntata"), phoneOut = a472Song("Mia fuori", bpm: 900)
        let absent = UUID()
        let phoneShow = a472Show("Gia' rotto sul telefono", [UUID()])
        let mixed = a472Show("Misto", [good.id, out.id, unticked.id, phoneUnticked.id, absent, phoneOut.id, unticked.id,
                                       good.id])
        let empty = a472Show("Resta vuoto", [out.id, absent])
        let whole = a472Show("Intero", [good.id, phoneOut.id])
        let memory = CatalogTestMemory()
        let store = try await loaded(folder, songs: [phoneUnticked, phoneOut], shows: [phoneShow], disk: CatalogTestDisk(),
                                     memory: memory)
        let m = a472Manifest([good, out, unticked, phoneUnticked, phoneOut], [mixed, empty, whole])
        let plan = a472Plan(m, chosen: [good.id], phoneSongs: [phoneUnticked, phoneOut], phoneShows: [phoneShow])
        let outcome = await run(store, a472Request(plan))
        let shows = memory.contents.setlists
        XCTAssertEqual(shows.map(\.name), ["Gia' rotto sul telefono", "Misto", "Resta vuoto", "Intero"])
        XCTAssertTrue(a472SameShows([shows[0]], [phoneShow]), "uno show del telefono non importato non si tocca")
        XCTAssertEqual(shows[1].songIDs, [good.id, phoneUnticked.id, phoneOut.id, good.id])
        XCTAssertEqual(shows[2].songIDs, [])
        XCTAssertEqual(shows[3].songIDs, whole.songIDs)
        XCTAssertEqual(outcome.report.shortenedShows, [
            ImportShortenedShow(name: "Misto", originalCount: 8, remainingCount: 4, removed: [
                ImportRemovedSong(position: 2, name: "Fuori"), ImportRemovedSong(position: 3, name: "Non spuntata"),
                ImportRemovedSong(position: 5, name: ""), ImportRemovedSong(position: 7, name: "Non spuntata")]),
            ImportShortenedShow(name: "Resta vuoto", originalCount: 2, remainingCount: 0, removed: [
                ImportRemovedSong(position: 1, name: "Fuori"), ImportRemovedSong(position: 2, name: "")]),
        ])
        XCTAssertEqual(plan.shortenedShows, outcome.report.shortenedShows, "la previsione e' uguale")
        XCTAssertTrue(a472SameShows(plan.setlists, Array(shows.dropFirst())))
        XCTAssertEqual(outcome.report.shortenedShows.map(\.headline), ["Misto \u{00B7} 4 of 8 songs",
                                                                       "Resta vuoto \u{00B7} no songs"])
    }

    /// c) una sostituita si accorcia come una nuova; il confronto «uguale» guarda lo show com'e' nel backup.
    func testC2_LoShowSostituitoSiAccorcia() {
        let absent = UUID(), song = a472Song("Uno")
        let phone = a472Show("Sagra", [song.id])
        let backup = a472Show("Sagra", [song.id, absent], id: phone.id)
        let m = a472Manifest([song], [backup])
        XCTAssertEqual(a472Plan(m, phoneSongs: [song], phoneShows: [phone]).setlistCounts, ImportCounts(kept: 1),
                       "non e' uguale: nel backup ha un posto in piu'")
        let plan = a472Plan(m, replace: [phone.id], phoneSongs: [song], phoneShows: [phone])
        var contents = CatalogContents(songs: [song], setlists: [phone])
        let report = CatalogImportStep.apply(a472Request(plan), to: &contents)
        XCTAssertEqual(contents.setlists.map(\.songIDs), [[song.id]])
        XCTAssertEqual(report.setlistsReplaced, [phone.id])
        XCTAssertEqual(report.shortenedShows.map(\.without), ["Without #2"])
    }
}

// MARK: - d) le basi con «Backup», e quelle «not imported»

final class A472BasiTests: XCTestCase {

    /// La strada di `QBeatsBackupManager.importSelected`, coi pezzi puri: il piano, la regola, i nomi, il passo unico.
    private struct Result {
        let songs: [Song]            // la libreria dopo
        let copied: [String]         // le basi copiate dal backup
        let notImported: [String]    // le canzoni sotto «backing tracks not imported»
        let backtracks: [BacktrackFile]
    }

    private func importing(_ manifest: BackupManifest, phone: [Song], replace: Set<UUID> = [], includeAudio: Bool = true,
                           phoneBacktracks: [BacktrackFile] = [], missingFiles: Set<String> = [],
                           swapFails: Set<String> = []) -> Result {
        let plan = a472Plan(manifest, replace: replace, phoneSongs: phone)
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: includeAudio,
                                              phoneBaseNames: Set(phone.compactMap(\.backtrackFilename)),
                                              replacedBaseNames: plan.replacedBaseNames)
        let copied = Set(decisions.indices.filter { index in
            decisions[index].filename.map { !missingFiles.contains($0) } ?? false
        })
        let inPlace = copied.filter { !swapFails.contains(decisions[$0].filename ?? "") }
        var contents = CatalogContents(songs: phone, setlists: [], backtracks: phoneBacktracks)
        let report = CatalogImportStep.apply(CatalogImportRequest(
            songs: BackupBaseRule.songs(plan.songsToAdd, decisions: decisions, copied: copied),
            replacingSongIDs: plan.replacingSongIDs, setlists: [], replacingSetlistIDs: [],
            backupSongNames: plan.backupSongNames,
            backtracks: BackupBaseRule.backtracks(manifest.backtracks, decisions: decisions, copied: copied)), to: &contents)
        let notImported = BackupBaseRule.songsWithBaseNotImported(plan.songsToAdd, decisions: decisions,
                                                                  includeAudio: includeAudio,
                                                                  replacedBaseNames: plan.replacedBaseNames,
                                                                  report: report, inPlace: inPlace)
        return Result(songs: contents.songs, copied: copied.sorted().compactMap { decisions[$0].filename },
                      notImported: notImported.map(\.name), backtracks: contents.backtracks)
    }

    private func pair(phone: String?, backup: String?) -> (phone: Song, backup: Song) {
        let mine = a472Song("Highway Star", base: phone)
        return (mine, a472Song("Highway Star", id: mine.id, bpm: 99, base: backup))
    }

    func testD1_CanzoneNuovaConLAudioAcceso() {
        let song = a472Song("Highway Star", base: "hs.wav")
        let enters = importing(a472Manifest([song]), phone: [])
        XCTAssertEqual(enters.copied, ["hs.wav"])
        XCTAssertEqual(enters.notImported, [])
        // La base non entra: la regola, il file che manca nell'archivio, lo scambio fallito, il backup senza l'audio.
        let other = a472Song("Altra", base: "hs.wav")
        XCTAssertEqual(importing(a472Manifest([song]), phone: [other]).notImported, ["Highway Star"])
        XCTAssertEqual(importing(a472Manifest([song]), phone: [], missingFiles: ["hs.wav"]).notImported, ["Highway Star"])
        XCTAssertEqual(importing(a472Manifest([song]), phone: [], swapFails: ["hs.wav"]).notImported, ["Highway Star"])
        XCTAssertEqual(importing(a472Manifest([song], audio: false), phone: []).notImported, ["Highway Star"])
    }

    func testD2_CanzoneNuovaConLAudioSpentoNo() {
        let song = a472Song("Highway Star", base: "hs.wav")
        let r = importing(a472Manifest([song]), phone: [], includeAudio: false)
        XCTAssertEqual(r.notImported, [])
        XCTAssertEqual(r.songs.map(\.backtrackFilename), [nil])
    }

    func testD3_ConMineNiente() {
        let p = pair(phone: "mia.wav", backup: "sua.wav")
        for audio in [true, false] {
            let r = importing(a472Manifest([p.backup]), phone: [p.phone], includeAudio: audio)
            XCTAssertEqual(r.notImported, [])
            XCTAssertEqual(r.copied, [])
            XCTAssertTrue(a472SameSongs(r.songs, [p.phone]))
        }
    }

    func testD4_ConBackupLaStessaBaseRestaQuellaDelTelefono() {
        // Uguale alla lettera; maiuscole diverse; accento composto e scomposto. Anche ad audio spento, o senza audio nel
        // backup.
        for (mine, theirs) in [("hs.wav", "hs.wav"), ("HS.wav", "hs.WAV"), ("caff\u{00E8}.wav", "caffe\u{0300}.wav")] {
            let p = pair(phone: mine, backup: theirs)
            let analysis = D.analyzedBacktrack(mine)
            var newer = D.analyzedBacktrack(theirs)
            newer.tempoMapAnalyzedAt = Date(timeIntervalSince1970: 1_800_000_000)
            for (audio, inBackup) in [(true, true), (false, true), (true, false)] {
                let r = importing(a472Manifest([p.backup], audio: inBackup, backtracks: [newer]), phone: [p.phone],
                                  replace: [p.phone.id], includeAudio: audio, phoneBacktracks: [analysis])
                XCTAssertEqual(r.songs.map { Array(($0.backtrackFilename ?? "").utf8) }, [Array(mine.utf8)],
                               "il nome com'e' scritto sul telefono")
                XCTAssertEqual(r.songs[0].sections[0].bpm, 99, "il resto e' del backup")
                XCTAssertEqual(r.copied, [], "dal backup non si copia niente")
                XCTAssertEqual(r.notImported, [])
                XCTAssertEqual(r.backtracks, [analysis], "l'analisi della base tenuta non cambia")
            }
        }
    }

    func testD5_ConBackupUnAltraBaseCheEntra() {
        let p = pair(phone: "mia.wav", backup: "sua.wav")
        let r = importing(a472Manifest([p.backup], backtracks: [D.analyzedBacktrack("sua.wav")]), phone: [p.phone],
                          replace: [p.phone.id])
        XCTAssertEqual(r.songs.map(\.backtrackFilename), ["sua.wav"])
        XCTAssertEqual(r.copied, ["sua.wav"])
        XCTAssertEqual(r.notImported, [])
        XCTAssertEqual(r.backtracks.map(\.filename), ["sua.wav"])
    }

    func testD6_ConBackupUnAltraBaseCheNonEntra() {
        let p = pair(phone: "mia.wav", backup: "sua.wav")
        let other = a472Song("Altra", base: "sua.wav")
        let r = importing(a472Manifest([p.backup]), phone: [p.phone, other], replace: [p.phone.id])
        XCTAssertEqual(r.songs.map(\.backtrackFilename), [nil, "sua.wav"], "resta senza base; l'altra tiene la sua")
        XCTAssertEqual(r.notImported, ["Highway Star"])
        XCTAssertEqual(importing(a472Manifest([p.backup]), phone: [p.phone], replace: [p.phone.id],
                                 missingFiles: ["sua.wav"]).notImported, ["Highway Star"])
    }

    func testD7_ConBackupUnAltraBaseAudioSpentoOBackupSenzaAudio() {
        let p = pair(phone: "mia.wav", backup: "sua.wav")
        for (audio, inBackup) in [(false, true), (false, false), (true, false)] {
            let r = importing(a472Manifest([p.backup], audio: inBackup), phone: [p.phone], replace: [p.phone.id],
                              includeAudio: audio)
            XCTAssertEqual(r.songs.map(\.backtrackFilename), [nil])
            XCTAssertEqual(r.notImported, ["Highway Star"], "la canzone del telefono perde la sua base")
        }
        // Audio spento e la canzone del telefono senza base: non perde niente, nessuna riga.
        let none = pair(phone: nil, backup: "sua.wav")
        XCTAssertEqual(importing(a472Manifest([none.backup]), phone: [none.phone], replace: [none.phone.id],
                                 includeAudio: false).notImported, [])
    }

    func testD8_ConBackupNessunaBaseNelBackup() {
        let p = pair(phone: "mia.wav", backup: nil)
        for audio in [true, false] {
            let r = importing(a472Manifest([p.backup]), phone: [p.phone], replace: [p.phone.id], includeAudio: audio)
            XCTAssertEqual(r.songs.map(\.backtrackFilename), [nil], "resta senza base")
            XCTAssertEqual(r.notImported, [], "nel backup non c'era niente da importare")
        }
    }

    func testD9_DueCanzoniCheSiScambianoLeBasiNonEntraNessunaDelleDue() {
        let one = a472Song("Uno", base: "a.wav"), two = a472Song("Due", base: "b.wav")
        let m = a472Manifest([a472Song("Uno", id: one.id, base: "b.wav"), a472Song("Due", id: two.id, base: "a.wav")])
        let r = importing(m, phone: [one, two], replace: [one.id, two.id])
        XCTAssertEqual(r.copied, [], "contano anche le basi delle canzoni che si stanno sostituendo")
        XCTAssertEqual(r.songs.map(\.backtrackFilename), [nil, nil])
        XCTAssertEqual(r.notImported, ["Uno", "Due"])
    }

    /// Una nuova che nomina la base di una canzone sostituita non la prende, neanche se la sostituita la tiene.
    func testD10_UnaNuovaNonPrendeLaBaseDiUnaSostituita() {
        let p = pair(phone: "mia.wav", backup: "mia.wav")
        let newOne = a472Song("Nuova", base: "MIA.wav")
        let r = importing(a472Manifest([newOne, p.backup]), phone: [p.phone], replace: [p.phone.id])
        XCTAssertEqual(r.songs.map(\.backtrackFilename), ["mia.wav", nil])
        XCTAssertEqual(r.notImported, ["Nuova"])
    }

    /// L'app si chiude dopo la copia e prima del passo unico, con «Backup» scelto: la ripresa non cambia nessuna base.
    func testD11_LaRipresaDopoUnImportInterrottoNonCambiaLeBasiDelTelefono() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("qbeats_a472_\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let archive = root.appendingPathComponent("archivio", isDirectory: true)
        let bases = root.appendingPathComponent("Backtracks", isDirectory: true)
        for folder in [archive, bases] {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        // Sul telefono: a, b, c. Nel backup: la stessa base, le basi scambiate, una base nuova.
        let phone = [a472Song("Stessa", base: "a.wav"), a472Song("Scambio 1", base: "b.wav"),
                     a472Song("Scambio 2", base: "c.wav"), a472Song("Cambia", base: "d.wav")]
        for song in phone {
            let name = try XCTUnwrap(song.backtrackFilename)
            try Data("telefono \(name)".utf8).write(to: bases.appendingPathComponent(name))
        }
        for name in ["a.wav", "b.wav", "c.wav", "n.wav"] {
            try Data("backup \(name)".utf8).write(to: archive.appendingPathComponent(name))
        }
        let theirs = zip(phone, ["a.wav", "c.wav", "b.wav", "n.wav"]).map { a472Song($0.name, id: $0.id, bpm: 99, base: $1) }
        let plan = a472Plan(a472Manifest(theirs), replace: Set(phone.map(\.id)), phoneSongs: phone)
        let phoneNames = Set(phone.compactMap(\.backtrackFilename))
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: true, phoneBaseNames: phoneNames,
                                              replacedBaseNames: plan.replacedBaseNames)
        let names = decisions.compactMap(\.filename)
        XCTAssertEqual(names, ["n.wav"], "nel temporaneo va solo la base che nessuna canzone del telefono nomina")
        for name in names {
            _ = try BackupBaseFiles.stage(source: archive.appendingPathComponent(name), base: name, in: bases)
        }
        // Il passo unico non c'e' stato: il catalogo e' quello di prima.
        let report = BackupBaseFiles.recover(in: bases, songBaseNames: phoneNames)
        XCTAssertEqual(report.temporaries, 1)
        XCTAssertEqual(report.removed, 1)
        XCTAssertEqual(report.placed, [])
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: bases.path).sorted(),
                       ["a.wav", "b.wav", "c.wav", "d.wav"])
        for name in phoneNames {
            XCTAssertEqual(try Data(contentsOf: bases.appendingPathComponent(name)), Data("telefono \(name)".utf8), name)
        }
    }
}

// MARK: - e) gli id doppi dentro lo stesso file

final class A472IdDoppiTests: XCTestCase {

    private func accepted(_ m: BackupManifest, file: StaticString = #filePath, line: UInt = #line) throws
        -> BackupDoubles.Cleaned {
        guard case .accepted(let cleaned) = BackupDoubles.check(m) else {
            XCTFail("il file e' stato rifiutato", file: file, line: line)
            throw CocoaError(.fileReadCorruptFile)
        }
        return cleaned
    }

    func testE1_DueCanzoniConLoStessoIdIlFileSiRifiuta() {
        let song = a472Song("Uno")
        for twin in [song, a472Song("Due", id: song.id)] {
            guard case .refused(let ids) = BackupDoubles.check(a472Manifest([song, a472Song("Altra"), twin])) else {
                return XCTFail("atteso il rifiuto")
            }
            XCTAssertEqual(ids, 1)
        }
    }

    func testE2_DueShowUgualiNeRestaUno() throws {
        let show = a472Show("Sagra", [UUID()])
        let other = a472Show("Prove", [])
        let c = try accepted(a472Manifest([], [show, other, show]))
        XCTAssertEqual(c.manifest.setlists.map(\.setlist.name), ["Sagra", "Prove"])
        XCTAssertEqual(c.manifest.setlists.map(\.setlist.id), [show.id, other.id])
        XCTAssertEqual(c.equalShowsDropped, 1)
        XCTAssertEqual(c.showsWithNewID, 0)
    }

    func testE3_DueShowDiversiRestanoTuttiEDue() throws {
        let first = a472Show("Sagra", [UUID()]), second = a472Show("Sagra cambiata", [], id: first.id)
        let c = try accepted(a472Manifest([], [first, second]))
        XCTAssertEqual(c.manifest.setlists.map(\.setlist.name), ["Sagra", "Sagra cambiata"])
        XCTAssertEqual(c.manifest.setlists[0].setlist.id, first.id, "il primo col suo id")
        XCTAssertNotEqual(c.manifest.setlists[1].setlist.id, first.id, "l'altro con un id nuovo")
        XCTAssertEqual(c.equalShowsDropped, 0)
        XCTAssertEqual(c.showsWithNewID, 1)
        // Lo stesso file letto due volte da' lo stesso id: rimesso, lo show e' gia' sul telefono.
        let again = try accepted(a472Manifest([], [first, second]))
        XCTAssertEqual(again.manifest.setlists.map(\.setlist.id), c.manifest.setlists.map(\.setlist.id))
        let plan = a472Plan(again.manifest, phoneShows: c.manifest.setlists.map(\.setlist))
        XCTAssertEqual(plan.setlistCounts, ImportCounts(same: 2))
    }

    func testE4_TreShow() throws {
        let id = UUID()
        let a = a472Show("A", [], id: id), b = a472Show("B", [], id: id), c = a472Show("C", [], id: id)
        let all = try accepted(a472Manifest([], [a, b, c]))
        XCTAssertEqual(all.manifest.setlists.map(\.setlist.name), ["A", "B", "C"])
        XCTAssertEqual(Set(all.manifest.setlists.map(\.setlist.id)).count, 3)
        XCTAssertEqual(all.showsWithNewID, 2)
        // Due uguali e uno diverso, in ogni ordine: resta uno per tipo.
        for (shows, names) in [([a, a, b], ["A", "B"]), ([a, b, a], ["A", "B"]), ([b, a, a], ["B", "A"])] {
            let r = try accepted(a472Manifest([], shows))
            XCTAssertEqual(r.manifest.setlists.map(\.setlist.name), names)
            XCTAssertEqual(r.manifest.setlists[0].setlist.id, id)
            XCTAssertEqual(r.equalShowsDropped, 1)
            XCTAssertEqual(r.showsWithNewID, 1)
        }
        // L'id nuovo non e' mai uno del file.
        let taken = a472Show("Preso", [], id: BackupDoubles.newID(from: id, used: []))
        let r = try accepted(a472Manifest([], [a, b, taken]))
        XCTAssertEqual(Set(r.manifest.setlists.map(\.setlist.id)).count, 3)
        XCTAssertEqual(r.manifest.setlists[2].setlist.id, taken.id)
    }

    func testE5_UnBackupSenzaIdDoppiEsceComEra() throws {
        let songs = [a472Song("Uno", base: "a.wav"), a472Song("Due")]
        var m = a472Manifest(songs, [a472Show("S1", songs.map(\.id)), a472Show("S2", [])],
                             backtracks: [D.analyzedBacktrack("a.wav")])
        m.version = 7
        m.hasSettings = true
        m.extractedDir = URL(fileURLWithPath: "/tmp/qbeats")
        let c = try accepted(m)
        XCTAssertEqual(c.manifest.version, 7)
        XCTAssertEqual(c.manifest.exportedAt, m.exportedAt)
        XCTAssertTrue(c.manifest.hasSettings)
        XCTAssertTrue(a472SameSongs(c.manifest.songs.map(\.song), songs))
        XCTAssertEqual(c.manifest.songs.map(\.audioFilename), ["a.wav", nil])
        XCTAssertTrue(a472SameShows(c.manifest.setlists.map(\.setlist), m.setlists.map(\.setlist)))
        XCTAssertEqual(c.manifest.setlists.map(\.setlist.date), m.setlists.map(\.setlist.date))
        XCTAssertEqual(c.manifest.backtracks, m.backtracks)
        XCTAssertEqual(c.manifest.extractedDir, m.extractedDir)
        XCTAssertEqual(Mirror(reflecting: m).children.count, 7, "un campo nuovo del manifesto si guarda qui")
        XCTAssertEqual(c.equalShowsDropped + c.showsWithNewID, 0)
    }
}

// MARK: - g) i nomi vuoti (par. 2.9)

final class A472NomiVuotiTests: XCTestCase {

    func testG1_LaCanzoneRifiutataSenzaNome() {
        for (name, shown) in [("", "Untitled song"), ("   ", "Untitled song"), ("Odd Song", "Odd Song")] {
            let p = a472Plan(a472Manifest([a472Song(name, bpm: 900)]))
            XCTAssertEqual(p.rejected.map(\.displayName), [shown])
        }
    }

    func testG2_LoShowAccorciatoSenzaNome() {
        for name in ["", "  "] {
            XCTAssertEqual(AdmissibilityText.showShortened(name: name, remaining: 11, original: 12),
                           "Untitled show \u{00B7} 11 of 12 songs")
            XCTAssertEqual(AdmissibilityText.showShortened(name: name, remaining: 0, original: 12),
                           "Untitled show \u{00B7} no songs")
        }
    }

    func testG3_LaCanzoneToltaSenzaNomeSoloIlPosto() {
        for blank in ["", "   "] {
            XCTAssertEqual(AdmissibilityText.showWithout([(position: 5, name: blank)]), "Without #5")
            XCTAssertEqual(AdmissibilityText.showWithout([(position: 5, name: blank), (position: 9, name: "Odd Song")]),
                           "Without #5, #9 Odd Song")
            XCTAssertEqual(AdmissibilityText.showWithout([(position: 5, name: "Odd Song"), (position: 9, name: blank)]),
                           "Without #5 Odd Song, #9")
            XCTAssertEqual(AdmissibilityText.showWithout([(position: 5, name: blank), (position: 9, name: "Odd Song"),
                                                           (position: 11, name: blank)]), "Without #5 and 2 more")
        }
    }
}

// MARK: - g) le righe del risultato (par. 2.8 e 2.10)

final class A472RisultatoTests: XCTestCase {

    private func lines(songsReplaced: Int = 0, showsReplaced: Int = 0, bases: Int = 0,
                       without: [String] = []) -> ImportResultLines {
        ImportResultLines(songsReplaced: songsReplaced, showsReplaced: showsReplaced, basesImported: bases,
                          songsWithBaseNotImported: without.map { a472Song($0) })
    }

    func testG4_LeSostituite() {
        XCTAssertNil(lines().songsReplaced)
        XCTAssertEqual(lines(songsReplaced: 1).songsReplaced, "1 song replaced")
        XCTAssertEqual(lines(songsReplaced: 3).songsReplaced, "3 songs replaced")
        XCTAssertNil(lines(songsReplaced: 3).showsReplaced)
        XCTAssertEqual(lines(showsReplaced: 1).showsReplaced, "1 show replaced")
        XCTAssertEqual(lines(showsReplaced: 2).showsReplaced, "2 shows replaced")
        XCTAssertNil(lines(showsReplaced: 2).songsReplaced)
    }

    func testG5_LeBasiEntrate() {
        XCTAssertNil(lines().basesImported)
        XCTAssertEqual(lines(bases: 1).basesImported, "1 backing track imported")
        XCTAssertEqual(lines(bases: 9).basesImported, "9 backing tracks imported")
        XCTAssertNil(lines(bases: 9).basesNotImported)
    }

    func testG6_LeBasiNonEntrateCoiNomi() {
        typealias Row = ImportResultLines.NotImportedBases
        XCTAssertEqual(lines(bases: 9, without: ["Highway Star"]).basesNotImported,
                       Row(title: "1 backing track not imported", names: "Highway Star", isIndented: true))
        XCTAssertEqual(lines(bases: 1, without: ["Highway Star", "Odd Song"]).basesNotImported,
                       Row(title: "2 backing tracks not imported", names: "Highway Star, Odd Song", isIndented: true))
        // Se non ne entra nessuna la prima riga non c'e', e questa sta senza rientro.
        let alone = lines(without: ["Highway Star", "", "  ", "Odd Song", "E"])
        XCTAssertNil(alone.basesImported)
        XCTAssertEqual(alone.basesNotImported,
                       Row(title: "5 backing tracks not imported", names: "Highway Star, Untitled song and 3 more",
                           isIndented: false))
    }

    /// La riga di registro di una canzone sostituita: che cosa e' successo alla sua base.
    func testG7_LaBaseDiUnaSostituitaNelRegistro() {
        let decisions = [BackupBaseDecision(filename: nil, refusal: nil, keptPhoneBase: "mia.wav"),
                         BackupBaseDecision(filename: "a.wav", refusal: nil),
                         BackupBaseDecision(filename: "b.wav", refusal: nil),
                         BackupBaseDecision(filename: nil, refusal: .baseOfAPhoneSong)]
        func outcome(_ index: Int, had: Bool) -> String {
            ReplacedSongBase.outcome(at: index, decisions: decisions, copied: [1, 2], inPlace: [1],
                                     hadPhoneBase: had).rawValue
        }
        XCTAssertEqual(outcome(0, had: true), "resta-quella-del-telefono")
        XCTAssertEqual(outcome(1, had: true), "entra-quella-del-backup")
        XCTAssertEqual(outcome(1, had: false), "entra-quella-del-backup")
        XCTAssertEqual(outcome(2, had: true), "scambio-fallito")
        XCTAssertEqual(outcome(3, had: true), "tolta")
        XCTAssertEqual(outcome(3, had: false), "nessuna")
    }
}

// MARK: - f) il file da fuori con l'editor aperto (par. 2.7)

final class A472EditorApertoTests: XCTestCase {

    /// Come B1: subito a schermo; una uguale non si rimette, una diversa del file da fuori prende il posto; «OK» la chiude e
    /// l'avviso coperto torna.
    @MainActor
    func testF1_LaSchedaDellEditorSiComportaComeB1() {
        for kind in [CatalogAlertKind.fileShowOpen, .fileEditorOpen] {
            let alerts = CatalogAlertQueue(startupResets: StartupResetNotice())
            alerts.enqueue(.s1)
            let covered = alerts.visible?.id
            alerts.showImmediately(kind)
            let first = alerts.visible?.id
            XCTAssertEqual(alerts.visible?.kind, kind)
            alerts.showImmediately(kind)
            XCTAssertEqual(alerts.visible?.id, first, "uguale: non si rimette")
            alerts.showImmediately(.fileBackupOpen)
            XCTAssertEqual(alerts.visible?.kind, .fileBackupOpen, "una diversa prende il posto")
            alerts.showImmediately(kind)
            if let id = alerts.visible?.id { alerts.confirm(id) }
            XCTAssertEqual(alerts.visible?.id, covered, "dopo «OK» torna l'avviso della fila")
            XCTAssertEqual(alerts.items.map(\.kind), [.s1])
        }
        XCTAssertEqual(CatalogAlertKind.fileEditorOpen.title, CatalogAlertKind.fileShowOpen.title)
        XCTAssertEqual(CatalogAlertKind.fileEditorOpen.icon, CatalogAlertKind.fileShowOpen.icon)
        XCTAssertEqual(CatalogAlertKind.fileEditorOpen.actions, CatalogAlertKind.fileShowOpen.actions)
    }
}

// MARK: - h) il dettaglio di Q-Live segue lo show del negozio (par. 2.12)

final class A472DettaglioTests: XCTestCase {

    private func shown(_ chosen: Setlist, in shows: [Setlist]) -> String {
        ShowDetailRule.current(chosen: chosen, in: shows).name
    }

    func testH1_UgualeRestaQuelloScelto() {
        let chosen = a472Show("Sagra", [UUID()], seconds: 1_700_000_000.734)
        let stored = a472Show("Sagra", chosen.songIDs, id: chosen.id, seconds: 1_700_000_000)
        let other = a472Show("Prove", [])
        XCTAssertEqual(ShowDetailRule.current(chosen: chosen, in: [other, stored]).date, chosen.date,
                       "uguale come lo scrive il file: resta quello scelto")
        XCTAssertEqual(shown(chosen, in: [other, chosen]), "Sagra")
    }

    /// Sostituito da un import, col passo unico vero sui dati: il dettaglio prende quello nuovo, com'e' entrato.
    func testH2_SostituitoSiVedeQuelloNuovo() {
        let song = a472Song("Uno"), absent = UUID()
        let chosen = a472Show("Sagra", [])
        let backup = a472Show("Sagra del backup", [song.id, absent], id: chosen.id)
        let plan = a472Plan(a472Manifest([song], [backup]), replace: [chosen.id], phoneSongs: [song], phoneShows: [chosen])
        var contents = CatalogContents(songs: [song], setlists: [a472Show("Prove", []), chosen])
        _ = CatalogImportStep.apply(a472Request(plan), to: &contents)
        let now = ShowDetailRule.current(chosen: chosen, in: contents.setlists)
        XCTAssertEqual(now.name, "Sagra del backup")
        XCTAssertEqual(now.songIDs, [song.id])
        // Con «Mine» non cambia niente.
        XCTAssertEqual(shown(chosen, in: [chosen]), "Sagra")
    }

    func testH3_SeNonCePiuRestaQuelloScelto() {
        let chosen = a472Show("Sagra", [])
        XCTAssertEqual(shown(chosen, in: []), "Sagra")
        XCTAssertEqual(shown(chosen, in: [a472Show("Sagra", [])]), "Sagra")
        XCTAssertEqual(ShowDetailRule.current(chosen: chosen, in: [a472Show("Altro", [])]).id, chosen.id)
    }

    func testH4_DueShowDelloStessoId() {
        let first = a472Show("Primo", []), second = a472Show("Secondo", [], id: first.id)
        XCTAssertEqual(shown(first, in: [first, second]), "Primo")
        XCTAssertEqual(shown(second, in: [first, second]), "Secondo", "toccato il secondo, si vede il secondo")
        // Un import sostituisce il primo: chi aveva toccato il primo vede il nuovo, chi il secondo resta sul secondo.
        let new = a472Show("Dal backup", [], id: first.id)
        XCTAssertEqual(shown(first, in: [new, second]), "Dal backup")
        XCTAssertEqual(shown(second, in: [new, second]), "Secondo")
    }
}
