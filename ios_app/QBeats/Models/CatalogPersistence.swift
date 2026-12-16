import Foundation

// === A443 · FASE 1 DEL PIANO A FASI V2 (DATI AL SICURO), MANDATO 1 — LE LETTURE E I SALVATAGGI (28/11/2026) ===
// La regola: un file che non si legge non si sovrascrive mai; se il caricamento non e' finito bene il negozio non
// salva e l'app lo dice; un salvataggio fallito si vede.
// Vive in Models perche' il banco (QBeatsTests) compila solo QBeatsTests/ e QBeats/Models/ (ios_app/project.yml,
// target QBeatsTests): qui stanno gli esiti della lettura, la decisione su che cosa entra in memoria e che cosa si
// puo' scrivere, il cancello unico delle modifiche e la fila dei salvataggi. La memoria NON sta qui: sono le
// @Published del negozio (Store/QBeatsStore.swift), che questa classe legge e scrive attraverso `CatalogMemoryAccess`,
// senza una copia sua. Le righe di registro le scrive il negozio, dagli eventi `CatalogLogEvent`.
// Il formato dei file non cambia: stessi nomi, stessa cartella, JSONDecoder/JSONEncoder con le date ISO 8601,
// prettyPrinted e sortedKeys, come prima di A443.
// A448 (Fase 1, mandato 3, 03/12/2026): finche' in memoria ci sono i dati di prova il negozio non accetta modifiche,
// import ed export e non scrive nessun file; lo stato sta in Models/CatalogTestDataState.swift.

// MARK: - I tre file e gli esiti della lettura

enum CatalogFile: String, CaseIterable, Sendable {
    case songs = "songs.json"
    case setlists = "setlists.json"
    case backtracks = "backtracks.json"
}

/// Il motivo per cui un file che c'e' non da' il contenuto.
enum CatalogUnreadableReason: String, Sendable {
    case vuoto          // 0 byte: un file vuoto non e' un catalogo (controllato prima di decodificare)
    case lettura        // la lettura dei byte fallisce, o l'elenco della cartella fallisce
    case decodifica     // il JSON non si decodifica
    case coordinatore   // l'errore del coordinatore (NSFileCoordinator)
    case cartella       // la cartella dei dati non si crea: tutti e tre i file
    case mancante       // songs.json o setlists.json assente quando un altro dei tre file c'e'
}

/// I quattro esiti della lettura di un file, ridotti a tre stati per la decisione.
enum CatalogFileStatus: Equatable, Sendable {
    case assente
    case letto
    case illeggibile(CatalogUnreadableReason)

    var isUnreadable: Bool {
        if case .illeggibile = self { return true }
        return false
    }

    /// La forma della riga di registro «caricamento».
    var logLabel: String {
        switch self {
        case .assente: return "assente"
        case .letto: return "letto"
        case .illeggibile(let reason): return "illeggibile-" + reason.rawValue
        }
    }
}

/// L'esito della lettura di un file: lo stato, il contenuto se letto, l'errore di Foundation se c'e'.
struct CatalogFileRead<Value: Sendable>: Sendable {
    let status: CatalogFileStatus
    let value: Value?
    let error: String?
}

// MARK: - Che cosa entra in memoria e che cosa si puo' scrivere (tipo puro)

/// La scrittura che il negozio permette fino al prossimo avvio (salvo il nuovo tentativo da `niente`).
enum CatalogWriteMode: String, Sendable {
    case tutto                      // i tre file
    case senzaBasi = "senza-basi"   // songs.json e setlists.json; backtracks.json non si tocca
    case niente                     // nessun file
}

struct CatalogLoadPlan: Equatable, Sendable {
    /// Gli stati dopo la regola del file mancante.
    let songs: CatalogFileStatus
    let setlists: CatalogFileStatus
    let backtracks: CatalogFileStatus
    let mode: CatalogWriteMode
    /// Che cosa entra in memoria: il contenuto letto (o []) se vero, [] se falso.
    let takesSongs: Bool
    let takesSetlists: Bool
    let takesBacktracks: Bool
}

enum CatalogLoadDecision {
    /// songs.json e setlists.json vanno insieme, perche' le scalette nominano le canzoni: se uno dei due non si
    /// legge, in memoria non entra niente (canzoni, scalette e basi vuote), cosi' non nasce mai una scaletta con
    /// le canzoni «cancellate». Il file mancante: save() scrive sempre songs.json, poi setlists.json, poi
    /// backtracks.json, quindi dopo il primo salvataggio riuscito songs.json e setlists.json ci sono tutti e due;
    /// se c'e' almeno uno dei tre file e uno dei due manca, quello che manca e' illeggibile (mancante). Apple:
    /// quando replaceItem fallisce l'originale puo' non essere piu' al suo posto («If an error occurs and the
    /// original item is not in the original location or a temporary location, the resulting error object contains
    /// a user info dictionary with the key "NSFileOriginalItemLocationKey"»,
    /// https://developer.apple.com/documentation/foundation/filemanager/replaceitem(at:withitemat:backupitemname:options:resultingitemurl:)).
    /// backtracks.json assente resta assente in ogni caso (i cataloghi di prima di A5c-1 non l'hanno).
    static func decide(songs: CatalogFileStatus,
                       setlists: CatalogFileStatus,
                       backtracks: CatalogFileStatus) -> CatalogLoadPlan {
        var songsStatus = songs
        var setlistsStatus = setlists
        let anyFilePresent = songs != .assente || setlists != .assente || backtracks != .assente
        if anyFilePresent {
            if songsStatus == .assente { songsStatus = .illeggibile(.mancante) }
            if setlistsStatus == .assente { setlistsStatus = .illeggibile(.mancante) }
        }
        if songsStatus.isUnreadable || setlistsStatus.isUnreadable {
            return CatalogLoadPlan(songs: songsStatus, setlists: setlistsStatus, backtracks: backtracks,
                                   mode: .niente, takesSongs: false, takesSetlists: false, takesBacktracks: false)
        }
        if backtracks.isUnreadable {
            return CatalogLoadPlan(songs: songsStatus, setlists: setlistsStatus, backtracks: backtracks,
                                   mode: .senzaBasi, takesSongs: true, takesSetlists: true, takesBacktracks: false)
        }
        return CatalogLoadPlan(songs: songsStatus, setlists: setlistsStatus, backtracks: backtracks,
                               mode: .tutto, takesSongs: true, takesSetlists: true, takesBacktracks: true)
    }
}

// MARK: - La memoria (le @Published del negozio) e il cancello

struct CatalogContents: Sendable {
    var songs: [Song] = []
    var setlists: [Setlist] = []
    var backtracks: [BacktrackFile] = []
}

/// L'accesso alla memoria che il negozio passa (nel banco, un contenitore di prova). La classe qui sotto non tiene
/// una copia sua: ogni decisione legge la memoria di adesso.
struct CatalogMemoryAccess {
    let read: @MainActor () -> CatalogContents
    let write: @MainActor (CatalogContents) -> Void

    init(read: @escaping @MainActor () -> CatalogContents,
         write: @escaping @MainActor (CatalogContents) -> Void) {
        self.read = read
        self.write = write
    }
}

/// Il motivo di un rifiuto. Se valgono piu' motivi vince il primo di quest'ordine: dati-di-prova (A448),
/// libreria-non-caricata, basi-non-caricate, canzone-assente o scaletta-assente.
enum CatalogRejection: String, Sendable {
    case datiDiProva = "dati-di-prova"
    case libreriaNonCaricata = "libreria-non-caricata"
    case basiNonCaricate = "basi-non-caricate"
    case canzoneAssente = "canzone-assente"
    case scalettaAssente = "scaletta-assente"
}

/// Un salvataggio fallito: il file (songs.json, setlists.json, backtracks.json, oppure «codifica», «cartella» o, da
/// A448, «dati-di-prova»),
/// l'errore, il percorso del file temporaneo lasciato (il segno «temporaneo lasciato»; nil se tolto o mai nato) e
/// il percorso del valore della chiave "NSFileOriginalItemLocationKey" dell'errore, se c'e'.
struct CatalogSaveFailure: Equatable, Sendable {
    let file: String
    let error: String
    let temporaryLeft: String?
    let originalLocation: String?
}

/// Le tre risposte del cancello.
enum CatalogGateResponse: Equatable, Sendable {
    case rifiutato(CatalogRejection)    // la memoria non cambia e niente si scrive
    case salvato                        // la memoria e' cambiata e il salvataggio e' riuscito
    case nonSalvato(CatalogSaveFailure) // la memoria e' cambiata e il salvataggio e' fallito

