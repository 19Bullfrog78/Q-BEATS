// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — LA PORTA DEL MOTORE SULLA MAPPA DEL TEMPO ===
// (mandato, par. 5 e, come lo riscrive il seguito 1, par. 1.3)
// In adattivo processBuffer scrive il tempo dalla mappa senza passare da setBPM: la porta e' setTempoMap. Una mappa
// con un punto fuori dal dominio del tempo del motore (EngineDomain.h: 20...999 BPM) rende false e non cambia
// niente; con 20 e 999 rende true. La mappa resta un DATO valido com'e' oggi: TempoMap::make accetta ancora ogni
// tempo finito maggiore di zero (tests/test_tempo_map.cpp non cambia), e' il motore che decide che cosa accetta.
// «Non cambia niente» si prova col gemello: due DSP con la stessa storia, uno riceve la mappa rifiutata; poi gli
// eventi di processBuffer e lo stato adattivo devono restare uguali. Gli stati: il tempo fisso, il tempo fisso
// con un cambio di tempo armato (setTempoMap riuscita lo annulla: quella rifiutata no), l'adattivo gia' attivo.
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#ifdef NDEBUG
#error "test_engine_domain_mappa: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
#endif

#include "MetronomeDSP.h"
#include "EngineDomain.h"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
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

const double   kRate = 48000.0;
const uint32_t kBuf  = 512;

// Una mappa e' un dato valido se make la accetta: qui lo deve essere SEMPRE, anche coi punti fuori dal dominio del
// motore (e' la decisione del seguito 1: il limite sta alla porta del motore, non nel formato della mappa).
TempoMap mappa(std::vector<TempoPoint> punti) {
    TempoMap m;
    const bool ok = TempoMap::make(std::move(punti), kRate, m);
    assert(ok && "la mappa e' un dato valido anche con un punto fuori dal dominio del motore");
    return m;
}

struct Battito { uint64_t campione; bool accento; };

