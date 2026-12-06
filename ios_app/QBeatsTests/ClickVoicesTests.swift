import XCTest

// === A449 — banco delle voci del click (`ClickVoices`, banco Models), mandato A449 par. 5 e seguito 1 par. 2 ===
// Quattro gruppi, coi nomi delle funzioni che cominciano con la lettera del gruppo:
//  a) «uguale a oggi»: il codice delle tre code e degli eventi com'era fino ad A448, riscritto qui sotto come funzione di
//     riferimento (`a449TodayBuffer`), contro il tipo nuovo, buffer per buffer, dove due click dello stesso tipo non si
//     accavallano. Uguali bit per bit (A.7);
//  b) «la somma esatta»: un secondo riferimento fuori linea (`A449ExactSum`: ogni click intero sommato dal suo campione,
//     ogni campione col guadagno del buffer in cui cade), contro il tipo nuovo dove i click si accavallano; e la prova di
//     A.3 (nessuna voce rubata a regime, in 945 casi);
//  c) il furto: la voce più vecchia finisce con la sfumatura di A.4, le altre restano intere, nessun salto oltre il limite;
//  d) gli azzeramenti di A.6 e il controllo dello svuotamento.
// Gli eventi li dà `A449DSPModel`, che rifà i campioni del DSP a regime (`core_engine/MetronomeDSP.cpp`): il banco Swift
// non compila il DSP (`ios_app/project.yml`, il bersaglio QBeatsTests). `testB_ModelloUgualeAlDSPVero` lo lega al DSP vero
// con campioni presi dal DSP in locale.

// MARK: - I campioni del click

/// Copia di `AudioEngine.generateClickSamples` (AudioEngine.swift:10989-10999 @ 4762e71b), con la frequenza dei campioni
/// come argomento al posto della proprietà `sampleRate`: 40 ms, lo stesso inviluppo, la stessa ampiezza.
private func a449ClickSamples(frequency: Double, sampleRate: Double) -> [Float] {
    let freq       : Float = Float(frequency)
    let durationMs : Float = 40.0
    let frameCount = Int(Float(sampleRate) * durationMs / 1000.0)
    let decayRate  : Float = 80.0
    var samples = [Float](repeating: 0.0, count: frameCount)
    for i in 0..<frameCount {
        let t        = Float(i) / Float(sampleRate)
        let envelope = expf(-decayRate * t)
        samples[i]   = sinf(2.0 * Float.pi * freq * t) * envelope * 0.8
    }
    return samples
}

/// I tre click a una frequenza dei campioni, come li rigenera `applySampleRateQ` (AudioEngine.swift:10777-10779 @ 4762e71b):
/// 1000 Hz il battito, 1500 l'accento, 800 la suddivisione. L'indice del tipo è quello di `ClickVoices.Kind`.
private struct A449Clicks {
    let sampleRate: Double
    let byKind: [[Float]]

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
        byKind = [a449ClickSamples(frequency: 1000.0, sampleRate: sampleRate),
                  a449ClickSamples(frequency: 1500.0, sampleRate: sampleRate),
                  a449ClickSamples(frequency: 800.0, sampleRate: sampleRate)]
    }

    /// I campioni di un click (uguali per i tre tipi).
    var length: Int { byKind[0].count }
    /// I campioni della sfumatura del furto: 2 ms arrotondati verso il basso (A.4).
    var fadeLength: Int { Int((sampleRate * ClickVoices.fadeSeconds).rounded(.down)) }

    func makeVoices() -> ClickVoices {
        let voices = ClickVoices()
        voices.load(beat: byKind[0], accent: byKind[1], subdivision: byKind[2], sampleRate: sampleRate)
        return voices
    }
}

/// Un buffer di campioni fuori dai vettori di Swift, come `floatChannelData` del motore.
private final class A449Buffer {
    let pointer: UnsafeMutablePointer<Float>
    let count: Int

    init(count: Int) {
        self.count = count
        pointer = UnsafeMutablePointer<Float>.allocate(capacity: count)
        pointer.initialize(repeating: 0.0, count: count)
    }

    deinit { pointer.deallocate() }

    func clear() { pointer.initialize(repeating: 0.0, count: count) }

    /// Tutti i campioni sono lo zero positivo, bit per bit.
    var isSilent: Bool {
        for i in 0..<count where pointer[i].bitPattern != 0 { return false }
        return true
    }

    func sameBits(as other: A449Buffer) -> Bool {
        memcmp(pointer, other.pointer, count * MemoryLayout<Float>.stride) == 0
    }
}

// MARK: - Gli eventi di un buffer

/// Gli eventi di un buffer come li passa il ponte al motore (`metronome_processBuffer`, MetronomeDSPBridge.mm:107-124 @
/// 4762e71b): tre vettori di 16 posti e il conto; oltre il sedicesimo l'evento si perde. In più, per ogni evento, il segno
/// del battito zittito (`muteThisEvent`, A421 U9).
private struct A449BufferEvents {
    static let maxBeats = 16
    var offsets = [UInt32](repeating: 0, count: A449BufferEvents.maxBeats)
    var accents = [UInt8](repeating: 0, count: A449BufferEvents.maxBeats)
    var isBeats = [UInt8](repeating: 0, count: A449BufferEvents.maxBeats)
    var mutes   = [Bool](repeating: false, count: A449BufferEvents.maxBeats)
    var count: UInt32 = 0

    mutating func clear() { count = 0 }

    mutating func append(offset: UInt32, accent: Bool, isBeat: Bool, muted: Bool = false) {
        if Int(count) >= A449BufferEvents.maxBeats { return }
        let i = Int(count)
        offsets[i] = offset
        accents[i] = accent ? 1 : 0
        isBeats[i] = isBeat ? 1 : 0
        mutes[i]   = muted
        count += 1
    }

    /// Il tipo dell'evento `i`, come lo decide il motore: accento, se no battito, se no suddivisione.
    func kind(_ i: Int) -> ClickVoices.Kind {
        if accents[i] != 0 { return .accent }
        if isBeats[i] != 0 { return .beat }
        return .subdivision
    }
}

// MARK: - Il riferimento «uguale a oggi»

/// Lo stato di prima: i tre vettori dei campioni e le tre code (AudioEngine.swift:520-522 e :526-528 @ 4762e71b).
private struct A449TodayState {
    var clickSamples              : [Float] = []
    var accentedClickSamples      : [Float] = []
    var subdivisionClickSamples   : [Float] = []
    var clickPlayhead        : Int = -1
    var accentPlayhead       : Int = -1
    var subdivPlayhead       : Int = -1

    init(_ clicks: A449Clicks) {
        clickSamples = clicks.byKind[0]
        accentedClickSamples = clicks.byKind[1]
        subdivisionClickSamples = clicks.byKind[2]
    }
}