    var isRejected: Bool {
        if case .rifiutato = self { return true }
        return false
    }
}

/// Che cosa dice il cambio da applicare: fatto, oppure rifiutato col suo motivo (canzone-assente,
/// scaletta-assente). Un cambio che rende un rifiuto non deve aver toccato la memoria che riceve (il cancello la
/// butta comunque: riceve una copia).
enum CatalogChangeVerdict: Equatable {
    case applied
    case rejected(CatalogRejection)
}

enum CatalogChangeOrigin: Sendable {
    case screen       // i metodi del cancello chiamati dalle schermate
    case importStep   // il passo unico dell'import
}

/// Il cambio da applicare: i cambi della memoria restano scritti nel negozio (e, per l'import, qui sotto) e
/// arrivano al cancello come una chiusura.
struct CatalogChange {
    enum Kind: Equatable {
        case songsAndShows   // canzoni e scalette
        case backtracks      // tocca le basi
        case importStep      // il passo dell'import
    }

    let gesture: String
    let kind: Kind
    let apply: @MainActor (inout CatalogContents) -> CatalogChangeVerdict

    init(gesture: String, kind: Kind,
         apply: @escaping @MainActor (inout CatalogContents) -> CatalogChangeVerdict) {
        self.gesture = gesture
        self.kind = kind
        self.apply = apply
    }

    var origin: CatalogChangeOrigin { kind == .importStep ? .importStep : .screen }
}

// MARK: - Il registro e gli altri esiti

struct CatalogReadErrorLine: Equatable, Sendable {
    let file: CatalogFile
    let error: String   // «-» per vuoto e mancante
}

/// L'esito di un caricamento o di un nuovo tentativo, per la riga «caricamento» e le righe «errore di lettura».
struct CatalogLoadReport: Equatable, Sendable {
    let songs: CatalogFileStatus
    let setlists: CatalogFileStatus
    let backtracks: CatalogFileStatus
    let mode: CatalogWriteMode
    /// I numeri in memoria dopo la decisione.
    let songCount: Int
    let setlistCount: Int
    let backtrackCount: Int
    let readErrors: [CatalogReadErrorLine]
    let isRetry: Bool
}

enum CatalogLogEvent: Sendable {
    case loaded(CatalogLoadReport)
    case rejected(gesture: String, reason: CatalogRejection)
    case saveFailed(CatalogSaveFailure)
    // A454 (08/12/2026; mandato A454, par. 2.4) — la durata della scrittura, da `writeAll` (`CatalogWriteTiming`): la
    // porta la riga «salvataggio ok», e la riga del salvataggio fallito quando a fallire e' `writeAll` (`writeFailed`).
    // `saveFailed` resta per i due fallimenti senza scrittura (dati di prova, cartella non scelta), senza durata.
    case saved(files: Int, songs: Int, setlists: Int, backtracks: Int, writeDuration: Duration)
    case writeFailed(CatalogSaveFailure, writeDuration: Duration)
    case testDataLoaded(songs: Int, setlists: Int)                  // A448: i dati di prova in memoria
    case realDataBack(songs: Int, setlists: Int, backtracks: Int)   // A448: il ritorno ai dati veri
    /// A464 (mandato A464, par. 2.2, 2.3, 2.5, 2.6) — una riga gia' scritta: le messe da parte, i temporanei rimasti, la
    /// rilettura di backtracks.json, le due strade di L1.
    case note(String)
}

/// A464 (mandato A464, par. 2.1) — le due strade di L1.
enum LibraryRoad: String, Sendable {
    case restore = "ripristino"
    case newLibrary = "libreria-nuova"
}

/// A464 (par. 2.1) — il primo passo di una strada: la messa da parte e il passaggio alla libreria vuota.
enum LibraryRoadStart: Equatable, Sendable {
    /// Messa da parte fatta; memoria vuota, scrittura «tutto».
    case ready
    /// Rifiutata prima di toccare qualunque file (i dati di prova in memoria: 4.2).
    case refused(CatalogRejection)
    /// La scrittura non e' «niente»: la libreria si legge, non c'e' niente da mettere da parte. Niente cambia.
    case notNeeded
    /// La messa da parte non e' riuscita: quello che si era spostato e' tornato al suo posto (salvo `notUndone`).
    case asideFailed(LibraryAsideOutcome)
}

/// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.3; risposta al fermo, 1.1) — quello che serve per rimettere la libreria
/// com'era se l'import del ripristino e' rifiutato dopo la messa da parte: gli spostamenti fatti e i due insiemi del
/// negozio di prima della libreria vuota. Lo tiene il negozio da `beginRestore` alla fine del ripristino.
struct LibraryRestoreUndo: Sendable {
    let moves: [LibraryAsideMove]
    let absentAtLoad: Set<CatalogFile>
    let writtenThisProcess: Set<CatalogFile>
}

/// A464 (par. 2.1 b) — l'esito della libreria nuova.
enum LibraryNewOutcome: Equatable, Sendable {
    case done
    case refused(CatalogRejection)
    case notNeeded
    /// Non riuscita: `complete` vero se tutto e' tornato com'era.
    case failed(complete: Bool)
}

enum CatalogExportPermission: Sendable {
    case full                       // scrittura tutto
    case withoutBacktrackAnalysis   // scrittura senza-basi: le basi in memoria sono []
    case refused                    // scrittura niente
    case refusedTestData            // A448: in memoria ci sono i dati di prova
}

struct CatalogImportOutcome: Sendable {
    let response: CatalogGateResponse
    let backtracksMerged: Int
}

// MARK: - La lettura e la scrittura dei file

enum CatalogFileReadResult: Sendable {
    case data(Data)
    case readFailed(String)
    case coordinatorFailed(String)
}

enum CatalogFileWriteResult: Equatable, Sendable {
    case written
    case failed(error: String, temporaryLeft: String?, originalLocation: String?)
}

struct CatalogDiskSnapshot: Sendable {
    let base: URL
    let songs: CatalogFileRead<[Song]>
    let setlists: CatalogFileRead<[Setlist]>
    let backtracks: CatalogFileRead<[BacktrackFile]>
}

/// A464 (par. 2.3, 2.6) — un giro di lettura e quello che gli gira intorno fuori dal filo principale: le righe dei
/// temporanei rimasti (solo al primo caricamento) e la messa da parte di backtracks.json illeggibile.
struct CatalogCycleResult: Sendable {
    let snapshot: CatalogDiskSnapshot
    let temporaryLines: [String]
    let backtracksAside: LibraryAsideOutcome?
}

/// A464 (mandato A464, par. 2.3) — backtracks.json che si mette da parte da solo: songs.json e setlists.json si leggono
/// (la decisione da' «senza-basi») e backtracks.json c'e' e il suo contenuto non si legge (vuoto, o JSON che non si
/// decodifica). Una lettura che fallisce (lettura, coordinatore: il file puo' essere buono) no: resta «senza-basi».
enum CatalogBacktracksAsideRule {
    static func contentUnreadable(_ status: CatalogFileStatus) -> Bool {
        status == .illeggibile(.vuoto) || status == .illeggibile(.decodifica)
    }

    static func setsAside(songs: CatalogFileStatus, setlists: CatalogFileStatus,
                          backtracks: CatalogFileStatus) -> Bool {
        let plan = CatalogLoadDecision.decide(songs: songs, setlists: setlists, backtracks: backtracks)
        return plan.mode == .senzaBasi && contentUnreadable(backtracks)
    }
}

struct CatalogWriteOutcome: Sendable {
    let written: [CatalogFile]
    let failure: CatalogSaveFailure?
}

/// Quello che si passa da fuori e che entra nei Task.detached: una struct di funzioni @Sendable. Il negozio passa
/// `.live`; il banco ci mette l'elenco, la lettura, la scrittura e il passo di replaceItem che falliscono a comando,
/// che aspettano un segnale o che contano.
struct CatalogDiskIO: Sendable {
    typealias ReplaceStep = @Sendable (_ destination: URL, _ temporary: URL) throws -> Void
    /// A464 (mandato A464, par. 2.6): il temporaneo arriva gia' scritto (`temporary`, da `writeTemporary`); la
    /// scrittura di un file e' il suo replaceItem, coordinato.
    typealias FileWriter = @Sendable (_ data: Data, _ destination: URL, _ temporary: URL,
                                      _ removeTemporaryIfDestinationGone: Bool,
                                      _ replace: ReplaceStep) -> CatalogFileWriteResult
    typealias TemporaryWriter = @Sendable (_ data: Data, _ temporary: URL) throws -> Void

