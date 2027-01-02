import Foundation

// === A477 · FASE 1, MANDATO 6, PARTE C, PEZZO E2 (31/12/2026) — LE REGOLE DELLA VISTA DEI DUE FOGLI DEL BACKUP ===
// Mandato A477, par. 3; CD025 _7 §0 (3.6, la (i)) e §2; VERIFICA_REFEREE_CD025-7, par. 3. Quello che nei fogli a pagine e' una
// regola e non un disegno sta qui, perche' il banco compila QBeats/Models e non le viste. Le misure sono in punti; `sf` e' la
// larghezza del foglio / 390. Solo Foundation. Le usano `ImportView` e i pezzi di UI/Components (BackupPageKit,
// BackupPageRows, ImportPageViews) e, dal pezzo E3, `BackupView` per «Export backup».
// ⚠️ CORRETTO A478 — prima: «il pezzo E3 le riusa per «Export backup»».

enum BackupSheetRules {

    // MARK: a) la finestra bassa

    /// Sotto questa altezza, riportata a 390, il foglio e' una finestra bassa: oggi solo l'iPad (431).
    static let lowHeight: Double = 600

    /// `height`: l'altezza del foglio, compreso il fondo sicuro. Senza misura (larghezza zero, valori non finiti) no.
    static func isLow(height: Double, sf: Double) -> Bool {
        guard height.isFinite, sf.isFinite, sf > 0 else { return false }
        return height / sf < lowHeight
    }

    // MARK: b) il tasto in basso

    static let buttonBottom: Double = 34      // .go, .cl, CD025: a 390
    static let buttonBottomLow: Double = 16   // .win .go, .win .cl, CD025: a 390
    static let buttonBottomMin: Double = 16   // punti, non × sf

    /// Quanto sta il tasto dal fondo dello schermo: 34, o 16 nella finestra bassa; mai sotto il fondo sicuro e mai meno di 16.
    static func buttonFromScreenBottom(sf: Double, safeBottom: Double, isLow: Bool) -> Double {
        max((isLow ? buttonBottomLow : buttonBottom) * sf, safeBottom, buttonBottomMin)
    }

    // MARK: Il tasto e la tastiera (A478, 31/12/2026; mandato A478, par. 2.3 e 3 e; CD025 _7 §0, 3.5)

    static let buttonAboveKeyboard: Double = 8   // CD025 _7 §4: a 390

    /// Quanto sta il tasto dal fondo dello schermo con la tastiera aperta: 8 sopra il suo bordo. `keyboard`: quanto e' alta dal
    /// fondo dello schermo. Senza (zero, o dentro il fondo sicuro) e' il posto di sempre.
    static func buttonFromScreenBottom(sf: Double, safeBottom: Double, isLow: Bool, keyboard: Double) -> Double {
        guard keyboard > safeBottom else { return buttonFromScreenBottom(sf: sf, safeBottom: safeBottom, isLow: isLow) }
        return keyboard + buttonAboveKeyboard * sf
    }

    // MARK: c) il riquadro della (i)

    /// Il riquadro si apre sopra la (i) se fra il fondo della barra e la (i) ci sta con lo spazio che lo stacca da lei
    /// (`gap`, gli 8); se no sotto. Le y nello stesso sistema di coordinate, verso il basso.
    static func opensAboveInfo(barBottom: Double, infoTop: Double, bubbleHeight: Double, gap: Double) -> Bool {
        infoTop - gap - bubbleHeight >= barBottom
    }

    // MARK: d) l'identita' delle righe

    /// Le righe di una lista, ognuna con un'identita' tutta sua: il suo id e quante volte quell'id e' gia' comparso prima.
    /// Dipende solo dagli id e dal loro ordine: una scelta che cambia non la tocca.
    static func placed<Row: Identifiable>(_ rows: [Row]) -> [BackupPlacedRow<Row>] where Row.ID == UUID {
        var seen: [UUID: Int] = [:]
        return rows.enumerated().map { index, row in
            let before = seen[row.id, default: 0]
            seen[row.id] = before + 1
            return BackupPlacedRow(id: BackupRowIdentity(id: row.id, before: before), row: row,
                                   isFirst: index == 0, isLast: index == rows.count - 1)
        }
    }

    // MARK: Dove va a capo una riga

    /// Una riga scritta dall'app va a capo solo dopo un «·»; una con un nome dentro (`BackupPageLine.named`, che si dice com'e'
    /// scritta) va a capo dove serve, anche se il nome porta un «·».
    static func wrapsOnlyAtDots(_ line: BackupPageLine) -> Bool {
        line.text != line.spoken
    }
}

