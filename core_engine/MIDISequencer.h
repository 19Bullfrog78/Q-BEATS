#pragma once
#include <cstdint>
#include <vector>
#include <atomic>
#include "MIDITypes.h"

// Risoluzione inviolabile del progetto Q-BEATS
static constexpr uint32_t SEQUENCER_PPQN = 960;
static constexpr uint32_t MAX_EVENTS_PER_BUFFER = 256;

// Evento con sample position calcolata, pronto per l'output
struct ScheduledEvent {
    uint64_t samplePosition; // sample assoluto in cui va inviato
    MIDIEvent event;
};

// Struttura pre-allocata RT-safe per l'output del buffer
struct ScheduledEventBuffer {
    ScheduledEvent events[MAX_EVENTS_PER_BUFFER];
    uint32_t count = 0;
};

class MIDISequencer {
public:
    MIDISequencer();

    // Impostare prima di qualsiasi processBuffer()
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.5 e 2.8). La riga qui sopra non dice che i due
    // setter hanno una guardia: un tempo fuori da 20…999 BPM o una frequenza fuori da 1000…1000000 Hz (il
    // dominio del motore, EngineDomain.h) è rifiutato senza scrivere niente, e il sequencer resta al tempo e
    // alla frequenza di prima (nasce a 120 e 48000). Le chiamate non rendono un esito.
    // ⚠️ CORRETTO A452 (07/12/2026; mandato A452, B.1 e B.10). Qui sopra «Le chiamate non rendono un esito» non
    // vale più: i due setter rendono true se hanno accettato il valore (e scritto come prima) e false se l'hanno
    // rifiutato (niente scritto, come prima). L'esito della frequenza lo usa il ponte del MIDI
    // (ios_app/QBeats/MIDIEngine.mm, midi_engine_sync_clock) per riprovare dopo un rifiuto. Resta vero che il
    // sequencer nasce a 120 e 48000: da A452 il costruttore li legge da EngineDomain.h (kFallbackTempoBPM,
    // kFallbackSampleRateHz), gli stessi valori di prima.
    bool setBPM(double bpm);
    bool setSampleRate(double sampleRate);

    // A445 — SOLO per i banchi di core_engine/tests: scrive i campioni per tick scavalcando le guardie dei due
    // setter qui sopra (e solo quelle), per provare la guardia in testa e la soglia di processBuffer.
    void setSamplesPerTickForTesting(double samplesPerTick);

    // Gestione pattern — non chiamare dal render thread
    void setPattern(const std::vector<MIDIEvent>& events, uint32_t patternLengthTicks);
    void clearPattern();

    // Chiamare all'inizio di ogni buffer audio.
    // startSample = sample assoluto di inizio buffer.
    // bufferSize  = dimensione buffer in samples.
    // RT-safe: popola outBuffer fino a MAX_EVENTS_PER_BUFFER.
    // Eventi in eccesso vengono droppati — mai overflow.
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.5 e 2.8; seguito 1, par. 1.1). Alle due righe
    // qui sopra si aggiunge: il buffer esce vuoto (outBuffer.count 0) se i campioni per tick non stanno fra il
    // più piccolo e il più grande valore del dominio (EngineDomain.h), o se il tick d'inizio del buffer non sta
    // sotto la soglia di EngineDomain.h (2^63); e i cicli interni hanno un numero massimo di giri calcolato prima
    // di cominciare (MIDISequencer.cpp). Dentro il dominio nessuna delle tre cose scatta, e gli eventi sono quelli
    // di prima.
    void processBuffer(uint64_t startSample,
                       uint32_t bufferSize,
                       ScheduledEventBuffer& outBuffer);

    // === AGGIUNTO 6C — Link phase sync ===
    // RT-safe. Chiamare DOPO midi_engine_sync_clock, PRIMA di processBuffer.
    double getBeatPosition(uint64_t currentSample) const;
    // Hard sync assoluto. RT-safe, zero-malloc.
    // currentSample = inizio buffer corrente (lastSamplePosition).
    // A445 — un battito non finito o fuori da −1e11…1e11 (EngineDomain.h) è rifiutato senza scrivere niente.
    void setBeatPosition(double targetBeats, uint64_t currentSample);

private:
    double   _bpm;
    double   _sampleRate;
    double   _samplesPerTick; // (sampleRate * 60.0) / (bpm * SEQUENCER_PPQN)

    std::vector<MIDIEvent> _pattern;
    uint32_t _patternLengthTicks = 0;

    void     _recalculate();

    // === AGGIUNTO 6C — Link phase sync ===
    // Virtual sample base offset. RT-safe.
    // Positivo = siamo più avanti nel pattern; negativo = più indietro.
    // Scritto da setBeatPosition, letto in processBuffer e getBeatPosition.
    std::atomic<int64_t> _sampleBaseAdj{0};
    uint64_t _tickToSample(uint64_t absoluteTick) const;
    // Formula: (uint64_t)((double)tick * _samplesPerTick)
    // Double precision — zero drift accumulato.
};
