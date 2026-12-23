import Foundation

// === A472 · FASE 1, MANDATO 6, PARTE C, PEZZO B (22/12/2026) — GLI ID DOPPI DENTRO UN BACKUP ===
// Mandato A472, par. 2.6; DECISIONI_MAURO_2026-12-22, ultima parte (decisione tecnica del referee).
//   - due canzoni con lo stesso id: il file si rifiuta (6.3, «Can't open this file»);
//   - due show con lo stesso id e uguali (`ShowSaveRule.sameSaved`): ne resta uno, il primo;
//   - due show con lo stesso id e diversi: restano tutti e due, il primo col suo id, gli altri con un id nuovo. Un file
//     cosi' Q-BEATS l'ha scritto davvero: fino ad A472 rimettere un backup aggiungeva una seconda volta lo show gia'
//     presente, con lo stesso id, e l'export scriveva tutti e due.
// La applica `QBeatsBackupManager.extractAndRead`, dopo la lettura del manifesto, quindi per tutte le strade.

enum BackupDoubles {

    struct Cleaned {
        let manifest: BackupManifest
        /// Gli show tolti perche' uguali a uno gia' tenuto.
        let equalShowsDropped: Int
        /// Gli show diversi a cui e' stato dato un id nuovo.
        let showsWithNewID: Int
    }

    enum Outcome {
        /// Due o piu' canzoni con lo stesso id: `ids` dice quanti id sono ripetuti.
        case refused(ids: Int)
        case accepted(Cleaned)
    }

    static func check(_ manifest: BackupManifest) -> Outcome {
        var timesBySong: [UUID: Int] = [:]
        for entry in manifest.songs { timesBySong[entry.song.id, default: 0] += 1 }
        let repeated = timesBySong.values.filter { $0 > 1 }.count
        guard repeated == 0 else { return .refused(ids: repeated) }

        var usedIDs = Set(manifest.setlists.map(\.setlist.id))
        var keptByID: [UUID: [Setlist]] = [:]   // per id del file, gli show tenuti com'erano nel file
        var entries: [BackupSetlistEntry] = []
        var dropped = 0
        var renumbered = 0
        for entry in manifest.setlists {
            let show = entry.setlist
            let kept = keptByID[show.id] ?? []
            if kept.contains(where: { ShowSaveRule.sameSaved($0, show) }) {
                dropped += 1
                continue
            }
            keptByID[show.id, default: []].append(show)
            guard !kept.isEmpty else {
                entries.append(entry)
                continue
            }
            var renamed = entry
            renamed.setlist.id = newID(from: show.id, used: usedIDs)
            usedIDs.insert(renamed.setlist.id)
            entries.append(renamed)
            renumbered += 1
        }
        guard dropped + renumbered > 0 else {
            return .accepted(Cleaned(manifest: manifest, equalShowsDropped: 0, showsWithNewID: 0))
        }
        var cleaned = manifest
        cleaned.setlists = entries
        return .accepted(Cleaned(manifest: cleaned, equalShowsDropped: dropped, showsWithNewID: renumbered))
    }

    /// L'id nuovo si ricava da quello del file, non a caso: lo stesso backup rimesso due volte da' allo show lo stesso id,
    /// e la seconda volta lo show e' gia' sul telefono. Con un id a caso ogni import ne farebbe un altro.
    /// La versione e la variante dell'UUID (byte 6 e 8) restano; `step` cresce finche' l'id e' libero fra quelli del file.
    static func newID(from id: UUID, used: Set<UUID>) -> UUID {
        var step: UInt16 = 1
        while true {
            var bytes = id.uuid
            bytes.9 ^= 0xA4
            bytes.10 ^= 0x72
            bytes.14 ^= UInt8(step >> 8)
            bytes.15 ^= UInt8(step & 0xFF)
            let candidate = UUID(uuid: bytes)
            if !used.contains(candidate) { return candidate }
            step &+= 1
        }
    }
}
