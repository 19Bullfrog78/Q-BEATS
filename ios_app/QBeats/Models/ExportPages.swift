import Foundation

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — «EXPORT BACKUP» A PAGINE ===
// Mandato A476, par. 5.4; CD025 _7 §3, §5 e §9; CD014 _2 (155; una canzone senza sezioni non e' fuori misura, 3.4); 159 A.
// Dalla libreria del telefono, dalle spunte e dalle levette: la prima pagina e le due dietro. Il peso, le canzoni la cui base
// resta fuori e il permesso «senza le analisi» li sa la vista (`BackupView`), e li passa. Il nome del backup, il file, la
// condivisione e la chiusura del foglio sono di `BackupView`, con `BackupName`, `BackupFileName` ed `ExportSheetState`. Niente
// disco, niente registro, niente SwiftUI.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — prima: «(il pezzo E3)» e «sono di E3».

/// La prima pagina.
struct ExportFirstPage: Equatable, Sendable {
    /// nil: sul telefono non ce ne sono.
    let songs: BackupSummaryRow?
    let shows: BackupSummaryRow?
    let appSettings: BackupSummaryRow
    let audio: BackupSummaryRow
    let isExportOn: Bool
    /// C'e' qualcosa da dire (155; CD014 _2 2.1): almeno una riga in ambra. Gli avvisi delle due pagine dietro ne hanno
    /// sempre una qui che li conta.
    let hasNotices: Bool
}

struct ExportPages {
    private let songs: [Song]
    private let shows: [Setlist]
    private let selectedSongIDs: Set<UUID>
    private let selectedShowIDs: Set<UUID>
    private let includeSettings: Bool
    private let includeAudio: Bool
    private let sizeText: String?
    private let withoutBaseIDs: Set<UUID>
    private let leavesOutBacktrackData: Bool
    /// Le canzoni del backup: le spunte su canzoni che ci sono.
    private let chosenSongIDs: Set<UUID>
    private let songNames: [UUID: String]

