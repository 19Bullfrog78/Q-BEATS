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
}
