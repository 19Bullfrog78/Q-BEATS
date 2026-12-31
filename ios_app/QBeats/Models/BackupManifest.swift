import Foundation

// === B7-A5c-1 — Modelli del backup .qbeats (MOVE da QBeatsBackupManager) ===
// Struct spostati in Models/ BYTE-IDENTICI (piano A5c v2, rimedio B1): il
// banco QBeatsTests compila solo QBeats/Models → solo qui le fixture
// retro-compat del manifest possono girare in CI. Unico delta rispetto al
// pre-move: il campo `backtracks` (A5c). La logica resta nel manager.
struct BackupManifest: Codable, Sendable {
    var version: Int = 1
    var exportedAt: Date
    var hasSettings: Bool
    var songs: [BackupSongEntry]
    var setlists: [BackupSetlistEntry]

    // A5c — metadati mappa per-backtrack. OPTIONAL con `= nil`, load-bearing:
    // (a) decodeIfPresent → nil sui manifest VECCHI (chiave assente): un
    //     campo required farebbe fallire il restore di OGNI .qbeats pre-A5c;
    // (b) `= nil` preserva la costruzione memberwise esistente nel manager.
    var backtracks: [BacktrackFile]? = nil

    // A474 (28/12/2026; mandato A474, par. 2.2 e 2.3) — quale backup e'. OPTIONAL con `= nil`, per
    // la stessa ragione di `backtracks`: un backup gia' fatto si legge come prima. Un'app di prima legge un backup nuovo,
    // perche' le chiavi in piu' non le guarda; per questo `version` resta 1.
    /// Lo scarto dal GMT, in secondi, del telefono che ha fatto il backup, in quel momento. Lo scarto e non il nome del fuso:
    /// dice l'ora giusta su ogni telefono, senza cercare un nome in una tabella.
    var exportedAtSecondsFromGMT: Int? = nil
    /// Il nome scritto dall'utente (171 B), quello di `BackupName.saved`; nil, e nel file la chiave non c'e', se non ne ha
    /// scritto uno.
    /// ⚠️ CORRETTO A478 — prima: «Lo scrivera' la parte E: l'export di oggi lo lascia nil.»
    var backupName: String? = nil

    // Runtime only — path to the extracted temp dir set by parse(), not serialized.
    var extractedDir: URL? = nil

    // Lista di ESCLUSIONE: `extractedDir` è runtime-only e resta FUORI dalla
    // serializzazione (un path temp device-specifico non deve entrare nel
    // .qbeats portabile). `backtracks` invece SÌ: viaggia nel manifest.
    enum CodingKeys: String, CodingKey {
        case version, exportedAt, hasSettings, songs, setlists, backtracks
        case exportedAtSecondsFromGMT, backupName
    }
}

struct BackupSongEntry: Codable, Sendable {
    var song: Song
    var audioFilename: String?
}

struct BackupSetlistEntry: Codable, Sendable {
    var setlist: Setlist
}
