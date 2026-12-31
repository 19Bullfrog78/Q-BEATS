import Foundation

// === A467 · FASE 1, MANDATO 6, PARTE C, PEZZO A (17/12/2026) — LA LISTA CHE CONTINUA SOTTO (CD012 C6) ===
// Mandato A467, par. 2.4 b e c; CD012 §4.2, punto 2, e il foglio CD012_2026-12-15_DOPO-A464_390x844_1.html, sezione C6.
// La regola pura della sfumatura in fondo alla lista degli show di Q-Live (UI/QLive/QLiveShowsView.swift) e, da A475, in
// fondo alle pagine dietro dei due fogli del backup (`BackupPageScroll`, UI/Components/BackupPageKit.swift): la sfumatura
// c'e' solo quando la lista continua sotto quello che si vede. Lista che sta tutta nello schermo: no; lunga, in cima o a
// meta': si'; arrivati in fondo: no. La vista misura e passa i due fondi; qui solo il confronto. Solo Foundation: il
// banco `QBeatsTests` compila QBeats/Models.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — prima: «in fondo al foglio dell'import
// (UI/Components/ImportSheetPieces.swift)».
// `continuesBelow` decide anche il filo sopra il tasto della prima pagina (`BackupFirstPageScroll`).
enum ListContinuesBelow {

    /// Quanto il fondo del contenuto deve stare sotto il fondo della parte visibile perche' la lista «continui», in punti.
    /// Le misure di SwiftUI sono frazionarie: a fine corsa i due fondi possono differire di una frazione di punto
    /// (un pixel e' 1/2 o 1/3 di punto). 1 punto assorbe la differenza e non si vede: la sfumatura e' alta fino a 80.
    /// ⚠️ CORRETTO A467 seguito 1 (18/12/2026; seguito 1, 2.3 h) — prima: «la sfumatura e' alta 40».
    static let tolerance: Double = 1

    /// A467 SEGUITO 1 (18/12/2026; seguito 1, 2.3 a; CD015 _2 §3.1) — l'altezza piu' grande della sfumatura, in punti:
    /// il passo di una scheda della lista, 68 (la scheda) + 11 (lo spazio fra due schede) + 1, perche' nella fascia ci
    /// sia sempre un nome intero, a qualunque punto dello scorrimento.
    static let fadeMaxHeight: Double = 80

    /// A467 SEGUITO 1 (18/12/2026; seguito 1, 2.3 a; CD015 _2 §3.1; verifica del referee su CD015, R2) — l'altezza della
    /// sfumatura: il minore fra `maxHeight` e quanto manca alla fine della lista (`contentBottom − viewportBottom`,
    /// le stesse due misure di `continuesBelow`). Si accorcia con quello che manca, fino a sparire. Lo spazio sotto
    /// l'ultima scheda conta in «quanto manca». `nil` (niente sfumatura) quando la lista non continua sotto, con la
    /// stessa tolleranza, o senza misura.
    /// A475 (28/12/2026; mandato A475, par. 3.3) — `maxHeight`: l'altezza piu' grande; senza dirla, quella di Q-Live. Le pagine
    /// dietro dei due fogli del backup passano la loro, 40 (CD021, .fade).
    /// ⚠️ CORRETTO A479 — prima: «Il foglio dell'import passa la sua».
    static func fadeHeight(contentBottom: Double, viewportBottom: Double, maxHeight: Double = fadeMaxHeight) -> Double? {
        guard continuesBelow(contentBottom: contentBottom, viewportBottom: viewportBottom) else { return nil }
        return min(maxHeight, contentBottom - viewportBottom)
    }

    /// La lista continua sotto: il fondo del contenuto (`contentBottom`) sta piu' in basso del fondo della parte visibile
    /// (`viewportBottom`) di oltre `tolerance`. I due valori nello stesso sistema di coordinate, y verso il basso.
    /// Un valore non finito (misura non ancora arrivata) da' «no»: meglio nessuna sfumatura che una falsa.
    static func continuesBelow(contentBottom: Double, viewportBottom: Double) -> Bool {
        guard contentBottom.isFinite, viewportBottom.isFinite else { return false }
        return contentBottom > viewportBottom + tolerance
    }
}
