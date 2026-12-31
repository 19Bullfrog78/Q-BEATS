import Foundation

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — IL FOGLIO DELL'IMPORT A PAGINE, PRIMA DI «IMPORT» ===
// Mandato A476, par. 4; CD025 _7 §0, §2 e §2 bis; VERIFICA_REFEREE_CD025-7, par. 3. Dal manifesto, dal telefono, dalle scelte
// di adesso e dai nomi dei file delle basi: la prima pagina (`firstPage`) e le tre dietro (`toImport`, `versions`,
// `cantImport`), ognuna per conto suo. Il foglio (`ImportView`) rifa' `ImportPages` a ogni tocco e chiede solo la pagina che si
// vede. Niente disco, niente registro, niente SwiftUI.
//
// Una regola sola, quella di A474: i casi li decide `ImportSheetCases`; che cosa entra lo dice `BackupImportPlan.make`, gli
// show accorciati `forecast(of:)`, le basi `BackupBaseRule.decide`; le scelte che valgono `ImportSheetCases.effectiveChoices`,
// «Import» acceso `ImportSheetContent.importIsOn`. Qui c'e' solo come si dice.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — prima: «(il pezzo E2)» e «sono quelli del foglio di oggi».

/// La prima pagina.
struct ImportFirstPage: Equatable, Sendable {
    /// Il primo riquadro: ogni riga c'e' solo se nel backup c'e' almeno una voce di quel caso, scelta o no.
    let toImport: BackupSummaryRow?
    let versions: BackupSummaryRow?
    let cantImport: BackupSummaryRow?
    /// Sotto il riquadro: «2 songs · 1 show already on this device».
    let alreadyHere: BackupPageLine?
    /// Tutto uguale: i numeri grandi, sotto «Already on this device». Vuoto se non e' tutto uguale.
    let allHere: [BackupBigNumber]
    /// nil: il backup non ha le impostazioni. Se la levetta e' accesa lo dice `effectiveChoices.importSettings`.
    let appSettings: BackupSummaryRow?
    /// nil: niente levetta e nessuna base lasciata fuori.
    let audio: BackupSummaryRow?
    /// La levetta di «Audio» c'e'; se e' accesa lo dice `effectiveChoices.includeAudio`.
    let audioHasSwitch: Bool
    let isImportOn: Bool
    /// Le scelte che valgono, da passare all'import.
    let effectiveChoices: ImportSheetChoices
}

/// Una voce di «Versions»: una canzone o uno show che il telefono ha, diverso.
struct ImportVersionRow: Equatable, Sendable, Identifiable {
    let id: UUID
    /// Il nome sul telefono, quello che l'utente conosce.
    let name: String
    /// La riga sola sotto il nome: in ambra, o in grigio.
    let note: BackupPageLine?
    let isNoteAmber: Bool
    let choice: ImportSheetChoice
    /// I valori dei due pulsanti, uno per riga, solo quelli che si leggono diversi. Hanno sempre lo stesso numero di righe.
    let phoneValues: [BackupPageLine]
    let backupValues: [BackupPageLine]

    /// Prima dei due pulsanti: il nome e la riga sotto.
    var spoken: String { BackupPageText.spoken([name] + (note.map { [$0.spoken] } ?? [])) }
    /// «This device, 120 BPM».
    var spokenThisDevice: String { BackupPageText.spoken([BackupPageText.thisDevice] + phoneValues.map(\.spoken)) }
    /// «Backup, 88 to 92.5 BPM, 7/8».
    var spokenBackup: String { BackupPageText.spoken([BackupPageText.backup] + backupValues.map(\.spoken)) }
}

struct ImportVersionsPage: Equatable, Sendable {
    struct Section: Equatable, Sendable {
        /// «Songs (2)».
        let title: String
        let spokenTitle: String
        let rows: [ImportVersionRow]
    }

    /// «For all:», uno solo per canzoni e show; nil con le scelte miste: nessuno dei due e' acceso.
    let forAll: ImportSheetChoice?
    let songs: Section?
    let shows: Section?
}

struct ImportPages {
    private let hasSettings: Bool
    private let cases: ImportSheetCases
    private let plan: BackupImportPlan
    private let phoneBaseNames: Set<String>
    private let backupBaseFiles: Set<String>
    /// Le scelte che valgono: senza quelle rimaste su voci che non sono piu' in quel caso.
    let effectiveChoices: ImportSheetChoices

