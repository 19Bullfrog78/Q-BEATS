import Foundation
import ZIPFoundation
import os

// MARK: - Models
// BackupManifest/BackupSongEntry/BackupSetlistEntry vivono in
// Models/BackupManifest.swift (B7-A5c-1: move per renderli testabili nel
// banco QBeatsTests, che compila solo QBeats/Models). Qui resta la logica.

struct ImportResult: Sendable {
    /// A462 (mandato A462, par. 2.3) — almeno un campo delle impostazioni e' entrato nel motore.
    var settingsImported: Bool
    /// A462 (par. 2.3; CD006 _3, 6.5) — la riga delle impostazioni nel risultato; nil se le impostazioni non erano
    /// chieste o il backup non le ha (allora nessuna riga, come prima).
    var settingsLine: ImportedSettingsLine? = nil
    /// A472 (22/12/2026; mandato A472, par. 2.3, 2.8 a) — solo le nuove, dal conto del passo unico. ⚠️ CORRETTO A472 —
    /// prima contava anche le copie rinominate, che `songsDuplicated` contava a parte: non nascono piu'.
    var songsImported: Int
    /// A472 — le canzoni del telefono sostituite da quelle del backup.
    var songsReplaced: Int
    /// A472 — solo i nuovi.
    var setlistsImported: Int
    /// A472 — gli show del telefono sostituiti da quelli del backup.
    var setlistsReplaced: Int
    /// A474 (28/12/2026; mandato A474, par. 4.1; 173 A) — quello che e' rimasto com'era: diverso e tenuto («Keep»), oppure
    /// uguale. Dal piano (`BackupImportPlan.songCounts` e `setlistCounts`); senza valore di partenza, come gli altri conti.
    /// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — «Keep» e «Replace», in questo file, sono i nomi nel codice:
    /// a schermo sono «This device» e «Backup».
    var songsKept: Int
    var songsSame: Int
    var setlistsKept: Int
    var setlistsSame: Int
    var audioFilesImported: Int
    /// A472 (par. 2.8 c, d) — le canzoni entrate, nuove o sostituite, la cui base non e' entrata
    /// (`BackupBaseRule.songsWithBaseNotImported`), nell'ordine del backup.
    var songsWithBaseNotImported: [Song] = []
    /// A443 (par. 2.7) — l'import e' entrato in memoria ma il salvataggio sul dispositivo e' fallito (I2).
    var notSavedToDevice: Bool
    /// A445 (par. 2.4) — le canzoni scelte e rimaste fuori dall'ammissibile (3.1), nell'ordine del manifesto.
    /// ⚠️ CORRETTO A472 (par. 2.1 a) — prima: «le canzoni scelte e rimaste fuori»: tutte quelle fuori misura, scelte o no.
    var rejectedSongs: [ImportRejectedSong] = []
    /// A445 (par. 2.4) — gli show scelti accorciati (3.2), solo quelli toccati. A472: dal passo unico.
    var shortenedShows: [ImportShortenedShow] = []
    /// A476 (30/12/2026; mandato A476, par. 5.1) — le canzoni e gli show importati, sostituiti e tenuti, per le pagine del
    /// risultato (`ImportResultPages`). Senza valore di partenza, come i conti.
    var items: ImportResultItems

    /// A475 (28/12/2026; mandato A475, par. 2.4) — la testata e i conti del risultato (Models/ImportResultRows.swift).
    /// ⚠️ CORRETTO A479 — prima: «la testata e le righe».
    /// `isRestore`: l'import di «Restore this backup?».
    func summary(isRestore: Bool) -> ImportResultSummary {
        ImportResultSummary(isRestore: isRestore, notSavedToDevice: notSavedToDevice, rejectedSongs: rejectedSongs,
                            shortenedShows: shortenedShows, songsWithBaseNotImported: songsWithBaseNotImported,
                            settingsLine: settingsLine, songsImported: songsImported, songsReplaced: songsReplaced,
                            songsKept: songsKept, songsSame: songsSame, showsImported: setlistsImported,
                            showsReplaced: setlistsReplaced, showsKept: setlistsKept, showsSame: setlistsSame,
                            basesImported: audioFilesImported)
    }
}

enum BackupError: LocalizedError {
    case invalidArchive

    var errorDescription: String? {
        "Archivio .qbeats non valido o corrotto."
    }
}

/// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.4) — l'esito dell'export: il file, e le canzoni la cui base non e' entrata
/// nel backup (file assente o copia fallita), dal conto dell'export stesso, nell'ordine delle canzoni.
struct BackupExportResult {
    let url: URL
    let basesLeftOut: [Song]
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
        name: String?,
        store: QBeatsStore
    ) async throws -> BackupExportResult {
        // A478 (31/12/2026; mandato A478, par. 4) — `name` e' il nome come lo ha scritto l'utente: nel manifesto va quello di
        // `BackupName.saved`, nel nome del file quello di `BackupFileName.make`. nil: il backup e' quello di prima.
        // A464 SEGUITO 2 (seguito 2, 2.4) — ⚠️ CORRETTO A464 seguito 2: prima rendeva solo il file («-> URL»); ora rende
        // anche le canzoni la cui base non e' entrata, per la riga del foglio del backup dopo l'export.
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
        let (archiveURL, basesLeftOut) = try await Task.detached(priority: .utility) { () throws -> (URL, [Song]) in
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
            // A464 SEGUITO 2 (seguito 2, 2.4) — le canzoni la cui base non entra: file assente o copia fallita. Prima lo
            // diceva solo il registro; ora lo dice anche la riga del foglio del backup, con questo conto.
            var leftOut: [Song] = []
            #if DEBUG
            var firstWithBase = true
            #endif
            if includeAudio, let sourceBase = backtracksFolder {
                let btDir = tempBase.appendingPathComponent("backtracks", isDirectory: true)
                try fm.createDirectory(at: btDir, withIntermediateDirectories: true)
                entries = []
                for song in songs {
                    guard let filename = song.backtrackFilename else {
                        entries.append(BackupSongEntry(song: song, audioFilename: nil)); continue
                    }
                    let srcFile = sourceBase.appendingPathComponent(filename)
                    // A464 SEGUITO 2 (seguito 2, 2.4) — solo nelle build DEBUG, il guasto a comando «la base della prima
                    // canzone che ne ha una risulta assente» (Models/CatalogFaults.swift): non tocca nessun file.
                    let faultSaysMissing: Bool
                    #if DEBUG
                    if firstWithBase {
                        firstWithBase = false
                        faultSaysMissing = CatalogFaults.shared.takeMissingBaseFault()
                        if faultSaysMissing {
                            os_log("[Q-BEATS][PROVA-A464] guasto scattato:base-assente file:%{public}@",
                                   log: .default, type: .default, filename)
                        }
                    } else {
                        faultSaysMissing = false
                    }
                    #else
                    faultSaysMissing = false
                    #endif
                    guard !faultSaysMissing, fm.fileExists(atPath: srcFile.path) else {
                        logger.warning("export — audio not found: \(filename)")
                        entries.append(BackupSongEntry(song: song, audioFilename: nil))
                        leftOut.append(song)
                        continue
                    }
                    var coordError: NSError?
                    var copyError: Error?
                    // A464 SEGUITO 2 (seguito 2, 2.4) — solo nelle build DEBUG, il guasto a comando «la copia della
                    // prossima base fallisce»: la copia non si fa, nessun file si tocca.
                    #if DEBUG
                    if CatalogFaults.shared.takeBaseCopyFault() {
                        copyError = CatalogFaults.baseCopyError
                        os_log("[Q-BEATS][PROVA-A464] guasto scattato:copia-della-base file:%{public}@",
                               log: .default, type: .default, filename)
                    }
                    #endif
                    if copyError == nil {
                        let coordinator = NSFileCoordinator()
                        coordinator.coordinate(readingItemAt: srcFile, options: .withoutChanges, error: &coordError) { readURL in
                            do {
                                try fm.copyItem(at: readURL, to: btDir.appendingPathComponent(filename))
                            } catch { copyError = error }
                        }
                    }
                    if let e = coordError ?? copyError {
                        logger.error("export — copy audio error \(filename): \(e)")
                        entries.append(BackupSongEntry(song: song, audioFilename: nil))
                        leftOut.append(song)
                        continue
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

            // A474 (28/12/2026; mandato A474, par. 2.2) — il momento del backup, preso una volta sola:
            // l'istante al secondo intero e il fuso, gli stessi nel manifesto e nel nome del file.
            // ⚠️ CORRETTO A474 — prima: «exportedAt: Date()» qui e «BackupFileName.make(date: Date())» sotto, due istanti.
            let moment = BackupMoment.taken(at: Date(), timeZone: .current)

            // manifest.json
            let manifest = BackupManifest(
                exportedAt: moment.date,
                hasSettings: settings != nil,
                songs: entries,
                setlists: setlists.map { BackupSetlistEntry(setlist: $0) },
                backtracks: backtrackEntries,
                exportedAtSecondsFromGMT: moment.secondsFromGMT,
                backupName: BackupName.saved(name)
            )
            try makeEncoder().encode(manifest)
                .write(to: tempBase.appendingPathComponent("manifest.json"))
            logger.info("export — manifest.json written")

            // ZIP → .qbeats
            // A478: se l'utente ha dato un nome, «Milano - AAAA-MM-GG_hh-mm-ss.qbeats».
            // A464 (mandato A464, par. 2.8) — il nome porta anche l'ora: «QBeats_AAAA-MM-GG_hh-mm-ss.qbeats», ora locale
            // del telefono (Models/LibraryAside.swift, `BackupFileName`). Un secondo backup dello stesso giorno non prende
            // piu' il nome del primo.
            // ⚠️ CORRETTO A464 — prima: «.appendingPathComponent("QBeats_\(formattedDate()).qbeats")», con la sola data.
            let outputURL = fm.temporaryDirectory
                .appendingPathComponent(BackupFileName.make(date: moment.date, timeZone: moment.timeZone,
                                                              name: name))
            if fm.fileExists(atPath: outputURL.path) {
                try fm.removeItem(at: outputURL)
            }
            try fm.zipItem(at: tempBase, to: outputURL, shouldKeepParent: false)
            logger.info("export — archive created: \(outputURL.lastPathComponent)")
            return (outputURL, leftOut)
        }.value
        if permission == .withoutBacktrackAnalysis {
            await store.noteExportWithoutAnalysis(songs: songs.count, setlists: setlists.count)
        }
        // A464 SEGUITO 2 (seguito 2, 2.4) — la riga di registro delle basi rimaste fuori (anche zero).
        let leftOutNames = basesLeftOut.map(CatalogDeletion.songName).joined(separator: ",")
        os_log("[Q-BEATS][BACKUP] export basi-fuori:%d canzoni:%{public}@", log: .default, type: .default,
               basesLeftOut.count, leftOutNames.isEmpty ? "-" : leftOutNames)
        return BackupExportResult(url: archiveURL, basesLeftOut: basesLeftOut)
    }

    // MARK: Parse

    static func parse(_ url: URL) async throws -> BackupManifest {
        return try await Task.detached(priority: .utility) {
            try extractAndRead(url)
        }.value
    }

    /// A462 — l'estrazione e la lettura del manifesto: il corpo di `parse` di prima, tale e quale, in una funzione sola
    /// per le due strade (il selettore del Debug, `parse`, e il file da fuori, `parseExternal`). Gira fuori dal filo
    /// principale.
    private static func extractAndRead(_ url: URL) throws -> BackupManifest {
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

        // A464 (mandato A464, par. 2.4) — anche quando il manifesto c'e' e non si legge, la cartella estratta si toglie.
        var manifest: BackupManifest
        do {
            let data = try Data(contentsOf: manifestURL)
            manifest = try makeDecoder().decode(BackupManifest.self, from: data)
        } catch {
            try? fm.removeItem(at: extractDir)
            logger.info("parse — cartella estratta tolta: manifesto illeggibile")
            os_log("[Q-BEATS][IMPORT] cartella estratta tolta dove:manifesto-illeggibile nome:%{public}@",
                   log: .default, type: .default, extractDir.lastPathComponent)
            throw error
        }
        // A472 (22/12/2026; mandato A472, par. 2.6; Models/BackupDoubles.swift) — gli id doppi dentro il file: due canzoni
        // con lo stesso id, il file si rifiuta; due show, ne resta uno se sono uguali, se no gli altri prendono un id nuovo.
        switch BackupDoubles.check(manifest) {
        case .refused(let ids):
            try? fm.removeItem(at: extractDir)
            os_log("[Q-BEATS][IMPORT] file rifiutato motivo:canzoni-con-lo-stesso-id id-ripetuti:%d nome:%{public}@",
                   log: .default, type: .default, ids, extractDir.lastPathComponent)
            throw BackupError.invalidArchive
        case .accepted(let cleaned):
            if cleaned.equalShowsDropped + cleaned.showsWithNewID > 0 {
                os_log("[Q-BEATS][IMPORT] show con lo stesso id nel file uguali-tolti:%d con-id-nuovo:%d",
                       log: .default, type: .default, cleaned.equalShowsDropped, cleaned.showsWithNewID)
            }
            manifest = cleaned.manifest
        }
        manifest.extractedDir = extractDir
        logger.info("parse — manifest OK: \(manifest.songs.count) songs, \(manifest.setlists.count) setlists")
        return manifest
    }

    /// A462 (13/12/2026; mandato A462, par. 2.7) — la lettura di un file arrivato da fuori (`QBeatsApp.onOpenURL`).
    /// Con `LSSupportsOpeningDocumentsInPlace` = YES l'app puo' ricevere l'originale invece di una copia, e l'indirizzo
    /// di un documento aperto sul posto e' «security-scoped»
    /// (https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/LaunchServicesKeys.html,
    /// voce LSSupportsOpeningDocumentsInPlace): si apre con `startAccessingSecurityScopedResource` e si chiude con
    /// `stopAccessingSecurityScopedResource` solo se l'apertura ha reso vero
    /// (https://developer.apple.com/documentation/foundation/nsurl/startaccessingsecurityscopedresource()), qui dopo
    /// l'estrazione e anche sugli errori (il `defer`). La stessa voce di Apple chiede, per un documento aperto sul
    /// posto, l'accesso coordinato (`UIDocument`, oppure `NSFilePresenter` e `NSFileCoordinator`), perche' altri
    /// processi possono cambiarlo in ogni momento: il file si copia in una cartella temporanea dell'app dentro una
    /// lettura coordinata, e si estrae la copia. L'app legge e basta: sull'originale non scrive mai. La copia si toglie
    /// alla fine, anche sugli errori. Gira fuori dal filo principale, alla priorita' di `parse`.
    static func parseExternal(_ url: URL) async throws -> BackupManifest {
        return try await Task.detached(priority: .utility) {
            let didAccess = url.startAccessingSecurityScopedResource()
            defer {
                if didAccess { url.stopAccessingSecurityScopedResource() }
            }
            let fm = FileManager.default
            let copyURL = fm.temporaryDirectory
                .appendingPathComponent("qbeats_open_\(UUID().uuidString).qbeats")
            defer { try? fm.removeItem(at: copyURL) }
            var coordinatorError: NSError?
            var copyError: Error?
            let coordinator = NSFileCoordinator()
            coordinator.coordinate(readingItemAt: url, options: .withoutChanges, error: &coordinatorError) { readURL in
                do {
                    try fm.copyItem(at: readURL, to: copyURL)
                } catch {
                    copyError = error
                }
            }
            if let error = coordinatorError ?? copyError {
                logger.error("parseExternal — lettura coordinata fallita accesso:\(didAccess ? 1 : 0) errore:\(String(describing: error))")
                throw error
            }
            logger.info("parseExternal — copia letta accesso-di-sicurezza:\(didAccess ? 1 : 0)")
            return try extractAndRead(copyURL)
        }.value
    }

    /// A475 (28/12/2026; mandato A475, par. 2.3) — i nomi dei file che ci sono davvero nella cartella delle basi del backup
    /// estratto; vuoto se la cartella non c'e'. Il foglio dell'import li legge una volta, all'apertura
    /// (`ImportPages`). Fuori dal filo principale.
    /// ⚠️ CORRETTO A479 — prima: «(`ImportSheetContent.make`)».
    static func baseFiles(in manifest: BackupManifest) async -> Set<String> {
        guard let dir = manifest.extractedDir else { return [] }
        return await Task.detached(priority: .userInitiated) {
            let folder = dir.appendingPathComponent("backtracks", isDirectory: true)
            return Set((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [])
        }.value
    }

    // MARK: Import Selected

    /// A472 (22/12/2026; mandato A472, par. 2.1) — `songIDs` e `setlistIDs` sono le spunte, e contano solo per quello che il
    /// telefono non ha; `replaceSongIDs` e `replaceSetlistIDs` sono le scelte «Replace», senza valore di partenza: chi chiama
    /// le scrive. ⚠️ CORRETTO A475 — prima: «le scelte «Backup»».
    static func importSelected(
        manifest: BackupManifest,
        importSettings: Bool,
        songIDs: Set<UUID>,
        setlistIDs: Set<UUID>,
        replaceSongIDs: Set<UUID>,
        replaceSetlistIDs: Set<UUID>,
        includeAudio: Bool,
        store: QBeatsStore
    ) async throws -> ImportResult {

        let extractDir = manifest.extractedDir
        // A464 (mandato A464, par. 2.4) — la cartella estratta non si toglie piu' qui: vive quanto il foglio dell'import
        // (la toglie la chiusura del foglio, ImportView) e, per il ripristino dal selettore, fino alla fine del ripristino
        // (QBeatsStore.restoreLibrary). Cosi' dopo I1 lo stesso backup si puo' rimettere dal foglio (131 A).
        // ⚠️ CORRETTO A464 — qui c'era «A443 (28/11/2026, par. 2.7) — la cartella temporanea dell'archivio si toglie anche
        // quando importSelected si ferma prima della fine (prima di A443 solo alla fine).», col `defer` che la toglieva.

        // A443 (par. 2.7) — prima di tutto aspetta il caricamento; se la scrittura non e' tutto, I1, prima di toccare
        // qualunque cosa (le impostazioni comprese, nessun audio copiato).
        // A448 (par. 2.3 e 2.8): il motivo del rifiuto va dentro l'errore: I1, I3 o 4.2.
        if let reason = await store.importRefusal() {
            throw CatalogAccessError.importRefusal(reason)
        }

        // Settings — A462 (mandato A462, par. 2.3): le impostazioni non si toccano piu' qui. Si controllano campo per
        // campo e si assegnano al motore solo dopo che il passo unico dell'import e' riuscito (piu' sotto): un import
        // rifiutato non cambia nemmeno le impostazioni.

        // Songs
        // A445 (29/11/2026; mandato A445, par. 2.4; Mauro 27/11 risposta 2b, 29/11 D4-3) — il piano dell'import, puro, in
        // Models/BackupImportPlan.swift (per il banco): le canzoni scelte e ammesse entrano, coi duplicati rinominati come
        // prima (la ricostruzione con `metronomeMode`, A5c-2, ora sta li'); le scelte e non ammesse restano fuori e il
        // risultato lo dice; negli show scelti si tolgono gli id delle rifiutate, e solo quelli; le analisi e l'audio si
        // prendono solo dalle ammesse. Le impostazioni qui sopra, il cancello di A443 e l'audio qui sotto restano com'erano.
        // ⚠️ CORRETTO A462 (13/12/2026; mandato A462, par. 2.1 e 2.3). Qui sopra «Le impostazioni qui sopra ... e l'audio
        // qui sotto restano com'erano» e «le analisi e l'audio si prendono solo dalle ammesse» non bastano piu': le
        // impostazioni si controllano e si assegnano dopo il passo unico; l'audio e le analisi entrano solo per le basi
        // che passano la regola di `BackupBaseRule` e che sono state copiate.
        // ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.1, 2.4 e 2.10). Qui sopra «coi duplicati rinominati come prima
        // (la ricostruzione con `metronomeMode`, A5c-2, ora sta li')» e «negli show scelti si tolgono gli id delle rifiutate,
        // e solo quelli» non valgono piu': una canzone o uno show gia' sul telefono resta com'e' o lo sostituisce quello del
        // backup, senza copie; negli show restano solo gli id che portano a una canzone (`ImportShowTrim`, nel passo unico).
        // A462 (par. 2.1): insieme agli id, i nomi delle basi delle canzoni del telefono, e la cartella delle basi.
        // A472: al posto degli id, le canzoni e gli show del telefono. I nomi delle basi sono quelli di TUTTE le canzoni,
        // comprese quelle che si sostituiscono (par. 2.5 d).
        let (phoneSongs, phoneSetlists, backtracksFolder): ([Song], [Setlist], URL?) = await MainActor.run {
            (store.songs, store.setlists, store.backtracksFolderURL)
        }
        let phoneBaseNames = Set(phoneSongs.compactMap(\.backtrackFilename))
        let plan = BackupImportPlan.make(manifest: manifest,
                                         songIDs: songIDs,
                                         setlistIDs: setlistIDs,
                                         replaceSongIDs: replaceSongIDs,
                                         replaceSetlistIDs: replaceSetlistIDs,
                                         phoneSongs: phoneSongs,
                                         phoneSetlists: phoneSetlists)
        let admittedEntries = plan.admittedEntries
        os_log("[Q-BEATS][IMPORT] ammissibile ammesse:%d rifiutate:%d show-accorciati:%d",
               log: .default, type: .default, plan.songsToAdd.count, plan.rejected.count, plan.shortenedShows.count)
        // A472 (22/12/2026; mandato A472, par. 2.10) — i conti del piano.
        os_log("[Q-BEATS][IMPORT] piano canzoni nuove:%d sostituite:%d tenute:%d uguali:%d rifiutate:%d",
               log: .default, type: .default, plan.songCounts.new, plan.songCounts.replaced, plan.songCounts.kept,
               plan.songCounts.same, plan.rejected.count)
        os_log("[Q-BEATS][IMPORT] piano show nuovi:%d sostituiti:%d tenuti:%d uguali:%d",
               log: .default, type: .default, plan.setlistCounts.new, plan.setlistCounts.replaced,
               plan.setlistCounts.kept, plan.setlistCounts.same)
        for rejected in plan.rejected {
            os_log("[Q-BEATS][IMPORT] canzone rifiutata nome:%{public}@ violazione:%{public}@ altre:%d",
                   log: .default, type: .default, rejected.name,
                   AdmissibilityText.violationLine(rejected.firstViolation), rejected.otherViolations)
        }

        // Le basi — A462 (13/12/2026; mandato A462, par. 2.1; Models/BackupBaseRule.swift). La regola dice per ogni
        // canzone che entra se la sua base entra; le basi che entrano si copiano ADESSO, prima del passo unico, in file
        // temporanei nella cartella delle basi; il passo unico scrive il nome solo per le basi copiate; dopo il passo
        // unico ogni temporaneo prende il posto del suo file con un'operazione sola. Nessuna canzone entra col nome di una
        // base che non c'e' (decisione del referee). Se il passo unico non riesce i temporanei si tolgono e nessuna base
        // cambia. Una copia fallita non tocca la base che c'era.
        let baseDecisions = BackupBaseRule.decide(entries: admittedEntries,
                                                  includeAudio: includeAudio && extractDir != nil
                                                      && backtracksFolder != nil,
                                                  phoneBaseNames: phoneBaseNames,
                                                  replacedBaseNames: plan.replacedBaseNames)
        for (index, decision) in baseDecisions.enumerated() {
            guard let refusal = decision.refusal else { continue }
            os_log("[Q-BEATS][IMPORT] base non entra canzone:%{public}@ motivo:%{public}@",
                   log: .default, type: .default, plan.songsToAdd[index].name, refusal.rawValue)
        }
        // A462 SEGUITO-1 (14/12/2026, par. 3) — i nomi per le righe di registro delle basi qui sotto e nel blocco «Audio».
        // Quelle righe sono os_log di livello default: le righe `logger` accanto sono info o hanno i nomi mascherati, e
        // nel registro esportato una riga info puo' mancare.
        let enteringNames = plan.songsToAdd.map(\.name)
        // A462 SEGUITO-2 (14/12/2026, par. 3) — LA RIPRESA, a ogni import, prima di mettere da parte le basi: un temporaneo
        // rimasto va al suo posto se una canzone del telefono nomina la sua base, se no si toglie
        // (`BackupBaseFiles.recover`; prima `removeLeftovers` li toglieva tutti). Prima si aspetta la fine della ripresa
        // dell'avvio: le due non corrono insieme, e quella dell'avvio non vede i temporanei di questo import.
        await store.finishLaunchBaseRecovery()
        if let btDst = backtracksFolder {
            await Task.detached(priority: .utility) {
                let report = BackupBaseFiles.recover(in: btDst, songBaseNames: phoneBaseNames)
                for line in BackupBaseFiles.recoveryLogLines(report, place: .importing) {
                    os_log("%{public}@", log: .default, type: .default, line)
                }
            }.value
        }
        var stagedBases: [Int: URL] = [:]
        if let dir = extractDir, let btDst = backtracksFolder, baseDecisions.contains(where: { $0.filename != nil }) {
            stagedBases = await Task.detached(priority: .utility) { () -> [Int: URL] in
                let btSrc = dir.appendingPathComponent("backtracks", isDirectory: true)
                try? FileManager.default.createDirectory(at: btDst, withIntermediateDirectories: true)
                var staged: [Int: URL] = [:]
                for (index, decision) in baseDecisions.enumerated() {
                    guard let filename = decision.filename else { continue }
                    let src = btSrc.appendingPathComponent(filename)
                    guard FileManager.default.fileExists(atPath: src.path) else {
                        logger.error("importSelected — base non entra: file assente nell'archivio: \(filename)")
                        os_log("[Q-BEATS][IMPORT] base non entra canzone:%{public}@ file:%{public}@ motivo:file-assente-nell-archivio",
                               log: .default, type: .default, enteringNames[index], filename)
                        continue
                    }
                    do {
                        staged[index] = try BackupBaseFiles.stage(source: src, base: filename, in: btDst)
                    } catch {
                        logger.error("importSelected — base non entra: copia fallita \(filename): \(String(describing: error))")
                        os_log("[Q-BEATS][IMPORT] base non entra canzone:%{public}@ file:%{public}@ motivo:copia-fallita errore:%{public}@ %ld",
                               log: .default, type: .default, enteringNames[index], filename,
                               (error as NSError).domain, (error as NSError).code)
                    }
                }
                return staged
            }.value
        }
        // Le canzoni come entrano: il nome della base solo dove la base e' copiata; alle altre il nome si toglie.
        let songsToAdd = BackupBaseRule.songs(plan.songsToAdd, decisions: baseDecisions, copied: Set(stagedBases.keys))

        // Backtrack metadata (A5c-2) — SELEZIONE + MERGE non-distruttivo.
        // Selezione: solo le entry di manifest.backtracks il cui filename
        // appartiene alle song SELEZIONATE (le duplicate conservano il
        // filename, vedi ricostruzione sopra: ⚠️ CORRETTO A472, le duplicate non nascono piu'). Backup VECCHIO senza chiave →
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
        // ⚠️ CORRETTO A462 (13/12/2026; mandato A462, par. 2.1). Qui sopra «(`plan.incomingBacktracks`)» non vale piu':
        // le analisi che entrano sono solo quelle delle basi che entrano davvero (`BackupBaseRule.backtracks`, sui nomi
        // delle canzoni come entrano); l'analisi di una canzone entrata senza base non entra.
        // ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.5 e). Qui sopra «sui nomi delle canzoni come entrano» non vale
        // piu': sui nomi delle basi copiate in questo import; l'analisi di una base tenuta dal telefono non cambia.
        let incomingBacktracks = BackupBaseRule.backtracks(manifest.backtracks, decisions: baseDecisions,
                                                           copied: Set(stagedBases.keys))
        // A464 SEGUITO 2 (16/12/2026; seguito 2, 2.3; risposta al fermo, 1.1) — solo nelle build DEBUG, il guasto a comando
        // «il prossimo import del ripristino viene rifiutato dopo la messa da parte» (Models/CatalogFaults.swift): qui, al
        // punto del rifiuto 2, dopo la copia dei temporanei delle basi e prima del passo unico, e solo in un ripristino
        // (la cartella estratta di questo backup e' quella del ripristino in corso, `LibraryRestoreSession.runningDir`). Fa quello che fa il rifiuto vero qui sotto: i temporanei si tolgono, il
        // passo unico non c'e', l'errore va a chi chiama (QBeatsStore.restoreLibrary, il ritorno). Vale una volta.
        #if DEBUG
        let restoringDir = await MainActor.run { LibraryRestoreSession.shared.runningDir }
        let faultRefusal = restoringDir != nil && restoringDir == extractDir
            && CatalogFaults.shared.takeRestoreImportFault()
        if faultRefusal {
            let discarded = Array(stagedBases.values)
            if !discarded.isEmpty {
                await Task.detached(priority: .utility) { BackupBaseFiles.discard(discarded) }.value
            }
            os_log("[Q-BEATS][PROVA-A464] guasto scattato:import-del-ripristino-rifiutato temporanei-tolti:%d",
                   log: .default, type: .default, discarded.count)
            throw CatalogFaults.restoreImportRefusedError
        }
        #endif

        // A472 (22/12/2026; mandato A472, par. 2.3 e 2.4): gli show vanno al passo unico com'erano nel backup, e li accorcia
        // lui sul catalogo del momento; il suo rapporto dice che cosa e' entrato davvero.
        let outcome = await store.importCatalog(CatalogImportRequest(songs: songsToAdd,
                                                                     replacingSongIDs: plan.replacingSongIDs,
                                                                     setlists: plan.setlistsToImport,
                                                                     replacingSetlistIDs: plan.replacingSetlistIDs,
                                                                     backupSongNames: plan.backupSongNames,
                                                                     backtracks: incomingBacktracks))
        let report = outcome.report
        if case .rifiutato(let reason) = outcome.response {
            // Non succede dopo il controllo qui sopra (la scrittura e' tutto e non cambia nel processo), salvo i dati di
            // prova caricati in mezzo (A448).
            // A462 (par. 2.1): il passo unico non e' riuscito: i temporanei delle basi si tolgono, nessuna base cambia.
            let discarded = Array(stagedBases.values)
            if !discarded.isEmpty {
                await Task.detached(priority: .utility) { BackupBaseFiles.discard(discarded) }.value
                logger.info("importSelected — passo unico rifiutato: temporanei delle basi tolti: \(discarded.count)")
            }
            throw CatalogAccessError.importRefusal(reason)
        }
        let notSavedToDevice: Bool
        if case .nonSalvato = outcome.response {
            notSavedToDevice = true
        } else {
            notSavedToDevice = false
        }
        logger.info("importSelected — songs: \(report.songsAdded.count) added, \(report.songsReplaced.count) replaced")
        logger.info("importSelected — setlists: \(report.setlistsAdded.count) added, \(report.setlistsReplaced.count) replaced")
        logger.info("importSelected — backtracks: \(incomingBacktracks.count) selected, \(report.backtracksMerged) merged")
        // A472 (par. 2.10) — una riga per ogni show accorciato, dal rapporto del passo unico, con tutti i posti tolti.
        for show in report.shortenedShows {
            let places = show.removed.map { "#\($0.position) \($0.name.isEmpty ? "-" : $0.name)" }.joined(separator: ", ")
            os_log("[Q-BEATS][IMPORT] show accorciato nome:%{public}@ canzoni:%d di:%d tolte:%{public}@",
                   log: .default, type: .default, show.name, show.remainingCount, show.originalCount, places)
        }

        // A472 (par. 2.3) — la base di una canzone che alla fine non e' entrata (il telefono ha preso quell'id nel frattempo)
        // non va al suo posto: il suo temporaneo si toglie.
        let enteredSongIDs = report.enteredSongIDs
        let basesNotEntered = stagedBases.filter { !enteredSongIDs.contains(songsToAdd[$0.key].id) }
        if !basesNotEntered.isEmpty {
            for index in basesNotEntered.keys { stagedBases[index] = nil }
            let discarded = Array(basesNotEntered.values)
            await Task.detached(priority: .utility) { BackupBaseFiles.discard(discarded) }.value
            os_log("[Q-BEATS][IMPORT] temporanei tolti motivo:canzone-non-entrata conto:%d",
                   log: .default, type: .default, discarded.count)
        }

        // Audio — A443 (par. 2.6): la cartella delle basi si legge sul filo principale, dalla cartella dei dati scelta
        // una volta sola nel caricamento, e si passa dentro il Task.detached.
        // A462 (par. 2.1): le basi sono gia' copiate nei temporanei (sopra, prima del passo unico) e le canzoni sono
        // entrate col loro nome: qui ogni temporaneo prende il posto del suo file, con un'operazione sola
        // (`BackupBaseFiles.commit`). Prima di A462 qui si toglieva il file che c'era e poi si copiava: una copia fallita
        // lasciava la canzone senza la base di prima. Un temporaneo che non prende il posto: una riga di registro (la
        // canzone e' gia' entrata col nome; il caso e' nel referto di A462).
        // ⚠️ CORRETTO A462 SEGUITO-2 (14/12/2026): il temporaneo che non prende il posto resta nella cartella, e lo mette
        // al posto la ripresa, all'avvio o all'import dopo. Lo stesso se l'app si chiude prima di questo blocco.
        // A472 (par. 2.8 c, d): non piu' solo quante, ma quali (le posizioni in `baseDecisions`): il risultato dice anche le
        // canzoni la cui base non e' arrivata al suo posto.
        var basesInPlace: Set<Int> = []
        if let btDst = backtracksFolder, !stagedBases.isEmpty {
            let staged = stagedBases
            basesInPlace = await Task.detached(priority: .utility) { () -> Set<Int> in
                var inPlace: Set<Int> = []
                for index in staged.keys.sorted() {
                    guard let temporary = staged[index], let filename = baseDecisions[index].filename else { continue }
                    do {
                        try BackupBaseFiles.commit(temporary: temporary,
                                                   destination: btDst.appendingPathComponent(filename))
                        inPlace.insert(index)
                        logger.info("importSelected — audio copied: \(filename)")
                        // La grandezza si legge dal file al suo posto, dopo lo scambio.
                        let bytes = PhoneBaseFiles.bytes(at: btDst.appendingPathComponent(filename))
                        os_log("[Q-BEATS][IMPORT] base copiata canzone:%{public}@ file:%{public}@ byte:%{public}@",
                               log: .default, type: .default, enteringNames[index], filename,
                               bytes.map { String($0) } ?? "non-letti")
                    } catch {
                        logger.error("importSelected — base non al suo posto \(filename): \(String(describing: error))")
                        os_log("[Q-BEATS][IMPORT] base non al suo posto canzone:%{public}@ file:%{public}@ motivo:scambio-fallito errore:%{public}@ %ld",
                               log: .default, type: .default, enteringNames[index], filename,
                               (error as NSError).domain, (error as NSError).code)
                    }
                }
                return inPlace
            }.value
        }
        let audioFilesImported = basesInPlace.count
        os_log("[Q-BEATS][IMPORT] basi copiate:%d di:%d",
               log: .default, type: .default, audioFilesImported, stagedBases.count)
        // A472 (par. 2.10) — una riga per ogni canzone sostituita, con che cosa e' successo alla sua base; se la base del
        // backup non entra, il motivo e' nella riga «base non entra» qui sopra.
        let replacedSongIDs = Set(report.songsReplaced)
        for (index, song) in plan.songsToAdd.enumerated() where replacedSongIDs.contains(song.id) {
            let base = ReplacedSongBase.outcome(at: index, decisions: baseDecisions, copied: Set(stagedBases.keys),
                                                inPlace: basesInPlace,
                                                hadPhoneBase: plan.replacedBaseNames[song.id] != nil)
            os_log("[Q-BEATS][IMPORT] canzone sostituita nome:%{public}@ base:%{public}@",
                   log: .default, type: .default, song.name, base.rawValue)
        }
        // A472 (par. 2.8 d) — le canzoni entrate la cui base non e' entrata.
        let songsWithBaseNotImported = BackupBaseRule.songsWithBaseNotImported(
            plan.songsToAdd, decisions: baseDecisions, includeAudio: includeAudio,
            replacedBaseNames: plan.replacedBaseNames, report: report, inPlace: basesInPlace)

        // Settings — A462 (13/12/2026; mandato A462, par. 2.3; Models/ImportedSettings.swift). Qui il passo unico e'
        // riuscito (canzoni e show sono in memoria). Le impostazioni del backup si controllano campo per campo sopra
        // quelle di adesso del motore; i campi validi entrano subito nel motore dalla strada dei cursori di oggi:
        // un'assegnazione di `AudioEngine.appSettings` sul filo principale (il suo `didSet` salva e applica). Un campo
        // non valido si salta; un campo che manca resta com'e'. Se nessun campo e' valido, o il file non si legge, niente
        // si assegna. La riga del risultato e' la 6.5.
        var settingsImported = false
        var settingsLine: ImportedSettingsLine? = nil
        if importSettings, manifest.hasSettings, let dir = extractDir {
            let settingsData = try? Data(contentsOf: dir.appendingPathComponent("settings.json"))
            let settingsOutcome: ImportedSettingsOutcome? = await MainActor.run {
                guard let settingsData else { return nil }
                let checked = ImportedSettingsRule.merge(settingsData, into: AudioEngine.shared.appSettings)
                if checked.imported {
                    AudioEngine.shared.appSettings = checked.settings
                }
                return checked
            }
            if let settingsOutcome {
                settingsImported = settingsOutcome.imported
                settingsLine = settingsOutcome.line
                os_log("[Q-BEATS][IMPORT] impostazioni %{public}@", log: .default, type: .default,
                       settingsOutcome.logLine)
            } else {
                // Il manifesto dice che le impostazioni ci sono, ma il file non si legge: 6.5, «not imported».
                settingsLine = .notImported
                os_log("[Q-BEATS][IMPORT] impostazioni entrati:0 saltati:0 file-illeggibile:1 (settings.json non si legge)",
                       log: .default, type: .default)
            }
        }

        // ⚠️ CORRETTO A464 — qui c'era «Cleanup: nel `defer` in testa (A443).»: da A464 la cartella estratta la toglie
        // la chiusura del foglio (par. 2.4).

        return ImportResult(
            settingsImported: settingsImported,
            settingsLine: settingsLine,
            songsImported: report.songsAdded.count,
            songsReplaced: report.songsReplaced.count,
            setlistsImported: report.setlistsAdded.count,
            setlistsReplaced: report.setlistsReplaced.count,
            songsKept: plan.songCounts.kept,
            songsSame: plan.songCounts.same,
            setlistsKept: plan.setlistCounts.kept,
            setlistsSame: plan.setlistCounts.same,
            audioFilesImported: audioFilesImported,
            songsWithBaseNotImported: songsWithBaseNotImported,
            notSavedToDevice: notSavedToDevice,
            rejectedSongs: plan.rejected,
            shortenedShows: report.shortenedShows,
            items: ImportResultItems.make(plan: plan, report: report)
        )
    }

    // MARK: - Utilities

    /// A443 (par. 2.6) — la cartella delle basi dalla cartella dei dati scelta nel caricamento: prima della fine del
    /// caricamento non c'e', e la stima e' 0.
    /// A464 (mandato A464, par. 2.4) — toglie la cartella estratta di un backup, con una riga di registro; niente se non
    /// c'e' (gia' tolta). E' una cartella temporanea dell'app (`temporaryDirectory`), non un file dell'utente.
    static func removeExtracted(_ manifest: BackupManifest, where place: String) {
        guard let dir = manifest.extractedDir, FileManager.default.fileExists(atPath: dir.path) else { return }
        do {
            try FileManager.default.removeItem(at: dir)
            os_log("[Q-BEATS][IMPORT] cartella estratta tolta dove:%{public}@ nome:%{public}@",
                   log: .default, type: .default, place, dir.lastPathComponent)
        } catch {
            os_log("[Q-BEATS][IMPORT] cartella estratta non tolta dove:%{public}@ nome:%{public}@ errore:%{public}@",
                   log: .default, type: .error, place, dir.lastPathComponent, String(describing: error))
        }
    }

    /// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.4) — prima di «Export»: le canzoni scelte la cui base non c'e' sul
    /// telefono. Legge solo se i file esistono, sul filo principale, come la stima del peso qui sotto. Nelle build DEBUG
    /// il guasto «la base della prima canzone che ne ha una risulta assente» vale gia' qui, senza spegnersi (si spegne
    /// quando scatta nell'export).
    @MainActor
    static func songsWithMissingBase(for songs: [Song], includeAudio: Bool, store: QBeatsStore) -> [Song] {
        guard let base = store.backtracksFolderURL else { return [] }
        #if DEBUG
        let firstWithBase = CatalogFaults.shared.isMissingBaseFaultArmed
            ? songs.first(where: { $0.backtrackFilename != nil })?.backtrackFilename : nil
        #else
        let firstWithBase: String? = nil
        #endif
        return BackupLeftOutBases.songsWithMissingBase(songs, includeAudio: includeAudio) { filename in
            if filename == firstWithBase { return false }
            return FileManager.default.fileExists(atPath: base.appendingPathComponent(filename).path)
        }
    }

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
}
