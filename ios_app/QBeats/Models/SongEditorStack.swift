import Foundation

// === A448 · SEGUITO 2 (05/12/2026) — L'EDITOR CHE TORNA DA SOLO ALLA LISTA (D1 del collaudo del 05/12) ===
// La pila di Q-Stage › Songs (`SongListView`) e' una lista di identificativi di canzoni: l'editor ci entra con l'id
// della canzone. Se la libreria cambia e una canzone della pila non c'e' piu' (per esempio dopo «Back to my data», o
// coi dati di prova arrivati), dalla pila esce quella canzone e tutto quello che le sta sopra: si tengono gli id fino
// al primo che non e' nella libreria, escluso. Decisione del referee, esiti del collaudo di A448, D1; mandato
// A448 seguito 2, par. 2 e 3. Un id che non c'e' piu' esce dalla pila solo cosi'.
// Solo Foundation: il banco `QBeatsTests` compila QBeats/Models e nient'altro.
enum SongEditorStack {

    /// La pila da tenere: gli id di `stack`, in ordine, fino al primo che non e' in `library`, escluso. Se ci sono
    /// tutti, la pila resta uguale. L'ordine della libreria non conta.
    static func kept(_ stack: [UUID], library: [UUID]) -> [UUID] {
        let present = Set(library)
        guard let firstMissing = stack.firstIndex(where: { !present.contains($0) }) else { return stack }
        return Array(stack[..<firstMissing])
    }
}
