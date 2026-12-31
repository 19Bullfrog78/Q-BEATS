import XCTest

// === A464 SEGUITO 2 (16/12/2026) — IL BANCO DEL SEGUITO 2 E DELLA RISPOSTA AL FERMO ===
// 2.1 il riquadro per famiglia (una prova per famiglia); 2.2 le schede «subito» che non si perdono (la conferma coperta
// da 6.3, due file di fila, l'esito sopra 6.3, B1/B2/6.3 fra loro, l'avviso della fila coperto) e 1.3 (il ripristino in
// sospeso conta come un backup gia' aperto); 2.3 il ritorno del ripristino (con la cartella delle basi creata, senza,
// non vuota, senza messa da parte, coi dati di prova) e i guasti; 2.4 le basi fuori dal backup (una, due, cinque, senza
// nome, «Include audio» spento). Il 2.5 (il «+» di Songs) e' una vista: letto, non provato.

final class A464Seguito2Tests: XCTestCase {

    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    private typealias D = CatalogTestData

    // MARK: 2.1 — il riquadro prende la famiglia di colore del simbolo

    func testRiquadro_AmbraComeOggi() {
        let family = AlertCardIcon.attention.family
        XCTAssertEqual(family, .amber)
        XCTAssertEqual([family.fullHex, "\(family.fillOpacity)", "\(family.strokeOpacity)"], ["#f5b820", "0.1", "0.3"])
        XCTAssertEqual(AlertCardIcon.attention.colorHex, "#f5b820", "il simbolo resta com'era")
        for kind in [CatalogAlertKind.l1, .l2, .s1, .settingsReset, .pedalReset, .settingsAndPedalReset] {
            XCTAssertEqual(kind.card.icon.family, .amber, kind.rawValue)
        }
    }

    func testRiquadro_RossoComeOggi() {
        XCTAssertEqual(AlertCardIcon.refused.family, .red)
        XCTAssertEqual(AlertCardIcon.delete.family, .red)
        let family = AlertCardIconFamily.red
        XCTAssertEqual([family.fullHex, "\(family.fillOpacity)", "\(family.strokeOpacity)"], ["#ff3b30", "0.12", "0.3"])
        XCTAssertEqual(AlertCardIcon.refused.colorHex, "#ff8a80", "il simbolo resta la scritta rossa")
        for kind in [CatalogAlertKind.r1, .r2, .testData, .notDeleted, .fileShowOpen, .fileEditorOpen, .fileBackupOpen,
                     .fileUnreadable, .restoreFailed, .newLibraryFailed] {
            XCTAssertEqual(kind.card.icon.family, .red, kind.rawValue)
        }
    }

    func testRiquadro_VerdeNewLibraryReady() {
        let family = AlertCardIcon.done.family
        XCTAssertEqual(family, .green)
        XCTAssertEqual([family.fullHex, "\(family.fillOpacity)", "\(family.strokeOpacity)"], ["#28cd41", "0.1", "0.3"])
        XCTAssertEqual(CatalogAlertKind.newLibraryReady.card.icon.family, .green)
        XCTAssertEqual(AlertCardIcon.done.colorHex, "#28cd41")
    }

    func testRiquadro_BiancoLeDueConferme() {
        XCTAssertEqual(AlertCardIcon.restore.family, .white)
        XCTAssertEqual(AlertCardIcon.newLibrary.family, .white)
        let family = AlertCardIconFamily.white
        XCTAssertEqual([family.fullHex, "\(family.fillOpacity)", "\(family.strokeOpacity)"], ["#ffffff", "0.06", "0.14"])
        XCTAssertEqual(CatalogAlertKind.restoreConfirm.card.icon.family, .white)
        XCTAssertEqual(CatalogAlertKind.newLibraryConfirm.card.icon.family, .white)
        XCTAssertEqual(AlertCardIcon.restore.colorHex, "#dbffffff", "il simbolo resta bianco .86")
    }

    // MARK: 2.2 — una scheda «subito» non si perde

    /// A474: il momento del backup nella conferma. 15/12/2026, 10:42:05 UTC.
    private let moment = BackupMoment(date: Date(timeIntervalSince1970: 1_797_331_325),
                                      timeZone: TimeZone(secondsFromGMT: 0)!)

