// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — IL COSTRUTTORE DEL DSP FUORI DOMINIO (mandato, par. 5 b) ===
// Un costruttore non puo' rifiutare e il motore deve nascere sano (mandato, par. 2.3): con una frequenza fuori dal
// dominio di EngineDomain.h il DSP nasce a 48000, con un tempo fuori dominio nasce a 120. Qui: frequenza e tempo
// fuori dominio uno per volta e insieme (0, -1, NaN, infinito, 1e19): i primi battiti escono ai campioni di un
// motore creato a 48000 e 120, e a quelli attesi dal conto. In piu' il controllo che un valore DENTRO il dominio
// entra com'e', anche agli estremi, e che i due ripieghi sono indipendenti.
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#ifdef NDEBUG
#error "test_engine_domain_costruttore: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
#endif

#include "MetronomeDSP.h"
#include "EngineDomain.h"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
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

const uint32_t kBuf = 512;
const int      kBufferDellaCorsa = 3000;   // 1536000 campioni: a 48000 e 120 sono 64 battiti
const double   kNaN = std::numeric_limits<double>::quiet_NaN();
const double   kInf = std::numeric_limits<double>::infinity();

struct Battito { uint64_t campione; bool accento; };

// Crea il DSP con (frequenza, tempo), 4/4 dal battito 0, e rende i battiti dei primi 3000 buffer.
std::vector<Battito> nasceESuona(double frequenza, double tempo) {
    auto box = std::make_unique<MetronomeDSP>(frequenza, tempo);   // sullo heap, come metronome_create
    MetronomeDSP& d = *box;
    d.setBeatsPerBar(4);
    d.resetForStart(0.0);
    std::vector<Battito> out;
    uint64_t cursore = 0;
    for (int b = 0; b < kBufferDellaCorsa; ++b) {
        for (const BeatEvent& e : d.processBuffer(kBuf)) {
            assert(e.isBeat);
            out.push_back({ cursore + e.offset, e.accent });
        }
        cursore += kBuf;
    }
    return out;
}

// I battiti attesi dal conto: uno ogni «frequenza * 60 / tempo» campioni sommati in double, dal campione 0.
std::vector<Battito> attesi(double frequenza, double tempo) {
    std::vector<Battito> out;
    const double   spb  = frequenza * 60.0 / tempo;
    const uint64_t fine = (uint64_t)kBufferDellaCorsa * kBuf;
    double esatto = 0.0;
    for (uint32_t k = 0; ; ++k) {
        const uint64_t campione = (uint64_t)std::round(esatto);
        if (campione >= fine) break;
        out.push_back({ campione, (k % 4) == 0 });
        esatto += spb;
    }
    return out;
}

bool uguali(const std::vector<Battito>& a, const std::vector<Battito>& b) {
    if (a.size() != b.size()) return false;
    for (size_t k = 0; k < a.size(); ++k) {
        if (a[k].campione != b[k].campione || a[k].accento != b[k].accento) return false;
    }
    return true;
}

void test_fuori_dominio_nasce_a_48000_e_120() {
    const double ripiegoF = engine_domain::kFallbackSampleRateHz;
    const double ripiegoT = engine_domain::kFallbackTempoBPM;
    assert(ripiegoF == 48000.0 && ripiegoT == 120.0);
    const std::vector<Battito> sano = nasceESuona(48000.0, 120.0);     // il motore creato a 48000 e 120
    assert(sano.size() == 64 && uguali(sano, attesi(48000.0, 120.0)));
    assert(sano[1].campione == 24000 && sano[63].campione == 1512000);

    struct Valore { const char* nome; double v; };
    const Valore fuori[] = { { "0", 0.0 }, { "-1", -1.0 }, { "NaN", kNaN }, { "+inf", kInf }, { "1e19", 1e19 },
                             { "-inf", -kInf } };
    const int quanti = 6;
    int provati = 0;
    // la frequenza fuori dominio, il tempo sano (120)
    for (int i = 0; i < quanti; ++i) {
        const std::vector<Battito> v = nasceESuona(fuori[i].v, 120.0);
        std::printf("  costruttore frequenza:%-5s tempo:120   battiti:%zu\n", fuori[i].nome, v.size());
        assert(uguali(v, sano));
        ++provati;
    }
    // il tempo fuori dominio, la frequenza sana (48000)
    for (int i = 0; i < quanti; ++i) {
        const std::vector<Battito> v = nasceESuona(48000.0, fuori[i].v);
        std::printf("  costruttore frequenza:48000 tempo:%-5s battiti:%zu\n", fuori[i].nome, v.size());
        assert(uguali(v, sano));
        ++provati;
    }
    // tutti e due fuori dominio, ogni coppia
    for (int i = 0; i < quanti; ++i) {
        for (int j = 0; j < quanti; ++j) {
            assert(uguali(nasceESuona(fuori[i].v, fuori[j].v), sano));
            ++provati;
        }
    }
    // appena fuori dagli estremi
    assert(uguali(nasceESuona(999.999, 120.0), sano));
    assert(uguali(nasceESuona(1000000.001, 120.0), sano));
    assert(uguali(nasceESuona(48000.0, 19.999), sano));
    assert(uguali(nasceESuona(48000.0, 999.001), sano));
    provati += 4;
    std::printf("  costruttore fuori dominio: %d casi, tutti nati a 48000 e 120\n", provati);
    assert(provati == 6 + 6 + 36 + 4);
    std::printf("PASS test_fuori_dominio_nasce_a_48000_e_120\n");
}

void test_dentro_il_dominio_entra_come_e_e_i_ripieghi_sono_indipendenti() {
    // dentro il dominio: i valori entrano come sono (44100 e 100: un battito ogni 26460 campioni)
    const std::vector<Battito> a = nasceESuona(44100.0, 100.0);
    assert(uguali(a, attesi(44100.0, 100.0)) && a.size() == 59 && a[1].campione == 26460);
    // gli estremi del dominio entrano
    assert(uguali(nasceESuona(1000.0, 999.0), attesi(1000.0, 999.0)));
    assert(uguali(nasceESuona(1000000.0, 20.0), attesi(1000000.0, 20.0)));
    assert(uguali(nasceESuona(1000.0, 20.0), attesi(1000.0, 20.0)));
    assert(uguali(nasceESuona(1000000.0, 999.0), attesi(1000000.0, 999.0)));
    // i due ripieghi sono indipendenti: la frequenza fuori e il tempo sano (100) → 48000 e 100;
    // la frequenza sana (44100) e il tempo fuori → 44100 e 120
    const std::vector<Battito> b = nasceESuona(0.0, 100.0);
    assert(uguali(b, attesi(48000.0, 100.0)) && b[1].campione == 28800);
    const std::vector<Battito> c = nasceESuona(44100.0, kNaN);
    assert(uguali(c, attesi(44100.0, 120.0)) && c[1].campione == 22050);
    std::printf("PASS test_dentro_il_dominio_entra_come_e_e_i_ripieghi_sono_indipendenti\n");
}

}  // namespace

int main() {
    assertSuStderr();
    setvbuf(stdout, nullptr, _IONBF, 0);
    test_fuori_dominio_nasce_a_48000_e_120();
    test_dentro_il_dominio_entra_come_e_e_i_ripieghi_sono_indipendenti();
    std::printf("\nALL TESTS PASSED (test_engine_domain_costruttore)\n");
    return 0;
}
