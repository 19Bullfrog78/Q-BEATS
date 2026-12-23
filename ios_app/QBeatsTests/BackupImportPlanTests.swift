import XCTest

// === A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — banco del piano dell'import (mandato, par. 5 d, g) ===
// Le ammesse entrano, le rifiutate no; lo show di 12 con la 5, la 9 e la 11 rifiutate entra con 9 e le posizioni giuste;
// uno show con sole rifiutate entra vuoto; uno show che nomina una canzone non scelta resta com'e'; i duplicati si
// rinominano solo fra le ammesse (⚠️ CORRETTO A472, 22/12/2026: da uno show si toglie ogni canzone che non c'e'; le copie
// rinominate non nascono piu'; i casi del telefono e del passo unico sono in ImportRulesA472Tests.swift); l'audio e le analisi solo dalle ammesse; «Nothing imported» solo con niente entrato.
// Poi i manifesti dei tre file di prova (fixture), col decoder vero dell'import.

final class BackupImportPlanTests: XCTestCase {

    private func sec(bpm: Double = 120, bpb: UInt32 = 4, reps: Int = 4, subdiv: UInt8 = 1,
                     swing: Double = 0.5) -> SongSection {
        SongSection(name: "Verse", bpm: bpm, beatsPerBar: bpb, beatUnit: 4, repetitions: reps, notes: "",
                    accentPattern: [2, 1, 1, 1], subdivisionMultiplier: subdiv, swingRatio: swing)
    }

    private func entry(_ name: String, _ sections: [SongSection], file: String? = nil,
                       audio: String? = nil) -> BackupSongEntry {
        BackupSongEntry(song: Song(id: UUID(), name: name, sections: sections, countIn: 1,
                                   backtrackFilename: file, metronomeMode: .adaptive),
                        audioFilename: audio)
    }

    private func show(_ name: String, _ songs: [BackupSongEntry]) -> BackupSetlistEntry {
        BackupSetlistEntry(setlist: Setlist(id: UUID(), name: name, date: Date(timeIntervalSince1970: 0),
                                            songIDs: songs.map(\.song.id)))
    }

    private func manifest(_ songs: [BackupSongEntry], _ shows: [BackupSetlistEntry],
                          backtracks: [BacktrackFile]? = nil) -> BackupManifest {
        BackupManifest(exportedAt: Date(timeIntervalSince1970: 0), hasSettings: false, songs: songs,
                       setlists: shows, backtracks: backtracks)
    }

    private func plan(_ m: BackupManifest, songs: Set<UUID>? = nil, shows: Set<UUID>? = nil,
                      phoneSongs: [Song] = [], replace: Set<UUID> = []) -> BackupImportPlan {
        BackupImportPlan.make(manifest: m,
                              songIDs: songs ?? Set(m.songs.map(\.song.id)),
                              setlistIDs: shows ?? Set(m.setlists.map(\.setlist.id)),
                              replaceSongIDs: replace,
                              replaceSetlistIDs: [],
                              phoneSongs: phoneSongs,
                              phoneSetlists: [])
    }

    /// Lo show di 12 della prova: le rifiutate in 5, 9 e 11.
    private func twelve() -> (songs: [BackupSongEntry], rejected: [BackupSongEntry]) {
        var songs: [BackupSongEntry] = []
        for i in 1...12 {
            switch i {
            case 5: songs.append(entry("Highway Star", [sec(bpm: 640)]))
            case 9: songs.append(entry("Odd Song", [sec(bpb: 19)]))
            case 11: songs.append(entry("Slow One", [sec(bpm: 12)]))
            default: songs.append(entry("Song \(i)", [sec(bpm: 100 + Double(i))]))
            }
        }
        return (songs, [songs[4], songs[8], songs[10]])
    }

    // MARK: - d)

    func testAdmittedEnterRejectedDoNot() {
        let t = twelve()
        let p = plan(manifest(t.songs, []))
        XCTAssertEqual(p.songsToAdd.count, 9)
        XCTAssertEqual(Set(p.songsToAdd.map(\.id)), Set(t.songs.map(\.song.id)).subtracting(t.rejected.map(\.song.id)))
        XCTAssertEqual(p.rejected.map(\.name), ["Highway Star", "Odd Song", "Slow One"])
        XCTAssertEqual(p.rejected.map(\.line), ["BPM 640 \u{00B7} allowed 20\u{2013}500",
                                                "Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats",
                                                "BPM 12 \u{00B7} allowed 20\u{2013}500"])
        XCTAssertEqual(p.rejected.map(\.otherViolations), [0, 0, 0])
    }

