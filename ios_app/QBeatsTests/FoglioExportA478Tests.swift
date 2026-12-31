import XCTest

// === A478 · FASE 1, MANDATO 6, PARTE C, PEZZO E3, TAPPA 1 (31/12/2026) — LE REGOLE DEL FOGLIO «EXPORT BACKUP»: IL BANCO ===
// Mandato A478, par. 3 (a, e, f, g, h), 2.5, 5.3 e 5.4.
final class FoglioExportA478Tests: XCTestCase {

    private typealias D = CatalogTestData
    private typealias Rules = BackupSheetRules

    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    // MARK: a) lo stato

    func testOgniCombinazione() {
        let modes: [CatalogWriteMode?] = [nil, .niente, .senzaBasi, .tutto]
        for isLoadBusy in [false, true] {
            for mode in modes {
                XCTAssertEqual(ExportSheetGate.state(hasTestData: true, writeMode: mode, isLoadBusy: isLoadBusy),
                               .refused(.exportRefusedTestData), "i dati di prova subito, senza aspettare")
            }
        }
        func state(_ mode: CatalogWriteMode?, busy: Bool = false) -> ExportSheetGate {
            ExportSheetGate.state(hasTestData: false, writeMode: mode, isLoadBusy: busy)
        }
        XCTAssertEqual(modes.map { state($0) }, [.waiting, .refused(.exportRefused), .open(withoutBacktrackData: true),
                                                 .open(withoutBacktrackData: false)])
        XCTAssertEqual(modes.map { state($0, busy: true) }, [.waiting, .waiting, .waiting, .waiting], "in corso: attesa")
        XCTAssertEqual(modes.map { state($0).isOpen }, [false, false, true, true])
    }

    func testINomiNelRegistro() {
        let states: [ExportSheetGate] = [.waiting, .open(withoutBacktrackData: false), .open(withoutBacktrackData: true),
                                         .refused(.exportRefused), .refused(.exportRefusedTestData)]
        XCTAssertEqual(states.map(\.logLabel),
                       ["attesa", "aperto", "aperto-senza-analisi", "rifiuto-E1", "rifiuto-dati-di-prova"])
        XCTAssertEqual(ExportSheetPage.allCases.map(\.rawValue), ["songs", "shows"])
    }

    /// Le tre scritture, coi dati di prova e senza: lo stato del foglio e' il permesso di `exportPermission`. I valori
    /// arrivano al foglio come nell'app (`ImportSheetGateA475Tests`).
    @MainActor
    func testGliStessiMotiviDiExportPermission() async throws {
        let cases: [(CatalogWriteMode, CatalogExportPermission)] = [(.tutto, .full), (.niente, .refused),
                                                                    (.senzaBasi, .withoutBacktrackAnalysis)]
        func expectedGate(_ permission: CatalogExportPermission) -> ExportSheetGate {
            if let refusal = CatalogAccessError.exportRefusal(permission) { return .refused(refusal) }
            return .open(withoutBacktrackData: permission == .withoutBacktrackAnalysis)
        }
        for (mode, expected) in cases {
            let folder = try CatalogTestFolder()
            defer { folder.remove() }
            try folder.write(.songs, mode == .niente ? D.brokenJSON : D.bytes(songs: [D.song("Alba")]))
            try folder.write(.setlists, D.bytes(setlists: []))
            try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
            let disk = CatalogTestDisk()
            if mode == .senzaBasi { disk.setReadFails([CatalogFile.backtracks.rawValue]) }
            let memory = CatalogTestMemory()
            let alerts = CatalogAlertQueue()
            let told = CatalogTestBox<CatalogWriteMode>()
            let store = CatalogPersistence(folderProvider: { folder.data }, io: disk.io, memory: memory.access,
                                           alerts: alerts, diskPriority: .userInitiated, log: { _ in },
                                           stateChanged: { told.value = $0 })
            @MainActor func gate() -> ExportSheetGate {
                ExportSheetGate.state(hasTestData: store.testData.isLoaded, writeMode: told.value,
                                      isLoadBusy: alerts.isLoadBusy)
            }
            @MainActor func permission() async -> CatalogExportPermission? {
                await catalogTimed("store.exportPermission", nil) { await store.exportPermission() }
            }
            XCTAssertEqual(gate(), .waiting, "\(mode): prima del caricamento")
            await catalogTimed("store.load", nil) { await store.load() }
            XCTAssertEqual(told.value, mode)
            let plain = await permission()
            XCTAssertEqual(plain, expected, "\(mode)")
            XCTAssertEqual(gate(), expectedGate(expected), "\(mode)")

            await catalogTimed("store.loadTestData", ()) { await store.loadTestData(songs: [D.song("Prova")], setlists: []) }
            let withTestData = await permission()
            XCTAssertEqual(withTestData, .refusedTestData, "\(mode), dati di prova")
            XCTAssertEqual(gate(), expectedGate(.refusedTestData), "\(mode), dati di prova")

            store.returnToRealData()
            let after = await permission()
            XCTAssertEqual(after, expected, "\(mode), tornati i dati veri")
            XCTAssertEqual(gate(), expectedGate(expected), "\(mode), tornati i dati veri")
        }
    }