    /// L'elenco della cartella dei dati: il solo modo di dire che un file e' assente (2.1). Apple scrive che
    /// fileExists rende false anche quando l'esistenza «could not be determined»
    /// (https://developer.apple.com/documentation/foundation/filemanager/fileexists(atpath:)).
    var listDirectory: @Sendable (_ directory: URL) throws -> [String]
    /// La lettura di un file intero.
    var readFile: @Sendable (_ file: URL) -> CatalogFileReadResult
    /// La scrittura di un file intero.
    var writeFile: FileWriter
    /// Dentro la scrittura vera, il passo di replaceItem.
    var replaceItem: ReplaceStep
    /// A464 (par. 2.6) — la scrittura di un temporaneo, prima di ogni replaceItem.
    var writeTemporary: TemporaryWriter

    init(listDirectory: @escaping @Sendable (_ directory: URL) throws -> [String],
         readFile: @escaping @Sendable (_ file: URL) -> CatalogFileReadResult,
         writeFile: @escaping FileWriter,
         replaceItem: @escaping ReplaceStep,
         writeTemporary: @escaping TemporaryWriter = { data, temporary in try data.write(to: temporary) }) {
        self.listDirectory = listDirectory
        self.readFile = readFile
        self.writeFile = writeFile
        self.replaceItem = replaceItem
        self.writeTemporary = writeTemporary
    }

    static let live = CatalogDiskIO(
        listDirectory: { directory in try FileManager.default.contentsOfDirectory(atPath: directory.path) },
        readFile: { file in CatalogDiskIO.coordinatedRead(file) },
        writeFile: { data, destination, temporary, removeTemporaryIfDestinationGone, replace in
            CatalogDiskIO.coordinatedWrite(data, to: destination,
                                           removeTemporaryIfDestinationGone: removeTemporaryIfDestinationGone,
                                           replace: replace, temporary: temporary)
        },
        replaceItem: { destination, temporary in
            try FileManager.default.replaceItem(at: destination, withItemAt: temporary,
                                                backupItemName: nil, options: [], resultingItemURL: nil)
        }
    )

    // MARK: La lettura vera

    /// Il coordinatore e le opzioni di lettura sono quelli di prima di A443 (coordinate(readingItemAt:options: [])).
    /// La lettura non lancia: ogni esito torna a chi decide.
    static func coordinatedRead(_ url: URL) -> CatalogFileReadResult {
        var result = CatalogFileReadResult.readFailed("accesso coordinato non eseguito")
        var coordinatorError: NSError?
        let coordinator = NSFileCoordinator()
        coordinator.coordinate(readingItemAt: url, options: [], error: &coordinatorError) { readURL in
            do {
                result = .data(try Data(contentsOf: readURL))
            } catch {
                result = .readFailed(String(describing: error))
            }
        }
        if let error = coordinatorError {
            return .coordinatorFailed(String(describing: error))
        }
        return result
    }

    /// La cartella dei dati, creata se manca, come prima di A443.
    static func ensureDirectory(_ url: URL) throws {
        guard !FileManager.default.fileExists(atPath: url.path) else { return }
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    /// Un file: assente solo se l'elenco e' riuscito e il nome non c'e'; se l'elenco e' fallito, illeggibile
    /// (lettura); i 0 byte controllati prima di decodificare.
    static func readCatalogFile<T: Decodable & Sendable>(_ file: CatalogFile, as type: T.Type, base: URL,
                                                          names: Set<String>?, listError: String?,
                                                          io: CatalogDiskIO) -> CatalogFileRead<T> {
        guard let names else {
            return CatalogFileRead(status: .illeggibile(.lettura), value: nil, error: listError)
        }
        guard names.contains(file.rawValue) else {
            return CatalogFileRead(status: .assente, value: nil, error: nil)
        }
        switch io.readFile(base.appendingPathComponent(file.rawValue)) {
        case .coordinatorFailed(let error):
            return CatalogFileRead(status: .illeggibile(.coordinatore), value: nil, error: error)
        case .readFailed(let error):
            return CatalogFileRead(status: .illeggibile(.lettura), value: nil, error: error)
        case .data(let data):
            guard !data.isEmpty else {
                return CatalogFileRead(status: .illeggibile(.vuoto), value: nil, error: nil)
            }
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let value = try decoder.decode(T.self, from: data)
                return CatalogFileRead(status: .letto, value: value, error: nil)
            } catch {
                return CatalogFileRead(status: .illeggibile(.decodifica), value: nil,
                                       error: String(describing: error))
            }
        }
    }

    /// Un giro di lettura: la cartella, l'elenco, i tre file (ognuno letto una volta). Gira fuori dal filo principale.
    static func readCycle(base: URL, io: CatalogDiskIO) -> CatalogDiskSnapshot {
        do {
            try ensureDirectory(base)
        } catch {
            let message = String(describing: error)
            return CatalogDiskSnapshot(
                base: base,
                songs: CatalogFileRead(status: .illeggibile(.cartella), value: nil, error: message),
                setlists: CatalogFileRead(status: .illeggibile(.cartella), value: nil, error: message),
                backtracks: CatalogFileRead(status: .illeggibile(.cartella), value: nil, error: message))
        }
        var names: Set<String>?
        var listError: String?
        do {
            names = Set(try io.listDirectory(base))
        } catch {
            listError = String(describing: error)
        }
        return CatalogDiskSnapshot(
            base: base,
            songs: readCatalogFile(.songs, as: [Song].self, base: base, names: names, listError: listError, io: io),
            setlists: readCatalogFile(.setlists, as: [Setlist].self, base: base, names: names,
                                      listError: listError, io: io),
            backtracks: readCatalogFile(.backtracks, as: [BacktrackFile].self, base: base, names: names,
                                        listError: listError, io: io))
    }

    // MARK: La scrittura vera

    /// La scrittura di un file resta quella di prima di A443: coordinate(writingItemAt:options: .forReplacing), un
    /// file temporaneo nella stessa cartella, replaceItem. Se un passo fallisce, il temporaneo si toglie solo se la
    /// destinazione c'e' ancora al suo posto, o se prima non c'era (lo sa il negozio: `removeTemporaryIfDestinationGone`);
    /// in ogni altro caso, e nel dubbio, resta, perche' Apple non dice dove finisce l'originale (la pagina di
    /// replaceItem citata sopra) e il temporaneo potrebbe essere l'unica copia.
    /// A464 (mandato A464, par. 2.6): il temporaneo porta nel nome il file a cui appartiene, «.<nome del file>.<UUID>.tmp»
    /// (`CatalogTemporaryRule.name`), nella stessa cartella. Con `temporary` dato, il temporaneo e' gia' scritto (da
    /// `writeAll`, prima di ogni replaceItem) e qui si fa solo il replaceItem; senza, si scrive qui come prima.
    /// ⚠️ CORRETTO A464 — qui sopra «un file temporaneo nella stessa cartella»: da A464 col nome del suo file, e scritto
    /// prima, insieme a quelli degli altri file del salvataggio.
    static func coordinatedWrite(_ data: Data, to url: URL, removeTemporaryIfDestinationGone: Bool,
                                 replace: ReplaceStep, temporary: URL? = nil) -> CatalogFileWriteResult {
        var result = CatalogFileWriteResult.failed(error: "accesso coordinato non eseguito",
                                                   temporaryLeft: nil, originalLocation: nil)
        var coordinatorError: NSError?
        let coordinator = NSFileCoordinator()
        coordinator.coordinate(writingItemAt: url, options: .forReplacing, error: &coordinatorError) { writeURL in
            let tempURL = temporary ?? writeURL.deletingLastPathComponent()
                .appendingPathComponent(".\(writeURL.lastPathComponent).\(UUID().uuidString).tmp")
            do {
                if temporary == nil {
                    try data.write(to: tempURL)
                }
                try replace(writeURL, tempURL)
                result = .written
            } catch {
                let left = settleTemporary(tempURL, destination: writeURL,
                                           removeIfDestinationGone: removeTemporaryIfDestinationGone)
                result = .failed(error: String(describing: error), temporaryLeft: left,
                                 originalLocation: originalLocation(of: error))
            }
        }
        if let error = coordinatorError {
            return .failed(error: String(describing: error), temporaryLeft: nil, originalLocation: nil)
        }
        return result
    }

