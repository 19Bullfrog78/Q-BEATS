import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — I TESTI DELL'AMMISSIBILE (par. 2.8), in un posto solo
//
// TESTO CD006 _3 — firmato da Mauro il 29/11/2026
// (CD006_2026-11-29_TESTI-FASE-1_3.md, §3: 3.1, 3.2, 3.3 e la testata «Nothing imported», domanda 133). I numeri di
// Repeat (×1–×999) li fissa il mandato A445 (par. 2.8: CD006 3.1 li lasciava al mandato 2). I caratteri: il trattino
// fra i due limiti e' U+2013 («–»), il punto in mezzo U+00B7 («·»), il segno di moltiplicazione U+00D7 («×»).
//
// Il valore di una violazione non sembra mai ammesso (par. 2.7): `outsideValue` lo scrive con al piu' tre decimali, e
// quando l'arrotondamento lo porterebbe dentro i limiti lo tronca verso l'esterno (19,9999 → «19.999», 500,0004 →
// «500.001»); un valore enorme (oltre 10^15 in valore assoluto) o non finito prende la forma di Swift del Double
// («1e+19», «inf», «nan»), senza conversioni a intero.

enum AdmissibilityText {

    /// U+2013, il trattino fra i due limiti (CD006).
    static let rangeDash = "\u{2013}"
    /// U+00B7, il punto in mezzo dell'app.
    static let dot = "\u{00B7}"
    /// U+00D7, il segno «×» di CD006.
    static let times = "\u{00D7}"

    // MARK: 3.1 — il gruppo del risultato dell'import e la seconda riga di ogni canzone

    /// «1 song not imported» / «2 songs not imported».
    static func songsNotImported(_ count: Int) -> String {
        count == 1 ? "1 song not imported" : "\(count) songs not imported"
    }

    /// «<campo> <valore> · allowed <min>–<max>», senza il «+N more».
    static func violationLine(_ violation: AdmissibilityViolation) -> String {
        violationLine(violation.value)
    }

    static func violationLine(_ value: AdmissibilityValue) -> String {
        switch value {
        case .bpm(let bpm):
            let r = SectionAdmissibility.bpmRange
            return "BPM \(outsideValue(bpm, range: r)) \(dot) allowed \(plain(r.lowerBound))\(rangeDash)\(plain(r.upperBound))"
        case .meter(let beatsPerBar, let beatUnit):
            let r = SectionAdmissibility.beatsPerBarRange
            return "Meter \(beatsPerBar)/\(beatUnit) \(dot) allowed \(r.lowerBound)\(rangeDash)\(r.upperBound) beats"
        case .repetitions(let repetitions):
            let r = SectionAdmissibility.repetitionsRange
            return "Repeat \(times)\(repetitions) \(dot) allowed \(times)\(r.lowerBound)\(rangeDash)\(times)\(r.upperBound)"
        case .subdivision(let multiplier):
            let r = SectionAdmissibility.subdivisionRange
            return "Subdivision \(times)\(multiplier) \(dot) allowed \(times)\(r.lowerBound)\(rangeDash)\(times)\(r.upperBound)"
        case .swing(let swingRatio):
            let r = SectionAdmissibility.swingRange
            let lo = r.lowerBound * 100, hi = r.upperBound * 100
            return "Swing \(outsideValue(swingRatio * 100, range: lo...hi))% \(dot) allowed \(plain(lo))\(rangeDash)\(plain(hi))%"
        }
    }

    /// « · +N more» in fondo alla riga, se la canzone ha altre violazioni.
    static func moreSuffix(_ others: Int) -> String {
        others > 0 ? " \(dot) +\(others) more" : ""
    }

    /// La seconda riga di una canzone rifiutata: la prima violazione e, se ce ne sono altre, « · +N more».
    static func rejectedSongLine(first: AdmissibilityViolation, others: Int) -> String {
        violationLine(first) + moreSuffix(others)
    }

    // MARK: 3.2 — lo show che entra senza una canzone

    /// «Sagra · 11 of 12 songs».
    static func showShortened(name: String, remaining: Int, original: Int) -> String {
        "\(name) \(dot) \(remaining) of \(original) songs"
    }

    /// «Without #5 Highway Star» · «Without #5 Highway Star, #9 Odd Song» · «Without #5 Highway Star and 2 more».
    /// `removed`: le canzoni tolte, in ordine, con la posizione nello show del backup (contata da 1).
    static func showWithout(_ removed: [(position: Int, name: String)]) -> String {
        guard let first = removed.first else { return "" }
        let one = "#\(first.position) \(first.name)"
        switch removed.count {
        case 1: return "Without \(one)"
        case 2: return "Without \(one), #\(removed[1].position) \(removed[1].name)"
        default: return "Without \(one) and \(removed.count - 1) more"
        }
    }

    // MARK: 133 — la testata del risultato quando non entra niente

    static let nothingImported = "Nothing imported"

    // MARK: 3.3 — la canzone fuori misura gia' sul telefono

    /// La parola che Q-Live usa gia' (dettaglio dello show) e il titolo della testata dell'editor.
    static let unavailable = "Unavailable"
    /// La riga della testata dell'editor.
    static let fixIt = "Fix it to play this song."
    /// Il nome di una sezione senza nome (come `SongEditorView`, «Untitled»).
    static let untitledSection = "Untitled"

    /// La seconda riga nella lista delle canzoni: «Unavailable: BPM 640 · allowed 20–500» (senza «+N more»).
    static func listLine(_ first: AdmissibilityViolation) -> String {
        "\(unavailable): " + violationLine(first)
    }

    /// Il dettaglio della testata dell'editor: «Chorus · BPM 640 · allowed 20–500».
    static func editorDetail(_ first: AdmissibilityViolation) -> String {
        let name = first.sectionName.isEmpty ? untitledSection : first.sectionName
        return "\(name) \(dot) " + violationLine(first)
    }

    // MARK: - Il valore di una violazione (par. 2.7)

    /// Un valore fuori dai limiti `range`, scritto in modo che non sembri mai dentro i limiti.
    static func outsideValue(_ value: Double, range: ClosedRange<Double>) -> String {
        guard value.isFinite, abs(value) < 1e15 else { return "\(value)" }
        var thousandths = (value * 1000).rounded()
        if range.contains(thousandths / 1000) {
            thousandths = value < range.lowerBound ? (value * 1000).rounded(.down) : (value * 1000).rounded(.up)
        }
        // Un valore cosi' vicino al limite che anche il millesimo verso l'esterno torna dentro (lo scarto e' sotto la
        // precisione del Double moltiplicato per mille): la forma di Swift, con tutte le cifre che servono.
        if range.contains(thousandths / 1000) { return "\(value)" }
        return milli(Int(thousandths))
    }

    /// Un numero dei limiti (20, 500, 50, 75): al piu' tre decimali, senza zeri in coda.
    private static func plain(_ value: Double) -> String {
        milli(Int((value * 1000).rounded()))
    }

    /// Millesimi → testo con al piu' tre decimali, senza zeri in coda, col punto: 640000 → «640», 19999 → «19.999».
    private static func milli(_ thousandths: Int) -> String {
        let negative = thousandths < 0
        let magnitude = thousandths.magnitude
        var out = "\(magnitude / 1000)"
        var frac = magnitude % 1000
        if frac != 0 {
            var digits = 3
            while frac % 10 == 0 { frac /= 10; digits -= 1 }
            let s = "\(frac)"
            out += "." + String(repeating: "0", count: digits - s.count) + s
        }
        return negative ? "-" + out : out
    }
}
