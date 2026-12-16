#if DEBUG
import Foundation
import CryptoKit

// === A443 SEGUITO-1 (28/11/2026) — LO STRUMENTO DI PROVA DEI FILE DEL CATALOGO, SOLO DEBUG ===
// Serve per la prova sul telefono di A443: sul telefono un file del catalogo non si rompe da fuori (l'app non apre
// la sua cartella a iMazing). Mette da parte i file veri in una sottocartella, rompe un file alla volta, mostra lo
// stato dei file e rimette i file veri.
// ⚠️ QUESTE SCRITTURE PASSANO FUORI DAL CANCELLO APPOSTA (Models/CatalogPersistence.swift, `perform`): sono uno
// strumento di prova solo DEBUG. Non toccano la memoria del negozio e non chiamano nessun suo metodo che cambia il
// catalogo. Lavorano solo nella cartella dei dati che il negozio ha scelto al caricamento (la ricevono come URL:
// qui non si ricalcola mai la cartella). Tutte le funzioni sono pure sul FileManager e su quell'URL, e girano fuori
// dal filo principale (DebugView le chiama in un Task.detached).

/// I quattro modi di rompere un file.
enum CatalogTestBenchCase: String, CaseIterable, Sendable {
    case songsEmpty         // 2a · songs.json di 0 byte
    case songsBroken        // 2b · songs.json con JSON non valido
    case setlistsRemoved    // 2c · setlists.json tolto (solo se songs.json c'e')
    case backtracksBroken   // 2d · backtracks.json con JSON non valido (solo con songs.json e setlists.json)
    /// A464 (mandato A464, par. 2.9) — 2e · Temporaneo rimasto: con songs.json e setlists.json presenti, scrive
    /// «.songs.json.<UUID>.tmp» col contenuto di songs.json e toglie songs.json (come un replaceItem fallito con la
    /// destinazione sparita). Alla riapertura il par. 2.6 deve rimettere songs.json, senza L1.
    case leftoverTemporary
}

enum CatalogTestBenchAction: Equatable, Sendable {
    case refresh
    case setAside
    case breakFile(CatalogTestBenchCase)
    case restore
    case removeCopy
}

/// L'esito di un'azione: fatta o rifiutata, con un testo.
struct CatalogTestBenchOutcome: Equatable, Sendable {
    let done: Bool
    let text: String
}

/// La copia messa da parte: i byte dei file copiati e i nomi in assenti.txt.
/// A464 (par. 2.9) — una base della cartella delle basi: il nome, i byte, lo sha256 corto.
struct CatalogTestBenchBase: Equatable, Sendable {
    let name: String
    let bytes: Int
    let hash: String
}

/// A464 (par. 2.9) — la cartella delle basi registrata a «1».
enum CatalogTestBenchBases: Equatable, Sendable {
    /// La copia e' di prima di A464: la cartella delle basi non e' registrata, «3» non la tocca.
    case notRecorded
    case absent
    case present([CatalogTestBenchBase])
}

struct CatalogTestBenchCopy: Equatable, Sendable {
    let files: [CatalogFile: Data]
    let absent: [CatalogFile]
    /// A464 (par. 2.9): la cartella delle basi a «1», e le cartelle di MessiDaParte che c'erano a «1».
    var bases: CatalogTestBenchBases = .notRecorded
    var asideFolders: [String] = []
}

/// Lo stato dei file in un momento.
struct CatalogTestBenchSnapshot: Equatable, Sendable {
    /// I file presenti nella cartella dei dati coi loro byte; nil se l'elenco della cartella fallisce.
    let current: [CatalogFile: Data]?
    /// La copia; nil se la sottocartella non c'e'.
    let copy: CatalogTestBenchCopy?
    /// I file di adesso uguali alla copia, byte per byte, assenza compresa.
    let equalsCopy: Bool
    /// A464 (par. 2.9): la cartella delle basi adesso; nil se non c'e'.
    var currentBases: [CatalogTestBenchBase]? = nil
}

/// Quali tasti si possono usare (ogni tasto spento quando la sua azione si rifiuterebbe).
struct CatalogTestBenchAvailability: Equatable, Sendable {
    let refresh: Bool
    let setAside: Bool
    let breaks: [CatalogTestBenchCase: Bool]
    let restore: Bool
    let removeCopy: Bool

