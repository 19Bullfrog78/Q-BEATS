#include "MetronomeDSP.h"
#include "EngineDomain.h"
#include <cmath>

// A445 (parte 2, par. 2.3) — il costruttore non può «rifiutare» e il motore deve nascere comunque sano: una
// frequenza fuori dal dominio del motore (EngineDomain.h) diventa 48000, un tempo fuori dominio diventa 120
// (anche il tempo armato, _pendingBPM). Dentro il dominio i due valori entrano come sono. Solo confronti.
MetronomeDSP::MetronomeDSP(double sampleRate, double bpm)
    : _sampleRate(engine_domain::sampleRateOrFallback(sampleRate))
    , _bpm(engine_domain::tempoOrFallback(bpm))
    , _beatsPerBar(4)
    , _currentBeatInBar(0)
    , _pendingBeatIdx(0)
    , _absoluteSamplePosition(0)
    , _exactNextBeatSample(0.0)
    , _startAbsoluteBeat(0.0)
    , _pendingPatternLength(4)
    , _patternDirty(false)
    , _subdivisionMultiplier(1)
    , _swingRatio(0.5)
    , _exactNextSubdivSample(std::numeric_limits<double>::max())
    , _swingPhase(false)
    , _pendingMultiplier(1)
    , _pendingSwingRatio(0.5)
    , _subdivDirty(false)
    , _pendingBPM(engine_domain::tempoOrFallback(bpm))
    , _bpmChangeDirty(false)
    // Strada A — nuovi pending paralleli a _pendingBPM / _bpmChangeDirty.
    // _pendingBeatsPerBar(4) coerente con _beatsPerBar(4) di default
    // (il costruttore non ha parametro beatsPerBar, solo bpm).
    , _pendingBeatsPerBar(4)
    , _bpbChangeDirty(false)
    // ATOM C — pending schedulati subdivision, coerenti coi default
    // _subdivisionMultiplier(1) / _swingRatio(0.5).
    , _pendingScheduledMultiplier(1)
    , _pendingScheduledSwing(0.5)
    , _subdivScheduleDirty(false)
{
    std::memset(_accentPattern,  0, sizeof(_accentPattern));
    std::memset(_pendingPattern, 0, sizeof(_pendingPattern));
    _accentPattern[0]  = 1;
    _pendingPattern[0] = 1;
}

// A452 (mandato A452, B.1) — rende l'esito: true = accettato (ha scritto come prima), false = rifiutato (nessun
// campo scritto, come prima). Vale per sei delle funzioni con una guardia del dominio: questa, setSampleRate,
// scheduleBPMChange, scheduleBeatsPerBarChange, setBeatsPerBar e resetForStart (MetronomeDSP.h, accanto a setBPM).
// Le due di posizione (setBeatPosition, setBeatPositionTimeOnly) restano senza esito; setTempoMap lo rendeva già.
bool MetronomeDSP::setBPM(double bpm) {
    // A432 (parte 2b) — il DSP rifiuta un tempo fuori dominio (VERIFICA_REFEREE_A432_PARTE2A_OPUS, par. 3.3).
    // Il dominio è un numero finito maggiore di zero. Con 0, un negativo, NaN o infinito la chiamata esce
    // senza scrivere nessun campo, come setBeatPositionTimeOnly coi battiti fuori dominio: prima la riga in
    // fondo scriveva _bpm comunque, e dal buffer dopo la durata del battito non era più un numero di campioni
    // (infinita, negativa o NaN): i battiti non uscivano più. La forma «!(…)» rifiuta anche NaN.
    // Real-time: una classificazione (std::isfinite) e un confronto di un double; su audioQueue.
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.2 e 2.8). Qui sopra «Il dominio è un numero
    // finito maggiore di zero» e «una classificazione (std::isfinite) e un confronto» non valgono più: il
    // dominio è quello del motore, 20…999 BPM estremi compresi (EngineDomain.h: il tetto di Link, perché un
    // Follower segue il tempo di Link anche oltre il 500 delle canzoni). Un tempo finito ma sotto 20 o sopra 999
    // prima passava (BUGS, TD-valori-finiti-enormi-passano-le-guardie-del-dsp): ora è rifiutato come lo zero, i
    // negativi, NaN e gli infiniti, senza scrivere nessun campo. Real-time: due confronti di un double.
    if (!engine_domain::isTempoInDomain(bpm)) return false;
    // FIX-B hardening — il path IMMEDIATO (tempo-callback Link sul Follower,
    // AudioEngine:432) cambiava l'unità di misura del tempo senza ri-scalare
    // il mark pendente: la prima correzione successiva leggeva la distanza
    // al mark in unità vecchie (flip ±1 possibile = 1 click mangiato o
    // duplicato al cambio tempo). Qui la distanza, in campioni, viene
    // ri-scalata nella nuova durata di beat: l'IDENTITÀ di beat del mark è
    // preservata. Il path setlist (scheduleBPMChange → swap al downbeat in
    // processBuffer) era ed è sano. Il tracker suddivisioni si riallinea da
    // solo al fire/alla correzione successivi.
    if (bpm > 0.0 && _bpm > 0.0 && bpm != _bpm) {
        _exactNextBeatSample = (double)_absoluteSamplePosition
            + (_exactNextBeatSample - (double)_absoluteSamplePosition) * (_bpm / bpm);
        // A432 (parte 2a) — il battito in attesa mai nel passato (VERIFICA_REFEREE_A432_PARTE1,
        // par. 3.2). Se il battito stava meno di mezzo campione sotto il cursore (arrotondato
        // uguale: esce al campione 0) e il tempo rallenta, la distanza riscalata passa il mezzo
        // campione: il campione arrotondato finirebbe prima del cursore, e l'uguaglianza stretta
        // di processBuffer non scatterebbe più, né per lui né per i battiti dopo. Il confronto è
        // sul campione ARROTONDATO, lo stesso di processBuffer e di getPendingSamplesAhead: scatta
        // solo su un battito che non uscirebbe più, e nessun battito che esce già si sposta. Il
        // campione va al cursore, l'identità (_pendingBeatIdx) non cambia: il battito esce al
        // campione 0 del prossimo buffer e lì riarma da sé il tracker delle suddivisioni.
        // Real-time: uno std::round, un confronto, un'assegnazione; su audioQueue.
        if (std::round(_exactNextBeatSample) < (double)_absoluteSamplePosition) {
            _exactNextBeatSample = (double)_absoluteSamplePosition;
        }
    }
    _bpm = bpm;
    return true;
}

