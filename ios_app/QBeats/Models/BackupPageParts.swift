import Foundation

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — I PEZZI COMUNI ALLE PAGINE DEI DUE FOGLI DEL BACKUP ===
// Mandato A476, par. 3; CD025 _7 §2. La riga di una pagina, la riga della prima pagina, la testata coi suoi conti e l'ordine
// 187 A. Solo dati: li disegnano BackupPageKit.swift e BackupPageRows.swift (UI/Components), per tutti e due i fogli.
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — prima: «il disegno arriva coi pezzi E2 (import) ed E3 (export)».

/// Un testo com'e' a schermo e come si dice.
struct BackupPageLine: Equatable, Sendable {
    let text: String
    let spoken: String

    /// Un pezzo scritto dall'app, senza nomi dentro: i segni si dicono (`BackupPageText.spoken(written:)`).
    static func written(_ text: String) -> BackupPageLine {
        BackupPageLine(text: text, spoken: BackupPageText.spoken(written: text))
    }

    /// Un nome, o una frase che porta dei nomi: si dice com'e' scritta.
    static func named(_ text: String) -> BackupPageLine {
        BackupPageLine(text: text, spoken: text)
    }
}

/// Una riga di una pagina: una canzone o uno show. I testi sono interi.
struct BackupPageRow: Equatable, Sendable, Identifiable {
    /// L'id della canzone o dello show; due righe possono avere lo stesso (`BackupPageOrder`).
    let id: UUID
    let name: String
    /// La riga grigia; nil dove al suo posto c'e' quella in ambra.
    let detail: BackupPageLine?
    /// In ambra, dall'alto.
    let notices: [BackupPageLine]
    /// nil: qui non si sceglie.
    let isChosen: Bool?

    var spoken: String {
        BackupPageText.spoken([name] + (detail.map { [$0.spoken] } ?? []) + notices.map(\.spoken))
    }

    /// Una canzone: la riga corta (D8) e i suoi avvisi.
    static func song(_ song: Song, notices: [BackupPageLine] = [], isChosen: Bool? = nil) -> BackupPageRow {
        BackupPageRow(id: song.id, name: CatalogDeletion.songName(song), detail: .written(SongMetaLine.short(for: song)),
                      notices: notices, isChosen: isChosen)
    }

    /// Uno show: «12 songs»; se gli mancano delle canzoni (`shortened`) il conto non c'e' e in ambra ci sono «no songs», se non
    /// ne resta nessuna, e «Without #2 …».
    static func show(_ show: Setlist, shortened: ImportShortenedShow?, isChosen: Bool? = nil) -> BackupPageRow {
        let name = CatalogDeletion.showName(show)
        guard let shortened else {
            return BackupPageRow(id: show.id, name: name, detail: .written(ImportSheetText.songs(show.songIDs.count)),
                                 notices: [], isChosen: isChosen)
        }
        let empty: [BackupPageLine] = shortened.remainingCount == 0 ? [.written(AdmissibilityText.noSongs)] : []
        return BackupPageRow(id: show.id, name: name, detail: nil, notices: empty + [.named(shortened.without)],
                             isChosen: isChosen)
    }
}

