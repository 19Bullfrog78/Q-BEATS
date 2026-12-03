import XCTest
import Darwin

// === A448 · FASE 1, MANDATO 3, COMMIT 0 — LA MISURA DEI TEMPI DELLE PROVE DEL CATALOGO (03/12/2026) ===
// Solo misura, solo nel banco: dove vanno i secondi delle prove lente sulla CI (mandato par. 2.11; seguito 1, D2).
// Righe «[A448][TEMPI]» nel registro della run, coi secondi dall'inizio della prima prova del catalogo:
// - ogni passo sopra 0,2 s, appena finito; alla fine di ogni prova il riassunto di tutti i suoi passi;
// - il battito: due fili con due priorita' (utility, quella dei Task del negozio, e utente) che dormono 50 ms e
//   scrivono e leggono un file piccolo, e uno che scrive col coordinatore; ogni 5 s il peggiore e il carico della
//   macchina. Se il battito va piano anche lui, il tempo non sta nella prova.
// La lettura e la scrittura col coordinatore sono copiate da CatalogDiskIO (coordinatedRead, coordinatedWrite) con gli
// orologi in mezzo: servono a separare l'attesa del coordinatore dai byte e dalla sostituzione.

final class CatalogTiming: @unchecked Sendable {
    static let shared = CatalogTiming()

    private struct Total {
        var count = 0
        var wall = 0.0
        var cpu = 0.0
        var worst = 0.0
    }

    private let lock = NSLock()
    private let origin = CatalogTiming.now()
    private var test = "-"
    private var testStart = 0.0
    private var totals: [String: Total] = [:]
    private var order: [String] = []
    private var pendingRequest: Double?
    private var lastDiskEnd: Double?
    private var heartbeatStarted = false

