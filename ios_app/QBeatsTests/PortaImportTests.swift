import XCTest

// === A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026) — IL BANCO DELLA PORTA DELL'IMPORT (mandato A462, par. 4) ===
// Le regole pure di Models: a) le basi di un backup (BackupBaseRule, BackupBaseFiles); b) le impostazioni di un backup
// (ImportedSettingsRule); c) impostazioni e mappa del pedale che non si leggono (SavedStateRecovery,
// StartupResetNotice, 6.6 nella fila); d) gli accenti (SectionAdmissibility, AdmissibilityText, «Reset accents»);
// e) il file da fuori (ExternalFileDecision, B1, B2, 6.3 fuori fila); f) Inbox (InboxRule); g) il banco di prova di 6.6
// (SavedStateTestBench). Le viste e `QBeatsBackupManager` non sono nel banco (compila solo Models).

/// Un negozio dei salvataggi in memoria, al posto di UserDefaults.
final class PortaTestStore: SavedStateStore {
    var values: [String: Data] = [:]
    func savedData(forKey key: String) -> Data? { values[key] }
    func setSavedData(_ data: Data, forKey key: String) { values[key] = data }
    func removeSavedData(forKey key: String) { values[key] = nil }
}

private func portaUTF8(_ s: String) -> [UInt8] { Array(s.utf8) }

private func portaSection(bpb: UInt32 = 4, accents: [UInt8] = [2, 1, 1, 1], swing: Double = 0.5,
                          name: String = "Verse") -> SongSection {
    SongSection(name: name, bpm: 120, beatsPerBar: bpb, beatUnit: 4, repetitions: 2, notes: "",
                accentPattern: accents, subdivisionMultiplier: 1, swingRatio: swing)
}

// MARK: - a) le basi di un backup (par. 2.1)

final class PortaImportBasiTests: XCTestCase {

    private func entry(_ name: String, file: String?, audio: String?, id: UUID = UUID()) -> BackupSongEntry {
        BackupSongEntry(song: Song(id: id, name: name, sections: [portaSection()], countIn: 0,
                                   backtrackFilename: file),
                        audioFilename: audio)
    }

    private func one(_ audio: String?, file: String?, phone: Set<String> = [],
                     includeAudio: Bool = true) -> BackupBaseDecision {
        BackupBaseRule.decide(entries: [entry("Song", file: file, audio: audio)], includeAudio: includeAudio,
                              phoneBaseNames: phone, replacedBaseNames: [:])[0]
    }

    func testA01SimpleNames() {
        for good in ["base.wav", "Base buona.m4a", "a..b", "...", " spazio.wav", "caff\u{00E8}.mp3"] {
            XCTAssertTrue(BackupBaseRule.isSimpleFilename(good), good)
        }
        for bad in ["", ".", "..", "../songs.json", "a/b.wav", "a\\b.wav", "/base.wav", "cartella/base.wav",
                    "base\u{0000}.wav", "base\n.wav", "base\u{007F}.wav", "base\u{0085}.wav", "\t"] {
            XCTAssertFalse(BackupBaseRule.isSimpleFilename(bad), "«\(bad.debugDescription)»")
        }
    }

    func testA02TheGoodBaseEnters() {
        XCTAssertEqual(one("base.wav", file: "base.wav"), BackupBaseDecision(filename: "base.wav", refusal: nil))
    }

    func testA03NamesThatAreNotSimpleAreRefusedAndTheSongEntersWithoutTheName() {
        for bad in ["", ".", "..", "../songs.json", "a/b.wav", "a\\b.wav", "base\u{0001}.wav"] {
            // Anche quando la canzone porta lo stesso nome: il nome non e' un nome di file semplice.
            let decision = one(bad, file: bad)
            XCTAssertEqual(decision, BackupBaseDecision(filename: nil, refusal: .notASimpleName), bad.debugDescription)
            let song = Song(id: UUID(), name: "Song", sections: [portaSection()], countIn: 0, backtrackFilename: bad)
            let entering = BackupBaseRule.songs([song], decisions: [decision], copied: [])
            XCTAssertNil(entering[0].backtrackFilename, bad.debugDescription)
            XCTAssertEqual(entering[0].id, song.id)
            XCTAssertEqual(entering[0].name, "Song")
        }
    }

    func testA04ANameThatIsNotTheSongsBaseIsRefused() {
        XCTAssertEqual(one("altra.wav", file: "base.wav"), BackupBaseDecision(filename: nil, refusal: .notTheSongsBase))
        XCTAssertEqual(one("base.wav", file: nil), BackupBaseDecision(filename: nil, refusal: .notTheSongsBase))
        // Il nome della voce e quello della canzone devono essere uguali alla lettera.
        XCTAssertEqual(one("Base.wav", file: "base.wav"), BackupBaseDecision(filename: nil, refusal: .notTheSongsBase))
    }

    func testA05TheBaseOfAnotherSongOfThePhoneIsRefused() {
        XCTAssertEqual(one("base.wav", file: "base.wav", phone: ["base.wav"]),
                       BackupBaseDecision(filename: nil, refusal: .baseOfAPhoneSong))
        // Senza distinguere le maiuscole: prudenza.
        XCTAssertEqual(one("base.wav", file: "base.wav", phone: ["BASE.WAV"]),
                       BackupBaseDecision(filename: nil, refusal: .baseOfAPhoneSong))
        XCTAssertEqual(one("base.wav", file: "base.wav", phone: ["altra.wav"]),
                       BackupBaseDecision(filename: "base.wav", refusal: nil))
    }

    func testA06TheSameNameInTwoEntriesOfTheBackupNoneEnters() {
        let entries = [entry("Uno", file: "base.wav", audio: "base.wav"),
                       entry("Due", file: "base.wav", audio: "base.wav"),
                       entry("Tre", file: "altra.wav", audio: "altra.wav")]
        let decisions = BackupBaseRule.decide(entries: entries, includeAudio: true, phoneBaseNames: [],
                                              replacedBaseNames: [:])
        XCTAssertEqual(decisions, [BackupBaseDecision(filename: nil, refusal: .sameNameTwiceInBackup),
                                   BackupBaseDecision(filename: nil, refusal: .sameNameTwiceInBackup),
                                   BackupBaseDecision(filename: "altra.wav", refusal: nil)])
    }

    func testA07NoAudioInTheBackupAndAudioNotRequested() {
        // La voce non porta un audio: la canzone entra senza il nome della base.
        XCTAssertEqual(one(nil, file: "base.wav"), BackupBaseDecision(filename: nil, refusal: .noAudioInBackup))
        XCTAssertEqual(one(nil, file: nil), BackupBaseDecision(filename: nil, refusal: nil))
        // «Include audio» spenta: nessuna base, e nessun nome.
        XCTAssertEqual(one("base.wav", file: "base.wav", includeAudio: false),
                       BackupBaseDecision(filename: nil, refusal: .audioNotRequested))
        XCTAssertEqual(one(nil, file: nil, includeAudio: false), BackupBaseDecision(filename: nil, refusal: nil))
    }

    func testA08TheNameStaysOnlyWhereTheBaseWasCopiedAndSoDoTheAnalyses() {
        let songs = ["a.wav", "b.wav", "c.wav"].map {
            Song(id: UUID(), name: $0, sections: [portaSection()], countIn: 0, backtrackFilename: $0)
        }
        let decisions = [BackupBaseDecision(filename: "a.wav", refusal: nil),
                         BackupBaseDecision(filename: "b.wav", refusal: nil),
                         BackupBaseDecision(filename: nil, refusal: .baseOfAPhoneSong)]
        // La base di «b» non e' stata copiata (file assente, o copia fallita): entra senza nome.
        let entering = BackupBaseRule.songs(songs, decisions: decisions, copied: [0])
        XCTAssertEqual(entering.map(\.backtrackFilename), ["a.wav", nil, nil])
        XCTAssertEqual(entering.map(\.id), songs.map(\.id))
        let analyses = ["a.wav", "b.wav", "c.wav"].map { BacktrackFile(filename: $0) }
        XCTAssertEqual(BackupBaseRule.backtracks(analyses, decisions: decisions, copied: [0]).map(\.filename), ["a.wav"])
        XCTAssertEqual(BackupBaseRule.backtracks(nil, decisions: decisions, copied: [0]).count, 0)
        // Nessuna copiata: nessun nome, nessuna analisi.
        let none = BackupBaseRule.songs(songs, decisions: decisions, copied: [])
        XCTAssertEqual(none.map(\.backtrackFilename), [nil, nil, nil])
        XCTAssertEqual(BackupBaseRule.backtracks(analyses, decisions: decisions, copied: []).count, 0)
    }

