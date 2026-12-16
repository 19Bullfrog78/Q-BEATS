import SwiftUI
import os

private let songListLogger = Logger(subsystem: "com.bullfrog.qbeats", category: "SongListView")

/// Q-Stage › Songs — catalogo canzoni (F2.4).
/// Passata grafica CD (27/06): palette BLU NOTTE, font Inter (titolo + nome brano) +
/// JetBrains Mono (tutto il resto). Misure dal mock v2 a baseline 390
/// (scaleFactor = geo.size.width / 390, pattern Vista Live · LiveView.swift:82).
///
/// FUORI SCOPE: NESSUN badge sync (IN/DA SYNC = stato di validazione setlist, non stile).
/// RINVIATO: glifo ⚙ Settings nell'header (la schermata Settings è un fronte a parte) → trailing vuoto.
/// DIPENDENZA: i font Inter-*.ttf devono stare in QBeats/Fonts/ (registrati in project.yml/Info.plist);
/// finché non ci sono, titolo/nome ripiegano sul font di sistema.
struct SongListView: View {
    let onExit: () -> Void
    @ObservedObject private var store = QBeatsStore.shared
    // A448 seguito 2 (05/12/2026; D1 del collaudo del 05/12) — la pila e' una lista di identificativi di canzoni (la
    // forma di Apple per una pila che il codice legge e cambia: `NavigationStack`, «Manage navigation state»,
    // https://developer.apple.com/documentation/swiftui/navigationstack, e `init(path:root:)`, iOS 16.0+). Un id che
    // non e' piu' nella libreria esce dalla pila solo con la regola di `Models/SongEditorStack.swift`.
    @State private var path: [UUID] = []
    @State private var editMode: EditMode = .inactive