bool MetronomeDSP::setSampleRate(double sr) {
    // A445 (parte 2, par. 2.2) — il DSP rifiuta una frequenza fuori dal dominio del motore (EngineDomain.h:
    // 1000…1000000 Hz) senza scrivere niente: prima qui non c'era nessuna guardia, e con una frequenza nulla,
    // negativa o non finita la durata del battito non era più un numero di campioni (referto A440, par. 8 d).
    // Real-time: due confronti di un double; con NaN sono falsi, quindi NaN è rifiutato.
    if (!engine_domain::isSampleRateInDomain(sr)) return false;
    _sampleRate = sr;
    return true;
}

bool MetronomeDSP::scheduleBPMChange(double newBPM) {
    // A432 (parte 2b) — lo stesso dominio di setBPM (un numero finito maggiore di zero): un tempo armato fuori
    // dominio diventerebbe _bpm al primo battito con etichetta 0 (lo scambio in processBuffer), e da lì i
    // battiti non uscirebbero più. La chiamata rifiutata non scrive né il valore né il segno: un tempo sano
    // armato prima resta armato. Real-time: una classificazione e un confronto; su audioQueue.
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.2 e 2.8). Qui sopra «(un numero finito maggiore
    // di zero)» e «una classificazione e un confronto» non valgono più: il dominio è lo stesso di setBPM oggi,
    // 20…999 BPM (EngineDomain.h). Resta vero il resto: la chiamata rifiutata non scrive né il valore né il
    // segno, e un tempo sano armato prima resta armato. Real-time: due confronti di un double.
    if (!engine_domain::isTempoInDomain(newBPM)) return false;
    _pendingBPM = newBPM;
    _bpmChangeDirty.store(true, std::memory_order_release);
    return true;
}

void MetronomeDSP::cancelPendingBPM() {
    // Spegne il flag dirty. _pendingBPM non viene toccato: non sarà letto
    // finché _bpmChangeDirty è false (vedi processBuffer guard al downbeat).
    // memory_order_release per simmetria col writer di scheduleBPMChange,
    // accoppia col memory_order_acquire del reader in processBuffer.
    _bpmChangeDirty.store(false, std::memory_order_release);
}

// === B7-A3 — Follower adattivo: setter non-RT (audioQueue) ===
bool MetronomeDSP::setTempoMap(const TempoMap& map) {
    // Precondizione ② (contratto dominio-clock, TempoMap.h): il rate della
    // mappa DEVE coincidere col rate del DSP — in RT nessuna conversione,
    // i due assi devono essere numericamente lo stesso asse.
    if (!map.isValid()) return false;
    if (map.sourceSampleRate() != _sampleRate) return false;
    if (map.size() > TempoMap::kMaxPoints) return false;  // difensivo (già garantito da make)
    // A445 (seguito 1 del mandato della parte 2, par. 1.3) — LA PORTA DEL MOTORE: una mappa con un punto fuori
    // dal dominio del tempo (EngineDomain.h: 20…999 BPM) non entra. La mappa resta un dato valido com'è oggi
    // (TempoMap::isValidSeries vuole solo un tempo finito maggiore di zero: lo usano anche il lettore del JSON e
    // l'analizzatore); è il motore che decide che cosa accetta, come per gli altri ingressi. Così processBuffer,
    // che in adattivo scrive _bpm dalla mappa senza passare da setBPM, legge solo punti fra 20 e 999. Il ciclo
    // sta prima di ogni scrittura e prima della guardia anti-flip qui sotto: la chiamata rifiutata non cambia
    // niente, l'adattivo resta com'era. Fuori dal render (setter non-RT, su audioQueue): solo letture e
    // confronti, al più kMaxPoints giri, nessuna allocazione.
    const std::vector<TempoPoint>& mapPoints = map.points();
    for (size_t i = 0; i < mapPoints.size(); ++i) {
        if (!engine_domain::isTempoInDomain(mapPoints[i].bpm)) return false;
    }

    // Guardia anti-flip sul CONTATORE RT, non wall-clock: l'orologio non sa
    // se il thread RT ha davvero girato nel frattempo (media-services reset,
    // backgrounding — §6); il contatore incrementato da processBuffer sì.
    // Non applicabile al PRIMO flip: nessun "ultimo flip riuscito" da
    // proteggere, nessuno slot è mai stato letto in RT.
    const uint64_t processed = _processedBufferCount.load(std::memory_order_acquire);
    if (_hasEverFlipped && processed - _lastFlipBufferCount < 2) return false;

    // Copia nello slot INATTIVO (il RT legge solo l'attivo), poi flip con
    // release: chi acquisisce l'indice nuovo vede punti e count già scritti.
    const uint32_t inactive = 1u - _activeMapSlot.load(std::memory_order_relaxed);
    MapSlot& slot = _mapSlots[inactive];
    std::memcpy(slot.points, map.points().data(), map.size() * sizeof(TempoPoint));
    slot.count = map.size();
    _activeMapSlot.store(inactive, std::memory_order_release);
    _adaptiveActive.store(true, std::memory_order_release);
    _hasEverFlipped      = true;
    _lastFlipBufferCount = processed;

    // Anti-stantio (ratifica 03/07): un cambio BPM schedulato prima
    // dell'ingresso in adaptive non deve sopravvivere al modo — né sparare
    // durante (l'exchange al downbeat è gated) né al rientro in fixed.
    cancelPendingBPM();
    return true;
}

