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
    /// A446 (seguito 1 del referee, par. 3.2) — resta col numero vero, anche enorme («BPM 1e+19 · …»): la legge il
    /// registro dell'import (`QBeatsBackupManager`). A schermo si legge `screenLine`, che scrive «not valid».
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
        case .accents:
            // A462 — una riga sola per i valori e per la lunghezza, senza numeri e senza «allowed» (CD011 §2.3).
            return accentsNotValid
        }
    }

    /// « · +N more» in fondo alla riga, se la canzone ha altre violazioni.
    static func moreSuffix(_ others: Int) -> String {
        others > 0 ? " \(dot) +\(others) more" : ""
    }

    /// La seconda riga di una canzone rifiutata: la prima violazione e, se ce ne sono altre, « · +N more».
    /// A446 — la riga a schermo (`screenLine`: «BPM not valid · allowed 20–500 · +1 more» per un numero enorme).
    static func rejectedSongLine(first: AdmissibilityViolation, others: Int) -> String {
        screenLine(first.value) + moreSuffix(others)
    }

    // MARK: 3.2 — lo show che entra senza una canzone

    /// «Sagra · 11 of 12 songs»; lo show rimasto senza canzoni, qualunque fosse il totale, «Sagra · no songs» (A446,
    /// CD007 _2 §2.2). A472 (22/12/2026; mandato A472, par. 2.9; CD011, A1): senza nome «Untitled show · 11 of 12 songs».
    static func showShortened(name: String, remaining: Int, original: Int) -> String {
        let shown = CatalogDeletion.showName(name)
        return remaining == 0 ? "\(shown) \(dot) \(noSongs)" : "\(shown) \(dot) \(remaining) of \(original) songs"
    }

    /// «Without #5 Highway Star» · «Without #5 Highway Star, #9 Odd Song» · «Without #5 Highway Star and 2 more».
    /// `removed`: le canzoni tolte, in ordine, con la posizione nello show del backup (contata da 1).
    /// A472 (par. 2.9; CD011, A1) — di una canzone senza nome (vuoto, di soli spazi, o che nel backup non c'e') solo il
    /// posto, senza spazi in piu': «Without #5» · «Without #5, #9 Odd Song» · «Without #5 and 2 more».
    static func showWithout(_ removed: [(position: Int, name: String)]) -> String {
        guard let first = removed.first else { return "" }
        let one = place(first)
        switch removed.count {
        case 1: return "Without \(one)"
        case 2: return "Without \(one), \(place(removed[1]))"
        default: return "Without \(one) and \(removed.count - 1) more"
        }
    }

    private static func place(_ removed: (position: Int, name: String)) -> String {
        SectionNameDecision.isBlank(removed.name) ? "#\(removed.position)" : "#\(removed.position) \(removed.name)"
    }

    // MARK: 133 — la testata del risultato quando non entra niente

    static let nothingImported = "Nothing imported"

    // MARK: 3.3 — la canzone fuori misura gia' sul telefono

    /// La parola che Q-Live usa gia' (dettaglio dello show) e il titolo della testata dell'editor.
    static let unavailable = "Unavailable"
    /// La riga della testata dell'editor.
    static let fixIt = "Fix it to play this song."
    /// Il nome di una sezione senza nome (come `SongEditorView`, «Untitled»).
    /// ⚠️ CORRETTO A458 (mandato A458, par. 2.5; DECISIONI_MAURO_2026-12-10, par. 4): fuori dal player «Untitled section»
    /// (`SectionNameDecision.untitled`), anche per un nome di soli spazi.
    static let untitledSection = SectionNameDecision.untitled

    // A456 (08/12/2026; mandato A456, par. 2.5) — la canzone senza sezioni. TESTO CD008 _2, §2.4, firmato da Mauro
    // l'08/12 («testi ok»): nella lista «Unavailable: no sections»; nella testata dell'editor il titolo «Unavailable» e
    // la riga «Add a section.», senza la riga del dettaglio.
    static let noSectionsListLine = "Unavailable: no sections"
    static let addASection = "Add a section."

    /// La seconda riga ambra di una canzone nella lista di Songs: la prima violazione (`listLine`), oppure, per la canzone
    /// ammessa senza sezioni, «Unavailable: no sections»; nil se la canzone suona (la riga di oggi).
    static func listLine(for song: Song) -> String? {
        if let first = SectionAdmissibility.summary(of: song)?.first {
            return listLine(first)
        }
        return song.sections.isEmpty ? noSectionsListLine : nil
    }

    /// La seconda riga nella lista delle canzoni: «Unavailable: BPM 640 · allowed 20–500» (senza «+N more»).
    /// A446 — con la riga a schermo (`screenLine`): «Unavailable: BPM not valid · allowed 20–500».
    static func listLine(_ first: AdmissibilityViolation) -> String {
        "\(unavailable): " + screenLine(first.value)
    }

    /// Il dettaglio della testata dell'editor: «Chorus · BPM 640 · allowed 20–500».
    /// A446 — con la riga a schermo (`screenLine`): «Chorus · BPM not valid · allowed 20–500».
    static func editorDetail(_ first: AdmissibilityViolation) -> String {
        // A458 (par. 2.5) — la regola sola del nome vuoto (`SectionNameDecision.isBlank`), non piu' `isEmpty`.
        let name = SectionNameDecision.outsidePlayer(first.sectionName)
        return "\(name) \(dot) " + screenLine(first.value)
    }

    // MARK: - A446 · CD007 NEL CODICE (01/12/2026) — «not valid», «no songs», la riga al posto delle caselle, gli a capo
    //
    // TESTO CD007 _2 — firmato da Mauro il 01/12/2026
    // (CD007_2026-12-01_DOPO-A445_2.md, §2.1, §2.2, §2.3; DECISIONI_MAURO_2026-12-01, D2: «frasi ok»). Il trattino, il
    // punto in mezzo e il segno × restano quelli di CD006 (U+2013, U+00B7, U+00D7).

    /// Al posto di un numero che non si scrive (CD007 _2 §2.1).
    static let notValid = "not valid"
    /// Lo show entrato senza canzoni (CD007 _2 §2.2): «Sagra · no songs».
    static let noSongs = "no songs"
    /// Al posto delle caselle degli accenti, col metro fuori dai limiti (CD007 _2 §2.3).
    static let pickAMeter = "Pick a meter to see the accents."

    // A462 (13/12/2026; mandato A462, par. 2.5) — TESTO CD011, §2.3 e §6, firmato da Mauro il 12/12 sera
    // (DECISIONI_MAURO_2026-12-12_SERA, par. 1: «150 A», «2. ok»). «Accents not valid»: nel risultato dell'import, nella
    // lista di Q-Stage («Unavailable: Accents not valid»), nella testata dell'editor («Chorus · Accents not valid») e
    // nell'editor della sezione, al posto delle caselle. «not valid» non si spezza (CD011 §2.3; CD009 _2, B6): fra «not»
    // e «valid» c'e' U+00A0 NO-BREAK SPACE, come in «Count-in not valid» (`CountInChoice.notValid`, con la sua fonte);
    // se la riga va a capo, va a capo dopo «Accents». A schermo le lettere sono le stesse.
    static let accentsNotValid = "Accents not\u{00A0}valid"
    /// Il tasto dell'editor della sezione, al posto delle caselle (CD011 §2.3, 150 A).
    static let resetAccents = "Reset accents"

    /// Il nome del campo, come nell'editor e nelle righe (CD006 _3, §2 regola 4): BPM, Meter, Repeat, Subdivision, Swing.
    static func fieldName(_ field: AdmissibleField) -> String {
        switch field {
        case .bpm: return "BPM"
        case .meter: return "Meter"
        case .repetitions: return "Repeat"
        case .subdivision: return "Subdivision"
        case .swing: return "Swing"
        case .accents: return "Accents"   // A462 — il sesto nome dei campi (CD011 §2.3)
        }
    }

    /// «BPM not valid», «Meter not valid», …: il nome del campo e «not valid».
    static func notValidField(_ field: AdmissibleField) -> String {
        "\(fieldName(field)) \(notValid)"
    }

    /// Il posto solo che decide «numero o not valid» (CD007 _2 §2.1; mandato A446, par. 2.1). Il valore, scritto come in
    /// `violationLine` (BPM e Swing con `outsideValue`, al piu' tre decimali verso fuori; gli interi col loro numero), ha
    /// piu' di 4 cifre prima del punto (il segno non conta), oppure non e' finito. Un valore oltre 10^15 in valore
    /// assoluto, che `outsideValue` scrive nella forma di Swift («1e+19»), ha piu' di 4 cifre prima del punto. Per il
    /// metro contano tutti e due i numeri, i battiti e l'unita'.
    static func isNotValid(_ value: AdmissibilityValue) -> Bool {
        switch value {
        case .bpm(let bpm):
            return writtenTooLong(bpm, range: SectionAdmissibility.bpmRange)
        case .swing(let swingRatio):
            let r = SectionAdmissibility.swingRange
            return writtenTooLong(swingRatio * 100, range: (r.lowerBound * 100)...(r.upperBound * 100))
        case .meter(let beatsPerBar, let beatUnit):
            return beatsPerBar > longestWrittenInteger || beatUnit > longestWrittenInteger
        case .repetitions(let repetitions):
            return repetitions.magnitude > UInt(longestWrittenInteger)
        case .subdivision(let multiplier):
            return UInt32(multiplier) > longestWrittenInteger
        case .accents:
            // A462 — gli accenti non hanno un numero da scrivere: la riga e' gia' «Accents not valid», senza « · allowed»,
            // e `screenLine` la rende com'e'.
            return true
        }
    }

    /// La riga a schermo di un valore sbagliato: `violationLine`, salvo un valore «not valid» (`isNotValid`), che si scrive
    /// «<campo> not valid · allowed …» («BPM not valid · allowed 20–500»): al posto del numero, senza «%» dopo «not
    /// valid» per lo Swing, senza «/<unita'>» per il Meter, senza «×» davanti per Repeat e Subdivision. La leggono il
    /// risultato dell'import, la riga della lista di Q-Stage e la testata dell'editor.
    static func screenLine(_ value: AdmissibilityValue) -> String {
        let line = violationLine(value)
        guard isNotValid(value), let cut = line.range(of: " \(dot) ") else { return line }
        return notValidField(value.field) + String(line[cut.lowerBound...])
    }

    /// I pezzi di una riga «… · …» per gli a capo (CD007 _2 §2.5; mandato A446, par. 2.4): la riga divisa a « · ».
    /// Rimessi insieme con « · » danno la riga di partenza, a byte. La schermata va a capo solo fra un pezzo e l'altro,
    /// dopo il «·»; i testi non cambiano.
    static func wrapPieces(_ line: String) -> [String] {
        line.components(separatedBy: " \(dot) ")
    }

    /// 9999: il numero piu' lungo che si scrive ancora (4 cifre).
    private static let longestWrittenInteger: UInt32 = 9999

    /// Il valore scritto da `outsideValue` ha piu' di 4 cifre prima del punto, o non e' finito.
    private static func writtenTooLong(_ value: Double, range: ClosedRange<Double>) -> Bool {
        guard value.isFinite, abs(value) < 1e15 else { return true }
        let written = outsideValue(value, range: range)
        let unsigned = written.hasPrefix("-") ? written.dropFirst() : Substring(written)
        return unsigned.prefix { $0 != "." }.count > 4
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
