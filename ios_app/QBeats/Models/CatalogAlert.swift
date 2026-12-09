import Foundation
import Combine

// === A443 · FASE 1, MANDATO 1 (28/11/2026) — L'APP LO DICE: GLI AVVISI DEL CATALOGO ===
// La scelta dell'avviso dalla risposta, la fila e la condizione di quando mostrarla stanno qui, per il banco; il
// presentatore e' solo SwiftUI (UI/AppRootView.swift). La fila e' un oggetto a parte dal negozio: la radice
// osserva solo lei, e non si ridisegna a ogni cambio del catalogo.
// A448 (Fase 1, mandato 3, 03/12/2026): la fila e le sue regole restano. Cambiano i testi (CD006 _3, firmati), la forma
// (la scheda di Q-BEATS, Models/AlertCard.swift) e c'e' l'avviso 4.2, dei dati di prova.

// MARK: - I testi

// A448 (03/12/2026): i testi di CD006 _3, §3, firmati da Mauro il 29/11 (D6), al posto di quelli provvisori di A443.
// Inglese come il resto dell'app. Tutti i testi del catalogo stanno qui. Un solo testo e' ancora provvisorio, quello
// dell'export con i dati di prova, col suo cartello.
enum CatalogText {
    static let okButton = "OK"
    static let backToMyData = "Back to my data"

    // L1 — caricamento, scrittura niente
    static let libraryNotLoadedTitle = "Library not loaded"
    static let libraryNotLoadedMessage = "Your songs and shows can't be read. Q-BEATS won't change them."
    // L2 — caricamento, scrittura senza-basi
    static let backtracksNotLoadedTitle = "Backing track data not loaded"
    static let backtracksNotLoadedMessage = "Songs and shows are saved as usual. Import is off until it loads."
    // R1 — rifiutato, libreria-non-caricata
    static let notSavedTitle = "Not saved"
    static let libraryRejectedMessage = "Library not loaded."
    // R2 — rifiutato, canzone-assente (titolo: notSavedTitle)
    static let songMissingMessage = "This song is no longer in your library."
    // S1 — non-salvato
    static let changesNotSavedTitle = "Not saved yet"
    static let changesNotSavedMessage = "Saved with your next change. Lost if Q-BEATS closes first."
    // 4.2 — rifiutato, dati-di-prova (titolo: notSavedTitle)
    static let testDataMessage = "Test data is loaded."
    // I1 — import rifiutato, libreria-non-caricata
    static let importRefused = "Nothing imported: library not loaded. Your backup is unchanged."
    // I3 — import rifiutato, basi-non-caricate
    static let importRefusedBacktracks = "Nothing imported: backing track data not loaded. Your backup is unchanged."
    // 4.2 nel foglio dell'import — import rifiutato, dati-di-prova
    static let importRefusedTestData = "Nothing imported: test data is loaded."
    // I2 — import non-salvato
    static let importNotSaved = "Not saved yet. Saved with your next change. Lost if Q-BEATS closes first."
    // E1 — export rifiutato, libreria-non-caricata
    static let exportRefused = "Backup not made: library not loaded."
    // TESTO PROVVISORIO — da confermare da CD. L'export rifiutato con i dati di prova: CD006 non ha questo testo, lo ha
    // composto il referee con le regole di CD006 §2 (mandato A448, par. 2.8).
    static let exportRefusedTestData = "Backup not made: test data is loaded."

    // A456 (08/12/2026; mandato A456, par. 2.1-2.3) — TESTO CD008 _2, firmato da Mauro l'08/12 («testi ok»), e CD006 _3,
    // §2 e §3 voce 5. I titoli e i messaggi della conferma stanno in Models/CatalogDeletion.swift.
    // A3 — il rifiuto della cancellazione con lo show aperto (CD008 §2.3), uguale per lo show e per la canzone
    static let notDeletedTitle = "Not deleted"
    static let endShowFirstMessage = "End the show in Q-Live first."
    // I tasti della conferma (CD006 §3 voce 5; CD008 §2.1 e §2.2 b)
    static let deleteButton = "Delete"
    static let cancelButton = "Cancel"
}