    func testShowOfTwelveEntersWithNineAndTheRightPositions() throws {
        let t = twelve()
        let sagra = show("Sagra", t.songs)
        let p = plan(manifest(t.songs, [sagra]))
        let s = try XCTUnwrap(p.setlists.first)
        XCTAssertEqual(s.id, sagra.setlist.id)
        XCTAssertEqual(s.songIDs.count, 9)
        XCTAssertEqual(s.songIDs, sagra.setlist.songIDs.filter { id in !t.rejected.contains { $0.song.id == id } })
        XCTAssertEqual(p.shortenedShows.count, 1)
        let short = try XCTUnwrap(p.shortenedShows.first)
        XCTAssertEqual(short.originalCount, 12)
        XCTAssertEqual(short.remainingCount, 9)
        XCTAssertEqual(short.removed, [ImportRemovedSong(position: 5, name: "Highway Star"),
                                       ImportRemovedSong(position: 9, name: "Odd Song"),
                                       ImportRemovedSong(position: 11, name: "Slow One")])
        XCTAssertEqual(short.headline, "Sagra \u{00B7} 9 of 12 songs")
        XCTAssertEqual(short.without, "Without #5 Highway Star and 2 more")
    }

    func testShowWithOnlyRejectedEntersEmpty() throws {
        let bad = [entry("X", [sec(bpm: 640)]), entry("Y", [sec(subdiv: 6)])]
        let all = show("All out", bad)
        let p = plan(manifest(bad, [all]))
        XCTAssertEqual(p.songsToAdd.count, 0)
        XCTAssertEqual(p.setlists.count, 1)
        XCTAssertEqual(p.setlists.first?.songIDs.count, 0)
        let short = try XCTUnwrap(p.shortenedShows.first)
        XCTAssertEqual(short.headline, "All out \u{00B7} no songs")
        XCTAssertEqual(short.without, "Without #1 X, #2 Y")
    }

    /// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.1 a e 2.4) — prima (`…StaysAsToday`) lo show teneva la non scelta e
    /// l'assente, e la fuori misura non scelta non compariva fra le rifiutate.
    func testShowNamingANotChosenOrAbsentSongLosesIt() {
        let good = entry("Good", [sec()])
        let badNotChosen = entry("Bad not chosen", [sec(bpm: 640)])
        let absent = UUID()
        var s = show("Mixed", [good, badNotChosen])
        s.setlist.songIDs.append(absent)
        let m = manifest([good, badNotChosen], [s])
        let p = plan(m, songs: [good.song.id])
        XCTAssertEqual(p.setlists.first?.songIDs ?? [], [good.song.id])
        XCTAssertEqual(p.shortenedShows.map(\.removed), [[ImportRemovedSong(position: 2, name: "Bad not chosen"),
                                                          ImportRemovedSong(position: 3, name: "")]])
        XCTAssertEqual(p.shortenedShows.map(\.without), ["Without #2 Bad not chosen, #3"])
        XCTAssertEqual(p.rejected.map(\.name), ["Bad not chosen"])
        // Uno show non scelto non entra (come oggi).
        XCTAssertEqual(plan(m, shows: []).setlists.count, 0)
    }

    /// ⚠️ CORRETTO A472 (par. 2.1) — prima (`testDuplicatesRenamedOnlyAmongAdmitted`) la gia' presente entrava come copia,
    /// «Good (importato 2026-11-29)», con un id nuovo.
    func testSongsAlreadyOnThePhoneNeverBecomeRenamedCopies() {
        let good = entry("Good", [sec()])
        let bad = entry("Bad", [sec(bpm: 640)])
        var phoneGood = good.song
        phoneGood.name = "Good on the phone"
        let phone = [phoneGood, bad.song]
        let mine = plan(manifest([good, bad], []), phoneSongs: phone)
        XCTAssertEqual(mine.songsToAdd.count, 0)
        XCTAssertEqual(mine.songCounts, ImportCounts(kept: 1))
        XCTAssertEqual(mine.rejected.map(\.name), ["Bad"])
        let backup = plan(manifest([good, bad], []), phoneSongs: phone, replace: [good.song.id, bad.song.id])
        XCTAssertEqual(backup.songsToAdd.count, 1)
        XCTAssertEqual(backup.songsToAdd.first?.id, good.song.id)
        XCTAssertEqual(backup.songsToAdd.first?.name, "Good")
        XCTAssertEqual(backup.songsToAdd.first?.metronomeMode, .adaptive)
        XCTAssertEqual(backup.songsToAdd.first?.countIn, 1)
        XCTAssertEqual(backup.replacingSongIDs, [good.song.id])
        XCTAssertEqual(backup.rejected.map(\.name), ["Bad"])
    }

