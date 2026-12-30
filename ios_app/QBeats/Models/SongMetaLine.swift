import Foundation

// === A473 · FASE 1, MANDATO 6, PARTE C, PEZZO C (23/12/2026) — LA RIGA GRIGIA DI UNA CANZONE ===
// «4 sections · 172 BPM · 4/4». Una regola sola per la lista di Songs (UI/QStage/SongListView.swift, `SongCard`) e per le
// schede dei due fogli del backup (mandato A473, par. 2.1; nei fogli la chiamano le parti D ed E). Il corpo dei tre pezzi
// (`sections`, `bpm`, `meter`) e' quello che stava in `SongCard.meta`, spostato com'era coi suoi commenti: «la lista» e' la
// lista di Songs.
// ⚠️ CORRETTO A476 (30/12/2026; mandato A476, par. 3.1) — prima: «Il corpo di `line` e' quello che stava in `SongCard.meta`»:
// `line` adesso unisce i tre pezzi, e gli stessi pezzi fanno la riga corta delle pagine dei due fogli (`short`).
// Solo Foundation: il banco `QBeatsTests` compila QBeats/Models.
enum SongMetaLine {

    /// L'aggiunta in fondo per una canzone che nel backup porta la sua base. TESTO CD009 _2 §11.
    static let backingTrackSuffix = " · backing track"

    /// La riga grigia. `addsBackingTrack` lo dice sempre chi chiama; vale anche per una canzone senza sezioni
    /// («0 sections · backing track»).
    static func text(for song: Song, addsBackingTrack: Bool) -> String {
        addsBackingTrack ? line(for: song) + backingTrackSuffix : line(for: song)
    }

    /// A476 (par. 3.1; CD025 _7 §2.8, D8) — la riga corta delle pagine dei due fogli: «88–92.5 BPM · 4/4», senza sezioni e
    /// senza « · backing track». Una canzone senza sezioni: «0 sections», l'unico dato che ha (decisione del referee).
    static func short(for song: Song) -> String {
        guard let bpm = Self.bpm(for: song), let meter = Self.meter(for: song) else { return sections(for: song) }
        return "\(bpm) · \(meter)"
    }

    // Display-only, derivato dai campi esistenti del modello. Zero logica di stato.
    private static func line(for song: Song) -> String {
        guard let bpm = Self.bpm(for: song), let meter = Self.meter(for: song) else { return sections(for: song) }
        return "\(sections(for: song)) · \(bpm) · \(meter)"
    }

    // MARK: I pezzi — A476 (par. 3.1): prima stavano tutti dentro `line`

    /// «3 sections» · «1 section» · «0 sections».
    static func sections(for song: Song) -> String {
        let n = song.sections.count
        return "\(n) \(n == 1 ? "section" : "sections")"
    }

    /// «120 BPM» · «88–92.5 BPM»; nil senza sezioni.
    static func bpm(for song: Song) -> String? {
        guard !song.sections.isEmpty else { return nil }
        // A445 (par. 2.7) — prima `Int($0.bpm.rounded())`, che con un tempo oltre il campo di `Int` (1e19) fermava l'app
        // a ogni apertura della lista; ora il valore arrotondato si scrive con `ScreenNumber`, uguale a prima per ogni
        // valore ammesso (e la lista mostra questa riga solo per le canzoni ammesse).
        // ⚠️ CORRETTO A446 (01/12/2026; mandato A446, par. 2.6; 144 A, DECISIONI_MAURO_2026-12-01). Qui sopra «ora il
        // valore arrotondato si scrive con `ScreenNumber`, uguale a prima per ogni valore ammesso» non vale piu': il tempo
        // si scrive al decimo (`ScreenNumber` `.tenth`: 92,5 → «92.5»), e il minimo e il massimo si prendono sui valori
        // al decimo (120,04 e 120 sono tutti e due «120»).
        let bpms = song.sections.map { ($0.bpm * 10).rounded() / 10 }
        let lo = bpms.min()!, hi = bpms.max()!
        let loText = ScreenNumber.text(lo, .tenth), hiText = ScreenNumber.text(hi, .tenth)
        return (lo == hi) ? "\(loText) BPM" : "\(loText)–\(hiText) BPM"
    }

    /// «4/4»: il tempo della canzone, quello della prima sezione se ce n'e' piu' d'uno; nil senza sezioni.
    static func meter(for song: Song) -> String? {
        guard !song.sections.isEmpty else { return nil }
        let metros = Set(song.sections.map { "\($0.beatsPerBar)/\($0.beatUnit)" })
        let first = song.sections[0]
        return (metros.count == 1) ? metros.first! : "\(first.beatsPerBar)/\(first.beatUnit)"
    }
}