    @MainActor
    func testSubito_LaConfermaCopertaDa63TornaDopoOKCoiSuoiDati() {
        let alerts = CatalogAlertQueue()
        // ⚠️ CORRETTO A474 (28/12/2026; mandato A474, par. 2.4) — la conferma porta anche il nome e il momento
        // del backup, e il messaggio e' di righe; prima: «CatalogText.restoreConfirmMessage(songs: 48, shows: 6)» da solo.
        let prompt = LibraryRestorePrompt(id: UUID(), name: "Milano", moment: moment, songs: 48, shows: 6)
        alerts.showRestoreConfirm(prompt)
        alerts.showImmediately(.fileUnreadable)
        XCTAssertEqual(alerts.visible?.kind, .fileUnreadable, "6.3 copre la conferma")
        XCTAssertEqual(alerts.coveredImmediates.map(\.kind), [.restoreConfirm])
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertEqual(alerts.visible?.kind, .restoreConfirm, "la conferma torna dopo «OK»")
        XCTAssertEqual(alerts.visible?.restore, prompt, "coi suoi dati: il ripristino in sospeso compreso")
        XCTAssertEqual(alerts.visible?.message, "Milano\n15 Dec 2026 \u{00B7} 10:42:05\n"
                       + "48 songs, 6 shows. Your unreadable library is set aside, not deleted.")
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertNil(alerts.visible)
        XCTAssertTrue(alerts.coveredImmediates.isEmpty)
    }

    @MainActor
    func testSubito_DueFileDiFilaSopraUnaConferma() {
        let alerts = CatalogAlertQueue()
        alerts.showImmediately(.newLibraryConfirm)
        alerts.showImmediately(.fileUnreadable)
        alerts.showImmediately(.fileUnreadable)   // uguale: non si rimette
        XCTAssertEqual(alerts.coveredImmediates.map(\.kind), [.newLibraryConfirm])
        alerts.showImmediately(.fileBackupOpen)   // diversa fra le tre: prende il posto di 6.3
        XCTAssertEqual(alerts.visible?.kind, .fileBackupOpen)
        XCTAssertEqual(alerts.coveredImmediates.map(\.kind), [.newLibraryConfirm], "6.3 non va in pila")
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertEqual(alerts.visible?.kind, .newLibraryConfirm, "la conferma torna")
    }

    @MainActor
    func testSubito_LEsitoCheArrivaSopra63LoCopreE63TornaDopo() {
        let alerts = CatalogAlertQueue()
        alerts.showImmediately(.fileUnreadable)
        alerts.showImmediately(.restoreFailed)
        XCTAssertEqual(alerts.visible?.kind, .restoreFailed)
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertEqual(alerts.visible?.kind, .fileUnreadable, "6.3 torna dopo «OK» sull'esito (risposta al fermo, 1.2)")
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertNil(alerts.visible)
    }

    @MainActor
    func testSubito_B1B2E63FraLoroComeOggi() {
        let alerts = CatalogAlertQueue()
        alerts.showImmediately(.fileUnreadable)
        alerts.showImmediately(.fileShowOpen)
        XCTAssertEqual(alerts.visible?.kind, .fileShowOpen, "una diversa prende il posto")
        XCTAssertTrue(alerts.coveredImmediates.isEmpty)
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertNil(alerts.visible, "6.3 non torna: e' stato sostituito, come oggi")
    }

    @MainActor
    func testSubito_LAvvisoDellaFilaCopertoTornaDopoTutte() {
        let alerts = CatalogAlertQueue()
        alerts.enqueue(.s1)
        XCTAssertEqual(alerts.visible?.kind, .s1)
        alerts.showRestoreConfirm(LibraryRestorePrompt(id: UUID(), name: nil, moment: moment, songs: 1, shows: 0))
        alerts.showImmediately(.fileUnreadable)
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertEqual(alerts.visible?.kind, .restoreConfirm)
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertEqual(alerts.visible?.kind, .s1, "l'avviso della fila torna dopo, come oggi")
        XCTAssertEqual(alerts.items.map(\.kind), [.s1])
    }

    // MARK: 1.3 — un ripristino in sospeso conta come un backup gia' aperto