    var body: some View {
        NavigationStack(path: $path) {
            GeometryReader { geo in
                let sf = geo.size.width / 390      // scaleFactor (pattern Vista Live)
                ZStack {
                    QStageTheme.bg.ignoresSafeArea()
                    VStack(spacing: 0) {
                        QStageNavBar(backTitle: "HOME", onBack: onExit, crumb: "Q-STAGE", sf: sf)
                        titleBlock(sf)
                        listOrEmpty(sf)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let song = store.songs.first(where: { $0.id == id }) {
                    // A454 (par. 2.2 e) — l'editor chiede alla pila se la sua canzone c'e' ancora: per riconoscere
                    // un'uscita che non e' la freccia ne' SAVE.
                    // ⚠️ CORRETTO A456 (mandato A456, par. 2.7; 145 A): SAVE non c'e' piu', resta la freccia.
                    SongEditorView(song: song, isInStack: { path.contains(id) })
                } else {
                    notFound(id)
                }
            }
        }
        // A448 seguito 2 — se la canzone aperta nell'editor non e' piu' nella libreria, si torna da soli alla lista.
        // Il valore nuovo arriva prima che sia scritto (`@Published` pubblica nel `willSet`,
        // https://developer.apple.com/documentation/combine/published): la pila si accorcia nello stesso giro in cui
        // cambiano le canzoni, e senza animazione, cosi' «Song not found» non si disegna nel passaggio.
        .onReceive(store.$songs) { songs in
            trimStack(library: songs.map(\.id), road: "libreria-cambiata")
        }
        // E il controllo si rifa' quando la pila torna sullo schermo (per esempio dalle linguette Shows o Media):
        // l'azione finisce prima del primo fotogramma (https://developer.apple.com/documentation/swiftui/view/onappear(perform:)).
        .onAppear {
            trimStack(library: store.songs.map(\.id), road: "pila-di-nuovo-sullo-schermo")
        }
    }

    /// Accorcia la pila con la regola del banco, senza animazione, e scrive una riga nel registro col primo id tolto.
    private func trimStack(library: [UUID], road: String) {
        let kept = SongEditorStack.kept(path, library: library)
        guard kept.count < path.count else { return }
        let gone = path[kept.count]
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { path = kept }
        songListLogger.notice("[Q-STAGE][EDITOR] ritorno da solo alla lista canzone:\(gone.uuidString, privacy: .public) strada:\(road, privacy: .public)")
    }

    // Titolo "Songs" (Inter ExtraBold) + sottotitolo + (Reorder) + FAB "+".
    private func titleBlock(_ sf: CGFloat) -> some View {
        HStack(alignment: .center, spacing: 10 * sf) {
            VStack(alignment: .leading, spacing: 3 * sf) {
                Text("Songs")
                    .font(.custom("Inter-ExtraBold", size: 30 * sf))
                    .tracking(-0.6 * sf)
                    .foregroundColor(QStageTheme.text)
                // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.3) — con la libreria non caricata la regola non da' testo e la
                // riga non c'e'. ⚠️ CORRETTO A464 seguito 3 — prima: «Text(catalogSubtitle)» sempre («0 songs» con L1).
                if let catalogSubtitle {
                    Text(catalogSubtitle)
                        .font(.jbMono(.medium, size: 12 * sf))
                        .tracking(0.5 * sf)
                        .foregroundColor(QStageTheme.text2)
                }
            }
            Spacer(minLength: 0)
            if !store.songs.isEmpty {
                Button(editMode == .active ? "Done" : "Reorder") {
                    withAnimation { editMode = editMode == .active ? .inactive : .active }
                }
                .font(.jbMono(.medium, size: 12 * sf))
                .foregroundColor(QStageTheme.accent)
            }
            // A464 SEGUITO 2 (16/12/2026; seguito 2, 2.5; CD006 _3, foglio C, C2, firmato il 29/11: «Niente «+» e niente
            // ricerca finche' vale L1») — con la libreria che non si legge il «+» non c'e': la canzone nuova non si
            // salverebbe (R1). Torna quando la scrittura torna «tutto» o «senza-basi».
            if !store.isLibraryNotLoaded {
                fab(sf)
            }
        }
        .padding(.horizontal, 16 * sf)
        .padding(.top, 8 * sf)
        .padding(.bottom, 12 * sf)
    }

    // A461 (mandato A461, par. 2.2; A2 di CD010) — «16 songs», non piu' «16 songs in catalog» (Models/CatalogTotalText.swift).
    // A464 SEGUITO 3 (seguito 3, 2.3) — nil con la libreria non caricata (`CatalogTotalText.songs(_:libraryNotLoaded:)`).
    // ⚠️ CORRETTO A464 seguito 3 — prima: «String», «CatalogTotalText.songs(store.songs.count)».
    private var catalogSubtitle: String? {
        CatalogTotalText.songs(store.songs.count, libraryNotLoaded: store.isLibraryNotLoaded)
    }

    // FAB "+" ambra: gradiente + glow, glifo scuro (mock CD).
    private func fab(_ sf: CGFloat) -> some View {
        Button(action: addSong) {
            Image(systemName: "plus")
                .font(.system(size: 22 * sf, weight: .semibold))
                .foregroundColor(QStageTheme.ink)
                .frame(width: 44 * sf, height: 44 * sf)
                .background(
                    LinearGradient(colors: [Color(hex: "#ffd35a"), QStageTheme.amber],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14 * sf, style: .continuous))
                .shadow(color: QStageTheme.amber.opacity(0.25), radius: 9 * sf, x: 0, y: 6 * sf)
        }
    }

    @ViewBuilder
    private func listOrEmpty(_ sf: CGFloat) -> some View {
        if store.songs.isEmpty && store.isLibraryNotLoaded {
            // A464 (mandato A464, par. 2.1, 6.2) — con la libreria non caricata «No songs yet» direbbe il falso: il blocco
            // del 6.2 (UI/QLive/QLiveEmptyStates.swift), con le due strade.
            Spacer()
            LibraryNotLoadedBlock(onRestore: { store.openRestorePicker(from: "songs") },
                                  onStartNew: { store.askNewLibrary(from: "songs") })
            Spacer()
        } else if store.songs.isEmpty {
            Spacer()
            VStack(spacing: 10 * sf) {
                Image(systemName: "music.note.list")
                    .font(.system(size: 40 * sf, weight: .light))
                    .foregroundColor(Color.white.opacity(0.18))
                Text("No songs yet")
                    .font(.custom("Inter-SemiBold", size: 17 * sf))
                    .foregroundColor(Color.white.opacity(0.70))
                Text("Tap + to create your first song.")
                    .font(.jbMono(.regular, size: 11 * sf))
                    .foregroundColor(QStageTheme.text3)
            }
            Spacer()
        } else {
            List {
                ForEach(store.songs) { song in
                    HStack(spacing: 0) {
                        // A456 (mandato A456, par. 2.1; seguito 1, 1.3) — in «Reorder» il segno rosso a sinistra della
                        // riga apre la conferma, come lo slide. Il segno di sistema lo portava `onDelete`, che non c'e'
                        // piu' (seguito 1, 1.2). Il bersaglio e' 44 x 44 punti (Human Interface Guidelines, Accessibility:
                        // iOS e iPadOS, misura di base dei controlli 44x44 pt,
                        // https://developer.apple.com/design/human-interface-guidelines/accessibility). Fuori da
                        // «Reorder» non c'e'.
                        if editMode == .active {
                            Button {
                                askDelete(song.id, road: "segno-reorder")
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: 22 * sf))
                                    .foregroundColor(QStageTheme.stop)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.borderless)
                            // A458 (mandato A458, par. 2.3; CD009 _2 §3.5, B5) — VoiceOver dice quale canzone:
                            // «Delete “Highway Star”», il titolo della conferma senza «?» (Models/CatalogDeletion.swift).
                            .accessibilityLabel(Text(CatalogDeletion.songDeleteLabel(song)))
                        }
                        Button {
                            guard editMode != .active else { return }
                            path.append(song.id)
                        } label: {
                            SongCard(song: song, sf: sf)
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 5.5 * sf, leading: 16 * sf,
                                              bottom: 5.5 * sf, trailing: 16 * sf))
                    // A456 (par. 2.1; seguito 1, 1.2) — lo slide apre la conferma e non cancella. `onDelete` si toglie:
                    // la sua azione arriva quando la riga e' gia' stata tolta dalla lista
                    // (https://developer.apple.com/documentation/swiftui/dynamicviewcontent/ondelete(perform:)). Al suo
                    // posto un solo tasto «Delete»; `allowsFullSwipe: false`: lo slide lungo non esegue il tasto da solo
                    // (https://developer.apple.com/documentation/swiftui/view/swipeactions(edge:allowsfullswipe:content:)).
                    // Il tasto non ha il ruolo `.destructive`: il rosso viene da `tint(_:)` (la stessa pagina), cosi' il
                    // tocco non tocca la riga prima della conferma.
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            askDelete(song.id, road: "slide")
                        } label: {
                            Text(CatalogText.deleteButton)
                        }
                        .tint(QStageTheme.stop)
                    }
                }
                .onMove(perform: moveSongs)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.editMode, $editMode)
        }
    }

    // A448 seguito 2 — «Song not found» resta solo come rete: in cima la barra dell'editor (`SongEditorView`), «SONGS»
    // come ritorno e «EDIT SONG» come briciola, senza SAVE. Il ritorno toglie dalla pila la canzone che non c'e' (con la
    // regola di `Models/SongEditorStack.swift`) e mostra la lista. Il testo, lo sfondo e la barra in basso come prima.
    private func notFound(_ id: UUID) -> some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            ZStack {
                QStageTheme.bg.ignoresSafeArea()
                Text("Song not found").foregroundColor(QStageTheme.text2)
                VStack(spacing: 0) {
                    QStageNavBar(backTitle: "SONGS", onBack: { leaveNotFound(id) }, crumb: "EDIT SONG", sf: sf)
                    Spacer(minLength: 0)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func leaveNotFound(_ id: UUID) {
        songListLogger.notice("[Q-STAGE][EDITOR] ritorno da Song not found canzone:\(id.uuidString, privacy: .public)")
        path = SongEditorStack.kept(path, library: store.songs.map(\.id))
    }

    // MARK: - Actions (CRUD async via store; continuazione su main per path/UI)

    private func addSong() {
        let new = Song.makeDefault()
        Task { @MainActor in
            // A443 (28/11/2026, par. 2.10) — l'editor si apre solo se il negozio non ha rifiutato la canzone
            // (rifiutata: la libreria non e' caricata, e l'avviso lo dice).
            let response = await store.addSong(new)
            if !response.isRejected {
                path.append(new.id)
            }
        }
    }

    /// A456 (par. 2.1, 2.4) — lo slide o il segno rosso: il negozio decide la scheda (il rifiuto che si sa prima, oppure
    /// la conferma); la cancellazione arriva solo dal tasto «Delete» della conferma.
    private func askDelete(_ id: UUID, road: String) {
        Task { @MainActor in
            await store.askDeleteSong(id, road: road)
        }
    }

    private func moveSongs(_ source: IndexSet, _ destination: Int) {
        Task { @MainActor in
            await store.moveSongs(from: source, to: destination)
        }
    }
}

// Card brano (mock CD): superficie #141832, bordo --line, radius 16.
// Nome = Inter SemiBold; meta = JetBrains Mono. NESSUN badge sync.
private struct SongCard: View {
    let song: Song
    let sf: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4 * sf) {
                // A458 (par. 2.5) — il nome di ripiego dalla costante di Models, anche per un nome di soli spazi.
                Text(CatalogDeletion.songName(song))
                    .font(.custom("Inter-SemiBold", size: 17 * sf))
                    .tracking(-0.2 * sf)
                    .foregroundColor(QStageTheme.text)
                // A445 (29/11/2026; mandato A445, par. 2.5; CD006 _3, 3.3; il foglio, E1) — una canzone fuori
                // dall'ammissibile: al posto della riga di oggi «Unavailable: <la prima violazione>», col triangolo, in ambra
                // (`QStageTheme.amber` = #f5b820). La canzone si apre e si cancella come le altre.
                // A446 (CD007 _2 §2.5; mandato A446, par. 2.4) — la riga va a capo solo dopo un «·»
                // (`AdmissibilityWrappedLine`): la seconda riga parte sotto la prima lettera del testo, non sotto il
                // triangolo, che sta sulla linea di base della prima riga.
                // A456 (mandato A456, par. 2.5; CD008 _2 §2.4 a) — la regola «suona»: anche la canzone ammessa senza
                // sezioni ha la riga ambra, «Unavailable: no sections», nella stessa forma (`AdmissibilityText.listLine(for:)`).
                if let line = AdmissibilityText.listLine(for: song) {
                    HStack(alignment: .firstTextBaseline, spacing: 6 * sf) {
                        Image(systemName: "exclamationmark.triangle")
                        AdmissibilityWrappedLine(line: line, tracking: 0.3 * sf)
                    }
                    .font(.jbMono(.medium, size: 11 * sf))
                    .foregroundColor(QStageTheme.amber)
                } else {
                    Text(meta)
                        .font(.jbMono(.medium, size: 11 * sf))
                        .tracking(0.3 * sf)
                        .foregroundColor(QStageTheme.text2)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16 * sf)
        .padding(.vertical, 14 * sf)
        .background(QStageTheme.surface, in: RoundedRectangle(cornerRadius: 16 * sf, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16 * sf, style: .continuous)
                .strokeBorder(QStageTheme.line, lineWidth: 1)
        )
    }

    // Display-only, derivato dai campi esistenti del modello. Zero logica di stato.
    private var meta: String {
        let n = song.sections.count
        let sec = "\(n) \(n == 1 ? "section" : "sections")"
        guard !song.sections.isEmpty else { return sec }
        // A445 (par. 2.7) — prima `Int($0.bpm.rounded())`, che con un tempo oltre il campo di `Int` (1e19) fermava l'app
        // a ogni apertura della lista; ora il valore arrotondato si scrive con `ScreenNumber`, uguale a prima per ogni
        // valore ammesso (e la lista mostra questa riga solo per le canzoni ammesse).
        // ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.6; 144 A, DECISIONI_MAURO_2026-12-01). Qui sopra «ora il
        // valore arrotondato si scrive con `ScreenNumber`, uguale a prima per ogni valore ammesso» non vale piu': il tempo
        // si scrive al decimo (`ScreenNumber` `.tenth`: 92,5 → «92.5»), e il minimo e il massimo si prendono sui valori
        // al decimo (120,04 e 120 sono tutti e due «120»).
        let bpms = song.sections.map { ($0.bpm * 10).rounded() / 10 }
        let lo = bpms.min()!, hi = bpms.max()!
        let loText = ScreenNumber.text(lo, .tenth), hiText = ScreenNumber.text(hi, .tenth)
        let bpm = (lo == hi) ? "\(loText) BPM" : "\(loText)–\(hiText) BPM"
        let metros = Set(song.sections.map { "\($0.beatsPerBar)/\($0.beatUnit)" })
        let first = song.sections[0]
        let metro = (metros.count == 1) ? metros.first! : "\(first.beatsPerBar)/\(first.beatUnit)"
        return "\(sec) · \(bpm) · \(metro)"
    }
}

