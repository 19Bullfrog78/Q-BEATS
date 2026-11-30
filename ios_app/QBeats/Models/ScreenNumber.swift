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

enum ScreenNumber {

    enum Mode: Equatable, Sendable {
        /// `Int(x.rounded())`: 180,5 → 181.
        case rounded
        /// `Int(x)`: 180,5 → 180.
        case truncated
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
        }
        guard whole >= intLowerBound && whole < intUpperBoundExclusive else { return "\(value)" }
        return "\(Int(whole))"
    }
}
