import Foundation

// === SOLO-G1-PEZZO-1-M2 · A397 (06/10/2026) — NEXT E IL NOME DELLA SEZIONE ===
// Punto 108 (Solo REV18, schermi c1 e c2): dopo la sezione in corso viene la sezione dopo («Next» e il nome);
// all'ultima sezione della canzone «Next song» e la canzone dopo, nella stessa casella e con la stessa veste;
// all'ultima sezione dell'ultima canzone «Next» e «END SHOW», la parola della fine scaletta (V4). Via il «FINE ·
// NEXT SONG:» di oggi (`POIView`). Punto 109 (schermo d): una sezione senza nome si chiama «Section» col suo
// numero nella canzone, contato da 1, dovunque il player scrive il nome (teleprompter, Next, fila, «Resume
// from»); un nome di soli spazi conta come senza nome, come nel velo (`StandbyOverlayDecision`). Il numero è il
// posto, non un nome: se la sezione cambia posto nell'editor, cambia numero.
// Testo a schermo in inglese (BOX5 §6); le parole sono quelle del foglio.
// Solo Foundation: il banco `QBeatsTests` compila QBeats/Models e nient'altro.
// ⚠️ CORRETTO A458 (10/12/2026; mandato A458, par. 2.5; DECISIONI_MAURO_2026-12-10, par. 4, «Sezioni: B»; CD009 _2 §9 a).
//    Il punto 109 qui sopra («Section» col suo numero) e' superato: una sezione senza nome, o di soli spazi, nel player
//    si chiama «Untitled section N», N = il posto nella canzone, da 1, come prima; fuori dal player (Q-Stage, l'editor,
//    le righe di «Unavailable») «Untitled section», senza numero (`outsidePlayer`). `isBlank` e' da A458 la regola sola
//    del nome vuoto in tutta l'app: canzoni, show e sezioni (par. 2.5).
enum SectionNameDecision {
    /// A458 (par. 2.5) — il nome di ripiego di una sezione fuori dal player.
    static let untitled = "Untitled section"
    /// A458 (par. 2.5) — era «Section »: nel player «Untitled section N».
    static let unnamedPrefix = untitled + " "

    /// Vero se il nome, tolti spazi e a capo, è vuoto. A458 (par. 2.5): la regola sola del nome vuoto, per canzoni, show
    /// e sezioni, dentro e fuori da uno show.
    static func isBlank(_ name: String) -> Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Il nome come è scritto, oppure «Untitled section N» (N contato da 1 nella canzone).
    static func displayName(_ name: String, numberInSong: Int) -> String {
        isBlank(name) ? unnamedPrefix + String(numberInSong) : name
    }

    /// A458 (par. 2.5) — fuori dal player: il nome come è scritto, oppure «Untitled section».
    static func outsidePlayer(_ name: String) -> String {
        isBlank(name) ? untitled : name
    }
}

// === A401 (10/10/2026) — SOLO REV20, PUNTO 116: UNA CANZONE SENZA NOME ===
// Foglio `DESIGN/QLive_Nav/2026-10-10_QLive-Player_G1-SOLO-REV20_390x844_1.html`, punto 116: «Dove il player scrive
// il nome della canzone (testata di K, dopo «Next song», sui veli) una canzone senza nome, o di soli spazi, si scrive
// «Song» col suo numero nello show, da 1: come «Section N» per le sezioni (punto 109). Prende il posto del valore
// vuoto della costruzione (A397 §10, caso 6). Il numero è del posto: cambia se la canzone cambia posto nello show.»
// Il posto lo tiene il runner (`SetlistRunner.currentSongIdx`, in sola lettura), contato da 1: è lo stesso indice da
// cui il runner legge il nome che scrive nella sessione e nel caso `.standby(nextSongName:)`.
// Si applica nel player del Solo; sugli schermi di Direttore e Follower entra nel loro giro.
// ⚠️ CORRETTO A458 (10/12/2026; mandato A458, par. 2.5 e 2.7; seguito 1, 2.2; DECISIONI_MAURO_2026-12-10, par. 2 e 4;
//    CD009 _2 §9). Il punto 116 qui sopra («Song» col suo numero) e' superato: una canzone senza nome, o di soli spazi,
//    dentro uno show si chiama «Untitled song N», fuori da uno show «Untitled song». E «Il posto lo tiene il runner
//    (`SetlistRunner.currentSongIdx`, in sola lettura), contato da 1» non vale piu': N e' il numero della riga di quella
//    canzone nel dettaglio dello show di Q-Live (`ShowDetailRow.number`), lo stesso della colonna a sinistra; il runner
//    conta solo le canzoni che suonano, il dettaglio anche quelle che non suonano. I numeri li fissa la stanza
//    all'apertura dello show (`ShowResolution.playingRowNumbers`, `QLiveSession.songRowNumbers`); qui sotto
//    `numberInShow(playingIndex:rowNumbers:)` prende quello della canzone del runner. Senza numero (nil),
//    «Untitled song».
enum SongNameDecision {
    /// A458 (par. 2.5) — il nome di ripiego di una canzone fuori da uno show.
    static let untitled = "Untitled song"
    /// A458 (par. 2.5) — era «Song »: dentro uno show «Untitled song N».
    static let unnamedPrefix = untitled + " "

