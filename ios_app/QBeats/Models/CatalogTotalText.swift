import Foundation

// === A461 · FASE 1, MANDATO 6, A2 DI CD010 (12/12/2026) — IL TOTALE SOTTO IL TITOLO, IN SONGS E IN SHOWS ===
// Una regola sola per il testo dei due totali, letta dalle testate di Q-Stage (UI/QStage/SongListView.swift,
// UI/QStage/ShowsListView.swift) e di Q-Live › Shows (UI/QLive/QLiveShowsView.swift). I testi: LIBRO, riga 2026-12-12
// (A2), firmati da Mauro: «16 songs» · «1 song», «16 shows» · «1 show». Plurale sempre, salvo con 1 («0 songs»,
// «0 shows»). Solo il testo: quando il totale compare e la sua veste stanno nelle viste. Solo Foundation: il banco
// `QBeatsTests` compila QBeats/Models.
// ⚠️ CORRETTO A467 seguito 2 (18/12/2026; seguito 2, 2.2 f) — prima: «letta dalle due testate di Q-Stage»: dal 17/12
// (A467, par. 2.4 a) la legge anche Q-Live › Shows. Durante la ricerca la riga di Shows dice i trovati sul totale
// (`shows(_:found:searchText:libraryNotLoaded:)`, in fondo).
enum CatalogTotalText {

    /// Il totale delle canzoni: «16 songs», «1 song», «0 songs».
    static func songs(_ count: Int) -> String {
        count == 1 ? "1 song" : "\(count) songs"
    }

    /// Il totale degli show: «16 shows», «1 show», «0 shows».
    static func shows(_ count: Int) -> String {
        count == 1 ? "1 show" : "\(count) shows"
    }

    // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.3; decisione del referee, collaudo del 16/12, passo 6) — con la libreria
    // che non si legge (`QBeatsStore.isLibraryNotLoaded`, L1) la memoria e' vuota ma le canzoni e gli show ci sono:
    // «0 songs» / «0 shows» sarebbe falso accanto a «Your songs and shows can't be read.». Allora la riga del totale non
    // c'e' (nil), in tutte e due le testate. Con la libreria letta, anche vuota, il testo e' quello di sopra («0 songs»).
    // Nessun testo nuovo. ⚠️ CORRETTO A464 seguito 3 — prima: le testate leggevano sempre `songs(_:)` / `shows(_:)`.

    /// La riga del totale delle canzoni nella testata di Songs: nil con la libreria non caricata.
    static func songs(_ count: Int, libraryNotLoaded: Bool) -> String? {
        libraryNotLoaded ? nil : songs(count)
    }

    /// La riga del totale degli show nella testata di Shows: nil con la libreria non caricata.
    static func shows(_ count: Int, libraryNotLoaded: Bool) -> String? {
        libraryNotLoaded ? nil : shows(count)
    }

    // A467 SEGUITO 2 (18/12/2026; seguito 2, 2.2 a, b; CD016 §2.1 e §3; punto 163, Mauro 18/12 16:26: «A») — la riga
    // sotto «Shows» in Q-Live › Shows e in Q-Stage › Shows. Con la libreria non caricata nessuna riga, come sopra.
    // Col campo di ricerca vuoto il totale di sopra («18 shows», «1 show», «0 shows»). Con del testo nel campo, i
    // trovati sul totale: «⟨trovati⟩ of » davanti al testo del totale («5 of 18 shows», «0 of 1 show»); il plurale lo
    // decide il totale. «C'e' del testo» e' la condizione del filtro (`ShowSearch.filter`: `searchText.isEmpty`), non
    // il cursore: un testo di soli spazi non e' vuoto. I trovati li da' la vista: il numero delle schede a schermo,
    // contato sulla stessa lista filtrata che mostra, mai con un secondo filtro.

    /// La riga sotto «Shows»: nil con la libreria non caricata; il totale col campo di ricerca vuoto; i trovati sul
    /// totale con del testo nel campo («5 of 18 shows»).
    static func shows(_ count: Int, found: Int, searchText: String, libraryNotLoaded: Bool) -> String? {
        guard let total = shows(count, libraryNotLoaded: libraryNotLoaded) else { return nil }
        return searchText.isEmpty ? total : "\(found) of \(total)"
    }
}
