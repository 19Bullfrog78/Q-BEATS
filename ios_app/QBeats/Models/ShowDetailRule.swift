import Foundation

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — IL DETTAGLIO DI Q-LIVE SEGUE LO SHOW DEL NEGOZIO ===
// Mandato A472, par. 2.12 (decisione del referee). Il dettaglio di uno show tiene una copia, presa al tocco sulla lista
// (`QLiveRootView.selectedSetlist`). Un import che sostituisce quello show sotto il dettaglio la lascerebbe vecchia: la
// scaletta a schermo e START SHOW sarebbero quelle di prima. La regola dice quale show vale adesso; la chiamano il
// dettaglio, per quello che disegna e per il pedale, e START SHOW, nel momento del tocco.

enum ShowDetailRule {

    /// `chosen`: lo show toccato sulla lista. `shows`: gli show del negozio, adesso.
    ///   - Nel negozio ce n'e' uno uguale (`ShowSaveRule.sameSaved`): resta quello scelto. Cosi', con due show dello stesso
    ///     id, si vede quello toccato.
    ///   - Se no, il primo con lo stesso id: e' stato sostituito.
    ///   - Se non c'e' piu': quello scelto, come prima di A472.
    static func current(chosen: Setlist, in shows: [Setlist]) -> Setlist {
        let sameID = shows.filter { $0.id == chosen.id }
        if sameID.contains(where: { ShowSaveRule.sameSaved($0, chosen) }) { return chosen }
        return sameID.first ?? chosen
    }
}