    // MARK: h) le scelte, e quando si rilegge il disco

    func testAllAperturaTutto() {
        let songs = [A476.song("A"), A476.song("B")], shows = [A476.show("Sagra", [])]
        let choices = ExportSheetChoices.atOpening(songs: songs, shows: shows)
        XCTAssertEqual(choices, ExportSheetChoices(songIDs: Set(songs.map(\.id)), showIDs: [shows[0].id],
                                                   includeSettings: true, includeAudio: true))
        XCTAssertEqual(ExportSheetChoices.atOpening(songs: [], shows: []).songIDs, [])
    }

    func testIlDiscoSiRileggeSoloQuandoServe() {
        let a = A476.song("A", base: "a.wav"), b = A476.song("B")
        let choices = ExportSheetChoices.atOpening(songs: [a, b], shows: [A476.show("Sagra", [a.id])])
        let start = ExportDiskQuestion(songs: [a, b], choices: choices)
        func changed(_ songs: [Song], _ change: (inout ExportSheetChoices) -> Void = { _ in }) -> Bool {
            var next = choices
            change(&next)
            return ExportDiskQuestion(songs: songs, choices: next) != start
        }
        XCTAssertFalse(changed([a, b]))
        XCTAssertFalse(changed([a, b]) { $0.showIDs = [] }, "gli show non hanno basi")
        XCTAssertFalse(changed([a, b]) { $0.includeSettings = false })
        XCTAssertTrue(changed([a, b]) { $0.songIDs.remove(b.id) })
        XCTAssertTrue(changed([a, b]) { $0.includeAudio = false })
        XCTAssertTrue(changed([b]), "una canzone tolta dalla libreria")
        XCTAssertTrue(changed([A476.song("A", id: a.id, base: "altra.wav"), b]), "un'altra base")
    }

    // MARK: 2.6 — le pagine

    func testLaPaginaCEFincheCELaSuaRiga() {
        func first(_ songs: [Song], _ shows: [Setlist]) -> ExportFirstPage {
            ExportPages(songs: songs, shows: shows, selectedSongIDs: [], selectedShowIDs: [], includeSettings: true,
                        includeAudio: true, sizeText: nil, songsWithoutBase: [], leavesOutBacktrackData: false).firstPage()
        }
        let onlySongs = first([A476.song("A")], []), onlyShows = first([], [A476.show("Sagra", [])])
        XCTAssertEqual(ExportSheetPage.allCases.map { $0.isThere(in: onlySongs) }, [true, false])
        XCTAssertEqual(ExportSheetPage.allCases.map { $0.isThere(in: onlyShows) }, [false, true])
        XCTAssertEqual(ExportSheetPage.allCases.map(\.title), ["Songs", "Shows"])
    }

    // MARK: 2.5 — i testi

    func testITesti() {
        XCTAssertEqual([BackupPageText.exportBackup, BackupPageText.export, BackupPageText.backupNameHint,
                        BackupPageText.spokenBackupName, BackupPageText.spokenClearName],
                       ["Export backup", "Export", "Backup name (optional)", "Backup name, optional", "Clear name"])
    }

    // MARK: e) il tasto e la tastiera

