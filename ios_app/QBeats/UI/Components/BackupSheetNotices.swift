import SwiftUI
import UIKit

// === A473 · FASE 1, MANDATO 6, PARTE C, PEZZO C (23/12/2026) — I PEZZI DEI DUE FOGLI DEL BACKUP: AVVISI E ATTESA ===
// La seconda meta' di BackupSheetKit.swift: la scheda rossa, la riga dei fogli col suo filo, l'attesa. Le misure, i fogli di
// CD e le regole sono nella testata di quel file.

// MARK: - La scheda rossa (.refuse)

/// Il rifiuto e l'errore (CD013 _3, A3).
struct BackupSheetRefusal: View {
    let text: String
    let sf: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: BackupSheetMetrics.cardRadius * sf, style: .continuous)
        let icon = AlertCardIcon.refused
        HStack(alignment: .firstTextBaseline, spacing: BackupSheetMetrics.refusalGap * sf) {
            Image(systemName: icon.systemName)
                .font(.jbMono(.regular, size: BackupSheetMetrics.refusalIcon * sf))
                .accessibilityHidden(true)
            Text(verbatim: text)
                .font(.jbMono(.medium, size: BackupSheetMetrics.lineText * sf))
                .modifier(BackupSheetLineBox(text: BackupSheetMetrics.lineText, line: BackupSheetMetrics.lineHeight, sf: sf))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundColor(Color(hex: icon.colorHex))
        .padding((BackupSheetMetrics.refusalPadding + BackupSheetMetrics.hairline) * sf)
        .background(shape.fill(QStageTheme.stop.opacity(BackupSheetMetrics.refusalFillOpacity)))
        .overlay(shape.strokeBorder(QStageTheme.stop.opacity(BackupSheetMetrics.refusalStrokeOpacity),
                                    lineWidth: BackupSheetMetrics.hairline * sf))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
        .padding(.horizontal, BackupSheetMetrics.side * sf)
    }
}

// MARK: - La riga dei fogli (.ln) e il filo (.sep)

enum BackupSheetLineTone {
    /// Testo bianco, icona bianco .55.
    case normal
    /// Tutto ambra.
    case amber
}

/// La riga della zona dei problemi e del risultato dell'import.
struct BackupSheetLine: View {
    /// Il simbolo di sistema; nil: nessuna icona, il testo comincia al margine.
    let systemIcon: String?
    let text: String
    /// La riga ambra piccola sotto; va a capo solo dopo un «·».
    let sub: String?
    let tone: BackupSheetLineTone
    /// Rientrata: il testo comincia sotto il testo di una riga con l'icona (2 + 18 + 12 = 32 alla tacca di fabbrica).
    let isIndented: Bool
    /// Il filo sopra; la prima riga non ce l'ha (.ln.first).
    let showsRule: Bool
    let sf: CGFloat

    /// Il posto dell'icona cresce col testo di sistema come l'icona, cosi' i testi restano in colonna
    /// (https://developer.apple.com/documentation/swiftui/scaledmetric, iOS 14).
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    init(systemIcon: String?, text: String, sub: String?, tone: BackupSheetLineTone, isIndented: Bool,
         showsRule: Bool, sf: CGFloat) {
        self.systemIcon = systemIcon
        self.text = text
        self.sub = sub
        self.tone = tone
        self.isIndented = isIndented
        self.showsRule = showsRule
        self.sf = sf
    }

    /// Il rientro si calcola col posto dell'icona, che cresce col testo.
    /// ⚠️ CORRETTO A474 — prima: un rientro fermo di 32 (`BackupSheetMetrics.lineIndent`), e col testo sopra la tacca di
    /// fabbrica la riga rientrata non stava piu' sotto il testo della riga con l'icona.
    private var leadingSide: CGFloat {
        guard isIndented else { return BackupSheetMetrics.lineInnerSide }
        return BackupSheetMetrics.lineInnerSide + BackupSheetMetrics.lineIconSlot * textScale + BackupSheetMetrics.lineGap
    }

