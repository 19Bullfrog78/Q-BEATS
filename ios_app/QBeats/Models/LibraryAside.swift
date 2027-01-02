import Foundation

// === A464 · FASE 1, MANDATO 6, PARTE B (15/12/2026) — LA LIBRERIA MESSA DA PARTE, I TEMPORANEI RIMASTI, IL NOME DEL BACKUP ===
// Le regole pure del mandato A464 (par. 2.2, 2.6, 2.8) stanno qui, in Models, per il banco (QBeatsTests compila solo
// QBeatsTests/ e QBeats/Models/). Niente SwiftUI, niente os: le righe di registro le scrive il negozio.
// Niente di quello che si mette da parte si toglie: si sposta, mai si copia e si toglie (par. 2.2). Nessuna riga di
// questo file toglie una cartella di MessiDaParte.

// MARK: - Il disco, passato da fuori

/// Gli spostamenti e le cartelle: il negozio passa `.live`; il banco ci mette uno spostamento che fallisce a comando.
struct LibraryFileSystem: Sendable {
    /// L'elenco dei nomi di una cartella.
    var listDirectory: @Sendable (_ directory: URL) throws -> [String]
    /// Se un elemento c'e' (file o cartella).
    var itemExists: @Sendable (_ url: URL) -> Bool
    /// Crea una cartella; con `intermediate` falso fallisce se c'e' gia'.
    var createDirectory: @Sendable (_ url: URL, _ intermediate: Bool) throws -> Void
    /// Sposta un elemento; fallisce se alla destinazione c'e' gia' qualcosa.
    var moveItem: @Sendable (_ from: URL, _ to: URL) throws -> Void
    /// Toglie un elemento. Lo usa solo la libreria nuova (par. 2.1 b), per i file vuoti che lei stessa ha appena scritto
    /// quando il suo salvataggio non riesce: mai un file dell'utente, mai una cartella di MessiDaParte.
    var removeItem: @Sendable (_ url: URL) throws -> Void

    init(listDirectory: @escaping @Sendable (_ directory: URL) throws -> [String],
         itemExists: @escaping @Sendable (_ url: URL) -> Bool,
         createDirectory: @escaping @Sendable (_ url: URL, _ intermediate: Bool) throws -> Void,
         moveItem: @escaping @Sendable (_ from: URL, _ to: URL) throws -> Void,
         removeItem: @escaping @Sendable (_ url: URL) throws -> Void = { url in
             try FileManager.default.removeItem(at: url)
         }) {
        self.listDirectory = listDirectory
        self.itemExists = itemExists
        self.createDirectory = createDirectory
        self.moveItem = moveItem
        self.removeItem = removeItem
    }

    static let live = LibraryFileSystem(
        listDirectory: { directory in try FileManager.default.contentsOfDirectory(atPath: directory.path) },
        itemExists: { url in FileManager.default.fileExists(atPath: url.path) },
        createDirectory: { url, intermediate in
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: intermediate)
        },
        moveItem: { from, to in try LibraryFileSystem.coordinatedMove(from: from, to: to) })

    /// Lo spostamento vero, coordinato come la scrittura dei file del catalogo (la cartella dei dati puo' stare nel
    /// contenitore iCloud, Store/QBeatsStore.swift, `resolveBaseURL`). La forma con due elementi, quello che si sposta
    /// «.forMoving» e la destinazione «.forReplacing»
    /// (https://developer.apple.com/documentation/foundation/nsfilecoordinator/coordinate(writingitemat:options:writingitemat:options:error:byaccessor:)),
    /// e, a spostamento fatto, `item(at:didMoveTo:)`
    /// (https://developer.apple.com/documentation/foundation/nsfilecoordinator/item(at:didmoveto:)). `moveItem` non
    /// sovrascrive: se alla destinazione c'e' gia' un elemento con lo stesso nome si ferma con un errore
    /// (https://developer.apple.com/documentation/foundation/filemanager/moveitem(at:to:)).
    static func coordinatedMove(from: URL, to: URL) throws {
        var coordinatorError: NSError?
        var moveError: Error?
        let coordinator = NSFileCoordinator()
        coordinator.coordinate(writingItemAt: from, options: .forMoving,
                               writingItemAt: to, options: .forReplacing,
                               error: &coordinatorError) { source, destination in
            do {
                try FileManager.default.moveItem(at: source, to: destination)
                coordinator.item(at: source, didMoveTo: destination)
            } catch {
                moveError = error
            }
        }
        if let error = coordinatorError ?? moveError { throw error }
    }
}

// MARK: - 2.2 · Mettere da parte la libreria

/// Uno spostamento fatto: il nome, da dove, dove.
struct LibraryAsideMove: Equatable, Sendable {
    let name: String
    let from: URL
    let to: URL
}