    /// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.1 e 2.5) — prima la canzone gia' sul telefono entrava come copia
    /// rinominata, con un id nuovo e senza la base. Ora con «Keep» non entra niente; con «Replace» sostituisce quella del
    /// telefono, e se nomina la stessa base la tiene, senza copiare niente.
    /// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 4.3) — prima: «con «Mine»» e «con «Backup»».
    func testA09ASongAlreadyOnThePhoneNeverBecomesARenamedCopy() {
        let id = UUID()
        let manifest = BackupManifest(exportedAt: Date(timeIntervalSince1970: 0), hasSettings: false,
                                      songs: [entry("Sagra", file: "sagra.wav", audio: "sagra.wav", id: id)],
                                      setlists: [], backtracks: [BacktrackFile(filename: "sagra.wav")])
        let phone = Song(id: id, name: "Sagra vecchia", sections: [portaSection()], countIn: 0,
                         backtrackFilename: "sagra.wav")
        let mine = BackupImportPlan.make(manifest: manifest, songIDs: [id], setlistIDs: [], replaceSongIDs: [],
                                         replaceSetlistIDs: [], phoneSongs: [phone], phoneSetlists: [])
        XCTAssertEqual(mine.songsToAdd.count, 0)
        XCTAssertEqual(mine.songCounts, ImportCounts(kept: 1))
        let plan = BackupImportPlan.make(manifest: manifest, songIDs: [id], setlistIDs: [], replaceSongIDs: [id],
                                         replaceSetlistIDs: [], phoneSongs: [phone], phoneSetlists: [])
        XCTAssertEqual(plan.songsToAdd.map(\.id), [id], "col suo id")
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["Sagra"], "col suo nome")
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: true,
                                              phoneBaseNames: ["sagra.wav"], replacedBaseNames: plan.replacedBaseNames)
        XCTAssertEqual(decisions, [BackupBaseDecision(filename: nil, refusal: nil, keptPhoneBase: "sagra.wav")])
        let entering = BackupBaseRule.songs(plan.songsToAdd, decisions: decisions, copied: [])
        XCTAssertEqual(entering[0].backtrackFilename, "sagra.wav")
        XCTAssertEqual(BackupBaseRule.backtracks(manifest.backtracks, decisions: decisions, copied: []).count, 0)
    }

    // MARK: i file: una copia fallita lascia la base di prima

    private struct CopyFailure: Error {}

    private func makeFolders() throws -> (root: URL, source: URL, bases: URL) {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("qbeats_porta_\(UUID().uuidString)", isDirectory: true)
        let source = root.appendingPathComponent("archivio", isDirectory: true)
        let bases = root.appendingPathComponent("Backtracks", isDirectory: true)
        try FileManager.default.createDirectory(at: source, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: bases, withIntermediateDirectories: true)
        return (root, source, bases)
    }

    private func names(_ folder: URL) -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).sorted()
    }

    func testA10AFailedCopyLeavesThePreviousBase() throws {
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let old = Data("la base di prima".utf8)
        let destination = f.bases.appendingPathComponent("base.wav")
        try old.write(to: destination)
        let source = f.source.appendingPathComponent("base.wav")
        try Data("la base nuova".utf8).write(to: source)

        // La copia fallisce dopo aver scritto un pezzo del temporaneo.
        XCTAssertThrowsError(try BackupBaseFiles.stage(source: source, base: "base.wav", in: f.bases, copy: { _, temporary in
            try Data("pezzo".utf8).write(to: temporary)
            throw CopyFailure()
        }))
        XCTAssertEqual(try Data(contentsOf: destination), old, "la base di prima e' al suo posto")
        XCTAssertEqual(names(f.bases), ["base.wav"], "nessun temporaneo resta")
    }

    func testA11TheStagedBaseTouchesNothingUntilItTakesItsPlace() throws {
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let old = Data("la base di prima".utf8)
        let new = Data("la base nuova".utf8)
        let destination = f.bases.appendingPathComponent("base.wav")
        try old.write(to: destination)
        let source = f.source.appendingPathComponent("base.wav")
        try new.write(to: source)

        // Dopo la copia nel temporaneo la base di prima e' ancora quella.
        let temporary = try BackupBaseFiles.stage(source: source, base: "base.wav", in: f.bases)
        XCTAssertTrue(BackupBaseFiles.isTemporaryName(temporary.lastPathComponent))
        XCTAssertEqual(temporary.deletingLastPathComponent().standardizedFileURL.path,
                       f.bases.standardizedFileURL.path, "il temporaneo sta nella cartella delle basi")
        XCTAssertEqual(try Data(contentsOf: destination), old)
        XCTAssertEqual(try Data(contentsOf: temporary), new)

        // Il passo unico non riesce: i temporanei si tolgono, nessuna base cambia.
        BackupBaseFiles.discard([temporary])
        XCTAssertEqual(try Data(contentsOf: destination), old)
        XCTAssertEqual(names(f.bases), ["base.wav"])

        // Il passo unico riesce: il temporaneo prende il posto del suo file.
        let again = try BackupBaseFiles.stage(source: source, base: "base.wav", in: f.bases)
        try BackupBaseFiles.commit(temporary: again, destination: destination)
        XCTAssertEqual(try Data(contentsOf: destination), new)
        XCTAssertEqual(names(f.bases), ["base.wav"])
    }

    func testA12ANewBaseTakesItsPlaceWhereThereWasNone() throws {
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let new = Data("la base nuova".utf8)
        let source = f.source.appendingPathComponent("nuova.wav")
        try new.write(to: source)
        let destination = f.bases.appendingPathComponent("nuova.wav")
        let temporary = try BackupBaseFiles.stage(source: source, base: "nuova.wav", in: f.bases)
        try BackupBaseFiles.commit(temporary: temporary, destination: destination)
        XCTAssertEqual(try Data(contentsOf: destination), new)
        XCTAssertEqual(names(f.bases), ["nuova.wav"])
    }

    /// A462 SEGUITO-2: prima il temporaneo si toglieva, se al posto c'era un file. Ora resta, e la ripresa lo mette al posto.
    func testA13AFailedSwapLeavesTheFileThereAndTheTemporaryForTheRecovery() throws {
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let old = Data("la base di prima".utf8)
        let destination = f.bases.appendingPathComponent("base.wav")
        try old.write(to: destination)
        let source = f.source.appendingPathComponent("base.wav")
        let new = Data("la base nuova".utf8)
        try new.write(to: source)
        let temporary = try BackupBaseFiles.stage(source: source, base: "base.wav", in: f.bases)
        XCTAssertThrowsError(try BackupBaseFiles.commit(temporary: temporary, destination: destination,
                                                        replace: { _, _ in throw CopyFailure() }))
        XCTAssertEqual(try Data(contentsOf: destination), old)
        XCTAssertEqual(names(f.bases), [temporary.lastPathComponent, "base.wav"])
        let report = BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"])
        XCTAssertEqual(report.placed, [BackupBaseFiles.RecoveryPlaced(filename: "base.wav", bytes: Int64(new.count))])
        XCTAssertEqual(try Data(contentsOf: destination), new)
        XCTAssertEqual(names(f.bases), ["base.wav"])
    }

    /// Un temporaneo della forma delle build #967 e #968: non dice a quale base e' destinato.
    private func oldTemporaryName() -> String { ".\(UUID().uuidString).import.tmp" }

    func testA14TemporariesNoSongNamesAreRemovedAndNothingElse() throws {
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        try Data("x".utf8).write(to: f.bases.appendingPathComponent("base.wav"))
        // Uno per forma. Quello di prima si toglie sempre: il suo nome non dice quale base e'.
        try Data("x".utf8).write(to: f.bases.appendingPathComponent(oldTemporaryName()))
        try Data("x".utf8).write(to: f.bases.appendingPathComponent(BackupBaseFiles.temporaryName(for: "altra.wav")))
        try Data("x".utf8).write(to: f.bases.appendingPathComponent(".nascosto"))
        try Data("x".utf8).write(to: f.bases.appendingPathComponent("canzone.import.tmp"))
        let report = BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"])
        XCTAssertEqual(report, BackupBaseFiles.RecoveryReport(temporaries: 2, placed: [], removed: 2, failures: []))
        XCTAssertEqual(names(f.bases), [".nascosto", "base.wav", "canzone.import.tmp"])
        XCTAssertFalse(BackupBaseFiles.isTemporaryName("base.wav"))
        XCTAssertFalse(BackupBaseFiles.isTemporaryName("canzone.import.tmp"))
        XCTAssertFalse(BackupBaseFiles.isTemporaryName(".nascosto"))
    }

    func testA15ABaseNamedLikeATemporaryIsRefusedAndOtherHiddenFilesAreNotTemporaries() throws {
        // Solo le due forme esatte sono un temporaneo: «.<UUID>.<base>.import.tmp» e, di prima, «.<UUID>.import.tmp».
        let temporary = BackupBaseFiles.temporaryName(for: "base.wav")
        XCTAssertTrue(BackupBaseFiles.isTemporaryName(temporary))
        XCTAssertEqual(BackupBaseFiles.temporaryKind(temporary), .destined(base: "base.wav"))
        XCTAssertEqual(BackupBaseFiles.temporaryKind(oldTemporaryName()), .withoutBase)
        XCTAssertTrue(BackupBaseFiles.isTemporaryName(".0E4F4B9A-7C1D-4E1B-9B0A-3C5D6E7F8A90.import.tmp"))
        XCTAssertFalse(BackupBaseFiles.isTemporaryName(".x.import.tmp"))
        XCTAssertFalse(BackupBaseFiles.isTemporaryName(".import.tmp"))
        XCTAssertFalse(BackupBaseFiles.isTemporaryName("0E4F4B9A-7C1D-4E1B-9B0A-3C5D6E7F8A90.import.tmp"))
        // I nomi che imitano la forma nuova: senza base, con una base che non e' un nome semplice, con un identificativo
        // corto o senza il punto dopo, con un'altra coda, senza il punto davanti.
        let id = "0E4F4B9A-7C1D-4E1B-9B0A-3C5D6E7F8A90"
        for fake in [".\(id)..import.tmp", ".\(id)...import.tmp", ".\(id)....import.tmp",
                     ".\(id.dropLast()).base.wav.import.tmp", ".\(id)base.wav.import.tmp", ".\(id).base.wav.tmp",
                     "\(id).base.wav.import.tmp"] {
            XCTAssertFalse(BackupBaseFiles.isTemporaryName(fake), fake)
        }
        // Il nome della base si rilegge intero, punti e coda compresi.
        for base in ["base.wav", "a.b.c", ".nascosta.wav", "caff\u{00E8} 1.mp3", "x.import.tmp"] {
            XCTAssertEqual(BackupBaseFiles.temporaryKind(BackupBaseFiles.temporaryName(for: base)), .destined(base: base), base)
        }
        // Una base con la forma di un temporaneo, nuova o di prima, non entra: la ripresa la toglierebbe.
        for name in [temporary, oldTemporaryName()] {
            XCTAssertTrue(BackupBaseRule.isSimpleFilename(name))
            XCTAssertEqual(one(name, file: name), BackupBaseDecision(filename: nil, refusal: .temporaryName))
        }
        // Una base nascosta che finisce con la stessa coda entra, e la ripresa non la tocca.
        XCTAssertEqual(one(".x.import.tmp", file: ".x.import.tmp"),
                       BackupBaseDecision(filename: ".x.import.tmp", refusal: nil))
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        try Data("x".utf8).write(to: f.bases.appendingPathComponent(".x.import.tmp"))
        try Data("x".utf8).write(to: f.bases.appendingPathComponent(temporary))
        XCTAssertEqual(BackupBaseFiles.recover(in: f.bases, songBaseNames: []).removed, 1)
        XCTAssertEqual(names(f.bases), [".x.import.tmp"])
    }

    // MARK: la ripresa (A462 SEGUITO-2, 14/12/2026)

    /// La cartella delle basi com'e' dopo che l'app si e' chiusa fra il passo unico e lo scambio.
    private func interrupted(base: String, bytes: Data) throws -> (root: URL, bases: URL) {
        let f = try makeFolders()
        let source = f.source.appendingPathComponent("sorgente")
        try bytes.write(to: source)
        _ = try BackupBaseFiles.stage(source: source, base: base, in: f.bases)
        return (f.root, f.bases)
    }

    func testA16AnInterruptedImportPutsTheBaseInItsPlace() throws {
        let new = Data("la base nuova".utf8)
        let f = try interrupted(base: "base.wav", bytes: new)
        defer { try? FileManager.default.removeItem(at: f.root) }
        let report = BackupBaseFiles.recover(in: f.bases, songBaseNames: ["altra.wav", "base.wav"])
        XCTAssertEqual(report, BackupBaseFiles.RecoveryReport(
            temporaries: 1, placed: [BackupBaseFiles.RecoveryPlaced(filename: "base.wav", bytes: Int64(new.count))],
            removed: 0, failures: []))
        XCTAssertEqual(names(f.bases), ["base.wav"])
        XCTAssertEqual(try Data(contentsOf: f.bases.appendingPathComponent("base.wav")), new)
        // Una seconda ripresa non trova niente.
        XCTAssertEqual(BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"]), BackupBaseFiles.RecoveryReport())
        XCTAssertEqual(names(f.bases), ["base.wav"])
    }

    func testA17TheRecoveryReplacesAnOrphanWithTheSameName() throws {
        let new = Data("la base nuova".utf8)
        let f = try interrupted(base: "base.wav", bytes: new)
        defer { try? FileManager.default.removeItem(at: f.root) }
        try Data("un orfano".utf8).write(to: f.bases.appendingPathComponent("base.wav"))
        XCTAssertEqual(BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"]).placed.count, 1)
        XCTAssertEqual(names(f.bases), ["base.wav"])
        XCTAssertEqual(try Data(contentsOf: f.bases.appendingPathComponent("base.wav")), new)
    }

    func testA18WithoutTheSongTheTemporaryIsRemovedAndTheOrphanStays() throws {
        let f = try interrupted(base: "base.wav", bytes: Data("la base nuova".utf8))
        defer { try? FileManager.default.removeItem(at: f.root) }
        let orphan = Data("un orfano".utf8)
        try orphan.write(to: f.bases.appendingPathComponent("base.wav"))
        XCTAssertEqual(BackupBaseFiles.recover(in: f.bases, songBaseNames: ["altra.wav"]),
                       BackupBaseFiles.RecoveryReport(temporaries: 1, placed: [], removed: 1, failures: []))
        XCTAssertEqual(names(f.bases), ["base.wav"])
        XCTAssertEqual(try Data(contentsOf: f.bases.appendingPathComponent("base.wav")), orphan)
    }

    func testA19TheRecoveryComparesNamesLikeTheRuleAndWritesTheNameOfTheSong() throws {
        let f = try interrupted(base: "BASE.wav", bytes: Data("x".utf8))
        defer { try? FileManager.default.removeItem(at: f.root) }
        XCTAssertEqual(BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"]).placed.map(\.filename), ["base.wav"])
        XCTAssertEqual(names(f.bases), ["base.wav"])
        // Con due canzoni che lo scrivono in modo diverso vince il nome uguale alla lettera.
        XCTAssertEqual(BackupBaseFiles.recoveryAction(for: BackupBaseFiles.temporaryName(for: "base.wav"),
                                                      songBaseNames: ["BASE.wav", "base.wav"]), .takePlace(of: "base.wav"))
    }

    func testA20AFailedRecoveryKeepsTheTemporaryForTheNextOne() throws {
        let new = Data("la base nuova".utf8)
        let f = try interrupted(base: "base.wav", bytes: new)
        defer { try? FileManager.default.removeItem(at: f.root) }
        let before = names(f.bases)
        let failed = BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"],
                                             replace: { _, _ in throw NSError(domain: "prova", code: 7) })
        XCTAssertEqual(failed.temporaries, 1)
        XCTAssertEqual(failed.placed, [])
        XCTAssertEqual(names(f.bases), before)
        XCTAssertEqual(BackupBaseFiles.recoveryLogLines(failed, place: .importing), [
            "[Q-BEATS][BASI] ripresa dove:import temporanei:1 al-posto:0 tolti:0 non-riusciti:1",
            "[Q-BEATS][BASI] ripresa non riuscita file:base.wav motivo:scambio-fallito errore:prova 7",
        ])
        let next = BackupBaseFiles.recover(in: f.bases, songBaseNames: ["base.wav"])
        XCTAssertEqual(BackupBaseFiles.recoveryLogLines(next, place: .launch), [
            "[Q-BEATS][BASI] ripresa dove:avvio temporanei:1 al-posto:1 tolti:0 non-riusciti:0",
            "[Q-BEATS][BASI] ripresa base al posto file:base.wav byte:\(new.count)",
        ])
        XCTAssertEqual(try Data(contentsOf: f.bases.appendingPathComponent("base.wav")), new)
    }

    func testA21WithNothingToRecoverThereIsStillOneLogLine() throws {
        let f = try makeFolders()
        defer { try? FileManager.default.removeItem(at: f.root) }
        let expected = ["[Q-BEATS][BASI] ripresa dove:avvio temporanei:0 al-posto:0 tolti:0 non-riusciti:0"]
        for folder in [f.bases, f.root.appendingPathComponent("assente")] {
            let report = BackupBaseFiles.recover(in: folder, songBaseNames: ["base.wav"])
            XCTAssertEqual(BackupBaseFiles.recoveryLogLines(report, place: .launch), expected)
        }
    }

    func testA22ANameTooLongForItsTemporaryIsRefused() throws {
        // Il punto, l'identificativo, il punto e la coda prendono 49 byte dei 255.
        let longest = String(repeating: "a", count: 202) + ".wav"
        XCTAssertEqual(BackupBaseFiles.temporaryName(for: longest).utf8.count, BackupBaseFiles.maximumNameBytes)
        XCTAssertEqual(one(longest, file: longest), BackupBaseDecision(filename: longest, refusal: nil))
        XCTAssertEqual(one("a" + longest, file: "a" + longest), BackupBaseDecision(filename: nil, refusal: .nameTooLong))
        // Si contano i byte, non le lettere, nella forma piu' lunga: una «e» accentata scomposta ne prende 3.
        let accented = String(repeating: "\u{00E8}", count: 70)
        XCTAssertEqual(one(accented, file: accented), BackupBaseDecision(filename: nil, refusal: .nameTooLong))
        XCTAssertEqual(BackupBaseRefusal.nameTooLong.rawValue, "nome-troppo-lungo")
        // Il nome piu' lungo che entra si scrive davvero, e la ripresa lo mette al posto.
        let f = try interrupted(base: longest, bytes: Data("x".utf8))
        defer { try? FileManager.default.removeItem(at: f.root) }
        XCTAssertEqual(BackupBaseFiles.recover(in: f.bases, songBaseNames: [longest]).placed.count, 1)
        XCTAssertEqual(names(f.bases), [longest])
    }
}

// MARK: - b) le impostazioni di un backup (par. 2.3)

final class PortaImportImpostazioniTests: XCTestCase {

    private let volumes: [ImportedSettingsField] = [.accentVolume, .beatVolume, .subdivVolume,
                                                    .ch1Volume, .ch2Volume, .ch3Volume, .ch4Volume]

    /// Le impostazioni «di oggi» della prova: valori diversi da quelli di fabbrica e da quelli dei file.
    private func current() -> AppSettings {
        var s = AppSettings()
        s.accentVolume = 0.91; s.beatVolume = 0.72; s.subdivVolume = 0.33
        s.clickMuted = true
        s.ch1Volume = 0.25; s.ch2Volume = 0.5; s.ch3Volume = 0.75; s.ch4Volume = 0.125
        s.showDNDReminder = false
        s.linkMode = .direttore
        return s
    }

    private func value(_ field: ImportedSettingsField, of s: AppSettings) -> Double {
        switch field {
        case .accentVolume: return s.accentVolume
        case .beatVolume: return s.beatVolume
        case .subdivVolume: return s.subdivVolume
        case .ch1Volume: return Double(s.ch1Volume)
        case .ch2Volume: return Double(s.ch2Volume)
        case .ch3Volume: return Double(s.ch3Volume)
        case .ch4Volume: return Double(s.ch4Volume)
        case .clickMuted: return s.clickMuted ? 1 : 0
        case .showDNDReminder: return s.showDNDReminder ? 1 : 0
        }
    }

    private func all(_ s: AppSettings) -> [Double] {
        ImportedSettingsField.allCases.map { value($0, of: s) }
    }

    private func merge(_ json: String) -> ImportedSettingsOutcome {
        ImportedSettingsRule.merge(Data(json.utf8), into: current())
    }

    func testB01EveryVolumeInsideAndOnTheBoundsEnters() {
        for field in volumes {
            for (text, expected) in [("0", 0.0), ("1", 1.0), ("0.5", 0.5), ("0.0", 0.0), ("1.0", 1.0)] {
                let outcome = merge("{\"\(field.rawValue)\": \(text)}")
                XCTAssertEqual(outcome.applied, [field], "\(field) \(text)")
                XCTAssertEqual(outcome.skipped, [], "\(field) \(text)")
                XCTAssertEqual(value(field, of: outcome.settings), expected, accuracy: 1e-9, "\(field) \(text)")
                XCTAssertEqual(outcome.line, .imported)
                // Gli altri campi restano quelli di oggi.
                for other in ImportedSettingsField.allCases where other != field {
                    XCTAssertEqual(value(other, of: outcome.settings), value(other, of: current()), accuracy: 1e-9)
                }
                XCTAssertEqual(outcome.settings.linkMode, .direttore, "il ruolo non si tocca")
            }
        }
    }

    func testB02EveryVolumeOutsideIsSkipped() {
        for field in volumes {
            for text in ["-0.1", "1.1", "3.0", "1e300", "-1e300", "\"0.5\"", "null", "true", "[0.5]"] {
                let outcome = merge("{\"\(field.rawValue)\": \(text)}")
                XCTAssertEqual(outcome.applied, [], "\(field) \(text)")
                XCTAssertEqual(outcome.skipped, [field], "\(field) \(text)")
                XCTAssertEqual(all(outcome.settings), all(current()), "\(field) \(text): niente cambia")
                XCTAssertFalse(outcome.imported)
                XCTAssertEqual(outcome.line, .notImported)
            }
        }
        XCTAssertTrue(ImportedSettingsRule.isValidVolume(0))
        XCTAssertTrue(ImportedSettingsRule.isValidVolume(1))
        XCTAssertFalse(ImportedSettingsRule.isValidVolume(-0.0000001))
        XCTAssertFalse(ImportedSettingsRule.isValidVolume(1.0000001))
        XCTAssertFalse(ImportedSettingsRule.isValidVolume(.infinity))
        XCTAssertFalse(ImportedSettingsRule.isValidVolume(.nan))
    }

    func testB03TheTwoFlagsAreAlwaysValidWhenTheyAreFlags() {
        var outcome = merge("{\"clickMuted\": false, \"showDNDReminder\": true}")
        XCTAssertEqual(outcome.applied, [.clickMuted, .showDNDReminder])
        XCTAssertFalse(outcome.settings.clickMuted)
        XCTAssertTrue(outcome.settings.showDNDReminder)
        outcome = merge("{\"clickMuted\": true, \"showDNDReminder\": false}")
        XCTAssertEqual(outcome.applied, [.clickMuted, .showDNDReminder])
        XCTAssertTrue(outcome.settings.clickMuted)
        XCTAssertFalse(outcome.settings.showDNDReminder)
        // Un campo che c'e' e non e' vero o falso si salta.
        outcome = merge("{\"clickMuted\": \"si\", \"showDNDReminder\": 0.5}")
        XCTAssertEqual(outcome.applied, [])
        XCTAssertEqual(outcome.skipped, [.clickMuted, .showDNDReminder])
        XCTAssertEqual(all(outcome.settings), all(current()))
    }

    func testB04AMissingFieldIsNotInvalidItStaysAsToday() {
        let outcome = merge("{\"beatVolume\": 0.3, \"pippo\": 12, \"linkMode\": \"follower\"}")
        XCTAssertEqual(outcome.applied, [.beatVolume])
        XCTAssertEqual(outcome.skipped, [])
        XCTAssertFalse(outcome.unreadable)
        XCTAssertEqual(outcome.line, .imported)
        XCTAssertEqual(outcome.settings.beatVolume, 0.3, accuracy: 1e-9)
        XCTAssertEqual(outcome.settings.accentVolume, 0.91, accuracy: 1e-9)
        XCTAssertEqual(outcome.settings.linkMode, .direttore)
        // Un file senza nessun campo: niente e' valido.
        let empty = merge("{}")
        XCTAssertEqual(empty.applied, [])
        XCTAssertEqual(empty.skipped, [])
        XCTAssertFalse(empty.unreadable)
        XCTAssertEqual(empty.line, .notImported)
        XCTAssertEqual(all(empty.settings), all(current()))
    }

    func testB05AFileThatCannotBeReadImportsNothing() {
        for bad in ["non json", "", "[1, 2, 3]", "12", "\"testo\"", "{ rotto"] {
            let outcome = merge(bad)
            XCTAssertTrue(outcome.unreadable, bad)
            XCTAssertEqual(outcome.applied, [], bad)
            XCTAssertEqual(outcome.skipped, [], bad)
            XCTAssertFalse(outcome.imported, bad)
            XCTAssertEqual(outcome.line, .notImported, bad)
            XCTAssertEqual(all(outcome.settings), all(current()), bad)
        }
    }

    func testB06TheSkippedCountAndTheThreeFormsOfTheLine() {
        // Tutti validi.
        let allValid = merge("""
        {"accentVolume":1.0,"beatVolume":0.8,"subdivVolume":0.4,"clickMuted":false,
         "ch1Volume":1.0,"ch2Volume":1.0,"ch3Volume":0.0,"ch4Volume":0.0,"showDNDReminder":true}
        """)
        XCTAssertEqual(allValid.applied, ImportedSettingsField.allCases)
        XCTAssertEqual(allValid.skipped, [])
        XCTAssertEqual(allValid.line, .imported)
        // Il file di prova di A462: i valori di fabbrica con beatVolume 3.0.
        let prova = merge("""
        {"accentVolume":1.0,"beatVolume":3.0,"subdivVolume":0.4,"clickMuted":false,
         "ch1Volume":1.0,"ch2Volume":1.0,"ch3Volume":0.0,"ch4Volume":0.0,"showDNDReminder":true}
        """)
        XCTAssertEqual(prova.skipped, [.beatVolume])
        XCTAssertEqual(prova.applied.count, 8)
        XCTAssertEqual(prova.line, .importedWithSkipped(1))
        XCTAssertEqual(prova.settings.beatVolume, 0.72, accuracy: 1e-9, "il campo saltato resta quello di oggi")
        XCTAssertEqual(prova.settings.accentVolume, 1.0, accuracy: 1e-9)
        XCTAssertFalse(prova.settings.clickMuted)
        XCTAssertTrue(prova.settings.showDNDReminder)
        // Due saltati.
        let two = merge("{\"accentVolume\": 2, \"beatVolume\": -1, \"subdivVolume\": 0.1}")
        XCTAssertEqual(two.skipped, [.accentVolume, .beatVolume])
        XCTAssertEqual(two.line, .importedWithSkipped(2))
        // I testi, a byte (CD006 _3, 6.5; il punto in mezzo e' U+00B7).
        XCTAssertEqual(portaUTF8(ImportedSettingsLine.imported.text), portaUTF8("Settings imported"))
        XCTAssertEqual(portaUTF8(ImportedSettingsLine.importedWithSkipped(2).text),
                       portaUTF8("Settings imported \u{00B7} 2 not valid, skipped"))
        XCTAssertEqual(portaUTF8(ImportedSettingsLine.importedWithSkipped(1).text),
                       portaUTF8("Settings imported \u{00B7} 1 not valid, skipped"))
        XCTAssertEqual(portaUTF8(ImportedSettingsLine.notImported.text),
                       portaUTF8("Settings not imported: not valid"))
        // Ambra solo se qualcosa e' saltato.
        XCTAssertFalse(ImportedSettingsLine.imported.isAmber)
        XCTAssertTrue(ImportedSettingsLine.importedWithSkipped(1).isAmber)
        XCTAssertTrue(ImportedSettingsLine.notImported.isAmber)
    }

    func testB07TheCheckWritesNothingSoARefusedImportAppliesNothing() {
        // Il controllo rende le impostazioni da assegnare e basta: non salva e non tocca quelle di oggi. Chi le assegna
        // al motore e' `QBeatsBackupManager.importSelected`, dopo il passo unico (letto, non nel banco).
        let before = UserDefaults.standard.data(forKey: SavedStateRecovery.settingsKey)
        let today = current()
        let outcome = ImportedSettingsRule.merge(Data("{\"beatVolume\": 0.3}".utf8), into: today)
        XCTAssertEqual(UserDefaults.standard.data(forKey: SavedStateRecovery.settingsKey), before)
        XCTAssertEqual(today.beatVolume, 0.72, accuracy: 1e-9)
        XCTAssertEqual(outcome.settings.beatVolume, 0.3, accuracy: 1e-9)
        XCTAssertTrue(outcome.logLine.contains("entrati:1"))
        XCTAssertTrue(outcome.logLine.contains("beatVolume=0.3"))
        XCTAssertTrue(outcome.logLine.contains("saltati:0"))
    }
}

// MARK: - c) impostazioni e mappa del pedale che non si leggono (par. 2.4)

final class PortaImportSalvataggiTests: XCTestCase {

    private let date = Date(timeIntervalSince1970: 1_797_156_900)   // 2026-12-13 10:15:00 di Greenwich
    private let stamp = "20261213-101500Z"
    private let garbage = Data("{ rotto".utf8)

    func testC01SettingsWithOneFieldMoreAndOneLessAreRead() throws {
        let json = "{\"accentVolume\":0.5,\"clickMuted\":true,\"campoNuovo\":7,\"linkMode\":\"direttore\"}"
        let s = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
        XCTAssertEqual(s.accentVolume, 0.5, accuracy: 1e-9)
        XCTAssertTrue(s.clickMuted)
        // I campi che mancano: di fabbrica.
        let factory = AppSettings()
        XCTAssertEqual(s.beatVolume, factory.beatVolume, accuracy: 1e-9)
        XCTAssertEqual(s.subdivVolume, factory.subdivVolume, accuracy: 1e-9)
        XCTAssertEqual(s.ch1Volume, factory.ch1Volume)
        XCTAssertEqual(s.ch3Volume, factory.ch3Volume)
        XCTAssertEqual(s.showDNDReminder, factory.showDNDReminder)
        XCTAssertEqual(s.linkMode, .standalone, "il ruolo non si legge (A411)")
        // Anche un salvataggio vuoto si legge: tutto di fabbrica.
        let empty = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        XCTAssertEqual(empty.beatVolume, factory.beatVolume, accuracy: 1e-9)
        // E la lettura le dice lette, non illeggibili.
        if case .read = SavedStateRecovery.readSettings(Data(json.utf8)) {} else { XCTFail("deve leggersi") }
    }

    func testC02ASaveOfTodayStillReadsTheSame() throws {
        var s = AppSettings()
        s.accentVolume = 0.11; s.beatVolume = 0.22; s.subdivVolume = 0.33; s.clickMuted = true
        s.ch1Volume = 0.44; s.ch2Volume = 0.55; s.ch3Volume = 0.66; s.ch4Volume = 0.77; s.showDNDReminder = false
        let back = try JSONDecoder().decode(AppSettings.self, from: try JSONEncoder().encode(s))
        XCTAssertEqual(back.accentVolume, 0.11, accuracy: 1e-9)
        XCTAssertEqual(back.beatVolume, 0.22, accuracy: 1e-9)
        XCTAssertEqual(back.subdivVolume, 0.33, accuracy: 1e-9)
        XCTAssertTrue(back.clickMuted)
        XCTAssertEqual(back.ch1Volume, 0.44, accuracy: 1e-6)
        XCTAssertEqual(back.ch2Volume, 0.55, accuracy: 1e-6)
        XCTAssertEqual(back.ch3Volume, 0.66, accuracy: 1e-6)
        XCTAssertEqual(back.ch4Volume, 0.77, accuracy: 1e-6)
        XCTAssertFalse(back.showDNDReminder)
    }

    func testC03WhatCannotBeReadAtAll() {
        for bad in ["non json", "", "[1]", "{\"accentVolume\":\"forte\"}", "{\"clickMuted\":3}"] {
            if case .unreadable(let data) = SavedStateRecovery.readSettings(Data(bad.utf8)) {
                XCTAssertEqual(data, Data(bad.utf8))
            } else {
                XCTFail("«\(bad)» non deve leggersi")
            }
        }
        if case .absent = SavedStateRecovery.readSettings(nil) {} else { XCTFail("nil e' assente") }
    }

    func testC04UnreadableSettingsAreSetAsideNotOverwrittenAndRemembered() {
        let store = PortaTestStore()
        store.values[SavedStateRecovery.settingsKey] = garbage
        let notice = StartupResetNotice()
        let loaded = SavedStateRecovery.loadSettings(from: store, at: date, notice: notice)
        // Valgono i valori di fabbrica.
        XCTAssertEqual(loaded.beatVolume, AppSettings().beatVolume, accuracy: 1e-9)
        // I byte sono da parte, sotto un'altra chiave con la data; la chiave di partenza non c'e' piu'.
        let aside = SavedStateRecovery.settingsKey + ".illeggibile." + stamp
        XCTAssertEqual(store.values[aside], garbage)
        XCTAssertNil(store.values[SavedStateRecovery.settingsKey])
        XCTAssertEqual(store.values.count, 1)
        // Il ricordo per 6.6, una volta sola, e la riga di registro.
        let reset = notice.takeReset()
        XCTAssertTrue(reset.settings)
        XCTAssertFalse(reset.pedal)
        let again = notice.takeReset()
        XCTAssertFalse(again.settings)
        XCTAssertFalse(again.pedal)
        let lines = notice.takeLogLines()
        XCTAssertEqual(lines.count, 1)
        XCTAssertTrue(lines[0].contains("impostazioni illeggibili byte:7"))
        XCTAssertTrue(lines[0].contains(aside))
        XCTAssertEqual(notice.takeLogLines(), [])
        // Al prossimo avvio la chiave non c'e': di fabbrica, senza avviso.
        let second = StartupResetNotice()
        _ = SavedStateRecovery.loadSettings(from: store, at: date, notice: second)
        XCTAssertFalse(second.takeReset().settings)
        XCTAssertEqual(store.values[aside], garbage)
    }

    func testC05AbsentAndReadableSettingsGiveNoNotice() throws {
        let notice = StartupResetNotice()
        let store = PortaTestStore()
        _ = SavedStateRecovery.loadSettings(from: store, at: date, notice: notice)
        XCTAssertEqual(store.values.count, 0)
        var s = AppSettings()
        s.beatVolume = 0.31
        let bytes = try JSONEncoder().encode(s)
        store.values[SavedStateRecovery.settingsKey] = bytes
        let loaded = SavedStateRecovery.loadSettings(from: store, at: date, notice: notice)
        XCTAssertEqual(loaded.beatVolume, 0.31, accuracy: 1e-9)
        XCTAssertEqual(store.values[SavedStateRecovery.settingsKey], bytes, "un salvataggio che si legge non si tocca")
        XCTAssertEqual(store.values.count, 1)
        XCTAssertFalse(notice.takeReset().settings)
        XCTAssertEqual(notice.takeLogLines(), [])
    }

    func testC06ThePedalMapIsReadEntryByEntry() {
        let json = """
        {"Play/Pause":{"channel":0,"type":"cc","number":64},
         "Stop":{"channel":"uno","type":"cc","number":65},
         "Pippo":{"channel":1,"type":"note","number":60},
         "Next Song":{"channel":2,"type":"note","number":61},
         "Tap Tempo":{"channel":1,"type":"altro","number":9}}
        """
        guard case .read(let map) = SavedStateRecovery.readPedalMap(Data(json.utf8)) else {
            return XCTFail("la mappa deve leggersi")
        }
        XCTAssertEqual(map.table, [.playPause: MIDILearnMapping(channel: 0, type: .cc, number: 64),
                                   .nextSong: MIDILearnMapping(channel: 2, type: .note, number: 61)])
        XCTAssertEqual(map.skipped, ["Pippo", "Stop", "Tap Tempo"])

        // All'avvio: le voci buone restano, niente si mette da parte, nessun avviso; una riga di registro.
        let store = PortaTestStore()
        store.values[SavedStateRecovery.pedalKey] = Data(json.utf8)
        let notice = StartupResetNotice()
        let table = SavedStateRecovery.loadPedalMap(from: store, at: date, notice: notice)
        XCTAssertEqual(table.count, 2)
        XCTAssertEqual(store.values.count, 1)
        XCTAssertEqual(store.values[SavedStateRecovery.pedalKey], Data(json.utf8))
        XCTAssertFalse(notice.takeReset().pedal)
        let lines = notice.takeLogLines()
        XCTAssertEqual(lines.count, 1)
        XCTAssertTrue(lines[0].contains("voci saltate:3"))
    }

    func testC07AnUnreadablePedalMapIsSetAsideAndRemembered() {
        for bad in ["non json", "[1, 2]", "12"] {
            let store = PortaTestStore()
            store.values[SavedStateRecovery.pedalKey] = Data(bad.utf8)
            let notice = StartupResetNotice()
            let table = SavedStateRecovery.loadPedalMap(from: store, at: date, notice: notice)
            XCTAssertEqual(table.count, 0, bad)
            XCTAssertEqual(store.values[SavedStateRecovery.pedalKey + ".illeggibile." + stamp], Data(bad.utf8), bad)
            XCTAssertNil(store.values[SavedStateRecovery.pedalKey], bad)
            let reset = notice.takeReset()
            XCTAssertTrue(reset.pedal, bad)
            XCTAssertFalse(reset.settings, bad)
        }
        // Una mappa vuota si legge: nessun avviso.
        if case .read(let map) = SavedStateRecovery.readPedalMap(Data("{}".utf8)) {
            XCTAssertEqual(map.table.count, 0)
            XCTAssertEqual(map.skipped, [])
        } else {
            XCTFail("una mappa vuota si legge")
        }
        if case .absent = SavedStateRecovery.readPedalMap(nil) {} else { XCTFail("nil e' assente") }
    }

    func testC08WhatIsAlreadyAsideIsNeverOverwritten() {
        let store = PortaTestStore()
        let first = Data("primo".utf8)
        let second = Data("secondo".utf8)
        let key = SavedStateRecovery.settingsKey
        XCTAssertEqual(SavedStateRecovery.setAside(first, key: key, in: store, at: date),
                       key + ".illeggibile." + stamp)
        // Nello stesso secondo, altri byte: un'altra chiave.
        XCTAssertEqual(SavedStateRecovery.setAside(second, key: key, in: store, at: date),
                       key + ".illeggibile." + stamp + "-2")
        XCTAssertEqual(store.values[key + ".illeggibile." + stamp], first)
        XCTAssertEqual(store.values[key + ".illeggibile." + stamp + "-2"], second)
        // Gli stessi byte, la stessa chiave.
        XCTAssertEqual(SavedStateRecovery.setAside(first, key: key, in: store, at: date),
                       key + ".illeggibile." + stamp)
        XCTAssertEqual(store.values.count, 2)
        XCTAssertEqual(SavedStateRecovery.asideStamp(date), stamp)
    }

    func testC09TheThreeVariantsOf66() {
        XCTAssertNil(CatalogAlertChoice.forStartupReset(settings: false, pedal: false))
        XCTAssertEqual(CatalogAlertChoice.forStartupReset(settings: true, pedal: false), .settingsReset)
        XCTAssertEqual(CatalogAlertChoice.forStartupReset(settings: false, pedal: true), .pedalReset)
        XCTAssertEqual(CatalogAlertChoice.forStartupReset(settings: true, pedal: true), .settingsAndPedalReset)
        let ok = [AlertCardButton(title: "OK", role: .safe)]
        XCTAssertEqual(CatalogAlertKind.settingsReset.card,
                       AlertCardContent(icon: .attention, title: "Settings reset",
                                        message: "Your settings couldn't be read. Defaults are back.", buttons: ok))
        XCTAssertEqual(CatalogAlertKind.pedalReset.card,
                       AlertCardContent(icon: .attention, title: "Pedal reset",
                                        message: "Your pedal setup couldn't be read.", buttons: ok))
        XCTAssertEqual(CatalogAlertKind.settingsAndPedalReset.card,
                       AlertCardContent(icon: .attention, title: "Settings and pedal reset",
                                        message: "They couldn't be read. Defaults are back.", buttons: ok))
        for kind in [CatalogAlertKind.settingsReset, .pedalReset, .settingsAndPedalReset] {
            XCTAssertFalse(kind.isImmediate, "6.6 sta nella fila")
            XCTAssertEqual(kind.actions, [.ok])
        }
        // A byte: l'apostrofo e' quello diritto, U+0027.
        XCTAssertEqual(portaUTF8(CatalogText.settingsResetMessage),
                       portaUTF8("Your settings couldn\u{0027}t be read. Defaults are back."))
        XCTAssertEqual(portaUTF8(CatalogText.pedalResetMessage),
                       portaUTF8("Your pedal setup couldn\u{0027}t be read."))
        XCTAssertEqual(portaUTF8(CatalogText.settingsAndPedalResetMessage),
                       portaUTF8("They couldn\u{0027}t be read. Defaults are back."))
    }

    @MainActor
    func testC10TheOrderWithL1AndL2OneAtATimeAndOnlyOnce() {
        // L1, poi 6.6.
        let noticeA = StartupResetNotice()
        noticeA.noteSettingsReset(line: "prova")
        let l1 = CatalogAlertQueue(startupResets: noticeA)
        l1.receiveLoad(mode: .niente, isRetry: false)
        XCTAssertEqual(l1.items.map(\.kind), [.l1, .settingsReset])
        XCTAssertEqual(l1.visible?.kind, .l1, "uno alla volta: prima L1")
        if let id = l1.visible?.id { l1.confirm(id) }
        XCTAssertEqual(l1.visible?.kind, .settingsReset)
        if let id = l1.visible?.id { l1.confirm(id) }
        XCTAssertNil(l1.visible)
        // Un nuovo tentativo non rimette 6.6: il ricordo si prende una volta.
        l1.receiveLoad(mode: .tutto, isRetry: true)
        XCTAssertEqual(l1.items.map(\.kind), [])

        // L2, poi 6.6 del pedale.
        let noticeB = StartupResetNotice()
        noticeB.notePedalReset(line: "prova")
        let l2 = CatalogAlertQueue(startupResets: noticeB)
        l2.receiveLoad(mode: .senzaBasi, isRetry: false)
        XCTAssertEqual(l2.items.map(\.kind), [.l2, .pedalReset])
        XCTAssertEqual(l2.visible?.kind, .l2)

        // Senza L1 ne' L2: 6.6 da solo, la variante «tutti e due».
        let noticeC = StartupResetNotice()
        noticeC.noteSettingsReset(line: "prova")
        noticeC.notePedalReset(line: "prova")
        let alone = CatalogAlertQueue(startupResets: noticeC)
        alone.receiveLoad(mode: .tutto, isRetry: false)
        XCTAssertEqual(alone.items.map(\.kind), [.settingsAndPedalReset])
        XCTAssertEqual(alone.visible?.kind, .settingsAndPedalReset)

        // Niente tornato di fabbrica: la fila di prima.
        let none = CatalogAlertQueue(startupResets: StartupResetNotice())
        none.receiveLoad(mode: .niente, isRetry: false)
        XCTAssertEqual(none.items.map(\.kind), [.l1])
        let clean = CatalogAlertQueue(startupResets: StartupResetNotice())
        clean.receiveLoad(mode: .tutto, isRetry: false)
        XCTAssertEqual(clean.items.map(\.kind), [])
    }
}

// MARK: - d) gli accenti (par. 2.5)

final class PortaImportAccentiTests: XCTestCase {

    private func fields(_ section: SongSection) -> [AdmissibleField] {
        SectionAdmissibility.violations(of: section).map(\.field)
    }

    private func song(_ name: String, _ sections: [SongSection]) -> Song {
        Song(id: UUID(), name: name, sections: sections, countIn: 0, backtrackFilename: nil)
    }

    func testD01AccentsAdmittedAndNot() {
        // Ammessi: i valori 0, 1 e 2, tanti quanti i battiti.
        for good: [UInt8] in [[0, 1, 2, 1], [2, 1, 1, 1], [1, 0, 0, 0], [0, 0, 0, 0], [2, 2, 2, 2]] {
            XCTAssertTrue(SectionAdmissibility.isAdmissible(portaSection(accents: good)), "\(good)")
            XCTAssertEqual(fields(portaSection(accents: good)), [], "\(good)")
        }
        // Non ammessi: un valore fuori, troppo corti, troppo lunghi, vuoti.
        for bad: [UInt8] in [[2, 7, 1, 1], [2, 1], [2, 1, 1, 1, 1], [], [3, 1, 1, 1], [2, 1, 1, 255]] {
            XCTAssertFalse(SectionAdmissibility.isAdmissible(portaSection(accents: bad)), "\(bad)")
            XCTAssertEqual(fields(portaSection(accents: bad)), [.accents], "\(bad)")
        }
        // Un metro per uno: la lunghezza giusta e' quella del metro.
        XCTAssertTrue(SectionAdmissibility.isAdmissible(portaSection(bpb: 1, accents: [2])))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(portaSection(bpb: 7, accents: [2, 1, 2, 1, 2, 1, 1])))
        XCTAssertTrue(SectionAdmissibility.isAdmissible(portaSection(bpb: 16, accents: Array(repeating: 1, count: 16))))
        XCTAssertFalse(SectionAdmissibility.isAdmissible(portaSection(bpb: 3, accents: [2, 1, 1, 1])))
        XCTAssertFalse(SectionAdmissibility.isAdmissible(portaSection(bpb: 16, accents: Array(repeating: 1, count: 15))))
        XCTAssertTrue(SectionAdmissibility.isAdmissibleAccents([0, 1, 2], beatsPerBar: 3))
        XCTAssertFalse(SectionAdmissibility.isAdmissibleAccents([0, 1, 3], beatsPerBar: 3))
        XCTAssertFalse(SectionAdmissibility.isAdmissibleAccents([0, 1], beatsPerBar: 3))
    }

    func testD02WithTheMeterOutOnlyTheMeterCounts() {
        // D1: metro 19 con accenti sbagliati da' solo la violazione del metro.
        XCTAssertEqual(fields(portaSection(bpb: 19, accents: [2, 7])), [.meter])
        XCTAssertEqual(fields(portaSection(bpb: 0, accents: [9, 9, 9])), [.meter])
        XCTAssertEqual(fields(portaSection(bpb: 17, accents: [])), [.meter])
        let summary = SectionAdmissibility.summary(of: song("Metro 19", [portaSection(bpb: 19, accents: [2, 7])]))
        XCTAssertEqual(summary?.first.field, .meter)
        XCTAssertEqual(summary?.others, 0)
    }

    func testD03AccentsAreTheSixthFieldAfterSwing() {
        XCTAssertEqual(AdmissibleField.accents.rawValue, 5)
        XCTAssertEqual(AdmissibleField.allCases.last, .accents)
        XCTAssertEqual(fields(portaSection(accents: [2, 7, 1, 1], swing: 0.9)), [.swing, .accents])
        let summary = SectionAdmissibility.summary(of: song("Due", [portaSection(accents: [2, 1], swing: 0.9)]))
        XCTAssertEqual(summary?.first.field, .swing)
        XCTAssertEqual(summary?.others, 1)
        // La canzone non ammessa per i soli accenti non suona e non conta nei minuti.
        let accentsOnly = song("Accenti 7", [portaSection(accents: [2, 7, 1, 1])])
        XCTAssertFalse(SectionAdmissibility.isAdmissible(accentsOnly))
        XCTAssertFalse(ShowResolution.plays(accentsOnly))
        XCTAssertEqual(accentsOnly.sections[0].estimatedDurationSeconds, 0)
        XCTAssertEqual(SectionAdmissibility.notAdmittedCount([accentsOnly, song("Buona", [portaSection()])]), 1)
    }

    func testD04TheResetAccentsTableForMeters1To16() {
        // D2: gli accenti di una sezione nuova ([2, 1, 1, 1]) portati al metro come fa l'editor (si taglia, o si allunga
        // con 1).
        // ⚠️ CORRETTO A467 (17/12/2026; mandato A467, par. 2.1 e 4 a; 152 B con 154 A) — prima: la sezione nuova era
        // [1, 0, 0, 0] e la tabella partiva da quella (1: [1], 4: [1, 0, 0, 0], 16: [1, 0, 0, 0] e dodici 1). Adesso
        // l'accento solo sull'uno, gli altri battiti normali, in ogni metro.
        let expected: [UInt32: [UInt8]] = [
            1: [2],
            2: [2, 1],
            3: [2, 1, 1],
            4: [2, 1, 1, 1],
            5: [2, 1, 1, 1, 1],
            6: [2, 1, 1, 1, 1, 1],
            7: [2, 1, 1, 1, 1, 1, 1],
            8: [2, 1, 1, 1, 1, 1, 1, 1],
            9: [2, 1, 1, 1, 1, 1, 1, 1, 1],
            10: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            11: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            12: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            13: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            14: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            15: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            16: [2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
        ]
        XCTAssertEqual(SongSection.makeDefault().accentPattern, [2, 1, 1, 1], "gli accenti di una sezione nuova")
        for beats in UInt32(1)...16 {
            let reset = SectionAdmissibility.resetAccents(beatsPerBar: beats)
            XCTAssertEqual(reset, expected[beats], "metro \(beats)")
            XCTAssertEqual(reset.count, Int(beats))
            // Dopo il tocco tornano le caselle e, se era la sola violazione, la canzone suona.
            var section = portaSection(bpb: beats, accents: [2, 7])
            XCTAssertEqual(fields(section), [.accents], "metro \(beats)")
            section.accentPattern = reset
            XCTAssertEqual(fields(section), [], "metro \(beats)")
            XCTAssertTrue(ShowResolution.plays(song("Reset", [section])), "metro \(beats)")
        }
        // La regola dell'editor: si taglia in coda, o si allunga con 1.
        XCTAssertEqual(SectionAdmissibility.resizedAccents([2, 1, 0, 1, 2], to: 3), [2, 1, 0])
        XCTAssertEqual(SectionAdmissibility.resizedAccents([2, 1], to: 4), [2, 1, 1, 1])
        XCTAssertEqual(SectionAdmissibility.resizedAccents([2, 1], to: 2), [2, 1])
        XCTAssertEqual(SectionAdmissibility.resizedAccents([2, 1], to: 0), [])
    }

    func testD05TheLinesOfTheAccents() {
        let nbsp = "Accents not\u{00A0}valid"
        // A byte: «not» e «valid» uniti da U+00A0 (C2 A0), cosi' la riga non va a capo dentro «not valid».
        XCTAssertEqual(portaUTF8(AdmissibilityText.accentsNotValid),
                       [0x41, 0x63, 0x63, 0x65, 0x6E, 0x74, 0x73, 0x20, 0x6E, 0x6F, 0x74, 0xC2, 0xA0,
                        0x76, 0x61, 0x6C, 0x69, 0x64])
        XCTAssertEqual(portaUTF8(AdmissibilityText.resetAccents), portaUTF8("Reset accents"))
        XCTAssertEqual(AdmissibilityText.fieldName(.accents), "Accents")
        XCTAssertEqual(AdmissibilityText.violationLine(.accents), nbsp)
        XCTAssertEqual(AdmissibilityText.screenLine(.accents), nbsp)
        XCTAssertTrue(AdmissibilityText.isNotValid(.accents))
        let violation = AdmissibilityViolation(sectionIndex: 0, sectionName: "Chorus", value: .accents)
        // Risultato dell'import, seconda riga della canzone.
        XCTAssertEqual(AdmissibilityText.rejectedSongLine(first: violation, others: 0), nbsp)
        XCTAssertEqual(AdmissibilityText.rejectedSongLine(first: violation, others: 1), nbsp + " \u{00B7} +1 more")
        // Lista di Q-Stage.
        XCTAssertEqual(AdmissibilityText.listLine(violation), "Unavailable: " + nbsp)
        // Testata dell'editor: il nome della sezione.
        XCTAssertEqual(AdmissibilityText.editorDetail(violation), "Chorus \u{00B7} " + nbsp)
        // Gli a capo: i pezzi sono quelli fra un «·» e l'altro; «Accents not valid» resta un pezzo solo.
        XCTAssertEqual(AdmissibilityText.wrapPieces("Chorus \u{00B7} " + nbsp), ["Chorus", nbsp])
        // Dalla canzone alla riga, come nel foglio dell'import e nella lista.
        let s = song("Accenti corti", [portaSection(accents: [2, 1], name: "Verse")])
        XCTAssertEqual(AdmissibilityText.listLine(for: s), "Unavailable: " + nbsp)
        let both = song("Due problemi", [portaSection(accents: [2, 7, 1, 1], swing: 0.9, name: "Verse")])
        let summary = SectionAdmissibility.summary(of: both)
        XCTAssertEqual(summary.map { AdmissibilityText.rejectedSongLine(first: $0.first, others: $0.others) },
                       "Swing 90% \u{00B7} allowed 50\u{2013}75% \u{00B7} +1 more")
    }

    func testD06TheImportRefusesTheSongsWithAccentsNotValid() {
        // Le canzoni del file di prova di A462: «Accenti 7», «Accenti corti», «Metro 19», poi una buona.
        func entry(_ name: String, _ section: SongSection) -> BackupSongEntry {
            BackupSongEntry(song: song(name, [section]), audioFilename: nil)
        }
        let entries = [entry("Accenti 7", portaSection(accents: [2, 7, 1, 1])),
                       entry("Accenti corti", portaSection(accents: [2, 1])),
                       entry("Metro 19", portaSection(bpb: 19, accents: [2, 7])),
                       entry("Base buona", portaSection())]
        let show = Setlist(id: UUID(), name: "Prova porta", date: Date(timeIntervalSince1970: 0),
                           songIDs: entries.map(\.song.id))
        let manifest = BackupManifest(exportedAt: Date(timeIntervalSince1970: 0), hasSettings: false, songs: entries,
                                      setlists: [BackupSetlistEntry(setlist: show)])
        let plan = BackupImportPlan.make(manifest: manifest, songIDs: Set(entries.map(\.song.id)),
                                         setlistIDs: [show.id], replaceSongIDs: [], replaceSetlistIDs: [],
                                         phoneSongs: [], phoneSetlists: [])
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["Base buona"])
        XCTAssertEqual(plan.rejected.map(\.name), ["Accenti 7", "Accenti corti", "Metro 19"])
        XCTAssertEqual(plan.rejected.map(\.line), ["Accents not\u{00A0}valid", "Accents not\u{00A0}valid",
                                                   "Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats"])
        XCTAssertEqual(plan.shortenedShows.count, 1)
        XCTAssertEqual(plan.shortenedShows.first?.headline, "Prova porta \u{00B7} 1 of 4 songs")
        XCTAssertEqual(plan.setlists.first?.songIDs, [entries[3].song.id])
    }
}

