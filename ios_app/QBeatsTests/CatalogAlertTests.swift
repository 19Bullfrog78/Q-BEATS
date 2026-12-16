import XCTest

// === A443 · FASE 1, MANDATO 1 — IL BANCO DEGLI AVVISI DEL CATALOGO (mandato par. 5, prova o) ===
// La scelta dell'avviso dalla risposta, la fila e la condizione di quando mostrarla (Models/CatalogAlert.swift).
// Il presentatore (UI/AppRootView.swift) e' SwiftUI e non e' nel banco.

final class CatalogAlertTests: XCTestCase {

    // A448 (par. 2.11): la preparazione unica, fuori dal tempo delle prove.
    override class func setUp() {
        super.setUp()
        CatalogTestPreparation.run()
    }

    private let failure = CatalogSaveFailure(file: "songs.json", error: "prova", temporaryLeft: nil,
                                             originalLocation: nil)

    // MARK: la scelta

    func testO1_AvvisiDelCaricamento() {
        XCTAssertNil(CatalogAlertChoice.forLoad(mode: .tutto))
        XCTAssertEqual(CatalogAlertChoice.forLoad(mode: .senzaBasi), .l2)
        XCTAssertEqual(CatalogAlertChoice.forLoad(mode: .niente), .l1)
    }

    @MainActor
    func testO1b_AvvisiDelCaricamentoInFila() {
        let tutto = CatalogAlertQueue()
        tutto.receiveLoad(mode: .tutto, isRetry: false)
        XCTAssertEqual(tutto.items.map(\.kind), [])
        let senzaBasi = CatalogAlertQueue()
        senzaBasi.receiveLoad(mode: .senzaBasi, isRetry: false)
        XCTAssertEqual(senzaBasi.items.map(\.kind), [.l2])
        let niente = CatalogAlertQueue()
        niente.receiveLoad(mode: .niente, isRetry: false)
        XCTAssertEqual(niente.items.map(\.kind), [.l1])
    }

    func testO2_AvvisiDelCancello() {
        XCTAssertEqual(CatalogAlertChoice.forGate(.rifiutato(.libreriaNonCaricata), origin: .screen), .r1)
        XCTAssertEqual(CatalogAlertChoice.forGate(.rifiutato(.canzoneAssente), origin: .screen), .r2)
        XCTAssertEqual(CatalogAlertChoice.forGate(.nonSalvato(failure), origin: .screen), .s1)
        XCTAssertNil(CatalogAlertChoice.forGate(.salvato, origin: .screen))
        XCTAssertNil(CatalogAlertChoice.forGate(.rifiutato(.basiNonCaricate), origin: .screen))
        XCTAssertNil(CatalogAlertChoice.forGate(.rifiutato(.scalettaAssente), origin: .screen))
        for response: CatalogGateResponse in [.rifiutato(.libreriaNonCaricata), .rifiutato(.basiNonCaricate),
                                              .rifiutato(.canzoneAssente), .nonSalvato(failure), .salvato] {
            XCTAssertNil(CatalogAlertChoice.forGate(response, origin: .importStep), "import: \(response)")
        }
    }