    /// Il nome come è scritto, oppure «Untitled song N» (N = il numero della riga della canzone nel dettaglio dello
    /// show, da 1). A458 (seguito 1, 2.2): con `numberInShow` nil, «Untitled song».
    static func displayName(_ name: String, numberInShow: Int?) -> String {
        guard SectionNameDecision.isBlank(name) else { return name }
        guard let numberInShow else { return untitled }
        return unnamedPrefix + String(numberInShow)
    }

    /// Il titolo di K. `displayWritten`: il runner ha già scritto il display della canzone
    /// (`LiveSession.macroBarCurrent > 0`; nome e numero di sezione li scrive insieme, `updateSessionDisplay`, e
    /// insieme li azzera). Prima, il nome in sessione è vuoto perché non è ancora scritto, non perché la canzone è
    /// senza nome: resta com'è, come la sezione (`SoloPlayerView.sectionDisplayName`).
    static func titleInMotion(_ name: String, numberInShow: Int?, displayWritten: Bool) -> String {
        displayWritten ? displayName(name, numberInShow: numberInShow) : name
    }

    /// A458 (mandato A458, par. 2.7; seguito 1, 2.2) — il numero della k-esima canzone che suona (k = l'indice del
    /// runner, da 0), dall'elenco dei numeri di riga fissato all'apertura dello show (`ShowResolution.playingRowNumbers`).
    /// nil se l'indice e' fuori dall'elenco.
    static func numberInShow(playingIndex: Int, rowNumbers: [Int]) -> Int? {
        rowNumbers.indices.contains(playingIndex) ? rowNumbers[playingIndex] : nil
    }
}

struct SoloNext: Equatable {
    /// «Next» oppure «Next song».
    let label: String
    /// Il nome della sezione o della canzone che viene dopo, oppure «END SHOW».
    let value: String
}

enum SoloNextDecision {
    static let nextLabel = "Next"
    static let nextSongLabel = "Next song"
    static let endShow = "END SHOW"

    /// `nextSectionName`: il nome della sezione dopo nella stessa canzone (`nil` = la sezione in corso è
    /// l'ultima della canzone); `nextSectionNumber`: il suo numero nella canzone, da 1; `nextSongName`: la
    /// canzone dopo (`nil` = non c'è, oppure non serve perché c'è ancora una sezione); `nextSongNumber`: il suo
    /// posto nello show, da 1 (A401, punto 116: senza nome «Song N»).
    /// ⚠️ CORRETTO A458 (par. 2.5, 2.7): senza nome «Untitled song N», N = il numero della sua riga nel dettaglio dello
    /// show (nil = «Untitled song»); la sezione senza nome «Untitled section N».
    static func next(nextSectionName: String?, nextSectionNumber: Int, nextSongName: String?,
                     nextSongNumber: Int?) -> SoloNext {
        if let section = nextSectionName {
            return SoloNext(label: nextLabel,
                            value: SectionNameDecision.displayName(section, numberInSong: nextSectionNumber))
        }
        if let song = nextSongName {
            return SoloNext(label: nextSongLabel,
                            value: SongNameDecision.displayName(song, numberInShow: nextSongNumber))
        }
        return SoloNext(label: nextLabel, value: endShow)
    }
}
