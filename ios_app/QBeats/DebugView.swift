#if DEBUG
import SwiftUI
import os
import UniformTypeIdentifiers

struct DebugView: View {
    @ObservedObject var audioEngine = AudioEngine.shared
    
    // Stato locale per scaffolding (feature non ancora implementate nel Layer 3 bridge)
    @State private var sectionLoopEnabled: Bool = false
    @State private var subdivisionMultiplier: Int = 1

    // --- Backup / Restore (.qbeats) — strumenti di TEST device (B7-A5c) ---
    // Gli ingressi export/import sono assenti dall'UI di produzione (BackupView
    // orfana; import solo via onOpenURL — TD-backup-restore-no-ui, BUGS §1.3):
    // questi 2 pulsanti danno un round-trip REALE sul device (export → "Salva
    // su File" → re-import) per esercitare il restore A5c-2 su dati veri
    // (collisione id al re-import → ricostruzione Song duplicata, riga :219).
    // Solo #if DEBUG: nessun impatto sulla build di produzione.
    // Presentazione UNIFICATA item-driven (fix bug "foglio bianco" 05/07):
    // un solo .sheet(item:) ancorato al CONTENITORE (List), non alle righe —
    // le righe di un List sono riciclate/lazy e i modifier di presentazione
    // attaccati lì non si presentano in modo affidabile (foglio vuoto). Un
    // solo sheet elimina anche la competizione fra due .sheet(isPresented:)
    // (il "si sblocca alternando export/import"). enum = quale schermata.
    private enum ActiveModal: Identifiable {
        case export(URL)
        case importReview(BackupManifest)
        case backup   // A464 (mandato A464, par. 2.7): «Export backup (.qbeats)» apre BackupView
        var id: String {
            switch self {
            case .export(let u): return "export:\(u.path)"
            case .importReview:  return "import"
            case .backup:        return "backup"
            }
        }
    }
    @State private var activeModal: ActiveModal? = nil
    @State private var showImporter = false
    @State private var backupError: String? = nil
    /// A448 (par. 2.8): l'errore e' un rifiuto dell'export: la riga di CD col divieto, senza il «Export fallito» davanti.
    @State private var backupRefused = false
    // --- A443 SEGUITO-1 — lo strumento di prova dei file del catalogo (Models/CatalogTestBench.swift) ---
    // nil finche' il caricamento non e' finito: lo stato dice «caricamento non finito» e ogni tasto e' spento.
    @State private var benchSnapshot: CatalogTestBenchSnapshot? = nil
    @State private var benchWriteMode: String = ""
    @State private var benchBusy = false
    // A443 seguito-2 (2.3): l'azione che aspetta la conferma; l'ultimo esito vive in CatalogTestBenchLog (fondo del
    // file), a vita di processo, e non si perde chiudendo il Debug.
    @State private var benchPending: CatalogTestBenchAction? = nil
    // A464 (mandato A464, par. 2.9): quale guasto a comando e' armato.
    @State private var faultsText = CatalogFaults.shared.statusText
    @ObservedObject private var benchLog = CatalogTestBenchLog.shared
    // --- A462 (mandato A462, par. 2.9 b) — il banco di prova di 6.6 (Models/SavedStateTestBench.swift) ---
    @State private var savedBenchSnapshot = SavedStateTestBench.snapshot(UserDefaults.standard)
    @State private var savedBenchPending: SavedStateBenchAction? = nil
    @State private var savedBenchResult: String? = nil
    // --- A462 SEGUITO-1 (14/12/2026, par. 3) — il banco «BASI SUL TELEFONO» (Models/PhoneBaseBench.swift) ---
    @State private var basesBenchReport: PhoneBaseReport? = nil
    @State private var basesBenchBusy = false

    // --- Registro esportato dall'app (A402) ---
    // «Esporta registro»: l'app rilegge le proprie righe di registro (`DebugLogExporter`, `OSLogStore`) e le salva
    // in un file di testo, poi apre il foglio di condivisione che c'è già (`activeModal = .export`, `ActivitySheet`
    // di `BackupView.swift`). Così un registro si prende da qualunque apparecchio, anche senza iMazing collegato.
    // Lettura e scrittura stanno su una coda propria di `DebugLogExporter`: qui restano il segno che sta lavorando
    // e, alla fine, quante righe ha scritto.
    @State private var logExportBusy = false
    @State private var logExportFailed = false
    @State private var logExportNote: String? = nil

    // Tipi accettati dal selettore file: il tipo custom .qbeats (registrato in project.yml) + zip + data come rete di
    // sicurezza debug. Da A462 il tipo .qbeats e' conforme a public.data e public.content, non a ZIP; i tipi non escludono
    // nessun file (A460, M5).
    // ⚠️ CORRETTO A464 (TD-commenti-falsi-e-codice-morto-dopo-a443) — prima: «project.yml) + zip (conformità) + data come
    // rete di sicurezza debug.»: «zip (conformità)» non e' piu' vero da A462.
    private var qbeatsImportTypes: [UTType] {
        var types: [UTType] = []
        if let t = UTType("com.bullfrog.qbeats.backup") { types.append(t) }
        types.append(.zip)
        types.append(.data)
        return types
    }

    // A464 (mandato A464, par. 2.7; Mauro, 15/12, b «C») — «Export backup (.qbeats)» apre BackupView, che ha gia' le
    // scelte: tutte le canzoni, tutti gli show, «App settings» acceso, «Include audio» acceso. Il resto della schermata non
    // cambia; e' un foglio di sistema, come quello dell'import.
    // ⚠️ CORRETTO A464 (TD-backup-del-debug-senza-basi-e-senza-impostazioni) — qui c'era `doDebugExport()`, che esportava
    // diretto con «settings: nil» e «includeAudio: false»: tolta.

    // MARK: - A443 SEGUITO-1 — lo strumento di prova dei file del catalogo

    private var benchStatusText: String {
        guard let snapshot = benchSnapshot else { return "caricamento non finito" }
        return "scrittura: \(benchWriteMode)\n" + CatalogTestBench.statusText(snapshot)
    }

    private var benchAvailability: CatalogTestBenchAvailability {
        guard !benchBusy else { return .allOff }
        return CatalogTestBench.availability(benchSnapshot, writeMode: CatalogWriteMode(rawValue: benchWriteMode))
    }

    /// A443 seguito-2 (2.3): «Aggiorna stato» e «1» partono al tocco; 2a, 2b, 2c, 2d, 3 e 4 chiedono la conferma.
    private func benchButton(_ title: String, _ action: CatalogTestBenchAction, enabled: Bool) -> some View {
        Button(title) {
            if CatalogTestBenchLog.needsConfirmation(action) {
                benchPending = action
            } else {
                runBench(action)
            }
        }
        .disabled(!enabled)
    }

    private var benchConfirmShown: Binding<Bool> {
        Binding(get: { benchPending != nil }, set: { if !$0 { benchPending = nil } })
    }

    /// Prima di ogni azione: la fine del caricamento e dei salvataggi in fila; poi l'azione fuori dal filo
    /// principale, sulla cartella dei dati che il negozio ha scelto al caricamento; esito e stato tornano qui.
    private func runBench(_ action: CatalogTestBenchAction) {
        guard !benchBusy else { return }
        benchBusy = true
        Task { @MainActor in
            await QBeatsStore.shared.waitUntilLoaded()
            await QBeatsStore.shared.debugWaitForPendingSaves()
            let folder = QBeatsStore.shared.debugCatalogFolderURL
            let modeRaw = QBeatsStore.shared.debugWriteModeRawValue
            let mode = CatalogWriteMode(rawValue: modeRaw)
            let done = await Task.detached(priority: .utility) { () -> (CatalogTestBenchOutcome?, CatalogTestBenchSnapshot?) in
                guard let folder else { return (nil, nil) }
                let outcome = CatalogTestBench.perform(action, dataFolder: folder, writeMode: mode)
                return (outcome, CatalogTestBench.snapshot(dataFolder: folder))
            }.value
            benchWriteMode = modeRaw
            benchSnapshot = done.1
            faultsText = CatalogFaults.shared.statusText   // A464: il guasto del salvataggio si spegne da se' quando scatta
            if action != .refresh {
                // A443 seguito-2 (2.3): l'esito, la sua ora e la riga di registro.
                let outcome = done.0 ?? CatalogTestBenchOutcome(done: false, text: "Non fatto: la cartella dei dati non e' ancora scelta.")
                CatalogTestBenchLog.shared.record(action, outcome)
            }
            benchBusy = false
        }
    }

    // MARK: - A462 (mandato A462, par. 2.9 b) — il banco di prova di 6.6

    /// «Aggiorna stato» e «Metti da parte» partono al tocco; i tasti che rompono e quello che rimette chiedono la conferma.
    private func savedBenchButton(_ action: SavedStateBenchAction) -> some View {
        Button(SavedStateTestBench.name(action)) {
            if SavedStateTestBench.needsConfirmation(action) {
                savedBenchPending = action
            } else {
                runSavedBench(action)
            }
        }
        .disabled(!SavedStateTestBench.isEnabled(action, savedBenchSnapshot))
    }

    private var savedBenchConfirmShown: Binding<Bool> {
        Binding(get: { savedBenchPending != nil }, set: { if !$0 { savedBenchPending = nil } })
    }

    /// L'azione, sul filo principale (poche chiavi di UserDefaults); l'esito e lo stato tornano a schermo; una riga di
    /// registro per ogni azione che non e' «Aggiorna stato». Dopo «Rimetti» le impostazioni e la mappa rimesse entrano
    /// anche nel motore (se no il prossimo cambio di volume salverebbe sopra quelle di fabbrica che ha in memoria).
    /// A464 (par. 2.9, 2.11) — i byte messi da parte di impostazioni e pedale, in sola lettura.
    private var savedAsideText: String {
        let defaults = UserDefaults.standard
        let lines = SavedStateTestBench.asideLines(keys: Array(defaults.dictionaryRepresentation().keys)) {
            defaults.data(forKey: $0)
        }
        return "messi da parte:" + (lines.isEmpty ? " nessuno" : "\n" + lines.joined(separator: "\n"))
    }

    private func runSavedBench(_ action: SavedStateBenchAction) {
        let outcome = SavedStateTestBench.perform(action, in: UserDefaults.standard)
        if action == .restore, outcome.done {
            audioEngine.appSettings = AppSettings.load()
            audioEngine.midiLearnStore = MIDILearnStore.load()
        }
        savedBenchSnapshot = SavedStateTestBench.snapshot(UserDefaults.standard)
        guard action != .refresh else { return }
        savedBenchResult = outcome.text
        os_log("[Q-BEATS][PROVA-A462] azione:%{public}@ fatto:%d testo:%{public}@",
               log: .default, type: .default, SavedStateTestBench.code(action), outcome.done ? 1 : 0, outcome.text)
    }

    // MARK: - A462 SEGUITO-1 (par. 3) — il banco «BASI SUL TELEFONO»: legge e basta

    private var basesBenchText: String {
        if let report = basesBenchReport { return PhoneBaseBench.statusText(report) }
        return "Tocca «Aggiorna» per leggere la cartella delle basi."
    }