    /// Il passo dell'import non mette niente in fila (attraverso la classe, con la libreria non caricata).
    @MainActor
    func testO2b_PassoDellImportNonMetteNienteInFila() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, CatalogTestData.brokenJSON)
        try folder.write(.setlists, CatalogTestData.bytes(setlists: []))
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: CatalogTestMemory(), alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        guard let shown = alerts.visible else { return XCTFail("L1 a schermo") }
        alerts.confirm(shown.id)
        let outcome = await catalogTimed("store.performImport", CatalogTestData.timedOutImport) {
            await store.performImport(songs: [CatalogTestData.song("Importata")], setlists: [],
                                      incomingBacktracks: [])
        }
        XCTAssertEqual(outcome.response, .rifiutato(.libreriaNonCaricata))
        XCTAssertEqual(alerts.items.map(\.kind), [])
        let screen = await catalogTimed("store.perform", CatalogTestData.timedOut) { await store.perform(CatalogTestData.addSong(CatalogTestData.song("Nuova"))) }
        XCTAssertEqual(screen, .rifiutato(.libreriaNonCaricata))
        XCTAssertEqual(alerts.items.map(\.kind), [.r1], "dalla schermata, R1")
    }

    // MARK: la fila

    @MainActor
    func testO3_FilaInOrdine() {
        let alerts = CatalogAlertQueue()
        alerts.receiveLoad(mode: .niente, isRetry: false)
        alerts.receive(.rifiutato(.libreriaNonCaricata), origin: .screen)
        XCTAssertEqual(alerts.items.map(\.kind), [.l1, .r1])
        XCTAssertEqual(alerts.visible?.kind, .l1)
        alerts.receive(.rifiutato(.libreriaNonCaricata), origin: .screen)
        XCTAssertEqual(alerts.visible?.kind, .l1, "L1 resta primo finche' non si chiude")
        guard let first = alerts.visible else { return XCTFail("L1 a schermo") }
        alerts.confirm(first.id)
        XCTAssertEqual(alerts.visible?.kind, .r1)
    }

    @MainActor
    func testO4_DueS1DiFila() {
        let alerts = CatalogAlertQueue()
        alerts.receive(.nonSalvato(failure), origin: .screen)
        alerts.receive(.nonSalvato(failure), origin: .screen)
        XCTAssertEqual(alerts.items.map(\.kind), [.s1])
    }

    @MainActor
    func testO5_S1NonAScermoEsceDopoUnSalvataggio() {
        let hidden = CatalogAlertQueue()
        hidden.setImportSheetOpen(true)
        hidden.receive(.nonSalvato(failure), origin: .screen)
        XCTAssertEqual(hidden.items.map(\.kind), [.s1])
        hidden.receive(.salvato, origin: .screen)
        XCTAssertEqual(hidden.items.map(\.kind), [], "S1 mai mostrato esce")

        let behind = CatalogAlertQueue()
        behind.receiveLoad(mode: .senzaBasi, isRetry: false)
        behind.receive(.nonSalvato(failure), origin: .screen)
        XCTAssertEqual(behind.visible?.kind, .l2)
        behind.receive(.salvato, origin: .importStep)
        XCTAssertEqual(behind.items.map(\.kind), [.l2], "S1 dietro L2 esce")

        let shown = CatalogAlertQueue()
        shown.receive(.nonSalvato(failure), origin: .screen)
        XCTAssertEqual(shown.visible?.kind, .s1)
        shown.receive(.salvato, origin: .screen)
        XCTAssertEqual(shown.items.map(\.kind), [.s1], "S1 a schermo resta fino a «OK»")
    }

    @MainActor
    func testO6_FilaColFoglioAperto() {
        let alerts = CatalogAlertQueue()
        alerts.receiveLoad(mode: .niente, isRetry: false)
        alerts.setImportSheetOpen(true)
        XCTAssertNil(alerts.visible)
        alerts.setImportSheetOpen(false)
        XCTAssertEqual(alerts.visible?.kind, .l1)
    }

    @MainActor
    func testO6b_FilaInQLive() {
        let alerts = CatalogAlertQueue()
        alerts.receiveLoad(mode: .niente, isRetry: false)
        alerts.setInQLive(true)
        XCTAssertNil(alerts.visible)
        alerts.setInQLive(false)
        XCTAssertEqual(alerts.visible?.kind, .l1)
    }

    /// A443 seguito-2 (2.2): un L1 a schermo resta quando parte un tentativo e quando il tentativo finisce in niente.
    @MainActor
    func testO6c_FilaDuranteUnTentativo() {
        let alerts = CatalogAlertQueue()
        alerts.receiveLoad(mode: .niente, isRetry: false)
        guard let shown = alerts.visible else { return XCTFail("L1 a schermo") }
        alerts.setLoadBusy(true)
        XCTAssertEqual(alerts.visible?.id, shown.id, "il tentativo non toglie L1 dallo schermo")
        alerts.receiveLoad(mode: .niente, isRetry: true)
        XCTAssertEqual(alerts.visible?.id, shown.id, "il tentativo finito in niente neanche")
        alerts.setLoadBusy(false)
        XCTAssertEqual(alerts.visible?.id, shown.id)
        XCTAssertEqual(alerts.items.map(\.id), [shown.id])
    }

    /// A443 seguito-2 (2.2): un avviso non ancora a schermo non si mostra durante un tentativo, e si mostra dopo;
    /// anche quello dietro un avviso chiuso con «OK» durante il tentativo.
    @MainActor
    func testO6e_AvvisoNuovoAspettaLaFineDelTentativo() {
        let empty = CatalogAlertQueue()
        empty.setLoadBusy(true)
        empty.receive(.rifiutato(.libreriaNonCaricata), origin: .screen)
        XCTAssertEqual(empty.items.map(\.kind), [.r1])
        XCTAssertNil(empty.visible, "R1 non va a schermo durante il tentativo")
        empty.setLoadBusy(false)
        XCTAssertEqual(empty.visible?.kind, .r1, "e ci va dopo")

        let behind = CatalogAlertQueue()
        behind.receiveLoad(mode: .niente, isRetry: false)
        behind.receive(.rifiutato(.libreriaNonCaricata), origin: .screen)
        guard let shown = behind.visible else { return XCTFail("L1 a schermo") }
        behind.setLoadBusy(true)
        behind.confirm(shown.id)
        XCTAssertNil(behind.visible, "R1, dietro L1, non va a schermo durante il tentativo")
        behind.setLoadBusy(false)
        XCTAssertEqual(behind.visible?.kind, .r1)
    }

    /// A443 seguito-2 (2.2): il foglio aperto e Q-Live tolgono anche l'avviso gia' a schermo e lo rimettono dopo;
    /// tolto, non e' piu' a schermo: se nel frattempo c'e' un tentativo, torna alla fine del tentativo.
    @MainActor
    func testO6f_FoglioEQLiveTolgonoAncheLAvvisoAScermo() {
        let alerts = CatalogAlertQueue()
        alerts.receiveLoad(mode: .niente, isRetry: false)
        guard let shown = alerts.visible else { return XCTFail("L1 a schermo") }
        alerts.setImportSheetOpen(true)
        XCTAssertNil(alerts.visible, "il foglio lo toglie")
        alerts.setImportSheetOpen(false)
        XCTAssertEqual(alerts.visible?.id, shown.id, "e lo rimette")
        alerts.setInQLive(true)
        XCTAssertNil(alerts.visible, "Q-Live lo toglie")
        alerts.setInQLive(false)
        XCTAssertEqual(alerts.visible?.id, shown.id, "e lo rimette")
        alerts.setLoadBusy(true)
        alerts.setImportSheetOpen(true)
        XCTAssertNil(alerts.visible, "il foglio lo toglie anche durante un tentativo")
        alerts.setImportSheetOpen(false)
        XCTAssertNil(alerts.visible, "tolto, non torna durante il tentativo")
        alerts.setLoadBusy(false)
        XCTAssertEqual(alerts.visible?.id, shown.id, "torna alla fine del tentativo")
    }

    /// A443 seguito-2 (2.2): con un tentativo in corso, e con un .active ricordato, l'avviso gia' a schermo resta.
    @MainActor
    func testO6d_AvvisoAScermoRestaDuranteUnTentativoDellaClasse() async throws {
        let folder = try CatalogTestFolder()
        defer { folder.remove() }
        try folder.write(.songs, CatalogTestData.brokenJSON)
        try folder.write(.setlists, CatalogTestData.bytes(setlists: []))
        let disk = CatalogTestDisk()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, io: disk.io, memory: CatalogTestMemory(),
                                           alerts: alerts)
        await catalogTimed("store.load", nil) { await store.load() }
        guard let shown = alerts.visible else { return XCTFail("L1 a schermo") }
        XCTAssertEqual(shown.kind, .l1)
        let gate = disk.armReadGate("la lettura del tentativo")
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertTrue(alerts.isLoadBusy)
        XCTAssertEqual(alerts.visible?.id, shown.id, "durante il tentativo L1 resta a schermo")
        await fulfillment(of: [gate.started], timeout: catalogGateTimeout)
        store.sceneEnteredBackground()
        store.sceneBecameActive()
        XCTAssertTrue(store.isActiveRemembered)
        XCTAssertEqual(alerts.visible?.id, shown.id, "con un .active ricordato L1 resta a schermo")
        gate.release()
        await catalogTimed("store.waitUntilReady", ()) { await store.waitUntilReady() }
        XCTAssertEqual(store.completedCycles, 3)
        XCTAssertEqual(alerts.visible?.id, shown.id, "finiti i tentativi in niente, lo stesso L1")
    }

    @MainActor
    func testO7_ToltoDalloSchermoNonEsceDallaFila() {
        let alerts = CatalogAlertQueue()
        alerts.receiveLoad(mode: .niente, isRetry: false)
        guard let shown = alerts.visible else { return XCTFail("L1 a schermo") }
        alerts.setImportSheetOpen(true)
        alerts.setInQLive(true)
        XCTAssertEqual(alerts.items.map(\.id), [shown.id], "tolto dallo schermo, resta in fila")
        alerts.setImportSheetOpen(false)
        alerts.setInQLive(false)
        XCTAssertEqual(alerts.visible?.id, shown.id, "torna")
        alerts.confirm(shown.id)
        XCTAssertEqual(alerts.items.map(\.kind), [], "esce col tasto «OK»")
    }

    @MainActor
    func testO8_TentativoChEsceDaNiente() {
        let tutto = CatalogAlertQueue()
        tutto.receiveLoad(mode: .niente, isRetry: false)
        tutto.receiveLoad(mode: .tutto, isRetry: true)
        // A464 (mandato A464, par. 2.5): l'L1 a schermo resta fino al suo tasto. Prima: «XCTAssertEqual(tutto.items.map(
        // \.kind), [])».
        XCTAssertEqual(tutto.items.map(\.kind), [.l1])
        if let id = tutto.visible?.id { tutto.confirm(id) }
        XCTAssertEqual(tutto.items.map(\.kind), [])
        let senzaBasi = CatalogAlertQueue()
        senzaBasi.receiveLoad(mode: .niente, isRetry: false)
        senzaBasi.receiveLoad(mode: .senzaBasi, isRetry: true)
        XCTAssertEqual(senzaBasi.items.map(\.kind), [.l2])
        let niente = CatalogAlertQueue()
        niente.receiveLoad(mode: .niente, isRetry: false)
        niente.receiveLoad(mode: .niente, isRetry: true)
        XCTAssertEqual(niente.items.map(\.kind), [.l1], "nessun L1 in piu'")
    }

    /// A443 seguito-2 (2.2): il tentativo che esce da niente toglie L1 anche se e' a schermo; L2 va a schermo alla
    /// fine del tentativo.
    @MainActor
    func testO8b_TentativoChEsceDaNienteConL1AScermo() {
        let tutto = CatalogAlertQueue()
        tutto.receiveLoad(mode: .niente, isRetry: false)
        XCTAssertEqual(tutto.visible?.kind, .l1)
        tutto.setLoadBusy(true)
        tutto.receiveLoad(mode: .tutto, isRetry: true)
        // A464 (mandato A464, par. 2.5): l'L1 a schermo resta fino al suo tasto, come S1. Prima: items [] e «XCTAssertNil(
        // tutto.visible, "L1 tolto anche dallo schermo")».
        XCTAssertEqual(tutto.items.map(\.kind), [.l1])
        XCTAssertEqual(tutto.visible?.kind, .l1, "L1 a schermo resta fino al suo tasto")
        if let id = tutto.visible?.id { tutto.confirm(id) }
        XCTAssertEqual(tutto.items.map(\.kind), [])

        let senzaBasi = CatalogAlertQueue()
        senzaBasi.receiveLoad(mode: .niente, isRetry: false)
        XCTAssertEqual(senzaBasi.visible?.kind, .l1)
        senzaBasi.setLoadBusy(true)
        senzaBasi.receiveLoad(mode: .senzaBasi, isRetry: true)
        XCTAssertEqual(senzaBasi.items.map(\.kind), [.l2])
        XCTAssertNil(senzaBasi.visible, "L1 tolto; L2 aspetta la fine del tentativo")
        senzaBasi.setLoadBusy(false)
        XCTAssertEqual(senzaBasi.visible?.kind, .l2)
    }

    func testO9_TestiProvvisori() {
        XCTAssertEqual(CatalogAlertKind.l1.title, "Library not loaded")
        XCTAssertEqual(CatalogAlertKind.r2.message,
                       "This song is no longer in your library.")
        XCTAssertEqual(CatalogAccessError.importRefused.errorDescription, CatalogText.importRefused)
        XCTAssertEqual(CatalogAccessError.exportRefused.localizedDescription, CatalogText.exportRefused)
    }
}
