import Foundation
import ZIPFoundation
import os

// MARK: - Models
// BackupManifest/BackupSongEntry/BackupSetlistEntry vivono in
// Models/BackupManifest.swift (B7-A5c-1: move per renderli testabili nel
// banco QBeatsTests, che compila solo QBeats/Models). Qui resta la logica.

struct ImportResult: Sendable {
    var settingsImported: Bool
    var songsImported: Int
    var songsDuplicated: Int
    var setlistsImported: Int
    var audioFilesImported: Int
    /// A443 (par. 2.7) — l'import e' entrato in memoria ma il salvataggio sul dispositivo e' fallito (I2).
    var notSavedToDevice: Bool
    /// A445 (par. 2.4) — le canzoni scelte e rimaste fuori dall'ammissibile (3.1), nell'ordine del manifesto.
    var rejectedSongs: [ImportRejectedSong] = []
    /// A445 (par. 2.4) — gli show scelti accorciati (3.2), solo quelli toccati.
    var shortenedShows: [ImportShortenedShow] = []

    /// A445 (133) — non e' entrato niente: zero canzoni, zero show, impostazioni non importate, zero file audio.
    var nothingImported: Bool {
        BackupImportPlan.nothingImported(songsImported: songsImported, setlistsImported: setlistsImported,
                                         settingsImported: settingsImported, audioFilesImported: audioFilesImported)
    }
}

enum BackupError: LocalizedError {
    case invalidArchive

    var errorDescription: String? {
        "Archivio .qbeats non valido o corrotto."
    }
}

// MARK: - Manager

enum QBeatsBackupManager {

    private static let logger = Logger(subsystem: "com.bullfrog.qbeats", category: "BackupManager")

    // MARK: Export