    /// `songs` e `shows`: quelli del telefono, nell'ordine delle loro liste. `sizeText`: il peso gia' scritto; nil se non c'e'.
    /// `songsWithoutBase`: le canzoni la cui base resta fuori: prima dell'export quelle senza il file, dopo quelle
    /// dell'export. `leavesOutBacktrackData`: il backup fatto e' senza le analisi delle basi.
    init(songs: [Song], shows: [Setlist], selectedSongIDs: Set<UUID>, selectedShowIDs: Set<UUID>, includeSettings: Bool,
         includeAudio: Bool, sizeText: String?, songsWithoutBase: [Song], leavesOutBacktrackData: Bool) {
        self.songs = songs
        self.shows = shows
        self.selectedSongIDs = selectedSongIDs
        self.selectedShowIDs = selectedShowIDs
        self.includeSettings = includeSettings
        self.includeAudio = includeAudio
        self.sizeText = sizeText
        self.withoutBaseIDs = Set(songsWithoutBase.map(\.id))
        self.leavesOutBacktrackData = leavesOutBacktrackData
        self.chosenSongIDs = selectedSongIDs.intersection(songs.map(\.id))
        self.songNames = Dictionary(songs.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
    }

    // MARK: La prima pagina

    func firstPage() -> ExportFirstPage {
        let chosenSongs = songs.filter(isChosen), chosenShows = shows.filter(isChosen)
        let outOfRange = chosenSongs.filter { valueLine($0) != nil }.count
        let incomplete = chosenShows.filter { shortened($0) != nil }.count
        let withoutBase = chosenSongs.filter { withoutBaseIDs.contains($0.id) }.count

        let songsRow = songs.isEmpty ? nil : BackupSummaryRow(
            title: BackupPageText.songsTitle,
            detail: .written(BackupPageText.songs(BackupTally(chosen: chosenSongs.count, of: songs.count))),
            notices: outOfRange > 0 ? [.written(BackupPageText.songsCantBeImported(outOfRange))] : [])
        let showsRow = shows.isEmpty ? nil : BackupSummaryRow(
            title: BackupPageText.showsTitle,
            detail: .written(BackupPageText.shows(BackupTally(chosen: chosenShows.count, of: shows.count))),
            notices: incomplete > 0 ? [.written(BackupPageText.incompleteShows(incomplete))] : [])

        var audioNotices: [BackupPageLine] = []
        if withoutBase > 0 { audioNotices.append(.written(BackupLeftOutBases.title(count: withoutBase))) }
        if leavesOutBacktrackData { audioNotices.append(.written(CatalogText.exportWithoutBacktrackData)) }
        let audio = BackupSummaryRow(title: BackupPageText.audio,
                                     detail: includeAudio ? sizeText.map(BackupPageLine.named) : nil,
                                     notices: audioNotices)

        return ExportFirstPage(songs: songsRow, shows: showsRow,
                               appSettings: BackupSummaryRow(title: ImportSheetText.appSettings), audio: audio,
                               isExportOn: !chosenSongs.isEmpty || !chosenShows.isEmpty || includeSettings,
                               hasNotices: outOfRange > 0 || incomplete > 0 || !audioNotices.isEmpty)
    }

    // MARK: Le pagine. L'ordine a schermo lo tiene la vista (`BackupPageOrder`).

    /// nil: sul telefono non ci sono canzoni.
    func songsPage() -> BackupPageSection? {
        let usedIn = chosenShowNamesBySong()
        let rows = songs.map { song -> BackupPageRow in
            let isChosen = self.isChosen(song)
            let value = isChosen ? valueLine(song) : nil
            var notices: [BackupPageLine] = []
            if let value { notices.append(.written(value)) }
            if isChosen, withoutBaseIDs.contains(song.id) { notices.append(.written(ImportSheetText.withoutBackingTrack)) }
            if !isChosen || value != nil, let line = BackupPageText.usedIn(showNames: usedIn[song.id] ?? []) {
                notices.append(.named(line))
            }
            return BackupPageRow(id: song.id, name: CatalogDeletion.songName(song),
                                 detail: value == nil ? .written(SongMetaLine.short(for: song)) : nil,
                                 notices: notices, isChosen: isChosen)
        }
        return BackupPageSection.exporting(.songs, rows)
    }

    /// nil: sul telefono non ci sono show.
    func showsPage() -> BackupPageSection? {
        let rows = shows.map { show -> BackupPageRow in
            let isChosen = self.isChosen(show)
            return BackupPageRow.show(show, shortened: isChosen ? shortened(show) : nil, isChosen: isChosen)
        }
        return BackupPageSection.exporting(.shows, rows)
    }

    // MARK: I pezzi

    private func isChosen(_ song: Song) -> Bool { selectedSongIDs.contains(song.id) }
    private func isChosen(_ show: Setlist) -> Bool { selectedShowIDs.contains(show.id) }

    /// «BPM 640 · allowed 20–500»; nil se la canzone e' in misura.
    private func valueLine(_ song: Song) -> String? {
        SectionAdmissibility.summary(of: song).map { AdmissibilityText.rejectedSongLine(first: $0.first, others: $0.others) }
    }

    /// Che cosa manca a uno show in questo backup: le canzoni non scelte, e quelle che sul telefono non ci sono (159 A).
    private func shortened(_ show: Setlist) -> ImportShortenedShow? {
        ImportShowTrim.trim(show, phoneSongIDs: chosenSongIDs, backupSongNames: songNames).shortened
    }

    /// Per ogni canzone, i nomi degli show scelti che la nominano, nell'ordine degli show; uno show conta una volta.
    private func chosenShowNamesBySong() -> [UUID: [String]] {
        var names: [UUID: [String]] = [:]
        for show in shows.filter(isChosen) {
            for id in Set(show.songIDs) { names[id, default: []].append(show.name) }
        }
        return names
    }
}
