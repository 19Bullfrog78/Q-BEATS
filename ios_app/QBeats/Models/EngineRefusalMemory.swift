import Foundation

// === A452 · FASE 1 (07/12/2026) — LA MEMORIA DEI RIFIUTI DEL MOTORE (mandato A452, B.9) ===
// Fonti: mandato A452, B.9; VERIFICA_REFEREE_A451_SPECCHI-GIRO-1_2026-12-06, par. 4, punto 10.
//
// Da A452 sei funzioni del motore del click con una guardia del dominio dicono se hanno accettato il valore o se
// l'hanno rifiutato (core_engine/MetronomeDSP.h; il dominio sta in core_engine/EngineDomain.h, e qui non se ne
// ripete nessun numero: chi decide è il motore, questa memoria riceve solo l'esito). Al rifiuto il motore
// (`AudioEngine`) scrive una riga di registro «[Q-BEATS][DOMINIO]», ma solo al PRIMO rifiuto di quel valore:
// questa è la regola che decide quando la riga esce.
//
// La regola:
//  · una memoria per grandezza, quattro grandezze: il tempo, il metro, la frequenza, l'inizio (il battito
//    d'origine dato al motore). Le quattro non si toccano fra loro;
//  · la memoria di una grandezza tiene l'ULTIMO valore rifiutato di quella grandezza (all'inizio nessuno);
//  · a un rifiuto la riga esce se il valore rifiutato è diverso da quello in memoria; poi la memoria lo prende.
//    Lo stesso valore rifiutato di nuovo, subito dopo: niente riga;
//  · un «accettato» non tocca la memoria e non scrive niente: dopo un accettato lo stesso valore rifiutato di
//    prima non riscrive la riga;
//  · due valori sono «lo stesso valore» se sono uguali bit per bit (`Double.bitPattern`,
//    https://developer.apple.com/documentation/swift/double/bitpattern): così due NaN uguali di fila danno una
//    riga sola, mentre col confronto `==` un NaN è diverso anche da sé stesso e la riga uscirebbe ogni volta. Per
//    la stessa ragione +0 e −0, e due NaN con bit diversi, contano come valori diversi.
//
// Chi la usa: `AudioEngine`, SOLO su audioQueue e MAI dal cammino di ogni buffer (`scheduleNextBuffer` e quello
// che chiama): lì nessuna riga e nessuna lettura di questa memoria. È un valore (`struct`) senza riferimenti:
// nessuna allocazione, nessun lucchetto. Solo Foundation: il banco `QBeatsTests` compila QBeats/Models e
// nient'altro (`EngineRefusalMemoryTests`).
struct EngineRefusalMemory {

    /// Le quattro grandezze, col nome che va nella riga di registro.
    enum Quantity: String, CaseIterable {
        /// Il tempo in BPM (`setBPM` e `scheduleBPMChange` del DSP).
        case tempo = "tempo"
        /// Il metro in battiti per battuta (`setBeatsPerBar` e `scheduleBeatsPerBarChange` del DSP).
        case meter = "metro"
        /// La frequenza di campionamento in Hz (`setSampleRate` del DSP).
        case sampleRate = "frequenza"
        /// Il battito d'origine (`resetForStart` del DSP).
        case startBeat = "inizio"
    }

    /// L'ultimo valore rifiutato di ogni grandezza, coi suoi bit; `nil` = nessun rifiuto finora.
    private var lastRefusedTempoBits: UInt64?
    private var lastRefusedMeterBits: UInt64?
    private var lastRefusedSampleRateBits: UInt64?
    private var lastRefusedStartBeatBits: UInt64?

    /// L'esito di una chiamata al motore per la grandezza `quantity` col valore `value`. Rende `true` se la
    /// riga di registro del rifiuto va scritta: solo con `accepted` falso e un valore diverso, bit per bit,
    /// dall'ultimo rifiutato di quella grandezza; in quel caso la memoria prende il valore. Con `accepted` vero
    /// rende `false` e non legge né scrive la memoria.
    mutating func note(_ quantity: Quantity, value: Double, accepted: Bool) -> Bool {
        if accepted { return false }
        let bits = value.bitPattern
        switch quantity {
        case .tempo:
            if lastRefusedTempoBits == bits { return false }
            lastRefusedTempoBits = bits
        case .meter:
            if lastRefusedMeterBits == bits { return false }
            lastRefusedMeterBits = bits
        case .sampleRate:
            if lastRefusedSampleRateBits == bits { return false }
            lastRefusedSampleRateBits = bits
        case .startBeat:
            if lastRefusedStartBeatBits == bits { return false }
            lastRefusedStartBeatBits = bits
        }
        return true
    }
}
