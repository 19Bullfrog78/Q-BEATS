import SwiftUI
import os

struct ImportView: View {
    let manifest: BackupManifest
    @ObservedObject var store: QBeatsStore
    @Environment(\.dismiss) private var dismiss

    @State private var importSettings: Bool
    @State private var selectedSongIDs: Set<UUID>
    @State private var selectedSetlistIDs: Set<UUID>
    @State private var includeAudio: Bool
    @State private var isImporting = false
    @State private var importResult: ImportResult? = nil
    @State private var importError: String? = nil
    /// A448 (par. 2.8): l'errore e' un rifiuto del negozio (I1, I3, 4.2): la riga porta il divieto a sinistra.
    @State private var importErrorIsRefusal = false
    /// A443 (28/11/2026, par. 2.7) — dopo I1 «Import» resta spento: la cartella dell'archivio e' gia' tolta; il foglio
    /// si chiude con «Cancel» e l'import si rifa' riaprendo il file.
    /// ⚠️ CORRETTO A464 — «la cartella dell'archivio e' gia' tolta» non e' piu' vero (par. 2.4: resta finche' il foglio e'
    /// aperto, per il tasto sotto I1); «Import» resta spento perche' la libreria non e' caricata.
    @State private var importRefused = false
    /// A464 (mandato A464, par. 2.1; CD006 _3, I1 e 131 A) — il rifiuto dell'import, per il tasto sotto I1.
    @State private var refusal: CatalogAccessError? = nil
    /// A464 (par. 2.1 a, 2.4) — il ripristino in corso e il suo risultato.
    @ObservedObject private var restoreSession = LibraryRestoreSession.shared

    init(manifest: BackupManifest, store: QBeatsStore) {
        self.manifest = manifest
        self.store = store
        _importSettings = State(initialValue: manifest.hasSettings)
        _selectedSongIDs = State(initialValue: Set(manifest.songs.map(\.song.id)))
        _selectedSetlistIDs = State(initialValue: Set(manifest.setlists.map(\.setlist.id)))
        _includeAudio = State(initialValue: manifest.songs.contains { $0.audioFilename != nil })
    }

    private var canImport: Bool {
        !selectedSongIDs.isEmpty || !selectedSetlistIDs.isEmpty || importSettings
    }

