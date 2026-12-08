import Foundation

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — la fixture del file di prova del count-in (mandato A454, par. 6) ===
// Il manifest.json di PROVA_A454_COUNT-IN.qbeats, gli stessi byte (scritti da Python dallo stesso script che scrive
// il .qbeats, come le fixture di A445 in AdmissibilityFixtures.swift). Due canzoni ammesse e uguali, salvo nome e
// count-in: «Count 5» col count-in 5 e «Count -1» col count-in -1; nessuno show, nessuna base.

enum CountInFixtures {

    /// PROVA_A454_COUNT-IN.qbeats, manifest.json: 1391 byte, sha256 f8dcccf818452173c0ef4926de3b95dd0414790c6d79704a112eb0eaca085ace.
    static let prova = #"""
{
  "exportedAt": "2026-12-08T20:00:00Z",
  "hasSettings": false,
  "setlists": [],
  "songs": [
    {
      "song": {
        "countIn": 5,
        "id": "81DF9A6A-D502-476A-9936-E9638A1B2961",
        "metronomeMode": "fixed",
        "name": "Count 5",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 4,
            "bpm": 120,
            "id": "FC7F5E70-A13E-439D-8BC8-CA324744DCD3",
            "name": "Verse",
            "notes": "",
            "repetitions": 4,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": -1,
        "id": "0BE233E2-4825-480C-85B2-E80250F0B2B7",
        "metronomeMode": "fixed",
        "name": "Count -1",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 4,
            "bpm": 120,
            "id": "880DF0F6-D309-42CC-9658-A54E9E72B473",
            "name": "Verse",
            "notes": "",
            "repetitions": 4,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    }
  ],
  "version": 1
}
"""#
}