    static func export(
        settings: AppSettings?,
        songs: [Song],
        setlists: [Setlist],
        includeAudio: Bool,
        store: QBeatsStore
    ) async throws -> URL {
        // A443 (28/11/2026, par. 2.7) — prima di tutto aspetta il caricamento; con la scrittura niente l'export si
        // rifiuta (E1). Con senza-basi si fa (decisione di Mauro del 28/11): le basi in memoria sono [], quindi
        // l'archivio non ha le analisi, e il registro lo dice.
        // A448 (03/12/2026, par. 2.3): con i dati di prova in memoria si rifiuta, col suo motivo. Chi chiama lo chiede gia'
        // prima di leggere canzoni e show; qui resta, dove si legge quello che si scrive nel backup.
        let permission = await store.exportPermission()
        if let refusal = CatalogAccessError.exportRefusal(permission) {
            throw refusal
        }
        // A5c-1 — snapshot dei metadati mappa sul MainActor PRIMA del task
        // staccato (lo store è @MainActor: toccarlo dentro Task.detached
        // senza hop sarebbe un data-race). Simmetria del filtro: i METADATI
        // seguono le song selezionate SEMPRE (pesano nulla — un backup senza
        // audio porta comunque le analisi); l'AUDIO resta gated da includeAudio.
        // A443 (par. 2.6): anche la cartella delle basi si legge qui, sul filo principale, dalla cartella dei dati
        // scelta una volta sola nel caricamento.
        let selectedFilenames = Set(songs.compactMap(\.backtrackFilename))
        let (backtrackEntries, backtracksFolder) = await MainActor.run {
            (store.backtracks.filter { selectedFilenames.contains($0.filename) }, store.backtracksFolderURL)
        }
        let archiveURL = try await Task.detached(priority: .utility) {
            let fm = FileManager.default
            let tempBase = fm.temporaryDirectory
                .appendingPathComponent("qbeats_export_\(UUID().uuidString)", isDirectory: true)
            try fm.createDirectory(at: tempBase, withIntermediateDirectories: true)
            defer { try? fm.removeItem(at: tempBase) }

            // settings.json
            if let s = settings {
                try makeEncoder().encode(s)
                    .write(to: tempBase.appendingPathComponent("settings.json"))
                logger.info("export — settings.json written")
            }

            // songs/
            let songsDir = tempBase.appendingPathComponent("songs", isDirectory: true)
            try fm.createDirectory(at: songsDir, withIntermediateDirectories: true)
            for song in songs {
                try makeEncoder().encode(song)
                    .write(to: songsDir.appendingPathComponent("\(song.id.uuidString).json"))
            }
            logger.info("export — \(songs.count) song(s) written")

            // setlists/
            let setlistsDir = tempBase.appendingPathComponent("setlists", isDirectory: true)
            try fm.createDirectory(at: setlistsDir, withIntermediateDirectories: true)
            for setlist in setlists {
                try makeEncoder().encode(setlist)
                    .write(to: setlistsDir.appendingPathComponent("\(setlist.id.uuidString).json"))
            }
            logger.info("export — \(setlists.count) setlist(s) written")

            // backtracks/ (optional)
            var entries: [BackupSongEntry]
            if includeAudio, let sourceBase = backtracksFolder {
                let btDir = tempBase.appendingPathComponent("backtracks", isDirectory: true)
                try fm.createDirectory(at: btDir, withIntermediateDirectories: true)
                entries = []
                for song in songs {
                    guard let filename = song.backtrackFilename else {
                        entries.append(BackupSongEntry(song: song, audioFilename: nil)); continue
                    }
                    let srcFile = sourceBase.appendingPathComponent(filename)
                    guard fm.fileExists(atPath: srcFile.path) else {
                        logger.warning("export — audio not found: \(filename)")
                        entries.append(BackupSongEntry(song: song, audioFilename: nil)); continue
                    }
                    var coordError: NSError?
                    var copyError: Error?
                    let coordinator = NSFileCoordinator()
                    coordinator.coordinate(readingItemAt: srcFile, options: .withoutChanges, error: &coordError) { readURL in
                        do {
                            try fm.copyItem(at: readURL, to: btDir.appendingPathComponent(filename))
                        } catch { copyError = error }
                    }
                    if let e = coordError ?? copyError {
                        logger.error("export — copy audio error \(filename): \(e)")
                        entries.append(BackupSongEntry(song: song, audioFilename: nil)); continue
                    }
                    entries.append(BackupSongEntry(song: song, audioFilename: filename))
                    logger.info("export — audio copied: \(filename)")
                }
            } else {
                entries = songs.map { BackupSongEntry(song: $0, audioFilename: nil) }
            }

            // backtracks.json (metadati mappa, A5c-1) — copia parallela per
            // ispezione; la fonte-di-verità all'import resta il manifest.
            try makeEncoder().encode(backtrackEntries)
                .write(to: tempBase.appendingPathComponent("backtracks.json"))
            logger.info("export — backtracks.json written (\(backtrackEntries.count))")

            // manifest.json
            let manifest = BackupManifest(
                exportedAt: Date(),
                hasSettings: settings != nil,
                songs: entries,
                setlists: setlists.map { BackupSetlistEntry(setlist: $0) },
                backtracks: backtrackEntries
            )
            try makeEncoder().encode(manifest)
                .write(to: tempBase.appendingPathComponent("manifest.json"))
            logger.info("export — manifest.json written")

            // ZIP → .qbeats
            let outputURL = fm.temporaryDirectory
                .appendingPathComponent("QBeats_\(formattedDate()).qbeats")
            if fm.fileExists(atPath: outputURL.path) {
                try fm.removeItem(at: outputURL)
            }
            try fm.zipItem(at: tempBase, to: outputURL, shouldKeepParent: false)
            logger.info("export — archive created: \(outputURL.lastPathComponent)")
            return outputURL
        }.value
        if permission == .withoutBacktrackAnalysis {
            await store.noteExportWithoutAnalysis(songs: songs.count, setlists: setlists.count)
        }
        return archiveURL
    }

    // MARK: Parse

    static func parse(_ url: URL) async throws -> BackupManifest {
        return try await Task.detached(priority: .utility) {
            let fm = FileManager.default
            let extractDir = fm.temporaryDirectory
                .appendingPathComponent("qbeats_import_\(UUID().uuidString)", isDirectory: true)
            try fm.createDirectory(at: extractDir, withIntermediateDirectories: true)

            do {
                try fm.unzipItem(at: url, to: extractDir)
            } catch {
                try? fm.removeItem(at: extractDir)
                throw error
            }
            logger.info("parse — extracted to \(extractDir.lastPathComponent)")

            let manifestURL = extractDir.appendingPathComponent("manifest.json")
            guard fm.fileExists(atPath: manifestURL.path) else {
                try? fm.removeItem(at: extractDir)
                throw BackupError.invalidArchive
            }

            let data = try Data(contentsOf: manifestURL)
            var manifest = try makeDecoder().decode(BackupManifest.self, from: data)
            manifest.extractedDir = extractDir
            logger.info("parse — manifest OK: \(manifest.songs.count) songs, \(manifest.setlists.count) setlists")
            return manifest
        }.value
    }

    // MARK: Import Selected

