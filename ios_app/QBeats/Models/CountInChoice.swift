import Foundation

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — IL PICKER DEL COUNT-IN CON UN VALORE FUORI (mandato A454, par. 2.5) ===
// BUGS, `TD-comandi-legati-dell-editor-con-un-valore-fuori`: con l'editor che salva da solo, un valore scritto da un
// comando senza un gesto finirebbe salvato. Il Picker del count-in (UI/QStage/SongEditorView.swift) prende la forma del
// Picker del metro (`meterBinding`, UI/QStage/SectionEditorView.swift): in lettura il valore se e' un segmento, se no
// un'etichetta che non e' fra i segmenti (nessun segmento scelto); in scrittura solo un segmento, tutto il resto non
// scrive. `Song.countIn` resta fuori dall'ammissibile (Models/SectionAdmissibility.swift): una canzone col count-in fuori
// si apre, si suona e si salva come prima.

enum CountInChoice {
    /// I segmenti del Picker: «Off», «1 bar», «2 bars».
    static let segments = [0, 1, 2]

    /// L'etichetta che il Picker legge quando il count-in non e' un segmento: non e' fra i segmenti.
    static let noSegment = Int.min

    /// In lettura: il valore, se e' un segmento; se no `noSegment`.
    static func shown(_ countIn: Int) -> Int {
        segments.contains(countIn) ? countIn : noSegment
    }

    /// In scrittura: il valore scelto, se e' un segmento; se no nil (non si scrive niente).
    static func toWrite(_ picked: Int) -> Int? {
        segments.contains(picked) ? picked : nil
    }
}