void MetronomeDSP::clearTempoMap() {
    _adaptiveActive.store(false, std::memory_order_release);
    // Ri-armo pulito del path fixed (ratifica 03/07): niente swap stantio al
    // primo downbeat dopo l'uscita. _bpm resta all'ultimo valore derivato
    // dalla mappa finché UI/setlist non impostano un nuovo tempo.
    cancelPendingBPM();
}

// Strada A — Schedula cambio BeatsPerBar al prossimo downbeat.
// Pattern parallelo a scheduleBPMChange. Il valore _pendingBeatsPerBar
// viene applicato a _beatsPerBar nell'exchange di processBuffer quando
// _currentBeatInBar == 0 (sample-accurate, race-free).
bool MetronomeDSP::scheduleBeatsPerBarChange(uint32_t bpb) {
    // A445 (parte 2, par. 2.2) — il DSP rifiuta un metro fuori dal dominio del motore (EngineDomain.h: 1…16
    // battiti) senza scrivere né il valore né il segno: un metro sano armato prima resta armato. Prima qui non
    // c'era nessuna guardia: un metro 0 armato diventava _beatsPerBar al primo «uno» e il battito dopo faceva
    // il resto per zero; un metro sopra 16 portava la lettura degli accenti fuori dal vettore (referto A440,
    // par. 8 e). Real-time: due confronti di un intero.
    if (!engine_domain::isBeatsPerBarInDomain(bpb)) return false;
    _pendingBeatsPerBar = bpb;
    _bpbChangeDirty.store(true, std::memory_order_release);
    return true;
}

// Strada A — Cancella cambio BPB schedulato non ancora scattato.
// _pendingBeatsPerBar non viene toccato: non sarà letto finché
// _bpbChangeDirty è false. Simmetrico a cancelPendingBPM.
void MetronomeDSP::cancelPendingBPB() {
    _bpbChangeDirty.store(false, std::memory_order_release);
}

// ATOM C — Schedula cambio subdivision/swing al prossimo downbeat.
// Pattern parallelo a scheduleBeatsPerBarChange; stessa validazione di
// setSubdivision (rifiuto fuori dominio; swing forzato a 0.5 se il
// multiplier non è 2 — lo swing esiste solo sulle crome).
void MetronomeDSP::scheduleSubdivisionChange(uint8_t multiplier, double swingRatio) {
    if (multiplier < 1 || multiplier > 4) return;
    if (swingRatio < 0.5 || swingRatio >= 1.0) return;
    _pendingScheduledMultiplier = multiplier;
    _pendingScheduledSwing      = (multiplier == 2) ? swingRatio : 0.5;
    _subdivScheduleDirty.store(true, std::memory_order_release);
}

// ATOM C — Cancella cambio subdivision schedulato non ancora scattato.
// I _pendingScheduled* non vengono toccati: non saranno letti finché
// _subdivScheduleDirty è false. Simmetrico a cancelPendingBPB.
// Chiamata INCONDIZIONATA allo stop (B1): se lo stop arriva tra l'armo
// (step d seamless) e il downbeat, il pending della transizione morta
// scatterebbe al primo downbeat del replay, sovrascrivendo il valore
// corretto del prepare (canale scheduled ≠ canale secco: il reload
// risana solo il secco).
void MetronomeDSP::cancelPendingSubdivision() {
    _subdivScheduleDirty.store(false, std::memory_order_release);
}

// Strada A — Schedula cambio accent pattern senza il check length
// != _beatsPerBar (necessario al pre-load quando _beatsPerBar è OLD).
// L'exchange a inizio buffer (in processBuffer) consuma _patternDirty
// e copia _pendingPattern in _accentPattern: tra inizio buffer e
// downbeat di transizione non esistono BeatEvent della sezione
// precedente da pubblicare, quindi nessun effetto udibile.
void MetronomeDSP::scheduleAccentPatternChange(const uint8_t* pattern, uint32_t length) {
    // A445 — il 16 che era scritto qui è la lunghezza dei due vettori degli accenti: ora si legge da
    // EngineDomain.h (kMaxBeatsPerBar). La condizione è quella di prima.
    if (length == 0 || length > engine_domain::kMaxBeatsPerBar) return;
    std::memcpy(_pendingPattern, pattern, length);
    _pendingPatternLength = (uint8_t)length;
    _patternDirty.store(true, std::memory_order_release);
}

// --- Fase VOL: setter (chiamare solo da audioQueue, mai dal RT thread) ---

void MetronomeDSP::setAccentVolume(double v) {
    _pendingAccentVolume = v;
    _volumeDirty.store(true, std::memory_order_release);
}

void MetronomeDSP::setBeatVolume(double v) {
    _pendingBeatVolume = v;
    _volumeDirty.store(true, std::memory_order_release);
}

