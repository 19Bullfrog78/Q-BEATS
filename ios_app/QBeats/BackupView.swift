import SwiftUI
import os
import UIKit

struct BackupView: View {
    @ObservedObject var store: QBeatsStore

    @State private var includeSettings = true
    @State private var selectedSongIDs: Set<UUID> = []
    // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.1) — «All» non e' piu' uno stato a se': lo dice l'insieme delle spunte
    // (Models/BackupSongSelection.swift). ⚠️ CORRETTO A464 seguito 3 — prima: «@State private var allSongsSelected = true».
    @State private var selectedSetlistIDs: Set<UUID> = []
    // A464 (15/12/2026; mandato A464, par. 2.7; Mauro, 15/12, b «C»: «di defalt il backup prende tutto ma poi vorrei che
    // ci fosse la possibilità se l'utente lo ritiene opportuno non esportare i file audio») — «Include audio» acceso di
    // partenza, come «App settings» e tutte le canzoni e gli show. ⚠️ CORRETTO A464 — prima: «= false».
    @State private var includeAudio = true
    /// A464 (par. 2.7; CD006 _3, E2) — l'ultimo backup e' stato fatto con la scrittura «senza-basi»: senza le analisi.
    @State private var exportedWithoutBacktrackData = false
    /// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.4) — dopo l'export, le canzoni la cui base non e' entrata (dal conto
    /// dell'export). nil prima di un export, e di nuovo nil quando cambiano le spunte o «Include audio».
    @State private var exportLeftOut: [Song]? = nil
    @State private var isExporting = false
    @State private var exportedURL: URL? = nil
    @State private var exportError: String? = nil
    /// A448 (par. 2.8): l'errore e' un rifiuto del negozio (E1, dati di prova): la riga porta il divieto a sinistra.
    @State private var exportErrorIsRefusal = false
    @State private var showShareSheet = false

    private var estimatedAudioSize: Int64 {
        guard includeAudio else { return 0 }
        let selected = store.songs.filter { selectedSongIDs.contains($0.id) }
        return QBeatsBackupManager.estimatedAudioSize(for: selected, store: store)
    }

    /// A464 SEGUITO 2 (seguito 2, 2.4; risposta al fermo, 1.4; CD012 §5.1, D1) — la riga delle basi che restano fuori:
    /// dopo l'export quella dell'export; prima, le canzoni scelte la cui base non c'e' sul telefono (solo se esistono i
    /// file, sul filo principale, come la stima del peso). Con «Include audio» spento, o nessuna base fuori: nil.
    private var leftOutLine: BackupLeftOutBases.Line? {
        if let exportLeftOut {
            return BackupLeftOutBases.line(for: exportLeftOut)
        }
        let selected = store.songs.filter { selectedSongIDs.contains($0.id) }
        return BackupLeftOutBases.line(for: QBeatsBackupManager.songsWithMissingBase(
            for: selected, includeAudio: includeAudio, store: store))
    }

    private var canExport: Bool {
        !selectedSongIDs.isEmpty || !selectedSetlistIDs.isEmpty || includeSettings
    }