    static func now() -> Double { Double(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)) / 1_000_000_000 }
    static func cpu() -> Double { Double(clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID)) / 1_000_000_000 }

    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private static func text(_ value: Double) -> String { String(format: "%.3f", value) }

    func line(_ text: String) {
        let stamp = CatalogTiming.text(CatalogTiming.now() - origin)
        print("[A448][TEMPI] t=\(stamp) \(text)")
        fflush(stdout)
    }

    // MARK: la prova

    func begin(_ name: String) {
        let first: Bool = locked {
            test = name
            testStart = CatalogTiming.now()
            totals = [:]
            order = []
            pendingRequest = nil
            lastDiskEnd = nil
            return !heartbeatStarted
        }
        if first { line("inizio della misura cpu:\(ProcessInfo.processInfo.activeProcessorCount)") }
        line("prova \(name) inizio")
    }

    func end() {
        let (name, wall, rows): (String, Double, [String]) = locked {
            let rows = order.map { key -> String in
                let total = totals[key] ?? Total()
                return "\(key) n:\(total.count) s:\(CatalogTiming.text(total.wall)) "
                    + "cpu:\(CatalogTiming.text(total.cpu)) peggio:\(CatalogTiming.text(total.worst))"
            }
            return (test, CatalogTiming.now() - testStart, rows)
        }
        line("prova \(name) fine s:\(CatalogTiming.text(wall)) | " + rows.joined(separator: " | "))
    }

    // MARK: i passi

    func add(_ step: String, wall: Double, cpu: Double) {
        locked {
            if totals[step] == nil { order.append(step) }
            var total = totals[step] ?? Total()
            total.count += 1
            total.wall += wall
            total.cpu += cpu
            total.worst = max(total.worst, wall)
            totals[step] = total
        }
        if wall > 0.2 {
            line("passo \(step) s:\(CatalogTiming.text(wall)) cpu:\(CatalogTiming.text(cpu)) "
                 + "priorita:\(qos_class_self().rawValue)")
        }
    }

    @discardableResult
    func step<T>(_ name: String, _ body: () throws -> T) rethrows -> T {
        let wall = CatalogTiming.now()
        let cpu = CatalogTiming.cpu()
        defer { add(name, wall: CatalogTiming.now() - wall, cpu: CatalogTiming.cpu() - cpu) }
        return try body()
    }

    /// La prova chiede qualcosa alla classe: da qui si conta l'attesa di un filo libero.
    func request() {
        locked { pendingRequest = CatalogTiming.now() }
    }

    /// Il primo lavoro fuori dal filo principale dopo una richiesta.
    func offMainBegins(_ what: String) {
        let wait: Double? = locked {
            let asked = pendingRequest
            pendingRequest = nil
            return asked.map { CatalogTiming.now() - $0 }
        }
        if let wait { add("attesa-del-filo(\(what))", wall: wait, cpu: 0) }
    }

    func diskEnds() {
        locked { lastDiskEnd = CatalogTiming.now() }
    }

    /// La risposta e' tornata alla prova: quanto dopo l'ultimo lavoro sul disco.
    func answer() {
        let wait: Double? = locked {
            let ended = lastDiskEnd
            lastDiskEnd = nil
            return ended.map { CatalogTiming.now() - $0 }
        }
        if let wait { add("ritorno-alla-prova", wall: wait, cpu: 0) }
    }

    // MARK: il disco, coi passi misurati

    static func list(_ directory: URL) throws -> [String] {
        shared.offMainBegins("elenco")
        defer { shared.diskEnds() }
        return try shared.step("elenco") { try CatalogDiskIO.live.listDirectory(directory) }
    }

    static func read(_ url: URL) -> CatalogFileReadResult {
        defer { shared.diskEnds() }
        var result = CatalogFileReadResult.readFailed("accesso coordinato non eseguito")
        var coordinatorError: NSError?
        let entered = now()
        let enteredCPU = cpu()
        let coordinator = NSFileCoordinator()
        coordinator.coordinate(readingItemAt: url, options: [], error: &coordinatorError) { readURL in
            shared.add("lettura-coordinatore", wall: now() - entered, cpu: cpu() - enteredCPU)
            do {
                result = .data(try shared.step("lettura-byte") { try Data(contentsOf: readURL) })
            } catch {
                result = .readFailed(String(describing: error))
            }
        }
        if let error = coordinatorError { return .coordinatorFailed(String(describing: error)) }
        return result
    }

    static func write(_ data: Data, to url: URL, removeTemporaryIfDestinationGone: Bool,
                      replace: CatalogDiskIO.ReplaceStep) -> CatalogFileWriteResult {
        shared.offMainBegins("scrittura")
        defer { shared.diskEnds() }
        var result = CatalogFileWriteResult.failed(error: "accesso coordinato non eseguito",
                                                   temporaryLeft: nil, originalLocation: nil)
        var coordinatorError: NSError?
        let entered = now()
        let enteredCPU = cpu()
        let coordinator = NSFileCoordinator()
        coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &coordinatorError) { writeURL in
            shared.add("scrittura-coordinatore", wall: now() - entered, cpu: cpu() - enteredCPU)
            let tempURL = writeURL.deletingLastPathComponent()
                .appendingPathComponent(".\(UUID().uuidString).tmp")
            do {
                try shared.step("scrittura-temporaneo") { try data.write(to: tempURL) }
                try shared.step("scrittura-sostituzione") { try replace(writeURL, tempURL) }
                result = .written
            } catch {
                let left = CatalogDiskIO.settleTemporary(tempURL, destination: writeURL,
                                                         removeIfDestinationGone: removeTemporaryIfDestinationGone)
                result = .failed(error: String(describing: error), temporaryLeft: left,
                                 originalLocation: CatalogDiskIO.originalLocation(of: error))
            }
        }
        if let error = coordinatorError {
            return .failed(error: String(describing: error), temporaryLeft: nil, originalLocation: nil)
        }
        return result
    }

    static let live = CatalogDiskIO(
        listDirectory: { directory in try CatalogTiming.list(directory) },
        readFile: { file in CatalogTiming.read(file) },
        writeFile: { data, destination, removeTemporaryIfDestinationGone, replace in
            CatalogTiming.write(data, to: destination,
                                removeTemporaryIfDestinationGone: removeTemporaryIfDestinationGone, replace: replace)
        },
        replaceItem: { destination, temporary in try CatalogDiskIO.live.replaceItem(destination, temporary) })

    // MARK: il battito

    func startHeartbeat() {
        let start: Bool = locked {
            if heartbeatStarted { return false }
            heartbeatStarted = true
            return true
        }
        guard start else { return }
        let beats: [(String, QualityOfService, Bool)] = [
            ("utility", .utility, false), ("utente", .userInitiated, false), ("utente-coordinatore", .userInitiated, true),
        ]
        for (name, quality, coordinated) in beats {
            let thread = Thread { CatalogTiming.shared.beat(name, coordinated: coordinated) }
            thread.qualityOfService = quality
            thread.start()
        }
    }

    private func beat(_ name: String, coordinated: Bool) {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("qbeats_battito_\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("battito.json")
        let bytes = Data(repeating: 65, count: 512)
        let finish = CatalogTiming.now() + 240
        while CatalogTiming.now() < finish {
            let window = CatalogTiming.now()
            var rounds = 0
            var worstSleep = 0.0
            var worstFile = 0.0
            repeat {
                let before = CatalogTiming.now()
                usleep(50_000)
                worstSleep = max(worstSleep, CatalogTiming.now() - before - 0.05)
                let work = CatalogTiming.now()
                if coordinated {
                    _ = CatalogDiskIO.coordinatedWrite(bytes, to: file, removeTemporaryIfDestinationGone: true,
                                                       replace: CatalogDiskIO.live.replaceItem)
                } else {
                    try? bytes.write(to: file)
                    _ = try? Data(contentsOf: file)
                }
                worstFile = max(worstFile, CatalogTiming.now() - work)
                rounds += 1
            } while CatalogTiming.now() - window < 5
            var load = [0.0, 0.0, 0.0]
            _ = getloadavg(&load, 3)
            line("battito \(name) giri:\(rounds) ritardo-del-sonno:\(CatalogTiming.text(worstSleep)) "
                 + "file:\(CatalogTiming.text(worstFile)) carico:\(CatalogTiming.text(load[0]))")
        }
    }
}