/// Una testata con le sue righe.
struct BackupPageSection: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case songs, shows
    }

    /// «Songs (3 of 4)»; nell'export «47 of 48».
    let title: String
    let spokenTitle: String
    /// «All» acceso (`BackupSongSelection.isAllOn`); nil: «All» non c'e'.
    let isAllOn: Bool?
    let rows: [BackupPageRow]

    /// Dove si sceglie: «To import». nil senza righe.
    static func choosing(_ kind: Kind, _ rows: [BackupPageRow]) -> BackupPageSection? {
        let count = tally(of: rows)
        return selectable(kind, rows, tally: count,
                          title: kind == .songs ? BackupPageText.songsHeading(count) : BackupPageText.showsHeading(count))
    }

    /// Le pagine dell'export: la testata e' sempre «47 of 48».
    static func exporting(_ kind: Kind, _ rows: [BackupPageRow]) -> BackupPageSection? {
        let count = tally(of: rows)
        return selectable(kind, rows, tally: count, title: BackupPageText.exportHeading(count))
    }

    /// Dove non si sceglie: il risultato. nil senza righe.
    static func listing(_ kind: Kind, _ rows: [BackupPageRow]) -> BackupPageSection? {
        guard !rows.isEmpty else { return nil }
        let all = BackupTally(all: rows.count)
        return BackupPageSection(
            title: kind == .songs ? BackupPageText.songsHeading(all) : BackupPageText.showsHeading(all),
            spokenTitle: BackupPageText.spokenHeading(name(kind), count: rows.count), isAllOn: nil, rows: rows)
    }

    private static func selectable(_ kind: Kind, _ rows: [BackupPageRow], tally: BackupTally,
                                   title: String) -> BackupPageSection? {
        guard !rows.isEmpty else { return nil }
        let chosen = Set(rows.filter { $0.isChosen == true }.map(\.id))
        return BackupPageSection(title: title, spokenTitle: BackupPageText.spokenHeading(name(kind), tally),
                                 isAllOn: BackupSongSelection.isAllOn(selected: chosen, songs: rows.map(\.id)), rows: rows)
    }

    private static func tally(of rows: [BackupPageRow]) -> BackupTally {
        BackupTally(chosen: rows.filter { $0.isChosen == true }.count, of: rows.count)
    }

    private static func name(_ kind: Kind) -> String {
        kind == .songs ? BackupPageText.songsTitle : BackupPageText.showsTitle
    }
}

/// Una pagina con le canzoni e gli show: «To import», «Imported», «Replaced», «Kept yours».
struct BackupListPage: Equatable, Sendable {
    /// La frase in cima; nil se non c'e'.
    let note: BackupPageLine?
    let songs: BackupPageSection?
    let shows: BackupPageSection?
}

/// Una riga della prima pagina.
struct BackupSummaryRow: Equatable, Sendable {
    let title: String
    /// Il conto o la frase sotto il titolo, in grigio (in ambra se `isAmber`).
    var detail: BackupPageLine? = nil
    /// A destra di «Versions»: la scelta di adesso.
    var choice: String? = nil
    /// In ambra, sotto.
    var notices: [BackupPageLine] = []
    /// Anche il titolo e `detail` sono in ambra: «Can't import», «Not imported».
    var isAmber = false

    /// La riga detta intera: titolo, conto, scelta, avvisi.
    var spoken: String {
        BackupPageText.spoken([title] + [detail?.spoken, choice].compactMap { $0 } + notices.map(\.spoken))
    }
}

/// Un numero grande di «Already on this device»: «24» e «songs».
struct BackupBigNumber: Equatable, Sendable {
    let number: String
    let word: String

    var spoken: String { "\(number) \(word)" }

    /// `counted`: «24 songs», «1 show». nil a zero.
    static func make(_ count: Int, counted: String) -> BackupBigNumber? {
        let number = "\(count)"
        guard count > 0, counted.hasPrefix(number + " ") else { return nil }
        return BackupBigNumber(number: number, word: String(counted.dropFirst(number.count + 1)))
    }
}

/// L'ordine 187 A: le righe con un avviso in ambra prima delle altre, e dentro i due gruppi l'ordine di oggi. Si decide quando
/// si apre la pagina (`opening`) e poi non si muove (`arranged`): lo tiene la vista. Vale per «To import», «Imported»,
/// «Replaced» e per le pagine dell'export; le altre pagine restano nell'ordine di oggi.
enum BackupPageOrder {

    /// Gli id, ognuno una volta. Due voci con lo stesso id stanno insieme, e se una ha un avviso stanno prima tutte e due:
    /// cosi' nessun avviso finisce sotto.
    static func opening(_ rows: [BackupPageRow]) -> [UUID] {
        let amber = Set(rows.filter { !$0.notices.isEmpty }.map(\.id))
        var seen: Set<UUID> = []
        let ids = rows.map(\.id).filter { seen.insert($0).inserted }
        return ids.filter { amber.contains($0) } + ids.filter { !amber.contains($0) }
    }

    /// Le righe di adesso nell'ordine deciso; gli id che nell'ordine non ci sono vanno in fondo, nel loro ordine. Non perde e
    /// non ripete nessuna riga.
    static func arranged(_ rows: [BackupPageRow], by order: [UUID]) -> [BackupPageRow] {
        var left = Dictionary(grouping: rows, by: \.id)
        let placed = order.flatMap { left.removeValue(forKey: $0) ?? [] }
        return placed + rows.filter { left[$0.id] != nil }
    }
}