    @MainActor
    func testSubito_IlRipristinoInSospesoRispondeB2ELaConfermaTorna() {
        for (pending, running, expected) in [(true, false, true), (false, true, true), (false, false, false)] {
            XCTAssertEqual(RestorePendingRule.importSheetCountsAsOpen(sheetOpen: false, fileBeingRead: false,
                                                                      restorePending: pending,
                                                                      restoreRunning: running), expected)
        }
        let open = RestorePendingRule.importSheetCountsAsOpen(sheetOpen: false, fileBeingRead: false,
                                                              restorePending: true, restoreRunning: false)
        let block = ExternalFileDecision.block(inQLive: false, roomHasShow: false, editorOpen: false, importSheetOpen: open,
                                               debugPageOpen: false)
        XCTAssertEqual(block, .importSheetOpen)
        let kind = block.flatMap(ExternalFileDecision.alert(for:))
        XCTAssertEqual(kind, .fileBackupOpen)
        XCTAssertEqual(CatalogAlertKind.fileBackupOpen.message, CatalogText.anotherBackupOpenMessage)
        let alerts = CatalogAlertQueue()
        let prompt = LibraryRestorePrompt(id: UUID(), name: nil, moment: moment, songs: 3, shows: 1)
        alerts.showRestoreConfirm(prompt)
        if let kind { alerts.showImmediately(kind) }
        XCTAssertEqual(alerts.visible?.kind, .fileBackupOpen, "B2 copre la conferma")
        if let id = alerts.visible?.id { alerts.confirm(id) }
        XCTAssertEqual(alerts.visible?.restore, prompt, "la conferma torna dopo «OK»")
    }

    // MARK: 2.3 — il ripristino rifiutato dopo la messa da parte

    /// songs.json illeggibile e setlists.json buono: la scrittura «niente», L1; con la cartella delle basi.
    private func brokenLibraryWithBases() throws -> CatalogTestFolder {
        let folder = try CatalogTestFolder()
        try folder.write(.songs, D.brokenJSON)
        try folder.write(.setlists, D.bytes(setlists: [D.setlist("Sagra")]))
        try folder.write(.backtracks, D.bytes(backtracks: [D.analyzedBacktrack("a.mp3")]))
        let bases = basesFolder(folder)
        try FileManager.default.createDirectory(at: bases, withIntermediateDirectories: true)
        try Data("audio".utf8).write(to: bases.appendingPathComponent("a.mp3"))
        return folder
    }

    private func basesFolder(_ folder: CatalogTestFolder) -> URL {
        folder.data.appendingPathComponent(LibraryAsideRule.backtracksFolderName, isDirectory: true)
    }

    @MainActor
    private func notes(_ log: CatalogTestLog) -> [String] {
        log.events.compactMap { event in
            if case .note(let line) = event { return line }
            return nil
        }
    }

