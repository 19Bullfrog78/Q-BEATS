import SwiftUI
import UIKit

// === A477 · FASE 1, MANDATO 6, PARTE C, PEZZO E2 (31/12/2026) — I PEZZI COMUNI DEI DUE FOGLI DEL BACKUP A PAGINE ===
// Mandato A477, par. 2; CD025 _7 §4 e il suo foglio, CD025_2026-12-30_I-DUE-FOGLI-DEL-BACKUP_390x844_7.html: i nomi con un
// punto davanti, qui accanto alle misure, sono le sue classi. Qui le misure, il testo, la barra, il riquadro, il tasto in basso,
// le schede di avviso, la (i) e l'attesa; le righe e le testate in BackupPageRows.swift, i pezzi del solo import in
// ImportPageViews.swift, il campo del nome in BackupNameField.swift. Li montano `ImportView` e `BackupView`.
// ⚠️ CORRETTO A478 — prima: «Li monta `ImportView`; il pezzo E3 li riusa per «Export backup»».
// Nessuna vista legge il negozio o il manifesto: ricevono testi, stati e azioni. Tutto × sf (larghezza / 390), che passa chi
// monta. Solo Inter, e solo cinque grandezze: 17, 19, 22, 28, 44.
// Il testo di sistema: le scritte crescono con «Body» (`Font.custom(_:size:)`, «scales with the body text style»,
// https://developer.apple.com/documentation/swiftui/font/custom(_:size:)); fin dove, lo dicono `backupPageTextLimit` e
// `backupBarTextLimit`. Cerchi, frecce, simboli e il riquadro con «=» restano della loro misura.

// MARK: - Le misure

enum BackupPageMetrics {
    // Di piu' pezzi
    static let side: CGFloat = 16                 // .bx, .gr, .big, .ex, .nt, .go: il margine di lato
    static let radius: CGFloat = 16               // .bx, .gr, .go, .bn2, .pop, .tl div
    static let hairline: CGFloat = 1              // i bordi e i fili
    static let minTouch: CGFloat = 44             // punti, non × sf
    /// L'altezza naturale di una riga di Inter, in em: hhea 1984 + 494 su 2048 (mandato A477; QBeats/Fonts).
    static let interLine: CGFloat = 2478.0 / 2048.0

    // La barra
    static let aboveBar: CGFloat = 11             // .grab: 6 e 5, il posto della maniglia
    static let barHeight: CGFloat = 56            // .bar, .ttl
    static let backGap: CGFloat = 6               // .bar .l svg
    static let aboveBarRule: CGFloat = 2          // .scr.lnn: 69 dal bordo, 11 + 56 + 2

    // La freccia
    static let chevronWidth: CGFloat = 10         // svg 10 × 17
    static let chevronHeight: CGFloat = 17
    static let chevronStroke: CGFloat = 2.2

    // Il riquadro e le sue righe
    static let rowSide: CGFloat = 14              // .ro, .gr>div
    static let rowVertical: CGFloat = 9           // .ro, .gr>div
    static let rowMinHeight: CGFloat = 68         // .ro, .gr>div
    static let aboveBox: CGFloat = 16             // .gr

    // Le scritte da sole
    static let captionSide: CGFloat = 31          // .cap2: 16 + 1 + 14
    static let aboveCaption: CGFloat = 8          // .cap2
    static let aboveNote: CGFloat = 16            // .nt

    // Lo scorrimento delle pagine dietro
    static let fadeHeight: CGFloat = 40           // .fade, CD021

    // Il tasto in basso
    static let buttonHeight: CGFloat = 56         // .go, .cl
    static let buttonSide: CGFloat = 16           // come `CardButton`: la scritta non tocca gli angoli
    static let buttonVertical: CGFloat = 10       // come `CardButton`
    static let aboveButton: CGFloat = 14          // .ft2: 104 = 34 + 56 + 14
    static let aboveButtonOnKeyboard: CGFloat = 8 // mandato A478, par. 2.3: con la tastiera aperta
    static let spinnerSize: CGFloat = 24          // .bs
    static let spinnerStroke: CGFloat = 3         // .bs

    // Le schede di avviso
    static let noticePadding: CGFloat = 14        // .bn2
    static let noticeGap: CGFloat = 12            // .bn2
    static let noticeIcon: CGFloat = 22           // .bn2 svg
    static let noticeIconDrop: CGFloat = 1        // .bn2 svg
    static let noticeFillOpacity: Double = 0.08   // .bn2.rd, .bn2.ab
    static let noticeStrokeOpacity: Double = 0.35 // .bn2.rd, .bn2.ab

    // La (i)
    static let infoSize: CGFloat = 22             // .ii
    static let infoGap: CGFloat = 8               // .ii
    static let infoStroke: CGFloat = 1.7          // .ii svg
    static let bubblePadding: CGFloat = 14        // .pop
    static let bubbleGap: CGFloat = 8             // CD025 _7 §0: 8 sopra la (i)
    static let bubbleShadowY: CGFloat = 8         // .pop: 0 8px 28px
    static let bubbleShadowBlur: CGFloat = 28     // .pop
    static let bubbleShadowOpacity: Double = 0.55 // .pop

    // L'attesa: quella di prima (CD014 _2, .mid)
    static let waitingGap: CGFloat = 12
    static let waitingDelay: Duration = .milliseconds(500)
}

