import Foundation

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — NESSUNO SHOW ENTRA CON CANZONI CHE NON CI SONO ===
// Mandato A472, par. 2.4; BUGS, `TD-orfani-che-nascono-ancora-dall-import-e-da-un-altro-apparecchio`; referto A466, T2.
// Una regola sola per ogni motivo (fuori misura, non spuntata, assente dal backup): di uno show del backup restano gli id
// che portano a una canzone del telefono com'e' dopo l'import. Una canzone che il telefono ha gia' resta, anche non
// spuntata, anche fuori misura (CD012 D2).
//
// La chiamano in due: il passo unico, dentro la chiusura, sul catalogo gia' cambiato (`CatalogImportStep.apply`), che fa
// fede per i dati e per il risultato; il piano, per la previsione (`BackupImportPlan.make`).

enum ImportShowTrim {

    struct Outcome {
        /// Lo show com'entra: gli id che portano a una canzone, nello stesso ordine.
        let setlist: Setlist
        /// I posti tolti, col totale e il nome dello show; nil se non ne manca nessuno.
        let shortened: ImportShortenedShow?
    }

    /// `show`: lo show com'e' nel backup. `phoneSongIDs`: gli id delle canzoni del telefono come saranno dopo l'import.
    /// `backupSongNames`: i nomi delle canzoni del backup. Il posto si conta da 1 nello show del backup; il nome e' vuoto se
    /// nel backup la canzone non c'e'.
    static func trim(_ show: Setlist, phoneSongIDs: Set<UUID>, backupSongNames: [UUID: String]) -> Outcome {
        var kept: [UUID] = []
        var removed: [ImportRemovedSong] = []
        for (offset, id) in show.songIDs.enumerated() {
            if phoneSongIDs.contains(id) {
                kept.append(id)
            } else {
                removed.append(ImportRemovedSong(position: offset + 1, name: backupSongNames[id] ?? ""))
            }
        }
        guard !removed.isEmpty else { return Outcome(setlist: show, shortened: nil) }
        var trimmed = show
        trimmed.songIDs = kept
        return Outcome(setlist: trimmed,
                       shortened: ImportShortenedShow(name: show.name, originalCount: show.songIDs.count,
                                                      remainingCount: kept.count, removed: removed))
    }
}