/// L'esito di una messa da parte. Tutto o niente: con un passo che fallisce gli spostamenti gia' fatti tornano al loro
/// posto (`undone`); quelli che non tornano (`notUndone`) restano dove sono, mai tolti.
enum LibraryAsideOutcome: Equatable, Sendable {
    /// Fatto. `folder` nil se non c'era niente da spostare (nessuna cartella nata).
    case done(folder: URL?, moves: [LibraryAsideMove])
    /// Non fatto: il passo, l'errore, i nomi tornati al loro posto e quelli che non sono tornati.
    case failed(step: String, error: String, undone: [String], notUndone: [String])

    var isDone: Bool {
        if case .done = self { return true }
        return false
    }
}

enum LibraryAsideRule {
    /// La cartella dentro la cartella dei dati: «MessiDaParte/<data>».
    static let parentFolderName = "MessiDaParte"
    /// La cartella delle basi (la stessa di `CatalogPersistence.backtracksFolderURL`).
    static let backtracksFolderName = "Backtracks"

    /// Che cosa si sposta e in che ordine: i file del catalogo chiesti che ci sono, nell'ordine di `files`, poi la
    /// cartella delle basi se c'e' ed e' chiesta.
    static func items(present: Set<String>, files: [CatalogFile], includeBacktracksFolder: Bool) -> [String] {
        var items = files.map(\.rawValue).filter { present.contains($0) }
        if includeBacktracksFolder && present.contains(backtracksFolderName) {
            items.append(backtracksFolderName)
        }
        return items
    }

    /// Il nome della cartella: la data nella forma di `SavedStateRecovery.asideStamp` («20261215-101500Z»); se c'e'
    /// gia', con «-2», «-3», … in coda.
    static func folderName(stamp: String, existing: Set<String>) -> String {
        guard existing.contains(stamp) else { return stamp }
        var attempt = 2
        while existing.contains("\(stamp)-\(attempt)") { attempt += 1 }
        return "\(stamp)-\(attempt)"
    }

    /// Crea «MessiDaParte» (se manca) e dentro la cartella nuova col nome libero; la rende.
    static func makeFolder(base: URL, stamp: String, fs: LibraryFileSystem) throws -> URL {
        let parent = base.appendingPathComponent(parentFolderName, isDirectory: true)
        try fs.createDirectory(parent, true)
        let existing = Set((try? fs.listDirectory(parent)) ?? [])
        let folder = parent.appendingPathComponent(folderName(stamp: stamp, existing: existing), isDirectory: true)
        // Senza cartelle intermedie: se il nome c'e' gia' (l'elenco non e' riuscito) fallisce, e niente si mescola.
        try fs.createDirectory(folder, false)
        return folder
    }
}

enum LibraryAside {
    /// Sposta `items` dalla cartella dei dati in una cartella nuova di MessiDaParte. Se uno spostamento fallisce, quelli
    /// gia' fatti tornano al loro posto, all'indietro. Gira fuori dal filo principale.
    static func perform(base: URL, items: [String], stamp: String, fs: LibraryFileSystem) -> LibraryAsideOutcome {
        guard !items.isEmpty else { return .done(folder: nil, moves: []) }
        let folder: URL
        do {
            folder = try LibraryAsideRule.makeFolder(base: base, stamp: stamp, fs: fs)
        } catch {
            return .failed(step: "cartella", error: String(describing: error), undone: [], notUndone: [])
        }
        var moves: [LibraryAsideMove] = []
        for name in items {
            let move = LibraryAsideMove(name: name, from: base.appendingPathComponent(name),
                                        to: folder.appendingPathComponent(name))
            do {
                try fs.moveItem(move.from, move.to)
                moves.append(move)
            } catch {
                let back = undo(moves, fs: fs)
                return .failed(step: name, error: String(describing: error), undone: back.undone,
                               notUndone: back.notUndone)
            }
        }
        return .done(folder: folder, moves: moves)
    }

    /// Rimette al loro posto gli spostamenti fatti, dall'ultimo al primo. Uno che non torna resta dov'e' (mai tolto).
    static func undo(_ moves: [LibraryAsideMove], fs: LibraryFileSystem) -> (undone: [String], notUndone: [String]) {
        var undone: [String] = []
        var notUndone: [String] = []
        for move in moves.reversed() {
            do {
                try fs.moveItem(move.to, move.from)
                undone.append(move.name)
            } catch {
                notUndone.append(move.name)
            }
        }
        return (undone, notUndone)
    }

