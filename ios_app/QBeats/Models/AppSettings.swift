import Foundation

// A360 (16/09/2026) — `enum LinkMode` è TRASLOCATO in `Models/LinkMode.swift`, tale e
// quale: lo legge la regola del Follower (`FollowerDecision`, Models/) e il banco
// `QBeatsTests` compila solo `QBeats/Models`. Qui non cambia niente: stesso modulo.
// A411 · SOLO-INERTE (18/10/2026) — anche questo file è TRASLOCATO in `Models/` (prima era
// `QBeats/AppSettings.swift`), per la stessa ragione: il banco deve leggere i salvataggi.
// IL RUOLO NON SI SALVA PIÙ. A ogni apertura l'app è in Solo (LIBRO, riga 2026-07-01: «parte
// SEMPRE Standalone, ruolo scelto a mano a ogni avvio, nessuno stato memorizzato»; mandato
// SOLO-INERTE §2.1). `linkMode` resta un campo — lo scrive il menu Mode, lo legge `applySettings` —
// ma esce dalle chiavi del salvataggio (`CodingKeys` qui sotto): non si scrive, e da un salvataggio
// di prima, che lo porta, non si legge (la chiave in più si ignora). Volumi e resto come prima.

struct AppSettings: Codable {
    var accentVolume: Double = 1.0   // [0.0, 1.0] — downbeat
    var beatVolume:   Double = 0.8   // [0.0, 1.0] — beat normale
    var subdivVolume: Double = 0.4   // [0.0, 1.0] — suddivisione
    var clickMuted:   Bool   = false // mute hard — i 3 gain interni restano invariati
    var ch1Volume:    Float  = 1.0
    var ch2Volume:    Float  = 1.0
    var ch3Volume:    Float  = 0.0
    var ch4Volume:    Float  = 0.0
    var showDNDReminder: Bool = true
    var linkMode:     LinkMode = .standalone

    // A411 — le chiavi del salvataggio: tutti i campi tranne `linkMode`.
    private enum CodingKeys: String, CodingKey {
        case accentVolume, beatVolume, subdivVolume, clickMuted
        case ch1Volume, ch2Volume, ch3Volume, ch4Volume
        case showDNDReminder
    }
}

// A462 (13/12/2026; mandato A462, par. 2.4; referto A460, ticket 5 e N4) — LA LETTURA TOLLERA I CAMPI CHE MANCANO.
// Prima il decoder era quello che Swift scrive da solo, e le nove chiavi erano tutte obbligatorie: un salvataggio senza
// una chiave (per esempio fatto prima che il campo esistesse) non si leggeva affatto, e tutte le impostazioni tornavano
// di fabbrica. Ora un campo che manca (o che vale null) prende il valore di fabbrica e gli altri si leggono; una chiave in
// piu' si ignora, come prima. Un campo col tipo sbagliato fa ancora fallire la lettura: e' il salvataggio «che non si
// legge affatto», che si mette da parte (Models/SavedStateRecovery.swift). La scrittura resta quella che Swift scrive
// da solo. Il decoder sta in un'estensione: cosi' `AppSettings()` e l'inizializzatore dei campi restano.
extension AppSettings {
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if let v = try c.decodeIfPresent(Double.self, forKey: .accentVolume) { accentVolume = v }
        if let v = try c.decodeIfPresent(Double.self, forKey: .beatVolume) { beatVolume = v }
        if let v = try c.decodeIfPresent(Double.self, forKey: .subdivVolume) { subdivVolume = v }
        if let v = try c.decodeIfPresent(Bool.self, forKey: .clickMuted) { clickMuted = v }
        if let v = try c.decodeIfPresent(Float.self, forKey: .ch1Volume) { ch1Volume = v }
        if let v = try c.decodeIfPresent(Float.self, forKey: .ch2Volume) { ch2Volume = v }
        if let v = try c.decodeIfPresent(Float.self, forKey: .ch3Volume) { ch3Volume = v }
        if let v = try c.decodeIfPresent(Float.self, forKey: .ch4Volume) { ch4Volume = v }
        if let v = try c.decodeIfPresent(Bool.self, forKey: .showDNDReminder) { showDNDReminder = v }
    }
}

extension AppSettings {
    private static let udKey = SavedStateRecovery.settingsKey

    /// A411 — il ruolo scritto in un salvataggio di prima (fino ad A410 il ruolo si salvava), letto solo
    /// per la riga di registro all'avvio. `nil` = nessun ruolo nel salvataggio, o salvataggio illeggibile.
    static func savedRole(in data: Data) -> String? {
        struct SavedRole: Decodable { let linkMode: String? }
        return (try? JSONDecoder().decode(SavedRole.self, from: data))?.linkMode
    }

    /// A411 — come `savedRole(in:)`, dal salvataggio dell'app; `nil` anche se non c'è un salvataggio.
    static func savedRoleInDefaults() -> String? {
        guard let data = UserDefaults.standard.data(forKey: udKey) else { return nil }
        return savedRole(in: data)
    }

    /// A462 (mandato A462, par. 2.4) — un salvataggio che c'e' e non si legge non torna piu' di fabbrica in silenzio: i
    /// suoi byte si mettono da parte sotto un'altra chiave, con la data, prima di qualunque scrittura
    /// (`SavedStateRecovery.loadSettings`), e l'app lo dice all'avvio con l'avviso 6.6 (`StartupResetNotice`, poi la fila
    /// degli avvisi). Se la chiave non c'e' (la prima apertura), di fabbrica, senza avviso, come prima.
    static func load() -> AppSettings {
        SavedStateRecovery.loadSettings(from: UserDefaults.standard, at: Date(), notice: .shared)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.udKey)
    }

    mutating func updateChannelVolumes(ch1: Float, ch2: Float, ch3: Float, ch4: Float) {
        ch1Volume = ch1
        ch2Volume = ch2
        ch3Volume = ch3
        ch4Volume = ch4
        save()
    }
}
