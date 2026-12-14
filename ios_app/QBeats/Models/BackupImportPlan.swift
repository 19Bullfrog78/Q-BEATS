import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — IL PIANO DELL'IMPORT (par. 2.4; Mauro 27/11 risposta 2b, 29/11 D4-3)
//
// Funzione pura, per il banco: riceve il manifesto, le canzoni e gli show scelti nel foglio e gli id gia' sul telefono,
// e rende che cosa entra. `QBeatsBackupManager.importSelected` la applica; la sua logica di oggi (le impostazioni, il
// cancello di A443, l'audio) resta li'. Il piano non tocca le impostazioni ne' I1, I2, I3.
//
// Le regole:
//   - si controllano solo le canzoni scelte; una scelta e non ammessa non entra (il risultato dice quale e perche');
//   - i duplicati si rinominano come oggi («<nome> (importato <data>)», id nuovo), solo fra le ammesse;
//   - negli show scelti si tolgono gli id delle canzoni scelte e rifiutate, e solo quelli; uno show che resta senza
//     canzoni entra lo stesso (D4-3: la canzone si toglie, lo show non si ferma); uno show che nomina una canzone non
//     scelta, o non presente nel backup, resta com'e' oggi (mandato 5);
//   - le analisi (manifest.backtracks) e i file audio si prendono solo dalle canzoni ammesse: l'audio di una rifiutata
//     non si copia (se un'ammessa ha lo stesso nome di file, il file entra perche' serve all'ammessa).

/// Una canzone scelta e rimasta fuori: il nome (quello del backup), la prima violazione e quante altre.
struct ImportRejectedSong: Equatable, Sendable {
    let name: String
    let firstViolation: AdmissibilityViolation
    let otherViolations: Int

    /// La seconda riga di 3.1: «BPM 640 · allowed 20–500», con « · +N more» se ci sono altre violazioni.
    var line: String {
        AdmissibilityText.rejectedSongLine(first: firstViolation, others: otherViolations)
    }
}

/// Una canzone tolta da uno show: la posizione nello show del backup (contata da 1) e il nome.
struct ImportRemovedSong: Equatable, Sendable {
    let position: Int
    let name: String
}

/// Uno show scelto e accorciato: il nome, quante canzoni aveva nel backup, quante ne restano, le canzoni tolte.
struct ImportShortenedShow: Equatable, Sendable {
    let name: String
    let originalCount: Int
    let remainingCount: Int
    let removed: [ImportRemovedSong]

    /// «Sagra · 11 of 12 songs».
    var headline: String {
        AdmissibilityText.showShortened(name: name, remaining: remainingCount, original: originalCount)
    }

    /// «Without #5 Highway Star» (e le forme con due, tre o piu').
    var without: String {
        AdmissibilityText.showWithout(removed.map { (position: $0.position, name: $0.name) })
    }
}

struct BackupImportPlan {
    /// Le canzoni che entrano: le ammesse, coi duplicati rinominati.
    let songsToAdd: [Song]
    let songsDuplicated: Int
    /// Le voci del manifesto delle canzoni ammesse (per l'audio), nell'ordine del manifesto.
    let admittedEntries: [BackupSongEntry]
    let rejected: [ImportRejectedSong]
    /// Gli show scelti, accorciati dove serve, nell'ordine del manifesto.
    let setlists: [Setlist]
    /// Solo gli show toccati.
    let shortenedShows: [ImportShortenedShow]
    /// Le analisi del manifesto delle canzoni ammesse.
    let incomingBacktracks: [BacktrackFile]

    /// I nomi dei file audio da copiare: solo dalle ammesse, nell'ordine del manifesto.
    /// ⚠️ CORRETTO A462 (13/12/2026; mandato A462, par. 2.1). «da copiare» non vale piu': questi sono i nomi dell'audio che
    /// le voci ammesse portano, senza nessun controllo. Quali basi entrano lo decide `BackupBaseRule.decide`
    /// (Models/BackupBaseRule.swift), che `QBeatsBackupManager.importSelected` applica; qui il valore resta per il banco
    /// (`BackupImportPlanTests`), l'app non lo legge. Anche `songsToAdd` e `incomingBacktracks` sono il piano prima delle
    /// basi: una canzone la cui base non entra perde il nome della base (`BackupBaseRule.songs`), e la sua analisi non
    /// entra (`BackupBaseRule.backtracks`).
    var audioFilenames: [String] {
        admittedEntries.compactMap(\.audioFilename)
    }