    /// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.3; risposta al fermo, 1.1) — toglie una cartella solo se c'e' ed e'
    /// vuota (nessun elemento): la cartella delle basi creata dall'import del ripristino rifiutato. Una cartella con
    /// qualcosa dentro, o che non si legge, non si tocca. Gira fuori dal filo principale.
    static func removeIfEmpty(_ folder: URL, fs: LibraryFileSystem) -> LibraryEmptyFolderOutcome {
        guard FileManager.default.fileExists(atPath: folder.path) else { return .absent }
        guard let names = try? fs.listDirectory(folder) else { return .unreadable }
        guard names.isEmpty else { return .notEmpty }
        do {
            try fs.removeItem(folder)
            return .removed
        } catch {
            return .notRemoved
        }
    }

    /// La riga di registro dell'esito.
    static func logLine(road: String, _ outcome: LibraryAsideOutcome) -> String {
        switch outcome {
        case .done(let folder, let moves):
            let what = moves.isEmpty ? "-" : moves.map(\.name).joined(separator: ",")
            let whereTo = folder.map { "\(LibraryAsideRule.parentFolderName)/\($0.lastPathComponent)" } ?? "-"
            return "messa da parte strada:\(road) esito:fatta spostati:\(what) cartella:\(whereTo)"
        case .failed(let step, let error, let undone, let notUndone):
            let back = undone.isEmpty ? "-" : undone.joined(separator: ",")
            let left = notUndone.isEmpty ? "-" : notUndone.joined(separator: ",")
            return "messa da parte strada:\(road) esito:non-riuscita passo:\(step) errore:\(error) tornati:\(back) non-tornati:\(left)"
        }
    }
}

/// A464 SEGUITO 2 (seguito 2, 2.3) — che cosa e' successo alla cartella delle basi al ritorno del ripristino. Il testo
/// e' quello della riga di registro («cartella-basi:…»).
enum LibraryEmptyFolderOutcome: String, Equatable, Sendable {
    case absent = "assente"
    case removed = "vuota-tolta"
    case notEmpty = "non-vuota"
    case unreadable = "non-letta"
    case notRemoved = "vuota-non-tolta"

    /// Vero se la cartella non resta in mezzo al ritorno: non c'era, o era vuota ed e' stata tolta.
    var leavesNothing: Bool {
        self == .absent || self == .removed
    }
}

// MARK: - 2.6 · I temporanei dei salvataggi

enum CatalogTemporaryRule {
    /// La forma di un temporaneo nella cartella dei dati.
    enum Form: Equatable, Sendable {
        /// «.<nome del file>.<UUID>.tmp», da A464.
        case new(CatalogFile)
        /// «.<UUID>.tmp», di prima di A464.
        case old
    }

    /// Che cosa si fa di un temporaneo rimasto, all'avvio.
    enum Action: Equatable, Sendable {
        /// La sua destinazione non c'e': il temporaneo prende il suo posto (e' l'unica copia).
        case takesPlace(CatalogFile)
        /// Si mette da parte in MessiDaParte/<data>.
        case setAside
    }

    /// Il nome del temporaneo di un file: porta il file a cui appartiene.
    static func name(for file: CatalogFile, id: UUID = UUID()) -> String {
        ".\(file.rawValue).\(id.uuidString).tmp"
    }

    /// La forma di un nome; nil se non e' un temporaneo della scrittura del catalogo.
    static func form(of name: String) -> Form? {
        guard name.hasPrefix("."), name.hasSuffix(".tmp") else { return nil }
        let inner = String(name.dropFirst().dropLast(4))
        if UUID(uuidString: inner) != nil { return .old }
        for file in CatalogFile.allCases {
            let prefix = file.rawValue + "."
            if inner.hasPrefix(prefix), UUID(uuidString: String(inner.dropFirst(prefix.count))) != nil {
                return .new(file)
            }
        }
        return nil
    }

    /// I temporanei fra `names` (la cartella dei dati), in ordine di nome, con la loro sorte. Un temporaneo prende il
    /// posto del suo file solo se il file non c'e' e nessun temporaneo prima di lui l'ha gia' preso.
    static func decide(names: [String]) -> [(name: String, action: Action)] {
        var present = Set(names)
        var decisions: [(name: String, action: Action)] = []
        for name in names.sorted() {
            switch form(of: name) {
            case .none:
                continue
            case .some(.old):
                decisions.append((name: name, action: .setAside))
            case .some(.new(let file)):
                if present.contains(file.rawValue) {
                    decisions.append((name: name, action: .setAside))
                } else {
                    present.insert(file.rawValue)
                    decisions.append((name: name, action: .takesPlace(file)))
                }
            }
        }
        return decisions
    }

