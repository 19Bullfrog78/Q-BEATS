import Foundation

// MARK: - A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026) — LE IMPOSTAZIONI DI UN BACKUP, CAMPO PER CAMPO
//
// Mandato A462, par. 2.3 (DECISIONI_MAURO_2026-12-12_SERA, par. 2, punto 3; BUGS,
// `TD-import-impostazioni-senza-controlli`; referto A460, ticket 4 e M3).
//
// Prima le impostazioni di un backup si decodificavano tutte insieme e si salvavano senza controlli; il motore non le
// vedeva e al primo gesto le cancellava. Ora:
//   - si controllano campo per campo. I volumi (accentVolume, beatVolume, subdivVolume, ch1Volume … ch4Volume): un
//     numero finito fra 0 e 1, estremi compresi. clickMuted e showDNDReminder: vero o falso, sempre validi;
//   - un campo che manca nel file non e' «non valido»: resta il valore di oggi;
//   - un campo che c'e' e non e' valido (fuori da 0…1, non un numero, non vero/falso) si salta, e si conta;
//   - i valori validi entrano in una copia delle impostazioni di oggi, che chi chiama assegna al motore
//     (QBeatsBackupManager.importSelected: `AudioEngine.appSettings`, la strada dei cursori).
// La riga nel risultato dell'import e' la 6.5 di CD006 _3 (firmata da Mauro il 29/11).

/// I nove campi delle impostazioni che un backup porta (le chiavi di `AppSettings`; il ruolo non si salva, A411).
enum ImportedSettingsField: String, CaseIterable, Sendable {
    case accentVolume, beatVolume, subdivVolume
    case clickMuted
    case ch1Volume, ch2Volume, ch3Volume, ch4Volume
    case showDNDReminder

    /// Vero o falso (gli altri sono volumi).
    var isFlag: Bool {
        switch self {
        case .clickMuted, .showDNDReminder: return true
        case .accentVolume, .beatVolume, .subdivVolume, .ch1Volume, .ch2Volume, .ch3Volume, .ch4Volume: return false
        }
    }
}

/// La riga 6.5 del risultato dell'import.
enum ImportedSettingsLine: Equatable, Sendable {
    /// Tutti i campi del file sono validi.
    case imported
    /// Qualche campo e' entrato, `skipped` sono saltati.
    case importedWithSkipped(Int)
    /// Nessun campo valido, o il file delle impostazioni non si legge.
    case notImported

    // TESTO CD006 _3, §3, 6.5 — firmato da Mauro il 29/11/2026. Il punto in mezzo e' U+00B7.
    var text: String {
        switch self {
        case .imported: return "Settings imported"
        case .importedWithSkipped(let skipped): return "Settings imported \u{00B7} \(skipped) not valid, skipped"
        case .notImported: return "Settings not imported: not valid"
        }
    }

    /// «La riga e' ambra solo se qualcosa e' saltato» (CD006 _3, 6.5).
    var isAmber: Bool { self != .imported }
}

/// L'esito del controllo: le impostazioni da assegnare, i campi entrati e quelli saltati.
struct ImportedSettingsOutcome {
    /// Le impostazioni di oggi coi campi validi del file al posto dei loro.
    let settings: AppSettings
    /// I campi entrati, nell'ordine di `ImportedSettingsField.allCases`.
    let applied: [ImportedSettingsField]
    /// I campi che c'erano e non erano validi, nello stesso ordine.
    let skipped: [ImportedSettingsField]
    /// Il file delle impostazioni non si legge (non e' un oggetto JSON).
    let unreadable: Bool

    /// E' entrato almeno un campo: solo allora le impostazioni si assegnano al motore.
    var imported: Bool { !applied.isEmpty }

    var line: ImportedSettingsLine {
        if applied.isEmpty { return .notImported }
        return skipped.isEmpty ? .imported : .importedWithSkipped(skipped.count)
    }

