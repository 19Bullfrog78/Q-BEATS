#import "MIDIEngineBridge.h"
#import <CoreMIDI/CoreMIDI.h>
#import <CoreMIDI/MIDINetworkSession.h>
#include <mach/mach_time.h>
#import <os/log.h>
#import <string.h>
#include <atomic>
#include <vector>
#include "../../core_engine/MIDISequencer.h"

struct MIDIEngine {
    MIDIClientRef   client;
    MIDIEndpointRef virtualSource;   // Out
    MIDIEndpointRef virtualDest;     // In
    
    MIDIPortRef _inputPort;
    MIDIPortRef _outputPort;
    MIDIEndpointRef _physicalDestinations[32];
    std::vector<MIDIEndpointRef> _connectedSources;
    std::atomic<int> _physicalDestCount;
    dispatch_queue_t _scanQueue; // seriale, label "com.qbeats.midi.scan"
    // === SOLO-G1-PEZZO-1-M1 · A394 (05/10/2026) — «MIDI COLLEGATO»: la lettura che il motore
    // aveva e non esponeva (A393 §6.3; BOX5 «Sette regole di metodo», n. 5). Quante sorgenti
    // fisiche presenti ha trovato l'ultimo riconto: scritto alla fine di ogni riconto, sulla coda
    // del riconto; letto da Swift con midi_engine_physical_source_count e consegnato dal richiamo
    // «riconto finito» (scanDoneCallback), chiamato sulla stessa coda, anche al primo riconto di
    // midi_engine_start. ⛔ Quali sorgenti si collegano NON cambia: il conteggio è una lettura a
    // parte, nello stesso giro.
    std::atomic<int> _physicalSourceCount;
    void (*scanDoneCallback)(int physicalSourceCount, void* userData);
    void* scanDoneUserData;

    MIDISequencer sequencer;
    ScheduledEventBuffer outBuffer;
    Byte _processPacketBuffer[4 + MAX_EVENTS_PER_BUFFER * 16];

    uint64_t lastSamplePosition;
    uint64_t lastMachTime;
    double   sampleRate;

    void (*receiveCallback)(const uint8_t*, uint32_t, void*);
    void* receiveUserData;

    mach_timebase_info_data_t timebaseInfo;



    MIDIEngine() {
        client = 0;
        virtualSource = 0;
        virtualDest = 0;
        _inputPort = 0;
        _outputPort = 0;
        _physicalDestCount.store(0);
        _physicalSourceCount.store(0);
        scanDoneCallback = nullptr;
        scanDoneUserData = nullptr;
        lastSamplePosition = 0;
        lastMachTime = 0;
        sampleRate = 48000.0;
        receiveCallback = nullptr;
        receiveUserData = nullptr;
        _scanQueue = nullptr;
        memset(_processPacketBuffer, 0, sizeof(_processPacketBuffer));
    }

    // A394 — cosa conta come «apparecchio» (punto 98 del foglio Solo REV17: «Verde fisso = un
    // apparecchio MIDI e' collegato»): una sorgente che
    //  (a) ha un'entità — Apple, MIDIEndpointGetEntity: «Virtual sources and destinations don't
    //      have entities.» (https://developer.apple.com/documentation/coremidi/midiendpointgetentity(_:_:)):
    //      così restano fuori le sorgenti virtuali delle altre app;
    //  (b) non è offline — Apple, kMIDIPropertyOffline: «A value of 1 indicates the device is
    //      temporarily absent and offline, and 0 indicates the object is present.»
    //      (https://developer.apple.com/documentation/coremidi/kmidipropertyoffline).
    // La propria sorgente virtuale e la rete MIDI sono già fuori nel giro del riconto, come oggi.
    static bool isPhysicalPresentSource(MIDIEndpointRef ep) {
        MIDIEntityRef entity = 0;
        if (MIDIEndpointGetEntity(ep, &entity) != noErr || entity == 0) return false;
        SInt32 offline = 0;
        if (MIDIObjectGetIntegerProperty(ep, kMIDIPropertyOffline, &offline) == noErr && offline != 0) return false;
        return true;
    }

