// === A445 · FASE 1, MANDATO 2, PARTE 2 (30/11/2026) — LE GUARDIE DEL DSP SUL DOMINIO DEL MOTORE (mandato, par. 5 a) ===
// Il DSP rifiuta un valore fuori dal dominio di EngineDomain.h senza scrivere nessun campo (mandato, par. 2.2;
// seguito 1, par. 1.1): setBPM e scheduleBPMChange col tempo (20...999), setSampleRate con la frequenza
// (1000...1000000), resetForStart, setBeatPosition e setBeatPositionTimeOnly col battito (0...1e11),
// setBeatsPerBar e scheduleBeatsPerBarChange col metro (1...16).
// Due prove:
// - il rifiuto: lo stesso modo di tests/test_pending_beat_never_past.cpp («fuori dominio», il gemello): due DSP
//   con la stessa storia, uno riceve la chiamata; subito dopo e per 800 buffer la fotografia dei getter e gli
//   eventi di processBuffer devono essere uguali. Uno degli stati ha un tempo e un metro sani gia' armati: se la
//   chiamata rifiutata li spegnesse o li riscrivesse, lo scambio al prossimo «uno» sarebbe diverso;
// - il valore che entra: il motore suona come prima, coi battiti ai campioni attesi dal conto (la stessa somma
//   in double del DSP: un battito ogni «frequenza * 60 / tempo» campioni), su 3000 buffer.
// Gli oracoli non usano il getter: il campione di un click e' l'offset dell'evento che processBuffer rende.
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#ifdef NDEBUG
#error "test_engine_domain_dsp: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
#endif

#include "MetronomeDSP.h"
#include "EngineDomain.h"

#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits>
#include <memory>
#include <vector>

// Solo per una compilazione locale su Windows con la CRT di debug di MSVC: un assert() fallito andrebbe in una
// finestra modale e il banco resterebbe appeso; qui va su stderr e il processo esce, come su macOS. Nessun effetto
// sul runner della CI.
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
const double   kNaN  = std::numeric_limits<double>::quiet_NaN();
const double   kInf  = std::numeric_limits<double>::infinity();
const double   kMaxFinito = std::numeric_limits<double>::max();
// il primo double sopra il tetto del battito: «1e11 piu' il passo di un double»
const double   kSopraIlTettoDelBattito = std::nextafter(engine_domain::kMaxBeat, kInf);

struct Valore { const char* nome; double v; };

// ─────────────────────────── il gemello ───────────────────────────

struct Foto { double nome; int64_t campioni; double origine; uint32_t etichetta; bool adattivo; };
Foto foto(const MetronomeDSP& d) {
    return { d.getPendingBeat(), d.getPendingSamplesAhead(), d.getStartAbsoluteBeat(), d.getCurrentBeatInBar(),
             d.isAdaptiveActive() };
}
bool stessaFoto(const Foto& a, const Foto& b) {
    return a.nome == b.nome && a.campioni == b.campioni && a.origine == b.origine && a.etichetta == b.etichetta
        && a.adattivo == b.adattivo;
}

// Gli stati di partenza (solo chiamate dentro il dominio). Lo stato 2 ha un tempo e un metro sani gia' armati.
const int    kStati = 4;
const double kTempoStato[kStati] = { 121.0, 91.0, 121.0, 101.3 };
const int    kStatoColCambioArmato = 2;

void storia(int stato, MetronomeDSP& d) {
    switch (stato) {
    case 0:   // 121 in 4/4, a meta' del primo battito: in attesa il battito 1, etichetta 1
        d.setBeatsPerBar(4); d.resetForStart(0.0);
        for (int b = 0; b < 7; ++b) d.processBuffer(kBuf);
        break;
    case 1:   // 91 in 3/4 con le crome swing 0,6, a meta' battuta
        d.setBeatsPerBar(3); d.setSubdivision(2, 0.6); d.resetForStart(0.0);
        for (int b = 0; b < 100; ++b) d.processBuffer(kBuf);
        break;
    case 2:   // 121 in 4/4 con un tempo (91) e un metro (3) sani gia' armati per il prossimo «uno»
        d.setBeatsPerBar(4); d.resetForStart(0.0);
        for (int b = 0; b < 30; ++b) d.processBuffer(kBuf);
        d.scheduleBPMChange(91.0); d.scheduleBeatsPerBarChange(3);
        break;
    default:  // 101,3 in 6 con le semicrome, dopo una ripresa (setBeatPosition) a meta' battuta
        d.setBeatsPerBar(6); d.setSubdivision(4, 0.5); d.resetForStart(0.0); d.setBeatPosition(13.25);
        for (int b = 0; b < 11; ++b) d.processBuffer(kBuf);
        break;
    }
}

