import XCTest

// === A443 · FASE 1, MANDATO 1 — i supporti delle prove del catalogo (par. 5 del mandato) ===
// File veri in una cartella temporanea nuova per ogni prova, tolta alla fine; la memoria e' un contenitore di prova;
// la lettura, la scrittura, l'elenco della cartella e il passo di replaceItem si sostituiscono con quelli di
// `CatalogTestDisk`, che falliscono a comando, aspettano un segnale della prova o contano. Ogni attesa ha un tempo
// massimo: una rottura che blocca fa cadere la prova col suo nome invece di fermare la run.

/// La cartella di una prova: `root/data` e' la cartella dei dati.
final class CatalogTestFolder {
    let root: URL
    let data: URL

    init() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("qbeats_catalog_\(UUID().uuidString)", isDirectory: true)
        data = root.appendingPathComponent("data", isDirectory: true)
        try FileManager.default.createDirectory(at: data, withIntermediateDirectories: true)
    }

    func remove() {
        try? FileManager.default.removeItem(at: root)
    }

    func url(_ file: CatalogFile) -> URL {
        data.appendingPathComponent(file.rawValue)
    }

    func write(_ file: CatalogFile, _ bytes: Data) throws {
        try bytes.write(to: url(file))
    }

    func bytes(_ file: CatalogFile) -> Data? {
        try? Data(contentsOf: url(file))
    }

    /// I nomi nella cartella dei dati, in ordine.
    func names() -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: data.path)) ?? []).sorted()
    }

    /// I file temporanei della scrittura (`.<UUID>.tmp`; da A464 `.<nome del file>.<UUID>.tmp`) rimasti nella cartella dei
    /// dati.
    func temporaryFiles() -> [String] {
        names().filter { $0.hasPrefix(".") && $0.hasSuffix(".tmp") }
    }

    func decodedSongs() -> [Song]? {
        guard let stored = bytes(.songs) else { return nil }
        return try? CatalogTestData.decoder().decode([Song].self, from: stored)
    }

    func decodedSetlists() -> [Setlist]? {
        guard let stored = bytes(.setlists) else { return nil }
        return try? CatalogTestData.decoder().decode([Setlist].self, from: stored)
    }

    func decodedBacktracks() -> [BacktrackFile]? {
        guard let stored = bytes(.backtracks) else { return nil }
        return try? CatalogTestData.decoder().decode([BacktrackFile].self, from: stored)
    }
}

enum CatalogTestData {
    static func song(_ name: String) -> Song {
        Song(id: UUID(), name: name, sections: [], countIn: 0, backtrackFilename: nil)
    }

    static func setlist(_ name: String, songIDs: [UUID] = []) -> Setlist {
        Setlist(id: UUID(), name: name, date: Date(timeIntervalSince1970: 1_700_000_000), songIDs: songIDs)
    }

    static func analyzedBacktrack(_ filename: String) -> BacktrackFile {
        BacktrackFile(filename: filename, tempoMap: [TempoPoint(sampleOffset: 0, bpm: 120)],
                      tempoMapSampleRate: 48_000, tempoMapConfidence: 0.9,
                      tempoMapAnalyzedAt: Date(timeIntervalSince1970: 1_700_000_000))
    }

    static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    static func bytes(songs: [Song]) throws -> Data {
        try CatalogDiskIO.encode(.songs, from: CatalogContents(songs: songs))
    }

    static func bytes(setlists: [Setlist]) throws -> Data {
        try CatalogDiskIO.encode(.setlists, from: CatalogContents(setlists: setlists))
    }

    static func bytes(backtracks: [BacktrackFile]) throws -> Data {
        try CatalogDiskIO.encode(.backtracks, from: CatalogContents(backtracks: backtracks))
    }

    /// La risposta e l'esito dell'import che `catalogTimed` rende se la chiamata non torna in tempo (la prova e'
    /// gia' caduta per il tempo scaduto).
    static let timedOut = CatalogGateResponse.nonSalvato(CatalogSaveFailure(file: "tempo scaduto", error: "-",
                                                                            temporaryLeft: nil, originalLocation: nil))
    static let timedOutImport = CatalogImportOutcome(response: timedOut,
                                                     report: CatalogImportReport(backtracksMerged: -1))

