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

    // A462 (13/12/2026; mandato A462, par. 2.6) — il file da fuori che non si apre. TESTO firmato: il titolo e il
    // messaggio di 6.3 sono di CD006 _3, §3 (29/11); B1 e B2 sono di CD011 §3 e §6 (DECISIONI_MAURO_2026-12-12_SERA, par.
    // 1: «151 A», «2. ok»). Il messaggio di B1 e' `endShowFirstMessage`, qui sopra (CD008 _2, A3).
    static let cantOpenFileTitle = "Can't open this file"
    // A472 (22/12/2026; mandato A472, par. 2.7) — l'editor di una canzone aperto. TESTO CD014 _2, 3.1, firmato da Mauro il
    // 17/12 (DECISIONI_MAURO_2026-12-17, scelta 156 A).
    static let finishEditingFirstMessage = "Finish editing the song first."
    // B2 — un secondo backup col foglio dell'import gia' aperto
    static let anotherBackupOpenMessage = "Another backup is already open."
    // 6.3 (B3) — il file non si legge, o non e' un backup
    static let notABackupMessage = "It's not a Q-BEATS backup, or it's damaged. Nothing changed."

    // A462 (mandato A462, par. 2.4) — impostazioni o pedale tornati di fabbrica. TESTO CD006 _3, §3, 6.6, firmato da
    // Mauro il 29/11: un avviso solo, con tre varianti.
    static let settingsResetTitle = "Settings reset"
    static let settingsResetMessage = "Your settings couldn't be read. Defaults are back."
    static let pedalResetTitle = "Pedal reset"
    static let pedalResetMessage = "Your pedal setup couldn't be read."
    static let settingsAndPedalResetTitle = "Settings and pedal reset"
    static let settingsAndPedalResetMessage = "They couldn't be read. Defaults are back."

    // A464 (15/12/2026; mandato A464, par. 2.1, 2.7) — la via d'uscita da L1. TESTO CD006 _3, §3, L1, I1, 6.1, 6.2 ed E2,
    // firmato da Mauro il 29/11. Il singolare «1 song» e «1 show» e' una decisione del referee (mandato A464, par. 2.1),
    // come gia' fa l'app («1 song not imported», Models/AdmissibilityText.swift).
    // L1 — i tre tasti
    static let restoreFromBackup = "Restore from backup"
    static let startNewLibrary = "Start new library"
    static let notNow = "Not now"
    // I1 — il tasto sotto la riga
    static let restoreFromThisBackup = "Restore from this backup"
    // 6.1 a — la conferma, il tasto, il titolo del risultato, il non riuscito
    static let restoreConfirmTitle = "Restore this backup?"
    static let restoreButton = "Restore"
    static let libraryRestoredTitle = "Library restored"
    static let restoreFailedTitle = "Couldn't restore"
    // 6.1 b — la conferma, la riuscita, il non riuscito
    static let newLibraryConfirmTitle = "Start a new library?"
    static let newLibraryConfirmMessage = "It starts empty. Your unreadable library is set aside, not deleted."
    static let newLibraryReadyTitle = "New library ready"
    static let newLibraryFailedTitle = "Couldn't start a new library"
    // 6.1 — il messaggio dei due «Couldn't ...»
    static let nothingChangedTryAgain = "Nothing changed. Try again."
    // 6.2 in Q-Live — il testo dello schermo vuoto (il titolo e' libraryNotLoadedTitle)
    static let fixItInQStage = "Fix it in Q-Stage. Or just start the metronome below."
    // E2 — il backup fatto con la scrittura «senza-basi»
    static let exportWithoutBacktrackData = "This backup leaves out the backing track data."

    /// 6.1 a — «<N> songs, <M> shows. Your unreadable library is set aside, not deleted.»
    /// Da A474 e' l'ultima riga del messaggio (`LibraryRestorePrompt.message`).
    static func restoreConfirmMessage(songs: Int, shows: Int) -> String {
        let songWord = songs == 1 ? "song" : "songs"
        let showWord = shows == 1 ? "show" : "shows"
        return "\(songs) \(songWord), \(shows) \(showWord). Your unreadable library is set aside, not deleted."
    }

    // A473 (23/12/2026; mandato A473, par. 3.9) — l'attesa dei due fogli del backup (UI/Components/BackupPageKit.swift).
    // ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — prima: «BackupSheetNotices.swift».
    // TESTO CD014 _2 §3.3 (158 A), firmato da Mauro il 17/12: i puntini sono U+2026. VoiceOver dice la frase senza puntini.
    static let loadingLibrary = "Loading library…"
    static let loadingLibrarySpoken = "Loading library"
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
    // A462 (mandato A462, par. 2.6 e 2.8) — il file da fuori che non si apre: tre tipi nuovi della scheda di oggi, nessuna
    // forma nuova. Rispondono a un gesto del musicista: non stanno nella fila, vanno a schermo subito (`isImmediate`).
    case fileShowOpen = "B1"      // uno show e' aperto in Q-Live
    case fileEditorOpen = "B1-editor"   // A472 (par. 2.7): EDIT SONG e' aperto; si comporta come B1
    case fileBackupOpen = "B2"    // il foglio dell'import e' gia' aperto
    case fileUnreadable = "6.3"   // il file non si legge, o non e' un backup
    // A462 (mandato A462, par. 2.4) — 6.6: impostazioni o pedale tornati di fabbrica. Nella fila, all'avvio, una volta.
    case settingsReset = "6.6-impostazioni"
    case pedalReset = "6.6-pedale"
    case settingsAndPedalReset = "6.6-impostazioni-e-pedale"
    // A464 (mandato A464, par. 2.1) — le conferme e gli esiti delle due strade di L1. Rispondono a un gesto: come B1, B2 e
    // 6.3 non stanno nella fila e vanno a schermo subito, anche sopra il foglio dell'import (il tasto sotto I1).
    case restoreConfirm = "6.1-a-conferma"
    case restoreFailed = "6.1-a-non-riuscito"
    case newLibraryConfirm = "6.1-b-conferma"
    case newLibraryReady = "6.1-b-riuscita"
    case newLibraryFailed = "6.1-b-non-riuscita"

    /// A462 (mandato A462, par. 2.6; decisione del referee del 13/12, D5) — B1, B2 e 6.3 sono eccezioni alla fila: vanno a
    /// schermo subito, sopra il player, sopra il foglio aperto, sopra Q-Live (`CatalogAlertQueue.showImmediately`).
    /// A472 (par. 2.7) — anche quella dell'editor aperto, sopra l'editor.
    var isImmediate: Bool {
        switch self {
        case .fileShowOpen, .fileEditorOpen, .fileBackupOpen, .fileUnreadable,
             .restoreConfirm, .restoreFailed, .newLibraryConfirm, .newLibraryReady, .newLibraryFailed: return true
        case .l1, .l2, .r1, .r2, .s1, .testData, .notDeleted, .deleteConfirm,
             .settingsReset, .pedalReset, .settingsAndPedalReset: return false
        }
    }

    /// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.2; CD012, C5 e D3; decisione del referee in VERIFICA_REFEREE_CD012) —
    /// le schede del file da fuori, B1, B2, 6.3 e quella dell'editor (A472): fra loro una uguale non si rimette e una diversa prende il posto. Ogni
    /// altra scheda «subito» esce solo col tocco di un suo tasto: se ne arriva un'altra la copre, e torna dopo.
    var isFileNotice: Bool {
        switch self {
        case .fileShowOpen, .fileEditorOpen, .fileBackupOpen, .fileUnreadable: return true
        default: return false
        }
    }

    var title: String {
        switch self {
        case .l1: return CatalogText.libraryNotLoadedTitle
        case .l2: return CatalogText.backtracksNotLoadedTitle
        case .r1, .r2, .testData: return CatalogText.notSavedTitle
        case .s1: return CatalogText.changesNotSavedTitle
        case .notDeleted: return CatalogText.notDeletedTitle
        case .deleteConfirm: return ""
        case .fileShowOpen, .fileEditorOpen, .fileBackupOpen, .fileUnreadable: return CatalogText.cantOpenFileTitle
        case .settingsReset: return CatalogText.settingsResetTitle
        case .pedalReset: return CatalogText.pedalResetTitle
        case .settingsAndPedalReset: return CatalogText.settingsAndPedalResetTitle
        case .restoreConfirm: return CatalogText.restoreConfirmTitle
        case .restoreFailed: return CatalogText.restoreFailedTitle
        case .newLibraryConfirm: return CatalogText.newLibraryConfirmTitle
        case .newLibraryReady: return CatalogText.newLibraryReadyTitle
        case .newLibraryFailed: return CatalogText.newLibraryFailedTitle
        }
    }

    /// A464: «New library ready» non ha messaggio (CD006 _3, 6.1 b: «senza messaggio»); il messaggio della conferma
    /// «Restore this backup?» porta i numeri del backup e sta nell'avviso in fila (`CatalogAlertItem.restore`).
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
        case .fileShowOpen: return CatalogText.endShowFirstMessage
        case .fileEditorOpen: return CatalogText.finishEditingFirstMessage
        case .fileBackupOpen: return CatalogText.anotherBackupOpenMessage
        case .fileUnreadable: return CatalogText.notABackupMessage
        case .settingsReset: return CatalogText.settingsResetMessage
        case .pedalReset: return CatalogText.pedalResetMessage
        case .settingsAndPedalReset: return CatalogText.settingsAndPedalResetMessage
        case .restoreConfirm: return ""
        case .restoreFailed, .newLibraryFailed: return CatalogText.nothingChangedTryAgain
        case .newLibraryConfirm: return CatalogText.newLibraryConfirmMessage
        case .newLibraryReady: return ""
        }
    }

    /// CD006 _3, §2, «Le icone»: triangolo ambra per l'attenzione, divieto rosso per quello che non e' stato fatto.
    /// A462: B1, B2 e 6.3 il divieto rosso (CD011 §3); 6.6 il triangolo ambra, in tutte e tre le varianti (CD006 _3, 6.6).
    var icon: AlertCardIcon {
        switch self {
        case .l1, .l2, .s1, .settingsReset, .pedalReset, .settingsAndPedalReset: return .attention
        case .r1, .r2, .testData, .notDeleted, .fileShowOpen, .fileEditorOpen, .fileBackupOpen,
             .fileUnreadable: return .refused
        case .deleteConfirm: return .delete
        // A464 (CD006 _3, §2, «Le icone»; 6.1): la freccia del tempo, il piu', la spunta, il divieto.
        case .restoreConfirm: return .restore
        case .newLibraryConfirm: return .newLibrary
        case .newLibraryReady: return .done
        case .restoreFailed, .newLibraryFailed: return .refused
        }
    }

    /// I tasti, nell'ordine in cui si vedono: «OK» sempre in fondo.
    /// ⚠️ CORRETTO A464 — qui sopra c'era «L1 porta solo «OK» fino al mandato 6, che costruisce le sue due strade (mandato
    /// A448, par. 2.7)»: da A464 L1 porta le sue tre strade, «Restore from backup» · «Start new library» · «Not now» (in
    /// grassetto, in fondo; fa quello che faceva «OK»). Le conferme: la strada, poi «Cancel» in grassetto in fondo.
    var actions: [CatalogAlertAction] {
        switch self {
        case .l2, .r1, .r2, .s1, .notDeleted,
             .fileShowOpen, .fileEditorOpen, .fileBackupOpen, .fileUnreadable,
             .settingsReset, .pedalReset, .settingsAndPedalReset,
             .restoreFailed, .newLibraryReady, .newLibraryFailed: return [.ok]
        case .l1: return [.restoreFromBackup, .startNewLibrary, .notNow]
        case .testData: return [.backToMyData, .ok]
        case .deleteConfirm: return [.delete, .cancel]
        case .restoreConfirm: return [.restore, .cancel]
        case .newLibraryConfirm: return [.confirmNewLibrary, .cancel]
        }
    }

    /// La scheda di questo avviso; i tasti sono nell'ordine di `actions`. A464: un messaggio vuoto e' «senza messaggio».
    var card: AlertCardContent {
        AlertCardContent(icon: icon, title: title, message: message.isEmpty ? nil : message,
                         buttons: actions.map(\.button))
    }
}

