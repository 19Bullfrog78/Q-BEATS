import SwiftUI

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LA SCHEDA DEGLI AVVISI DI Q-BEATS ===
// CD006 _3, §2 («La forma degli avvisi»); il foglio, sezione 0. Un componente solo per gli avvisi e le conferme della
// Fase 1: il contenuto arriva da Models/AlertCard.swift. Sull'iPad le stesse misure, al centro.
// Testo grande: gli stessi caratteri di Q-Stage (`Font.jbMono`, cioe' `Font.custom(_:size:)`, che «scales with the body
// text style», https://developer.apple.com/documentation/swiftui/font/custom(_:size:)). Se la scheda non ci sta in
// altezza, scorre tutta, tasti compresi: `ViewThatFits` prende la prima delle due forme che ci sta
// (https://developer.apple.com/documentation/swiftui/viewthatfits, iOS 16.0+).
struct AlertCardView: View {
    let content: AlertCardContent
    /// Il tasto toccato, nell'ordine di `content.buttons`.
    let onButton: (Int) -> Void

    private let width: CGFloat = 300

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            ViewThatFits(in: .vertical) {
                framed(rows)
                framed(ScrollView(.vertical) { rows })
            }
            .padding(.vertical, 16)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private func framed<Rows: View>(_ rows: Rows) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        return rows
            .frame(width: width)
            .background(QStageTheme.surface2)
            .clipShape(shape)
            .overlay(shape.strokeBorder(QStageTheme.line2, lineWidth: 1))
    }

    private var rows: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                Image(systemName: content.icon.systemName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
                    .foregroundColor(Color(hex: content.icon.colorHex))
                    .accessibilityHidden(true)
                    .padding(.bottom, 12)
                Text(content.title)
                    .font(.jbMono(.bold, size: 16))
                    .foregroundColor(QStageTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let message = content.message {
                    Text(message)
                        .font(.jbMono(.regular, size: 13))
                        // La riga di CD e' da 18; JetBrains Mono da 13 e' alto 17,16 (1,32 em).
                        .lineSpacing(0.84)
                        .foregroundColor(Color.white.opacity(0.72))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.top, 22)
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
            ForEach(Array(content.buttons.enumerated()), id: \.offset) { index, button in
                buttonRow(button) { onButton(index) }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func buttonRow(_ button: AlertCardButton, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(button.title)
                .font(.jbMono(button.role == .safe ? .bold : .semibold, size: 15))
                .foregroundColor(button.role == .destructive ? Color(hex: "#ff8a80") : QStageTheme.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) {
            Rectangle().fill(QStageTheme.line).frame(height: 1)
        }
    }
}
