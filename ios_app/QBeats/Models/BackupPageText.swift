import Foundation

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1 (30/12/2026) — LE PAROLE DEI DUE FOGLI DEL BACKUP A PAGINE ===
// Mandato A476, par. 2. Tutte in un posto solo, ognuna col foglio e la firma accanto. Dove non c'e' scritto altro: TESTO CD025
// _7 §5, firmato da Mauro il 30/12. I testi di prima che le pagine usano ancora si chiamano da dove stanno e non si copiano:
//   - `ImportSheetText`: «App settings», «For all:», «Already on this device», «4 songs», «1 show», «Songs (4)», «Shows (3)»,
//     «3 of 4 songs» di uno show, «Without backing track», «A475 Breve will be without it», «1 backing track», «1 backing track
//     not imported»;
//   - `AdmissibilityText`: «no songs», la riga di una canzone fuori misura; `ImportShortenedShow.without`: «Without #2 …»;
//   - `BackupLeftOutBases.title`: «1 backing track left out»; `CatalogText`: «Not saved yet…», «This backup leaves out…»;
//   - `ImportResultHeading`: le testate del risultato; `BackupMoment.day`: «28 Dec 2026».
// Le usano le regole (`ImportPages`, `ImportResultPages`, `ExportPages`) e le viste dei due fogli.
// ⚠️ CORRETTO A478 — prima: «le viste arrivano coi pezzi E2 ed E3».

/// Quante voci sono scelte, su quante. Dove non si sceglie valgono tutte (`init(all:)`).
struct BackupTally: Equatable, Sendable {
    let chosen: Int
    let total: Int

    init(chosen: Int, of total: Int) {
        self.chosen = chosen
        self.total = total
    }

    init(all total: Int) {
        self.init(chosen: total, of: total)
    }

    var isAll: Bool { chosen == total }
}

enum BackupPageText {

    // MARK: 2.1 — i titoli e le righe

    static let toImport = "To import"
    static let versions = "Versions"
    static let cantImport = "Can't import"
    static let audio = "Audio"
    static let songsTitle = "Songs"
    static let showsTitle = "Shows"
    static let imported = "Imported"
    static let replaced = "Replaced"
    static let keptYours = "Kept yours"
    static let notImported = "Not imported"
    static let back = "Back"
    /// Com'e' oggi nei due fogli (CD013 _3 A1, firmato il 17/12); resta in CD025 _7 §2.8.
    static let all = "All"

    // MARK: A478, par. 2.5 — «Export backup»

    /// La barra e il tasto: come nel foglio di prima.
    static let exportBackup = "Export backup"
    static let export = "Export"
    /// Il campo vuoto. TESTO CD020 §8, 1, firmato da Mauro il 22/12.
    static let backupNameHint = "Backup name (optional)"
    /// Per la voce, il campo. TESTO CD020 §8, 3, firmato il 22/12.
    static let spokenBackupName = "Backup name, optional"
    /// Per la voce, la ×. TESTO CD020 §8, 4, firmato il 22/12.
    static let spokenClearName = "Clear name"

    // MARK: 2.2 — la scelta (183 A): `ImportSheetChoice.keep` e `.replace`

    static let thisDevice = "This device"
    static let backup = "Backup"
    static let mixed = "Mixed"

    /// nil: scelte miste.
    static func choice(_ choice: ImportSheetChoice?) -> String {
        switch choice {
        case .keep?: return thisDevice
        case .replace?: return backup
        case nil: return mixed
        }
    }

    // MARK: 2.3 — i conti

    /// «4 songs» · «1 song» se sono tutte scelte; se no «3 of 4 songs» · «0 of 1 song». Il plurale lo decide il totale.
    static func songs(_ tally: BackupTally) -> String {
        counted(tally, total: ImportSheetText.songs(tally.total))
    }

    static func shows(_ tally: BackupTally) -> String {
        counted(tally, total: ImportSheetText.shows(tally.total))
    }

    private static func counted(_ tally: BackupTally, total: String) -> String {
        tally.isAll ? total : "\(tally.chosen) of \(total)"
    }

    /// «3 of 4 songs · 2 shows». Una parte che non ha voci non si scrive; zero scelte su quattro si'. nil senza nessuna voce.
    static func counts(songs songTally: BackupTally, shows showTally: BackupTally) -> String? {
        var parts: [String] = []
        if songTally.total > 0 { parts.append(songs(songTally)) }
        if showTally.total > 0 { parts.append(shows(showTally)) }
        return parts.isEmpty ? nil : parts.joined(separator: " \(AdmissibilityText.dot) ")
    }

    /// La testata delle pagine dell'import e del risultato: «Songs (4)», «Songs (3 of 4)».
    static func songsHeading(_ tally: BackupTally) -> String {
        tally.isAll ? ImportSheetText.newSongs(tally.total) : "\(songsTitle) (\(tally.chosen) of \(tally.total))"
    }

    static func showsHeading(_ tally: BackupTally) -> String {
        tally.isAll ? ImportSheetText.newShows(tally.total) : "\(showsTitle) (\(tally.chosen) of \(tally.total))"
    }