    /// Il piano. `dateTag` e' la data del nome dei duplicati (oggi `QBeatsBackupManager.formattedDate()`).
    static func make(manifest: BackupManifest,
                     songIDs: Set<UUID>,
                     setlistIDs: Set<UUID>,
                     existingIDs: Set<UUID>,
                     dateTag: String) -> BackupImportPlan {
        let selectedEntries = manifest.songs.filter { songIDs.contains($0.song.id) }

        var admittedEntries: [BackupSongEntry] = []
        var rejected: [ImportRejectedSong] = []
        var rejectedIDs: Set<UUID> = []
        for entry in selectedEntries {
            if let summary = SectionAdmissibility.summary(of: entry.song) {
                rejected.append(ImportRejectedSong(name: entry.song.name, firstViolation: summary.first,
                                                   otherViolations: summary.others))
                rejectedIDs.insert(entry.song.id)
            } else {
                admittedEntries.append(entry)
            }
        }

        // I duplicati, come oggi (QBeatsBackupManager.swift, importSelected), solo sulle ammesse.
        var songsToAdd: [Song] = []
        var songsDuplicated = 0
        for entry in admittedEntries {
            var song = entry.song
            if existingIDs.contains(song.id) {
                song = Song(
                    id: UUID(),
                    name: "\(song.name) (importato \(dateTag))",
                    sections: song.sections,
                    countIn: song.countIn,
                    backtrackFilename: song.backtrackFilename,
                    metronomeMode: song.metronomeMode
                )
                songsDuplicated += 1
            }
            songsToAdd.append(song)
        }

        // Gli show scelti: via gli id delle canzoni scelte e rifiutate, e solo quelli.
        var nameByID: [UUID: String] = [:]
        for entry in manifest.songs where nameByID[entry.song.id] == nil {
            nameByID[entry.song.id] = entry.song.name
        }
        var setlists: [Setlist] = []
        var shortened: [ImportShortenedShow] = []
        for entry in manifest.setlists where setlistIDs.contains(entry.setlist.id) {
            var setlist = entry.setlist
            var removed: [ImportRemovedSong] = []
            var kept: [UUID] = []
            for (offset, id) in setlist.songIDs.enumerated() {
                if rejectedIDs.contains(id) {
                    removed.append(ImportRemovedSong(position: offset + 1, name: nameByID[id] ?? ""))
                } else {
                    kept.append(id)
                }
            }
            if !removed.isEmpty {
                shortened.append(ImportShortenedShow(name: setlist.name, originalCount: setlist.songIDs.count,
                                                     remainingCount: kept.count, removed: removed))
                setlist.songIDs = kept
            }
            setlists.append(setlist)
        }

        // Le analisi: solo i nomi di file delle canzoni ammesse (le duplicate tengono il nome del file).
        let admittedFilenames = Set(admittedEntries.compactMap(\.song.backtrackFilename))
        let incoming = (manifest.backtracks ?? []).filter { admittedFilenames.contains($0.filename) }

        return BackupImportPlan(songsToAdd: songsToAdd,
                                songsDuplicated: songsDuplicated,
                                admittedEntries: admittedEntries,
                                rejected: rejected,
                                setlists: setlists,
                                shortenedShows: shortened,
                                incomingBacktracks: incoming)
    }

    /// La testata del risultato (133): «Nothing imported» quando non e' entrato niente: zero canzoni, zero show,
    /// impostazioni non importate, zero file audio. Se e' entrata anche una cosa sola, «Import complete» come oggi.
    static func nothingImported(songsImported: Int, setlistsImported: Int, settingsImported: Bool,
                                audioFilesImported: Int) -> Bool {
        songsImported == 0 && setlistsImported == 0 && !settingsImported && audioFilesImported == 0
    }

    /// Il decoder del manifesto, quello di `QBeatsBackupManager.parse` (date ISO 8601), qui perche' il banco lo usi
    /// sulle fixture dei file di prova (mandato, par. 5 g). Il manager lo prende da qui: un decoder solo.
    static func makeManifestDecoder() -> JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }
}