    void scanAndConnectPhysicalPorts() {
        // Step 1 — disconnetti tutte le sorgenti fisiche attualmente connesse
        for (MIDIEndpointRef ep : _connectedSources) {
            MIDIPortDisconnectSource(_inputPort, ep);
        }
        _connectedSources.clear();

        // Step 2 — enumera e connetti sorgenti fisiche
        int physicalSources = 0;   // A394 — solo conteggio: non decide cosa si collega
        int srcCount = (int)MIDIGetNumberOfSources();
        for (int i = 0; i < srcCount; i++) {
            MIDIEndpointRef ep = MIDIGetSource(i);
            if (ep == virtualSource) continue; // evita echo loop
            
            MIDINetworkSession *session = [MIDINetworkSession defaultSession];
            if (ep == session.sourceEndpoint || ep == session.destinationEndpoint) {
                // Skip Network MIDI endpoints to prevent echo loop
                continue;
            }
            MIDIPortConnectSource(_inputPort, ep, NULL);
            _connectedSources.push_back(ep);
            // A394 — la stessa sorgente che si collega qui sopra conta come «apparecchio» solo se
            // ha un'entità e non è offline (isPhysicalPresentSource).
            if (isPhysicalPresentSource(ep)) physicalSources++;
        }

        // Step 3 — enumera destinazioni fisiche
        int newDestCount = 0;
        int destTotal = (int)MIDIGetNumberOfDestinations();
        for (int i = 0; i < destTotal; i++) {
            MIDIEndpointRef ep = MIDIGetDestination(i);
            if (ep == virtualDest) continue; // evita echo loop

            MIDINetworkSession *session = [MIDINetworkSession defaultSession];
            if (ep == session.sourceEndpoint) {
                // Skip only network source to prevent echo loop
                // destinationEndpoint must be included to send MIDI to network peers
                continue;
            }
            if (newDestCount >= 32) continue;          // bounds check — mai overflow
            _physicalDestinations[newDestCount++] = ep;
        }

        // Step 4 — aggiorna contatore con release ordering
        _physicalDestCount.store(newDestCount, std::memory_order_release);

        // A394 — Step 5: il conteggio delle sorgenti fisiche presenti e il richiamo «riconto
        // finito», sulla coda del riconto (mai sul render callback né su midiReceiveProc).
        _physicalSourceCount.store(physicalSources, std::memory_order_release);
        if (scanDoneCallback) scanDoneCallback(physicalSources, scanDoneUserData);
    }
};

static inline uint64_t nanosToMach(uint64_t nanos,
                                    const mach_timebase_info_data_t& tb) {
    return ((__uint128_t)nanos * tb.denom) / tb.numer;
}

static void midiReceiveProc(const MIDIPacketList* pktList,
                            void* readProcRefCon,
                            void* srcConnRefCon)
{
    MIDIEngine* engine = (MIDIEngine*)readProcRefCon;
    if (!engine || !engine->receiveCallback) return;

    const MIDIPacket* packet = &pktList->packet[0];
    for (UInt32 i = 0; i < pktList->numPackets; ++i) {
        engine->receiveCallback(packet->data, (uint32_t)packet->length, engine->receiveUserData);
        packet = MIDIPacketNext(packet);
    }
}

static void midiNotifyProc(const MIDINotification *message, void *refCon) {
    MIDIEngine* engine = (MIDIEngine*)refCon;
    if (message->messageID == kMIDIMsgObjectAdded ||
        message->messageID == kMIDIMsgObjectRemoved) {
        os_log(OS_LOG_DEFAULT,
            "[Q-BEATS][MIDI] Oggetto MIDI aggiunto/rimosso — dispatch scanAndConnect");
        dispatch_async(dispatch_get_main_queue(), ^{
            midi_engine_scan_connect_ports(refCon);
        });
    }
    if (message->messageID == kMIDIMsgSetupChanged) {
        dispatch_async(engine->_scanQueue, ^{
            engine->scanAndConnectPhysicalPorts();
        });
    }
}