    static func importSelected(
        manifest: BackupManifest,
        importSettings: Bool,
        songIDs: Set<UUID>,
        setlistIDs: Set<UUID>,
        includeAudio: Bool,
        store: QBeatsStore
    ) async throws -> ImportResult {

        let extractDir = manifest.extractedDir
        // A443 (28/11/2026, par. 2.7) — la cartella temporanea dell'archivio si toglie anche quando importSelected si
        // ferma prima della fine (prima di A443 solo alla fine).
        defer {
            if let dir = extractDir {
                try? FileManager.default.removeItem(at: dir)
                logger.info("importSelected — temp dir cleaned")
            }
        }

        // A443 (par. 2.7) — prima di tutto aspetta il caricamento; se la scrittura non e' tutto, I1, prima di toccare
        // qualunque cosa (le impostazioni comprese, nessun audio copiato).
        // A448 (par. 2.3 e 2.8): il motivo del rifiuto va dentro l'errore: I1, I3 o 4.2.
        if let reason = await store.importRefusal() {
            throw CatalogAccessError.importRefusal(reason)
        }

        // Settings
        var settingsImported = false
        if importSettings, manifest.hasSettings, let dir = extractDir {
            let settingsURL = dir.appendingPathComponent("settings.json")
            if let data = try? Data(contentsOf: settingsURL),
               let loaded = try? makeDecoder().decode(AppSettings.self, from: data) {
                await MainActor.run { loaded.save() }
                settingsImported = true
                logger.info("importSelected — settings imported")
            }
        }

        // Songs
        // A445 (29/11/2026; mandato A445, par. 2.4; Mauro 27/11 risposta 2b, 29/11 D4-3) — il piano dell'import, puro, in
        // Models/BackupImportPlan.swift (per il banco): le canzoni scelte e ammesse entrano, coi duplicati rinominati come
        // prima (la ricostruzione con `metronomeMode`, A5c-2, ora sta li'); le scelte e non ammesse restano fuori e il
        // risultato lo dice; negli show scelti si tolgono gli id delle rifiutate, e solo quelli; le analisi e l'audio si
        // prendono solo dalle ammesse. Le impostazioni qui sopra, il cancello di A443 e l'audio qui sotto restano com'erano.
        let existingIDs: Set<UUID> = await MainActor.run { Set(store.songs.map(\.id)) }
        let plan = BackupImportPlan.make(manifest: manifest,
                                         songIDs: songIDs,
                                         setlistIDs: setlistIDs,
                                         existingIDs: existingIDs,
                                         dateTag: formattedDate())
        let songsToAdd = plan.songsToAdd
        let songsDuplicated = plan.songsDuplicated
        let admittedEntries = plan.admittedEntries
        os_log("[Q-BEATS][IMPORT] ammissibile ammesse:%d rifiutate:%d show-accorciati:%d",
               log: .default, type: .default, songsToAdd.count, plan.rejected.count, plan.shortenedShows.count)
        for rejected in plan.rejected {
            os_log("[Q-BEATS][IMPORT] canzone rifiutata nome:%{public}@ violazione:%{public}@ altre:%d",
                   log: .default, type: .default, rejected.name,
                   AdmissibilityText.violationLine(rejected.firstViolation), rejected.otherViolations)
        }

        // Setlists — A445: quelli scelti, accorciati dal piano.
        let selectedSetlists = plan.setlists

        // Backtrack metadata (A5c-2) — SELEZIONE + MERGE non-distruttivo.
        // Selezione: solo le entry di manifest.backtracks il cui filename
        // appartiene alle song SELEZIONATE (le duplicate conservano il
        // filename, vedi ricostruzione sopra). Backup VECCHIO senza chiave →
        // `?? []`: zero entry, zero throw (FS2/FS4 pinnano l'optionality).
        // La POLITICA vive in BacktrackFile.merged (pura, banco FS5) — qui
        // solo applicazione: si upserta il VINCITORE, e SOLO se differisce
        // dall'esistente. Zero scritture superflue del terzo catalogo:
        // il restore rende viva la finestra TD backtracks-load-riscrive-
        // vuoto (BUGS v30) e non deve aggravarla con save inutili.
        // ⚠️ CORRETTO A443 (28/11/2026; mandato A443, par. 2.11). Qui sopra «il restore rende viva la finestra TD
        // backtracks-load-riscrive-vuoto (BUGS v30) e non deve aggravarla con save inutili» non vale piu': con
        // backtracks.json che non si legge il negozio non lo riscrive (scrittura senza-basi) e l'import si rifiuta
        // (I1), quindi la finestra e' chiusa. Da A443 canzoni, scalette e basi vincitrici entrano in un passo solo
        // del cancello, con un salvataggio solo (`QBeatsStore.importCatalog`); la politica resta BacktrackFile.merged.
        // ⚠️ CORRETTO A445 (29/11/2026; mandato A445, par. 2.4). Qui sopra «le entry di manifest.backtracks il cui filename
        // appartiene alle song SELEZIONATE» non vale piu': da A445 la selezione e' quella delle canzoni scelte E ammesse
        // (`plan.incomingBacktracks`); le analisi di una canzone rifiutata non entrano.
        let incomingBacktracks = plan.incomingBacktracks
        let outcome = await store.importCatalog(songs: songsToAdd,
                                                setlists: selectedSetlists,
                                                incomingBacktracks: incomingBacktracks)
        if case .rifiutato(let reason) = outcome.response {
            // Non succede dopo il controllo qui sopra (la scrittura e' tutto e non cambia nel processo), salvo i dati di
            // prova caricati in mezzo (A448).
            throw CatalogAccessError.importRefusal(reason)
        }
        let notSavedToDevice: Bool
        if case .nonSalvato = outcome.response {
            notSavedToDevice = true
        } else {
            notSavedToDevice = false
        }
        logger.info("importSelected — \(songsToAdd.count) songs (\(songsDuplicated) duplicated)")
        logger.info("importSelected — \(selectedSetlists.count) setlists")
        logger.info("importSelected — backtracks: \(incomingBacktracks.count) selected, \(outcome.backtracksMerged) merged")

        // Audio — A443 (par. 2.6): la cartella delle basi si legge sul filo principale, dalla cartella dei dati scelta
        // una volta sola nel caricamento, e si passa dentro il Task.detached.
        var audioFilesImported = 0
        let backtracksFolder = await MainActor.run { store.backtracksFolderURL }
        if includeAudio, let dir = extractDir, let btDst = backtracksFolder {
            audioFilesImported = await Task.detached(priority: .utility) {
                let btSrc = dir.appendingPathComponent("backtracks", isDirectory: true)
                try? FileManager.default.createDirectory(at: btDst, withIntermediateDirectories: true)
                var count = 0
                // A445 (par. 2.4) — solo le canzoni ammesse: l'audio di una rifiutata non si copia e non tocca la
                // cartella delle basi.
                for entry in admittedEntries {
                    guard let filename = entry.audioFilename else { continue }
                    let src = btSrc.appendingPathComponent(filename)
                    let dst = btDst.appendingPathComponent(filename)
                    guard FileManager.default.fileExists(atPath: src.path) else { continue }
                    do {
                        if FileManager.default.fileExists(atPath: dst.path) {
                            try FileManager.default.removeItem(at: dst)
                        }
                        try FileManager.default.copyItem(at: src, to: dst)
                        count += 1
                        logger.info("importSelected — audio copied: \(filename)")
                    } catch {
                        logger.error("importSelected — audio copy error \(filename): \(error)")
                    }
                }
                return count
            }.value
        }

        // Cleanup: nel `defer` in testa (A443).

        return ImportResult(
            settingsImported: settingsImported,
            songsImported: songsToAdd.count,
            songsDuplicated: songsDuplicated,
            setlistsImported: selectedSetlists.count,
            audioFilesImported: audioFilesImported,
            notSavedToDevice: notSavedToDevice,
            rejectedSongs: plan.rejected,
            shortenedShows: plan.shortenedShows
        )
    }

    // MARK: - Utilities

    /// A443 (par. 2.6) — la cartella delle basi dalla cartella dei dati scelta nel caricamento: prima della fine del
    /// caricamento non c'e', e la stima e' 0.
    @MainActor
    static func estimatedAudioSize(for songs: [Song], store: QBeatsStore) -> Int64 {
        guard let base = store.backtracksFolderURL else { return 0 }
        return songs.compactMap(\.backtrackFilename).reduce(0) { total, filename in
            let size = (try? FileManager.default
                .attributesOfItem(atPath: base.appendingPathComponent(filename).path)[.size] as? Int64) ?? 0
            return total + size
        }
    }

    // MARK: - Private

    private static func makeEncoder() -> JSONEncoder {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }

    /// A445 (par. 5 g) — lo stesso decoder di prima (date ISO 8601), preso dal tipo puro perche' il banco lo usi sulle
    /// fixture dei file di prova: un decoder solo.
    private static func makeDecoder() -> JSONDecoder {
        BackupImportPlan.makeManifestDecoder()
    }

    private static func formattedDate() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