    /// Rende il percorso del temporaneo se resta nella cartella, nil se e' tolto (o non e' mai nato).
    static func settleTemporary(_ temporary: URL, destination: URL, removeIfDestinationGone: Bool) -> String? {
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: destination.path) || removeIfDestinationGone {
            try? fileManager.removeItem(at: temporary)
        }
        return fileManager.fileExists(atPath: temporary.path) ? temporary.path : nil
    }

    /// Il valore della chiave "NSFileOriginalItemLocationKey" (un NSURL, la pagina di replaceItem), come percorso.
    static func originalLocation(of error: Error) -> String? {
        ((error as NSError).userInfo["NSFileOriginalItemLocationKey"] as? URL)?.path
    }

    static func filesToWrite(for mode: CatalogWriteMode) -> [CatalogFile] {
        switch mode {
        case .tutto: return [.songs, .setlists, .backtracks]
        case .senzaBasi: return [.songs, .setlists]
        case .niente: return []   // non succede: con niente il cancello rifiuta ogni modifica
        }
    }

    static func encode(_ file: CatalogFile, from contents: CatalogContents) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        switch file {
        case .songs: return try encoder.encode(contents.songs)
        case .setlists: return try encoder.encode(contents.setlists)
        case .backtracks: return try encoder.encode(contents.backtracks)
        }
    }

    /// Un salvataggio: la cartella (creata se manca), poi tutti i file codificati, poi scritti uno alla volta; un
    /// errore di codifica non tocca nessun file; la scrittura si ferma al file che fallisce. Gira fuori dal filo
    /// principale.
    static func writeAll(_ contents: CatalogContents, mode: CatalogWriteMode, base: URL,
                         removableIfGone: Set<CatalogFile>, io: CatalogDiskIO) -> CatalogWriteOutcome {
        do {
            try ensureDirectory(base)
        } catch {
            return CatalogWriteOutcome(written: [], failure: CatalogSaveFailure(
                file: "cartella", error: String(describing: error), temporaryLeft: nil, originalLocation: nil))
        }
        var encoded: [(file: CatalogFile, data: Data)] = []
        do {
            for file in filesToWrite(for: mode) {
                let data = try encode(file, from: contents)
                encoded.append((file: file, data: data))
            }
        } catch {
            return CatalogWriteOutcome(written: [], failure: CatalogSaveFailure(
                file: "codifica", error: String(describing: error), temporaryLeft: nil, originalLocation: nil))
        }
        // A464 (mandato A464, par. 2.6) — prima tutti i temporanei dei file della scrittura permessa; se uno fallisce, i
        // temporanei gia' scritti si tolgono (le destinazioni non sono state toccate) e il salvataggio e' fallito come
        // prima (S1). Solo con tutti i temporanei scritti si fanno i replaceItem, uno per file. Il limite che resta: un
        // replaceItem che fallisce dopo un altro gia' riuscito lascia una scrittura a meta'; il gesto dopo riscrive
        // tutto. I temporanei dei file dopo quello fallito si tolgono (le loro destinazioni non sono state toccate).
        // ⚠️ CORRETTO A464 — qui sopra «poi scritti uno alla volta ... la scrittura si ferma al file che fallisce»: da
        // A464 prima tutti i temporanei, poi i replaceItem.
        var staged: [(file: CatalogFile, data: Data, temporary: URL)] = []
        for item in encoded {
            let temporary = base.appendingPathComponent(CatalogTemporaryRule.name(for: item.file))
            do {
                try io.writeTemporary(item.data, temporary)
            } catch {
                let left = removeTemporaries(staged.map { $0.temporary } + [temporary])
                return CatalogWriteOutcome(written: [], failure: CatalogSaveFailure(
                    file: item.file.rawValue, error: "temporaneo non scritto: \(String(describing: error))",
                    temporaryLeft: left, originalLocation: nil))
            }
            staged.append((file: item.file, data: item.data, temporary: temporary))
        }
        var written: [CatalogFile] = []
        for (index, item) in staged.enumerated() {
            let result = io.writeFile(item.data, base.appendingPathComponent(item.file.rawValue), item.temporary,
                                      removableIfGone.contains(item.file), io.replaceItem)
            if case .failed(let error, let temporaryLeft, let originalLocation) = result {
                _ = removeTemporaries(staged.dropFirst(index + 1).map { $0.temporary })
                return CatalogWriteOutcome(written: written, failure: CatalogSaveFailure(
                    file: item.file.rawValue, error: error, temporaryLeft: temporaryLeft,
                    originalLocation: originalLocation))
            }
            written.append(item.file)
        }
        return CatalogWriteOutcome(written: written, failure: nil)
    }

    /// A464 (par. 2.6) — toglie i temporanei di un salvataggio che non ha toccato le loro destinazioni; rende il percorso
    /// del primo che resta (nil se non ne resta nessuno).
    static func removeTemporaries(_ temporaries: [URL]) -> String? {
        let fileManager = FileManager.default
        for temporary in temporaries where fileManager.fileExists(atPath: temporary.path) {
            try? fileManager.removeItem(at: temporary)
        }
        return temporaries.first { fileManager.fileExists(atPath: $0.path) }?.path
    }
}

// MARK: - La classe: la cartella, il caricamento, il cancello, la fila dei salvataggi

/// Il conto delle basi vincitrici del passo dell'import (sul filo principale, come il cambio che lo scrive).
@MainActor
final class CatalogImportMergeCounter {
    var count = 0
}

/// Sul filo principale (BOX5_QBEATS.md:595: le @Published si assegnano solo li'): la decisione e il cambio della
/// memoria. Fuori dal filo principale, in Task.detached come prima di A443: la lettura e la scrittura dei byte.
@MainActor
final class CatalogPersistence {
    typealias FolderProvider = @Sendable () -> URL

    private let folderProvider: FolderProvider
    private let io: CatalogDiskIO
    private let memory: CatalogMemoryAccess
    private let alerts: CatalogAlertQueue?
    private let log: @MainActor (CatalogLogEvent) -> Void
    /// A448 (03/12/2026, par. 2.11): la priorita' della lettura e della scrittura fuori dal filo principale. L'app non la
    /// passa: resta .utility, come prima di A443. Il banco passa .userInitiated: sul runner sovraccarico della CI un file
    /// piccolo a priorita' utility ha preso fino a 22,6 s, nella stessa run a priorita' utente al massimo 0,13 s (run
    /// 917, commit 3f5205e0).
    private let diskPriority: TaskPriority

    /// La cartella dei dati: scelta una volta sola, nel primo caricamento (il fornitore non si richiama).
    private(set) var baseURL: URL?
    private(set) var writeMode: CatalogWriteMode = .niente
    private(set) var hasCompletedCycle = false
    private(set) var isCycleRunning = false
    /// Un .active che conta (A443 seguito-2, 2.1), arrivato prima della fine del caricamento o durante un tentativo.
    private(set) var isActiveRemembered = false
    /// A443 seguito-2 (2.1): un .background non ancora contato da un .active. Il primo .active dopo un .background
    /// lo conta; un .active senza un .background prima non conta.
    private(set) var isBackgroundPending = false
    private(set) var completedCycles = 0
    private(set) var lastReport: CatalogLoadReport?

    /// A448 — lo stato dei dati di prova: i contenuti veri messi da parte.
    let testData = CatalogTestDataState()
    /// A448 (par. 2.3) — un .active che conta, arrivato con la scrittura niente e i dati di prova in memoria: il nuovo
    /// tentativo parte al ritorno ai dati veri. E' un segno suo, non `isActiveRemembered`: quello dice alla fila che un
    /// tentativo e' in arrivo (`updateBusy`), e con lui l'avviso 4.2 non andrebbe mai a schermo.
    private(set) var isRetryWaitingForRealData = false
    /// A448 (par. 2.2) — le modifiche entrate in memoria il cui salvataggio non e' finito.
    private var savesInFlight = 0
    private var saveWaiters: [CheckedContinuation<Void, Never>] = []

    /// I file assenti al caricamento: «prima non c'era» lo sa il negozio, non fileExists.
    private var absentAtLoad: Set<CatalogFile> = []
    /// I file che un salvataggio di questo processo ha scritto.
    private var writtenThisProcess: Set<CatalogFile> = []
    /// A464 SEGUITO 2 (seguito 2, 2.3) — gli spostamenti della messa da parte del ripristino in corso, per il ritorno se
    /// l'import e' rifiutato (`undoRestore`). nil fuori da un ripristino.
    private var restoreUndo: LibraryRestoreUndo?
    private var waiters: [CheckedContinuation<Void, Never>] = []
    private var saveTail: Task<Void, Never>?
    /// A464 (par. 2.2, 2.3, 2.6) — gli spostamenti delle messe da parte e dei temporanei rimasti.
    private let files: LibraryFileSystem
    /// A464 (par. 2.1, 6.2) — la scrittura permessa, detta al negozio a ogni giro e a ogni strada (gli schermi vuoti).
    private let stateChanged: @MainActor (CatalogWriteMode) -> Void
    /// A464 (par. 2.5) — una rilettura di backtracks.json in corso.
    private(set) var isBacktracksRereadRunning = false
    /// A464 (par. 2.5) — quante riletture di backtracks.json sono finite (per il banco).
    private(set) var completedBacktracksRereads = 0