void MetronomeDSP::setSubdivVolume(double v) {
    _pendingSubdivVolume = v;
    _volumeDirty.store(true, std::memory_order_release);
}

void MetronomeDSP::setMuted(bool muted) {
    _pendingMuted = muted;
    _volumeDirty.store(true, std::memory_order_release);
}

bool MetronomeDSP::setBeatsPerBar(uint32_t beatsPerBar) {
    // A445 (parte 2, par. 2.2) — la guardia PRIMA di ogni scrittura: con un metro fuori dal dominio del motore
    // (EngineDomain.h: 1…16 battiti) la chiamata esce senza scrivere nessun campo, quindi anche la posizione
    // nella battuta (_currentBeatInBar) e il motivo degli accenti restano com'erano. Prima il metro e la
    // posizione si scrivevano comunque, e la condizione «fra 1 e 16» proteggeva solo il motivo: con 0 il battito
    // dopo faceva il resto per zero, con 17 o più la lettura degli accenti usciva dal vettore (referto A440,
    // par. 8 e). Dentro il dominio le scritture sono quelle di prima, nello stesso ordine (la condizione sul
    // motivo, ora sempre vera, non c'è più). Real-time: due confronti di un intero.
    if (!engine_domain::isBeatsPerBarInDomain(beatsPerBar)) return false;
    _beatsPerBar      = beatsPerBar;
    _currentBeatInBar = 0;
    std::memset(_pendingPattern, 0, beatsPerBar);
    _pendingPattern[0]    = 1;
    _pendingPatternLength = (uint8_t)beatsPerBar;
    _patternDirty.store(true, std::memory_order_release);
    return true;
}

void MetronomeDSP::setSubdivision(uint8_t multiplier, double swingRatio) {
    if (multiplier < 1 || multiplier > 4) return;
    if (swingRatio < 0.5 || swingRatio >= 1.0) return;
    _pendingMultiplier  = multiplier;
    _pendingSwingRatio  = (multiplier == 2) ? swingRatio : 0.5;
    _subdivDirty.store(true, std::memory_order_release);
}

double MetronomeDSP::subdivIntervalForPhase(double spb, bool phase) const {
    if (_subdivisionMultiplier == 2 && _swingRatio > 0.5) {
        return phase ? (1.0 - _swingRatio) * spb : _swingRatio * spb;
    }
    return spb / _subdivisionMultiplier;
}

void MetronomeDSP::setAccentPattern(const uint8_t* pattern, uint32_t length) {
    // A445 — come in scheduleAccentPatternChange: il 16 si legge da EngineDomain.h. La condizione è quella di prima.
    if (length == 0 || length != _beatsPerBar || length > engine_domain::kMaxBeatsPerBar) return;
    std::memcpy(_pendingPattern, pattern, length);
    _pendingPatternLength = (uint8_t)length;
    _patternDirty.store(true, std::memory_order_release);
}

void MetronomeDSP::setAbsolutePositionForTesting(uint64_t pos) {
    _startAbsoluteBeat      = 0.0;
    _absoluteSamplePosition = pos;
    _currentBeatInBar       = 0;
    double spb              = (_sampleRate * 60.0) / _bpm;
    double exactBeats       = (double)pos / spb;
    uint64_t nextBeatIdx    = (uint64_t)std::ceil(exactBeats - 1e-9);
    _exactNextBeatSample    = (double)nextBeatIdx * spb;
    _pendingBeatIdx         = (int64_t)nextBeatIdx;   // A432 — qui l'origine è 0: l'indice è assoluto
}

bool MetronomeDSP::resetForStart(double startBeat) {
    // A432 (parte 2b) — il DSP rifiuta un battito fuori dominio (VERIFICA_REFEREE_A432_PARTE2A_OPUS, par. 3.3).
    // Il dominio è un numero finito maggiore o uguale a zero. Con un negativo, NaN o infinito la chiamata esce
    // senza scrivere nessun campo: prima il cursore nasceva dalla conversione di un double negativo o non
    // finito in un intero senza segno (non definita), e l'origine e il battito in attesa prendevano il valore.
    // Real-time: una classificazione (std::isfinite) e un confronto di un double; su audioQueue.
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.2 e 2.8; seguito 1, par. 1.1). Qui sopra «Il
    // dominio è un numero finito maggiore o uguale a zero» e «una classificazione (std::isfinite) e un confronto»
    // non valgono più: il dominio di A432 ha in più un tetto, 0…1e11 (EngineDomain.h). Un battito finito ma
    // enorme prima passava e la conversione del cursore qui sotto usciva dal campo dell'intero (non definita):
    // ora è rifiutato come i negativi, NaN e gli infiniti. Real-time: due confronti di un double.
    if (!engine_domain::isDspBeatInDomain(startBeat)) return false;
    // Fresh play: fissa la phase origin e azzera il contatore di battuta.
    // Primo click al sample corrispondente a _startAbsoluteBeat (downbeat).
    _startAbsoluteBeat      = startBeat;
    double spb              = (_sampleRate * 60.0) / _bpm;
    _absoluteSamplePosition = (uint64_t)std::round(startBeat * spb);
    _currentBeatInBar       = 0;
    _pendingBeatIdx         = 0;   // A432 — il battito in attesa è l'origine stessa
    _exactNextBeatSample    = startBeat * spb;
    _swingPhase = false;
    // B7-A3 — nota di correttezza (ratifica 03/07): con startBeat=0 la
    // giustificazione "0·spb=0" copre _absoluteSamplePosition e
    // _exactNextBeatSample, NON questo ramo: _exactNextSubdivSample resta
    // proporzionale allo spb del _bpm corrente (potenzialmente vecchio in
    // adaptive, dove _bpm arriva dalla mappa solo al primo buffer-top). È
    // comunque sicuro: con startBeat=0 il primo sample processato È il
    // downbeat (_exactNextBeatSample=0 coincide con currentAbsolute=0 a i=0)
    // → isBeatSample vero al primo giro → isSubdivSample forzato false dalla
    // guardia "&& !isBeatSample" (processBuffer) → questo tracker viene
    // riscritto al beat con lo spb GIÀ aggiornato dal follower, prima che
    // una sottodivisione possa mai uscire col valore vecchio.
    if (_subdivisionMultiplier > 1) {
        _exactNextSubdivSample = _exactNextBeatSample + subdivIntervalForPhase(spb, false);
    } else {
        _exactNextSubdivSample = std::numeric_limits<double>::max();
    }
    return true;
}

