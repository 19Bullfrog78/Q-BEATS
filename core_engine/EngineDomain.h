#pragma once
#include <cstdint>

// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — IL DOMINIO DEL MOTORE, IN UN POSTO SOLO ===
// (mandato A445 parte 2, par. 2.1; seguito 1, par. 1.1)
// I valori che il motore del click (MetronomeDSP) e il sequencer MIDI (MIDISequencer) accettano. Con un valore
// fuori da qui la chiamata è rifiutata senza scrivere nessun campo; nel costruttore del DSP, che non può
// rifiutare, entra il valore di ripiego. È la seconda linea: la prima sta nei dati, dove una canzone fuori
// misura non arriva al motore (ios_app/QBeats/Models/SectionAdmissibility.swift). Questa vale per ogni strada:
// un tasto di prova, un errore futuro, Link.
// Solo costanti e confronti: nessuna allocazione, nessun lucchetto, nessuna riga di registro, nessuna chiamata
// di sistema (Costituzione V6, par. 4). Gli estremi sono compresi. I confronti sono scritti
// «valore >= minimo && valore <= massimo»: con NaN sono falsi, quindi NaN è fuori, come ±infinito.
// Nessun numero di questo file va ripetuto altrove nel codice del motore: chi ne ha bisogno lo legge da qui.
namespace engine_domain {

// --- Il tempo: 20…999 BPM ---
// Fonte: Ableton Link tiene ogni tempo fra 20 e 999 BPM. Sono le costanti kMinBpm e kMaxBpm della funzione
// clampTempo, include/ableton/link/ClientSessionTimelines.hpp:31-38 al tag Link-4.0 (commit
// e9a2e414d63f55f1aad158370b007a6fbdc1eeb9,
// https://github.com/Ableton/link/blob/Link-4.0/include/ableton/link/ClientSessionTimelines.hpp), applicata sia al
// tempo che l'app scrive (include/ableton/link/Controller.hpp:214 e :277) sia a quello che arriva dalla rete
// (:343). Letto dal referee il 29/11/2026 (mandato, par. 1). Nelle intestazioni della LinkKit 4.0 della build
// il limite non è scritto: vale il valore pubblico, dichiarato come tale.
// Perché 999 e non il 500 delle canzoni: un Follower segue il tempo di Link, che può venire da un'altra app
// oltre 500; con la guardia a 500 il click resterebbe al tempo vecchio, fuori sincrono con la band.
constexpr double kMinTempoBPM = 20.0;
constexpr double kMaxTempoBPM = 999.0;

// --- La frequenza: 1000…1000000 Hz ---
// Fonte: scelta del referee (mandato, par. 2.1), NON un valore di Apple. È larga attorno a 48000, la frequenza
// con cui l'app crea il motore (ios_app/QBeats/AudioEngine.swift, `sampleRate`;
// ios_app/QBeats/Models/SampleRateDecision.swift, `preferredSampleRate`). I due estremi servono solo a tenere
// nel campo dei tipi le conversioni a intero del motore.
constexpr double kMinSampleRateHz = 1000.0;
constexpr double kMaxSampleRateHz = 1000000.0;

// --- Il battito: fino a 1e11 ---
// Il DSP accetta 0…1e11 (il dominio di A432, finito e non negativo, più il tetto); il sequencer accetta
// −1e11…1e11, perché prende anche un battito negativo (il battito zero di una sessione Link nel futuro) e non
// deve smettere.
// Fonte: scelta del referee (seguito 1 del mandato, par. 1.1; il mandato diceva 1e12). A 999 BPM sono quasi
// duecento anni di click. Con questo tetto il conto dei tick del sequencer resta nel campo anche nel caso
// peggiore, quando il battito è stato scritto col tempo più lento alla frequenza più alta e il buffer si legge
// col tempo più veloce alla frequenza più bassa: 1e11 · 960 · 49950 ≈ 4,8e18, sotto 2^63.
constexpr double kMaxBeat = 1e11;

// --- Il metro: 1…16 battiti per battuta ---
// Fonte: i due vettori degli accenti del DSP, lunghi 16 (MetronomeDSP.h, `_accentPattern` e `_pendingPattern`:
// fino ad A445 il 16 era scritto lì, ora i due vettori sono dichiarati con questa costante, e così i due
// controlli sulla lunghezza di un motivo d'accento in MetronomeDSP.cpp). È anche il metro ammesso delle canzoni
// (SectionAdmissibility.swift, `beatsPerBarRange`).
constexpr uint32_t kMinBeatsPerBar = 1;
constexpr uint32_t kMaxBeatsPerBar = 16;

// --- I valori di ripiego del costruttore del DSP (mandato, par. 2.3) ---
// Fonte: i valori con cui l'app crea il motore: 48000 (AudioEngine.swift, la proprietà `sampleRate`, che nasce
// a 48000.0) e 120 (AudioEngine.swift, «metronome_create(sampleRate, 120.0)»). Anche il sequencer nasce a 120 e
// 48000 (MIDISequencer.cpp, il costruttore).
constexpr double kFallbackSampleRateHz = 48000.0;
constexpr double kFallbackTempoBPM     = 120.0;

// --- I confronti ---
constexpr bool isTempoInDomain(double bpm) {
    return bpm >= kMinTempoBPM && bpm <= kMaxTempoBPM;
}
constexpr bool isSampleRateInDomain(double sampleRateHz) {
    return sampleRateHz >= kMinSampleRateHz && sampleRateHz <= kMaxSampleRateHz;
}
constexpr bool isDspBeatInDomain(double beat) {
    return beat >= 0.0 && beat <= kMaxBeat;
}
constexpr bool isSequencerBeatInDomain(double beat) {
    return beat >= -kMaxBeat && beat <= kMaxBeat;
}
constexpr bool isBeatsPerBarInDomain(uint32_t beatsPerBar) {
    return beatsPerBar >= kMinBeatsPerBar && beatsPerBar <= kMaxBeatsPerBar;
}
constexpr double tempoOrFallback(double bpm) {
    return isTempoInDomain(bpm) ? bpm : kFallbackTempoBPM;
}
constexpr double sampleRateOrFallback(double sampleRateHz) {
    return isSampleRateInDomain(sampleRateHz) ? sampleRateHz : kFallbackSampleRateHz;
}

// --- Il sequencer: i campioni per tick ---
// L'espressione centrale del sequencer (MIDISequencer::_recalculate), scritta una volta sola. `ppqn` è la
// risoluzione del sequencer (SEQUENCER_PPQN in MIDISequencer.h): la passa chi chiama, perché questo file non
// include altro che <cstdint> e non ripete quel numero.
constexpr double samplesPerTick(double sampleRateHz, double bpm, double ppqn) {
    return (sampleRateHz * 60.0) / (bpm * ppqn);
}
// Il valore più piccolo e il più grande che il dominio permette, con la stessa espressione: il più piccolo con
// la frequenza minima e il tempo massimo, il più grande con la frequenza massima e il tempo minimo. Ogni valore
// nato da una frequenza e da un tempo del dominio ci sta dentro, arrotondamenti compresi: in IEEE 754 il
// prodotto per una costante positiva e la divisione, arrotondati al più vicino, non invertono mai l'ordine dei
// loro argomenti, quindi il quoziente non scende sotto quello calcolato qui col numeratore più piccolo e il
// denominatore più grande, e non sale sopra l'altro.
constexpr double minSamplesPerTick(double ppqn) {
    return samplesPerTick(kMinSampleRateHz, kMaxTempoBPM, ppqn);
}
constexpr double maxSamplesPerTick(double ppqn) {
    return samplesPerTick(kMaxSampleRateHz, kMinTempoBPM, ppqn);
}
// Fuori restano anche lo zero, i negativi, NaN e gli infiniti.
constexpr bool isSamplesPerTickInDomain(double value, double ppqn) {
    return value >= minSamplesPerTick(ppqn) && value <= maxSamplesPerTick(ppqn);
}

// --- Il sequencer: la soglia del tick d'inizio di un buffer (seguito 1, par. 1.1) ---
// MIDISequencer::processBuffer divide la posizione virtuale del buffer per i campioni per tick e converte il
// risultato in un intero senza segno a 64 bit. La posizione virtuale può essere nata con campioni per tick
// diversi da quelli con cui si legge: la conversione si fa solo se il quoziente sta SOTTO questa soglia, 2^63.
// I due margini: dentro il dominio il quoziente non passa 4,7952e18 (il conto accanto a kMaxBeat), quindi la
// soglia, 9,2234e18, non scatta mai; e fra 2^63 e 2^64 (il massimo dell'intero) resta un altro 2^63 per i conti
// che vengono dopo sui tick (l'arrotondamento al clock, i passi dei due cicli, un motivo intero).
constexpr double kSequencerStartTickLimit = 9223372036854775808.0;   // 2^63
constexpr bool isSequencerStartTickInRange(double startTickExact) {
    return startTickExact < kSequencerStartTickLimit;
}

}  // namespace engine_domain