/// L'errore dell'import (I1, I3, 4.2) e dell'export (E1, dati di prova): il testo e' errorDescription, che le schermate
/// mostrano nelle loro righe d'errore. A448: il motivo del rifiuto sta dentro l'errore, uno per caso.
enum CatalogAccessError: LocalizedError, Equatable {
    case importRefused             // I1
    case importRefusedBacktracks   // I3
    case importRefusedTestData     // 4.2, la riga
    case exportRefused             // E1
    case exportRefusedTestData     // la riga provvisoria

    /// L'errore dell'import dal motivo del rifiuto. canzone-assente e scaletta-assente non arrivano dal passo
    /// dell'import, che non cerca niente: se arrivassero, I1.
    static func importRefusal(_ reason: CatalogRejection) -> CatalogAccessError {
        switch reason {
        case .datiDiProva: return .importRefusedTestData
        case .basiNonCaricate: return .importRefusedBacktracks
        case .libreriaNonCaricata, .canzoneAssente, .scalettaAssente: return .importRefused
        }
    }

    /// L'errore dell'export dal permesso; nil se l'export si puo' fare.
    static func exportRefusal(_ permission: CatalogExportPermission) -> CatalogAccessError? {
        switch permission {
        case .full, .withoutBacktrackAnalysis: return nil
        case .refused: return .exportRefused
        case .refusedTestData: return .exportRefusedTestData
        }
    }

    /// Un rifiuto dell'import: il foglio tiene «Import» spento.
    var isImportRefusal: Bool {
        switch self {
        case .importRefused, .importRefusedBacktracks, .importRefusedTestData: return true
        case .exportRefused, .exportRefusedTestData: return false
        }
    }