    func testIlTastoOttoSopraLaTastiera() {
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 34, isLow: false, keyboard: 336), 344)
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 2, safeBottom: 20, isLow: true, keyboard: 400), 416, "8 × sf")
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 34, isLow: true, keyboard: 35), 43)
    }

    func testSenzaTastieraIlTastoEQuelloDiSempre() {
        for (sf, safe, isLow) in [(1.0, 34.0, false), (1, 0, false), (2, 0, true), (0.5, 0, true), (1, 20, true)] {
            for keyboard in [0, safe] {
                XCTAssertEqual(Rules.buttonFromScreenBottom(sf: sf, safeBottom: safe, isLow: isLow, keyboard: keyboard),
                               Rules.buttonFromScreenBottom(sf: sf, safeBottom: safe, isLow: isLow))
            }
        }
    }

    func testLoSpazioDelFoglioNonCambiaConLaTastiera() {
        // iPhone 13: il foglio 797 con 34 di fondo sicuro; la tastiera 336 dal fondo.
        let closed = BackupSheetSpace(content: 763, top: 0, bottom: 34, whole: 797, withoutKeyboard: 763)
        XCTAssertEqual([closed.height, closed.safeBottom, closed.keyboard], [797, 34, 0])
        // Che cosa dica iOS del margine in basso con la tastiera aperta non conta.
        for bottom in [0.0, 34, 336] {
            let open = BackupSheetSpace(content: 461, top: 0, bottom: bottom, whole: 797, withoutKeyboard: 763)
            XCTAssertEqual([open.height, open.safeBottom, open.keyboard], [797, 34, 336])
        }
    }

    func testLaFinestraBassaNonCambiaConLaTastiera() {
        // Un foglio alto che con la tastiera ha meno di 600 punti di contenuto resta un foglio alto.
        let open = BackupSheetSpace(content: 461, top: 0, bottom: 336, whole: 797, withoutKeyboard: 763)
        XCTAssertFalse(Rules.isLow(height: open.height, sf: 1))
        // La finestra bassa dell'iPad, senza fondo sicuro.
        let low = BackupSheetSpace(content: 300, top: 0, bottom: 0, whole: 431, withoutKeyboard: 431.0000001)
        XCTAssertTrue(Rules.isLow(height: low.height, sf: 1))
        XCTAssertEqual([low.safeBottom, low.keyboard], [0, 131])
    }

    func testSenzaLeDueMisureNonCETastiera() {
        for (whole, without) in [(nil, nil), (797, nil), (nil, 763)] as [(Double?, Double?)] {
            let space = BackupSheetSpace(content: 461, top: 5, bottom: 34, whole: whole, withoutKeyboard: without)
            XCTAssertEqual([space.height, space.safeBottom, space.keyboard], [500, 34, 0])
        }
        let same = BackupSheetSpace(content: 762.7, top: 0, bottom: 34, whole: 797, withoutKeyboard: 763)
        XCTAssertEqual(same.keyboard, 0, "una frazione di punto non e' una tastiera")
    }

    // MARK: f) che cosa ha detto iOS

    func testLaRispostaDiIOS() {
        struct Broken: LocalizedError { var errorDescription: String? { "The disk is full." } }
        let cancelled = NSError(domain: NSCocoaErrorDomain, code: NSUserCancelledError)
        XCTAssertEqual(ExportShareOutcome(completed: true, error: nil), .done)
        XCTAssertEqual(ExportShareOutcome(completed: false, error: nil), .cancelled)
        XCTAssertEqual(ExportShareOutcome(completed: false, error: CocoaError(.userCancelled)), .cancelled)
        XCTAssertEqual(ExportShareOutcome(completed: false, error: cancelled), .cancelled)
        XCTAssertEqual(ExportShareOutcome(completed: false, error: Broken()), .failed("The disk is full."))
        XCTAssertEqual(ExportShareOutcome(completed: true, error: Broken()), .failed("The disk is full."))
        let sameCode = NSError(domain: "altro", code: NSUserCancelledError, userInfo: [NSLocalizedDescriptionKey: "No."])
        XCTAssertEqual(ExportShareOutcome(completed: false, error: sameCode), .failed("No."), "lo stesso numero, un altro errore")
        XCTAssertEqual([ExportShareOutcome.done, .cancelled, .failed("x")].map(\.logLabel), ["fatta", "annullata", "errore"])
    }

    // MARK: f) quando si applica

    private let done = ExportShareAnswer(outcome: .done, activityType: "com.apple.UIKit.activity.AirDrop")
    private let cancelled = ExportShareAnswer(outcome: .cancelled, activityType: nil)

    func testLaRispostaPrimaDellaChiusura() {
        var wait = ExportShareWait()
        let round = wait.begin()
        XCTAssertNil(wait.answered(done, round: round), "il foglio di condivisione c'e' ancora")
        XCTAssertEqual(wait.closed(), done)
        XCTAssertNil(wait.closed(), "una volta sola")
        XCTAssertNil(wait.answered(cancelled, round: round), "una volta sola")
    }

    func testLaRispostaDopoLaChiusura() {
        var wait = ExportShareWait()
        let round = wait.begin()
        XCTAssertNil(wait.closed())
        XCTAssertEqual(wait.answered(done, round: round), done)
        XCTAssertNil(wait.answered(cancelled, round: round), "una volta sola")
        XCTAssertNil(wait.closed())
    }

    /// «Salva su File» aperto e annullato, poi un'altra strada: vale l'ultima.
    func testDueRisposteValeLUltima() {
        var wait = ExportShareWait()
        let round = wait.begin()
        XCTAssertNil(wait.answered(cancelled, round: round))
        XCTAssertNil(wait.answered(done, round: round))
        XCTAssertEqual(wait.closed(), done)
    }

    func testNessunaRisposta() {
        var wait = ExportShareWait()
        _ = wait.begin()
        XCTAssertNil(wait.closed(), "non succede niente")
        XCTAssertNil(wait.closed())
    }

    func testLaRispostaDiUnExportVecchio() {
        var wait = ExportShareWait()
        let old = wait.begin()
        XCTAssertNil(wait.closed())
        wait.forget()
        XCTAssertNil(wait.answered(done, round: old), "un «Export» nuovo e' gia' partito")
        let new = wait.begin()
        XCTAssertNotEqual(old, new)
        XCTAssertNil(wait.answered(done, round: old))
        XCTAssertNil(wait.closed(), "la risposta vecchia non e' rimasta")
        XCTAssertEqual(wait.answered(cancelled, round: new), cancelled)
        var never = ExportShareWait()
        XCTAssertNil(never.closed(), "senza una condivisione niente")
        XCTAssertNil(never.answered(done, round: 0))
    }

    // MARK: f) che cosa succede, e g) che cosa resta

    private func last(_ choices: ExportSheetChoices, name: String = "Milano", hasNotices: Bool) -> ExportLast {
        ExportLast(basesLeftOut: hasNotices ? [A476.song("Odd", base: "odd.wav")] : [], leavesOutBacktrackData: false,
                   hasNotices: hasNotices, choices: choices, name: name)
    }

    private var choices: ExportSheetChoices { .atOpening(songs: [], shows: []) }

    func testFattaENienteDaDireSiChiude() {
        guard case .closes = ExportShareEnding.of(.done, last: last(choices, hasNotices: false)) else {
            return XCTFail("doveva chiudersi")
        }
    }

    func testFattaConQualcosaDaDireRestaConClose() {
        guard case .stays(let kept?, nil) = ExportShareEnding.of(.done, last: last(choices, hasNotices: true)) else {
            return XCTFail("doveva restare")
        }
        XCTAssertTrue(kept.isShared)
        XCTAssertEqual(kept.basesLeftOut.map(\.name), ["Odd"])
    }

    func testAnnullataOInErroreTornaComEraPrima() {
        for hasNotices in [false, true] {
            guard case .stays(nil, nil) = ExportShareEnding.of(.cancelled, last: last(choices, hasNotices: hasNotices)) else {
                return XCTFail("annullata: resta, senza righe nuove")
            }
            guard case .stays(nil, "No."?) = ExportShareEnding.of(.failed("No."), last: last(choices, hasNotices: hasNotices)) else {
                return XCTFail("errore: resta, con la scheda rossa")
            }
        }
    }

    func testFattaMaIntantoECambiataUnaScelta() {
        guard case .stays(nil, nil) = ExportShareEnding.of(.done, last: nil) else {
            return XCTFail("non si chiude sotto le dita")
        }
    }

    func testLUltimoExportValeFincheNonCambiaNiente() {
        let id = UUID()
        var start = choices
        start.songIDs = [id]
        let export = last(start, hasNotices: true)
        XCTAssertFalse(export.isShared, "«Cancel» finche' la condivisione non e' fatta")
        XCTAssertNotNil(export.kept(choices: start, name: "Milano"))
        XCTAssertNil(export.kept(choices: start, name: "Milan"), "il nome")
        let changes: [(inout ExportSheetChoices) -> Void] = [{ $0.songIDs = [] }, { $0.showIDs = [id] },
                                                             { $0.includeSettings = false }, { $0.includeAudio = false }]
        for (index, change) in changes.enumerated() {
            var next = start
            change(&next)
            XCTAssertNil(export.kept(choices: next, name: "Milano"), "\(index)")
        }
    }
}
