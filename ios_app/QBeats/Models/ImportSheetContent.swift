import Foundation

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1 (28/12/2026) — CHE COSA DICE IL FOGLIO DELL'IMPORT PRIMA DI «IMPORT» ===
// Mandato A474, par. 3; CD012 §3.1; CD013 _3 A1-A4 e 2.1; CD014 _2 §3.2; CD021 _2 §3-§5; CD022. Una funzione pura: dal
// manifesto, dal telefono e dalle scelte di adesso rende tutto quello che il foglio mostra. Il foglio (il pezzo D2) la
// richiama a ogni tocco e disegna. Niente disco, niente registro, niente SwiftUI.
//
// Una regola sola (par. 3.2): i casi li decidono `BackupImportPlan.songCase` e `setlistCase`; che cosa entra e gli show
// accorciati li dice il piano vero, `BackupImportPlan.make`, fatto con le scelte di adesso; le basi `BackupBaseRule.decide`.
// Cosi' il foglio non puo' promettere una cosa e l'import farne un'altra (FoglioImportA474Tests lo controlla).

/// Le due voci della scelta su quello che il telefono ha gia', diverso.
enum ImportSheetChoice: Equatable, Sendable {
    case keep, replace
}

/// Le scelte dell'utente. Il foglio le tiene e le passa a ogni tocco; quello che va all'import e'
/// `ImportSheetContent.effectiveChoices`.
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

    /// Le scelte che valgono (`ImportSheetContent.effectiveChoices`). A476: prima stava dentro `ImportSheetContent.make`; la
    /// chiamano il foglio di oggi e le pagine nuove.
    func effectiveChoices(_ choices: ImportSheetChoices, hasSettings: Bool) -> ImportSheetChoices {
        ImportSheetChoices(songIDs: choices.songIDs.intersection(newSongs.map(\.song.id)),
                           setlistIDs: choices.setlistIDs.intersection(newShows.map(\.id)),
                           replaceSongIDs: choices.replaceSongIDs.intersection(differentSongs.map { $0.entry.song.id }),
                           replaceSetlistIDs: choices.replaceSetlistIDs.intersection(differentShows.map { $0.show.id }),
                           includeAudio: offersAudio ? choices.includeAudio : carriesAudio,
                           importSettings: choices.importSettings && hasSettings)
    }
}

struct ImportSheetContent: Equatable, Sendable {

    /// Una riga ambra di una scheda.
    enum Notice: Equatable, Sendable {
        case whole(String)
        /// Il nome si taglia coi puntini, la coda resta intera; lo spazio in mezzo lo mette la scheda.
        case cut(name: String, tail: String)
    }

    struct Card: Equatable, Sendable, Identifiable {
        let id: UUID
        let name: String
        /// La riga grigia; nil dove al suo posto ci sono le righe ambra, e sulle fuori misura.
        let detail: String?
        let notices: [Notice]
        /// Il triangolo sulla prima riga ambra. Le fuori misura non l'hanno: sta sulla riga sopra le schede (CD012 §3.1 a).
        let showsTriangle: Bool
        /// Una nuova: la spunta. Una diversa: «Replace». Una fuori misura: mai, non si sceglie.
        let isChosen: Bool
    }

    /// «Can't be imported (1)» e le sue schede, senza scelta.
    struct OutOfRange: Equatable, Sendable {
        let title: String
        let cards: [Card]
    }

    /// «Already on this device (20)»: le diverse, ognuna con «Keep» o «Replace».
    struct Different: Equatable, Sendable {
        let title: String
        /// «For all:»: la voce accesa; nil con le scelte miste, nessuna delle due.
        let forAll: ImportSheetChoice?
        let cards: [Card]
    }

    /// «Songs (14)»: le nuove, con «All».
    struct New: Equatable, Sendable {
        let title: String
        let isAllOn: Bool
        let cards: [Card]
    }

    /// Le canzoni, o gli show. nil: quella parte non c'e'.
    struct Part: Equatable, Sendable {
        let different: Different?
        /// La riga delle uguali: corta sotto la testata di `different`, intera se la testata non c'e'.
        let same: String?
        let new: New?
    }

    enum Kind: Equatable, Sendable {
        case songs, shows
    }

