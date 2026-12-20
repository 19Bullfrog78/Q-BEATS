import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — L'AMMISSIBILE NEI DATI
//
// Un posto solo per i limiti di una sezione (mandato A445, par. 2.1). L'editor, l'import, il negozio e le schermate li
// leggono da qui; nessun altro file ripete i numeri. Il nome «SectionAdmissibility»: l'ammissibile e' una proprieta'
// della sezione (una canzone e' ammessa se lo sono tutte le sue sezioni), e il tipo non cambia il modello: legge.
//
// I limiti, estremi compresi (mandato, par. 2.1):
//   BPM          finito, 20 <= bpm <= 500 (Mauro, 27/11); anche un valore non intero (110,5) e' ammesso.
//   Meter        beatsPerBar 1...16 (beatUnit non si controlla: non entra nel motore, referto A440 §4 c).
//   Repeat       -1 (il loop, D15: il valore resta nei dati) oppure 1...999 (scelta del referee: 999 * 16 non trabocca).
//   Subdivision  1...4.
//   Swing        finito, 0.5 <= swingRatio <= 0.75, sempre, anche con suddivisione diversa da 2 (il DSP rifiuta la
//                chiamata intera della suddivisione quando lo swing e' fuori, core_engine/MetronomeDSP.cpp:229-235).
//
// Fuori da questa regola: i valori e la lunghezza degli accenti (codifica non ratificata), countIn (nessun suono lo
// legge), beatUnit. Una canzone senza sezioni non ha violazioni: resta com'e' oggi (mandato, par. 2.1; aperto per il
// referee).
// ⚠️ CORRETTO A456 (08/12/2026; mandato A456, par. 2.5 e 2.9). «Ammessa» resta vero per la canzone senza sezioni, ma
// «aperto per il referee» e' deciso: non suona. La regola «suona» (ammessa e con almeno una sezione) e'
// `ShowResolution.plays` (Models/ShowResolution.swift); l'import resta su questa regola.
//
// Nessun decoder cambia: una canzone fuori dall'ammissibile si decodifica, resta in memoria e su disco coi suoi numeri;
// questa funzione dice soltanto se suona.
//
// ⚠️ CORRETTO A462 (13/12/2026; mandato A462, par. 2.5; DECISIONI_MAURO_2026-12-12_SERA, par. 2, punto 5; CD011 §2.3).
// Qui sopra «Fuori da questa regola: i valori e la lunghezza degli accenti (codifica non ratificata)» non vale piu': gli
// accenti sono il sesto campo, dopo Swing.
//   Accents      ogni valore 0, 1 o 2 (0 = subdiv, 1 = battito, 2 = accento) e tanti valori quanti i battiti del metro.
//                D1: col metro fuori dai limiti conta solo il metro, gli accenti non si guardano (la lunghezza non si
//                puo' misurare contro un metro che non vale).
// Un motivo corto, al cambio di sezione, nel DSP si mescola con quello della sezione di prima (referto A460, M4): per
// questo una sezione cosi' non suona.

/// I campi controllati, nell'ordine delle violazioni (mandato, par. 2.1): BPM, Meter, Repeat, Subdivision, Swing.
/// A462: poi Accents.
enum AdmissibleField: Int, CaseIterable, Equatable, Sendable {
    case bpm = 0
    case meter = 1
    case repetitions = 2
    case subdivision = 3
    case swing = 4
    case accents = 5
}

/// Il valore fuori misura, coi numeri della sezione che servono al testo.
enum AdmissibilityValue: Equatable, Sendable {
    case bpm(Double)
    case meter(beatsPerBar: UInt32, beatUnit: UInt32)
    case repetitions(Int)
    case subdivision(UInt8)
    case swing(Double)
    /// A462 — gli accenti non validi: senza numeri, perche' il testo non li scrive («Accents not valid», CD011 §2.3).
    case accents

    var field: AdmissibleField {
        switch self {
        case .bpm: return .bpm
        case .meter: return .meter
        case .repetitions: return .repetitions
        case .subdivision: return .subdivision
        case .swing: return .swing
        case .accents: return .accents
        }
    }
}

/// Una violazione: in quale sezione (posizione dentro la canzone, contata da 0, e nome) e quale valore.
struct AdmissibilityViolation: Equatable, Sendable {
    let sectionIndex: Int
    let sectionName: String
    let value: AdmissibilityValue

    var field: AdmissibleField { value.field }
}

enum SectionAdmissibility {

