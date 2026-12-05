import SwiftUI
import os
import UIKit

struct BackupView: View {
    @ObservedObject var store: QBeatsStore

    @State private var includeSettings = true
    @State private var selectedSongIDs: Set<UUID> = []
    @State private var allSongsSelected = true
    @State private var selectedSetlistIDs: Set<UUID> = []
    @State private var includeAudio = false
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
                    Toggle("All", isOn: $allSongsSelected)
                        .onChange(of: allSongsSelected) { val in
                            selectedSongIDs = val ? Set(store.songs.map(\.id)) : []
                        }
                    ForEach(store.songs) { song in
                        CheckRow(
                            label: song.name,
                            isSelected: selectedSongIDs.contains(song.id)
                        ) {
                            if selectedSongIDs.contains(song.id) {
                                selectedSongIDs.remove(song.id)
                                allSongsSelected = false
                            } else {
                                selectedSongIDs.insert(song.id)
                                if selectedSongIDs.count == store.songs.count {
                                    allSongsSelected = true
                                }
                            }
                        }
                    }
                }

                SwiftUI.Section("Shows") {
                    ForEach(store.setlists) { setlist in
                        CheckRow(
                            label: setlist.name,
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
        }
        .testDataStrip(on: .appSheet)   // A448: la striscia dei dati di prova
    }

    private func doExport() {
        isExporting = true
        exportError = nil
        exportErrorIsRefusal = false
        Task { @MainActor in
            do {
                // A448 (03/12/2026, par. 2.3) — il permesso prima di leggere canzoni e show, sul filo principale: coi dati
                // di prova in memoria non si legge niente.
                if let refusal = CatalogAccessError.exportRefusal(await store.exportPermission()) {
                    throw refusal
                }
                let settings: AppSettings? = includeSettings ? AppSettings.load() : nil
                let songs = store.songs.filter { selectedSongIDs.contains($0.id) }
                let setlists = store.setlists.filter { selectedSetlistIDs.contains($0.id) }
                let url = try await QBeatsBackupManager.export(
                    settings: settings,
                    songs: songs,
                    setlists: setlists,
                    includeAudio: includeAudio,
                    store: store
                )
                exportedURL = url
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
