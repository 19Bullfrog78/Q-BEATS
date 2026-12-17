import Foundation

// === A467 · FASE 1, MANDATO 6, PARTE C, PEZZO A (17/12/2026) — LA LISTA CHE CONTINUA SOTTO (CD012 C6) ===
// Mandato A467, par. 2.4 b e c; CD012 §4.2, punto 2, e il foglio CD012_2026-12-15_DOPO-A464_390x844_1.html, sezione C6.
// La regola pura della sfumatura in fondo alla lista degli show di Q-Live (UI/QLive/QLiveShowsView.swift): la sfumatura
// c'e' solo quando la lista continua sotto quello che si vede. Lista che sta tutta nello schermo: no; lunga, in cima o a
// meta': si'; arrivati in fondo: no. La vista misura e passa i due fondi; qui solo il confronto. Solo Foundation: il
// banco `QBeatsTests` compila QBeats/Models.
enum ListContinuesBelow {

    /// Quanto il fondo del contenuto deve stare sotto il fondo della parte visibile perche' la lista «continui», in punti.
    /// Le misure di SwiftUI sono frazionarie: a fine corsa i due fondi possono differire di una frazione di punto
    /// (un pixel e' 1/2 o 1/3 di punto). 1 punto assorbe la differenza e non si vede: la sfumatura e' alta 40.
    static let tolerance: Double = 1

    /// La lista continua sotto: il fondo del contenuto (`contentBottom`) sta piu' in basso del fondo della parte visibile
    /// (`viewportBottom`) di oltre `tolerance`. I due valori nello stesso sistema di coordinate, y verso il basso.
    /// Un valore non finito (misura non ancora arrivata) da' «no»: meglio nessuna sfumatura che una falsa.
    static func continuesBelow(contentBottom: Double, viewportBottom: Double) -> Bool {
        guard contentBottom.isFinite, viewportBottom.isFinite else { return false }
        return contentBottom > viewportBottom + tolerance
    }
}
