import Foundation

// MARK: - A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026) — IMPOSTAZIONI E MAPPA DEL PEDALE CHE NON SI LEGGONO
//
// Mandato A462, par. 2.4 (DECISIONI_MAURO_2026-12-12_SERA, par. 2, punto 4; BUGS,
// `TD-impostazioni-e-mappa-midi-di-fabbrica-in-silenzio`; referto A460, ticket 5 e N4).
//
// Le regole, qui per il banco (niente `os`, niente SwiftUI):
//   - la lettura tollera i campi che mancano: per le impostazioni lo fa il decoder di `AppSettings`
//     (Models/AppSettings.swift); per la mappa del pedale si legge voce per voce, una voce illeggibile si salta e le
//     altre restano;
//   - un salvataggio che c'e' e non si legge affatto (non JSON, tipo sbagliato) non si sovrascrive: i suoi byte si
//     mettono da parte sotto un'altra chiave, con la data, prima di qualunque scrittura; poi la chiave di partenza si
//     toglie (cosi' l'avviso arriva una volta sola) e valgono i valori di fabbrica;
//   - chi e' tornato di fabbrica lo ricorda `StartupResetNotice`: la fila degli avvisi lo prende alla fine del
//     caricamento e mette in fila 6.6, dopo L1 o L2 (Models/CatalogAlert.swift).
// Le righe di registro: questo file non scrive nel registro; le righe pronte le tiene `StartupResetNotice`, e le
// scrive chi ha `os` (QBeatsApp.swift, all'avvio).

/// Dove stanno i salvataggi: `UserDefaults` nell'app, un dizionario nel banco.
protocol SavedStateStore: AnyObject {
    func savedData(forKey key: String) -> Data?
    func setSavedData(_ data: Data, forKey key: String)
    func removeSavedData(forKey key: String)
}

extension UserDefaults: SavedStateStore {
    func savedData(forKey key: String) -> Data? { data(forKey: key) }
    func setSavedData(_ data: Data, forKey key: String) { set(data, forKey: key) }
    func removeSavedData(forKey key: String) { removeObject(forKey: key) }
}

/// L'esito della lettura di un salvataggio.
enum SavedStateRead<Value> {
    /// La chiave non c'e': la prima apertura, o un salvataggio gia' messo da parte.
    case absent
    case read(Value)
    /// La chiave c'e' e non si legge affatto: i suoi byte.
    case unreadable(Data)
}

/// La mappa del pedale letta voce per voce: le voci buone e i nomi delle voci saltate.
struct SavedPedalMap: Equatable {
    var table: [MIDIAction: MIDILearnMapping]
    var skipped: [String]
}

enum SavedStateRecovery {

    /// La chiave delle impostazioni (la stessa di `AppSettings.save()`).
    static let settingsKey = "com.bullfrog.qbeats.appSettings"
    /// La chiave della mappa del pedale (la stessa di `MIDILearnStore.save()`).
    static let pedalKey = "com.bullfrog.qbeats.midiMapping"
    /// Il pezzo di chiave dei byte messi da parte: `<chiave>.illeggibile.<data>`.
    static let asideMarker = ".illeggibile."

    // MARK: La lettura