void* midi_engine_create(void)
{
    MIDIEngine* engine = new MIDIEngine();
    mach_timebase_info(&engine->timebaseInfo);
    return engine;
}

void midi_engine_destroy(void* handle)
{
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;
    midi_engine_stop(handle);
    delete engine;
}

bool midi_engine_start(void* handle)
{
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return false;

    OSStatus result;

    // 1. Crea _scanQueue
    engine->_scanQueue = dispatch_queue_create("com.qbeats.midi.scan", DISPATCH_QUEUE_SERIAL);

    // 2. Registra il client e la notify
    result = MIDIClientCreate(CFSTR("Q-BEATS"), midiNotifyProc, engine, &engine->client);
    if (result != noErr) return false;

    // 3. Crea porta input fisica
    MIDIInputPortCreate(engine->client, CFSTR("Q-BEATS In"), midiReceiveProc, engine, &engine->_inputPort);

    // 4. Crea porta output fisica
    MIDIOutputPortCreate(engine->client, CFSTR("Q-BEATS Out"), &engine->_outputPort);

    // La prima scan sincrona viene posticipata dopo la creazione delle virtual ports

    result = MIDISourceCreate(engine->client, CFSTR("Q-BEATS Virtual Out"), &engine->virtualSource);
    if (result != noErr) {
        MIDIClientDispose(engine->client);
        engine->client = 0;
        return false;
    }

    result = MIDIDestinationCreate(engine->client, CFSTR("Q-BEATS Virtual In"), midiReceiveProc, engine, &engine->virtualDest);
    if (result != noErr) {
        MIDIEndpointDispose(engine->virtualSource);
        engine->virtualSource = 0;
        MIDIClientDispose(engine->client);
        engine->client = 0;
        return false;
    }

    // 5. Prima scan sincrona (DOPO aver creato virtualSource e virtualDest)
    dispatch_sync(engine->_scanQueue, ^{ engine->scanAndConnectPhysicalPorts(); });

    // Network MIDI restore — rispetta la preferenza utente persistita in NSUserDefaults.
    // Default OFF: il socket multicast/Bonjour di MIDINetworkSession può interferire
    // con il discovery UDP di Ableton Link. Se l'utente non ha mai abilitato
    // Network MIDI, parte spento.
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    BOOL desired = [defaults boolForKey:@"networkMIDIEnabled"];
    MIDINetworkSession *session = [MIDINetworkSession defaultSession];
    if (desired) {
        session.connectionPolicy = MIDINetworkConnectionPolicy_Anyone;
        session.enabled = YES;
    } else {
        session.enabled = NO;
    }
    os_log(OS_LOG_DEFAULT,
        "[Q-BEATS][NET] Network MIDI restore: desired=%d enabled=%d policy=%ld",
        desired, session.isEnabled, (long)session.connectionPolicy);

#if DEBUG
    os_log(OS_LOG_DEFAULT, "Q-BEATS MIDIEngine started successfully");
#endif


    return true;
}

void midi_engine_stop(void* handle)
{
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;

    // 1. Drena la scan queue — deve essere la prima operazione assoluta
    if (engine->_scanQueue) {
        dispatch_sync(engine->_scanQueue, ^{});
    }

    // 2. Disconnetti sorgenti fisiche PRIMA di disporre le porte
    for (MIDIEndpointRef ep : engine->_connectedSources) {
        if (engine->_inputPort) MIDIPortDisconnectSource(engine->_inputPort, ep);
    }
    engine->_connectedSources.clear();


    // 4. Dispose porte ed endpoint nell'ordine corretto
    if (engine->virtualDest)   { MIDIEndpointDispose(engine->virtualDest);   engine->virtualDest = 0; }
    if (engine->virtualSource) { MIDIEndpointDispose(engine->virtualSource); engine->virtualSource = 0; }
    if (engine->_inputPort)    { MIDIPortDispose(engine->_inputPort);        engine->_inputPort = 0; }
    if (engine->_outputPort)   { MIDIPortDispose(engine->_outputPort);       engine->_outputPort = 0; }
    if (engine->client)        { MIDIClientDispose(engine->client);          engine->client = 0; }
}

