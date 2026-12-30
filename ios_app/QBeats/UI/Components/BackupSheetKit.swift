import SwiftUI

// === A473 · FASE 1, MANDATO 6, PARTE C, PEZZO C (23/12/2026) — I PEZZI DEI DUE FOGLI DEL BACKUP ===
// «Export backup» e «Import backup» con la veste firmata (148 B; CD013 _3, A6). Qui la barra, le testate, le schede, il
// segmento a due voci, le levette, la nota e la riga «All»; in BackupSheetNotices.swift la scheda rossa, le righe e
// l'attesa. Li monta il foglio dell'import (ImportView.swift, parte D); quello del backup, la parte E.
// ⚠️ CORRETTO A475 (28/12/2026) — prima: «Li montano le parti D ed E: fino ad allora nessuno li chiama (mandato A473, par. 3)».
// Nessuna vista legge il negozio, il manifesto o AudioEngine: ricevono testi, stati e azioni.
// I fogli di CD: «CD013» e' CD013_2026-12-17_DOPO-COLLAUDO-A464_390x844_3.html, «CD014» e'
// CD014_2026-12-17_DOPO-MISURA-A466_390x844_2.html. Le misure sono a 390 punti, × sf (larghezza / 390), e sf lo passa chi
// monta. I margini di lato stanno dentro i pezzi; le distanze in verticale stanno fuori (`BackupSheetSpacing`).
// Testo grande: `Font.jbMono` e Inter, cioe' `Font.custom(_:size:)`, che «scales with the body text style»
// (https://developer.apple.com/documentation/swiftui/font/custom(_:size:)). Il tetto e' del mandato del testo massimo.

// MARK: - Le misure (ogni numero una volta sola, con la classe del foglio)

enum BackupSheetMetrics {
    // Di piu' pezzi
    static let side: CGFloat = 16                 // il margine di lato di .bar .card .all .forall .tog .refuse .ln .sep, CD013
    static let cardRadius: CGFloat = 16           // .card, .tog, .refuse, CD013
    static let hairline: CGFloat = 1              // i bordi di .card, .tog, .refuse, .seg e i fili di .ln, .sep, CD013
    static let smallText: CGFloat = 11            // .card .m, .card .w, .tog .m, .foot, .ln .sub, CD013
    static let smallTracking: CGFloat = 0.3       // .card .m, .card .w, .tog .m, CD013
    static let smallGap: CGFloat = 3              // il margin-top di .card .m, .card .w, .tog .m, CD013
    static let minTouch: CGFloat = 44             // mandato A473, par. 3.0: dove si tocca, almeno 44 (punti, non × sf)
    /// L'altezza naturale di una riga di JetBrains Mono, in em (misura gia' nell'app: AlertCardView, «13 e' alto 17,16»).
    static let monoLine: CGFloat = 1.32

    // La barra
    static let barHeight: CGFloat = 50            // .bar, CD013
    static let barSideMinWidth: CGFloat = 64      // .bar .l, .bar .r, CD013
    static let barSideText: CGFloat = 15          // .bar .l (600), .bar .r (700), CD013
    static let barTitleText: CGFloat = 18         // .bar .t (800), CD013
    static let barTitleTracking: CGFloat = -0.3   // .bar .t, CD013
    static let barOffOpacity: Double = 0.30       // .bar .r.off, CD013

    // La testata di sezione
    static let headerSide: CGFloat = 32           // .hd, CD013
    static let headerText: CGFloat = 10           // .hd, CD013
    static let headerTracking: CGFloat = 1        // .hd, CD013

    // La scheda
    static let cardInnerSide: CGFloat = 14        // .card, CD013: 14 e non 14 + 1, per la colonna dei cerchi a 360 (par. 3.3)
    static let cardInnerVertical: CGFloat = 12    // .card, .tog, CD013: piu' `hairline`, il bordo
    static let cardGap: CGFloat = 12              // .card, CD013
    static let cardNameText: CGFloat = 16         // .card .n, CD013
    static let cardNameTracking: CGFloat = -0.2   // .card .n, CD013
    static let cardTriangleGap: CGFloat = 6       // come `SongCard` in Songs (mandato A473, par. 3.3 c)
    static let cardTopChoiceDrop: CGFloat = 2     // .card.top .seg, CD014

