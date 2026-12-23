import Foundation

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — DUE SHOW «UGUALI» (mandato A472, par. 2.2) ===
// Lo stesso confronto che `EditorSaveRule.sameSaved` fa per le canzoni, per gli show: stesso id e ogni campo salvato
// uguale. Lo usano il piano dell'import (`BackupImportPlan`), gli id doppi dentro un file (`BackupDoubles`) e il dettaglio
// di uno show di Q-Live.

enum ShowSaveRule {

    /// I campi salvati di `Setlist` che il confronto guarda, coi nomi delle proprieta'. Una prova del banco li confronta con
    /// quelli che `Mirror` trova nel tipo: un campo nuovo di `Setlist` che il confronto non guarda fa cadere la prova (la
    /// forma di `EditorSaveRule.comparedSongFields`).
    static let comparedShowFields = ["id", "name", "date", "songIDs"]

    /// Uguali in ogni campo salvato. La data si confronta come la scrive il file (`sameSavedDate`).
    static func sameSaved(_ a: Setlist, _ b: Setlist) -> Bool {
        a.id == b.id
            && a.name == b.name
            && a.songIDs == b.songIDs
            && sameSavedDate(a.date, b.date)
    }

    /// Due date sono uguali se il file le scrive uguali (decisione del referee, par. 2.2). Il file scrive la data ISO 8601,
    /// al secondo; in memoria uno show appena creato ha anche le frazioni di secondo (`Setlist.makeDefault`, `Date()`).
    /// Il confronto passa dallo stesso formato del catalogo (`CatalogDiskIO.encode`) e del backup
    /// (`QBeatsBackupManager.makeEncoder`), `.iso8601`, invece di rifarne l'arrotondamento.
    static func sameSavedDate(_ a: Date, _ b: Date) -> Bool {
        if a == b { return true }
        guard let writtenA = written(a), let writtenB = written(b) else { return false }
        return writtenA == writtenB
    }

    private static func written(_ date: Date) -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try? encoder.encode([date])
    }
}
