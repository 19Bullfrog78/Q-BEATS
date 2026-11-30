// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — IL SEQUENCER MIDI SUL DOMINIO DEL MOTORE (mandato, par. 5 c) ===
// Due cose:
// 1. le guardie: setBPM, setSampleRate e setBeatPosition rifiutano un valore fuori dal dominio di EngineDomain.h
//    senza cambiare niente (getBeatPosition e processBuffer danno quello di prima: il gemello);
// 2. l'uguaglianza con la funzione di oggi: processBuffer di oggi e' riscritto qui sotto come funzione libera di
//    riferimento, e il processBuffer nuovo (con la guardia in testa, la soglia e il tetto dei giri) deve dare lo
//    stesso outBuffer, evento per evento, su una griglia di tempi, frequenze, lunghezze di buffer, posizioni e
//    motivi, compreso il caso con piu' di MAX_EVENTS_PER_BUFFER eventi e il caso peggiore dentro il dominio (il
//    battito piu' alto scritto col tempo piu' lento alla frequenza piu' alta e letto col tempo piu' veloce alla
//    frequenza piu' bassa: seguito 1 del mandato, par. 1.1).
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#ifdef NDEBUG
#error "test_engine_domain_sequencer: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
#endif

#include "MIDISequencer.h"
#include "EngineDomain.h"

#include <algorithm>
#include <atomic>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits>
#include <memory>
#include <vector>

// Solo per una compilazione locale su Windows con la CRT di debug di MSVC (vedi test_pending_beat_never_past.cpp).
#if defined(_MSC_VER) && defined(_DEBUG)
#include <crtdbg.h>
static void assertSuStderr() {
    _CrtSetReportMode(_CRT_ASSERT, _CRTDBG_MODE_FILE);
    _CrtSetReportFile(_CRT_ASSERT, _CRTDBG_FILE_STDERR);
    _CrtSetReportMode(_CRT_ERROR, _CRTDBG_MODE_FILE);
    _CrtSetReportFile(_CRT_ERROR, _CRTDBG_FILE_STDERR);
    _set_abort_behavior(0, _WRITE_ABORT_MSG | _CALL_REPORTFAULT);
}
#else
static void assertSuStderr() {}
#endif