    // Il segmento a due voci
    static let choicePadding: CGFloat = 3         // .seg, CD013: dentro, e fra le voci
    static let choiceRadius: CGFloat = 10         // .seg, CD013
    static let choiceFillOpacity: Double = 0.04   // .seg, CD013
    static let choiceVoiceMinWidth: CGFloat = 62  // .seg span, CD013
    static let choiceVoiceHeight: CGFloat = 30    // .seg span, CD013
    static let choiceVoiceSide: CGFloat = 5       // CD022 §3: il margine ai lati della parola, almeno
    static let choiceVoiceRadius: CGFloat = 7     // .seg span, CD013
    static let choiceVoiceText: CGFloat = 12      // .seg span, CD013
    static let choiceOnOpacity: Double = 0.22     // .seg span.on, CD013
    static let forAllInnerSide: CGFloat = 2       // .forall, CD013
    static let rowLabelText: CGFloat = 12         // .forall .k, .all .k, CD013

    // La scheda-levetta e la nota
    static let toggleMinHeight: CGFloat = 56      // mandato A473, par. 3.4
    static let toggleText: CGFloat = 14           // .tog, CD013
    static let noteSide: CGFloat = 18             // .foot, CD013
    static let noteLine: CGFloat = 15             // .foot, CD013

    // La riga «All»
    static let allHeight: CGFloat = 44            // .all, CD013
    static let allInnerSide: CGFloat = 14         // .all, CD013

    // La scheda rossa
    static let refusalPadding: CGFloat = 14       // .refuse, CD013: piu' `hairline`, il bordo
    static let refusalGap: CGFloat = 10           // .refuse, CD013
    static let refusalIcon: CGFloat = 16          // .refuse .ic, CD013
    static let refusalFillOpacity: Double = 0.08  // .refuse, CD013
    static let refusalStrokeOpacity: Double = 0.35 // .refuse, CD013

    // Le righe
    static let lineText: CGFloat = 13             // .ln, .refuse, CD013; .mid, CD014
    static let lineHeight: CGFloat = 18           // .ln, .refuse, CD013
    static let lineVertical: CGFloat = 11         // .ln, CD013
    static let lineInnerSide: CGFloat = 2         // .ln, CD013
    static let lineGap: CGFloat = 12              // .ln, CD013
    static let lineIcon: CGFloat = 14             // .ln .ic, CD013
    static let lineIconSlot: CGFloat = 18         // .ln .ic, CD013
    static let lineSubGap: CGFloat = 2            // .ln .sub, CD013
    static let ruleOpacity: Double = 0.06         // .ln, .sep, CD013

    // L'attesa
    static let waitingGap: CGFloat = 12           // .mid, CD014
    static let waitingDelay: Duration = .milliseconds(500) // CD014 _2 §3.3: «solo se l'attesa supera 0,5 s»
}

/// Le distanze in verticale fra i pezzi: le mette chi monta, × sf. Sono quelle dei fogli gia' con la regola dei margini di
/// CSS (mandato A473, par. 3.0).
enum BackupSheetSpacing {
    static let belowCard: CGFloat = 8             // .card, .tog, CD013
    static let belowAll: CGFloat = 8              // .all, CD013
    static let belowForAll: CGFloat = 8           // .forall, CD013
    static let aboveHeader: CGFloat = 18          // .hd, CD013
    static let belowHeader: CGFloat = 8           // .hd, CD013
    static let aboveNote: CGFloat = 6             // .foot, CD013: gli 8 della levetta meno 2
    static let belowNote: CGFloat = 10            // .foot, CD013
    static let aboveRefusal: CGFloat = 10         // .refuse, CD013
}

// MARK: - La barra (.bar)

enum BackupSheetActionState {
    case on
    case off
    /// La rotella al posto della scritta, come nel foglio di prima (BackupView.swift, la barra).
    /// ⚠️ CORRETTO A474 — prima: «UI/BackupView.swift».
    case busy
}

