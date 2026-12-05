import SwiftUI

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LA STRISCIA DEI DATI DI PROVA ===
// CD006 _3, 4.1; il foglio, A1. Sta sotto la barra di stato, in colonna sopra lo schermo: il contenuto comincia sotto di
// lei, niente di coperto. Quando c'e' e quando no lo dice Models (`TestDataStripRule`); nel player non si mette.
// Sui fogli, che non hanno la barra di stato, sta in cima al foglio.

private struct TestDataStrip: View {
    let onBack: () -> Void

    var body: some View {
        // Testo di sistema ingrandito: quando la riga non ci sta la striscia va su due righe, niente si taglia.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                label.lineLimit(1)
                Spacer(minLength: 0)
                button
            }
            VStack(alignment: .leading, spacing: 0) {
                label
                button
            }
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 14)
        .padding(.trailing, 6)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(QStageTheme.amber)
    }

    private var label: some View {
        HStack(spacing: 8) {
            Image(systemName: TestDataStripText.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .accessibilityHidden(true)
            Text(TestDataStripText.label)
                .font(.jbMono(.semibold, size: 13))
        }
        .foregroundColor(QStageTheme.ink)
    }

    /// Si vede alto 32, si tocca su tutti i 44 della striscia.
    private var button: some View {
        Button(action: onBack) {
            Text(TestDataStripText.backButton)
                .font(.jbMono(.bold, size: 13))
                .foregroundColor(QStageTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .frame(minHeight: 32)
                .background(QStageTheme.ink.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct TestDataStripModifier: ViewModifier {
    let place: TestDataStripPlace
    let backdrop: Color
    @ObservedObject private var testData = QBeatsStore.shared.testData

    func body(content: Content) -> some View {
        // Il contenuto sta sempre nello stesso posto della colonna: la striscia che va e viene non gli cambia identita'
        // (una bozza nell'editor resta).
        VStack(spacing: 0) {
            if TestDataStripRule.isShown(hasTestData: testData.isLoaded, on: place) {
                TestDataStrip { QBeatsStore.shared.returnToRealData() }
            }
            content
        }
        // Sopra la striscia, dietro la barra di stato, il colore dello schermo (il foglio, A1).
        .background { backdrop.ignoresSafeArea() }
    }
}

extension View {
    /// La striscia dei dati di prova sopra questo schermo; `backdrop` e' il colore dietro la barra di stato.
    func testDataStrip(on place: TestDataStripPlace, backdrop: Color = .clear) -> some View {
        modifier(TestDataStripModifier(place: place, backdrop: backdrop))
    }
}