// MARK: - e) il file da fuori (par. 2.6) e f) Inbox (par. 2.7)

final class PortaImportFileDaFuoriTests: XCTestCase {

    func testE01TheOrderOfTheChecks() {
        // Tutte le combinazioni: show aperto, poi (A472, par. 2.7) l'editor, poi il foglio aperto, poi il Debug, poi la
        // lettura.
        for n in 0..<32 {
            let inQLive = n & 1 != 0, roomHasShow = n & 2 != 0, editor = n & 4 != 0, sheet = n & 8 != 0, debug = n & 16 != 0
            let expected: ExternalFileBlock?
            if inQLive && roomHasShow {
                expected = .showOpen
            } else if editor {
                expected = .editorOpen
            } else if sheet {
                expected = .importSheetOpen
            } else if debug {
                expected = .debugPageOpen
            } else {
                expected = nil
            }
            XCTAssertEqual(block(inQLive: inQLive, roomHasShow: roomHasShow, editor: editor, sheet: sheet, debug: debug),
                           expected, "\(inQLive) \(roomHasShow) \(editor) \(sheet) \(debug)")
        }
        // I casi a parole.
        XCTAssertEqual(block(inQLive: true, roomHasShow: true, editor: true, sheet: true, debug: true), .showOpen,
                       "lo show aperto vince su tutto")
        XCTAssertEqual(block(editor: true, sheet: true, debug: true), .editorOpen, "l'editor vince sul foglio")
        XCTAssertEqual(block(sheet: true, debug: true), .importSheetOpen)
        XCTAssertNil(block(), "niente lo ferma: il file si legge")
        // Fuori da Q-Live nessuno show e' aperto, qualunque cosa dica la stanza; in Q-Live senza runner nemmeno.
        XCTAssertNil(block(roomHasShow: true))
        XCTAssertNil(block(inQLive: true))
        XCTAssertEqual(ExternalFileBlock.editorOpen.rawValue, "editor-aperto", "la riga di registro")
    }