    init(folderProvider: @escaping FolderProvider,
         io: CatalogDiskIO,
         memory: CatalogMemoryAccess,
         alerts: CatalogAlertQueue?,
         diskPriority: TaskPriority = .utility,
         log: @escaping @MainActor (CatalogLogEvent) -> Void,
         files: LibraryFileSystem = .live,
         stateChanged: @escaping @MainActor (CatalogWriteMode) -> Void = { _ in }) {
        self.folderProvider = folderProvider
        self.io = io
        self.memory = memory
        self.alerts = alerts
        self.diskPriority = diskPriority
        self.log = log
        self.files = files
        self.stateChanged = stateChanged
    }

    /// A caricamento finito e senza un tentativo in corso: il cancello decide subito.
    var isReady: Bool { hasCompletedCycle && !isCycleRunning }

    /// Quanti aspettano la fine del caricamento o del tentativo (per il banco).
    var waitingCount: Int { waiters.count }

    /// La cartella delle basi, dalla cartella scelta al caricamento (nil prima della fine del caricamento).
    var backtracksFolderURL: URL? {
        baseURL?.appendingPathComponent("Backtracks", isDirectory: true)
    }

    // MARK: Il caricamento, una volta sola

    /// Una seconda chiamata non rilegge il disco: aspetta il primo e rende il suo esito.
    @discardableResult
    func load() async -> CatalogLoadReport? {
        await waitUntilReady()
        return lastReport
    }