    /// All'avvio, prima della lettura: ogni temporaneo rimasto nella cartella dei dati (solo quella) va al posto del suo
    /// file o in MessiDaParte/<data>. Rende le righe di registro, una per temporaneo. Gira fuori dal filo principale.
    static func settleLeftovers(base: URL, stamp: String, fs: LibraryFileSystem) -> [String] {
        let names: [String]
        do {
            names = try fs.listDirectory(base)
        } catch {
            return ["temporanei rimasti: elenco non riuscito errore:\(error)"]
        }
        let decisions = decide(names: names)
        guard !decisions.isEmpty else { return [] }
        var lines: [String] = []
        var asideFolder: URL?
        for decision in decisions {
            let source = base.appendingPathComponent(decision.name)
            switch decision.action {
            case .takesPlace(let file):
                do {
                    try fs.moveItem(source, base.appendingPathComponent(file.rawValue))
                    lines.append("temporaneo rimasto nome:\(decision.name) esito:al-suo-posto file:\(file.rawValue)")
                } catch {
                    lines.append("temporaneo rimasto nome:\(decision.name) esito:non-spostato errore:\(error)")
                }
            case .setAside:
                do {
                    if asideFolder == nil {
                        asideFolder = try LibraryAsideRule.makeFolder(base: base, stamp: stamp, fs: fs)
                    }
                    guard let folder = asideFolder else { continue }
                    try fs.moveItem(source, folder.appendingPathComponent(decision.name))
                    lines.append("temporaneo rimasto nome:\(decision.name) esito:messo-da-parte cartella:\(LibraryAsideRule.parentFolderName)/\(folder.lastPathComponent)")
                } catch {
                    lines.append("temporaneo rimasto nome:\(decision.name) esito:non-spostato errore:\(error)")
                }
            }
        }
        return lines
    }
}

// MARK: - 2.8 · Il nome del backup

enum BackupFileName {
    /// «QBeats_AAAA-MM-GG_hh-mm-ss.qbeats», ora locale del telefono, cifre e calendario fissi (en_US_POSIX, gregoriano).
    /// A478 (31/12/2026; mandato A478, par. 3 d; CD020 §3, firmato da Mauro il 22/12) — con un nome,
    /// «Milano - AAAA-MM-GG_hh-mm-ss.qbeats». `name` e' quello scritto dall'utente; se tolti i segni non resta niente, il file
    /// si chiama come senza nome.
    static func make(date: Date, timeZone: TimeZone = .current, name: String? = nil) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd'_'HH-mm-ss"
        let stamp = formatter.string(from: date)
        let tail = " - \(stamp).qbeats"
        if let name, let head = fitted(cleaned(name), before: tail) { return head + tail }
        return "QBeats_\(stamp).qbeats"
    }

    /// Il nome senza i segni che un file non puo' avere sui telefoni e sui PC della band
    /// (https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file): «/ \ : |» diventano «-»; «* ? " < >» e i
    /// caratteri di controllo si tolgono. Solo la categoria Cc: quelli di formato (Cf) tengono insieme le emoji composte. Poi
    /// via gli spazi in testa e in coda e i punti in testa, finche' ce ne sono.
    private static func cleaned(_ name: String) -> String {
        var scalars: [Unicode.Scalar] = []
        for scalar in name.unicodeScalars {
            switch scalar {
            case "/", "\\", ":", "|": scalars.append("-")
            case "*", "?", "\"", "<", ">": continue
            default:
                if scalar.properties.generalCategory != .control { scalars.append(scalar) }
            }
        }
        let start = scalars.firstIndex { $0 != "." && !isSpace($0) } ?? scalars.endIndex
        var view = String.UnicodeScalarView()
        view.append(contentsOf: scalars[start...])
        return withoutTrailingSpaces(String(view))
    }

    /// Accorciato, a caratteri interi, finche' il nome intero del file sta nel limite; nil se non resta niente. Data, ora ed
    /// estensione non si toccano mai.
    private static func fitted(_ name: String, before tail: String) -> String? {
        var head = name
        while !head.isEmpty, !fits(head + tail) { head.removeLast() }
        head = withoutTrailingSpaces(head)
        return head.isEmpty ? nil : head
    }

    /// La forma piu' lunga fra quella scritta e quella scomposta, come `BackupBaseFiles.temporaryNameFits`.
    private static func fits(_ fileName: String) -> Bool {
        max(fileName.utf8.count, fileName.decomposedStringWithCanonicalMapping.utf8.count) <= BackupBaseFiles.maximumNameBytes
    }

    private static func withoutTrailingSpaces(_ name: String) -> String {
        var scalars = name.unicodeScalars
        while let last = scalars.last, isSpace(last) { scalars.removeLast() }
        return String(scalars)
    }

    private static func isSpace(_ scalar: Unicode.Scalar) -> Bool {
        CharacterSet.whitespacesAndNewlines.contains(scalar)
    }
}