    /// «48 songs · 6 shows», tutto il backup.
    let totals: String
    /// Il blocco grande «Already on this device»; le righe sotto sono `songs.same` e `shows.same`.
    let isAlreadyAllHere: Bool
    let outOfRange: OutOfRange?
    /// «1 backing track left out» coi nomi, in cima.
    let basesLeftOut: BackupLeftOutBases.Line?
    /// La levetta «App settings» c'e'; se e' accesa lo dicono le scelte.
    let showsAppSettings: Bool
    /// La levetta «Include audio» c'e'. Se non c'e' vale accesa quando il backup porta l'audio di almeno una canzone: una
    /// nuova che nomina una base che il backup non porta ha «Without backing track» prima e «1 backing track not imported»
    /// dopo.
    /// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 2.1) — prima: «se non c'e' vale spenta», e quella base non la
    /// diceva nessuno.
    let showsIncludeAudio: Bool
    let songs: Part
    let shows: Part
    /// Dove si scrive «Keep yours, or replace it with the backup's.»; nil se non c'e' niente da scegliere.
    let keepOrReplaceUnder: Kind?
    /// «Import» acceso, per quello che c'e' da importare: import in corso, attesa e rifiuto li aggiunge il foglio.
    let isImportOn: Bool
    /// Le scelte che valgono, da passare all'import: senza le spunte e i «Replace» rimasti su voci che non sono piu' in quel
    /// caso. «App settings» che non c'e' vale spenta; «Include audio» che non c'e' vale quello che dice `showsIncludeAudio`.
    /// ⚠️ CORRETTO A475 — prima: «e con le levette che non ci sono spente».
    let effectiveChoices: ImportSheetChoices

    /// `backupBaseFiles`: i nomi dei file che ci sono davvero nella cartella `backtracks` del backup estratto.
    static func make(manifest: BackupManifest, phoneSongs: [Song], phoneSetlists: [Setlist],
                     choices: ImportSheetChoices, backupBaseFiles: Set<String>) -> ImportSheetContent {
        let cases = ImportSheetCases(manifest: manifest, phoneSongs: phoneSongs, phoneSetlists: phoneSetlists)
        let effective = cases.effectiveChoices(choices, hasSettings: manifest.hasSettings)
        let plan = BackupImportPlan.make(manifest: manifest, songIDs: effective.songIDs, setlistIDs: effective.setlistIDs,
                                         replaceSongIDs: effective.replaceSongIDs,
                                         replaceSetlistIDs: effective.replaceSetlistIDs,
                                         phoneSongs: phoneSongs, phoneSetlists: phoneSetlists)
        let withoutBase = songsLosingBase(plan: plan, includeAudio: effective.includeAudio, phoneSongs: phoneSongs,
                                          backupBaseFiles: backupBaseFiles)
        let withoutBaseIDs = Set(withoutBase.map(\.id))

        /// «Sagra will be without it»: gli show che entrano e la nominano, se il telefono non ha e non avra' la canzone.
        func missingFrom(_ id: UUID) -> [Notice] {
            guard let line = ImportSheetText.willBeWithout(showNames: showNamesWithout(id, plan: plan)) else { return [] }
            return [.cut(name: line.name, tail: line.tail)]
        }

        func songCard(_ entry: BackupSongEntry, isChosen: Bool) -> Card {
            let song = entry.song
            let losesBase = withoutBaseIDs.contains(song.id)
            // Il backup porta il suo audio: la voce nomina la base della sua canzone, e il file c'e'.
            let carriesAudio = entry.audioFilename.map { $0 == song.backtrackFilename && backupBaseFiles.contains($0) } ?? false
            let notices: [Notice] = losesBase ? [.whole(ImportSheetText.withoutBackingTrack)] : missingFrom(song.id)
            return Card(id: song.id, name: CatalogDeletion.songName(song),
                        detail: SongMetaLine.text(for: song, addsBackingTrack: carriesAudio && !losesBase),
                        notices: notices, showsTriangle: !notices.isEmpty, isChosen: isChosen)
        }

        func showCard(_ show: Setlist, isChosen: Bool) -> Card {
            let name = CatalogDeletion.showName(show)
            guard let shortened = plan.forecast(of: show).shortened else {
                return Card(id: show.id, name: name, detail: ImportSheetText.songs(show.songIDs.count), notices: [],
                            showsTriangle: false, isChosen: isChosen)
            }
            let left = ImportSheetText.songsLeft(shortened.remainingCount, of: shortened.originalCount)
            return Card(id: show.id, name: name, detail: nil, notices: [.whole(left), .whole(shortened.without)],
                        showsTriangle: true, isChosen: isChosen)
        }

        let outOfRangeCards = cases.outOfRange.map { left in
            Card(id: left.song.id, name: left.rejected.displayName, detail: nil,
                 notices: [.whole(left.rejected.line)] + missingFrom(left.song.id), showsTriangle: false, isChosen: false)
        }
        let songs = Part(
            different: different(title: ImportSheetText.songsHere, replaced: effective.replaceSongIDs,
                                 cards: cases.differentSongs.map {
                                     songCard($0.entry, isChosen: effective.replaceSongIDs.contains($0.entry.song.id))
                                 }),
            same: same(cases.sameSongs, underHeader: !cases.differentSongs.isEmpty, alone: ImportSheetText.sameSongs),
            new: new(title: ImportSheetText.newSongs, selected: effective.songIDs,
                     cards: cases.newSongs.map { songCard($0, isChosen: effective.songIDs.contains($0.song.id)) }))
        let shows = Part(
            different: different(title: ImportSheetText.showsHere, replaced: effective.replaceSetlistIDs,
                                 cards: cases.differentShows.map {
                                     showCard($0.show, isChosen: effective.replaceSetlistIDs.contains($0.show.id))
                                 }),
            same: same(cases.sameShows, underHeader: !cases.differentShows.isEmpty, alone: ImportSheetText.sameShows),
            new: new(title: ImportSheetText.newShows, selected: effective.setlistIDs,
                     cards: cases.newShows.map { showCard($0, isChosen: effective.setlistIDs.contains($0.id)) }))

        return ImportSheetContent(
            totals: ImportSheetText.totals(songs: manifest.songs.count, shows: manifest.setlists.count),
            isAlreadyAllHere: cases.isAllSame,
            outOfRange: outOfRangeCards.isEmpty ? nil
                : OutOfRange(title: ImportSheetText.cantBeImported(outOfRangeCards.count), cards: outOfRangeCards),
            basesLeftOut: BackupLeftOutBases.line(for: withoutBase),
            showsAppSettings: manifest.hasSettings,
            showsIncludeAudio: cases.offersAudio,
            songs: songs,
            shows: shows,
            keepOrReplaceUnder: songs.different != nil ? .songs : (shows.different != nil ? .shows : nil),
            isImportOn: importIsOn(plan: plan, effective: effective),
            effectiveChoices: effective)
    }

