import Foundation
import os

struct MIDILearnStore {
    private static let udKey = SavedStateRecovery.pedalKey

    var table: [MIDIAction: MIDILearnMapping] = [:]

    /// A462 (13/12/2026; mandato A462, par. 2.4; BUGS, `TD-impostazioni-e-mappa-midi-di-fabbrica-in-silenzio`) — la mappa
    /// si legge voce per voce: una voce illeggibile si salta e le altre restano. Una mappa che c'e' e non si legge affatto
    /// non torna piu' vuota in silenzio: i suoi byte si mettono da parte sotto un'altra chiave, con la data, prima di
    /// qualunque scrittura, e l'app lo dice all'avvio con l'avviso 6.6 (`SavedStateRecovery.loadPedalMap`, Models). Le
    /// righe di registro le scrive QBeatsApp all'avvio (`StartupResetNotice.takeLogLines`).
    static func load() -> MIDILearnStore {
        var store = MIDILearnStore()
        store.table = SavedStateRecovery.loadPedalMap(from: UserDefaults.standard, at: Date(), notice: .shared)
        return store
    }

    func save() {
        let encoded = Dictionary(uniqueKeysWithValues: table.map { ($0.key.rawValue, $0.value) })
        guard let data = try? JSONEncoder().encode(encoded) else { return }
        UserDefaults.standard.set(data, forKey: Self.udKey)
        os_log("[Q-BEATS][MIDI LEARN] Mapping salvato — %d azioni mappate",
               log: .default, type: .default, table.count)
    }

    mutating func setMapping(_ mapping: MIDILearnMapping, for action: MIDIAction) {
        table[action] = mapping
        save()
    }

    mutating func removeMapping(for action: MIDIAction) {
        table.removeValue(forKey: action)
        save()
    }

    func mapping(for action: MIDIAction) -> MIDILearnMapping? {
        table[action]
    }

    func action(for type: MIDIEventType, channel: UInt8, number: UInt8) -> MIDIAction? {
        for (action, mapping) in table {
            guard mapping.type == type && mapping.number == number else { continue }
            if mapping.channel == 0 || mapping.channel == channel { return action }
        }
        return nil
    }
}