    var body: some View {
        VStack(spacing: 0) {
            if showsRule {
                BackupSheetRule(sf: sf)
            }
            HStack(alignment: .firstTextBaseline, spacing: BackupSheetMetrics.lineGap * sf) {
                if let systemIcon {
                    Image(systemName: systemIcon)
                        .font(.jbMono(.regular, size: BackupSheetMetrics.lineIcon * sf))
                        .foregroundColor(tone == .amber ? QStageTheme.amber : QStageTheme.text2)
                        .frame(width: BackupSheetMetrics.lineIconSlot * sf * textScale)
                }
                VStack(alignment: .leading, spacing: BackupSheetMetrics.lineSubGap * sf) {
                    Text(verbatim: text)
                        .font(.jbMono(.medium, size: BackupSheetMetrics.lineText * sf))
                        .modifier(BackupSheetLineBox(text: BackupSheetMetrics.lineText,
                                                     line: BackupSheetMetrics.lineHeight, sf: sf))
                        .foregroundColor(tone == .amber ? QStageTheme.amber : QStageTheme.text)
                        .fixedSize(horizontal: false, vertical: true)
                    if let sub {
                        AdmissibilityWrappedLine(line: sub)
                            .font(.jbMono(.medium, size: BackupSheetMetrics.smallText * sf))
                            .foregroundColor(QStageTheme.amber)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, BackupSheetMetrics.lineVertical * sf)
            .padding(.leading, leadingSide * sf)
            .padding(.trailing, BackupSheetMetrics.lineInnerSide * sf)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: [text, sub].compactMap { $0 }.joined(separator: ", ")))
            .padding(.horizontal, BackupSheetMetrics.side * sf)
        }
    }
}

/// Il filo da solo, che chiude la zona dei problemi; e' anche il filo sopra una riga.
struct BackupSheetRule: View {
    let sf: CGFloat

    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(BackupSheetMetrics.ruleOpacity))
            .frame(height: BackupSheetMetrics.hairline * sf)
            .padding(.horizontal, BackupSheetMetrics.side * sf)
            .accessibilityHidden(true)
    }
}

// MARK: - L'attesa (.mid)

/// La rotella e «Loading library…», al centro dello spazio che chi monta le da'. Compare solo dopo mezzo secondo: se il pezzo
/// sparisce prima non succede niente, perche' SwiftUI annulla `task` quando la vista se ne va
/// (https://developer.apple.com/documentation/swiftui/view/task(name:priority:file:line:_:), iOS 15) e `Task.sleep` annullato
/// lancia un errore (https://developer.apple.com/documentation/swift/task/sleep(for:tolerance:clock:), iOS 16).
struct BackupSheetWaiting: View {
    let sf: CGFloat

    @State private var isShown = false

    init(sf: CGFloat) {
        self.sf = sf
    }

    var body: some View {
        ZStack {
            Color.clear
            if isShown {
                BackupSheetWaitingLayout(gap: BackupSheetMetrics.waitingGap * sf, side: BackupSheetMetrics.side * sf) {
                    BackupSheetLargeSpinner()
                    Text(CatalogText.loadingLibrary)
                        .font(.jbMono(.medium, size: BackupSheetMetrics.lineText * sf))
                        .foregroundColor(QStageTheme.text2)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: CatalogText.loadingLibrarySpoken))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task {
            do {
                try await Task.sleep(for: BackupSheetMetrics.waitingDelay)
            } catch {
                return
            }
            isShown = true
            // https://developer.apple.com/documentation/uikit/uiaccessibility/notification/announcement
            UIAccessibility.post(notification: .announcement, argument: CatalogText.loadingLibrarySpoken)
        }
    }
}

/// Il centro della rotella (il primo figlio) al centro dello spazio; la scritta (il secondo) sotto, a capo entro i margini di
/// lato. Cosi' una scritta piu' alta non sposta la rotella.
private struct BackupSheetWaitingLayout: Layout {
    let gap: CGFloat
    let side: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let spinner = subviews[0].sizeThatFits(.unspecified)
        subviews[0].place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: bounds.midX, y: bounds.midY + spinner.height / 2 + gap), anchor: .top,
                          proposal: ProposedViewSize(width: max(0, bounds.width - 2 * side), height: nil))
    }
}

/// La rotella che Apple chiama «large»: `UIActivityIndicatorView.Style.large`, da iOS 13
/// (https://developer.apple.com/documentation/uikit/uiactivityindicatorview/style-swift.enum/large). La grandezza la da' iOS:
/// Apple non la scrive in punti, non misurata. Viene da UIKit perche' la documentazione di SwiftUI non dice che `controlSize`
/// vale per `ProgressView`.
private struct BackupSheetLargeSpinner: UIViewRepresentable {
    func makeUIView(context: Context) -> UIActivityIndicatorView {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(QStageTheme.text2)
        spinner.startAnimating()
        return spinner
    }

    func updateUIView(_ uiView: UIActivityIndicatorView, context: Context) {}

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIActivityIndicatorView, context: Context) -> CGSize? {
        uiView.intrinsicContentSize
    }
}
