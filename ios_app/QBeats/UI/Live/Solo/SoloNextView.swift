import SwiftUI

// === SOLO-G1-PEZZO-1-M2 · A397 (06/10/2026) — NEXT ===
// Foglio (REV9, `.p-nx`, riga «Next» delle misure; REV18, punto 108 e schermi c1/c2): riquadro alto 60 (516-576),
// raggio 16, margini interni 16, bordo 1,5 `--w12`; «Next» o «Next song» Inter 600 19 `--w66`, su una riga; la
// sezione, la canzone dopo o «END SHOW» Inter 700 28, spaziatura −0,015 em, `--w86`, una riga, puntini; 12 fra
// le due. Le parole le decide `SoloNextDecision` (Models/, col suo banco).
// ⚠️ CORRETTO A458 SEGUITO-2 (11/12/2026; mandato A458 seguito 2, par. 2) — perche': con A458 Next e' una scritta
//    misurata (il banco di A458 misura «Untitled song 12» e «Untitled section 12» alla grandezza del foglio:
//    QBeatsTests/TextFitterRealFontTests.swift), ma con `custom(_:size:)` cresceva col testo di sistema e al collaudo
//    dell'11/12, con il testo una tacca sopra quello di fabbrica, tagliava «Untitled song 12». Che cosa: l'etichetta e il
//    valore si chiedono con `custom(_:fixedSize:)`, come UI/Live/Solo/FittedTextView.swift:53. La fonte: le due frasi di
//    Apple sono gia' scritte in UI/Live/Solo/FittedTextView.swift:12-18 (non si ricopiano qui);
//    https://developer.apple.com/documentation/swiftui/font/custom(_:fixedsize:).
struct SoloNextView: View {
    let next: SoloNext
    let scale: Double

    var body: some View {
        let labelSize = CGFloat(QLiveSolo.Next.labelSize * scale)
        let valueSize = CGFloat(QLiveSolo.Next.valueSize * scale)
        HStack(spacing: CGFloat(QLiveSolo.Next.gap * scale)) {
            Text(next.label)
                .font(.custom("Inter-SemiBold", fixedSize: labelSize))
                .foregroundColor(QLiveSolo.whiteAlpha(QLiveSolo.Next.labelOpacity))
                .lineLimit(1)
                .fixedSize()
            Text(next.value)
                .font(.custom("Inter-Bold", fixedSize: valueSize))
                .tracking(valueSize * CGFloat(QLiveSolo.Next.valueTrackingEm))
                .foregroundColor(QLiveSolo.whiteAlpha(QLiveSolo.Next.valueOpacity))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, CGFloat(QLiveSolo.Next.padding * scale))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(
            RoundedRectangle(cornerRadius: CGFloat(QLiveSolo.Next.radius * scale))
                .strokeBorder(QLiveSolo.whiteAlpha(QLiveSolo.Next.borderOpacity),
                              lineWidth: CGFloat(QLiveSolo.Next.border * scale))
        )
    }
}
