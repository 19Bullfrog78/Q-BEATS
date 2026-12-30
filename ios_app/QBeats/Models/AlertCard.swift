import Foundation

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LA FORMA DEGLI AVVISI DI Q-BEATS: IL CONTENUTO ===
// CD006 _3, §2 («Le icone», «La forma degli avvisi»); il foglio, sezione 0. Un componente solo per gli avvisi e le
// conferme della Fase 1: qui sta che cosa porta (per il banco); la scheda che lo disegna sta in
// UI/Components/AlertCardView.swift. Niente SwiftUI.

/// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.1; risposta al fermo, 1.5; CD012 §2, A1, firmato da Mauro il 15/12) — la
/// famiglia di colore del simbolo: il riquadro intorno all'icona prende il colore pieno della famiglia, col fondo e il
/// bordo alle sue opacita'. Si dichiara sull'icona, non si ricava confrontando i colori. Niente SwiftUI: il colore e'
/// esadecimale, la scheda lo disegna (UI/Components/AlertCardView.swift, `iconBadge`).
enum AlertCardIconFamily: String, Equatable, Sendable, CaseIterable {
    /// Ambra: il triangolo dell'attenzione.
    case amber
    /// Rosso: il divieto e il cestino (il simbolo e' la scritta #ff8a80, il riquadro il pieno #ff3b30, CD009 _2, B2).
    case red
    /// Verde: la spunta di «New library ready».
    case green
    /// Bianco: la freccia del tempo e il piu' («Restore this backup?», «Start a new library?»). Non e' un colore di stato.
    case white

    /// Il colore pieno della famiglia, quello del fondo e del bordo del riquadro.
    var fullHex: String {
        switch self {
        case .amber: return "#f5b820"
        case .red: return "#ff3b30"
        case .green: return "#28cd41"
        case .white: return "#ffffff"
        }
    }

    /// L'opacita' del fondo del riquadro: 10% (il rosso 12%, gia' firmato; il bianco 6%, che pesa come gli altri).
    var fillOpacity: Double {
        switch self {
        case .amber, .green: return 0.10
        case .red: return 0.12
        case .white: return 0.06
        }
    }

    /// L'opacita' del bordo del riquadro: 30% (il bianco 14%, la linea delle superfici di Q-Stage, `QStageTheme.line2`).
    var strokeOpacity: Double {
        switch self {
        case .amber, .red, .green: return 0.30
        case .white: return 0.14
        }
    }
}

/// Un'icona: il nome in iOS (SF Symbols), il colore del simbolo, esadecimale, e la famiglia del riquadro.
struct AlertCardIcon: Equatable, Sendable {
    let systemName: String
    let colorHex: String
    /// A464 SEGUITO 2 (seguito 2, 2.1) — la famiglia di colore: decide il riquadro (AlertCardView, `iconBadge`).
    let family: AlertCardIconFamily

    /// Triangolo ambra: attenzione, ma niente e' rifiutato.
    static let attention = AlertCardIcon(systemName: "exclamationmark.triangle", colorHex: "#f5b820", family: .amber)
    /// Divieto rosso: non fatto, rifiutato. Nei fogli di sistema il nome e' lo stesso e il rosso e' quello di oggi.
    static let refused = AlertCardIcon(systemName: "nosign", colorHex: "#ff8a80", family: .red)
    /// A456 (par. 2.1, 2.2) — cestino rosso: cancellare davvero (CD006 _3, §2, «Le icone»: `trash`, rosso `#ff8a80`, la
    /// conferma di 5; CD008 §2.1 e §2.2 b).
    static let delete = AlertCardIcon(systemName: "trash", colorHex: "#ff8a80", family: .red)
    // A464 (15/12/2026; mandato A464, par. 2.1; seguito 1, 1.1) — le tre icone delle conferme e della riuscita del 6.1
    // (CD006 _3, §2, «Le icone»: «freccia del tempo | clock.arrow.circlepath | bianco .86», «più | plus.circle | bianco
    // .86», «spunta | checkmark.circle.fill | verde #28cd41»). Il bianco .86 in otto cifre: alfa, rosso, verde, blu
    // (Extensions/Color+Hex.swift, il caso 8), 0,86 × 255 = 219,3 → «db». Il riquadro intorno all'icona per questi due
    // colori non c'e' ancora (lo disegna CD, seguito 2): finche' non arriva, la scheda li mette nel riquadro rosso.
    // ⚠️ CORRETTO A464 seguito 2 (16/12/2026; seguito 2, 2.1; CD012 §2, A1): il riquadro c'e', quello della famiglia
    // (`AlertCardIconFamily`): bianco al 6% col bordo al 14% per la freccia del tempo e il piu', verde al 10% col bordo
    // al 30% per la spunta.
    // Da quale iOS ci siano i tre simboli: non misurato (CD006 _3, §6; l'app chiede iOS 16).
    /// Freccia del tempo bianca .86: rimettere un backup (la conferma «Restore this backup?»).
    static let restore = AlertCardIcon(systemName: "clock.arrow.circlepath", colorHex: "#dbffffff", family: .white)
    /// Piu' bianco .86: partire da capo (la conferma «Start a new library?»).
    static let newLibrary = AlertCardIcon(systemName: "plus.circle", colorHex: "#dbffffff", family: .white)
    /// Spunta verde: fatto («New library ready»).
    static let done = AlertCardIcon(systemName: "checkmark.circle.fill", colorHex: "#28cd41", family: .green)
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
    /// A474 (28/12/2026; mandato A474, par. 2.4) — il messaggio da dire a voce, quando non e' quello
    /// scritto: solo «Restore this backup?». nil per tutti gli altri avvisi: la voce legge il messaggio a schermo.
    var spokenMessage: String? = nil
}
