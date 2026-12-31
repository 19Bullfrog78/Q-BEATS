import Foundation

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — IL FOGLIO DELL'IMPORT A PAGINE, DOPO «IMPORT» ===
// Mandato A476, par. 5.1-5.3; CD025 _7 §2 e §5; VERIFICA_REFEREE_CD025-7, par. 3. Le voci del risultato (`ImportResultItems`,
// le riempie `QBeatsBackupManager.importSelected`) e che cosa dicono la prima pagina e le cinque dietro (`ImportResultPages`).
// Vale anche dopo un ripristino: li' tenute e uguali sono zero. Niente disco, niente registro, niente SwiftUI.

/// Uno show entrato.
struct ImportResultShow: Sendable {
    /// Com'e' entrato: senza le canzoni che il telefono non ha.
    let show: Setlist
    /// Che cosa gli manca; nil se niente.
    let shortened: ImportShortenedShow?
}

/// Le voci del risultato: tante quanti i conti di `ImportResult`.
struct ImportResultItems: Sendable {
    /// Coi valori del backup, nell'ordine del rapporto. Il nome della base e' quello del backup, arrivata o no.
    let songsImported: [Song]
    let songsReplaced: [Song]
    /// Quelle del telefono, nell'ordine del backup.
    let songsKept: [Song]
    let showsImported: [ImportResultShow]
    let showsReplaced: [ImportResultShow]
    let showsKept: [Setlist]

    /// Dal piano, che ha le voci, e dal rapporto del passo unico, che dice quali sono entrate. Una voce per ogni id del
    /// rapporto, nel suo ordine. Se il backup ha due voci con lo stesso id e sono entrate tutte e due, la seconda ha preso il
    /// posto della prima (`CatalogImportStep`): tutte e due le righe dicono quella che c'e' adesso.
    static func make(plan: BackupImportPlan, report: CatalogImportReport) -> ImportResultItems {
        let songsNow = onPhoneNow(plan.songsToAdd, entered: report.songsAdded + report.songsReplaced)
        let showsNow = onPhoneNow(plan.setlistsToImport, entered: report.setlistsAdded + report.setlistsReplaced)
        func shows(_ ids: [UUID]) -> [ImportResultShow] {
            ids.compactMap { id in showsNow[id].map { entered($0, shortened: report.shortenedByID[id]) } }
        }
        return ImportResultItems(songsImported: report.songsAdded.compactMap { songsNow[$0] },
                                 songsReplaced: report.songsReplaced.compactMap { songsNow[$0] },
                                 songsKept: plan.keptSongs,
                                 showsImported: shows(report.setlistsAdded),
                                 showsReplaced: shows(report.setlistsReplaced),
                                 showsKept: plan.keptSetlists)
    }

    /// Per ogni id entrato N volte, la N-esima voce del backup con quell'id.
    private static func onPhoneNow<Item: Identifiable>(_ items: [Item], entered: [UUID]) -> [UUID: Item]
        where Item.ID == UUID {
        var left: [UUID: Int] = [:]
        for id in entered { left[id, default: 0] += 1 }
        var now: [UUID: Item] = [:]
        for item in items {
            guard let times = left[item.id], times > 0 else { continue }
            left[item.id] = times - 1
            now[item.id] = item
        }
        return now
    }

    /// Lo show com'e' entrato: dal backup, senza i posti tolti.
    private static func entered(_ show: Setlist, shortened: ImportShortenedShow?) -> ImportResultShow {
        guard let shortened else { return ImportResultShow(show: show, shortened: nil) }
        let removed = Set(shortened.removed.map(\.position))
        var now = show
        now.songIDs = show.songIDs.enumerated().filter { !removed.contains($0.offset + 1) }.map(\.element)
        return ImportResultShow(show: now, shortened: shortened)
    }
}

/// La prima pagina del risultato.
struct ImportResultFirstPage: Equatable, Sendable {
    let heading: ImportResultHeading
    /// In ambra: «Not saved yet…».
    let notSaved: BackupPageLine?
    /// Il primo riquadro; nil a zero.
    let imported: BackupSummaryRow?
    let replaced: BackupSummaryRow?
    let keptYours: BackupSummaryRow?
    let notImported: BackupSummaryRow?
    /// Sempre, quando ce ne sono (173 A).
    let alreadyHere: BackupPageLine?
    /// «Imported» in grigio; le altre due frasi in ambra.
    let appSettings: BackupSummaryRow?
    let audio: BackupSummaryRow?
    /// La riga «Audio» apre la sua pagina: solo se manca una base.
    let audioOpens: Bool
}

/// La pagina «Audio» del risultato.
struct ImportResultAudioPage: Equatable, Sendable {
    /// In grigio, in cima: «1 backing track not imported».
    /// ⚠️ CORRETTO A477 (31/12/2026; mandato A477, par. 5.2; CD025 _7) — prima: «In ambra, in cima».
    let note: BackupPageLine
    /// Le canzoni rimaste senza base.
    let rows: [BackupPageRow]
}

struct ImportResultPages {
    let summary: ImportResultSummary
    let items: ImportResultItems

    // MARK: La prima pagina (par. 5.2)