void midi_engine_sync_clock(void* handle,
                            uint64_t currentSamplePosition,
                            uint64_t machTimeAtBufferStart,
                            double   sampleRate)
{
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;
    engine->lastSamplePosition = currentSamplePosition;
    engine->lastMachTime = machTimeAtBufferStart;
    // A452 (mandato A452, B.2) — la copia della frequenza si scrive solo se il sequencer ha accettato il valore.
    // Prima si scriveva comunque, e prima della chiamata: dopo un rifiuto (frequenza fuori dal dominio del
    // motore) la copia aveva gia' il valore rifiutato, il confronto qui sotto dava «uguale» e il sequencer non
    // veniva piu' richiamato. Ora dopo un rifiuto la copia resta quella di prima: la chiamata dopo trova ancora
    // «diversa» e riprova. Dentro il dominio non cambia niente: stessa chiamata al sequencer, stessa copia.
    // Nessuna riga di registro, nessuna allocazione: questa funzione gira a ogni buffer.
    if (engine->sampleRate != sampleRate) {
        if (engine->sequencer.setSampleRate(sampleRate)) {
            engine->sampleRate = sampleRate;
        }
    }
}

void midi_engine_send(void* handle,
                      const uint8_t* packet,
                      uint32_t length,
                      uint64_t samplePosition)
{
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine || !engine->virtualSource || length == 0) return;

    uint64_t sampleOffset = samplePosition - engine->lastSamplePosition;
    double   offsetNanos  = ((double)sampleOffset / engine->sampleRate) * 1.0e9;
    uint64_t targetMach   = engine->lastMachTime + nanosToMach((uint64_t)offsetNanos, engine->timebaseInfo);

    Byte virtualPacketBuffer[256];
    MIDIPacketList* pktList = (MIDIPacketList*)virtualPacketBuffer;
    MIDIPacket* pkt = MIDIPacketListInit(pktList);
    pkt = MIDIPacketListAdd(pktList, sizeof(virtualPacketBuffer), pkt, targetMach, length, packet);
    if (pkt) {
        MIDIReceived(engine->virtualSource, pktList);
    }

    // Lettura con acquire ordering — OBBLIGATORIO
    int count = engine->_physicalDestCount.load(std::memory_order_acquire);

    if (count > 0) {
        // Buffer stack sicuro per MIDIPacketList
        Byte packetBuffer[256];
        MIDIPacketList* physPacketList = (MIDIPacketList*)packetBuffer;
        MIDIPacket* physPkt = MIDIPacketListInit(physPacketList);
        physPkt = MIDIPacketListAdd(physPacketList, sizeof(packetBuffer),
                                   physPkt, targetMach, length, packet);

        // Invia a tutte le destinazioni fisiche
        for (int i = 0; i < count; i++) {
            MIDISend(engine->_outputPort, engine->_physicalDestinations[i], physPacketList);
        }
    }
}

void midi_engine_set_receive_callback(void* handle,
                                      void (*callback)(const uint8_t*, uint32_t, void*),
                                      void* userData)
{
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;
    engine->receiveCallback = callback;
    engine->receiveUserData = userData;
}

// A452 (mandato A452, B.1) — rende l'esito del sequencer; col puntatore nullo il sequencer non viene chiamato e
// l'esito e' false.
bool midi_engine_set_bpm(void* handle, double bpm) {
    if (!handle) return false;
    MIDIEngine* engine = (MIDIEngine*)handle;
    return engine->sequencer.setBPM(bpm);
}

void midi_engine_set_pattern(void* handle, const MIDIEvent* events, uint32_t count, uint32_t lengthTicks) {
    if (!handle) return;
    MIDIEngine* engine = (MIDIEngine*)handle;
    std::vector<MIDIEvent> patternEvents;
    patternEvents.reserve(count);
    for (uint32_t i = 0; i < count; ++i) {
        patternEvents.push_back(events[i]);
    }
    engine->sequencer.setPattern(patternEvents, lengthTicks);
}