struct BackupSheetBar: View {
    let title: String
    let leftTitle: String
    let isLeftOn: Bool
    let onLeft: () -> Void
    let actionTitle: String
    let actionState: BackupSheetActionState
    let onAction: () -> Void
    let sf: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onLeft) {
                side(.leading) {
                    // Spenta al 30%: decisione del referee (mandato A473, par. 3.1), il foglio non la disegna.
                    leftText.foregroundColor(isLeftOn ? QStageTheme.text2 : QStageTheme.text3)
                }
            }
            .modifier(BackupSheetBarButtonLook(isOn: isLeftOn))
            Text(title)
                .font(.custom("Inter-ExtraBold", size: BackupSheetMetrics.barTitleText * sf))
                .tracking(BackupSheetMetrics.barTitleTracking * sf)
                .foregroundColor(QStageTheme.text)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity)
            Button(action: onAction) {
                side(.trailing) {
                    if actionState == .busy {
                        ProgressView()
                    } else {
                        actionText.foregroundColor(
                            actionState == .on ? QStageTheme.blueTint
                                               : QStageTheme.blueTint.opacity(BackupSheetMetrics.barOffOpacity))
                    }
                }
            }
            .modifier(BackupSheetBarButtonLook(isOn: actionState == .on))
        }
        .padding(.horizontal, BackupSheetMetrics.side * sf)
        .frame(minHeight: BackupSheetMetrics.barHeight * sf)
    }

    private var leftText: some View {
        Text(leftTitle)
            .font(.jbMono(.semibold, size: BackupSheetMetrics.barSideText * sf))
            .lineLimit(1)
    }

    private var actionText: some View {
        Text(actionTitle)
            .font(.jbMono(.bold, size: BackupSheetMetrics.barSideText * sf))
            .lineLimit(1)
    }

    /// I due lati sono larghi uguali, quanto la piu' larga delle due scritte: cosi' il titolo sta al centro del foglio e
    /// non finisce sotto nessuna delle due. Le due scritte nascoste contano solo per la disposizione: `hidden()`,
    /// «they do remain in the view hierarchy and affect layout»
    /// (https://developer.apple.com/documentation/swiftui/view/hidden()). Si tocca su tutta l'altezza della barra.
    private func side<Content: View>(_ edge: HorizontalAlignment,
                                     @ViewBuilder content: () -> Content) -> some View {
        ZStack(alignment: Alignment(horizontal: edge, vertical: .center)) {
            leftText.hidden().accessibilityHidden(true)
            actionText.hidden().accessibilityHidden(true)
            content()
        }
        .fixedSize()
        .frame(minWidth: BackupSheetMetrics.barSideMinWidth * sf,
               minHeight: max(BackupSheetMetrics.minTouch, BackupSheetMetrics.barHeight * sf),
               alignment: Alignment(horizontal: edge, vertical: .center))
        .contentShape(Rectangle())
    }
}

/// Un tasto spento ha gia' il colore del foglio (30%). Lo stile `.plain` «may apply a visual effect to indicate the pressed,
/// focused, or enabled state» (https://developer.apple.com/documentation/swiftui/plainbuttonstyle): da spento lo
/// sbiadirebbe una seconda volta. Percio' da spento lo stile e' quello fermo.
private struct BackupSheetBarButtonLook: ViewModifier {
    let isOn: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isOn {
            content.buttonStyle(.plain)
        } else {
            content.buttonStyle(BackupSheetStillButtonStyle()).disabled(true)
        }
    }
}

private struct BackupSheetStillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

// MARK: - La testata di sezione (.hd)

struct BackupSheetHeader: View {
    let title: String
    let sf: CGFloat