enum BackupPageColor {
    static let grey = Color.white.opacity(0.72)       // .g2, small, .nt, .cap2
    static let off = Color.white.opacity(0.55)        // .ro.off, .ck
    static let rule = Color.white.opacity(0.25)       // i fili
    static let edge = Color.white.opacity(0.12)       // .bx, .gr
    static let chevron = Color.white.opacity(0.6)     // la freccia di una riga
    static let buttonOff = Color.white.opacity(0.08)  // .go.no
    static let buttonOffText = Color.white.opacity(0.45) // .go.no
    static let spinnerRing = Color.white.opacity(0.35) // .bs
    static let bubble = Color(hex: "#262b45")         // .pop
}

// MARK: - Il testo di sistema

extension View {
    /// Il foglio cresce fino alla settima tacca, × 23/17 (149 A): i corpi di «Body» nella tabella di Apple, 17 alla tacca di
    /// fabbrica e 23 a xxxLarge (https://developer.apple.com/design/human-interface-guidelines/typography); il limite e'
    /// https://developer.apple.com/documentation/swiftui/view/dynamictypesize(_:), iOS 15.
    func backupPageTextLimit() -> some View {
        dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    /// La barra cresce fino a × 19/17, 1,12: il corpo di «Body» a xLarge, 19 (scelta di Mauro del 30/12, CD025-R 1.5).
    func backupBarTextLimit() -> some View {
        dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// Un modo di scrivere: il carattere, la grandezza, la riga e la spaziatura.
struct BackupPageType: Sendable {
    let font: String
    let size: CGFloat
    let line: CGFloat
    var tracking: CGFloat = 0

    /// I numeri di «Already on this device» (.tl b).
    static let number = BackupPageType(font: "Inter-ExtraBold", size: 44, line: 48, tracking: -1.5)
    /// Il nome del backup (.big).
    static let backupName = BackupPageType(font: "Inter-ExtraBold", size: 28, line: 34, tracking: -0.8)
    /// «Already on this device» (.tt).
    static let bigTitle = BackupPageType(font: "Inter-ExtraBold", size: 28, line: 34, tracking: -0.6)
    /// La barra (.bar .t, .ttl .t).
    static let barTitle = BackupPageType(font: "Inter-ExtraBold", size: 22, line: 28, tracking: -0.5)
    /// «Cancel», «Back» (.bar .l).
    static let barSide = BackupPageType(font: "Inter-SemiBold", size: 19, line: 25)
    /// Le testate (.hr).
    static let heading = BackupPageType(font: "Inter-ExtraBold", size: 22, line: 30, tracking: -0.5)
    /// Il titolo di una riga della prima pagina (.gr .a).
    static let summaryTitle = BackupPageType(font: "Inter-Bold", size: 19, line: 25)
    /// Una canzone o uno show (.ro .a); spento (.ro.off .a).
    static let name = BackupPageType(font: "Inter-Bold", size: 19, line: 25, tracking: -0.2)
    static let nameOff = BackupPageType(font: "Inter-Medium", size: 19, line: 25, tracking: -0.2)
    /// Il tasto in basso (.go, .cl).
    static let button = BackupPageType(font: "Inter-Bold", size: 19, line: 25)
    /// Tutto il resto (small, .nt, .cap2, .bn2, .pop).
    static let data = BackupPageType(font: "Inter-Medium", size: 17, line: 23)
    /// «Mixed», «This device», «Backup» (.gr .b, .sg span, .v3 b).
    static let choice = BackupPageType(font: "Inter-Bold", size: 17, line: 23)
    /// I valori nei due pulsanti (.v3 div).
    static let value = BackupPageType(font: "Inter-Medium", size: 17, line: 22)
    /// La parola sotto un numero grande (.tl span).
    static let numberWord = BackupPageType(font: "Inter-Medium", size: 17, line: 25)
}

/// Il carattere e la riga di CSS («17/23»): il di piu' oltre l'altezza naturale di Inter sta fra due righe, e per meta' sopra la
/// prima e sotto l'ultima; cresce col testo di sistema insieme alla scritta
/// (https://developer.apple.com/documentation/swiftui/scaledmetric, iOS 14). Una riga piu' bassa di quella naturale (44/48) si
/// stringe sopra e sotto.
private struct BackupPageTypeLook: ViewModifier {
    let type: BackupPageType
    let sf: CGFloat
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    init(type: BackupPageType, sf: CGFloat) {
        self.type = type
        self.sf = sf
    }

    func body(content: Content) -> some View {
        let extra = (type.line - type.size * BackupPageMetrics.interLine) * sf * textScale
        content
            .font(.custom(type.font, size: type.size * sf))
            .tracking(type.tracking * sf)
            .lineSpacing(max(0, extra))
            .padding(.vertical, extra / 2)
    }
}

extension View {
    func backupPageType(_ type: BackupPageType, sf: CGFloat) -> some View {
        modifier(BackupPageTypeLook(type: type, sf: sf))
    }
}

/// Una riga grigia o ambra. Dove va a capo lo dice `BackupSheetRules.wrapsOnlyAtDots`.
struct BackupPageLineText: View {
    let line: BackupPageLine
    let color: Color
    let sf: CGFloat

    var body: some View {
        Group {
            if BackupSheetRules.wrapsOnlyAtDots(line) {
                AdmissibilityWrappedLine(line: line.text)
            } else {
                Text(verbatim: line.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .backupPageType(.data, sf: sf)
        .foregroundColor(color)
        .multilineTextAlignment(.leading)
    }
}

/// La frase in cima a una pagina (.nt): 16 di lato, 16 sopra.
struct BackupPageNote: View {
    let line: BackupPageLine
    let sf: CGFloat

    var body: some View {
        BackupPageLineText(line: line, color: BackupPageColor.grey, sf: sf)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: line.spoken))
            .padding(.horizontal, BackupPageMetrics.side * sf)
            .padding(.top, BackupPageMetrics.aboveNote * sf)
    }
}

/// Le uguali sotto il riquadro (.cap2): in colonna col testo delle righe. Lo spazio sopra lo mette chi monta.
struct BackupPageCaption: View {
    let line: BackupPageLine
    let sf: CGFloat

    var body: some View {
        BackupPageLineText(line: line, color: BackupPageColor.grey, sf: sf)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: line.spoken))
            .padding(.horizontal, BackupPageMetrics.captionSide * sf)
    }
}

// MARK: - La freccia

struct BackupPageChevron: View {
    enum Direction {
        case back, forward
    }

    let direction: Direction
    let color: Color
    let sf: CGFloat

    var body: some View {
        BackupPageChevronShape(direction: direction)
            .stroke(color, style: StrokeStyle(lineWidth: BackupPageMetrics.chevronStroke * sf, lineCap: .round,
                                              lineJoin: .round))
            .frame(width: BackupPageMetrics.chevronWidth * sf, height: BackupPageMetrics.chevronHeight * sf)
            .accessibilityHidden(true)
    }
}

/// «M1.5 1.5 8 8.5 1.5 15.5» in avanti, «M8.5 1.5 2 8.5 8.5 15.5» indietro, in un campo 10 × 17.
private struct BackupPageChevronShape: Shape {
    let direction: BackupPageChevron.Direction

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 10
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale)
        }
        let open: CGFloat = direction == .forward ? 1.5 : 8.5
        let tip: CGFloat = direction == .forward ? 8 : 2
        var path = Path()
        path.move(to: point(open, 1.5))
        path.addLine(to: point(tip, 8.5))
        path.addLine(to: point(open, 15.5))
        return path
    }
}

