import Foundation

// === A478 · FASE 1, MANDATO 6, PARTE C, PEZZO E3 (31/12/2026) — LE REGOLE DEL FOGLIO «EXPORT BACKUP» ===
// Mandato A478, par. 3 e 5.4; CD025 _7 §0 e §2; CD020 §2 e §6. Che cosa dicono le pagine lo rende `ExportPages`. Qui il resto
// che non e' disegno, perche' il banco compila QBeats/Models e non le viste: se il foglio si puo' usare, che cosa e' scelto,
// che cosa succede quando finisce la condivisione e che cosa resta a schermo dell'ultimo export. Solo Foundation; le righe di
// registro le scrive il foglio (BackupView.swift).

// MARK: - a) lo stato

/// Gemello di `ImportSheetGate`: gli stessi motivi, nello stesso ordine, di `CatalogPersistence.exportPermission`
/// (FoglioExportA478Tests li confronta uno per uno), che resta dentro l'export come seconda linea.
enum ExportSheetGate: Equatable, Sendable {
    /// Che cosa c'e' sul telefono non si sa ancora.
    case waiting
    /// E1 o i dati di prova: il testo e' quello dell'errore.
    case refused(CatalogAccessError)
    /// `withoutBacktrackData`: il backup sara' senza le analisi delle basi (E2).
    case open(withoutBacktrackData: Bool)

    /// `writeMode`: la scrittura permessa, nil finche' il primo caricamento non e' finito. `isLoadBusy`: un caricamento o un
    /// tentativo in corso (`CatalogAlertQueue.isLoadBusy`).
    static func state(hasTestData: Bool, writeMode: CatalogWriteMode?, isLoadBusy: Bool) -> ExportSheetGate {
        // Prima di tutto e senza aspettare: coi dati di prova l'export si rifiuta comunque finisca il caricamento.
        if hasTestData { return .refused(.exportRefusedTestData) }
        guard let writeMode, !isLoadBusy else { return .waiting }
        switch writeMode {
        case .niente: return .refused(.exportRefused)
        case .senzaBasi: return .open(withoutBacktrackData: true)
        case .tutto: return .open(withoutBacktrackData: false)
        }
    }

    var isOpen: Bool {
        if case .open = self { return true }
        return false
    }

    /// Il nome nella riga di registro «foglio stato:».
    var logLabel: String {
        switch self {
        case .waiting: return "attesa"
        case .open(withoutBacktrackData: false): return "aperto"
        case .open(withoutBacktrackData: true): return "aperto-senza-analisi"
        case .refused(.exportRefused): return "rifiuto-E1"
        case .refused(.exportRefusedTestData): return "rifiuto-dati-di-prova"
        // I tre dell'import: `state` non li rende.
        case .refused(.importRefused), .refused(.importRefusedBacktracks), .refused(.importRefusedTestData): return "rifiuto"
        }
    }
}

// MARK: - h) le scelte

struct ExportSheetChoices: Equatable, Sendable {
    var songIDs: Set<UUID>
    var showIDs: Set<UUID>
    var includeSettings: Bool
    var includeAudio: Bool

    /// Tutto il telefono, e le due levette accese.
    static func atOpening(songs: [Song], shows: [Setlist]) -> ExportSheetChoices {
        ExportSheetChoices(songIDs: Set(songs.map(\.id)), showIDs: Set(shows.map(\.id)), includeSettings: true,
                           includeAudio: true)
    }
}

/// Da che cosa dipendono il peso e le basi che mancano: le canzoni scelte con la loro base, e «Audio». Il foglio rilegge il
/// disco solo quando questo valore cambia (mandato A478, par. 5.3).
struct ExportDiskQuestion: Equatable, Sendable {
    struct SongBase: Equatable, Sendable {
        let id: UUID
        let base: String?
    }

    let songs: [SongBase]
    let includeAudio: Bool

    init(songs: [Song], choices: ExportSheetChoices) {
        self.songs = songs.filter { choices.songIDs.contains($0.id) }.map { SongBase(id: $0.id, base: $0.backtrackFilename) }
        includeAudio = choices.includeAudio
    }
}

// MARK: - Le pagine

/// Le due pagine dietro. Il valore e' il nome nella riga di registro «foglio pagina:».
enum ExportSheetPage: String, Equatable, Sendable, CaseIterable {
    case songs
    case shows

    /// Quello della sua riga sulla prima pagina.
    var title: String {
        switch self {
        case .songs: return BackupPageText.songsTitle
        case .shows: return BackupPageText.showsTitle
        }
    }

    /// La pagina c'e' finche' la prima pagina ha la sua riga.
    func isThere(in first: ExportFirstPage) -> Bool {
        switch self {
        case .songs: return first.songs != nil
        case .shows: return first.shows != nil
        }
    }
}

// MARK: - g) che cosa resta dell'ultimo export