    /// La testata delle pagine dell'export, sempre in questa forma: «47 of 48», «48 of 48».
    static func exportHeading(_ tally: BackupTally) -> String {
        "\(tally.chosen) of \(tally.total)"
    }

    // MARK: 2.4 — le uguali

    /// «2 songs · 1 show already on this device»; nil se non ce ne sono.
    static func alreadyHere(songs songCount: Int, shows showCount: Int) -> String? {
        counts(songs: BackupTally(all: songCount), shows: BackupTally(all: showCount)).map { $0 + " already on this device" }
    }

    // MARK: 2.5 — in ambra

    static func incompleteShows(_ count: Int) -> String {
        count == 1 ? "1 incomplete show" : "\(count) incomplete shows"
    }

    /// Solo nell'export. TESTO CD025 _7 §9, firmato il 30/12.
    static func songsCantBeImported(_ count: Int) -> String {
        "\(ImportSheetText.songs(count)) can't be imported"
    }

    /// «Backup: without backing track» · «Backup: without #2 A475 Fast One»: la frase di oggi, che comincia sempre con
    /// «Without», con la minuscola. TESTO CD025 _7 §9, firmato il 30/12.
    static func ifBackup(_ sentence: String) -> String {
        "\(backup): \(lowercasedFirst(sentence))"
    }

    /// «Used in Sagra» · «Used in Sagra and Prove» · «Used in Sagra and 2 more»; nil senza nessuno show. TESTO CD013 _3 2.2 c,
    /// firmato il 17/12.
    static func usedIn(showNames: [String]) -> String? {
        let shown = showNames.prefix(2).map { CatalogDeletion.showName($0) }
        guard let first = shown.first else { return nil }
        switch showNames.count {
        case 1: return "Used in \(first)"
        case 2: return "Used in \(first) and \(shown[1])"
        default: return "Used in \(first) and \(showNames.count - 1) more"
        }
    }

    /// «A475 Breve will be without it», intera (`ImportSheetText.willBeWithout` la da' in due parti).
    static func willBeWithout(showNames: [String]) -> String? {
        ImportSheetText.willBeWithout(showNames: showNames).map { "\($0.name) \($0.tail)" }
    }

    // MARK: 2.6 — in grigio, in «Versions»

    static let somethingElse = "Something else is different"
    /// TESTO CD025 _7 §9, firmato il 30/12.
    static let differentBackingTrack = "Different backing track"

    // MARK: 2.7 — «App settings»

    static let replaceYours = "Replace yours"
    static let yoursStay = "Yours stay"
    /// Dentro la (i) (188 B, 30/12).
    static let settingsInfo = "Volumes, click mute, reminders"

    static func settings(replacingYours: Bool) -> String {
        replacingYours ? replaceYours : yoursStay
    }

    /// Nel risultato: «Imported» · «Imported · 2 not valid, skipped» · «Not imported: not valid».
    static func settingsResult(_ line: ImportedSettingsLine) -> String {
        switch line {
        case .imported: return imported
        case .importedWithSkipped(let skipped): return "\(imported) \(AdmissibilityText.dot) \(skipped) not valid, skipped"
        case .notImported: return "\(notImported): not valid"
        }
    }

    // MARK: 2.8 — il risultato, in cima alle pagine

    static let backupIsHere = "The backup version is now on this device."
    static let yoursStayed = "Your version stayed on this device."

    // MARK: 2.9 — per la voce (CD025 _7 §5 e §9). Che una cosa e' un tasto, che e' scelta o accesa, lo dice iOS.

    /// I pezzi di una riga detta intera.
    static func spoken(_ pieces: [String]) -> String {
        pieces.joined(separator: ", ")
    }

    /// Un pezzo scritto dall'app, mai un nome: « · » diventa «, », la lineetta fra due numeri « to ».
    static func spoken(written piece: String) -> String {
        piece.replacingOccurrences(of: " \(AdmissibilityText.dot) ", with: ", ")
            .replacingOccurrences(of: AdmissibilityText.rangeDash, with: " to ")
    }

    /// La testata dove si sceglie: «Songs, 3 of 4 selected» · «Songs, 4 of 4 selected» (decisione del referee).
    static func spokenHeading(_ title: String, _ tally: BackupTally) -> String {
        spoken([title, "\(tally.chosen) of \(tally.total) selected"])
    }

    /// La testata dove non si sceglie: «Songs, 4» (decisione del referee).
    static func spokenHeading(_ title: String, count: Int) -> String {
        spoken([title, "\(count)"])
    }

    /// La (i): «App settings, more info».
    static var spokenSettingsInfo: String { spoken([ImportSheetText.appSettings, "more info"]) }

    /// La prima lettera minuscola: «Replace yours» dopo «App settings», «Without …» dopo «Backup: ».
    static func lowercasedFirst(_ sentence: String) -> String {
        sentence.prefix(1).lowercased() + sentence.dropFirst()
    }
}