// MARK: - La barra (.bar)

/// Che cosa c'e' a sinistra nella barra.
enum BackupPageBarLeft {
    /// «Cancel», sulla prima pagina.
    case text(String)
    /// La freccia e «Back», nelle pagine dietro.
    case back
}

struct BackupPageBar: View {
    let title: String
    let left: BackupPageBarLeft
    /// Falso: il tasto di sinistra non risponde, e non cambia aspetto.
    /// ⚠️ CORRETTO A482 (01/01/2027; mandato A482, par. 2) — prima: opacita' 0,32 (.bar .l.dis).
    let isLeftOn: Bool
    /// Il filo sotto: solo nelle pagine dietro.
    let showsRule: Bool
    /// VoiceOver va qui quando la pagina si apre o ci si torna.
    let titleFocus: AccessibilityFocusState<Bool>.Binding
    let sf: CGFloat
    let onLeft: () -> Void

    /// Il fondo della barra dal bordo del foglio (o dalla striscia dei dati di prova).
    static func bottom(_ sf: CGFloat) -> CGFloat {
        BackupPageMetrics.aboveBar * sf + height(sf)
    }

    /// Mai sotto 44: ci si tocca.
    static func height(_ sf: CGFloat) -> CGFloat {
        max(BackupPageMetrics.minTouch, BackupPageMetrics.barHeight * sf)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Il titolo sta al centro del foglio, non dello spazio che resta.
            ZStack {
                Text(title)
                    .backupPageType(.barTitle, sf: sf)
                    .foregroundColor(QStageTheme.text)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused(titleFocus)
                HStack(spacing: 0) {
                    leftButton
                    Spacer(minLength: 0)
                }
            }
            .padding(.horizontal, BackupPageMetrics.side * sf)
            .frame(maxWidth: .infinity)
            .frame(height: Self.height(sf))
            if showsRule {
                Rectangle()
                    .fill(BackupPageColor.rule)
                    .frame(height: BackupPageMetrics.hairline * sf)
                    .padding(.top, BackupPageMetrics.aboveBarRule * sf)
                    .accessibilityHidden(true)
            }
        }
        .padding(.top, BackupPageMetrics.aboveBar * sf)
        .backupBarTextLimit()
    }

    private var leftButton: some View {
        Button(action: onLeft) {
            HStack(spacing: BackupPageMetrics.backGap * sf) {
                switch left {
                case .text(let text):
                    Text(text)
                case .back:
                    BackupPageChevron(direction: .back, color: BackupPageColor.grey, sf: sf)
                    Text(BackupPageText.back)
                }
            }
            .backupPageType(.barSide, sf: sf)
            .foregroundColor(BackupPageColor.grey)
            .lineLimit(1)
            .fixedSize()
            .frame(minWidth: BackupPageMetrics.minTouch, minHeight: Self.height(sf), alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(BackupPagePressStyle())
        .disabled(!isLeftOn)
    }
}

/// Uno stile solo per tutti i tasti dei due fogli: premuto si abbassa un poco, spento non cambia da se'. Lo stile `.plain` «may
/// apply a visual effect to indicate the pressed, focused, or enabled state»
/// (https://developer.apple.com/documentation/swiftui/plainbuttonstyle), e qui i colori da spento sono gia' del disegno.
///
/// A480 (01/01/2027; mandato A480, par. 3.2) — il tocco che cambia il disegno. Al rilascio il `Button` di SwiftUI anima tutta la
/// sua etichetta, e solo quella, per 0,47 s: misurato sul simulatore (iOS 26.2), anche con uno stile che non legge `isPressed`.
/// Quello che il tocco cambiava sfumava a doppia immagine, mentre il resto della pagina saltava al nuovo. Per questo l'ultimo
/// anello di quelle etichette e' `.animation(nil, value:)` col valore che cambia: «If animation is nil, the view doesn't animate»
/// (https://developer.apple.com/documentation/swiftui/view/animation(_:value:), iOS 13). Non sta qui e non e' un `.transaction`
/// che toglie ogni animazione: alle righe arriva anche quella della pagina che si chiude, e deve restare.
/// ⚠️ CORRETTO A483 (02/01/2027; mandato A483, seguito 1, par. 2) — prima: «l'ultimo anello di quelle etichette». Vale ancora
/// per tutte, tranne quella di `BackupPageButton`: li' dopo c'e' `backupPageTogether`.
struct BackupPagePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

// MARK: - Il riquadro (.bx, .gr)

/// Il pezzo di riquadro di una riga. Il riquadro non e' una vista intorno alle righe: ogni riga ne disegna il suo pezzo (i lati;
/// la prima anche la cima, l'ultima il fondo), cosi' le righe restano figlie dirette della `LazyVStack` e si creano una alla
/// volta (https://developer.apple.com/documentation/swiftui/lazyvstack, iOS 14).
struct BackupBoxPiece: ViewModifier {
    let isFirst: Bool
    let isLast: Bool
    var fill: Color = QStageTheme.surface
    /// La forma C2 di «Versions» alla settima tacca (177): niente fondo, bordo e angoli, i fili da un margine all'altro.
    var isBare = false
    let sf: CGFloat

    func body(content: Content) -> some View {
        let edge = BackupPageMetrics.hairline * sf
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) {
                if !isFirst {
                    Rectangle()
                        .fill(BackupPageColor.rule)
                        .frame(height: edge)
                        .padding(.horizontal, isBare ? 0 : BackupPageMetrics.rowSide * sf)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, isBare ? 0 : edge)
            .padding(.top, isFirst && !isBare ? edge : 0)
            .padding(.bottom, isLast && !isBare ? edge : 0)
            .background {
                if !isBare {
                    shape(inset: 0, isOutline: false).fill(fill)
                }
            }
            .overlay {
                if !isBare {
                    shape(inset: edge / 2, isOutline: true)
                        .stroke(BackupPageColor.edge, lineWidth: edge)
                        .allowsHitTesting(false)
                }
            }
            // Si tocca il riquadro, non i margini di lato.
            .contentShape(Rectangle())
            .padding(.horizontal, BackupPageMetrics.side * sf)
    }

    private func shape(inset: CGFloat, isOutline: Bool) -> BackupBoxShape {
        BackupBoxShape(isFirst: isFirst, isLast: isLast, radius: BackupPageMetrics.radius * sf, inset: inset,
                       isOutline: isOutline)
    }
}

/// Il pezzo pieno, o il suo contorno senza le linee dove continua la riga accanto.
private struct BackupBoxShape: Shape {
    let isFirst: Bool
    let isLast: Bool
    let radius: CGFloat
    let inset: CGFloat
    let isOutline: Bool

    func path(in rect: CGRect) -> Path {
        let left = rect.minX + inset
        let right = rect.maxX - inset
        let top = isFirst ? rect.minY + inset : rect.minY
        let bottom = isLast ? rect.maxY - inset : rect.maxY
        guard right > left, bottom > top else { return Path() }
        let corner = max(0, min(radius - inset, (right - left) / 2, (bottom - top) / 2))
        let high = isFirst ? top + corner : top
        let low = isLast ? bottom - corner : bottom

        var path = Path()
        path.move(to: CGPoint(x: left, y: low))
        path.addLine(to: CGPoint(x: left, y: high))
        if isFirst {
            path.addArc(tangent1End: CGPoint(x: left, y: top), tangent2End: CGPoint(x: left + corner, y: top), radius: corner)
            path.addLine(to: CGPoint(x: right - corner, y: top))
            path.addArc(tangent1End: CGPoint(x: right, y: top), tangent2End: CGPoint(x: right, y: high), radius: corner)
        } else if isOutline {
            path.move(to: CGPoint(x: right, y: high))
        } else {
            path.addLine(to: CGPoint(x: right, y: high))
        }
        path.addLine(to: CGPoint(x: right, y: low))
        if isLast {
            path.addArc(tangent1End: CGPoint(x: right, y: bottom), tangent2End: CGPoint(x: right - corner, y: bottom),
                        radius: corner)
            path.addLine(to: CGPoint(x: left + corner, y: bottom))
            path.addArc(tangent1End: CGPoint(x: left, y: bottom), tangent2End: CGPoint(x: left, y: low), radius: corner)
        }
        if !isOutline { path.closeSubpath() }
        return path
    }
}

// MARK: - Il tasto in basso (.go, .cl)

struct BackupPageButton: View {
    enum Role {
        /// «Import», «Export»: blu.
        case primary
        /// «Close», «Restore from this backup»: del colore dei riquadri.
        case quiet
    }

    enum Mode {
        case on, off
        /// Al lavoro: l'anello al posto della scritta, stessa misura e stesso colore di acceso.
        case busy
    }

    let title: String
    let role: Role
    let mode: Mode
    let sf: CGFloat
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: BackupPageMetrics.radius * sf, style: .continuous)
        Button(action: action) {
            Text(title)
                .backupPageType(.button, sf: sf)
                .foregroundColor(mode == .off ? BackupPageColor.buttonOffText : QStageTheme.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(mode == .busy ? 0 : 1)
                .padding(.horizontal, BackupPageMetrics.buttonSide * sf)
                .padding(.vertical, BackupPageMetrics.buttonVertical * sf)
                .frame(maxWidth: .infinity, minHeight: max(BackupPageMetrics.minTouch, BackupPageMetrics.buttonHeight * sf))
                .background(shape.fill(fill))
                .overlay {
                    if role == .quiet {
                        shape.strokeBorder(BackupPageColor.rule, lineWidth: BackupPageMetrics.hairline * sf)
                    }
                }
                .overlay {
                    if mode == .busy { BackupPageSpinner(sf: sf) }
                }
                .contentShape(shape)
                // Al tocco non sfuma: `BackupPagePressStyle`.
                .animation(nil, value: mode)
                .backupPageTogether()
        }
        .buttonStyle(BackupPagePressStyle())
        // Spento o al lavoro la voce dice il nome e che e' spento.
        .disabled(mode != .on)
        .accessibilityLabel(Text(verbatim: title))
    }

    private var fill: Color {
        switch role {
        case .primary: return mode == .off ? BackupPageColor.buttonOff : QStageTheme.blue
        case .quiet: return QStageTheme.surface
        }
    }
}

