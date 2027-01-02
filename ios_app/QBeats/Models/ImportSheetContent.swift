import Foundation

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1 (28/12/2026) — CHE COSA DICE IL FOGLIO DELL'IMPORT PRIMA DI «IMPORT» ===
// Mandato A474, par. 3; CD012 §3.1; CD013 _3 A1-A4 e 2.1; CD014 _2 §3.2; CD021 _2 §3-§5; CD022. Una funzione pura: dal
// manifesto, dal telefono e dalle scelte di adesso rende tutto quello che il foglio mostra. Il foglio (il pezzo D2) la
// richiama a ogni tocco e disegna. Niente disco, niente registro, niente SwiftUI.
//
// Una regola sola (par. 3.2): i casi li decidono `BackupImportPlan.songCase` e `setlistCase`; che cosa entra e gli show
// accorciati li dice il piano vero, `BackupImportPlan.make`, fatto con le scelte di adesso; le basi `BackupBaseRule.decide`.
// Cosi' il foglio non puo' promettere una cosa e l'import farne un'altra (FoglioImportA474Tests lo controlla).
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 2.3) — prima: «rende tutto quello che il foglio mostra. Il foglio (il pezzo
// D2) la richiama a ogni tocco e disegna» (`make`). Quel foglio non c'e' piu': che cosa si legge lo rende `ImportPages`. Qui
// restano le scelte, i casi, e i tre pezzi della regola che le pagine chiedono (`ImportSheetContent`).
// ⚠️ CORRETTO A479 — «Keep», «Replace» e «Include audio», qui sotto, a schermo sono «This device», «Backup» e «Audio»; la
// «scheda» e' una riga di una pagina.

/// Le due voci della scelta su quello che il telefono ha gia', diverso.
enum ImportSheetChoice: Equatable, Sendable {
    case keep, replace
}

/// Le scelte dell'utente. Il foglio le tiene e le passa a ogni tocco; quello che va all'import e'
/// `ImportPages.effectiveChoices`.
/// ⚠️ CORRETTO A479 — prima: «`ImportSheetContent.effectiveChoices`».
struct ImportSheetChoices: Equatable, Sendable {
    /// Le spunte sulle nuove.
    var songIDs: Set<UUID> = []
    var setlistIDs: Set<UUID> = []
    /// «Replace» sulle diverse; chi non c'e' e' su «Keep».
    var replaceSongIDs: Set<UUID> = []
    var replaceSetlistIDs: Set<UUID> = []
    /// Le due levette.
    var includeAudio = false
    var importSettings = false

    /// Com'e' il foglio appena aperto (par. 3.4, 3.5, 3.8, 3.10): le nuove tutte spuntate, le diverse su «Keep», «Include
    /// audio» accesa se il backup porta l'audio di almeno una canzone, anche dove la levetta non c'e'. «App settings» (174 A)
    /// parte spenta se non c'e' niente di nuovo che possa entrare e almeno una canzone o uno show c'e' gia' sul telefono,
    /// uguale o diverso; se no accesa. Una fuori misura non e' ne' nuova ne' gia' presente. Sono valori di partenza: le
    /// scelte dopo non li cambiano.
    /// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 2.1) — prima: ««Include audio» accesa se c'e'».
    static func atOpening(manifest: BackupManifest, phoneSongs: [Song], phoneSetlists: [Setlist]) -> ImportSheetChoices {
        let cases = ImportSheetCases(manifest: manifest, phoneSongs: phoneSongs, phoneSetlists: phoneSetlists)
        let nothingNew = cases.newSongs.isEmpty && cases.newShows.isEmpty
        return ImportSheetChoices(songIDs: Set(cases.newSongs.map(\.song.id)),
                                  setlistIDs: Set(cases.newShows.map(\.id)),
                                  includeAudio: cases.carriesAudio,
                                  importSettings: manifest.hasSettings && !(nothingNew && cases.hasSomethingOnPhone))
    }
}

/// Le voci del backup, ognuna nel suo caso, nell'ordine del backup.
/// A476 (30/12/2026; mandato A476, par. 4) — non piu' privato: lo leggono anche le pagine nuove (`ImportPages`). Accanto a ogni
/// diversa c'e' la voce del telefono, quella che da' il piano (`.different`).
struct ImportSheetCases {
    var outOfRange: [(song: Song, rejected: ImportRejectedSong)] = []
    var differentSongs: [(entry: BackupSongEntry, onPhone: Song)] = []
    var newSongs: [BackupSongEntry] = []
    var sameSongs = 0
    var differentShows: [(show: Setlist, onPhone: Setlist)] = []
    var newShows: [Setlist] = []
    var sameShows = 0
    /// Il manifesto nomina l'audio di almeno una canzone, qualunque caso abbia (mandato A475, par. 2.1).
    let carriesAudio: Bool

    init(manifest: BackupManifest, phoneSongs: [Song], phoneSetlists: [Setlist]) {
        carriesAudio = manifest.songs.contains { $0.audioFilename != nil }
        let phoneSongsByID = Dictionary(grouping: phoneSongs, by: \.id)
        for entry in manifest.songs {
            switch BackupImportPlan.songCase(entry.song, onPhone: phoneSongsByID[entry.song.id] ?? []) {
            case .outOfRange(let rejected): outOfRange.append((song: entry.song, rejected: rejected))
            case .admitted(.same): sameSongs += 1
            case .admitted(.different(let phoneSong)): differentSongs.append((entry: entry, onPhone: phoneSong))
            case .admitted(.new): newSongs.append(entry)
            }
        }
        let phoneSetlistsByID = Dictionary(grouping: phoneSetlists, by: \.id)
        for entry in manifest.setlists {
            let show = entry.setlist
            switch BackupImportPlan.setlistCase(show, onPhone: phoneSetlistsByID[show.id] ?? []) {
            case .same: sameShows += 1
            case .different(let phoneShow): differentShows.append((show: show, onPhone: phoneShow))
            case .new: newShows.append(show)
            }
        }
    }

    /// Almeno una canzone o uno show c'e' gia', uguale o diverso.
    var hasSomethingOnPhone: Bool {
        sameSongs > 0 || sameShows > 0 || !differentSongs.isEmpty || !differentShows.isEmpty
    }

    /// La levetta «Include audio»: il manifesto nomina l'audio di una canzone nuova o diversa. Vale il manifesto e non il
    /// file: se il file manca, la levetta c'e' e la scheda dice «Without backing track».
    var offersAudio: Bool {
        (newSongs + differentSongs.map { $0.entry }).contains { $0.audioFilename != nil }
    }

    /// Tutto quello che c'e' nel backup e' gia' sul telefono, uguale (par. 3.9).
    var isAllSame: Bool {
        outOfRange.isEmpty && differentSongs.isEmpty && newSongs.isEmpty && differentShows.isEmpty && newShows.isEmpty
            && sameSongs + sameShows > 0
    }

    /// Le scelte che valgono: senza quelle rimaste su voci che non sono piu' in quel caso. La chiamano le pagine
    /// (`ImportPages`). Dove la levetta dell'audio non c'e', l'audio vale acceso se il backup ne porta almeno uno (mandato A475,
    /// par. 2.1): una nuova che nomina una base che il backup non porta lo dice prima e dopo l'import.
    /// ⚠️ CORRETTO A479 — prima: «(`ImportSheetContent.effectiveChoices`)» e «la chiamano il foglio di oggi e le pagine nuove».
    func effectiveChoices(_ choices: ImportSheetChoices, hasSettings: Bool) -> ImportSheetChoices {
        ImportSheetChoices(songIDs: choices.songIDs.intersection(newSongs.map(\.song.id)),
                           setlistIDs: choices.setlistIDs.intersection(newShows.map(\.id)),
                           replaceSongIDs: choices.replaceSongIDs.intersection(differentSongs.map { $0.entry.song.id }),
                           replaceSetlistIDs: choices.replaceSetlistIDs.intersection(differentShows.map { $0.show.id }),
                           includeAudio: offersAudio ? choices.includeAudio : carriesAudio,
                           importSettings: choices.importSettings && hasSettings)
    }
}

/// I pezzi della regola che le pagine chiedono. A479: prima era anche il contenuto del foglio vecchio; e' rimasto il nome.
enum ImportSheetContent {

    /// «Import» acceso: entra almeno una canzone o uno show, o le impostazioni. La chiamano le pagine (`ImportPages`).
    /// ⚠️ CORRETTO A479 — prima: «la chiamano il foglio di oggi e le pagine nuove».
    static func importIsOn(plan: BackupImportPlan, effective: ImportSheetChoices) -> Bool {
        !plan.songsToAdd.isEmpty || !plan.setlistsToImport.isEmpty || effective.importSettings
    }

    /// I nomi degli show che entrano e nominano questa canzone, se il telefono non ce l'ha e non ce l'avra'. La chiamano le
    /// pagine.
    /// ⚠️ CORRETTO A479 — prima: «la chiamano il foglio di oggi e le pagine nuove».
    static func showNamesWithout(_ id: UUID, plan: BackupImportPlan) -> [String] {
        guard !plan.phoneSongIDsAfter.contains(id) else { return [] }
        return plan.setlistsToImport.filter { $0.songIDs.contains(id) }.map(\.name)
    }

    /// Che cosa succede alle basi delle voci che entrano.
    struct Bases {
        /// Le canzoni che restano senza base, nell'ordine delle voci.
        var losing: [Song] = []
        /// Quelle la cui base arriva dal backup: la regola le da' un nome, e il file c'e'.
        var arriving: [Song] = []
    }

    /// Le voci che entrano e la loro base (mandato A474, par. 3.8; CD013 _3 2.1; CD014 _2 §3.2). Chi tiene la base del telefono
    /// (157 A) non conta. La base arriva se la regola la fa entrare e il suo file c'e' nel backup. Se non arriva, la canzone
    /// resta senza (`losing`) quando:
    ///   - «Include audio» e' accesa e il backup ne nomina una;
    ///   - accesa o spenta, la canzone sostituita sul telefono ne ha una, e la perde.
    /// Dopo l'import lo dice `BackupBaseRule.songsWithBaseNotImported`. Due sole differenze: la copia o lo scambio che
    /// falliscono si sanno solo dopo; una sostituita che nel backup non nomina nessuna base si dice solo prima.
    /// `ImportPages` la chiama anche per una diversa su «This device», come se fosse su «Backup». `replacedBaseNames`: la base
    /// che ha adesso la canzone del telefono, per ogni voce che entra e la sostituisce; gli id che non entrano non contano.
    /// ⚠️ CORRETTO A479 — prima: «il pezzo di `songsLosingBase` che lavora sulle voci che entrano, tirato fuori».
    static func bases(entering entries: [BackupSongEntry], includeAudio: Bool, phoneBaseNames: Set<String>,
                      replacedBaseNames: [UUID: String], backupBaseFiles: Set<String>) -> Bases {
        let decisions = BackupBaseRule.decide(entries: entries, includeAudio: includeAudio, phoneBaseNames: phoneBaseNames,
                                              replacedBaseNames: replacedBaseNames)
        var out = Bases()
        for (entry, decision) in zip(entries, decisions) where decision.keptPhoneBase == nil {
            let song = entry.song
            if let filename = decision.filename, backupBaseFiles.contains(filename) {
                out.arriving.append(song)
                continue
            }
            let isAskedFor = includeAudio && song.backtrackFilename != nil
            if isAskedFor || replacedBaseNames[song.id] != nil { out.losing.append(song) }
        }
        return out
    }
}
