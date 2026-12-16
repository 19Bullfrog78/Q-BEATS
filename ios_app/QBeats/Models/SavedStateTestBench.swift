import Foundation

// MARK: - A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026) — IL BANCO DI PROVA DI 6.6 (mandato A462, par. 2.9 b)
//
// Lo strumento del collaudo di 6.6, per la pagina del Debug (DebugView.swift, solo nelle build DEBUG): mette da parte le
// impostazioni e la mappa del pedale vere sotto chiavi di prova, rompe una o l'altra, e le rimette dalla copia. Qui sta
// la logica, per il banco; i tasti e la conferma stanno in DebugView. Nel modo del banco di A443
// (Models/CatalogTestBench.swift): lo stato a schermo, e i tasti accesi solo quando hanno senso.
//
// Come si usa: «Metti da parte» → «Rompi le impostazioni» (o la mappa) → chiudere Q-BEATS dal multitasking senza
// toccare altro (un cambio di volume riscriverebbe le impostazioni rotte) → riaprire: atteso 6.6 → «Rimetti».

enum SavedStateBenchAction: Equatable, Sendable {
    case refresh
    case setAside
    case breakSettings
    case breakPedal
    case restore
    /// A464 (mandato A464, par. 2.9): un salvataggio delle impostazioni che si legge, con beatVolume 3.0 (par. 2.10).
    case outOfRangeSettings
}

/// Lo stato a schermo.
struct SavedStateBenchSnapshot: Equatable, Sendable {
    /// I byte delle impostazioni salvate; nil se la chiave non c'e'.
    let settingsBytes: Int?
    let settingsReadable: Bool
    /// I byte della mappa del pedale salvata; nil se la chiave non c'e'.
    let pedalBytes: Int?
    let pedalReadable: Bool
    /// La copia di prova c'e'.
    let copyPresent: Bool
}

struct SavedStateBenchOutcome: Equatable, Sendable {
    let done: Bool
    let text: String
}

enum SavedStateTestBench {

    /// Le chiavi di prova: il segno che la copia c'e', e le due copie (una copia assente = la chiave vera non c'era).
    static let copyMarkerKey = "com.bullfrog.qbeats.prova-a462.copia"
    static let settingsCopyKey = "com.bullfrog.qbeats.prova-a462.appSettings"
    static let pedalCopyKey = "com.bullfrog.qbeats.prova-a462.midiMapping"

    /// I byte di un salvataggio rotto: non e' JSON.
    static let brokenBytes = Data("{ rotto".utf8)

    static func snapshot(_ store: SavedStateStore) -> SavedStateBenchSnapshot {
        let settings = store.savedData(forKey: SavedStateRecovery.settingsKey)
        let pedal = store.savedData(forKey: SavedStateRecovery.pedalKey)
        var settingsReadable = true
        if case .unreadable = SavedStateRecovery.readSettings(settings) { settingsReadable = false }
        var pedalReadable = true
        if case .unreadable = SavedStateRecovery.readPedalMap(pedal) { pedalReadable = false }
        return SavedStateBenchSnapshot(settingsBytes: settings?.count, settingsReadable: settingsReadable,
                                       pedalBytes: pedal?.count, pedalReadable: pedalReadable,
                                       copyPresent: store.savedData(forKey: copyMarkerKey) != nil)
    }

    static func statusText(_ snapshot: SavedStateBenchSnapshot) -> String {
        func line(_ name: String, _ bytes: Int?, _ readable: Bool) -> String {
            guard let bytes else { return "\(name): nessun salvataggio" }
            return "\(name): \(bytes) byte, si legge: \(readable ? "si" : "NO")"
        }
        return [
            line("impostazioni", snapshot.settingsBytes, snapshot.settingsReadable),
            line("mappa del pedale", snapshot.pedalBytes, snapshot.pedalReadable),
            "copia di prova: \(snapshot.copyPresent ? "c'e'" : "nessuna copia")",
        ].joined(separator: "\n")
    }

    /// Quando un tasto e' acceso: «Metti da parte» solo senza copia; «Rompi» e «Rimetti» solo con la copia.
    static func isEnabled(_ action: SavedStateBenchAction, _ snapshot: SavedStateBenchSnapshot) -> Bool {
        switch action {
        case .refresh: return true
        case .setAside: return !snapshot.copyPresent
        case .breakSettings, .breakPedal, .restore, .outOfRangeSettings: return snapshot.copyPresent
        }
    }

    /// I tasti che chiedono la conferma: quelli che rompono e quello che rimette.
    static func needsConfirmation(_ action: SavedStateBenchAction) -> Bool {
        switch action {
        case .refresh, .setAside: return false
        case .breakSettings, .breakPedal, .restore, .outOfRangeSettings: return true
        }
    }

    /// Il nome dell'azione, come sul suo tasto.
    static func name(_ action: SavedStateBenchAction) -> String {
        switch action {
        case .refresh: return "Aggiorna stato"
        case .setAside: return "Metti da parte impostazioni e pedale"
        case .breakSettings: return "Rompi le impostazioni"
        case .breakPedal: return "Rompi la mappa del pedale"
        case .restore: return "Rimetti impostazioni e pedale"
        case .outOfRangeSettings: return "Impostazioni fuori misura"
        }
    }

