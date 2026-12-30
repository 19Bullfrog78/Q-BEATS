import XCTest

// === A476 · FASE 1, MANDATO 6, PARTE C, PEZZO E1, TAPPA 2 (30/12/2026) — «EXPORT BACKUP» A PAGINE: IL BANCO ===
// Mandato A476, par. 5.4 e 5.6. I testi attesi sono scritti per intero.
final class PagineExportA476Tests: XCTestCase {

    private func texts(_ lines: [BackupPageLine]) -> [String] { lines.map(\.text) }

    /// Senza `songIDs` e `showIDs` tutto scelto, com'e' il foglio appena aperto.
    private func export(_ songs: [Song], _ shows: [Setlist] = [], songIDs: Set<UUID>? = nil, showIDs: Set<UUID>? = nil,
                        settings: Bool = true, audio: Bool = true, size: String? = nil, withoutBase: [Song] = [],
                        withoutData: Bool = false) -> ExportPages {
        ExportPages(songs: songs, shows: shows, selectedSongIDs: songIDs ?? Set(songs.map(\.id)),
                    selectedShowIDs: showIDs ?? Set(shows.map(\.id)), includeSettings: settings, includeAudio: audio,
                    sizeText: size, songsWithoutBase: withoutBase, leavesOutBacktrackData: withoutData)
    }

    // MARK: Tutto scelto

    func testTuttoScelto() throws {
        let songs = (0..<48).map { A476.song("\($0)") }, shows = (0..<6).map { A476.show("S\($0)", songs.prefix(14).map(\.id)) }
        let pages = export(songs, shows, size: "12.3 MB"), page = pages.firstPage()
        XCTAssertEqual(page.songs, BackupSummaryRow(title: "Songs", detail: .written("48 songs")))
        XCTAssertEqual(page.shows, BackupSummaryRow(title: "Shows", detail: .written("6 shows")))
        XCTAssertEqual(page.appSettings, BackupSummaryRow(title: "App settings"), "senza frase sotto")
        XCTAssertEqual(page.audio, BackupSummaryRow(title: "Audio", detail: .named("12.3 MB")))
        XCTAssertTrue(page.isExportOn)
        XCTAssertFalse(page.hasNotices)
        let songsPage = try XCTUnwrap(pages.songsPage()), showsPage = try XCTUnwrap(pages.showsPage())
        XCTAssertEqual([songsPage.title, songsPage.spokenTitle], ["48 of 48", "Songs, 48 of 48 selected"])
        XCTAssertEqual([showsPage.title, showsPage.spokenTitle], ["6 of 6", "Shows, 6 of 6 selected"])
        XCTAssertEqual([songsPage.isAllOn, showsPage.isAllOn], [true, true])
        XCTAssertEqual(songsPage.rows.first?.detail?.text, "120 BPM \u{00B7} 4/4")
        XCTAssertEqual(showsPage.rows.first?.detail?.text, "14 songs")
        XCTAssertTrue((songsPage.rows + showsPage.rows).allSatisfy { $0.notices.isEmpty && $0.isChosen == true })
    }

    // MARK: Una canzone tolta

    func testUnaCanzoneToltaDaDueShowSceltiEUnoNo() throws {
        let a = A476.song("A"), odd = A476.song("Odd Song", base: "odd.wav"), lonely = A476.song("Sola")
        let sagra = A476.show("Sagra", [a.id, odd.id]), prove = A476.show("Prove", [odd.id, odd.id])
        let away = A476.show("Festa", [odd.id]), clean = A476.show("Pulito", [a.id])
        let pages = export([a, odd, lonely], [sagra, prove, away, clean], songIDs: [a.id],
                           showIDs: [sagra.id, prove.id, clean.id], withoutBase: [odd])
        let page = pages.firstPage()
        XCTAssertEqual(page.songs?.detail?.text, "1 of 3 songs")
        XCTAssertEqual(page.songs?.notices, [])
        XCTAssertEqual(page.shows?.spoken, "Shows, 3 of 4 shows, 2 incomplete shows")
        XCTAssertEqual(page.audio.notices, [], "la base di una canzone non scelta non conta")
        XCTAssertTrue(page.hasNotices)

        let songs = try XCTUnwrap(pages.songsPage()), shows = try XCTUnwrap(pages.showsPage())
        XCTAssertEqual(songs.title, "1 of 3")
        XCTAssertEqual(songs.isAllOn, false)
        XCTAssertEqual(songs.rows.map(\.isChosen), [true, false, false])
        XCTAssertEqual(songs.rows.map { texts($0.notices) }, [[], ["Used in Sagra and Prove"], []],
                       "solo gli show scelti, ognuno una volta; una che nessuno nomina, niente")
        XCTAssertEqual(songs.rows[1].detail?.text, "120 BPM \u{00B7} 4/4")
        XCTAssertEqual(shows.title, "3 of 4")
        XCTAssertEqual(shows.rows.map { $0.detail?.text }, [nil, nil, "1 song", "1 song"], "non scelto: solo il conto")
        XCTAssertEqual(shows.rows.map { texts($0.notices) },
                       [["Without #2 Odd Song"], ["no songs", "Without #1 Odd Song, #2 Odd Song"], [], []])
        XCTAssertEqual(BackupPageOrder.opening(songs.rows), [odd.id, a.id, lonely.id])
    }