void MetronomeDSP::setBeatPosition(double beatPosition) {
    // Resume (post-interruzione/recovery): NON tocca _startAbsoluteBeat.
    // NB (Bug 2.b): il Link phase sync NON passa più di qui — usa
    // setBeatPositionTimeOnly. Questa resta per il solo Resume.
    // Griglia coerente relativa a _startAbsoluteBeat per entrambi
    // _currentBeatInBar e _exactNextBeatSample.
    // A432 (parte 2b) — lo stesso dominio di resetForStart (un numero finito maggiore o uguale a zero): la
    // chiamata rifiutata esce senza scrivere nessun campo; prima il cursore qui sotto nasceva dalla conversione
    // non definita di un double negativo o non finito. Real-time: una classificazione e un confronto.
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.2 e 2.8; seguito 1, par. 1.1). Qui sopra «(un
    // numero finito maggiore o uguale a zero)» e «una classificazione e un confronto» non valgono più: il
    // dominio è lo stesso di resetForStart oggi, 0…1e11 (EngineDomain.h); un battito finito ma enorme non entra
    // più. Real-time: due confronti di un double.
    if (!engine_domain::isDspBeatInDomain(beatPosition)) return;
    double spb              = (_sampleRate * 60.0) / _bpm;
    _absoluteSamplePosition = (uint64_t)std::round(beatPosition * spb);
    double epsilon          = 0.5 / _sampleRate * (_bpm / 60.0);

    // Indice del prossimo beat, relativo a _startAbsoluteBeat
    double relative         = beatPosition - _startAbsoluteBeat;
    double nextRelativeIdx  = std::ceil(relative - epsilon);
    int64_t beatIdx         = (int64_t)nextRelativeIdx;
    int64_t beatInBar       = beatIdx % (int64_t)_beatsPerBar;
    if (beatInBar < 0) beatInBar += _beatsPerBar;
    _currentBeatInBar       = (uint32_t)beatInBar;
    _pendingBeatIdx         = beatIdx;   // A432 — la stessa identità che dà il campione qui sotto

    // Sample del prossimo beat: phase origin + indice relativo
    double nextAbsoluteBeat = _startAbsoluteBeat + nextRelativeIdx;
    _exactNextBeatSample    = nextAbsoluteBeat * spb;
    // A432 (parte 2a) — il battito in attesa mai nel passato (VERIFICA_REFEREE_A432_PARTE1,
    // par. 3.2). Il cursore è round(posizione) e il battito in attesa è quello entro mezzo
    // campione prima della posizione (epsilon): con la posizione fra 0,40 e 0,49 campioni dopo
    // il battito i due arrotondamenti si separano e il campione arrotondato del battito resta un
    // campione prima del cursore. Stessa regola di setBPM: confronto sul campione ARROTONDATO,
    // il campione va al cursore, l'identità non cambia. Prima della risincronizzazione delle
    // suddivisioni qui sotto, che parte dal campione già messo a posto.
    // Real-time: uno std::round, un confronto, un'assegnazione; su audioQueue.
    if (std::round(_exactNextBeatSample) < (double)_absoluteSamplePosition) {
        _exactNextBeatSample = (double)_absoluteSamplePosition;
    }
    // Sincronizza tracker suddivisioni al prossimo confine di beat
    _swingPhase = false;
    if (_subdivisionMultiplier > 1) {
        double firstInterval = subdivIntervalForPhase(spb, false);
        double fromPrevBeat  = _exactNextBeatSample - spb + firstInterval;
        _exactNextSubdivSample = (fromPrevBeat > (double)_absoluteSamplePosition)
                                 ? fromPrevBeat
                                 : _exactNextBeatSample + firstInterval;
    } else {
        _exactNextSubdivSample = std::numeric_limits<double>::max();
    }
}