    /// `backupBaseFiles`: i nomi dei file che ci sono davvero nella cartella `backtracks` del backup estratto.
    init(manifest: BackupManifest, phoneSongs: [Song], phoneSetlists: [Setlist], choices: ImportSheetChoices,
         backupBaseFiles: Set<String>) {
        let cases = ImportSheetCases(manifest: manifest, phoneSongs: phoneSongs, phoneSetlists: phoneSetlists)
        let effective = cases.effectiveChoices(choices, hasSettings: manifest.hasSettings)
        self.hasSettings = manifest.hasSettings
        self.cases = cases
        self.effectiveChoices = effective
        self.plan = BackupImportPlan.make(manifest: manifest, songIDs: effective.songIDs, setlistIDs: effective.setlistIDs,
                                          replaceSongIDs: effective.replaceSongIDs,
                                          replaceSetlistIDs: effective.replaceSetlistIDs,
                                          phoneSongs: phoneSongs, phoneSetlists: phoneSetlists)
        self.phoneBaseNames = Set(phoneSongs.compactMap(\.backtrackFilename))
        self.backupBaseFiles = backupBaseFiles
    }

    // MARK: La prima pagina (par. 4.1-4.5)

    func firstPage() -> ImportFirstPage {
        let isAllSame = cases.isAllSame
        let bigNumbers = [BackupBigNumber.make(cases.sameSongs, counted: ImportSheetText.songs(cases.sameSongs)),
                          BackupBigNumber.make(cases.sameShows, counted: ImportSheetText.shows(cases.sameShows))]
        let bases = enteringBases()
        return ImportFirstPage(
            toImport: toImportRow(),
            versions: versionsRow(),
            cantImport: cantImportRow(),
            alreadyHere: isAllSame ? nil
                : BackupPageText.alreadyHere(songs: cases.sameSongs, shows: cases.sameShows).map(BackupPageLine.written),
            allHere: isAllSame ? bigNumbers.compactMap { $0 } : [],
            appSettings: hasSettings ? appSettingsRow() : nil,
            audio: audioRow(bases),
            audioHasSwitch: cases.offersAudio,
            isImportOn: ImportSheetContent.importIsOn(plan: plan, effective: effectiveChoices),
            effectiveChoices: effectiveChoices)
    }

    /// Le nuove, col conto delle scelte.
    private func toImportRow() -> BackupSummaryRow? {
        let chosenShows = cases.newShows.filter { effectiveChoices.setlistIDs.contains($0.id) }
        let songs = BackupTally(chosen: cases.newSongs.filter { effectiveChoices.songIDs.contains($0.song.id) }.count,
                                of: cases.newSongs.count)
        let shows = BackupTally(chosen: chosenShows.count, of: cases.newShows.count)
        guard let counts = BackupPageText.counts(songs: songs, shows: shows) else { return nil }
        return BackupSummaryRow(title: BackupPageText.toImport, detail: .written(counts),
                                notices: incompleteNotice(chosenShows))
    }

    /// Le diverse, conto semplice. Gli show incompleti contano solo su «Backup».
    private func versionsRow() -> BackupSummaryRow? {
        let songs = BackupTally(all: cases.differentSongs.count), shows = BackupTally(all: cases.differentShows.count)
        guard let counts = BackupPageText.counts(songs: songs, shows: shows) else { return nil }
        let replacing = cases.differentShows.map { $0.show }.filter { effectiveChoices.replaceSetlistIDs.contains($0.id) }
        return BackupSummaryRow(title: BackupPageText.versions, detail: .written(counts),
                                choice: BackupPageText.choice(choiceForAll), notices: incompleteNotice(replacing))
    }

    /// Le fuori misura: titolo e conto in ambra.
    private func cantImportRow() -> BackupSummaryRow? {
        guard !cases.outOfRange.isEmpty else { return nil }
        return BackupSummaryRow(title: BackupPageText.cantImport,
                                detail: .written(ImportSheetText.songs(cases.outOfRange.count)), isAmber: true)
    }

