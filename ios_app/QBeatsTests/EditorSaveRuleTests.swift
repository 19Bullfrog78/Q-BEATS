import XCTest

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — l'editor che salva da solo: le regole di Models (mandato A454, par. 5 a, c, d) ===
// `EditorSaveRule` (la regola «c'e' da salvare» del par. 2.1), `EditorSceneExitGate` (una volta sola per uscita dalla scena,
// par. 2.2 d), `EditorSaveLog` (la riga di ogni punto di salvataggio, par. 2.9). Le schermate non sono nel banco (il banco
// compila solo Models): qui le regole che chiamano; in fondo il cancello di Models con un cambio uguale a quello di
// `QBeatsStore.updateSong` (Store/ non e' nel banco: la chiusura e' ricopiata), per la canzone sparita (par. 2.6) e per
// gli avvisi coi dati di prova (par. 2.10).

final class EditorSaveRuleTests: XCTestCase {

    private func section(_ name: String = "Verse") -> SongSection {
        SongSection(name: name, bpm: 120, beatsPerBar: 4, beatUnit: 4, repetitions: 4, notes: "",
                    accentPattern: [2, 1, 1, 1], subdivisionMultiplier: 1, swingRatio: 0.5)
    }

    private func song() -> Song {
        Song(id: UUID(), name: "Alba", sections: [section("Intro"), section("Verse"), section("Chorus")],
             countIn: 1, backtrackFilename: nil, metronomeMode: .fixed)
    }

    private func decide(_ draft: Song, _ saved: Song) -> EditorSaveDecision {
        EditorSaveRule.decide(draft: draft, library: [CatalogTestData.song("Altra"), saved])
    }

    // MARK: a) la regola del 2.1

    func testCopiaUgualeNienteDaSalvare() {
        let saved = song()
        XCTAssertEqual(decide(saved, saved), .nothingToSave)
    }

    func testOgniCampoDiSongCambiatoDaSoloDaSalvare() {
        let saved = song()
        var changes: [(String, Song)] = []
        var s = saved; s.id = UUID(); changes.append(("id", s))
        s = saved; s.name = "Alba 2"; changes.append(("name", s))
        s = saved; s.sections[0].name = "Intro 2"; changes.append(("sections", s))
        s = saved; s.countIn = 2; changes.append(("countIn", s))
        s = saved; s.backtrackFilename = "a.mp3"; changes.append(("backtrackFilename", s))
        s = saved; s.metronomeMode = .adaptive; changes.append(("metronomeMode", s))
        XCTAssertEqual(changes.map(\.0), EditorSaveRule.comparedSongFields, "un cambio per ogni campo")
        for (field, draft) in changes {
            XCTAssertEqual(decide(draft, saved), .toSave, field)
        }
    }

    func testOgniCampoDiSongSectionCambiatoDaSoloDaSalvare() {
        let saved = song()
        var changes: [(String, Song)] = []
        func change(_ field: String, _ edit: (inout SongSection) -> Void) {
            var s = saved
            edit(&s.sections[1])
            changes.append((field, s))
        }
        change("id") { $0.id = UUID() }
        change("name") { $0.name = "Verse 2" }
        change("bpm") { $0.bpm = 120.5 }
        change("beatsPerBar") { $0.beatsPerBar = 3 }
        change("beatUnit") { $0.beatUnit = 8 }
        change("repetitions") { $0.repetitions = 5 }
        change("notes") { $0.notes = "piano" }
        change("accentPattern") { $0.accentPattern = [2, 1, 1, 2] }
        change("subdivisionMultiplier") { $0.subdivisionMultiplier = 2 }
        change("swingRatio") { $0.swingRatio = 0.6 }
        XCTAssertEqual(changes.map(\.0), EditorSaveRule.comparedSectionFields, "un cambio per ogni campo")
        for (field, draft) in changes {
            XCTAssertEqual(decide(draft, saved), .toSave, field)
        }
    }

    func testSezioneAggiuntaToltaSpostataDaSalvare() {
        let saved = song()
        var added = saved; added.sections.append(section("Outro"))
        var removed = saved; removed.sections.remove(at: 1)
        var moved = saved; let first = moved.sections.remove(at: 0); moved.sections.append(first)
        var empty = saved; empty.sections = []
        XCTAssertEqual(decide(added, saved), .toSave, "aggiunta")
        XCTAssertEqual(decide(removed, saved), .toSave, "tolta")
        XCTAssertEqual(decide(moved, saved), .toSave, "spostata")
        XCTAssertEqual(decide(empty, saved), .toSave, "tutte tolte")
    }

