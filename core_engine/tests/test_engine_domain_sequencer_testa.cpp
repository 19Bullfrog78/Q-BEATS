// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — LA GUARDIA IN TESTA E LA SOGLIA DI processBuffer ===
// (mandato, par. 5 d; seguito 1, par. 1.1)
// Le guardie di setBPM e di setSampleRate impediscono di arrivare dall'esterno a dei campioni per tick fuori
// dominio: qui li scrive l'ingresso solo per i banchi, MIDISequencer::setSamplesPerTickForTesting, che scavalca
// solo quelle due guardie.
// 1. La guardia in testa: con dei campioni per tick fuori dal dominio (1e-300, 0, NaN, +infinito, 1e300, negativi,
//    appena sotto il minimo, appena sopra il massimo) processBuffer torna subito con outBuffer.count 0.
//    ⚠️ Il caso con 1e-300 e' IL PRIMO, e deve restarlo: senza la guardia in testa e senza il tetto dei giri il
//    ciclo dei clock con 1e-300 non finisce piu' (ogni tick cade al campione 0), senza nessun conto non
//    definito: il banco resta fermo e cade per il tempo massimo di ctest (la proprieta' TIMEOUT in
//    CMakeLists.txt). Con lo 0 o con NaN per primi il banco passerebbe prima da una conversione non definita.
//    Quali casi prova SOLO la guardia in testa (nota del verificatore di A445): 1e-300, 1e300 e i due valori
//    appena fuori dagli estremi. Lo 0, il -0 e NaN li fermerebbe anche la soglia (il quoziente e' NaN, che non
//    sta sotto la soglia); +infinito, -infinito e -25, senza la guardia, passerebbero da un conto non definito.
// 2. La soglia: con la posizione virtuale scritta con dei campioni per tick molto grandi e letta coi piu' piccoli
//    del dominio, il tick d'inizio del buffer supera 2^63: processBuffer torna subito con outBuffer.count 0. Il
//    caso e' scelto con il tick d'inizio fra 2^63 e 2^64: senza il confronto della soglia la conversione sarebbe
//    ancora nel campo dell'intero (nessun conto non definito) e il buffer uscirebbe pieno di eventi, quindi la
//    prova cade in modo netto. Appena sotto la soglia gli eventi escono.
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#ifdef NDEBUG
#error "test_engine_domain_sequencer_testa: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
#endif

#include "MIDISequencer.h"
#include "EngineDomain.h"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <limits>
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

const double kNaN  = std::numeric_limits<double>::quiet_NaN();
const double kInf  = std::numeric_limits<double>::infinity();
const double kPPQN = (double)SEQUENCER_PPQN;

ScheduledEventBuffer gUscita;   // fuori dallo stack (4 KB)

MIDIEvent nota(uint32_t tick) {
    MIDIEvent ev;
    ev.tick = tick; ev.data[0] = 0x90; ev.data[1] = 60; ev.data[2] = 100; ev.length = 3;
    return ev;
}

// Il sequencer con un motivo, e i campioni per tick scritti dall'ingresso dei banchi; startSample 0 e
// _sampleBaseAdj 0 (nessuna setBeatPosition). Rende outBuffer.count dopo processBuffer(0, 512).
uint32_t contoCon(double campioniPerTick) {
    MIDISequencer seq;
    seq.setPattern({ nota(0), nota(480) }, 960);
    seq.setSamplesPerTickForTesting(campioniPerTick);
    gUscita.count = 77;                       // processBuffer lo deve azzerare
    seq.processBuffer(0, 512, gUscita);
    return gUscita.count;
}

void test_la_guardia_in_testa() {
    const double minimo  = engine_domain::minSamplesPerTick(kPPQN);
    const double massimo = engine_domain::maxSamplesPerTick(kPPQN);
    // ⚠️ 1e-300 per primo (vedi in testa al file)
    assert(contoCon(1e-300) == 0);
    std::printf("  guardia in testa: 1e-300 -> 0 eventi\n");
    assert(contoCon(0.0) == 0);
    assert(contoCon(-0.0) == 0);
    assert(contoCon(kNaN) == 0);
    assert(contoCon(kInf) == 0);
    assert(contoCon(1e300) == 0);
    assert(contoCon(-kInf) == 0);
    assert(contoCon(-25.0) == 0);
    assert(contoCon(std::nextafter(minimo, 0.0)) == 0);      // appena sotto il minimo del dominio
    assert(contoCon(std::nextafter(massimo, kInf)) == 0);    // appena sopra il massimo del dominio
    std::printf("  guardia in testa: 0, -0, NaN, +inf, 1e300, -inf, -25, sotto il minimo, sopra il massimo -> 0 eventi\n");
    // il controllo positivo: dentro il dominio, estremi compresi, gli eventi escono (la guardia non rifiuta troppo)
    const uint32_t alMinimo  = contoCon(minimo);
    const uint32_t alMassimo = contoCon(massimo);
    const uint32_t a25       = contoCon(25.0);     // 120 BPM a 48000 Hz
    std::printf("  dentro il dominio: al minimo %u eventi, al massimo %u, a 25 campioni per tick %u\n", alMinimo, alMassimo, a25);
    assert(alMinimo > 200);        // piu' di 200 clock in 512 campioni
    assert(alMassimo == 2);        // il clock e la nota al tick 0
    assert(a25 == 2);              // lo stesso
    std::printf("PASS test_la_guardia_in_testa\n");
}