    static let allOff = CatalogTestBenchAvailability(
        refresh: false, setAside: false,
        breaks: Dictionary(uniqueKeysWithValues: CatalogTestBenchCase.allCases.map { ($0, false) }),
        restore: false, removeCopy: false)
}

enum CatalogTestBench {
    static let copyFolderName = "PROVA_CATALOGO_COPIA"
    static let absentListName = "assenti.txt"
    /// I byte fissi di un JSON non valido.
    static let brokenJSON = Data("[{\"rotto\":".utf8)
    static let afterBreakHint = "Ora chiudi Q-BEATS dal multitasking e riaprila."
    static let afterRestoreHint = "Ora manda Q-BEATS in sfondo e riaprila (con backtracks: chiudila e riaprila)."

    static func copyFolder(_ dataFolder: URL) -> URL {
        dataFolder.appendingPathComponent(copyFolderName, isDirectory: true)
    }

    // MARK: A464 (mandato A464, par. 2.9) — la cartella delle basi e le cartelle di MessiDaParte

    /// Il nome della lista delle cartelle di MessiDaParte che c'erano a «1»; la sua presenza nella copia dice che la
    /// copia registra anche la cartella delle basi.
    static let asideListName = "messidaparte.txt"
    static let basesFolderName = LibraryAsideRule.backtracksFolderName

    private static func isDirectory(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
    }

    /// Le basi di una cartella delle basi, in ordine di nome; nil se la cartella non c'e'.
    static func readBases(_ basesFolder: URL) -> [CatalogTestBenchBase]? {
        guard isDirectory(basesFolder) else { return nil }
        let names = ((try? FileManager.default.contentsOfDirectory(atPath: basesFolder.path)) ?? []).sorted()
        return names.map { name in
            let data = (try? Data(contentsOf: basesFolder.appendingPathComponent(name))) ?? Data()
            return CatalogTestBenchBase(name: name, bytes: data.count, hash: shortHash(data))
        }
    }

    /// Le cartelle di MessiDaParte adesso, in ordine di nome.
    static func asideFolderNames(_ dataFolder: URL) -> [String] {
        let parent = dataFolder.appendingPathComponent(LibraryAsideRule.parentFolderName, isDirectory: true)
        return ((try? FileManager.default.contentsOfDirectory(atPath: parent.path)) ?? []).sorted()
    }

    static func basesLines(_ bases: [CatalogTestBenchBase]?, indent: String) -> [String] {
        guard let bases else { return [indent + "\(basesFolderName): assente"] }
        return [indent + "\(basesFolderName): \(bases.count) file"]
            + bases.map { indent + "  \($0.name): \($0.bytes) B · sha256 \($0.hash)" }
    }

    // MARK: Lettura