/// A478 (mandato A478, par. 2.3) — lo spazio del foglio, con la tastiera e senza. La tastiera accorcia il contenuto: quanto,
/// lo dicono due altezze che lei non cambia. L'altezza e il fondo sicuro restano quelli di prima che si aprisse, cosi' la
/// finestra bassa non cambia.
struct BackupSheetSpace: Equatable, Sendable {
    /// Il foglio intero, compreso il fondo sicuro (`BackupSheetRules.isLow`).
    let height: Double
    /// Il fondo sicuro del telefono, senza la tastiera.
    let safeBottom: Double
    /// Quanto e' alta la tastiera dal fondo del foglio; 0 se non c'e'.
    let keyboard: Double

    /// `content`, `top` e `bottom`: il contenuto di adesso e i suoi margini sicuri. `whole`: il foglio da bordo a bordo.
    /// `withoutKeyboard`: il contenuto come sarebbe senza tastiera. nil finche' non sono misurate.
    init(content: Double, top: Double, bottom: Double, whole: Double?, withoutKeyboard: Double?) {
        // Un punto di gioco: due misure della stessa altezza possono differire di una frazione.
        if let whole, let withoutKeyboard, withoutKeyboard - content > 1 {
            height = whole
            safeBottom = max(0, whole - top - withoutKeyboard)
            keyboard = whole - top - content
        } else {
            height = content + top + bottom
            safeBottom = bottom
            keyboard = 0
        }
    }
}

/// L'identita' di una riga: due righe con lo stesso id sono due righe.
struct BackupRowIdentity: Hashable, Sendable {
    let id: UUID
    /// Quante righe con lo stesso id ci sono prima.
    let before: Int
}

/// Una riga al suo posto nel riquadro.
struct BackupPlacedRow<Row>: Identifiable {
    let id: BackupRowIdentity
    let row: Row
    /// La prima ha in cima gli angoli, le altre il filo; l'ultima ha gli angoli in fondo.
    let isFirst: Bool
    let isLast: Bool
}

/// L'ordine 187 A di una pagina con le canzoni e gli show: deciso quando si apre, poi fermo (`BackupPageOrder`).
struct BackupListOrder: Equatable, Sendable {
    let songs: [UUID]
    let shows: [UUID]

    init(opening page: BackupListPage) {
        songs = BackupPageOrder.opening(page.songs?.rows ?? [])
        shows = BackupPageOrder.opening(page.shows?.rows ?? [])
    }

    /// La pagina di adesso con le righe in quell'ordine; testate, conti e frase non cambiano.
    func arranged(_ page: BackupListPage) -> BackupListPage {
        BackupListPage(note: page.note, songs: page.songs.map { Self.arranged($0, by: songs) },
                       shows: page.shows.map { Self.arranged($0, by: shows) })
    }

    private static func arranged(_ section: BackupPageSection, by order: [UUID]) -> BackupPageSection {
        BackupPageSection(title: section.title, spokenTitle: section.spokenTitle, isAllOn: section.isAllOn,
                          rows: BackupPageOrder.arranged(section.rows, by: order))
    }
}

/// Le pagine dietro del foglio dell'import. Il valore e' il nome nella riga di registro «foglio pagina:».
enum ImportSheetPage: String, Equatable, Sendable, CaseIterable {
    case toImport = "to-import"
    case versions
    case cantImport = "cant-import"
    case imported
    case replaced
    case kept
    case notImported = "not-imported"
    case audio

    /// Quello della sua riga sulla prima pagina.
    var title: String {
        switch self {
        case .toImport: return BackupPageText.toImport
        case .versions: return BackupPageText.versions
        case .cantImport: return BackupPageText.cantImport
        case .imported: return BackupPageText.imported
        case .replaced: return BackupPageText.replaced
        case .kept: return BackupPageText.keptYours
        case .notImported: return BackupPageText.notImported
        case .audio: return BackupPageText.audio
        }
    }

    /// Le cinque del risultato: si chiudono solo con «Back».
    var isOfResult: Bool {
        switch self {
        case .toImport, .versions, .cantImport: return false
        case .imported, .replaced, .kept, .notImported, .audio: return true
        }
    }

    // MARK: e) la pagina aperta che non c'e' piu'

    /// Prima di «Import»: la pagina c'e' finche' la prima pagina ha la sua riga.
    func isThere(in first: ImportFirstPage) -> Bool {
        switch self {
        case .toImport: return first.toImport != nil
        case .versions: return first.versions != nil
        case .cantImport: return first.cantImport != nil
        case .imported, .replaced, .kept, .notImported, .audio: return false
        }
    }
}