private extension View {
    /// Il tasto e il suo anello si muovono insieme.
    ///
    /// A483 (02/01/2027; mandato A483, seguito 1, par. 1 e 2) — toccando «Export» a tastiera aperta l'anello era gia' in fondo,
    /// fuori dal tasto, mentre il tasto scendeva. Misurato sul simulatore, iOS 26.2: l'anello si vede per la prima volta quando
    /// il tasto sta gia' partendo, e sta subito al posto d'arrivo; se si era visto prima, scende con lui. Con `geometryGroup()`
    /// resta al centro: «the group ensures that they stay locked together»
    /// (https://developer.apple.com/documentation/swiftui/view/geometrygroup(), iOS 17).
    /// Su iOS 16 non c'e': li' l'anello si vede ancora fuori dal tasto per un attimo, solo a tastiera aperta.
    @ViewBuilder
    func backupPageTogether() -> some View {
        if #available(iOS 17.0, *) {
            geometryGroup()
        } else {
            self
        }
    }
}

/// L'anello del tasto al lavoro (.bs): un quarto bianco, un giro al secondo. L'angolo viene dall'ora, cosi' nessun'altra
/// animazione del foglio lo ferma o lo sposta (https://developer.apple.com/documentation/swiftui/timelineview, iOS 15).
private struct BackupPageSpinner: View {
    let sf: CGFloat