void midi_engine_process(void* handle, uint32_t bufferSize) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine || !engine->virtualSource || bufferSize == 0) return;

    engine->sequencer.processBuffer(engine->lastSamplePosition, bufferSize, engine->outBuffer);
    if (engine->outBuffer.count == 0) return;

    MIDIPacketList* pktList = (MIDIPacketList*)engine->_processPacketBuffer;
    MIDIPacket* pkt = MIDIPacketListInit(pktList);

    for (uint32_t i = 0; i < engine->outBuffer.count; ++i) {
        ScheduledEvent& se = engine->outBuffer.events[i];
        
        uint64_t sampleOffset = se.samplePosition - engine->lastSamplePosition;
        double offsetNanos = ((double)sampleOffset / engine->sampleRate) * 1.0e9;
        uint64_t targetMach = engine->lastMachTime + nanosToMach((uint64_t)offsetNanos, engine->timebaseInfo);

        pkt = MIDIPacketListAdd(pktList, sizeof(engine->_processPacketBuffer), pkt, targetMach, se.event.length, se.event.data);
        if (!pkt) break; 
    }


    MIDIReceived(engine->virtualSource, pktList);

    int count = engine->_physicalDestCount.load(std::memory_order_acquire);
    for (int i = 0; i < count; ++i) {
        MIDIEndpointRef dest = engine->_physicalDestinations[i];
        MIDISend(engine->_outputPort, dest, pktList);
    }
}

void midi_engine_network_enable(void* handle) {
    if (!handle) return;
    MIDINetworkSession* session = [MIDINetworkSession defaultSession];
    session.connectionPolicy = MIDINetworkConnectionPolicy_Anyone;
    session.enabled = YES;
    os_log(OS_LOG_DEFAULT, "Q-BEATS Network MIDI enabled");
}

void midi_engine_network_disable(void* handle) {
    if (!handle) return;
    MIDINetworkSession* session = [MIDINetworkSession defaultSession];
    session.enabled = NO;
    os_log(OS_LOG_DEFAULT, "Q-BEATS Network MIDI disabled");
}

void midi_engine_scan_connect_ports(void* handle) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;
    dispatch_async(engine->_scanQueue, ^{
        engine->scanAndConnectPhysicalPorts();
    });
}

// === SOLO-G1-PEZZO-1-M1 · A394 (05/10/2026) — «MIDI collegato» ===
int midi_engine_physical_source_count(void* handle) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return 0;
    return engine->_physicalSourceCount.load(std::memory_order_acquire);
}

void midi_engine_set_scan_done_callback(void* handle,
                                        void (*callback)(int physicalSourceCount, void* userData),
                                        void* userData) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;
    // Registrato da AudioEngine.init PRIMA di midi_engine_start, quando la coda del riconto non
    // esiste ancora: nessun riconto può essere in corso.
    engine->scanDoneCallback = callback;
    engine->scanDoneUserData = userData;
}

double midi_engine_get_beat_position(void* handle) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return 0.0;
    return engine->sequencer.getBeatPosition(engine->lastSamplePosition);
}
double midi_engine_get_beat_at_time(void* handle, uint64_t hostTime) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return 0.0;
    // Proietta hostTime in sample space usando l'ultimo sync point.
    // lastMachTime e lastSamplePosition sono aggiornati ad ogni sync_clock.
    // Questo calcolo è valido anche quando midi_engine_process() è fermo.
    if (hostTime < engine->lastMachTime) return midi_engine_get_beat_position(handle);
    uint64_t elapsedTicks  = hostTime - engine->lastMachTime;
    double   elapsedNanos  = (double)elapsedTicks
                           * engine->timebaseInfo.numer
                           / engine->timebaseInfo.denom;
    double   elapsedSecs   = elapsedNanos / 1e9;
    uint64_t currentSample = engine->lastSamplePosition
                           + (uint64_t)(elapsedSecs * engine->sampleRate);
    return engine->sequencer.getBeatPosition(currentSample);
}

void midi_engine_set_beat_position(void* handle, double targetBeats) {
    MIDIEngine* engine = (MIDIEngine*)handle;
    if (!engine) return;
    engine->sequencer.setBeatPosition(targetBeats, engine->lastSamplePosition);
}