// MARK: - A446 · la riga ambra che va a capo solo dopo «·» (CD007 _2 §2.5; mandato A446, par. 2.4)

/// Una riga «<campo> <valore> · allowed …» che va a capo solo dopo un «·»: i pezzi fra due «·» restano interi
/// (`AdmissibilityText.wrapPieces`); la seconda riga parte dal bordo sinistro della riga, sotto la prima lettera; un
/// pezzo piu' largo della riga va a capo dove deve. I testi non cambiano e non ricevono caratteri nuovi: ogni pezzo e' un
/// `Text` e il pezzo che non e' l'ultimo porta il suo « ·». Per VoiceOver la riga e' una sola, col testo intero. Il
/// carattere e il colore arrivano dalla vista che la contiene; `tracking` e' la spaziatura delle lettere. La usano la
/// lista di Q-Stage, la testata dell'editor della canzone (`SongEditorView`) e il risultato dell'import (`ImportView`).
struct AdmissibilityWrappedLine: View {
    let line: String
    var tracking: CGFloat = 0

    var body: some View {
        let pieces = AdmissibilityText.wrapPieces(line)
        let dot = AdmissibilityText.dot
        DotBreakLayout {
            // Le due misure dello spazio fra i pezzi, nascoste: contano solo per la disposizione.
            Text(verbatim: "\(dot) \(dot)").tracking(tracking).hidden()
            Text(verbatim: dot).tracking(tracking).hidden()
            ForEach(pieces.indices, id: \.self) { i in
                Text(verbatim: i < pieces.count - 1 ? "\(pieces[i]) \(dot)" : pieces[i])
                    .tracking(tracking)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: line))
    }
}

