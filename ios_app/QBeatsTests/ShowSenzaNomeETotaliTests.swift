import XCTest

// === A461 · FASE 1, MANDATO 6, A1 E A2 DI CD010 (12/12/2026) — il banco (mandato A461, par. 4) ===
// a) A1: lo show senza nome nel player, `SoloScreenDecision.showTitle` e i suoi chiamanti (gli schermi del Solo, la fine
// scaletta dei tre ruoli); b) A2: il testo dei due totali (`CatalogTotalText`); c) il file di prova del telefono entra
// nel piano dell'import coi suoi due nomi. Le stringhe attese «Untitled show», «16 songs», «1 song», «16 shows», «1 show»
// sono copiate dal LIBRO, riga 2026-12-12; quelle con 0 e 2 seguono la stessa regola, plurale salvo 1.

final class ShowSenzaNomeETotaliTests: XCTestCase {

    /// Un nome che manca, vuoto o di soli spazi.
    /// ⚠️ CORRETTO A461 SEGUITO 1 (12/12/2026; mandato del seguito 1, par. 2): `nil` e' uscito dall'elenco. Non e' uno
    /// show senza nome ma nessuno show, e non ha scritta: le prove lo guardano a parte.
    private let noName = ["", " ", "\t\n"]
    /// Un nome che c'e', com'e' scritto.
    private let written = ["  a  ", " Milano "]

    private func screen(_ state: LivePlaybackState, sectionIndex: Int = 0, showName: String?) -> SoloScreen {
        SoloScreenDecision.screen(state: state, sectionIndex: sectionIndex, sectionName: "Verse",
                                  currentSongName: "Uno", showName: showName, songNameInMotion: "Uno", songNumber: 1,
                                  displayWritten: true, sectionBPM: 120, sectionBeatsPerBar: 4, sectionBeatUnit: 4)
    }

    // MARK: a) A1, lo show senza nome nel player

    func testA_LaTestataDiUnoShowSenzaNome() {
        for name in noName {
            XCTAssertEqual(SoloScreenDecision.showTitle(name), "Untitled show", "\(name.debugDescription)")
        }
        XCTAssertEqual(SoloScreenDecision.showTitle(nil), "", "nessuno show")
        for name in written {
            XCTAssertEqual(SoloScreenDecision.showTitle(name), name, "il nome com'e' scritto")
        }
    }

    func testA_LaFineScalettaDeiTreRuoli() {
        let roles: [PlayerRole] = [.solo, .direttore, .follower]
        for role in roles {
            for name in noName {
                XCTAssertEqual(SoloScreenDecision.endShowHeaderTitle(role: role, showName: name), "Untitled show",
                               "ruolo \(role.rawValue), \(name.debugDescription)")
            }
            XCTAssertEqual(SoloScreenDecision.endShowHeaderTitle(role: role, showName: nil), "",
                           "ruolo \(role.rawValue), nessuno show")
            for name in written {
                XCTAssertEqual(SoloScreenDecision.endShowHeaderTitle(role: role, showName: name), name,
                               "ruolo \(role.rawValue)")
            }
        }
    }

    func testA_GliSchermiDelSolo() {
        // Il velo prima della canzone, H dopo lo Stop, H al rientro con la sezione conservata, la fine scaletta.
        let screens: [(state: LivePlaybackState, sectionIndex: Int, kind: SoloScreenKind)] = [
            (.standby(nextSongName: "Uno"), 0, .veil), (.stopped, 0, .resume),
            (.standby(nextSongName: "Uno"), 1, .resume), (.fineSetlist, 0, .endShow),
        ]
        for s in screens {
            for name in noName {
                let shown = screen(s.state, sectionIndex: s.sectionIndex, showName: name)
                XCTAssertEqual(shown.kind, s.kind, "stato \(s.state)")
                XCTAssertEqual(shown.headerTitle, "Untitled show", "stato \(s.state), \(name.debugDescription)")
            }
            let noShow = screen(s.state, sectionIndex: s.sectionIndex, showName: nil)
            XCTAssertEqual(noShow.kind, s.kind, "stato \(s.state), nessuno show")
            XCTAssertEqual(noShow.headerTitle, "", "stato \(s.state), nessuno show")
            for name in written {
                XCTAssertEqual(screen(s.state, sectionIndex: s.sectionIndex, showName: name).headerTitle, name,
                               "stato \(s.state)")
            }
        }
        // In K la testata dice la canzone: lo show senza nome non ci entra.
        XCTAssertEqual(screen(.playing, showName: nil).headerTitle, "Uno")
    }