    var body: some View {
        let stroke = BackupPageMetrics.spinnerStroke * sf
        TimelineView(.animation) { context in
            let turn = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1)
            ZStack {
                Circle()
                    .strokeBorder(BackupPageColor.spinnerRing, lineWidth: stroke)
                Circle()
                    .trim(from: 0, to: 0.25)
                    .stroke(Color.white, lineWidth: stroke)
                    .padding(stroke / 2)
                    // Da in alto a sinistra a in alto a destra, come `border-top-color`.
                    .rotationEffect(.degrees(360 * turn - 135))
            }
        }
        .frame(width: BackupPageMetrics.spinnerSize * sf, height: BackupPageMetrics.spinnerSize * sf)
        .accessibilityHidden(true)
    }
}

/// Il tasto col suo posto: 14 sopra, e sotto quanto dice `BackupSheetRules.buttonFromScreenBottom`. La fascia dietro e' il fondo
/// del foglio: il contenuto (`BackupFirstPageScroll`) finisce dove lei comincia. Con la tastiera (A478, par. 2.3) sta 8 sopra il
/// suo bordo, con 8 sopra il tasto.
struct BackupPageFooter: View {
    let title: String
    let role: BackupPageButton.Role
    let mode: BackupPageButton.Mode
    /// Il fondo sicuro del telefono, in punti.
    let safeBottom: CGFloat
    let isLow: Bool
    /// Quanto e' alta la tastiera dal fondo del foglio, in punti (`BackupSheetSpace`); 0: non c'e'. Lo spazio che questo pezzo
    /// riceve finisce gia' sul suo bordo.
    var keyboard: CGFloat = 0
    let sf: CGFloat
    let action: () -> Void