    private func block(inQLive: Bool = false, roomHasShow: Bool = false, editor: Bool = false, sheet: Bool = false,
                       debug: Bool = false) -> ExternalFileBlock? {
        ExternalFileDecision.block(inQLive: inQLive, roomHasShow: roomHasShow, editorOpen: editor, importSheetOpen: sheet,
                                   debugPageOpen: debug)
    }

    func testE02TheFourCards() {
        XCTAssertEqual(ExternalFileDecision.alert(for: .showOpen), .fileShowOpen)
        XCTAssertEqual(ExternalFileDecision.alert(for: .editorOpen), .fileEditorOpen)
        XCTAssertEqual(ExternalFileDecision.alert(for: .importSheetOpen), .fileBackupOpen)
        XCTAssertNil(ExternalFileDecision.alert(for: .debugPageOpen))
        XCTAssertEqual(ExternalFileDecision.unreadableAlert, .fileUnreadable)
        let ok = [AlertCardButton(title: "OK", role: .safe)]
        XCTAssertEqual(CatalogAlertKind.fileShowOpen.card,
                       AlertCardContent(icon: .refused, title: "Can't open this file",
                                        message: "End the show in Q-Live first.", buttons: ok))
        XCTAssertEqual(CatalogAlertKind.fileEditorOpen.card,
                       AlertCardContent(icon: .refused, title: "Can't open this file",
                                        message: "Finish editing the song first.", buttons: ok))
        XCTAssertEqual(CatalogAlertKind.fileBackupOpen.card,
                       AlertCardContent(icon: .refused, title: "Can't open this file",
                                        message: "Another backup is already open.", buttons: ok))
        XCTAssertEqual(CatalogAlertKind.fileUnreadable.card,
                       AlertCardContent(icon: .refused, title: "Can't open this file",
                                        message: "It's not a Q-BEATS backup, or it's damaged. Nothing changed.",
                                        buttons: ok))
        // A byte: gli apostrofi sono diritti, U+0027; il divieto e' `nosign`.
        XCTAssertEqual(portaUTF8(CatalogText.cantOpenFileTitle), portaUTF8("Can\u{0027}t open this file"))
        XCTAssertEqual(portaUTF8(CatalogText.notABackupMessage),
                       portaUTF8("It\u{0027}s not a Q-BEATS backup, or it\u{0027}s damaged. Nothing changed."))
        XCTAssertEqual(portaUTF8(CatalogText.anotherBackupOpenMessage), portaUTF8("Another backup is already open."))
        XCTAssertEqual(portaUTF8(CatalogText.finishEditingFirstMessage), portaUTF8("Finish editing the song first."))
        XCTAssertEqual(AlertCardIcon.refused.systemName, "nosign")
        for kind in [CatalogAlertKind.fileShowOpen, .fileEditorOpen, .fileBackupOpen, .fileUnreadable] {
            XCTAssertTrue(kind.isImmediate)
            XCTAssertTrue(kind.isFileNotice)
            XCTAssertEqual(kind.actions, [.ok])
        }
        for kind in [CatalogAlertKind.l1, .l2, .r1, .r2, .s1, .testData, .notDeleted, .deleteConfirm] {
            XCTAssertFalse(kind.isImmediate)
        }
    }