// === Bug 2.b — Variante solo-temporale di setBeatPosition (Direzione 2) ===
// Allinea la timeline a campioni (_absoluteSamplePosition / _exactNextBeatSample
// + tracker suddivisioni) al beat assoluto richiesto da Link sync_phase, SENZA
// ri-derivare _currentBeatInBar. La fase di battuta resta governata dal contatore
// di sezione in processBuffer, ancorato al downbeat dallo swap SEAMLESS.
// FIX-B (Ferita B): la ri-derivazione del prossimo beat è MARK-PRESERVING —
// l'etichetta del mark pendente attraversa la correzione invariata (frazionaria)
// o shiftata della sola parte intera del salto (re-map quantum, benigno come
// sempre). Il ceil amnesico, che mangiava (avanti) o duplicava (indietro) un
// click reale quando la correzione attraversava un confine di beat, esce dal
// percorso insieme alla sua finestra epsilon.
void MetronomeDSP::setBeatPositionTimeOnly(double beatPosition) {
    // Guardia: beat negativi (beat-zero di sessione nel futuro, re-anchor
    // post-attach) renderebbero UB il cast uint64 sotto, con mitraglia di
    // click a sample 0. Hazard PRE-esistente e identico col vecchio ceil:
    // chiuso alla fonte. Nessuna correzione persa: il gate L2 richiama a
    // ogni buffer finché il beat non è ≥ 0.
    // ⚠️ COMPLETATO A452 (07/12/2026; mandato A452, B.11; VERIFICA_REFEREE_A451, par. 4, punto 13). La frase qui
    // sopra, «il gate L2 richiama a ogni buffer finché il beat non è ≥ 0», è vera, ma solo per una ragione che
    // sta fuori da questo file: la correzione rifiutata si ripete al buffer dopo perché il battito che Swift legge
    // dal sequencer sotto lo zero virtuale vale 0 (MIDISequencer::getBeatPosition, «if (virtSample < 0) virtSample
    // = 0»), quindi la fase locale resta ferma, lo scarto da Link resta sopra la soglia e la correzione riparte.
    // Se un giorno il sequencer rifiutasse i battiti negativi o li leggesse com'è scritto, questa ripetizione non
    // sarebbe più garantita. E nella scorta del rientro passa una correzione sola: lì una prima correzione
    // rifiutata non si ripete (referto A451, par. 2 c, punti 2 e 9). Questa funzione resta senza esito (B.1).
    // A432 (parte 2b) — la guardia prende lo stesso dominio delle altre (VERIFICA_REFEREE_A432_PARTE2A_OPUS,
    // par. 3.7): un numero finito maggiore o uguale a zero. «beatPosition < 0.0» lasciava passare NaN e
    // +infinito, che arrivavano al cast qui sotto e all'identità del battito in attesa. I battiti negativi di
    // Link restano rifiutati come prima. Real-time: una classificazione e un confronto di un double.
    // ⚠️ CORRETTO A445 (30/11/2026; mandato A445 parte 2, par. 2.2 e 2.8; seguito 1, par. 1.1). Qui sopra «un
    // numero finito maggiore o uguale a zero» e «una classificazione e un confronto di un double» non valgono
    // più: il dominio è 0…1e11 (EngineDomain.h), lo stesso delle altre due guardie del battito; un battito finito
    // ma enorme non entra più. Real-time: due confronti di un double.
    if (!engine_domain::isDspBeatInDomain(beatPosition)) return;

    double spb              = (_sampleRate * 60.0) / _bpm;

    // Distanza fisica al mark pendente, in beat, catturata PRIMA di muovere
    // la timeline (ORDINE OBBLIGATORIO). Differenza CORTA sull'asse campioni:
    // mai posizioni assolute storiche, robusta attraverso i cambi tempo.
    // Clamp difensivo: sotto 0 = mark perso dalla race storica dell'== (il
    // fire-asap sotto lo recupera entro mezzo beat); sopra 1.5 = stato fuori
    // contratto, limitato per non flippare l'etichetta.
    double aheadBeats       = (_exactNextBeatSample
                               - (double)_absoluteSamplePosition) / spb;
    if (aheadBeats < 0.0) aheadBeats = 0.0;
    if (aheadBeats > 1.5) aheadBeats = 1.5;

    _absoluteSamplePosition = (uint64_t)std::round(beatPosition * spb);

    // Etichetta del mark pendente nella NUOVA timeline = etichetta nuova di
    // "adesso" + distanza fisica. Identità: relative+aheadBeats = R + δ (la
    // frazione d'anticipo del mark si elide). round(): |frac(δ)| < 0.5 →
    // etichetta PRESERVATA (gate 0.01 / drift ~0.025 → margine >10×);
    // re-map intero ±k → etichetta shiftata di k (= comportamento storico:
    // cambia il nome del beat, non la fisica del click).
    // NB: nessuna scrittura di _currentBeatInBar (vedi commento sopra).
    double relative         = beatPosition - _startAbsoluteBeat;
    double pendingRelIdx    = std::round(relative + aheadBeats);
    _exactNextBeatSample    = (_startAbsoluteBeat + pendingRelIdx) * spb;
    // A432 — l'identità del battito in attesa nella linea nuova. Vale anche quando il fire-asap
    // qui sotto mette il battito a «subito»: il clamp sposta il campione, non il nome.
    _pendingBeatIdx         = (int64_t)pendingRelIdx;

    // Fire-asap: se la correzione ha scavalcato in avanti il mark pendente,
    // il suo sample è nel passato del nuovo cursore e l'uguaglianza stretta
    // di processBuffer (:283) non scatterebbe MAI PIÙ (silenzio perpetuo).
    // Col clamp il click arretrato esce al 1° sample del processBuffer dello
    // STESSO giro di scheduleNextBuffer, in ritardo dell'ampiezza dello
    // scavalco (0,2 ms nel caso RUN6; fino a ~δ nei casi sopra-soglia); la
    // griglia rientra alla prima correzione gated successiva. Durante il
    // drain (_sectionEndPending) processBuffer è saltato: il mark "surfa"
    // sul cursore senza mai sparare, e ogni ripartenza passa da
    // resetForStart/setBeatPosition che riscrivono la terna.
    if (_exactNextBeatSample < (double)_absoluteSamplePosition) {
        _exactNextBeatSample = (double)_absoluteSamplePosition;
    }

    // Sincronizza tracker suddivisioni al prossimo confine di beat
    _swingPhase = false;
    if (_subdivisionMultiplier > 1) {
        double firstInterval = subdivIntervalForPhase(spb, false);
        double fromPrevBeat  = _exactNextBeatSample - spb + firstInterval;
        _exactNextSubdivSample = (fromPrevBeat > (double)_absoluteSamplePosition)
                                 ? fromPrevBeat
                                 : _exactNextBeatSample + firstInterval;
    } else {
        _exactNextSubdivSample = std::numeric_limits<double>::max();
    }
}