/// IL CODICE DI PRIMA, riscritto come riferimento: le tre code (AudioEngine.swift:11619-11645 @ 4762e71b) e la scrittura
/// degli eventi (AudioEngine.swift:12042-12055 @ 4762e71b), con le stesse righe e gli stessi tipi. Cambia solo da dove
/// vengono i valori: lo stato sta in `s`, e volumi, muto, eventi e `muteThisEvent` sono argomenti (nel motore sono
/// proprietà e variabili di `scheduleNextBuffer`). `bufferSize` è `AVAudioFrameCount`, cioè `UInt32`.
private func a449TodayBuffer(_ s: inout A449TodayState, dst: UnsafeMutablePointer<Float>, bufferSize: UInt32,
                             events: A449BufferEvents,
                             beatVolume: Double, accentVolume: Double, subdivVolume: Double, clickMuted: Bool) {
    let offsets = events.offsets
    let accents = events.accents
    let isBeats = events.isBeats
    let beatCount = events.count

    let muteGain: Float = clickMuted ? 0.0 : 1.0

    if s.clickPlayhead >= 0 && !s.clickSamples.isEmpty {
        let remaining = s.clickSamples.count - s.clickPlayhead
        let writeLen  = min(remaining, Int(bufferSize))
        let gain      = Float(beatVolume) * muteGain
        for j in 0..<writeLen { dst[j] += s.clickSamples[s.clickPlayhead + j] * gain }
        s.clickPlayhead += writeLen
        if s.clickPlayhead >= s.clickSamples.count { s.clickPlayhead = -1 }
    }

    if s.accentPlayhead >= 0 && !s.accentedClickSamples.isEmpty {
        let remaining = s.accentedClickSamples.count - s.accentPlayhead
        let writeLen  = min(remaining, Int(bufferSize))
        let gain      = Float(accentVolume) * muteGain
        for j in 0..<writeLen { dst[j] += s.accentedClickSamples[s.accentPlayhead + j] * gain }
        s.accentPlayhead += writeLen
        if s.accentPlayhead >= s.accentedClickSamples.count { s.accentPlayhead = -1 }
    }

    if s.subdivPlayhead >= 0 && !s.subdivisionClickSamples.isEmpty {
        let remaining = s.subdivisionClickSamples.count - s.subdivPlayhead
        let writeLen  = min(remaining, Int(bufferSize))
        let gain      = Float(subdivVolume) * muteGain
        for j in 0..<writeLen { dst[j] += s.subdivisionClickSamples[s.subdivPlayhead + j] * gain }
        s.subdivPlayhead += writeLen
        if s.subdivPlayhead >= s.subdivisionClickSamples.count { s.subdivPlayhead = -1 }
    }

    if beatCount > 0 {
        for i in 0..<Int(beatCount) {
            let offset   = Int(offsets[i])
            let isAccent = accents[i]  != 0
            let isBeat   = isBeats[i]  != 0
            let muteThisEvent = events.mutes[i]

            let samples: [Float]
            let gain: Float
            if isAccent    { samples = s.accentedClickSamples; gain = Float(accentVolume) * muteGain }
            else if isBeat { samples = s.clickSamples; gain = Float(beatVolume) * muteGain }
            else           { samples = s.subdivisionClickSamples; gain = Float(subdivVolume) * muteGain }
            // A421 — U9: il battito zittito non scrive campioni e non arma la coda del click.
            guard offset < Int(bufferSize), !samples.isEmpty, !muteThisEvent else { continue }
            let writeLen = min(samples.count, Int(bufferSize) - offset)
            for j in 0..<writeLen { dst[offset + j] += samples[j] * gain }
            if writeLen < samples.count {
                if isAccent    { s.accentPlayhead = writeLen }
                else if isBeat { s.clickPlayhead  = writeLen }
                else           { s.subdivPlayhead = writeLen }
            }
        }
    }
}

/// Lo stesso buffer col tipo nuovo, chiamato come lo chiama `AudioEngine.scheduleNextBuffer` da A449: `beginBuffer` al
/// posto delle tre code, `addEvent` al posto della scrittura di ogni evento, coi guadagni calcolati allo stesso modo.
private func a449VoicesBuffer(_ voices: ClickVoices, dst: UnsafeMutablePointer<Float>, bufferSize: UInt32,
                              events: A449BufferEvents,
                              beatVolume: Double, accentVolume: Double, subdivVolume: Double, clickMuted: Bool) {
    let muteGain: Float = clickMuted ? 0.0 : 1.0
    voices.beginBuffer(into: dst, frames: Int(bufferSize),
                       beatGain: Float(beatVolume) * muteGain,
                       accentGain: Float(accentVolume) * muteGain,
                       subdivisionGain: Float(subdivVolume) * muteGain)
    for i in 0..<Int(events.count) {
        let offset   = Int(events.offsets[i])
        let isAccent = events.accents[i] != 0
        let isBeat   = events.isBeats[i] != 0
        let kind: ClickVoices.Kind
        let gain: Float
        if isAccent    { kind = .accent; gain = Float(accentVolume) * muteGain }
        else if isBeat { kind = .beat; gain = Float(beatVolume) * muteGain }
        else           { kind = .subdivision; gain = Float(subdivVolume) * muteGain }
        voices.addEvent(kind, offset: offset, gain: gain, muted: events.mutes[i], into: dst)
    }
}

// MARK: - Gli eventi del DSP a regime

/// I CAMPIONI DEGLI EVENTI COME LI DÀ IL DSP, a regime (tempo, suddivisione e swing fissi). Provenienza, tutto in
/// `core_engine/MetronomeDSP.cpp` @ 4762e71b: il costruttore (:10-43: metro 4, accento sul primo battito, suddivisione ×1),
/// `setSubdivision` (:273-279), `subdivIntervalForPhase` (:281-287), `resetForStart` (:312-345, qui col battito 0) e
/// `processBuffer` (:536-665). Il DSP guarda ogni campione del buffer; qui si salta da un evento al successivo: fra due
/// eventi lo stato non cambia, quindi i campioni sono gli stessi. Il battito esce al campione arrotondato di
/// `_exactNextBeatSample`, che poi avanza della durata del battito; dopo un battito la prima suddivisione è attesa al suo
/// campione intero più il passo, e dopo ogni suddivisione la successiva al suo campione intero più il passo; una
/// suddivisione sullo stesso campione del battito non esce. Non rifà: i cambi di tempo e di metro, la mappa del tempo, i
/// salti di posizione, il muto del DSP.
private struct A449DSPModel {
    private let sampleRate: Double
    private let bpm: Double
    private let beatsPerBar: UInt32 = 4
    private var currentBeatInBar: UInt32 = 0
    private var absoluteSamplePosition: UInt64 = 0
    private var exactNextBeatSample: Double = 0.0
    private var subdivisionMultiplier: UInt8 = 1
    private var swingRatio: Double = 0.5
    private var exactNextSubdivSample: Double = Double.greatestFiniteMagnitude
    private var swingPhase = false
    private var pendingMultiplier: UInt8 = 1
    private var pendingSwingRatio: Double = 0.5
    private var subdivDirty = false
    /// Il motivo degli accenti sui quattro battiti (`_accentPattern`): alla nascita solo il primo.
    var accentPattern: [UInt8] = [1, 0, 0, 0]

    init(sampleRate: Double, bpm: Double) {
        self.sampleRate = sampleRate
        self.bpm = bpm
    }

    /// La durata del battito in campioni.
    var samplesPerBeat: Double { (sampleRate * 60.0) / bpm }

    mutating func setSubdivision(_ multiplier: UInt8, swingRatio: Double) {
        if multiplier < 1 || multiplier > 4 { return }
        if swingRatio < 0.5 || swingRatio >= 1.0 { return }
        pendingMultiplier = multiplier
        pendingSwingRatio = (multiplier == 2) ? swingRatio : 0.5
        subdivDirty = true
    }

    private func subdivIntervalForPhase(_ spb: Double, _ phase: Bool) -> Double {
        if subdivisionMultiplier == 2 && swingRatio > 0.5 {
            return phase ? (1.0 - swingRatio) * spb : swingRatio * spb
        }
        return spb / Double(subdivisionMultiplier)
    }

    /// `resetForStart(0.0)`.
    mutating func resetForStart() {
        let spb = (sampleRate * 60.0) / bpm
        absoluteSamplePosition = 0
        currentBeatInBar = 0
        exactNextBeatSample = 0.0
        swingPhase = false
        if subdivisionMultiplier > 1 {
            exactNextSubdivSample = exactNextBeatSample + subdivIntervalForPhase(spb, false)
        } else {
            exactNextSubdivSample = Double.greatestFiniteMagnitude
        }
    }