    func testUnoShowGiaRottoSulTelefono() {
        let a = A476.song("A"), broken = A476.show("Sagra", [a.id, UUID()])
        let pages = export([a], [broken])
        XCTAssertEqual(texts(pages.firstPage().shows?.notices ?? []), ["1 incomplete show"])
        XCTAssertEqual(pages.showsPage()?.rows.map { texts($0.notices) }, [["Without #2"]], "il nome non si sa")
        XCTAssertEqual(pages.songsPage()?.rows.map { texts($0.notices) }, [[]])
        // Una spunta rimasta su una canzone che non c'e' piu' non aggiusta lo show.
        let stale = export([a], [broken], songIDs: Set(broken.songIDs))
        XCTAssertEqual(texts(stale.firstPage().shows?.notices ?? []), ["1 incomplete show"])
        XCTAssertEqual(stale.firstPage().songs?.detail?.text, "1 song")
    }

    // MARK: Una canzone fuori misura

    func testUnaFuoriMisuraSceltaENo() throws {
        let a = A476.song("A"), fast = A476.song("Fast One", bpm: 640, base: "fast.wav"), sagra = A476.show("Sagra", [fast.id, a.id])
        let chosen = export([a, fast], [sagra], withoutBase: [fast])
        XCTAssertEqual(chosen.firstPage().songs?.spoken, "Songs, 2 songs, 1 song can't be imported")
        XCTAssertEqual(chosen.firstPage().shows?.notices, [], "la canzone nel backup c'e'")
        XCTAssertTrue(chosen.firstPage().hasNotices)
        let row = try XCTUnwrap(chosen.songsPage()?.rows.last)
        XCTAssertNil(row.detail, "la riga del valore prende il posto di quella grigia")
        XCTAssertEqual(texts(row.notices), ["BPM 640 \u{00B7} allowed 20\u{2013}500", "Without backing track", "Used in Sagra"])
        XCTAssertEqual(row.spoken, "Fast One, BPM 640, allowed 20 to 500, Without backing track, Used in Sagra")

        let left = export([a, fast], [sagra], songIDs: [a.id], withoutBase: [fast])
        XCTAssertEqual(left.firstPage().songs?.notices, [], "contano solo le scelte")
        XCTAssertEqual(left.songsPage()?.rows.last?.detail?.text, "640 BPM \u{00B7} 4/4")
        XCTAssertEqual(left.songsPage()?.rows.last.map { texts($0.notices) }, ["Used in Sagra"])
        let alone = export([a, fast], [sagra], showIDs: [])
        XCTAssertEqual(alone.songsPage()?.rows.last.map { texts($0.notices) }, ["BPM 640 \u{00B7} allowed 20\u{2013}500"],
                       "nessuno show scelto la nomina")
    }

    func testUnaCanzoneSenzaSezioniNonEFuoriMisura() {
        let pages = export([A476.song("Vuota", [])])
        XCTAssertEqual(pages.firstPage().songs?.notices, [])
        XCTAssertEqual(pages.songsPage()?.rows.map(\.spoken), ["Vuota, 0 sections"])
    }

    // MARK: «Audio», «Export», il telefono vuoto

