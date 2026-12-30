import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — IL PIANO DELL'IMPORT (par. 2.4; Mauro 27/11 risposta 2b, 29/11 D4-3)
//
// Funzione pura, per il banco: riceve il manifesto, le canzoni e gli show scelti nel foglio e le canzoni e gli show del
// telefono, e rende che cosa entra. `QBeatsBackupManager.importSelected` la applica; la sua logica di oggi (le impostazioni, il
// cancello di A443, l'audio) resta li'. Il piano non tocca le impostazioni ne' I1, I2, I3.
//
// Le regole:
// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.1, 2.4 e 2.10) — prima: «si controllano solo le canzoni scelte; una
// scelta e non ammessa non entra», «i duplicati si rinominano come oggi («<nome> (importato <data>)», id nuovo), solo fra
// le ammesse», «negli show scelti si tolgono gli id delle canzoni scelte e rifiutate, e solo quelli» e «uno show che nomina
// una canzone non scelta, o non presente nel backup, resta com'e' oggi (mandato 5)» (il mandato 5 non aveva toccato
// l'import). Ora:
//   - ogni canzone del backup sta in un caso solo, in quest'ordine: a) fuori misura, non entra mai, scelta o no, e il
//     risultato dice quale e perche' (se il telefono ha quell'id resta la sua); b) gia' sul telefono, uguale: non cambia
//     niente; c) gia' sul telefono, diversa: resta quella del telefono («Keep»), oppure quella del backup la sostituisce
//     («Replace», gli id in `replaceSongIDs`); d) non sul telefono: entra se e' scelta, col suo id e col suo nome. Per gli
//     show i casi sono b, c e d. Le copie rinominate non nascono piu';
//     ⚠️ CORRETTO A474 (28/12/2026; mandato A474, par. 5; CD022, 175 A) — prima: «Mine» e «Backup», qui e nei commenti
//     sotto: sono i nomi di prima delle due voci. La regola e' la stessa;
//   - nessuno show entra con canzoni che non ci sono, per qualunque motivo (`ImportShowTrim`); uno show che resta senza
//     canzoni entra lo stesso (D4-3: la canzone si toglie, lo show non si ferma);
//   - le analisi (manifest.backtracks) e i file audio si prendono solo dalle canzoni ammesse: l'audio di una rifiutata
//     non si copia (se un'ammessa ha lo stesso nome di file, il file entra perche' serve all'ammessa).

/// Una canzone fuori misura, rimasta fuori: il nome (quello del backup), la prima violazione e quante altre.
/// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.10) — prima: «Una canzone scelta e rimasta fuori»: scelta o no.
struct ImportRejectedSong: Equatable, Sendable {
    let name: String
    let firstViolation: AdmissibilityViolation
    let otherViolations: Int

    /// A472 (par. 2.9; CD011, A1) — il nome a schermo: vuoto o di soli spazi e' «Untitled song».
    var displayName: String {
        CatalogDeletion.songName(name)
    }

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

/// Uno show che entra, nuovo o sostituito, accorciato: il nome, quante canzoni aveva nel backup, quante ne restano, le canzoni tolte.
struct ImportShortenedShow: Equatable, Sendable {
    let name: String
    let originalCount: Int
    let remainingCount: Int
    let removed: [ImportRemovedSong]

    /// «Sagra · 11 of 12 songs»; lo show rimasto senza canzoni «Sagra · no songs»; senza nome «Untitled show · 11 of 12
    /// songs».
    /// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.10) — prima: «Sagra · 11 of 12 songs», e basta.
    var headline: String {
        AdmissibilityText.showShortened(name: name, remaining: remainingCount, original: originalCount)
    }