// === A424/A432 — rinomina il battito in attesa (P26) ===
// Cambia solo l'etichetta del battito che processBuffer suonerà per primo (e, di seguito,
// di tutti quelli dopo): _currentBeatInBar entra solo nell'accento, nella spia (la fotografia
// _diagBeatInBar, che non cambia nessun click), nel proprio incremento e nel cancello dei
// cambi armati. Il momento del click in attesa è _exactNextBeatSample sulla linea
// _absoluteSamplePosition, che qui non si tocca; neanche _pendingBeatIdx (l'identità) e
// l'origine. Con un cambio armato (metro, tempo, suddivisione) il cancello si apre sul nuovo
// «uno»: i click dopo lo scambio cambiano campione (vedi il contratto in MetronomeDSP.h).
// Real-time (Costituzione V5, par. 4): una lettura e un confronto di un intero, un modulo
// e una scrittura di un intero. Nessuna allocazione, nessun lucchetto, nessuna riga di
// registro. Chiamare SOLO su audioQueue, prima di processBuffer.
void MetronomeDSP::renamePendingBeat(uint32_t beatInBar) {
    if (_beatsPerBar == 0) return;
    _currentBeatInBar = beatInBar % _beatsPerBar;
}

// === Bug 2.b — SPIA passiva: drain consumer (thread NON-RT). ===
// SPSC: unico consumer (questo), unico producer (thread audio via pushDiag).
// Copia i record disponibili in `out`, avanza readIdx. Nessun lock.
size_t MetronomeDSP::drainDiag(MetronomeDiagRecord* out, size_t maxOut) {
    uint64_t r = _diagRead.load(std::memory_order_relaxed);
    const uint64_t w = _diagWrite.load(std::memory_order_acquire);
    size_t n = 0;
    while (r < w && n < maxOut) {
        out[n++] = _diagRing[r & (kDiagRingCap - 1)];
        ++r;
    }
    _diagRead.store(r, std::memory_order_release);
    return n;
}