    /// I byte di un JSON rotto.
    static let brokenJSON = Data("[{\"id\": \"non e' un catalogo\"".utf8)

    static func addSong(_ song: Song) -> CatalogChange {
        CatalogChange(gesture: "addSong", kind: .songsAndShows) { contents in
            contents.songs.append(song)
            return .applied
        }
    }

    static func addSetlist(_ setlist: Setlist) -> CatalogChange {
        CatalogChange(gesture: "addSetlist", kind: .songsAndShows) { contents in
            contents.setlists.append(setlist)
            return .applied
        }
    }

    /// Un cambio col segno «tocca le basi».
    static func addBacktrack(_ backtrack: BacktrackFile) -> CatalogChange {
        CatalogChange(gesture: "upsertBacktrack", kind: .backtracks) { contents in
            contents.backtracks.append(backtrack)
            return .applied
        }
    }

    /// Un cambio che dice un id che non c'e' (come updateSong o updateSetlist con un id sconosciuto).
    static func missing(_ reason: CatalogRejection) -> CatalogChange {
        CatalogChange(gesture: reason == .canzoneAssente ? "updateSong" : "updateSetlist",
                      kind: .songsAndShows) { _ in
            .rejected(reason)
        }
    }

    /// Un cambio che non cambia la memoria (come deleteSong di un id che non c'e').
    static func noChange() -> CatalogChange {
        CatalogChange(gesture: "deleteSong", kind: .songsAndShows) { contents in
            contents.songs.removeAll { $0.id == UUID() }
            return .applied
        }
    }
}

extension CatalogPersistence {
    /// A472 (22/12/2026) — l'import di sole voci nuove, com'era la firma prima di A472: le prove che non guardano le
    /// sostituzioni la chiamano ancora cosi'.
    func performImport(songs: [Song], setlists: [Setlist],
                       incomingBacktracks: [BacktrackFile]) async -> CatalogImportOutcome {
        await performImport(CatalogImportRequest(
            songs: songs, replacingSongIDs: [], setlists: setlists, replacingSetlistIDs: [],
            backupSongNames: Dictionary(songs.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first }),
            backtracks: incomingBacktracks))
    }
}

/// La memoria di prova: il contenitore che sta al posto delle @Published del negozio.
@MainActor
final class CatalogTestMemory {
    var contents = CatalogContents()

    /// Cattura forte: le prove creano la memoria anche in linea (`memory: CatalogTestMemory()`), e la classe di
    /// Models deve tenerla viva (la memoria non tiene la classe: nessun ciclo).
    var access: CatalogMemoryAccess {
        CatalogMemoryAccess(read: { self.contents },
                            write: { newContents in self.contents = newContents })
    }
}

/// Il registro di prova: gli eventi che il negozio scriverebbe con os_log.
@MainActor
final class CatalogTestLog {
    var events: [CatalogLogEvent] = []
}

/// A448 (03/12/2026, mandato par. 2.11) — la preparazione unica delle prove del catalogo, fuori dal loro tempo: la prima
/// volta che il processo usa NSFileCoordinator nel simulatore appena acceso della CI la chiamata ha preso 8,7 s a priorita'
/// utility e 9,8 s a priorita' utente, nello stesso momento (run 917, commit 3f5205e0, riga «lettura-coordinatore» di
/// testO2b e riga «battito utente-coordinatore»); dopo, a priorita' utente, al massimo 3,0 s. Una scrittura e una lettura
/// vere, a priorita' utente, in una cartella sua; il suo tempo massimo e' a parte (240 s) e il tempo preso si scrive nel
/// registro della run.
enum CatalogTestPreparation {
    /// Una volta sola per processo, dal setUp di ogni classe del catalogo.
    static func run() { _ = once }