    func testA_NessunoShowNonEUnoShowSenzaNome() {
        // A461 SEGUITO 1 (par. 2 e 4) — `nil` (nessuno show) e "" (uno show col nome vuoto) sono due casi diversi.
        XCTAssertEqual(SoloScreenDecision.showTitle(nil), "")
        XCTAssertEqual(SoloScreenDecision.showTitle(""), "Untitled show")
        let roles: [PlayerRole] = [.solo, .direttore, .follower]
        for role in roles {
            XCTAssertEqual(SoloScreenDecision.endShowHeaderTitle(role: role, showName: nil), "", "ruolo \(role.rawValue)")
            XCTAssertEqual(SoloScreenDecision.endShowHeaderTitle(role: role, showName: ""), "Untitled show",
                           "ruolo \(role.rawValue)")
        }
        // Il velo, H dopo lo Stop (anche lo schermo di troppo dopo la chiusura dello show), H al rientro, la fine scaletta.
        let screens: [(state: LivePlaybackState, sectionIndex: Int, kind: SoloScreenKind)] = [
            (.standby(nextSongName: "Uno"), 0, .veil), (.stopped, 0, .resume),
            (.standby(nextSongName: "Uno"), 1, .resume), (.fineSetlist, 0, .endShow),
        ]
        for s in screens {
            let noShow = screen(s.state, sectionIndex: s.sectionIndex, showName: nil)
            let unnamed = screen(s.state, sectionIndex: s.sectionIndex, showName: "")
            XCTAssertEqual(noShow.kind, s.kind, "stato \(s.state)")
            XCTAssertEqual(unnamed.kind, s.kind, "stato \(s.state)")
            XCTAssertEqual(noShow.headerTitle, "", "stato \(s.state)")
            XCTAssertEqual(unnamed.headerTitle, "Untitled show", "stato \(s.state)")
        }
    }

    // MARK: b) A2, i totali

    func testB_IlTotaleDiSongs() {
        XCTAssertEqual(CatalogTotalText.songs(0), "0 songs")
        XCTAssertEqual(CatalogTotalText.songs(1), "1 song")
        XCTAssertEqual(CatalogTotalText.songs(2), "2 songs")
        XCTAssertEqual(CatalogTotalText.songs(16), "16 songs")
    }

    func testB_IlTotaleDiShows() {
        XCTAssertEqual(CatalogTotalText.shows(0), "0 shows")
        XCTAssertEqual(CatalogTotalText.shows(1), "1 show")
        XCTAssertEqual(CatalogTotalText.shows(2), "2 shows")
        XCTAssertEqual(CatalogTotalText.shows(16), "16 shows")
    }

    // MARK: c) Il file di prova del telefono (par. 5)

    func testC_IlFileDiProvaEntraCoiDueNomi() throws {
        let m = try BackupImportPlan.makeManifestDecoder().decode(BackupManifest.self,
                                                                  from: Data(ShowSenzaNomeFixtures.prova.utf8))
        let plan = BackupImportPlan.make(manifest: m, songIDs: Set(m.songs.map(\.song.id)),
                                         setlistIDs: Set(m.setlists.map(\.setlist.id)), replaceSongIDs: [], replaceSetlistIDs: [],
                                         phoneSongs: [], phoneSetlists: [])
        XCTAssertTrue(plan.rejected.isEmpty, "\(plan.rejected)")
        XCTAssertTrue(plan.shortenedShows.isEmpty)
        XCTAssertEqual(plan.songsToAdd.map(\.name), ["Uno", "Due"])
        XCTAssertEqual(plan.songsToAdd.map(\.countIn), [0, 0])
        XCTAssertEqual(plan.songsToAdd.map { $0.sections.map(\.repetitions) }, [[2], [2]])
        XCTAssertEqual(plan.setlists.map(\.name), ["", "   "])
        XCTAssertEqual(plan.setlists.map(\.songIDs.count), [2, 1])
        XCTAssertEqual(plan.setlists.map { SoloScreenDecision.showTitle($0.name) }, ["Untitled show", "Untitled show"])
    }
}
