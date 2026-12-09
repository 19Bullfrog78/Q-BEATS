import Foundation

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LA FORMA DEGLI AVVISI DI Q-BEATS: IL CONTENUTO ===
// CD006 _3, §2 («Le icone», «La forma degli avvisi»); il foglio, sezione 0. Un componente solo per gli avvisi e le
// conferme della Fase 1: qui sta che cosa porta (per il banco); la scheda che lo disegna sta in
// UI/Components/AlertCardView.swift. Niente SwiftUI.

/// Un'icona: il nome in iOS (SF Symbols) e il colore, esadecimale.
struct AlertCardIcon: Equatable, Sendable {
    let systemName: String
    let colorHex: String

    /// Triangolo ambra: attenzione, ma niente e' rifiutato.
    static let attention = AlertCardIcon(systemName: "exclamationmark.triangle", colorHex: "#f5b820")
    /// Divieto rosso: non fatto, rifiutato. Nei fogli di sistema il nome e' lo stesso e il rosso e' quello di oggi.
    static let refused = AlertCardIcon(systemName: "nosign", colorHex: "#ff8a80")
    /// A456 (par. 2.1, 2.2) — cestino rosso: cancellare davvero (CD006 _3, §2, «Le icone»: `trash`, rosso `#ff8a80`, la
    /// conferma di 5; CD008 §2.1 e §2.2 b).
    static let delete = AlertCardIcon(systemName: "trash", colorHex: "#ff8a80")
}

/// I tre ruoli dei tasti.
enum AlertCardButtonRole: String, Sendable {
    case normal       // una strada
    case safe         // quello che si tocca senza leggere: in grassetto e in fondo
    case destructive  // quello che cancella: in rosso
}

struct AlertCardButton: Equatable, Sendable {
    let title: String
    let role: AlertCardButtonRole
}

/// Il contenuto di una scheda: da 1 a 3 tasti, uno per riga, nell'ordine in cui si vedono.
struct AlertCardContent: Equatable, Sendable {
    let icon: AlertCardIcon
    let title: String
    let message: String?
    let buttons: [AlertCardButton]
}