    var body: some View {
        NavigationStack {
            // A464 (par. 2.1 a): il risultato di un ripristino di questo backup, col titolo «Library restored».
            if let restored = restoreSession.result(for: manifest) {
                resultView(restored, restored: true)
            } else if let result = importResult {
                resultView(result, restored: false)
            } else {
                Form {
                    SwiftUI.Section {
                        HStack {
                            Text("Exported on")
                            Spacer()
                            Text(manifest.exportedAt, style: .date).foregroundColor(.secondary)
                        }
                    }

                    if manifest.hasSettings {
                        SwiftUI.Section("Settings") {
                            Toggle("App settings", isOn: $importSettings)
                        }
                    }

                    SwiftUI.Section("Songs (\(manifest.songs.count))") {
                        if manifest.songs.isEmpty {
                            Text("No songs in backup").foregroundColor(.secondary).font(.caption)
                        } else {
                            ForEach(manifest.songs, id: \.song.id) { entry in
                                HStack {
                                    Image(systemName: selectedSongIDs.contains(entry.song.id)
                                          ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(selectedSongIDs.contains(entry.song.id)
                                                         ? .accentColor : .secondary)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(CatalogDeletion.songName(entry.song)) // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.2) «Untitled song», solo a schermo. ⚠️ CORRETTO A464 seguito 3 — prima: «Text(entry.song.name)».
                                        if entry.audioFilename != nil {
                                            Text("Include audio").font(.caption2).foregroundColor(.secondary)
                                        }
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    if selectedSongIDs.contains(entry.song.id) {
                                        selectedSongIDs.remove(entry.song.id)
                                    } else {
                                        selectedSongIDs.insert(entry.song.id)
                                    }
                                }
                            }
                        }
                    }

                    SwiftUI.Section("Shows (\(manifest.setlists.count))") {
                        if manifest.setlists.isEmpty {
                            Text("No shows in backup").foregroundColor(.secondary).font(.caption)
                        } else {
                            ForEach(manifest.setlists, id: \.setlist.id) { entry in
                                CheckRow(
                                    label: CatalogDeletion.showName(entry.setlist), // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.2) «Untitled show», solo a schermo. ⚠️ CORRETTO A464 seguito 3 — prima: «label: entry.setlist.name».
                                    isSelected: selectedSetlistIDs.contains(entry.setlist.id)
                                ) {
                                    if selectedSetlistIDs.contains(entry.setlist.id) {
                                        selectedSetlistIDs.remove(entry.setlist.id)
                                    } else {
                                        selectedSetlistIDs.insert(entry.setlist.id)
                                    }
                                }
                            }
                        }
                    }

                    if manifest.songs.contains(where: { $0.audioFilename != nil }) {
                        SwiftUI.Section {
                            Toggle("Include audio", isOn: $includeAudio)
                        }
                    }

                    if let err = importError {
                        SwiftUI.Section {
                            if importErrorIsRefusal {
                                CatalogRefusalRow(text: err)
                                // A464 (mandato A464, par. 2.1; CD006 _3, I1, 131 A) — sotto la riga di I1, il tasto che
                                // fa la strada (a) col file gia' aperto: dritto alla conferma. Un tasto del foglio di sistema,
                                // col blu dei tasti del foglio, come «Import». Solo per I1 (la libreria non caricata).
                                if refusal == .importRefused {
                                    Button(CatalogText.restoreFromThisBackup) {
                                        store.askRestore(manifest: manifest, origin: .importSheet)
                                    }
                                    .disabled(restoreSession.isRestoring(manifest))
                                }
                            } else {
                                Text(err).foregroundColor(.red).font(.caption)
                            }
                        }
                    }
                }
                .navigationTitle("Import backup")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        // A443 (par. 2.7) — spento mentre l'import gira, come «Import».
                        Button("Cancel") { dismiss() }
                            .disabled(isImporting || restoreSession.isRestoring(manifest))
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: doImport) {
                            if isImporting {
                                ProgressView()
                            } else {
                                Text("Import")
                            }
                        }
                        .disabled(isImporting || !canImport || importRefused)
                    }
                }
            }
        }
        .testDataStrip(on: .appSheet)   // A448: la striscia dei dati di prova, da qualunque parte si apra il foglio
        // A443 (par. 2.7) — mentre l'import gira il foglio non si chiude trascinandolo in giu' («a user can dismiss a
        // sheet by dragging it down», iOS 15.0 e dopo,
        // https://developer.apple.com/documentation/swiftui/view/interactivedismissdisabled(_:)), cosi' il risultato
        // non si perde chiudendo il foglio a meta'.
        .interactiveDismissDisabled(isImporting || restoreSession.isRestoring(manifest))
        // A464 (mandato A464, par. 2.4) — la cartella estratta vive quanto il foglio: si toglie quando il foglio si chiude,
        // in ogni modo («Cancel», trascinandolo, «Close» dopo il risultato). Prima la toglieva `importSelected`, anche
        // dopo I1, e quel backup non si poteva piu' rimettere dal foglio.
        .onDisappear {
            QBeatsBackupManager.removeExtracted(manifest, where: "foglio-chiuso")
            restoreSession.sheetClosed(manifest)
        }
    }

    // A445 (29/11/2026; mandato A445, par. 2.4 e 2.8; CD006 _3, 3.1, 3.2 e 133; il foglio, sezione D2) — il risultato:
    // in cima il gruppo delle canzoni non importate (triangolo e testo ambra, `QStageTheme.amber` = #f5b820, il valore di
    // CD006 §2), poi le righe di oggi; sotto la riga degli show le righe degli show accorciati. «Nothing imported» col
    // triangolo ambra al posto del segno verde quando non e' entrato niente. Il foglio resta quello di sistema, col
    // carattere di iOS (CD006 §2, regola 8): le righe nuove usano i caratteri di sistema come le vicine, e crescono col
    // testo grande come loro.
    // A472 (22/12/2026; mandato A472, par. 2.8; CD006 _3, 6.4; CD011 §2.2) — sotto la riga delle canzoni e sotto quella degli
    // show, quante ne ha sostituite il backup; le basi si chiamano «backing tracks», e sotto quelle entrate ci sono quelle
    // non entrate, coi nomi delle canzoni. Le parole e quali righe ci sono: `ImportResultLines`.
    @ViewBuilder
    private func resultView(_ result: ImportResult, restored: Bool) -> some View {
        let lines = result.lines
        VStack(spacing: 24) {
            if result.nothingImported {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 64))
                    .foregroundColor(QStageTheme.amber)
                Text(AdmissibilityText.nothingImported)
                    .font(.headline)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.green)
                // A464 (mandato A464, par. 2.1 a; CD006 _3, 6.1 a): dopo un ripristino, «Library restored».
                Text(restored ? CatalogText.libraryRestoredTitle : "Import complete")
                    .font(.headline)
            }
            List {
                // A445 (3.1) — le canzoni fuori misura (A472, par. 2.1 a: scelte o no): il gruppo, poi per ognuna il nome e la prima
                // violazione (« · +N more» se ce ne sono altre), rientrate.
                if !result.rejectedSongs.isEmpty {
                    Label {
                        Text(AdmissibilityText.songsNotImported(result.rejectedSongs.count))
                            .foregroundColor(QStageTheme.amber)
                    } icon: {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(QStageTheme.amber)
                    }
                    ForEach(Array(result.rejectedSongs.enumerated()), id: \.offset) { _, rejected in
                        VStack(alignment: .leading, spacing: 2) {
                            // A472 (22/12/2026; mandato A472, par. 2.9) — un nome vuoto o di soli spazi e' «Untitled song».
                            // ⚠️ CORRETTO A472 — prima: «Text(rejected.name)».
                            Text(rejected.displayName)
                            // A446 (CD007 _2 §2.5; mandato A446, par. 2.4) — la seconda riga va a capo solo dopo un «·»
                            // (`AdmissibilityWrappedLine`, in UI/QStage/SongListView.swift), col testo grande come prima.
                            AdmissibilityWrappedLine(line: rejected.line)
                                .font(.footnote)
                                .foregroundColor(QStageTheme.amber)
                        }
                        .padding(.leading, 34)
                    }
                }
                // A443 (par. 2.7) — I2: l'import e' entrato ma il salvataggio sul dispositivo e' fallito.
                // A448 (CD006 _3, I2): da arancione di sistema ad ambra, col triangolo a sinistra.
                if result.notSavedToDevice {
                    Label {
                        Text(CatalogText.importNotSaved)
                            .foregroundColor(QStageTheme.amber)
                    } icon: {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(QStageTheme.amber)
                    }
                }
                // A462 (13/12/2026; mandato A462, par. 2.3; CD006 _3, 6.5, firmato il 29/11) — la riga delle impostazioni:
                // «Settings imported» (tutti i campi validi), «Settings imported · 2 not valid, skipped» (il numero dei
                // campi saltati), «Settings not imported: not valid» (nessuno valido, o il file illeggibile). L'icona di
                // oggi (la rotella); la riga e' ambra solo se qualcosa e' saltato. Prima la riga c'era solo se le
                // impostazioni erano entrate, sempre con «Settings imported».
                if let settingsLine = result.settingsLine {
                    if settingsLine.isAmber {
                        Label {
                            Text(settingsLine.text)
                                .foregroundColor(QStageTheme.amber)
                        } icon: {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(QStageTheme.amber)
                        }
                    } else {
                        Label(settingsLine.text, systemImage: "gearshape.fill")
                    }
                }
                Label(
                    "\(result.songsImported) song\(result.songsImported == 1 ? "" : "s") imported",
                    systemImage: "music.note"
                )
                if let songsReplaced = lines.songsReplaced {
                    Label(songsReplaced, systemImage: "arrow.left.arrow.right")
                }
                if result.setlistsImported > 0 {
                    Label(
                        "\(result.setlistsImported) show\(result.setlistsImported == 1 ? "" : "s") imported",
                        systemImage: "list.bullet"
                    )
                }
                if let showsReplaced = lines.showsReplaced {
                    Label(showsReplaced, systemImage: "arrow.left.arrow.right")
                }
                // A445 (3.2) — gli show entrati senza una o piu' canzoni, rientrati, col triangolo ambra.
                // ⚠️ CORRETTO A472 (par. 2.8 b) — prima stavano dentro «if result.setlistsImported > 0»: si vedono anche
                // quando gli show sono solo sostituiti, sotto le due righe degli show.
                ForEach(Array(result.shortenedShows.enumerated()), id: \.offset) { _, show in
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(show.headline)
                            Text(show.without)
                                .font(.footnote)
                                .foregroundColor(QStageTheme.amber)
                        }
                    } icon: {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(QStageTheme.amber)
                    }
                    .padding(.leading, 34)
                }
                // ⚠️ CORRETTO A472 (par. 2.8 c; CD011 §2.2) — prima: «9 audio files imported».
                if let basesImported = lines.basesImported {
                    Label(basesImported, systemImage: "waveform")
                }
                // A472 (par. 2.8 c) — nella forma degli show accorciati: il triangolo ambra, la riga, i nomi in ambra.
                // Senza rientro se non e' entrata nessuna base.
                if let notImported = lines.basesNotImported {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(notImported.title)
                            Text(notImported.names)
                                .font(.footnote)
                                .foregroundColor(QStageTheme.amber)
                        }
                    } icon: {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(QStageTheme.amber)
                    }
                    .padding(.leading, notImported.isIndented ? 34 : 0)
                }
            }
            // A445 (CD006 §6; il foglio, D2) — la lista del risultato cresce con le righe nuove: prima era alta al piu' 200
            // (`.frame(maxHeight: 200)`); ora prende lo spazio del foglio sopra «Close» e scorre se non basta.
            Button("Close") { dismiss() }
                .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func doImport() {
        isImporting = true
        importError = nil
        importErrorIsRefusal = false
        Task {
            do {
                let result = try await QBeatsBackupManager.importSelected(
                    manifest: manifest,
                    importSettings: importSettings,
                    songIDs: selectedSongIDs,
                    setlistIDs: selectedSetlistIDs,
                    // A472 (22/12/2026; mandato A472, par. 2.1) — la scelta «Mine · Backup» a schermo non c'e' ancora: tutto
                    // quello che il telefono ha gia' resta com'e' («Mine»).
                    replaceSongIDs: [],
                    replaceSetlistIDs: [],
                    includeAudio: includeAudio,
                    store: store
                )
                importResult = result
                os_log("[ImportView] Importazione completata: %d songs, %d setlists",
                       log: .default, type: .default, result.songsImported, result.setlistsImported)
            } catch {
                importError = error.localizedDescription
                if let accessError = error as? CatalogAccessError, accessError.isImportRefusal {
                    importRefused = true
                    importErrorIsRefusal = true
                    refusal = accessError
                }
                os_log("[ImportView] Import error: %{public}@", log: .default, type: .error,
                       error.localizedDescription)
            }
            isImporting = false
        }
    }
}