    var body: some View {
        NavigationStack {
            Form {
                SwiftUI.Section("Settings") {
                    Toggle("App settings", isOn: $includeSettings)
                }

                SwiftUI.Section("Songs") {
                    // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.1) — una sola fonte, l'insieme delle spunte: «All» e'
                    // acceso se e solo se c'e' almeno una canzone e sono spuntate tutte; un tocco su «All» acceso le toglie
                    // tutte, spento le mette tutte; un tocco su una canzone cambia solo quella (Models/BackupSongSelection.swift).
                    // ⚠️ CORRETTO A464 seguito 3 — prima: «All» era lo stato `allSongsSelected` con un .onChange che
                    // riscriveva l'insieme (val ? tutte : []), e il tocco su una canzone spuntata metteva
                    // `allSongsSelected = false`: l'.onChange scattava e toglieva tutte le spunte (collaudo, passo 4).
                    Toggle("All", isOn: Binding(
                        get: {
                            BackupSongSelection.isAllOn(selected: selectedSongIDs, songs: store.songs.map(\.id))
                        },
                        set: { _ in
                            selectedSongIDs = BackupSongSelection.tappingAll(
                                selected: selectedSongIDs, songs: store.songs.map(\.id))
                        }
                    ))
                    ForEach(store.songs) { song in
                        // A464 SEGUITO 3 (seguito 3, 2.2) — il nome di ripiego di Songs («Untitled song»), solo a schermo.
                        // ⚠️ CORRETTO A464 seguito 3 — prima: «label: song.name» (un nome vuoto era una riga vuota).
                        CheckRow(
                            label: CatalogDeletion.songName(song),
                            isSelected: selectedSongIDs.contains(song.id)
                        ) {
                            // ⚠️ CORRETTO A464 seguito 3 (seguito 3, 2.1) — prima: toglieva la spunta e spegneva «All»
                            // (allSongsSelected = false), oppure la metteva e accendeva «All» se erano tutte.
                            selectedSongIDs = BackupSongSelection.tappingSong(song.id, selected: selectedSongIDs)
                        }
                    }
                }

                SwiftUI.Section("Shows") {
                    ForEach(store.setlists) { setlist in
                        // A464 SEGUITO 3 (16/12/2026; seguito 3, 2.2) — il nome di ripiego di Shows («Untitled show»),
                        // solo a schermo. ⚠️ CORRETTO A464 seguito 3 — prima: «label: setlist.name».
                        CheckRow(
                            label: CatalogDeletion.showName(setlist),
                            isSelected: selectedSetlistIDs.contains(setlist.id)
                        ) {
                            if selectedSetlistIDs.contains(setlist.id) {
                                selectedSetlistIDs.remove(setlist.id)
                            } else {
                                selectedSetlistIDs.insert(setlist.id)
                            }
                        }
                    }
                    if store.setlists.isEmpty {
                        Text("No shows").foregroundColor(.secondary).font(.caption)
                    }
                }

                SwiftUI.Section {
                    Toggle("Include audio", isOn: $includeAudio)
                    if includeAudio, estimatedAudioSize > 0 {
                        HStack {
                            Text("Estimated size")
                            Spacer()
                            Text(ByteCountFormatter.string(fromByteCount: estimatedAudioSize, countStyle: .file))
                                .foregroundColor(.secondary)
                        }
                    }
                    // A464 SEGUITO 2 (16/12/2026; seguito 2, 2.4; risposta al fermo, 1.4; CD012 §5.1 e foglio D1, testi
                    // firmati da Mauro il 15/12) — le basi che restano fuori dal backup, sotto «Include audio» e la stima:
                    // il triangolo ambra, «1 backing track left out» in ambra, sotto i nomi delle canzoni in ambra e piu'
                    // piccoli; il carattere come la riga E2 qui sotto (il foglio di sistema di oggi; la veste 148 B arriva
                    // con D2). Prima di «Export» e dopo; si aggiorna con le spunte.
                    if let line = leftOutLine {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(line.title)
                                    .foregroundColor(QStageTheme.amber)
                                Text(line.names)
                                    .font(.caption)
                                    .foregroundColor(QStageTheme.amber)
                            }
                        } icon: {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(QStageTheme.amber)
                        }
                    }
                }

                // A464 (mandato A464, par. 2.7; CD006 _3, E2): il backup fatto con la scrittura «senza-basi» al momento
                // dell'export; il triangolo ambra, come la riga I2 del foglio dell'import.
                if exportedWithoutBacktrackData {
                    SwiftUI.Section {
                        Label {
                            Text(CatalogText.exportWithoutBacktrackData)
                                .foregroundColor(QStageTheme.amber)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(QStageTheme.amber)
                        }
                    }
                }

                if let err = exportError {
                    SwiftUI.Section {
                        if exportErrorIsRefusal {
                            CatalogRefusalRow(text: err)
                        } else {
                            Text(err).foregroundColor(.red).font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Export backup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: doExport) {
                        if isExporting {
                            ProgressView()
                        } else {
                            Text("Export")
                        }
                    }
                    .disabled(isExporting || !canExport)
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = exportedURL {
                    ActivitySheet(items: [url])
                }
            }
            .onAppear {
                selectedSongIDs = Set(store.songs.map(\.id))
                selectedSetlistIDs = Set(store.setlists.map(\.id))
            }
            // A464 SEGUITO 2 (seguito 2, 2.4) — la riga dopo l'export vale per quelle spunte: se cambiano, torna quella
            // di prima di «Export».
            .onChange(of: selectedSongIDs) { _ in exportLeftOut = nil }
            .onChange(of: includeAudio) { _ in exportLeftOut = nil }
        }
        .testDataStrip(on: .appSheet)   // A448: la striscia dei dati di prova
    }

    private func doExport() {
        isExporting = true
        exportError = nil
        exportErrorIsRefusal = false
        exportedWithoutBacktrackData = false
        exportLeftOut = nil
        Task { @MainActor in
            do {
                // A448 (03/12/2026, par. 2.3) — il permesso prima di leggere canzoni e show, sul filo principale: coi dati
                // di prova in memoria non si legge niente.
                let permission = await store.exportPermission()
                if let refusal = CatalogAccessError.exportRefusal(permission) {
                    throw refusal
                }
                // A464 (mandato A464, par. 2.7) — le impostazioni che entrano nel backup sono quelle che il motore usa
                // adesso, solo lette; non una nuova lettura del salvataggio: una lettura a meta' sessione potrebbe mettere
                // da parte il salvataggio e chiedere un 6.6 che non arriva mai.
                // ⚠️ CORRETTO A464 — prima: «includeSettings ? AppSettings.load() : nil».
                let settings: AppSettings? = includeSettings ? AudioEngine.shared.appSettings : nil
                let songs = store.songs.filter { selectedSongIDs.contains($0.id) }
                let setlists = store.setlists.filter { selectedSetlistIDs.contains($0.id) }
                // A464 SEGUITO 2 (seguito 2, 2.4): l'export rende anche le canzoni la cui base non e' entrata.
                // ⚠️ CORRETTO A464 seguito 2 — prima: «let url = try await QBeatsBackupManager.export(…)».
                let result = try await QBeatsBackupManager.export(
                    settings: settings,
                    songs: songs,
                    setlists: setlists,
                    includeAudio: includeAudio,
                    name: nil,
                    store: store
                )
                let url = result.url
                exportLeftOut = result.basesLeftOut
                exportedURL = url
                exportedWithoutBacktrackData = permission == .withoutBacktrackAnalysis
                showShareSheet = true
                os_log("[BackupView] Export completato: %{public}@", log: .default, type: .default,
                       url.lastPathComponent)
            } catch {
                exportError = error.localizedDescription
                exportErrorIsRefusal = error is CatalogAccessError
                os_log("[BackupView] Export error: %{public}@", log: .default, type: .error,
                       error.localizedDescription)
            }
            isExporting = false
        }
    }
}

// MARK: - Shared helpers

struct CheckRow: View {
    let label: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        HStack {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isSelected ? .accentColor : .secondary)
            Text(label)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

struct ActivitySheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}