    /// Aspetta il caricamento, prende canzoni e cartella sul filo principale; la lettura della cartella, il confronto e
    /// le righe di registro girano fuori dal filo principale; lo stato torna qui.
    private func runBasesBench() {
        guard !basesBenchBusy else { return }
        basesBenchBusy = true
        Task { @MainActor in
            await QBeatsStore.shared.waitUntilLoaded()
            let songs = PhoneBaseBench.songs(QBeatsStore.shared.songs)
            let testDataLoaded = QBeatsStore.shared.testData.isLoaded
            let folder = QBeatsStore.shared.backtracksFolderURL
            basesBenchReport = await Task.detached(priority: .utility) { () -> PhoneBaseReport in
                let report = PhoneBaseBench.report(folder: PhoneBaseFiles.readFolder(folder), songs: songs,
                                                   testDataLoaded: testDataLoaded)
                for line in PhoneBaseBench.logLines(report) {
                    os_log("%{public}@", log: .default, type: .default, line)
                }
                return report
            }.value
            basesBenchBusy = false
        }
    }

    private func doLogExport() {
        guard !logExportBusy else { return }
        logExportBusy = true
        logExportFailed = false
        logExportNote = nil
        Task {
            do {
                // I dati dell'intestazione vengono da UIKit: si leggono sul main.
                let info = await MainActor.run { DebugLogExporter.currentInfo() }
                let outcome = try await DebugLogExporter.export(info: info)
                let seconds = String(format: "%.1f", outcome.seconds)
                await MainActor.run {
                    logExportBusy = false
                    logExportNote = "Scritte \(outcome.rows) righe in \(seconds) s · \(outcome.url.lastPathComponent)"
                    activeModal = .export(outcome.url)
                }
            } catch {
                await MainActor.run {
                    logExportBusy = false
                    logExportFailed = true
                    logExportNote = "Esportazione del registro fallita: \(error.localizedDescription)"
                }
            }
        }
    }