    // MARK: I pezzi

    /// «Import» acceso: entra almeno una canzone o uno show, o le impostazioni. A476: prima stava dentro `make`; la chiamano
    /// il foglio di oggi e le pagine nuove (`ImportPages`).
    static func importIsOn(plan: BackupImportPlan, effective: ImportSheetChoices) -> Bool {
        !plan.songsToAdd.isEmpty || !plan.setlistsToImport.isEmpty || effective.importSettings
    }

    /// I nomi degli show che entrano e nominano questa canzone, se il telefono non ce l'ha e non ce l'avra'. A476: prima stava
    /// dentro `make`; la chiamano il foglio di oggi e le pagine nuove.
    static func showNamesWithout(_ id: UUID, plan: BackupImportPlan) -> [String] {
        guard !plan.phoneSongIDsAfter.contains(id) else { return [] }
        return plan.setlistsToImport.filter { $0.songIDs.contains(id) }.map(\.name)
    }

    /// Le canzoni che entrano e restano senza base (par. 3.8; CD013 _3 2.1; CD014 _2 §3.2), nell'ordine del backup. Non chi
    /// tiene la base del telefono (157 A). La base arriva se la regola la fa entrare e il suo file c'e' nel backup. Se non
    /// arriva la riga c'e' quando:
    ///   - «Include audio» e' accesa e il backup ne nomina una;
    ///   - accesa o spenta, la canzone sostituita sul telefono ne ha una, e la perde.
    /// Dopo l'import lo dice `BackupBaseRule.songsWithBaseNotImported`. Due sole differenze: la copia o lo scambio che
    /// falliscono si sanno solo dopo; una sostituita che nel backup non nomina nessuna base si dice solo prima.
    static func songsLosingBase(plan: BackupImportPlan, includeAudio: Bool, phoneSongs: [Song],
                                backupBaseFiles: Set<String>) -> [Song] {
        bases(entering: plan.admittedEntries, includeAudio: includeAudio,
              phoneBaseNames: Set(phoneSongs.compactMap(\.backtrackFilename)), replacedBaseNames: plan.replacedBaseNames,
              backupBaseFiles: backupBaseFiles).losing
    }

    /// Che cosa succede alle basi delle voci che entrano.
    struct Bases {
        /// Le canzoni che restano senza base (`songsLosingBase`).
        var losing: [Song] = []
        /// Quelle la cui base arriva dal backup: la regola le da' un nome, e il file c'e'.
        var arriving: [Song] = []
    }

    /// A476 (30/12/2026; mandato A476, par. 4.7) — il pezzo di `songsLosingBase` che lavora sulle voci che entrano, tirato
    /// fuori: `ImportPages` lo chiama anche per una diversa su «This device», come se fosse su «Backup». `replacedBaseNames`:
    /// la base che ha adesso la canzone del telefono, per ogni voce che entra e la sostituisce; gli id che non entrano non
    /// contano.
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

    private static func different(title: (Int) -> String, replaced: Set<UUID>, cards: [Card]) -> Different? {
        guard !cards.isEmpty else { return nil }
        let forAll: ImportSheetChoice?
        if replaced.isEmpty {
            forAll = .keep
        } else {
            forAll = cards.allSatisfy(\.isChosen) ? .replace : nil
        }
        return Different(title: title(cards.count), forAll: forAll, cards: cards)
    }

    private static func same(_ count: Int, underHeader: Bool, alone: (Int) -> String) -> String? {
        guard count > 0 else { return nil }
        return underHeader ? ImportSheetText.sameUnderHeader(count) : alone(count)
    }

    private static func new(title: (Int) -> String, selected: Set<UUID>, cards: [Card]) -> New? {
        guard !cards.isEmpty else { return nil }
        return New(title: title(cards.count),
                   isAllOn: BackupSongSelection.isAllOn(selected: selected, songs: cards.map(\.id)), cards: cards)
    }
}
