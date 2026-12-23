import Foundation

// === A456 · FASE 1, MANDATO 5 (08/12/2026) — ELIMINARE UNA CANZONE O UNO SHOW: LE REGOLE (mandato A456, par. 2.1-2.4) ===
// Qui, per il banco, le regole pure della cancellazione: che cosa esce dal catalogo, il messaggio della conferma, il blocco
// dello show aperto e l'ordine dei rifiuti che si sanno prima della conferma. Il negozio (Store/QBeatsStore.swift) le chiama
// coi dati di quel momento; nessuna scrive niente da sola. Niente SwiftUI, niente registro.
//
// I testi: CD008_2026-12-08_DOPO-A454_2.md (firmato da Mauro l'08/12, «testi ok»), §2.1 a, §2.2 b, §2.3; CD006_2026-11-29_
// TESTI-FASE-1_3.md (firmato il 29/11), §3 voce 5 («It's also removed from …»). Copiati dai file, parola per parola. I
// caratteri: le virgolette del titolo U+201C e U+201D, i tre puntini del nome tagliato U+2026 (CD008 §2.1 c).

/// La conferma di una cancellazione: che cosa si cancella, il titolo e il messaggio. I tasti sono quelli di
/// `CatalogAlertKind.deleteConfirm` («Delete» rosso, «Cancel» in grassetto, in fondo).
struct CatalogDeletionPrompt: Equatable, Sendable {
    enum Target: Equatable, Sendable {
        case song(UUID)
        case show(UUID)
    }

    let target: Target
    let title: String
    let message: String
}

enum CatalogDeletion {

    // MARK: I testi

    /// CD008 §2.1 e §2.2: «Delete “Highway Star”?», «Delete “Sagra”?». A458: l'etichetta di VoiceOver e il «?».
    static func title(name: String) -> String {
        deleteLabel(name: name) + "?"
    }

    /// A458 (mandato A458, par. 2.3; CD009 _2 §3.5, B5, firmato da Mauro il 10/12) — l'etichetta di VoiceOver del segno
    /// rosso di «Reorder»: «Delete “Highway Star”», cioe' il titolo della conferma senza «?».
    static func deleteLabel(name: String) -> String {
        "Delete \u{201C}\(name)\u{201D}"
    }

    /// A458 (par. 2.3) — l'etichetta del segno rosso di una canzone, col nome di ripiego («Delete “Untitled song”»).
    static func songDeleteLabel(_ song: Song) -> String {
        deleteLabel(name: songName(song))
    }

    /// CD008 §2.1 a.
    static let notInAnyShow = "Not in any show."
    /// CD008 §2.2 b.
    static let songsStay = "Its songs stay."
    /// La canzone senza nome, come la sua riga in Songs (UI/QStage/SongListView.swift, «Untitled»).
    /// ⚠️ CORRETTO A458 (mandato A458, par. 2.5; CD009 _2 §9): fuori da uno show «Untitled song»
    /// (`SongNameDecision.untitled`); la riga di Songs legge `songName`, non un letterale.
    static let untitledSong = SongNameDecision.untitled
    /// Lo show senza nome, come la sua scheda in Shows (UI/QStage/ShowsListView.swift, «Untitled show»).
    /// A458 (par. 2.5): la scheda di Shows e le schermate di Q-Live leggono `showName`.
    static let untitledShow = "Untitled show"
    /// CD008 §2.1 c: un nome di show piu' lungo di 20 caratteri si taglia ai primi 20 e si aggiunge «…».
    static let shortNameLimit = 20
    static let ellipsis = "\u{2026}"

    /// Il nome di una canzone come nella sua riga di Songs. A458 (par. 2.5): un nome vuoto o di soli spazi
    /// (`SectionNameDecision.isBlank`) e' «Untitled song».
    static func songName(_ song: Song) -> String {
        songName(song.name)
    }

    /// A472 (22/12/2026; mandato A472, par. 2.9) — lo stesso, dal solo nome.
    static func songName(_ name: String) -> String {
        SectionNameDecision.isBlank(name) ? untitledSong : name
    }

    /// Il nome di uno show come nella sua scheda di Shows. A458 (par. 2.5): un nome vuoto o di soli spazi e'
    /// «Untitled show».
    static func showName(_ show: Setlist) -> String {
        showName(show.name)
    }

    /// A458 (par. 2.5) — lo stesso, dal solo nome.
    static func showName(_ name: String) -> String {
        SectionNameDecision.isBlank(name) ? untitledShow : name
    }

    /// Il nome di uno show nel messaggio: oltre 20 caratteri (i `Character` di Swift) i primi 20 e «…».
    static func shortShowName(_ show: Setlist) -> String {
        let name = showName(show)
        guard name.count > shortNameLimit else { return name }
        return String(name.prefix(shortNameLimit)) + ellipsis
    }

