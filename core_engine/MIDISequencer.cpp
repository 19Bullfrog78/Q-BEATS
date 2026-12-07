#include "MIDISequencer.h"
#include "EngineDomain.h"
#include <algorithm>
#include <cmath>
#include <atomic>

namespace {

// === A445 (parte 2, par. 2.5) — il tetto dei giri dei cicli di processBuffer ===
// I tre cicli di processBuffer (i clock, i giri del motivo, gli eventi del motivo) hanno un numero massimo di
// giri calcolato PRIMA del ciclo, da valori che il ciclo non cambia: la lunghezza del buffer, i campioni per
// tick, la lunghezza del motivo in tick e il numero dei suoi eventi. Dentro il dominio il tetto non scatta mai:
// il ciclo esce prima, dalla sua condizione di sempre, e il risultato è quello di prima, evento per evento.
//
// Il conto. La finestra del buffer è lunga al più bufferSize campioni virtuali, cioè bufferSize /
// _samplesPerTick tick. Il primo tick dei cicli non sta più di 2049,001 tick sotto l'inizio esatto della
// finestra, e ogni tick che sta almeno 2048,001 tick sopra la fine esatta cade di sicuro oltre la fine: sono
// gli errori d'arrotondamento dei due conti in virgola mobile (da intero a double, poi il prodotto o il
// quoziente: 2^-52 in tutto), che per un tick sotto 2^63 — lo tiene la soglia qui sotto — valgono al più 2048
// tick, più uno per la parte intera. Quindi il ciclo dei clock non passa mai (bufferSize / _samplesPerTick +
// 4097,002) tick oltre il suo primo. Il ciclo dei giri del motivo comincia in più fino a una lunghezza del
// motivo sotto il tick d'inizio: lo dice il commento accanto al suo tetto, e lo coprono i giri di kExtraTurns.
// kTickSlack è 8192, il doppio abbondante; kExtraTurns copre il giro che esce, gli
// arrotondamenti del quoziente e la parte intera. La prova intera è nel referto di A445 parte 2.
constexpr double   kTickSlack  = 8192.0;
constexpr uint64_t kExtraTurns = 4;

}  // namespace

// A452 (mandato A452, B.10) — il tempo e la frequenza di nascita si leggono da EngineDomain.h (kFallbackTempoBPM
// e kFallbackSampleRateHz: 120 e 48000, gli stessi valori che fino ad A452 erano scritti qui a mano). Nessun cambio
// di comportamento.
MIDISequencer::MIDISequencer()
    : _bpm(engine_domain::kFallbackTempoBPM)
    , _sampleRate(engine_domain::kFallbackSampleRateHz)
    , _samplesPerTick(0.0)
{
    _recalculate();
}

// A452 (mandato A452, B.1) — i due setter rendono l'esito: true = accettato (hanno scritto come prima), false =
// rifiutato (niente scritto, come prima).
bool MIDISequencer::setBPM(double bpm) {
    // A445 (parte 2, par. 2.5) — il sequencer rifiuta un tempo fuori dal dominio del motore (EngineDomain.h:
    // 20…999 BPM, il tetto di Link) senza scrivere niente: _bpm, _sampleRate e _samplesPerTick restano com'erano.
    // Prima un tempo enorme o nullo portava _samplesPerTick a zero o fuori misura, e il ciclo dei clock di
    // processBuffer non finiva più: audioQueue restava bloccata e l'audio taceva (referto A440, par. 4 c, R5).
    // Solo due confronti di un double; con NaN sono falsi, quindi NaN è rifiutato.
    if (!engine_domain::isTempoInDomain(bpm)) return false;
    _bpm = bpm;
    _recalculate();
    return true;
}

bool MIDISequencer::setSampleRate(double sampleRate) {
    // A445 (parte 2, par. 2.5) — lo stesso per la frequenza (EngineDomain.h: 1000…1000000 Hz): una frequenza
    // fuori dominio non scrive niente.
    if (!engine_domain::isSampleRateInDomain(sampleRate)) return false;
    _sampleRate = sampleRate;
    _recalculate();
    return true;
}

void MIDISequencer::_recalculate() {
    // Questa è la formula centrale del sequencer.
    // Usa double per mantenere precisione sub-sample.
    // A445 — l'espressione di sempre, (sampleRate * 60.0) / (bpm * PPQN), ora scritta una volta sola in
    // EngineDomain.h: con la stessa si calcolano il valore più piccolo e il più grande che il dominio permette
    // (la guardia in testa a processBuffer).
    _samplesPerTick = engine_domain::samplesPerTick(_sampleRate, _bpm, (double)SEQUENCER_PPQN);
}

