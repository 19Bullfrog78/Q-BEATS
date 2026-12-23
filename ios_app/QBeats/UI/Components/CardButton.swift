import SwiftUI

// === A473 · FASE 1, MANDATO 6, PARTE C, PEZZO C (23/12/2026) — IL TASTO DELLE SCHEDE ===
// Il tasto della scheda degli avvisi (UI/Components/AlertCardView.swift), spostato com'era (mandato A473, par. 2.3): ora e'
// uno solo per gli avvisi e per i due fogli del backup, dove «Restore from this backup» sara' `.normal` e «Close» `.safe`
// (CD013 _3, B1: «È già la forma di «Close»»). Le misure: la testata di AlertCardView (A458).
struct CardButton: View {
    let title: String
    let role: AlertCardButtonRole
    let sf: CGFloat
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 13 * sf, style: .continuous)
        let fill: Color
        let stroke: Color
        switch role {
        case .destructive:
            fill = QStageTheme.stop.opacity(0.14)
            stroke = QStageTheme.stop.opacity(0.45)
        case .normal:
            fill = Color.white.opacity(0.04)
            stroke = QStageTheme.line2
        case .safe:
            // A467 (17/12/2026; mandato A467, par. 2.3; CD013 B1) — il tasto sicuro («OK», «Cancel», «Not now») prende il
            // fondo e il bordo di `.normal`; restano il grassetto e il posto in fondo. ⚠️ CORRETTO A467 — prima:
            // «fill = .clear», «stroke = .clear» (nessun riquadro).
            fill = Color.white.opacity(0.04)
            stroke = QStageTheme.line2
        }
        return Button(action: action) {
            Text(title)
                .font(.jbMono(role == .safe ? .bold : .semibold, size: 15 * sf))
                .foregroundColor(role == .destructive ? Color(hex: "#ff8a80") : QStageTheme.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16 * sf)
                .padding(.vertical, 10 * sf)
                // Alto 48 × sf, mai sotto 48 (CD009 _2 §7: «alti almeno 48»; sotto 390 punti sf < 1).
                .frame(maxWidth: .infinity, minHeight: max(48, 48 * sf))
                .background(shape.fill(fill))
                .overlay(shape.strokeBorder(stroke, lineWidth: 1 * sf))
                .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}