    /// Aspetta la fine del caricamento (e lo fa partire se non e' ancora partito) e di ogni tentativo.
    func waitUntilReady() async {
        if !hasCompletedCycle && !isCycleRunning {
            startCycle()
        }
        while !isReady {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                waiters.append(continuation)
            }
        }
    }

    /// Il caso .background del gestore di scenePhase (A443 seguito-2, 2.1): l'app e' passata dallo sfondo. Il perche'
    /// resta quello di A443: una lettura coordinata si annulla se l'app viene sospesa, e un'app viene sospesa solo
    /// dopo essere passata in sfondo.
    func sceneEnteredBackground() {
        isBackgroundPending = true
    }

    /// Il caso .active del gestore di scenePhase: il nuovo tentativo, solo da niente e solo dopo un ritorno vero
    /// dallo sfondo (A443 seguito-2, 2.1). Un .active senza un .background prima (il primo .active dell'avvio, un
    /// .inactive per il Centro di Controllo o una notifica) non fa partire niente e non si ricorda; dopo un
    /// .background conta solo il primo .active.
    /// A464 (mandato A464, par. 2.5): con «senza-basi», allo stesso ritorno vero dallo sfondo, si rilegge il solo
    /// backtracks.json (`startBacktracksReread`).
    func sceneBecameActive() {
        guard isBackgroundPending else { return }
        isBackgroundPending = false
        if isCycleRunning || !hasCompletedCycle {
            isActiveRemembered = true
            updateBusy()
            return
        }
        if writeMode == .senzaBasi {
            startBacktracksReread()
            return
        }
        guard writeMode == .niente else { return }
        // A448 (par. 2.3): un caricamento non finisce mai sopra i dati di prova.
        guard !testData.isLoaded else {
            isRetryWaitingForRealData = true
            return
        }
        startCycle()
    }

    /// A464 (par. 2.3, 2.6) — fuori dal filo principale, nello stesso Task della lettura: al primo caricamento, prima
    /// della lettura, i temporanei rimasti (`CatalogTemporaryRule.settleLeftovers`, solo la cartella dei dati); dopo la
    /// lettura, backtracks.json che si mette da parte da solo (`CatalogBacktracksAsideRule`).
    private func startCycle() {
        isCycleRunning = true
        updateBusy()
        let io = self.io
        let base = self.baseURL
        let provider = self.folderProvider
        let priority = self.diskPriority
        let fs = self.files
        let firstCycle = completedCycles == 0
        let stamp = SavedStateRecovery.asideStamp(Date())
        Task { @MainActor in
            let result = await Task.detached(priority: priority) { () -> CatalogCycleResult in
                let folder = base ?? provider()
                var lines: [String] = []
                if firstCycle && fs.itemExists(folder) {
                    lines = CatalogTemporaryRule.settleLeftovers(base: folder, stamp: stamp, fs: fs)
                }
                let snapshot = CatalogDiskIO.readCycle(base: folder, io: io)
                var aside: LibraryAsideOutcome?
                if CatalogBacktracksAsideRule.setsAside(songs: snapshot.songs.status,
                                                        setlists: snapshot.setlists.status,
                                                        backtracks: snapshot.backtracks.status) {
                    aside = LibraryAside.perform(base: snapshot.base, items: [CatalogFile.backtracks.rawValue],
                                                 stamp: stamp, fs: fs)
                }
                return CatalogCycleResult(snapshot: snapshot, temporaryLines: lines, backtracksAside: aside)
            }.value
            self.finishCycle(result)
        }
    }

    private func finishCycle(_ result: CatalogCycleResult) {
        let snapshot = result.snapshot
        let isRetry = completedCycles > 0
        if baseURL == nil { baseURL = snapshot.base }
        for line in result.temporaryLines { log(.note(line)) }
        var plan = CatalogLoadDecision.decide(songs: snapshot.songs.status,
                                              setlists: snapshot.setlists.status,
                                              backtracks: snapshot.backtracks.status)
        // A464 (par. 2.3): backtracks.json messo da parte da solo: le analisi in memoria partono vuote, la scrittura e'
        // «tutto», nessun avviso. Se la messa da parte non riesce resta «senza-basi» e L2, come prima.
        var backtracksSetAside = false
        if let aside = result.backtracksAside {
            log(.note(LibraryAside.logLine(road: "backtracks-illeggibile", aside)))
            if aside.isDone {
                backtracksSetAside = true
                plan = CatalogLoadPlan(songs: plan.songs, setlists: plan.setlists, backtracks: plan.backtracks,
                                       mode: .tutto, takesSongs: true, takesSetlists: true, takesBacktracks: false)
            }
        }
        // Con niente dopo un tentativo tutto resta com'e'. Al primo caricamento, e quando un tentativo esce da
        // niente, la memoria prende quello che dice la decisione (con niente la memoria non e' mai cambiata: ogni
        // modifica e' rifiutata).
        if !(isRetry && plan.mode == .niente) {
            memory.write(CatalogContents(
                songs: plan.takesSongs ? (snapshot.songs.value ?? []) : [],
                setlists: plan.takesSetlists ? (snapshot.setlists.value ?? []) : [],
                backtracks: plan.takesBacktracks ? (snapshot.backtracks.value ?? []) : []))
        }
        writeMode = plan.mode
        let statuses: [(file: CatalogFile, status: CatalogFileStatus, error: String?)] = [
            (file: CatalogFile.songs, status: plan.songs, error: snapshot.songs.error),
            (file: CatalogFile.setlists, status: plan.setlists, error: snapshot.setlists.error),
            (file: CatalogFile.backtracks, status: plan.backtracks, error: snapshot.backtracks.error),
        ]
        var absent: Set<CatalogFile> = []
        var readErrors: [CatalogReadErrorLine] = []
        for item in statuses {
            if item.status == .assente { absent.insert(item.file) }
            if item.status.isUnreadable {
                readErrors.append(CatalogReadErrorLine(file: item.file, error: item.error ?? "-"))
            }
        }
        // A464 (par. 2.3): backtracks.json messo da parte non c'e' piu' al suo posto: «prima non c'era».
        if backtracksSetAside { absent.insert(.backtracks) }
        absentAtLoad = absent
        hasCompletedCycle = true
        completedCycles += 1
        let inMemory = memory.read()
        let report = CatalogLoadReport(songs: plan.songs, setlists: plan.setlists, backtracks: plan.backtracks,
                                       mode: plan.mode, songCount: inMemory.songs.count,
                                       setlistCount: inMemory.setlists.count,
                                       backtrackCount: inMemory.backtracks.count,
                                       readErrors: readErrors, isRetry: isRetry)
        lastReport = report
        log(.loaded(report))
        alerts?.receiveLoad(mode: plan.mode, isRetry: isRetry)
        stateChanged(writeMode)
        // Il .active ricordato: con niente il tentativo parte nello stesso passo, prima che riprenda chi aspettava
        // (che aspetta anche lui); con tutto si dimentica. A464 (par. 2.5): con senza-basi fa partire la rilettura di
        // backtracks.json, a caricamento finito.
        if plan.mode == .niente && isActiveRemembered {
            isActiveRemembered = false
            startCycle()
            return
        }
        let rereadBacktracks = plan.mode == .senzaBasi && isActiveRemembered
        endExclusive()
        if rereadBacktracks { startBacktracksReread() }
    }

    /// La fine di un giro (o di una strada di L1, A464): la fila riparte e chi aspettava riprende. Il .active ricordato
    /// si dimentica: chi chiama ha gia' deciso che cosa farne.
    private func endExclusive() {
        isActiveRemembered = false
        isCycleRunning = false
        updateBusy()
        let resumed = waiters
        waiters = []
        for waiter in resumed { waiter.resume() }
    }

    // MARK: A464 · La rilettura di backtracks.json con «senza-basi» (mandato A464, par. 2.5)

    /// Al ritorno vero dallo sfondo, con «senza-basi», si rilegge il solo backtracks.json. Parte solo con la fila dei
    /// salvataggi vuota (nessun salvataggio in corso o in attesa) e senza i dati di prova in memoria (le basi messe da
    /// parte con i dati veri tornerebbero com'erano al ritorno, e il salvataggio dopo scriverebbe le basi vuote sopra
    /// quelle rilette). Non tocca canzoni e show in memoria. La lettura e la messa da parte fuori dal filo principale.
    private func startBacktracksReread() {
        guard writeMode == .senzaBasi, !isBacktracksRereadRunning, let base = baseURL else { return }
        guard !testData.isLoaded else {
            log(.note("rilettura backtracks.json saltata motivo:dati-di-prova"))
            return
        }
        guard savesInFlight == 0 else {
            log(.note("rilettura backtracks.json saltata motivo:salvataggi-in-fila"))
            return
        }
        isBacktracksRereadRunning = true
        let io = self.io
        let fs = self.files
        let priority = self.diskPriority
        let stamp = SavedStateRecovery.asideStamp(Date())
        Task { @MainActor in
            let (read, aside) = await Task.detached(priority: priority) {
                () -> (CatalogFileRead<[BacktrackFile]>, LibraryAsideOutcome?) in
                var names: Set<String>?
                var listError: String?
                do {
                    names = Set(try io.listDirectory(base))
                } catch {
                    listError = String(describing: error)
                }
                let read = CatalogDiskIO.readCatalogFile(.backtracks, as: [BacktrackFile].self, base: base,
                                                         names: names, listError: listError, io: io)
                var aside: LibraryAsideOutcome?
                if CatalogBacktracksAsideRule.contentUnreadable(read.status) {
                    aside = LibraryAside.perform(base: base, items: [CatalogFile.backtracks.rawValue],
                                                 stamp: stamp, fs: fs)
                }
                return (read, aside)
            }.value
            self.finishBacktracksReread(read, aside: aside)
        }
    }

    private func finishBacktracksReread(_ read: CatalogFileRead<[BacktrackFile]>, aside: LibraryAsideOutcome?) {
        isBacktracksRereadRunning = false
        completedBacktracksRereads += 1
        if let aside { log(.note(LibraryAside.logLine(road: "backtracks-illeggibile", aside))) }
        guard writeMode == .senzaBasi, !testData.isLoaded else {
            log(.note("rilettura backtracks.json esito:\(read.status.logLabel) poi:niente-cambia motivo:stato-cambiato"))
            return
        }
        var taken: [BacktrackFile]?
        switch read.status {
        case .letto:
            taken = read.value ?? []
        case .assente:
            taken = []
            absentAtLoad.insert(.backtracks)
        case .illeggibile:
            if aside?.isDone == true {
                taken = []
                absentAtLoad.insert(.backtracks)
            }
        }
        guard let taken else {
            log(.note("rilettura backtracks.json esito:\(read.status.logLabel) errore:\(read.error ?? "-") poi:resta-senza-basi"))
            return
        }
        var contents = memory.read()
        contents.backtracks = taken
        memory.write(contents)
        writeMode = .tutto
        log(.note("rilettura backtracks.json esito:\(read.status.logLabel) basi:\(taken.count) poi:scrittura-tutto"))
        alerts?.receiveBacktracksBack()
        stateChanged(writeMode)
    }

    // MARK: A464 · Le due strade di L1 (mandato A464, par. 2.1, 2.2)

    /// Coi dati di prova in memoria la strada e' rifiutata come una modifica (4.2), prima di toccare qualunque file; con
    /// la scrittura che non e' «niente» non c'e' niente da mettere da parte.
    private enum RoadGate {
        case go
        case refused(CatalogRejection)
        case notNeeded
    }

    private func roadGate(_ road: LibraryRoad) -> RoadGate {
        if testData.isLoaded {
            log(.rejected(gesture: road.rawValue, reason: .datiDiProva))
            alerts?.receive(.rifiutato(.datiDiProva), origin: .screen)
            return .refused(.datiDiProva)
        }
        if writeMode != .niente {
            log(.note("strada:\(road.rawValue) non necessaria scrittura:\(writeMode.rawValue)"))
            return .notNeeded
        }
        return .go
    }

    /// Mette da parte i tre file che ci sono e la cartella delle basi (`LibraryAside`), fuori dal filo principale.
    private func setLibraryAside(_ road: LibraryRoad) async -> LibraryAsideOutcome {
        guard let base = baseURL else {
            let outcome = LibraryAsideOutcome.failed(step: "cartella", error: "cartella dei dati non scelta",
                                                     undone: [], notUndone: [])
            log(.note(LibraryAside.logLine(road: road.rawValue, outcome)))
            return outcome
        }
        let fs = self.files
        let stamp = SavedStateRecovery.asideStamp(Date())
        let outcome = await Task.detached(priority: diskPriority) { () -> LibraryAsideOutcome in
            let present: Set<String>
            do {
                present = Set(try fs.listDirectory(base))
            } catch {
                return .failed(step: "elenco", error: String(describing: error), undone: [], notUndone: [])
            }
            let items = LibraryAsideRule.items(present: present, files: CatalogFile.allCases,
                                               includeBacktracksFolder: true)
            return LibraryAside.perform(base: base, items: items, stamp: stamp, fs: fs)
        }.value
        log(.note(LibraryAside.logLine(road: road.rawValue, outcome)))
        return outcome
    }

    /// La libreria vuota in memoria e la scrittura «tutto»: i tre file non ci sono piu' al loro posto.
    private func switchToEmptyLibrary() {
        memory.write(CatalogContents())
        writeMode = .tutto
        absentAtLoad = Set(CatalogFile.allCases)
        writtenThisProcess = []
    }

    /// 2.1 a, «Restore»: aspetta la fine del caricamento; il rifiuto coi dati di prova; la messa da parte; la memoria
    /// vuota e la scrittura «tutto». Dopo, chi chiama fa entrare il backup col passo dell'import di oggi. Durante la
    /// messa da parte il cancello aspetta e un .active si ricorda, come durante un giro di lettura.
    func beginRestore() async -> LibraryRoadStart {
        await waitUntilReady()
        switch roadGate(.restore) {
        case .go: break
        case .refused(let reason): return .refused(reason)
        case .notNeeded: return .notNeeded
        }
        isCycleRunning = true
        updateBusy()
        let aside = await setLibraryAside(.restore)
        // A464 SEGUITO 2 (seguito 2, 2.3; risposta al fermo, 1.1): gli spostamenti si conservano, come nella libreria nuova,
        // per il ritorno se l'import e' rifiutato. ⚠️ CORRETTO A464 seguito 2 — prima: «guard aside.isDone else {».
        guard case .done(_, let moves) = aside else {
            finishRoad()
            return .asideFailed(aside)
        }
        restoreUndo = LibraryRestoreUndo(moves: moves, absentAtLoad: absentAtLoad,
                                         writtenThisProcess: writtenThisProcess)
        switchToEmptyLibrary()
        log(.note("strada:\(LibraryRoad.restore.rawValue) memoria:vuota scrittura:tutto"))
        alerts?.receiveLibraryBack()
        finishRoad()
        return .ready
    }

    /// A464 SEGUITO 2 (seguito 2, 2.3) — il ripristino e' finito con l'import fatto: gli spostamenti non servono piu'.
    func forgetRestoreUndo() {
        restoreUndo = nil
    }

    /// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.3; N1 della verifica del seguito 1; risposta al fermo, 1.1) — IL RITORNO
    /// DEL RIPRISTINO. L'import del ripristino rifiutato dopo la messa da parte (QBeatsBackupManager.importSelected, ai due
    /// punti del rifiuto): la libreria torna com'era, come la libreria nuova che non si salva. Fuori dal filo principale:
    /// se nella cartella dei dati c'e' la cartella delle basi ed e' vuota, si toglie (in ogni caso l'ha creata l'import:
    /// quella dell'utente e' in MessiDaParte, o non c'era; `moveItem` non sovrascrive, e senza toglierla la cartella
    /// dell'utente non tornerebbe); poi gli spostamenti tornano indietro (`LibraryAside.undo`). Poi la memoria vuota (salvo
    /// i dati di prova in memoria, che tengono la loro copia dei contenuti veri), la scrittura «niente», i due insiemi di
    /// prima, la riga di registro. Se la cartella delle basi non e' vuota, o un elemento non torna, non si toglie niente:
    /// quello che resta e' in MessiDaParte e la riga lo dice («non-tornati:…», «completo:0»; limite N2). Rende vero se
    /// tutto e' tornato com'era. Durante il ritorno il cancello aspetta, come durante la messa da parte.
    func undoRestore() async -> Bool {
        guard let undo = restoreUndo else {
            log(.note("strada:\(LibraryRoad.restore.rawValue) import rifiutato ritorno:non-possibile motivo:nessuna-messa-da-parte"))
            return false
        }
        restoreUndo = nil
        await waitUntilReady()
        isCycleRunning = true
        updateBusy()
        let fs = self.files
        let basesFolder = baseURL?.appendingPathComponent(LibraryAsideRule.backtracksFolderName, isDirectory: true)
        let back = await Task.detached(priority: diskPriority) {
            () -> (folder: LibraryEmptyFolderOutcome, undone: [String], notUndone: [String]) in
            let folder = basesFolder.map { LibraryAside.removeIfEmpty($0, fs: fs) } ?? .absent
            let result = LibraryAside.undo(undo.moves, fs: fs)
            return (folder: folder, undone: result.undone, notUndone: result.notUndone)
        }.value
        if !testData.isLoaded {
            memory.write(CatalogContents())
        }
        writeMode = .niente
        absentAtLoad = undo.absentAtLoad
        writtenThisProcess = undo.writtenThisProcess
        let complete = back.notUndone.isEmpty && back.folder.leavesNothing
        let removed = back.folder == .removed ? LibraryAsideRule.backtracksFolderName : "-"
        log(.note("strada:\(LibraryRoad.restore.rawValue) import rifiutato cartella-basi:\(back.folder.rawValue) tolti:\(removed) tornati:\(back.undone.joined(separator: ",").ifEmptyDash) non-tornati:\(back.notUndone.joined(separator: ",").ifEmptyDash) completo:\(complete ? 1 : 0)"))
        finishRoad()
        return complete
    }

    /// 2.1 b, «Start new library»: la messa da parte, la memoria vuota, la scrittura «tutto», il salvataggio della
    /// libreria vuota. Se il salvataggio non riesce tutto torna com'era: i file vuoti appena scritti si tolgono (sono
    /// della strada, non dell'utente) e quello che si era spostato torna al suo posto.
    func startNewLibrary() async -> LibraryNewOutcome {
        await waitUntilReady()
        switch roadGate(.newLibrary) {
        case .go: break
        case .refused(let reason): return .refused(reason)
        case .notNeeded: return .notNeeded
        }
        isCycleRunning = true
        updateBusy()
        let aside = await setLibraryAside(.newLibrary)
        guard case .done(_, let moves) = aside, let base = baseURL else {
            finishRoad()
            if case .failed(_, _, _, let notUndone) = aside { return .failed(complete: notUndone.isEmpty) }
            return .failed(complete: true)
        }
        let previousAbsent = absentAtLoad
        let previousWritten = writtenThisProcess
        switchToEmptyLibrary()
        let io = self.io
        let fs = self.files
        let removable = Set(CatalogFile.allCases)
        let (outcome, writeDuration) = await Task.detached(priority: diskPriority) {
            () -> (CatalogWriteOutcome, Duration) in
            let clock = ContinuousClock()
            let start = clock.now
            let outcome = CatalogDiskIO.writeAll(CatalogContents(), mode: .tutto, base: base,
                                                 removableIfGone: removable, io: io)
            return (outcome, start.duration(to: clock.now))
        }.value
        if let failure = outcome.failure {
            log(.writeFailed(failure, writeDuration: writeDuration))
            let written = outcome.written
            let back = await Task.detached(priority: diskPriority) { () -> (removed: [String], undone: [String], notUndone: [String]) in
                var removed: [String] = []
                for file in written {
                    if (try? fs.removeItem(base.appendingPathComponent(file.rawValue))) != nil {
                        removed.append(file.rawValue)
                    }
                }
                let undo = LibraryAside.undo(moves, fs: fs)
                return (removed: removed, undone: undo.undone, notUndone: undo.notUndone)
            }.value
            memory.write(CatalogContents())
            writeMode = .niente
            absentAtLoad = previousAbsent
            writtenThisProcess = previousWritten
            let complete = back.notUndone.isEmpty && back.removed.count == written.count
            log(.note("strada:\(LibraryRoad.newLibrary.rawValue) salvataggio non riuscito tolti:\(back.removed.joined(separator: ",").ifEmptyDash) tornati:\(back.undone.joined(separator: ",").ifEmptyDash) non-tornati:\(back.notUndone.joined(separator: ",").ifEmptyDash) completo:\(complete ? 1 : 0)"))
            finishRoad()
            return .failed(complete: complete)
        }
        writtenThisProcess.formUnion(outcome.written)
        log(.saved(files: outcome.written.count, songs: 0, setlists: 0, backtracks: 0, writeDuration: writeDuration))
        log(.note("strada:\(LibraryRoad.newLibrary.rawValue) esito:pronta"))
        alerts?.receiveLibraryBack()
        finishRoad()
        return .done
    }

    /// La fine di una strada: come la fine di un giro; il .active ricordato fa partire il tentativo se la scrittura e'
    /// ancora «niente» (senza i dati di prova).
    private func finishRoad() {
        let retry = isActiveRemembered && writeMode == .niente && !testData.isLoaded
        endExclusive()
        stateChanged(writeMode)
        if retry { startCycle() }
    }

    private func updateBusy() {
        alerts?.setLoadBusy(isCycleRunning || isActiveRemembered)
    }

    // MARK: I dati di prova (A448, Fase 1, mandato 3)

    /// Mette in memoria canzoni e scalette di prova. Aspetta la fine del caricamento (e di un tentativo) e dei salvataggi
    /// in fila, anche di quelli entrati mentre aspetta; poi, in un passo solo sul filo principale e senza await in mezzo,
    /// mette da parte i contenuti veri com'erano in memoria e mette quelli di prova. Le basi in memoria restano quelle
    /// vere; la scrittura permessa, la cartella e i file assenti al caricamento non cambiano.
    func loadTestData(songs: [Song], setlists: [Setlist]) async {
        while !isReady || savesInFlight > 0 {
            await waitUntilReady()
            await waitUntilSavesEnd()
        }
        var contents = memory.read()
        testData.begin(real: contents)
        contents.songs = songs
        contents.setlists = setlists
        memory.write(contents)
        log(.testDataLoaded(songs: songs.count, setlists: setlists.count))
    }

    /// «Back to my data»: in un passo solo rimette in memoria i contenuti veri messi da parte, com'erano, senza leggere
    /// il disco. Una modifica non ancora salvata torna com'era e si salva con la modifica dopo. Con la scrittura niente
    /// parte prima il tentativo ricordato, poi L1 va in fila: con la fila ferma durante il tentativo L1 non compare prima
    /// della fine, e se il tentativo torna a tutto lo toglie (`CatalogAlertQueue.receiveLoad`).
    func returnToRealData() {
        guard let real = testData.end() else { return }
        memory.write(real)
        log(.realDataBack(songs: real.songs.count, setlists: real.setlists.count, backtracks: real.backtracks.count))
        let retry = isRetryWaitingForRealData
        isRetryWaitingForRealData = false
        if retry && writeMode == .niente {
            startCycle()
        }
        alerts?.receiveReturnToRealData(mode: writeMode)
    }

    private func waitUntilSavesEnd() async {
        while savesInFlight > 0 {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                saveWaiters.append(continuation)
            }
        }
    }

    private func saveDidEnd() {
        savesInFlight -= 1
        guard savesInFlight == 0 else { return }
        let resumed = saveWaiters
        saveWaiters = []
        for waiter in resumed { waiter.resume() }
    }

    // MARK: Il cancello

    /// Ogni metodo che cambia il catalogo passa da qui. A caricamento finito, e senza un tentativo in corso, la
    /// decisione e il cambio della memoria stanno nello stesso passo sul filo principale, senza await in mezzo; la
    /// memoria a schermo cambia prima del salvataggio.
    @discardableResult
    func perform(_ change: CatalogChange) async -> CatalogGateResponse {
        if !isReady {
            await waitUntilReady()
        }
        var rejection: CatalogRejection?
        if testData.isLoaded {
            rejection = .datiDiProva   // A448 (par. 2.3): il primo motivo
        } else if writeMode == .niente {
            rejection = .libreriaNonCaricata
        } else if writeMode == .senzaBasi && change.kind != .songsAndShows {
            rejection = .basiNonCaricate
        }
        var next = memory.read()
        if rejection == nil, case .rejected(let reason) = change.apply(&next) {
            rejection = reason
        }
        if let rejection {
            log(.rejected(gesture: change.gesture, reason: rejection))
            let response = CatalogGateResponse.rifiutato(rejection)
            alerts?.receive(response, origin: change.origin)
            return response
        }
        savesInFlight += 1   // A448 (par. 2.2): nello stesso passo del cambio della memoria; lo toglie la fila dei salvataggi
        memory.write(next)
        let response = await enqueueSave()
        alerts?.receive(response, origin: change.origin)
        return response
    }

    /// Il passo unico dell'import: canzoni, scalette e basi vincitrici entrano in memoria in un passo solo, con un
    /// salvataggio solo. Il merge delle basi e' quello di BacktrackFile.merged, come prima di A443.
    func performImport(songs: [Song], setlists: [Setlist],
                       incomingBacktracks: [BacktrackFile]) async -> CatalogImportOutcome {
        let merged = CatalogImportMergeCounter()
        let change = CatalogChange(gesture: "import", kind: .importStep) { contents in
            contents.songs.append(contentsOf: songs)
            contents.setlists.append(contentsOf: setlists)
            for incoming in incomingBacktracks {
                let existing = contents.backtracks.first { $0.filename == incoming.filename }
                let winner = BacktrackFile.merged(existing: existing, incoming: incoming)
                if winner != existing {
                    if let index = contents.backtracks.firstIndex(where: { $0.filename == winner.filename }) {
                        contents.backtracks[index] = winner
                    } else {
                        contents.backtracks.append(winner)
                    }
                    merged.count += 1
                }
            }
            return .applied
        }
        let response = await perform(change)
        return CatalogImportOutcome(response: response, backtracksMerged: merged.count)
    }

    /// L'import, prima di toccare qualunque cosa: aspetta il caricamento; con i dati di prova in memoria, o se la
    /// scrittura non e' tutto, il rifiuto.
    func importRefusal() async -> CatalogRejection? {
        await waitUntilReady()
        let rejection: CatalogRejection?
        if testData.isLoaded {
            rejection = .datiDiProva
        } else {
            switch writeMode {
            case .tutto: rejection = nil
            case .senzaBasi: rejection = .basiNonCaricate
            case .niente: rejection = .libreriaNonCaricata
            }
        }
        if let rejection {
            log(.rejected(gesture: "import", reason: rejection))
        }
        return rejection
    }

    /// A456 (mandato A456, par. 2.4) — la cancellazione, prima della conferma: nella forma di `importRefusal` (aspetta il
    /// caricamento, non scrive, una riga di registro), coi motivi del cancello per una modifica `.songsAndShows`
    /// (`CatalogDeletion.gateRefusal`: i dati di prova, poi la scrittura «niente»; con «senza-basi» nessun rifiuto). Il
    /// cancello al momento della scrittura (`perform`) resta.
    func deletionRefusal(gesture: String) async -> CatalogRejection? {
        await waitUntilReady()
        let rejection = CatalogDeletion.gateRefusal(testDataLoaded: testData.isLoaded, writeMode: writeMode)
        if let rejection {
            log(.rejected(gesture: gesture, reason: rejection))
        }
        return rejection
    }

    /// L'export: aspetta il caricamento; con i dati di prova o con niente si rifiuta, con senza-basi si fa senza le
    /// analisi.
    func exportPermission() async -> CatalogExportPermission {
        await waitUntilReady()
        if testData.isLoaded {
            log(.rejected(gesture: "export", reason: .datiDiProva))
            return .refusedTestData
        }
        switch writeMode {
        case .tutto:
            return .full
        case .senzaBasi:
            return .withoutBacktrackAnalysis
        case .niente:
            log(.rejected(gesture: "export", reason: .libreriaNonCaricata))
            return .refused
        }
    }

    // MARK: La fila dei salvataggi

    #if DEBUG
    /// A443 SEGUITO-1 (solo DEBUG): aspetta la fine dei salvataggi gia' in fila, per lo strumento di prova dei file
    /// del catalogo (Models/CatalogTestBench.swift), che scrive nella cartella dei dati fuori dal cancello.
    func waitForPendingSaves() async {
        _ = await saveTail?.value
    }
    #endif

    /// Un salvataggio alla volta, nell'ordine in cui sono chiesti; ognuno prende la memoria e la scrittura permessa
    /// nel momento in cui parte, non quando e' chiesto.
    private func enqueueSave() async -> CatalogGateResponse {
        let previous = saveTail
        let job = Task { @MainActor () -> CatalogGateResponse in
            _ = await previous?.value
            let response = await self.runSave()
            self.saveDidEnd()
            return response
        }
        saveTail = Task { @MainActor in
            _ = await job.value
        }
        return await job.value
    }

    private func runSave() async -> CatalogGateResponse {
        if testData.isLoaded {
            // A448 (par. 2.3), la seconda linea: coi dati di prova in memoria non si scrive nessun file. Non succede:
            // il caricamento dei dati di prova aspetta la fine della fila. La modifica vera che aveva chiesto il
            // salvataggio e' gia' nei contenuti messi da parte, e si salva con la modifica dopo il ritorno.
            let failure = CatalogSaveFailure(file: CatalogRejection.datiDiProva.rawValue,
                                             error: "dati di prova in memoria: nessun file scritto",
                                             temporaryLeft: nil, originalLocation: nil)
            log(.saveFailed(failure))
            return .nonSalvato(failure)
        }
        guard let base = baseURL else {
            // Non succede: la cartella c'e' a caricamento finito, e il cancello aspetta il caricamento.
            let failure = CatalogSaveFailure(file: "cartella", error: "cartella dei dati non scelta",
                                             temporaryLeft: nil, originalLocation: nil)
            log(.saveFailed(failure))
            return .nonSalvato(failure)
        }
        let contents = memory.read()
        let mode = writeMode
        let removable = absentAtLoad.subtracting(writtenThisProcess)
        let io = self.io
        // A454 (par. 2.4) — la durata dall'inizio alla fine di `writeAll`, dentro il Task della scrittura, con l'orologio
        // che va sempre avanti (`ContinuousClock`, https://developer.apple.com/documentation/swift/continuousclock).
        let (outcome, writeDuration) = await Task.detached(priority: diskPriority) { () -> (CatalogWriteOutcome, Duration) in
            let clock = ContinuousClock()
            let start = clock.now
            let outcome = CatalogDiskIO.writeAll(contents, mode: mode, base: base, removableIfGone: removable, io: io)
            return (outcome, start.duration(to: clock.now))
        }.value
        writtenThisProcess.formUnion(outcome.written)
        if let failure = outcome.failure {
            log(.writeFailed(failure, writeDuration: writeDuration))
            return .nonSalvato(failure)
        }
        log(.saved(files: outcome.written.count, songs: contents.songs.count,
                   setlists: contents.setlists.count, backtracks: contents.backtracks.count,
                   writeDuration: writeDuration))
        return .salvato
    }
}

/// A464 — il trattino delle righe di registro al posto di un elenco vuoto.
private extension String {
    var ifEmptyDash: String { isEmpty ? "-" : self }
}
