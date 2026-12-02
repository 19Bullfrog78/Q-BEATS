import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — I NUMERI A SCHERMO NON FANNO MAI CHIUDERE L'APP (par. 2.7)
//
// Una funzione sola per scrivere a schermo un tempo (o lo swing ×100) come intero. Ogni posto tiene il suo modo di oggi:
// arrotondato, come `Int(x.rounded())`, o troncato, come `Int(x)`. Per un valore che sta nel campo di `Int` la stringa e'
// esattamente quella di oggi; per un valore fuori dal campo di `Int`, per l'infinito e per NaN, dove `Int(x)` fermerebbe
// l'app («a runtime error may occur», https://developer.apple.com/documentation/swift/int/init(_:)-8vbwo), scrive la
// forma di Swift del Double (`"\(x)"`: «1e+19», «inf», «nan») e non converte.
//
// Il controllo del campo e' fatto a mano sul valore gia' arrotondato o troncato: -2^63 <= v < 2^63, i due estremi sono
// numeri esatti in Double (2^63 e' una potenza di due).
//
// ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.6; 144 A, DECISIONI_MAURO_2026-12-01). Qui sopra «Una funzione sola
// per scrivere a schermo un tempo (o lo swing ×100) come intero» e «Ogni posto tiene il suo modo di oggi» non valgono
// piu': c'e' un terzo modo, `.tenth`, il tempo arrotondato al decimo («92.5»), e lo usano tutti i posti che scrivono un
// tempo a schermo; i due modi interi restano per lo swing dell'editor (troncato) e per chi li chiama. Per `.tenth` il
// controllo del campo si fa sui decimi.

enum ScreenNumber {

    enum Mode: Equatable, Sendable {
        /// `Int(x.rounded())`: 180,5 → 181.
        case rounded
        /// `Int(x)`: 180,5 → 180.
        case truncated
        /// A446 (144 A, CD007 _2 §2.4; mandato A446, par. 2.6) — il tempo arrotondato al decimo, col punto, senza lo zero
        /// in coda: 120 → «120», 92,5 → «92.5», 120,37 → «120.4», 499,96 → «500». Mai «-0»: un valore che al decimo vale
        /// zero si scrive «0».
        case tenth
    }

    /// -2^63, esatto in Double.
    private static let intLowerBound: Double = -9_223_372_036_854_775_808.0
    /// 2^63, esatto in Double: il primo valore fuori dal campo di `Int` verso l'alto.
    private static let intUpperBoundExclusive: Double = 9_223_372_036_854_775_808.0

    static func text(_ value: Double, _ mode: Mode) -> String {
        guard value.isFinite else { return "\(value)" }
        let whole: Double
        switch mode {
        case .rounded: whole = value.rounded()
        case .truncated: whole = value.rounded(.towardZero)
        case .tenth: return tenthText(value)
        }
        guard whole >= intLowerBound && whole < intUpperBoundExclusive else { return "\(value)" }
        return "\(Int(whole))"
    }

    /// Il modo al decimo: i decimi interi (`(x * 10).rounded()`, come `.rounded` sui decimi), poi il numero e, se non e'
    /// zero, la cifra dopo il punto. Quando i decimi escono dal campo di `Int` (un valore oltre 2^63 / 10 in valore
    /// assoluto) si scrive come col modo arrotondato, che oltre 2^63 da' la forma di Swift: niente chiude l'app.
    private static func tenthText(_ value: Double) -> String {
        let tenths = (value * 10).rounded()
        guard tenths >= intLowerBound && tenths < intUpperBoundExclusive else { return text(value, .rounded) }
        let count = Int(tenths)
        let magnitude = count.magnitude
        let body = magnitude % 10 == 0 ? "\(magnitude / 10)" : "\(magnitude / 10).\(magnitude % 10)"
        return count < 0 ? "-" + body : body
    }
}
