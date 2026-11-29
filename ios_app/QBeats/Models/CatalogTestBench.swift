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
struct CatalogTestBenchCopy: Equatable, Sendable {
    let files: [CatalogFile: Data]
    let absent: [CatalogFile]
}

/// Lo stato dei file in un momento.
struct CatalogTestBenchSnapshot: Equatable, Sendable {
    /// I file presenti nella cartella dei dati coi loro byte; nil se l'elenco della cartella fallisce.
    let current: [CatalogFile: Data]?
    /// La copia; nil se la sottocartella non c'e'.
    let copy: CatalogTestBenchCopy?
    /// I file di adesso uguali alla copia, byte per byte, assenza compresa.
    let equalsCopy: Bool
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
        return CatalogTestBenchCopy(files: files, absent: absent)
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
        return CatalogTestBenchSnapshot(current: current, copy: copy, equalsCopy: matches(current, copy))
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
        if let copy = snapshot.copy {
            lines.append("copia (\(copyFolderName)):")
            for file in CatalogFile.allCases where copy.files[file] != nil {
                lines.append("  " + line(file, copy.files[file]))
            }
            let absent = copy.absent.map(\.rawValue).joined(separator: ", ")
            lines.append("  assenti: " + (absent.isEmpty ? "nessuno" : absent))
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
                     .backtracksBroken: fromCopy && songs && setlists],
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
            let list = absent.isEmpty ? "" : absent.joined(separator: "\n") + "\n"
            try Data(list.utf8).write(to: folder.appendingPathComponent(absentListName))
        } catch {
            return CatalogTestBenchOutcome(done: false, text: "Copia non riuscita: \(error). I file veri non sono toccati.")
        }
        guard matches(readFiles(in: dataFolder), readCopy(dataFolder)) else {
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
        }
        return CatalogTestBenchOutcome(done: true, text: what + " " + afterBreakHint)
    }

    /// d) RIMETTI: i byte della copia tornano; i file in assenti.txt si tolgono; poi il confronto. La copia resta.
    static func restore(dataFolder: URL) -> CatalogTestBenchOutcome {
        guard let copy = readCopy(dataFolder) else {
            return CatalogTestBenchOutcome(done: false, text: "Rifiutato: nessuna copia.")
        }
        do {
            for file in CatalogFile.allCases {
                let url = dataFolder.appendingPathComponent(file.rawValue)
                if let data = copy.files[file] {
                    try data.write(to: url)
                } else if copy.absent.contains(file), FileManager.default.fileExists(atPath: url.path) {
                    try FileManager.default.removeItem(at: url)
                }
            }
        } catch {
            return CatalogTestBenchOutcome(done: false, text: "Non riuscito: \(error). La copia resta: riprova.")
        }
        guard matches(readFiles(in: dataFolder), copy) else {
            return CatalogTestBenchOutcome(done: false, text: "I file rimessi NON sono uguali alla copia: guarda lo stato. La copia resta.")
        }
        return CatalogTestBenchOutcome(done: true, text: "File veri rimessi: uguali alla copia, byte per byte. La copia resta. " + afterRestoreHint)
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
