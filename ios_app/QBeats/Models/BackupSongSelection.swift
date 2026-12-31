import Foundation

// === A464 SEGUITO 3 (16/12/2026; seguito 3, 2.1) — «ALL» NEL FOGLIO «EXPORT BACKUP» ===
// Collaudo del 16/12, passo 4: tolta la spunta a una canzone, sparivano tutte le altre («All» era uno stato a se' con un
// .onChange che riscriveva l'insieme, e scattava anche per il cambio fatto dal codice). La regola: una sola fonte,
// l'insieme delle canzoni spuntate. «All» non e' uno stato: e' acceso se e solo se c'e' almeno una canzone e sono
// spuntate tutte. Un tocco su «All» acceso toglie tutte le spunte, su «All» spento le mette tutte; un tocco su una
// canzone cambia solo quella. La vista (BackupView.swift) legge solo da qui. Gli show non hanno «All».
// ⚠️ CORRETTO A474 (28/12/2026; mandato A474, par. 3.5; CD013 _3, A1) — «Gli show non hanno «All»» vale per il foglio
// «Export backup». Nel foglio dell'import «All» c'e' per le canzoni nuove e per gli show nuovi, con questa stessa regola
// (`ImportPages`): `songs` sono allora gli id delle voci nuove, canzoni o show.
// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 4.3) — «La vista (BackupView.swift) legge solo da qui»: adesso sono due, anche il
// foglio dell'import (ImportView.swift).
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — prima: «(`ImportSheetContent`)»; e «Gli show non hanno «All»» non vale piu'
// nemmeno per «Export backup»: da A478 ce l'hanno.
// Solo Foundation: il banco `QBeatsTests` compila QBeats/Models.
enum BackupSongSelection {

    /// «All» acceso: almeno una canzone, e tutte spuntate.
    static func isAllOn(selected: Set<UUID>, songs: [UUID]) -> Bool {
        !songs.isEmpty && songs.allSatisfy { selected.contains($0) }
    }

    /// Un tocco su «All»: acceso → nessuna spunta; spento → tutte le canzoni.
    static func tappingAll(selected: Set<UUID>, songs: [UUID]) -> Set<UUID> {
        isAllOn(selected: selected, songs: songs) ? [] : Set(songs)
    }

    /// Un tocco su una canzone: cambia solo quella.
    static func tappingSong(_ id: UUID, selected: Set<UUID>) -> Set<UUID> {
        var next = selected
        if next.contains(id) {
            next.remove(id)
        } else {
            next.insert(id)
        }
        return next
    }
}