    mutating func processBuffer(_ bufferSize: UInt32, into events: inout A449BufferEvents) {
        events.clear()
        let spb = (sampleRate * 60.0) / bpm

        if subdivDirty {
            subdivDirty = false
            subdivisionMultiplier = pendingMultiplier
            swingRatio = pendingSwingRatio
            swingPhase = false
            if subdivisionMultiplier > 1 {
                let firstInterval = subdivIntervalForPhase(spb, false)
                let fromPrevBeat = exactNextBeatSample - spb + firstInterval
                exactNextSubdivSample = (fromPrevBeat > Double(absoluteSamplePosition))
                    ? fromPrevBeat
                    : exactNextBeatSample + firstInterval
            } else {
                exactNextSubdivSample = Double.greatestFiniteMagnitude
            }
        }

        let bufferEnd = absoluteSamplePosition + UInt64(bufferSize)
        var cursor = absoluteSamplePosition
        while cursor < bufferEnd {
            // Il prossimo campione, da `cursor` in poi, che è il battito in attesa o la suddivisione in attesa. Sullo stesso
            // campione vince il battito (`isSubdivSample = … && !isBeatSample`).
            var next = bufferEnd
            var nextIsBeat = false
            let roundedNextBeat = UInt64(exactNextBeatSample.rounded())
            if roundedNextBeat >= cursor && roundedNextBeat < bufferEnd {
                next = roundedNextBeat
                nextIsBeat = true
            }
            if subdivisionMultiplier > 1 {
                let roundedNextSubdiv = UInt64(exactNextSubdivSample.rounded())
                if roundedNextSubdiv >= cursor && roundedNextSubdiv < next {
                    next = roundedNextSubdiv
                    nextIsBeat = false
                }
            }
            if next >= bufferEnd { break }
            let offset = UInt32(next - absoluteSamplePosition)
            if nextIsBeat {
                events.append(offset: offset, accent: accentPattern[Int(currentBeatInBar)] > 0, isBeat: true)
                currentBeatInBar = (currentBeatInBar + 1) % beatsPerBar
                exactNextBeatSample += spb
                if subdivisionMultiplier > 1 {
                    swingPhase = false
                    exactNextSubdivSample = Double(next) + subdivIntervalForPhase(spb, false)
                }
            } else {
                events.append(offset: offset, accent: false, isBeat: false)
                swingPhase.toggle()
                exactNextSubdivSample = Double(next) + subdivIntervalForPhase(spb, swingPhase)
            }
            cursor = next + 1
        }
        absoluteSamplePosition += UInt64(bufferSize)
    }
}

/// Un caso a regime.
private struct A449Case {
    let sampleRate: Double
    let bpm: Double
    let multiplier: UInt8
    let swing: Double

    /// Per esempio «48000/374/x4/50»: frequenza, tempo (la parte intera), suddivisione, swing in centesimi.
    var label: String { "\(Int(sampleRate))/\(Int(bpm))/x\(multiplier)/\(Int((swing * 100.0).rounded()))" }

    func makeDSP() -> A449DSPModel {
        var dsp = A449DSPModel(sampleRate: sampleRate, bpm: bpm)
        dsp.setSubdivision(multiplier, swingRatio: swing)
        dsp.resetForStart()
        return dsp
    }

    /// I buffer che servono per `beats` battiti, e almeno `atLeast`.
    func bufferCount(beats: Double, atLeast: Int) -> Int {
        let spb = (sampleRate * 60.0) / bpm
        return max(atLeast, Int((beats * spb / Double(a449BufferSize)).rounded(.up)))
    }
}

/// I campioni di un buffer del motore (`AudioEngine.bufferSize`, AudioEngine.swift:516 @ 4762e71b).
private let a449BufferSize: UInt32 = 512

/// Le sei suddivisioni della griglia: ×1, ×2 con lo swing 0,5, 0,6 e 0,75, ×3, ×4.
private let a449GridSubdivisions: [(UInt8, Double)] = [(1, 0.5), (2, 0.5), (2, 0.6), (2, 0.75), (3, 0.5), (4, 0.5)]

/// La distanza più corta, in campioni, fra due eventi di fila dello stesso tipo nei primi `buffers` buffer del caso.
private func a449MinSameKindGap(_ c: A449Case, buffers: Int) -> Int {
    var dsp = c.makeDSP()
    var events = A449BufferEvents()
    var last = [-1, -1, -1]
    var minGap = Int.max
    for b in 0..<buffers {
        dsp.processBuffer(a449BufferSize, into: &events)
        for i in 0..<Int(events.count) {
            let kind = events.kind(i).rawValue
            let at = b * Int(a449BufferSize) + Int(events.offsets[i])
            if last[kind] >= 0 { minGap = min(minGap, at - last[kind]) }
            last[kind] = at
        }
    }
    return minGap
}

/// Volumi e muto di un buffer: cambiano da un buffer all'altro, con passi diversi per i tre tipi; un volume vale anche zero.
private struct A449Mix {
    let beatVolume: Double
    let accentVolume: Double
    let subdivVolume: Double
    let clickMuted: Bool

    private static let table: [Double] = [0.8, 1.0, 0.4, 0.0, 0.65]

    init(buffer b: Int) {
        beatVolume = A449Mix.table[(b / 3) % 5]
        accentVolume = A449Mix.table[(b / 5 + 1) % 5]
        subdivVolume = A449Mix.table[(b / 2 + 3) % 5]
        clickMuted = (b / 41) % 3 == 1
    }

    /// I guadagni dei tre tipi, nell'ordine di `ClickVoices.Kind`, calcolati come nel motore.
    var gains: [Float] {
        let muteGain: Float = clickMuted ? 0.0 : 1.0
        return [Float(beatVolume) * muteGain, Float(accentVolume) * muteGain, Float(subdivVolume) * muteGain]
    }
}

// MARK: - Il riferimento «la somma esatta»

/// Un click del riferimento fuori linea: parte al campione assoluto `at`; se `fadeFrom` c'è, la sua voce è rubata da quel
/// campione e finisce con la sfumatura lineare di A.4.
private struct A449RefClick {
    let at: Int
    let kind: Int
    var fadeFrom: Int? = nil
}

/// LA SOMMA ESATTA, fuori linea: ogni click intero sommato dal suo campione, ogni campione moltiplicato (in `Float`, come
/// nel motore) per il guadagno del suo tipo nel buffer in cui cade, e i prodotti sommati in `Double`. La sfumatura, dove
/// c'è: peso 1 al passo 0, poi un passo in meno per campione, zero dal passo `fadeLength`.
private struct A449ExactSum {
    let clicks: A449Clicks
    private var alive: [A449RefClick] = []

    init(_ clicks: A449Clicks) { self.clicks = clicks }

    mutating func add(_ click: A449RefClick) { alive.append(click) }

    /// Il buffer che comincia al campione assoluto `start`, lungo `frames`, coi guadagni `gains` (per tipo).
    mutating func buffer(start: Int, frames: Int, gains: [Float], into expected: inout [Double]) {
        let length = clicks.length
        let fadeLength = clicks.fadeLength
        for j in 0..<frames { expected[j] = 0.0 }
        for click in alive {
            let samples = clicks.byKind[click.kind]
            let gain = gains[click.kind]
            let from = max(click.at, start)
            let to = min(click.at + length, start + frames)
            if from >= to { continue }
            for a in from..<to {
                var value = Double(samples[a - click.at] * gain)
                if let fadeFrom = click.fadeFrom, a > fadeFrom {
                    let step = a - fadeFrom
                    value = step >= fadeLength ? 0.0 : value * Double(fadeLength - step) / Double(fadeLength)
                }
                expected[a - start] += value
            }
        }
        alive.removeAll { $0.at + length <= start + frames }
    }
}

/// Il salto naturale più grande fra due campioni di fila di un click, compresi l'attacco da zero e la fine a zero.
private func a449NaturalStep(_ samples: [Float]) -> Double {
    var previous = 0.0
    var step = 0.0
    for sample in samples {
        step = max(step, abs(Double(sample) - previous))
        previous = Double(sample)
    }
    return max(step, abs(previous))
}

/// Il campione più grande, in valore assoluto, di un click.
private func a449Peak(_ samples: [Float]) -> Double {
    var peak = 0.0
    for sample in samples { peak = max(peak, abs(Double(sample))) }
    return peak
}

/// Lo scarto ammesso fra il tipo nuovo e la somma esatta: viene solo dall'ordine delle somme in virgola mobile (A.7) e, nel
/// furto, dalla correzione sommata. Misurato: sotto 2e-7, nel modello di CC e nella CI (referto A449, seguito 1).
private let a449SumTolerance: Double = 1.0e-6

final class ClickVoicesTests: XCTestCase {

    // MARK: Gli attrezzi

    /// Una prova con gli eventi scritti a mano: ogni click parte a un campione assoluto. Rende l'uscita di `buffers` buffer.
    private func runScript(_ voices: ClickVoices, script: [A449RefClick], buffers: Int,
                           frames: Int = Int(a449BufferSize), gains: (Int) -> [Float]) -> [Float] {
        let dst = A449Buffer(count: frames)
        var out = [Float](repeating: 0.0, count: buffers * frames)
        for b in 0..<buffers {
            let g = gains(b)
            dst.clear()
            voices.beginBuffer(into: dst.pointer, frames: frames, beatGain: g[0], accentGain: g[1], subdivisionGain: g[2])
            for click in script where click.at >= b * frames && click.at < (b + 1) * frames {
                let kind = ClickVoices.Kind(rawValue: click.kind) ?? .beat
                voices.addEvent(kind, offset: click.at - b * frames, gain: g[click.kind], muted: false, into: dst.pointer)
            }
            for j in 0..<frames { out[b * frames + j] = dst.pointer[j] }
        }
        return out
    }