    /// Il messaggio della conferma di una canzone, dagli show che la contengono, nell'ordine dato (CD008 §2.1 a; CD006 §3
    /// voce 5): nessuno «Not in any show.»; uno «It's also removed from 1 show: Sagra.»; due o tre i nomi separati da «, »;
    /// quattro o piu' i primi tre e «and N more».
    static func songMessage(shows: [Setlist]) -> String {
        let names = shows.map(shortShowName)
        switch names.count {
        case 0:
            return notInAnyShow
        case 1:
            return "It's also removed from 1 show: \(names[0])."
        case 2, 3:
            return "It's also removed from \(names.count) shows: \(names.joined(separator: ", "))."
        default:
            return "It's also removed from \(names.count) shows: \(names[0]), \(names[1]), \(names[2]) and \(names.count - 3) more."
        }
    }

    /// Gli show che contengono la canzone, ognuno una volta, nell'ordine dato (la lista di Shows senza ricerca,
    /// `QBeatsStore.sortedSetlists`).
    static func showsContaining(songID: UUID, in orderedShows: [Setlist]) -> [Setlist] {
        orderedShows.filter { $0.songIDs.contains(songID) }
    }

    /// La conferma per una canzone.
    static func songPrompt(song: Song, orderedShows: [Setlist]) -> CatalogDeletionPrompt {
        CatalogDeletionPrompt(target: .song(song.id),
                              title: title(name: songName(song)),
                              message: songMessage(shows: showsContaining(songID: song.id, in: orderedShows)))
    }

    /// La conferma per uno show: un messaggio solo, per ogni show (CD008 §2.2 b).
    static func showPrompt(show: Setlist) -> CatalogDeletionPrompt {
        CatalogDeletionPrompt(target: .show(show.id), title: title(name: showName(show)), message: songsStay)
    }

    // MARK: Che cosa esce (par. 2.1, 2.2)

    /// La canzone esce dal catalogo e il suo id esce da tutti gli show, ogni volta che compare; l'ordine degli altri id non
    /// cambia; uno show che resta vuoto resta. Una canzone che non c'e' piu': niente cambia.
    static func removeSong(_ id: UUID, from contents: inout CatalogContents) {
        contents.songs.removeAll { $0.id == id }
        for index in contents.setlists.indices where contents.setlists[index].songIDs.contains(id) {
            contents.setlists[index].songIDs.removeAll { $0 == id }
        }
    }

    /// Lo show esce; le canzoni non si toccano mai.
    static func removeShow(_ id: UUID, from contents: inout CatalogContents) {
        contents.setlists.removeAll { $0.id == id }
    }

    // MARK: Lo show aperto (par. 2.3; seguito 1, 1.1)

    /// A456 SEGUITO-1 (08/12/2026), decisione 1.1 del referee — IN Q-STAGE NESSUNO SHOW E' APERTO, per costruzione: lo
    /// switch di UI/AppRootView.swift:32-54 mette a schermo una stanza sola; la stanza di Q-Live (lo show, il runner) e' uno
    /// @StateObject di QLiveRootView (UI/QLive/QLiveRootView.swift:97) e muore col cambio di schermata; uscire dalla stanza
    /// chiude lo show (UI/AppRootView.swift:79-92). Righe a 7421a08ea15fd3729508058fd391fed5c2353bb0. Il chiamante in
    /// Q-Stage legge lo show aperto solo da qui. Quando Q-Stage e Q-Live staranno a schermo insieme, o quando un mandato
    /// tocchera' il ciclo di vita della stanza, la fonte vera prendera' il posto di questo valore (la strada 1 del referto
    /// di A456).
    static let inQStageNoShowIsOpen: UUID? = nil

    /// Il blocco della cancellazione: lo show aperto non si elimina, e non si cancella una canzone che sta nello show
    /// aperto. Ogni altra cancellazione e' libera. `openShowID` nil = nessuno show aperto. `shows`: gli show del negozio in
    /// quel momento (per sapere le canzoni dello show aperto).
    static func blockedByOpenShow(_ target: CatalogDeletionPrompt.Target, openShowID: UUID?, shows: [Setlist]) -> Bool {
        guard let openShowID else { return false }
        switch target {
        case .show(let id):
            return id == openShowID
        case .song(let id):
            return shows.first { $0.id == openShowID }?.songIDs.contains(id) ?? false
        }
    }

    // MARK: I rifiuti noti prima (par. 2.4)

    /// Le condizioni del cancello per una modifica di tipo `.songsAndShows` (Models/CatalogPersistence.swift, `perform`):
    /// i dati di prova, poi la scrittura «niente». Con «senza-basi» la cancellazione non e' rifiutata.
    static func gateRefusal(testDataLoaded: Bool, writeMode: CatalogWriteMode) -> CatalogRejection? {
        if testDataLoaded { return .datiDiProva }
        if writeMode == .niente { return .libreriaNonCaricata }
        return nil
    }

    /// La scheda del rifiuto al posto della conferma, una sola, in quest'ordine: 4.2, R1, A3 (l'ordine del cancello, poi la
    /// rete dello show aperto). nil = la conferma.
    static func refusalBeforeConfirmation(gate: CatalogRejection?, blockedByOpenShow: Bool) -> CatalogAlertKind? {
        switch gate {
        case .datiDiProva?: return .testData
        case .libreriaNonCaricata?: return .r1
        default: return blockedByOpenShow ? .notDeleted : nil
        }
    }
}