/// Che cosa fa un tasto di un avviso del catalogo. Tutti chiudono l'avviso; «Back to my data» prima rimette i dati veri.
/// A456: «Delete» chiede al negozio la cancellazione della conferma; «Cancel» non cambia niente.
/// A464: le strade di L1 e i tasti delle loro conferme. «Restore» e «Start new library» non sono rossi (CD006 _3, 6.1):
/// il rosso resta solo a «Delete».
enum CatalogAlertAction: Equatable, Sendable {
    case ok
    case backToMyData
    case delete
    case cancel
    case restoreFromBackup   // L1: apre il selettore dei file
    case startNewLibrary     // L1: apre la conferma «Start a new library?»
    case notNow              // L1: fa quello che faceva «OK»
    case restore             // la conferma «Restore this backup?»
    case confirmNewLibrary   // la conferma «Start a new library?», il tasto «Start new library»

    var button: AlertCardButton {
        switch self {
        case .ok: return AlertCardButton(title: CatalogText.okButton, role: .safe)
        case .backToMyData: return AlertCardButton(title: CatalogText.backToMyData, role: .normal)
        case .delete: return AlertCardButton(title: CatalogText.deleteButton, role: .destructive)
        case .cancel: return AlertCardButton(title: CatalogText.cancelButton, role: .safe)
        case .restoreFromBackup: return AlertCardButton(title: CatalogText.restoreFromBackup, role: .normal)
        case .startNewLibrary: return AlertCardButton(title: CatalogText.startNewLibrary, role: .normal)
        case .notNow: return AlertCardButton(title: CatalogText.notNow, role: .safe)
        case .restore: return AlertCardButton(title: CatalogText.restoreButton, role: .normal)
        case .confirmNewLibrary: return AlertCardButton(title: CatalogText.startNewLibrary, role: .normal)
        }
    }
}