/// La disposizione di `AdmissibilityWrappedLine`, col protocollo `Layout` di SwiftUI (iOS 16.0+,
/// https://developer.apple.com/documentation/swiftui/layout). I primi due figli sono le misure, nascoste (`hidden()`: una
/// vista nascosta non si disegna ma resta nella gerarchia e conta per la disposizione,
/// https://developer.apple.com/documentation/swiftui/view/hidden()): lo spazio fra due pezzi e' la larghezza di «· ·»
/// meno due volte quella di «·». Gli altri figli sono i pezzi, misurati alla loro dimensione ideale
/// (`ProposedViewSize.unspecified`, https://developer.apple.com/documentation/swiftui/proposedviewsize/unspecified):
/// ognuno sulla riga in corso se ci sta, se no a capo; un pezzo piu' largo della riga si propone largo quanto la riga e
/// va a capo da se'. Mezzo punto di tolleranza per gli arrotondamenti della larghezza proposta.
struct DotBreakLayout: Layout {
    private struct Placement {
        let index: Int
        let origin: CGPoint
        let proposal: ProposedViewSize
    }

    private static let tolerance: CGFloat = 0.5

    private func arrange(width: CGFloat?, subviews: Subviews) -> (placements: [Placement], size: CGSize) {
        guard subviews.count > 2 else { return ([], .zero) }
        let gap = max(0, subviews[0].sizeThatFits(.unspecified).width - 2 * subviews[1].sizeThatFits(.unspecified).width)
        let maxWidth = (width ?? .infinity) + DotBreakLayout.tolerance
        var placements: [Placement] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var usedWidth: CGFloat = 0
        var rowIsEmpty = true
        for index in 2..<subviews.count {
            let ideal = subviews[index].sizeThatFits(.unspecified)
            if !rowIsEmpty && x + gap + ideal.width > maxWidth {
                y += rowHeight
                x = 0
                rowHeight = 0
                rowIsEmpty = true
            }
            var proposal = ProposedViewSize.unspecified
            var size = ideal
            if rowIsEmpty && ideal.width > maxWidth, let rowWidth = width {
                proposal = ProposedViewSize(width: rowWidth, height: nil)
                size = subviews[index].sizeThatFits(proposal)
            }
            let start = rowIsEmpty ? 0 : x + gap
            placements.append(Placement(index: index, origin: CGPoint(x: start, y: y), proposal: proposal))
            x = start + size.width
            rowHeight = max(rowHeight, size.height)
            usedWidth = max(usedWidth, x)
            rowIsEmpty = false
        }
        return (placements, CGSize(width: usedWidth, height: y + rowHeight))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for index in subviews.indices where index < 2 {
            subviews[index].place(at: bounds.origin, proposal: .unspecified)
        }
        for p in arrange(width: proposal.width, subviews: subviews).placements {
            subviews[p.index].place(at: CGPoint(x: bounds.minX + p.origin.x, y: bounds.minY + p.origin.y),
                                    proposal: p.proposal)
        }
    }

    /// La linea di base della prima riga, perche' il triangolo accanto (`HStack(alignment: .firstTextBaseline)`) stia
    /// sulla prima riga. Il valore e' nelle coordinate di `bounds`, come nell'esempio di Apple (`bounds.minY - 10`,
    /// https://developer.apple.com/documentation/swiftui/layout/explicitalignment(of:in:proposal:subviews:cache:)-3iqmu).
    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize,
                           subviews: Subviews, cache: inout ()) -> CGFloat? {
        guard guide == .firstTextBaseline,
              let first = arrange(width: proposal.width, subviews: subviews).placements.first else { return nil }
        return bounds.minY + first.origin.y + subviews[first.index].dimensions(in: first.proposal)[.firstTextBaseline]
    }
}