struct Esito {
    bool subito;         // la fotografia subito dopo la chiamata e' diversa da quella del gemello
    bool dopo;           // eventi o fotografia diversi dal gemello in almeno un buffer dopo
    int  primoBuffer;    // il primo buffer diverso (-1: nessuno)
    int  uniDelGemello;  // quanti «uno» ha passato il gemello nei buffer suonati
};

const int kBufferDelGemello = 800;   // 409600 campioni: in ogni stato passano almeno due «uno»

template <typename F>
Esito gemello(int stato, F chiamata) {
    auto boxA = std::make_unique<MetronomeDSP>(kRate, kTempoStato[stato]);   // il gemello: senza la chiamata
    auto boxB = std::make_unique<MetronomeDSP>(kRate, kTempoStato[stato]);   // con la chiamata
    MetronomeDSP& a = *boxA;
    MetronomeDSP& b = *boxB;
    storia(stato, a);
    storia(stato, b);
    assert(stessaFoto(foto(a), foto(b)));   // la stessa storia, lo stesso stato
    chiamata(b);
    Esito e = { false, false, -1, 0 };
    if (!stessaFoto(foto(a), foto(b))) e.subito = true;
    for (int i = 0; i < kBufferDelGemello; ++i) {
        const std::vector<BeatEvent> ea = a.processBuffer(kBuf);
        const std::vector<BeatEvent> eb = b.processBuffer(kBuf);
        bool uguali = (ea.size() == eb.size());
        for (size_t k = 0; uguali && k < ea.size(); ++k) {
            uguali = (ea[k].offset == eb[k].offset) && (ea[k].accent == eb[k].accent) && (ea[k].isBeat == eb[k].isBeat);
        }
        if (uguali) uguali = stessaFoto(foto(a), foto(b));
        if (!uguali) { e.dopo = true; if (e.primoBuffer < 0) e.primoBuffer = i; }
        for (const BeatEvent& x : ea) if (x.isBeat && x.accent) ++e.uniDelGemello;
    }
    return e;
}

enum Guardia {
    kGSetBPM, kGScheduleBPMChange, kGSetSampleRate, kGResetForStart, kGSetBeatPosition, kGSetBeatPositionTimeOnly,
    kGSetBeatsPerBar, kGScheduleBeatsPerBarChange, kGuardie
};
const char* const kNomeGuardia[kGuardie] = {
    "setBPM", "scheduleBPMChange", "setSampleRate", "resetForStart", "setBeatPosition", "setBeatPositionTimeOnly",
    "setBeatsPerBar", "scheduleBeatsPerBarChange"
};

void chiama(MetronomeDSP& d, int guardia, double v) {
    switch (guardia) {
    case kGSetBPM:                   d.setBPM(v); break;
    case kGScheduleBPMChange:        d.scheduleBPMChange(v); break;
    case kGSetSampleRate:            d.setSampleRate(v); break;
    case kGResetForStart:            d.resetForStart(v); break;
    case kGSetBeatPosition:          d.setBeatPosition(v); break;
    case kGSetBeatPositionTimeOnly:  d.setBeatPositionTimeOnly(v); break;
    case kGSetBeatsPerBar:           d.setBeatsPerBar((uint32_t)v); break;
    default:                         d.scheduleBeatsPerBarChange((uint32_t)v); break;
    }
}

// ─────────────────────────── 1: il rifiuto non cambia niente ───────────────────────────