/// A464 (par. 2.1 a) — la conferma «Restore this backup?» col backup gia' letto: i numeri del manifesto. Il manifesto lo
/// tiene il negozio (`LibraryRestoreSession`), sotto lo stesso identificativo.
/// A474 (28/12/2026; mandato A474, par. 2.4; 170 A e 172 A; CD019 §5, CD020 §5) — porta anche quale
/// backup e': il nome, se c'e', e il momento. Il messaggio e' di righe: il nome, il giorno e l'ora, il testo di prima.
struct LibraryRestorePrompt: Equatable, Sendable {
    let id: UUID
    /// Il nome come va a schermo (`BackupName.shown`); nil: la riga non c'e'.
    let name: String?
    let moment: BackupMoment
    let songs: Int
    let shows: Int

    var message: String {
        lines(moment: moment.text).joined(separator: "\n")
    }

    /// Per la voce: le stesse righe, col giorno e l'ora detti per intero.
    var spokenMessage: String {
        lines(moment: moment.spoken).joined(separator: ", ")
    }

    private func lines(moment: String) -> [String] {
        [name, moment, CatalogText.restoreConfirmMessage(songs: songs, shows: shows)].compactMap { $0 }
    }
}

extension LibraryRestorePrompt {
    /// Dal manifesto letto: `phoneTimeZone` e' il fuso di questo telefono, per i backup che non dicono il loro.
    init(id: UUID, manifest: BackupManifest, phoneTimeZone: TimeZone) {
        self.init(id: id, name: BackupName.shown(manifest.backupName),
                  moment: BackupMoment.written(in: manifest, phoneTimeZone: phoneTimeZone),
                  songs: manifest.songs.count, shows: manifest.setlists.count)
    }
}

