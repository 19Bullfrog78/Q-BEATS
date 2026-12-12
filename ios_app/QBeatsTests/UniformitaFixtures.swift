import Foundation

// === A458 · L'UNIFORMITA' DI CD009 (10/12/2026) — la fixture del file di prova di A458 (mandato A458, par. 6) ===
// Il manifest.json di PROVA_A458_UNIFORMITA.qbeats, gli stessi byte (scritti da Python dallo stesso script che scrive
// il .qbeats, come EliminareFixtures.swift di A456). Ogni sezione 120 BPM, 4/4, ripetizioni 1; count-in 0 salvo
// «Count» (3). Le canzoni: «One», «Empty» (senza sezioni), una col nome vuoto, una col nome di tre spazi
// (sezioni «Verse», tre spazi, vuota), «Twelve» (dodici sezioni, l'ultima vuota), «Count». Gli show: «Dodici» (One,
// Empty, la canzone dal nome vuoto, One otto volte, la canzone di tre spazi), uno col nome di tre spazi (la canzone
// dal nome vuoto, Twelve), uno col nome vuoto (One).

enum UniformitaFixtures {

    /// PROVA_A458_UNIFORMITA.qbeats, manifest.json: 10347 byte, sha256 14a0ffa41783fac5617bcb0380acc7ab788f87d449eb2d76faeaaffeb21e31f9.
    static let prova = #"""
{
  "exportedAt": "2026-12-10T20:00:00Z",
  "hasSettings": false,
  "setlists": [
    {
      "setlist": {
        "date": "2026-12-10T20:00:00Z",
        "id": "449CEB5C-2087-467F-817F-05BFCF00B5B0",
        "name": "Dodici",
        "songIDs": [
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "01B1BF89-E9AC-4131-9B11-25A2175B2207",
          "9A356068-F03F-4D78-80B6-6A0B5C9AA1A2",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "BEBE5D64-24B0-407A-B775-32E74A6FC991",
          "B7D6455F-AF80-4FFE-9339-32D71B783483"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-10T20:00:00Z",
        "id": "82702C1F-AD17-4737-9656-F5A7BF70D779",
        "name": "   ",
        "songIDs": [
          "9A356068-F03F-4D78-80B6-6A0B5C9AA1A2",
          "A30C6B03-3AC7-4DCB-B2E0-81521476C8DE"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-10T20:00:00Z",
        "id": "EDABD261-2B25-42D5-BE9C-B8A8733632A1",
        "name": "",
        "songIDs": [
          "BEBE5D64-24B0-407A-B775-32E74A6FC991"
        ]
      }
    }
  ],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "BEBE5D64-24B0-407A-B775-32E74A6FC991",
        "metronomeMode": "fixed",
        "name": "One",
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
            "id": "4EDE3FF2-3FCD-4147-B0C2-C23B8AEAB447",
            "name": "Verse",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "01B1BF89-E9AC-4131-9B11-25A2175B2207",
        "metronomeMode": "fixed",
        "name": "Empty",
        "sections": []
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "9A356068-F03F-4D78-80B6-6A0B5C9AA1A2",
        "metronomeMode": "fixed",
        "name": "",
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
            "id": "26332657-1EC8-49F7-9385-DED168F78B9C",
            "name": "Verse",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "B7D6455F-AF80-4FFE-9339-32D71B783483",
        "metronomeMode": "fixed",
        "name": "   ",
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
            "id": "1E19096E-6A04-4197-B778-EF99B9C6EFDC",
            "name": "Verse",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "1DFC8FC6-06BD-42EC-B7BC-2B1B34AD4E8B",
            "name": "   ",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "48877042-533D-4813-94BD-45898E0E9347",
            "name": "",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "A30C6B03-3AC7-4DCB-B2E0-81521476C8DE",
        "metronomeMode": "fixed",
        "name": "Twelve",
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
            "id": "62D340AC-398E-40E0-B26A-FA0496B63172",
            "name": "S1",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "E3685146-2DA4-43E0-8684-DC85B2FAA8A1",
            "name": "S2",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "3C4F8055-CA0A-44DD-8396-FDFDF43290E6",
            "name": "S3",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "71D7545E-46AD-4745-876D-E89AC20909A9",
            "name": "S4",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "12ACEB70-316B-4A92-BF7A-C19B23EE6C6F",
            "name": "S5",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "00E0D033-0341-413A-8823-302C1FDE432B",
            "name": "S6",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "ED00FBAC-6D4A-4552-83D8-1F384C391EE3",
            "name": "S7",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "94E87198-A5FF-4C7D-8C5B-34A44304D7E8",
            "name": "S8",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "6B93B1A1-ACE7-46F9-A5E6-4D07712A81BE",
            "name": "S9",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "87E81AB0-8DDA-4E45-BBD0-2D75C5AC6A88",
            "name": "S10",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "302631A8-353C-405B-A60A-A85A0A45DF81",
            "name": "S11",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          },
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
            "id": "4E69B15B-B813-4BDB-A82A-1D009F15398F",
            "name": "",
            "notes": "",
            "repetitions": 1,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 3,
        "id": "8C2312C5-4DD0-4F8F-9C49-775BDA2DC052",
        "metronomeMode": "fixed",
        "name": "Count",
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
            "id": "028DA134-3B93-4A7D-B0A9-FB929EE82D1B",
            "name": "Verse",
            "notes": "",
            "repetitions": 1,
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
