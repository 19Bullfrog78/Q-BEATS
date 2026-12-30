import Foundation

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1 (28/12/2026) — IL RISULTATO DELL'IMPORT: LA TESTATA E LE RIGHE ===
// Mandato A474, par. 4; CD013 _3 A3 (prima l'ambra); CD021 _2 §2 (la testata a tre esiti e le righe di quello che e'
// rimasto, 173 A); CD012 C2 (le impostazioni ambra). Funzioni pure: le parole, l'ordine e quali righe ci sono. Le disegna
// `ImportView`; `ImportResultSummary` si riempie da `ImportResult` (`summary(isRestore:)`). Nessuna riga a zero.
// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 4.3) — prima: «Le disegna il pezzo D2» e «Il foglio di oggi (`ImportView`) legge
// ancora `ImportResultLines`».

/// La testata.
enum ImportResultHeading: Equatable, Sendable {
    /// E' entrato qualcosa.
    case importComplete
    /// E' entrato qualcosa, dopo un ripristino.
    case libraryRestored
    /// Non e' entrato niente, ma qualcosa del backup c'era gia', uguale o tenuto.
    case nothingChanged
    /// Niente e niente.
    case nothingImported

    enum Tone: Equatable, Sendable {
        case green, neutral, amber
    }

    var title: String {
        switch self {
        case .importComplete: return ImportSheetText.importComplete
        case .libraryRestored: return CatalogText.libraryRestoredTitle
        case .nothingChanged: return ImportSheetText.nothingChanged
        case .nothingImported: return AdmissibilityText.nothingImported
        }
    }

    var systemIcon: String {
        switch self {
        case .importComplete, .libraryRestored: return "checkmark"
        case .nothingChanged: return "equal"
        case .nothingImported: return ImportResultRow.triangle
        }
    }

    var tone: Tone {
        switch self {
        case .importComplete, .libraryRestored: return .green
        case .nothingChanged: return .neutral
        case .nothingImported: return .amber
        }
    }
}

/// Una riga del risultato.
struct ImportResultRow: Equatable, Sendable {
    let text: String
    /// La riga sotto, sempre in ambra; nil se non c'e'.
    let sub: String?
    let isAmber: Bool
    /// Il simbolo di sistema; nil sulle canzoni rientrate.
    let systemIcon: String?
    let isIndented: Bool

    static let triangle = "exclamationmark.triangle"

    fileprivate static func amber(_ text: String, sub: String? = nil) -> ImportResultRow {
        ImportResultRow(text: text, sub: sub, isAmber: true, systemIcon: triangle, isIndented: false)
    }

    fileprivate static func indented(_ text: String, sub: String) -> ImportResultRow {
        ImportResultRow(text: text, sub: sub, isAmber: false, systemIcon: nil, isIndented: true)
    }

    fileprivate static func normal(_ text: String, icon: String) -> ImportResultRow {
        ImportResultRow(text: text, sub: nil, isAmber: false, systemIcon: icon, isIndented: false)
    }
}

/// Che cosa ha fatto un import. Ogni conto lo dice chi chiama, senza valori di partenza: cosi' non se ne dimentica nessuno.
struct ImportResultSummary: Sendable {
    /// L'import di «Restore this backup?».
    let isRestore: Bool
    /// I2: entrato in memoria, non ancora salvato sul telefono.
    let notSavedToDevice: Bool
    /// Le fuori misura, scelte o no.
    let rejectedSongs: [ImportRejectedSong]
    let shortenedShows: [ImportShortenedShow]
    /// Le canzoni entrate la cui base non e' arrivata (`BackupBaseRule.songsWithBaseNotImported`).
    let songsWithBaseNotImported: [Song]
    /// La riga 6.5; nil se le impostazioni non erano chieste o il backup non le ha.
    let settingsLine: ImportedSettingsLine?
    let songsImported: Int
    let songsReplaced: Int
    let songsKept: Int
    let songsSame: Int
    let showsImported: Int
    let showsReplaced: Int
    let showsKept: Int
    let showsSame: Int
    let basesImported: Int

    /// Almeno un campo delle impostazioni e' entrato: la riga c'e' e non dice «not imported».
    private var settingsImported: Bool {
        settingsLine != nil && settingsLine != .notImported
    }

    /// CD021 _2 §2. Dopo un ripristino la libreria del telefono era vuota, quindi «Nothing changed» li' non arriva.
    var heading: ImportResultHeading {
        let entered = [songsImported, songsReplaced, showsImported, showsReplaced, basesImported].contains { $0 > 0 }
        if entered || settingsImported { return isRestore ? .libraryRestored : .importComplete }
        let wasHere = [songsKept, songsSame, showsKept, showsSame].contains { $0 > 0 }
        return wasHere ? .nothingChanged : .nothingImported
    }

    /// Le righe, dall'alto: quello che non va, quello che e' entrato, quello che e' rimasto (173 A).
    var rows: [ImportResultRow] {
        problems + entered + stayed
    }

    /// In ambra, col triangolo. I2 e' la prima perche' vale per tutto l'import (decisione del referee); poi le canzoni, gli
    /// show, le basi, le impostazioni.
    private var problems: [ImportResultRow] {
        var rows: [ImportResultRow] = []
        if notSavedToDevice { rows.append(.amber(CatalogText.importNotSaved)) }
        if !rejectedSongs.isEmpty {
            rows.append(.amber(AdmissibilityText.songsNotImported(rejectedSongs.count)))
            rows += rejectedSongs.map { ImportResultRow.indented($0.displayName, sub: $0.line) }
        }
        rows += shortenedShows.map { ImportResultRow.amber($0.headline, sub: $0.without) }
        if !songsWithBaseNotImported.isEmpty {
            rows.append(.amber(ImportSheetText.basesNotImported(songsWithBaseNotImported.count),
                               sub: BackupLeftOutBases.names(songsWithBaseNotImported.map { CatalogDeletion.songName($0) })))
        }
        if let settingsLine, settingsLine.isAmber { rows.append(.amber(settingsLine.text)) }
        return rows
    }

    private var entered: [ImportResultRow] {
        var rows: [ImportResultRow] = []
        if let settingsLine, !settingsLine.isAmber { rows.append(.normal(settingsLine.text, icon: "gearshape.fill")) }
        rows += Self.counted(songsImported, ImportSheetText.songsImported, icon: "music.note")
        rows += Self.counted(songsReplaced, ImportSheetText.songsReplaced, icon: "arrow.left.arrow.right")
        rows += Self.counted(showsImported, ImportSheetText.showsImported, icon: "list.bullet")
        rows += Self.counted(showsReplaced, ImportSheetText.showsReplaced, icon: "arrow.left.arrow.right")
        rows += Self.counted(basesImported, ImportSheetText.basesImported, icon: "waveform")
        return rows
    }

    private var stayed: [ImportResultRow] {
        Self.counted(songsKept, ImportSheetText.songsKept, icon: "person.circle")
            + Self.counted(songsSame, ImportSheetText.sameSongs, icon: "equal.circle")
            + Self.counted(showsKept, ImportSheetText.showsKept, icon: "person.circle")
            + Self.counted(showsSame, ImportSheetText.sameShows, icon: "equal.circle")
    }

    /// Una riga, o nessuna a zero.
    private static func counted(_ count: Int, _ text: (Int) -> String, icon: String) -> [ImportResultRow] {
        count > 0 ? [.normal(text(count), icon: icon)] : []
    }
}
