import SwiftUI

// === A477 · FASE 1, MANDATO 6, PARTE C, PEZZO E2 (31/12/2026) — LE RIGHE E LE PAGINE DEI DUE FOGLI DEL BACKUP ===
// Mandato A477, par. 2.5-2.7 e 2.12; le misure comuni, i fogli di CD e le regole sono nella testata di BackupPageKit.swift. Qui
// il cerchio, la riga della prima pagina, la riga di una pagina, la testata, l'elenco e la pagina dietro intera. Che cosa dicono
// lo rendono i tipi di Models (`BackupSummaryRow`, `BackupPageRow`, `BackupPageSection`, `BackupListPage`).

enum BackupRowMetrics {
    // La riga della prima pagina (.gr>div)
    static let summaryGap: CGFloat = 10           // .gr>div
    // La riga di una pagina (.ro)
    static let circleGap: CGFloat = 12            // .ro
    /// Una guardia per un nome assurdo in un file, non una forma (mandato A477, par. 2.6).
    static let nameLines = 4
    // Il cerchio (.ck)
    static let circleSize: CGFloat = 30           // .ck
    static let circleStroke: CGFloat = 2          // .ck
    static let checkSize: CGFloat = 16            // .ck svg
    static let checkStroke: CGFloat = 2.4         // .ck svg
    // La testata (.hr)
    static let headingLeading: CGFloat = 16       // .hr
    static let headingTrailing: CGFloat = 31      // .hr
    static let headingGap: CGFloat = 10           // .hr
    static let aboveHeading: CGFloat = 24         // .hr
    static let aboveFirstHeading: CGFloat = 16    // .hr.f
    static let belowHeading: CGFloat = 8          // .hr
    // La pagina
    static let belowLastRow: CGFloat = 16         // mandato A477, par. 2.12
    static let aboveRowsAlone: CGFloat = 16       // mandato A477, par. 4.9: le righe senza testata, sotto il filo
    static let belowNote: CGFloat = 8             // mandato A477, par. 5.2: le righe di «Audio», sotto la frase
}

// MARK: - Il cerchio (.ck)

/// `SelectionCircle` resta a 22 per «Sort shows»: questo e' un altro disegno.
struct BackupPageCircle: View {
    let isOn: Bool
    let sf: CGFloat

    var body: some View {
        ZStack {
            if isOn {
                Circle()
                    .fill(QStageTheme.blue)
                BackupPageCheckShape()
                    .stroke(Color.white, style: StrokeStyle(lineWidth: BackupRowMetrics.checkStroke * sf, lineCap: .round,
                                                            lineJoin: .round))
                    .frame(width: BackupRowMetrics.checkSize * sf, height: BackupRowMetrics.checkSize * sf)
            } else {
                Circle()
                    .strokeBorder(BackupPageColor.off, lineWidth: BackupRowMetrics.circleStroke * sf)
            }
        }
        .frame(width: BackupRowMetrics.circleSize * sf, height: BackupRowMetrics.circleSize * sf)
        .accessibilityHidden(true)
    }
}

/// «M3 8.5 6.7 12 13 4.5» in un campo 16 × 16.
private struct BackupPageCheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 16
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale)
        }
        var path = Path()
        path.move(to: point(3, 8.5))
        path.addLine(to: point(6.7, 12))
        path.addLine(to: point(13, 4.5))
        return path
    }
}

/// I margini dentro il riquadro e l'altezza di una riga.
private struct BackupRowSpace: ViewModifier {
    let sf: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, BackupPageMetrics.rowSide * sf)
            .padding(.vertical, BackupPageMetrics.rowVertical * sf)
            .frame(maxWidth: .infinity, minHeight: BackupPageMetrics.rowMinHeight * sf, alignment: .leading)
    }
}

// MARK: - La riga della prima pagina (.gr>div)

/// Che cosa fa una riga della prima pagina.
enum BackupSummarySide {
    /// Non si tocca.
    case none
    /// La freccia: si tocca tutta.
    case opens(() -> Void)
    /// La levetta di iOS: si tocca lei, e la (i) se c'e'.
    case toggle(Binding<Bool>, onInfo: (() -> Void)?)
}

struct BackupSummaryRowView: View {
    let row: BackupSummaryRow
    let side: BackupSummarySide
    let isFirst: Bool
    let isLast: Bool
    let sf: CGFloat