    var body: some View {
        let fromScreen = CGFloat(BackupSheetRules.buttonFromScreenBottom(sf: Double(sf), safeBottom: Double(safeBottom),
                                                                         isLow: isLow, keyboard: Double(keyboard)))
        let above = keyboard > 0 ? BackupPageMetrics.aboveButtonOnKeyboard : BackupPageMetrics.aboveButton
        BackupPageButton(title: title, role: role, mode: mode, sf: sf, action: action)
            .padding(.horizontal, BackupPageMetrics.side * sf)
            .padding(.top, above * sf)
            .padding(.bottom, fromScreen - max(safeBottom, keyboard))
    }
}

// MARK: - Lo scorrimento della prima pagina

/// Il contenuto sopra il tasto. In cima alla fascia del tasto un filo, solo quando il contenuto continua sotto
/// (`ListContinuesBelow.continuesBelow`). Il modo di misurare i due fondi e' quello di `BackupPageScroll`.
/// ⚠️ CORRETTO A479 (31/12/2026) — prima: «`ImportSheetScroll`».
struct BackupFirstPageScroll<Content: View>: View {
    let sf: CGFloat
    private let content: Content

    init(sf: CGFloat, @ViewBuilder content: () -> Content) {
        self.sf = sf
        self.content = content()
    }