std::vector<Battito> suona(MetronomeDSP& d, uint64_t& cursore, int buffers) {
    std::vector<Battito> out;
    for (int b = 0; b < buffers; ++b) {
        for (const BeatEvent& e : d.processBuffer(kBuf)) {
            if (e.isBeat) out.push_back({ cursore + e.offset, e.accent });
        }
        cursore += kBuf;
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

// Gli stati di partenza del gemello.
const int kStati = 3;
void storia(int stato, MetronomeDSP& d) {
    d.setBeatsPerBar(4);
    d.resetForStart(0.0);
    switch (stato) {
    case 0:   // il tempo fisso, 120
        for (int b = 0; b < 10; ++b) d.processBuffer(kBuf);
        break;
    case 1:   // il tempo fisso con un cambio di tempo sano (90) armato per il prossimo «uno»
        for (int b = 0; b < 10; ++b) d.processBuffer(kBuf);
        d.scheduleBPMChange(90.0);
        break;
    default: {  // l'adattivo gia' attivo, con una mappa dentro il dominio
        const bool messa = d.setTempoMap(mappa({ { 0, 120.0 }, { 480000, 100.0 }, { 960000, 140.0 } }));
        assert(messa && d.isAdaptiveActive());
        for (int b = 0; b < 10; ++b) d.processBuffer(kBuf);
        break;
    }
    }
}

void test_un_punto_fuori_dal_dominio_non_entra_e_non_cambia_niente() {
    // le mappe rifiutate: un punto a 19.999 o a 999.001 (da solo, in mezzo, in coda), e piu' lontano
    const std::vector<std::vector<TempoPoint>> rifiutate = {
        { { 0, 19.999 } },
        { { 0, 999.001 } },
        { { 0, 120.0 }, { 480000, 19.999 }, { 960000, 140.0 } },
        { { 0, 120.0 }, { 480000, 100.0 }, { 960000, 999.001 } },
        { { 0, 1000.0 } },
        { { 0, 0.30000000000000004 } },           // il punto di tests/test_tempo_map.cpp: un dato valido, non per il motore
        { { 0, 120.0 }, { 480000, 1e19 } },
    };
    int casi = 0;
    for (int stato = 0; stato < kStati; ++stato) {
        for (size_t r = 0; r < rifiutate.size(); ++r) {
            auto boxA = std::make_unique<MetronomeDSP>(kRate, 120.0);   // il gemello: senza la chiamata
            auto boxB = std::make_unique<MetronomeDSP>(kRate, 120.0);   // con la mappa rifiutata
            MetronomeDSP& a = *boxA;
            MetronomeDSP& b = *boxB;
            storia(stato, a);
            storia(stato, b);
            const bool primaAdattivo = b.isAdaptiveActive();
            const bool entrata = b.setTempoMap(mappa(rifiutate[r]));
            assert(!entrata && "una mappa con un punto fuori da 20...999 non entra nel motore");
            assert(b.isAdaptiveActive() == primaAdattivo && "l'adattivo resta com'era");
            assert(b.getPendingBeat() == a.getPendingBeat() && b.getPendingSamplesAhead() == a.getPendingSamplesAhead());
            // 2000 buffer (1024000 campioni): passano almeno due «uno» e i tre punti della mappa dello stato 2
            uint64_t ca = 10ull * kBuf, cb = 10ull * kBuf;
            const std::vector<Battito> va = suona(a, ca, 2000);
            const std::vector<Battito> vb = suona(b, cb, 2000);
            assert(va.size() >= 30);
            assert(uguali(va, vb) && "dopo la mappa rifiutata il motore suona come il gemello");
            assert(b.isAdaptiveActive() == a.isAdaptiveActive());
            ++casi;
        }
    }
    std::printf("  mappa rifiutata: %d casi (3 stati x %zu mappe), tutti uguali al gemello\n", casi, rifiutate.size());
    assert(casi == 21);
    std::printf("PASS test_un_punto_fuori_dal_dominio_non_entra_e_non_cambia_niente\n");
}

void test_dopo_un_rifiuto_una_mappa_sana_entra_subito() {
    // la chiamata rifiutata non consuma niente: ne' il «primo flip» ne' la guardia anti-flip
    auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
    MetronomeDSP& d = *box;
    d.setBeatsPerBar(4);
    d.resetForStart(0.0);
    assert(!d.setTempoMap(mappa({ { 0, 1000.0 } })));
    assert(!d.isAdaptiveActive());
    assert(d.setTempoMap(mappa({ { 0, 100.0 } })));
    assert(d.isAdaptiveActive());
    std::printf("PASS test_dopo_un_rifiuto_una_mappa_sana_entra_subito\n");
}

void test_venti_e_novecentonovantanove_entrano() {
    assert(engine_domain::kMinTempoBPM == 20.0 && engine_domain::kMaxTempoBPM == 999.0);
    // una mappa con 20 e 999 entra
    {
        auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
        MetronomeDSP& d = *box;
        d.setBeatsPerBar(4);
        d.resetForStart(0.0);
        assert(d.setTempoMap(mappa({ { 0, 20.0 }, { 480000, 999.0 } })));
        assert(d.isAdaptiveActive());
    }
    // una mappa ferma a 20 e una ferma a 999: i battiti escono ai campioni attesi dal conto (il tempo della mappa
    // si legge a ogni inizio di buffer; con un punto solo e' sempre quello)
    const double tempi[2] = { 20.0, 999.0 };
    for (int t = 0; t < 2; ++t) {
        auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
        MetronomeDSP& d = *box;
        d.setBeatsPerBar(4);
        d.resetForStart(0.0);
        assert(d.setTempoMap(mappa({ { 0, tempi[t] } })));
        uint64_t cursore = 0;
        const std::vector<Battito> visti = suona(d, cursore, 3000);
        const double   spb  = kRate * 60.0 / tempi[t];
        const uint64_t fine = 3000ull * kBuf;
        std::vector<Battito> voluti;
        double esatto = 0.0;
        for (uint32_t k = 0; ; ++k) {
            const uint64_t campione = (uint64_t)std::round(esatto);
            if (campione >= fine) break;
            voluti.push_back({ campione, (k % 4) == 0 });
            esatto += spb;
        }
        std::printf("  mappa ferma a %.0f: battiti:%zu attesi:%zu\n", tempi[t], visti.size(), voluti.size());
        assert(voluti.size() >= 10 && uguali(visti, voluti));
    }
    // le mappe delle prove di oggi entrano come oggi
    {
        auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
        MetronomeDSP& d = *box;
        d.resetForStart(0.0);
        assert(d.setTempoMap(mappa({ { 0, 120.0 }, { 480000, 100.0 }, { 960000, 140.0 } })));
    }
    std::printf("PASS test_venti_e_novecentonovantanove_entrano\n");
}

}  // namespace

int main() {
    assertSuStderr();
    setvbuf(stdout, nullptr, _IONBF, 0);
    test_un_punto_fuori_dal_dominio_non_entra_e_non_cambia_niente();
    test_dopo_un_rifiuto_una_mappa_sana_entra_subito();
    test_venti_e_novecentonovantanove_entrano();
    std::printf("\nALL TESTS PASSED (test_engine_domain_mappa)\n");
    return 0;
}