    /// La somma esatta degli stessi buffer, coi furti scritti a mano in `expected`.
    private func exactScript(_ clicks: A449Clicks, expected: [A449RefClick], buffers: Int,
                             frames: Int = Int(a449BufferSize), gains: (Int) -> [Float]) -> [Double] {
        var sum = A449ExactSum(clicks)
        for click in expected { sum.add(click) }
        var out = [Double](repeating: 0.0, count: buffers * frames)
        var one = [Double](repeating: 0.0, count: frames)
        for b in 0..<buffers {
            sum.buffer(start: b * frames, frames: frames, gains: gains(b), into: &one)
            for j in 0..<frames { out[b * frames + j] = one[j] }
        }
        return out
    }

    /// Lo scarto più grande fra un'uscita e la sua somma esatta.
    private func maxError(_ out: [Float], _ exact: [Double]) -> Double {
        var worst = 0.0
        for i in 0..<out.count { worst = max(worst, abs(Double(out[i]) - exact[i])) }
        return worst
    }

    /// Fra due campioni di fila della voce rubata (l'uscita meno gli altri click) nessun salto oltre il limite: il salto
    /// naturale del click più il suo picco diviso per i campioni della sfumatura, per il guadagno, più lo scarto delle somme.
    private func assertNoJump(_ out: [Float], clicks: A449Clicks, others: [A449RefClick], stolenKind: Int, gain: Float,
                              buffers: Int, gains: (Int) -> [Float], file: StaticString = #filePath, line: UInt = #line) {
        let rest = exactScript(clicks, expected: others, buffers: buffers, gains: gains)
        let samples = clicks.byKind[stolenKind]
        let limit = Double(gain) * (a449NaturalStep(samples) + a449Peak(samples) / Double(clicks.fadeLength))
            + 2.0 * a449SumTolerance
        var previous = 0.0
        var worst = 0.0
        for i in 0..<out.count {
            let stolen = Double(out[i]) - rest[i]
            worst = max(worst, abs(stolen - previous))
            previous = stolen
        }
        XCTAssertLessThanOrEqual(worst, limit, "un salto nella voce rubata oltre il limite", file: file, line: line)
        XCTAssertGreaterThan(worst, 0.0, "la voce rubata non si vede", file: file, line: line)
    }

    private func fixedGains(_ g: [Float]) -> (Int) -> [Float] {
        return { _ in g }
    }

    // MARK: a) Uguale a oggi

    /// La griglia del mandato a una frequenza: per ogni caso dove due click dello stesso tipo non si accavallano, il
    /// riferimento di prima e il tipo nuovo danno gli stessi bit, buffer per buffer, coi volumi che cambiano, il muto
    /// acceso e spento e un evento zittito ogni sette. Rende i casi confrontati.
    private func sameAsToday(sampleRate: Double, file: StaticString = #filePath, line: UInt = #line) -> [String] {
        let clicks = A449Clicks(sampleRate: sampleRate)
        let reference = A449Buffer(count: Int(a449BufferSize))
        let candidate = A449Buffer(count: Int(a449BufferSize))
        var compared: [String] = []
        for bpm in [20.0, 60.0, 120.0, 240.0, 374.0, 500.0, 999.0] {
            for (multiplier, swing) in a449GridSubdivisions {
                let c = A449Case(sampleRate: sampleRate, bpm: bpm, multiplier: multiplier, swing: swing)
                let buffers = c.bufferCount(beats: 24.0, atLeast: 200)
                if a449MinSameKindGap(c, buffers: buffers) < clicks.length { continue }
                compared.append(c.label)
                var today = A449TodayState(clicks)
                let voices = clicks.makeVoices()
                var dsp = c.makeDSP()
                var events = A449BufferEvents()
                var eventNumber = 0
                for b in 0..<buffers {
                    dsp.processBuffer(a449BufferSize, into: &events)
                    for i in 0..<Int(events.count) {
                        events.mutes[i] = (eventNumber % 7 == 3)
                        eventNumber += 1
                    }
                    let mix = A449Mix(buffer: b)
                    reference.clear()
                    candidate.clear()
                    a449TodayBuffer(&today, dst: reference.pointer, bufferSize: a449BufferSize, events: events,
                                    beatVolume: mix.beatVolume, accentVolume: mix.accentVolume,
                                    subdivVolume: mix.subdivVolume, clickMuted: mix.clickMuted)
                    a449VoicesBuffer(voices, dst: candidate.pointer, bufferSize: a449BufferSize, events: events,
                                     beatVolume: mix.beatVolume, accentVolume: mix.accentVolume,
                                     subdivVolume: mix.subdivVolume, clickMuted: mix.clickMuted)
                    if !reference.sameBits(as: candidate) {
                        XCTFail("\(c.label), buffer \(b): diverso da oggi", file: file, line: line)
                        return compared
                    }
                }
                XCTAssertEqual(voices.stolenVoiceCountForTesting, 0, c.label, file: file, line: line)
                XCTAssertGreaterThanOrEqual(eventNumber, 24, c.label, file: file, line: line)
            }
        }
        return compared
    }

    /// I casi della griglia dove i click non si accavallano, a 48000 Hz: tutti fino a 374 BPM; a 500 ×1, ×2 (anche con lo
    /// swing, che lì dà una suddivisione sola per battito) e ×3; a 999 ×1 e ×2 con lo swing. A 44100 Hz a 999 resta solo
    /// ×1: con lo swing la suddivisione che dovrebbe coincidere col battito esce a volte un campione prima di lui (BUGS,
    /// `TD-suddivisione-in-piu-prima-del-battito`), e due suddivisioni si accavallano.
    func testA_UgualeAOggi_48000() {
        let compared = sameAsToday(sampleRate: 48000.0)
        var expected: [String] = []
        for bpm in [20, 60, 120, 240, 374] {
            for tail in ["x1/50", "x2/50", "x2/60", "x2/75", "x3/50", "x4/50"] { expected.append("48000/\(bpm)/\(tail)") }
        }
        expected += ["48000/500/x1/50", "48000/500/x2/50", "48000/500/x2/60", "48000/500/x2/75", "48000/500/x3/50"]
        expected += ["48000/999/x1/50", "48000/999/x2/60", "48000/999/x2/75"]
        XCTAssertEqual(compared, expected)
    }

    func testA_UgualeAOggi_44100() {
        let compared = sameAsToday(sampleRate: 44100.0)
        var expected: [String] = []
        for bpm in [20, 60, 120, 240, 374] {
            for tail in ["x1/50", "x2/50", "x2/60", "x2/75", "x3/50", "x4/50"] { expected.append("44100/\(bpm)/\(tail)") }
        }
        expected += ["44100/500/x1/50", "44100/500/x2/50", "44100/500/x2/60", "44100/500/x2/75", "44100/500/x3/50"]
        expected += ["44100/999/x1/50"]
        XCTAssertEqual(compared, expected)
    }

