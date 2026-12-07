// === A452 · FASE 1 (07/12/2026) — GLI ESITI DEL DSP: IL METRO E L'INIZIO (mandato A452, B.1 e par. 5 a) ===
// setBeatsPerBar, scheduleBeatsPerBarChange e resetForStart rendono un esito: false per un valore fuori dal dominio
// del motore (EngineDomain.h: il metro 1...16 battiti, il battito 0...1e11), senza scrivere niente; true per un
// valore dentro, estremi compresi, scrivendo come prima. I valori fuori dominio sono quelli del banco di A445
// (tests/test_engine_domain_dsp.cpp). Il modo e' in tests/engine_esiti_gemello.h.
// Un eseguibile a parte da quello del tempo e della frequenza (test_engine_esiti_dsp_tempo): i banchi di
// core_engine si fermano al primo assert, e cosi' una rottura cade nel suo eseguibile.
#include "engine_esiti_gemello.h"

namespace {

using namespace esiti;

void test_il_metro_del_dsp_rende_l_esito() {
    // il metro fuori: 0, 17, 4294967295
    const Valore metriFuori[] = { { "0", 0.0 }, { "17", 17.0 }, { "4294967295", 4294967295.0 } };
    // il metro dentro: i due estremi e un valore in mezzo (diverso dal metro di nascita, 4, e da quello armato, 3)
    const Valore metriDentro[] = { { "1", (double)engine_domain::kMinBeatsPerBar },
                                   { "16", (double)engine_domain::kMaxBeatsPerBar }, { "5", 5.0 } };
    assert(metriDentro[0].v == 1.0 && metriDentro[1].v == 16.0);
    int chiamate = 0;
    chiamate += provaUnaFunzione("setBeatsPerBar", metriFuori, 3, metriDentro, 3,
                                 [](MetronomeDSP& d, double v) { return d.setBeatsPerBar((uint32_t)v); });
    chiamate += provaUnaFunzione("scheduleBeatsPerBarChange", metriFuori, 3, metriDentro, 3,
                                 [](MetronomeDSP& d, double v) { return d.scheduleBeatsPerBarChange((uint32_t)v); });
    assert(chiamate == 2 * (3 + 3) * kStati);
    std::printf("PASS test_il_metro_del_dsp_rende_l_esito (chiamate:%d)\n", chiamate);
}

void test_l_inizio_del_dsp_rende_l_esito() {
    // il primo double sopra il tetto del battito: «1e11 piu' il passo di un double»
    const double sopraIlTetto = std::nextafter(engine_domain::kMaxBeat, kInf);
    assert(sopraIlTetto > engine_domain::kMaxBeat);
    // il battito fuori: -1, 1e11 piu' il passo, 1e12, 1e19, +inf, -inf, NaN
    const Valore battitiFuori[] = { { "-1", -1.0 }, { "1e11+passo", sopraIlTetto }, { "1e12", 1e12 },
                                    { "1e19", 1e19 }, { "+inf", kInf }, { "-inf", -kInf }, { "NaN", kNaN } };
    // il battito dentro: i due estremi (0 e 1e11) e un valore in mezzo
    const Valore battitiDentro[] = { { "0", 0.0 }, { "1e11", engine_domain::kMaxBeat }, { "5", 5.0 } };
    assert(battitiDentro[1].v == 1e11);
    const int chiamate = provaUnaFunzione("resetForStart", battitiFuori, 7, battitiDentro, 3,
                                          [](MetronomeDSP& d, double v) { return d.resetForStart(v); });
    assert(chiamate == (7 + 3) * kStati);
    std::printf("PASS test_l_inizio_del_dsp_rende_l_esito (chiamate:%d)\n", chiamate);
}

struct Test { const char* nome; void (*f)(); };
const Test kTests[] = {
    { "metro",  test_il_metro_del_dsp_rende_l_esito },
    { "inizio", test_l_inizio_del_dsp_rende_l_esito },
};

}  // namespace

// Senza argomenti esegue tutti i test (cosi' lo lancia CTest). Con un nome ne esegue uno solo.
int main(int argc, char** argv) {
    assertSuStderr();
    setvbuf(stdout, nullptr, _IONBF, 0);   // le righe PASS subito, anche con l'uscita su un file
    int eseguiti = 0;
    for (const Test& t : kTests) {
        if (argc > 1 && std::strcmp(argv[1], t.nome) != 0) continue;
        t.f();
        ++eseguiti;
    }
    if (eseguiti == 0) {
        std::printf("FAIL test_engine_esiti_dsp_metro: nessun test col nome chiesto\n");
        return 1;
    }
    if (argc == 1) std::printf("\nALL TESTS PASSED (test_engine_esiti_dsp_metro)\n");
    return 0;
}
