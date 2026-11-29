import Foundation
import Combine

// === A443 · FASE 1, MANDATO 1 (28/11/2026) — L'APP LO DICE: GLI AVVISI DEL CATALOGO ===
// La scelta dell'avviso dalla risposta, la fila e la condizione di quando mostrarla stanno qui, per il banco; il
// presentatore e' solo SwiftUI (UI/AppRootView.swift). La fila e' un oggetto a parte dal negozio: la radice
// osserva solo lei, e non si ridisegna a ogni cambio del catalogo.

// MARK: - I testi

// TESTO PROVVISORIO — da CD. Deciso dal referee (A443, mandato par. 2.8) perche' la cura non puo' aspettare un giro
// di CD; li sostituira' CD. Inglese come il resto dell'app. Tutti i testi del catalogo stanno qui.
enum CatalogText {
    static let okButton = "OK"

    // L1 — caricamento, scrittura niente
    static let libraryNotLoadedTitle = "Library not loaded"
    static let libraryNotLoadedMessage = "Your songs and shows couldn't be read. Q-BEATS won't save over them: saving is off until they can be read. Q-BEATS tries again each time you come back to the app."
    // L2 — caricamento, scrittura senza-basi
    static let backtracksNotLoadedTitle = "Backing track data not loaded"
    static let backtracksNotLoadedMessage = "The backing track analysis couldn't be read, and Q-BEATS won't save over it. Songs and shows are saved as usual. Import is off while it can't be read, and a backup made now leaves out the backing track analysis. Q-BEATS reads it again the next time it starts."
    // R1 — rifiutato, libreria-non-caricata
    static let notSavedTitle = "Not saved"
    static let libraryRejectedMessage = "Your library couldn't be read, so this change wasn't made."
    // R2 — rifiutato, canzone-assente (titolo: notSavedTitle)
    static let songMissingMessage = "This song is no longer in your library, so your changes weren't saved."
    // S1 — non-salvato
    static let changesNotSavedTitle = "Changes not saved"
    static let changesNotSavedMessage = "Q-BEATS couldn't save to this device. Your changes stay while Q-BEATS is open, and Q-BEATS tries again at your next change."
    // I1 — import rifiutato
    static let importRefused = "Nothing was imported: Q-BEATS couldn't read the data already on this device. Your backup file wasn't changed."
    // I2 — import non-salvato
    static let importNotSaved = "Imported, but not saved to this device yet. Q-BEATS tries again at your next change."
    // E1 — export rifiutato
    static let exportRefused = "Backup not made: Q-BEATS couldn't read the data on this device."
}

/// L'errore dell'import (I1) e dell'export (E1): il testo e' errorDescription, che le due schermate mostrano gia'
/// nei loro testi d'errore.
enum CatalogAccessError: LocalizedError, Equatable {
    case importRefused
    case exportRefused

    var errorDescription: String? {
        switch self {
        case .importRefused: return CatalogText.importRefused
        case .exportRefused: return CatalogText.exportRefused
        }
    }
}

// MARK: - Gli avvisi e la loro scelta

enum CatalogAlertKind: String, Sendable {
    case l1 = "L1"
    case l2 = "L2"
    case r1 = "R1"
    case r2 = "R2"
    case s1 = "S1"

    var title: String {
        switch self {
        case .l1: return CatalogText.libraryNotLoadedTitle
        case .l2: return CatalogText.backtracksNotLoadedTitle
        case .r1, .r2: return CatalogText.notSavedTitle
        case .s1: return CatalogText.changesNotSavedTitle
        }
    }

    var message: String {
        switch self {
        case .l1: return CatalogText.libraryNotLoadedMessage
        case .l2: return CatalogText.backtracksNotLoadedMessage
        case .r1: return CatalogText.libraryRejectedMessage
        case .r2: return CatalogText.songMissingMessage
        case .s1: return CatalogText.changesNotSavedMessage
        }
    }
}

/// Un avviso in fila, col suo identificativo: il presentatore lega la presentazione a lui.
struct CatalogAlertItem: Identifiable, Equatable {
    let id: UUID
    let kind: CatalogAlertKind

    var title: String { kind.title }
    var message: String { kind.message }
}

enum CatalogAlertChoice {
    /// L1 o L2 alla fine del caricamento; niente con la scrittura tutto.
    static func forLoad(mode: CatalogWriteMode) -> CatalogAlertKind? {
        switch mode {
        case .tutto: return nil
        case .senzaBasi: return .l2
        case .niente: return .l1
        }
    }

    /// R1, R2 e S1 solo per i metodi del cancello chiamati dalle schermate: l'import e l'export lo dicono nel loro
    /// foglio. Rifiutato con basi-non-caricate o scaletta-assente: nessun avviso, solo il registro.
    static func forGate(_ response: CatalogGateResponse, origin: CatalogChangeOrigin) -> CatalogAlertKind? {
        guard origin == .screen else { return nil }
        switch response {
        case .salvato: return nil
        case .nonSalvato: return .s1
        case .rifiutato(.libreriaNonCaricata): return .r1
        case .rifiutato(.canzoneAssente): return .r2
        case .rifiutato(.basiNonCaricate), .rifiutato(.scalettaAssente): return nil
        }
    }
}

