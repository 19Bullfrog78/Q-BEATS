import XCTest

// === A443 · FASE 1, MANDATO 1 — IL BANCO DELLE LETTURE E DEI SALVATAGGI (mandato par. 5) ===
// Le lettere nei nomi sono quelle del par. 5 (a, b, c, ...). File veri in una cartella temporanea nuova per ogni
// prova, tolta alla fine; la memoria e' un contenitore di prova (CatalogTestMemory). Le prove b, f e s dipendono da
// un comportamento di Apple senza fonte: la prova e' la misura, non una fonte.

final class CatalogPersistenceTests: XCTestCase {

    // A448 (par. 2.11): la preparazione unica, fuori dal tempo delle prove.
    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    private typealias D = CatalogTestData

    // MARK: a) la decisione del 2.2, tutte le 27 combinazioni

    func testA_DecisioneSulleVentisetteCombinazioni() {
        // Le righe attese, scritte a mano: songs setlists backtracks → scrittura, che cosa entra (S, L, B: T/F),
        // songs e setlists dopo la regola del file mancante (A assente, L letto, I illeggibile, M mancante).
        let expected: [String: (CatalogWriteMode, String, String)] = [
            "AAA": (.tutto, "TTT", "AA"), "AAL": (.niente, "FFF", "MM"), "AAI": (.niente, "FFF", "MM"),
            "ALA": (.niente, "FFF", "ML"), "ALL": (.niente, "FFF", "ML"), "ALI": (.niente, "FFF", "ML"),
            "AIA": (.niente, "FFF", "MI"), "AIL": (.niente, "FFF", "MI"), "AII": (.niente, "FFF", "MI"),
            "LAA": (.niente, "FFF", "LM"), "LAL": (.niente, "FFF", "LM"), "LAI": (.niente, "FFF", "LM"),
            "LLA": (.tutto, "TTT", "LL"), "LLL": (.tutto, "TTT", "LL"), "LLI": (.senzaBasi, "TTF", "LL"),
            "LIA": (.niente, "FFF", "LI"), "LIL": (.niente, "FFF", "LI"), "LII": (.niente, "FFF", "LI"),
            "IAA": (.niente, "FFF", "IM"), "IAL": (.niente, "FFF", "IM"), "IAI": (.niente, "FFF", "IM"),
            "ILA": (.niente, "FFF", "IL"), "ILL": (.niente, "FFF", "IL"), "ILI": (.niente, "FFF", "IL"),
            "IIA": (.niente, "FFF", "II"), "IIL": (.niente, "FFF", "II"), "III": (.niente, "FFF", "II"),
        ]
        XCTAssertEqual(expected.count, 27)
        let states: [(String, CatalogFileStatus)] = [("A", .assente), ("L", .letto),
                                                      ("I", .illeggibile(.decodifica))]
        func letter(_ status: CatalogFileStatus) -> String {
            switch status {
            case .assente: return "A"
            case .letto: return "L"
            case .illeggibile(.mancante): return "M"
            case .illeggibile: return "I"
            }
        }
        var seen = 0
        for (songsKey, songs) in states {
            for (setlistsKey, setlists) in states {
                for (backtracksKey, backtracks) in states {
                    let key = songsKey + setlistsKey + backtracksKey
                    guard let row = expected[key] else { XCTFail("riga mancante \(key)"); continue }
                    let plan = CatalogLoadDecision.decide(songs: songs, setlists: setlists, backtracks: backtracks)
                    let takes = (plan.takesSongs ? "T" : "F") + (plan.takesSetlists ? "T" : "F")
                        + (plan.takesBacktracks ? "T" : "F")
                    XCTAssertEqual(plan.mode, row.0, "scrittura \(key)")
                    XCTAssertEqual(takes, row.1, "memoria \(key)")
                    XCTAssertEqual(letter(plan.songs) + letter(plan.setlists), row.2, "stati \(key)")
                    XCTAssertEqual(plan.backtracks, backtracks, "backtracks resta com'e' \(key)")
                    seen += 1
                }
            }
        }
        XCTAssertEqual(seen, 27)
    }

    // MARK: b) prima installazione