    /// Il ripristino fino alla messa da parte; poi `importDid` fa quello che l'import ha fatto prima del rifiuto.
    @MainActor
    private func refusedRestore(importDid: (CatalogTestFolder) throws -> Void,
                                check: (CatalogTestFolder, CatalogPersistence, CatalogTestLog, Bool, [Data?]) -> Void)
        async throws {
        let folder = try brokenLibraryWithBases()
        defer { folder.remove() }
        let before = CatalogFile.allCases.map { folder.bytes($0) }
        let log = CatalogTestLog()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: CatalogAlertQueue(),
                                           log: log)
        await catalogTimed("store.load", nil) { await store.load() }
        let start = await catalogTimed("store.beginRestore", LibraryRoadStart.notNeeded) { await store.beginRestore() }
        XCTAssertEqual(start, .ready)
        XCTAssertEqual(store.writeMode, .tutto)
        try importDid(folder)
        let complete = await catalogTimed("store.undoRestore", false) { await store.undoRestore() }
        check(folder, store, log, complete, before)
    }

    @MainActor
    func testRitorno_ConLaCartellaDelleBasiCreataDallImport() async throws {
        // Il rifiuto 2: l'import ha creato la cartella delle basi (QBeatsBackupManager.importSelected) e tolto i
        // temporanei.
        try await refusedRestore(importDid: { folder in
            try FileManager.default.createDirectory(at: self.basesFolder(folder), withIntermediateDirectories: true)
        }, check: { folder, store, log, complete, before in
            XCTAssertTrue(complete)
            XCTAssertEqual(store.writeMode, .niente, "come prima del ripristino")
            XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "i tre file tornano com'erano")
            XCTAssertTrue(FileManager.default.fileExists(
                atPath: self.basesFolder(folder).appendingPathComponent("a.mp3").path), "le basi dell'utente tornano")
            let line = self.notes(log).last ?? ""
            XCTAssertTrue(line.hasPrefix("strada:ripristino import rifiutato cartella-basi:vuota-tolta tolti:Backtracks"),
                          line)
            XCTAssertTrue(line.contains("non-tornati:- completo:1"), line)
        })
    }

    @MainActor
    func testRitorno_SenzaCartellaCreata() async throws {
        // Il rifiuto 1: niente scritto prima del rifiuto.
        try await refusedRestore(importDid: { _ in }, check: { folder, store, log, complete, before in
            XCTAssertTrue(complete)
            XCTAssertEqual(store.writeMode, .niente)
            XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before)
            XCTAssertTrue(FileManager.default.fileExists(
                atPath: self.basesFolder(folder).appendingPathComponent("a.mp3").path))
            let line = self.notes(log).last ?? ""
            XCTAssertTrue(line.contains("cartella-basi:assente tolti:-"), line)
            XCTAssertTrue(line.hasSuffix("completo:1"), line)
        })
    }

    @MainActor
    func testRitorno_CartellaNonVuotaNonSiToglieNienteValeN2() async throws {
        try await refusedRestore(importDid: { folder in
            let bases = self.basesFolder(folder)
            try FileManager.default.createDirectory(at: bases, withIntermediateDirectories: true)
            try Data("t".utf8).write(to: bases.appendingPathComponent("x.tmp"))
        }, check: { folder, store, log, complete, before in
            XCTAssertFalse(complete)
            XCTAssertEqual(store.writeMode, .niente)
            XCTAssertEqual(CatalogFile.allCases.map { folder.bytes($0) }, before, "i tre file tornano lo stesso")
            XCTAssertTrue(FileManager.default.fileExists(
                atPath: self.basesFolder(folder).appendingPathComponent("x.tmp").path), "niente si toglie")
            let aside = folder.data.appendingPathComponent(LibraryAsideRule.parentFolderName, isDirectory: true)
            let stamps = (try? FileManager.default.contentsOfDirectory(atPath: aside.path)) ?? []
            XCTAssertEqual(stamps.count, 1)
            let kept = aside.appendingPathComponent(stamps.first ?? "-")
                .appendingPathComponent(LibraryAsideRule.backtracksFolderName).appendingPathComponent("a.mp3")
            XCTAssertTrue(FileManager.default.fileExists(atPath: kept.path), "le basi dell'utente restano in MessiDaParte")
            let line = self.notes(log).last ?? ""
            XCTAssertTrue(line.contains("cartella-basi:non-vuota tolti:-"), line)
            XCTAssertTrue(line.hasSuffix("non-tornati:Backtracks completo:0"), line)
        })
    }

    @MainActor
    func testRitorno_SenzaMessaDaParteNonFaNiente() async throws {
        let folder = try brokenLibraryWithBases()
        defer { folder.remove() }
        let log = CatalogTestLog()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: CatalogAlertQueue(),
                                           log: log)
        await catalogTimed("store.load", nil) { await store.load() }
        let complete = await catalogTimed("store.undoRestore", true) { await store.undoRestore() }
        XCTAssertFalse(complete)
        XCTAssertEqual(store.writeMode, .niente)
        XCTAssertEqual(notes(log).last, "strada:ripristino import rifiutato ritorno:non-possibile motivo:nessuna-messa-da-parte")
    }

    @MainActor
    func testRitorno_DopoUnRipristinoRiuscitoNonCeNienteDaRimettere() async throws {
        let folder = try brokenLibraryWithBases()
        defer { folder.remove() }
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: CatalogAlertQueue())
        await catalogTimed("store.load", nil) { await store.load() }
        _ = await catalogTimed("store.beginRestore", LibraryRoadStart.notNeeded) { await store.beginRestore() }
        store.forgetRestoreUndo()
        let complete = await catalogTimed("store.undoRestore", true) { await store.undoRestore() }
        XCTAssertFalse(complete)
        XCTAssertEqual(store.writeMode, .tutto, "il ripristino finito resta com'e'")
    }

    @MainActor
    func testRitorno_ConIDatiDiProvaLaMemoriaNonSiTocca() async throws {
        let folder = try brokenLibraryWithBases()
        defer { folder.remove() }
        let memory = CatalogTestMemory()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, alerts: CatalogAlertQueue())
        await catalogTimed("store.load", nil) { await store.load() }
        _ = await catalogTimed("store.beginRestore", LibraryRoadStart.notNeeded) { await store.beginRestore() }
        let proof = D.song("Di prova")
        await catalogTimed("store.loadTestData", ()) { await store.loadTestData(songs: [proof], setlists: []) }
        let complete = await catalogTimed("store.undoRestore", false) { await store.undoRestore() }
        XCTAssertTrue(complete)
        XCTAssertEqual(memory.contents.songs.map(\.id), [proof.id], "i dati di prova restano a schermo")
        XCTAssertEqual(store.writeMode, .niente)
    }

    func testRitorno_LaCartellaSiTogliesoloSeVuota() throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        let url = basesFolder(folder)
        XCTAssertEqual(LibraryAside.removeIfEmpty(url, fs: .live), .absent)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        try Data("a".utf8).write(to: url.appendingPathComponent("a.mp3"))
        XCTAssertEqual(LibraryAside.removeIfEmpty(url, fs: .live), .notEmpty)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.appendingPathComponent("a.mp3").path))
        try FileManager.default.removeItem(at: url.appendingPathComponent("a.mp3"))
        XCTAssertEqual(LibraryAside.removeIfEmpty(url, fs: .live), .removed)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        XCTAssertTrue(LibraryEmptyFolderOutcome.absent.leavesNothing)
        XCTAssertTrue(LibraryEmptyFolderOutcome.removed.leavesNothing)
        XCTAssertFalse(LibraryEmptyFolderOutcome.notEmpty.leavesNothing)
    }

    func testGuasti_ValgonoUnaVoltaEIDueDelleBasiUnoPerVolta() {
        let suite = "A464Seguito2Tests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else { return XCTFail("UserDefaults di prova") }
        defer { defaults.removePersistentDomain(forName: suite) }
        let faults = CatalogFaults(defaults: defaults)
        faults.armRestoreImportFault()
        XCTAssertTrue(faults.statusText.contains("il prossimo import del ripristino viene rifiutato"))
        XCTAssertTrue(faults.takeRestoreImportFault())
        XCTAssertFalse(faults.takeRestoreImportFault(), "si spegne da se'")
        faults.armMissingBaseFault()
        XCTAssertTrue(faults.isMissingBaseFaultArmed, "la riga prima di «Export» lo legge senza spegnerlo")
        faults.armBaseCopyFault()
        XCTAssertFalse(faults.isMissingBaseFaultArmed, "uno per volta")
        XCTAssertTrue(faults.takeBaseCopyFault())
        XCTAssertFalse(faults.takeBaseCopyFault())
        faults.armMissingBaseFault()
        XCTAssertTrue(faults.takeMissingBaseFault())
        XCTAssertFalse(faults.takeMissingBaseFault())
        XCTAssertEqual(faults.statusText, "guasto armato: nessuno")
    }

    // MARK: 2.4 — le basi che restano fuori dal backup

    private func song(_ name: String, base: String?) -> Song {
        Song(id: UUID(), name: name, sections: [], countIn: 0, backtrackFilename: base)
    }

    /// A479 (mandato A479, par. 3.4) — prima la riga coi nomi (`BackupLeftOutBases.line`): adesso il conto e quali canzoni sono,
    /// quando di nessuna base c'e' il file.
    private func leftOut(_ songs: [Song]) -> (title: String, songs: [String]) {
        let missing = BackupLeftOutBases.songsWithMissingBase(songs, includeAudio: true) { _ in false }
        return (BackupLeftOutBases.title(count: missing.count), missing.map(CatalogDeletion.songName))
    }

    func testBasiFuori_Una() {
        let line = leftOut([song("Highway Star", base: "hs.wav")])
        XCTAssertEqual(line.title, "1 backing track left out")
        XCTAssertEqual(line.songs, ["Highway Star"])
    }

    func testBasiFuori_Due() {
        let line = leftOut([song("Highway Star", base: "hs.wav"), song("Odd Song", base: "os.wav")])
        XCTAssertEqual(line.title, "2 backing tracks left out")
        XCTAssertEqual(line.songs, ["Highway Star", "Odd Song"])
    }

    func testBasiFuori_Cinque() {
        let songs = ["Highway Star", "Odd Song", "Tre", "Quattro", "Cinque"].map { song($0, base: "\($0).wav") }
        XCTAssertEqual(leftOut(songs).title, "5 backing tracks left out")
        XCTAssertEqual(leftOut(songs).songs, ["Highway Star", "Odd Song", "Tre", "Quattro", "Cinque"], "nel loro ordine")
    }

    func testBasiFuori_SenzaNome() {
        XCTAssertEqual(leftOut([song("  ", base: "x.wav"), song("Odd Song", base: "os.wav")]).songs, ["Untitled song", "Odd Song"])
    }

    func testBasiFuori_IncludeAudioSpentoONessunaFuori() {
        let songs = [song("Highway Star", base: "hs.wav"), song("Senza base", base: nil), song("Odd Song", base: "os.wav")]
        XCTAssertTrue(BackupLeftOutBases.songsWithMissingBase(songs, includeAudio: false) { _ in false }.isEmpty)
        XCTAssertEqual(leftOut([]).songs, [])
        XCTAssertTrue(BackupLeftOutBases.songsWithMissingBase(songs, includeAudio: true) { _ in true }.isEmpty)
        let missing = BackupLeftOutBases.songsWithMissingBase(songs, includeAudio: true) { $0 == "hs.wav" }
        XCTAssertEqual(missing.map(\.name), ["Odd Song"], "solo le canzoni con una base il cui file non c'e'")
    }
}