    /// I file del catalogo presenti in una cartella (dall'elenco della cartella), coi loro byte.
    static func readFiles(in folder: URL) -> [CatalogFile: Data]? {
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return nil }
        var files: [CatalogFile: Data] = [:]
        for file in CatalogFile.allCases where names.contains(file.rawValue) {
            guard let data = try? Data(contentsOf: folder.appendingPathComponent(file.rawValue)) else { return nil }
            files[file] = data
        }
        return files
    }

    static func readCopy(_ dataFolder: URL) -> CatalogTestBenchCopy? {
        let folder = copyFolder(dataFolder)
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory),
              isDirectory.boolValue,
              let files = readFiles(in: folder),
              let listData = try? Data(contentsOf: folder.appendingPathComponent(absentListName)),
              let list = String(data: listData, encoding: .utf8) else { return nil }
        let absent = list.split(separator: "\n").compactMap { CatalogFile(rawValue: String($0)) }
        var copy = CatalogTestBenchCopy(files: files, absent: absent)
        // A464 (par. 2.9): con la lista di MessiDaParte la copia registra anche la cartella delle basi.
        if let asideData = try? Data(contentsOf: folder.appendingPathComponent(asideListName)),
           let asideList = String(data: asideData, encoding: .utf8) {
            copy.asideFolders = asideList.split(separator: "\n").map(String.init)
            // La cartella delle basi c'era a «1» se la copia ne ha una sua; se no, a «1» non c'era.
            if let saved = readBases(folder.appendingPathComponent(basesFolderName, isDirectory: true)) {
                copy.bases = .present(saved)
            } else {
                copy.bases = .absent
            }
        }
        return copy
    }

    /// A464 (par. 2.9): le basi di adesso uguali a quelle registrate a «1» (vero se la copia non le registra).
    static func basesMatch(_ current: [CatalogTestBenchBase]?, _ copy: CatalogTestBenchCopy?) -> Bool {
        guard let copy else { return false }
        switch copy.bases {
        case .notRecorded: return true
        case .absent: return current == nil
        case .present(let saved): return current == saved
        }
    }

    /// Uguali byte per byte, assenza compresa: ogni file e' nella copia coi suoi byte, o e' in assenti.txt e manca.
    static func matches(_ current: [CatalogFile: Data]?, _ copy: CatalogTestBenchCopy?) -> Bool {
        guard let current, let copy else { return false }
        for file in CatalogFile.allCases {
            if let saved = copy.files[file] {
                guard current[file] == saved else { return false }
            } else if copy.absent.contains(file) {
                guard current[file] == nil else { return false }
            } else {
                return false
            }
        }
        return true
    }

    static func snapshot(dataFolder: URL) -> CatalogTestBenchSnapshot {
        let current = readFiles(in: dataFolder)
        let copy = readCopy(dataFolder)
        let bases = readBases(dataFolder.appendingPathComponent(basesFolderName, isDirectory: true))
        return CatalogTestBenchSnapshot(current: current, copy: copy,
                                        equalsCopy: matches(current, copy) && basesMatch(bases, copy),
                                        currentBases: bases)
    }

    // MARK: Lo stato e i tasti

    static func shortHash(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined().prefix(12).description
    }

    static func line(_ file: CatalogFile, _ data: Data?) -> String {
        guard let data else { return "\(file.rawValue): assente" }
        return "\(file.rawValue): \(data.count) B · sha256 \(shortHash(data))"
    }

    /// a) STATO.
    static func statusText(_ snapshot: CatalogTestBenchSnapshot) -> String {
        var lines: [String] = []
        if let current = snapshot.current {
            for file in CatalogFile.allCases { lines.append(line(file, current[file])) }
        } else {
            lines.append("cartella dei dati: elenco non riuscito")
        }
        lines.append(contentsOf: basesLines(snapshot.currentBases, indent: ""))
        if let copy = snapshot.copy {
            lines.append("copia (\(copyFolderName)):")
            for file in CatalogFile.allCases where copy.files[file] != nil {
                lines.append("  " + line(file, copy.files[file]))
            }
            let absent = copy.absent.map(\.rawValue).joined(separator: ", ")
            lines.append("  assenti: " + (absent.isEmpty ? "nessuno" : absent))
            switch copy.bases {
            case .notRecorded: lines.append("  \(basesFolderName): non registrata (copia di prima di A464)")
            case .absent: lines.append(contentsOf: basesLines(nil, indent: "  "))
            case .present(let saved): lines.append(contentsOf: basesLines(saved, indent: "  "))
            }
            lines.append("  uguale ai file di adesso: " + (snapshot.equalsCopy ? "si" : "no"))
        } else {
            lines.append("copia: nessuna copia")
        }
        return lines.joined(separator: "\n")
    }

    static func availability(_ snapshot: CatalogTestBenchSnapshot?, writeMode: CatalogWriteMode?) -> CatalogTestBenchAvailability {
        guard let snapshot else { return .allOff }
        let hasCopy = snapshot.copy != nil
        let fromCopy = hasCopy && snapshot.equalsCopy
        let songs = snapshot.current?[.songs] != nil
        let setlists = snapshot.current?[.setlists] != nil
        return CatalogTestBenchAvailability(
            refresh: true,
            setAside: writeMode == .tutto && !hasCopy && snapshot.current != nil,
            breaks: [.songsEmpty: fromCopy, .songsBroken: fromCopy,
                     .setlistsRemoved: fromCopy && songs,
                     .backtracksBroken: fromCopy && songs && setlists,
                     .leftoverTemporary: fromCopy && songs && setlists],
            restore: hasCopy,
            removeCopy: fromCopy)
    }

    // MARK: Le azioni

    static func perform(_ action: CatalogTestBenchAction, dataFolder: URL,
                        writeMode: CatalogWriteMode?) -> CatalogTestBenchOutcome? {
        switch action {
        case .refresh: return nil
        case .setAside: return setAside(dataFolder: dataFolder, writeMode: writeMode)
        case .breakFile(let kind): return breakFile(kind, dataFolder: dataFolder)
        case .restore: return restore(dataFolder: dataFolder)
        case .removeCopy: return removeCopy(dataFolder: dataFolder)
        }
    }

    /// b) METTI DA PARTE: solo con la scrittura «tutto» e senza una copia; poi riletta e confrontata.
    static func setAside(dataFolder: URL, writeMode: CatalogWriteMode?) -> CatalogTestBenchOutcome {
        guard writeMode == .tutto else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: la scrittura e' «\(writeMode?.rawValue ?? "-")», non «tutto». Si mettono da parte solo file che si leggono.")
        }
        let folder = copyFolder(dataFolder)
        guard !FileManager.default.fileExists(atPath: folder.path) else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: la copia c'e' gia'. Una copia non si sovrascrive mai.")
        }
        guard let current = readFiles(in: dataFolder) else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: l'elenco della cartella dei dati non riesce.")
        }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
            for (file, data) in current {
                try data.write(to: folder.appendingPathComponent(file.rawValue))
            }
            let absent = CatalogFile.allCases.filter { current[$0] == nil }.map(\.rawValue)
            // A464 (par. 2.9): anche la cartella delle basi (copiata se c'e'; se non c'e', la copia non ne ha una) e le
            // cartelle di MessiDaParte che ci sono adesso (quelle nate dopo, «3» le toglie). La lista degli assenti resta
            // quella dei tre file.
            let basesFolder = dataFolder.appendingPathComponent(basesFolderName, isDirectory: true)
            if isDirectory(basesFolder) {
                try FileManager.default.copyItem(at: basesFolder,
                                                 to: folder.appendingPathComponent(basesFolderName, isDirectory: true))
            }
            let list = absent.isEmpty ? "" : absent.joined(separator: "\n") + "\n"
            try Data(list.utf8).write(to: folder.appendingPathComponent(absentListName))
            let asideNames = asideFolderNames(dataFolder)
            let asideList = asideNames.isEmpty ? "" : asideNames.joined(separator: "\n") + "\n"
            try Data(asideList.utf8).write(to: folder.appendingPathComponent(asideListName))
        } catch {
            return CatalogTestBenchOutcome(done: false, text: "Copia non riuscita: \(error). I file veri non sono toccati.")
        }
        guard snapshot(dataFolder: dataFolder).equalsCopy else {
            return CatalogTestBenchOutcome(done: false, text: "La copia riletta NON e' uguale ai file veri. I file veri non sono toccati: guarda lo stato.")
        }
        return CatalogTestBenchOutcome(done: true, text: "File veri messi da parte in \(copyFolderName): copia riletta uguale, byte per byte.")
    }

    /// c) ROMPI: un caso alla volta, sempre partendo dai file veri (i file di adesso uguali alla copia).
    static func breakFile(_ kind: CatalogTestBenchCase, dataFolder: URL) -> CatalogTestBenchOutcome {
        let snap = snapshot(dataFolder: dataFolder)
        guard snap.copy != nil else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: nessuna copia. Prima «1 · Metti da parte i file veri».")
        }
        guard snap.equalsCopy, let current = snap.current else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: i file di adesso non sono uguali alla copia. Prima «3 · Rimetti i file veri».")
        }
        let songs = dataFolder.appendingPathComponent(CatalogFile.songs.rawValue)
        let setlists = dataFolder.appendingPathComponent(CatalogFile.setlists.rawValue)
        let backtracks = dataFolder.appendingPathComponent(CatalogFile.backtracks.rawValue)
        do {
            switch kind {
            case .songsEmpty:
                try Data().write(to: songs)
            case .songsBroken:
                try brokenJSON.write(to: songs)
            case .setlistsRemoved:
                guard current[.songs] != nil else {
                    return CatalogTestBenchOutcome(done: false, text: "Rifiutato: songs.json non c'e' (senza, il caricamento non da' «setlists.json mancante»).")
                }
                if current[.setlists] != nil { try FileManager.default.removeItem(at: setlists) }
            case .backtracksBroken:
                guard current[.songs] != nil, current[.setlists] != nil else {
                    return CatalogTestBenchOutcome(done: false, text: "Rifiutato: servono songs.json e setlists.json (senza, il caricamento da' «niente» e non «senza-basi»).")
                }
                try brokenJSON.write(to: backtracks)
            case .leftoverTemporary:
                guard let songsData = current[.songs], current[.setlists] != nil else {
                    return CatalogTestBenchOutcome(done: false, text: "Rifiutato: servono songs.json e setlists.json.")
                }
                let temporary = dataFolder.appendingPathComponent(CatalogTemporaryRule.name(for: .songs))
                try songsData.write(to: temporary)
                try FileManager.default.removeItem(at: songs)
            }
        } catch {
            return CatalogTestBenchOutcome(done: false, text: "Non riuscito: \(error). Guarda lo stato; «3 · Rimetti i file veri» rimette la copia.")
        }
        let what: String
        switch kind {
        case .songsEmpty: what = "songs.json ora e' di 0 byte."
        case .songsBroken: what = "songs.json ora ha un JSON non valido."
        case .setlistsRemoved: what = "setlists.json tolto."
        case .backtracksBroken: what = "backtracks.json ora ha un JSON non valido."
        case .leftoverTemporary: what = "songs.json tolto; il suo contenuto e' in un temporaneo «.songs.json.<UUID>.tmp»."
        }
        return CatalogTestBenchOutcome(done: true, text: what + " " + afterBreakHint)
    }

    /// d) RIMETTI: i byte della copia tornano; i file in assenti.txt si tolgono; poi il confronto. La copia resta.
    static func restore(dataFolder: URL) -> CatalogTestBenchOutcome {
        guard let copy = readCopy(dataFolder) else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: nessuna copia.")
        }
        var removedAside: [String] = []
        do {
            for file in CatalogFile.allCases {
                let url = dataFolder.appendingPathComponent(file.rawValue)
                if let data = copy.files[file] {
                    try data.write(to: url)
                } else if copy.absent.contains(file), FileManager.default.fileExists(atPath: url.path) {
                    try FileManager.default.removeItem(at: url)
                }
            }
            // A464 (mandato A464, par. 2.9): la cartella delle basi com'era a «1», e via le cartelle di MessiDaParte nate
            // dopo «1» (le conosce per nome: sono prove). Le cartelle che c'erano a «1» restano.
            let basesFolder = dataFolder.appendingPathComponent(basesFolderName, isDirectory: true)
            switch copy.bases {
            case .notRecorded:
                break
            case .absent:
                if FileManager.default.fileExists(atPath: basesFolder.path) {
                    try FileManager.default.removeItem(at: basesFolder)
                }
            case .present:
                if FileManager.default.fileExists(atPath: basesFolder.path) {
                    try FileManager.default.removeItem(at: basesFolder)
                }
                try FileManager.default.copyItem(at: copyFolder(dataFolder).appendingPathComponent(basesFolderName,
                                                                                                    isDirectory: true),
                                                 to: basesFolder)
            }
            if copy.bases != .notRecorded {
                let parent = dataFolder.appendingPathComponent(LibraryAsideRule.parentFolderName, isDirectory: true)
                for name in asideFolderNames(dataFolder) where !copy.asideFolders.contains(name) {
                    try FileManager.default.removeItem(at: parent.appendingPathComponent(name, isDirectory: true))
                    removedAside.append(name)
                }
            }
        } catch {
            return CatalogTestBenchOutcome(done: false, text: "Non riuscito: \(error). La copia resta: riprova.")
        }
        let after = snapshot(dataFolder: dataFolder)
        let removed = removedAside.isEmpty ? "nessuna" : removedAside.joined(separator: ", ")
        guard after.equalsCopy else {
            return CatalogTestBenchOutcome(done: false, text: "I file rimessi NON sono uguali alla copia: guarda lo stato. La copia resta. Stato uguale a quello registrato a «1»: NO. Cartelle di MessiDaParte tolte: \(removed).")
        }
        return CatalogTestBenchOutcome(done: true, text: "File veri rimessi: uguali alla copia, byte per byte. Stato uguale a quello registrato a «1»: si. Cartelle di MessiDaParte tolte: \(removed). La copia resta. " + afterRestoreHint)
    }

    /// e) TOGLI LA COPIA: solo coi file di adesso uguali alla copia.
    static func removeCopy(dataFolder: URL) -> CatalogTestBenchOutcome {
        let snap = snapshot(dataFolder: dataFolder)
        guard snap.copy != nil else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: nessuna copia.")
        }
        guard snap.equalsCopy else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: i file di adesso non sono uguali alla copia. Prima «3 · Rimetti i file veri».")
        }
        do {
            try FileManager.default.removeItem(at: copyFolder(dataFolder))
        } catch {
            return CatalogTestBenchOutcome(done: false, text: "Non riuscito: \(error).")
        }
        return CatalogTestBenchOutcome(done: true, text: "Copia tolta.")
    }
}
#endif