    private func appSettingsRow() -> BackupSummaryRow {
        let sentence = BackupPageText.settings(replacingYours: effectiveChoices.importSettings)
        return BackupSummaryRow(title: ImportSheetText.appSettings,
                                detail: BackupPageLine(text: sentence, spoken: BackupPageText.lowercasedFirst(sentence)))
    }

    /// «Audio»: c'e' con la levetta, o senza se una base resta fuori. Il conto solo a levetta accesa, mai zero.
    private func audioRow(_ bases: ImportSheetContent.Bases) -> BackupSummaryRow? {
        guard cases.offersAudio || !bases.losing.isEmpty else { return nil }
        let isOn = cases.offersAudio && effectiveChoices.includeAudio
        return BackupSummaryRow(
            title: BackupPageText.audio,
            detail: isOn && !bases.arriving.isEmpty ? .written(ImportSheetText.bases(bases.arriving.count)) : nil,
            notices: bases.losing.isEmpty ? [] : [.written(BackupLeftOutBases.title(count: bases.losing.count))])
    }

    /// «2 incomplete shows»: quanti di questi arriverebbero senza una o piu' canzoni, o senza nessuna.
    private func incompleteNotice(_ shows: [Setlist]) -> [BackupPageLine] {
        let count = shows.filter { plan.forecast(of: $0).shortened != nil }.count
        return count > 0 ? [.written(BackupPageText.incompleteShows(count))] : []
    }

    // MARK: «To import» (par. 4.6)

    /// Le nuove, nell'ordine del backup: quello a schermo lo tiene la vista (`BackupPageOrder`). Senza nuove le due sezioni
    /// sono nil.
    func toImport() -> BackupListPage {
        let losing = Set(enteringBases().losing.map(\.id))
        let songs = cases.newSongs.map { entry -> BackupPageRow in
            let song = entry.song
            let notices = losing.contains(song.id) ? [BackupPageLine.written(ImportSheetText.withoutBackingTrack)]
                : missingFrom(song.id)
            return BackupPageRow.song(song, notices: notices, isChosen: effectiveChoices.songIDs.contains(song.id))
        }
        let shows = cases.newShows.map { show -> BackupPageRow in
            return BackupPageRow.show(show, shortened: plan.forecast(of: show).shortened,
                                      isChosen: effectiveChoices.setlistIDs.contains(show.id))
        }
        return BackupListPage(note: nil, songs: BackupPageSection.choosing(.songs, songs),
                              shows: BackupPageSection.choosing(.shows, shows))
    }

    /// «A475 Breve will be without it»: quali show lo dice `ImportSheetContent.showNamesWithout`.
    /// ⚠️ CORRETTO A479 — prima: «la regola del foglio di oggi».
    private func missingFrom(_ id: UUID) -> [BackupPageLine] {
        BackupPageText.willBeWithout(showNames: ImportSheetContent.showNamesWithout(id, plan: plan))
            .map { [BackupPageLine.named($0)] } ?? []
    }

    // MARK: «Can't import» (par. 4.8)

    /// Le fuori misura, nell'ordine del backup: il valore e, se serve, gli show che resteranno senza.
    func cantImport() -> [BackupPageRow] {
        cases.outOfRange.map { left in
            BackupPageRow(id: left.song.id, name: left.rejected.displayName, detail: nil,
                          notices: [.written(left.rejected.line)] + missingFrom(left.song.id), isChosen: nil)
        }
    }

    // MARK: «Versions» (par. 4.7)

    /// La scelta di tutte le diverse, canzoni e show insieme; nil se sono miste.
    private var choiceForAll: ImportSheetChoice? {
        let replaced = cases.differentSongs.map { effectiveChoices.replaceSongIDs.contains($0.entry.song.id) }
            + cases.differentShows.map { effectiveChoices.replaceSetlistIDs.contains($0.show.id) }
        if replaced.allSatisfy({ !$0 }) { return .keep }
        return replaced.allSatisfy { $0 } ? .replace : nil
    }

    /// Le scelte dopo un tocco su «For all:»: tutte le canzoni e tutti gli show diversi su `choice`. Il resto non cambia.
    func choosingForAll(_ choice: ImportSheetChoice, from choices: ImportSheetChoices) -> ImportSheetChoices {
        var next = choices
        next.replaceSongIDs = choice == .replace ? Set(cases.differentSongs.map { $0.entry.song.id }) : []
        next.replaceSetlistIDs = choice == .replace ? Set(cases.differentShows.map { $0.show.id }) : []
        return next
    }