/// Quello che il foglio dice dopo un export riuscito. Vale finche' non cambia una spunta, una levetta o il nome.
struct ExportLast {
    /// Le canzoni la cui base non e' entrata, dal conto dell'export.
    let basesLeftOut: [Song]
    /// Quel backup e' senza le analisi delle basi, dal permesso di quell'export.
    let leavesOutBacktrackData: Bool
    /// Di quel backup c'era qualcosa da dire (`ExportFirstPage.hasNotices`).
    let hasNotices: Bool
    /// Le scelte e il nome di quell'export.
    let choices: ExportSheetChoices
    let name: String
    /// La condivisione e' finita bene: a sinistra c'e' «Close». Se il file sia salvato, l'app non lo sa.
    var isShared = false

    /// nil appena le scelte o il nome non sono piu' quelli: chi lo tiene lo butta, e rimettere una spunta non lo riporta.
    func kept(choices: ExportSheetChoices, name: String) -> ExportLast? {
        self.choices == choices && self.name == name ? self : nil
    }
}

// MARK: - f) la fine della condivisione

/// Che cosa ha detto iOS.
enum ExportShareOutcome: Equatable, Sendable {
    case done
    case cancelled
    /// Col testo dell'errore.
    case failed(String)

    /// I valori di `UIActivityViewController.CompletionWithItemsHandler`
    /// (https://developer.apple.com/documentation/uikit/uiactivityviewcontroller/completionwithitemshandler-swift.typealias).
    /// Un errore che dice «annullato dall'utente» (https://developer.apple.com/documentation/foundation/cocoaerror/usercancelled)
    /// non e' un errore da mostrare.
    init(completed: Bool, error: Error?) {
        if let error {
            self = (error as? CocoaError)?.code == .userCancelled ? .cancelled : .failed(error.localizedDescription)
        } else {
            self = completed ? .done : .cancelled
        }
    }

    /// Il nome nella riga di registro «condivisione esito:».
    var logLabel: String {
        switch self {
        case .done: return "fatta"
        case .cancelled: return "annullata"
        case .failed: return "errore"
        }
    }
}

/// Una risposta di iOS, con la strada scelta (il `rawValue` di `UIActivity.ActivityType`); nil se non c'e'.
struct ExportShareAnswer: Equatable, Sendable {
    let outcome: ExportShareOutcome
    let activityType: String?
}

/// Quando la fine della condivisione si applica: una volta sola, quando ci sono la risposta di iOS e il foglio di condivisione
/// chiuso, in qualunque ordine. Apple dice che il gestore gira «after the activity view controller is dismissed»
/// (https://developer.apple.com/documentation/uikit/uiactivityviewcontroller); se prima o dopo che SwiftUI dica chiuso il suo
/// foglio non e' misurato.
struct ExportShareWait: Equatable, Sendable {
    private var round = 0
    private var isPending = false
    private var isClosed = false
    private var answer: ExportShareAnswer? = nil

    /// Un foglio di condivisione che si apre: rende il suo numero, da ridare con la risposta.
    mutating func begin() -> Int {
        forget()
        round += 1
        isPending = true
        return round
    }

    /// Un «Export» nuovo: quello che arriva ancora dalla condivisione di prima non conta.
    mutating func forget() {
        isPending = false
        isClosed = false
        answer = nil
    }

    /// Una risposta. Prima della chiusura vale l'ultima. Rende quella da applicare, se e' il momento.
    mutating func answered(_ answer: ExportShareAnswer, round: Int) -> ExportShareAnswer? {
        guard isPending, round == self.round else { return nil }
        self.answer = answer
        return settled()
    }

    /// Il foglio di condivisione non c'e' piu'. Rende la risposta da applicare, se c'e' gia'.
    mutating func closed() -> ExportShareAnswer? {
        guard isPending else { return nil }
        isClosed = true
        return settled()
    }

    private mutating func settled() -> ExportShareAnswer? {
        guard isClosed, let answer else { return nil }
        forget()
        return answer
    }
}

/// Che cosa fa il foglio alla fine della condivisione.
enum ExportShareEnding {
    /// Fatta, e niente da dire: si chiude da solo.
    case closes
    /// Resta. `last`: che cosa tiene dell'export; `error`: il testo della scheda rossa.
    case stays(last: ExportLast?, error: String?)

    /// `last`: quello che il foglio tiene ancora di quell'export; nil se intanto e' cambiata una scelta, e allora il foglio non
    /// si chiude sotto le dita.
    static func of(_ outcome: ExportShareOutcome, last: ExportLast?) -> ExportShareEnding {
        switch outcome {
        case .done:
            guard var last else { return .stays(last: nil, error: nil) }
            guard last.hasNotices else { return .closes }
            last.isShared = true
            return .stays(last: last, error: nil)
        case .cancelled:
            return .stays(last: nil, error: nil)
        case .failed(let text):
            return .stays(last: nil, error: text)
        }
    }
}