    func testCanzoneAssenteDaSalvare() {
        let draft = song()
        XCTAssertEqual(EditorSaveRule.decide(draft: draft, library: [CatalogTestData.song("Altra")]), .toSave)
        XCTAssertEqual(EditorSaveRule.decide(draft: draft, library: []), .toSave)
    }

    /// Valori non finiti, non toccati: la copia e' uguale a se stessa (bit per bit).
    func testDoubleNonFinitiNonToccatiNienteDaSalvare() {
        for value in [Double.nan, Double.infinity, -Double.infinity] {
            var saved = song()
            saved.sections[0].bpm = value
            saved.sections[2].swingRatio = value
            let draft = saved
            XCTAssertEqual(decide(draft, saved), .nothingToSave, "\(value)")
        }
    }

    /// Lo zero negativo non toccato e' uguale a se stesso; cambiato in zero positivo e' una modifica (bit diversi).
    func testZeroNegativoNonToccatoNienteDaSalvareECambiatoDaSalvare() {
        var saved = song()
        saved.sections[0].bpm = -0.0
        saved.sections[0].swingRatio = -0.0
        XCTAssertEqual(decide(saved, saved), .nothingToSave)
        var draft = saved
        draft.sections[0].bpm = 0.0
        XCTAssertEqual(decide(draft, saved), .toSave)
    }

    /// Il confronto guarda tutti i campi del tipo: se Song o SongSection prendono un campo nuovo, questa prova cade.
    func testIlConfrontoGuardaTuttiICampi() {
        let s = song()
        let songFields = Mirror(reflecting: s).children.compactMap { $0.label }
        let sectionFields = Mirror(reflecting: s.sections[0]).children.compactMap { $0.label }
        XCTAssertEqual(songFields.count, 6)
        XCTAssertEqual(sectionFields.count, 10)
        XCTAssertEqual(Set(songFields), Set(EditorSaveRule.comparedSongFields))
        XCTAssertEqual(Set(sectionFields), Set(EditorSaveRule.comparedSectionFields))
        XCTAssertEqual(EditorSaveRule.comparedSongFields.count, songFields.count)
        XCTAssertEqual(EditorSaveRule.comparedSectionFields.count, sectionFields.count)
    }

    // MARK: c) il campo BPM all'uscita dalla scena: la regola di commitBPM

