import SwiftUI

// === A478 · FASE 1, MANDATO 6, PARTE C, PEZZO E3 (31/12/2026) — IL NOME DEL BACKUP, IN «EXPORT BACKUP» ===
// Mandato A478, par. 2.2, 2.3 e 5.8; CD025 _7 §0, 3.5; CD020 §2, §6 e §8. Che cosa si tiene di quello che si scrive lo dice
// `BackupName.typed` (Models); i testi in `BackupPageText`; grandezze, colori e margini comuni in BackupPageKit.swift. Quando la
// tastiera si chiude lo decide chi monta, salvo «done» e il tocco fuori dal campo (`backupNameTapAway`, in fondo).
// ⚠️ CORRETTO A481 (01/01/2027) — prima: «salvo «done»».

enum BackupNameFieldMetrics {
    static let belowBar: CGFloat = 12             // sotto la barra; lo mette chi monta
    static let belowNotice: CGFloat = 16          // sotto la scheda rossa; lo mette chi monta
    static let side: CGFloat = 14                 // dentro il bordo
    static let vertical: CGFloat = 15             // dentro il bordo: 1 + 15 + 23 + 15 + 1 = 55
    static let clearGap: CGFloat = 8              // fra il nome e la ×
    static let clearSize: CGFloat = 22            // il cerchio: non cresce col testo
    static let clearFillOpacity: Double = 0.30
    static let clearMark: CGFloat = 10            // la × nel cerchio, disegnata su 9
    static let clearStroke: CGFloat = 1.6         // su 9
}

struct BackupNameField: View {
    /// Il nome che la regola ha tenuto.
    @Binding var name: String
    /// Il foglio e' «al lavoro»: il nome non cambia, nemmeno da VoiceOver, e il campo non sbiadisce.
    /// ⚠️ CORRETTO A481 — prima: «L'export gira».
    let isLocked: Bool
    let focus: FocusState<Bool>.Binding
    let sf: CGFloat
    /// Quello che c'e' nel campo. Per il tempo di un tocco puo' avere un carattere di troppo: `onChange` rimette quello tenuto,
    /// e il campo si ridisegna perche' questo valore e' cambiato davvero.
    @State private var draft: String

    init(name: Binding<String>, isLocked: Bool, focus: FocusState<Bool>.Binding, sf: CGFloat) {
        _name = name
        self.isLocked = isLocked
        self.focus = focus
        self.sf = sf
        _draft = State(initialValue: name.wrappedValue)
    }