std::vector<BeatEvent> MetronomeDSP::processBuffer(uint32_t bufferSize) {
    // --- Fase VOL: PRIMA istruzione assoluta — dirty-check volume/mute ---
    if (_volumeDirty.load(std::memory_order_acquire)) {
        _accentVolume = _pendingAccentVolume;
        _beatVolume   = _pendingBeatVolume;
        _subdivVolume = _pendingSubdivVolume;
        _muted        = _pendingMuted;
        _volumeDirty.store(false, std::memory_order_release);
    }

    std::vector<BeatEvent> beats;

    // === B7-A3 — Follower adattivo: update di _bpm a INIZIO buffer ===
    // Mappa-vince (ratifica 03/07): in adaptive il tempo viene dalla TempoMap,
    // letta UNA volta per buffer alla posizione corrente. Scrittura DIRETTA di
    // _bpm (stessa ownership dello swap al downbeat sotto): NIENTE setBPM, che
    // riscala il mark e sposterebbe un beat già schedulato a metà gap — salto
    // di fase vietato; il nuovo tempo agisce dal += spb successivo.
    // Contratto dominio-clock (② in TempoMap.h): _absoluteSamplePosition è
    // legittimo qui SOLO sotto le precondizioni IMPOSTE dal setter — stesso
    // sample-rate (rifiuto al set) e start allineato (resetForStart(0), nessun
    // reposition con mappa attiva nello scope A3). Lo stato adaptive è letto
    // UNA volta per buffer (decisione coerente per l'intero giro, anche per il
    // gate al downbeat sotto). RT-safe: atomic acquire + binary search su
    // array preallocato — zero alloc/lock/syscall (Costituzione §4).
    const bool adaptive = _adaptiveActive.load(std::memory_order_acquire);
    if (adaptive) {
        const MapSlot& slot = _mapSlots[_activeMapSlot.load(std::memory_order_acquire)];
        _bpm = tempomap::bpmAt(slot.points, slot.count, _absoluteSamplePosition);
    }

    double spb = (_sampleRate * 60.0) / _bpm;

    if (_patternDirty.exchange(false, std::memory_order_acquire)) {
        std::memcpy(_accentPattern, _pendingPattern, _pendingPatternLength);
    }

    if (_subdivDirty.exchange(false, std::memory_order_acquire)) {
        _subdivisionMultiplier = _pendingMultiplier;
        _swingRatio            = _pendingSwingRatio;
        _swingPhase            = false;
        if (_subdivisionMultiplier > 1) {
            double firstInterval = subdivIntervalForPhase(spb, false);
            double fromPrevBeat  = _exactNextBeatSample - spb + firstInterval;
            _exactNextSubdivSample = (fromPrevBeat > (double)_absoluteSamplePosition)
                                     ? fromPrevBeat
                                     : _exactNextBeatSample + firstInterval;
        } else {
            _exactNextSubdivSample = std::numeric_limits<double>::max();
        }
    }

    for (uint32_t i = 0; i < bufferSize; ++i) {
        uint64_t currentAbsolute = _absoluteSamplePosition + i;
        uint64_t roundedNextBeat = (uint64_t)std::round(_exactNextBeatSample);

        bool isBeatSample  = (currentAbsolute == roundedNextBeat);
        bool isSubdivSample = false;
        if (_subdivisionMultiplier > 1) {
            uint64_t roundedNextSubdiv = (uint64_t)std::round(_exactNextSubdivSample);
            isSubdivSample = (currentAbsolute == roundedNextSubdiv) && !isBeatSample;
        }

        if (isBeatSample) {
            // === Bug 2.b — SPIA passiva (no-op se disabilitata) ===
            // Snapshot dell'asse ACCENTO PRIMA dello swap/incremento. Nessun
            // os_log/malloc/lock: solo cattura locale + push lock-free a valle.
            const uint32_t _diagBeatInBar = _currentBeatInBar;  // indice accento di QUESTO beat
            const uint32_t _diagBpbBefore = _beatsPerBar;       // metro prima dello swap
            if (!_muted) {
                BeatEvent ev;
                ev.offset = i;
                ev.accent = (_accentPattern[_currentBeatInBar] > 0);
                ev.isBeat = true;
                // Fase VOL: gain applicato in Swift al momento della scrittura PCM.
                // _accentVolume/_beatVolume/_subdivVolume sono accessibili via BeatEvent.volume
                // ma poiché BeatEvent non ha campo volume, il gain viene letto da AudioEngine
                // tramite le proprietà pubblicate. Il mute blocca qui l'emissione dell'evento.
                beats.push_back(ev);
            }
            // Strada A — Atomic exchange BPB + BPM al downbeat.
            // Ordine: BPB prima di BPM. L'ordine reciproco BPB↔BPM non ha
            // importanza tra loro — ciascuno precede il proprio consumer:
            // BPB precede il modulo % _beatsPerBar (riga sotto),
            // BPM precede _exactNextBeatSample += spb (riga sotto-sotto).
            if (_currentBeatInBar == 0) {
                if (_bpbChangeDirty.exchange(false, std::memory_order_acquire)) {
                    _beatsPerBar = _pendingBeatsPerBar;
                }
                // B7-A3 — GATING SELETTIVO (ratifica 03/07): in adaptive viene
                // saltato SOLO lo scambio BPM (mappa-vince sul TEMPO); lo
                // scambio BPB qui sopra resta ATTIVO — tempo e metro sono
                // ortogonali, il metro continua a seguire le sezioni anche in
                // adaptive. Il flag _bpmChangeDirty NON viene consumato qui:
                // i transiti di modo lo azzerano via cancelPendingBPM()
                // (setter, non-RT). `adaptive` è lo snapshot di inizio buffer:
                // decisione coerente per l'intero giro.
                if (!adaptive
                    && _bpmChangeDirty.exchange(false, std::memory_order_acquire)) {
                    _bpm = _pendingBPM;
                    spb  = (_sampleRate * 60.0) / _bpm;
                }
                // ATOM C — swap subdivision al downbeat (blocco separato,
                // ratifica ①). NON gated su `adaptive` (come BPB sopra:
                // la suddivisione segue la sezione, tempo⊥suddivisione).
                // Ratifica ③: _swingPhase NON toccato qui — lo resetta il
                // ri-arm del tracker più sotto quando multiplier>1;
                // irrilevante a multiplier==1. Ratifica ⑤:
                // _exactNextSubdivSample NON toccato qui — lo ricalcola lo
                // stesso ri-arm col multiplier/spb nuovi; a multiplier==1
                // resta stantio ma MAI letto (isSubdivSample è calcolato
                // solo con _subdivisionMultiplier > 1).
                if (_subdivScheduleDirty.exchange(false, std::memory_order_acquire)) {
                    _subdivisionMultiplier = _pendingScheduledMultiplier;
                    _swingRatio            = _pendingScheduledSwing;
                }
            }
            // Push spia DOPO lo swap (beatsPerBar aggiornato), PRIMA dell'incremento.
            // bpbSwapFired inferito dal post-stato (nessuna scrittura aggiunta alle
            // righe di produzione sopra): downbeat + metro cambiato ⇒ swap scattato.
            if (_diagEnabled.load(std::memory_order_acquire)) {   // acquire: vede _diagSeq=0 (release in setDiagEnabled)
                pushDiag((uint64_t)currentAbsolute, _exactNextBeatSample,
                         _diagBeatInBar, _beatsPerBar,
                         (_diagBeatInBar == 0u) && (_beatsPerBar != _diagBpbBefore));
            }
            _currentBeatInBar = (_currentBeatInBar + 1) % _beatsPerBar;
            _exactNextBeatSample += spb;
            ++_pendingBeatIdx;   // A432 — un intero in più per battito uscito (anche col click muto)
            if (_subdivisionMultiplier > 1) {
                _swingPhase            = false;
                _exactNextSubdivSample = (double)currentAbsolute + subdivIntervalForPhase(spb, false);
            }
        } else if (isSubdivSample) {
            if (!_muted) {
                BeatEvent ev;
                ev.offset = i;
                ev.accent = false;
                ev.isBeat = false;
                beats.push_back(ev);
            }
            _swingPhase            = !_swingPhase;
            _exactNextSubdivSample = (double)currentAbsolute + subdivIntervalForPhase(spb, _swingPhase);
        }
    }

    _absoluteSamplePosition += bufferSize;
    // B7-A3 — battito cardiaco RT per la guardia anti-flip di setTempoMap
    // (incremento a FINE buffer = "questo giro è concluso, slot non più in
    // lettura"). Relaxed: conta e basta, stesso pattern di _diagWrite.
    _processedBufferCount.fetch_add(1, std::memory_order_relaxed);
    return beats;
}