    @MainActor
    func testE03TheCardGoesOnScreenAtOnceOverTheSheetAndInQLive() {
        let queue = CatalogAlertQueue(startupResets: StartupResetNotice())
        queue.setImportSheetOpen(true)
        queue.setInQLive(true)
        queue.setLoadBusy(true)
        XCTAssertFalse(queue.canShow)
        // Un avviso della fila aspetta, come prima.
        queue.enqueue(.r1)
        XCTAssertNil(queue.visible)
        // B1 va a schermo subito, sopra il player; la fila non cambia.
        queue.showImmediately(.fileShowOpen)
        XCTAssertEqual(queue.visible?.kind, .fileShowOpen)
        XCTAssertEqual(queue.immediate?.kind, .fileShowOpen)
        XCTAssertEqual(queue.items.map(\.kind), [.r1])
        // «OK»: l'avviso esce; quello della fila aspetta ancora (foglio aperto, Q-Live).
        if let id = queue.visible?.id { queue.confirm(id) }
        XCTAssertNil(queue.visible)
        XCTAssertNil(queue.immediate)
        XCTAssertEqual(queue.items.map(\.kind), [.r1])
    }

    @MainActor
    func testE04AQueueAlertAlreadyOnScreenComesBackAfterOK() {
        let queue = CatalogAlertQueue(startupResets: StartupResetNotice())
        queue.enqueue(.l1)
        let l1 = queue.visible
        XCTAssertEqual(l1?.kind, .l1)
        queue.showImmediately(.fileUnreadable)
        XCTAssertEqual(queue.visible?.kind, .fileUnreadable)
        XCTAssertEqual(queue.items.map(\.kind), [.l1], "non toglie niente dalla fila")
        if let id = queue.visible?.id { queue.confirm(id) }
        XCTAssertEqual(queue.visible?.id, l1?.id, "l'avviso della fila torna dopo «OK»")
        XCTAssertEqual(queue.items.map(\.kind), [.l1])
    }