    /// La riga di registro: i valori entrati e i campi saltati.
    var logLine: String {
        var values: [String] = []
        for field in applied {
            switch field {
            case .accentVolume: values.append("accentVolume=\(settings.accentVolume)")
            case .beatVolume: values.append("beatVolume=\(settings.beatVolume)")
            case .subdivVolume: values.append("subdivVolume=\(settings.subdivVolume)")
            case .clickMuted: values.append("clickMuted=\(settings.clickMuted)")
            case .ch1Volume: values.append("ch1Volume=\(settings.ch1Volume)")
            case .ch2Volume: values.append("ch2Volume=\(settings.ch2Volume)")
            case .ch3Volume: values.append("ch3Volume=\(settings.ch3Volume)")
            case .ch4Volume: values.append("ch4Volume=\(settings.ch4Volume)")
            case .showDNDReminder: values.append("showDNDReminder=\(settings.showDNDReminder)")
            }
        }
        let entered = values.isEmpty ? "-" : values.joined(separator: " ")
        let left = skipped.isEmpty ? "-" : skipped.map(\.rawValue).joined(separator: ",")
        return "entrati:\(applied.count) [\(entered)] saltati:\(skipped.count) [\(left)] file-illeggibile:\(unreadable ? 1 : 0)"
    }
}

enum ImportedSettingsRule {

    /// I limiti dei volumi, estremi compresi (mandato A462, par. 2.3).
    static let volumeRange: ClosedRange<Double> = 0...1

    static func isValidVolume(_ value: Double) -> Bool {
        value.isFinite && volumeRange.contains(value)
    }

    /// Un campo letto dal file: manca, vale, o c'e' e non e' del tipo giusto.
    fileprivate enum FieldRead<Value> {
        case value(Value)
        case invalid
    }

    /// Il file letto campo per campo: un campo sbagliato non fa fallire gli altri. Fallisce solo se il file non e' un
    /// oggetto JSON.
    fileprivate struct RawSettings: Decodable {
        var volumes: [ImportedSettingsField: FieldRead<Double>] = [:]
        var flags: [ImportedSettingsField: FieldRead<Bool>] = [:]

        private struct Key: CodingKey {
            var stringValue: String
            var intValue: Int? { nil }
            init?(stringValue: String) { self.stringValue = stringValue }
            init?(intValue: Int) { return nil }
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Key.self)
            for field in ImportedSettingsField.allCases {
                guard let key = Key(stringValue: field.rawValue), container.contains(key) else { continue }
                if field.isFlag {
                    if let flag = try? container.decode(Bool.self, forKey: key) {
                        flags[field] = .value(flag)
                    } else {
                        flags[field] = .invalid
                    }
                } else {
                    if let number = try? container.decode(Double.self, forKey: key) {
                        volumes[field] = .value(number)
                    } else {
                        volumes[field] = .invalid
                    }
                }
            }
        }
    }

    /// Le impostazioni di un backup (`settings.json`) sopra quelle di oggi. Niente si scrive qui.
    static func merge(_ data: Data, into current: AppSettings) -> ImportedSettingsOutcome {
        guard let raw = try? JSONDecoder().decode(RawSettings.self, from: data) else {
            return ImportedSettingsOutcome(settings: current, applied: [], skipped: [], unreadable: true)
        }
        var settings = current
        var applied: [ImportedSettingsField] = []
        var skipped: [ImportedSettingsField] = []
        for field in ImportedSettingsField.allCases {
            if field.isFlag {
                guard let read = raw.flags[field] else { continue }
                guard case .value(let flag) = read else { skipped.append(field); continue }
                switch field {
                case .clickMuted: settings.clickMuted = flag
                case .showDNDReminder: settings.showDNDReminder = flag
                default: break
                }
                applied.append(field)
            } else {
                guard let read = raw.volumes[field] else { continue }
                guard case .value(let number) = read, isValidVolume(number) else { skipped.append(field); continue }
                switch field {
                case .accentVolume: settings.accentVolume = number
                case .beatVolume: settings.beatVolume = number
                case .subdivVolume: settings.subdivVolume = number
                case .ch1Volume: settings.ch1Volume = Float(number)
                case .ch2Volume: settings.ch2Volume = Float(number)
                case .ch3Volume: settings.ch3Volume = Float(number)
                case .ch4Volume: settings.ch4Volume = Float(number)
                default: break
                }
                applied.append(field)
            }
        }
        return ImportedSettingsOutcome(settings: settings, applied: applied, skipped: skipped, unreadable: false)
    }
}
