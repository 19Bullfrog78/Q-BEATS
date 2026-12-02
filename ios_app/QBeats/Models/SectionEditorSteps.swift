import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — I PASSI DELL'EDITOR DELLA SEZIONE (par. 2.5), per il banco
//
// L'editor cambia un numero solo al gesto dell'utente (Firma E: niente clamp silenzioso). I limiti li legge da
// `SectionAdmissibility` (il campo «smette di dichiarare e legge»).
//   - BPM: da un valore fuori dai limiti il primo tocco su + o su − scrive il limite piu' vicino (640 → 500, 12 → 20),
//     come fa gia' Repeat da -1; dentro i limiti un passo alla volta come oggi (`min(max, bpm + 1)`, `max(min, bpm - 1)`).
//     Un NaN (da un file non arriva: JSON non lo scrive) va al limite basso.
//   - Repeat: sotto 1 (il loop -1 compreso) il primo tocco scrive 1, come da A435; sopra 999 il primo tocco scrive 999;
//     fra 65 e 999 come oggi (il + lo lascia, il − scende di uno); da 1 a 64 un passo alla volta fra 1 e 64.

enum SectionEditorSteps {

    /// Il tetto dei tasti di Repeat (un limite dell'attrezzo, piu' stretto dell'ammissibile: Firma E).
    static let repetitionsStepperRange: ClosedRange<Int> = 1...64

    static func steppedBPM(_ current: Double, by step: Int) -> Double {
        let range = SectionAdmissibility.bpmRange
        guard SectionAdmissibility.isAdmissibleBPM(current) else {
            return current > range.upperBound ? range.upperBound : range.lowerBound
        }
        return step < 0 ? max(range.lowerBound, current - 1) : min(range.upperBound, current + 1)
    }

    static func steppedRepetitions(_ current: Int, by step: Int) -> Int {
        let tool = repetitionsStepperRange
        let admissible = SectionAdmissibility.repetitionsRange
        if current < tool.lowerBound { return tool.lowerBound }
        if current > admissible.upperBound { return admissible.upperBound }
        if current > tool.upperBound { return step < 0 ? current - 1 : current }
        return min(max(current + step, tool.lowerBound), tool.upperBound)
    }

    /// Il campo di testo del BPM: accetta un intero dentro i limiti dell'ammissibile (oggi `bpmRange.contains`).
    static func acceptsTypedBPM(_ value: Int) -> Bool {
        SectionAdmissibility.bpmRange.contains(Double(value))
    }

    // MARK: - A446 · CD007 NEL CODICE (01/12/2026) — il campo BPM, le righe delle sezioni, le caselle (mandato, par. 2)

    /// Il testo del campo BPM dell'editor della sezione, e il tempo delle righe delle sezioni di EDIT SONG: un tempo
    /// ammesso al decimo (144 A: 499,5 → «499.5», `ScreenNumber` `.tenth`); un tempo fuori dall'ammissibile col valore
    /// della violazione («640», «500.4»); un tempo «not valid» (CD007 _2 §2.1) vuoto, e «not valid» si scrive accanto
    /// all'etichetta «BPM».
    static func bpmFieldText(_ bpm: Double) -> String {
        if SectionAdmissibility.isAdmissibleBPM(bpm) { return ScreenNumber.text(bpm, .tenth) }
        if AdmissibilityText.isNotValid(.bpm(bpm)) { return "" }
        return AdmissibilityText.outsideValue(bpm, range: SectionAdmissibility.bpmRange)
    }

    /// Il campo BPM scrive nel modello solo se l'utente ha cambiato il testo (mandato A446, par. 2.7; la cura di D1).
    /// `shown` e' il testo che il campo mostrava dopo l'ultimo riallineamento al modello. Testo uguale: niente, con
    /// qualunque valore (ammesso coi decimali, fuori misura, «not valid»). Testo cambiato: le regole di prima, un intero
    /// ammesso si scrive (`acceptsTypedBPM`), tutto il resto no (e il campo torna al testo del modello).
    static func typedBPMToWrite(text: String, shown: String) -> Double? {
        guard text != shown else { return nil }
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard let value = Int(trimmed), acceptsTypedBPM(value) else { return nil }
        return Double(value)
    }

    /// La riga di una sezione in EDIT SONG: «<tempo> BPM · <metro> · <ripetizioni>», come prima. Un campo «not valid»
    /// (CD007 _2 §2.1) si scrive col nome del campo e «not valid», come nell'editor della sezione (seguito 1 del referee,
    /// par. 3.3; la forma e' di CC, «Per CD»): «BPM not valid · 4/4 · ×2», «120 BPM · Meter not valid · ×2»,
    /// «120 BPM · 4/4 · Repeat not valid». Un campo che non e' «not valid» resta com'era («640 BPM», «19/4», «×-2», «∞»).
    static func sectionRowLine(_ section: SongSection) -> String {
        let dot = AdmissibilityText.dot
        let tempo = AdmissibilityText.isNotValid(.bpm(section.bpm))
            ? AdmissibilityText.notValidField(.bpm)
            : "\(bpmFieldText(section.bpm)) BPM"
        let meter: String
        if !SectionAdmissibility.isAdmissibleBeatsPerBar(section.beatsPerBar)
            && AdmissibilityText.isNotValid(.meter(beatsPerBar: section.beatsPerBar, beatUnit: section.beatUnit)) {
            meter = AdmissibilityText.notValidField(.meter)
        } else {
            meter = TimeSignature.matching(section)?.label ?? "\(section.beatsPerBar)/\(section.beatUnit)"
        }
        let repeats: String
        if section.repetitions == SectionAdmissibility.loopRepetitions {
            repeats = "\u{221E}"
        } else if AdmissibilityText.isNotValid(.repetitions(section.repetitions)) {
            repeats = AdmissibilityText.notValidField(.repetitions)
        } else {
            repeats = "\(AdmissibilityText.times)\(section.repetitions)"
        }
        return "\(tempo) \(dot) \(meter) \(dot) \(repeats)"
    }

    /// La parte degli accenti nell'editor della sezione (CD007 _2 §2.3): le caselle col metro ammesso; col metro fuori
    /// dai limiti, al posto delle caselle e della loro legenda, la riga «Pick a meter to see the accents.».
    enum AccentArea: Equatable, Sendable {
        case cells
        case pickAMeter
    }

    static func accentArea(beatsPerBar: UInt32) -> AccentArea {
        SectionAdmissibility.isAdmissibleBeatsPerBar(beatsPerBar) ? .cells : .pickAMeter
    }
}