    /// Che replaceItem scriva quando la destinazione non c'e' e' non misurato: questa prova e' la misura, non una fonte.
    @MainActor
    func testB_PrimaInstallazione() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.mode, .tutto)
        XCTAssertEqual(report?.songs, .assente)
        XCTAssertEqual(report?.setlists, .assente)
        XCTAssertEqual(report?.backtracks, .assente)
        XCTAssertTrue(memory.contents.songs.isEmpty && memory.contents.setlists.isEmpty
                      && memory.contents.backtracks.isEmpty)
        let song = D.song("Prima")
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(song)) }
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(folder.names(), ["backtracks.json", "setlists.json", "songs.json"])
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), [song.id])
        XCTAssertEqual(folder.decodedSetlists()?.count, 0)
        XCTAssertEqual(folder.decodedBacktracks()?.count, 0)
    }

    // MARK: c) e d) un file della coppia rotto

    @MainActor
    private func checkBrokenPair(brokenFile: CatalogFile) async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let goodSong = D.song("Buona")
        if brokenFile == .songs {
            try folder.write(.songs, D.brokenJSON)
            try folder.write(.setlists, D.bytes(setlists: [D.setlist("Show", songIDs: [UUID()])]))
        } else {
            try folder.write(.songs, D.bytes(songs: [goodSong]))
            try folder.write(.setlists, D.brokenJSON)
        }
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let namesBefore = folder.names()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.mode, .niente)
        if brokenFile == .songs {
            XCTAssertEqual(report?.songs, .illeggibile(.decodifica))
            XCTAssertEqual(report?.setlists, .letto)
        } else {
            XCTAssertEqual(report?.songs, .letto)
            XCTAssertEqual(report?.setlists, .illeggibile(.decodifica))
        }
        XCTAssertTrue(memory.contents.songs.isEmpty, "canzoni vuote")
        XCTAssertTrue(memory.contents.setlists.isEmpty, "scalette vuote, anche quella letta (c1)")
        XCTAssertTrue(memory.contents.backtracks.isEmpty, "basi vuote")
        let changes: [CatalogChange] = [
            D.addSong(D.song("Nuova")), D.addSetlist(D.setlist("Nuovo")), D.addBacktrack(D.analyzedBacktrack("b.mp3")),
            D.missing(.canzoneAssente), D.missing(.scalettaAssente), D.noChange(),
        ]
        for change in changes {
            let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(change) }
            XCTAssertEqual(response, .rifiutato(.libreriaNonCaricata), change.gesture)
        }
        let imported = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) { await store.performImport(songs: [D.song("Importata")], setlists: [], incomingBacktracks: []) }
        XCTAssertEqual(imported.response, .rifiutato(.libreriaNonCaricata))
        XCTAssertTrue(memory.contents.songs.isEmpty && memory.contents.setlists.isEmpty
                      && memory.contents.backtracks.isEmpty, "la memoria resta vuota")
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "i byte dei tre file sono quelli di prima")
        XCTAssertEqual(folder.names(), namesBefore, "nessun file in piu'")
    }

    @MainActor
    func testC_SongsRottoSetlistsBuono() async throws {
        try await checkBrokenPair(brokenFile: .songs)
    }

    @MainActor
    func testD_SetlistsRottoSongsBuono() async throws {
        try await checkBrokenPair(brokenFile: .setlists)
    }

    // MARK: e) songs.json di 0 byte

    @MainActor
    func testE_SongsDiZeroByte() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, Data())
        try folder.write(.setlists, D.bytes(setlists: []))
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.songs, .illeggibile(.vuoto))
        XCTAssertEqual(report?.mode, .niente)
        XCTAssertEqual(report?.readErrors, [CatalogReadErrorLine(file: .songs, error: "-")])
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Nuova"))) }
        XCTAssertEqual(response, .rifiutato(.libreriaNonCaricata))
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    // MARK: f) una cartella al posto di songs.json

    /// Che cosa rendano il coordinatore e Data(contentsOf:) su una cartella e' non misurato: la prova e' la misura.
    /// Il motivo che esce lo scrive nel registro della run la prova `testF2_MotivoDellaCartellaAlPostoDiSongs`.
    @MainActor
    func testF_CartellaAlPostoDiSongs() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try FileManager.default.createDirectory(at: folder.url(.songs), withIntermediateDirectories: true)
        try folder.write(.setlists, D.bytes(setlists: []))
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertTrue(report?.songs.isUnreadable ?? false, "songs.json illeggibile")
        XCTAssertNotEqual(report?.songs, .illeggibile(.mancante))
        XCTAssertEqual(report?.mode, .niente)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Nuova"))) }
        XCTAssertEqual(response, .rifiutato(.libreriaNonCaricata))
        var isDirectory: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.url(.songs).path, isDirectory: &isDirectory))
        XCTAssertTrue(isDirectory.boolValue, "la cartella resta")
    }

    /// La misura del motivo di f, leggibile nel registro della run: la prova si salta col motivo nel messaggio
    /// («Test skipped - motivo misurato: ...»). Non e' una prova di comportamento: quella e' testF.
    @MainActor
    func testF2_MotivoDellaCartellaAlPostoDiSongs() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try FileManager.default.createDirectory(at: folder.url(.songs), withIntermediateDirectories: true)
        try folder.write(.setlists, D.bytes(setlists: []))
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        let label = report?.songs.logLabel ?? "nessun esito"
        let error = report?.readErrors.first?.error ?? "-"
        throw XCTSkip("motivo misurato: \(label) — errore: \(error)")
    }

    // MARK: g) backtracks.json rotto

    @MainActor
    func testG_BasiRotte() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let existing = D.song("Esistente")
        let show = D.setlist("Show", songIDs: [existing.id])
        try folder.write(.songs, D.bytes(songs: [existing]))
        try folder.write(.setlists, D.bytes(setlists: [show]))
        // A464 (mandato A464, par. 2.3): «senza-basi» nasce ora solo da una lettura che fallisce; un JSON rotto si mette da
        // parte da solo (LibraryAsideTests). Prima: il file era «D.brokenJSON», senza guasto, e lo stato
        // «.illeggibile(.decodifica)».
        try folder.write(.backtracks, D.brokenJSON)
        let backtracksBefore = folder.bytes(.backtracks)
        let memory = CatalogTestMemory()
        let disk = CatalogTestDisk()
        disk.setReadFails([CatalogFile.backtracks.rawValue])
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.mode, .senzaBasi)
        XCTAssertEqual(report?.backtracks, .illeggibile(.lettura))
        XCTAssertEqual(memory.contents.songs.map(\.id), [existing.id])
        XCTAssertEqual(memory.contents.setlists.map(\.id), [show.id])
        XCTAssertTrue(memory.contents.backtracks.isEmpty)
        let added = D.song("Aggiunta")
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(added)) }
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), [existing.id, added.id])
        XCTAssertEqual(folder.bytes(.backtracks), backtracksBefore, "backtracks.json ha i byte di prima")
        let onBacktracks = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addBacktrack(D.analyzedBacktrack("b.mp3"))) }
        XCTAssertEqual(onBacktracks, .rifiutato(.basiNonCaricate))
        let imported = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) { await store.performImport(songs: [D.song("Importata")], setlists: [], incomingBacktracks: []) }
        XCTAssertEqual(imported.response, .rifiutato(.basiNonCaricate))
        let refusal = await catalogTimed("store.importRefusal", nil) { await store.importRefusal() }
        XCTAssertEqual(refusal, .basiNonCaricate)
        XCTAssertEqual(memory.contents.songs.count, 2, "l'import rifiutato non cambia la memoria")
        XCTAssertEqual(folder.bytes(.backtracks), backtracksBefore)
    }

    // MARK: h) il passo di replaceItem che fallisce

    @MainActor
    private func folderWithThreeFiles() throws -> CatalogTestFolder {
        let folder = try CatalogTestFolder()
        try folder.write(.songs, D.bytes(songs: [D.song("Uno")]))
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Show")]))
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        return folder
    }

    @MainActor
    func testH1_ReplaceFallitoSuSetlists() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let setlistsBefore = folder.bytes(.setlists)
        let backtracksBefore = folder.bytes(.backtracks)
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        disk.setReplaceFails([CatalogFile.setlists.rawValue])
        let added = D.song("Due")
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(added)) }
        guard case .nonSalvato(let failure) = response else {
            return XCTFail("atteso non-salvato, ricevuto \(response)")
        }
        XCTAssertEqual(failure.file, "setlists.json")
        XCTAssertNil(failure.temporaryLeft, "la destinazione c'e' ancora: il temporaneo si toglie")
        XCTAssertTrue(memory.contents.songs.contains { $0.id == added.id }, "la modifica resta in memoria")
        XCTAssertEqual(folder.decodedSongs()?.count, 2, "songs.json nuovo")
        XCTAssertEqual(folder.bytes(.setlists), setlistsBefore)
        XCTAssertEqual(folder.bytes(.backtracks), backtracksBefore)
        XCTAssertEqual(disk.replaced, ["songs.json", "setlists.json"], "la scrittura si ferma al file fallito")
        XCTAssertEqual(folder.temporaryFiles(), [])
        disk.setReplaceFails([])
        let next = D.setlist("Nuovo")
        let after = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSetlist(next)) }
        XCTAssertEqual(after, .salvato)
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), memory.contents.songs.map(\.id))
        XCTAssertEqual(folder.decodedSetlists()?.map(\.id), memory.contents.setlists.map(\.id))
        XCTAssertEqual(folder.decodedBacktracks(), memory.contents.backtracks)
    }

    @MainActor
    func testH2_ReplaceFallitoSuBasiAssentiMaiScritte() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Uno")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.backtracks, .assente)
        disk.setReplaceFails([CatalogFile.backtracks.rawValue], removingDestination: true)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Due"))) }
        guard case .nonSalvato(let failure) = response else {
            return XCTFail("atteso non-salvato, ricevuto \(response)")
        }
        XCTAssertEqual(failure.file, "backtracks.json")
        XCTAssertNil(failure.temporaryLeft, "prima non c'era: il temporaneo si toglie, nessun segno")
        XCTAssertEqual(folder.temporaryFiles(), [])
    }

    @MainActor
    func testH3_ReplaceFallitoSuBasiScritteInQuestoProcesso() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Uno")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let first = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Due"))) }
        XCTAssertEqual(first, .salvato)
        XCTAssertNotNil(folder.bytes(.backtracks), "backtracks.json scritto da questo processo")
        disk.setReplaceFails([CatalogFile.backtracks.rawValue], removingDestination: true)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Tre"))) }
        guard case .nonSalvato(let failure) = response else {
            return XCTFail("atteso non-salvato, ricevuto \(response)")
        }
        XCTAssertEqual(failure.file, "backtracks.json")
        XCTAssertNotNil(failure.temporaryLeft, "la destinazione e' sparita: il temporaneo resta")
        XCTAssertEqual(folder.temporaryFiles().count, 1)
    }

    @MainActor
    func testH4_ReplaceCheTogLieLaDestinazione() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let original = folder.root.appendingPathComponent("altrove.json")
        disk.setReplaceFails([CatalogFile.setlists.rawValue], removingDestination: true, originalLocation: original)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Due"))) }
        guard case .nonSalvato(let failure) = response else {
            return XCTFail("atteso non-salvato, ricevuto \(response)")
        }
        XCTAssertEqual(failure.file, "setlists.json")
        XCTAssertNotNil(failure.temporaryLeft, "segno «temporaneo lasciato»")
        if let left = failure.temporaryLeft {
            XCTAssertTrue(FileManager.default.fileExists(atPath: left))
        }
        XCTAssertEqual(folder.temporaryFiles().count, 1)
        XCTAssertEqual(failure.originalLocation, original.path)
    }

    // MARK: i) un valore che non si codifica nell'ultimo file

    @MainActor
    func testI_CodificaFallitaNellUltimoFile() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        // Direttamente nel contenitore della memoria, non attraverso la classe.
        memory.contents.backtracks.append(BacktrackFile(filename: "infinita.mp3", tempoMap: nil,
                                                         tempoMapSampleRate: .infinity,
                                                         tempoMapConfidence: nil, tempoMapAnalyzedAt: nil))
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Due"))) }
        guard case .nonSalvato(let failure) = response else {
            return XCTFail("atteso non-salvato, ricevuto \(response)")
        }
        XCTAssertEqual(failure.file, "codifica")
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
        XCTAssertEqual(folder.temporaryFiles(), [])
    }

    // MARK: j) e j2) la fila dei salvataggi

    @MainActor
    func testJ_FilaDeiSalvataggi() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let gate = disk.armWriteGate("il primo salvataggio scrive")
        let first = D.song("Prima")
        let second = D.song("Seconda")
        let firstTask = Task { await store.perform(D.addSong(first)) }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        let secondTask = Task { await store.perform(D.addSong(second)) }
        await catalogWaitUntil("la seconda modifica in memoria") {
            memory.contents.songs.contains { $0.id == second.id }
        }
        await catalogLetRun()
        gate.release()
        let firstResponse = await catalogValue(of: firstTask, "primo salvataggio")
        let secondResponse = await catalogValue(of: secondTask, "secondo salvataggio")
        XCTAssertEqual(firstResponse, .salvato)
        XCTAssertEqual(secondResponse, .salvato)
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), memory.contents.songs.map(\.id), "su disco c'e' la seconda")
        let writes = disk.writes.sorted { $0.begin < $1.begin }
        XCTAssertEqual(writes.count, 6)
        for index in writes.indices.dropFirst() {
            XCTAssertLessThan(writes[index - 1].end, writes[index].begin, "nessuna scrittura sovrapposta")
        }
        if writes.count == 6 {
            XCTAssertLessThan(writes[2].end, writes[3].begin, "il secondo salvataggio parte dopo la fine del primo")
        }
    }

    @MainActor
    func testJ2_MemoriaDiQuandoParte() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let gate = disk.armWriteGate("il primo salvataggio scrive")
        let songs = [D.song("Uno-bis"), D.song("Due"), D.song("Tre")]
        let firstTask = Task { await store.perform(D.addSong(songs[0])) }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        let secondTask = Task { await store.perform(D.addSong(songs[1])) }
        let thirdTask = Task { await store.perform(D.addSong(songs[2])) }
        await catalogWaitUntil("la terza modifica in memoria") {
            memory.contents.songs.contains { $0.id == songs[2].id }
        }
        gate.release()
        _ = await catalogValue(of: firstTask, "primo")
        _ = await catalogValue(of: secondTask, "secondo")
        _ = await catalogValue(of: thirdTask, "terzo")
        let songWrites = disk.writes.filter { $0.file == "songs.json" }.sorted { $0.begin < $1.begin }
        XCTAssertEqual(songWrites.count, 3)
        guard songWrites.count >= 2 else { return }
        let secondSaved = try CatalogTestData.decoder().decode([Song].self, from: songWrites[1].data)
        XCTAssertTrue(secondSaved.contains { $0.id == songs[2].id },
                      "il secondo salvataggio ha scritto la memoria con la terza modifica")
    }

    // MARK: k) e k2) il caricamento una volta sola

    @MainActor
    func testK_UnaVoltaSola() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        let first = await catalogTimed("store.load", nil) { await store.load() }
        let songsAfterFirst = memory.contents.songs.map(\.id)
        try folder.write(.songs, D.bytes(songs: [D.song("Da fuori"), D.song("Da fuori 2")]))
        let second = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(memory.contents.songs.map(\.id), songsAfterFirst, "la memoria resta quella del primo")
        XCTAssertEqual(first, second)
        XCTAssertEqual(disk.reads(.songs), 1)
    }

    @MainActor
    func testK2_DueChiamateInsieme() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        let gate = disk.armReadGate("la prima lettura")
        let firstTask = Task { await store.load() }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        let secondTask = Task { await store.load() }
        await catalogWaitUntil("la seconda chiamata aspetta") { store.waitingCount >= 2 }
        gate.release()
        let first = await catalogValue(of: firstTask, "prima chiamata")
        let second = await catalogValue(of: secondTask, "seconda chiamata")
        XCTAssertNotNil(first ?? nil)
        XCTAssertEqual(first ?? nil, second ?? nil, "lo stesso esito")
        for file in CatalogFile.allCases {
            XCTAssertEqual(disk.reads(file), 1, "\(file.rawValue) letto una volta")
        }
        XCTAssertEqual(store.completedCycles, 1)
    }

    // MARK: l) la finestra di i7

    @MainActor
    func testL_CancelloCheAspettaIlCaricamento() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Uno"), D.song("Due")]))
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Show")]))
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory())
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Tre"))) }
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(folder.decodedSongs()?.count, 3, "tre canzoni, non una")
        XCTAssertEqual(folder.decodedSetlists()?.count, 1)
    }

    // MARK: m) canzone-assente e scaletta-assente

    @MainActor
    private func checkMissing(_ reason: CatalogRejection) async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let songsBefore = memory.contents.songs.map(\.id)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.missing(reason)) }
        XCTAssertEqual(response, .rifiutato(reason))
        XCTAssertEqual(memory.contents.songs.map(\.id), songsBefore)
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
        XCTAssertEqual(disk.writes.count, 0, "nessun salvataggio")
    }

    @MainActor
    func testM1_CanzoneAssente() async throws {
        try await checkMissing(.canzoneAssente)
    }

    @MainActor
    func testM2_ScalettaAssente() async throws {
        try await checkMissing(.scalettaAssente)
    }

    // MARK: n) dieci gesti di fila

    @MainActor
    func testN_DieciGestiDiFila() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        var tasks: [Task<CatalogGateResponse, Never>] = []
        for index in 0..<10 {
            let song = D.song("Gesto \(index)")
            tasks.append(Task { await store.perform(D.addSong(song)) })
        }
        for (index, task) in tasks.enumerated() {
            let response = await catalogValue(of: task, "gesto \(index)")
            XCTAssertEqual(response, .salvato)
        }
        XCTAssertEqual(memory.contents.songs.count, 11)
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), memory.contents.songs.map(\.id), "su disco la memoria finale")
    }

    // MARK: t) il nuovo tentativo

    @MainActor
    private func brokenSongsFolder() throws -> CatalogTestFolder {
        let folder = try CatalogTestFolder()
        try folder.write(.songs, D.brokenJSON)
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Show")]))
        return folder
    }

    @MainActor
    func testT1_TentativoDaNienteATutto() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        alerts.setImportSheetOpen(true)   // L1 non ancora mostrato
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory, alerts: alerts)
        let first = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(first?.mode, .niente)
        XCTAssertEqual(alerts.items.map(\.kind), [.l1])
        let good = D.song("Rimessa a posto")
        try folder.write(.songs, D.bytes(songs: [good]))
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertTrue(store.isCycleRunning, "il tentativo parte")
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(store.lastReport?.isRetry, true)
        XCTAssertEqual(memory.contents.songs.map(\.id), [good.id])
        XCTAssertEqual(memory.contents.setlists.count, 1)
        XCTAssertEqual(alerts.items.map(\.kind), [], "L1 esce dalla fila")
        try folder.write(.songs, D.bytes(songs: [good, D.song("Da fuori")]))
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertFalse(store.isCycleRunning, "con tutto nessun tentativo")
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(disk.reads(.songs), 2)
        XCTAssertEqual(memory.contents.songs.map(\.id), [good.id], "il file cambiato da fuori non entra")
    }

    @MainActor
    func testT2_DaNienteASenzaBasi() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        // A464 (par. 2.3): «senza-basi» da una lettura che fallisce. Prima: «try folder.write(.backtracks, D.brokenJSON)».
        try folder.write(.backtracks, D.bytes(backtracks: []))
        let disk = CatalogTestDisk()
        disk.setReadFails([CatalogFile.backtracks.rawValue])
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory, alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .niente)
        XCTAssertEqual(alerts.items.map(\.kind), [.l1])
        try folder.write(.songs, D.bytes(songs: [D.song("Rimessa a posto")]))
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.writeMode, .senzaBasi)
        XCTAssertEqual(alerts.items.map(\.kind), [.l2], "L1 esce, entra L2")
        XCTAssertEqual(memory.contents.songs.count, 1)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertFalse(store.isCycleRunning, "con senza-basi nessun tentativo")
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        // A464 (mandato A464, par. 2.5): un .active con senza-basi rilegge il solo backtracks.json; la lettura fallisce
        // ancora e niente cambia. Prima: «XCTAssertEqual(disk.reads(.backtracks), 2, "un .active con senza-basi non rilegge
        // niente")».
        await waitForBacktracksRereads(store, 1)
        XCTAssertEqual(disk.reads(.backtracks), 3, "il solo backtracks.json, una volta")
        XCTAssertEqual(disk.reads(.songs), 2, "canzoni e show non si rileggono")
        XCTAssertEqual(store.writeMode, .senzaBasi, "la lettura fallisce ancora: niente cambia")
        XCTAssertEqual(store.completedCycles, 2)
    }

    @MainActor
    func testT3_TentativoCheRestaInNienteDopoOK() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        guard let shown = alerts.visible else { return XCTFail("L1 a schermo") }
        XCTAssertEqual(shown.kind, .l1)
        alerts.confirm(shown.id)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.writeMode, .niente)
        XCTAssertEqual(store.completedCycles, 2)
        XCTAssertEqual(alerts.items.map(\.kind), [], "nessun L1 nuovo")
    }

    @MainActor
    func testT4_DueRichiesteConFileBuoni() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        try folder.write(.songs, D.bytes(songs: [D.song("Rimessa a posto")]))
        let gate = disk.armReadGate("la lettura del tentativo")
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        gate.release()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(store.completedCycles, 2, "un giro solo di tentativo")
        for file in CatalogFile.allCases where file != .backtracks {
            XCTAssertEqual(disk.reads(file), 2, "\(file.rawValue): una lettura al caricamento, una al tentativo")
        }
    }

    @MainActor
    func testT5_DueRichiesteConFileRotti() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let gate = disk.armReadGate("la lettura del primo tentativo")
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        gate.release()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.writeMode, .niente)
        XCTAssertEqual(store.completedCycles, 3, "due giri di tentativo, non tre")
        XCTAssertEqual(disk.reads(.songs), 3)
        XCTAssertEqual(disk.maxActiveReads, 1, "uno dopo l'altro, non insieme")
    }

    @MainActor
    func testT6_FornitoreDellaCartellaUnaVolta() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let calls = CatalogTestCounter()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), providerCalls: calls)
        await catalogTimed("store.load", nil) { await store.load() }
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.completedCycles, 3)
        XCTAssertEqual(calls.value, 1)
    }

    @MainActor
    func testT7_ActivePrimaDellaFineDelCaricamento() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        let gate = disk.armReadGate("la lettura del caricamento")
        let loadTask = Task { await store.load() }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertEqual(store.completedCycles, 0, "nessun tentativo subito")
        XCTAssertTrue(store.isActiveRemembered)
        gate.release()
        let report = await catalogValue(of: loadTask, "il caricamento")
        XCTAssertEqual(store.completedCycles, 2, "chi aspettava il caricamento aspetta anche il tentativo ricordato")
        XCTAssertEqual(report??.isRetry, true)
        XCTAssertFalse(store.isActiveRemembered)
        await catalogLetRun()
        XCTAssertEqual(store.completedCycles, 2, "uno solo")
    }

    @MainActor
    func testT8_ActiveDuranteUnTentativo() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let gate = disk.armReadGate("la lettura del tentativo")
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertTrue(store.isActiveRemembered)
        XCTAssertEqual(store.completedCycles, 1)
        gate.release()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.completedCycles, 3, "il tentativo ricordato parte alla fine, uno solo")
        await catalogLetRun()
        XCTAssertEqual(store.completedCycles, 3)
    }

    /// Che createDirectory fallisca sotto un file normale e' non misurato: la prova e' la misura.
    @MainActor
    func testT9_TentativoRifaIlPassoDellaCartella() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let parent = folder.root.appendingPathComponent("sopra", isDirectory: true)
        try Data("non una cartella".utf8).write(to: parent)
        let dataFolder = parent.appendingPathComponent("data", isDirectory: true)
        let calls = CatalogTestCounter()
        let store = makeCatalogPersistence(folder: dataFolder, memory: CatalogTestMemory(), providerCalls: calls)
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.mode, .niente)
        XCTAssertEqual(report?.songs, .illeggibile(.cartella))
        try FileManager.default.removeItem(at: parent)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.writeMode, .tutto)
        var isDirectory: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: dataFolder.path, isDirectory: &isDirectory)
                      && isDirectory.boolValue, "il tentativo crea la cartella")
        XCTAssertEqual(calls.value, 1)
    }

    @MainActor
    func testT10_CanzoneDuranteUnTentativo() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let good = D.song("Rimessa a posto")
        try folder.write(.songs, D.bytes(songs: [good]))
        let gate = disk.armReadGate("la lettura del tentativo")
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        let added = D.song("Aggiunta")
        let addTask = Task { await store.perform(D.addSong(added)) }
        await catalogWaitUntil("la canzone aspetta il tentativo") { store.waitingCount >= 1 }
        XCTAssertTrue(memory.contents.songs.isEmpty, "decide dopo la fine del tentativo")
        gate.release()
        let response = await catalogValue(of: addTask, "la canzone")
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(memory.contents.songs.map(\.id), [good.id, added.id])
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), [good.id, added.id])
    }

    @MainActor
    func testT11_CanzoneDuranteIlCaricamentoConActiveRicordato() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        let gate = disk.armReadGate("la lettura di songs.json del caricamento")
        let loadTask = Task { await store.load() }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        let added = D.song("Aggiunta")
        let addTask = Task { await store.perform(D.addSong(added)) }
        await catalogWaitUntil("la canzone aspetta il caricamento") { store.waitingCount >= 2 }
        let good = D.song("Rimessa a posto")
        try folder.write(.songs, D.bytes(songs: [good]))   // il caricamento ha gia' letto i byte rotti
        gate.release()
        let response = await catalogValue(of: addTask, "la canzone")
        _ = await catalogValue(of: loadTask, "il caricamento")
        XCTAssertEqual(store.completedCycles, 2)
        XCTAssertEqual(store.writeMode, .tutto)
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(folder.decodedSongs()?.map(\.id), [good.id, added.id])
    }

    @MainActor
    private func checkActiveDuringLoadEnding(brokenBacktracks: Bool) async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        // A464 (par. 2.3): «senza-basi» da una lettura che fallisce. Prima: «if brokenBacktracks { try
        // folder.write(.backtracks, D.brokenJSON) }».
        let disk = CatalogTestDisk()
        if brokenBacktracks { disk.setReadFails([CatalogFile.backtracks.rawValue]) }
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory(),
                                           alerts: alerts)
        let gate = disk.armReadGate("la lettura del caricamento")
        let loadTask = Task { await store.load() }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertTrue(alerts.isLoadBusy)
        gate.release()
        _ = await catalogValue(of: loadTask, "il caricamento")
        await catalogLetRun()
        XCTAssertEqual(store.completedCycles, 1, "nessun tentativo")
        XCTAssertFalse(store.isActiveRemembered, "il .active ricordato si dimentica")
        XCTAssertFalse(alerts.isLoadBusy)
        XCTAssertTrue(alerts.canShow, "la fila si mostra")
        let expectedKind: CatalogAlertKind? = brokenBacktracks ? .l2 : nil
        XCTAssertEqual(alerts.visible?.kind, expectedKind)
    }

    @MainActor
    func testT12_ActiveDuranteCaricamentoCheFinisceInTutto() async throws {
        try await checkActiveDuringLoadEnding(brokenBacktracks: false)
    }

    @MainActor
    func testT13_ActiveDuranteCaricamentoCheFinisceInSenzaBasi() async throws {
        try await checkActiveDuringLoadEnding(brokenBacktracks: true)
    }

    // MARK: A443 seguito-2 (2.1) — il tentativo parte solo dopo un ritorno vero dallo sfondo

    /// Il primo .active dell'avvio, a caricamento finito in niente: nessuna seconda lettura, nessun tentativo.
    @MainActor
    func testT14_ActiveSenzaBackgroundACaricamentoFinito() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(store.writeMode, .niente)
        store.sceneBecameActive()
        XCTAssertFalse(store.isCycleRunning, "nessun tentativo")
        XCTAssertFalse(store.isActiveRemembered, "e nessun .active ricordato")
        await catalogLetRun()
        XCTAssertEqual(store.completedCycles, 1)
        XCTAssertEqual(disk.reads(.songs), 1, "songs.json letto una volta sola")
    }

    /// .background, poi .active: il tentativo parte.
    @MainActor
    func testT15_BackgroundPoiActive() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        store.sceneEnteredBackground()
        XCTAssertFalse(store.isCycleRunning, "il .background da solo non fa partire niente")
        store.sceneBecameActive()
        XCTAssertTrue(store.isCycleRunning, "il tentativo parte")
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.completedCycles, 2)
        XCTAssertEqual(disk.reads(.songs), 2)
    }

    /// Due .active dopo un solo .background: un tentativo solo, sia a tentativo finito sia durante il tentativo.
    @MainActor
    func testT16_DueActiveDopoUnSoloBackground() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let gate = disk.armReadGate("la lettura del tentativo")
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneBecameActive()
        XCTAssertFalse(store.isActiveRemembered, "il secondo .active non conta")
        gate.release()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        store.sceneBecameActive()
        XCTAssertFalse(store.isCycleRunning, "neanche a tentativo finito")
        await catalogLetRun()
        XCTAssertEqual(store.completedCycles, 2, "un tentativo solo")
        XCTAssertEqual(disk.reads(.songs), 2)
    }

    /// Un .active durante il caricamento senza un .background prima: nessun .active ricordato, e la fila si
    /// riaccende alla fine del caricamento.
    @MainActor
    func testT17_ActiveDuranteIlCaricamentoSenzaBackground() async throws {
        let folder = try brokenSongsFolder()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory(),
                                           alerts: alerts)
        let gate = disk.armReadGate("la lettura del caricamento")
        let loadTask = Task { await store.load() }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneBecameActive()
        XCTAssertFalse(store.isActiveRemembered, "non si ricorda")
        gate.release()
        let report = await catalogValue(of: loadTask, "il caricamento")
        await catalogLetRun()
        XCTAssertEqual(report??.mode, .niente)
        XCTAssertEqual(report??.isRetry, false)
        XCTAssertEqual(store.completedCycles, 1, "nessun tentativo")
        XCTAssertFalse(alerts.isLoadBusy)
        XCTAssertEqual(alerts.visible?.kind, .l1)
    }

    // MARK: u) un gesto che non cambia la memoria salva lo stesso

    @MainActor
    func testU_GestoCheNonCambiaLaMemoriaSalva() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        await catalogTimed("store.load", nil) { await store.load() }
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.noChange()) }
        XCTAssertEqual(response, .salvato)
        XCTAssertEqual(disk.saveCount, 1)
    }

    // MARK: v) la memoria cambia prima del salvataggio

    @MainActor
    func testV_MemoriaPrimaDelSalvataggio() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let gate = disk.armWriteGate("il salvataggio scrive")
        let added = D.song("Subito")
        let task = Task { await store.perform(D.addSong(added)) }
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        XCTAssertTrue(memory.contents.songs.contains { $0.id == added.id }, "la memoria ha gia' la modifica")
        gate.release()
        let response = await catalogValue(of: task, "il salvataggio")
        XCTAssertEqual(response, .salvato)
    }

    // MARK: p) la cartella una volta

    @MainActor
    func testP_FornitoreUnaVoltaFraCaricamentoEDieciSalvataggi() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let calls = CatalogTestCounter()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), providerCalls: calls)
        await catalogTimed("store.load", nil) { await store.load() }
        for index in 0..<10 {
            let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Gesto \(index)"))) }
            XCTAssertEqual(response, .salvato)
        }
        XCTAssertEqual(calls.value, 1)
    }

    // MARK: q) il passo dell'import

    @MainActor
    func testQ_ImportConUnSalvataggioSolo() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory)
        await catalogTimed("store.load", nil) { await store.load() }
        let songs = [D.song("Importata 1"), D.song("Importata 2")]
        let show = D.setlist("Show importato", songIDs: songs.map(\.id))
        let backtrack = D.analyzedBacktrack("b.mp3")
        let outcome = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) { await store.performImport(songs: songs, setlists: [show], incomingBacktracks: [backtrack]) }
        XCTAssertEqual(outcome.response, .salvato)
        XCTAssertEqual(outcome.report.backtracksMerged, 1)
        XCTAssertEqual(disk.saveCount, 1, "un salvataggio solo")
        XCTAssertEqual(memory.contents.songs.count, 3)
        XCTAssertEqual(memory.contents.setlists.count, 2)
        XCTAssertEqual(memory.contents.backtracks.count, 2)
        XCTAssertEqual(folder.decodedSongs()?.count, 3)
        XCTAssertEqual(folder.decodedBacktracks()?.count, 2)
    }

    // MARK: s) la cartella che non si crea

    /// Che createDirectory fallisca sotto un file normale e' non misurato: la prova e' la misura.
    @MainActor
    func testS1_CartellaCheNonSiCreaAlCaricamento() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let parent = folder.root.appendingPathComponent("sopra", isDirectory: true)
        try Data("non una cartella".utf8).write(to: parent)
        let store = makeCatalogPersistence(folder: parent.appendingPathComponent("data", isDirectory: true),
                                           memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.songs, .illeggibile(.cartella))
        XCTAssertEqual(report?.setlists, .illeggibile(.cartella))
        XCTAssertEqual(report?.backtracks, .illeggibile(.cartella))
        XCTAssertEqual(report?.mode, .niente)
    }

    /// Che createDirectory fallisca sotto un file normale e' non misurato: la prova e' la misura.
    @MainActor
    func testS2_CartellaToltaPrimaDelSalvataggio() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let parent = folder.root.appendingPathComponent("sopra", isDirectory: true)
        let dataFolder = parent.appendingPathComponent("data", isDirectory: true)
        try FileManager.default.createDirectory(at: dataFolder, withIntermediateDirectories: true)
        try D.bytes(songs: [D.song("Uno")]).write(to: dataFolder.appendingPathComponent("songs.json"))
        try D.bytes(setlists: []).write(to: dataFolder.appendingPathComponent("setlists.json"))
        let store = makeCatalogPersistence(folder: dataFolder, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.mode, .tutto)
        try FileManager.default.removeItem(at: parent)
        try Data("non una cartella".utf8).write(to: parent)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Due"))) }
        guard case .nonSalvato(let failure) = response else {
            return XCTFail("atteso non-salvato, ricevuto \(response)")
        }
        XCTAssertEqual(failure.file, "cartella")
    }

    // MARK: w) l'elenco della cartella

    @MainActor
    func testW1_ElencoCheFallisce() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let disk = CatalogTestDisk()
        disk.setListFails(true)
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.songs, .illeggibile(.lettura))
        XCTAssertEqual(report?.setlists, .illeggibile(.lettura))
        XCTAssertEqual(report?.backtracks, .illeggibile(.lettura))
        XCTAssertEqual(report?.mode, .niente)
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Due"))) }
        XCTAssertEqual(response, .rifiutato(.libreriaNonCaricata))
        XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
    }

    @MainActor
    func testW2_ElencoRiuscitoEFileAssente() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, D.bytes(songs: [D.song("Uno")]))
        try folder.write(.setlists, D.bytes(setlists: []))
        let disk = CatalogTestDisk()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.backtracks, .assente)
        XCTAssertEqual(disk.reads(.backtracks), 0, "assente dall'elenco, non dalla lettura")
    }

    @MainActor
    func testW3_ElencoColNomeELetturaCheFallisce() async throws {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        let disk = CatalogTestDisk()
        disk.setReadFails([CatalogFile.songs.rawValue])
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        XCTAssertEqual(report?.songs, .illeggibile(.lettura), "mai assente")
        XCTAssertEqual(report?.mode, .niente)
    }

    // MARK: r) la coppia

    @MainActor
    private func checkPair(missing: CatalogFile?) async throws -> CatalogLoadReport? {
        let folder = try folderWithThreeFiles()
        defer { folder.remove() }
        if let missing { try FileManager.default.removeItem(at: folder.url(missing)) }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory())
        let report = await catalogTimed("store.load", nil) { await store.load() }
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(D.addSong(D.song("Nuova"))) }
        if report?.mode == .niente {
            XCTAssertEqual(response, .rifiutato(.libreriaNonCaricata))
            XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "byte invariati")
        }
        return report
    }

    @MainActor
    func testR1_SongsAssenteSetlistsBuono() async throws {
        let report = try await checkPair(missing: .songs)
        XCTAssertEqual(report?.songs, .illeggibile(.mancante))
        XCTAssertEqual(report?.mode, .niente)
        XCTAssertEqual(report?.readErrors.first, CatalogReadErrorLine(file: .songs, error: "-"))
    }

    @MainActor
    func testR2_SetlistsAssenteSongsBuono() async throws {
        let report = try await checkPair(missing: .setlists)
        XCTAssertEqual(report?.setlists, .illeggibile(.mancante))
        XCTAssertEqual(report?.mode, .niente)
    }

    @MainActor
    func testR3_BasiAssentiConGliAltriDueBuoni() async throws {
        let report = try await checkPair(missing: .backtracks)
        XCTAssertEqual(report?.backtracks, .assente)
        XCTAssertEqual(report?.mode, .tutto)
    }
}