    var body: some View {
        switch side {
        case .none:
            line {
                texts(onInfo: nil)
                choice
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: row.spoken))
        case .opens(let action):
            Button(action: action) {
                line {
                    texts(onInfo: nil)
                    choice
                    BackupPageChevron(direction: .forward, color: BackupPageColor.chevron, sf: sf)
                }
            }
            .buttonStyle(BackupPagePressStyle())
            // Una riga, un tasto solo per la voce, col testo di tutta la riga
            // (https://developer.apple.com/documentation/swiftui/view/accessibilityrepresentation(representation:), iOS 15).
            .accessibilityRepresentation {
                Button(action: action) { Text(verbatim: row.spoken) }
            }
        case .toggle(let isOn, let onInfo):
            line {
                texts(onInfo: onInfo)
                toggle(isOn)
            }
            .accessibilityElement(children: .contain)
        }
    }

    private func line<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: BackupRowMetrics.summaryGap * sf) {
            content()
        }
        .modifier(BackupRowSpace(sf: sf))
        .modifier(BackupBoxPiece(isFirst: isFirst, isLast: isLast, sf: sf))
    }

    /// Le scritte non si leggono una per una: le dice intere il tasto, la levetta o la riga (`row.spoken`).
    private func texts(onInfo: (() -> Void)?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: BackupPageMetrics.infoGap * sf) {
                Text(verbatim: row.title)
                    .backupPageType(.summaryTitle, sf: sf)
                    .foregroundColor(row.isAmber ? QStageTheme.amber : QStageTheme.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
                if let onInfo {
                    BackupInfoButton(sf: sf, action: onInfo)
                }
            }
            Group {
                if let detail = row.detail {
                    BackupPageLineText(line: detail, color: row.isAmber ? QStageTheme.amber : BackupPageColor.grey, sf: sf)
                }
                ForEach(row.notices.indices, id: \.self) { index in
                    BackupPageLineText(line: row.notices[index], color: QStageTheme.amber, sf: sf)
                }
            }
            .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var choice: some View {
        if let choice = row.choice {
            Text(verbatim: choice)
                .backupPageType(.choice, sf: sf)
                .foregroundColor(QStageTheme.blueTint)
                .lineLimit(1)
                .fixedSize()
        }
    }

    /// La misura e il grigio da spenta li da' iOS. Per la voce la levetta porta il testo di tutta la riga, e viene prima della
    /// (i).
    private func toggle(_ isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { Text(verbatim: row.spoken) }
            .labelsHidden()
            .tint(QStageTheme.blue)
            .background {
                // La levetta di iOS puo' essere piu' bassa di 44: sopra e sotto si tocca lo stesso.
                Color.clear
                    .frame(height: BackupPageMetrics.minTouch)
                    .contentShape(Rectangle())
                    .onTapGesture { isOn.wrappedValue.toggle() }
                    .accessibilityHidden(true)
            }
            .accessibilitySortPriority(1)
    }
}

/// Un riquadro della prima pagina (.gr), 16 sopra. Senza righe non c'e' e non lascia un vuoto.
struct BackupSummaryBox: View {
    /// Una riga e che cosa fa. In un riquadro ogni titolo c'e' una volta sola.
    struct Entry: Identifiable {
        let row: BackupSummaryRow
        let side: BackupSummarySide

        var id: String { row.title }
    }

    let entries: [Entry]
    let sf: CGFloat

    var body: some View {
        if !entries.isEmpty {
            VStack(spacing: 0) {
                ForEach(entries) { entry in
                    BackupSummaryRowView(row: entry.row, side: entry.side, isFirst: entry.id == entries.first?.id,
                                         isLast: entry.id == entries.last?.id, sf: sf)
                }
            }
            .padding(.top, BackupPageMetrics.aboveBox * sf)
        }
    }
}

// MARK: - La riga di una pagina (.ro)

struct BackupPageRowView: View {
    let row: BackupPageRow
    /// Un tocco sulla riga; nil dove non si sceglie.
    let onTap: (() -> Void)?
    let isFirst: Bool
    let isLast: Bool
    let sf: CGFloat

    private var isOff: Bool { row.isChosen == false }