    /// Le diverse, nell'ordine del backup. `phoneTimeZone`: il fuso del telefono, per il giorno degli show.
    func versions(phoneTimeZone: TimeZone) -> ImportVersionsPage {
        let losing = songsLosingBaseWithBackup()
        let songs = cases.differentSongs.map { different -> ImportVersionRow in
            let backup = different.entry.song
            return songVersion(onPhone: different.onPhone, inBackup: backup, losesBase: losing.contains(backup.id))
        }
        let shows = cases.differentShows.map { showVersion(onPhone: $0.onPhone, inBackup: $0.show, phoneTimeZone: phoneTimeZone) }
        return ImportVersionsPage(
            forAll: choiceForAll,
            songs: section(songs, title: BackupPageText.songsHeading, name: BackupPageText.songsTitle),
            shows: section(shows, title: BackupPageText.showsHeading, name: BackupPageText.showsTitle))
    }

    private func section(_ rows: [ImportVersionRow], title: (BackupTally) -> String,
                         name: String) -> ImportVersionsPage.Section? {
        guard !rows.isEmpty else { return nil }
        return ImportVersionsPage.Section(title: title(BackupTally(all: rows.count)),
                                          spokenTitle: BackupPageText.spokenHeading(name, count: rows.count), rows: rows)
    }

    /// Lo stesso dato nelle due versioni.
    private struct ValuePair {
        let phone: BackupPageLine
        let backup: BackupPageLine

        static func written(_ phone: String, _ backup: String) -> ValuePair {
            ValuePair(phone: BackupPageLine.written(phone), backup: BackupPageLine.written(backup))
        }

        static func names(_ phone: String, _ backup: String) -> ValuePair {
            ValuePair(phone: BackupPageLine.named(phone), backup: BackupPageLine.named(backup))
        }
    }

    /// Nome, BPM, tempo, sezioni. BPM e tempo si confrontano solo se tutte e due hanno almeno una sezione.
    private func songVersion(onPhone phone: Song, inBackup backup: Song, losesBase: Bool) -> ImportVersionRow {
        var values = [ValuePair.names(CatalogDeletion.songName(phone), CatalogDeletion.songName(backup))]
        if let mine = SongMetaLine.bpm(for: phone), let theirs = SongMetaLine.bpm(for: backup) {
            values.append(ValuePair.written(mine, theirs))
        }
        if let mine = SongMetaLine.meter(for: phone), let theirs = SongMetaLine.meter(for: backup) {
            values.append(ValuePair.written(mine, theirs))
        }
        values.append(ValuePair.written(SongMetaLine.sections(for: phone), SongMetaLine.sections(for: backup)))

        let amber = losesBase ? BackupPageLine.written(BackupPageText.ifBackup(ImportSheetText.withoutBackingTrack)) : nil
        var grey: BackupPageLine?
        if let mine = phone.backtrackFilename, let theirs = backup.backtrackFilename,
           BackupBaseRule.comparisonKey(mine) != BackupBaseRule.comparisonKey(theirs) {
            grey = .written(BackupPageText.differentBackingTrack)
        }
        return version(id: backup.id, name: CatalogDeletion.songName(phone), values: values, amber: amber, grey: grey,
                       isReplacing: effectiveChoices.replaceSongIDs.contains(backup.id))
    }

    /// Nome, canzoni, data.
    private func showVersion(onPhone phone: Setlist, inBackup backup: Setlist, phoneTimeZone: TimeZone) -> ImportVersionRow {
        func day(_ date: Date) -> String { BackupMoment(date: date, timeZone: phoneTimeZone).day }
        let shortened = plan.forecast(of: backup).shortened
        let arriving = shortened.map { ImportSheetText.songsLeft($0.remainingCount, of: $0.originalCount) }
            ?? ImportSheetText.songs(backup.songIDs.count)
        let values = [ValuePair.names(CatalogDeletion.showName(phone), CatalogDeletion.showName(backup)),
                      ValuePair.written(ImportSheetText.songs(phone.songIDs.count), arriving),
                      ValuePair.written(day(phone.date), day(backup.date))]
        return version(id: backup.id, name: CatalogDeletion.showName(phone), values: values,
                       amber: shortened.map { BackupPageLine.named(BackupPageText.ifBackup($0.without)) }, grey: nil,
                       isReplacing: effectiveChoices.replaceSetlistIDs.contains(backup.id))
    }