    @MainActor
    func testE05TheFourCardsNeverEnterTheQueue() {
        let queue = CatalogAlertQueue(startupResets: StartupResetNotice())
        for kind in [CatalogAlertKind.fileShowOpen, .fileEditorOpen, .fileBackupOpen, .fileUnreadable] {
            queue.enqueue(kind)
        }
        XCTAssertEqual(queue.items.count, 0)
        XCTAssertNil(queue.visible)
        // Un tipo della fila non va a schermo da fuori fila.
        queue.showImmediately(.l1)
        queue.showImmediately(.settingsReset)
        XCTAssertNil(queue.immediate)
        XCTAssertNil(queue.visible)
        // Uno uguale a quello a schermo non si rimette; uno diverso prende il suo posto.
        queue.showImmediately(.fileBackupOpen)
        let first = queue.visible?.id
        queue.showImmediately(.fileBackupOpen)
        XCTAssertEqual(queue.visible?.id, first)
        queue.showImmediately(.fileUnreadable)
        XCTAssertEqual(queue.visible?.kind, .fileUnreadable)
        XCTAssertNotEqual(queue.visible?.id, first)
        // «OK» con l'identificativo di prima non toglie quello nuovo.
        if let first { queue.confirm(first) }
        XCTAssertEqual(queue.visible?.kind, .fileUnreadable)
    }

