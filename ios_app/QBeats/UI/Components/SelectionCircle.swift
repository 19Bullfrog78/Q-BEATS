import SwiftUI

// === A473 · FASE 1, MANDATO 6, PARTE C, PEZZO C (23/12/2026) — IL CERCHIO CON LA SPUNTA ===
// Il cerchio di «Sort shows» (UI/QStage/ShowsListView.swift, `sortOptionRow`), spostato com'era (mandato A473, par. 2.2):
// ora e' uno solo per quel foglio (ambra, spunta #11131a, sf 1) e per i due fogli del backup (#2a6bd6, spunta bianca:
// `.chk`, `.chk.on`, CD013 _3 html). Solo il disegno: il tocco e la voce sono di chi lo monta.
struct SelectionCircle: View {
    let isOn: Bool
    /// Il colore del cerchio acceso.
    let fill: Color
    /// Il colore della spunta.
    let check: Color
    let sf: CGFloat

    var body: some View {
        // .chk (§CSS): 22×22, cerchio; .sel → riempito + spunta.
        ZStack {
            Circle()
                .fill(isOn ? fill : Color.clear)
            Circle()
                .strokeBorder(isOn ? fill : Color.white.opacity(0.2), lineWidth: 2 * sf)
            if isOn {
                CheckmarkShape()
                    .stroke(check,
                            style: StrokeStyle(lineWidth: 3 * 12 / 24 * sf, lineCap: .round, lineJoin: .round))
                    .frame(width: 12 * sf, height: 12 * sf)
            }
        }
        .frame(width: 22 * sf, height: 22 * sf)
    }
}

// .chk spunta (§markup del freeze di Shows): M5 12l5 5 9-11, stroke 3 (il colore lo passa chi monta il cerchio).
private struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 24
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var p = Path()
        p.move(to: pt(5, 12)); p.addLine(to: pt(10, 17)); p.addLine(to: pt(19, 6))
        return p
    }
}
