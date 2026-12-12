import Foundation

// === A461 · A1 E A2 DI CD010 (12/12/2026) — la fixture del file di prova di A461 (mandato A461, par. 5) ===
// Il manifest.json di PROVA_A461_A1-A2.qbeats, gli stessi byte (scritti da Python dallo stesso script che scrive il
// .qbeats, come UniformitaFixtures.swift di A458). Due canzoni, «Uno» e «Due» (una sezione «Verse», 120 BPM, 4/4,
// ripetizioni 2, count-in 0); due show: uno col nome vuoto (Uno, Due), uno col nome di tre spazi (Uno).

enum ShowSenzaNomeFixtures {

    /// PROVA_A461_A1-A2.qbeats, manifest.json: 1904 byte, sha256 d9fa5acd0377966bf1ae76f2c71affb6ba8e38af4228191df7d0b9acfc5d664a.
    static let prova = #"""
{
  "exportedAt": "2026-12-12T20:00:00Z",
  "hasSettings": false,
  "setlists": [
    {
      "setlist": {
        "date": "2026-12-12T20:00:00Z",
        "id": "E6D3ABD2-2756-4901-8AD9-989C0E5FE8B1",
        "name": "",
        "songIDs": [
          "39C3AE21-1FF2-4D4F-A40F-58ED67940671",
          "51A8DE55-8E6C-42F0-A9A4-4A06E1AE6A94"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-12T20:00:00Z",
        "id": "1A428C4E-DCE1-4EF4-8B1F-0F1B7FAC196B",
        "name": "   ",
        "songIDs": [
          "39C3AE21-1FF2-4D4F-A40F-58ED67940671"
        ]
      }
    }
  ],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "39C3AE21-1FF2-4D4F-A40F-58ED67940671",
        "metronomeMode": "fixed",
        "name": "Uno",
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
            "id": "C2B20F56-A589-4903-95F9-473048D36478",
            "name": "Verse",
            "notes": "",
            "repetitions": 2,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "51A8DE55-8E6C-42F0-A9A4-4A06E1AE6A94",
        "metronomeMode": "fixed",
        "name": "Due",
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
            "id": "95334854-03A4-44D8-9DC1-802932AC4938",
            "name": "Verse",
            "notes": "",
            "repetitions": 2,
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
