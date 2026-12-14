import Foundation

// === A462 · LA PORTA DELL'IMPORT (13/12/2026) — la fixture del file di prova di A462 (mandato A462, par. 5) ===
// Il manifest.json e il settings.json di PROVA_A462_PORTA.qbeats, gli stessi byte (scritti da Python dallo stesso script
// che scrive il .qbeats, come ShowSenzaNomeFixtures.swift di A461). Cinque canzoni, una sezione «Verse» ciascuna, 120 BPM,
// ripetizioni 2, count-in 0: «Accenti 7» (4/4, accenti [2,7,1,1]); «Accenti corti» (4/4, [2,1]); «Metro 19» (19/4, [2,7]);
// «Base strana» (4/4, [2,1,1,1], la base e l'audio «cartella/base.wav»); «Base buona» (4/4, [2,1,1,1], la base e l'audio
// «prova_a462_base.wav»). Uno show «Prova porta» con le cinque, in quest'ordine. Le impostazioni: i valori di fabbrica
// con beatVolume 3.0 al posto di 0.8.

enum PortaImportFixtures {

    /// PROVA_A462_PORTA.qbeats, manifest.json: 3884 byte, sha256 3a713d4e41a8b1a7d1dfb669162d0481de1aac13b16041c9d8a14162ae938529.
    static let manifest = #"""
{
  "exportedAt": "2026-12-13T12:00:00Z",
  "hasSettings": true,
  "setlists": [
    {
      "setlist": {
        "date": "2026-12-13T12:00:00Z",
        "id": "CA419717-DCBC-4983-A7F8-69B2A9ACE04F",
        "name": "Prova porta",
        "songIDs": [
          "D65FED58-EB10-47EC-A47D-B4094CE273A1",
          "24A50C51-832C-48E6-983F-D400AA8990EF",
          "A603686A-1CA5-4A44-AFD9-8E9300AD77CE",
          "ED5C72B5-50EC-4CDA-B075-B100F11421DB",
          "FCBDB6D1-12C0-4B7A-86F6-4AACB09C971C"
        ]
      }
    }
  ],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "D65FED58-EB10-47EC-A47D-B4094CE273A1",
        "metronomeMode": "fixed",
        "name": "Accenti 7",
        "sections": [
          {
            "accentPattern": [
              2,
              7,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 4,
            "bpm": 120,
            "id": "8A6E5E05-8194-4554-8AC0-A8BE4295FFCA",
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
        "id": "24A50C51-832C-48E6-983F-D400AA8990EF",
        "metronomeMode": "fixed",
        "name": "Accenti corti",
        "sections": [
          {
            "accentPattern": [
              2,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 4,
            "bpm": 120,
            "id": "39DA6FF5-054B-4840-AD97-51331257AC09",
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
        "id": "A603686A-1CA5-4A44-AFD9-8E9300AD77CE",
        "metronomeMode": "fixed",
        "name": "Metro 19",
        "sections": [
          {
            "accentPattern": [
              2,
              7
            ],
            "beatUnit": 4,
            "beatsPerBar": 19,
            "bpm": 120,
            "id": "EA08FAD3-A8A9-4436-BE83-35D05E24871C",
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
      "audioFilename": "cartella/base.wav",
      "song": {
        "backtrackFilename": "cartella/base.wav",
        "countIn": 0,
        "id": "ED5C72B5-50EC-4CDA-B075-B100F11421DB",
        "metronomeMode": "fixed",
        "name": "Base strana",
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
            "id": "391C7E00-2B7C-4EB8-8039-B55225D00F25",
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
      "audioFilename": "prova_a462_base.wav",
      "song": {
        "backtrackFilename": "prova_a462_base.wav",
        "countIn": 0,
        "id": "FCBDB6D1-12C0-4B7A-86F6-4AACB09C971C",
        "metronomeMode": "fixed",
        "name": "Base buona",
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
            "id": "4C2856E1-CB1E-4F41-A0F0-A308C8CC92F8",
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

    /// PROVA_A462_PORTA.qbeats, settings.json: 199 byte, sha256 5abe8c098a7bbd23a06693d0ec8559949dc082043592e42ab15e664c3fef30a1.
    static let settings = #"""
{
  "accentVolume": 1.0,
  "beatVolume": 3.0,
  "ch1Volume": 1.0,
  "ch2Volume": 1.0,
  "ch3Volume": 0.0,
  "ch4Volume": 0.0,
  "clickMuted": false,
  "showDNDReminder": true,
  "subdivVolume": 0.4
}
"""#
}