    var body: some View {
        Text(title)
            .font(.jbMono(.medium, size: BackupSheetMetrics.headerText * sf))
            .tracking(BackupSheetMetrics.headerTracking * sf)
            .textCase(.uppercase)
            .foregroundColor(QStageTheme.text2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, BackupSheetMetrics.headerSide * sf)
            // Maiuscolo solo a schermo: la voce legge il testo com'e'.
            .accessibilityLabel(Text(verbatim: title))
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Il segmento a due voci (.seg) e la riga «For all» (.forall)

enum BackupSheetChoiceSide {
    case first
    case second
}

/// «Keep · Replace» (175 A, CD022). Una misura sola nelle schede e in «For all» (mandato A473, par. 3.6): ogni voce e'
/// alta 30 e larga il piu' grande fra 62 e la parola coi suoi 5 per lato (CD022 §3); alla tacca di fabbrica 62.
/// ⚠️ CORRETTO A474 — prima: «Mine · Backup» e «Una misura sola, 62 × 30», senza margine ai lati della parola.
struct BackupSheetChoice: View {
    let first: String
    let second: String
    /// nil: nessuna delle due.
    let selected: BackupSheetChoiceSide?
    let sf: CGFloat
    let onSelect: (BackupSheetChoiceSide) -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: BackupSheetMetrics.choiceRadius * sf, style: .continuous)
        HStack(spacing: BackupSheetMetrics.choicePadding * sf) {
            voice(first, .first)
            voice(second, .second)
        }
        .padding((BackupSheetMetrics.choicePadding + BackupSheetMetrics.hairline) * sf)
        .background(shape.fill(Color.white.opacity(BackupSheetMetrics.choiceFillOpacity)))
        .overlay(shape.strokeBorder(QStageTheme.line2, lineWidth: BackupSheetMetrics.hairline * sf))
        .fixedSize()
    }

    private func voice(_ title: String, _ side: BackupSheetChoiceSide) -> some View {
        let isOn = selected == side
        let shape = RoundedRectangle(cornerRadius: BackupSheetMetrics.choiceVoiceRadius * sf, style: .continuous)
        // Il di piu' fino a 44 e' solo area di tocco: si aggiunge dentro il tasto e si toglie fuori, il disegno non cambia.
        let extraTouch = max(0, (BackupSheetMetrics.minTouch - BackupSheetMetrics.choiceVoiceHeight * sf) / 2)
        return Button {
            onSelect(side)
        } label: {
            Text(title)
                .font(.jbMono(.semibold, size: BackupSheetMetrics.choiceVoiceText * sf))
                .foregroundColor(isOn ? QStageTheme.blueTint : QStageTheme.text2)
                .padding(.horizontal, BackupSheetMetrics.choiceVoiceSide * sf)
                .frame(minWidth: BackupSheetMetrics.choiceVoiceMinWidth * sf,
                       minHeight: BackupSheetMetrics.choiceVoiceHeight * sf)
                .background(shape.fill(isOn ? QStageTheme.blue.opacity(BackupSheetMetrics.choiceOnOpacity) : Color.clear))
                .padding(.vertical, extraTouch)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -extraTouch)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

struct BackupSheetForAllRow: View {
    /// Il testo a schermo. La voce dice `ImportSheetText.forAllSpoken`: con le scelte miste a schermo si vede che nessuna
    /// delle due e' accesa, a voce bisogna dirlo (CD021 _2 §6; mandato A474, par. 2.1 d).
    let label: String
    let choice: BackupSheetChoice
    let sf: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            Text(label)
                .font(.jbMono(.medium, size: BackupSheetMetrics.rowLabelText * sf))
                .foregroundColor(QStageTheme.text2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(Text(verbatim: ImportSheetText.forAllSpoken(isMixed: choice.selected == nil)))
            choice
        }
        .padding(.horizontal, (BackupSheetMetrics.side + BackupSheetMetrics.forAllInnerSide) * sf)
    }
}

// MARK: - La scheda (.card)

/// Una riga ambra della scheda.
enum BackupSheetCardNotice: Equatable {
    /// Va a capo solo dopo un «·».
    case whole(String)
    /// Su una riga: il nome si taglia coi puntini, la coda resta intera («Sagra» + «will be without it», CD012 §3.1 b). Lo
    /// spazio fra i due lo mette la scheda.
    case cut(name: String, tail: String)

    var spoken: String {
        switch self {
        case .whole(let line): return line
        case .cut(let name, let tail): return "\(name) \(tail)"
        }
    }
}

/// Che cosa c'e' a destra nella scheda.
enum BackupSheetCardControl {
    /// Niente: la scheda non si tocca.
    case none
    /// Il cerchio: si tocca tutta la scheda.
    case circle(isOn: Bool, onTap: () -> Void)
    /// Il segmento: si toccano solo le sue due voci.
    case choice(BackupSheetChoice)
}

struct BackupSheetCard: View {
    let name: String
    /// La riga grigia.
    let detail: String?
    /// Le righe ambra, dall'alto.
    let notices: [BackupSheetCardNotice]
    /// Il triangolo sulla prima riga ambra: lo dice chi monta (CD012 §3.1 a; CD014 _2 §3.4).
    let showsTriangle: Bool
    let control: BackupSheetCardControl
    let sf: CGFloat