    /// A464 (mandato A464, par. 2.10): un salvataggio che si decodifica ma ha un volume fuori dalla regola dei volumi
    /// (`ImportedSettingsRule.isValidVolume`: i sette volumi, finiti e fra 0 e 1) vale come un salvataggio che non si
    /// legge. L'app non scrive mai un volume fuori da 0…1, quindi un salvataggio cosi' non e' uno che l'app ha scritto.
    static func readSettings(_ data: Data?) -> SavedStateRead<AppSettings> {
        guard let data else { return .absent }
        guard let settings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return .unreadable(data)
        }
        if outOfRangeVolume(settings) != nil {
            return .unreadable(data)
        }
        return .read(settings)
    }

    /// A464 (par. 2.10) — il primo dei sette volumi fuori dalla regola, col suo valore; nil se sono tutti validi.
    static func outOfRangeVolume(_ settings: AppSettings) -> (field: String, value: Double)? {
        let volumes: [(field: String, value: Double)] = [
            (field: "accentVolume", value: settings.accentVolume),
            (field: "beatVolume", value: settings.beatVolume),
            (field: "subdivVolume", value: settings.subdivVolume),
            (field: "ch1Volume", value: Double(settings.ch1Volume)),
            (field: "ch2Volume", value: Double(settings.ch2Volume)),
            (field: "ch3Volume", value: Double(settings.ch3Volume)),
            (field: "ch4Volume", value: Double(settings.ch4Volume)),
        ]
        return volumes.first { !ImportedSettingsRule.isValidVolume($0.value) }
    }

    /// Una voce della mappa che puo' non leggersi: non fa fallire il resto.
    private struct LossyMapping: Decodable {
        let value: MIDILearnMapping?
        init(from decoder: Decoder) throws {
            value = try? MIDILearnMapping(from: decoder)
        }
    }

    /// La mappa del pedale: un oggetto JSON «azione → mappatura». Se non e' un oggetto, non si legge affatto. Una voce
    /// con un'azione che l'app non conosce, o con una mappatura che non si decodifica, si salta (i nomi in `skipped`,
    /// in ordine alfabetico).
    static func readPedalMap(_ data: Data?) -> SavedStateRead<SavedPedalMap> {
        guard let data else { return .absent }
        guard let decoded = try? JSONDecoder().decode([String: LossyMapping].self, from: data) else {
            return .unreadable(data)
        }
        var map = SavedPedalMap(table: [:], skipped: [])
        for key in decoded.keys.sorted() {
            if let action = MIDIAction(rawValue: key), let mapping = decoded[key]?.value {
                map.table[action] = mapping
            } else {
                map.skipped.append(key)
            }
        }
        return .read(map)
    }

    // MARK: Mettere da parte

    /// La data nella chiave dei byte messi da parte: «20261213-101500Z», ora di Greenwich.
    static func asideStamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyyMMdd-HHmmss'Z'"
        return formatter.string(from: date)
    }

    static func asideKey(for key: String, at date: Date) -> String {
        key + asideMarker + asideStamp(date)
    }

    /// Mette da parte i byte di un salvataggio che non si legge: li scrive sotto `<chiave>.illeggibile.<data>` (se
    /// quella chiave c'e' gia' con altri byte, con «-2», «-3», … in coda: niente gia' messo da parte si perde), li
    /// rilegge, e solo se sono uguali toglie la chiave di partenza. Rende la chiave nuova; nil se la rilettura non
    /// torna (allora la chiave di partenza resta com'e').
    @discardableResult
    static func setAside(_ data: Data, key: String, in store: SavedStateStore, at date: Date) -> String? {
        let base = asideKey(for: key, at: date)
        var aside = base
        var attempt = 1
        while let existing = store.savedData(forKey: aside), existing != data {
            attempt += 1
            aside = "\(base)-\(attempt)"
        }
        store.setSavedData(data, forKey: aside)
        guard store.savedData(forKey: aside) == data else { return nil }
        store.removeSavedData(forKey: key)
        return aside
    }

    // MARK: Il caricamento all'avvio

    /// Le impostazioni all'avvio: quelle salvate; se la chiave non c'e', di fabbrica; se c'e' e non si legge, i byte da
    /// parte, il ricordo per 6.6, e di fabbrica.
    static func loadSettings(from store: SavedStateStore, at date: Date, notice: StartupResetNotice) -> AppSettings {
        switch readSettings(store.savedData(forKey: settingsKey)) {
        case .absent:
            return AppSettings()
        case .read(let settings):
            return settings
        case .unreadable(let data):
            let aside = setAside(data, key: settingsKey, in: store, at: date)
            // A464 (par. 2.10): nel registro il campo e il valore del volume fuori misura.
            if let decoded = try? JSONDecoder().decode(AppSettings.self, from: data),
               let volume = outOfRangeVolume(decoded) {
                notice.noteSettingsReset(
                    line: "impostazioni fuori misura campo:\(volume.field) valore:\(volume.value) byte:\(data.count) messe-da-parte:\(aside ?? "non-riuscito") poi:valori-di-fabbrica")
            } else {
                notice.noteSettingsReset(
                    line: "impostazioni illeggibili byte:\(data.count) messe-da-parte:\(aside ?? "non-riuscito") poi:valori-di-fabbrica")
            }
            return AppSettings()
        }
    }

    /// La mappa del pedale all'avvio: come le impostazioni; in piu', le voci saltate vanno nel registro.
    static func loadPedalMap(from store: SavedStateStore, at date: Date,
                             notice: StartupResetNotice) -> [MIDIAction: MIDILearnMapping] {
        switch readPedalMap(store.savedData(forKey: pedalKey)) {
        case .absent:
            return [:]
        case .read(let map):
            if !map.skipped.isEmpty {
                notice.record(
                    line: "mappa del pedale: voci saltate:\(map.skipped.count) nomi:\(map.skipped.joined(separator: ",")) lette:\(map.table.count)")
            }
            return map.table
        case .unreadable(let data):
            let aside = setAside(data, key: pedalKey, in: store, at: date)
            notice.notePedalReset(
                line: "mappa del pedale illeggibile byte:\(data.count) messa-da-parte:\(aside ?? "non-riuscito") poi:mappa-vuota")
            return [:]
        }
    }
}

/// Chi e' tornato di fabbrica in questo avvio (per 6.6), e le righe di registro pronte. Lo scrivono le letture
/// all'avvio (sul filo principale, quando nasce il motore); lo leggono la fila degli avvisi e QBeatsApp. Un lucchetto lo
/// protegge: non dipende da quale filo lo tocca.
final class StartupResetNotice: @unchecked Sendable {
    static let shared = StartupResetNotice()

    private let lock = NSLock()
    private var settingsReset = false
    private var pedalReset = false
    private var lines: [String] = []

    init() {}

    func noteSettingsReset(line: String) {
        lock.lock(); defer { lock.unlock() }
        settingsReset = true
        lines.append(line)
    }

    func notePedalReset(line: String) {
        lock.lock(); defer { lock.unlock() }
        pedalReset = true
        lines.append(line)
    }

    /// Una riga di registro senza avviso (le voci saltate della mappa del pedale).
    func record(line: String) {
        lock.lock(); defer { lock.unlock() }
        lines.append(line)
    }

    /// Chi e' tornato di fabbrica, una volta sola: dopo questa chiamata il ricordo e' vuoto.
    func takeReset() -> (settings: Bool, pedal: Bool) {
        lock.lock(); defer { lock.unlock() }
        let taken = (settings: settingsReset, pedal: pedalReset)
        settingsReset = false
        pedalReset = false
        return taken
    }

    /// Le righe di registro in attesa, una volta sola.
    func takeLogLines() -> [String] {
        lock.lock(); defer { lock.unlock() }
        let taken = lines
        lines = []
        return taken
    }
}
