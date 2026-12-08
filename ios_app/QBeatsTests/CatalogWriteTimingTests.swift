import XCTest

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — la durata della scrittura (mandato A454, par. 2.4 e 5 d) ===
// `CatalogWriteTiming.millisecondsText`: la forma della durata nella riga di registro. E la durata vera, dagli eventi del
// negozio di prova (`saved` e `writeFailed`): le prove la stampano nel registro della CI (riga «[A454][DURATA]»), per la
// tabella del referto. La priorita' e' quella del banco (`.userInitiated`, CatalogTestSupport): l'app resta a `.utility`.

final class CatalogWriteTimingTests: XCTestCase {

    func testLaFormaDellaDurata() {
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.zero), "0.000")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.milliseconds(12) + .microseconds(345)), "12.345")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.microseconds(1)), "0.001")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.nanoseconds(999)), "0.000", "sotto il microsecondo, troncato")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.microseconds(1_999)), "1.999")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.seconds(3)), "3000.000")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.seconds(22) + .milliseconds(600)), "22600.000")
        XCTAssertEqual(CatalogWriteTiming.millisecondsText(.seconds(1) + .nanoseconds(1_500)), "1000.001")
    }

    @MainActor
    private func durations(_ log: CatalogTestLog) -> [Duration] {
        log.events.compactMap { event in
            if case .saved(_, _, _, _, let writeDuration) = event { return writeDuration }
            return nil
        }
    }

    /// Cinque salvataggi su una cartella vera: ognuno ha la sua durata, non negativa; la si stampa.
    @MainActor
    func testOgniSalvataggioHaLaSuaDurata() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, CatalogTestData.bytes(songs: [CatalogTestData.song("Alba")]))
        try folder.write(.setlists, CatalogTestData.bytes(setlists: []))
        try folder.write(.backtracks, CatalogTestData.bytes(backtracks: []))
        let memory = CatalogTestMemory()
        let log = CatalogTestLog()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, log: log)
        await catalogTimed("store.load", nil) { await store.load() }
        for i in 1...5 {
            let change = CatalogTestData.addSong(CatalogTestData.song("Canzone \(i)"))
            let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(change) }
            XCTAssertEqual(response, .salvato)
        }
        let found = durations(log)
        XCTAssertEqual(found.count, 5)
        for d in found {
            XCTAssertGreaterThanOrEqual(d, .zero)
        }
        print("[A454][DURATA] banco salvataggi:\(found.count) ms:" + found.map(CatalogWriteTiming.millisecondsText).joined(separator: ","))
    }

    /// Un salvataggio che fallisce dentro `writeAll`: l'evento `writeFailed` con la durata; `saveFailed` non c'e'.
    @MainActor
    func testIlSalvataggioFallitoHaLaSuaDurata() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, CatalogTestData.bytes(songs: [CatalogTestData.song("Alba")]))
        try folder.write(.setlists, CatalogTestData.bytes(setlists: []))
        try folder.write(.backtracks, CatalogTestData.bytes(backtracks: []))
        let disk = CatalogTestDisk()
        let memory = CatalogTestMemory()
        let log = CatalogTestLog()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: memory, log: log)
        await catalogTimed("store.load", nil) { await store.load() }
        disk.setReplaceFails([CatalogFile.songs.rawValue])
        let change = CatalogTestData.addSong(CatalogTestData.song("Dopo"))
        let response = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(change) }
        guard case .nonSalvato(let failure) = response else { return XCTFail("atteso non-salvato, ricevuto \(response)") }
        let failed: [(CatalogSaveFailure, Duration)] = log.events.compactMap { event in
            if case .writeFailed(let f, let d) = event { return (f, d) }
            return nil
        }
        XCTAssertEqual(failed.count, 1)
        XCTAssertEqual(failed.first?.0, failure)
        if let d = failed.first?.1 {
            XCTAssertGreaterThanOrEqual(d, .zero)
            print("[A454][DURATA] banco salvataggio-fallito ms:" + CatalogWriteTiming.millisecondsText(d))
        }
        let oldShape = log.events.filter { if case .saveFailed = $0 { return true } else { return false } }
        XCTAssertTrue(oldShape.isEmpty, "il fallimento di writeAll non e' piu' saveFailed")
        XCTAssertTrue(durations(log).isEmpty)
    }
}