    /// «Without #5 Highway Star» (e le forme con due, tre o piu'; senza il nome, «Without #5»).
    var without: String {
        AdmissibilityText.showWithout(removed.map { (position: $0.position, name: $0.name) })
    }
}

/// A472 (par. 2.1) — i conti del piano, per le canzoni e per gli show. Le fuori misura e le nuove non scelte non ci sono.
struct ImportCounts: Equatable, Sendable {
    /// Non sul telefono, e scelte.
    var new = 0
    /// Gia' sul telefono, diverse, «Replace».
    var replaced = 0
    /// Gia' sul telefono, diverse, «Keep».
    var kept = 0
    /// Gia' sul telefono, uguali.
    var same = 0
}

struct BackupImportPlan {
    /// Le canzoni che entrano, nuove e da sostituire, nell'ordine del manifesto, com'erano nel backup.
    /// ⚠️ CORRETTO A472 — prima: «Le canzoni che entrano: le ammesse, coi duplicati rinominati.»
    let songsToAdd: [Song]
    /// A472 — gli id, fra quelle, che sostituiscono la canzone del telefono.
    let replacingSongIDs: Set<UUID>
    /// A472 — per id, il nome della base che la canzone del telefono da sostituire ha adesso; chi non ne ha non c'e'.
    let replacedBaseNames: [UUID: String]
    /// Le voci del manifesto delle canzoni che entrano (per l'audio), una per ogni posto di `songsToAdd`.
    let admittedEntries: [BackupSongEntry]
    /// Tutte le canzoni fuori misura del backup, scelte o no.
    let rejected: [ImportRejectedSong]
    /// A472 — gli show che entrano com'erano nel backup, nell'ordine del manifesto: li accorcia il passo unico.
    let setlistsToImport: [Setlist]
    /// A472 — gli id, fra quelli, che sostituiscono lo show del telefono.
    let replacingSetlistIDs: Set<UUID>
    /// La previsione: gli show che entrano, accorciati dove serve. Fa fede il passo unico (`CatalogImportStep.apply`), che
    /// chiama la stessa regola sul catalogo del momento.
    let setlists: [Setlist]
    /// La previsione: solo gli show toccati.
    let shortenedShows: [ImportShortenedShow]
    /// A472 — i nomi delle canzoni del backup, per id.
    let backupSongNames: [UUID: String]
    /// A474 (par. 3.7) — gli id delle canzoni del telefono come saranno dopo l'import: quelle che ha, piu' quelle che entrano.
    let phoneSongIDsAfter: Set<UUID>
    /// Le analisi del manifesto delle canzoni che entrano.
    let incomingBacktracks: [BacktrackFile]
    /// A472 — i conti, per il registro (e per il foglio).
    let songCounts: ImportCounts
    let setlistCounts: ImportCounts
    /// A476 (30/12/2026; mandato A476, par. 5.1) — le diverse su «Keep»: le voci del telefono (`.different`), nell'ordine del
    /// backup, tante quante ne conta `kept`.
    let keptSongs: [Song]
    let keptSetlists: [Setlist]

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

    /// Il piano. `songIDs` e `setlistIDs`: le spunte del foglio, che contano solo per quello che il telefono non ha.
    /// `replaceSongIDs` e `replaceSetlistIDs`: gli id con la scelta «Replace»; per tutti gli altri vale «Keep».
    /// `phoneSongs` e `phoneSetlists`: il catalogo in memoria.
    /// ⚠️ CORRETTO A472 — prima: «`dateTag` e' la data del nome dei duplicati (oggi `QBeatsBackupManager.formattedDate()`).»
    static func make(manifest: BackupManifest,
                     songIDs: Set<UUID>,
                     setlistIDs: Set<UUID>,
                     replaceSongIDs: Set<UUID>,
                     replaceSetlistIDs: Set<UUID>,
                     phoneSongs: [Song],
                     phoneSetlists: [Setlist]) -> BackupImportPlan {
        let phoneSongsByID = Dictionary(grouping: phoneSongs, by: \.id)
        let phoneSetlistsByID = Dictionary(grouping: phoneSetlists, by: \.id)

        var entering: [BackupSongEntry] = []
        var replacingSongIDs: Set<UUID> = []
        var replacedBaseNames: [UUID: String] = [:]
        var rejected: [ImportRejectedSong] = []
        var songCounts = ImportCounts()
        var keptSongs: [Song] = []
        for entry in manifest.songs {
            let song = entry.song
            switch songCase(song, onPhone: phoneSongsByID[song.id] ?? []) {
            case .outOfRange(let left): rejected.append(left)
            case .admitted(.same): songCounts.same += 1
            case .admitted(.new):
                guard songIDs.contains(song.id) else { continue }
                songCounts.new += 1
                entering.append(entry)
            case .admitted(.different(let phoneSong)):
                guard replaceSongIDs.contains(song.id) else {
                    songCounts.kept += 1
                    keptSongs.append(phoneSong)
                    continue
                }
                songCounts.replaced += 1
                entering.append(entry)
                replacingSongIDs.insert(song.id)
                replacedBaseNames[song.id] = phoneSong.backtrackFilename
            }
        }

        var backupSongNames: [UUID: String] = [:]
        for entry in manifest.songs where backupSongNames[entry.song.id] == nil {
            backupSongNames[entry.song.id] = entry.song.name
        }

        var setlistsToImport: [Setlist] = []
        var replacingSetlistIDs: Set<UUID> = []
        var setlistCounts = ImportCounts()
        var keptSetlists: [Setlist] = []
        for entry in manifest.setlists {
            let show = entry.setlist
            switch setlistCase(show, onPhone: phoneSetlistsByID[show.id] ?? []) {
            case .same: setlistCounts.same += 1
            case .new:
                guard setlistIDs.contains(show.id) else { continue }
                setlistCounts.new += 1
                setlistsToImport.append(show)
            case .different(let phoneShow):
                guard replaceSetlistIDs.contains(show.id) else {
                    setlistCounts.kept += 1
                    keptSetlists.append(phoneShow)
                    continue
                }
                setlistCounts.replaced += 1
                setlistsToImport.append(show)
                replacingSetlistIDs.insert(show.id)
            }
        }

        // La previsione degli show, con le canzoni del telefono come saranno dopo l'import.
        let phoneSongIDsAfter = Set(phoneSongs.map(\.id)).union(entering.map(\.song.id))
        let trimmed = setlistsToImport.map {
            ImportShowTrim.trim($0, phoneSongIDs: phoneSongIDsAfter, backupSongNames: backupSongNames)
        }

        // Le analisi: solo i nomi di file delle canzoni che entrano.
        let enteringFilenames = Set(entering.compactMap(\.song.backtrackFilename))
        let incoming = (manifest.backtracks ?? []).filter { enteringFilenames.contains($0.filename) }

        return BackupImportPlan(songsToAdd: entering.map(\.song),
                                replacingSongIDs: replacingSongIDs,
                                replacedBaseNames: replacedBaseNames,
                                admittedEntries: entering,
                                rejected: rejected,
                                setlistsToImport: setlistsToImport,
                                replacingSetlistIDs: replacingSetlistIDs,
                                setlists: trimmed.map(\.setlist),
                                shortenedShows: trimmed.compactMap(\.shortened),
                                backupSongNames: backupSongNames,
                                phoneSongIDsAfter: phoneSongIDsAfter,
                                incomingBacktracks: incoming,
                                songCounts: songCounts,
                                setlistCounts: setlistCounts,
                                keptSongs: keptSongs,
                                keptSetlists: keptSetlists)
    }