void test_il_valore_fuori_dominio_e_rifiutato_senza_scrivere_niente() {
    // il tempo: 0, -0, -1, 19.999, 999.001, 1e9, 1e19, il massimo finito, +inf, -inf, NaN
    const Valore tempiFuori[] = { { "0", 0.0 }, { "-0", -0.0 }, { "-1", -1.0 }, { "19.999", 19.999 },
                                  { "999.001", 999.001 }, { "1e9", 1e9 }, { "1e19", 1e19 }, { "max", kMaxFinito },
                                  { "+inf", kInf }, { "-inf", -kInf }, { "NaN", kNaN } };
    // la frequenza: 0, -48000, 999.999, 1000000.001, 1e19, +inf, -inf, NaN
    const Valore frequenzeFuori[] = { { "0", 0.0 }, { "-48000", -48000.0 }, { "999.999", 999.999 },
                                      { "1000000.001", 1000000.001 }, { "1e19", 1e19 }, { "+inf", kInf },
                                      { "-inf", -kInf }, { "NaN", kNaN } };
    // il battito: -1, 1e11 piu' il passo di un double, 1e12 (il tetto del mandato prima del seguito 1), 1e19,
    // +inf, -inf, NaN
    const Valore battitiFuori[] = { { "-1", -1.0 }, { "1e11+passo", kSopraIlTettoDelBattito }, { "1e12", 1e12 },
                                    { "1e19", 1e19 }, { "+inf", kInf }, { "-inf", -kInf }, { "NaN", kNaN } };
    // il metro: 0, 17, 4294967295
    const Valore metriFuori[] = { { "0", 0.0 }, { "17", 17.0 }, { "4294967295", 4294967295.0 } };

    assert(kSopraIlTettoDelBattito > engine_domain::kMaxBeat);
    long long totChiamate = 0, totSubito = 0, totDopo = 0;
    int minUni = 1000000;
    for (int guardia = 0; guardia < kGuardie; ++guardia) {
        const Valore* valori = nullptr;
        int quanti = 0;
        if (guardia == kGSetBPM || guardia == kGScheduleBPMChange) { valori = tempiFuori; quanti = 11; }
        else if (guardia == kGSetSampleRate) { valori = frequenzeFuori; quanti = 8; }
        else if (guardia == kGSetBeatsPerBar || guardia == kGScheduleBeatsPerBarChange) { valori = metriFuori; quanti = 3; }
        else { valori = battitiFuori; quanti = 7; }
        for (int q = 0; q < quanti; ++q) {
            int subito = 0, dopo = 0, primo = -1;
            for (int stato = 0; stato < kStati; ++stato) {
                const double v = valori[q].v;
                const Esito e = gemello(stato, [&](MetronomeDSP& d) { chiama(d, guardia, v); });
                if (e.subito) ++subito;
                if (e.dopo) { ++dopo; if (primo < 0 || e.primoBuffer < primo) primo = e.primoBuffer; }
                if (e.uniDelGemello < minUni) minUni = e.uniDelGemello;
                ++totChiamate;
                // subito, al primo caso diverso (i valori sono in ordine dal piu' vicino al dominio al piu' lontano:
                // se una guardia manca il banco si ferma qui, prima di passare al DSP un valore non finito)
                if (e.subito || e.dopo) {
                    std::printf("  DIVERSO %s %s stato:%d subito:%d dopo:%d primoBufferDiverso:%d\n", kNomeGuardia[guardia],
                                valori[q].nome, stato, e.subito ? 1 : 0, e.dopo ? 1 : 0, e.primoBuffer);
                }
                assert(!e.subito && !e.dopo && "il gemello: la chiamata rifiutata non cambia niente");
            }
            std::printf("  fuori dominio %-26s %-12s stati:%d diversiSubito:%d diversiDopo:%d primoBufferDiverso:%d\n",
                        kNomeGuardia[guardia], valori[q].nome, kStati, subito, dopo, primo);
            totSubito += subito; totDopo += dopo;
        }
    }
    std::printf("  fuori dominio chiamate:%lld diversiSubito:%lld diversiDopo:%lld uniMinimiDelGemello:%d\n",
                totChiamate, totSubito, totDopo, minUni);
    assert(totChiamate == (11 + 11 + 8 + 7 + 7 + 7 + 3 + 3) * kStati);
    assert(minUni >= 2);   // almeno due «uno» passati in ogni corsa: un cambio armato sarebbe scattato
    assert(totSubito == 0 && totDopo == 0 && "il gemello: la chiamata rifiutata non cambia niente");
    std::printf("PASS test_il_valore_fuori_dominio_e_rifiutato_senza_scrivere_niente\n");
}

// ─────────────────────────── 2: il controllo positivo del gemello ───────────────────────────
// Lo stesso gemello deve VEDERE una chiamata accettata (se no «niente cambia» non proverebbe niente), e nello
// stato col cambio armato il cambio deve scattare davvero: dopo lo scambio il metro e' 3 e il tempo 91.

