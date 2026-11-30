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
}