    var body: some View {
        if let isChosen = row.isChosen, let onTap {
            Button(action: onTap) {
                line
                    // Al tocco non sfuma: `BackupPagePressStyle`.
                    .animation(nil, value: row)
            }
            .buttonStyle(BackupPagePressStyle())
            .accessibilityRepresentation {
                Button(action: onTap) { Text(verbatim: row.spoken) }
                    .accessibilityAddTraits(isChosen ? .isSelected : [])
            }
        } else {
            line
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: row.spoken))
        }
    }

    private var line: some View {
        HStack(spacing: BackupRowMetrics.circleGap * sf) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: row.name)
                    .backupPageType(isOff ? .nameOff : .name, sf: sf)
                    .foregroundColor(isOff ? BackupPageColor.off : QStageTheme.text)
                    .multilineTextAlignment(.leading)
                    .lineLimit(BackupRowMetrics.nameLines)
                    .fixedSize(horizontal: false, vertical: true)
                    .misuraPasso("riga[\(row.name)]", isOff ? 0 : 1) // MISURA A480
                    .misuraPosto("riga[\(row.name)]") // MISURA A480
                    .misura("riga[\(row.name)].nome") // MISURA A480
                if let detail = row.detail {
                    BackupPageLineText(line: detail, color: isOff ? BackupPageColor.off : BackupPageColor.grey, sf: sf)
                        .misura("riga[\(row.name)].grigia") // MISURA A480
                }
                ForEach(row.notices.indices, id: \.self) { index in
                    BackupPageLineText(line: row.notices[index], color: QStageTheme.amber, sf: sf)
                        .misura("riga[\(row.name)].ambra") // MISURA A480
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let isChosen = row.isChosen {
                BackupPageCircle(isOn: isChosen, sf: sf)
                    .misura("riga[\(row.name)].cerchio") // MISURA A480
            }
        }
        .modifier(BackupRowSpace(sf: sf))
        .modifier(BackupBoxPiece(isFirst: isFirst, isLast: isLast, fill: isOff ? QStageTheme.bg : QStageTheme.surface, sf: sf))
    }
}

/// Le righe di un riquadro, una per volta: niente intorno, cosi' restano figlie della `LazyVStack` che le monta.
struct BackupPageRowsView: View {
    let rows: [BackupPageRow]
    let onTap: ((UUID) -> Void)?
    let sf: CGFloat

    var body: some View {
        ForEach(BackupSheetRules.placed(rows)) { placed in
            BackupPageRowView(row: placed.row, onTap: tap(placed.row.id), isFirst: placed.isFirst, isLast: placed.isLast,
                              sf: sf)
        }
    }

    private func tap(_ id: UUID) -> (() -> Void)? {
        guard let onTap else { return nil }
        return { onTap(id) }
    }
}

// MARK: - La testata (.hr)

struct BackupPageHeading: View {
    let title: String
    let spoken: String
    /// «All» col suo cerchio; nil: non c'e'.
    let isAllOn: Bool?
    let onTapAll: () -> Void
    /// La prima cosa della pagina, o dopo la frase in cima o «For all:».
    let isFirst: Bool
    let sf: CGFloat

    var body: some View {
        HStack(spacing: BackupRowMetrics.headingGap * sf) {
            Text(verbatim: title)
                .backupPageType(.heading, sf: sf)
                .foregroundColor(QStageTheme.text)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(Text(verbatim: spoken))
                .accessibilityAddTraits(.isHeader)
            if let isAllOn {
                all(isOn: isAllOn)
            }
        }
        .padding(.leading, BackupRowMetrics.headingLeading * sf)
        .padding(.trailing, BackupRowMetrics.headingTrailing * sf)
        .padding(.top, (isFirst ? BackupRowMetrics.aboveFirstHeading : BackupRowMetrics.aboveHeading) * sf)
        .padding(.bottom, BackupRowMetrics.belowHeading * sf)
    }