void test_il_gemello_vede_una_chiamata_accettata_e_il_cambio_armato_scatta() {
    const double dentro[kGuardie] = { 60.0, 60.0, 44100.0, 2.0, 2.0, 2.0, 5.0, 5.0 };
    for (int guardia = 0; guardia < kGuardie; ++guardia) {
        const Esito e = gemello(0, [&](MetronomeDSP& d) { chiama(d, guardia, dentro[guardia]); });
        std::printf("  dentro il dominio %-26s diversoSubito:%d diversoDopo:%d\n", kNomeGuardia[guardia],
                    e.subito ? 1 : 0, e.dopo ? 1 : 0);
        assert((e.subito || e.dopo) && "una chiamata accettata si deve vedere");
    }
    // lo stato col cambio armato, senza nessuna chiamata: i battiti dopo il primo «uno» stanno a 91 in 3/4
    auto box = std::make_unique<MetronomeDSP>(kRate, kTempoStato[kStatoColCambioArmato]);
    MetronomeDSP& d = *box;
    storia(kStatoColCambioArmato, d);
    uint64_t cursore = 30ull * kBuf;
    std::vector<uint64_t> battiti;
    std::vector<bool> accenti;
    for (int i = 0; i < 600; ++i) {
        for (const BeatEvent& x : d.processBuffer(kBuf)) if (x.isBeat) { battiti.push_back(cursore + x.offset); accenti.push_back(x.accent); }
        cursore += kBuf;
    }
    // il primo «uno» dopo l'armo e' il battito 4 (a 121): da li' il passo e' quello di 91 e l'accento ogni 3
    size_t uno = 0;
    while (uno < accenti.size() && !accenti[uno]) ++uno;
    assert(uno + 7 < battiti.size());
    const double passo91 = kRate * 60.0 / 91.0;
    for (size_t k = uno; k + 1 < uno + 7; ++k) {
        const double passo = (double)(battiti[k + 1] - battiti[k]);
        assert(std::fabs(passo - passo91) <= 1.0 && "dopo lo scambio il tempo e' 91");
    }
    assert(accenti[uno] && !accenti[uno + 1] && !accenti[uno + 2] && accenti[uno + 3] && !accenti[uno + 4]
           && !accenti[uno + 5] && accenti[uno + 6] && "dopo lo scambio il metro e' 3");
    std::printf("PASS test_il_gemello_vede_una_chiamata_accettata_e_il_cambio_armato_scatta\n");
}

// ─────────────────────────── 3: il valore che entra suona come atteso dal conto ───────────────────────────

struct Battito { uint64_t campione; bool accento; };

// Suona `buffers` buffer e rende i battiti coi campioni assoluti a partire da `cursore`.
std::vector<Battito> suona(MetronomeDSP& d, uint64_t cursore, int buffers) {
    std::vector<Battito> out;
    for (int b = 0; b < buffers; ++b) {
        for (const BeatEvent& e : d.processBuffer(kBuf)) {
            assert(e.isBeat);   // qui nessuna suddivisione
            out.push_back({ cursore + e.offset, e.accent });
        }
        cursore += kBuf;
    }
    return out;
}

// I battiti attesi dal conto: il primo al campione `primo` (un double, come nel DSP), poi uno ogni `spb` campioni
// sommati in double; il campione e' l'arrotondamento; l'accento quando l'indice del battito e' multiplo del metro.
std::vector<Battito> attesi(double primo, double spb, uint64_t cursore, int buffers, uint32_t metro) {
    std::vector<Battito> out;
    const uint64_t fine = cursore + (uint64_t)buffers * kBuf;
    double esatto = primo;
    for (uint32_t k = 0; ; ++k) {
        const uint64_t campione = (uint64_t)std::round(esatto);
        if (campione >= fine) break;
        out.push_back({ campione, (k % metro) == 0 });
        esatto += spb;
    }
    return out;
}

void confronta(const char* che, const std::vector<Battito>& visti, const std::vector<Battito>& voluti, size_t almeno) {
    std::printf("  entra %-44s battiti:%zu attesi:%zu\n", che, visti.size(), voluti.size());
    assert(voluti.size() >= almeno);
    assert(visti.size() == voluti.size());
    for (size_t k = 0; k < visti.size(); ++k) {
        assert(visti[k].campione == voluti[k].campione);
        assert(visti[k].accento == voluti[k].accento);
    }
}

const int kBufferDellaCorsa = 3000;   // 1536000 campioni

