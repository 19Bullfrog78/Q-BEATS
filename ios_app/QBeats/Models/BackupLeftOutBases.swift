import Foundation

// === A464 SEGUITO 2 (16/12/2026) — LE BASI CHE RESTANO FUORI DAL BACKUP ===
// Seguito 2, 2.4; risposta al fermo, 1.4; CD012 §5.1 e foglio D1; testi firmati da Mauro il 15/12 (20:28). Nel foglio del
// backup (BackupView.swift), sotto «Include audio» e la stima del peso: prima di «Export», le canzoni scelte la cui base
// non c'e' sul telefono; dopo l'export, le canzoni la cui base non e' entrata (file assente o copia fallita), dal conto
// dell'export stesso (QBeatsBackupManager.export). Con «Include audio» spento, o nessuna base fuori: nessuna riga.
// Qui le parole e la lista, pure, per il banco; chi guarda i file e chi disegna sta fuori da Models.
// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 4.3) — non piu' solo il foglio del backup. Le usa anche quello dell'import: la
// riga, prima di «Import», per le canzoni che entreranno senza la loro base (`ImportSheetContent.basesLeftOut`); i nomi,
// anche nel risultato, sotto «2 backing tracks not imported» (`ImportResultSummary`).

enum BackupLeftOutBases {

    /// La riga: la prima col triangolo («1 backing track left out»), la seconda coi nomi («Highway Star, Odd Song»).
    struct Line: Equatable, Sendable {
        let title: String
        let names: String
    }

    /// Quanti nomi si scrivono prima di «and N more».
    static let namesShown = 2

    /// La prima riga: «1 backing track left out» · «2 backing tracks left out».
    static func title(count: Int) -> String {
        count == 1 ? "1 backing track left out" : "\(count) backing tracks left out"
    }

    /// La seconda riga: al piu' due nomi, poi «and N more»: «Highway Star» · «Highway Star, Odd Song» ·
    /// «Highway Star, Odd Song and 3 more».
    static func names(_ names: [String]) -> String {
        let shown = names.prefix(namesShown).joined(separator: ", ")
        let others = names.count - namesShown
        return others > 0 ? "\(shown) and \(others) more" : shown
    }

    /// Le canzoni scelte, nel loro ordine, che hanno una base il cui file non c'e' (`baseExists` risponde per il nome
    /// del file). Con «Include audio» spento nessuna: la base non e' chiesta.
    static func songsWithMissingBase(_ songs: [Song], includeAudio: Bool,
                                     baseExists: (String) -> Bool) -> [Song] {
        guard includeAudio else { return [] }
        return songs.filter { song in
            guard let filename = song.backtrackFilename else { return false }
            return !baseExists(filename)
        }
    }

    /// La riga per le canzoni la cui base resta fuori; nil se nessuna. Una canzone senza nome e' «Untitled song» (fuori
    /// da uno show, CD009 _2 S5; `CatalogDeletion.songName`).
    static func line(for songs: [Song]) -> Line? {
        guard !songs.isEmpty else { return nil }
        return Line(title: title(count: songs.count), names: names(songs.map(CatalogDeletion.songName)))
    }
}
