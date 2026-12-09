import Foundation

// === A456 · FASE 1, MANDATO 5 (08/12/2026) — la fixture del file di prova di A456 (mandato A456, par. 6) ===
// Il manifest.json di PROVA_A456_ELIMINARE.qbeats, gli stessi byte (scritti da Python dallo stesso script che scrive
// il .qbeats, come CountInFixtures.swift di A454). Sei canzoni ammesse e uguali (una sezione, 120 BPM, 4/4,
// ripetizioni 4, count-in 0) salvo «Empty», senza sezioni; quattordici show, «Highway Star» in dodici, «Alone» in nessuno.

enum EliminareFixtures {

    /// PROVA_A456_ELIMINARE.qbeats, manifest.json: 7172 byte, sha256 250e901e00e140d7a0434dd3f0ae7d446366cb547e27790a0b2af77d6337c5ae.
    static let prova = #"""
{
  "exportedAt": "2026-12-08T20:00:00Z",
  "hasSettings": false,
  "setlists": [
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "24EAB6D5-10B0-4CF5-8B3C-65F2C25F508B",
        "name": "Buco",
        "songIDs": [
          "61F989FC-65F5-46D1-904A-8CF9DC0E09D3",
          "AE821BD2-9CE1-4084-AF0B-7C129F04516C",
          "375F0529-D377-460C-80F0-7DF58A2EB199"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "85B471EA-3E13-4831-BBA5-C59756A9DF68",
        "name": "Sagra",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448",
          "925E802B-6A86-4E08-9CD7-C2F4DFFFB4E0",
          "925E802B-6A86-4E08-9CD7-C2F4DFFFB4E0",
          "61F989FC-65F5-46D1-904A-8CF9DC0E09D3"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "012D9A31-9AED-4344-9609-36072063F4D6",
        "name": "Festa",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448",
          "925E802B-6A86-4E08-9CD7-C2F4DFFFB4E0"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "B0A58994-6DAE-4E5C-895C-89DB2BA31865",
        "name": "Matrimonio Rossi-Bianchi Verdi",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "BF56CC08-FBEF-45DC-987E-642930709783",
        "name": "Show 04",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "2D4C81C5-5D3C-47BF-ACA7-BD165E10672A",
        "name": "Show 05",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "26A2D57E-AB79-49B0-A3AE-944500C8F716",
        "name": "Show 06",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "B66D8522-FB72-45E1-9800-B04A31741ED0",
        "name": "Show 07",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "8D6418AC-F668-4C7A-AE4C-118AE547685C",
        "name": "Show 08",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "FB865795-5B65-4282-A7DA-2F90409A4437",
        "name": "Show 09",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "12B11353-4889-432D-92F4-591D9A2A5C58",
        "name": "Show 10",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "19A7F008-38D2-4CFC-97A6-3A4E34FF8209",
        "name": "Show 11",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "A2862EBF-D077-4BFA-9F6B-F94A48970C9A",
        "name": "Show 12",
        "songIDs": [
          "C5F074D3-9C8B-49FB-952E-46E27AB71448"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-08T20:00:00Z",
        "id": "B0AA0813-DED7-4331-A2ED-A0F9421E9E93",
        "name": "",
        "songIDs": [
          "375F0529-D377-460C-80F0-7DF58A2EB199"
        ]
      }
    }
  ],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "C5F074D3-9C8B-49FB-952E-46E27AB71448",
        "metronomeMode": "fixed",
        "name": "Highway Star",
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
            "id": "D15124F3-05AD-417D-ABE0-228320A377A5",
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
        "countIn": 0,
        "id": "1ACABFEE-A0F4-42F7-8ACA-4CF5F7811F2D",
        "metronomeMode": "fixed",
        "name": "Alone",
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
            "id": "E953E295-4D28-47C8-BA35-F3D8E37989D0",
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
        "countIn": 0,
        "id": "925E802B-6A86-4E08-9CD7-C2F4DFFFB4E0",
        "metronomeMode": "fixed",
        "name": "Twice",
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
            "id": "787D3337-F9E7-47FA-A291-DF4A4C9226A4",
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
        "countIn": 0,
        "id": "61F989FC-65F5-46D1-904A-8CF9DC0E09D3",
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
            "id": "83C262A0-0697-4F48-8716-00D867582AEF",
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
        "countIn": 0,
        "id": "375F0529-D377-460C-80F0-7DF58A2EB199",
        "metronomeMode": "fixed",
        "name": "Three",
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
            "id": "DC3C60C4-535F-45EF-98B0-AFFD6017FD40",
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
        "countIn": 0,
        "id": "AE821BD2-9CE1-4084-AF0B-7C129F04516C",
        "metronomeMode": "fixed",
        "name": "Empty",
        "sections": []
      }
    }
  ],
  "version": 1
}
"""#
}
