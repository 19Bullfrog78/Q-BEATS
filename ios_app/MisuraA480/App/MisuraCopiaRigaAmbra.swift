import SwiftUI

// A480 · MISURA, MAI SU MASTER. Copia di `AdmissibilityWrappedLine` e `DotBreakLayout` da UI/QStage/SongListView.swift a
// 941bf4f0, uguali: quel file si porta dietro mezza app.
struct AdmissibilityWrappedLine: View {
    let line: String
    var tracking: CGFloat = 0

    var body: some View {
        let pieces = AdmissibilityText.wrapPieces(line)
        let dot = AdmissibilityText.dot
        DotBreakLayout {
            // Le due misure dello spazio fra i pezzi, nascoste: contano solo per la disposizione.
            Text(verbatim: "\(dot) \(dot)").tracking(tracking).hidden()
            Text(verbatim: dot).tracking(tracking).hidden()
            ForEach(pieces.indices, id: \.self) { i in
                Text(verbatim: i < pieces.count - 1 ? "\(pieces[i]) \(dot)" : pieces[i])
                    .tracking(tracking)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: line))
    }
}

/// La disposizione di `AdmissibilityWrappedLine`, col protocollo `Layout` di SwiftUI (iOS 16.0+,
/// https://developer.apple.com/documentation/swiftui/layout). I primi due figli sono le misure, nascoste (`hidden()`: una
/// vista nascosta non si disegna ma resta nella gerarchia e conta per la disposizione,
/// https://developer.apple.com/documentation/swiftui/view/hidden()): lo spazio fra due pezzi e' la larghezza di «· ·»
/// meno due volte quella di «·». Gli altri figli sono i pezzi, misurati alla loro dimensione ideale
/// (`ProposedViewSize.unspecified`, https://developer.apple.com/documentation/swiftui/proposedviewsize/unspecified):
/// ognuno sulla riga in corso se ci sta, se no a capo; un pezzo piu' largo della riga si propone largo quanto la riga e
/// va a capo da se'. Mezzo punto di tolleranza per gli arrotondamenti della larghezza proposta.
struct DotBreakLayout: Layout {
    private struct Placement {
        let index: Int
        let origin: CGPoint
        let proposal: ProposedViewSize
    }

    private static let tolerance: CGFloat = 0.5

    private func arrange(width: CGFloat?, subviews: Subviews) -> (placements: [Placement], size: CGSize) {
        guard subviews.count > 2 else { return ([], .zero) }
        let gap = max(0, subviews[0].sizeThatFits(.unspecified).width - 2 * subviews[1].sizeThatFits(.unspecified).width)
        let maxWidth = (width ?? .infinity) + DotBreakLayout.tolerance
        var placements: [Placement] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var usedWidth: CGFloat = 0
        var rowIsEmpty = true
        for index in 2..<subviews.count {
            let ideal = subviews[index].sizeThatFits(.unspecified)
            if !rowIsEmpty && x + gap + ideal.width > maxWidth {
                y += rowHeight
                x = 0
                rowHeight = 0
                rowIsEmpty = true
            }
            var proposal = ProposedViewSize.unspecified
            var size = ideal
            if rowIsEmpty && ideal.width > maxWidth, let rowWidth = width {
                proposal = ProposedViewSize(width: rowWidth, height: nil)
                size = subviews[index].sizeThatFits(proposal)
            }
            let start = rowIsEmpty ? 0 : x + gap
            placements.append(Placement(index: index, origin: CGPoint(x: start, y: y), proposal: proposal))
            x = start + size.width
            rowHeight = max(rowHeight, size.height)
            usedWidth = max(usedWidth, x)
            rowIsEmpty = false
        }
        return (placements, CGSize(width: usedWidth, height: y + rowHeight))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for index in subviews.indices where index < 2 {
            subviews[index].place(at: bounds.origin, proposal: .unspecified)
        }
        for p in arrange(width: proposal.width, subviews: subviews).placements {
            subviews[p.index].place(at: CGPoint(x: bounds.minX + p.origin.x, y: bounds.minY + p.origin.y),
                                    proposal: p.proposal)
        }
    }

    /// La linea di base della prima riga, perche' il triangolo accanto (`HStack(alignment: .firstTextBaseline)`) stia
    /// sulla prima riga. Il valore e' nelle coordinate di `bounds`, come nell'esempio di Apple (`bounds.minY - 10`,
    /// https://developer.apple.com/documentation/swiftui/layout/explicitalignment(of:in:proposal:subviews:cache:)-3iqmu).
    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize,
                           subviews: Subviews, cache: inout ()) -> CGFloat? {
        guard guide == .firstTextBaseline,
              let first = arrange(width: proposal.width, subviews: subviews).placements.first else { return nil }
        return bounds.minY + first.origin.y + subviews[first.index].dimensions(in: first.proposal)[.firstTextBaseline]
    }
}
