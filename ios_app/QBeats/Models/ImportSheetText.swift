import Foundation

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1 (28/12/2026) — I TESTI NUOVI DEL FOGLIO DELL'IMPORT ===
// In un posto solo, ognuno col foglio da cui viene e la firma (mandato A474, par. 3.13).
enum ImportSheetText {

    // MARK: La barra, le levette e «Close» — i testi che `ImportView` scriveva a mano, presi com'erano (mandato A475, par. 2.6)

    static let sheetTitle = "Import backup"
    static let cancel = "Cancel"
    static let importAction = "Import"
    static let close = "Close"
    static let appSettings = "App settings"
    static let includeAudio = "Include audio"
    static let exportedOn = "Exported on"

    /// Sotto «App settings» (153 A). TESTO CD012 §3.2, firmato il 15/12.
    static let appSettingsNote = "Volumes, click mute, reminders. On: the backup's replace yours. Off: yours stay."

    // MARK: «For all» per la voce — TESTO CD021 _2 §6, firmato il 23/12

    /// Quando una delle due voci e' accesa.
    static let forAllSpoken = "For all"
    /// Quando non lo e' nessuna: le righe hanno scelte diverse.
    static let forAllMixedSpoken = "For all, mixed"

    static func forAllSpoken(isMixed: Bool) -> String {
        isMixed ? forAllMixedSpoken : forAllSpoken
    }

    // MARK: Le testate — TESTO CD012 §3.1 a, firmato il 15/12; CD006 _3 6.4, firmato il 29/11; CD013 _3 A2, firmato il 17/12
    // Il numero e' quello delle schede sotto: mai «(0)», con zero la testata non c'e'.

    static func cantBeImported(_ count: Int) -> String { "Can't be imported (\(count))" }
    static func songsHere(_ count: Int) -> String { "Already on this device (\(count))" }
    static func showsHere(_ count: Int) -> String { "Shows already on this device (\(count))" }
    static func newSongs(_ count: Int) -> String { "Songs (\(count))" }
    static func newShows(_ count: Int) -> String { "Shows (\(count))" }

    // MARK: La scelta — TESTO CD022 §2 (175 A), firmato il 23/12; «For all:» e' di CD006 _3 6.4

    static let forAll = "For all:"
    static let keep = "Keep"
    static let replace = "Replace"
    /// Una volta sola, sotto la prima sezione dove c'e' da scegliere.
    static let keepOrReplace = "Keep yours, or replace it with the backup's."

    // MARK: Le uguali — TESTO CD006 _3 6.4 (134), firmato il 29/11; CD021 _2 §3 e §8, firmato il 23/12

    /// Tutto uguale: il titolo del blocco grande.
    static let alreadyOnThisDevice = "Already on this device"

    /// Sotto la testata della sua sezione, che dice gia' di che cosa si parla.
    static func sameUnderHeader(_ count: Int) -> String { "\(count) already here, the same" }

    /// Senza la testata, e nel risultato: da sola deve dire di che cosa parla.
    static func sameSongs(_ count: Int) -> String { "\(songs(count)) already here, the same" }
    static func sameShows(_ count: Int) -> String { "\(shows(count)) already here, the same" }

    // MARK: I conti — TESTO CD013 _3 A2 («48 songs · 6 shows»), firmato il 17/12

    /// «48 songs», «1 song», «0 songs»: anche la riga grigia della scheda di uno show (CD012 §3.1 c).
    static func songs(_ count: Int) -> String { count == 1 ? "1 song" : "\(count) songs" }
    static func shows(_ count: Int) -> String { count == 1 ? "1 show" : "\(count) shows" }

    /// Tutto il backup, sotto il giorno: «48 songs · 6 shows».
    static func totals(songs songCount: Int, shows showCount: Int) -> String {
        "\(songs(songCount)) \(AdmissibilityText.dot) \(shows(showCount))"
    }

    // MARK: Le righe ambra delle schede

    /// TESTO CD013 _3 A4, firmato il 17/12.
    static let withoutBackingTrack = "Without backing track"

    /// Lo show a cui mancano delle canzoni, sulla sua scheda: «10 of 12 songs»; «no songs» se non ne resta nessuna. TESTO
    /// CD012 §3.1 c, firmato il 15/12: le parole di `AdmissibilityText.showShortened` senza il nome, che e' il titolo.
    static func songsLeft(_ remaining: Int, of original: Int) -> String {
        remaining == 0 ? AdmissibilityText.noSongs : "\(remaining) of \(original) songs"
    }

    /// «Sagra will be without it» · «Sagra and Prove will be without it» · «Sagra and 2 more will be without it». TESTO CD012
    /// §3.1 b, firmato il 15/12. In due parti: `name` e' quella che la scheda taglia coi puntini, `tail` resta intera; lo
    /// spazio in mezzo lo mette la scheda. nil senza nessuno show; uno show senza nome e' «Untitled show».
    static func willBeWithout(showNames: [String]) -> (name: String, tail: String)? {
        let shown = showNames.prefix(2).map { CatalogDeletion.showName($0) }
        guard let first = shown.first else { return nil }
        switch showNames.count {
        case 1: return (first, "will be without it")
        case 2: return ("\(first) and \(shown[1])", "will be without it")
        default: return (first, "and \(showNames.count - 1) more will be without it")
        }
    }

    // MARK: Il risultato, dopo «Import»

    /// Le testate. «Import complete» e' il testo del foglio di prima di A475; «Library restored» e «Nothing imported» ci sono
    /// gia' (`CatalogText.libraryRestoredTitle`, `AdmissibilityText.nothingImported`). TESTO CD021 _2 §2, firmato il 23/12.
    /// ⚠️ CORRETTO A475 — prima: «e' il testo di oggi (`ImportView`)».
    static let importComplete = "Import complete"
    static let nothingChanged = "Nothing changed"

    /// Del foglio di prima di A475: «14 songs imported», «6 shows imported»; «3 songs replaced», «1 show replaced» (CD006
    /// _3 6.4, firmato il 29/11). ⚠️ CORRETTO A475 — prima: «I testi di oggi: … (`ImportView`)».
    static func songsImported(_ count: Int) -> String { "\(songs(count)) imported" }
    static func songsReplaced(_ count: Int) -> String { "\(songs(count)) replaced" }
    static func showsImported(_ count: Int) -> String { "\(shows(count)) imported" }
    static func showsReplaced(_ count: Int) -> String { "\(shows(count)) replaced" }

    /// TESTO CD011 A2, firmato: «9 backing tracks imported» · «1 backing track not imported».
    static func basesImported(_ count: Int) -> String { "\(bases(count)) imported" }
    static func basesNotImported(_ count: Int) -> String { "\(bases(count)) not imported" }

    private static func bases(_ count: Int) -> String {
        count == 1 ? "1 backing track" : "\(count) backing tracks"
    }

    /// TESTO CD021 _2 §2, firmato il 23/12: «17 songs different, yours kept» · «1 show different, yours kept».
    static func songsKept(_ count: Int) -> String { "\(songs(count)) different, yours kept" }
    static func showsKept(_ count: Int) -> String { "\(shows(count)) different, yours kept" }
}