    var body: some View {
        let edge = BackupPageMetrics.hairline * sf
        let shape = RoundedRectangle(cornerRadius: BackupPageMetrics.radius * sf, style: .continuous)
        HStack(spacing: BackupNameFieldMetrics.clearGap * sf) {
            text
            if !draft.isEmpty {
                BackupNameClearButton(sf: sf) {
                    // Il cursore resta dov'e': qui la tastiera non si apre e non si chiude.
                    if !isLocked { draft = "" }
                }
            }
        }
        .padding(.horizontal, BackupNameFieldMetrics.side * sf + edge)
        .padding(.vertical, BackupNameFieldMetrics.vertical * sf + edge)
        .background {
            // Un tocco in qualunque punto del campo comincia a scrivere.
            shape.fill(QStageTheme.surface)
                .contentShape(Rectangle())
                .onTapGesture { if !isLocked { focus.wrappedValue = true } }
                .accessibilityHidden(true)
        }
        .overlay {
            shape.strokeBorder(BackupPageColor.edge, lineWidth: edge)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .anchorPreference(key: BackupNameBoundsKey.self, value: .bounds) { $0 }
        .padding(.horizontal, BackupPageMetrics.side * sf)
        .onChange(of: draft) { written in
            let kept = isLocked ? name : BackupName.typed(written, after: name)
            if kept != name { name = kept }
            // Riletto: se intanto l'export e' partito, chi monta non ha preso niente.
            let held = name
            if held != written { draft = held }
        }
        .onChange(of: focus.wrappedValue) { isFocused in
            if isFocused && isLocked { focus.wrappedValue = false }
        }
    }

    /// L'altezza la da' la scritta del campo vuoto, che va a capo se non ci sta, o una riga di nome; il campo vero ci sta sopra,
    /// cosi' il cursore e' sulla prima riga.
    /// Uno `ZStack` e non un `Group` (A480, 01/01/2027): «The modifier applies to all members of the group — and not to the group
    /// itself» (https://developer.apple.com/documentation/swiftui/group, iOS 13). Col `Group` il campo era sopra ognuno dei due
    /// rami: da vuoto a pieno, e da pieno a vuoto, se ne faceva uno nuovo e la tastiera si chiudeva.
    private var text: some View {
        ZStack(alignment: .topLeading) {
            if draft.isEmpty {
                Text(BackupPageText.backupNameHint)
                    .backupPageType(.data, sf: sf)
                    .foregroundColor(BackupPageColor.grey)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(verbatim: " ")
                    .backupPageType(.choice, sf: sf)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .overlay(alignment: .topLeading) {
            TextField("", text: $draft)
                .backupPageType(.choice, sf: sf)
                .foregroundColor(QStageTheme.text)
                .tint(QStageTheme.blue)
                // https://developer.apple.com/documentation/swiftui/view/textinputautocapitalization(_:), iOS 15
                .textInputAutocapitalization(.sentences)
                // https://developer.apple.com/documentation/swiftui/view/autocorrectiondisabled(_:), iOS 13
                .autocorrectionDisabled()
                // https://developer.apple.com/documentation/swiftui/submitlabel/done, iOS 15
                .submitLabel(.done)
                .focused(focus)
                .onSubmit { focus.wrappedValue = false }
                .accessibilityLabel(Text(verbatim: BackupPageText.spokenBackupName))
        }
    }
}

// MARK: - La ×

/// Si tocca 44 × 44 senza cambiare il disegno, come la (i).
private struct BackupNameClearButton: View {
    let sf: CGFloat
    let action: () -> Void

    var body: some View {
        let size = BackupNameFieldMetrics.clearSize * sf
        let mark = BackupNameFieldMetrics.clearMark * sf
        let extraTouch = max(0, (BackupPageMetrics.minTouch - size) / 2)
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(BackupNameFieldMetrics.clearFillOpacity))
                BackupNameClearShape()
                    .stroke(QStageTheme.bg, style: StrokeStyle(lineWidth: BackupNameFieldMetrics.clearStroke * mark / 9,
                                                               lineCap: .round))
                    .frame(width: mark, height: mark)
            }
            .frame(width: size, height: size)
            .padding(extraTouch)
            .contentShape(Rectangle())
        }
        .buttonStyle(BackupPagePressStyle())
        .padding(-extraTouch)
        .accessibilityLabel(Text(verbatim: BackupPageText.spokenClearName))
    }
}

/// Da 1 a 8 in un campo 9 × 9: le punte tonde restano dentro.
private struct BackupNameClearShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 9
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * scale, y: rect.minY + y * scale)
        }
        var path = Path()
        path.move(to: point(1, 1))
        path.addLine(to: point(8, 8))
        path.move(to: point(8, 1))
        path.addLine(to: point(1, 8))
        return path
    }
}

// MARK: - Il tocco fuori dal campo

/// Dov'e' il riquadro del campo: uno solo in un foglio.
private struct BackupNameBoundsKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

extension View {
    /// Sulla pagina che contiene il campo: un tocco in un punto che non fa niente toglie il cursore, e la tastiera si chiude
    /// (mandato A481, par. 2).
    func backupNameTapAway(focus: FocusState<Bool>.Binding) -> some View {
        modifier(BackupNameTapAway(focus: focus))
    }
}

/// Il gesto sta sulla pagina, che contiene i tasti, e non sopra di loro: «a lower precedence than gestures defined by the view»
/// (https://developer.apple.com/documentation/swiftui/view/gesture(_:including:), iOS 13), cosi' un tasto fa il suo e il gesto
/// non parte. Il campo vero e' di UIKit, e li' il gesto puo' partire lo stesso: un tocco dentro il suo riquadro non conta.
private struct BackupNameTapAway: ViewModifier {
    let focus: FocusState<Bool>.Binding
    /// https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityvoiceoverenabled, iOS 15
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverOn
    /// Il riquadro del campo, nelle coordinate della pagina.
    @State private var field: CGRect? = nil

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .backgroundPreferenceValue(BackupNameBoundsKey.self) { anchor in
                GeometryReader { geo in
                    let found = anchor.map { geo[$0] }
                    Color.clear
                        .onAppear { field = found }
                        .onChange(of: found) { field = $0 }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            // https://developer.apple.com/documentation/swiftui/spatialtapgesture, iOS 16. Con VoiceOver il gesto non c'e':
            // `.subviews`, «Enable all gestures in the subview hierarchy but disable the added gesture»
            // (https://developer.apple.com/documentation/swiftui/gesturemask/subviews, iOS 13).
            .gesture(SpatialTapGesture().onEnded { tap in
                if field?.contains(tap.location) != true { focus.wrappedValue = false }
            }, including: isVoiceOverOn ? .subviews : .all)
    }
}
