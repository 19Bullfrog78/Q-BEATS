#pragma once
#include <stdint.h>
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef void* MetronomeHandle;

MetronomeHandle metronome_create(double sampleRate, double bpm);
void            metronome_destroy(MetronomeHandle handle);
// === A452 (07/12/2026; mandato A452, B.1) — L'ESITO DEL MOTORE ===
// Sei funzioni di questo ponte rendono un esito, quello della funzione del DSP che chiamano (MetronomeDSP.h):
// metronome_setBPM, metronome_set_sample_rate, metronome_setBeatsPerBar, metronome_schedule_bpm_change,
// metronome_schedule_bpb_change, metronome_reset_for_start. true = «accettato»: la guardia del dominio del motore
// (core_engine/EngineDomain.h) ha lasciato passare il valore e il DSP ha scritto come prima. false = «rifiutato»:
// il DSP non ha scritto niente, come prima. Dove il ponte controlla il puntatore nullo (tutte, tranne
// metronome_setBPM e metronome_setBeatsPerBar, che non lo controllano e restano cosi': da Swift il nullo non
// arriva), col puntatore nullo il DSP non viene chiamato e l'esito e' false. Chi non usa l'esito lo scarta in
// modo esplicito («_ = ...» in Swift). Le funzioni di posizione (metronome_set_beat_position,
// metronome_set_beat_position_time_only) restano senza esito.
bool            metronome_setBPM(MetronomeHandle handle, double bpm);
bool            metronome_set_sample_rate(MetronomeHandle handle, double sampleRate);
bool            metronome_setBeatsPerBar(MetronomeHandle handle, uint32_t beatsPerBar);
void            metronome_setAccentPattern(MetronomeHandle handle, const uint8_t* pattern, uint32_t length);
void            metronome_setSubdivision(MetronomeHandle handle, uint8_t multiplier, double swingRatio);
bool            metronome_schedule_bpm_change(MetronomeHandle handle, double newBPM);   // A452: rende l'esito
void            metronome_cancel_pending_bpm(MetronomeHandle handle);

// Strada A — C-API per pending BPB + accent pattern paralleli a BPM.
bool            metronome_schedule_bpb_change(MetronomeHandle handle, uint32_t bpb);   // A452: rende l'esito
void            metronome_cancel_pending_bpb(MetronomeHandle handle);
void            metronome_schedule_accent_pattern_change(MetronomeHandle handle,
                                                          const uint8_t* pattern,
                                                          uint32_t length);

// ATOM C — subdivision schedulata al downbeat (seamless sample-accurate)
// + cancel incondizionato allo stop (B1: stop-mid-transizione).
void            metronome_schedule_subdivision(MetronomeHandle handle, uint8_t multiplier, double swingRatio);
void            metronome_cancel_pending_subdivision(MetronomeHandle handle);

void            metronome_set_accent_volume(MetronomeHandle handle, double v);
void            metronome_set_beat_volume(MetronomeHandle handle, double v);
void            metronome_set_subdiv_volume(MetronomeHandle handle, double v);
void            metronome_set_muted(MetronomeHandle handle, bool muted);

// Fresh play: fissa phase origin, azzera _currentBeatInBar.
// Chiamare SOLO su start() senza resume.
// A452 — rende l'esito (vedi in testa, accanto a metronome_setBPM).
bool            metronome_reset_for_start(MetronomeHandle handle, double startBeat);

// Resume (post-interruzione/recovery): aggiorna posizione senza toccare phase origin.
// NB (Bug 2.b): il Link phase sync usa metronome_set_beat_position_time_only;
// questa resta per il solo Resume.
void            metronome_set_beat_position(MetronomeHandle handle, double beatPosition);

// Bug 2.b — variante solo-temporale: allinea la timeline a campioni senza toccare
// la fase di battuta (_currentBeatInBar). Usata da Link sync_phase.
void            metronome_set_beat_position_time_only(MetronomeHandle handle, double beatPosition);

// A424/A432 — rinomina il battito in attesa (MetronomeDSP::renamePendingBeat): cambia solo
// l'etichetta nella battuta; il battito in attesa esce allo stesso campione. Con un cambio armato
// (metro, tempo, suddivisione) lo scambio scatta sul nuovo «uno», quindi i click DOPO cambiano
// campione; col SOLO metro armato non cambiano campione, cambiano gli accenti (A432 parte 2b).
// Chi non lo vuole annulla i cambi armati e usa i setter immediati prima della rinomina
// (A424 par. 2.2 a). Chiamare SOLO su audioQueue, prima di metronome_processBuffer. Scrive la riga
// [METRO] renamePendingBeat (os_log su audioQueue, come le righe [METRO] delle due funzioni qui sopra).
void            metronome_rename_pending_beat(MetronomeHandle handle, uint32_t beatInBar);