// MARK: - La fila

/// Gli avvisi si mostrano uno alla volta, nell'ordine in cui arrivano; uno uguale all'ultimo in fila non si
/// aggiunge; un avviso esce dalla fila solo nell'azione del tasto «OK» (`confirm`), mai quando il presentatore lo
/// toglie dallo schermo, salvo un L1 dopo un nuovo tentativo che esce da niente e salvo un S1 che in quel momento
/// non e' a schermo, che esce se un salvataggio dopo riesce. Il foglio dell'import aperto e Q-Live tolgono dallo
/// schermo anche l'avviso gia' a schermo. A443 seguito-2 (2.2): un tentativo in corso, o in arrivo per un .active
/// ricordato, impedisce solo di mettere a schermo un avviso nuovo; quello gia' a schermo resta.
@MainActor
final class CatalogAlertQueue: ObservableObject {
    @Published private(set) var items: [CatalogAlertItem] = []
    @Published private(set) var isLoadBusy = false
    @Published private(set) var isImportSheetOpen = false
    @Published private(set) var isInQLive = false

    init() {}

    /// Se un avviso nuovo si puo' mettere a schermo.
    var canShow: Bool { !isLoadBusy && !isImportSheetOpen && !isInQLive }

    /// L'avviso a schermo: il presentatore mostra questo. A443 seguito-2 (2.2): e' uno stato, non un calcolo, perche'
    /// la fila deve ricordare quale avviso ha gia' messo a schermo; si aggiorna solo in `refresh()`.
    @Published private(set) var visible: CatalogAlertItem?

    func setLoadBusy(_ busy: Bool) {
        if isLoadBusy != busy { isLoadBusy = busy }
        refresh()
    }

    func setImportSheetOpen(_ open: Bool) {
        if isImportSheetOpen != open { isImportSheetOpen = open }
        refresh()
    }

    func setInQLive(_ inQLive: Bool) {
        if isInQLive != inQLive { isInQLive = inQLive }
        refresh()
    }

    func enqueue(_ kind: CatalogAlertKind) {
        if items.last?.kind == kind { return }
        items.append(CatalogAlertItem(id: UUID(), kind: kind))
        refresh()
    }

    /// L'azione del tasto «OK»: toglie dalla fila l'avviso che era a schermo, col suo identificativo.
    func confirm(_ id: UUID) {
        items.removeAll { $0.id == id }
        refresh()
    }

    /// A443 seguito-2 (2.2) — dove si aggiorna l'avviso a schermo: qui, alla fine di ogni metodo che cambia la fila o
    /// le sue condizioni, sul filo principale. Mai nel getter di `visible` ne' nel corpo del presentatore: SwiftUI
    /// legge `visible` mentre disegna, e una scrittura di stato in una proprieta' letta durante il disegno
    /// pubblicherebbe un cambio nel mezzo del disegno. Le regole: il foglio dell'import aperto e Q-Live tolgono
    /// dallo schermo anche l'avviso gia' mostrato (A443, 2.8); un avviso gia' a schermo e ancora in fila resta, anche
    /// con un tentativo in corso; un avviso nuovo va a schermo solo se non c'e' un tentativo in corso o in arrivo.
    /// Un avviso tolto dal foglio o da Q-Live non e' piu' a schermo: quando torna, ci torna come un avviso nuovo.
    private func refresh() {
        let next: CatalogAlertItem?
        if isImportSheetOpen || isInQLive {
            next = nil
        } else if let shown = visible, items.contains(where: { $0.id == shown.id }) {
            next = shown
        } else {
            next = isLoadBusy ? nil : items.first
        }
        if next != visible { visible = next }
    }

    /// La fine di un caricamento o di un nuovo tentativo.
    func receiveLoad(mode: CatalogWriteMode, isRetry: Bool) {
        defer { refresh() }
        guard isRetry else {
            if let kind = CatalogAlertChoice.forLoad(mode: mode) { enqueue(kind) }
            return
        }
        switch mode {
        case .niente:
            return   // un tentativo che resta in niente non mette un altro L1
        case .tutto:
            items.removeAll { $0.kind == .l1 }
        case .senzaBasi:
            items.removeAll { $0.kind == .l1 }
            enqueue(.l2)
        }
    }

    /// Una risposta del cancello.
    func receive(_ response: CatalogGateResponse, origin: CatalogChangeOrigin) {
        defer { refresh() }
        if response == .salvato {
            let shownID = visible?.id
            items.removeAll { $0.kind == .s1 && $0.id != shownID }
        }
        if let kind = CatalogAlertChoice.forGate(response, origin: origin) {
            enqueue(kind)
        }
    }
}
