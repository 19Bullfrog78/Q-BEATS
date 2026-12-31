import Foundation

// === A474 · FASE 1, MANDATO 6, PARTE C, PEZZO D1 (28/12/2026) — IL MOMENTO E IL NOME DI UN BACKUP ===
// Il giorno, l'ora e il nome che dicono quale backup e' (mandato A474, par. 2.2 e 2.3): li usa l'export per il nome del file
// e per il manifesto, la conferma «Restore this backup?» (Models/CatalogAlert.swift) e, dal pezzo D2, il foglio dell'import.
// Il fuso del telefono arriva sempre da fuori, cosi' il banco lo prova.
// I fogli: CD019 (22/12, 160 A e 170 A) per il momento, CD020 (22/12, 171 B e 172 A) per il nome.

// MARK: - Il momento

/// Un istante al secondo intero, col fuso in cui si scrive.
struct BackupMoment: Equatable, Sendable {
    let date: Date
    let timeZone: TimeZone

    /// Il momento dell'export: preso una volta, serve al nome del file e al manifesto. I decimali del secondo si tagliano
    /// qui, prima di tutti e due: nessuna delle due scritture ha piu' niente da tagliare o da arrotondare per conto suo.
    static func taken(at now: Date, timeZone: TimeZone) -> BackupMoment {
        let whole = now.timeIntervalSinceReferenceDate.rounded(.down)
        return BackupMoment(date: Date(timeIntervalSinceReferenceDate: whole), timeZone: timeZone)
    }

    /// Il momento scritto in un backup, con l'ora del telefono che lo ha fatto. Se lo scarto manca (un backup di prima di
    /// A474) o non e' uno scarto che `TimeZone(secondsFromGMT:)` accetta («or nil if a valid time zone could not be created
    /// from seconds», https://developer.apple.com/documentation/foundation/timezone/init(secondsfromgmt:)), l'ora e' quella
    /// del telefono che apre.
    /// A `TimeZone` si chiedono solo gli scarti entro un giorno: il numero viene dal file, e nel codice aperto di Apple il
    /// valore assoluto si calcola prima del controllo dei limiti, quindi con `Int.min` l'app si chiude (swift-foundation al
    /// commit d113ddb6afeda3ca33ee8ad4a113ecd2b9c51371, Sources/FoundationEssentials/TimeZone/TimeZone_Cache.swift:275,
    /// `abs(offset)`; i limiti sono in TimeZone_GMT.swift:138). Che il telefono abbia quella versione: non misurato. La
    /// caduta con `Int.min` l'ha vista il banco sul simulatore (run 52265885747).
    /// ⚠️ CORRETTO A474 seguito 1 — prima: qualunque numero del file andava a `TimeZone(secondsFromGMT:)`.
    static func written(in manifest: BackupManifest, phoneTimeZone: TimeZone) -> BackupMoment {
        let written = manifest.exportedAtSecondsFromGMT.flatMap { seconds in
            (-86_400...86_400).contains(seconds) ? TimeZone(secondsFromGMT: seconds) : nil
        }
        return BackupMoment(date: manifest.exportedAt, timeZone: written ?? phoneTimeZone)
    }

    /// Lo scarto dal GMT in quel momento, con l'ora legale di quel giorno.
    var secondsFromGMT: Int { timeZone.secondsFromGMT(for: date) }

    /// A schermo: «17 Dec 2026 · 21:40:05» (CD019 §2). Il giorno senza zero davanti, i mesi dalla tabella qui sotto e non dal
    /// sistema, ventiquattro ore, due cifre sempre: uguale su ogni telefono.
    var text: String {
        let c = components
        return "\(day) · "
            + "\(Self.two(c.hour)):\(Self.two(c.minute)):\(Self.two(c.second))"
    }

    /// A476 (30/12/2026; mandato A476, par. 4.7 b; VERIFICA_REFEREE_CD025-7, par. 3, punto 3) — solo il giorno, «28 Dec 2026»:
    /// la data di uno show in «Versions».
    var day: String {
        let c = components
        return "\(c.day) \(Self.shortMonths[c.month - 1]) \(c.year)"
    }