// A431/A432 — il battito che il DSP suonera' per primo al prossimo metronome_processBuffer (P26, R1):
// beat = l'identita' sulla linea dei battiti del DSP (origine + indice); samplesAhead = campioni
// dall'inizio del prossimo buffer (0 = al primo campione, il battito messo a 'subito'). samplesAhead
// non e' mai negativo (A432 parti 2a e 2b: il DSP non lascia il battito in attesa nel passato), dentro
// il dominio del DSP: un tempo finito maggiore di zero e un battito finito maggiore o uguale a zero.
// Il dominio lo tengono le guardie del DSP: metronome_setBPM e metronome_schedule_bpm_change ignorano
// un tempo fuori dominio; metronome_reset_for_start, metronome_set_beat_position e
// metronome_set_beat_position_time_only ignorano un battito fuori dominio (la chiamata rifiutata non
// scrive niente, e non lo dice: queste funzioni non rendono un esito). metronome_create e
// metronome_set_sample_rate NON hanno guardia: vogliono un tempo e una frequenza finiti maggiori di
// zero. L'elenco delle scritture che tengono l'invariante sta in core_engine/MetronomeDSP.h, accanto a
// getPendingSamplesAhead: il 'subito' di metronome_set_beat_position_time_only confronta il campione
// esatto, metronome_setBPM e metronome_set_beat_position confrontano l'arrotondato. Un valore
// sotto la lunghezza del buffer vuol dire che il battito esce nel prossimo metronome_processBuffer, a
// quell'offset; ma non che un click suona in quella chiamata: nel drenaggio di fine sezione
// metronome_processBuffer non si chiama (AudioEngine.swift, `_sectionEndPending`), e col click muto
// il battito avanza senza evento. Sola lettura, nessuna riga di registro. Chiamare SOLO su
// audioQueue, dopo l'ultima scrittura del DSP della chiamata e prima di metronome_processBuffer.
// ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.2, 2.3 e 2.8; seguito 1, par. 1.1). Nel commento
// qui sopra due cose non valgono piu'. (1) «un tempo finito maggiore di zero e un battito finito maggiore o
// uguale a zero»: il dominio del DSP e' quello del motore, scritto in core_engine/EngineDomain.h: il tempo
// 20...999 BPM, il battito 0...1e11, la frequenza 1000...1000000 Hz, il metro 1...16 battiti, estremi compresi.
// (2) «metronome_create e metronome_set_sample_rate NON hanno guardia»: metronome_set_sample_rate ignora una
// frequenza fuori dominio, e metronome_create, che non puo' rifiutare, mette 48000 al posto di una frequenza
// fuori dominio e 120 al posto di un tempo fuori dominio, ognuno per conto suo (l'altro valore, se e' nel
// dominio, entra com'e'). In piu' metronome_setBeatsPerBar e metronome_schedule_bpb_change
// ignorano un metro fuori dominio. Resta vero il resto: la chiamata rifiutata non scrive niente e non lo dice.
// ⚠️ CORRETTO A452 (07/12/2026; mandato A452, B.1 e B.11). Nei due commenti qui sopra due frasi non valgono piu'
// per sei funzioni: «(la chiamata rifiutata non scrive niente, e non lo dice: queste funzioni non rendono un
// esito)» e, nel commento di A445, «la chiamata rifiutata non scrive niente e non lo dice». La chiamata rifiutata
// continua a non scrivere niente, ma ora lo dice: metronome_setBPM, metronome_schedule_bpm_change,
// metronome_set_sample_rate, metronome_setBeatsPerBar, metronome_schedule_bpb_change e metronome_reset_for_start
// rendono false. Restano senza esito, e quindi «non lo dicono» come prima, metronome_set_beat_position e
// metronome_set_beat_position_time_only.
typedef struct {
    double  beat;
    int64_t samplesAhead;
} MetronomePendingBeat;
MetronomePendingBeat metronome_pending_beat(MetronomeHandle handle);

// === Bug 2.b — SPIA passiva L1 (diagnostica, OFF di default) ===
// Abilita/disabilita la cattura per-beat nel path audio (thread-safe, non-RT).
void            metronome_set_diag_enabled(MetronomeHandle handle, bool enabled);
// Drena il ring-buffer diagnostico ed emette i record via os_log.
// Chiamare SOLO da thread NON-RT (es. timer di background / su stop).
void            metronome_flush_diag(MetronomeHandle handle);

uint32_t        metronome_processBuffer(MetronomeHandle handle,
                                        uint32_t        bufferSize,
                                        uint32_t*       offsets,
                                        uint8_t*        accents,
                                        uint8_t*        isBeats,
                                        uint32_t        maxBeats);

#ifdef __cplusplus
}
#endif
