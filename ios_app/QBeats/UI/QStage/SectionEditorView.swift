import SwiftUI

/// Q-Stage › Songs › Editor Sezione (prima fetta).
/// Edita una Binding<SongSection>: il commit reale è il SAVE della Song (un solo punto di salvataggio).
/// ⚠️ CORRETTO A454 (08/12/2026; mandato A454, par. 2.2 c, d, e e 2.8). Qui sopra «il commit reale è il SAVE della Song
/// (un solo punto di salvataggio)» non vale piu': tornando con «‹ SONG» o con «DONE», per ogni altra uscita e quando la
/// scena lascia .active, la sessione dell'editor (`SongEditorSession`, UI/QStage/SongEditorView.swift) salva da sola,
/// dal cancello e solo se c'e' qualcosa da salvare.
/// ⚠️ CORRETTO A456 (08/12/2026; mandato A456, par. 2.7; 145 A, DECISIONI_MAURO_2026-12-08, par. 4; CD008 _2 §3.1). DONE
/// non c'e' piu': si torna con «‹ SONG», che salva. Dove i commenti di questo file nominano «DONE», valgono come storia; il
/// punto `EditorSavePoint.sezioneDone` resta in Models e nessuno lo chiama piu'.
/// Accenti in v1 = SOLA LETTURA (rispecchiano il display Live; encoding accenti deferito al cluster-ratifica).
struct SectionEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Binding var section: SongSection
    /// A454 — la sessione dell'editor della canzone: i punti di salvataggio e il campo BPM alla scena.
    let session: SongEditorSession
    /// A454 (par. 2.2 c, e) — SECTION e' gia' uscito con «‹ SONG» o «DONE».
    @State private var exitHandled = false
    // Campo BPM digitabile: bozza testuale + focus. Il commit (parse + validazione) avviene
    // a fine digitazione (Done / perdita focus), MAI per-keystroke → si scrive libero.
    @State private var bpmText: String
    /// A446 (mandato A446, par. 2.7; la cura di D1) — il testo che il campo mostrava dopo l'ultimo riallineamento al
    /// modello: `commitBPM` scrive solo se `bpmText` e' diverso da questo (`SectionEditorSteps.typedBPMToWrite`).
    @State private var bpmShownText: String
    @FocusState private var bpmFocused: Bool

    // Dominio del campo BPM = 20...400: UNA costante, condivisa da Stepper +/- e input scrivibile
    // (era il literal inline dello Stepper). Il motore NON clampa (MetronomeDSP.cpp:35-49 /
    // AudioEngine.swift:1091-1123) → il limite vive qui, a livello UI/L3.
    // ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.5 e 2.10; Firma E, LIBRO riga 2026-08-29: «il campo di testo
    // SMETTE DI DICHIARARE e legge»). Qui sopra «Dominio del campo BPM = 20...400: UNA costante» e «il limite vive qui, a
    // livello UI/L3» non valgono piu': la costante `bpmRange` se n'e' andata; il campo, il + e il − leggono i limiti
    // dell'ammissibile (20...500, Mauro 27/11) da un posto solo, Models/SectionAdmissibility.swift, che leggono anche
    // l'import, il negozio e le schermate. I passi stanno in Models/SectionEditorSteps.swift (per il banco).

    init(section: Binding<SongSection>, session: SongEditorSession) {
        self._section = section
        self.session = session
        let shown = SectionEditorView.bpmText(section.wrappedValue.bpm)
        self._bpmText = State(initialValue: shown)
        self._bpmShownText = State(initialValue: shown)
    }

    /// A445 (par. 2.7) — il tempo a schermo nell'editor (il campo e le righe delle sezioni di `SongEditorView`): per un
    /// valore ammesso troncato come prima (`Int(bpm)`), con `ScreenNumber`; per un valore fuori dall'ammissibile il valore
    /// della violazione (non sembra mai ammesso: 500,4 → «500.4», 1e19 → «1e+19»), senza conversioni a intero.
    /// ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.1 e 2.6; 144 A, DECISIONI_MAURO_2026-12-01). Qui sopra «per un
    /// valore ammesso troncato come prima (`Int(bpm)`)», «1e19 → «1e+19»» e «le righe delle sezioni di `SongEditorView`»
    /// non valgono piu': un tempo ammesso si scrive al decimo (499,5 → «499.5»), un tempo «not valid» lascia il campo vuoto
    /// (e «not valid» va accanto a «BPM»), e le righe di `SongEditorView` leggono `SectionEditorSteps.sectionRowLine`. La
    /// regola sta in Models, `SectionEditorSteps.bpmFieldText` (per il banco); qui resta il nome di prima.
    static func bpmText(_ bpm: Double) -> String {
        SectionEditorSteps.bpmFieldText(bpm)
    }

    /// A445 (CD006 _3, 3.3: «Il campo sbagliato nell'editor», il valore in ambra) — il colore del valore di un campo.
    private func valueColor(_ admissible: Bool) -> Color {
        admissible ? QStageTheme.text : QStageTheme.amber
    }

    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            ZStack {
                QStageTheme.bg.ignoresSafeArea()
                VStack(spacing: 0) {
                    // A456 (mandato A456, par. 2.7; 145 A) — via DONE: resta «‹ SONG», che salva.
                    QStageNavBar(backTitle: "SONG",
                                 onBack: { leave(at: .sezioneSong) },
                                 crumb: "SECTION",
                                 sf: sf)
                    List {
                        nameTempo(sf)
                        meterAccents(sf)
                        repeatFeel(sf)
                        notesField(sf)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // A446 (143 A, CD007 _2 §2.6; mandato A446, par. 2.5) — la barra in basso Songs · Shows · Media non c'e' neanche
        // qui, comunque ci si arrivi (una sezione della lista o «Add Section»); come in `SongEditorView`
        // (https://developer.apple.com/documentation/swiftui/view/toolbar(_:for:)).
        .toolbar(.hidden, for: .tabBar)
        .navigationBarBackButtonHidden(true)
        // A454 (par. 2.2 d) — la scena, letta anche qui (la vista a schermo): la sessione salva una volta sola per
        // uscita, e prima chiama il campo BPM registrato qui sotto.
        .onChange(of: scenePhase) { phase in
            session.sceneChanged(phase)
        }
        .onAppear {
            session.registerSectionField(id: section.id) { commitBPM() }
        }
        // A454 (par. 2.2 e) — un'uscita da SECTION che non e' «‹ SONG» ne' «DONE» (per esempio il gesto di scorrere
        // indietro, se c'e'): il campo BPM con la regola di `commitBPM`, poi il salvataggio, come «‹ SONG». Se la canzone
        // non e' piu' nella libreria e' la pila di A448: niente.
        .onDisappear {
            session.unregisterSectionField(id: section.id)
            guard !exitHandled else { return }
            exitHandled = true
            commitBPM()
            session.otherExit(at: .altraUscitaSezione)
        }
    }

    /// A454 (par. 2.2 c) — il ritorno con «‹ SONG» o «DONE»: il campo BPM (`commitBPM`), poi il salvataggio; si resta
    /// in EDIT SONG, e un rifiuto lo dice l'avviso.
    private func leave(at point: EditorSavePoint) {
        exitHandled = true
        commitBPM()
        session.saveInBackground(at: point)
        dismiss()
    }

    private func nameTempo(_ sf: CGFloat) -> some View {
        Section {
            TextField("Section name", text: $section.name)
                .font(.custom("JetBrainsMono-SemiBold", size: 16 * sf))
                .foregroundColor(QStageTheme.text)
            HStack {
                // A446 (CD007 _2 §2.1; mandato A446, par. 2.1) — con un tempo «not valid» il campo e' vuoto e «not valid»
                // sta accanto a «BPM», in ambra, come il metro sbagliato accanto a «Meter».
                HStack(spacing: 8 * sf) {
                    Text("BPM").font(.jbMono(.medium, size: 15 * sf)).foregroundColor(QStageTheme.text2)
                    if AdmissibilityText.isNotValid(.bpm(section.bpm)) {
                        Text(AdmissibilityText.notValid)
                            .font(.jbMono(.bold, size: 15 * sf))
                            .foregroundColor(QStageTheme.amber)
                    }
                }
                Spacer()
                TextField("", text: $bpmText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .focused($bpmFocused)
                    .font(.custom("JetBrainsMono-Bold", size: 17 * sf))
                    .foregroundColor(valueColor(SectionAdmissibility.isAdmissibleBPM(section.bpm)))
                    .frame(maxWidth: 64 * sf)
                    .onSubmit { commitBPM() }
                // +/- come Stepper STANDALONE (label nascosta), separato dal campo (l'anti-pattern
                // Test 5 — campo DENTRO la label — NON torna). onIncrement/onDecrement (non value:)
                // per controllare la SEQUENZA, fix della combinazione "digito poi +/-":
                //   1) commitBPM() PRIMA → consegna il bpmText pendente a section.bpm (clampato)
                //      → l'incremento parte dal digitato (es. 120), non dal valore vecchio;
                //   2) ±1 RI-clampato a bpmRange (400 + → resta 400; 20 - → resta 20);
                //   3) refresh esplicito bpmText → il display si muove anche col campo in focus
                //      (non dipende più dalla guardia !bpmFocused).
                // ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.5 e 2.10). Qui sopra «2) ±1 RI-clampato a bpmRange
                // (400 + → resta 400; 20 - → resta 20)» non vale piu': il passo e' `SectionEditorSteps.steppedBPM`, coi limiti
                // dell'ammissibile (500 + → resta 500; 20 − → resta 20); da un valore fuori dai limiti il primo tocco su + o
                // su − scrive il limite piu' vicino (640 → 500, 12 → 20), come fa Repeat da -1: e' il gesto dell'utente che
                // cambia il numero (Firma E), mai il caricamento.
                // NB §7: hold-to-repeat (tieni-premuto) ATTESO preservato con onIncrement/onDecrement,
                // ma è comportamento framework → CONFERMA DEVICE (non asserito).
                Stepper("",
                        onIncrement: {
                            commitBPM()
                            section.bpm = SectionEditorSteps.steppedBPM(section.bpm, by: 1)
                            realignBPMText(section.bpm)
                        },
                        onDecrement: {
                            commitBPM()
                            section.bpm = SectionEditorSteps.steppedBPM(section.bpm, by: -1)
                            realignBPMText(section.bpm)
                        })
                    .labelsHidden()
                    .fixedSize()
            }
            .onChange(of: bpmFocused) { focused in
                if !focused { commitBPM() }          // perdita focus = commit
            }
            .onChange(of: section.bpm) { newValue in
                // +/- (o revert) ha mosso il modello: riallinea il testo SOLO se non sto digitando.
                if !bpmFocused { realignBPMText(newValue) }
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if bpmFocused {
                        Spacer()
                        Button("Done") { bpmFocused = false }   // numberPad: no return → Done resigna → commit
                    }
                }
            }
        }
        .listRowBackground(QStageTheme.surface)
    }

    /// Commit del campo BPM scrivibile. Chiamato a fine digitazione (Done / perdita focus), MAI per-keystroke.
    /// Dominio = bpmRange (20...400). In-range → accetta; vuoto / non-numerico / fuori-range → REVERT al
    /// valore corrente del modello (sempre in-range) — niente clamp-a-min silenzioso, niente assert/crash/
    /// force-unwrap. Write SOLO sul modello (`section.bpm`), MAI sul motore vivo (L3 puro).
    /// ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.5 e 2.10). Qui sopra «Dominio = bpmRange (20...400)» e «al
    /// valore corrente del modello (sempre in-range)» non valgono piu': il dominio e' l'ammissibile (20...500,
    /// `SectionEditorSteps.acceptsTypedBPM`), e il valore del modello puo' essere fuori (una canzone importata prima di
    /// A445): il revert lo lascia com'e', fuori, e il testo lo scrive col valore della violazione (`bpmText`).
    /// ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.7; VERIFICA_REFEREE_CD007_2026-12-01, par. 2, D1). Qui sopra
    /// «In-range → accetta» non vale piu' da solo: il commit scrive solo se il testo e' diverso da quello che il campo
    /// mostrava dopo l'ultimo riallineamento al modello (`bpmShownText`; la regola e' `SectionEditorSteps.typedBPMToWrite`).
    /// Prima aprire una sezione a 499,5 e tornare indietro con «SONG» o «DONE» scriveva 499 senza un gesto dell'utente;
    /// ora, col testo uguale, `section.bpm` non cambia, con nessun valore.
    private func commitBPM() {
        if let typed = SectionEditorSteps.typedBPMToWrite(text: bpmText, shown: bpmShownText) {
            section.bpm = typed
        }
        realignBPMText(section.bpm)   // riallinea SEMPRE il testo al modello (valore accettato o revert)
    }

    /// A446 (mandato A446, par. 2.7) — il riallineamento del campo al modello: il testo del campo e il testo «mostrato»
    /// con cui `commitBPM` confronta. Lo chiamano il commit, i passi + e −, e il cambio del modello fuori dalla digitazione;
    /// all'apertura lo fa `init`.
    private func realignBPMText(_ bpm: Double) {
        let text = SectionEditorView.bpmText(bpm)
        bpmText = text
        bpmShownText = text
    }

    private func meterAccents(_ sf: CGFloat) -> some View {
        Section {
            Picker(selection: meterBinding) {
                ForEach(TimeSignature.all) { ts in
                    Text(ts.label).tag(ts.label)
                }
            } label: {
                // A445 (par. 2.5; CD006 _3, 3.3) — col metro fuori dall'ammissibile il Picker non trova il metro nella lista
                // e riceve "" (`meterBinding`); il valore sbagliato si scrive accanto a «Meter», in ambra. L'utente sceglie
                // un metro della lista, come prima.
                HStack(spacing: 8 * sf) {
                    Text("Meter").font(.jbMono(.medium, size: 15 * sf)).foregroundColor(QStageTheme.text2)
                    if !SectionAdmissibility.isAdmissibleBeatsPerBar(section.beatsPerBar) {
                        // A446 (CD007 _2 §2.1) — un metro «not valid» si scrive «not valid», senza «/<unita'>».
                        Text(AdmissibilityText.isNotValid(.meter(beatsPerBar: section.beatsPerBar,
                                                                 beatUnit: section.beatUnit))
                             ? AdmissibilityText.notValid
                             : "\(section.beatsPerBar)/\(section.beatUnit)")
                            .font(.jbMono(.bold, size: 15 * sf))
                            .foregroundColor(QStageTheme.amber)
                    }
                }
            }
            // A446 (CD007 _2 §2.3; mandato A446, par. 2.3) — col metro fuori dai limiti le caselle e la loro legenda non si
            // disegnano; al loro posto la riga «Pick a meter to see the accents.», JetBrains Mono Regular 12, grigia
            // (`QStageTheme.text2`), senza icona. Scelto un metro della lista, tornano le caselle del metro nuovo.
            // A462 (13/12/2026; mandato A462, par. 2.5; CD011 §2.3, 150 A, firmato da Mauro il 12/12 sera) — col metro
            // dentro i limiti e gli accenti non validi (un valore che non e' 0, 1 o 2, o un numero di valori diverso dai
            // battiti) le caselle non si disegnano: mostrerebbero una cosa falsa. Al loro posto la riga ambra «Accents not
            // valid», nella forma di «Count-in not valid» (UI/QStage/SongEditorView.swift: il triangolo e il testo,
            // JetBrains Mono Regular 12 per sf, ambra), e il tasto «Reset accents», nella forma del tasto quieto di
            // Q-Stage (CD011 §2.3: fondo bianco 4%, bordo bianco 14%, angoli 13 per sf (da A467, 2.2), JetBrains Mono
            // Bold 12 per sf, scritta bianca piena, alto almeno 44). Il tasto scrive gli accenti di una sezione nuova portati
            // a questo metro (`SectionAdmissibility.resetAccents`, D2), senza conferma; dopo il tocco tornano le caselle. Il
            // salvataggio e' quello di oggi dell'editor (la sezione e' un legame nella bozza). Col metro fuori dai limiti
            // resta la riga di prima (D1).
            // ⚠️ CORRETTO A467 seguito 1 (18/12/2026; seguito 1, 2.2) — prima: «angoli 13».
            switch SectionEditorSteps.accentArea(beatsPerBar: section.beatsPerBar) {
            case .cells:
                if SectionAdmissibility.isAdmissibleAccents(section.accentPattern, beatsPerBar: section.beatsPerBar) {
                    AccentDisplay(beatsPerBar: Int(section.beatsPerBar), pattern: section.accentPattern, sf: sf)
                } else {
                    VStack(alignment: .leading, spacing: 10 * sf) {
                        HStack(alignment: .firstTextBaseline, spacing: 6 * sf) {
                            Image(systemName: "exclamationmark.triangle")
                            Text(AdmissibilityText.accentsNotValid)
                        }
                        .font(.jbMono(.regular, size: 12 * sf))
                        .foregroundColor(QStageTheme.amber)
                        Button {
                            section.accentPattern = SectionAdmissibility.resetAccents(beatsPerBar: section.beatsPerBar)
                        } label: {
                            Text(AdmissibilityText.resetAccents)
                                .font(.jbMono(.bold, size: 12 * sf))
                                .foregroundColor(QStageTheme.text)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(Color.white.opacity(0.04))
                                .clipShape(RoundedRectangle(cornerRadius: 13 * sf, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 13 * sf, style: .continuous)
                                        .strokeBorder(QStageTheme.line2, lineWidth: 1)
                                )
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4 * sf)
                }
            case .pickAMeter:
                Text(AdmissibilityText.pickAMeter)
                    .font(.jbMono(.regular, size: 12 * sf))
                    .foregroundColor(QStageTheme.text2)
            }
        } header: {
            Text("Meter & Accents").font(.jbMono(.medium, size: 10 * sf)).textCase(.uppercase).foregroundColor(QStageTheme.text2)
            // A458 (mandato A458, par. 2.9; CD009 _2 §4.1, S4, firmato da Mauro il 10/12) — via la nota sotto «Meter &
            // Accents» (la parte footer): «read-only» lo dice gia' la legenda degli accenti, che resta.
        }
        .listRowBackground(QStageTheme.surface)
    }

    private func repeatFeel(_ sf: CGFloat) -> some View {
        Section {
            // === A435 (16/11/2026) — D15: VIA L'INTERRUTTORE «Loop ∞» (mandato A435, par. 2.3; seguito 1 di A435, par. 3: la
            // strada (a); BUGS, `TD-loop-infinito-da-rimuovere`) ===
            // Qui c'erano il `Toggle` «Loop ∞» (col suo legame `loopBinding`: «repetitions = -1 (sentinel loop) ⇄ toggle»)
            // e, sotto, lo `Stepper(value: $section.repetitions, in: 1...64)` mostrato solo con `section.repetitions >= 0`.
            // Da A435 la riga «Repeat» si vede SEMPRE. Una sezione che arriva con un valore sotto zero (dati vecchi, un
            // file importato: il valore -1 resta nel modello, nel motore e nei test) mostra accanto a «Repeat» il segno
            // «∞», lo stesso della lista delle sezioni (`SongEditorView`); il primo tocco su + o su − scrive 1; da 1 a 64
            // come prima. Nessuna parola nuova a schermo, e nessun dato cambia senza un gesto.
            // Il comando: lo `Stepper` a chiusure, `init(label:onIncrement:onDecrement:onEditingChanged:)` (Apple,
            // SwiftUI, https://developer.apple.com/documentation/swiftui/stepper/init(label:onincrement:ondecrement:oneditingchanged:):
            // esegue la chiusura data al tocco del più e quella data al tocco del meno; iOS 13.0+). Non lo `Stepper` col
            // valore legato: Apple non dice che cosa fa con un valore fuori dal suo intervallo (Costituzione V6, par. 7).
            // Le due chiusure tengono il valore fra 1 e 64 da sé (`steppedRepetitions`).
            // ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.5 e 2.10). Qui sopra «Una sezione che arriva con un valore
            // sotto zero ... mostra accanto a «Repeat» il segno «∞»» vale da A445 solo per il loop (-1); un altro valore
            // fuori dall'ammissibile (-2, 0, sopra 999) si scrive col suo numero, in ambra. E «Le due chiusure tengono il
            // valore fra 1 e 64» vale per i tocchi da 1 a 64: sopra 999 il primo tocco scrive 999, fra 65 e 999 come prima.
            Stepper(label: {
                HStack {
                    Text("Repeat").font(.jbMono(.medium, size: 15 * sf)).foregroundColor(QStageTheme.text2)
                    Spacer()
                    // A445 (par. 2.5) — «∞» per il loop (-1), come prima; un altro valore fuori dall'ammissibile si scrive
                    // col suo numero («×-2», «×0», «×1500»), in ambra.
                    // ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.1; CD007 _2 §2.1). Qui sopra «si scrive col suo
                    // numero» non vale per un numero di piu' di 4 cifre («×10000», «×9223372036854775807»): al suo posto
                    // «not valid», in ambra.
                    Text(section.repetitions == SectionAdmissibility.loopRepetitions
                         ? "∞"
                         : (AdmissibilityText.isNotValid(.repetitions(section.repetitions))
                            ? AdmissibilityText.notValid
                            : "×\(section.repetitions)"))
                        .font(.custom("JetBrainsMono-Bold", size: 16 * sf))
                        .foregroundColor(valueColor(SectionAdmissibility.isAdmissibleRepetitions(section.repetitions)))
                }
            }, onIncrement: {
                section.repetitions = SectionEditorView.steppedRepetitions(section.repetitions, by: 1)
            }, onDecrement: {
                section.repetitions = SectionEditorView.steppedRepetitions(section.repetitions, by: -1)
            })

            Stepper(value: subdivBinding, in: 1...4) {
                HStack {
                    Text("Subdivision").font(.jbMono(.medium, size: 15 * sf)).foregroundColor(QStageTheme.text2)
                    Spacer()
                    // A446 (CD007 _2 §2.1) — «not valid» al posto di un numero di piu' di 4 cifre: con un UInt8 non
                    // capita, la regola e' la stessa degli altri campi.
                    Text(AdmissibilityText.isNotValid(.subdivision(section.subdivisionMultiplier))
                         ? AdmissibilityText.notValid
                         : "×\(section.subdivisionMultiplier)")
                        .font(.jbMono(.bold, size: 16 * sf))
                        .foregroundColor(valueColor(SectionAdmissibility.isAdmissibleSubdivision(section.subdivisionMultiplier)))
                }
            }

            VStack(alignment: .leading, spacing: 6 * sf) {
                HStack {
                    Text("Swing").font(.jbMono(.medium, size: 15 * sf)).foregroundColor(QStageTheme.text2)
                    Spacer()
                    Text(swingText)
                        .font(.jbMono(.bold, size: 16 * sf))
                        .foregroundColor(valueColor(SectionAdmissibility.isAdmissibleSwing(section.swingRatio)))
                }
                // CONTRATTO L1 (sourced): MetronomeDSP.h:37 swingRatio valido in [0.5, 1.0[;
                // .cpp:135/140 lo swing agisce SOLO con subdivisionMultiplier == 2 (crome).
                // A445 (par. 2.1, 2.5) — lo swing fuori dall'ammissibile (0,5...0,75) fa rifiutare al DSP anche la
                // suddivisione (core_engine/MetronomeDSP.cpp:229-235), con qualunque suddivisione: finche' e' fuori lo Slider
                // resta attivo anche con suddivisione diversa da 2, e l'utente lo riporta dentro col gesto dello Slider
                // (Apple: `bounds` e' «The range of the valid values», https://developer.apple.com/documentation/swiftui/slider/init(value:in:oneditingchanged:);
                // che cosa mostra lo Slider con un valore fuori dal suo intervallo: non misurato). L'intervallo dello Slider
                // e' quello dell'ammissibile: l'editor non scrive mai uno swing fuori.
                Slider(value: $section.swingRatio, in: SectionAdmissibility.swingRange)
                    .tint(QStageTheme.accent)
                    .disabled(section.subdivisionMultiplier != 2
                              && SectionAdmissibility.isAdmissibleSwing(section.swingRatio))
                if section.subdivisionMultiplier != 2 {
                    Text("Swing applies only with eighth-note subdivision (×2).")
                        .font(.jbMono(.regular, size: 11 * sf))
                        .foregroundColor(QStageTheme.text3)
                }
            }
        } header: {
            Text("Repeat & Feel").font(.jbMono(.medium, size: 10 * sf)).textCase(.uppercase).foregroundColor(QStageTheme.text2)
        }
        .listRowBackground(QStageTheme.surface)
    }

    private func notesField(_ sf: CGFloat) -> some View {
        Section {
            TextField("Notes", text: $section.notes, axis: .vertical)
                .font(.jbMono(.regular, size: 15 * sf))
                .lineLimit(1...4)
                .foregroundColor(QStageTheme.text)
        } header: {
            Text("Notes").font(.jbMono(.medium, size: 10 * sf)).textCase(.uppercase).foregroundColor(QStageTheme.text2)
        }
        .listRowBackground(QStageTheme.surface)
    }

    // MARK: - Bindings derivati

    /// Metro corrente come label; sul set aggiorna beatsPerBar/beatUnit e RIDIMENSIONA accentPattern
    /// a beatsPerBar — INVARIANTE `accentPattern.count == beatsPerBar` (brief §2 / Scenario B): il DSP
    /// `MetronomeDSP.cpp:352` indicizza `_accentPattern[_currentBeatInBar]` fino a beatsPerBar-1.
    /// Resize ≠ ratifica: preserva i valori esistenti dove gli indici coincidono, riempie i nuovi slot
    /// con `1` (= "beat", convenzione corrente 0=subdiv/1=beat/2=accent). NESSUN remap di convenzione
    /// (1→2,0→1) — quello resta ratifica, fuori da qui.
    /// (Verificato 27/06: nessun resize a monte — `SongSection.init(from:):49` decodifica RAW, niente didSet sul modello.)
    private var meterBinding: Binding<String> {
        Binding(
            get: { TimeSignature.matching(section)?.label ?? "" },
            set: { label in
                guard let ts = TimeSignature.all.first(where: { $0.label == label }) else { return }
                let newCount = Int(ts.numerator)
                section.beatsPerBar = ts.numerator
                section.beatUnit = ts.denominator
                if section.accentPattern.count > newCount {
                    section.accentPattern = Array(section.accentPattern.prefix(newCount))
                } else if section.accentPattern.count < newCount {
                    section.accentPattern.append(
                        contentsOf: Array(repeating: 1, count: newCount - section.accentPattern.count)
                    )
                }
            }
        )
    }

    /// A435 · D15 — il passo di «Repeat»: da un valore sotto 1 (il vecchio «Loop ∞», -1) il primo tocco su + o su −
    /// scrive 1; poi un passo alla volta, fra 1 e 64 come prima. Un valore sopra 64 (un file importato, una scaletta
    /// di prova) non si abbassa col +: resta com'è; il − lo fa scendere di uno.
    /// ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.5 e 2.10). Qui sopra «Un valore sopra 64 ... resta com'è; il −
    /// lo fa scendere di uno» vale solo fino a 999: sopra 999, fuori dall'ammissibile, il primo tocco su + o su − scrive
    /// 999. La regola pura sta in Models/SectionEditorSteps.swift (per il banco); qui resta il nome di prima.
    static func steppedRepetitions(_ current: Int, by step: Int) -> Int {
        SectionEditorSteps.steppedRepetitions(current, by: step)
    }

    /// A445 (par. 2.5, 2.7) — il testo dello swing: con suddivisione 2, o con uno swing fuori dall'ammissibile (lo si vede
    /// anche con un'altra suddivisione), la percentuale; altrimenti «—» come prima. Ammesso: troncato come prima
    /// (`Int(swingRatio * 100)`) con `ScreenNumber`; fuori: il valore della violazione («90%», «75.01%»).
    /// ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.1; CD007 _2 §2.1). Qui sopra «fuori: il valore della violazione»
    /// non vale per uno swing «not valid» (oltre 4 cifre prima del punto, o non finito: 100 → «10000%»): al suo posto
    /// «not valid», senza «%».
    private var swingText: String {
        let swing = section.swingRatio
        let admissible = SectionAdmissibility.isAdmissibleSwing(swing)
        guard section.subdivisionMultiplier == 2 || !admissible else { return "—" }
        if AdmissibilityText.isNotValid(.swing(swing)) { return AdmissibilityText.notValid }
        let range = SectionAdmissibility.swingRange
        let value = admissible
            ? ScreenNumber.text(swing * 100, .truncated)
            : AdmissibilityText.outsideValue(swing * 100, range: (range.lowerBound * 100)...(range.upperBound * 100))
        return value + "%"
    }

    /// subdivisionMultiplier (UInt8) come Int per lo Stepper.
    private var subdivBinding: Binding<Int> {
        Binding(
            get: { Int(section.subdivisionMultiplier) },
            set: { section.subdivisionMultiplier = UInt8(max(1, min(4, $0))) }
        )
    }
}

/// Griglia accenti — SOLA LETTURA in v1 (l'editing arriva col cluster-ratifica encoding).
/// CONVENZIONE (sourced, `AudioEngine.swift:1359-1360`): 0 = subdiv, 1 = beat, 2 = accent.
/// Rispecchia ESATTAMENTE il display Live autorevole (`LiveView.swift:415-422` + `MetSlotStripView`:
/// 2→accent verde #28cd41, 1→beat, 0→subdiv). Nessuna scrittura, nessun remap, nessuna migrazione.
/// Mostra `beatsPerBar` celle: legge pattern[i] se presente, altrimenti "beat" come solo default VISIVO
/// (non riscrive il modello). Difetti pre-esistenti (audio 1≈0; default [1,0,0,0] accentless) = cluster-ratifica.
// ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.7). Qui sopra «Mostra `beatsPerBar` celle» non vale più
// per un metro fuori misura: le celle sono al massimo quelle di un metro ammesso. Il numero lo dà
// `SectionAdmissibility.accentCellCount(beatsPerBar:)` (Models, col suo banco): il metro se sta fra 0 e il massimo
// ammesso, se no il massimo. Prima una sezione con 4294967295 battiti (un file importato prima di A445) faceva
// costruire una cella per battito. Nessun dato cambia; il metro sbagliato si vede in ambra accanto a «Meter».
// ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.3; CD007 _2 §2.3). Qui sopra «per un metro fuori misura: le celle
// sono al massimo quelle di un metro ammesso» non vale piu' per l'editor: con un metro fuori dai limiti questa vista
// non si disegna (`SectionEditorSteps.accentArea`), e al suo posto c'e' la riga «Pick a meter to see the accents.».
// `accentCellCount` resta qui come protezione (VERIFICA_REFEREE_CD007-2_2026-12-01, par. 1).
private struct AccentDisplay: View {
    let beatsPerBar: Int
    let pattern: [UInt8]
    let sf: CGFloat

    private var columns: [GridItem] { [GridItem(.adaptive(minimum: 40 * sf), spacing: 8 * sf)] }
    private let accentColor = Color(hex: "#28cd41")   // = MetSlotStripView accent

    var body: some View {
        VStack(alignment: .leading, spacing: 8 * sf) {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 8 * sf) {
                ForEach(0..<SectionAdmissibility.accentCellCount(beatsPerBar: beatsPerBar), id: \.self) { i in
                    Text("\(i + 1)")
                        .font(.custom("JetBrainsMono-Bold", size: 13 * sf))
                        .frame(width: 40 * sf, height: 40 * sf)
                        .background(background(value(i)))
                        .foregroundColor(value(i) == 0 ? QStageTheme.text3 : QStageTheme.bg)
                        .clipShape(RoundedRectangle(cornerRadius: 8 * sf))
                }
            }
            HStack(spacing: 14 * sf) {
                legend(accentColor, "Accent")
                legend(QStageTheme.text.opacity(0.85), "Beat")
                legend(QStageTheme.text.opacity(0.20), "Subdiv")
                Spacer()
                Text("read-only").foregroundColor(QStageTheme.text3)
            }
            .font(.jbMono(.regular, size: 10 * sf))
            .foregroundColor(QStageTheme.text3)
        }
        .padding(.vertical, 4 * sf)
    }

    // Valore della cella i: pattern[i] se presente, altrimenti default VISIVO "beat" (1). Nessuna scrittura.
    private func value(_ i: Int) -> UInt8 { i < pattern.count ? pattern[i] : 1 }

    private func background(_ v: UInt8) -> Color {
        switch v {
        case 2:  return accentColor
        case 1:  return QStageTheme.text.opacity(0.85)
        default: return QStageTheme.text.opacity(0.20)
        }
    }

    private func legend(_ color: Color, _ label: String) -> some View {
        HStack(spacing: 4 * sf) {
            RoundedRectangle(cornerRadius: 3 * sf).fill(color).frame(width: 12 * sf, height: 12 * sf)
            Text(label)
        }
    }
}