namespace {

const double kNaN = std::numeric_limits<double>::quiet_NaN();
const double kInf = std::numeric_limits<double>::infinity();
const double kMaxFinito = std::numeric_limits<double>::max();
const double kTetto = engine_domain::kMaxBeat;                       // 1e11
const double kSopraIlTetto = std::nextafter(kTetto, kInf);           // 1e11 piu' il passo di un double
const double kSottoIlFondo = std::nextafter(-kTetto, -kInf);         // -1e11 meno il passo di un double

// La posa: la chiamata setBeatPosition(battito, campione), col tempo e la frequenza in vigore in quel momento
// (possono essere diversi da quelli con cui poi si legge il buffer).
struct Posa { bool cE; double battito; uint64_t campione; double tempo; double frequenza; };

// ─────────────────────────────────────────────────────────────────────────────────────────────────────────────
// IL RIFERIMENTO: processBuffer di oggi.
// PROVENIENZA: core_engine/MIDISequencer.cpp:71-140 @ 9c0cda8bec1ee727361a39ee5fc5c5bcce9ed29e (il commit prima di
// A445 parte 2), con le stesse righe e gli stessi tipi; i campi privati del sequencer (MIDISequencer.h, «private:»)
// arrivano come argomenti, calcolati con le stesse espressioni di quel commit:
//   :27     _samplesPerTick = (_sampleRate * 60.0) / (_bpm * (double)SEQUENCER_PPQN);
//   :42-45  double targetVirtSample = targetBeats * (double)SEQUENCER_PPQN * _samplesPerTick;
//           _sampleBaseAdj.store((int64_t)targetVirtSample - (int64_t)currentSample, …);
//   :52     return (uint64_t)((double)absoluteTick * _samplesPerTick);
//   :55-61  il motivo ordinato per tick con std::sort (setPattern).
// In piu' rispetto all'elenco del mandato, la posa porta il tempo e la frequenza con cui e' stata scritta (seguito
// 1, par. 1.1: «scritto con un tempo e una frequenza, letto con altri»). I due cicli qui NON hanno tetto, come
// nel commit di provenienza: dentro il dominio finiscono da soli.
// ─────────────────────────────────────────────────────────────────────────────────────────────────────────────
void processBufferDiOggi(double bpm, double sampleRate, const Posa& posa,
                         const std::vector<MIDIEvent>& motivo, uint32_t lunghezzaMotivo,
                         uint64_t startSample, uint32_t bufferSize, ScheduledEventBuffer& outBuffer) {
    // :27
    const double _samplesPerTick = (sampleRate * 60.0) / (bpm * (double)SEQUENCER_PPQN);
    // :42-45, coi campioni per tick del momento della posa
    std::atomic<int64_t> _sampleBaseAdj{0};
    if (posa.cE) {
        const double samplesPerTickDellaPosa = (posa.frequenza * 60.0) / (posa.tempo * (double)SEQUENCER_PPQN);
        double targetVirtSample = posa.battito * (double)SEQUENCER_PPQN * samplesPerTickDellaPosa;
        _sampleBaseAdj.store(
            (int64_t)targetVirtSample - (int64_t)posa.campione,
            std::memory_order_relaxed);
    }
    // :55-61
    std::vector<MIDIEvent> _pattern = motivo;
    std::sort(_pattern.begin(), _pattern.end(), [](const MIDIEvent& a, const MIDIEvent& b) {
        return a.tick < b.tick;
    });
    const uint32_t _patternLengthTicks = lunghezzaMotivo;
    // :52
    auto _tickToSample = [&](uint64_t absoluteTick) -> uint64_t {
        return (uint64_t)((double)absoluteTick * _samplesPerTick);
    };

    // :71-140
    outBuffer.count = 0;
    uint64_t endSample = startSample + (uint64_t)bufferSize;

    int64_t adj = _sampleBaseAdj.load(std::memory_order_relaxed);
    int64_t virtStartI = (int64_t)startSample + adj;
    int64_t virtEndI   = (int64_t)endSample   + adj;
    if (virtEndI <= 0) return; // buffer completamente prima del tempo virtuale
    if (virtStartI < 0) virtStartI = 0;
    uint64_t vStart = (uint64_t)virtStartI;
    uint64_t vEnd   = (uint64_t)virtEndI;

    uint64_t startTick      = (uint64_t)((double)vStart / _samplesPerTick);
    uint64_t firstClockTick = ((startTick + 39) / 40) * 40;

    for (uint64_t clockTick = firstClockTick; ; clockTick += 40) {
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

    for (uint64_t globalCycle = cycleStartGlobalTick; ; globalCycle += _patternLengthTicks) {
        if (_tickToSample(globalCycle) >= vEnd) break;

        for (const auto& ev : _pattern) {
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

// ─────────────────────────── i motivi ───────────────────────────

MIDIEvent nota(uint32_t tick, uint8_t stato, uint8_t n, uint8_t vel) {
    MIDIEvent ev;
    ev.tick = tick; ev.data[0] = stato; ev.data[1] = n; ev.data[2] = vel; ev.length = 3;
    return ev;
}

// Un motivo normale: una battuta di 4/4 (3840 tick), otto eventi, dati in ordine sparso (setPattern li ordina).
std::vector<MIDIEvent> motivoNormale() {
    return { nota(960, 0x90, 62, 100), nota(0, 0x90, 60, 110), nota(2880, 0x90, 65, 90), nota(1920, 0x90, 64, 100),
             nota(480, 0x80, 60, 0), nota(1440, 0x80, 62, 0), nota(2400, 0x80, 64, 0), nota(3360, 0x80, 65, 0) };
}
// Un motivo lungo 1 tick con piu' eventi (tutti al tick 0): a ogni tick del buffer tre eventi.
std::vector<MIDIEvent> motivoDiUnTick() {
    return { nota(0, 0x90, 36, 127), nota(0, 0x90, 38, 100), nota(0, 0x80, 36, 0) };
}

bool stessoBuffer(const ScheduledEventBuffer& a, const ScheduledEventBuffer& b) {
    if (a.count != b.count) return false;
    for (uint32_t i = 0; i < a.count; ++i) {
        const ScheduledEvent& x = a.events[i];
        const ScheduledEvent& y = b.events[i];
        if (x.samplePosition != y.samplePosition || x.event.tick != y.event.tick || x.event.length != y.event.length
            || x.event.data[0] != y.event.data[0] || x.event.data[1] != y.event.data[1]
            || x.event.data[2] != y.event.data[2]) return false;
    }
    return true;
}

// I due buffer d'uscita stanno fuori dallo stack (4 KB l'uno).
ScheduledEventBuffer gNuovo;
ScheduledEventBuffer gDiOggi;

// ─────────────────────────── 1: le guardie (il gemello) ───────────────────────────

struct Valore { const char* nome; double v; };
enum GuardiaSeq { kSSetBPM, kSSetSampleRate, kSSetBeatPosition, kGuardieSeq };
const char* const kNomeGuardiaSeq[kGuardieSeq] = { "setBPM", "setSampleRate", "setBeatPosition" };

void chiamaSeq(MIDISequencer& s, int guardia, double v) {
    switch (guardia) {
    case kSSetBPM:        s.setBPM(v); break;
    case kSSetSampleRate: s.setSampleRate(v); break;
    default:              s.setBeatPosition(v, 2048); break;
    }
}

// La stessa storia per i due gemelli: solo chiamate dentro il dominio.
void storiaSeq(int stato, MIDISequencer& s) {
    if (stato == 0) {          // come nasce: 120 e 48000, con un motivo
        s.setPattern(motivoNormale(), 3840);
    } else {                   // 333,3 a 44100 con una posizione gia' messa e il motivo di un tick
        s.setSampleRate(44100.0);
        s.setBPM(333.3);
        s.setBeatPosition(7.25, 1024);
        s.setPattern(motivoDiUnTick(), 1);
    }
}

// Confronta i due gemelli: la posizione letta in sei campioni e sei buffer consecutivi da 512.
bool gemelliUguali(MIDISequencer& a, MIDISequencer& b, long long& eventi) {
    const uint64_t campioni[6] = { 0, 1, 511, 512, 48000, 4147200000ull };
    for (uint64_t c : campioni) {
        if (a.getBeatPosition(c) != b.getBeatPosition(c)) return false;
    }
    for (int k = 0; k < 6; ++k) {
        a.processBuffer((uint64_t)k * 512, 512, gDiOggi);
        b.processBuffer((uint64_t)k * 512, 512, gNuovo);
        if (!stessoBuffer(gDiOggi, gNuovo)) return false;
        eventi += gNuovo.count;
    }
    return true;
}

void test_le_guardie_del_sequencer_rifiutano_senza_cambiare_niente() {
    // i valori del par. 5 a): il tempo, la frequenza; per il battito -1e11 meno un passo, 1e11 piu' un passo, 1e19
    const Valore tempiFuori[] = { { "0", 0.0 }, { "-0", -0.0 }, { "-1", -1.0 }, { "19.999", 19.999 },
                                  { "999.001", 999.001 }, { "1e9", 1e9 }, { "1e19", 1e19 }, { "max", kMaxFinito },
                                  { "+inf", kInf }, { "-inf", -kInf }, { "NaN", kNaN } };
    const Valore frequenzeFuori[] = { { "0", 0.0 }, { "-48000", -48000.0 }, { "999.999", 999.999 },
                                      { "1000000.001", 1000000.001 }, { "1e19", 1e19 }, { "+inf", kInf },
                                      { "-inf", -kInf }, { "NaN", kNaN } };
    const Valore battitiFuori[] = { { "-1e11-passo", kSottoIlFondo }, { "1e11+passo", kSopraIlTetto }, { "1e12", 1e12 },
                                    { "-1e12", -1e12 }, { "1e19", 1e19 }, { "-1e19", -1e19 }, { "+inf", kInf },
                                    { "-inf", -kInf }, { "NaN", kNaN } };
    assert(kSopraIlTetto > kTetto && kSottoIlFondo < -kTetto);
    int chiamate = 0;
    long long eventi = 0;
    for (int guardia = 0; guardia < kGuardieSeq; ++guardia) {
        const Valore* valori = (guardia == kSSetBPM) ? tempiFuori : (guardia == kSSetSampleRate) ? frequenzeFuori : battitiFuori;
        const int quanti = (guardia == kSSetBPM) ? 11 : (guardia == kSSetSampleRate) ? 8 : 9;
        for (int q = 0; q < quanti; ++q) {
            for (int stato = 0; stato < 2; ++stato) {
                MIDISequencer a, b;
                storiaSeq(stato, a);
                storiaSeq(stato, b);
                chiamaSeq(b, guardia, valori[q].v);
                const bool uguali = gemelliUguali(a, b, eventi);
                if (!uguali) std::printf("  DIVERSO %s %s stato:%d\n", kNomeGuardiaSeq[guardia], valori[q].nome, stato);
                assert(uguali && "la chiamata rifiutata non cambia niente");
                ++chiamate;
            }
        }
    }
    std::printf("  sequencer, fuori dominio: %d chiamate rifiutate, eventi confrontati:%lld\n", chiamate, eventi);
    assert(chiamate == (11 + 8 + 9) * 2 && eventi > 1000);
    // il controllo positivo: una chiamata accettata si vede (se no «niente cambia» non proverebbe niente)
    const double dentro[kGuardieSeq] = { 121.0, 44000.0, 3.5 };
    for (int guardia = 0; guardia < kGuardieSeq; ++guardia) {
        MIDISequencer a, b;
        storiaSeq(0, a);
        storiaSeq(0, b);
        chiamaSeq(b, guardia, dentro[guardia]);
        long long scarto = 0;
        assert(!gemelliUguali(a, b, scarto) && "una chiamata accettata si deve vedere");
    }
    // gli estremi entrano: 20, 999, 1000, 1000000, -1e11, 1e11 (che cosa fa il sequencer dopo lo prova la griglia)
    {
        MIDISequencer a, b;
        b.setBPM(20.0);             long long s = 0; assert(!gemelliUguali(a, b, s));
        b.setBPM(999.0);            assert(!gemelliUguali(a, b, s));
        b.setBPM(120.0);            assert(gemelliUguali(a, b, s));
        b.setSampleRate(1000.0);    assert(!gemelliUguali(a, b, s));
        b.setSampleRate(1000000.0); assert(!gemelliUguali(a, b, s));
        b.setSampleRate(48000.0);   assert(gemelliUguali(a, b, s));
        b.setBeatPosition(kTetto, 0);
        assert(b.getBeatPosition(0) == kTetto);
        b.setBeatPosition(-kTetto, 0);
        assert(b.getBeatPosition(0) == 0.0);           // la posizione virtuale negativa si legge 0, come sempre
        assert(b.getBeatPosition(4147200000ull) != a.getBeatPosition(4147200000ull));
    }
    std::printf("PASS test_le_guardie_del_sequencer_rifiutano_senza_cambiare_niente\n");
}

// ─────────────────────────── 2: l'uguaglianza con la funzione di oggi ───────────────────────────

struct ContoGriglia { long long casi; long long buffer; long long eventi; long long pieni; long long vuoti; };

// Un caso: il sequencer nuovo riceve le stesse chiamate che il riferimento riceve come argomenti; poi sei buffer
// consecutivi da `bufferSize` a partire da `base`.
void unCaso(double tempo, double frequenza, const Posa& posa, int qualeMotivo, uint32_t bufferSize, uint64_t base,
            ContoGriglia& conto) {
    std::vector<MIDIEvent> motivo;
    uint32_t lunghezza = 0;
    if (qualeMotivo == 1) { motivo = motivoNormale(); lunghezza = 3840; }
    if (qualeMotivo == 2) { motivo = motivoDiUnTick(); lunghezza = 1; }

    MIDISequencer seq;
    if (posa.cE) {
        seq.setSampleRate(posa.frequenza);
        seq.setBPM(posa.tempo);
        seq.setBeatPosition(posa.battito, posa.campione);
    }
    seq.setSampleRate(frequenza);
    seq.setBPM(tempo);
    if (qualeMotivo != 0) seq.setPattern(motivo, lunghezza);

    ++conto.casi;
    for (int k = 0; k < 6; ++k) {
        const uint64_t startSample = base + (uint64_t)k * bufferSize;
        gNuovo.count = 77;      // processBuffer deve azzerarlo da se'
        gDiOggi.count = 77;
        seq.processBuffer(startSample, bufferSize, gNuovo);
        processBufferDiOggi(tempo, frequenza, posa, motivo, lunghezza, startSample, bufferSize, gDiOggi);
        if (!stessoBuffer(gNuovo, gDiOggi)) {
            std::printf("  DIVERSO tempo:%.17g frequenza:%.17g posa:%d battito:%.17g motivo:%d buffer:%u base:%llu k:%d "
                        "nuovo:%u oggi:%u\n", tempo, frequenza, posa.cE ? 1 : 0, posa.battito, qualeMotivo, bufferSize,
                        (unsigned long long)base, k, gNuovo.count, gDiOggi.count);
        }
        assert(stessoBuffer(gNuovo, gDiOggi) && "il processBuffer nuovo da' lo stesso outBuffer di quello di oggi");
        ++conto.buffer;
        conto.eventi += gNuovo.count;
        if (gNuovo.count == MAX_EVENTS_PER_BUFFER) ++conto.pieni;
        if (gNuovo.count == 0) ++conto.vuoti;
    }
}

void test_il_processBuffer_nuovo_e_uguale_a_quello_di_oggi() {
    const double tempi[]     = { 20.0, 20.5, 60.0, 120.0, 121.0, 333.3, 500.0, 999.0 };
    const double frequenze[] = { 1000.0, 8000.0, 44100.0, 48000.0, 96000.0, 1000000.0 };
    // le lunghezze: 512 (l'unica che l'app usa: AudioEngine.swift, `bufferSize`) e 1; in piu' 64 e 2048 agli
    // angoli della griglia, perche' il tetto dei giri dipende dalla lunghezza
    const uint32_t lunghezzeTutte[]  = { 512, 1 };
    const uint32_t lunghezzeAngoli[] = { 64, 2048 };
    const uint64_t basi[] = { 0, 4147200000ull };   // l'inizio e 24 ore a 48000 Hz
    ContoGriglia conto = { 0, 0, 0, 0, 0 };

    for (double tempo : tempi) {
        for (double frequenza : frequenze) {
            // le pose: nessuna; a zero; in avanti (spostamento positivo); indietro (spostamento negativo: i
            // primi buffer stanno prima del tempo virtuale); il battito piu' alto e il piu' basso del dominio
            const Posa pose[] = {
                { false, 0.0, 0, tempo, frequenza },
                { true, 0.0, 0, tempo, frequenza },
                { true, 7.25, 1024, tempo, frequenza },
                { true, -3.5, 0, tempo, frequenza },
                { true, kTetto, 512, tempo, frequenza },
                { true, -kTetto, 512, tempo, frequenza },
            };
            const bool angolo = (tempo == 20.0 || tempo == 999.0) && (frequenza == 1000.0 || frequenza == 48000.0);
            for (const Posa& posa : pose) {
                for (int qualeMotivo = 0; qualeMotivo < 3; ++qualeMotivo) {
                    for (uint64_t base : basi) {
                        for (uint32_t lunghezza : lunghezzeTutte) unCaso(tempo, frequenza, posa, qualeMotivo, lunghezza, base, conto);
                        if (angolo) {
                            for (uint32_t lunghezza : lunghezzeAngoli) unCaso(tempo, frequenza, posa, qualeMotivo, lunghezza, base, conto);
                        }
                    }
                }
            }
        }
    }
    std::printf("  griglia: casi:%lld buffer:%lld eventi:%lld bufferPieni(256):%lld bufferVuoti:%lld\n",
                conto.casi, conto.buffer, conto.eventi, conto.pieni, conto.vuoti);
    assert(conto.casi == 8 * 6 * 6 * 3 * 2 * 2 + 4 * 6 * 3 * 2 * 2);
    assert(conto.eventi > 100000 && conto.vuoti > 0);
    assert(conto.pieni > 0 && "almeno un buffer con piu' di MAX_EVENTS_PER_BUFFER eventi candidati");
    std::printf("PASS test_il_processBuffer_nuovo_e_uguale_a_quello_di_oggi\n");
}

// Il caso con piu' di MAX_EVENTS_PER_BUFFER eventi, guardato da vicino: a 999 BPM e 1000 Hz un buffer da 512
// campioni e' lungo piu' di 8000 tick: piu' di 200 clock e, col motivo di un tick, piu' di 24000 eventi del
// motivo. Oggi entrano i primi 256 in ordine di ciclo (prima i clock, poi il motivo), poi l'ordinamento.
void test_piu_di_256_eventi_i_primi_in_ordine_di_ciclo() {
    const Posa nessuna = { false, 0.0, 0, 999.0, 1000.0 };
    MIDISequencer seq;
    seq.setSampleRate(1000.0);
    seq.setBPM(999.0);
    seq.setPattern(motivoDiUnTick(), 1);
    seq.processBuffer(0, 512, gNuovo);
    processBufferDiOggi(999.0, 1000.0, nessuna, motivoDiUnTick(), 1, 0, 512, gDiOggi);
    assert(gNuovo.count == MAX_EVENTS_PER_BUFFER && gDiOggi.count == MAX_EVENTS_PER_BUFFER);
    assert(stessoBuffer(gNuovo, gDiOggi));
    uint32_t clock = 0, delMotivo = 0;
    for (uint32_t i = 0; i < gNuovo.count; ++i) {
        if (gNuovo.events[i].event.data[0] == 0xF8) ++clock; else ++delMotivo;
    }
    std::printf("  piu' di 256: clock:%u eventi del motivo:%u\n", clock, delMotivo);
    assert(clock > 200 && clock < MAX_EVENTS_PER_BUFFER && delMotivo == MAX_EVENTS_PER_BUFFER - clock);
    std::printf("PASS test_piu_di_256_eventi_i_primi_in_ordine_di_ciclo\n");
}

// Il caso peggiore dentro il dominio (seguito 1, par. 1.1): il battito piu' alto (e il piu' basso) scritto coi
// campioni per tick piu' grandi (1000000 Hz, 20 BPM) e letto coi piu' piccoli (1000 Hz, 999 BPM). Il tick d'inizio
// arriva a 4,7952e18: sotto la soglia (2^63), quindi la soglia non scatta e il tetto dei giri non taglia niente.
void test_il_caso_peggiore_dentro_il_dominio() {
    ContoGriglia conto = { 0, 0, 0, 0, 0 };
    const double sptGrande  = engine_domain::maxSamplesPerTick((double)SEQUENCER_PPQN);
    const double sptPiccolo = engine_domain::minSamplesPerTick((double)SEQUENCER_PPQN);
    const double tickInizio = (kTetto * (double)SEQUENCER_PPQN * sptGrande) / sptPiccolo;
    std::printf("  caso peggiore: campioni per tick %.17g e %.17g, tick d'inizio %.6e, soglia %.6e\n", sptGrande, sptPiccolo,
                tickInizio, engine_domain::kSequencerStartTickLimit);
    assert(sptGrande == 3125.0 && tickInizio > 4.79e18 && tickInizio < 4.80e18);
    assert(tickInizio < engine_domain::kSequencerStartTickLimit);
    const uint32_t lunghezze[] = { 512, 1, 64, 2048 };
    const uint64_t basi[] = { 0, 86400000000ull };   // l'inizio e 24 ore a 1000000 Hz
    for (double battito : { kTetto, -kTetto, 123456789.25 }) {
        const Posa posa = { true, battito, 0, 20.0, 1000000.0 };
        for (int qualeMotivo = 0; qualeMotivo < 3; ++qualeMotivo) {
            for (uint64_t base : basi) {
                for (uint32_t lunghezza : lunghezze) unCaso(999.0, 1000.0, posa, qualeMotivo, lunghezza, base, conto);
            }
        }
    }
    // e il contrario: scritto coi piu' piccoli, letto coi piu' grandi
    for (double battito : { kTetto, -kTetto }) {
        const Posa posa = { true, battito, 0, 999.0, 1000.0 };
        for (int qualeMotivo = 0; qualeMotivo < 3; ++qualeMotivo) {
            for (uint32_t lunghezza : lunghezze) unCaso(20.0, 1000000.0, posa, qualeMotivo, lunghezza, 0, conto);
        }
    }
    std::printf("  caso peggiore: casi:%lld buffer:%lld eventi:%lld bufferPieni(256):%lld bufferVuoti:%lld\n",
                conto.casi, conto.buffer, conto.eventi, conto.pieni, conto.vuoti);
    assert(conto.casi == 3 * 3 * 2 * 4 + 2 * 3 * 4);
    assert(conto.eventi > 1000 && "nel caso peggiore il sequencer nuovo fa uscire gli eventi di oggi, non un buffer vuoto");
    std::printf("PASS test_il_caso_peggiore_dentro_il_dominio\n");
}

// I campioni per tick: gli estremi di EngineDomain.h sono quelli che il sequencer calcola davvero, e ogni valore
// nato dal dominio ci sta dentro (qui una griglia; la prova per ogni valore e' nel referto: la monotonia).
void test_i_campioni_per_tick_del_dominio_stanno_fra_i_due_estremi() {
    const double ppqn = (double)SEQUENCER_PPQN;
    volatile double fMin = 1000.0, fMax = 1000000.0, tMin = 20.0, tMax = 999.0;   // volatile: il conto a runtime
    const double minimo  = (fMin * 60.0) / (tMax * ppqn);
    const double massimo = (fMax * 60.0) / (tMin * ppqn);
    assert(engine_domain::minSamplesPerTick(ppqn) == minimo);
    assert(engine_domain::maxSamplesPerTick(ppqn) == massimo);
    assert(massimo == 3125.0 && minimo > 0.0625 && minimo < 0.0626);
    assert(engine_domain::isSamplesPerTickInDomain(minimo, ppqn) && engine_domain::isSamplesPerTickInDomain(massimo, ppqn));
    assert(!engine_domain::isSamplesPerTickInDomain(std::nextafter(minimo, 0.0), ppqn));
    assert(!engine_domain::isSamplesPerTickInDomain(std::nextafter(massimo, kInf), ppqn));
    long long provati = 0;
    for (int i = 0; i <= 400; ++i) {
        // frequenze e tempi sparsi su tutto il dominio, estremi compresi, piu' i vicini di un passo
        const double f0 = 1000.0 + (1000000.0 - 1000.0) * ((double)i / 400.0) * ((double)i / 400.0);
        for (int j = 0; j <= 400; ++j) {
            const double t0 = 20.0 + (999.0 - 20.0) * ((double)j / 400.0);
            for (double f : { f0, std::nextafter(f0, 1000.0), std::nextafter(f0, 1000000.0) }) {
                for (double t : { t0, std::nextafter(t0, 20.0), std::nextafter(t0, 999.0) }) {
                    assert(engine_domain::isSampleRateInDomain(f) && engine_domain::isTempoInDomain(t));
                    assert(engine_domain::isSamplesPerTickInDomain(engine_domain::samplesPerTick(f, t, ppqn), ppqn));
                    ++provati;
                }
            }
        }
    }
    std::printf("  campioni per tick: minimo %.17g massimo %.17g, valori del dominio provati:%lld\n", minimo, massimo, provati);
    std::printf("PASS test_i_campioni_per_tick_del_dominio_stanno_fra_i_due_estremi\n");
}

struct Test { const char* nome; void (*f)(); };
const Test kTests[] = {
    { "guardie",   test_le_guardie_del_sequencer_rifiutano_senza_cambiare_niente },
    { "griglia",   test_il_processBuffer_nuovo_e_uguale_a_quello_di_oggi },
    { "pieno",     test_piu_di_256_eventi_i_primi_in_ordine_di_ciclo },
    { "peggiore",  test_il_caso_peggiore_dentro_il_dominio },
    { "estremi",   test_i_campioni_per_tick_del_dominio_stanno_fra_i_due_estremi },
};

}  // namespace

// Senza argomenti esegue tutti i test (cosi' lo lancia CTest). Con un nome ne esegue uno solo.
int main(int argc, char** argv) {
    assertSuStderr();
    setvbuf(stdout, nullptr, _IONBF, 0);
    int eseguiti = 0;
    for (const Test& t : kTests) {
        if (argc > 1 && std::strcmp(argv[1], t.nome) != 0) continue;
        t.f();
        ++eseguiti;
    }
    if (eseguiti == 0) {
        std::printf("FAIL test_engine_domain_sequencer: nessun test col nome chiesto\n");
        return 1;
    }
    if (argc == 1) std::printf("\nALL TESTS PASSED (test_engine_domain_sequencer)\n");
    return 0;
}