    /// Il di piu' fino a 44 e' solo area di tocco: si aggiunge dentro il tasto e si toglie fuori, il disegno non cambia.
    private func all(isOn: Bool) -> some View {
        let extraTouch = max(0, (BackupPageMetrics.minTouch - BackupRowMetrics.circleSize * sf) / 2)
        return Button(action: onTapAll) {
            HStack(spacing: BackupRowMetrics.headingGap * sf) {
                Text(BackupPageText.all)
                    .backupPageType(.data, sf: sf)
                    .foregroundColor(BackupPageColor.grey)
                    .lineLimit(1)
                    .misura("All[\(title.prefix(5))].scritta") // MISURA A480
                BackupPageCircle(isOn: isOn, sf: sf)
                    .misuraPasso("All[\(title.prefix(5))]", isOn ? 1 : 0) // MISURA A480
                    .misura("All[\(title.prefix(5))].cerchio") // MISURA A480
            }
            .fixedSize()
            .padding(.vertical, extraTouch)
            .contentShape(Rectangle())
            // Al tocco non sfuma: `BackupPagePressStyle`.
            .animation(nil, value: isOn)
        }
        .buttonStyle(BackupPagePressStyle())
        .padding(.vertical, -extraTouch)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - L'elenco

/// Il contenuto di una pagina con le canzoni e gli show: la frase, e le due testate col loro riquadro. `page` arriva gia'
/// nell'ordine giusto (`BackupListOrder`).
struct BackupListPageRows: View {
    let page: BackupListPage
    /// nil dove non si sceglie.
    let onTap: ((BackupPageSection.Kind, UUID) -> Void)?
    let onTapAll: ((BackupPageSection.Kind) -> Void)?
    let sf: CGFloat

    var body: some View {
        if let note = page.note {
            BackupPageNote(line: note, sf: sf)
        }
        if let songs = page.songs {
            heading(songs, .songs, isFirst: true)
            BackupPageRowsView(rows: songs.rows, onTap: tap(.songs), sf: sf)
        }
        if let shows = page.shows {
            heading(shows, .shows, isFirst: page.songs == nil)
            BackupPageRowsView(rows: shows.rows, onTap: tap(.shows), sf: sf)
        }
    }

    private func heading(_ section: BackupPageSection, _ kind: BackupPageSection.Kind, isFirst: Bool) -> some View {
        BackupPageHeading(title: section.title, spoken: section.spokenTitle, isAllOn: onTapAll == nil ? nil : section.isAllOn,
                          onTapAll: { onTapAll?(kind) }, isFirst: isFirst, sf: sf)
    }

    private func tap(_ kind: BackupPageSection.Kind) -> ((UUID) -> Void)? {
        guard let onTap else { return nil }
        return { onTap(kind, $0) }
    }
}

/// Lo spazio sopra le righe di una pagina senza testata: una riga vuota, cosi' le altre restano figlie della `LazyVStack`.
struct BackupPageSpace: View {
    let height: CGFloat
    let sf: CGFloat

    var body: some View {
        Color.clear
            .frame(height: height * sf)
            .accessibilityHidden(true)
    }
}

// MARK: - La pagina dietro

/// La barra con «Back», il filo, e il contenuto che scorre fino al fondo del foglio con la sfumatura (`BackupPageScroll`). Il
/// fondo e' pieno: sotto c'e' la prima pagina. Il fondo sicuro lo mette gia' lo `ScrollView`.
/// ⚠️ CORRETTO A479 (31/12/2026) — prima: «`ImportSheetScroll`».
struct BackupPageFrame<Content: View>: View {
    let title: String
    let titleFocus: AccessibilityFocusState<Bool>.Binding
    let sf: CGFloat
    let onBack: () -> Void
    private let content: Content

    init(title: String, titleFocus: AccessibilityFocusState<Bool>.Binding, sf: CGFloat, onBack: @escaping () -> Void,
         @ViewBuilder content: () -> Content) {
        self.title = title
        self.titleFocus = titleFocus
        self.sf = sf
        self.onBack = onBack
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            BackupPageBar(title: title, left: .back, isLeftOn: true, showsRule: true, titleFocus: titleFocus, sf: sf,
                          onLeft: onBack)
            BackupPageScroll(sf: sf) {
                LazyVStack(spacing: 0) {
                    content
                }
                .padding(.bottom, BackupRowMetrics.belowLastRow * sf)
            }
        }
        .background { QStageTheme.bg.ignoresSafeArea() }
        // Il gesto di uscita di VoiceOver fa «Back»
        // (https://developer.apple.com/documentation/swiftui/accessibilityactionkind/escape, iOS 13).
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, onBack)
    }
}