    /// Restano i valori il cui testo e' diverso. Sotto il nome una riga sola: l'ambra, poi la grigia, poi «Something else is
    /// different» se nei pulsanti non c'e' niente.
    private func version(id: UUID, name: String, values: [ValuePair], amber: BackupPageLine?, grey: BackupPageLine?,
                         isReplacing: Bool) -> ImportVersionRow {
        let changed = values.filter { $0.phone.text != $0.backup.text }
        let somethingElse: BackupPageLine? = changed.isEmpty ? .written(BackupPageText.somethingElse) : nil
        return ImportVersionRow(id: id, name: name, note: amber ?? grey ?? somethingElse, isNoteAmber: amber != nil,
                                choice: isReplacing ? .replace : .keep, phoneValues: changed.map { $0.phone },
                                backupValues: changed.map { $0.backup })
    }

    // MARK: Le basi

    /// Le basi con le scelte di adesso.
    private func enteringBases() -> ImportSheetContent.Bases {
        ImportSheetContent.bases(entering: plan.admittedEntries, includeAudio: effectiveChoices.includeAudio,
                                 phoneBaseNames: phoneBaseNames, replacedBaseNames: plan.replacedBaseNames,
                                 backupBaseFiles: backupBaseFiles)
    }

    /// Le diverse che con «Backup» resterebbero senza base (`ImportSheetContent.Bases.losing`). Chi e' gia' su «Backup» lo
    /// dicono le scelte di adesso; per ognuna delle altre si chiede alla regola come se fosse su «Backup», con le altre scelte com'erano: una
    /// chiamata per canzone.
    /// Alla regola vanno solo le voci che entrano e le basi del telefono col nome uguale a quello del suo audio: `decide`
    /// guarda le altre voci e le altre basi soltanto per vedere se quel nome c'e' gia' (`comparisonKey`), quindi la risposta e'
    /// la stessa che con tutte, e duecento canzoni diverse non fanno duecento giri su duecento (`RegoleImportA476Tests` lo
    /// controlla scegliendo davvero «Backup»).
    /// ⚠️ CORRETTO A479 — prima: «nell'elenco di `songsLosingBase`».
    private func songsLosingBaseWithBackup() -> Set<UUID> {
        var losing = Set(enteringBases().losing.map(\.id))
        let waiting = cases.differentSongs.filter { !effectiveChoices.replaceSongIDs.contains($0.entry.song.id) }
        guard !waiting.isEmpty else { return losing }

        func audioKey(_ entry: BackupSongEntry) -> String? { entry.audioFilename.map(BackupBaseRule.comparisonKey) }
        var enteringByKey: [String: [BackupSongEntry]] = [:]
        for entry in plan.admittedEntries {
            if let key = audioKey(entry) { enteringByKey[key, default: []].append(entry) }
        }
        let phoneBasesByKey = Dictionary(grouping: phoneBaseNames, by: BackupBaseRule.comparisonKey)
        var phoneBases: [UUID: String] = [:]
        for different in cases.differentSongs { phoneBases[different.entry.song.id] = different.onPhone.backtrackFilename }

        // Due voci del backup con lo stesso id si scelgono insieme.
        for (id, twins) in Dictionary(grouping: waiting.map { $0.entry }, by: \.song.id) {
            let keys = Set(twins.compactMap(audioKey))
            let entries = keys.flatMap { enteringByKey[$0] ?? [] } + twins
            let bases = ImportSheetContent.bases(entering: entries, includeAudio: effectiveChoices.includeAudio,
                                                 phoneBaseNames: Set(keys.flatMap { phoneBasesByKey[$0] ?? [] }),
                                                 replacedBaseNames: phoneBases, backupBaseFiles: backupBaseFiles)
            if bases.losing.contains(where: { $0.id == id }) { losing.insert(id) }
        }
        return losing
    }
}