    /// Eventi scritti a mano al primo e all'ultimo campione del buffer, dei tre tipi, mai due dello stesso tipo accavallati.
    func testA_EventiAlCampione0EA511() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        var today = A449TodayState(clicks)
        let voices = clicks.makeVoices()
        let reference = A449Buffer(count: Int(a449BufferSize))
        let candidate = A449Buffer(count: Int(a449BufferSize))
        // buffer → (campione, accento, battito)
        let script: [Int: [(UInt32, Bool, Bool)]] = [
            0: [(0, true, true), (511, false, false)],
            1: [(511, false, true)],
            5: [(0, false, false), (511, true, true)],
            6: [(0, false, true)],
            10: [(0, true, true), (0, false, false), (511, false, true)]
        ]
        var written = 0
        for b in 0..<16 {
            var events = A449BufferEvents()
            for (offset, accent, isBeat) in script[b] ?? [] {
                events.append(offset: offset, accent: accent, isBeat: isBeat)
                written += 1
            }
            let mix = A449Mix(buffer: b)
            reference.clear()
            candidate.clear()
            a449TodayBuffer(&today, dst: reference.pointer, bufferSize: a449BufferSize, events: events,
                            beatVolume: mix.beatVolume, accentVolume: mix.accentVolume,
                            subdivVolume: mix.subdivVolume, clickMuted: false)
            a449VoicesBuffer(voices, dst: candidate.pointer, bufferSize: a449BufferSize, events: events,
                             beatVolume: mix.beatVolume, accentVolume: mix.accentVolume,
                             subdivVolume: mix.subdivVolume, clickMuted: false)
            XCTAssertTrue(reference.sameBits(as: candidate), "buffer \(b)")
            if b == 0 { XCTAssertFalse(candidate.isSilent) }
        }
        XCTAssertEqual(written, 9)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0)
        XCTAssertFalse(voices.hasActiveVoice)
    }

    /// A.5 — il click zittito non scrive campioni e non prende una voce: la voce del click di prima va avanti intera.
    func testA_ClickZittitoNonPrendeUnaVoce() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        var today = A449TodayState(clicks)
        let voices = clicks.makeVoices()
        let alone = clicks.makeVoices()
        let reference = A449Buffer(count: Int(a449BufferSize))
        let candidate = A449Buffer(count: Int(a449BufferSize))
        let single = A449Buffer(count: Int(a449BufferSize))
        for b in 0..<6 {
            var events = A449BufferEvents()
            var eventsAlone = A449BufferEvents()
            if b == 0 {
                events.append(offset: 100, accent: false, isBeat: true)
                eventsAlone.append(offset: 100, accent: false, isBeat: true)
            }
            if b == 1 { events.append(offset: 50, accent: false, isBeat: true, muted: true) }
            reference.clear()
            candidate.clear()
            single.clear()
            a449TodayBuffer(&today, dst: reference.pointer, bufferSize: a449BufferSize, events: events,
                            beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
            a449VoicesBuffer(voices, dst: candidate.pointer, bufferSize: a449BufferSize, events: events,
                             beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
            a449VoicesBuffer(alone, dst: single.pointer, bufferSize: a449BufferSize, events: eventsAlone,
                             beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
            XCTAssertTrue(reference.sameBits(as: candidate), "buffer \(b)")
            XCTAssertTrue(single.sameBits(as: candidate), "buffer \(b): il click zittito ha cambiato l'uscita")
            if b == 1 { XCTAssertEqual(voices.activeVoiceCountForTesting(.beat), 1) }
        }
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0)
    }

    /// A.5 — un evento col campione fuori dal buffer si salta: niente campioni, nessuna voce.
    func testA_EventoFuoriDalBufferSiSalta() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        var today = A449TodayState(clicks)
        let voices = clicks.makeVoices()
        let reference = A449Buffer(count: Int(a449BufferSize))
        let candidate = A449Buffer(count: Int(a449BufferSize))
        var events = A449BufferEvents()
        events.append(offset: 512, accent: false, isBeat: true)
        events.append(offset: 600, accent: true, isBeat: true)
        events.append(offset: 100000, accent: false, isBeat: false)
        a449TodayBuffer(&today, dst: reference.pointer, bufferSize: a449BufferSize, events: events,
                        beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
        a449VoicesBuffer(voices, dst: candidate.pointer, bufferSize: a449BufferSize, events: events,
                         beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
        XCTAssertTrue(reference.isSilent)
        XCTAssertTrue(candidate.isSilent)
        XCTAssertFalse(voices.hasActiveVoice)
        voices.addEvent(.beat, offset: -1, gain: 1.0, muted: false, into: candidate.pointer)
        XCTAssertTrue(candidate.isSilent)
        XCTAssertFalse(voices.hasActiveVoice)
    }

    /// Prima che i campioni siano caricati (i vettori vuoti del motore appena nato) non si scrive niente.
    func testA_PrimaDelCaricoNonScriveNiente() {
        let voices = ClickVoices()
        let dst = A449Buffer(count: Int(a449BufferSize))
        voices.addEvent(.beat, offset: 0, gain: 1.0, muted: false, into: dst.pointer)
        voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
        voices.addEvent(.beat, offset: 0, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.accent, offset: 10, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.subdivision, offset: 20, gain: 1.0, muted: false, into: dst.pointer)
        XCTAssertTrue(dst.isSilent)
        XCTAssertFalse(voices.hasActiveVoice)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0)
    }

    /// A 8000 Hz un click (320 campioni) può finire nel buffer in cui nasce: allora non prende una voce, come prima non
    /// armava la coda. Uguale al riferimento, bit per bit.
    func testA_ClickCheFinisceNelBufferNonPrendeUnaVoce() {
        let clicks = A449Clicks(sampleRate: 8000.0)
        XCTAssertEqual(clicks.length, 320)
        var today = A449TodayState(clicks)
        let voices = clicks.makeVoices()
        let reference = A449Buffer(count: Int(a449BufferSize))
        let candidate = A449Buffer(count: Int(a449BufferSize))
        for b in 0..<4 {
            var events = A449BufferEvents()
            if b == 0 {
                events.append(offset: 0, accent: false, isBeat: false)
                events.append(offset: 100, accent: false, isBeat: true)
                events.append(offset: 300, accent: false, isBeat: false)
            }
            if b == 2 { events.append(offset: 192, accent: false, isBeat: false) }
            reference.clear()
            candidate.clear()
            a449TodayBuffer(&today, dst: reference.pointer, bufferSize: a449BufferSize, events: events,
                            beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
            a449VoicesBuffer(voices, dst: candidate.pointer, bufferSize: a449BufferSize, events: events,
                             beatVolume: 0.8, accentVolume: 1.0, subdivVolume: 0.4, clickMuted: false)
            XCTAssertTrue(reference.sameBits(as: candidate), "buffer \(b)")
            if b == 0 {
                // La suddivisione a 0 e il battito a 100 finiscono nel buffer; quella a 300 no.
                XCTAssertEqual(voices.activeVoiceCountForTesting(.beat), 0)
                XCTAssertEqual(voices.activeVoiceCountForTesting(.subdivision), 1)
            }
            if b == 2 { XCTAssertFalse(voices.hasActiveVoice) }
        }
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0)
    }

    // MARK: b) La somma esatta, e nessuna voce rubata

    /// Un caso a regime contro la somma esatta, per `buffers` buffer, coi volumi che cambiano e il muto acceso e spento.
    /// Rende lo scarto più grande; controlla che nessuna voce sia rubata.
    private func exactSum(_ c: A449Case, buffers: Int, file: StaticString = #filePath, line: UInt = #line) -> Double {
        let clicks = A449Clicks(sampleRate: c.sampleRate)
        let voices = clicks.makeVoices()
        var sum = A449ExactSum(clicks)
        var dsp = c.makeDSP()
        var events = A449BufferEvents()
        let dst = A449Buffer(count: Int(a449BufferSize))
        var expected = [Double](repeating: 0.0, count: Int(a449BufferSize))
        var worst = 0.0
        var clickCount = 0
        for b in 0..<buffers {
            dsp.processBuffer(a449BufferSize, into: &events)
            let mix = A449Mix(buffer: b)
            for i in 0..<Int(events.count) {
                sum.add(A449RefClick(at: b * Int(a449BufferSize) + Int(events.offsets[i]), kind: events.kind(i).rawValue))
                clickCount += 1
            }
            sum.buffer(start: b * Int(a449BufferSize), frames: Int(a449BufferSize), gains: mix.gains, into: &expected)
            dst.clear()
            a449VoicesBuffer(voices, dst: dst.pointer, bufferSize: a449BufferSize, events: events,
                             beatVolume: mix.beatVolume, accentVolume: mix.accentVolume,
                             subdivVolume: mix.subdivVolume, clickMuted: mix.clickMuted)
            for j in 0..<Int(a449BufferSize) { worst = max(worst, abs(Double(dst.pointer[j]) - expected[j])) }
        }
        print("[A449][SCARTO] \(c.label) buffer:\(buffers) click:\(clickCount) scarto massimo:\(worst)")
        XCTAssertLessThanOrEqual(worst, a449SumTolerance, c.label, file: file, line: line)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0, c.label, file: file, line: line)
        XCTAssertGreaterThan(clickCount, 250, c.label, file: file, line: line)
        return worst
    }

    private func exactSumAtBothRates(bpm: Double, multiplier: UInt8, swing: Double, buffers: Int = 2000,
                                     file: StaticString = #filePath, line: UInt = #line) {
        for sampleRate in [44100.0, 48000.0] {
            let c = A449Case(sampleRate: sampleRate, bpm: bpm, multiplier: multiplier, swing: swing)
            _ = exactSum(c, buffers: buffers, file: file, line: line)
        }
    }

    // I casi del mandato (par. 5 b): 2000 buffer per frequenza, cioè 4000 buffer per caso.
    func testB_SommaEsatta_375x4() { exactSumAtBothRates(bpm: 375.0, multiplier: 4, swing: 0.5) }
    func testB_SommaEsatta_400x4() { exactSumAtBothRates(bpm: 400.0, multiplier: 4, swing: 0.5) }
    func testB_SommaEsatta_500x4() { exactSumAtBothRates(bpm: 500.0, multiplier: 4, swing: 0.5) }
    func testB_SommaEsatta_999x4() { exactSumAtBothRates(bpm: 999.0, multiplier: 4, swing: 0.5) }
    func testB_SommaEsatta_999Swing075() { exactSumAtBothRates(bpm: 999.0, multiplier: 2, swing: 0.75) }

    /// Gli altri accavallamenti nominati dal referto (par. 3 c): 999 ×2 senza swing e 999 ×3, 1000 buffer per frequenza.
    func testB_SommaEsatta_999x2Ex3() {
        exactSumAtBothRates(bpm: 999.0, multiplier: 2, swing: 0.5, buffers: 1000)
        exactSumAtBothRates(bpm: 999.0, multiplier: 3, swing: 0.5, buffers: 1000)
    }

    /// A.3 — a regime nessuna voce viene rubata: a una frequenza, i 15 tempi per le 7 suddivisioni della sonda del referto
    /// (par. 3 c). Rende il massimo delle voci occupate per tipo alla fine di un buffer.
    private func noStolenVoice(sampleRate: Double, file: StaticString = #filePath, line: UInt = #line) -> [Int] {
        let clicks = A449Clicks(sampleRate: sampleRate)
        let dst = A449Buffer(count: Int(a449BufferSize))
        var maxVoices = [0, 0, 0]
        var cases = 0
        let subdivisions: [(UInt8, Double)] = [(1, 0.5), (2, 0.5), (2, 0.6), (2, 0.66), (2, 0.75), (3, 0.5), (4, 0.5)]
        for bpm in [20.0, 60.0, 91.0, 120.0, 121.0, 130.0, 240.0, 374.0, 375.0, 400.0, 499.5, 500.0, 750.0, 998.7, 999.0] {
            for (multiplier, swing) in subdivisions {
                let c = A449Case(sampleRate: sampleRate, bpm: bpm, multiplier: multiplier, swing: swing)
                // Abbastanza battiti da vedere il giro degli arrotondamenti, senza far crescere il conto dei campioni
                // scritti alle frequenze alte e dei buffer ai tempi lenti: fra 1 e 64 battiti, più la coda dell'ultimo
                // click. Un battito basta a vedere il caso peggiore: a 999 BPM ×4 la terza suddivisione dopo il battito
                // trova vive le prime due. La sonda del referto (par. 3 c) ha fatto girare 1500 battiti per caso sul DSP
                // vero, in locale.
                let spb = (sampleRate * 60.0) / bpm
                let beats = max(1, min(64, min(50000 / (clicks.length * Int(multiplier)), Int(3.0e6 / spb))))
                let samples = Double(beats) * spb + Double(clicks.length)
                let buffers = Int((samples / Double(a449BufferSize)).rounded(.up)) + 2
                let voices = clicks.makeVoices()
                var dsp = c.makeDSP()
                var events = A449BufferEvents()
                var eventCount = 0
                for _ in 0..<buffers {
                    dsp.processBuffer(a449BufferSize, into: &events)
                    eventCount += Int(events.count)
                    dst.clear()
                    a449VoicesBuffer(voices, dst: dst.pointer, bufferSize: a449BufferSize, events: events,
                                     beatVolume: 1.0, accentVolume: 1.0, subdivVolume: 1.0, clickMuted: false)
                    maxVoices[0] = max(maxVoices[0], voices.activeVoiceCountForTesting(.beat))
                    maxVoices[1] = max(maxVoices[1], voices.activeVoiceCountForTesting(.accent))
                    maxVoices[2] = max(maxVoices[2], voices.activeVoiceCountForTesting(.subdivision))
                }
                XCTAssertEqual(voices.stolenVoiceCountForTesting, 0, c.label, file: file, line: line)
                XCTAssertGreaterThanOrEqual(eventCount, beats, c.label, file: file, line: line)
                cases += 1
            }
        }
        XCTAssertEqual(cases, 105, file: file, line: line)
        print("[A449][VOCI] \(Int(sampleRate)) Hz: voci massime battito/accento/suddivisione \(maxVoices)")
        return maxVoices
    }

    // 9 frequenze × 105 casi = 945 casi. A 1000 Hz un click (40 campioni) finisce quasi sempre nel suo buffer e una voce
    // per tipo basta; da 8000 Hz in su le tre voci della suddivisione servono tutte.
    func testB_NessunaVoceRubata_1000() { XCTAssertEqual(noStolenVoice(sampleRate: 1000.0), [1, 1, 1]) }
    func testB_NessunaVoceRubata_8000() { XCTAssertEqual(noStolenVoice(sampleRate: 8000.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_22050() { XCTAssertEqual(noStolenVoice(sampleRate: 22050.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_44100() { XCTAssertEqual(noStolenVoice(sampleRate: 44100.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_48000() { XCTAssertEqual(noStolenVoice(sampleRate: 48000.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_88200() { XCTAssertEqual(noStolenVoice(sampleRate: 88200.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_96000() { XCTAssertEqual(noStolenVoice(sampleRate: 96000.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_192000() { XCTAssertEqual(noStolenVoice(sampleRate: 192000.0), [1, 1, 3]) }
    func testB_NessunaVoceRubata_1000000() { XCTAssertEqual(noStolenVoice(sampleRate: 1000000.0), [1, 1, 3]) }

    /// Tutti i battiti accentati a 999 BPM ×4: il tipo accento da solo, una voce, mai rubata.
    func testB_TuttiAccentiA999NessunaVoceRubata() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let c = A449Case(sampleRate: 48000.0, bpm: 999.0, multiplier: 4, swing: 0.5)
        var dsp = c.makeDSP()
        dsp.accentPattern = [1, 1, 1, 1]
        var events = A449BufferEvents()
        let dst = A449Buffer(count: Int(a449BufferSize))
        var accents = 0
        for _ in 0..<2000 {
            dsp.processBuffer(a449BufferSize, into: &events)
            for i in 0..<Int(events.count) where events.kind(i) == .accent { accents += 1 }
            dst.clear()
            a449VoicesBuffer(voices, dst: dst.pointer, bufferSize: a449BufferSize, events: events,
                             beatVolume: 1.0, accentVolume: 1.0, subdivVolume: 1.0, clickMuted: false)
            XCTAssertEqual(voices.activeVoiceCountForTesting(.beat), 0)
        }
        XCTAssertGreaterThan(accents, 300)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0)
    }

    /// Il modello degli eventi contro il DSP vero: i primi campioni presi in locale da `MetronomeDSP::processBuffer` (il
    /// blob 4762e71b, MSVC, buffer di 512), in tre casi. La lettera è il tipo: A accento, B battito, S suddivisione.
    func testB_ModelloUgualeAlDSPVero() {
        let golden: [(A449Case, [(Int, String)])] = [
            (A449Case(sampleRate: 48000.0, bpm: 999.0, multiplier: 4, swing: 0.5), a449Golden48000x999x4),
            (A449Case(sampleRate: 44100.0, bpm: 374.0, multiplier: 4, swing: 0.5), a449Golden44100x374x4),
            (A449Case(sampleRate: 48000.0, bpm: 998.7, multiplier: 2, swing: 0.66), a449Golden48000x998x2s66)
        ]
        for (c, expected) in golden {
            var dsp = c.makeDSP()
            var events = A449BufferEvents()
            var got: [(Int, String)] = []
            var b = 0
            while got.count < expected.count && b < 100000 {
                dsp.processBuffer(a449BufferSize, into: &events)
                for i in 0..<Int(events.count) {
                    let letter = events.accents[i] != 0 ? "A" : (events.isBeats[i] != 0 ? "B" : "S")
                    got.append((b * Int(a449BufferSize) + Int(events.offsets[i]), letter))
                }
                b += 1
            }
            XCTAssertGreaterThanOrEqual(got.count, expected.count, c.label)
            for i in 0..<min(got.count, expected.count) {
                XCTAssertEqual(got[i].0, expected[i].0, "\(c.label), evento \(i)")
                XCTAssertEqual(got[i].1, expected[i].1, "\(c.label), evento \(i)")
            }
        }
    }

    // MARK: c) Il furto

    /// Seguito 1, par. 2 a — un salto di posizione mette due battiti a 520 campioni (la distanza più corta vista dalla
    /// sonda del referto coi salti a caso, par. 3 c): il battito ha una voce sola, il secondo la ruba. Il primo finisce con
    /// la sfumatura dal campione del secondo, senza tagli; il secondo resta intero.
    func testC_DueBattitiA520Campioni() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        XCTAssertEqual(clicks.length, 1920)
        XCTAssertEqual(clicks.fadeLength, 96)
        let voices = clicks.makeVoices()
        let gains = fixedGains([0.8, 1.0, 0.4])
        let script = [A449RefClick(at: 100, kind: 0), A449RefClick(at: 620, kind: 0)]
        let out = runScript(voices, script: script, buffers: 6, gains: gains)
        let exact = exactScript(clicks, expected: [A449RefClick(at: 100, kind: 0, fadeFrom: 620), A449RefClick(at: 620, kind: 0)],
                                buffers: 6, gains: gains)
        XCTAssertLessThanOrEqual(maxError(out, exact), a449SumTolerance)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 1)
        assertNoJump(out, clicks: clicks, others: [A449RefClick(at: 620, kind: 0)], stolenKind: 0, gain: 0.8,
                     buffers: 6, gains: gains)
        // Dal buffer dopo la sfumatura resta solo il secondo battito, bit per bit.
        let alone = clicks.makeVoices()
        let second = runScript(alone, script: [A449RefClick(at: 620, kind: 0)], buffers: 6, gains: gains)
        for i in 1024..<out.count { XCTAssertEqual(out[i].bitPattern, second[i].bitPattern, "campione \(i)") }
        XCTAssertFalse(voices.hasActiveVoice)
        // Senza sfumatura qui ci sarebbe un taglio grande: al campione del furto il primo battito vale ancora molto.
        XCTAssertGreaterThan(abs(Double(clicks.byKind[0][520]) * 0.8), 0.2)
    }

    /// La sfumatura che passa il confine del buffer: la parte che cade nel buffer dopo prende il guadagno di quel buffer.
    func testC_SfumaturaOltreIlBufferColGuadagnoDelBufferDopo() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let gains: (Int) -> [Float] = { b in b == 0 ? [0.8, 1.0, 0.4] : [0.5, 1.0, 0.4] }
        let script = [A449RefClick(at: 0, kind: 0), A449RefClick(at: 500, kind: 0)]
        let out = runScript(voices, script: script, buffers: 6, gains: gains)
        let expected = [A449RefClick(at: 0, kind: 0, fadeFrom: 500), A449RefClick(at: 500, kind: 0)]
        let exact = exactScript(clicks, expected: expected, buffers: 6, gains: gains)
        XCTAssertLessThanOrEqual(maxError(out, exact), a449SumTolerance)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 1)
        // La parte oltre il buffer c'è davvero: 84 campioni di sfumatura nel secondo buffer.
        let tail = exactScript(clicks, expected: [A449RefClick(at: 0, kind: 0, fadeFrom: 500)], buffers: 2, gains: gains)
        var tailEnergy = 0.0
        for i in 512..<(512 + 84) { tailEnergy += abs(tail[i]) }
        XCTAssertGreaterThan(tailEnergy, 0.5)
        for i in (512 + 84)..<1024 { XCTAssertEqual(tail[i], 0.0) }
    }

    /// Seguito 1, par. 2 a — un `setSubdivision` immediato in corsa a 999 BPM: tre suddivisioni a regime (0, 721, 1442) e
    /// una quarta 11 campioni dopo la terza (la distanza più corta vista dalla sonda del referto, par. 3 c). Le tre voci
    /// sono occupate: la più vecchia finisce con la sfumatura, le altre due e la nuova restano intere.
    func testC_QuartaSuddivisioneA11Campioni() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let gains = fixedGains([0.8, 1.0, 0.4])
        let script = [A449RefClick(at: 0, kind: 2), A449RefClick(at: 721, kind: 2), A449RefClick(at: 1442, kind: 2),
                      A449RefClick(at: 1453, kind: 2)]
        let out = runScript(voices, script: script, buffers: 8, gains: gains)
        var expected = script
        expected[0].fadeFrom = 1453
        let exact = exactScript(clicks, expected: expected, buffers: 8, gains: gains)
        XCTAssertLessThanOrEqual(maxError(out, exact), a449SumTolerance)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 1)
        assertNoJump(out, clicks: clicks, others: Array(script[1...]), stolenKind: 2, gain: 0.4, buffers: 8, gains: gains)
        XCTAssertFalse(voices.hasActiveVoice)
    }

    /// Due furti dello stesso tipo nello stesso buffer, con le due sfumature che passano il confine e si sommano nella
    /// memoria del tipo.
    func testC_DueFurtiNelloStessoBuffer() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let gains = fixedGains([0.8, 1.0, 0.4])
        let script = [A449RefClick(at: 440, kind: 0), A449RefClick(at: 470, kind: 0), A449RefClick(at: 500, kind: 0)]
        let out = runScript(voices, script: script, buffers: 6, gains: gains)
        let expected = [A449RefClick(at: 440, kind: 0, fadeFrom: 470), A449RefClick(at: 470, kind: 0, fadeFrom: 500),
                        A449RefClick(at: 500, kind: 0)]
        let exact = exactScript(clicks, expected: expected, buffers: 6, gains: gains)
        XCTAssertLessThanOrEqual(maxError(out, exact), a449SumTolerance)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 2)
        XCTAssertFalse(voices.hasActiveVoice)
    }

    /// La voce rubata ha meno campioni di una sfumatura: il click finisce da sé dentro la sfumatura.
    func testC_ClickCheFinisceDentroLaSfumatura() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let gains = fixedGains([0.8, 1.0, 0.4])
        // Il primo accento finisce al campione 2120: dopo il quarto buffer (fine a 2048) gli restano 72 campioni.
        let script = [A449RefClick(at: 200, kind: 1), A449RefClick(at: 2040, kind: 1)]
        let out = runScript(voices, script: script, buffers: 9, gains: gains)
        let expected = [A449RefClick(at: 200, kind: 1, fadeFrom: 2040), A449RefClick(at: 2040, kind: 1)]
        let exact = exactScript(clicks, expected: expected, buffers: 9, gains: gains)
        XCTAssertLessThanOrEqual(maxError(out, exact), a449SumTolerance)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 1)
        XCTAssertFalse(voices.hasActiveVoice)
    }

    /// A 1000000 Hz la sfumatura (2000 campioni) è più lunga del buffer: la parte in attesa scende di un buffer alla volta.
    func testC_SfumaturaPiuLungaDelBuffer() {
        let clicks = A449Clicks(sampleRate: 1000000.0)
        XCTAssertEqual(clicks.length, 40000)
        XCTAssertEqual(clicks.fadeLength, 2000)
        let voices = clicks.makeVoices()
        let gains: (Int) -> [Float] = { b in [Float(0.8) - Float(b) * 0.05, 1.0, 0.4] }
        let script = [A449RefClick(at: 100, kind: 0), A449RefClick(at: 700, kind: 0)]
        let out = runScript(voices, script: script, buffers: 8, gains: gains)
        let expected = [A449RefClick(at: 100, kind: 0, fadeFrom: 700), A449RefClick(at: 700, kind: 0)]
        let exact = exactScript(clicks, expected: expected, buffers: 8, gains: gains)
        XCTAssertLessThanOrEqual(maxError(out, exact), a449SumTolerance)
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 1)
        XCTAssertTrue(voices.hasActiveVoice)
    }

    // MARK: d) Gli azzeramenti e lo svuotamento

    /// A.6 — dopo l'azzeramento nessuna voce attiva, e il buffer dopo è muto.
    func testD_AzzeramentoNessunaVoceEBufferMuto() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let dst = A449Buffer(count: Int(a449BufferSize))
        voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
        voices.addEvent(.beat, offset: 10, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.accent, offset: 20, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.subdivision, offset: 30, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.subdivision, offset: 200, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.subdivision, offset: 400, gain: 1.0, muted: false, into: dst.pointer)
        XCTAssertTrue(voices.hasActiveVoice)
        XCTAssertEqual(voices.activeVoiceCountForTesting(.beat), 1)
        XCTAssertEqual(voices.activeVoiceCountForTesting(.accent), 1)
        XCTAssertEqual(voices.activeVoiceCountForTesting(.subdivision), 3)
        XCTAssertFalse(dst.isSilent)
        voices.reset()
        XCTAssertFalse(voices.hasActiveVoice)
        XCTAssertEqual(voices.activeVoiceCountForTesting(.beat), 0)
        XCTAssertEqual(voices.activeVoiceCountForTesting(.accent), 0)
        XCTAssertEqual(voices.activeVoiceCountForTesting(.subdivision), 0)
        for _ in 0..<5 {
            dst.clear()
            voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
            XCTAssertTrue(dst.isSilent)
        }
        XCTAssertEqual(voices.stolenVoiceCountForTesting, 0)
    }

    /// A.6 — l'azzeramento toglie anche una sfumatura in attesa.
    func testD_AzzeramentoConUnaSfumaturaInAttesa() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let dst = A449Buffer(count: Int(a449BufferSize))
        voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
        voices.addEvent(.beat, offset: 0, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.beat, offset: 500, gain: 1.0, muted: false, into: dst.pointer)
        XCTAssertTrue(voices.hasActiveVoice)
        voices.reset()
        XCTAssertFalse(voices.hasActiveVoice)
        for _ in 0..<3 {
            dst.clear()
            voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
            XCTAssertTrue(dst.isSilent)
        }
    }

    /// A.6 — dopo la rigenerazione dei campioni nessuna voce legge il vettore di prima: il buffer dopo è muto, e un click
    /// nuovo suona coi campioni nuovi, dal primo.
    func testD_RigenerazioneNessunaVoceLeggeIlVettoreDiPrima() {
        let before = A449Clicks(sampleRate: 48000.0)
        let after = A449Clicks(sampleRate: 44100.0)
        XCTAssertEqual(before.length, 1920)
        XCTAssertEqual(after.length, 1764)
        let voices = before.makeVoices()
        let dst = A449Buffer(count: Int(a449BufferSize))
        voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
        voices.addEvent(.beat, offset: 10, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.accent, offset: 20, gain: 1.0, muted: false, into: dst.pointer)
        voices.addEvent(.subdivision, offset: 30, gain: 1.0, muted: false, into: dst.pointer)
        XCTAssertTrue(voices.hasActiveVoice)
        voices.load(beat: after.byKind[0], accent: after.byKind[1], subdivision: after.byKind[2], sampleRate: 44100.0)
        XCTAssertFalse(voices.hasActiveVoice)
        dst.clear()
        voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
        XCTAssertTrue(dst.isSilent)
        // Un accento nuovo: i campioni di dopo, per tutta la loro lunghezza (1764 = tre buffer e 228 campioni).
        var played: [Float] = []
        for b in 0..<5 {
            dst.clear()
            voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
            if b == 0 { voices.addEvent(.accent, offset: 0, gain: 1.0, muted: false, into: dst.pointer) }
            for j in 0..<Int(a449BufferSize) { played.append(dst.pointer[j]) }
        }
        for i in 0..<played.count {
            let wanted: Float = i < after.length ? Float(0.0) + after.byKind[1][i] * 1.0 : 0.0
            XCTAssertEqual(played[i].bitPattern, wanted.bitPattern, "campione \(i)")
        }
        XCTAssertFalse(voices.hasActiveVoice)
    }

    /// Il controllo dello svuotamento di fine sezione chiede «nessuna voce attiva»: resta vero finché il click non è
    /// scritto per intero, e non oltre.
    func testD_SvuotamentoVoceAttivaFinoAllaFineDelClick() {
        let clicks = A449Clicks(sampleRate: 48000.0)
        let voices = clicks.makeVoices()
        let dst = A449Buffer(count: Int(a449BufferSize))
        XCTAssertFalse(voices.hasActiveVoice)
        // 1920 campioni dal campione 0: tre buffer interi e 384 campioni del quarto.
        for b in 0..<5 {
            dst.clear()
            voices.beginBuffer(into: dst.pointer, frames: Int(a449BufferSize), beatGain: 1.0, accentGain: 1.0, subdivisionGain: 1.0)
            if b == 0 { voices.addEvent(.subdivision, offset: 0, gain: 1.0, muted: false, into: dst.pointer) }
            XCTAssertEqual(voices.hasActiveVoice, b < 3, "buffer \(b)")
            XCTAssertEqual(dst.isSilent, b == 4, "buffer \(b)")
        }
    }
}

// MARK: - I campioni del DSP vero

// Presi in locale da `MetronomeDSP::processBuffer` (copia del blob 4762e71b di `core_engine`, MSVC, buffer di 512), con
// `setSubdivision` e `resetForStart(0.0)` dopo il costruttore: il campione assoluto e il tipo di ogni evento, dal primo.
private let a449Golden48000x999x4: [(Int, String)] = [
    (0, "A"), (721, "S"), (1442, "S"), (2163, "S"), (2883, "B"), (3604, "S"), (4325, "S"), (5046, "S"),
    (5766, "B"), (6487, "S"), (7208, "S"), (7929, "S"), (8649, "B"), (9370, "S"), (10091, "S"), (10812, "S"),
    (11532, "A"), (12253, "S"), (12974, "S"), (13695, "S"), (14414, "B"), (15135, "S"), (15856, "S"), (16577, "S"),
    (17297, "B"), (18018, "S"), (18739, "S"), (19460, "S"), (20180, "B"), (20901, "S"), (21622, "S"), (22343, "S"),
    (23063, "A"), (23784, "S"), (24505, "S"), (25226, "S"), (25946, "B"), (26667, "S"), (27388, "S"), (28109, "S")
]

private let a449Golden44100x374x4: [(Int, String)] = [
    (0, "A"), (1769, "S"), (3538, "S"), (5307, "S"), (7075, "B"), (8844, "S"), (10613, "S"), (12382, "S"),
    (14150, "B"), (15919, "S"), (17688, "S"), (19457, "S"), (21225, "B"), (22994, "S"), (24763, "S"), (26532, "S"),
    (28299, "A"), (30068, "S"), (31837, "S"), (33606, "S"), (35374, "B"), (37143, "S"), (38912, "S"), (40681, "S"),
    (42449, "B"), (44218, "S"), (45987, "S"), (47756, "S"), (49524, "B"), (51293, "S"), (53062, "S"), (54831, "S"),
    (56599, "A"), (58368, "S"), (60137, "S"), (61906, "S"), (63674, "B"), (65443, "S"), (67212, "S"), (68981, "S")
]

private let a449Golden48000x998x2s66: [(Int, String)] = [
    (0, "A"), (1903, "S"), (2883, "S"), (2884, "B"), (4787, "S"), (5767, "B"), (7670, "S"), (8650, "S"),
    (8651, "B"), (10554, "S"), (11534, "S"), (11535, "A"), (13438, "S"), (14418, "S"), (14419, "B"), (16322, "S"),
    (17302, "B"), (19205, "S"), (20185, "S"), (20186, "B"), (22089, "S"), (23069, "S"), (23070, "A"), (24973, "S"),
    (25953, "S"), (25954, "B"), (27857, "S"), (28837, "B"), (30740, "S"), (31720, "S"), (31721, "B"), (33624, "S"),
    (34604, "S"), (34605, "A"), (36508, "S"), (37488, "S"), (37489, "B"), (39392, "S"), (40372, "B"), (42275, "S")
]