    static let bpmRange: ClosedRange<Double> = 20...500
    static let beatsPerBarRange: ClosedRange<UInt32> = 1...16
    /// Il loop (D15): ammesso, e non compare mai fra le violazioni.
    static let loopRepetitions: Int = -1
    static let repetitionsRange: ClosedRange<Int> = 1...999
    static let subdivisionRange: ClosedRange<UInt8> = 1...4
    static let swingRange: ClosedRange<Double> = 0.5...0.75
    /// A462 — i valori ammessi di un accento: 0 = subdiv, 1 = battito, 2 = accento.
    static let accentValueRange: ClosedRange<UInt8> = 0...2

    // MARK: Un campo alla volta

    static func isAdmissibleBPM(_ bpm: Double) -> Bool {
        bpm.isFinite && bpmRange.contains(bpm)
    }

    static func isAdmissibleBeatsPerBar(_ beatsPerBar: UInt32) -> Bool {
        beatsPerBarRange.contains(beatsPerBar)
    }

    static func isAdmissibleRepetitions(_ repetitions: Int) -> Bool {
        repetitions == loopRepetitions || repetitionsRange.contains(repetitions)
    }

    static func isAdmissibleSubdivision(_ multiplier: UInt8) -> Bool {
        subdivisionRange.contains(multiplier)
    }

    static func isAdmissibleSwing(_ swingRatio: Double) -> Bool {
        swingRatio.isFinite && swingRange.contains(swingRatio)
    }

    /// A462 (mandato A462, par. 2.5) — gli accenti di una sezione: ogni valore 0, 1 o 2, e tanti valori quanti i battiti
    /// del metro. Chi chiama decide che cosa fare col metro fuori dai limiti (D1: `violations(of:at:)` e
    /// `isAdmissible(_:)` guardano prima il metro).
    static func isAdmissibleAccents(_ pattern: [UInt8], beatsPerBar: UInt32) -> Bool {
        UInt64(pattern.count) == UInt64(beatsPerBar) && pattern.allSatisfy { accentValueRange.contains($0) }
    }

    // MARK: Una sezione, una canzone

    /// Le violazioni di una sezione, nell'ordine BPM, Meter, Repeat, Subdivision, Swing. `index` e' la posizione della
    /// sezione nella canzone (contata da 0).
    /// A462: poi Accents, solo se il metro e' dentro i limiti (D1).
    static func violations(of section: SongSection, at index: Int = 0) -> [AdmissibilityViolation] {
        var out: [AdmissibilityViolation] = []
        func add(_ value: AdmissibilityValue) {
            out.append(AdmissibilityViolation(sectionIndex: index, sectionName: section.name, value: value))
        }
        if !isAdmissibleBPM(section.bpm) { add(.bpm(section.bpm)) }
        if !isAdmissibleBeatsPerBar(section.beatsPerBar) {
            add(.meter(beatsPerBar: section.beatsPerBar, beatUnit: section.beatUnit))
        }
        if !isAdmissibleRepetitions(section.repetitions) { add(.repetitions(section.repetitions)) }
        if !isAdmissibleSubdivision(section.subdivisionMultiplier) { add(.subdivision(section.subdivisionMultiplier)) }
        if !isAdmissibleSwing(section.swingRatio) { add(.swing(section.swingRatio)) }
        if isAdmissibleBeatsPerBar(section.beatsPerBar),
           !isAdmissibleAccents(section.accentPattern, beatsPerBar: section.beatsPerBar) {
            add(.accents)
        }
        return out
    }

    /// Le violazioni di una canzone: le sezioni nel loro ordine, dentro ognuna l'ordine dei campi.
    static func violations(of song: Song) -> [AdmissibilityViolation] {
        var out: [AdmissibilityViolation] = []
        for (index, section) in song.sections.enumerated() {
            out.append(contentsOf: violations(of: section, at: index))
        }
        return out
    }

    static func isAdmissible(_ section: SongSection) -> Bool {
        isAdmissibleBPM(section.bpm)
            && isAdmissibleBeatsPerBar(section.beatsPerBar)
            && isAdmissibleRepetitions(section.repetitions)
            && isAdmissibleSubdivision(section.subdivisionMultiplier)
            && isAdmissibleSwing(section.swingRatio)
            // A462 — qui il metro e' gia' dentro i limiti (se no la riga del metro, sopra, ha gia' dato falso): D1.
            && isAdmissibleAccents(section.accentPattern, beatsPerBar: section.beatsPerBar)
    }

    /// Una canzone e' ammessa se tutte le sue sezioni lo sono (una canzone senza sezioni: si', come oggi).
    /// ⚠️ CORRETTO A456 (mandato A456, par. 2.9): ammessa si', ma non suona (`ShowResolution.plays`).
    static func isAdmissible(_ song: Song) -> Bool {
        song.sections.allSatisfy { isAdmissible($0) }
    }