    @MainActor
    func testE06AQueueAlertCoveredByTheCardStaysOnScreenForTheQueueRules() {
        let failure = CatalogSaveFailure(file: "songs.json", error: "prova", temporaryLeft: nil, originalLocation: nil)
        // S1 a schermo; arriva 6.3 e lo copre; un salvataggio riesce: S1, che l'utente ha visto e non ha ancora
        // chiuso, non esce dalla fila come un avviso mai visto, e torna dopo «OK».
        let queue = CatalogAlertQueue(startupResets: StartupResetNotice())
        queue.receive(.nonSalvato(failure), origin: .screen)
        let s1 = queue.visible
        XCTAssertEqual(s1?.kind, .s1)
        queue.showImmediately(.fileUnreadable)
        queue.receive(.salvato, origin: .screen)
        XCTAssertEqual(queue.items.map(\.kind), [.s1])
        // Anche con un tentativo in corso: era gia' a schermo.
        queue.setLoadBusy(true)
        if let id = queue.visible?.id { queue.confirm(id) }
        XCTAssertEqual(queue.visible?.id, s1?.id)
        // Un S1 che NON era a schermo sotto la scheda esce, come prima.
        let other = CatalogAlertQueue(startupResets: StartupResetNotice())
        other.setImportSheetOpen(true)
        other.receive(.nonSalvato(failure), origin: .screen)
        XCTAssertNil(other.visible)
        other.showImmediately(.fileBackupOpen)
        other.receive(.salvato, origin: .screen)
        XCTAssertEqual(other.items.map(\.kind), [])
        // Una seconda scheda fuori fila al posto della prima non fa dimenticare l'avviso coperto.
        let two = CatalogAlertQueue(startupResets: StartupResetNotice())
        two.enqueue(.l1)
        let l1 = two.visible
        two.showImmediately(.fileBackupOpen)
        two.showImmediately(.fileUnreadable)
        if let id = two.visible?.id { two.confirm(id) }
        XCTAssertEqual(two.visible?.id, l1?.id)
        // Col foglio aperto, dopo «OK» l'avviso coperto non torna (il foglio toglie dallo schermo gli avvisi della fila);
        // torna, come un avviso nuovo, quando il foglio si chiude.
        let sheet = CatalogAlertQueue(startupResets: StartupResetNotice())
        sheet.enqueue(.l1)
        sheet.showImmediately(.fileBackupOpen)
        sheet.setImportSheetOpen(true)
        if let id = sheet.visible?.id { sheet.confirm(id) }
        XCTAssertNil(sheet.visible)
        sheet.setImportSheetOpen(false)
        XCTAssertEqual(sheet.visible?.kind, .l1)
    }

