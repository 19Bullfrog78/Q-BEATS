import Foundation

// === A461 · FASE 1, MANDATO 6, A2 DI CD010 (12/12/2026) — IL TOTALE SOTTO IL TITOLO, IN SONGS E IN SHOWS ===
// Una regola sola per il testo dei due totali, letta dalle due testate di Q-Stage (UI/QStage/SongListView.swift,
// UI/QStage/ShowsListView.swift). I testi: LIBRO, riga 2026-12-12 (A2), firmati da Mauro: «16 songs» · «1 song»,
// «16 shows» · «1 show». Plurale sempre, salvo con 1 («0 songs», «0 shows»). Solo il testo: quando il totale compare e
// la sua veste stanno nelle viste. Solo Foundation: il banco `QBeatsTests` compila QBeats/Models.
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
}