    var body: some View {
        ScrollView(.vertical) {
            content
                .frame(maxWidth: .infinity)
                .background {
                    GeometryReader { geo in
                        Color.clear.preference(key: BackupFirstPageBottomKey.self, value: Self.bottom(geo))
                    }
                }
        }
        .overlayPreferenceValue(BackupFirstPageBottomKey.self) { contentBottom in
            GeometryReader { geo in
                if ListContinuesBelow.continuesBelow(contentBottom: Double(contentBottom),
                                                     viewportBottom: Double(Self.bottom(geo))) {
                    let height = BackupPageMetrics.hairline * sf
                    Rectangle()
                        .fill(BackupPageColor.rule)
                        .frame(height: height)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        // Nella fascia, non sull'ultimo punto del contenuto.
                        .offset(y: height)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Il fondo di una vista nello spazio dello schermo: come `QLiveShowsView.globalFrame`, coi due rami per lo stesso motivo.
    private static func bottom(_ geo: GeometryProxy) -> CGFloat {
        if #available(iOS 17.0, *) {
            let space: GlobalCoordinateSpace = .global
            return geo.frame(in: space).maxY
        } else {
            return geo.frame(in: .global).maxY
        }
    }
}

extension View {
    /// Il velo sul contenuto di una prima pagina, dentro lo scorrimento: «al lavoro» prende lui i tocchi, e sotto non arriva
    /// niente. Non si vede e per la voce non c'e'; lo scorrere resta.
    ///
    /// A482 (01/01/2027; mandato A482, par. 3 e 4) — il contenuto non cambia, cambia solo il velo. Quando `.allowsHitTesting`
    /// cambiava sul contenuto SwiftUI metteva una vista in piu' fra le levette, che sono di UIKit, e chi le contiene; se nello
    /// stesso aggiornamento la tastiera si chiudeva, le levette ripartivano da 220-315 punti piu' in basso e risalivano in
    /// 0,3 s. Misurato sul simulatore, iOS 26.2: quel cambio da solo basta, e senza di lui restano ferme.
    func backupPageVeil(isOn: Bool) -> some View {
        overlay {
            Color.clear
                .contentShape(Rectangle())
                .allowsHitTesting(isOn)
                .accessibilityHidden(true)
        }
    }
}

/// Senza misura: −∞, che `ListContinuesBelow` legge come «non continua».
private struct BackupFirstPageBottomKey: PreferenceKey {
    static let defaultValue: CGFloat = -.infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - Lo scorrimento con la sfumatura (.fade)

/// Il contenuto che scorre, e in fondo la sfumatura verso il fondo del foglio quando continua sotto: alta 40 al piu', si
/// accorcia con quello che manca e a fine corsa non c'e' (`ListContinuesBelow.fadeHeight`). Il modo di misurare i due fondi e'
/// quello di QLiveShowsView (A467), dove stanno le fonti.
struct BackupPageScroll<Content: View>: View {
    let sf: CGFloat
    private let content: Content

    init(sf: CGFloat, @ViewBuilder content: () -> Content) {
        self.sf = sf
        self.content = content()
    }

    var body: some View {
        ScrollView(.vertical) {
            content
                .frame(maxWidth: .infinity)
                .background {
                    GeometryReader { geo in
                        Color.clear.preference(key: BackupPageScrollBottomKey.self, value: Self.bottom(geo))
                    }
                }
        }
        .overlayPreferenceValue(BackupPageScrollBottomKey.self) { contentBottom in
            GeometryReader { geo in
                let height = ListContinuesBelow.fadeHeight(
                    contentBottom: Double(contentBottom), viewportBottom: Double(Self.bottom(geo)),
                    maxHeight: Double(BackupPageMetrics.fadeHeight * sf)) ?? 0
                LinearGradient(colors: [QStageTheme.bg.opacity(0), QStageTheme.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: CGFloat(height))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            // Fino al fondo del foglio: li' sotto il contenuto si vede ancora, anche se a fine corsa sta tutto sopra il fondo
            // sicuro (https://developer.apple.com/documentation/swiftui/view/ignoressafearea(_:edges:), iOS 14).
            .ignoresSafeArea(.container, edges: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Il fondo di una vista nello spazio dello schermo: come `QLiveShowsView.globalFrame`, coi due rami per lo stesso motivo.
    private static func bottom(_ geo: GeometryProxy) -> CGFloat {
        if #available(iOS 17.0, *) {
            let space: GlobalCoordinateSpace = .global
            return geo.frame(in: space).maxY
        } else {
            return geo.frame(in: .global).maxY
        }
    }
}

/// Senza misura: −∞, che `ListContinuesBelow` legge come «nessuna sfumatura».
private struct BackupPageScrollBottomKey: PreferenceKey {
    static let defaultValue: CGFloat = -.infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - I simboli

/// Un simbolo di sistema dentro il campo del disegno: nei disegni di CD il segno non arriva ai bordi del suo campo (22 × 22: la
/// spunta e «=» sono larghi 14 piu' il tratto, il divieto 18 piu' il tratto), un simbolo di iOS ridimensionato si'.
struct BackupPageSymbol: View {
    let systemName: String
    /// Il lato del campo.
    let size: CGFloat
    let color: Color
    let sf: CGFloat

    private var share: CGFloat {
        switch systemName {
        case "checkmark", "equal": return 0.72
        default: return 0.9
        }
    }

    var body: some View {
        Image(systemName: systemName)
            .resizable()
            .scaledToFit()
            .frame(width: size * share * sf, height: size * share * sf)
            .foregroundColor(color)
            .frame(width: size * sf, height: size * sf)
            .accessibilityHidden(true)
    }
}

// MARK: - Le schede di avviso (.bn2)

struct BackupPageNotice: View {
    enum Tone {
        /// Il rifiuto e l'errore: rossa.
        case refused
        /// «Not saved yet…»: ambra.
        case attention
    }

    let text: String
    let tone: Tone
    let sf: CGFloat

    var body: some View {
        let icon = tone == .refused ? AlertCardIcon.refused : AlertCardIcon.attention
        let base = tone == .refused ? QStageTheme.stop : QStageTheme.amber
        let color = Color(hex: icon.colorHex)
        let shape = RoundedRectangle(cornerRadius: BackupPageMetrics.radius * sf, style: .continuous)
        HStack(alignment: .top, spacing: BackupPageMetrics.noticeGap * sf) {
            BackupPageSymbol(systemName: icon.systemName, size: BackupPageMetrics.noticeIcon, color: color, sf: sf)
                .padding(.top, BackupPageMetrics.noticeIconDrop * sf)
            Text(verbatim: text)
                .backupPageType(.data, sf: sf)
                .foregroundColor(color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding((BackupPageMetrics.noticePadding + BackupPageMetrics.hairline) * sf)
        .background(shape.fill(base.opacity(BackupPageMetrics.noticeFillOpacity)))
        .overlay(shape.strokeBorder(base.opacity(BackupPageMetrics.noticeStrokeOpacity),
                                    lineWidth: BackupPageMetrics.hairline * sf))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: text))
        .padding(.horizontal, BackupPageMetrics.side * sf)
    }
}

// MARK: - La (i) (.ii, .pop)

/// Il cerchio con la «i»: cresce col testo di sistema. Si tocca 44 × 44, senza cambiare il disegno; dice alla pagina dov'e'
/// (`BackupInfoAnchorKey`), per il riquadro.
struct BackupInfoButton: View {
    let sf: CGFloat
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    init(sf: CGFloat, action: @escaping () -> Void) {
        self.sf = sf
        self.action = action
    }

    var body: some View {
        let size = BackupPageMetrics.infoSize * sf * textScale
        let extraTouch = max(0, (BackupPageMetrics.minTouch - size) / 2)
        Button(action: action) {
            BackupInfoMark(size: size)
                .anchorPreference(key: BackupInfoAnchorKey.self, value: .bounds) { $0 }
                .padding(extraTouch)
                .contentShape(Rectangle())
        }
        .buttonStyle(BackupPagePressStyle())
        .padding(-extraTouch)
        .accessibilityLabel(Text(verbatim: BackupPageText.spokenSettingsInfo))
    }
}

/// Il disegno del foglio, in un campo 22 × 22: il cerchio di raggio 9,6, l'asta da 10,2 a 15,4, il punto a 6,6.
private struct BackupInfoMark: View {
    let size: CGFloat

    var body: some View {
        let unit = size / 22
        ZStack {
            Circle()
                .stroke(QStageTheme.blueTint, lineWidth: BackupPageMetrics.infoStroke * unit)
                .frame(width: 19.2 * unit, height: 19.2 * unit)
            Capsule()
                .fill(QStageTheme.blueTint)
                .frame(width: 2.2 * unit, height: 7.4 * unit)
                .offset(y: 1.8 * unit)
            Circle()
                .fill(QStageTheme.blueTint)
                .frame(width: 2.7 * unit, height: 2.7 * unit)
                .offset(y: -4.4 * unit)
        }
        .frame(width: size, height: size)
    }
}

/// Dove sta la (i): una sola in un foglio.
struct BackupInfoAnchorKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

extension View {
    /// Il riquadro della (i) sopra tutta la pagina, barra compresa. Un tocco in qualunque punto lo chiude e non arriva a quello
    /// che c'e' sotto.
    func backupInfoBubble(_ text: String, isShown: Bool, sf: CGFloat, onClose: @escaping () -> Void) -> some View {
        overlayPreferenceValue(BackupInfoAnchorKey.self) { anchor in
            GeometryReader { geo in
                if isShown, let anchor {
                    BackupInfoBubble(text: text, info: geo[anchor], sf: sf, onClose: onClose)
                }
            }
        }
    }
}

private struct BackupInfoBubble: View {
    let text: String
    /// La (i), nelle coordinate della pagina.
    let info: CGRect
    let sf: CGFloat
    let onClose: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: BackupPageMetrics.radius * sf, style: .continuous)
        ZStack {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            BackupInfoBubbleLayout(info: info, barBottom: BackupPageBar.bottom(sf), gap: BackupPageMetrics.bubbleGap * sf,
                                   side: BackupPageMetrics.side * sf) {
                Text(verbatim: text)
                    .backupPageType(.data, sf: sf)
                    .foregroundColor(QStageTheme.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding((BackupPageMetrics.bubblePadding + BackupPageMetrics.hairline) * sf)
                    .background(
                        shape.fill(BackupPageColor.bubble)
                            // `0 8px 28px`: raggio 14, come il foglio «Sort shows» e la scheda degli avvisi fanno 20 dei loro 40.
                            .shadow(color: .black.opacity(BackupPageMetrics.bubbleShadowOpacity),
                                    radius: BackupPageMetrics.bubbleShadowBlur / 2 * sf, x: 0,
                                    y: BackupPageMetrics.bubbleShadowY * sf)
                    )
                    .overlay(shape.strokeBorder(BackupPageColor.rule, lineWidth: BackupPageMetrics.hairline * sf))
                    .contentShape(shape)
                    .onTapGesture(perform: onClose)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: text))
                    .accessibilityAction(.default, onClose)
            }
        }
        // Per la voce c'e' solo il riquadro finche' e' aperto; il gesto di uscita lo chiude
        // (https://developer.apple.com/documentation/swiftui/accessibilityactionkind/escape, iOS 13).
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onClose)
        .onAppear {
            // https://developer.apple.com/documentation/uikit/uiaccessibility/notification/screenchanged
            UIAccessibility.post(notification: .screenChanged, argument: nil)
        }
    }
}

/// Largo fra i margini di lato; sopra o sotto la (i) lo dice `BackupSheetRules.opensAboveInfo`.
private struct BackupInfoBubbleLayout: Layout {
    let info: CGRect
    let barBottom: CGFloat
    let gap: CGFloat
    let side: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let bubble = subviews.first else { return }
        let width = max(0, bounds.width - 2 * side)
        let height = bubble.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        let isAbove = BackupSheetRules.opensAboveInfo(barBottom: Double(barBottom), infoTop: Double(info.minY),
                                                      bubbleHeight: Double(height), gap: Double(gap))
        let top = isAbove ? info.minY - gap - height : info.maxY + gap
        bubble.place(at: CGPoint(x: bounds.minX + side, y: bounds.minY + top), anchor: .topLeading,
                     proposal: ProposedViewSize(width: width, height: height))
    }
}

// MARK: - L'attesa

/// La rotella e «Loading library…», al centro dello spazio che chi monta le da', dopo mezzo secondo. Se il pezzo sparisce prima non succede niente: SwiftUI annulla `task` quando la vista se ne va
/// (https://developer.apple.com/documentation/swiftui/view/task(name:priority:file:line:_:), iOS 15) e `Task.sleep` annullato
/// lancia un errore (https://developer.apple.com/documentation/swift/task/sleep(for:tolerance:clock:), iOS 16).
/// ⚠️ CORRETTO A479 (31/12/2026) — prima: «e' `BackupSheetWaiting` con la scritta di questi fogli».
struct BackupPageWaiting: View {
    let sf: CGFloat

    @State private var isShown = false

    init(sf: CGFloat) {
        self.sf = sf
    }

    var body: some View {
        ZStack {
            Color.clear
            if isShown {
                BackupPageWaitingLayout(gap: BackupPageMetrics.waitingGap * sf, side: BackupPageMetrics.side * sf) {
                    BackupPageLargeSpinner()
                    Text(CatalogText.loadingLibrary)
                        .backupPageType(.data, sf: sf)
                        .foregroundColor(BackupPageColor.grey)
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
                try await Task.sleep(for: BackupPageMetrics.waitingDelay)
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
private struct BackupPageWaitingLayout: Layout {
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

/// `UIActivityIndicatorView.Style.large`
/// (https://developer.apple.com/documentation/uikit/uiactivityindicatorview/style-swift.enum/large, iOS 13).
/// ⚠️ CORRETTO A479 (31/12/2026) — prima: «come in `BackupSheetWaiting`».
private struct BackupPageLargeSpinner: UIViewRepresentable {
    func makeUIView(context: Context) -> UIActivityIndicatorView {
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(BackupPageColor.grey)
        spinner.startAnimating()
        return spinner
    }

    func updateUIView(_ uiView: UIActivityIndicatorView, context: Context) {}

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIActivityIndicatorView, context: Context) -> CGSize? {
        uiView.intrinsicContentSize
    }
}
