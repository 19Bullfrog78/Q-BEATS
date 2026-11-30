import Foundation

// === A445 · FASE 1, MANDATO 2, PARTE 1 (29/11/2026) — le fixture dei tre file di prova (mandato, par. 5 g e par. 6) ===
// I manifesti dei tre .qbeats per il telefono, gli stessi byte del manifest.json di ognuno (scritti da Python dallo stesso
// script che scrive i .qbeats; byte e sha256 nel referto A445). Nessun dato vero: nomi in inglese o in italiano semplice.

enum AdmissibilityFixtures {

    /// PROVA_A445_MISTO.qbeats, manifest.json: 15764 byte, sha256 736b62518cace747949354a71ab4d10a3ec9f225052cb158c7121a4c409a6703.
    static let misto = #"""
{
  "exportedAt": "2026-11-29T20:00:00Z",
  "hasSettings": false,
  "setlists": [
    {
      "setlist": {
        "date": "2026-12-05T20:00:00Z",
        "id": "C968FD88-B592-5424-8584-F9C3594917B4",
        "name": "Sagra",
        "songIDs": [
          "3C7C5350-3AAC-5A75-9DE9-639D75B9E1DA",
          "3B274002-B43B-5506-8913-70790A91DE3A",
          "B3E596FE-489E-58F7-9C5D-439DD8A74759",
          "0535111F-D81B-577B-9B61-DC85D9213B8B",
          "E740325B-B7DB-5275-87D4-6D73FDBE40C2",
          "F4B724E1-E0B1-578D-AB64-294E47EF4AE8",
          "6B39EFA0-351C-5E9C-B2D9-BEA0F528E728",
          "01721845-2ADF-5C51-A708-1AF9035B5474",
          "1C09613F-750D-5669-BEE6-2E6B786FEB87",
          "C2A69394-9280-5A9B-9089-36111D347C3A",
          "100B47E0-783C-5748-91BF-BAF297DF38AF",
          "CEAC1C0E-A9EF-537A-A8DA-4848EC486C6E"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-05T20:00:00Z",
        "id": "8B6693B4-4598-5715-B01A-8C15DA7B8916",
        "name": "Alte velocita'",
        "songIDs": [
          "01721845-2ADF-5C51-A708-1AF9035B5474",
          "C2A69394-9280-5A9B-9089-36111D347C3A",
          "CEAC1C0E-A9EF-537A-A8DA-4848EC486C6E"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-05T20:00:00Z",
        "id": "E129783E-C411-555D-B9DB-FE5A29E56507",
        "name": "Tutte fuori",
        "songIDs": [
          "E740325B-B7DB-5275-87D4-6D73FDBE40C2",
          "1C09613F-750D-5669-BEE6-2E6B786FEB87",
          "100B47E0-783C-5748-91BF-BAF297DF38AF",
          "0996600D-A83B-5A3C-B2E8-85E272924E85",
          "907EE32F-CC42-5080-94FC-ADB29BA378B1",
          "F7A96CA4-36B5-51CF-832D-9D5B3A1F2DD5",
          "72F15389-0F64-55DA-ABDD-E599EA99C3DC",
          "E4643B13-9519-5C7C-AE9D-668644B164E7"
        ]
      }
    }
  ],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "01721845-2ADF-5C51-A708-1AF9035B5474",
        "metronomeMode": "fixed",
        "name": "Prova 500",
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
            "bpm": 500,
            "id": "28E70D61-E7F2-5A07-8E13-0D7744B42E66",
            "name": "Verse",
            "notes": "",
            "repetitions": 64,
            "subdivisionMultiplier": 4,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "C2A69394-9280-5A9B-9089-36111D347C3A",
        "metronomeMode": "fixed",
        "name": "Prova 20",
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
            "bpm": 20,
            "id": "F209E1E5-8C55-50DB-9D0D-459FF9F5F843",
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
        "id": "CEAC1C0E-A9EF-537A-A8DA-4848EC486C6E",
        "metronomeMode": "fixed",
        "name": "Prova 499.5",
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
            "bpm": 499.5,
            "id": "678BFB88-F464-5961-8CBB-E4EFD11BD2AC",
            "name": "Verse",
            "notes": "",
            "repetitions": 64,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "3C7C5350-3AAC-5A75-9DE9-639D75B9E1DA",
        "metronomeMode": "fixed",
        "name": "Alba",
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
            "bpm": 96,
            "id": "8155CA32-87FE-5B92-86B8-AF6F2D4445BA",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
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
            "bpm": 96,
            "id": "CE2FF55C-724A-56E0-B5A4-E27D5F4B0C9C",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "3B274002-B43B-5506-8913-70790A91DE3A",
        "metronomeMode": "fixed",
        "name": "Brezza",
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
            "bpm": 104,
            "id": "7492CEFD-ED34-50F7-823D-DF568976AED8",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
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
            "bpm": 104,
            "id": "81E9A2F6-D914-50DA-B310-D1984D6BABBA",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "B3E596FE-489E-58F7-9C5D-439DD8A74759",
        "metronomeMode": "fixed",
        "name": "Cometa",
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
            "bpm": 118,
            "id": "41CF9B82-0A1E-5825-979D-6907BF82BA2E",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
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
            "bpm": 118,
            "id": "EB3D5328-C5BA-5BD8-8048-F80512FE3C49",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "0535111F-D81B-577B-9B61-DC85D9213B8B",
        "metronomeMode": "fixed",
        "name": "Duna",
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
            "bpm": 126,
            "id": "810B84CD-8121-5A28-9B5C-F5CE98A16427",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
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
            "bpm": 126,
            "id": "D4D70A11-3D2C-5944-AE99-CAB65928C61C",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "F4B724E1-E0B1-578D-AB64-294E47EF4AE8",
        "metronomeMode": "fixed",
        "name": "Eco",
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
            "bpm": 140,
            "id": "7A0D11C2-DC8A-53F8-9F12-952859D8D343",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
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
            "bpm": 140,
            "id": "DD0E1376-2F89-5E92-BD35-76090EBEA70E",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "6B39EFA0-351C-5E9C-B2D9-BEA0F528E728",
        "metronomeMode": "fixed",
        "name": "Faro",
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
            "bpm": 172,
            "id": "1719715A-7596-5E46-B588-8890F942C758",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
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
            "bpm": 172,
            "id": "912F4E8D-1731-5FA7-A894-58BE02C36438",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "E740325B-B7DB-5275-87D4-6D73FDBE40C2",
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
            "bpm": 640,
            "id": "16F97E43-D45E-51FB-848A-1A7612641761",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "1C09613F-750D-5669-BEE6-2E6B786FEB87",
        "metronomeMode": "fixed",
        "name": "Odd Song",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 19,
            "bpm": 120,
            "id": "50E2A67A-9504-5486-9411-6D06D953E8D4",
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
        "id": "100B47E0-783C-5748-91BF-BAF297DF38AF",
        "metronomeMode": "fixed",
        "name": "Slow One",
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
            "bpm": 12,
            "id": "4DCCF657-7386-514A-ADC3-CB784C0FD894",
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
        "id": "0996600D-A83B-5A3C-B2E8-85E272924E85",
        "metronomeMode": "fixed",
        "name": "Six",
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
            "id": "1DD697B0-5CF5-5DF0-84A6-9A6F6A17111F",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 6,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "907EE32F-CC42-5080-94FC-ADB29BA378B1",
        "metronomeMode": "fixed",
        "name": "Swingy",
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
            "id": "0E797D7F-C47A-5033-8A2D-4F95C90067E2",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.9
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "F7A96CA4-36B5-51CF-832D-9D5B3A1F2DD5",
        "metronomeMode": "fixed",
        "name": "Zero",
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
            "id": "77506206-3C74-555F-8787-E8A7365CE838",
            "name": "Verse",
            "notes": "",
            "repetitions": 0,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "72F15389-0F64-55DA-ABDD-E599EA99C3DC",
        "metronomeMode": "fixed",
        "name": "Huge",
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
            "bpm": 1e+19,
            "id": "413668EB-259F-514F-959F-95BB76AF3274",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "E4643B13-9519-5C7C-AE9D-668644B164E7",
        "metronomeMode": "fixed",
        "name": "Two Problems",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 19,
            "bpm": 640,
            "id": "8F8E9C3F-7F31-51DB-A3D2-E65357756AFB",
            "name": "Chorus",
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

    /// PROVA_A445_NIENTE-ENTRA.qbeats, manifest.json: 5721 byte, sha256 263182c1fb8a5f4bc409ce20beffd143c151b249ae5d0fd7d32ee0a52d9118e8.
    static let nienteEntra = #"""
{
  "exportedAt": "2026-11-29T20:00:00Z",
  "hasSettings": false,
  "setlists": [],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "84DA5E22-2F95-5E30-A902-136CD60315AE",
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
            "bpm": 640,
            "id": "88F303B5-BEB9-5313-B8EE-0B95F713789F",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "4AE11076-DA3F-54AE-86A8-7040E15CEDE5",
        "metronomeMode": "fixed",
        "name": "Odd Song",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 19,
            "bpm": 120,
            "id": "12AE7F5F-676F-52FC-A25F-D5AA05BF0B84",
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
        "id": "A150207F-DBD5-52D0-A757-DDB1FDEAB50A",
        "metronomeMode": "fixed",
        "name": "Slow One",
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
            "bpm": 12,
            "id": "596201DA-3DA8-5325-80FC-8D512B8F9705",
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
        "id": "7F38E1FF-EDDE-5F0C-9B05-4B0E93FAFEEA",
        "metronomeMode": "fixed",
        "name": "Six",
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
            "id": "30FF2D9A-7028-5DEC-8893-161A89115F32",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 6,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "5C97D8C0-E553-5360-A65C-A9CF8AB4949C",
        "metronomeMode": "fixed",
        "name": "Swingy",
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
            "id": "799FE452-5330-5345-805E-F89615DE743D",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.9
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "0AADD6F4-E1B2-5697-A361-484C1367B04D",
        "metronomeMode": "fixed",
        "name": "Zero",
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
            "id": "164A2D73-C27C-5485-8F6B-F0ACDB9CB830",
            "name": "Verse",
            "notes": "",
            "repetitions": 0,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "7989EA96-5473-5DD2-B67C-3F858CF2D006",
        "metronomeMode": "fixed",
        "name": "Huge",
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
            "bpm": 1e+19,
            "id": "E415A872-6B30-5E9E-9171-6670D8473B4D",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "3E31EE07-BF9B-5BA3-A8B0-381E17D9DC8F",
        "metronomeMode": "fixed",
        "name": "Two Problems",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 19,
            "bpm": 640,
            "id": "8499AB34-1D9B-57E0-89F6-EBC1589D2AF9",
            "name": "Chorus",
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

    /// PROVA_A445_PER-LA-BUILD-DI-OGGI.qbeats, manifest.json: 5076 byte, sha256 477a22a691b698aa8c2fe636933115af333b59cdcb4784e20a918557c5947c61.
    static let perLaBuildDiOggi = #"""
{
  "exportedAt": "2026-11-29T20:00:00Z",
  "hasSettings": false,
  "setlists": [
    {
      "setlist": {
        "date": "2026-12-05T20:00:00Z",
        "id": "8B5E7C40-8F4B-540C-AA5A-932E98D4E237",
        "name": "Vecchio",
        "songIDs": [
          "78D204A3-27B0-5456-89C3-6A0919E67AAA",
          "0A191D6F-42A8-5365-8898-30453219479A",
          "8A7467A2-20D7-544A-8112-06E9781231D4",
          "7B07F40C-6B65-57D3-9AAB-7360FEB6E14C",
          "6C1368C4-1771-5992-A797-3472B315ACC2",
          "8AB93935-EB9F-51CA-8220-601C2DA0428E"
        ]
      }
    },
    {
      "setlist": {
        "date": "2026-12-05T20:00:00Z",
        "id": "8667A42C-8230-5563-A3E7-772E553B9799",
        "name": "Tutte spente",
        "songIDs": [
          "0A191D6F-42A8-5365-8898-30453219479A",
          "7B07F40C-6B65-57D3-9AAB-7360FEB6E14C",
          "6C1368C4-1771-5992-A797-3472B315ACC2",
          "8AB93935-EB9F-51CA-8220-601C2DA0428E"
        ]
      }
    }
  ],
  "songs": [
    {
      "song": {
        "countIn": 0,
        "id": "78D204A3-27B0-5456-89C3-6A0919E67AAA",
        "metronomeMode": "fixed",
        "name": "Alba",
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
            "bpm": 96,
            "id": "CE92D1DE-6691-5E3B-BB5C-7A3CBAA36FF6",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "8A7467A2-20D7-544A-8112-06E9781231D4",
        "metronomeMode": "fixed",
        "name": "Brezza",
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
            "bpm": 104,
            "id": "7AA33243-61B2-571D-B136-EB7C2F161AAA",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "0A191D6F-42A8-5365-8898-30453219479A",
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
            "bpm": 640,
            "id": "F368F3B2-A7CA-5192-876A-57093503B618",
            "name": "Chorus",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.5
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "7B07F40C-6B65-57D3-9AAB-7360FEB6E14C",
        "metronomeMode": "fixed",
        "name": "Odd Song",
        "sections": [
          {
            "accentPattern": [
              2,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1,
              1
            ],
            "beatUnit": 4,
            "beatsPerBar": 19,
            "bpm": 120,
            "id": "A19B174A-38F2-5CD6-8D33-BB821EB1990F",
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
        "id": "6C1368C4-1771-5992-A797-3472B315ACC2",
        "metronomeMode": "fixed",
        "name": "Swingy",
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
            "id": "91C9902B-270F-5773-83DC-39E5FC58B9DB",
            "name": "Verse",
            "notes": "",
            "repetitions": 8,
            "subdivisionMultiplier": 1,
            "swingRatio": 0.9
          }
        ]
      }
    },
    {
      "song": {
        "countIn": 0,
        "id": "8AB93935-EB9F-51CA-8220-601C2DA0428E",
        "metronomeMode": "fixed",
        "name": "Zero",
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
            "id": "6BE017B9-F2EF-5AD3-AEEA-03DDE0977D3C",
            "name": "Verse",
            "notes": "",
            "repetitions": 0,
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