    private static let once: Void = {
        let begin = Date()
        let done = DispatchSemaphore(value: 0)
        let thread = Thread {
            let folder = FileManager.default.temporaryDirectory
                .appendingPathComponent("qbeats_preparazione_\(UUID().uuidString)", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let file = folder.appendingPathComponent(CatalogFile.songs.rawValue)
            _ = CatalogDiskIO.coordinatedWrite(Data("[]".utf8), to: file, removeTemporaryIfDestinationGone: true,
                                               replace: CatalogDiskIO.live.replaceItem)
            _ = CatalogDiskIO.coordinatedRead(file)
            try? FileManager.default.removeItem(at: folder)
            done.signal()
        }
        thread.qualityOfService = .userInitiated
        thread.start()
        let finished = done.wait(timeout: .now() + 240) == .success
        let seconds = String(format: "%.3f", Date().timeIntervalSince(begin))
        print("[A448] preparazione delle prove del catalogo: \(finished ? "fatta" : "TEMPO SCADUTO") in \(seconds) s")
    }()
}

/// Un segnale della prova: chi lo incontra lo segna (`started`) e aspetta `release()` (al massimo 10 s).
final class CatalogTestGate: @unchecked Sendable {
    let started: XCTestExpectation
    private let semaphore = DispatchSemaphore(value: 0)

    init(_ description: String) {
        started = XCTestExpectation(description: description)
    }

    func blockHere() {
        started.fulfill()
        _ = semaphore.wait(timeout: .now() + 10)
    }

    func release() {
        semaphore.signal()
    }
}

/// Un evento di scrittura di un file intero.
struct CatalogTestWrite {
    let file: String
    let data: Data
    let begin: Int
    let end: Int
}

/// Il disco di prova. Senza comandi si comporta come quello vero (`CatalogDiskIO.live`), che chiama dentro.
final class CatalogTestDisk: @unchecked Sendable {
    private let lock = NSLock()
    private var sequence = 0
    private var _listFails = false
    private var _readFails: Set<String> = []
    private var _reads: [String: Int] = [:]
    private var _activeReads = 0
    private var _maxActiveReads = 0
    private var _readGate: CatalogTestGate?
    private var _writeGate: CatalogTestGate?
    private var _writes: [CatalogTestWrite] = []
    private var _replaceFails: Set<String> = []
    private var _replaceRemovesDestination = false
    private var _replaceOriginalLocation: URL?
    private var _replaced: [String] = []

    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    // MARK: comandi

    func setListFails(_ fails: Bool) { locked { _listFails = fails } }
    func setReadFails(_ files: Set<String>) { locked { _readFails = files } }
    func setReplaceFails(_ files: Set<String>, removingDestination: Bool = false, originalLocation: URL? = nil) {
        locked {
            _replaceFails = files
            _replaceRemovesDestination = removingDestination
            _replaceOriginalLocation = originalLocation
        }
    }

    /// La prossima lettura, dopo aver letto i byte, aspetta il segnale.
    func armReadGate(_ description: String) -> CatalogTestGate {
        let gate = CatalogTestGate(description)
        locked { _readGate = gate }
        return gate
    }

    /// La prossima scrittura di un file aspetta il segnale prima di scrivere.
    func armWriteGate(_ description: String) -> CatalogTestGate {
        let gate = CatalogTestGate(description)
        locked { _writeGate = gate }
        return gate
    }

    // MARK: letture della prova

    func reads(_ file: CatalogFile) -> Int { locked { _reads[file.rawValue] ?? 0 } }
    var maxActiveReads: Int { locked { _maxActiveReads } }
    var writes: [CatalogTestWrite] { locked { _writes } }
    var replaced: [String] { locked { _replaced } }

    /// Quanti salvataggi hanno scritto: ogni salvataggio scrive songs.json per primo.
    var saveCount: Int { writes.filter { $0.file == CatalogFile.songs.rawValue }.count }

    // MARK: il disco

