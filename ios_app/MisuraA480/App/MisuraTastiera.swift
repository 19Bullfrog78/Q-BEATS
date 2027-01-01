import SwiftUI

// A481 · MISURA, MAI SU MASTER. La prima pagina di «Export backup», montata come `BackupView.firstLayer`, in un foglio come nell'app.
// Con «-pezzo si» c'e' `backupNameTapAway`, nello stesso punto e nello stesso modo di BackupView; con «-pezzo no» manca solo lui.
struct MisuraTastieraRadice: View {
    @State private var aperto = true

    var body: some View {
        QStageTheme.bg
            .ignoresSafeArea()
            .sheet(isPresented: $aperto) {
                MisuraTastiera()
                    .presentationDragIndicator(.visible)
            }
            .preferredColorScheme(.dark)
    }
}

struct MisuraTastiera: View {
    private let conPezzo = UserDefaults.standard.string(forKey: "pezzo") == "si"
    @State private var nome = ""
    @State private var impostazioni = true
    @State private var audio = true
    @State private var isInfoShown = false
    @State private var conta: [String: Int] = [:]
    @State private var cadute = 0
    @State private var wholeHeight: CGFloat? = nil
    @State private var heightWithoutKeyboard: CGFloat? = nil
    @FocusState private var isNameFocused: Bool
    @AccessibilityFocusState private var titolo: Bool

    private var stato: String {
        let gesti = ["songs", "shows", "levetta", "audio", "info", "export", "cancel"]
            .map { "\($0)=\(conta[$0] ?? 0)" }.joined(separator: " ")
        return "fuoco=\(isNameFocused) cadute=\(cadute) \(gesti) impostazioni=\(impostazioni) testo=[\(nome.lowercased())]"
    }

    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            let space = BackupSheetSpace(content: Double(geo.size.height), top: Double(geo.safeAreaInsets.top),
                                         bottom: Double(geo.safeAreaInsets.bottom), whole: wholeHeight.map { Double($0) },
                                         withoutKeyboard: heightWithoutKeyboard.map { Double($0) })
            primoStrato(space: space, sf: sf)
                .backupPageTextLimit()
        }
        .background { heightProbe { wholeHeight = $0 }.ignoresSafeArea() }
        .background { heightProbe { heightWithoutKeyboard = $0 }.ignoresSafeArea(.keyboard) }
        .background { QStageTheme.bg.ignoresSafeArea() }
        // Quello che la prova legge: non si tocca.
        .overlay(alignment: .top) {
            Text(verbatim: stato)
                .font(.system(size: 4))
                .foregroundColor(.white)
                .lineLimit(1)
                .allowsHitTesting(false)
                .accessibilityIdentifier("stato")
        }
        .onChange(of: isNameFocused) { if !$0 { cadute += 1 } }
    }

    private func heightProbe(_ found: @escaping (CGFloat) -> Void) -> some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { found(geo.size.height) }
                .onChange(of: geo.size.height) { found($0) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func segna(_ gesto: String) { conta[gesto, default: 0] += 1 }

    @ViewBuilder
    private func primoStrato(space: BackupSheetSpace, sf: CGFloat) -> some View {
        if conPezzo {
            pagina(space: space, sf: sf)
                .backupNameTapAway(focus: $isNameFocused)
                .backupInfoBubble(BackupPageText.settingsInfo, isShown: isInfoShown, sf: sf) { isInfoShown = false }
        } else {
            pagina(space: space, sf: sf)
                .backupInfoBubble(BackupPageText.settingsInfo, isShown: isInfoShown, sf: sf) { isInfoShown = false }
        }
    }

    private func pagina(space: BackupSheetSpace, sf: CGFloat) -> some View {
        VStack(spacing: 0) {
            BackupPageBar(title: BackupPageText.exportBackup, left: .text("Cancel"), isLeftOn: true, showsRule: false,
                          titleFocus: $titolo, sf: sf) { segna("cancel") }
            VStack(spacing: 0) {
                BackupFirstPageScroll(sf: sf) {
                    VStack(spacing: 0) {
                        BackupNameField(name: $nome, isLocked: false, focus: $isNameFocused, sf: sf)
                            .padding(.top, BackupNameFieldMetrics.belowBar * sf)
                        BackupSummaryBox(entries: elenchi, sf: sf)
                        BackupSummaryBox(entries: levette, sf: sf)
                    }
                    .allowsHitTesting(true)
                }
                .scrollDismissesKeyboard(.immediately)
                BackupPageFooter(title: BackupPageText.export, role: .primary, mode: .on, safeBottom: CGFloat(space.safeBottom),
                                 isLow: BackupSheetRules.isLow(height: space.height, sf: Double(sf)),
                                 keyboard: CGFloat(space.keyboard), sf: sf) {
                    // doExport
                    isNameFocused = false
                    segna("export")
                }
            }
        }
    }

    private var elenchi: [BackupSummaryBox.Entry] {
        [.init(row: BackupSummaryRow(title: "Songs", detail: .named("24 songs")), side: .opens { apri("songs") }),
         .init(row: BackupSummaryRow(title: "Shows", detail: .named("22 shows")), side: .opens { apri("shows") })]
    }

    private var levette: [BackupSummaryBox.Entry] {
        [.init(row: BackupSummaryRow(title: "App settings"), side: .toggle(levetta("levetta", $impostazioni), onInfo: {
            isNameFocused = false
            isInfoShown = true
            segna("info")
        })),
         .init(row: BackupSummaryRow(title: "Audio", detail: .named("12 MB")), side: .toggle(levetta("audio", $audio), onInfo: nil))]
    }

    /// `BackupView.open`: qui la pagina non si apre, si conta.
    private func apri(_ gesto: String) {
        isNameFocused = false
        segna(gesto)
    }

    /// `BackupView.toggle`.
    private func levetta(_ gesto: String, _ valore: Binding<Bool>) -> Binding<Bool> {
        Binding(get: { valore.wrappedValue }, set: { isOn in
            isNameFocused = false
            valore.wrappedValue = isOn
            segna(gesto)
        })
    }
}
