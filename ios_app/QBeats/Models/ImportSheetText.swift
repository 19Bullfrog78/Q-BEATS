import Foundation

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1 (28/12/2026) — I TESTI NUOVI DEL FOGLIO DELL'IMPORT ===
// In un posto solo, ognuno col foglio da cui viene e la firma (mandato A474, par. 3.13).
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 2.3) — restano i testi che le pagine usano ancora; quelli del foglio vecchio
// e del suo risultato non ci sono piu'. Le parole nuove sono in `BackupPageText`.
enum ImportSheetText {

    // MARK: La barra, le levette e «Close» — i testi che `ImportView` scriveva a mano, presi com'erano (mandato A475, par. 2.6)

    static let sheetTitle = "Import backup"
    static let cancel = "Cancel"
    static let importAction = "Import"
    static let close = "Close"
    static let appSettings = "App settings"
    static let exportedOn = "Exported on"

    // MARK: «For all» per la voce — TESTO CD021 _2 §6, firmato il 23/12

    /// Quando una delle due voci e' accesa.
    static let forAllSpoken = "For all"
    /// Quando non lo e' nessuna: le righe hanno scelte diverse.
    static let forAllMixedSpoken = "For all, mixed"

    static func forAllSpoken(isMixed: Bool) -> String {
        isMixed ? forAllMixedSpoken : forAllSpoken
    }

    // MARK: Le testate — TESTO CD012 §3.1 a, firmato il 15/12; CD006 _3 6.4, firmato il 29/11; CD013 _3 A2, firmato il 17/12
    // Il numero e' quello delle righe sotto: mai «(0)», con zero la testata non c'e'.

    static func newSongs(_ count: Int) -> String { "Songs (\(count))" }
    static func newShows(_ count: Int) -> String { "Shows (\(count))" }

    // MARK: La scelta — TESTO CD006 _3 6.4, firmato il 29/11

    static let forAll = "For all:"

    // MARK: Le uguali — TESTO CD006 _3 6.4 (134), firmato il 29/11; CD021 _2 §3 e §8, firmato il 23/12

    /// Tutto uguale: il titolo del blocco grande.
    static let alreadyOnThisDevice = "Already on this device"

    // MARK: I conti — TESTO CD013 _3 A2 («48 songs · 6 shows»), firmato il 17/12

    /// «48 songs», «1 song», «0 songs»: anche la riga grigia della scheda di uno show (CD012 §3.1 c).
    static func songs(_ count: Int) -> String { count == 1 ? "1 song" : "\(count) songs" }
    static func shows(_ count: Int) -> String { count == 1 ? "1 show" : "\(count) shows" }

    // MARK: Le righe ambra delle voci

    /// TESTO CD013 _3 A4, firmato il 17/12.
    static let withoutBackingTrack = "Without backing track"

    /// Lo show a cui mancano delle canzoni: «10 of 12 songs»; «no songs» se non ne resta nessuna. TESTO CD012 §3.1 c,
    /// firmato il 15/12.
    /// ⚠️ CORRETTO A479 — prima: «sulla sua scheda» e «le parole di `AdmissibilityText.showShortened` senza il nome».
    static func songsLeft(_ remaining: Int, of original: Int) -> String {
        remaining == 0 ? AdmissibilityText.noSongs : "\(remaining) of \(original) songs"
    }

    /// «Sagra will be without it» · «Sagra and Prove will be without it» · «Sagra and 2 more will be without it». TESTO CD012
    /// §3.1 b, firmato il 15/12. In due parti, `name` e `tail`: le mette insieme `BackupPageText.willBeWithout`. nil senza
    /// nessuno show; uno show senza nome e' «Untitled show».
    /// ⚠️ CORRETTO A479 — prima: «`name` e' quella che la scheda taglia coi puntini, `tail` resta intera».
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

    /// TESTO CD011 A2, firmato: «1 backing track not imported».
    static func basesNotImported(_ count: Int) -> String { "\(bases(count)) not imported" }

    static func bases(_ count: Int) -> String {
        count == 1 ? "1 backing track" : "\(count) backing tracks"
    }
}