    var io: CatalogDiskIO {
        CatalogDiskIO(
            listDirectory: { [self] directory in try self.list(directory) },
            readFile: { [self] file in self.read(file) },
            // A464 (mandato A464, par. 2.6): il temporaneo arriva gia' scritto; qui il suo replaceItem, come prima contato.
            writeFile: { [self] data, destination, temporary, removeTemporaryIfDestinationGone, replace in
                self.write(data, destination, temporary, removeTemporaryIfDestinationGone, replace)
            },
            replaceItem: { [self] destination, temporary in try self.replace(destination, temporary) })
    }

    private func list(_ directory: URL) throws -> [String] {
        if locked({ _listFails }) {
            throw NSError(domain: "QBeatsTests.list", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "elenco fallito a comando"])
        }
        return try CatalogDiskIO.live.listDirectory(directory)
    }

    private func read(_ file: URL) -> CatalogFileReadResult {
        let name = file.lastPathComponent
        let fails: Bool = locked {
            _reads[name, default: 0] += 1
            _activeReads += 1
            _maxActiveReads = max(_maxActiveReads, _activeReads)
            return _readFails.contains(name)
        }
        defer { locked { _activeReads -= 1 } }
        if fails { return .readFailed("lettura fallita a comando") }
        let result = CatalogDiskIO.coordinatedRead(file)
        let gate: CatalogTestGate? = locked {
            let gate = _readGate
            _readGate = nil
            return gate
        }
        gate?.blockHere()
        return result
    }

    private func write(_ data: Data, _ destination: URL, _ temporary: URL, _ removeTemporaryIfDestinationGone: Bool,
                       _ replace: CatalogDiskIO.ReplaceStep) -> CatalogFileWriteResult {
        let begin: Int = locked {
            sequence += 1
            return sequence
        }
        let gate: CatalogTestGate? = locked {
            let gate = _writeGate
            _writeGate = nil
            return gate
        }
        gate?.blockHere()
        let result = CatalogDiskIO.coordinatedWrite(data, to: destination,
                                                    removeTemporaryIfDestinationGone: removeTemporaryIfDestinationGone,
                                                    replace: replace, temporary: temporary)
        locked {
            sequence += 1
            _writes.append(CatalogTestWrite(file: destination.lastPathComponent, data: data,
                                            begin: begin, end: sequence))
        }
        return result
    }

    private func replace(_ destination: URL, _ temporary: URL) throws {
        let name = destination.lastPathComponent
        let (fails, removes, original): (Bool, Bool, URL?) = locked {
            _replaced.append(name)
            return (_replaceFails.contains(name), _replaceRemovesDestination, _replaceOriginalLocation)
        }
        if fails {
            if removes { try? FileManager.default.removeItem(at: destination) }
            var userInfo: [String: Any] = [NSLocalizedDescriptionKey: "replaceItem fallito a comando"]
            if let original { userInfo["NSFileOriginalItemLocationKey"] = original as NSURL }
            throw NSError(domain: "QBeatsTests.replace", code: 1, userInfo: userInfo)
        }
        try CatalogDiskIO.live.replaceItem(destination, temporary)
    }
}

/// Il conto delle chiamate al fornitore della cartella.
final class CatalogTestCounter: @unchecked Sendable {
    private let lock = NSLock()
    private var _value = 0
    func increment() { lock.lock(); _value += 1; lock.unlock() }
    var value: Int { lock.lock(); defer { lock.unlock() }; return _value }
}

@MainActor
final class CatalogTestBox<T> {
    var value: T?
}

extension XCTestCase {
    /// Il negozio di prova: la classe di Models con la memoria, il registro e la fila di prova.
    @MainActor
    func makeCatalogPersistence(folder: URL, io: CatalogDiskIO = .live, memory: CatalogTestMemory,
                                alerts: CatalogAlertQueue? = nil, log: CatalogTestLog? = nil,
                                providerCalls: CatalogTestCounter? = nil,
                                files: LibraryFileSystem = .live) -> CatalogPersistence {
        CatalogPersistence(
            folderProvider: {
                providerCalls?.increment()
                return folder
            },
            io: io,
            memory: memory.access,
            alerts: alerts,
            diskPriority: .userInitiated,   // A448: la priorita' del banco (CatalogPersistence.diskPriority)
            log: { event in log?.events.append(event) },
            files: files)   // A464: gli spostamenti delle messe da parte (uno che fallisce a comando, nel banco)
    }