    // MARK: f) Inbox

    func testF01OnlyFilesRightInsideInbox() {
        let documents = "/var/mobile/Containers/Data/Application/ABC/Documents"
        // Dentro Inbox: si'.
        XCTAssertTrue(InboxRule.isInInbox(filePath: documents + "/Inbox/QBeats_2026-12-12-1.qbeats",
                                          documentsPath: documents))
        // Lo stesso file col «/private» davanti, da una parte o dall'altra.
        XCTAssertTrue(InboxRule.isInInbox(filePath: "/private" + documents + "/Inbox/a.qbeats",
                                          documentsPath: documents))
        XCTAssertTrue(InboxRule.isInInbox(filePath: documents + "/Inbox/a.qbeats",
                                          documentsPath: "/private" + documents + "/"))
        // I file della libreria e tutto il resto di Documents: no.
        for other in ["/songs.json", "/setlists.json", "/backtracks.json", "/Backtracks/base.wav", "/Inbox",
                      "/Inbox/sotto/a.qbeats", "/inbox/a.qbeats", "/Inbox2/a.qbeats", "/altro/Inbox/a.qbeats"] {
            XCTAssertFalse(InboxRule.isInInbox(filePath: documents + other, documentsPath: documents), other)
        }
        // Fuori da Documents, e i percorsi con «..»: no.
        XCTAssertFalse(InboxRule.isInInbox(filePath: "/var/mobile/Containers/Shared/AppGroup/X/File Provider Storage/a.qbeats",
                                           documentsPath: documents))
        XCTAssertFalse(InboxRule.isInInbox(filePath: "/Inbox/a.qbeats", documentsPath: documents))
        XCTAssertFalse(InboxRule.isInInbox(filePath: documents + "/Inbox/../songs.json", documentsPath: documents))
        XCTAssertFalse(InboxRule.isInInbox(filePath: documents + "/Backtracks/../Inbox/a.qbeats",
                                           documentsPath: documents))
        XCTAssertEqual(InboxRule.components("/private/var/./mobile//Documents/"), ["var", "mobile", "Documents"])
    }

    func testF02TheLaunchSweepTakesOnlyWhatWasThereAtLaunchAndWasNotDelivered() {
        // Tre file all'avvio: uno e' arrivato all'app (lo toglie chi lo legge), uno non c'e' piu'.
        XCTAssertEqual(InboxRule.launchSweepTargets(atLaunch: ["a.qbeats", "b.qbeats", "c.qbeats"],
                                                    present: ["a.qbeats", "b.qbeats", "nuovo.qbeats"],
                                                    delivered: ["b.qbeats"]),
                       ["a.qbeats"])
        // Un file arrivato dopo l'avvio non e' fra quelli dell'avvio: non si tocca.
        XCTAssertEqual(InboxRule.launchSweepTargets(atLaunch: [], present: ["nuovo.qbeats"], delivered: []), [])
        XCTAssertEqual(InboxRule.launchSweepTargets(atLaunch: ["a.qbeats"], present: ["a.qbeats"], delivered: []),
                       ["a.qbeats"])
    }
}

// MARK: - g) il banco di prova di 6.6 (par. 2.9 b)

final class PortaImportBancoDi66Tests: XCTestCase {

    func testG01SetAsideBreakAndRestore() throws {
        let store = PortaTestStore()
        var s = AppSettings()
        s.beatVolume = 0.31
        let settings = try JSONEncoder().encode(s)
        store.values[SavedStateRecovery.settingsKey] = settings
        // La mappa del pedale non c'e': l'assenza si copia come assenza.
        var snapshot = SavedStateTestBench.snapshot(store)
        XCTAssertEqual(snapshot, SavedStateBenchSnapshot(settingsBytes: settings.count, settingsReadable: true,
                                                         pedalBytes: nil, pedalReadable: true, copyPresent: false))
        // Senza copia i tasti che rompono e quello che rimette sono spenti, e non fanno niente.
        XCTAssertFalse(SavedStateTestBench.isEnabled(.breakSettings, snapshot))
        XCTAssertFalse(SavedStateTestBench.isEnabled(.restore, snapshot))
        XCTAssertFalse(SavedStateTestBench.perform(.breakSettings, in: store).done)
        XCTAssertEqual(store.values[SavedStateRecovery.settingsKey], settings)

        XCTAssertTrue(SavedStateTestBench.perform(.setAside, in: store).done)
        snapshot = SavedStateTestBench.snapshot(store)
        XCTAssertTrue(snapshot.copyPresent)
        XCTAssertFalse(SavedStateTestBench.isEnabled(.setAside, snapshot), "una copia sola")

        XCTAssertTrue(SavedStateTestBench.perform(.breakSettings, in: store).done)
        XCTAssertTrue(SavedStateTestBench.perform(.breakPedal, in: store).done)
        snapshot = SavedStateTestBench.snapshot(store)
        XCTAssertFalse(snapshot.settingsReadable)
        XCTAssertFalse(snapshot.pedalReadable)
        XCTAssertEqual(snapshot.settingsBytes, SavedStateTestBench.brokenBytes.count)
        // I byte rotti sono quelli che all'avvio danno 6.6.
        if case .unreadable = SavedStateRecovery.readSettings(SavedStateTestBench.brokenBytes) {} else {
            XCTFail("i byte rotti non devono leggersi")
        }
        if case .unreadable = SavedStateRecovery.readPedalMap(SavedStateTestBench.brokenBytes) {} else {
            XCTFail("i byte rotti non devono leggersi")
        }

        XCTAssertTrue(SavedStateTestBench.perform(.restore, in: store).done)
        XCTAssertEqual(store.values[SavedStateRecovery.settingsKey], settings, "le impostazioni vere tornano")
        XCTAssertNil(store.values[SavedStateRecovery.pedalKey], "la mappa non c'era, e non c'e'")
        XCTAssertEqual(store.values.count, 1, "la copia e' tolta")
        XCTAssertFalse(SavedStateTestBench.snapshot(store).copyPresent)
    }

    func testG02ConfirmationNamesAndStatus() {
        XCTAssertFalse(SavedStateTestBench.needsConfirmation(.refresh))
        XCTAssertFalse(SavedStateTestBench.needsConfirmation(.setAside))
        for action in [SavedStateBenchAction.breakSettings, .breakPedal, .restore] {
            XCTAssertTrue(SavedStateTestBench.needsConfirmation(action))
        }
        XCTAssertEqual(SavedStateTestBench.name(.setAside), "Metti da parte impostazioni e pedale")
        XCTAssertEqual(SavedStateTestBench.name(.breakSettings), "Rompi le impostazioni")
        XCTAssertEqual(SavedStateTestBench.name(.breakPedal), "Rompi la mappa del pedale")
        XCTAssertEqual(SavedStateTestBench.name(.restore), "Rimetti impostazioni e pedale")
        let text = SavedStateTestBench.statusText(SavedStateBenchSnapshot(settingsBytes: 7, settingsReadable: false,
                                                                          pedalBytes: nil, pedalReadable: true,
                                                                          copyPresent: true))
        XCTAssertEqual(text, "impostazioni: 7 byte, si legge: NO\nmappa del pedale: nessun salvataggio\ncopia di prova: c'e'")
    }
}

// MARK: - h) il file di prova di A462 (par. 5): gli stessi byte del file per il telefono

final class PortaImportFileDiProvaTests: XCTestCase {

    func testH01TheTestFileOfA462GivesWhatTheRulesSay() throws {
        let manifest = try BackupImportPlan.makeManifestDecoder()
            .decode(BackupManifest.self, from: Data(PortaImportFixtures.manifest.utf8))
        XCTAssertTrue(manifest.hasSettings)
        XCTAssertEqual(manifest.songs.map(\.song.name),
                       ["Accenti 7", "Accenti corti", "Metro 19", "Base strana", "Base buona"])
        XCTAssertEqual(manifest.songs.map(\.audioFilename),
                       [nil, nil, nil, "cartella/base.wav", "prova_a462_base.wav"])
        XCTAssertEqual(manifest.setlists.map(\.setlist.name), ["Prova porta"])
        XCTAssertEqual(manifest.setlists.first?.setlist.songIDs, manifest.songs.map(\.song.id))

        // Tutto scelto, libreria vuota: tre canzoni restano fuori (due per gli accenti, una per il metro).
        let plan = BackupImportPlan.make(manifest: manifest,
                                         songIDs: Set(manifest.songs.map(\.song.id)),
                                         setlistIDs: Set(manifest.setlists.map(\.setlist.id)),
                                         replaceSongIDs: [], replaceSetlistIDs: [],
                                         phoneSongs: [], phoneSetlists: [])
        XCTAssertEqual(plan.rejected.map(\.name), ["Accenti 7", "Accenti corti", "Metro 19"])
        XCTAssertEqual(plan.rejected.map(\.line), ["Accents not\u{00A0}valid", "Accents not\u{00A0}valid",
                                                   "Meter 19/4 \u{00B7} allowed 1\u{2013}16 beats"])
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["Base strana", "Base buona"])
        XCTAssertEqual(plan.shortenedShows.map(\.headline), ["Prova porta \u{00B7} 2 of 5 songs"])
        XCTAssertEqual(plan.shortenedShows.map(\.without), ["Without #1 Accenti 7 and 2 more"])

        // Le basi: «cartella/base.wav» non e' un nome di file semplice; «prova_a462_base.wav» entra.
        let decisions = BackupBaseRule.decide(entries: plan.admittedEntries, includeAudio: true, phoneBaseNames: [],
                                              replacedBaseNames: [:])
        XCTAssertEqual(decisions, [BackupBaseDecision(filename: nil, refusal: .notASimpleName),
                                   BackupBaseDecision(filename: "prova_a462_base.wav", refusal: nil)])
        let entering = BackupBaseRule.songs(plan.songsToAdd, decisions: decisions, copied: [1])
        XCTAssertEqual(entering.map(\.name), ["Base strana", "Base buona"])
        XCTAssertEqual(entering.map(\.backtrackFilename), [nil, "prova_a462_base.wav"])

        // Le impostazioni: i valori di fabbrica con beatVolume 3.0, che si salta.
        let outcome = ImportedSettingsRule.merge(Data(PortaImportFixtures.settings.utf8), into: AppSettings())
        XCTAssertFalse(outcome.unreadable)
        XCTAssertEqual(outcome.skipped, [.beatVolume])
        XCTAssertEqual(outcome.applied.count, 8)
        XCTAssertEqual(outcome.line.text, "Settings imported \u{00B7} 1 not valid, skipped")
        XCTAssertTrue(outcome.line.isAmber)
        XCTAssertEqual(outcome.settings.beatVolume, AppSettings().beatVolume, accuracy: 1e-9)
    }
}