    private func handleImporterResult(_ result: Result<URL, Error>) {
        backupError = nil
        backupRefused = false
        switch result {
        case .success(let url):
            Task {
                // File scelto dal picker = security-scoped: va aperto prima di
                // leggerlo (parse fa unzip+read) e chiuso dopo l'await.
                let didAccess = url.startAccessingSecurityScopedResource()
                defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
                do {
                    let manifest = try await QBeatsBackupManager.parse(url)
                    await MainActor.run {
                        activeModal = .importReview(manifest)
                        os_log("[DebugView] Import parse OK: %d song(s)", log: .default, type: .default, manifest.songs.count)
                    }
                } catch {
                    await MainActor.run {
                        backupError = "Import fallito: \(error.localizedDescription)"
                        os_log("[DebugView] Import parse error: %{public}@", log: .default, type: .error, error.localizedDescription)
                    }
                }
            }
        case .failure(let err):
            backupError = "Selezione file fallita: \(err.localizedDescription)"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // A462 (mandato A462, par. 2.9 a) — il file da fuori arrivato con la pagina del Debug aperta: la riga.
                DebugFileNotOpenedNote()
                    .listRowInsets(EdgeInsets())

                // --- REGISTRO ESPORTATO DALL'APP (A402) ---
                SwiftUI.Section("Registro (TEST)") {
                    Button(action: { doLogExport() }) {
                        Label(logExportBusy ? "Lettura del registro…" : "Esporta registro",
                              systemImage: "doc.text")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.gray)
                    .disabled(logExportBusy)

                    if logExportBusy {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    }
                    if let note = logExportNote {
                        Text(note)
                            .font(.caption)
                            .foregroundColor(logExportFailed ? .red : .secondary)
                    }
                    Text("Rilegge le righe di registro dell'app e le salva in un file di testo: foglio di condivisione → AirDrop, \"Salva su File\" o Drive.")
                        .font(.caption2).foregroundColor(.secondary)
                }

                // --- BACKUP / RESTORE (.qbeats) — TEST device B7-A5c ---
                SwiftUI.Section("Backup / Restore (.qbeats · TEST)") {
                    Button(action: { activeModal = .backup }) {
                        Label("Export backup (.qbeats)", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)

                    Button(action: { showImporter = true }) {
                        Label("Import backup (.qbeats)", systemImage: "square.and.arrow.down")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)

                    if let err = backupError {
                        if backupRefused {
                            CatalogRefusalRow(text: err)
                        } else {
                            Text(err).foregroundColor(.red).font(.caption)
                        }
                    }
                    Text("Export → foglio di condivisione → \"Salva su File\". Poi Import → scegli il .qbeats da File.")
                        .font(.caption2).foregroundColor(.secondary)
                }

                // --- A443 SEGUITO-1 — PROVA DEI FILE DEL CATALOGO (solo DEBUG) ---
                // Mette da parte i file veri, rompe un file alla volta, mostra lo stato, rimette i file veri. Le
                // scritture passano fuori dal cancello apposta (Models/CatalogTestBench.swift).
                SwiftUI.Section("PROVA A443 · FILE DEL CATALOGO") {
                    Text(benchStatusText)
                        .font(.system(.caption2, design: .monospaced))
                    benchButton("Aggiorna stato", .refresh, enabled: benchAvailability.refresh)
                    benchButton("1 · Metti da parte i file veri", .setAside, enabled: benchAvailability.setAside)
                    benchButton("2a · songs.json vuoto", .breakFile(.songsEmpty),
                                enabled: benchAvailability.breaks[.songsEmpty] ?? false)
                    benchButton("2b · songs.json rotto", .breakFile(.songsBroken),
                                enabled: benchAvailability.breaks[.songsBroken] ?? false)
                    benchButton("2c · Togli setlists.json", .breakFile(.setlistsRemoved),
                                enabled: benchAvailability.breaks[.setlistsRemoved] ?? false)
                    benchButton("2d · backtracks.json rotto", .breakFile(.backtracksBroken),
                                enabled: benchAvailability.breaks[.backtracksBroken] ?? false)
                    // A464 (mandato A464, par. 2.9) — il temporaneo rimasto (par. 2.6).
                    benchButton("2e · Temporaneo rimasto", .breakFile(.leftoverTemporary),
                                enabled: benchAvailability.breaks[.leftoverTemporary] ?? false)
                    benchButton("3 · Rimetti i file veri", .restore, enabled: benchAvailability.restore)
                    benchButton("4 · Togli la copia", .removeCopy, enabled: benchAvailability.removeCopy)
                    // A464 (mandato A464, par. 2.9) — i due guasti a comando (Models/CatalogFaults.swift), ognuno valido una
                    // volta sola e poi spento da se'. Lo stato dice quale e' armato.
                    Text(faultsText)
                        .font(.system(.caption2, design: .monospaced))
                    Button("Guasto: il prossimo salvataggio fallisce") {
                        CatalogFaults.shared.armSaveFault()
                        faultsText = CatalogFaults.shared.statusText
                        os_log("[Q-BEATS][PROVA-A464] guasto armato:salvataggio", log: .default, type: .default)
                    }
                    Button("Guasto: alla prossima apertura la lettura di backtracks.json fallisce") {
                        CatalogFaults.shared.armBacktracksReadFault()
                        faultsText = CatalogFaults.shared.statusText
                        os_log("[Q-BEATS][PROVA-A464] guasto armato:lettura-backtracks", log: .default, type: .default)
                    }
                    // A464 SEGUITO 2 (16/12/2026; seguito 2, 2.3 e 2.4; risposta al fermo, 1.1) — tre guasti in piu'
                    // (Models/CatalogFaults.swift), ognuno valido una volta e poi spento da se'; i due delle basi uno per
                    // volta. Nessuno tocca un file vero.
                    Button("Guasto: il prossimo import del ripristino viene rifiutato") {
                        CatalogFaults.shared.armRestoreImportFault()
                        faultsText = CatalogFaults.shared.statusText
                        os_log("[Q-BEATS][PROVA-A464] guasto armato:import-del-ripristino", log: .default, type: .default)
                    }
                    Button("Guasto: la base della prima canzone che ne ha una risulta assente") {
                        CatalogFaults.shared.armMissingBaseFault()
                        faultsText = CatalogFaults.shared.statusText
                        os_log("[Q-BEATS][PROVA-A464] guasto armato:base-assente", log: .default, type: .default)
                    }
                    Button("Guasto: la copia della prossima base fallisce") {
                        CatalogFaults.shared.armBaseCopyFault()
                        faultsText = CatalogFaults.shared.statusText
                        os_log("[Q-BEATS][PROVA-A464] guasto armato:copia-della-base", log: .default, type: .default)
                    }
                    if let result = benchLog.lastText {
                        Text("\(benchLog.lastTime ?? "--:--:--") · \(result)").font(.caption)
                    }
                }
                .onAppear { runBench(.refresh) }
                // A443 seguito-2 (2.3): la conferma dei tasti 2a, 2b, 2c, 2d, 3 e 4.
                .confirmationDialog(benchPending.map(CatalogTestBenchLog.name) ?? "",
                                    isPresented: benchConfirmShown, titleVisibility: .visible,
                                    presenting: benchPending) { action in
                    Button(CatalogTestBenchLog.name(action), role: .destructive) { runBench(action) }
                    Button("Annulla", role: .cancel) { CatalogTestBenchLog.shared.recordCancel(action) }
                } message: { action in
                    Text(CatalogTestBenchLog.what(action))
                }

                // --- A462 (mandato A462, par. 2.9 b) — PROVA DI 6.6: IMPOSTAZIONI E PEDALE (solo DEBUG) ---
                // Mette da parte impostazioni e mappa del pedale sotto chiavi di prova, rompe le une o l'altra, le rimette
                // dalla copia. Dopo «Rompi…» si chiude Q-BEATS dal multitasking e si riapre: atteso l'avviso 6.6.
                SwiftUI.Section("PROVA A462 · IMPOSTAZIONI E PEDALE") {
                    Text(SavedStateTestBench.statusText(savedBenchSnapshot))
                        .font(.system(.caption2, design: .monospaced))
                    savedBenchButton(.refresh)
                    savedBenchButton(.setAside)
                    savedBenchButton(.breakSettings)
                    savedBenchButton(.breakPedal)
                    savedBenchButton(.restore)
                    // A464 (mandato A464, par. 2.9, 2.10, 2.11): un salvataggio leggibile con beatVolume 3.0, e i byte messi
                    // da parte di impostazioni e pedale (chiave, byte, data), in sola lettura.
                    savedBenchButton(.outOfRangeSettings)
                    Text(savedAsideText)
                        .font(.system(.caption2, design: .monospaced))
                    if let result = savedBenchResult {
                        Text(result).font(.caption)
                    }
                }
                .onAppear { runSavedBench(.refresh) }
                .confirmationDialog(savedBenchPending.map(SavedStateTestBench.name) ?? "",
                                    isPresented: savedBenchConfirmShown, titleVisibility: .visible,
                                    presenting: savedBenchPending) { action in
                    Button(SavedStateTestBench.name(action), role: .destructive) { runSavedBench(action) }
                    Button("Annulla", role: .cancel) {
                        os_log("[Q-BEATS][PROVA-A462] annullato azione:%{public}@",
                               log: .default, type: .default, SavedStateTestBench.code(action))
                    }
                } message: { action in
                    Text(SavedStateTestBench.what(action))
                }

                // --- A462 SEGUITO-1 (par. 3) — PROVA: LE BASI SUL TELEFONO (solo DEBUG) ---
                // Per ogni canzone con una base dice se il suo file c'e'; elenca i file che nessuna canzone nomina.
                SwiftUI.Section("PROVA A462 · BASI SUL TELEFONO") {
                    Text(basesBenchText)
                        .font(.system(.caption2, design: .monospaced))
                    Button("Aggiorna") { runBasesBench() }
                        .disabled(basesBenchBusy)
                }

                // --- INFO HARDWARE ---
                SwiftUI.Section("Stato Hardware") {
                    HStack {
                        Text("Modalità:")
                        Spacer()
                        Text(audioEngine.audioMode == .pro ? "PRO" : "BASE")
                            .bold()
                            .foregroundColor(audioEngine.audioMode == .pro ? .green : .orange)
                    }
                    HStack {
                        Text("Sample Rate:")
                        Spacer()
                        Text("\(Int(audioEngine.sampleRateInfo)) Hz")
                    }
                    HStack {
                        Text("Beat Corrente:")
                        Spacer()
                        Text(String(format: "%.2f", audioEngine.currentBeat))
                            .monospacedDigit()
                    }
                    HStack {
                        Text("BPM:")
                        Spacer()
                        Text(ScreenNumber.text(audioEngine.currentBPM, .tenth))   // A446 (seguito 1, par. 1; 144 A): prima `Int(audioEngine.currentBPM)`
                            .monospacedDigit()
                    }
                }

                // --- CONTROLLI MOTORE ---
                SwiftUI.Section("Controlli Motore") {
                    HStack {
                        Button(action: { 
                            os_log("[DebugView] Azione: Play", log: .default, type: .default)
                            audioEngine.start() 
                        }) {
                            Label("Play", systemImage: "play.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .disabled(audioEngine.isPlaying)

                        Spacer()

                        Button(action: { 
                            os_log("[DebugView] Azione: Stop", log: .default, type: .default)
                            audioEngine.stop() 
                        }) {
                            Label("Stop", systemImage: "stop.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                        .disabled(!audioEngine.isPlaying)
                    }

                    Button(action: {
                        os_log("[DebugView] Azione: handleStop", log: .default, type: .default)
                        audioEngine.handleStop()
                    }) {
                        Label("STOP", systemImage: "stop.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)

                    if case let .pausedAwaitingChoice(section, song) = audioEngine.playbackState {
                        Button(action: {
                            os_log("[DebugView] Azione: resumeFromCurrentSection", log: .default, type: .default)
                            audioEngine.resumeFromCurrentSection()
                        }) {
                            Text("Riprendi da \(section.isEmpty ? "sezione" : section)")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)

                        Button(action: {
                            os_log("[DebugView] Azione: restartFromBeginning", log: .default, type: .default)
                            audioEngine.restartFromBeginning()
                        }) {
                            Text("Dall'inizio\(song.isEmpty ? "" : " \(song)")")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.gray)
                    }

                    Button(role: .destructive, action: {
                        os_log("[DebugView] Azione: STOP EMERGENZA", log: .default, type: .error)
                        audioEngine.stopBacktrack()
                        audioEngine.stop()
                    }) {
                        Label("STOP EMERGENZA", systemImage: "exclamationmark.octagon.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }

                // --- SUBDIVISION (TEST) ---
                SwiftUI.Section("Subdivision (Test)") {
                    Picker("Suddivisione", selection: $subdivisionMultiplier) {
                        Text("Nessuna (1)").tag(1)
                        Text("Crome (2)").tag(2)
                        Text("Terzine (3)").tag(3)
                        Text("Semicrome (4)").tag(4)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: subdivisionMultiplier) { newValue in
                        os_log("[DebugView] Subdivision multiplier: %d", log: .default, type: .default, newValue)
                        audioEngine.setSubdivision(multiplier: UInt8(newValue), swingRatio: 0.5)
                    }
                }

                // --- MIXER 4 CANALI ---
                SwiftUI.Section("Mixer (Fase 1.4)") {
                    VolumeSlider(label: "Ch1 - Click", channelIndex: 1, audioEngine: audioEngine)
                    VolumeSlider(label: "Ch2 - Backtrack", channelIndex: 2, audioEngine: audioEngine)
                    
                    Group {
                        VolumeSlider(label: "Ch3 - Guide", channelIndex: 3, audioEngine: audioEngine)
                        VolumeSlider(label: "Ch4 - FX", channelIndex: 4, audioEngine: audioEngine)
                    }
                    .disabled(audioEngine.audioMode == .base)
                    .opacity(audioEngine.audioMode == .base ? 0.5 : 1.0)
                }

                // --- Sezione VOL ---
                SwiftUI.Section {
                    Text("CLICK VOLUMES").font(.caption).foregroundColor(.gray)
                    
                    HStack {
                        Text("Accent")
                        Slider(value: $audioEngine.appSettings.accentVolume, in: 0...1)
                    }
                    
                    HStack {
                        Text("Beat")
                        Slider(value: $audioEngine.appSettings.beatVolume, in: 0...1)
                    }
                    
                    HStack {
                        Text("Subdiv")
                        Slider(value: $audioEngine.appSettings.subdivVolume, in: 0...1)
                    }
                    
                    Toggle("Mute Click", isOn: $audioEngine.appSettings.clickMuted)
                }

                // --- TOGGLES ---
                SwiftUI.Section("Impostazioni") {
                    // A411 · SOLO-INERTE — il toggle passa dalla stessa regola d'accensione: mostra lo specchio
                    // (Link in rete) e il tocco la ricalcola, senza forzare niente (`debugLinkToggleTouched`).
                    Toggle("Ableton Link", isOn: Binding(
                        get: { audioEngine.linkEnabled },
                        set: {
                            os_log("[DebugView] Azione: Toggle Link %{public}@", log: .default, type: .default, $0 ? "ON" : "OFF")
                            audioEngine.debugLinkToggleTouched(requested: $0)
                        }
                    ))
                    
                    Toggle("Loop Sezione", isOn: Binding(
                        get: { sectionLoopEnabled },
                        set: { 
                            os_log("[DebugView] Azione: Toggle Loop Sezione %{public}@", log: .default, type: .default, $0 ? "ON" : "OFF")
                            sectionLoopEnabled = $0 
                        }
                    ))
                }

                // --- RIENTRO-P1 (A366) — PROVA A/B SUL TEMPO AL CONFINE DI SEZIONE (W2) ---
                // Strumento di misura per la decisione 9.1 (referto A364): acceso = oggi (il
                // Follower scrive il tempo su Link al proprio confine di sezione), spento = il
                // Follower salta quella scrittura. Tocca SOLO il Follower; nasce acceso a ogni
                // avvio dell'app e non si conserva. Tutta questa vista è `#if DEBUG`.
                SwiftUI.Section("RIENTRO-P1 · prova A/B") {
                    Toggle("Follower: tempo al confine (W2)", isOn: Binding(
                        get: { audioEngine.debugFollowerBoundaryTempoWrite },
                        set: { audioEngine.setDebugFollowerBoundaryTempoWrite($0) }
                    ))
                    Text("Acceso = comportamento di oggi. Spento = il Follower non scrive il tempo su Link al cambio di sezione. Direttore e Solo non cambiano. Torna acceso a ogni avvio dell'app.")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // --- A416 (21/10/2026) — USCITA AUDIO, PASSO 1: STRUMENTI (mandato «USCITA-AUDIO-PASSO-1», §2.5 e §2.6) ---
                // L'interruttore del campionatore del timbro (4-06), sulla forma di W2 qui sopra: nasce spento a ogni
                // avvio e non si conserva. I due pulsanti della prova della frequenza chiedono al sistema una frequenza
                // d'uscita (la preferita della sessione); il registro scrive chiesta e ottenuta. Testi del mandato.
                SwiftUI.Section("USCITA AUDIO · strumenti") {
                    Toggle("Campionatore del timbro (4-06)", isOn: Binding(
                        get: { audioEngine.debugStartStampSampler },
                        set: { audioEngine.setDebugStartStampSampler($0) }
                    ))
                    Text("Spento = di base. Acceso = una lettura di Link ogni 0,25 s e le righe contesto:campione nel registro. Torna spento a ogni avvio dell'app.")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Button("Prova frequenza: chiedi 44100 Hz") {
                        os_log("[DebugView] Azione: Prova frequenza 44100", log: .default, type: .default)
                        audioEngine.debugRequestPreferredSampleRate(44100)
                    }
                    Button("Prova frequenza: torna a 48000 Hz") {
                        os_log("[DebugView] Azione: Prova frequenza 48000", log: .default, type: .default)
                        audioEngine.debugRequestPreferredSampleRate(48000)
                    }
                    Text("Chiede al sistema una frequenza d'uscita diversa. Il sistema decide se darla: il registro scrive chiesta e ottenuta.")
                        .font(.caption)
                        .foregroundColor(.gray)
                    // --- A421 (24/10/2026) — USCITA AUDIO, PASSO 2a, PEZZO 2: il tocco «altoparlante» del Follower (mandato
                    // «USCITA AUDIO PASSO 2a PEZZO 2», par. 2.2 g). Nessuna grafica in questo pezzo: il tasto di CD chiamerà la
                    // stessa funzione. Testo in italiano, come chiede il mandato (che non dà il testo del tasto).
                    Button("Follower: usa l'altoparlante") {
                        os_log("[DebugView] Azione: Follower usa l'altoparlante", log: .default, type: .default)
                        audioEngine.followerSpeakerTapped()
                    }
                    Text("Follower muto perché l'uscita esterna manca: il click torna dall'altoparlante al primo «uno» di battuta almeno 0,3 s dopo il tocco. Nel ruolo Direttore o Solo non fa niente (una riga nel registro).")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // --- BACKTRACK ---
                SwiftUI.Section("Backtrack (Fase 1.3)") {
                    Button("Arm Test Backtrack") {
                        os_log("[DebugView] Azione: Arm Test Backtrack", log: .default, type: .default)
                        if let url = Bundle.main.url(forResource: "test_backtrack", withExtension: "mp3") {
                            audioEngine.armBacktrack(url: url)
                            audioEngine.addLog("Arming test_backtrack.mp3")
                        } else {
                            os_log("[DebugView] ERRORE: test_backtrack.mp3 non trovato", log: .default, type: .error)
                            audioEngine.addLog("ERRORE: file mancante")
                        }
                    }
                    
                    HStack {
                        Button("Play BT") {
                            os_log("[DebugView] Azione: Play Backtrack", log: .default, type: .default)
                            audioEngine.playBacktrack()
                        }
                        .buttonStyle(.bordered)
                        
                        Spacer()
                        
                        Button("Disarm") {
                            os_log("[DebugView] Azione: Disarm Backtrack", log: .default, type: .default)
                            audioEngine.disarmBacktrack()
                        }
                        .buttonStyle(.bordered)
                        .foregroundColor(.red)
                    }
                }

                // --- MIDI LEARN ---
                SwiftUI.Section("MIDI Learn (Fase 1.6)") {
                    Picker("Azione", selection: Binding(
                        get: { audioEngine.midiLearnPendingAction },
                        set: { _ in }
                    )) {
                        Text("—").tag(Optional<MIDIAction>.none)
                        ForEach(MIDIAction.allCases) { action in
                            Text(action.rawValue).tag(Optional(action))
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(audioEngine.midiLearnPendingAction != nil)

                    ForEach(MIDIAction.allCases) { action in
                        HStack {
                            Text(action.rawValue)
                                .font(.caption)
                            Spacer()
                            if let m = audioEngine.midiLearnStore.mapping(for: action) {
                                Text("\(m.type.rawValue.uppercased()) ch:\(m.channel) #\(m.number)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundColor(.green)
                            } else {
                                Text("—")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Button("LEARN") {
                                os_log("[DebugView] MIDI Learn avviato per %{public}@",
                                       log: .default, type: .default, action.rawValue)
                                audioEngine.midiLearnPendingAction = action
                                audioEngine.addLog("LEARN attivo: \(action.rawValue) — premi un controllo")
                            }
                            .buttonStyle(.bordered)
                            .tint(audioEngine.midiLearnPendingAction == action ? .orange : .blue)
                            .disabled(audioEngine.midiLearnPendingAction != nil &&
                                      audioEngine.midiLearnPendingAction != action)

                            Button("✕") {
                                audioEngine.midiLearnStore.removeMapping(for: action)
                                audioEngine.addLog("Mapping rimosso: \(action.rawValue)")
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                            .disabled(audioEngine.midiLearnStore.mapping(for: action) == nil)
                        }
                    }

                    if audioEngine.midiLearnPendingAction != nil {
                        Text("⏳ In attesa di evento MIDI...")
                            .font(.caption)
                            .foregroundColor(.orange)
                        Button("Annulla Learn") {
                            audioEngine.midiLearnPendingAction = nil
                            audioEngine.addLog("Learn annullato")
                        }
                        .buttonStyle(.bordered)
                        .tint(.gray)
                    }
                }

                // --- UX-2 DND REMINDER TEST ---
                SwiftUI.Section("UX-2 DND Reminder") {
                    Button("TEST DND Reminder") {
                        AudioEngine.shared.triggerDNDReminderIfNeeded()
                    }
                }

                // --- TEST BAR COUNTER ---
                #if DEBUG
                SwiftUI.Section("Test Bar Counter") {
                    Button("Sezione A — 8 battute") {
                        audioEngine.loadSection(beatsPerBar: audioEngine.beatsPerBar,
                                                repetitions: 8) { [weak audioEngine] in
                            audioEngine?.sectionEndedSubject.send()
                            audioEngine?.stop()
                        }
                    }
                    Button("Sezione B — 4 battute") {
                        audioEngine.loadSection(beatsPerBar: audioEngine.beatsPerBar,
                                                repetitions: 4) { [weak audioEngine] in
                            audioEngine?.sectionEndedSubject.send()
                            audioEngine?.stop()
                        }
                    }
                    Button("Loop infinito (∞)") {
                        audioEngine.loadSection(beatsPerBar: audioEngine.beatsPerBar,
                                                repetitions: -1) { }
                    }
                    Button("Reset (—)") {
                        audioEngine.loadSection(beatsPerBar: audioEngine.beatsPerBar,
                                                repetitions: 0) { }
                    }
                }
                #endif

                // --- TEST L1.b — Dati di prova ---
                #if DEBUG
                SwiftUI.Section("Test L1.b — Dati di prova") {
                    Text("Popola lo store in RAM con 2 songs + 1 show. Poi tap Q-Live → Play del transport.")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Button("Carica dati test L1.b") {
                        loadTestDataL1b()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                    Button("Carica dati test L2.b") {
                        loadTestDataL2b()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    Button("Carica dati test 110 Mono") {
                        loadTestData110Mono()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
                    Button("Carica dati test 110 Quad") {
                        loadTestData110Quad()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)
                    Button("Carica dati test BPM Quad") {
                        loadTestDataBpmQuad()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    Button("Carica dati test BPB Mixed") {
                        loadTestDataBpbMixed()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.mint)
                    Button("Carica dati test 3/4 Long") {
                        loadTestData34Long()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.brown)
                    Button("Carica dati test TD#17 Long") {
                        loadTestDataTD17Long()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                    // A386 · B2b — la scaletta del collaudo del 2D (5 canzoni da circa un minuto).
                    Group {
                        Button("Carica dati test COLLAUDO 2D") {
                            loadTestDataCollaudo2D()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.yellow)
                        // A397 · SOLO-G1-PEZZO-1-M2 — la scaletta del collaudo del player del Solo, Giro 1 (M1 + M2).
                        // (Nel `Group` col tasto del 2D: la sezione aveva già dieci figli.)
                        Button("Carica dati test COLLAUDO SOLO G1") {
                            loadTestDataCollaudoSoloG1()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        // A398 · SOLO-G1-PEZZO-1-M3 — la scaletta di prova dei veli: i cinque nomi della tavola i della REV18.
                        Button("Carica dati test COLLAUDO SOLO G1 VELI") {
                            loadTestDataCollaudoSoloG1Veli()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.teal)
                        // A401 — la scaletta di prova della Solo REV20: i nomi della sezione R e una canzone senza nome.
                        Button("Carica dati test COLLAUDO SOLO REV20") {
                            loadTestDataCollaudoSoloRev20()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.indigo)
                        // A403 — la scaletta di prova della Solo REV22: il nome lungo in testata e i nomi della sezione R.
                        Button("Carica dati test COLLAUDO SOLO REV22") {
                            loadTestDataCollaudoSoloRev22()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                        // A435 — le due scalette del collaudo di 3c-2 (mandato A435, par. 4 h): «D» sull'iPhone del
                        // Direttore, «F» sull'iPad del Follower. Stesse canzoni, diverse solo dove serve alla prova.
                        Button("Carica dati test COLLAUDO 3C-2 D (Direttore)") {
                            loadTestDataCollaudo3C2(follower: false)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                        Button("Carica dati test COLLAUDO 3C-2 F (Follower)") {
                            loadTestDataCollaudo3C2(follower: true)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        // A437 — la scaletta del collaudo di 3b (mandato A437, par. 4 f): per l'iPhone nel Solo; per C25 lo
                        // stesso iPhone da Direttore.
                        Button("Carica dati test COLLAUDO 3B") {
                            loadTestDataCollaudo3B()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                    }
                }
                #endif

                // --- LOG DI SISTEMA ---
                SwiftUI.Section("Log Eventi (Ultimi 10)") {
                    ForEach(audioEngine.debugLogs, id: \.self) { log in
                        Text(log)
                            .font(.system(.caption2, design: .monospaced))
                            .lineLimit(2)
                    }
                }
            }
            .navigationTitle("Debug Scaffolding")
            .navigationBarTitleDisplayMode(.inline)
            // Presentazione ancorata al List (contenitore stabile), NON alle
            // righe: il fileImporter + un unico .sheet(item:) per export/import.
            .fileImporter(isPresented: $showImporter, allowedContentTypes: qbeatsImportTypes) { result in
                handleImporterResult(result)
            }
            .sheet(item: $activeModal) { modal in
                switch modal {
                case .export(let url):
                    ActivitySheet(items: [url])
                case .importReview(let manifest):
                    ImportView(manifest: manifest, store: QBeatsStore.shared)
                case .backup:
                    BackupView(store: QBeatsStore.shared)
                }
            }
        }
    }

    #if DEBUG
    /// Popola QBeatsStore.shared con 2 canzoni + 1 setlist hardcoded per
    /// validazione L1.b multi-section. Nessuna persistenza, solo RAM.
    private func loadTestDataL1b() {
        os_log("[DebugView] Carica dati test L1.b", log: .default, type: .default)

        // Song A — 3 sezioni con cambio BPM e cambio time signature
        let intro  = SongSection(name: "Intro 100",  bpm: 100, beatsPerBar: 4, beatUnit: 4,
                                 repetitions: 12, notes: "", accentPattern: [2,1,1,1],
                                 subdivisionMultiplier: 1, swingRatio: 0.5)
        let verse  = SongSection(name: "Verse 120",  bpm: 120, beatsPerBar: 4, beatUnit: 4,
                                 repetitions: 3,  notes: "", accentPattern: [2,1,1,1],
                                 subdivisionMultiplier: 1, swingRatio: 0.5)
        let bridge = SongSection(name: "Bridge 3/4", bpm: 140, beatsPerBar: 3, beatUnit: 4,
                                 repetitions: 2,  notes: "", accentPattern: [2,1,1],
                                 subdivisionMultiplier: 1, swingRatio: 0.5)
        let songA = Song(id: UUID(), name: "Test Song A",
                         sections: [intro, verse, bridge],
                         countIn: 0, backtrackFilename: nil)

        // Song B — 2 sezioni
        let slow  = SongSection(name: "Slow 90",   bpm: 90,  beatsPerBar: 4, beatUnit: 4,
                                repetitions: 3,  notes: "", accentPattern: [2,1,1,1],
                                subdivisionMultiplier: 1, swingRatio: 0.5)
        let build = SongSection(name: "Build 110", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                                repetitions: 12, notes: "", accentPattern: [2,1,1,1],
                                subdivisionMultiplier: 1, swingRatio: 0.5)
        let songB = Song(id: UUID(), name: "Test Song B",
                         sections: [slow, build],
                         countIn: 0, backtrackFilename: nil)

        // Setlist
        let setlist = Setlist(id: UUID(), name: "Test Setlist L1.b",
                              date: Date(), songIDs: [songA.id, songB.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [songA, songB], setlists: [setlist]) }
    }

    /// Popola QBeatsStore.shared con 1 canzone × 4 sezioni in 4/4 puro per
    /// test Step 2.5 (γ): isolare l'effetto pre-roll del broadcast BPM dal
    /// mismatch quantum (3/4 vs 4/4 di SB). 3 cambi BPM con Δ diversi.
    private func loadTestDataL2b() {
        os_log("[DebugView] Carica dati test L2.b", log: .default, type: .default)

        let s1 = SongSection(name: "Sez 1 — 100", bpm: 100, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 4,  notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s2 = SongSection(name: "Sez 2 — 130", bpm: 130, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 6,  notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s3 = SongSection(name: "Sez 3 — 110", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 12, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s4 = SongSection(name: "Sez 4 — 140", bpm: 140, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 4,  notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song = Song(id: UUID(), name: "Test Song L2.b",
                        sections: [s1, s2, s3, s4],
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist L2.b",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// Test diagnostico 110 Mono — 1 sezione 110 BPM 4/4 × 45 misure (~98s).
    /// Isola se il drift intra-sezione osservato in L2.b Sez 110 è
    /// BPM-intrinsic (drifta anche standalone) o cambio-driven (sparisce
    /// senza cambi BPM precedenti). 45 misure scelte per amplificare un
    /// drift lineare ~4ms/s a ~390ms, ben oltre rumore di misura Audacity.
    private func loadTestData110Mono() {
        os_log("[DebugView] Carica dati test 110 Mono", log: .default, type: .default)

        let s1 = SongSection(name: "110 Mono", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 45, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song = Song(id: UUID(), name: "Test Song 110 Mono",
                        sections: [s1],
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist 110 Mono",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// Test diagnostico 110 Quad — 4 sezioni 110 BPM 4/4 × 7 misure ciascuna.
    /// Isola se le transizioni di sezione causano drift indipendentemente
    /// dal cambio di BPM (qui il BPM resta 110 in tutte le sezioni).
    /// Durata totale ~61s, paragonabile a L2.b (~54s).
    private func loadTestData110Quad() {
        os_log("[DebugView] Carica dati test 110 Quad", log: .default, type: .default)

        let s1 = SongSection(name: "110 Quad — 1", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s2 = SongSection(name: "110 Quad — 2", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s3 = SongSection(name: "110 Quad — 3", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s4 = SongSection(name: "110 Quad — 4", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song = Song(id: UUID(), name: "Test Song 110 Quad",
                        sections: [s1, s2, s3, s4],
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist 110 Quad",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// Test diagnostico BPM Quad — Strada A validazione T-BPM.
    /// 4 sezioni 4/4 × 7 misure ciascuna, BPM variabile: 100 → 130 → 110 → 140.
    /// Simmetria identica al 110 Quad (7 misure fisse, durata totale variabile
    /// con BPM) per confronto diretto. Sequenza scelta per testare:
    ///   T1 100→130 (+30 BPM ascendente)
    ///   T2 130→110 (-20 BPM discendente)
    ///   T3 110→140 (+30 BPM ascendente)
    /// Verifica broadcast Link atomic + DSP exchange BPM al downbeat di
    /// transizione. Soglia VERDE: offset SB→Q-B ≤5ms su tutti i downbeat,
    /// NON accumulativo (vs baseline pre-Strada-A).
    private func loadTestDataBpmQuad() {
        os_log("[DebugView] Carica dati test BPM Quad", log: .default, type: .default)

        let s1 = SongSection(name: "BPM Quad — 100", bpm: 100, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s2 = SongSection(name: "BPM Quad — 130", bpm: 130, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s3 = SongSection(name: "BPM Quad — 110", bpm: 110, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s4 = SongSection(name: "BPM Quad — 140", bpm: 140, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 7, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song = Song(id: UUID(), name: "Test Song BPM Quad",
                        sections: [s1, s2, s3, s4],
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist BPM Quad",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// Test diagnostico BPB Mixed — Strada A validazione T-BPB.
    /// 4 sezioni × 4 misure × 120 BPM costante, BPB variabile:
    /// 4/4 → 3/4 → 5/4 → 4/4 con accent pattern misti.
    /// Verifica:
    ///   - DSP atomic exchange BPB al downbeat (modulo % _beatsPerBar con NEW)
    ///   - metronome_schedule_accent_pattern_change (length variabile 3,4,5)
    ///   - link_engine_set_quantum aggiornato al downbeat
    ///   - SB segue il cambio metro senza staccarsi
    /// Soglia VERDE:
    ///   - cambio metro percepibile chiaro a ogni transizione
    ///   - accent in posizione giusta (beat 1 sempre + secondari come da pattern)
    ///   - SB resta in sync (no disconnect Link)
    ///   - nessun click "fantasma" dal pattern precedente
    private func loadTestDataBpbMixed() {
        os_log("[DebugView] Carica dati test BPB Mixed", log: .default, type: .default)

        // Sez 1: 4/4 con accent default (solo beat 1)
        let s1 = SongSection(name: "BPB Mixed — 4/4", bpm: 120, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 4, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        // Sez 2: 3/4 (length pattern shorter del precedente)
        let s2 = SongSection(name: "BPB Mixed — 3/4", bpm: 120, beatsPerBar: 3, beatUnit: 4,
                             repetitions: 4, notes: "", accentPattern: [2,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        // Sez 3: 5/4 con accent secondario al beat 4 (length pattern longer)
        let s3 = SongSection(name: "BPB Mixed — 5/4", bpm: 120, beatsPerBar: 5, beatUnit: 4,
                             repetitions: 4, notes: "", accentPattern: [2,1,1,2,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        // Sez 4: 4/4 con accent doppio (beat 1 e 3) — verifica pattern UI→DSP non-default
        let s4 = SongSection(name: "BPB Mixed — 4/4 alt", bpm: 120, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 4, notes: "", accentPattern: [2,1,2,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song = Song(id: UUID(), name: "Test Song BPB Mixed",
                        sections: [s1, s2, s3, s4],
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist BPB Mixed",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// Test diagnostico 3/4 Long — Prerequisito Item 5 TD #39 quantum mismatch 3/4.
    /// Setlist con sezione 3/4 di 16 battute (lunga abbastanza per mismatch progressivo)
    /// incastonata tra 2 sezioni 4/4 di 8 battute. BPM costante 100 in tutte e 3 le
    /// sezioni: isola l'effetto del cambio di time signature dal cambio di BPM.
    /// Step 0 del 25/05/2026 sera ha testato il 3/4 di L1.b ma con sezione di sole
    /// 2 battute — troppo corta per mismatch progressivo cross-device QB↔QB.
    /// Questa setlist permette di chiudere/riaprire TD #39 con dato conclusivo.
    private func loadTestData34Long() {
        os_log("[DebugView] Carica dati test 3/4 Long", log: .default, type: .default)

        let s1 = SongSection(name: "3/4 Long — 4/4 intro", bpm: 100, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 8,  notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s2 = SongSection(name: "3/4 Long — 3/4 main",  bpm: 100, beatsPerBar: 3, beatUnit: 4,
                             repetitions: 16, notes: "", accentPattern: [2,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let s3 = SongSection(name: "3/4 Long — 4/4 outro", bpm: 100, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 8,  notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song = Song(id: UUID(), name: "Test Song 3/4 Long",
                        sections: [s1, s2, s3],
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist 3/4 Long",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// Test diagnostico TD#17 Long — sessione lunga per riprodurre la perdita
    /// peer Link in foreground (RUN9, 11/06/2026: peer perso mid-play, app in
    /// primo piano, recovery solo con socket nuovo). 121 BPM costante, ciclo BPB
    /// 4/4 → 3/4 → 5/4 → 4/4 ripetuto 200 volte: 800 sezioni, ~8,8 ore, 799 cambi
    /// sezione (~uno ogni 40 s) per massimizzare la copertura del candidato
    /// "il processing del cambio sezione sul Direttore fa saltare il keepalive
    /// LinkKit". Durata estesa (15/06/2026, TD#17 step ②: 23→200 cicli) così la
    /// run a oltranza NON presidiata non raggiunge END SHOW nella finestra di
    /// cattura. Nessun requisito musicale: fixture diagnostica. Da compilare con
    /// QB_DIAG_SPY OFF per tenere magro il log del Direttore sulla sessione lunga.
    private func loadTestDataTD17Long() {
        os_log("[DebugView] Carica dati test TD#17 Long", log: .default, type: .default)

        // (nome, beatsPerBar, accentPattern, repetitions). Invariante: accentPattern.count == beatsPerBar.
        let cycle: [(String, UInt32, [UInt8], Int)] = [
            ("4/4", 4, [2, 1, 1, 1],    20),   // ~39,7 s
            ("3/4", 3, [2, 1, 1],       27),   // ~40,2 s
            ("5/4", 5, [2, 1, 1, 1, 1], 16),   // ~39,7 s
            ("4/4", 4, [2, 1, 1, 1],    20),   // ~39,7 s
        ]

        var sections: [SongSection] = []
        for c in 0..<200 {
            for (label, bpb, accent, reps) in cycle {
                sections.append(SongSection(name: "TD17 c\(c + 1) \(label)",
                                            bpm: 121, beatsPerBar: bpb, beatUnit: 4,
                                            repetitions: reps, notes: "",
                                            accentPattern: accent,
                                            subdivisionMultiplier: 1, swingRatio: 0.5))
            }
        }

        let song = Song(id: UUID(), name: "Test Song TD#17 Long",
                        sections: sections,
                        countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "Test Setlist TD#17 Long",
                              date: Date(), songIDs: [song.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song], setlists: [setlist]) }
    }

    /// A386 · B2b (30/09/2026) — LA SCALETTA DEL COLLAUDO DEL 2D: «COLLAUDO 2D», cinque canzoni
    /// di circa un minuto, countIn 0, BPM non interi (Costituzione §6: «testare sempre con BPM
    /// non interi (es. 121.0)» — quattro sul modello dell'esempio, uno davvero non intero).
    /// Durate con la semantica del motore: `bpm` = click al minuto, un click per unità di
    /// `beatsPerBar`; `beatUnit` non entra (il DSP conta `spb = sampleRate·60/bpm` per click,
    /// `MetronomeDSP.cpp`; `loadSection` totalizza `repetitions × beatsPerBar` battiti,
    /// `AudioEngine.loadSection`): durata = battute × beatsPerBar × 60 / bpm.
    ///   (1) 4/4 a 121, 30 battute = 59,5 s · (2) 4/4 a 141, 35 battute = 59,6 s ·
    ///   (3) 6/8 a 101, 17 battute = 60,6 s · (4) 4/4, 15 battute a 121 (29,8 s) + 11 a 91
    ///   (29,0 s) = 58,8 s · (5) 4/4 a 110,5, 28 battute = 60,8 s.
    /// Nomi corti (≤ 12 caratteri, una riga sul velo), col numero della canzone — B2b-BIS: la 3
    /// era «3 Charlie 6/8», 13 caratteri; ora «3 Charly 6/8», 12. Come le altre
    /// scalette di prova: `injectTestData` sostituisce il contenuto dello store e vive solo in
    /// RAM (sparisce al kill dell'app).
    private func loadTestDataCollaudo2D() {
        os_log("[DebugView] Carica dati test COLLAUDO 2D", log: .default, type: .default)

        let s1 = SongSection(name: "Uno 121", bpm: 121.0, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 30, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song1 = Song(id: UUID(), name: "1 Alfa 121", sections: [s1],
                         countIn: 0, backtrackFilename: nil)

        let s2 = SongSection(name: "Due 141", bpm: 141.0, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 35, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song2 = Song(id: UUID(), name: "2 Bravo 141", sections: [s2],
                         countIn: 0, backtrackFilename: nil)

        let s3 = SongSection(name: "Tre 6/8 101", bpm: 101.0, beatsPerBar: 6, beatUnit: 8,
                             repetitions: 17, notes: "", accentPattern: [2,1,1,2,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song3 = Song(id: UUID(), name: "3 Charly 6/8", sections: [s3],
                         countIn: 0, backtrackFilename: nil)

        let s4a = SongSection(name: "Prima 121", bpm: 121.0, beatsPerBar: 4, beatUnit: 4,
                              repetitions: 15, notes: "", accentPattern: [2,1,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let s4b = SongSection(name: "Seconda 91", bpm: 91.0, beatsPerBar: 4, beatUnit: 4,
                              repetitions: 11, notes: "", accentPattern: [2,1,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let song4 = Song(id: UUID(), name: "4 Delta 2sez", sections: [s4a, s4b],
                         countIn: 0, backtrackFilename: nil)

        let s5 = SongSection(name: "Cinque 110.5", bpm: 110.5, beatsPerBar: 4, beatUnit: 4,
                             repetitions: 28, notes: "", accentPattern: [2,1,1,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song5 = Song(id: UUID(), name: "5 Echo 110.5", sections: [s5],
                         countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "COLLAUDO 2D",
                              date: Date(), songIDs: [song1.id, song2.id, song3.id, song4.id, song5.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song1, song2, song3, song4, song5], setlists: [setlist]) }
    }

    /// A397 · SOLO-G1-PEZZO-1-M2 (06/10/2026) — LA SCALETTA DEL COLLAUDO DEL PLAYER DEL SOLO, GIRO 1: «COLLAUDO SOLO
    /// G1», cinque canzoni intorno al minuto, countIn 0, nessuna base, sul modello di «COLLAUDO 2D». Dentro: le
    /// metriche 7/8, 9/8, 11/8, 12/8, 6/4, 5/8 della lista chiusa (`TimeSignature.all`) più 4/4, 2/4 e 3/4; battute sui
    /// tre gradini del punto 107 (fino a 16; fra 17 e 32; 64); una sezione senza nome, non la prima della sua canzone
    /// (punto 109); un titolo più lungo di quanto tiene la testata (circa 20 caratteri a 24) e «Next song» (circa 11);
    /// una sezione col nome su due righe (punto 51); accenti: ogni sezione col 2 sul battito 1, il 7/8 come 2+2+3, il
    /// 5/8 come 2+3, il 9/8 e l'11/8 a gruppi di tre (accenti dentro la battuta), il 12/8 con lo 0 nel pattern (BOX5
    /// V54, decisione 8); BPM non interi (Costituzione §6: 180,5 · 160,5 · 110,5); una canzone con tre sezioni;
    /// l'ultima sezione dell'ultima canzone («Next» e «END SHOW»). Durate con la semantica del motore (come
    /// «COLLAUDO 2D»): battute × beatsPerBar × 60 / bpm.
    ///   (1) 7/8 a 161, 8 battute (20,9 s) + 9/8 a 180,5, 8 battute, senza nome (23,9 s) + 4/4 a 121, 6 battute
    ///       (11,9 s) = 56,7 s · (2) 2/4 a 128, 64 battute = 60,0 s · (3) 12/8 a 180, 10 battute (40,0 s) + 6/4 a 150,
    ///       8 battute (19,2 s) = 59,2 s · (4) 11/8 a 198, 8 battute (26,7 s) + 5/8 a 160,5, 18 battute (33,6 s) =
    ///       60,3 s · (5) 4/4 a 110,5, 16 battute (34,8 s) + 3/4 a 120, 16 battute (24,0 s) = 58,8 s.
    /// Vive in RAM e sparisce se l'app si chiude (`injectTestData` sostituisce il contenuto dello store).
    private func loadTestDataCollaudoSoloG1() {
        os_log("[DebugView] Carica dati test COLLAUDO SOLO G1", log: .default, type: .default)

        let s1a = SongSection(name: "Intro 7/8", bpm: 161.0, beatsPerBar: 7, beatUnit: 8,
                              repetitions: 8, notes: "", accentPattern: [2,1,2,1,2,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let s1b = SongSection(name: "", bpm: 180.5, beatsPerBar: 9, beatUnit: 8,
                              repetitions: 8, notes: "", accentPattern: [2,1,1,2,1,1,2,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let s1c = SongSection(name: "Chorus", bpm: 121.0, beatsPerBar: 4, beatUnit: 4,
                              repetitions: 6, notes: "", accentPattern: [2,1,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let song1 = Song(id: UUID(), name: "1 Alfa 7/8", sections: [s1a, s1b, s1c],
                         countIn: 0, backtrackFilename: nil)

        let s2 = SongSection(name: "Long Run 2/4", bpm: 128.0, beatsPerBar: 2, beatUnit: 4,
                             repetitions: 64, notes: "", accentPattern: [2,1],
                             subdivisionMultiplier: 1, swingRatio: 0.5)
        let song2 = Song(id: UUID(), name: "2 Bravo Sixty-Four Bars", sections: [s2],
                         countIn: 0, backtrackFilename: nil)

        let s3a = SongSection(name: "Groove 12/8", bpm: 180.0, beatsPerBar: 12, beatUnit: 8,
                              repetitions: 10, notes: "", accentPattern: [2,0,0,1,0,0,1,0,0,1,0,0],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let s3b = SongSection(name: "Bridge attenzione vai piano", bpm: 150.0, beatsPerBar: 6, beatUnit: 4,
                              repetitions: 8, notes: "", accentPattern: [2,1,1,1,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let song3 = Song(id: UUID(), name: "3 Charlie 12/8", sections: [s3a, s3b],
                         countIn: 0, backtrackFilename: nil)

        let s4a = SongSection(name: "Verse 11/8", bpm: 198.0, beatsPerBar: 11, beatUnit: 8,
                              repetitions: 8, notes: "", accentPattern: [2,1,1,2,1,1,2,1,1,2,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let s4b = SongSection(name: "Mid 5/8", bpm: 160.5, beatsPerBar: 5, beatUnit: 8,
                              repetitions: 18, notes: "", accentPattern: [2,1,2,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let song4 = Song(id: UUID(), name: "4 Delta 11/8", sections: [s4a, s4b],
                         countIn: 0, backtrackFilename: nil)

        let s5a = SongSection(name: "Outro 4/4", bpm: 110.5, beatsPerBar: 4, beatUnit: 4,
                              repetitions: 16, notes: "", accentPattern: [2,1,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let s5b = SongSection(name: "Coda", bpm: 120.0, beatsPerBar: 3, beatUnit: 4,
                              repetitions: 16, notes: "", accentPattern: [2,1,1],
                              subdivisionMultiplier: 1, swingRatio: 0.5)
        let song5 = Song(id: UUID(), name: "5 Echo", sections: [s5a, s5b],
                         countIn: 0, backtrackFilename: nil)

        let setlist = Setlist(id: UUID(), name: "COLLAUDO SOLO G1",
                              date: Date(), songIDs: [song1.id, song2.id, song3.id, song4.id, song5.id])

        Task { await QBeatsStore.shared.injectTestData(songs: [song1, song2, song3, song4, song5], setlists: [setlist]) }
    }

    /// === A435 (16/11/2026) — LA SCALETTA DI PROVA DEL COLLAUDO DI 3C-2 (mandato A435, par. 4 h) ===
    /// Due caricamenti: «COLLAUDO 3C-2 D» per l'iPhone del Direttore (`follower` falso) e «COLLAUDO 3C-2 F» per l'iPad
    /// del Follower. Le stesse sette canzoni, con gli stessi nomi, nello stesso ordine; diverse solo nel tempo di due
    /// sezioni (la 1 e la 2). countIn 0, nessuna base, accenti col 2 sul battito 1 (il 7/8 come [2,1,2,1,2,1,1]),
    /// suddivisione 1. Le durate: battute × battiti per battuta × 60 / tempo.
    /// ⚠️ RISCRITTO A435 · SEGUITO 3 (16/11/2026; seguito 3 di A435, par. 4; VERIFICA_REFEREE_A435_PEZZO-INTERO par. 3.3):
    /// la 2 e la 3 si sono scambiate. Prima l'ordine era «2 Same» (la «Verse» a 101,5) e poi «3 Other tempo» (la «Verse»
    /// a 141,5 sul Direttore e 131,5 sul Follower): il Play della 2 combaciava e abbassava il segno del silenzio, e al
    /// Play della 3 il confronto non si faceva, così il Play che non combacia non si vedeva. Stesse sezioni e stessi
    /// tempi, solo l'ordine e i nomi delle due canzoni; i numeri qui sotto sono ricalcolati per il nuovo ordine.
    ///   1 «1 Different»: «Verse» 4/4 a 121,5, 8 battute = 32 battiti (15,8 s); «Chorus» 4/4, 32 battute = 128
    ///     battiti: D a 124,5 (61,7 s), F a 120,5 (63,7 s). In tutto D 77,5 s, F 79,5 s. Il Play combacia (la prima
    ///     sezione è uguale); al «Chorus» il tempo della band non è quello dell'iPad: il conto non certo e il silenzio
    ///     (C15), e una ripartenza dell'iPad nel silenzio (C17).
    ///   2 «2 Other tempo»: «Verse» 4/4, 16 battute = 64 battiti: D a 141,5 (27,1 s), F a 131,5 (29,2 s). Il Play che
    ///     NON combacia, col segno ancora alto dalla 1: l'iPad resta zitto e sul velo della 2; allo Stop del Direttore
    ///     dopo la prima battuta arma la 3. Una falsa partenza del Direttore qui (Play e Stop entro la prima battuta,
    ///     4 battiti: 1,7 s a 141,5) lascia l'iPad sulla 2 (seguito 3 di A435, par. 3).
    ///   3 «3 Same»: «Verse» 4/4 a 101,5, 16 battute = 64 battiti (37,8 s). Il Play che combacia dopo una che non
    ///     combaciava: l'iPad riparte e il volume torna con l'avvio.
    ///   4 «4 Four changes»: «A» a 121,5, «B» a 91,5, «C» a 121,5, «D» a 91,5, «E» a 121,5, tutte 4/4 da 8 battute = 32
    ///     battiti (15,8 + 21,0 + 15,8 + 21,0 + 15,8 = 89,4 s). La prova dello scarto che si somma (B10, la riga
    ///     «scarto:»).
    ///   5 «5 Short meter»: «Intro 7/8» 7/8 a 161,5, 8 battute = 56 battiti (20,8 s); «Turn» 2/4 a 120,5, 1 battuta =
    ///     2 battiti (1,0 s); «Chorus» 4/4 a 121,5, 8 battute = 32 battiti (15,8 s). In tutto 37,6 s (C26).
    ///   6 «6 Limit A.2»: «Intro 7/8» 7/8 a 161,5, 8 battute (20,8 s); «Turn 1» e «Turn 2» 2/4 a 120,5, 1 battuta
    ///     l'una (1,0 s + 1,0 s); «Run» 2/4 a 120,5, 8 battute = 16 battiti (8,0 s). In tutto 30,8 s. Il limite scritto
    ///     di A.2 (due sezioni corte di seguito e poi lo stesso metro): atteso un «non certo» falso, e il silenzio.
    ///   7 «7 Long run»: «Run» 4/4 a 180,5, 400 battute = 1600 battiti (531,9 s, 8 min 52 s) (C24, C23).
    private func loadTestDataCollaudo3C2(follower: Bool) {
        let setlistName = follower ? "COLLAUDO 3C-2 F" : "COLLAUDO 3C-2 D"
        os_log("[DebugView] Carica dati test %{public}@", log: .default, type: .default, setlistName)
        func section(_ name: String, _ bpm: Double, _ beats: UInt32, _ unit: UInt32, _ bars: Int,
                     _ pattern: [UInt8]) -> SongSection {
            SongSection(name: name, bpm: bpm, beatsPerBar: beats, beatUnit: unit,
                        repetitions: bars, notes: "", accentPattern: pattern,
                        subdivisionMultiplier: 1, swingRatio: 0.5)
        }
        func song(_ name: String, _ sections: [SongSection]) -> Song {
            Song(id: UUID(), name: name, sections: sections, countIn: 0, backtrackFilename: nil)
        }
        let four: [UInt8] = [2, 1, 1, 1]
        let two: [UInt8] = [2, 1]
        let seven: [UInt8] = [2, 1, 2, 1, 2, 1, 1]
        let songs = [
            song("1 Different", [section("Verse", 121.5, 4, 4, 8, four),
                                 section("Chorus", follower ? 120.5 : 124.5, 4, 4, 32, four)]),
            song("2 Other tempo", [section("Verse", follower ? 131.5 : 141.5, 4, 4, 16, four)]),
            song("3 Same", [section("Verse", 101.5, 4, 4, 16, four)]),
            song("4 Four changes", [section("A", 121.5, 4, 4, 8, four),
                                    section("B", 91.5, 4, 4, 8, four),
                                    section("C", 121.5, 4, 4, 8, four),
                                    section("D", 91.5, 4, 4, 8, four),
                                    section("E", 121.5, 4, 4, 8, four)]),
            song("5 Short meter", [section("Intro 7/8", 161.5, 7, 8, 8, seven),
                                   section("Turn", 120.5, 2, 4, 1, two),
                                   section("Chorus", 121.5, 4, 4, 8, four)]),
            song("6 Limit A.2", [section("Intro 7/8", 161.5, 7, 8, 8, seven),
                                 section("Turn 1", 120.5, 2, 4, 1, two),
                                 section("Turn 2", 120.5, 2, 4, 1, two),
                                 section("Run", 120.5, 2, 4, 8, two)]),
            song("7 Long run", [section("Run", 180.5, 4, 4, 400, four)]),
        ]
        let setlist = Setlist(id: UUID(), name: setlistName, date: Date(), songIDs: songs.map { $0.id })
        Task { await QBeatsStore.shared.injectTestData(songs: songs, setlists: [setlist]) }
    }

    /// === A437 (18/11/2026) — LA SCALETTA DI PROVA DEL COLLAUDO DI 3B (mandato A437, par. 4 f) ===
    /// Un caricamento, «COLLAUDO 3B», per l'iPhone nel Solo (per C25 lo stesso iPhone da Direttore). Cinque canzoni, countIn
    /// 0, nessuna base, accenti col 2 sul battito 1 (il 7/8 come [2,1,2,1,2,1,1], il 6/8 come [2,1,1,1,1,1]), suddivisione
    /// 1. Le durate: battute × battiti per battuta × 60 / tempo.
    ///   1 «1 Two sections»: «Verse» 4/4 a 121,5, 16 battute = 64 battiti (31,6 s); «Chorus» 4/4 a 91,5, 16 battute = 64
    ///     battiti (42,0 s). In tutto 73,6 s. Per C6-C9: la ripresa a metà sezione, vicino alla fine di una sezione, a
    ///     cavallo del confine e del cambio di tempo.
    ///   2 «2 Six eight»: «Verse» 6/8 a 101,5, 16 battute = 96 battiti (56,7 s).
    ///   3 «3 Short»: «Verse» 4/4 a 131,5, 4 battute = 16 battiti (7,3 s). Per C21 (l'ultima battuta: la canzone finita) e
    ///     C22 (subito dopo il Play: il conto non certo).
    ///   4 «4 Slow»: «Verse» 4/4 a 71,5, 24 battute = 96 battiti (80,6 s). Per C19 e C20 (la pausa più lunga, con la cassa
    ///     Bluetooth).
    ///   5 «5 Odd meter»: «Intro» 7/8 a 161,5, 8 battute = 56 battiti (20,8 s); «Main» 4/4 a 121,5, 8 battute = 32 battiti
    ///     (15,8 s). In tutto 36,6 s. La ripresa a cavallo del cambio di metro.
    /// Vive in RAM e sparisce se l'app si chiude (`injectTestData` sostituisce il contenuto dello store).
    private func loadTestDataCollaudo3B() {
        os_log("[DebugView] Carica dati test COLLAUDO 3B", log: .default, type: .default)
        func section(_ name: String, _ bpm: Double, _ beats: UInt32, _ unit: UInt32, _ bars: Int,
                     _ pattern: [UInt8]) -> SongSection {
            SongSection(name: name, bpm: bpm, beatsPerBar: beats, beatUnit: unit,
                        repetitions: bars, notes: "", accentPattern: pattern,
                        subdivisionMultiplier: 1, swingRatio: 0.5)
        }
        func song(_ name: String, _ sections: [SongSection]) -> Song {
            Song(id: UUID(), name: name, sections: sections, countIn: 0, backtrackFilename: nil)
        }
        let four: [UInt8] = [2, 1, 1, 1]
        let six: [UInt8] = [2, 1, 1, 1, 1, 1]
        let seven: [UInt8] = [2, 1, 2, 1, 2, 1, 1]
        let songs = [
            song("1 Two sections", [section("Verse", 121.5, 4, 4, 16, four),
                                    section("Chorus", 91.5, 4, 4, 16, four)]),
            song("2 Six eight", [section("Verse", 101.5, 6, 8, 16, six)]),
            song("3 Short", [section("Verse", 131.5, 4, 4, 4, four)]),
            song("4 Slow", [section("Verse", 71.5, 4, 4, 24, four)]),
            song("5 Odd meter", [section("Intro", 161.5, 7, 8, 8, seven),
                                 section("Main", 121.5, 4, 4, 8, four)]),
        ]
        let setlist = Setlist(id: UUID(), name: "COLLAUDO 3B", date: Date(), songIDs: songs.map { $0.id })
        Task { await QBeatsStore.shared.injectTestData(songs: songs, setlists: [setlist]) }
    }

    /// A398 · SOLO-G1-PEZZO-1-M3 (07/10/2026) — «COLLAUDO SOLO G1 VELI» (decisione del referee, mandato M3 §3.11):
    /// cinque canzoni coi nomi, i tempi e le metriche della tavola «i · La regola su cinque nomi» della Solo REV18
    /// («Circuz» 121 4/4; «Verde Rame» 108 4/4; «Lontananza» 92 4/4; «Il cielo in una stanza» 84 3/4; «La canzone
    /// lunghissima che non finisce mai» 120 4/4), una sezione ciascuna, «Verse», 8 battute, accento sul battito 1
    /// ([2,1,1,1]; in 3/4 [2,1,1]); conto 0, nessuna base. Così la tavola dei cinque nomi del foglio diventa una prova
    /// sul telefono, valore per valore, sui veli (80 su due righe, 60, 64 su due righe, 48 coi puntini) e, con lo
    /// Stop, su H. Vive in RAM e sparisce se l'app si chiude (`injectTestData` sostituisce il contenuto dello store).
    private func loadTestDataCollaudoSoloG1Veli() {
        os_log("[DebugView] Carica dati test COLLAUDO SOLO G1 VELI", log: .default, type: .default)
        func song(_ name: String, bpm: Double, beats: UInt32, unit: UInt32, pattern: [UInt8]) -> Song {
            let section = SongSection(name: "Verse", bpm: bpm, beatsPerBar: beats, beatUnit: unit,
                                      repetitions: 8, notes: "", accentPattern: pattern,
                                      subdivisionMultiplier: 1, swingRatio: 0.5)
            return Song(id: UUID(), name: name, sections: [section], countIn: 0, backtrackFilename: nil)
        }
        let songs = [
            song("Circuz", bpm: 121.0, beats: 4, unit: 4, pattern: [2, 1, 1, 1]),
            song("Verde Rame", bpm: 108.0, beats: 4, unit: 4, pattern: [2, 1, 1, 1]),
            song("Lontananza", bpm: 92.0, beats: 4, unit: 4, pattern: [2, 1, 1, 1]),
            song("Il cielo in una stanza", bpm: 84.0, beats: 3, unit: 4, pattern: [2, 1, 1]),
            song("La canzone lunghissima che non finisce mai", bpm: 120.0, beats: 4, unit: 4, pattern: [2, 1, 1, 1]),
        ]
        let setlist = Setlist(id: UUID(), name: "COLLAUDO SOLO G1 VELI",
                              date: Date(), songIDs: songs.map { $0.id })
        Task { await QBeatsStore.shared.injectTestData(songs: songs, setlists: [setlist]) }
    }

    /// A401 (10/10/2026) — «COLLAUDO SOLO REV20» (mandato A401 §6): due canzoni, conto 0, nessuna base, accento sul
    /// battito 1 ([2,1,1,1]), tutto in 4/4. La prima, «Circuz» (il titolo degli schermi R del foglio), ha sei sezioni
    /// coi nomi della sezione R della Solo REV20, nell'ordine: «Verse» (R2: 68, una riga) · «Pre-Chorus» (R3: 68, due
    /// righe) · «Bridge attenzione vai piano» (R4 e, col Mixer aperto, R11: 53, tre righe; 16 battute per avere il
    /// tempo di aprire il Mixer) · «comincia il canto four three two one» (R9: 53, tre righe) · «entra la voce piano,
    /// quattro battute poi ritornello» (R10: 42, tre righe, coi puntini) · una sezione senza nome («Section 6», punto
    /// 109 e riga d: 68, una riga), a 110,5 (BPM non intero, Costituzione §6). La seconda canzone è senza nome («Song
    /// 2», punto 116): si legge dopo «Next song» all'ultima sezione della prima, sul velo e nel titolo di K. Tempi già
    /// usati nelle scalette di prova: 121 e 110,5 in 4/4 («COLLAUDO SOLO G1»), 120 in 4/4 («COLLAUDO SOLO G1 VELI»).
    /// Durate (battute × beatsPerBar × 60 / bpm): (1) 8 + 8 + 16 + 8 + 8 battute a 121 (95,2 s) + 8 a 110,5 (17,4 s)
    /// = 112,6 s · (2) 8 battute a 120 = 16,0 s. Vive in RAM e sparisce se l'app si chiude (`injectTestData`
    /// sostituisce il contenuto dello store).
    private func loadTestDataCollaudoSoloRev20() {
        os_log("[DebugView] Carica dati test COLLAUDO SOLO REV20", log: .default, type: .default)
        func section(_ name: String, bpm: Double, bars: Int) -> SongSection {
            SongSection(name: name, bpm: bpm, beatsPerBar: 4, beatUnit: 4,
                        repetitions: bars, notes: "", accentPattern: [2, 1, 1, 1],
                        subdivisionMultiplier: 1, swingRatio: 0.5)
        }
        let song1 = Song(id: UUID(), name: "Circuz",
                         sections: [
                            section("Verse", bpm: 121.0, bars: 8),
                            section("Pre-Chorus", bpm: 121.0, bars: 8),
                            section("Bridge attenzione vai piano", bpm: 121.0, bars: 16),
                            section("comincia il canto four three two one", bpm: 121.0, bars: 8),
                            section("entra la voce piano, quattro battute poi ritornello", bpm: 121.0, bars: 8),
                            section("", bpm: 110.5, bars: 8),
                         ],
                         countIn: 0, backtrackFilename: nil)
        let song2 = Song(id: UUID(), name: "",
                         sections: [section("Verse", bpm: 120.0, bars: 8)],
                         countIn: 0, backtrackFilename: nil)
        let setlist = Setlist(id: UUID(), name: "COLLAUDO SOLO REV20",
                              date: Date(), songIDs: [song1.id, song2.id])
        Task { await QBeatsStore.shared.injectTestData(songs: [song1, song2], setlists: [setlist]) }
    }

    /// A403 (11/10/2026) — «COLLAUDO SOLO REV22» (mandato A403 §5): due canzoni, conto 0, nessuna base, accento sul
    /// battito 1 ([2,1,1,1]), tutto in 4/4. La prima si chiama «La canzone lunghissima che non finisce mai» (Solo
    /// REV22, punto 118 e schermo N3: nella testata di K esce a 17 coi puntini alla fine) e ha le stesse sei sezioni,
    /// tempi e battute della prima canzone di «COLLAUDO SOLO REV20»: «Verse» · «Pre-Chorus» · «Bridge attenzione vai
    /// piano» (16 battute) · «comincia il canto four three two one» · «entra la voce piano, quattro battute poi
    /// ritornello» · una sezione senza nome («Section 6») a 110,5; le altre a 121, 8 battute. Con la regola B (punto
    /// 119) escono a 68 su una riga, 68 su due, 68 su tre, 57 su tre, 42 su tre coi puntini e 68 su una riga. La
    /// seconda canzone è senza nome («Song 2», punto 116), come nel tasto REV20. Il nome dello show, «COLLAUDO SOLO
    /// REV22», nella testata dei veli esce a 21, intero. Durate come nel tasto REV20: 112,6 s e 16,0 s. Vive in RAM e
    /// sparisce se l'app si chiude (`injectTestData` sostituisce il contenuto dello store).
    /// ⚠️ A403 · seguito 1 (11/10/2026): «due canzoni» qui sopra è storia, sono tre. La terza si chiama «Sagra del
    /// Tortellino Castelfranco Emilia» e ha una sezione «Verse» a 120, 8 battute (16,0 s), come la seconda. Coi primi
    /// due titoli il taglio alla parola e quello al carattere danno la stessa scritta; con questo no: in K la testata
    /// deve dire «Sagra del Tortellino Castelfra…» (al carattere) e non «Sagra del Tortellino…» (alla parola).
    private func loadTestDataCollaudoSoloRev22() {
        os_log("[DebugView] Carica dati test COLLAUDO SOLO REV22", log: .default, type: .default)
        func section(_ name: String, bpm: Double, bars: Int) -> SongSection {
            SongSection(name: name, bpm: bpm, beatsPerBar: 4, beatUnit: 4,
                        repetitions: bars, notes: "", accentPattern: [2, 1, 1, 1],
                        subdivisionMultiplier: 1, swingRatio: 0.5)
        }
        let song1 = Song(id: UUID(), name: "La canzone lunghissima che non finisce mai",
                         sections: [
                            section("Verse", bpm: 121.0, bars: 8),
                            section("Pre-Chorus", bpm: 121.0, bars: 8),
                            section("Bridge attenzione vai piano", bpm: 121.0, bars: 16),
                            section("comincia il canto four three two one", bpm: 121.0, bars: 8),
                            section("entra la voce piano, quattro battute poi ritornello", bpm: 121.0, bars: 8),
                            section("", bpm: 110.5, bars: 8),
                         ],
                         countIn: 0, backtrackFilename: nil)
        let song2 = Song(id: UUID(), name: "",
                         sections: [section("Verse", bpm: 120.0, bars: 8)],
                         countIn: 0, backtrackFilename: nil)
        let song3 = Song(id: UUID(), name: "Sagra del Tortellino Castelfranco Emilia",
                         sections: [section("Verse", bpm: 120.0, bars: 8)],
                         countIn: 0, backtrackFilename: nil)
        let setlist = Setlist(id: UUID(), name: "COLLAUDO SOLO REV22",
                              date: Date(), songIDs: [song1.id, song2.id, song3.id])
        Task { await QBeatsStore.shared.injectTestData(songs: [song1, song2, song3], setlists: [setlist]) }
    }
    #endif
}

struct VolumeSlider: View {
    let label: String
    let channelIndex: Int
    @ObservedObject var audioEngine: AudioEngine

    var body: some View {
        VStack(alignment: .leading) {
            let volume = (channelIndex > 0 && channelIndex <= audioEngine.channelVolumes.count) ? audioEngine.channelVolumes[channelIndex - 1] : 0.0
            
            HStack {
                Text(label)
                Spacer()
                Text("\(Int(volume * 100))%")
                    .font(.caption.monospacedDigit())
            }
            Slider(value: Binding(
                get: { volume },
                set: { 
                    os_log("[DebugView] Azione: Volume Ch%d = %f", log: .default, type: .default, channelIndex, $0)
                    audioEngine.setChannelVolume(channelIndex, volume: $0) 
                }
            ), in: 0...1)
        }
        .padding(.vertical, 4)
    }
}

struct DebugToolbarModifier: ViewModifier {
    @State private var showDebug = false
    func body(content: Content) -> some View {
        content
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showDebug = true } label: {
                        Image(systemName: "ladybug").foregroundColor(.red)
                    }
                }
            }
            .sheet(isPresented: $showDebug) { DebugView().testDataStrip(on: .appSheet) }   // A448: la striscia
    }
}

/// A443 SEGUITO-2 (28/11/2026, par. 2.3) — lo strumento di prova dei file del catalogo: l'ultimo esito con la sua ora,
/// a vita di processo (non lo @State della vista: resta chiudendo e riaprendo il Debug, finche' l'app non si chiude),
/// e la riga di registro di ogni azione confermata, nella forma delle righe del negozio (Store/QBeatsStore.swift).
@MainActor
final class CatalogTestBenchLog: ObservableObject {
    static let shared = CatalogTestBenchLog()

    @Published private(set) var lastText: String? = nil
    @Published private(set) var lastTime: String? = nil

    private let clock: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()

    private init() {}

    /// Un'azione fatta (non «Aggiorna stato»): l'esito, l'ora e la riga di registro.
    func record(_ action: CatalogTestBenchAction, _ outcome: CatalogTestBenchOutcome) {
        lastText = outcome.text
        lastTime = clock.string(from: Date())
        os_log("[Q-BEATS][PROVA-A443] azione:%{public}@ fatto:%d testo:%{public}@",
               log: .default, type: .default, Self.code(action), outcome.done ? 1 : 0, outcome.text)
    }

    /// «Annulla» nella conferma.
    func recordCancel(_ action: CatalogTestBenchAction) {
        os_log("[Q-BEATS][PROVA-A443] annullato azione:%{public}@",
               log: .default, type: .default, Self.code(action))
    }

    /// Le azioni che chiedono la conferma: tutte, salvo «Aggiorna stato» e «1».
    nonisolated static func needsConfirmation(_ action: CatalogTestBenchAction) -> Bool {
        switch action {
        case .refresh, .setAside: return false
        case .breakFile, .restore, .removeCopy: return true
        }
    }

    /// La sigla dell'azione nella riga di registro.
    nonisolated static func code(_ action: CatalogTestBenchAction) -> String {
        switch action {
        case .refresh: return "aggiorna"
        case .setAside: return "1"
        case .breakFile(.songsEmpty): return "2a"
        case .breakFile(.songsBroken): return "2b"
        case .breakFile(.setlistsRemoved): return "2c"
        case .breakFile(.backtracksBroken): return "2d"
        case .breakFile(.leftoverTemporary): return "2e"
        case .restore: return "3"
        case .removeCopy: return "4"
        }
    }

    /// Il nome dell'azione, come sul suo tasto.
    nonisolated static func name(_ action: CatalogTestBenchAction) -> String {
        switch action {
        case .refresh: return "Aggiorna stato"
        case .setAside: return "1 · Metti da parte i file veri"
        case .breakFile(.songsEmpty): return "2a · songs.json vuoto"
        case .breakFile(.songsBroken): return "2b · songs.json rotto"
        case .breakFile(.setlistsRemoved): return "2c · Togli setlists.json"
        case .breakFile(.backtracksBroken): return "2d · backtracks.json rotto"
        case .breakFile(.leftoverTemporary): return "2e · Temporaneo rimasto"
        case .restore: return "3 · Rimetti i file veri"
        case .removeCopy: return "4 · Togli la copia"
        }
    }

    /// La riga della conferma su che cosa fa l'azione.
    nonisolated static func what(_ action: CatalogTestBenchAction) -> String {
        switch action {
        case .refresh: return "Rilegge lo stato dei file."
        case .setAside: return "Copia i file veri in \(CatalogTestBench.copyFolderName)."
        case .breakFile(.songsEmpty): return "songs.json diventa un file di 0 byte."
        case .breakFile(.songsBroken): return "songs.json diventa un file con un JSON non valido."
        case .breakFile(.setlistsRemoved): return "setlists.json si toglie dalla cartella dei dati."
        case .breakFile(.backtracksBroken): return "backtracks.json diventa un file con un JSON non valido."
        case .breakFile(.leftoverTemporary): return "songs.json si toglie e il suo contenuto va in un temporaneo «.songs.json.<UUID>.tmp». Alla riapertura deve tornare al suo posto, senza L1."
        case .restore: return "Le modifiche fatte durante la prova si perdono. Tornano anche la cartella delle basi com'era a «1» e si tolgono le cartelle di MessiDaParte nate dopo «1»."
        case .removeCopy: return "Si toglie la copia \(CatalogTestBench.copyFolderName); i file di adesso restano."
        }
    }
}

/// A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026; mandato A462, par. 2.9 a) — solo nelle build DEBUG: «la pagina del Debug
/// e' aperta» (la copertura di UI/HomeRootView.swift, con tutto quello che si apre da li'), nel modo di
/// `ImportSheetPresence` (QBeatsApp.swift). Con la pagina aperta un file `.qbeats` arrivato da fuori non si apre e non va
/// in coda dietro la pagina (prova del 13/12: il foglio dell'import compariva ~20 minuti dopo, all'uscita dal Debug):
/// `QBeatsApp` lo legge prima di leggere il file, e alza la riga. La riga cade quando la pagina si chiude. Solo sul filo
/// principale.
final class DebugPagePresence: ObservableObject {
    static let shared = DebugPagePresence()

    /// La riga, in italiano come le altre del Debug (decisione del referee: il Debug e' uno strumento di prova).
    static let fileNotOpenedText = "File da fuori non aperto: chiudi il Debug e riaprilo."

    @Published private(set) var isOpen = false
    @Published private(set) var fileNotOpened = false

    private init() {}

    /// Lo scrive la Home, col valore nuovo di `showDebug`.
    func setOpen(_ open: Bool) {
        isOpen = open
        if !open { fileNotOpened = false }
    }

    /// Un file da fuori e' arrivato con la pagina aperta e non e' stato aperto.
    func noteFileNotOpened() {
        fileNotOpened = true
    }
}

/// A462 (par. 2.9 a) — la riga «File da fuori non aperto: chiudi il Debug e riaprilo.»: si vede solo finche' il segno e'
/// alto. La mostrano la copertura del Debug (UI/HomeRootView.swift, in fondo) e la lista del Debug (in testa).
struct DebugFileNotOpenedNote: View {
    @ObservedObject private var page = DebugPagePresence.shared

    var body: some View {
        if page.fileNotOpened {
            Text(DebugPagePresence.fileNotOpenedText)
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Color.yellow)
        }
    }
}
#endif