void test_la_soglia_del_tick_d_inizio() {
    const double minimo = engine_domain::minSamplesPerTick(kPPQN);
    const double soglia = engine_domain::kSequencerStartTickLimit;
    const double due64  = 18446744073709551616.0;
    assert(soglia == 9223372036854775808.0);
    // --- sopra la soglia: la posizione virtuale 1e11 battiti scritta con 7812,5 campioni per tick (fuori dominio:
    // solo l'ingresso dei banchi ci arriva) e letta col minimo del dominio (1000 Hz, 999 BPM)
    {
        MIDISequencer seq;
        seq.setPattern({ nota(0), nota(480) }, 960);
        seq.setSamplesPerTickForTesting(7812.5);
        seq.setBeatPosition(engine_domain::kMaxBeat, 0);          // _sampleBaseAdj = 1e11 * 960 * 7812,5 = 7,5e17
        seq.setSampleRate(1000.0);
        seq.setBPM(999.0);                                        // i campioni per tick tornano al minimo del dominio
        const double tickInizio = (engine_domain::kMaxBeat * kPPQN * 7812.5) / minimo;
        std::printf("  sopra la soglia: tick d'inizio %.6e (soglia %.6e, 2^64 %.6e)\n", tickInizio, soglia, due64);
        assert(tickInizio >= soglia && tickInizio < due64);      // fra 2^63 e 2^64: nessun conto non definito
        gUscita.count = 77;
        seq.processBuffer(0, 512, gUscita);
        assert(gUscita.count == 0 && "sopra la soglia il buffer esce vuoto");
        // anche un po' piu' avanti nel tempo
        gUscita.count = 77;
        seq.processBuffer(4096, 512, gUscita);
        assert(gUscita.count == 0);
    }
    // --- appena sotto la soglia: lo stesso, scritto con 5937,5 campioni per tick: gli eventi escono
    {
        MIDISequencer seq;
        seq.setPattern({ nota(0), nota(480) }, 960);
        seq.setSamplesPerTickForTesting(5937.5);
        seq.setBeatPosition(engine_domain::kMaxBeat, 0);          // _sampleBaseAdj = 5,7e17
        seq.setSampleRate(1000.0);
        seq.setBPM(999.0);
        const double tickInizio = (engine_domain::kMaxBeat * kPPQN * 5937.5) / minimo;
        std::printf("  sotto la soglia: tick d'inizio %.6e\n", tickInizio);
        assert(tickInizio < soglia && tickInizio > 0.98 * soglia);
        gUscita.count = 77;
        seq.processBuffer(0, 512, gUscita);
        std::printf("  sotto la soglia: %u eventi\n", gUscita.count);
        assert(gUscita.count > 0 && "sotto la soglia gli eventi escono");
    }
    // --- dentro il dominio la soglia non scatta mai: il massimo e' 4,7952e18
    const double massimoDentro = (engine_domain::kMaxBeat * kPPQN * engine_domain::maxSamplesPerTick(kPPQN)) / minimo;
    std::printf("  dentro il dominio il tick d'inizio non passa %.6e\n", massimoDentro);
    assert(massimoDentro < 4.80e18 && massimoDentro < soglia / 1.9);
    assert(engine_domain::isSequencerStartTickInRange(massimoDentro));
    assert(!engine_domain::isSequencerStartTickInRange(soglia));
    assert(!engine_domain::isSequencerStartTickInRange(kNaN));
    assert(!engine_domain::isSequencerStartTickInRange(kInf));
    std::printf("PASS test_la_soglia_del_tick_d_inizio\n");
}

}  // namespace

int main() {
    assertSuStderr();
    setvbuf(stdout, nullptr, _IONBF, 0);
    test_la_guardia_in_testa();
    test_la_soglia_del_tick_d_inizio();
    std::printf("\nALL TESTS PASSED (test_engine_domain_sequencer_testa)\n");
    return 0;
}
