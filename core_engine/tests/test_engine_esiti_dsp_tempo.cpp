// === A452 · FASE 1 (07/12/2026) — GLI ESITI DEL DSP: IL TEMPO E LA FREQUENZA (mandato A452, B.1 e par. 5 a) ===
// setBPM, scheduleBPMChange e setSampleRate rendono un esito: false per un valore fuori dal dominio del motore
// (EngineDomain.h: il tempo 20...999 BPM, la frequenza 1000...1000000 Hz), senza scrivere niente; true per un
// valore dentro, estremi compresi, scrivendo come prima. I valori fuori dominio sono quelli del banco di A445
// (tests/test_engine_domain_dsp.cpp). Il modo e' in tests/engine_esiti_gemello.h.
// Un eseguibile a parte da quello del metro e dell'inizio (test_engine_esiti_dsp_metro): i banchi di core_engine
// si fermano al primo assert, e cosi' una rottura cade nel suo eseguibile.
#include "engine_esiti_gemello.h"

namespace {

using namespace esiti;

void test_il_tempo_del_dsp_rende_l_esito() {
    // il tempo fuori: 0, -0, -1, 19.999, 999.001, 1e9, 1e19, il massimo finito, +inf, -inf, NaN
    const Valore tempiFuori[] = { { "0", 0.0 }, { "-0", -0.0 }, { "-1", -1.0 }, { "19.999", 19.999 },
                                  { "999.001", 999.001 }, { "1e9", 1e9 }, { "1e19", 1e19 }, { "max", kMaxFinito },
                                  { "+inf", kInf }, { "-inf", -kInf }, { "NaN", kNaN } };
    // il tempo dentro: i due estremi e un valore in mezzo (diverso dal tempo di nascita e da quello armato)
    const Valore tempiDentro[] = { { "20", engine_domain::kMinTempoBPM }, { "999", engine_domain::kMaxTempoBPM },
                                   { "60", 60.0 } };
    assert(tempiDentro[0].v == 20.0 && tempiDentro[1].v == 999.0);
    int chiamate = 0;
    chiamate += provaUnaFunzione("setBPM", tempiFuori, 11, tempiDentro, 3,
                                 [](MetronomeDSP& d, double v) { return d.setBPM(v); });
    chiamate += provaUnaFunzione("scheduleBPMChange", tempiFuori, 11, tempiDentro, 3,
                                 [](MetronomeDSP& d, double v) { return d.scheduleBPMChange(v); });
    assert(chiamate == 2 * (11 + 3) * kStati);
    std::printf("PASS test_il_tempo_del_dsp_rende_l_esito (chiamate:%d)\n", chiamate);
}

void test_la_frequenza_del_dsp_rende_l_esito() {
    // la frequenza fuori: 0, -48000, 999.999, 1000000.001, 1e19, +inf, -inf, NaN
    const Valore frequenzeFuori[] = { { "0", 0.0 }, { "-48000", -48000.0 }, { "999.999", 999.999 },
                                      { "1000000.001", 1000000.001 }, { "1e19", 1e19 }, { "+inf", kInf },
                                      { "-inf", -kInf }, { "NaN", kNaN } };
    // la frequenza dentro: i due estremi e un valore in mezzo (diverso da quella di nascita)
    const Valore frequenzeDentro[] = { { "1000", engine_domain::kMinSampleRateHz },
                                       { "1000000", engine_domain::kMaxSampleRateHz }, { "44100", 44100.0 } };
    assert(frequenzeDentro[0].v == 1000.0 && frequenzeDentro[1].v == 1000000.0);
    const int chiamate = provaUnaFunzione("setSampleRate", frequenzeFuori, 8, frequenzeDentro, 3,
                                          [](MetronomeDSP& d, double v) { return d.setSampleRate(v); });
    assert(chiamate == (8 + 3) * kStati);
    std::printf("PASS test_la_frequenza_del_dsp_rende_l_esito (chiamate:%d)\n", chiamate);
}

struct Test { const char* nome; void (*f)(); };
const Test kTests[] = {
    { "tempo",     test_il_tempo_del_dsp_rende_l_esito },
    { "frequenza", test_la_frequenza_del_dsp_rende_l_esito },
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
        std::printf("FAIL test_engine_esiti_dsp_tempo: nessun test col nome chiesto\n");
        return 1;
    }
    if (argc == 1) std::printf("\nALL TESTS PASSED (test_engine_esiti_dsp_tempo)\n");
    return 0;
}
