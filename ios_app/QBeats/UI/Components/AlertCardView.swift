import SwiftUI

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LA SCHEDA DEGLI AVVISI DI Q-BEATS ===
// CD006 _3, §2 («La forma degli avvisi»); il foglio, sezione 0. Un componente solo per gli avvisi e le conferme della
// Fase 1: il contenuto arriva da Models/AlertCard.swift. Sull'iPad le stesse misure, al centro.
// Testo grande: gli stessi caratteri di Q-Stage (`Font.jbMono`, cioe' `Font.custom(_:size:)`, che «scales with the body
// text style», https://developer.apple.com/documentation/swiftui/font/custom(_:size:)). Se la scheda non ci sta in
// altezza, scorre tutta, tasti compresi: `ViewThatFits` prende la prima delle due forme che ci sta
// (https://developer.apple.com/documentation/swiftui/viewthatfits, iOS 16.0+).
// ⚠️ CORRETTO A458 (10/12/2026; mandato A458, par. 2.1; 147 B, DECISIONI_MAURO_2026-12-10, par. 1; CD009 _2 §2.1, la
//    tabella; CD009_2026-12-10_VERIFICA-GRAFICA_SCHEDA-E-SLIDE_390x844_1.html, sezione 1). La forma di qui sotto e'
//    quella del foglio «Sort shows» (UI/QStage/ShowsListView.swift, `sortSheetOverlay`, `sortSheet`): «Sull'iPad le
//    stesse misure» qui sopra non vale piu', tutte le misure sono × sf, sf = larghezza / 390, come la lista di Songs
//    (UI/QStage/SongListView.swift, `GeometryReader`); la larghezza e' quella della radice della scheda, che riempie la
//    sua finestra (UI/Components/AlertCardWindow.swift, `UIHostingController` radice di una `UIWindow` della scena).
//    Sull'iPhone 13 sf = 1. Velo blu notte al 60%; scheda larga 300 (= 390 − 2 × 45), sfumata #171d3c → #0f1329, angoli
//    22, bordo bianco 14%, ombra 0 18 40 nero .55; l'icona da 26 in un riquadro 52 × 52, angoli 16, del suo colore al 12%
//    (rosso #ff3b30) o al 10% (ambra #f5b820), bordo al 30%, 1,5; titolo Inter ExtraBold 18, −0,3, riga 1,25; messaggio
//    come prima; i tasti nella loro forma, alti 48, angoli 13, larghi 268 (= 300 − 2 × 16), 8 fra due, 16 ai lati e
//    sotto: la strada (fondo bianco 4%, bordo bianco 14%, bianco 600), quello che cancella (fondo #ff3b30 al 14%, bordo
//    al 45%, scritta #ff8a80, 600), quello che si tocca senza leggere (fondo bianco 4%, bordo bianco 14%, bianco 700, in
//    fondo; da A467, 2.3).
//    ⚠️ CORRETTO A467 seguito 1 (18/12/2026; seguito 1, 2.2) — prima: «quello che si tocca senza leggere (senza fondo e
//    senza bordo, bianco 700, in fondo)».
//    Non cambiano: testi, icone, ordine e ruoli dei tasti, lo scorrimento, il testo grande, VoiceOver (la scheda
//    modale, il titolo intestazione).
//    ⚠️ CORRETTO A464 seguito 2 (16/12/2026; seguito 2, 2.1; CD012 §2, A1, firmato da Mauro il 15/12): qui sopra «del suo
//    colore al 12% (rosso #ff3b30) o al 10% (ambra #f5b820), bordo al 30%» non basta piu'. Il riquadro prende la famiglia
//    di colore del simbolo (`AlertCardIconFamily`, Models/AlertCard.swift): ambra #f5b820 al 10%, rosso #ff3b30 al 12%,
//    verde #28cd41 al 10%, col bordo al 30%; bianco al 6% col bordo al 14% (`QStageTheme.line2`); bordo spesso 1,5 × sf.
struct AlertCardView: View {
    let content: AlertCardContent
    /// Il tasto toccato, nell'ordine di `content.buttons`.
    let onButton: (Int) -> Void

    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390      // scaleFactor (come la lista di Songs)
            ZStack {
                // Il velo del foglio «Sort shows» (`.shdim`): rgba(4,6,16,.6).
                Color(red: 4 / 255, green: 6 / 255, blue: 16 / 255).opacity(0.6)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                ViewThatFits(in: .vertical) {
                    framed(rows(sf), sf)
                    framed(ScrollView(.vertical) { rows(sf) }, sf)
                }
                .padding(.vertical, 16 * sf)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
        }
    }

    private func framed<Rows: View>(_ rows: Rows, _ sf: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22 * sf, style: .continuous)
        return rows
            .frame(width: 300 * sf)
            .background(
                // La sfumatura del foglio «Sort shows» (`.sortsheet`).
                LinearGradient(colors: [Color(hex: "#171d3c"), Color(hex: "#0f1329")],
                               startPoint: .top, endPoint: .bottom)
            )
            .clipShape(shape)
            .overlay(shape.strokeBorder(QStageTheme.line2, lineWidth: 1 * sf))
            // box-shadow 0 18px 40px rgba(0,0,0,.55): raggio 20, come il foglio «Sort shows» per i suoi 40.
            .shadow(color: .black.opacity(0.55), radius: 20 * sf, x: 0, y: 18 * sf)
    }

    private func rows(_ sf: CGFloat) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                iconBadge(sf)
                    .padding(.bottom, 14 * sf)
                Text(content.title)
                    .font(.custom("Inter-ExtraBold", size: 18 * sf))
                    .tracking(-0.3 * sf)
                    // La riga del foglio e' 1,25; Inter e' alto 1,21 em (ascendente 1984 + discendente 494 su 2048,
                    // QBeatsTests/TextFitterRealFontTests.swift): 0,04 em in piu' fra due righe.
                    .lineSpacing((1.25 - 2478.0 / 2048.0) * 18 * sf)
                    .foregroundColor(QStageTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let message = content.message {
                    Text(message)
                        .font(.jbMono(.regular, size: 13 * sf))
                        // La riga di CD e' da 18; JetBrains Mono da 13 e' alto 17,16 (1,32 em).
                        .lineSpacing(0.84 * sf)
                        .foregroundColor(Color.white.opacity(0.72))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6 * sf)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.top, 22 * sf)
            .padding(.horizontal, 20 * sf)
            .padding(.bottom, 18 * sf)
            VStack(spacing: 8 * sf) {
                ForEach(Array(content.buttons.enumerated()), id: \.offset) { index, button in
                    buttonRow(button, sf) { onButton(index) }
                }
            }
            .padding(.horizontal, 16 * sf)
            .padding(.bottom, 16 * sf)
        }
        .frame(maxWidth: .infinity)
    }

    /// L'icona nel riquadro: rosso (#ff3b30) al 12% o ambra (#f5b820) al 10%, bordo al 30%. Il simbolo col suo colore.
    /// ⚠️ CORRETTO A464 seguito 2 (seguito 2, 2.1; CD012 §2, A1): il riquadro e' quello della famiglia dell'icona
    /// (`AlertCardIconFamily`: il colore pieno, il fondo e il bordo); prima il tono si sceglieva confrontando il colore
    /// del simbolo con quello dell'attenzione, e tutto quello che non era ambra andava nel riquadro rosso.
    private func iconBadge(_ sf: CGFloat) -> some View {
        let family = content.icon.family
        let tone = Color(hex: family.fullHex)
        let shape = RoundedRectangle(cornerRadius: 16 * sf, style: .continuous)
        return Image(systemName: content.icon.systemName)
            .resizable()
            .scaledToFit()
            .frame(width: 26 * sf, height: 26 * sf)
            .foregroundColor(Color(hex: content.icon.colorHex))
            .frame(width: 52 * sf, height: 52 * sf)
            .background(shape.fill(tone.opacity(family.fillOpacity)))
            .overlay(shape.strokeBorder(tone.opacity(family.strokeOpacity), lineWidth: 1.5 * sf))
            .accessibilityHidden(true)
    }

    private func buttonRow(_ button: AlertCardButton, _ sf: CGFloat, action: @escaping () -> Void) -> some View {
        let shape = RoundedRectangle(cornerRadius: 13 * sf, style: .continuous)
        let fill: Color
        let stroke: Color
        switch button.role {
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
            Text(button.title)
                .font(.jbMono(button.role == .safe ? .bold : .semibold, size: 15 * sf))
                .foregroundColor(button.role == .destructive ? Color(hex: "#ff8a80") : QStageTheme.text)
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
