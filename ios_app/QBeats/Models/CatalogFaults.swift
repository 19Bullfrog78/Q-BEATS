#if DEBUG
import Foundation

// === A464 · FASE 1, MANDATO 6, PARTE B (15/12/2026) — I DUE GUASTI A COMANDO DEL BANCO (solo DEBUG) ===
// Mandato A464, par. 2.9: «Guasto: il prossimo salvataggio fallisce» (per S1, vale per il prossimo salvataggio, senza
// riaprire l'app) e «Guasto: alla prossima apertura la lettura di backtracks.json fallisce» (l'esito di una lettura
// annullata: L2, poi il par. 2.5). Ognuno vale una volta sola e poi si spegne da se'. Stanno nel CatalogDiskIO del
// negozio (Store/QBeatsStore.swift) solo nelle build DEBUG: nelle build senza DEBUG questo file non c'e'.
// Il primo vive in memoria (non deve sopravvivere a una riapertura); il secondo in UserDefaults, perche' deve arrivare
// alla prossima apertura. Le funzioni girano anche fuori dal filo principale (la lettura e la scrittura del catalogo
// stanno in Task.detached): lo stato in memoria e' sotto un lucchetto.
// A464 SEGUITO 2 (16/12/2026; seguito 2, 2.3 e 2.4; risposta al fermo, 1.1) — tre guasti in piu', in memoria, ognuno
// valido una volta: l'import del ripristino rifiutato dopo la messa da parte; la base della prima canzone che ne ha una
// che risulta assente; la copia della prossima base che fallisce (l'export del backup, QBeatsBackupManager.swift).

final class CatalogFaults: @unchecked Sendable {
    static let shared = CatalogFaults()

    /// La chiave del guasto della lettura di backtracks.json alla prossima apertura.
    static let backtracksReadKey = "com.bullfrog.qbeats.prova-a464.guasto-lettura-backtracks"

    private let lock = NSLock()
    private var saveArmed = false
    private var restoreImportArmed = false
    private var missingBaseArmed = false
    private var baseCopyArmed = false
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: Il salvataggio

    var isSaveFaultArmed: Bool {
        lock.lock(); defer { lock.unlock() }
        return saveArmed
    }

    func armSaveFault() {
        lock.lock(); defer { lock.unlock() }
        saveArmed = true
    }

    /// Vero una volta sola: il guasto si spegne nel momento in cui scatta.
    func takeSaveFault() -> Bool {
        lock.lock(); defer { lock.unlock() }
        let armed = saveArmed
        saveArmed = false
        return armed
    }

    // MARK: La lettura di backtracks.json alla prossima apertura

    var isBacktracksReadFaultArmed: Bool {
        defaults.bool(forKey: Self.backtracksReadKey)
    }

    func armBacktracksReadFault() {
        defaults.set(true, forKey: Self.backtracksReadKey)
    }

    /// Vero una volta sola: il guasto si spegne nel momento in cui scatta.
    func takeBacktracksReadFault() -> Bool {
        lock.lock(); defer { lock.unlock() }
        guard defaults.bool(forKey: Self.backtracksReadKey) else { return false }
        defaults.removeObject(forKey: Self.backtracksReadKey)
        return true
    }

    // MARK: A464 SEGUITO 2 — l'import del ripristino rifiutato dopo la messa da parte (seguito 2, 2.3; risposta al
    // fermo, 1.1). Scatta al rifiuto 2 di QBeatsBackupManager.importSelected: dopo la copia dei temporanei delle basi,
    // prima del passo unico; solo in un ripristino. Vale una volta e si spegne da se'. In memoria.

    /// L'errore del guasto: solo la sua riga di registro lo legge.
    static var restoreImportRefusedError: NSError {
        NSError(domain: "QBeats.CatalogFaults", code: 1,
                userInfo: [NSLocalizedDescriptionKey: "guasto a comando: l'import del ripristino e' rifiutato dopo la messa da parte"])
    }

    var isRestoreImportFaultArmed: Bool {
        lock.lock(); defer { lock.unlock() }
        return restoreImportArmed
    }

    func armRestoreImportFault() {
        lock.lock(); defer { lock.unlock() }
        restoreImportArmed = true
    }

    /// Vero una volta sola: il guasto si spegne nel momento in cui scatta.
    func takeRestoreImportFault() -> Bool {
        lock.lock(); defer { lock.unlock() }
        let armed = restoreImportArmed
        restoreImportArmed = false
        return armed
    }

    // MARK: A464 SEGUITO 2 — le basi che restano fuori dal backup (seguito 2, 2.4). Uno per volta: armarne uno spegne
    // l'altro. Nessuno dei due tocca un file vero. In memoria.

    /// «La base della prima canzone che ne ha una risulta assente», prima e durante l'export: resta armato finche' non
    /// scatta nell'export (la riga prima di «Export» lo legge senza spegnerlo), poi si spegne da se'.
    var isMissingBaseFaultArmed: Bool {
        lock.lock(); defer { lock.unlock() }
        return missingBaseArmed
    }

    func armMissingBaseFault() {
        lock.lock(); defer { lock.unlock() }
        missingBaseArmed = true
        baseCopyArmed = false
    }

    /// Vero una volta sola, nell'export: il guasto si spegne nel momento in cui scatta.
    func takeMissingBaseFault() -> Bool {
        lock.lock(); defer { lock.unlock() }
        let armed = missingBaseArmed
        missingBaseArmed = false
        return armed
    }

    /// «La copia della prossima base fallisce», nell'export.
    var isBaseCopyFaultArmed: Bool {
        lock.lock(); defer { lock.unlock() }
        return baseCopyArmed
    }

    func armBaseCopyFault() {
        lock.lock(); defer { lock.unlock() }
        baseCopyArmed = true
        missingBaseArmed = false
    }

    /// Vero una volta sola: il guasto si spegne nel momento in cui scatta.
    func takeBaseCopyFault() -> Bool {
        lock.lock(); defer { lock.unlock() }
        let armed = baseCopyArmed
        baseCopyArmed = false
        return armed
    }

    /// L'errore della copia che fallisce a comando: solo la riga di registro lo legge.
    static var baseCopyError: NSError {
        NSError(domain: "QBeats.CatalogFaults", code: 2,
                userInfo: [NSLocalizedDescriptionKey: "guasto a comando: la copia della base fallisce"])
    }

    /// Lo stato a schermo: quale guasto e' armato.
    var statusText: String {
        var armed: [String] = []
        if isSaveFaultArmed { armed.append("il prossimo salvataggio fallisce") }
        if isBacktracksReadFaultArmed { armed.append("alla prossima apertura la lettura di backtracks.json fallisce") }
        if isRestoreImportFaultArmed { armed.append("il prossimo import del ripristino viene rifiutato") }
        if isMissingBaseFaultArmed { armed.append("la base della prima canzone che ne ha una risulta assente") }
        if isBaseCopyFaultArmed { armed.append("la copia della prossima base fallisce") }
        return "guasto armato: " + (armed.isEmpty ? "nessuno" : armed.joined(separator: "; "))
    }
}
#endif