    /// A464 (mandato A464, par. 2.5) — aspetta che le riletture di backtracks.json finite siano almeno `count`, con un
    /// tempo massimo di 60 s (come le altre attese del banco): una rottura fa cadere la prova col suo nome.
    @MainActor
    func waitForBacktracksRereads(_ store: CatalogPersistence, _ count: Int,
                                  file: StaticString = #filePath, line: UInt = #line) async {
        let deadline = Date().addingTimeInterval(60)
        while store.completedBacktracksRereads < count {
            guard Date() < deadline else {
                XCTFail("la rilettura di backtracks.json non e' finita in 60 s", file: file, line: line)
                return
            }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }

    /// A443 seguito-2 — il tempo massimo per l'inizio di una lettura fermata da `armReadGate` (`gate.started`): lo
    /// stesso dei 60 s qui sotto (la causa delle cadute e la cura: A448, qui sotto). Con 5 s la run 46176007268 e' caduta su testO6d
    /// (attesa scaduta, il resto della prova passato; nella stessa run testO2b ha preso 14,8 s contro 0,57 s della run 46129555146).
    var catalogGateTimeout: TimeInterval { 60 }

    /// Il valore di un Task, con un tempo massimo di XCTest.
    @MainActor
    /// Il tempo massimo di base e' 60 s: nel simulatore della CI la prima lettura di file di una run ha preso fino a
    /// 33 s (testB, run 46121768849; testO2b 22,8 s, run 46123663056; con 10 s la run 46125462401 e' caduta su testO2b).
    /// ⚠️ CORRETTO A448 (03/12/2026, mandato par. 2.11): la causa, misurata, non era la prima lettura da sola. Il runner e'
    /// sovraccarico (carico 69-456 su 3 processori, run 917) e il negozio leggeva e scriveva a priorita' utility, che li'
    /// aspetta: fino a 22,6 s per un file piccolo, contro 0,13 s a priorita' utente. Curato con la priorita' del banco e
    /// con la preparazione unica (CatalogTestPreparation); i 60 s restano.
    func catalogValue<T: Sendable>(of task: Task<T, Never>, _ what: String,
                                   timeout: TimeInterval = 60) async -> T? {
        let done = XCTestExpectation(description: what)
        let box = CatalogTestBox<T>()
        Task { @MainActor in
            box.value = await task.value
            done.fulfill()
        }
        await fulfillment(of: [done], timeout: timeout)
        return box.value
    }

    /// Una chiamata alla classe di Models con un tempo massimo di XCTest (A443, nota CORREGGERE 1 del verificatore
    /// B2): se non torna entro `timeout`, `fulfillment` fa cadere la prova col suo nome e si usa `fallback`.
    @MainActor
    @discardableResult
    func catalogTimed<T: Sendable>(_ what: String, _ fallback: T, timeout: TimeInterval = 60,
                                   _ body: @escaping @MainActor () async -> T) async -> T {
        let task = Task { @MainActor in await body() }
        return await catalogValue(of: task, what, timeout: timeout) ?? fallback
    }

    /// Aspetta che una condizione sul filo principale diventi vera, al massimo `timeout` secondi.
    @MainActor
    @discardableResult
    func catalogWaitUntil(_ what: String, timeout: TimeInterval = 5,
                          _ condition: @escaping @MainActor () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                XCTFail("tempo scaduto: \(what)")
                return false
            }
            try? await Task.sleep(nanoseconds: 5_000_000)
        }
        return true
    }

    /// Lascia girare il filo principale per un po' (i Task appena creati partono).
    @MainActor
    func catalogLetRun() async {
        for _ in 0..<20 { await Task.yield() }
        try? await Task.sleep(nanoseconds: 50_000_000)
    }
}
