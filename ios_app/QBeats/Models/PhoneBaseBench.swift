import Foundation

// MARK: - A462 SEGUITO-1 (14/12/2026) — LE BASI SUL TELEFONO (mandato A462 SEGUITO-1, par. 3)
//
// Perche': nel collaudo di A462 (13-14/12) non si vedeva in nessun modo se l'import aveva copiato la base audio di una
// canzone: nessuna schermata mostra le basi, la riga «audio copied» e' di livello info e nel registro esportato puo'
// mancare, il backup del Debug non porta mai l'audio. Qui sta la logica pura del banco «PROVA A462 · BASI SUL TELEFONO»
// (DebugView.swift, solo nelle build DEBUG): confronta le canzoni del catalogo coi file della cartella delle basi.
// Legge e basta: nessuna funzione di questo file scrive, sposta o toglie qualcosa.

/// Un file della cartella delle basi; `bytes` e' nil se la grandezza non si legge.
struct PhoneBaseFile: Equatable, Sendable {
    let name: String
    let bytes: Int64?
}

/// La cartella delle basi com'e' adesso.
enum PhoneBaseFolder: Equatable, Sendable {
    case absent
    /// La cartella c'e' ma l'elenco non si legge: di nessun file si puo' dire che manca.
    case unreadable
    case files([PhoneBaseFile])
}

/// Una canzone del catalogo che ha il nome di una base.
struct PhoneBaseSong: Equatable, Sendable {
    let name: String
    let filename: String
}

/// Una canzone con la base, e il suo file se nella cartella c'e'.
struct PhoneBaseRow: Equatable, Sendable {
    let song: PhoneBaseSong
    let file: PhoneBaseFile?
}

struct PhoneBaseReport: Equatable, Sendable {
    let folder: PhoneBaseFolder
    /// In memoria ci sono i dati di prova del Debug: le canzoni elencate sono quelle, non le vere.
    let testDataLoaded: Bool
    /// Una riga per ogni canzone con la base, nell'ordine del catalogo.
    let rows: [PhoneBaseRow]
    /// I file che nessuna canzone nomina.
    let orphans: [PhoneBaseFile]

    /// I file nella cartella: quelli nominati da una canzone piu' gli orfani.
    var fileCount: Int {
        if case .files(let files) = folder { return files.count }
        return 0
    }

    /// I file nominati da almeno una canzone (due canzoni con lo stesso nome: un file solo).
    var presentFileCount: Int { fileCount - orphans.count }

    /// Le canzoni senza il loro file; vuoto se l'elenco della cartella non si legge.
    var missing: [PhoneBaseRow] {
        if case .unreadable = folder { return [] }
        return rows.filter { $0.file == nil }
    }
}

/// Le letture dal disco. Girano fuori dal filo principale.
enum PhoneBaseFiles {

    /// La grandezza di un file; nil se non c'e' o non si legge.
    static func bytes(at url: URL) -> Int64? {
        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        return (attributes?[.size] as? NSNumber)?.int64Value
    }

    /// I file della cartella, in ordine di nome, nascosti compresi (un temporaneo rimasto di un import si deve vedere).
    /// Una sottocartella non e' una base e non si conta.
    static func readFolder(_ folder: URL?) -> PhoneBaseFolder {
        guard let folder else { return .absent }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return .absent
        }
        guard let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else { return .unreadable }
        var files: [PhoneBaseFile] = []
        for name in names.sorted() {
            let url = folder.appendingPathComponent(name)
            var entryIsDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: url.path, isDirectory: &entryIsDirectory),
               entryIsDirectory.boolValue {
                continue
            }
            files.append(PhoneBaseFile(name: name, bytes: bytes(at: url)))
        }
        return .files(files)
    }
}

enum PhoneBaseBench {

    /// Le canzoni del catalogo che hanno il nome di una base.
    static func songs(_ catalog: [Song]) -> [PhoneBaseSong] {
        catalog.compactMap { song in
            song.backtrackFilename.map { PhoneBaseSong(name: song.name, filename: $0) }
        }
    }

    /// Il confronto. I nomi devono essere uguali, maiuscole comprese.
    static func report(folder: PhoneBaseFolder, songs: [PhoneBaseSong], testDataLoaded: Bool = false) -> PhoneBaseReport {
        var files: [PhoneBaseFile] = []
        if case .files(let found) = folder { files = found }
        let rows = songs.map { song in
            PhoneBaseRow(song: song, file: files.first { $0.name == song.filename })
        }
        let named = Set(songs.map(\.filename))
        return PhoneBaseReport(folder: folder, testDataLoaded: testDataLoaded, rows: rows,
                               orphans: files.filter { !named.contains($0.name) })
    }

    private static func size(_ bytes: Int64?) -> String {
        bytes.map { "\($0) byte" } ?? "grandezza non letta"
    }

    /// Lo stato a schermo.
    static func statusText(_ report: PhoneBaseReport) -> String {
        var lines: [String] = []
        if report.testDataLoaded {
            lines.append("ATTENZIONE: in memoria ci sono i dati di prova, non le tue canzoni")
        }
        var folderReadable = true
        switch report.folder {
        case .absent: lines.append("cartella delle basi: non c'e'")
        case .unreadable:
            folderReadable = false
            lines.append("cartella delle basi: c'e', ma non si legge")
        case .files: lines.append("cartella delle basi: c'e', file: \(report.fileCount)")
        }
        if report.rows.isEmpty { lines.append("nessuna canzone ha una base") }
        for row in report.rows {
            let state: String
            if let file = row.file {
                state = "c'e', \(size(file.bytes))"
            } else {
                state = folderReadable ? "MANCA" : "non si sa"
            }
            lines.append("\(row.song.name): \(row.song.filename) · \(state)")
        }
        for orphan in report.orphans {
            lines.append("orfano (nessuna canzone lo nomina): \(orphan.name) · \(size(orphan.bytes))")
        }
        if folderReadable {
            lines.append("canzoni con la base: \(report.rows.count) · file presenti: \(report.presentFileCount)"
                         + " · mancanti: \(report.missing.count) · orfani: \(report.orphans.count)")
        } else {
            lines.append("canzoni con la base: \(report.rows.count) · il resto non si sa")
        }
        return lines.joined(separator: "\n")
    }

    /// Le righe di registro di «Aggiorna»: il conto, poi una riga per ogni mancante e una per ogni orfano.
    static func logLines(_ report: PhoneBaseReport) -> [String] {
        let prefix = "[Q-BEATS][PROVA-A462]"
        let memory = report.testDataLoaded ? " in-memoria:dati-di-prova" : ""
        let folder: String
        switch report.folder {
        case .unreadable:
            return ["\(prefix) basi cartella:si non-si-legge canzoni-con-base:\(report.rows.count)\(memory)"]
        case .absent: folder = "no"
        case .files: folder = "si"
        }
        var lines = ["\(prefix) basi cartella:\(folder) file:\(report.fileCount) canzoni-con-base:\(report.rows.count)"
                     + " mancanti:\(report.missing.count) orfani:\(report.orphans.count)\(memory)"]
        for row in report.missing {
            lines.append("\(prefix) base mancante canzone:\(row.song.name) file:\(row.song.filename)")
        }
        for orphan in report.orphans {
            lines.append("\(prefix) base orfana file:\(orphan.name) byte:\(orphan.bytes.map { String($0) } ?? "non-letti")")
        }
        return lines
    }
}