    func testAudioAndAnalysesOnlyFromAdmitted() {
        let good = entry("Good", [sec()], file: "shared.m4a", audio: "shared.m4a")
        let badSame = entry("Bad same", [sec(bpm: 640)], file: "shared.m4a", audio: "shared.m4a")
        let badOwn = entry("Bad own", [sec(bpm: 640)], file: "own.m4a", audio: "own.m4a")
        let goodOther = entry("Good other", [sec()], file: "other.m4a", audio: "other.m4a")
        let analyses = [BacktrackFile(filename: "shared.m4a"), BacktrackFile(filename: "own.m4a"),
                        BacktrackFile(filename: "other.m4a")]
        let p = plan(manifest([good, badSame, badOwn, goodOther], [], backtracks: analyses))
        XCTAssertEqual(p.audioFilenames, ["shared.m4a", "other.m4a"])
        XCTAssertEqual(p.admittedEntries.map(\.song.name), ["Good", "Good other"])
        XCTAssertEqual(p.incomingBacktracks.map(\.filename), ["shared.m4a", "other.m4a"])
        // Solo la rifiutata col suo file: niente audio, niente analisi.
        let lone = plan(manifest([badOwn], [], backtracks: analyses))
        XCTAssertEqual(lone.audioFilenames, [])
        XCTAssertEqual(lone.incomingBacktracks.map(\.filename), [])
    }

    func testNothingImportedOnlyWithNothingEntered() {
        func nothing(songs: Int = 0, songsReplaced: Int = 0, shows: Int = 0, showsReplaced: Int = 0,
                     settings: Bool = false, audio: Int = 0) -> Bool {
            BackupImportPlan.nothingImported(songsImported: songs, songsReplaced: songsReplaced, setlistsImported: shows,
                                             setlistsReplaced: showsReplaced, settingsImported: settings,
                                             audioFilesImported: audio)
        }
        XCTAssertTrue(nothing())
        XCTAssertFalse(nothing(settings: true))
        XCTAssertFalse(nothing(songs: 1))
        XCTAssertFalse(nothing(shows: 1))
        XCTAssertFalse(nothing(audio: 1))
        // A472 (22/12/2026; mandato A472, par. 2.8 e) — con sole sostituzioni no.
        XCTAssertFalse(nothing(songsReplaced: 1))
        XCTAssertFalse(nothing(showsReplaced: 1))
    }

    func testRejectedSongWithMoreViolations() throws {
        let two = entry("Two Problems", [sec(bpm: 640, bpb: 19)])
        let p = plan(manifest([two], []))
        let r = try XCTUnwrap(p.rejected.first)
        XCTAssertEqual(r.otherViolations, 1)
        XCTAssertEqual(r.line, "BPM 640 \u{00B7} allowed 20\u{2013}500 \u{00B7} +1 more")
    }

    // MARK: - g) I tre file di prova