    /// La scena usa `commitBPM` della sezione, cioe' `SectionEditorSteps.typedBPMToWrite`: testo uguale a quello mostrato
    /// niente; testo accettato si scrive; testo non accettato niente.
    func testCampoBPMAllaScenaLaRegolaDiCommitBPM() {
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "120", shown: "120"), "testo uguale")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "499.5", shown: "499.5"), "testo uguale coi decimali")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "", shown: ""), "testo uguale vuoto (not valid)")
        XCTAssertEqual(SectionEditorSteps.typedBPMToWrite(text: "130", shown: "120"), 130, "accettato")
        XCTAssertEqual(SectionEditorSteps.typedBPMToWrite(text: " 20 ", shown: "120"), 20, "accettato al minimo")
        XCTAssertEqual(SectionEditorSteps.typedBPMToWrite(text: "500", shown: "120"), 500, "accettato al massimo")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "501", shown: "120"), "fuori")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "19", shown: "120"), "fuori")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "", shown: "120"), "vuoto")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "abc", shown: "120"), "non numerico")
        XCTAssertNil(SectionEditorSteps.typedBPMToWrite(text: "120.5", shown: "120"), "non intero")
    }

    // MARK: d) una volta sola per uscita dalla scena

    func testScenaUnaVoltaSolaPerUscita() {
        var gate = EditorSceneExitGate()
        // L'app va in sfondo e torna: .inactive, .background, .inactive, .active.
        XCTAssertEqual(gate.step(.inactive), .save)
        XCTAssertEqual(gate.step(.background), .alreadySavedThisExit)
        XCTAssertEqual(gate.step(.inactive), .alreadySavedThisExit, "al ritorno non si salva")
        XCTAssertEqual(gate.step(.active), .backActive)
        // La seconda uscita salva di nuovo.
        XCTAssertEqual(gate.step(.inactive), .save)
        XCTAssertEqual(gate.step(.active), .backActive)
        // Una scena che va in .background senza .inactive salva lo stesso, una volta.
        XCTAssertEqual(gate.step(.background), .save)
        XCTAssertEqual(gate.step(.active), .backActive)
    }

    func testScenaLaStessaFaseLettaDaDueVisteNonFaNiente() {
        var gate = EditorSceneExitGate()
        XCTAssertEqual(gate.step(.active), .sameAsBefore, "si parte da .active")
        XCTAssertEqual(gate.step(.inactive), .save)
        XCTAssertEqual(gate.step(.inactive), .sameAsBefore, "la seconda vista")
        XCTAssertEqual(gate.step(.background), .alreadySavedThisExit)
        XCTAssertEqual(gate.step(.background), .sameAsBefore, "la seconda vista")
        XCTAssertEqual(gate.step(.active), .backActive)
        XCTAssertEqual(gate.step(.active), .sameAsBefore, "la seconda vista")
        XCTAssertFalse(gate.savedThisExit)
    }

    // MARK: d) la riga di registro di ogni punto

    func testLaRigaDiOgniPunto() {
        let id = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
        let head = "[Q-STAGE][EDITOR] salvataggio punto:"
        XCTAssertEqual(EditorSavePoint.allCases.map(\.rawValue),
                       ["freccia", "save", "sezione-song", "sezione-done", "scena-inactive", "scena-background",
                        "altra-uscita-canzone", "altra-uscita-sezione"])
        XCTAssertEqual(EditorSaveLog.line(point: .freccia, songID: id, result: .nothingToSave),
                       head + "freccia canzone:11111111-2222-3333-4444-555555555555 esito:niente-da-salvare")
        XCTAssertEqual(EditorSaveLog.line(point: .save, songID: id, result: .gate(.salvato)),
                       head + "save canzone:11111111-2222-3333-4444-555555555555 esito:salvato")
        XCTAssertEqual(EditorSaveLog.line(point: .scenaInactive, songID: id, result: .gate(.rifiutato(.datiDiProva))),
                       head + "scena-inactive canzone:11111111-2222-3333-4444-555555555555 esito:rifiutato motivo:dati-di-prova")
        XCTAssertEqual(EditorSaveLog.line(point: .freccia, songID: id, result: .gate(.rifiutato(.canzoneAssente))),
                       head + "freccia canzone:11111111-2222-3333-4444-555555555555 esito:rifiutato motivo:canzone-assente")
        let failure = CatalogSaveFailure(file: "songs.json", error: "prova", temporaryLeft: nil, originalLocation: nil)
        XCTAssertEqual(EditorSaveLog.line(point: .sezioneDone, songID: id, result: .gate(.nonSalvato(failure))),
                       head + "sezione-done canzone:11111111-2222-3333-4444-555555555555 esito:non-salvato file:songs.json")
        XCTAssertEqual(EditorSaveLog.line(point: .scenaBackground, songID: id, result: .sceneAlreadySaved),
                       head + "scena-background canzone:11111111-2222-3333-4444-555555555555 esito:niente gia'-salvato-in-questa-uscita-dalla-scena")
        XCTAssertEqual(EditorSaveLog.line(point: .altraUscitaCanzone, songID: id, result: .songGoneStackTrimmed),
                       head + "altra-uscita-canzone canzone:11111111-2222-3333-4444-555555555555 esito:niente canzone-non-nella-libreria (pila di A448)")
    }

    // MARK: Il cancello di Models: la canzone sparita (2.6) e gli avvisi coi dati di prova (2.10)

    private struct Bench {
        let folder: CatalogTestFolder
        let memory: CatalogTestMemory
        let alerts: CatalogAlertQueue
        let store: CatalogPersistence
    }

    @MainActor
    private func bench(_ songs: [Song]) throws -> Bench {
        let folder = try CatalogTestFolder()
        try folder.write(.songs, CatalogTestData.bytes(songs: songs))
        try folder.write(.setlists, CatalogTestData.bytes(setlists: []))
        try folder.write(.backtracks, CatalogTestData.bytes(backtracks: []))
        let memory = CatalogTestMemory()
        let alerts = CatalogAlertQueue()
        let store = makeCatalogPersistence(folder: folder.data, memory: memory, alerts: alerts)
        return Bench(folder: folder, memory: memory, alerts: alerts, store: store)
    }

    /// Lo stesso cambio di `QBeatsStore.updateSong` (Store/QBeatsStore.swift, ricopiato: il negozio non e' nel banco).
    private func updateSong(_ song: Song) -> CatalogChange {
        CatalogChange(gesture: "updateSong", kind: .songsAndShows) { contents in
            guard let idx = contents.songs.firstIndex(where: { $0.id == song.id }) else {
                return .rejected(.canzoneAssente)
            }
            contents.songs[idx] = song
            return .applied
        }
    }

    private func deleteSong(_ id: UUID) -> CatalogChange {
        CatalogChange(gesture: "deleteSong", kind: .songsAndShows) { contents in
            contents.songs.removeAll { $0.id == id }
            return .applied
        }
    }

    @MainActor
    private func perform(_ b: Bench, _ change: CatalogChange) async -> CatalogGateResponse {
        await catalogTimed("store.perform", CatalogTestData.timedOut) { await b.store.perform(change) }
    }

    /// 2.6 — la regola dice «da salvare» e, prima del passo del cancello, la libreria toglie la canzone: il cancello
    /// rifiuta (canzone-assente, l'avviso R2), la canzone non si ricrea e su disco non torna.
    @MainActor
    func testCanzoneSparitaFraLaRegolaEIlCancello() async throws {
        let saved = song()
        let b = try bench([saved, CatalogTestData.song("Altra")])
        defer { b.folder.remove() }
        await catalogTimed("store.load", nil) { await b.store.load() }
        var draft = saved
        draft.name = "Alba modificata"
        XCTAssertEqual(EditorSaveRule.decide(draft: draft, library: b.memory.contents.songs), .toSave)
        let change = updateSong(draft)
        let store = b.store
        let save = Task { @MainActor in await store.perform(change) }
        let deleted = await perform(b, deleteSong(saved.id))
        XCTAssertEqual(deleted, .salvato)
        let response = await catalogValue(of: save, "store.perform updateSong") ?? CatalogTestData.timedOut
        // L'ordine dei due passi sul filo principale non e' fissato dal banco: o il salvataggio passa prima (e poi la
        // canzone si toglie), o arriva dopo e il cancello lo rifiuta. In tutti e due i casi la canzone non c'e' piu'.
        XCTAssertTrue(response == .rifiutato(.canzoneAssente) || response == .salvato, "\(response)")
        XCTAssertFalse(b.memory.contents.songs.contains { $0.id == saved.id }, "non si ricrea")
        XCTAssertEqual(b.folder.decodedSongs()?.map(\.name), ["Altra"])
        // E la stessa modifica salvata dopo (la freccia): rifiutata, R2.
        let late = await perform(b, updateSong(draft))
        XCTAssertEqual(late, .rifiutato(.canzoneAssente))
        XCTAssertEqual(CatalogAlertChoice.forGate(late, origin: .screen), .r2)
        XCTAssertFalse(b.memory.contents.songs.contains { $0.id == saved.id }, "non si ricrea")
        XCTAssertEqual(b.folder.decodedSongs()?.map(\.name), ["Altra"])
    }

    /// 2.10 — coi dati di prova: modifica di una canzone di prova, app in sfondo e ritorno, poi la freccia. Il 4.2 entra
    /// in fila all'uscita dalla scena; la freccia non ne aggiunge un secondo se il primo e' ancora in fila, e ne aggiunge
    /// uno se l'utente l'ha chiuso.
    @MainActor
    func testDatiDiProvaQuanti42() async throws {
        let b = try bench([song()])
        defer { b.folder.remove() }
        await catalogTimed("store.load", nil) { await b.store.load() }
        let test = song()
        await catalogTimed("store.loadTestData", ()) { await b.store.loadTestData(songs: [test], setlists: []) }
        func testDataAlerts() -> Int { b.alerts.items.filter { $0.kind == .testData }.count }
        XCTAssertEqual(testDataAlerts(), 0)
        var draft = test
        draft.name = "Prova modificata"
        var gate = EditorSceneExitGate()
        var gateCalls = 0
        for phase in [EditorScenePhase.inactive, .background, .inactive, .active] where gate.step(phase) == .save {
            XCTAssertEqual(EditorSaveRule.decide(draft: draft, library: b.memory.contents.songs), .toSave)
            gateCalls += 1
            let r = await perform(b, updateSong(draft))
            XCTAssertEqual(r, .rifiutato(.datiDiProva))
        }
        XCTAssertEqual(gateCalls, 1, "una volta sola per uscita dalla scena")
        XCTAssertEqual(testDataAlerts(), 1, "un 4.2 dopo l'uscita dalla scena")
        // La freccia: ancora da salvare (rifiutata, la libreria non e' cambiata), di nuovo rifiutata.
        XCTAssertEqual(EditorSaveRule.decide(draft: draft, library: b.memory.contents.songs), .toSave)
        let arrow = await perform(b, updateSong(draft))
        XCTAssertEqual(arrow, .rifiutato(.datiDiProva))
        XCTAssertEqual(testDataAlerts(), 1, "col primo 4.2 ancora in fila, nessun secondo")
        // Chiuso il primo con OK, la freccia ne mette un altro.
        if let first = b.alerts.items.first(where: { $0.kind == .testData }) { b.alerts.confirm(first.id) }
        XCTAssertEqual(testDataAlerts(), 0)
        let again = await perform(b, updateSong(draft))
        XCTAssertEqual(again, .rifiutato(.datiDiProva))
        XCTAssertEqual(testDataAlerts(), 1)
        // Una copia non toccata coi dati di prova: niente da salvare, nessun cancello, nessun 4.2 in piu'.
        XCTAssertEqual(EditorSaveRule.decide(draft: test, library: b.memory.contents.songs), .nothingToSave)
    }
}