    var body: some View {
        switch control {
        case .none:
            surface(alignment: .center) { texts }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: spoken))
                .padding(.horizontal, BackupSheetMetrics.side * sf)
        case .circle(let isOn, let onTap):
            Button(action: onTap) {
                surface(alignment: .center) {
                    texts
                    SelectionCircle(isOn: isOn, fill: QStageTheme.blue, check: .white, sf: sf)
                }
            }
            .buttonStyle(.plain)
            // Una scheda, un elemento solo per la voce: il tasto col testo di tutta la scheda
            // (https://developer.apple.com/documentation/swiftui/view/accessibilityrepresentation(representation:), iOS 15).
            .accessibilityRepresentation {
                Button(action: onTap) { Text(verbatim: spoken) }
                    .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            .padding(.horizontal, BackupSheetMetrics.side * sf)
        case .choice(let choice):
            surface(alignment: notices.isEmpty ? .center : .top) {
                texts
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: spoken))
                choice
                    .padding(.top, notices.isEmpty ? 0 : BackupSheetMetrics.cardTopChoiceDrop * sf)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(Text(verbatim: name))
            }
            .padding(.horizontal, BackupSheetMetrics.side * sf)
        }
    }

    /// Nome, riga grigia, righe ambra.
    private var spoken: String {
        ([name] + (detail.map { [$0] } ?? []) + notices.map(\.spoken)).joined(separator: ", ")
    }

    private func surface<Content: View>(alignment: VerticalAlignment,
                                        @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: alignment, spacing: BackupSheetMetrics.cardGap * sf) {
            content()
        }
        .modifier(BackupSheetCardSurface(minHeight: 0, sf: sf))
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: BackupSheetMetrics.smallGap * sf) {
            Text(verbatim: name)
                .font(.custom("Inter-SemiBold", size: BackupSheetMetrics.cardNameText * sf))
                .tracking(BackupSheetMetrics.cardNameTracking * sf)
                .foregroundColor(QStageTheme.text)
                .lineLimit(1)
                .truncationMode(.tail)
            if let detail {
                AdmissibilityWrappedLine(line: detail, tracking: BackupSheetMetrics.smallTracking * sf)
                    .font(.jbMono(.medium, size: BackupSheetMetrics.smallText * sf))
                    .foregroundColor(QStageTheme.text2)
            }
            ForEach(notices.indices, id: \.self) { index in
                noticeRow(notices[index], hasTriangle: showsTriangle && index == 0)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Le righe dopo la prima cominciano al margine del nome, sotto il triangolo (CD013, B-S scorso).
    private func noticeRow(_ notice: BackupSheetCardNotice, hasTriangle: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: BackupSheetMetrics.cardTriangleGap * sf) {
            if hasTriangle {
                Image(systemName: "exclamationmark.triangle")
                    .accessibilityHidden(true)
            }
            switch notice {
            case .whole(let line):
                AdmissibilityWrappedLine(line: line, tracking: BackupSheetMetrics.smallTracking * sf)
            case .cut(let name, let tail):
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(verbatim: name)
                        .tracking(BackupSheetMetrics.smallTracking * sf)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    // La coda prende il suo posto per prima; se da sola e' piu' larga della scheda, va a capo.
                    Text(verbatim: " \(tail)")
                        .tracking(BackupSheetMetrics.smallTracking * sf)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                }
            }
        }
        .font(.jbMono(.medium, size: BackupSheetMetrics.smallText * sf))
        .foregroundColor(QStageTheme.amber)
    }
}

/// Il fondo, il bordo, gli angoli e i margini interni di `.card` e di `.tog`.
private struct BackupSheetCardSurface: ViewModifier {
    let minHeight: CGFloat
    let sf: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: BackupSheetMetrics.cardRadius * sf, style: .continuous)
        content
            .padding(.horizontal, BackupSheetMetrics.cardInnerSide * sf)
            .padding(.vertical, (BackupSheetMetrics.cardInnerVertical + BackupSheetMetrics.hairline) * sf)
            .frame(minHeight: minHeight * sf)
            .background(shape.fill(QStageTheme.surface))
            .overlay(shape.strokeBorder(QStageTheme.line, lineWidth: BackupSheetMetrics.hairline * sf))
            .contentShape(shape)
    }
}