    var errorDescription: String? {
        switch self {
        case .importRefused: return CatalogText.importRefused
        case .importRefusedBacktracks: return CatalogText.importRefusedBacktracks
        case .importRefusedTestData: return CatalogText.importRefusedTestData
        case .exportRefused: return CatalogText.exportRefused
        case .exportRefusedTestData: return CatalogText.exportRefusedTestData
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
    case testData = "4.2"   // A448: una modifica coi dati di prova in memoria
    case notDeleted = "A3"  // A456 (par. 2.3): la cancellazione dello show aperto o di una sua canzone
    /// A456 (par. 2.1, 2.2): la conferma di una cancellazione. Il titolo e il messaggio cambiano con la canzone o lo show:
    /// li porta l'avviso in fila (`CatalogAlertItem.deletion`), non il tipo; qui restano vuoti e non vanno mai a schermo da
    /// soli (`CatalogAlertQueue.enqueue` non mette in fila questo tipo, lo fa solo `enqueueDeletion`).
    case deleteConfirm = "conferma"

    var title: String {
        switch self {
        case .l1: return CatalogText.libraryNotLoadedTitle
        case .l2: return CatalogText.backtracksNotLoadedTitle
        case .r1, .r2, .testData: return CatalogText.notSavedTitle
        case .s1: return CatalogText.changesNotSavedTitle
        case .notDeleted: return CatalogText.notDeletedTitle
        case .deleteConfirm: return ""
        }
    }

    var message: String {
        switch self {
        case .l1: return CatalogText.libraryNotLoadedMessage
        case .l2: return CatalogText.backtracksNotLoadedMessage
        case .r1: return CatalogText.libraryRejectedMessage
        case .r2: return CatalogText.songMissingMessage
        case .s1: return CatalogText.changesNotSavedMessage
        case .testData: return CatalogText.testDataMessage
        case .notDeleted: return CatalogText.endShowFirstMessage
        case .deleteConfirm: return ""
        }
    }

    /// CD006 _3, §2, «Le icone»: triangolo ambra per l'attenzione, divieto rosso per quello che non e' stato fatto.
    var icon: AlertCardIcon {
        switch self {
        case .l1, .l2, .s1: return .attention
        case .r1, .r2, .testData, .notDeleted: return .refused
        case .deleteConfirm: return .delete
        }
    }

    /// I tasti, nell'ordine in cui si vedono: «OK» sempre in fondo. L1 porta solo «OK» fino al mandato 6, che costruisce
    /// le sue due strade (mandato A448, par. 2.7).
    var actions: [CatalogAlertAction] {
        switch self {
        case .l1, .l2, .r1, .r2, .s1, .notDeleted: return [.ok]
        case .testData: return [.backToMyData, .ok]
        case .deleteConfirm: return [.delete, .cancel]
        }
    }

    /// La scheda di questo avviso; i tasti sono nell'ordine di `actions`.
    var card: AlertCardContent {
        AlertCardContent(icon: icon, title: title, message: message, buttons: actions.map(\.button))
    }
}

/// Che cosa fa un tasto di un avviso del catalogo. Tutti chiudono l'avviso; «Back to my data» prima rimette i dati veri.
/// A456: «Delete» chiede al negozio la cancellazione della conferma; «Cancel» non cambia niente.
enum CatalogAlertAction: Equatable, Sendable {
    case ok
    case backToMyData
    case delete
    case cancel

    var button: AlertCardButton {
        switch self {
        case .ok: return AlertCardButton(title: CatalogText.okButton, role: .safe)
        case .backToMyData: return AlertCardButton(title: CatalogText.backToMyData, role: .normal)
        case .delete: return AlertCardButton(title: CatalogText.deleteButton, role: .destructive)
        case .cancel: return AlertCardButton(title: CatalogText.cancelButton, role: .safe)
        }
    }
}

/// Un avviso in fila, col suo identificativo: il presentatore lega la presentazione a lui.
/// A456 (par. 2.1, 2.2): la conferma di una cancellazione porta con se' il bersaglio, il titolo e il messaggio
/// (`deletion`); per tutti gli altri avvisi `deletion` e' nil e la scheda e' quella del tipo, come prima.
struct CatalogAlertItem: Identifiable, Equatable {
    let id: UUID
    let kind: CatalogAlertKind
    var deletion: CatalogDeletionPrompt? = nil

    var title: String { card.title }
    var message: String { card.message ?? "" }
    var card: AlertCardContent {
        guard let deletion else { return kind.card }
        return AlertCardContent(icon: kind.icon, title: deletion.title, message: deletion.message,
                                buttons: kind.actions.map(\.button))
    }
    var actions: [CatalogAlertAction] { kind.actions }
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

    /// R1, R2, S1 e 4.2 solo per i metodi del cancello chiamati dalle schermate: l'import e l'export lo dicono nel loro
    /// foglio. Rifiutato con basi-non-caricate o scaletta-assente: nessun avviso, solo il registro.
    static func forGate(_ response: CatalogGateResponse, origin: CatalogChangeOrigin) -> CatalogAlertKind? {
        guard origin == .screen else { return nil }
        switch response {
        case .salvato: return nil
        case .nonSalvato: return .s1
        case .rifiutato(.datiDiProva): return .testData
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
/// A448: al ritorno ai dati veri escono dalla fila anche i 4.2 che non sono a schermo.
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
        // A456: la conferma di una cancellazione entra solo con i suoi testi, da `enqueueDeletion`.
        guard kind != .deleteConfirm else { return }
        if items.last?.kind == kind { return }
        items.append(CatalogAlertItem(id: UUID(), kind: kind))
        refresh()
    }

    /// A456 (par. 2.1, 2.2) — la conferma di una cancellazione, nella fila di oggi, uno per volta; una uguale all'ultima in
    /// fila non si aggiunge.
    func enqueueDeletion(_ prompt: CatalogDeletionPrompt) {
        if let last = items.last, last.kind == .deleteConfirm, last.deletion == prompt { return }
        items.append(CatalogAlertItem(id: UUID(), kind: .deleteConfirm, deletion: prompt))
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

    /// A448 (par. 2.4) — il ritorno ai dati veri: i 4.2 che non sono a schermo escono dalla fila; con la scrittura
    /// niente L1 va in fila, salvo uno gia' in fila. Con senza-basi niente di nuovo (L2 nasce solo all'avvio).
    func receiveReturnToRealData(mode: CatalogWriteMode) {
        defer { refresh() }
        let shownID = visible?.id
        items.removeAll { $0.kind == .testData && $0.id != shownID }
        if mode == .niente && !items.contains(where: { $0.kind == .l1 }) {
            items.append(CatalogAlertItem(id: UUID(), kind: .l1))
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
