// === A452 · FASE 1 (07/12/2026) — GLI ESITI DEL SEQUENCER E IL SUO COSTRUTTORE (mandato A452, B.1, B.10 e par. 5 a) ===
// setBPM e setSampleRate del sequencer MIDI rendono un esito: false per un valore fuori dal dominio del motore
// (EngineDomain.h: il tempo 20...999 BPM, la frequenza 1000...1000000 Hz), senza scrivere niente; true per un valore
// dentro, estremi compresi, scrivendo come prima. I valori fuori dominio sono quelli del banco di A445
// (tests/test_engine_domain_sequencer.cpp). Il modo e' lo stesso gemello: due sequencer con la stessa storia, uno
// riceve la chiamata; poi la posizione letta in sei campioni e sei buffer consecutivi si confrontano.
// In piu': il costruttore nasce a 120 e 48000 come prima (da A452 li legge da EngineDomain.h).
// Gli oracoli non usano l'esito per decidere che cosa aspettarsi: l'atteso e' scritto valore per valore.
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#ifdef NDEBUG
#error "test_engine_esiti_sequencer: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
#endif

#include "MIDISequencer.h"
#include "EngineDomain.h"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits>
#include <vector>

// Solo per una compilazione locale su Windows con la CRT di debug di MSVC (vedi tests/test_engine_domain_dsp.cpp).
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

struct Valore { const char* nome; double v; };

MIDIEvent nota(uint32_t tick, uint8_t stato, uint8_t altezza, uint8_t forza) {
    MIDIEvent e;
    e.tick = tick;
    e.data[0] = stato; e.data[1] = altezza; e.data[2] = forza;
    e.length = 3;
    return e;
}