// MARK: - La scheda-levetta (.tog) e la nota (.foot)

struct BackupSheetToggleCard: View {
    let title: String
    /// La seconda riga: «Estimated size · 312 MB».
    let detail: String?
    @Binding var isOn: Bool
    let sf: CGFloat

    var body: some View {
        HStack(spacing: BackupSheetMetrics.cardGap * sf) {
            VStack(alignment: .leading, spacing: BackupSheetMetrics.smallGap * sf) {
                Text(title)
                    .font(.jbMono(.medium, size: BackupSheetMetrics.toggleText * sf))
                    .foregroundColor(QStageTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail {
                    AdmissibilityWrappedLine(line: detail, tracking: BackupSheetMetrics.smallTracking * sf)
                        .font(.jbMono(.medium, size: BackupSheetMetrics.smallText * sf))
                        .foregroundColor(QStageTheme.text2)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            // La misura e il grigio da spenta li da' iOS.
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(QStageTheme.blue)
                .background {
                    // La levetta di iOS puo' essere piu' bassa di 44: sopra e sotto si tocca lo stesso.
                    Color.clear
                        .frame(height: BackupSheetMetrics.minTouch)
                        .contentShape(Rectangle())
                        .onTapGesture { isOn.toggle() }
                }
        }
        .modifier(BackupSheetCardSurface(minHeight: BackupSheetMetrics.toggleMinHeight, sf: sf))
        // Per la voce una levetta sola, col testo di tutta la scheda
        // (https://developer.apple.com/documentation/swiftui/view/accessibilityrepresentation(representation:), iOS 15).
        .accessibilityRepresentation {
            Toggle(isOn: $isOn) { Text(verbatim: spoken) }
        }
        .padding(.horizontal, BackupSheetMetrics.side * sf)
    }

    private var spoken: String {
        ([title] + (detail.map { [$0] } ?? [])).joined(separator: ", ")
    }
}

/// La nota sotto una levetta.
struct BackupSheetNote: View {
    let text: String
    let sf: CGFloat

    var body: some View {
        Text(text)
            .font(.jbMono(.regular, size: BackupSheetMetrics.smallText * sf))
            .modifier(BackupSheetLineBox(text: BackupSheetMetrics.smallText, line: BackupSheetMetrics.noteLine, sf: sf))
            .foregroundColor(QStageTheme.text2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, BackupSheetMetrics.noteSide * sf)
    }
}

/// La riga di CSS («13/18»): il di piu' oltre l'altezza naturale di JetBrains Mono sta fra due righe, e per meta' sopra la
/// prima e sotto l'ultima.
struct BackupSheetLineBox: ViewModifier {
    let text: CGFloat
    let line: CGFloat
    let sf: CGFloat

    func body(content: Content) -> some View {
        let extra = (line - text * BackupSheetMetrics.monoLine) * sf
        content
            .lineSpacing(extra)
            .padding(.vertical, extra / 2)
    }
}

// MARK: - La riga «All» (.all)

/// Acceso o spento lo decide chi monta, con la regola di Models/BackupSongSelection.swift, che vale anche per gli show.
struct BackupSheetAllRow: View {
    /// TESTO CD013 _3 html, `.all .k`.
    static let title = "All"

    let isOn: Bool
    let sf: CGFloat
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                Text(Self.title)
                    .font(.jbMono(.medium, size: BackupSheetMetrics.rowLabelText * sf))
                    .foregroundColor(QStageTheme.text2)
                Spacer(minLength: 0)
                SelectionCircle(isOn: isOn, fill: QStageTheme.blue, check: .white, sf: sf)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, BackupSheetMetrics.allInnerSide * sf)
            .frame(minHeight: max(BackupSheetMetrics.minTouch, BackupSheetMetrics.allHeight * sf))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .padding(.horizontal, BackupSheetMetrics.side * sf)
    }
}