void test_il_valore_agli_estremi_del_dominio_entra_e_suona_come_atteso() {
    // --- il tempo: 20 e 999 con setBPM e con scheduleBPMChange (lo scambio scatta al primo «uno», il campione 0)
    const double tempi[2] = { engine_domain::kMinTempoBPM, engine_domain::kMaxTempoBPM };
    assert(tempi[0] == 20.0 && tempi[1] == 999.0);
    for (int armato = 0; armato < 2; ++armato) {
        for (int t = 0; t < 2; ++t) {
            auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
            MetronomeDSP& d = *box;
            d.setBeatsPerBar(4); d.resetForStart(0.0);
            if (armato) d.scheduleBPMChange(tempi[t]); else d.setBPM(tempi[t]);
            const double spb = kRate * 60.0 / tempi[t];
            char che[64];
            std::snprintf(che, sizeof(che), "%s(%.0f)", armato ? "scheduleBPMChange" : "setBPM", tempi[t]);
            confronta(che, suona(d, 0, kBufferDellaCorsa), attesi(0.0, spb, 0, kBufferDellaCorsa, 4), 10);
        }
    }
    // --- la frequenza: 1000 e 1000000 (a 120 un battito ogni 500 e ogni 500000 campioni)
    const double frequenze[2] = { engine_domain::kMinSampleRateHz, engine_domain::kMaxSampleRateHz };
    assert(frequenze[0] == 1000.0 && frequenze[1] == 1000000.0);
    for (int f = 0; f < 2; ++f) {
        auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
        MetronomeDSP& d = *box;
        d.setBeatsPerBar(4); d.setSampleRate(frequenze[f]); d.resetForStart(0.0);
        const double spb = frequenze[f] * 60.0 / 120.0;
        char che[64];
        std::snprintf(che, sizeof(che), "setSampleRate(%.0f)", frequenze[f]);
        confronta(che, suona(d, 0, kBufferDellaCorsa), attesi(0.0, spb, 0, kBufferDellaCorsa, 4), 4);
    }
    // --- il battito: 1e11 con le tre funzioni. A 120 e 48000 il cursore e' 1e11 * 24000 = 2,4e15 campioni, sotto
    // 2^53: i campioni sono interi esatti. Il battito in attesa e' il battito 1e11, al primo campione.
    assert(engine_domain::kMaxBeat == 1e11);
    const double   spb120 = kRate * 60.0 / 120.0;
    const uint64_t cursoreAlto = (uint64_t)std::round(engine_domain::kMaxBeat * spb120);
    assert(cursoreAlto == 2400000000000000ull);
    for (int guardia = kGResetForStart; guardia <= kGSetBeatPositionTimeOnly; ++guardia) {
        auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
        MetronomeDSP& d = *box;
        d.setBeatsPerBar(4); d.resetForStart(0.0);
        chiama(d, guardia, engine_domain::kMaxBeat);
        assert(d.getPendingBeat() == engine_domain::kMaxBeat && d.getPendingSamplesAhead() == 0);
        char che[64];
        std::snprintf(che, sizeof(che), "%s(1e11)", kNomeGuardia[guardia]);
        confronta(che, suona(d, cursoreAlto, kBufferDellaCorsa),
                  attesi((double)cursoreAlto, spb120, cursoreAlto, kBufferDellaCorsa, 4), 60);
    }
    // --- il metro: 1 e 16 con setBeatsPerBar (accento sul primo battito di ogni battuta) e con
    // scheduleBeatsPerBarChange (lo scambio al primo «uno»; il motivo resta quello del 4/4: accento sull'etichetta 0)
    const uint32_t metri[2] = { engine_domain::kMinBeatsPerBar, engine_domain::kMaxBeatsPerBar };
    assert(metri[0] == 1 && metri[1] == 16);
    for (int armato = 0; armato < 2; ++armato) {
        for (int m = 0; m < 2; ++m) {
            auto box = std::make_unique<MetronomeDSP>(kRate, 120.0);
            MetronomeDSP& d = *box;
            d.setBeatsPerBar(4);
            if (armato) { d.resetForStart(0.0); d.scheduleBeatsPerBarChange(metri[m]); }
            else        { d.setBeatsPerBar(metri[m]); d.resetForStart(0.0); }
            char che[64];
            std::snprintf(che, sizeof(che), "%s(%u)", armato ? "scheduleBeatsPerBarChange" : "setBeatsPerBar", metri[m]);
            confronta(che, suona(d, 0, kBufferDellaCorsa), attesi(0.0, spb120, 0, kBufferDellaCorsa, metri[m]), 60);
        }
    }
    std::printf("PASS test_il_valore_agli_estremi_del_dominio_entra_e_suona_come_atteso\n");
}

struct Test { const char* nome; void (*f)(); };
const Test kTests[] = {
    { "rifiuto",  test_il_valore_fuori_dominio_e_rifiutato_senza_scrivere_niente },
    { "positivo", test_il_gemello_vede_una_chiamata_accettata_e_il_cambio_armato_scatta },
    { "entra",    test_il_valore_agli_estremi_del_dominio_entra_e_suona_come_atteso },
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
        std::printf("FAIL test_engine_domain_dsp: nessun test col nome chiesto\n");
        return 1;
    }
    if (argc == 1) std::printf("\nALL TESTS PASSED (test_engine_domain_dsp)\n");
    return 0;
}
