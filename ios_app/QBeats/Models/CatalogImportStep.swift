import Foundation

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — IL PASSO UNICO DELL'IMPORT, SUI DATI ===
// Mandato A472, par. 2.3 e 2.4. Prima di A472 il passo aggiungeva in coda e basta: uno show gia' presente entrava una
// seconda volta con lo stesso id. Ora ogni canzone e ogni show che entra e' «nuovo» oppure «da sostituire». La regola e'
// pura, per il banco; la applica `CatalogPersistence.performImport`, dentro la chiusura del cancello: un salvataggio solo,
// e un rifiuto non cambia niente.

/// Che cosa entra: lo prepara `BackupImportPlan`, le basi le decide `BackupBaseRule`.
struct CatalogImportRequest: Sendable {
    /// Le canzoni che entrano, nell'ordine del backup.
    let songs: [Song]
    /// Gli id, fra quelle, che sostituiscono la canzone del telefono («Replace»); le altre sono nuove.
    /// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 4.3) — prima: «(«Backup»)».
    /// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — «Replace» e' il nome nel codice: a schermo e' «Backup».
    let replacingSongIDs: Set<UUID>
    /// Gli show che entrano, com'erano nel backup (li accorcia il passo, `ImportShowTrim`), nell'ordine del backup.
    let setlists: [Setlist]
    /// Gli id, fra quelli, che sostituiscono lo show del telefono.
    let replacingSetlistIDs: Set<UUID>
    /// I nomi delle canzoni del backup, per dire quali mancano in uno show accorciato.
    let backupSongNames: [UUID: String]
    /// Le analisi delle basi copiate in questo import.
    let backtracks: [BacktrackFile]
}

/// Che cosa e' entrato davvero: da qui vengono i numeri del risultato.
struct CatalogImportReport: Equatable, Sendable {
    var songsAdded: [UUID] = []
    var songsReplaced: [UUID] = []
    var setlistsAdded: [UUID] = []
    var setlistsReplaced: [UUID] = []
    /// Solo gli show entrati a cui manca qualche canzone, nell'ordine del backup.
    var shortenedShows: [ImportShortenedShow] = []
    /// A476 (30/12/2026; mandato A476, par. 5.1) — lo stesso dato per id dello show: com'e' quello che c'e' adesso.
    var shortenedByID: [UUID: ImportShortenedShow] = [:]
    var backtracksMerged = 0

    /// Le canzoni entrate, nuove o sostituite.
    var enteredSongIDs: Set<UUID> { Set(songsAdded).union(songsReplaced) }
}

enum CatalogImportStep {

    private enum Place {
        case added, replaced, notEntered
    }

    /// Una sostituzione tiene il posto che la voce ha nella lista del telefono; una nuova va in coda. Mai un id doppio: una
    /// nuova il cui id nel frattempo c'e' non si aggiunge (resta quella del telefono); una da sostituire che nel frattempo
    /// non c'e' piu' si aggiunge. Se il telefono ha gia' due show con lo stesso id si sostituisce il primo, come
    /// `QBeatsStore.updateSetlist`; l'altro non si tocca.
    static func apply(_ request: CatalogImportRequest, to contents: inout CatalogContents) -> CatalogImportReport {
        var report = CatalogImportReport()

        for song in request.songs {
            switch place(song, replacing: request.replacingSongIDs.contains(song.id), in: &contents.songs) {
            case .added: report.songsAdded.append(song.id)
            case .replaced: report.songsReplaced.append(song.id)
            case .notEntered: break
            }
        }

        // Dopo le canzoni: gli show si accorciano sul catalogo gia' cambiato. Gli altri show del telefono non si toccano.
        let phoneSongIDs = Set(contents.songs.map(\.id))
        for show in request.setlists {
            let trimmed = ImportShowTrim.trim(show, phoneSongIDs: phoneSongIDs, backupSongNames: request.backupSongNames)
            switch place(trimmed.setlist, replacing: request.replacingSetlistIDs.contains(show.id),
                         in: &contents.setlists) {
            case .added: report.setlistsAdded.append(show.id)
            case .replaced: report.setlistsReplaced.append(show.id)
            case .notEntered: continue
            }
            if let shortened = trimmed.shortened { report.shortenedShows.append(shortened) }
            report.shortenedByID[show.id] = trimmed.shortened
        }

        // Le analisi: il merge e' quello di BacktrackFile.merged, come prima di A472. La base di una canzone che alla fine
        // non e' entrata non va al suo posto, e la sua analisi nemmeno.
        let entered = report.enteredSongIDs
        let basesNotEntered = Set(request.songs.filter { !entered.contains($0.id) }.compactMap(\.backtrackFilename))
        for incoming in request.backtracks where !basesNotEntered.contains(incoming.filename) {
            let existing = contents.backtracks.first { $0.filename == incoming.filename }
            let winner = BacktrackFile.merged(existing: existing, incoming: incoming)
            if winner != existing {
                if let index = contents.backtracks.firstIndex(where: { $0.filename == winner.filename }) {
                    contents.backtracks[index] = winner
                } else {
                    contents.backtracks.append(winner)
                }
                report.backtracksMerged += 1
            }
        }
        return report
    }

    private static func place<Item: Identifiable>(_ item: Item, replacing: Bool, in list: inout [Item]) -> Place {
        if let index = list.firstIndex(where: { $0.id == item.id }) {
            guard replacing else { return .notEntered }
            list[index] = item
            return .replaced
        }
        list.append(item)
        return .added
    }
}
