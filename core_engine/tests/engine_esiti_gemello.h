// === A452 · FASE 1 (07/12/2026) — GLI ESITI DEL MOTORE: IL GEMELLO, IN COMUNE AI DUE BANCHI DEL DSP (mandato A452, par. 5 a) ===
// Usato da tests/test_engine_esiti_dsp_tempo.cpp e da tests/test_engine_esiti_dsp_metro.cpp. Lo stesso modo dei
// banchi di A445 (tests/test_engine_domain_dsp.cpp, «il gemello»): due DSP con la stessa storia, uno riceve la
// chiamata; subito dopo e per 800 buffer la fotografia dei getter e gli eventi di processBuffer si confrontano.
// In piu' qui si legge l'ESITO che la chiamata rende (mandato A452, B.1): true = accettato, false = rifiutato.
// - un valore fuori dal dominio di EngineDomain.h: l'esito e' false e il gemello non vede nessuna differenza
//   (la chiamata non ha scritto niente, come prima di A452);
// - un valore dentro il dominio, estremi compresi: l'esito e' true e il gemello vede la differenza (la chiamata
//   ha scritto). Che cosa suona il motore dopo una chiamata accettata lo provano gia', e restano, i banchi di
//   A445 (test_engine_domain_dsp, «entra»): qui si prova l'esito.
// Gli oracoli non usano l'esito per decidere che cosa aspettarsi: l'atteso e' scritto valore per valore.
// I banchi di core_engine segnalano gli errori solo con assert(): con NDEBUG definito questo file non si compila.
#pragma once
#ifdef NDEBUG
#error "engine_esiti_gemello.h: NDEBUG definito, gli assert() sarebbero spenti - compilare in Debug (-DCMAKE_BUILD_TYPE=Debug)"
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

namespace esiti {

const double   kRate = 48000.0;
const uint32_t kBuf  = 512;
const double   kNaN  = std::numeric_limits<double>::quiet_NaN();
const double   kInf  = std::numeric_limits<double>::infinity();
const double   kMaxFinito = std::numeric_limits<double>::max();

struct Valore { const char* nome; double v; };

struct Foto { double nome; int64_t campioni; double origine; uint32_t etichetta; bool adattivo; };
inline Foto foto(const MetronomeDSP& d) {
    return { d.getPendingBeat(), d.getPendingSamplesAhead(), d.getStartAbsoluteBeat(), d.getCurrentBeatInBar(),
             d.isAdaptiveActive() };
}
inline bool stessaFoto(const Foto& a, const Foto& b) {
    return a.nome == b.nome && a.campioni == b.campioni && a.origine == b.origine && a.etichetta == b.etichetta
        && a.adattivo == b.adattivo;
}

// Gli stati di partenza (solo chiamate dentro il dominio, e senza leggerne l'esito: come i banchi di prima).
// Lo stato 1 ha un tempo (91) e un metro (3) sani gia' armati: una chiamata rifiutata che li spegnesse o li
// riscrivesse cambierebbe lo scambio al prossimo «uno».
const int    kStati = 2;
const double kTempoDiNascita = 121.0;
inline void storia(int stato, MetronomeDSP& d) {
    if (stato == 0) {   // 121 in 4/4, a meta' del primo battito
        d.setBeatsPerBar(4); d.resetForStart(0.0);
        for (int b = 0; b < 7; ++b) d.processBuffer(kBuf);
    } else {            // 121 in 4/4 con un tempo e un metro sani gia' armati per il prossimo «uno»
        d.setBeatsPerBar(4); d.resetForStart(0.0);
        for (int b = 0; b < 30; ++b) d.processBuffer(kBuf);
        d.scheduleBPMChange(91.0); d.scheduleBeatsPerBarChange(3);
    }
}

struct Vista {
    bool esito;     // quello che la chiamata ha reso
    bool diverso;   // il gemello vede una differenza, subito o in almeno un buffer dopo
};

const int kBufferDelGemello = 800;   // 409600 campioni: a 121 passano piu' di due «uno» in ogni stato

// `chiamata` prende il DSP e rende l'esito della funzione provata.
template <typename F>
Vista gemello(int stato, F chiamata) {
    auto boxA = std::make_unique<MetronomeDSP>(kRate, kTempoDiNascita);   // il gemello: senza la chiamata
    auto boxB = std::make_unique<MetronomeDSP>(kRate, kTempoDiNascita);   // con la chiamata
    MetronomeDSP& a = *boxA;
    MetronomeDSP& b = *boxB;
    storia(stato, a);
    storia(stato, b);
    assert(stessaFoto(foto(a), foto(b)));   // la stessa storia, lo stesso stato
    Vista v = { false, false };
    v.esito = chiamata(b);
    if (!stessaFoto(foto(a), foto(b))) v.diverso = true;
    for (int i = 0; i < kBufferDelGemello; ++i) {
        const std::vector<BeatEvent> ea = a.processBuffer(kBuf);
        const std::vector<BeatEvent> eb = b.processBuffer(kBuf);
        bool uguali = (ea.size() == eb.size());
        for (size_t k = 0; uguali && k < ea.size(); ++k) {
            uguali = (ea[k].offset == eb[k].offset) && (ea[k].accent == eb[k].accent) && (ea[k].isBeat == eb[k].isBeat);
        }
        if (uguali) uguali = stessaFoto(foto(a), foto(b));
        if (!uguali) v.diverso = true;
    }
    return v;
}

// Una funzione, i suoi valori fuori dominio (in ordine dal piu' vicino al dominio al piu' lontano: se un esito e'
// sbagliato il banco si ferma al primo) e quelli dentro. Rende quante chiamate ha fatto.
template <typename F>
int provaUnaFunzione(const char* funzione, const Valore* fuori, int quantiFuori, const Valore* dentro, int quantiDentro,
                     F chiamataCon) {
    int chiamate = 0;
    for (int q = 0; q < quantiFuori; ++q) {
        for (int stato = 0; stato < kStati; ++stato) {
            const double valore = fuori[q].v;
            const Vista v = gemello(stato, [&](MetronomeDSP& d) { return chiamataCon(d, valore); });
            std::printf("  %-26s fuori  %-12s stato:%d esito:%d diverso:%d\n", funzione, fuori[q].nome, stato,
                        v.esito ? 1 : 0, v.diverso ? 1 : 0);
            assert(!v.esito && "un valore fuori dominio rende «rifiutato»");
            assert(!v.diverso && "la chiamata rifiutata non scrive niente");
            ++chiamate;
        }
    }
    for (int q = 0; q < quantiDentro; ++q) {
        for (int stato = 0; stato < kStati; ++stato) {
            const double valore = dentro[q].v;
            const Vista v = gemello(stato, [&](MetronomeDSP& d) { return chiamataCon(d, valore); });
            std::printf("  %-26s dentro %-12s stato:%d esito:%d diverso:%d\n", funzione, dentro[q].nome, stato,
                        v.esito ? 1 : 0, v.diverso ? 1 : 0);
            assert(v.esito && "un valore dentro il dominio rende «accettato»");
            assert(v.diverso && "la chiamata accettata scrive: il gemello la vede");
            ++chiamate;
        }
    }
    return chiamate;
}

}  // namespace esiti
