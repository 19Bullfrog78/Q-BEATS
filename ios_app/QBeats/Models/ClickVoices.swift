import Foundation

// === A449 (06/12/2026) — LE VOCI DEL CLICK ===
// Il fatto (BUGS, `TD-click-ad-alta-velocita-si-accavallano`; mandato A449, par. 1). Un click dura 40 ms e un buffer del
// motore 512 campioni: un click passa per più buffer. Fino ad A448 ogni tipo di click (battito, accento, suddivisione)
// aveva una coda sola in `AudioEngine` (`clickPlayhead`, `accentPlayhead`, `subdivPlayhead`): un click che non finiva nel
// suo buffer riscriveva la coda del suo tipo, e quello che restava del click di prima, dopo quel buffer, si perdeva con un
// taglio netto. Succede quando due click dello stesso tipo si accavallano: con la suddivisione ×4 da 375 BPM in su.
//
// La regola (mandato A449, par. 2, A.1-A.8; seguito 1, par. 1):
//  · A.1 — quello che si scrive in un buffer è la somma di ogni click partito e non zittito, ognuno intero, ogni campione
//    moltiplicato per il guadagno del suo tipo nel buffer in cui cade quel campione;
//  · A.3 — le voci: 1 per il battito, 1 per l'accento, 3 per la suddivisione. Dentro il dominio del motore (tempo fino a
//    999 BPM, suddivisione fino a ×4, swing fino a 0,75, frequenze 1000…1000000 Hz) nessuna voce viene mai rubata: due
//    battiti di fila distano più di un click, e di suddivisioni vive insieme non ce ne sono mai più di tre (referto A449,
//    par. 3 c: la formula e la prova);
//  · A.4 — il furto: fuori dal regime (un `setSubdivision` immediato in corsa, un salto di posizione della correzione
//    di fase o della linea propria) o fuori da quel dominio (uno swing sopra 0,75) può arrivare un click con tutte le
//    voci del suo tipo occupate.
//    Allora si prende la voce più vecchia, e quello che le restava finisce con una sfumatura lineare di 2 ms a partire dal
//    campione del click nuovo: mai un taglio;
//  · A.5 — il click zittito non scrive campioni e non prende una voce; un evento col campione fuori dal buffer si salta;
//  · A.6 — `reset()` azzera tutte le voci; `load` (i campioni rigenerati) le azzera nello stesso passo, così una voce non
//    legge mai un vettore di un'altra lunghezza;
//  · A.7 — dove due click dello stesso tipo non si accavallano le somme sono quelle di prima nello stesso ordine: prima le
//    voci che continuano (battito, accento, suddivisione), poi gli eventi del buffer in ordine. L'uscita è identica bit per
//    bit a quella delle tre code (banco `ClickVoicesTests`, contro il codice di prima riscritto come riferimento).
//
// Come è fatto.
//  · Una voce serve solo al click che continua oltre il buffer in cui nasce, ed è libera appena il suo click finisce: come
//    le code di prima, che tornavano a -1 nel buffer in cui il click finiva.
//  · I tre click stanno in una memoria sola (`store`), copiata in `load`, cioè quando i campioni si rigenerano (a motore
//    fermo: `SampleRateDecision`, esito «aggiornata»). Nel cammino di ogni buffer (`beginBuffer`, `addEvent`) non si
//    alloca niente e nessun vettore viene passato o copiato: solo letture di `store` e scritture sul posto in vettori che
//    questa classe tiene da sola. Fonte: Apple, `Array`, «Modifying Copies of Arrays» — un vettore copia la sua memoria solo
//    alla prima modifica mentre la divide con una copia; qui nessuna copia esce dalla classe
//    (https://developer.apple.com/documentation/swift/array).
//  · La sfumatura del furto. La voce rubata è già scritta intera nel buffer corrente: dal campione del click nuovo si
//    toglie la parte che la sfumatura non lascia passare (una correzione sommata: il risultato è la sfumatura a meno
//    dell'arrotondamento di una somma in virgola mobile). La parte di sfumatura che cade oltre il buffer va in una memoria
//    fissa per tipo (`fade`), lunga quanto la sfumatura, dove più furti si sommano; i buffer dopo la scrivono col guadagno
//    del loro tipo, come ogni altro campione (A.1). Non può finire i posti: quindi non taglia mai.
//  · La lunghezza della sfumatura: 2 ms, il massimo che il mandato ammette (96 campioni a 48000 Hz, 88 a 44100): la più
//    dolce dentro la regola. Fra due campioni di fila della voce rubata il salto resta sotto il salto naturale del click
//    più l'ampiezza divisa per i campioni della sfumatura.
// Filo: tutto su `audioQueue` (`AudioEngine.scheduleNextBuffer`, `start()`, `applySampleRateQ`). Nessun lucchetto.
// Solo Foundation: il banco `QBeatsTests` compila QBeats/Models e nient'altro.

final class ClickVoices {

