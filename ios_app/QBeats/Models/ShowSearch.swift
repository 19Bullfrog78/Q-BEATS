import Foundation

// === A467 SEGUITO 1 (18/12/2026; seguito 1, 2.1; DECISIONI_MAURO_2026-12-18, 3.1) — LA RICERCA DEGLI SHOW ===
// La ricerca confronta il testo cercato col nome che si legge sulla scheda, `CatalogDeletion.showName(_:)`: uno show
// senza nome, o di soli spazi, si legge «Untitled show» e si trova con «untitle». Il confronto e' quello di prima,
// `localizedCaseInsensitiveContains(_:)` (senza distinguere maiuscole e minuscole, col testo cercato come e' scritto;
// iOS 8.0+, https://developer.apple.com/documentation/swift/stringprotocol/localizedcaseinsensitivecontains(_:)).
// Con la ricerca vuota, tutti gli show. La usano Q-Live › Shows (UI/QLive/QLiveShowsView.swift) e Q-Stage › Shows
// (UI/QStage/ShowsListView.swift). I dati non cambiano: lo show resta senza nome salvato. Solo Foundation: il banco
// `QBeatsTests` compila QBeats/Models.
enum ShowSearch {

    /// Lo show si trova col testo cercato: ricerca vuota, o il nome della sua scheda contiene il testo.
    static func matches(_ show: Setlist, searchText: String) -> Bool {
        searchText.isEmpty || CatalogDeletion.showName(show).localizedCaseInsensitiveContains(searchText)
    }

    /// Gli show che la ricerca trova, nell'ordine in cui arrivano (l'ordine della lista lo da' poi la vista).
    static func filter(_ shows: [Setlist], searchText: String) -> [Setlist] {
        searchText.isEmpty ? shows : shows.filter { matches($0, searchText: searchText) }
    }
}
