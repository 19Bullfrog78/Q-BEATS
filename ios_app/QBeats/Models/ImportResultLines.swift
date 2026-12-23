import Foundation

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — LE RIGHE NUOVE DEL RISULTATO DELL'IMPORT ===
// Mandato A472, par. 2.8 e 2.10. TESTI FIRMATI: CD006 _3, 6.4 («3 songs replaced», «1 show replaced»; le altre due forme
// sono il loro singolare e plurale); CD011 §2.2, A2 («9 backing tracks imported», «2 backing tracks not imported», coi nomi
// delle canzoni sotto). Qui le parole e quali righe ci sono, pure, per il banco; le disegna `ImportView`.
// Le canzoni tenute («Mine») e quelle uguali non si scrivono (par. 2.8 a).

struct ImportResultLines: Equatable, Sendable {

    /// La riga col triangolo («2 backing tracks not imported») e quella dei nomi («Highway Star, Odd Song and 3 more»).
    struct NotImportedBases: Equatable, Sendable {
        let title: String
        let names: String
        /// Rientrata sotto «N backing tracks imported»; senza rientro se quella riga non c'e'.
        let isIndented: Bool
    }

    /// «3 songs replaced», sotto la riga delle canzoni; nil a zero.
    let songsReplaced: String?
    /// «1 show replaced», sotto la riga degli show; nil a zero.
    let showsReplaced: String?
    /// «9 backing tracks imported»; nil a zero.
    let basesImported: String?
    /// nil se non ne e' rimasta fuori nessuna.
    let basesNotImported: NotImportedBases?

    /// `songsWithBaseNotImported`: le canzoni di `BackupBaseRule.songsWithBaseNotImported`, nell'ordine del backup. Una
    /// canzone senza nome e' «Untitled song»; al piu' due nomi, poi «and N more» (la forma di `BackupLeftOutBases.names`).
    init(songsReplaced: Int, showsReplaced: Int, basesImported: Int, songsWithBaseNotImported: [Song]) {
        self.songsReplaced = Self.counted(songsReplaced, "song", "replaced")
        self.showsReplaced = Self.counted(showsReplaced, "show", "replaced")
        self.basesImported = Self.counted(basesImported, "backing track", "imported")
        self.basesNotImported = Self.counted(songsWithBaseNotImported.count, "backing track", "not imported").map {
            NotImportedBases(title: $0,
                             names: BackupLeftOutBases.names(songsWithBaseNotImported.map(CatalogDeletion.songName)),
                             isIndented: basesImported > 0)
        }
    }

    private static func counted(_ count: Int, _ thing: String, _ what: String) -> String? {
        guard count > 0 else { return nil }
        return "\(count) \(thing)\(count == 1 ? "" : "s") \(what)"
    }
}

/// A472 (par. 2.10) — che cosa e' successo alla base di una canzone sostituita: il testo e' quello della riga di registro.
enum ReplacedSongBase: String, Equatable, Sendable {
    /// La stessa base nel backup e sul telefono (2.5 a): resta quella del telefono.
    case keptFromPhone = "resta-quella-del-telefono"
    /// E' arrivata al suo posto quella del backup.
    case fromBackup = "entra-quella-del-backup"
    /// Copiata, ma lo scambio e' fallito: il temporaneo resta, e lo mette al posto la ripresa.
    case waitingForRecovery = "scambio-fallito"
    /// La canzone del telefono ne aveva una, e adesso e' senza.
    case removed = "tolta"
    /// Non ne aveva, e resta senza.
    case none = "nessuna"

    /// `index`: la posizione in `decisions`. `copied` e `inPlace`: le posizioni delle basi copiate nei temporanei e di quelle
    /// arrivate al loro posto. `hadPhoneBase`: la canzone del telefono sostituita ne aveva una.
    static func outcome(at index: Int, decisions: [BackupBaseDecision], copied: Set<Int>, inPlace: Set<Int>,
                        hadPhoneBase: Bool) -> ReplacedSongBase {
        if index < decisions.count, decisions[index].keptPhoneBase != nil { return .keptFromPhone }
        if inPlace.contains(index) { return .fromBackup }
        if copied.contains(index) { return .waitingForRecovery }
        return hadPhoneBase ? .removed : .none
    }
}
