import SwiftUI

/// Q-Stage › Songs › Editor Canzone (F2.5, prima fetta).
/// Edita una COPIA (draft); commit unico su SAVE via updateSong (un solo punto di salvataggio).
/// Modello INVARIATO — nessun campo nuovo.
struct SongEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = QBeatsStore.shared
    @State private var draft: Song
    @State private var editMode: EditMode = .inactive
    @State private var pushNewSection = false

    init(song: Song) {
        _draft = State(initialValue: song)
    }

    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            ZStack {
                QStageTheme.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    QStageNavBar(backTitle: "SONGS",
                                 onBack: { dismiss() },
                                 crumb: "EDIT SONG",
                                 trailingTitle: "SAVE",
                                 trailingAction: save,
                                 sf: sf)
                    // A445 (29/11/2026; mandato A445, par. 2.5; CD006 _3, 3.3; il foglio, E1) — con la bozza fuori
                    // dall'ammissibile, la testata «Unavailable»; segue la bozza e sparisce appena la bozza e' ammessa. Il
                    // SAVE resta com'e': una canzone ancora fuori misura si salva e resta non disponibile.
                    if let first = SectionAdmissibility.summary(of: draft)?.first {
                        UnavailableBanner(detail: AdmissibilityText.editorDetail(first), sf: sf)
                    }
                    List {
                        Section {
                            TextField("Song name", text: $draft.name)
                                .font(.custom("JetBrainsMono-SemiBold", size: 17 * sf))
                                .foregroundColor(QStageTheme.text)
                            Picker(selection: $draft.countIn) {
                                Text("Off").tag(0)
                                Text("1 bar").tag(1)
                                Text("2 bars").tag(2)
                            } label: {
                                Text("Count-in").font(.jbMono(.medium, size: 15 * sf))
                            }
                            .pickerStyle(.segmented)
                        }
                        .listRowBackground(QStageTheme.surface)

                        Section {
                            ForEach($draft.sections) { $section in
                                NavigationLink {
                                    SectionEditorView(section: $section)
                                } label: {
                                    SectionRow(section: section, sf: sf)
                                }
                                .listRowBackground(QStageTheme.surface)
                            }
                            .onDelete { draft.sections.remove(atOffsets: $0) }
                            .onMove { draft.sections.move(fromOffsets: $0, toOffset: $1) }

                            Button {
                                draft.sections.append(SongSection.makeDefault())
                                pushNewSection = true   // auto-enter: apri subito l'editor della nuova sezione
                            } label: {
                                Label("Add Section", systemImage: "plus.circle")
                                    .font(.jbMono(.medium, size: 15 * sf))
                                    .foregroundColor(QStageTheme.accent)
                            }
                            .listRowBackground(QStageTheme.surface)
                        } header: {
                            HStack {
                                Text("Sections").font(.jbMono(.medium, size: 10 * sf)).textCase(.uppercase).foregroundColor(QStageTheme.text2)
                                Spacer()
                                if !draft.sections.isEmpty {
                                    Button(editMode == .active ? "Done" : "Reorder") {
                                        withAnimation { editMode = editMode == .active ? .inactive : .active }
                                    }
                                    .font(.custom("JetBrainsMono-Medium", size: 12 * sf))
                                    .foregroundColor(QStageTheme.accent)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, $editMode)
                    // auto-enter: dopo "Add Section" entra nell'editor della sezione appena creata.
                    // NB binding PER-INDICE (.last): sicuro QUI perché l'append precede immediatamente
                    // pushNewSection=true, quindi .last è sempre la nuova sezione. Se l'editor evolve
                    // (append multipli / riordino concorrente / delete durante il push) va spostato a
                    // binding per-ID. (debito annotato — referee 29/06)
                    .navigationDestination(isPresented: $pushNewSection) {
                        if let last = draft.sections.indices.last {
                            SectionEditorView(section: $draft.sections[last])
                        }
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // A446 (143 A, CD007 _2 §2.6; mandato A446, par. 2.5) — negli editor la barra in basso Songs · Shows · Media non
        // c'e'; torna nelle liste. Lo stesso modificatore della barra in alto, sulla barra delle schede (`toolbar(_:for:)`,
        // iOS 16.0+: la visibilita' sale al contenitore piu' vicino che disegna quella barra, qui il `TabView` di
        // `QStageRootView`; https://developer.apple.com/documentation/swiftui/view/toolbar(_:for:)).
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
    }

    private func save() {
        Task { @MainActor in
            // A443 (28/11/2026, par. 2.10) — l'editor si chiude solo se il negozio non ha rifiutato la modifica;
            // rifiutata (la libreria non e' caricata, o la canzone non c'e' piu') resta aperto con la bozza, e
            // l'avviso lo dice.
            let response = await store.updateSong(draft)
            if !response.isRejected {
                dismiss()
            }
        }
    }
}

private struct SectionRow: View {
    let section: SongSection
    let sf: CGFloat
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3 * sf) {
                Text(section.name.isEmpty ? "Untitled" : section.name)
                    .font(.custom("JetBrainsMono-SemiBold", size: 15 * sf))
                    .foregroundColor(QStageTheme.text)
                Text(meta)
                    .font(.custom("JetBrainsMono-Medium", size: 11 * sf))
                    .foregroundColor(QStageTheme.text3)
            }
            Spacer()
        }
        .padding(.vertical, 4 * sf)
    }
    // A445 (par. 2.5, 2.7) — il tempo: per un valore ammesso come prima (`Int(section.bpm)`, troncato), con `ScreenNumber`;
    // per un tempo fuori dall'ammissibile il valore della violazione (non sembra mai ammesso: 500,4 → «500.4», 1e19 →
    // «1e+19»), senza conversioni a intero (`SectionEditorView.bpmText`). Le ripetizioni: «∞» per il loop (-1), come
    // prima; un altro valore sotto zero, fuori dall'ammissibile (-2), da A445 si scrive «×-2» (prima «∞»).
    // ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.1 e 2.6; seguito 1 del referee, par. 3.3). Qui sopra «per un
    // valore ammesso come prima (`Int(section.bpm)`, troncato)» e «1e19 → «1e+19»» non valgono piu': un tempo ammesso si
    // scrive al decimo (499,5 → «499.5 BPM»), e un campo «not valid» col nome del campo e «not valid» («BPM not valid»,
    // «Meter not valid», «Repeat not valid»). La riga sta in Models, `SectionEditorSteps.sectionRowLine` (per il banco).
    private var meta: String {
        SectionEditorSteps.sectionRowLine(section)
    }
}