    /// La riga della conferma su che cosa fa l'azione.
    static func what(_ action: SavedStateBenchAction) -> String {
        switch action {
        case .refresh: return "Rilegge lo stato dei salvataggi."
        case .setAside: return "Copia impostazioni e mappa del pedale sotto le chiavi di prova."
        case .breakSettings: return "Le impostazioni salvate diventano byte che non si leggono. Poi chiudi Q-BEATS dal multitasking e riaprila, senza toccare altro."
        case .breakPedal: return "La mappa del pedale salvata diventa byte che non si leggono. Poi chiudi Q-BEATS dal multitasking e riaprila, senza toccare altro."
        case .restore: return "Rimette impostazioni e mappa del pedale dalla copia, e toglie la copia."
        case .outOfRangeSettings: return "Le impostazioni salvate diventano un salvataggio che si legge ma con beatVolume 3.0, fuori da 0…1. Poi chiudi Q-BEATS dal multitasking e riaprila, senza toccare altro."
        }
    }

    /// La sigla dell'azione nella riga di registro.
    static func code(_ action: SavedStateBenchAction) -> String {
        switch action {
        case .refresh: return "aggiorna"
        case .setAside: return "metti-da-parte"
        case .breakSettings: return "rompi-impostazioni"
        case .breakPedal: return "rompi-pedale"
        case .restore: return "rimetti"
        case .outOfRangeSettings: return "impostazioni-fuori-misura"
        }
    }

    static func perform(_ action: SavedStateBenchAction, in store: SavedStateStore) -> SavedStateBenchOutcome {
        let before = snapshot(store)
        guard isEnabled(action, before) else {
            return SavedStateBenchOutcome(done: false, text: "Non fatto: \(name(action)) adesso non si puo'.")
        }
        switch action {
        case .refresh:
            return SavedStateBenchOutcome(done: true, text: "Stato riletto.")
        case .setAside:
            copy(from: SavedStateRecovery.settingsKey, to: settingsCopyKey, in: store)
            copy(from: SavedStateRecovery.pedalKey, to: pedalCopyKey, in: store)
            store.setSavedData(Data("1".utf8), forKey: copyMarkerKey)
            return SavedStateBenchOutcome(done: true, text: "Copia fatta: impostazioni e mappa del pedale sono da parte.")
        case .breakSettings:
            store.setSavedData(brokenBytes, forKey: SavedStateRecovery.settingsKey)
            return SavedStateBenchOutcome(
                done: true,
                text: "Impostazioni rotte. Ora chiudi Q-BEATS dal multitasking e riaprila: atteso «Settings reset».")
        case .breakPedal:
            store.setSavedData(brokenBytes, forKey: SavedStateRecovery.pedalKey)
            return SavedStateBenchOutcome(
                done: true,
                text: "Mappa del pedale rotta. Ora chiudi Q-BEATS dal multitasking e riaprila: atteso «Pedal reset».")
        case .restore:
            copy(from: settingsCopyKey, to: SavedStateRecovery.settingsKey, in: store)
            copy(from: pedalCopyKey, to: SavedStateRecovery.pedalKey, in: store)
            store.removeSavedData(forKey: settingsCopyKey)
            store.removeSavedData(forKey: pedalCopyKey)
            store.removeSavedData(forKey: copyMarkerKey)
            return SavedStateBenchOutcome(done: true, text: "Impostazioni e mappa del pedale rimesse dalla copia.")
        case .outOfRangeSettings:
            store.setSavedData(outOfRangeSettingsBytes(), forKey: SavedStateRecovery.settingsKey)
            return SavedStateBenchOutcome(
                done: true,
                text: "Impostazioni fuori misura (beatVolume 3.0). Ora chiudi Q-BEATS dal multitasking e riaprila: atteso «Settings reset».")
        }
    }

    /// A464 (par. 2.9) — i byte di un salvataggio che si legge, con beatVolume 3.0 e gli altri campi di fabbrica.
    static func outOfRangeSettingsBytes() -> Data {
        var settings = AppSettings()
        settings.beatVolume = 3.0
        return (try? JSONEncoder().encode(settings)) ?? Data()
    }

    /// A464 (mandato A464, par. 2.9, 2.11) — i byte messi da parte di impostazioni e pedale, in sola lettura: una riga per
    /// chiave, «<chiave> · <byte> B · <data>», in ordine di chiave. La data e' il pezzo dopo «.illeggibile.».
    static func asideLines(keys: [String], data: (String) -> Data?) -> [String] {
        let prefixes = [SavedStateRecovery.settingsKey, SavedStateRecovery.pedalKey]
            .map { $0 + SavedStateRecovery.asideMarker }
        return keys.filter { key in prefixes.contains { key.hasPrefix($0) } }.sorted().map { key in
            let stamp = key.components(separatedBy: SavedStateRecovery.asideMarker).last ?? "-"
            let bytes = data(key)?.count ?? 0
            return "\(key) · \(bytes) B · \(stamp)"
        }
    }

    /// Copia i byte di una chiave in un'altra; se la prima non c'e', toglie la seconda (l'assenza si copia come assenza).
    private static func copy(from source: String, to destination: String, in store: SavedStateStore) {
        if let data = store.savedData(forKey: source) {
            store.setSavedData(data, forKey: destination)
        } else {
            store.removeSavedData(forKey: destination)
        }
    }
}
