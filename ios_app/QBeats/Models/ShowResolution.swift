import Foundation

// MARK: - A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — NON SUONA: LO DECIDE IL NEGOZIO, IN UN POSTO SOLO (par. 2.3, 2.6)
//
// Le regole pure dietro `QBeatsStore.resolve(_:)` e dietro il dettaglio dello show di Q-Live, qui per il banco (il
// negozio non e' nel bersaglio dei test). Il negozio le chiama col suo catalogo; nessuna scrive niente.
//
// `resolve`: firma e significato di oggi. `songs` = le canzoni che suonano, ora solo quelle ammesse
// (`SectionAdmissibility`); `missingIDs` = gli id che non portano a nessuna canzone, come oggi. Una canzone presente ma
// non ammessa non sta in nessuna delle due: il runner, i minuti, START e la lista degli show la trattano come una
// mancante senza cambiare.
//
// `detailRows`: le righe del dettaglio dello show di Q-Live (138 · A), in ordine: ogni posto con una canzone presente e'
// una riga, ammessa o no; gli id mancanti si saltano come oggi (gli orfani sono del mandato 5). Il numero di una riga e'
// la sua posizione fra le righe mostrate.
//
// `detailHeadline`: la testata del dettaglio (domanda 142): le canzoni non ammesse contano come le mancanti; se nessuna
// suona e c'e' almeno un id, «0 playable · N unavailable» con N = mancanti + non ammesse; altrimenti quella di oggi.
//
// ⚠️ CORRETTO A456 (08/12/2026; mandato A456, par. 2.5; BUGS, `TD-canzone-senza-sezioni-ferma-lo-show`). Qui sopra «solo
// quelle ammesse», «ammessa o no» e «le non ammesse» dicono meno del vero: da A456 la regola e' «suona» (`plays`), cioe'
// ammessa E con almeno una sezione. Una canzone senza sezioni e' ammessa (Models/SectionAdmissibility.swift) ma non suona:
// `resolve` la salta come una non ammessa (il runner, i minuti, START e la lista degli show di Q-Live non la contano),
// `detailRows` la mostra al suo posto, spenta, e `unavailableCount` la conta. Il campo della riga si chiama `plays`.

struct ShowDetailRow: Identifiable {
    /// La posizione fra le righe mostrate, contata da 1.
    let number: Int
    let song: Song
    /// A456 (par. 2.5) — la canzone suona (`ShowResolution.plays`). Era `isAdmissible`, che con la canzone senza sezioni
    /// non diceva piu' il vero.
    let plays: Bool

    var id: Int { number }
}

enum ShowResolution {

    /// A456 (par. 2.5) — «suona»: la canzone e' ammessa (`SectionAdmissibility.isAdmissible`) e ha almeno una sezione.
    static func plays(_ song: Song) -> Bool {
        SectionAdmissibility.isAdmissible(song) && !song.sections.isEmpty
    }

    /// La risoluzione di uno show: la regola di `QBeatsStore.resolve(_:)`. Una canzone si cerca per id, la prima che
    /// lo porta (come oggi).
    static func resolve(songIDs: [UUID], catalog: [Song]) -> (songs: [Song], missingIDs: [UUID]) {
        var resolved: [Song] = []
        var missing: [UUID] = []
        for id in songIDs {
            if let song = catalog.first(where: { $0.id == id }) {
                if plays(song) {
                    resolved.append(song)
                }
            } else {
                missing.append(id)
            }
        }
        return (resolved, missing)
    }

    /// Le righe del dettaglio dello show, in ordine, con le non ammesse al loro posto e le mancanti saltate.
    static func detailRows(songIDs: [UUID], catalog: [Song]) -> [ShowDetailRow] {
        var rows: [ShowDetailRow] = []
        for id in songIDs {
            guard let song = catalog.first(where: { $0.id == id }) else { continue }
            rows.append(ShowDetailRow(number: rows.count + 1, song: song, plays: plays(song)))
        }
        return rows
    }

    /// A458 (mandato A458, par. 2.7; seguito 1, 2.2) — i numeri di riga del dettaglio (`ShowDetailRow.number`) delle
    /// canzoni che suonano, nell'ordine del runner: l'elemento k e' il numero della k-esima canzone che suona (quella di
    /// `resolve(...).songs[k]`). Costruita su `detailRows` e `plays`: le righe sono le canzoni presenti in ordine, e fra
    /// loro suonano, nello stesso ordine, le stesse di `resolve` (la stessa ricerca per id, la stessa regola `plays`).
    /// Con la stessa canzone due volte nello show, ogni volta il suo numero.
    static func playingRowNumbers(songIDs: [UUID], catalog: [Song]) -> [Int] {
        detailRows(songIDs: songIDs, catalog: catalog).filter(\.plays).map(\.number)
    }

    /// Le canzoni che non suonano in uno show: le mancanti piu' le presenti non ammesse.
    static func unavailableCount(songIDs: [UUID], catalog: [Song]) -> Int {
        songIDs.reduce(0) { count, id in
            guard let song = catalog.first(where: { $0.id == id }) else { return count + 1 }
            return count + (plays(song) ? 0 : 1)
        }
    }

    /// La testata del dettaglio dello show (`QLiveShowDetailView.metaText`). nil per uno show senza id (la riga non
    /// c'e'). `playable` = le canzoni che suonano (`resolve(...).songs.count`); `minutes` = i minuti di oggi,
    /// `Int((estimatedDuration / 60).rounded())`, letti solo quando qualcosa suona.
    static func detailHeadline(songIDsCount: Int, playable: Int, unavailable: Int, minutes: () -> Int) -> String? {
        guard songIDsCount > 0 else { return nil }
        if playable == 0 {
            return "0 playable \u{00B7} \(unavailable) unavailable"
        }
        let songs = "\(playable) \(playable == 1 ? "song" : "songs")"
        let mins = minutes()
        guard mins > 0 else { return songs }
        return "\(songs) \u{00B7} \(mins) min"   // · = MIDDLE DOT U+00B7 (verbatim dal freeze)
    }

    /// Il corpo del dettaglio quando nessuna canzone suona: con almeno una presente non ammessa la lista con le righe
    /// spente (la scritta «Every song in this show was deleted from the catalog...» sarebbe falsa); se sono tutte
    /// mancanti, lo stato vuoto di oggi.
    static func showsDimmedListWhenNothingPlays(rows: [ShowDetailRow]) -> Bool {
        !rows.isEmpty
    }
}