/// A445 (CD006 _3, 3.3; il foglio, E1, `.q-banner`) — la testata ambra dell'editor della canzone: ambra al 12% con bordo al
/// 32%, raggio 13, margini 6/16/12, dentro 12/14; titolo col triangolo, JetBrains Mono 700 14 ambra; riga JetBrains Mono 12
/// bianco .86; dettaglio JetBrains Mono 12 ambra. Tutto in JetBrains Mono (Design System §4.1).
private struct UnavailableBanner: View {
    let detail: String
    let sf: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 4 * sf) {
            HStack(spacing: 7 * sf) {
                Image(systemName: "exclamationmark.triangle")
                Text(AdmissibilityText.unavailable)
            }
            .font(.jbMono(.bold, size: 14 * sf))
            .foregroundColor(QStageTheme.amber)
            Text(AdmissibilityText.fixIt)
                .font(.jbMono(.regular, size: 12 * sf))
                .foregroundColor(Color.white.opacity(0.86))
            // A446 (CD007 _2 §2.5; mandato A446, par. 2.4) — il dettaglio va a capo solo dopo un «·».
            AdmissibilityWrappedLine(line: detail)
                .font(.jbMono(.regular, size: 12 * sf))
                .foregroundColor(QStageTheme.amber)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12 * sf)
        .padding(.horizontal, 14 * sf)
        .background(QStageTheme.amber.opacity(0.12), in: RoundedRectangle(cornerRadius: 13 * sf, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 13 * sf, style: .continuous)
                .strokeBorder(QStageTheme.amber.opacity(0.32), lineWidth: 1)
        )
        .padding(.horizontal, 16 * sf)
        .padding(.top, 6 * sf)
        .padding(.bottom, 12 * sf)
    }
}
