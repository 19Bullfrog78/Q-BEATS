import XCTest

// === A464 SEGUITO 3 (16/12/2026; seguito 3, par. 5) — LE SPUNTE E I TOTALI ===
// 2.1: la regola di «All» nel foglio «Export backup» (Models/BackupSongSelection.swift): una sola fonte, l'insieme delle
// spunte. 2.3: la riga del totale di Songs e Shows non c'e' con la libreria non caricata (Models/CatalogTotalText.swift).
// 2.2 (i nomi di ripiego) ha gia' le sue prove: UniformitaCD009Tests (songName, showName).
final class A464Seguito3Tests: XCTestCase {

    // MARK: - 2.1 · «All»

    func testAll_TreSpuntateSeNeTogliUnaRestanoDueEAllSiSpegne() {
        let songs = [UUID(), UUID(), UUID()]
        let all = Set(songs)
        XCTAssertTrue(BackupSongSelection.isAllOn(selected: all, songs: songs))

        let after = BackupSongSelection.tappingSong(songs[1], selected: all)
        XCTAssertEqual(after, [songs[0], songs[2]], "le altre restano spuntate")
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: after, songs: songs))
    }

    func testAll_RimettendoLUltimaSonoTreEAllSiAccendeDaSe() {
        let songs = [UUID(), UUID(), UUID()]
        let two: Set<UUID> = [songs[0], songs[2]]
        let after = BackupSongSelection.tappingSong(songs[1], selected: two)
        XCTAssertEqual(after, Set(songs))
        XCTAssertTrue(BackupSongSelection.isAllOn(selected: after, songs: songs))
    }

    func testAll_UnToccoSuAllAccesoTogliTutte() {
        let songs = [UUID(), UUID(), UUID()]
        let after = BackupSongSelection.tappingAll(selected: Set(songs), songs: songs)
        XCTAssertEqual(after, [])
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: after, songs: songs))
    }

    func testAll_UnToccoSuAllSpentoLeMetteTutte() {
        let songs = [UUID(), UUID(), UUID()]
        // spento con nessuna spunta
        let fromNone = BackupSongSelection.tappingAll(selected: [], songs: songs)
        XCTAssertEqual(fromNone, Set(songs))
        XCTAssertTrue(BackupSongSelection.isAllOn(selected: fromNone, songs: songs))
        // spento con una sola spunta
        let fromOne = BackupSongSelection.tappingAll(selected: [songs[2]], songs: songs)
        XCTAssertEqual(fromOne, Set(songs))
        XCTAssertTrue(BackupSongSelection.isAllOn(selected: fromOne, songs: songs))
    }

    func testAll_NessunaCanzoneAllSpento() {
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: [], songs: []))
        let after = BackupSongSelection.tappingAll(selected: [], songs: [])
        XCTAssertEqual(after, [])
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: after, songs: []))
    }

    func testAll_DueCanzoniSeNeTogliUnaEPoiLAltraNessunaEAllSpento() {
        let songs = [UUID(), UUID()]
        let first = BackupSongSelection.tappingSong(songs[0], selected: Set(songs))
        XCTAssertEqual(first, [songs[1]])
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: first, songs: songs))
        let second = BackupSongSelection.tappingSong(songs[1], selected: first)
        XCTAssertEqual(second, [])
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: second, songs: songs))
    }

    func testAll_UnaSpuntaDiUnaCanzoneCheNonCePiuNonAccendeAll() {
        // L'insieme puo' tenere un id che non e' fra le canzoni: «All» guarda le canzoni, non il conto delle spunte.
        let songs = [UUID(), UUID()]
        let selected: Set<UUID> = [songs[0], UUID()]
        XCTAssertFalse(BackupSongSelection.isAllOn(selected: selected, songs: songs))
    }

    // MARK: - 2.3 · Il totale con la libreria non caricata

    func testTotale_LibreriaNonCaricataNessunTesto() {
        for count in [0, 1, 16] {
            XCTAssertNil(CatalogTotalText.songs(count, libraryNotLoaded: true), "songs \(count)")
            XCTAssertNil(CatalogTotalText.shows(count, libraryNotLoaded: true), "shows \(count)")
        }
    }

    func testTotale_LibreriaLettaComeOggi() {
        XCTAssertEqual(CatalogTotalText.songs(0, libraryNotLoaded: false), "0 songs")
        XCTAssertEqual(CatalogTotalText.songs(1, libraryNotLoaded: false), "1 song")
        XCTAssertEqual(CatalogTotalText.songs(16, libraryNotLoaded: false), "16 songs")
        XCTAssertEqual(CatalogTotalText.shows(0, libraryNotLoaded: false), "0 shows")
        XCTAssertEqual(CatalogTotalText.shows(1, libraryNotLoaded: false), "1 show")
        XCTAssertEqual(CatalogTotalText.shows(16, libraryNotLoaded: false), "16 shows")
    }
}