    /// Il tipo di un click, come lo decide `AudioEngine.scheduleNextBuffer`: accento se l'evento è accentato, se no
    /// battito, se no suddivisione.
    enum Kind: Int {
        case beat = 0
        case accent = 1
        case subdivision = 2
    }

    /// Le voci del battito (A.3).
    static let beatVoiceCount: Int = 1
    /// Le voci dell'accento (A.3).
    static let accentVoiceCount: Int = 1
    /// Le voci della suddivisione (A.3).
    static let subdivisionVoiceCount: Int = 3
    /// La durata della sfumatura del furto (A.4): 2 ms, il massimo ammesso.
    static let fadeSeconds: Double = 0.002

    /// La prima voce di ogni tipo, nell'ordine di `Kind`.
    private let firstVoice: [Int]
    /// Quante voci ha ogni tipo.
    private let voiceCount: [Int]
    /// Per ogni voce, il prossimo campione del suo click da scrivere, cioè il primo dopo il buffer corrente. -1 = libera.
    private var playhead: [Int]
    /// Per ogni voce, il guadagno con cui i suoi campioni sono stati scritti nel buffer corrente (serve al furto).
    private var voiceGain: [Float]
    /// I tre click, uno dopo l'altro: battito, accento, suddivisione.
    private var store: [Float] = []
    /// Dove comincia in `store` il click di ogni tipo.
    private var clickStart: [Int] = [0, 0, 0]
    /// Quanti campioni ha il click di ogni tipo.
    private var clickLength: [Int] = [0, 0, 0]
    /// I campioni di una sfumatura.
    private var fadeLength: Int = 1
    /// Per ogni tipo, la parte delle sfumature che cade nei buffer dopo, prima del guadagno: `fadeLength` posti per tipo.
    private var fade: [Float] = [0.0, 0.0, 0.0]
    /// Per ogni tipo, quanti posti di `fade` (dal primo) aspettano ancora di essere scritti. Oltre, `fade` è zero.
    private var fadePending: [Int] = [0, 0, 0]
    /// I campioni del buffer corrente (da `beginBuffer`).
    private var frames: Int = 0

    /// Quante voci sono state rubate da quando l'oggetto è nato. Lo leggono solo i test.
    private(set) var stolenVoiceCountForTesting: Int = 0

    init() {
        let counts = [ClickVoices.beatVoiceCount, ClickVoices.accentVoiceCount, ClickVoices.subdivisionVoiceCount]
        let total = counts[0] + counts[1] + counts[2]
        voiceCount = counts
        firstVoice = [0, counts[0], counts[0] + counts[1]]
        playhead = [Int](repeating: -1, count: total)
        voiceGain = [Float](repeating: 0.0, count: total)
    }

    /// I campioni rigenerati (A.6): copia i tre click nella memoria della classe e azzera tutte le voci nello stesso
    /// passo. Qui si alloca: si chiama solo quando i campioni si rigenerano, mai nel cammino di ogni buffer.
    func load(beat: [Float], accent: [Float], subdivision: [Float], sampleRate: Double) {
        store = beat + accent + subdivision
        clickStart = [0, beat.count, beat.count + accent.count]
        clickLength = [beat.count, accent.count, subdivision.count]
        // 2 ms in campioni, arrotondati verso il basso (mai più di 2 ms), almeno 1. Con una frequenza che non è un
        // numero i confronti sono falsi e resta 1.
        let rawFade = (sampleRate * ClickVoices.fadeSeconds).rounded(.down)
        fadeLength = (rawFade >= 1.0 && rawFade < 1.0e9) ? Int(rawFade) : 1
        fade = [Float](repeating: 0.0, count: 3 * fadeLength)
        reset()
    }

    /// Azzera tutte le voci e le sfumature in attesa (A.6). Nessuna allocazione.
    func reset() {
        for voice in 0..<playhead.count {
            playhead[voice] = -1
            voiceGain[voice] = 0.0
        }
        for index in 0..<fade.count { fade[index] = 0.0 }
        for kind in 0..<fadePending.count { fadePending[kind] = 0 }
    }

    /// Vero finché c'è ancora qualcosa da scrivere nei buffer dopo: una voce a metà click o una sfumatura in attesa.
    /// Lo chiede il controllo dello svuotamento di fine sezione (A.6).
    var hasActiveVoice: Bool {
        for voice in 0..<playhead.count where playhead[voice] >= 0 { return true }
        for kind in 0..<fadePending.count where fadePending[kind] > 0 { return true }
        return false
    }

    /// Le voci occupate di un tipo. Lo leggono solo i test.
    func activeVoiceCountForTesting(_ kind: Kind) -> Int {
        let first = firstVoice[kind.rawValue]
        var count = 0
        for voice in first..<(first + voiceCount[kind.rawValue]) where playhead[voice] >= 0 { count += 1 }
        return count
    }