// Un motivo di una battuta in 4/4 (3840 tick): una nota su ogni battito.
std::vector<MIDIEvent> motivo() {
    return { nota(0, 0x90, 36, 127), nota(960, 0x90, 38, 100), nota(1920, 0x90, 36, 110), nota(2880, 0x90, 38, 90) };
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
ScheduledEventBuffer gA;
ScheduledEventBuffer gB;

// La stessa storia per i due gemelli: solo chiamate dentro il dominio (senza leggerne l'esito, come i banchi di prima).
const int kStati = 2;
void storia(int stato, MIDISequencer& s) {
    if (stato == 0) {          // come nasce, con un motivo
        s.setPattern(motivo(), 3840);
    } else {                   // 333,3 a 44100 con una posizione gia' messa
        s.setSampleRate(44100.0);
        s.setBPM(333.3);
        s.setBeatPosition(7.25, 1024);
        s.setPattern(motivo(), 3840);
    }
}

// Confronta i due gemelli: la posizione letta in sei campioni e sei buffer consecutivi da 512.
bool gemelliUguali(MIDISequencer& a, MIDISequencer& b) {
    const uint64_t campioni[6] = { 0, 1, 511, 512, 48000, 4147200000ull };
    for (uint64_t c : campioni) {
        if (a.getBeatPosition(c) != b.getBeatPosition(c)) return false;
    }
    for (int k = 0; k < 6; ++k) {
        a.processBuffer((uint64_t)k * 512, 512, gA);
        b.processBuffer((uint64_t)k * 512, 512, gB);
        if (!stessoBuffer(gA, gB)) return false;
    }
    return true;
}

template <typename F>
int provaUnaFunzione(const char* funzione, const Valore* fuori, int quantiFuori, const Valore* dentro, int quantiDentro,
                     F chiamataCon) {
    int chiamate = 0;
    for (int q = 0; q < quantiFuori; ++q) {
        for (int stato = 0; stato < kStati; ++stato) {
            MIDISequencer a, b;
            storia(stato, a);
            storia(stato, b);
            const bool esito = chiamataCon(b, fuori[q].v);
            const bool uguali = gemelliUguali(a, b);
            std::printf("  %-14s fuori  %-12s stato:%d esito:%d diverso:%d\n", funzione, fuori[q].nome, stato,
                        esito ? 1 : 0, uguali ? 0 : 1);
            assert(!esito && "un valore fuori dominio rende «rifiutato»");
            assert(uguali && "la chiamata rifiutata non scrive niente");
            ++chiamate;
        }
    }
    for (int q = 0; q < quantiDentro; ++q) {
        for (int stato = 0; stato < kStati; ++stato) {
            MIDISequencer a, b;
            storia(stato, a);
            storia(stato, b);
            const bool esito = chiamataCon(b, dentro[q].v);
            const bool uguali = gemelliUguali(a, b);
            std::printf("  %-14s dentro %-12s stato:%d esito:%d diverso:%d\n", funzione, dentro[q].nome, stato,
                        esito ? 1 : 0, uguali ? 0 : 1);
            assert(esito && "un valore dentro il dominio rende «accettato»");
            assert(!uguali && "la chiamata accettata scrive: il gemello la vede");
            ++chiamate;
        }
    }
    return chiamate;
}

void test_il_tempo_del_sequencer_rende_l_esito() {
    const Valore tempiFuori[] = { { "0", 0.0 }, { "-0", -0.0 }, { "-1", -1.0 }, { "19.999", 19.999 },
                                  { "999.001", 999.001 }, { "1e9", 1e9 }, { "1e19", 1e19 }, { "max", kMaxFinito },
                                  { "+inf", kInf }, { "-inf", -kInf }, { "NaN", kNaN } };
    // dentro: i due estremi e un valore in mezzo (diverso dai tempi dei due stati, 120 e 333,3)
    const Valore tempiDentro[] = { { "20", engine_domain::kMinTempoBPM }, { "999", engine_domain::kMaxTempoBPM },
                                   { "121", 121.0 } };
    assert(tempiDentro[0].v == 20.0 && tempiDentro[1].v == 999.0);
    const int chiamate = provaUnaFunzione("setBPM", tempiFuori, 11, tempiDentro, 3,
                                          [](MIDISequencer& s, double v) { return s.setBPM(v); });
    assert(chiamate == (11 + 3) * kStati);
    std::printf("PASS test_il_tempo_del_sequencer_rende_l_esito (chiamate:%d)\n", chiamate);
}

void test_la_frequenza_del_sequencer_rende_l_esito() {
    const Valore frequenzeFuori[] = { { "0", 0.0 }, { "-48000", -48000.0 }, { "999.999", 999.999 },
                                      { "1000000.001", 1000000.001 }, { "1e19", 1e19 }, { "+inf", kInf },
                                      { "-inf", -kInf }, { "NaN", kNaN } };
    // dentro: i due estremi e un valore in mezzo (diverso dalle frequenze dei due stati, 48000 e 44100)
    const Valore frequenzeDentro[] = { { "1000", engine_domain::kMinSampleRateHz },
                                       { "1000000", engine_domain::kMaxSampleRateHz }, { "44000", 44000.0 } };
    assert(frequenzeDentro[0].v == 1000.0 && frequenzeDentro[1].v == 1000000.0);
    const int chiamate = provaUnaFunzione("setSampleRate", frequenzeFuori, 8, frequenzeDentro, 3,
                                          [](MIDISequencer& s, double v) { return s.setSampleRate(v); });
    assert(chiamate == (8 + 3) * kStati);
    std::printf("PASS test_la_frequenza_del_sequencer_rende_l_esito (chiamate:%d)\n", chiamate);
}

// B.10 — il sequencer nasce a 120 e 48000 come prima. A 120 e 48000 un tick dura 25 campioni esatti
// (48000 * 60 / (120 * 960)): il campione 48000 e' il battito 2, senza arrotondamenti. Per distinguere i due
// valori (un'altra coppia con lo stesso rapporto darebbe lo stesso battito) si cambia il solo tempo a 60: con la
// frequenza di nascita a 48000 un tick dura 50 campioni e il campione 48000 e' il battito 1.
void test_il_sequencer_nasce_a_120_e_48000() {
    assert(engine_domain::kFallbackTempoBPM == 120.0);
    assert(engine_domain::kFallbackSampleRateHz == 48000.0);
    MIDISequencer s;
    assert(s.getBeatPosition(0) == 0.0);
    assert(s.getBeatPosition(48000) == 2.0);
    assert(s.getBeatPosition(24000) == 1.0);
    const bool esito = s.setBPM(60.0);
    assert(esito);
    assert(s.getBeatPosition(48000) == 1.0);
    // e un sequencer appena nato e' uguale a uno a cui si danno 120 e 48000 a mano
    MIDISequencer a, b;
    a.setPattern(motivo(), 3840);
    b.setPattern(motivo(), 3840);
    const bool esitoFrequenza = b.setSampleRate(48000.0);
    const bool esitoTempo = b.setBPM(120.0);
    assert(esitoFrequenza && esitoTempo);
    assert(gemelliUguali(a, b));
    std::printf("PASS test_il_sequencer_nasce_a_120_e_48000\n");
}

struct Test { const char* nome; void (*f)(); };
const Test kTests[] = {
    { "tempo",     test_il_tempo_del_sequencer_rende_l_esito },
    { "frequenza", test_la_frequenza_del_sequencer_rende_l_esito },
    { "nascita",   test_il_sequencer_nasce_a_120_e_48000 },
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
        std::printf("FAIL test_engine_esiti_sequencer: nessun test col nome chiesto\n");
        return 1;
    }
    if (argc == 1) std::printf("\nALL TESTS PASSED (test_engine_esiti_sequencer)\n");
    return 0;
}