    func testAudio() {
        let a = A476.song("A", base: "a.wav"), c = A476.song("C", base: "c.wav")
        XCTAssertNil(export([a], size: nil).firstPage().audio.detail)
        XCTAssertNil(export([a], audio: false, size: "1 MB").firstPage().audio.detail, "a levetta spenta niente peso")
        let left = export([a, c], size: "1 MB", withoutBase: [a])
        XCTAssertEqual(left.firstPage().audio.spoken, "Audio, 1 MB, 1 backing track left out")
        XCTAssertTrue(left.firstPage().hasNotices)
        XCTAssertEqual(left.songsPage()?.rows.map { texts($0.notices) }, [["Without backing track"], []])
        let data = export([a, c], withoutBase: [a, c], withoutData: true)
        XCTAssertEqual(texts(data.firstPage().audio.notices),
                       ["2 backing tracks left out", "This backup leaves out the backing track data."])
        XCTAssertTrue(export([a], withoutData: true).firstPage().hasNotices)
        XCTAssertFalse(export([a]).firstPage().hasNotices)
    }

    func testExportAcceso() {
        let a = A476.song("A"), show = A476.show("Sagra", [])
        func isOn(_ songs: Set<UUID>, _ shows: Set<UUID>, _ settings: Bool) -> Bool {
            export([a], [show], songIDs: songs, showIDs: shows, settings: settings).firstPage().isExportOn
        }
        XCTAssertFalse(isOn([], [], false))
        XCTAssertTrue(isOn([a.id], [], false))
        XCTAssertTrue(isOn([], [show.id], false))
        XCTAssertTrue(isOn([], [], true))
        XCTAssertFalse(isOn([UUID()], [UUID()], false), "una spunta su una voce che non c'e'")
        XCTAssertEqual(export([a], [show], songIDs: [], showIDs: []).firstPage().songs?.detail?.text, "0 of 1 song")
    }

    func testIlTelefonoVuoto() {
        let empty = export([], settings: false), page = empty.firstPage()
        XCTAssertNil(page.songs)
        XCTAssertNil(page.shows)
        XCTAssertNil(empty.songsPage())
        XCTAssertNil(empty.showsPage())
        XCTAssertFalse(page.isExportOn)
        XCTAssertFalse(page.hasNotices)
        XCTAssertTrue(export([]).firstPage().isExportOn, "le impostazioni")
        XCTAssertNil(export([A476.song("A")]).firstPage().shows)
        XCTAssertNil(export([], [A476.show("Sagra", [])]).firstPage().songs)
    }

    /// «C'e' qualcosa da dire» vale se e solo se una riga, nella prima pagina o dietro, e' in ambra.
    func testQualcosaDaDireValeAncheDietro() {
        let phone = A476.everything().phone, songs = phone.songs + [A476.song("Fuori", bpm: 900)]
        let shows = phone.shows + [A476.show("Tutte", songs.map(\.id)), A476.show("Rotto", [UUID()])]
        let ids = songs.map(\.id), showIDs = shows.map(\.id)
        var seen: Set<Bool> = []
        for songCount in 0...ids.count {
            for showCount in 0...showIDs.count {
                let pages = export(songs, shows, songIDs: Set(ids.prefix(songCount)), showIDs: Set(showIDs.prefix(showCount)),
                                   withoutBase: [songs[0]])
                let rows = (pages.songsPage()?.rows ?? []) + (pages.showsPage()?.rows ?? [])
                let says = pages.firstPage().hasNotices
                XCTAssertEqual(says, rows.contains { !$0.notices.isEmpty }, "\(songCount) canzoni, \(showCount) show")
                seen.insert(says)
            }
        }
        XCTAssertEqual(seen, [true, false])
    }

    // MARK: 5.6 — i valori assurdi

    func testUnaLibreriaAssurdaNonFermaLePagine() {
        let (songs, shows) = A476.absurd()
        for chosen in [Set(songs.map(\.id)), Set<UUID>()] {
            let pages = export(songs, shows, songIDs: chosen, size: "", withoutBase: songs, withoutData: true)
            let page = pages.firstPage()
            XCTAssertEqual(page.songs?.detail?.text, chosen.isEmpty ? "0 of 12 songs" : "12 songs")
            XCTAssertEqual(texts(page.songs?.notices ?? []), chosen.isEmpty ? [] : ["8 songs can't be imported"])
            XCTAssertEqual(pages.songsPage()?.rows.count, 12)
            XCTAssertEqual(pages.showsPage()?.rows.count, 3)
            let rows = (pages.songsPage()?.rows ?? []) + (pages.showsPage()?.rows ?? [])
            XCTAssertEqual(BackupPageOrder.arranged(rows, by: BackupPageOrder.opening(rows)).count, 15)
        }
    }
}