    private func decoded(_ literal: String) throws -> BackupManifest {
        try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self, from: Data(literal.utf8))
    }

    func testFixtureMisto() throws {
        let m = try decoded(AdmissibilityFixtures.misto)
        XCTAssertEqual(m.songs.count, 17)
        XCTAssertEqual(m.setlists.count, 3)
        XCTAssertFalse(m.hasSettings)
        XCTAssertTrue(m.songs.allSatisfy { $0.audioFilename == nil })
        let p = plan(m)
        XCTAssertEqual(p.songsToAdd.map(\.name), ["Prova 500", "Prova 20", "Prova 499.5",
                                                  "Alba", "Brezza", "Cometa", "Duna", "Eco", "Faro"])
        XCTAssertEqual(p.rejected.map(\.name), ["Highway Star", "Odd Song", "Slow One", "Six", "Swingy", "Zero",
                                                "Huge", "Two Problems"])
        XCTAssertEqual(p.rejected.map(\.line), [
            "BPM 640 \u{00B7} allowed 20\u{2013}500",
            "Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats",
            "BPM 12 \u{00B7} allowed 20\u{2013}500",
            "Subdivision \u{00D7}6 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}4",
            "Swing 90% \u{00B7} allowed 50\u{2013}75%",
            "Repeat \u{00D7}0 \u{00B7} allowed \u{00D7}1\u{2013}\u{00D7}999",
            "BPM not valid \u{00B7} allowed 20\u{2013}500",
            "BPM 640 \u{00B7} allowed 20\u{2013}500 \u{00B7} +1 more",
        ])
        XCTAssertEqual(AdmissibilityText.songsNotImported(p.rejected.count), "8 songs not imported")
        XCTAssertEqual(p.setlists.map(\.name), ["Sagra", "Alte velocita'", "Tutte fuori"])
        XCTAssertEqual(p.setlists.map(\.songIDs.count), [9, 3, 0])
        XCTAssertEqual(p.shortenedShows.map(\.headline), ["Sagra \u{00B7} 9 of 12 songs",
                                                          "Tutte fuori \u{00B7} no songs"])
        XCTAssertEqual(p.shortenedShows.map(\.without), ["Without #5 Highway Star and 2 more",
                                                         "Without #1 Highway Star and 7 more"])
        XCTAssertEqual(p.shortenedShows.first?.removed.map(\.position) ?? [], [5, 9, 11])
        // «Prova 500»: 500 BPM, Subdivision ×4, 64 battute di 4/4, circa 30 secondi.
        let prova500 = try XCTUnwrap(p.songsToAdd.first)
        XCTAssertEqual(prova500.sections.first?.bpm, 500)
        XCTAssertEqual(prova500.sections.first?.subdivisionMultiplier, 4)
        XCTAssertEqual(prova500.estimatedDurationSeconds, 30.72, accuracy: 1e-9)
        XCTAssertEqual(p.audioFilenames, [])
        XCTAssertEqual(p.incomingBacktracks.count, 0)
    }

    func testFixtureNienteEntra() throws {
        let m = try decoded(AdmissibilityFixtures.nienteEntra)
        XCTAssertEqual(m.setlists.count, 0)
        XCTAssertFalse(m.hasSettings)
        let p = plan(m)
        XCTAssertEqual(p.songsToAdd.count, 0)
        XCTAssertEqual(p.rejected.count, 8)
        XCTAssertEqual(p.setlists.count, 0)
        XCTAssertTrue(BackupImportPlan.nothingImported(songsImported: p.songsToAdd.count,
                                                       songsReplaced: p.replacingSongIDs.count,
                                                       setlistsImported: p.setlists.count,
                                                       setlistsReplaced: p.replacingSetlistIDs.count,
                                                       settingsImported: false,
                                                       audioFilesImported: p.audioFilenames.count))
    }

    func testFixturePerLaBuildDiOggi() throws {
        let m = try decoded(AdmissibilityFixtures.perLaBuildDiOggi)
        XCTAssertEqual(m.songs.count, 6)
        // Nessun valore oltre il campo di Int (la build di oggi apre la lista senza chiudersi).
        for e in m.songs {
            for s in e.song.sections {
                XCTAssertLessThan(abs(s.bpm), 9.2e18)
                XCTAssertLessThan(abs(s.swingRatio * 100), 9.2e18)
            }
        }
        let p = plan(m)
        XCTAssertEqual(p.songsToAdd.map(\.name), ["Alba", "Brezza"])
        XCTAssertEqual(p.rejected.map(\.name), ["Highway Star", "Odd Song", "Swingy", "Zero"])
        XCTAssertEqual(p.setlists.map(\.name), ["Vecchio", "Tutte spente"])
        XCTAssertEqual(p.shortenedShows.map(\.headline), ["Vecchio \u{00B7} 2 of 6 songs",
                                                          "Tutte spente \u{00B7} no songs"])
        // Sul telefono (importate con la build di oggi), le stesse canzoni sono non ammesse dove compaiono.
        let catalog = m.songs.map(\.song)
        let vecchio = try XCTUnwrap(m.setlists.first?.setlist)
        let spente = try XCTUnwrap(m.setlists.last?.setlist)
        XCTAssertEqual(ShowResolution.resolve(songIDs: vecchio.songIDs, catalog: catalog).songs.map(\.name),
                       ["Alba", "Brezza"])
        // A456: il campo `isAdmissible` della riga si chiama `plays`.
        XCTAssertEqual(ShowResolution.detailRows(songIDs: vecchio.songIDs, catalog: catalog).map(\.plays),
                       [true, false, true, false, false, false])
        XCTAssertEqual(ShowResolution.detailHeadline(
                           songIDsCount: spente.songIDs.count,
                           playable: ShowResolution.resolve(songIDs: spente.songIDs, catalog: catalog).songs.count,
                           unavailable: ShowResolution.unavailableCount(songIDs: spente.songIDs, catalog: catalog),
                           minutes: { 0 }),
                       "0 playable \u{00B7} 4 unavailable")
    }
}