    func firstPage() -> ImportResultFirstPage {
        let missing = summary.songsWithBaseNotImported.count
        return ImportResultFirstPage(
            heading: summary.heading,
            notSaved: summary.notSavedToDevice ? .named(CatalogText.importNotSaved) : nil,
            imported: row(BackupPageText.imported, songs: summary.songsImported, shows: summary.showsImported,
                          entered: items.showsImported),
            replaced: row(BackupPageText.replaced, songs: summary.songsReplaced, shows: summary.showsReplaced,
                          entered: items.showsReplaced),
            keptYours: row(BackupPageText.keptYours, songs: summary.songsKept, shows: summary.showsKept, entered: []),
            notImported: notImportedRow(),
            alreadyHere: BackupPageText.alreadyHere(songs: summary.songsSame, shows: summary.showsSame)
                .map(BackupPageLine.written),
            appSettings: summary.settingsLine.map(appSettingsRow),
            audio: audioRow(missing: missing),
            audioOpens: missing > 0)
    }

    /// `entered`: gli show di questa riga, per contare gli incompleti.
    private func row(_ title: String, songs: Int, shows: Int, entered: [ImportResultShow]) -> BackupSummaryRow? {
        guard let counts = BackupPageText.counts(songs: BackupTally(all: songs), shows: BackupTally(all: shows)) else {
            return nil
        }
        let incomplete = entered.filter { $0.shortened != nil }.count
        return BackupSummaryRow(title: title, detail: .written(counts),
                                notices: incomplete > 0 ? [.written(BackupPageText.incompleteShows(incomplete))] : [])
    }

    /// Titolo e conto in ambra.
    private func notImportedRow() -> BackupSummaryRow? {
        guard !summary.rejectedSongs.isEmpty else { return nil }
        return BackupSummaryRow(title: BackupPageText.notImported,
                                detail: .written(ImportSheetText.songs(summary.rejectedSongs.count)), isAmber: true)
    }

    private func appSettingsRow(_ line: ImportedSettingsLine) -> BackupSummaryRow {
        let sentence = BackupPageLine.written(BackupPageText.settingsResult(line))
        return BackupSummaryRow(title: ImportSheetText.appSettings, detail: line.isAmber ? nil : sentence,
                                notices: line.isAmber ? [sentence] : [])
    }

    private func audioRow(missing: Int) -> BackupSummaryRow? {
        guard summary.basesImported > 0 || missing > 0 else { return nil }
        return BackupSummaryRow(
            title: BackupPageText.audio,
            detail: summary.basesImported > 0 ? .written(ImportSheetText.bases(summary.basesImported)) : nil,
            notices: missing > 0 ? [.written(ImportSheetText.basesNotImported(missing))] : [])
    }

    // MARK: Le pagine (par. 5.3)

    /// L'ordine a schermo di «Imported» e «Replaced» lo tiene la vista (`BackupPageOrder`).
    func imported() -> BackupListPage {
        BackupListPage(note: nil, songs: BackupPageSection.listing(.songs, songRows(items.songsImported)),
                       shows: BackupPageSection.listing(.shows, showRows(items.showsImported)))
    }

    func replaced() -> BackupListPage {
        BackupListPage(note: .written(BackupPageText.backupIsHere),
                       songs: BackupPageSection.listing(.songs, songRows(items.songsReplaced)),
                       shows: BackupPageSection.listing(.shows, showRows(items.showsReplaced)))
    }

    /// I valori del telefono, nessuna riga in ambra.
    func keptYours() -> BackupListPage {
        BackupListPage(note: .written(BackupPageText.yoursStayed),
                       songs: BackupPageSection.listing(.songs, items.songsKept.map { BackupPageRow.song($0) }),
                       shows: BackupPageSection.listing(.shows, items.showsKept.map { BackupPageRow.show($0, shortened: nil) }))
    }

    /// Il nome e la riga del valore. `ImportRejectedSong` non porta l'id della canzone: quello della riga e' il suo posto
    /// nell'elenco, che dopo l'import non cambia.
    func notImported() -> [BackupPageRow] {
        summary.rejectedSongs.enumerated().map { index, left in
            BackupPageRow(id: Self.rowID(index), name: left.displayName, detail: nil, notices: [.written(left.line)],
                          isChosen: nil)
        }
    }

    /// nil se non manca nessuna base: la riga «Audio» non si apre.
    func audio() -> ImportResultAudioPage? {
        let missing = summary.songsWithBaseNotImported
        guard !missing.isEmpty else { return nil }
        return ImportResultAudioPage(note: .written(ImportSheetText.basesNotImported(missing.count)),
                                     rows: missing.map { BackupPageRow.song($0) })
    }

    private func songRows(_ songs: [Song]) -> [BackupPageRow] {
        let withoutBase = Set(summary.songsWithBaseNotImported.map(\.id))
        return songs.map { song -> BackupPageRow in
            let notices = withoutBase.contains(song.id) ? [BackupPageLine.written(ImportSheetText.withoutBackingTrack)] : []
            return BackupPageRow.song(song, notices: notices)
        }
    }

    private func showRows(_ shows: [ImportResultShow]) -> [BackupPageRow] {
        shows.map { BackupPageRow.show($0.show, shortened: $0.shortened) }
    }

    private static func rowID(_ index: Int) -> UUID {
        let place = String(index, radix: 16)
        let padded = String(repeating: "0", count: max(0, 12 - place.count)) + place
        return UUID(uuidString: "00000000-0000-0000-0000-\(padded)") ?? UUID()
    }
}