    /// Per la voce: «17 December 2026, 21:40 and 5 seconds» (CD019 §4); «1 second» al singolare, «0 seconds» si dice.
    var spoken: String {
        let c = components
        let unit = c.second == 1 ? "second" : "seconds"
        return "\(c.day) \(Self.months[c.month - 1]) \(c.year), "
            + "\(Self.two(c.hour)):\(Self.two(c.minute)) and \(c.second) \(unit)"
    }

    /// Per la voce, nel foglio dell'import: l'etichetta e il valore in una voce sola (CD019 §4).
    var spokenInSheet: String { "Exported on " + spoken }

    private static let shortMonths = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                                      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    private static let months = ["January", "February", "March", "April", "May", "June",
                                 "July", "August", "September", "October", "November", "December"]

    /// I numeri nel calendario gregoriano, qualunque sia quello del telefono.
    private var components: (year: Int, month: Int, day: Int, hour: Int, minute: Int, second: Int) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return (calendar.component(.year, from: date), calendar.component(.month, from: date),
                calendar.component(.day, from: date), calendar.component(.hour, from: date),
                calendar.component(.minute, from: date), calendar.component(.second, from: date))
    }

    private static func two(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}

// MARK: - Il nome

/// Il nome che l'utente da' al backup (171 B): come si tiene mentre si scrive, come va nel backup, come si legge.
/// ⚠️ CORRETTO A478 — prima: «Il nome che l'utente ha dato al backup (171 B). Lo scrivera' la parte E; qui si legge.»
enum BackupName {
    /// I caratteri (`Character`) che si mostrano; da 31 in su i primi 30 e «…» (CD020 §4; VERIFICA_REFEREE_CD020, par. 3).
    static let limit = 30

    /// Il nome come va a schermo, o nil se non c'e' nessun nome: un a capo vale uno spazio, gli spazi in testa e in coda si
    /// tolgono.
    static func shown(_ written: String?) -> String? {
        guard let written else { return nil }
        let name = oneLine(written).trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        guard name.count > limit else { return name }
        return String(name.prefix(limit)) + CatalogDeletion.ellipsis
    }

    /// Per la voce, nel foglio dell'import: «Backup name, Milano» (CD020 §7). `name` e' quello di `shown`.
    static func spokenInSheet(_ name: String) -> String { "Backup name, " + name }

    // A478 (31/12/2026; mandato A478, par. 3 b e 3 c; CD020 §2) — il campo di «Export backup».

    /// Quello che il campo tiene di quello che c'e' scritto: su una riga, al massimo `limit` caratteri. `kept` e' il nome di
    /// prima: se era gia' pieno e il testo nuovo e' lui con qualcosa in piu', in un punto qualunque, resta lui; se no i primi
    /// `limit`.
    static func typed(_ written: String, after kept: String) -> String {
        let new = oneLine(written)
        guard new.count > limit else { return new }
        if kept.count == limit, isAddition(new, to: kept) { return kept }
        return String(new.prefix(limit))
    }

    /// Il nome che si scrive nel backup: senza gli spazi in testa e in coda, per il resto com'e'; nil se non resta niente
    /// (decisione del referee del 22/12: CD020 §3 li toglie solo dal nome del file).
    static func saved(_ typed: String?) -> String? {
        guard let name = typed?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return nil }
        return name
    }

    /// Un a capo vale uno spazio.
    private static func oneLine(_ written: String) -> String {
        String(written.map { $0.isNewline ? " " : $0 })
    }

    /// `new` e' `old` con un pezzo in piu'. Si guardano gli scalari e non i caratteri: un pezzo messo accanto a un'emoji puo'
    /// unirsi a lei, e i caratteri intorno non sarebbero piu' gli stessi.
    private static func isAddition(_ new: String, to old: String) -> Bool {
        let new = Array(new.unicodeScalars), old = Array(old.unicodeScalars)
        guard new.count > old.count else { return false }
        let head = zip(new, old).prefix { $0 == $1 }.count
        let tail = zip(new.reversed(), old.reversed()).prefix { $0 == $1 }.count
        return head + tail >= old.count
    }
}