    /// La prima violazione e quante altre ne ha la canzone, in tutte le sezioni (il «+N more»). nil se e' ammessa.
    static func summary(of song: Song) -> (first: AdmissibilityViolation, others: Int)? {
        let all = violations(of: song)
        guard let first = all.first else { return nil }
        return (first, all.count - 1)
    }

    /// Quante canzoni non sono ammesse (la riga di registro dopo il caricamento, mandato par. 2.9).
    static func notAdmittedCount(_ songs: [Song]) -> Int {
        songs.reduce(0) { $0 + (isAdmissible($1) ? 0 : 1) }
    }

    // MARK: Le caselle degli accenti dell'editor — A445 · PARTE 2 (30/11/2026; mandato A445 parte 2, par. 2.7)

    /// Quante caselle di accento disegna l'editor di una sezione: il metro, se sta fra 0 e il massimo ammesso; se no il
    /// massimo ammesso (`beatsPerBarRange.upperBound`, letto da qui: il numero non si ripete). Una sezione col metro
    /// fuori misura (per esempio 4294967295 battiti, da un file importato prima di A445) non fa piu' disegnare
    /// all'editor una casella per battito. Nessun dato cambia: e' solo quante caselle si vedono, e il metro sbagliato
    /// resta scritto in ambra accanto a «Meter». L'editor passa `Int(section.beatsPerBar)`, che non e' mai negativo;
    /// per la regola anche un negativo, che non sta fra 0 e il massimo, da' il massimo.
    /// ⚠️ CORRETTO A454 (08/12/2026; mandato A454, par. 2.8; BUGS, `TD-commenti-falsi-e-nomi-dopo-a445-e-a446`). Qui
    /// sopra «Quante caselle di accento disegna l'editor di una sezione» e «Una sezione col metro fuori misura ... non fa
    /// piu' disegnare all'editor una casella per battito» non valgono piu' da A446: con un metro fuori dai limiti
    /// l'editor non disegna caselle (`SectionEditorSteps.accentArea`, la riga «Pick a meter to see the accents.»). Il
    /// numero che questa regola da' resta il tetto delle caselle di `AccentDisplay` (UI/QStage/SectionEditorView.swift),
    /// come protezione.
    static func accentCellCount(beatsPerBar: Int) -> Int {
        let limit = Int(beatsPerBarRange.upperBound)
        guard beatsPerBar >= 0 else { return limit }
        return beatsPerBar <= limit ? beatsPerBar : limit
    }

    // MARK: «Reset accents» — A462 (13/12/2026; mandato A462, par. 2.5, D2; CD011 §2.3, 150 A)

    /// Un motivo d'accento portato a `count` battiti come fa oggi l'editor quando si sceglie un metro
    /// (`meterBinding`, UI/QStage/SectionEditorView.swift): si taglia in coda, o si allunga con 1 (battito). La stessa
    /// regola, qui per il banco; l'editor tiene la sua (il mandato A462 tocca solo il blocco degli accenti).
    static func resizedAccents(_ pattern: [UInt8], to count: Int) -> [UInt8] {
        guard count > 0 else { return [] }
        if pattern.count > count { return Array(pattern.prefix(count)) }
        return pattern + Array(repeating: 1, count: count - pattern.count)
    }

    /// Che cosa scrive «Reset accents» (D2): gli accenti che l'app da' oggi a una sezione nuova
    /// (`SongSection.makeDefault()`, [2, 1, 1, 1]) portati al metro della sezione con la regola dell'editor
    /// (`resizedAccents`): l'accento solo sull'uno, gli altri battiti normali, in ogni metro da 1 a 16 (152 B con 154 A).
    /// Per un metro dentro i limiti il risultato e' sempre ammesso (valori 2 e 1, lunghezza giusta).
    /// Il tasto si vede solo col metro dentro i limiti; per un metro fuori qui si usa il limite piu' vicino, come
    /// protezione (nessuna vista lo chiede).
    /// ⚠️ CORRETTO A467 (17/12/2026; mandato A467, par. 2.1) — prima: «(`SongSection.makeDefault()`, [1, 0, 0, 0])» e
    /// «(valori 0 e 1, lunghezza giusta)».
    static func resetAccents(beatsPerBar: UInt32) -> [UInt8] {
        let clamped = min(max(beatsPerBar, beatsPerBarRange.lowerBound), beatsPerBarRange.upperBound)
        return resizedAccents(SongSection.makeDefault().accentPattern, to: Int(clamped))
    }
}