void MIDISequencer::setSamplesPerTickForTesting(double samplesPerTick) {
    // A445 — SOLO per i banchi (core_engine/tests): scrive _samplesPerTick scavalcando le guardie di setBPM e
    // di setSampleRate, per provare la guardia in testa e la soglia di processBuffer, che dall'esterno le
    // guardie dei setter rendono irraggiungibili. Nessun'altra guardia è scavalcata.
    _samplesPerTick = samplesPerTick;
}

double MIDISequencer::getBeatPosition(uint64_t currentSample) const {
    if (_samplesPerTick <= 0.0) return 0.0;
    int64_t adj = _sampleBaseAdj.load(std::memory_order_relaxed);
    int64_t virtSample = (int64_t)currentSample + adj;
    if (virtSample < 0) virtSample = 0;
    return ((double)virtSample / _samplesPerTick) / (double)SEQUENCER_PPQN;
}

void MIDISequencer::setBeatPosition(double targetBeats, uint64_t currentSample) {
    // A445 (parte 2, par. 2.5; seguito 1, par. 1.1) — un battito non finito o fuori da −1e11…1e11
    // (EngineDomain.h) non scrive niente: prima un battito enorme arrivava alla conversione a int64_t qui
    // sotto fuori dal campo (non definita). Il battito negativo resta accettato, come sempre.
    if (!engine_domain::isSequencerBeatInDomain(targetBeats)) return;
    if (_samplesPerTick <= 0.0) return;
    // Al campione currentSample vogliamo essere a targetBeats.
    // virtual sample target = targetBeats * PPQN * samplesPerTick
    double targetVirtSample = targetBeats * (double)SEQUENCER_PPQN * _samplesPerTick;
    _sampleBaseAdj.store(
        (int64_t)targetVirtSample - (int64_t)currentSample,
        std::memory_order_relaxed);
}

uint64_t MIDISequencer::_tickToSample(uint64_t absoluteTick) const {
    // Conversione diretta tick→sample via floating point.
    // NON accumulare sample per sample: calcolare sempre da tick assoluto
    // per evitare drift cumulativo.
    return (uint64_t)((double)absoluteTick * _samplesPerTick);
}

void MIDISequencer::setPattern(const std::vector<MIDIEvent>& events, uint32_t patternLengthTicks) {
    _pattern = events;
    std::sort(_pattern.begin(), _pattern.end(), [](const MIDIEvent& a, const MIDIEvent& b) {
        return a.tick < b.tick;
    });
    _patternLengthTicks = patternLengthTicks;
}

void MIDISequencer::clearPattern() {
    _pattern.clear();
    _patternLengthTicks = 0;
}

// Implementazioni rimosse: la logica usa solo _pattern e F8