/// Un avviso in fila, col suo identificativo: il presentatore lega la presentazione a lui.
/// A456 (par. 2.1, 2.2): la conferma di una cancellazione porta con se' il bersaglio, il titolo e il messaggio
/// (`deletion`); per tutti gli altri avvisi `deletion` e' nil e la scheda e' quella del tipo, come prima.
struct CatalogAlertItem: Identifiable, Equatable {
    let id: UUID
    let kind: CatalogAlertKind
    var deletion: CatalogDeletionPrompt? = nil
    /// A464 (par. 2.1 a): la conferma del ripristino porta i numeri del backup; da A474 anche il nome e il momento.
    var restore: LibraryRestorePrompt? = nil

    var title: String { card.title }
    var message: String { card.message ?? "" }
    var card: AlertCardContent {
        if let restore {
            return AlertCardContent(icon: kind.icon, title: kind.title,
                                    message: restore.message,
                                    buttons: kind.actions.map(\.button),
                                    spokenMessage: restore.spokenMessage)
        }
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

    /// A462 (mandato A462, par. 2.4) — 6.6 all'avvio: un avviso solo, con tre varianti, cosi' non ne arrivano due di
    /// fila (CD006 _3, 6.6); nil se niente e' tornato di fabbrica.
    static func forStartupReset(settings: Bool, pedal: Bool) -> CatalogAlertKind? {
        switch (settings, pedal) {
        case (true, true): return .settingsAndPedalReset
        case (true, false): return .settingsReset
        case (false, true): return .pedalReset
        case (false, false): return nil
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
    /// A462 (mandato A462, par. 2.6) — l'avviso che non sta in fila (B1, B2, 6.3): a schermo subito, anche col foglio
    /// dell'import aperto, in Q-Live e con un tentativo in corso. nil = nessuno.
    @Published private(set) var immediate: CatalogAlertItem?
    /// A464 SEGUITO 2 (seguito 2, 2.2) — le schede «subito» coperte da una arrivata dopo, coi loro dati (la conferma del
    /// ripristino col suo backup): l'ultima torna a schermo dopo il tasto di quella che la copre. Vuota se nessuna.
    private(set) var coveredImmediates: [CatalogAlertItem] = []
    /// A462 — l'avviso della fila che era a schermo quando e' arrivato quello fuori fila: resta «a schermo» per le
    /// regole della fila (non esce come un avviso non visto) e torna dopo «OK» (nota 9 del verificatore di A462).
    private var coveredID: UUID?

    /// L'avviso della fila che e' a schermo, anche se in questo momento e' coperto dalla scheda fuori fila.
    private var onScreenQueueID: UUID? {
        immediate == nil ? visible?.id : coveredID
    }

    /// A462 (mandato A462, par. 2.4) — chi e' tornato di fabbrica in questo avvio: la fila lo prende alla fine del
    /// caricamento. L'app passa quello di tutti (`.shared`); il banco il suo.
    private let startupResets: StartupResetNotice

    init(startupResets: StartupResetNotice = .shared) {
        self.startupResets = startupResets
    }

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
        // A462: B1, B2 e 6.3 non entrano nella fila: vanno a schermo da `showImmediately`.
        guard !kind.isImmediate else { return }
        if items.last?.kind == kind { return }
        items.append(CatalogAlertItem(id: UUID(), kind: kind))
        refresh()
    }

    /// A462 (mandato A462, par. 2.6; decisione del referee del 13/12) — B1, B2 e 6.3: a schermo subito. Non aspettano la
    /// fila e non tolgono niente dalla fila: un avviso della fila gia' a schermo torna dopo «OK». Uno uguale a quello gia'
    /// a schermo non si rimette; uno diverso prende il suo posto (la risposta vale per l'ultimo gesto). Un tipo che non
    /// e' fra i tre non fa niente.
    /// ⚠️ CORRETTO A464 seguito 2 (16/12/2026; seguito 2, 2.2; risposta al fermo, 1.2): da A464 sono «subito» anche le
    /// conferme e gli esiti delle due strade di L1 (`isImmediate`), e «un tipo che non e' fra i tre non fa niente» non e'
    /// piu' vero. La regola di oggi (`putImmediate`): B1, B2 e 6.3 fra loro come qui sopra; ogni altra scheda «subito»
    /// esce solo col tocco di un suo tasto: se ne arriva un'altra, la nuova la copre e quella di prima torna dopo, coi suoi
    /// dati; anche B1, B2 e 6.3 coperti da un esito tornano dopo il suo «OK». L'avviso della fila coperto torna dopo, come
    /// prima. Prima di questa correzione la scheda nuova prendeva il posto di qualunque scheda «subito» a schermo, e una
    /// conferma aperta («Restore this backup?») spariva col ripristino in sospeso.
    /// A472 (22/12/2026; mandato A472, par. 2.7) — la scheda dell'editor aperto (`fileEditorOpen`) segue la regola di B1: in
    /// questa classe, dove si legge «B1, B2 e 6.3», c'e' anche lei.
    func showImmediately(_ kind: CatalogAlertKind) {
        guard kind.isImmediate else { return }
        if immediate?.kind == kind { return }
        putImmediate(CatalogAlertItem(id: UUID(), kind: kind))
    }

    /// A464 (par. 2.1 a) — la conferma «Restore this backup?», a schermo subito come B1, B2 e 6.3.
    /// A464 SEGUITO 2 (seguito 2, 2.2): con la regola di `putImmediate`.
    func showRestoreConfirm(_ prompt: LibraryRestorePrompt) {
        putImmediate(CatalogAlertItem(id: UUID(), kind: .restoreConfirm, restore: prompt))
    }

    /// A464 SEGUITO 2 (seguito 2, 2.2) — dove una scheda «subito» va a schermo. Senza scheda «subito»: l'avviso della fila
    /// a schermo resta coperto (`coveredID`) e torna dopo. Con una scheda del file da fuori a schermo e una del file da
    /// fuori in arrivo: prende il posto (quella uguale non arriva qui, `showImmediately`). In ogni altro caso la scheda a
    /// schermo va nella pila delle coperte, coi suoi dati, e torna quando quella nuova esce col suo tasto (`confirm`).
    private func putImmediate(_ item: CatalogAlertItem) {
        if let current = immediate {
            if !(current.kind.isFileNotice && item.kind.isFileNotice) {
                coveredImmediates.append(current)
            }
        } else {
            coveredID = visible?.id
        }
        immediate = item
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
        // A462: «OK» sull'avviso fuori fila lo toglie; la fila resta com'era.
        // A464 SEGUITO 2 (seguito 2, 2.2): al suo posto torna l'ultima scheda «subito» coperta, se c'e'.
        // ⚠️ CORRETTO A464 seguito 2 — prima: «if immediate?.id == id { immediate = nil }».
        if immediate?.id == id { immediate = coveredImmediates.popLast() }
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
    /// A462 (mandato A462, par. 2.6): l'avviso fuori fila (B1, B2, 6.3) viene prima di tutto, anche col foglio aperto e in
    /// Q-Live; quando esce («OK»), valgono di nuovo le regole di prima, e un avviso della fila torna a schermo come un
    /// avviso nuovo.
    private func refresh() {
        let next: CatalogAlertItem?
        if let immediate {
            next = immediate
        } else if isImportSheetOpen || isInQLive {
            next = nil
            coveredID = nil
        } else if let shownID = coveredID ?? visible?.id, let shown = items.first(where: { $0.id == shownID }) {
            // A462: senza scheda fuori fila e' la regola di prima (l'avviso gia' a schermo e ancora in fila resta); dopo
            // «OK» sulla scheda fuori fila, l'avviso che era a schermo sotto di lei torna, anche con un tentativo in corso.
            next = shown
            coveredID = nil
        } else {
            next = isLoadBusy ? nil : items.first
            coveredID = nil
        }
        if next != visible { visible = next }
    }

    /// La fine di un caricamento o di un nuovo tentativo.
    /// A462 (mandato A462, par. 2.4; CD006 _3, 139): dopo L1 o L2, 6.6, se in questo avvio impostazioni o pedale sono
    /// tornati di fabbrica. Il ricordo si prende una volta sola (`StartupResetNotice.takeReset`): l'avviso arriva una
    /// volta. L'ordine: L1 oppure L2, poi 6.6, uno alla volta.
    func receiveLoad(mode: CatalogWriteMode, isRetry: Bool) {
        defer { refresh() }
        receiveLoadMode(mode, isRetry: isRetry)
        let reset = startupResets.takeReset()
        if let kind = CatalogAlertChoice.forStartupReset(settings: reset.settings, pedal: reset.pedal) {
            enqueue(kind)
        }
    }

    /// L1 e L2 alla fine di un caricamento o di un nuovo tentativo (il corpo di `receiveLoad` di prima di A462).
    private func receiveLoadMode(_ mode: CatalogWriteMode, isRetry: Bool) {
        guard isRetry else {
            if let kind = CatalogAlertChoice.forLoad(mode: mode) { enqueue(kind) }
            return
        }
        switch mode {
        case .niente:
            return   // un tentativo che resta in niente non mette un altro L1
        case .tutto:
            // A464 (mandato A464, par. 2.5): escono L1 e R1 che non sono a schermo; quello a schermo resta fino al suo
            // tasto, come per S1.
            // ⚠️ CORRETTO A464 — prima: «items.removeAll { $0.kind == .l1 }», anche l'L1 a schermo, e gli R1 restavano.
            removeNotOnScreen([.l1, .r1])
        case .senzaBasi:
            items.removeAll { $0.kind == .l1 }
            enqueue(.l2)
        }
    }

    /// A464 (mandato A464, par. 2.1, 2.5) — un ripristino o una libreria nuova riusciti: la scrittura e' tornata «tutto».
    /// Escono dalla fila L1 e R1 che non sono a schermo; quello a schermo resta fino al suo tasto.
    func receiveLibraryBack() {
        defer { refresh() }
        removeNotOnScreen([.l1, .r1])
    }

    /// A464 (par. 2.5) — backtracks.json riletto con «senza-basi»: la scrittura e' tornata «tutto». L2 esce dalla fila se
    /// non e' a schermo.
    func receiveBacktracksBack() {
        defer { refresh() }
        removeNotOnScreen([.l2])
    }

    private func removeNotOnScreen(_ kinds: Set<CatalogAlertKind>) {
        let shownID = onScreenQueueID
        items.removeAll { kinds.contains($0.kind) && $0.id != shownID }
    }

    /// A448 (par. 2.4) — il ritorno ai dati veri: i 4.2 che non sono a schermo escono dalla fila; con la scrittura
    /// niente L1 va in fila, salvo uno gia' in fila. Con senza-basi niente di nuovo (L2 nasce solo all'avvio).
    func receiveReturnToRealData(mode: CatalogWriteMode) {
        defer { refresh() }
        let shownID = onScreenQueueID
        items.removeAll { $0.kind == .testData && $0.id != shownID }
        if mode == .niente && !items.contains(where: { $0.kind == .l1 }) {
            items.append(CatalogAlertItem(id: UUID(), kind: .l1))
        }
    }

    /// Una risposta del cancello.
    func receive(_ response: CatalogGateResponse, origin: CatalogChangeOrigin) {
        defer { refresh() }
        if response == .salvato {
            let shownID = onScreenQueueID
            items.removeAll { $0.kind == .s1 && $0.id != shownID }
        }
        if let kind = CatalogAlertChoice.forGate(response, origin: origin) {
            enqueue(kind)
        }
    }
}