    /// Inizio di un buffer di `frameCount` campioni già azzerato: le voci continuano, nell'ordine battito, accento,
    /// suddivisione (A.7), ognuna col guadagno del suo tipo in questo buffer (A.1). Va chiamata prima degli eventi del
    /// buffer.
    func beginBuffer(into dst: UnsafeMutablePointer<Float>, frames frameCount: Int,
                     beatGain: Float, accentGain: Float, subdivisionGain: Float) {
        frames = frameCount > 0 ? frameCount : 0
        continueVoices(Kind.beat.rawValue, gain: beatGain, into: dst)
        continueVoices(Kind.accent.rawValue, gain: accentGain, into: dst)
        continueVoices(Kind.subdivision.rawValue, gain: subdivisionGain, into: dst)
    }

    /// Un evento del buffer corrente: il click del tipo `kind` parte al campione `offset` (A.1). Zittito (`muted`), o col
    /// campione fuori dal buffer, non scrive niente e non prende una voce (A.5). Se non finisce nel buffer prende una
    /// voce libera del suo tipo; se non ce n'è, la più vecchia, che finisce con la sfumatura (A.4).
    func addEvent(_ kind: Kind, offset: Int, gain: Float, muted: Bool, into dst: UnsafeMutablePointer<Float>) {
        let kindIndex = kind.rawValue
        let length = clickLength[kindIndex]
        guard offset >= 0, offset < frames, length > 0, !muted else { return }
        let base = clickStart[kindIndex]
        let writeLen = min(length, frames - offset)
        for j in 0..<writeLen { dst[offset + j] += store[base + j] * gain }
        let first = firstVoice[kindIndex]
        let end = first + voiceCount[kindIndex]
        if writeLen >= length || end <= first { return }
        var voice = -1
        for candidate in first..<end where playhead[candidate] < 0 {
            voice = candidate
            break
        }
        if voice < 0 {
            // Il furto: la voce più vecchia è quella col click più avanti.
            voice = first
            for candidate in first..<end where playhead[candidate] > playhead[voice] { voice = candidate }
            fadeOutVoice(voice, kindIndex: kindIndex, from: offset, into: dst)
            stolenVoiceCountForTesting += 1
        }
        playhead[voice] = writeLen
        voiceGain[voice] = gain
    }

    /// Le voci del tipo `kindIndex` che continuano dal buffer di prima, e la parte delle sfumature che cade in questo.
    private func continueVoices(_ kindIndex: Int, gain: Float, into dst: UnsafeMutablePointer<Float>) {
        let base = clickStart[kindIndex]
        let length = clickLength[kindIndex]
        let first = firstVoice[kindIndex]
        for voice in first..<(first + voiceCount[kindIndex]) {
            let head = playhead[voice]
            if head < 0 { continue }
            let writeLen = min(length - head, frames)
            for j in 0..<writeLen { dst[j] += store[base + head + j] * gain }
            playhead[voice] = (head + writeLen >= length) ? -1 : head + writeLen
            voiceGain[voice] = gain
        }
        let pending = fadePending[kindIndex]
        if pending > 0 {
            let fadeBase = kindIndex * fadeLength
            let writeLen = min(pending, frames)
            for j in 0..<writeLen { dst[j] += fade[fadeBase + j] * gain }
            // Quello che resta scende all'inizio; oltre, `fade` torna zero.
            let left = pending - writeLen
            for j in 0..<left { fade[fadeBase + j] = fade[fadeBase + writeLen + j] }
            for j in left..<pending { fade[fadeBase + j] = 0.0 }
            fadePending[kindIndex] = left
        }
    }

    /// La voce rubata finisce con una sfumatura lineare di `fadeLength` campioni dal campione `offset` del buffer corrente:
    /// al passo 0 resta intera, poi scende di un passo per campione, e dal passo `fadeLength` non suona più.
    private func fadeOutVoice(_ voice: Int, kindIndex: Int, from offset: Int, into dst: UnsafeMutablePointer<Float>) {
        let base = clickStart[kindIndex]
        let length = clickLength[kindIndex]
        let steps = fadeLength
        let stepsF = Float(steps)
        let gain = voiceGain[voice]
        let head = playhead[voice]
        // L'indice, nel click rubato, del campione che cade al campione `offset` di questo buffer: `head` è il primo
        // campione dopo il buffer. Sotto zero se il click rubato parte in questo buffer dopo `offset`.
        let indexAtOffset = head - frames + offset
        // Dentro questo buffer la voce è già scritta intera col suo guadagno: si toglie quello che la sfumatura ferma.
        for position in offset..<frames {
            let step = position - offset
            let index = indexAtOffset + step
            if index < 0 { continue }
            let cut: Float = step < steps ? Float(step) / stepsF : 1.0
            dst[position] -= store[base + index] * gain * cut
        }
        // Oltre questo buffer: la parte di sfumatura che resta, prima del guadagno, sommata nella memoria del tipo.
        let inThisBuffer = frames - offset
        if inThisBuffer < steps {
            let fadeBase = kindIndex * steps
            var written = 0
            var index = head
            var step = inThisBuffer
            while step < steps && index < length {
                fade[fadeBase + written] += store[base + index] * (Float(steps - step) / stepsF)
                written += 1
                index += 1
                step += 1
            }
            if written > fadePending[kindIndex] { fadePending[kindIndex] = written }
        }
    }
}