void MIDISequencer::processBuffer(uint64_t startSample,
                                   uint32_t bufferSize,
                                   ScheduledEventBuffer& outBuffer) {
    outBuffer.count = 0;
    // A445 (parte 2, par. 2.5) — LA GUARDIA IN TESTA, prima di ogni conversione a intero: se _samplesPerTick
    // non sta fra il valore più piccolo e il più grande che il dominio permette (EngineDomain.h), il buffer
    // esce vuoto (outBuffer.count è 0 dalla riga sopra). Con le guardie di setBPM e di setSampleRate non
    // scatta mai: è la difesa se un giorno una strada nuova le aggira, e tiene fuori anche lo zero, NaN e gli
    // infiniti. Solo due confronti di un double.
    if (!engine_domain::isSamplesPerTickInDomain(_samplesPerTick, (double)SEQUENCER_PPQN)) return;
    uint64_t endSample = startSample + (uint64_t)bufferSize;

    // === MODIFICATO 6C — virtual sample space per Link phase sync ===
    // _sampleBaseAdj sposta la finestra nel dominio virtuale.
    // Tutti i calcoli tick/pattern avvengono in spazio virtuale;
    // i samplePosition emessi vengono riconvertiti in spazio reale.
    int64_t adj = _sampleBaseAdj.load(std::memory_order_relaxed);
    int64_t virtStartI = (int64_t)startSample + adj;
    int64_t virtEndI   = (int64_t)endSample   + adj;
    if (virtEndI <= 0) return; // buffer completamente prima del tempo virtuale
    if (virtStartI < 0) virtStartI = 0;
    uint64_t vStart = (uint64_t)virtStartI;
    uint64_t vEnd   = (uint64_t)virtEndI;

    // A445 (seguito 1, par. 1.1) — LA SOGLIA, prima della conversione del tick d'inizio: _sampleBaseAdj può
    // essere stato scritto da setBeatPosition con campioni per tick diversi da quelli di adesso (setBPM e
    // setSampleRate non lo riscrivono), e il quoziente qui sotto può allora uscire dal campo dell'intero senza
    // segno a 64 bit (conversione non definita). Se il quoziente non sta sotto la soglia (EngineDomain.h: 2^63)
    // il buffer esce vuoto (outBuffer.count è 0). Dentro il dominio il quoziente non passa 4,7952e18, quindi
    // non scatta mai. La divisione è quella di sempre, fatta una volta sola; il confronto è scritto in modo
    // che NaN sia rifiutato.
    const double startTickExact = (double)vStart / _samplesPerTick;
    if (!engine_domain::isSequencerStartTickInRange(startTickExact)) return;
    uint64_t startTick      = (uint64_t)startTickExact;
    uint64_t firstClockTick = ((startTick + 39) / 40) * 40;

    // A445 (parte 2, par. 2.5) — il tetto dei giri (il conto è in testa al file): quanti tick, al più, i cicli
    // possono percorrere oltre il primo. bufferSize e _samplesPerTick non cambiano nei cicli; dopo la guardia
    // in testa il quoziente è finito e sta nel campo dell'intero (al più 4294967295 / 0,0625… ≈ 6,9e10).
    const double   maxWindowTicks = (double)bufferSize / _samplesPerTick + kTickSlack;
    const uint64_t maxClockTurns  = (uint64_t)(maxWindowTicks / 40.0) + kExtraTurns;

    uint64_t clockTick = firstClockTick;
    for (uint64_t turn = 0; turn < maxClockTurns; ++turn, clockTick += 40) {
        uint64_t virtSamplePos = _tickToSample(clockTick);
        if (virtSamplePos >= vEnd) break;
        if (virtSamplePos >= vStart) {
            int64_t realSamplePos = (int64_t)virtSamplePos - adj;
            if (realSamplePos < (int64_t)startSample ||
                realSamplePos >= (int64_t)endSample) continue;
            if (outBuffer.count >= MAX_EVENTS_PER_BUFFER) continue;
            ScheduledEvent& se = outBuffer.events[outBuffer.count++];
            se.samplePosition = (uint64_t)realSamplePos;
            se.event.tick     = (uint32_t)clockTick;
            se.event.data[0]  = 0xF8;
            se.event.data[1]  = 0x00;
            se.event.data[2]  = 0x00;
            se.event.length   = 1;
        }
    }

    if (_pattern.empty() || _patternLengthTicks == 0) {
        return;
    }

    uint64_t cycleStartGlobalTick =
        (startTick / _patternLengthTicks) * _patternLengthTicks;

    // A445 — il tetto dei giri del motivo: il primo giro comincia meno di _patternLengthTicks tick sotto il
    // tick d'inizio, e ogni giro avanza di _patternLengthTicks tick. In ogni giro gli eventi sono quelli del
    // motivo, una volta: patternEvents, che il ciclo non cambia.
    const uint64_t maxPatternTurns = (uint64_t)(maxWindowTicks / (double)_patternLengthTicks) + kExtraTurns;
    const size_t   patternEvents   = _pattern.size();

    uint64_t globalCycle = cycleStartGlobalTick;
    for (uint64_t turn = 0; turn < maxPatternTurns; ++turn, globalCycle += _patternLengthTicks) {
        if (_tickToSample(globalCycle) >= vEnd) break;

        for (size_t eventIdx = 0; eventIdx < patternEvents; ++eventIdx) {
            const MIDIEvent& ev = _pattern[eventIdx];
            uint64_t absoluteTick  = globalCycle + ev.tick;
            uint64_t virtSamplePos = _tickToSample(absoluteTick);
            if (virtSamplePos >= vEnd) break;
            if (virtSamplePos >= vStart) {
                int64_t realSamplePos = (int64_t)virtSamplePos - adj;
                if (realSamplePos < (int64_t)startSample ||
                    realSamplePos >= (int64_t)endSample) continue;
                if (outBuffer.count >= MAX_EVENTS_PER_BUFFER) continue;
                ScheduledEvent& se = outBuffer.events[outBuffer.count++];
                se.samplePosition = (uint64_t)realSamplePos;
                se.event = ev;
            }
        }
    }

    std::sort(outBuffer.events, outBuffer.events + outBuffer.count,
              [](const ScheduledEvent& a, const ScheduledEvent& b) {
                  return a.samplePosition < b.samplePosition;
              });
}