    /// A474 (par. 3.7) — la previsione di uno show qualunque del backup, anche non scelto o con «Keep»: com'e' se lo prendi,
    /// con le canzoni che ci saranno dopo questo import. La regola e' quella degli show che entrano (`ImportShowTrim`).
    func forecast(of show: Setlist) -> ImportShowTrim.Outcome {
        ImportShowTrim.trim(show, phoneSongIDs: phoneSongIDsAfter, backupSongNames: backupSongNames)
    }

    // A474 (28/12/2026; mandato A474, par. 3.2) — in che caso sta ogni voce del backup lo decidono queste due funzioni, per
    // il piano e per il foglio (`ImportSheetContent`): che cosa ne fanno le scelte dell'utente lo aggiunge chi chiama.
    // ⚠️ CORRETTO A474 — prima: una sola `importCase`, privata, che riceveva anche la spunta e la scelta e rendeva «tenuta» e
    // «non scelta», e il controllo della misura scritto dentro `make`. I casi e l'ordine sono gli stessi.

    /// A472 (par. 2.1) — il caso di una canzone ammessa, o di uno show, del backup.
    enum ImportCase<Item> {
        /// Gia' sul telefono, uguale.
        case same
        /// Gia' sul telefono, diversa: con «Replace» sostituisce questa voce (la prima con quell'id).
        case different(Item)
        /// Non sul telefono.
        case new
    }

    /// Il caso di una canzone del backup: prima la misura, poi il telefono.
    enum ImportSongCase {
        case outOfRange(ImportRejectedSong)
        case admitted(ImportCase<Song>)
    }

    /// `onPhone`: le canzoni del telefono con lo stesso id.
    static func songCase(_ song: Song, onPhone: [Song]) -> ImportSongCase {
        if let summary = SectionAdmissibility.summary(of: song) {
            return .outOfRange(ImportRejectedSong(name: song.name, firstViolation: summary.first,
                                                  otherViolations: summary.others))
        }
        return .admitted(importCase(onPhone: onPhone, isSame: { EditorSaveRule.sameSaved(song, $0) }))
    }

    /// `onPhone`: gli show del telefono con lo stesso id.
    static func setlistCase(_ show: Setlist, onPhone: [Setlist]) -> ImportCase<Setlist> {
        importCase(onPhone: onPhone, isSame: { ShowSaveRule.sameSaved(show, $0) })
    }

    /// `onPhone`: le voci del telefono con lo stesso id (piu' d'una solo dopo un import di prima di A472): «uguale» se una
    /// di loro e' uguale.
    private static func importCase<Item>(onPhone: [Item], isSame: (Item) -> Bool) -> ImportCase<Item> {
        guard let first = onPhone.first else { return .new }
        return onPhone.contains(where: isSame) ? .same : .different(first)
    }

    /// Il decoder del manifesto, quello di `QBeatsBackupManager.parse` (date ISO 8601), qui perche' il banco lo usi
    /// sulle fixture dei file di prova (mandato, par. 5 g). Il manager lo prende da qui: un decoder solo.
    static func makeManifestDecoder() -> JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }
}
