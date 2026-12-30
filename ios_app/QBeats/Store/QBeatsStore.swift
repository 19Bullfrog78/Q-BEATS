import Foundation
import os

private let logger = Logger(subsystem: "com.bullfrog.qbeats", category: "QBeatsStore")
private let iCloudContainerID = "iCloud.com.bullfrog.qbeats"

/// Chiave di ordinamento della lista Shows (S3). Stato di presentazione condiviso Q-Stage/Q-Live.
enum ShowsSortKey: Equatable {
    case name   // Name (A–Z)
    case date   // Concert date
}

@MainActor
final class QBeatsStore: ObservableObject {
    static let shared = QBeatsStore()

    @Published private(set) var songs: [Song] = []
    @Published private(set) var setlists: [Setlist] = []
    @Published private(set) var backtracks: [BacktrackFile] = []   // A5c-1: terzo catalogo

    // MARK: - Shows sort (S3, Q15/Q16) — stato di PRESENTAZIONE volatile, NON persistito
    // Vive QUI (singleton .shared) perché Q15 IMPONE che Q-Live (S4) erediti l'ORDINE in sola
    // lettura. ASSENTE da save()/load() → zero disco (Q16); si resetta al riavvio. Debito
    // architetturale lieve, DICHIARATO e ACCETTATO (BOX3 V92 §4). ⚠️ SOLO l'ordine è condiviso
    // (Q15): la SEARCH è LOCALE alle viste (Q-Live ha la sua «search no-sort», SCALETTA:130) →
    // NON sta qui, sta in @State di ShowsListView.
    // ⚠️ CORRETTO A443 (28/11/2026; mandato A443, par. 2.11; note del verificatore B2, NOTA 3). Qui sopra
    // «ASSENTE da save()/load()»: da A443 `save()` non c'e' piu'; l'ordine degli show resta fuori dal disco
    // (non e' in CatalogContents, Models/CatalogPersistence.swift), quindi la frase resta vera nel senso.
    @Published var showsSortKey: ShowsSortKey = .name
    @Published var showsSortAscending: Bool = true

    // MARK: - A443 · FASE 1, MANDATO 1 (28/11/2026) — le letture e i salvataggi
    // La memoria restano le tre @Published qui sopra. Il caricamento, il cancello unico delle modifiche e la fila dei
    // salvataggi stanno in Models/CatalogPersistence.swift (per il banco), che legge e scrive la memoria attraverso
    // l'accesso qui sotto, senza una copia sua. Un file che non si legge non si sovrascrive mai: col caricamento non
    // finito bene (scrittura niente) ogni modifica e' rifiutata e l'app lo dice (Models/CatalogAlert.swift); con
    // backtracks.json che non si legge (senza-basi) si salvano canzoni e scalette e backtracks.json non si tocca.
    // Le righe di registro le scrive il negozio (`writeLog`).

    /// La fila degli avvisi del catalogo: un oggetto a parte, cosi' la radice osserva solo lei.
    let alerts: CatalogAlertQueue

    /// A464 (mandato A464, par. 2.1, 6.2) — la libreria non e' caricata (la scrittura e' «niente» a caricamento finito):
    /// lo leggono gli schermi vuoti di Q-Stage e di Q-Live. Falso prima della fine del caricamento.
    @Published private(set) var isLibraryNotLoaded = false

    /// A475 (28/12/2026; mandato A475, par. 2.2) — la scrittura permessa, com'e' a caricamento finito; nil finche' il primo
    /// caricamento non e' finito. La legge il foglio dell'import, per `ImportSheetGate`.
    @Published private(set) var catalogWriteMode: CatalogWriteMode? = nil

    private lazy var persistence: CatalogPersistence = CatalogPersistence(
        folderProvider: { QBeatsStore.resolveBaseURL() },
        io: QBeatsStore.catalogIO,
        memory: CatalogMemoryAccess(
            read: { [unowned self] in
                CatalogContents(songs: self.songs, setlists: self.setlists, backtracks: self.backtracks)
            },
            write: { [unowned self] contents in
                self.songs = contents.songs
                self.setlists = contents.setlists
                self.backtracks = contents.backtracks
            }),
        alerts: alerts,
        log: { [unowned self] event in
            QBeatsStore.writeLog(event)
            self.logNotAdmitted(after: event)
        },
        stateChanged: { [unowned self] mode in
            let notLoaded = mode == .niente
            if self.isLibraryNotLoaded != notLoaded { self.isLibraryNotLoaded = notLoaded }
            if self.catalogWriteMode != mode { self.catalogWriteMode = mode }
        })

    /// A464 (mandato A464, par. 2.9) — l'accesso al disco del catalogo. Nelle build DEBUG porta i due guasti a comando del
    /// banco (Models/CatalogFaults.swift), ognuno valido una volta sola; nelle build senza DEBUG e' `.live`, e il codice
    /// del guasto non c'e'.
    private static var catalogIO: CatalogDiskIO {
        #if DEBUG
        let live = CatalogDiskIO.live
        var io = live
        io.readFile = { file in
            if file.lastPathComponent == CatalogFile.backtracks.rawValue,
               CatalogFaults.shared.takeBacktracksReadFault() {
                return .readFailed("guasto a comando: la lettura di backtracks.json fallisce")
            }
            return live.readFile(file)
        }
        io.writeTemporary = { data, temporary in
            if CatalogFaults.shared.takeSaveFault() {
                throw NSError(domain: "QBeats.guasto", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: "guasto a comando: il salvataggio fallisce"])
            }
            try live.writeTemporary(data, temporary)
        }
        return io
        #else
        return .live
        #endif
    }

    private init() {
        alerts = CatalogAlertQueue()
    }

    // MARK: - I dati di prova (A448, Fase 1, mandato 3)

    /// Lo stato «dati di prova»: lo leggono la striscia e le schermate.
    var testData: CatalogTestDataState {
        persistence.testData
    }

    /// «Back to my data», dalla striscia e dall'avviso 4.2: rimette in memoria i dati veri com'erano.
    func returnToRealData() {
        persistence.returnToRealData()
    }

    // MARK: - Load

    /// Il caricamento, una volta sola per processo: una seconda chiamata aspetta il primo. Non lancia: l'esito lo
    /// tiene il negozio.
    /// A462 SEGUITO-2 (14/12/2026): finito il caricamento parte la ripresa delle basi; chi chiama non la aspetta.
    func load() async {
        await persistence.load()
        startLaunchBaseRecovery()
    }

    // MARK: - La ripresa delle basi all'avvio (A462 SEGUITO-2, 14/12/2026; mandato A462 SEGUITO-2, par. 3)

    /// La ripresa dell'avvio, una volta sola per processo; nil finche' non e' partita.
    private var launchBaseRecovery: Task<Void, Never>?

    /// Una base messa da parte da un import che non ha finito va al suo posto, o si toglie (`BackupBaseFiles.recover`,
    /// Models/BackupBaseRule.swift). Solo se un import adesso non si rifiuterebbe (`importRefusal`): coi dati di prova in
    /// memoria, o se la scrittura non e' tutto, nessun file si tocca: ci pensa la ripresa dell'avvio dopo, o quella di un
    /// import. I nomi e la cartella si prendono sul filo principale; i file si toccano fuori.
    private func startLaunchBaseRecovery() {
        guard launchBaseRecovery == nil else { return }
        launchBaseRecovery = Task { @MainActor in
            if let reason = await self.importRefusal() {
                os_log("[Q-BEATS][BASI] ripresa saltata dove:%{public}@ motivo:%{public}@", log: .default, type: .default,
                       BackupBaseFiles.RecoveryPlace.launch.rawValue, reason.rawValue)
                return
            }
            guard let folder = self.backtracksFolderURL else {
                // Non succede: a caricamento finito la cartella c'e'.
                os_log("[Q-BEATS][BASI] ripresa saltata dove:%{public}@ motivo:cartella-non-scelta",
                       log: .default, type: .default, BackupBaseFiles.RecoveryPlace.launch.rawValue)
                return
            }
            let names = Set(self.songs.compactMap(\.backtrackFilename))
            await Task.detached(priority: .utility) {
                let report = BackupBaseFiles.recover(in: folder, songBaseNames: names)
                for line in BackupBaseFiles.recoveryLogLines(report, place: .launch) {
                    os_log("%{public}@", log: .default, type: .default, line)
                }
            }.value
        }
    }

    /// L'import aspetta qui, prima di mettere da parte le sue basi. Se la ripresa dell'avvio non e' ancora partita la fa
    /// partire: un import puo' riprendere dopo il caricamento prima di `load()`, e una ripresa partita dopo toglierebbe i
    /// temporanei dell'import in corso.
    func finishLaunchBaseRecovery() async {
        startLaunchBaseRecovery()
        await launchBaseRecovery?.value
    }

    /// Il caso .background del gestore di scenePhase (A443 seguito-2, 2.1): il negozio sa che l'app e' passata dallo
    /// sfondo.
    func sceneEnteredBackground() {
        persistence.sceneEnteredBackground()
    }

    /// Il caso .active del gestore di scenePhase. Conta solo un ritorno vero dallo sfondo, cioe' un .active dopo un
    /// .background (`CatalogPersistence.sceneBecameActive`): con la scrittura niente parte il nuovo tentativo; da A464
    /// (par. 2.5), con senza-basi, la rilettura del solo backtracks.json.
    /// ⚠️ CORRETTO A464 (TD-commenti-falsi-e-codice-morto-dopo-a443) — prima diceva «Il caso .active del gestore di
    /// scenePhase: con la scrittura niente, il nuovo tentativo.», senza la condizione del ritorno dallo sfondo.
    func sceneBecameActive() {
        persistence.sceneBecameActive()
    }

    /// Aspetta la fine del caricamento (e di un tentativo in corso).
    func waitUntilLoaded() async {
        await persistence.waitUntilReady()
    }

    /// La cartella delle basi, dalla cartella dei dati scelta una volta sola nel caricamento; nil prima della fine
    /// del caricamento.
    var backtracksFolderURL: URL? {
        persistence.backtracksFolderURL
    }

    // MARK: - Songs CRUD

    @discardableResult
    func addSong(_ song: Song) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "addSong", kind: .songsAndShows) { contents in
            contents.songs.append(song)
            return .applied
        })
    }

    @discardableResult
    func updateSong(_ song: Song) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "updateSong", kind: .songsAndShows) { contents in
            guard let idx = contents.songs.firstIndex(where: { $0.id == song.id }) else {
                return .rejected(.canzoneAssente)
            }
            contents.songs[idx] = song
            return .applied
        })
    }

    /// A456 (mandato A456, par. 2.1) — la canzone esce dal catalogo e da tutti gli show, in un solo passaggio dal cancello
    /// e con un solo salvataggio; gli show si ricalcolano qui dentro, sui dati di questo momento
    /// (`CatalogDeletion.removeSong`, Models). Una canzone che non c'e' piu': come prima, niente cambia e il cancello salva.
    @discardableResult
    func deleteSong(id: UUID) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "deleteSong", kind: .songsAndShows) { contents in
            CatalogDeletion.removeSong(id, from: &contents)
            return .applied
        })
    }

    @discardableResult
    func moveSongs(from source: IndexSet, to destination: Int) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "moveSongs", kind: .songsAndShows) { contents in
            contents.songs.move(fromOffsets: source, toOffset: destination)
            return .applied
        })
    }

    // MARK: - Setlists CRUD

    @discardableResult
    func addSetlist(_ setlist: Setlist) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "addSetlist", kind: .songsAndShows) { contents in
            contents.setlists.append(setlist)
            return .applied
        })
    }

    @discardableResult
    func updateSetlist(_ setlist: Setlist) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "updateSetlist", kind: .songsAndShows) { contents in
            guard let idx = contents.setlists.firstIndex(where: { $0.id == setlist.id }) else {
                return .rejected(.scalettaAssente)
            }
            contents.setlists[idx] = setlist
            return .applied
        })
    }

    /// A456 (par. 2.2) — lo show esce, le canzoni non si toccano (`CatalogDeletion.removeShow`, Models).
    @discardableResult
    func deleteSetlist(id: UUID) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "deleteSetlist", kind: .songsAndShows) { contents in
            CatalogDeletion.removeShow(id, from: &contents)
            return .applied
        })
    }

    @discardableResult
    func moveSetlists(from source: IndexSet, to destination: Int) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "moveSetlists", kind: .songsAndShows) { contents in
            contents.setlists.move(fromOffsets: source, toOffset: destination)
            return .applied
        })
    }

    // MARK: - A456 · Eliminare una canzone o uno show (mandato A456, par. 2.1-2.4, 2.10; seguito 1, 1.1)
    //
    // Lo slide o il segno rosso chiedono qui; qui si decide la scheda: il rifiuto che si sa prima (4.2, R1, A3, in
    // quest'ordine, `CatalogDeletion.refusalBeforeConfirmation`) al posto della conferma, oppure la conferma, nella fila
    // degli avvisi di oggi. «Delete» e «Cancel» arrivano dal presentatore (UI/Components/AlertCardWindow.swift). Ogni gesto
    // scrive una riga «[Q-STAGE][ELIMINA]». Tutto sul filo principale (la classe e' @MainActor); niente qui gira nel filo
    // dell'audio.

    /// Lo slide o il segno rosso su una canzone. `road`: «slide» o «segno-reorder».
    func askDeleteSong(_ id: UUID, road: String) async {
        let gate = await persistence.deletionRefusal(gesture: "deleteSong")
        let target = CatalogDeletionPrompt.Target.song(id)
        guard askRefusal(gate: gate, target: target, what: "canzone", id: id, road: road) else { return }
        guard let song = songs.first(where: { $0.id == id }) else {
            os_log("[Q-STAGE][ELIMINA] conferma non aperta bersaglio:canzone id:%{public}@ motivo:canzone-assente strada:%{public}@",
                   log: .default, type: .default, id.uuidString, road)
            return
        }
        // L'ordine dei nomi: la lista di Shows senza ricerca (`sortedSetlists`).
        let prompt = CatalogDeletion.songPrompt(song: song, orderedShows: sortedSetlists)
        alerts.enqueueDeletion(prompt)
        os_log("[Q-STAGE][ELIMINA] conferma aperta bersaglio:canzone id:%{public}@ show-nominati:%d strada:%{public}@",
               log: .default, type: .default, id.uuidString,
               CatalogDeletion.showsContaining(songID: id, in: setlists).count, road)
    }

    /// Lo slide su una scheda di Shows.
    func askDeleteShow(_ id: UUID, road: String) async {
        let gate = await persistence.deletionRefusal(gesture: "deleteSetlist")
        let target = CatalogDeletionPrompt.Target.show(id)
        guard askRefusal(gate: gate, target: target, what: "show", id: id, road: road) else { return }
        guard let show = setlists.first(where: { $0.id == id }) else {
            os_log("[Q-STAGE][ELIMINA] conferma non aperta bersaglio:show id:%{public}@ motivo:show-assente strada:%{public}@",
                   log: .default, type: .default, id.uuidString, road)
            return
        }
        alerts.enqueueDeletion(CatalogDeletion.showPrompt(show: show))
        os_log("[Q-STAGE][ELIMINA] conferma aperta bersaglio:show id:%{public}@ canzoni-nello-show:%d strada:%{public}@",
               log: .default, type: .default, id.uuidString, show.songIDs.count, road)
    }

    /// Il rifiuto che si sa prima della conferma: se c'e', la scheda del rifiuto va in fila e la conferma no (falso).
    /// Lo show aperto si legge da un posto solo, `CatalogDeletion.inQStageNoShowIsOpen` (seguito 1, 1.1).
    private func askRefusal(gate: CatalogRejection?, target: CatalogDeletionPrompt.Target, what: String, id: UUID,
                            road: String) -> Bool {
        let blocked = CatalogDeletion.blockedByOpenShow(target, openShowID: CatalogDeletion.inQStageNoShowIsOpen,
                                                        shows: setlists)
        guard let kind = CatalogDeletion.refusalBeforeConfirmation(gate: gate, blockedByOpenShow: blocked) else {
            return true
        }
        alerts.enqueue(kind)
        os_log("[Q-STAGE][ELIMINA] rifiuto prima della conferma bersaglio:%{public}@ id:%{public}@ motivo:%{public}@ strada:%{public}@",
               log: .default, type: .default, what, id.uuidString, kind.rawValue, road)
        return false
    }

    /// «Delete» nella conferma: la cancellazione dal cancello, e il suo esito nel registro.
    func confirmDeletion(_ target: CatalogDeletionPrompt.Target) async {
        let response: CatalogGateResponse
        switch target {
        case .song(let id):
            os_log("[Q-STAGE][ELIMINA] Delete bersaglio:canzone id:%{public}@", log: .default, type: .default, id.uuidString)
            response = await deleteSong(id: id)
        case .show(let id):
            os_log("[Q-STAGE][ELIMINA] Delete bersaglio:show id:%{public}@", log: .default, type: .default, id.uuidString)
            response = await deleteSetlist(id: id)
        }
        let outcome: String
        switch response {
        case .salvato: outcome = "salvato"
        case .nonSalvato: outcome = "non-salvato"
        case .rifiutato(let reason): outcome = "rifiutato-" + reason.rawValue
        }
        os_log("[Q-STAGE][ELIMINA] esito del cancello:%{public}@ canzoni:%d show:%d",
               log: .default, type: .default, outcome, songs.count, setlists.count)
    }

    /// «Cancel» nella conferma: niente cambia.
    func cancelDeletion(_ target: CatalogDeletionPrompt.Target) {
        switch target {
        case .song(let id):
            os_log("[Q-STAGE][ELIMINA] Cancel bersaglio:canzone id:%{public}@", log: .default, type: .default, id.uuidString)
        case .show(let id):
            os_log("[Q-STAGE][ELIMINA] Cancel bersaglio:show id:%{public}@", log: .default, type: .default, id.uuidString)
        }
    }

    // MARK: - Backtracks CRUD (A5c-1)

    // Path di SCRITTURA del futuro analyzer: upsert secco per filename.
    // ⚠️ Il restore (A5c-2) non upserta MAI l'entry in arrivo as-is: passa
    // dal merge NON-distruttivo (BacktrackFile.merged) e upserta solo il
    // VINCITORE, quando differisce dall'esistente — così un entry in arrivo
    // non può clobberare un'analisi locale più nuova, per costruzione.
    // A443: il restore lo fa nel passo unico dell'import (`importCatalog`, CatalogPersistence.performImport).
    @discardableResult
    func upsertBacktrack(_ backtrack: BacktrackFile) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "upsertBacktrack", kind: .backtracks) { contents in
            if let idx = contents.backtracks.firstIndex(where: { $0.filename == backtrack.filename }) {
                contents.backtracks[idx] = backtrack
            } else {
                contents.backtracks.append(backtrack)
            }
            return .applied
        })
    }

    @discardableResult
    func deleteBacktrack(filename: String) async -> CatalogGateResponse {
        await persistence.perform(CatalogChange(gesture: "deleteBacktrack", kind: .backtracks) { contents in
            contents.backtracks.removeAll { $0.filename == filename }
            return .applied
        })
    }

    // ⚠️ CORRETTO A464 (TD-commenti-falsi-e-codice-morto-dopo-a443) — qui c'era
    // «func backtrack(for filename: String) -> BacktrackFile?», senza chiamanti: tolta.

    // MARK: - Import / export (A443, par. 2.7)

    /// L'import, prima di toccare qualunque cosa: aspetta il caricamento; il rifiuto con i dati di prova in memoria o se
    /// la scrittura non e' tutto.
    func importRefusal() async -> CatalogRejection? {
        await persistence.importRefusal()
    }

    /// Il passo unico dell'import: canzoni, scalette e basi vincitrici in un passo solo, con un salvataggio solo.
    func importCatalog(_ request: CatalogImportRequest) async -> CatalogImportOutcome {
        await persistence.performImport(request)
    }

    /// L'export: aspetta il caricamento; con i dati di prova in memoria o con la scrittura niente si rifiuta.
    func exportPermission() async -> CatalogExportPermission {
        await persistence.exportPermission()
    }

    /// La riga del registro di un export fatto con senza-basi.
    func noteExportWithoutAnalysis(songs: Int, setlists: Int) {
        os_log("[Q-BEATS][STORE] export senza analisi canzoni:%d scalette:%d",
               log: .default, type: .default, songs, setlists)
    }

    // MARK: - Resolution

    // A445 (29/11/2026; mandato A445, par. 2.3) — NON SUONA: LO DECIDE IL NEGOZIO, IN UN POSTO SOLO. `resolve` tiene firma e
    // significato: `songs` = le canzoni che suonano, da A445 solo quelle ammesse (`SectionAdmissibility`); `missingIDs` =
    // gli id che non portano a nessuna canzone, come prima. Una canzone presente ma non ammessa non sta in nessuna delle due:
    // il runner (SetlistRunner, init), i minuti (`estimatedDuration`), il tasto START e la lista degli show di Q-Live la
    // trattano come una mancante senza cambiare. La regola pura sta in Models/ShowResolution.swift (per il banco).
    // Nessuna riga di registro nuova qui: `resolve` gira a ogni disegno della schermata (par. 2.9).
    func resolve(_ setlist: Setlist) -> (songs: [Song], missingIDs: [UUID]) {
        let resolved = ShowResolution.resolve(songIDs: setlist.songIDs, catalog: songs)
        for id in resolved.missingIDs {
            logger.warning("resolve — songID \(id.uuidString) not found in catalog")
        }
        return resolved
    }

    func estimatedDuration(for setlist: Setlist) -> Double {
        resolve(setlist).songs.reduce(0.0) { $0 + $1.estimatedDurationSeconds }
    }

    /// A445 (par. 2.3, 2.6) — le righe del dettaglio dello show di Q-Live, in ordine: ogni posto con una canzone presente,
    /// ammessa o no; gli id mancanti si saltano come prima.
    func detailRows(for setlist: Setlist) -> [ShowDetailRow] {
        ShowResolution.detailRows(songIDs: setlist.songIDs, catalog: songs)
    }

    /// A445 (par. 2.6, domanda 142) — le canzoni di uno show che non suonano: le mancanti piu' le presenti non ammesse.
    func unavailableCount(for setlist: Setlist) -> Int {
        ShowResolution.unavailableCount(songIDs: setlist.songIDs, catalog: songs)
    }

    /// A445 (par. 2.2, 2.9) — dopo ogni caricamento e ogni nuovo tentativo finiti con canzoni in memoria, una riga col
    /// numero delle canzoni non ammesse (0 compreso). Nessun avviso: la canzone si vede non disponibile dove compare.
    private func logNotAdmitted(after event: CatalogLogEvent) {
        guard case .loaded(let report) = event, report.songCount > 0 else { return }
        os_log("[Q-BEATS][STORE] canzoni non ammesse:%d",
               log: .default, type: .default, SectionAdmissibility.notAdmittedCount(songs))
    }

    // MARK: - Shows sort (applicazione ordine)

    /// Setlist ordinate secondo lo stato sort corrente. La leggono sia Q-Stage (S3) sia Q-Live
    /// (S4, sola lettura — Q15). Ordinamento su copia: zero mutazione di `setlists`, zero disco.
    var sortedSetlists: [Setlist] {
        sortedSetlists(setlists)
    }

    /// Applica l'ordine corrente a un sottoinsieme arbitrario (es. la lista già filtrata dalla
    /// search LOCALE della vista). Ordinamento stabile; nome case-insensitive.
    func sortedSetlists(_ input: [Setlist]) -> [Setlist] {
        let ascending: [Setlist]
        switch showsSortKey {
        case .name:
            ascending = input.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .date:
            ascending = input.sorted { $0.date < $1.date }
        }
        return showsSortAscending ? ascending : ascending.reversed()
    }

    // MARK: - Test data injection (DEBUG only)

    #if DEBUG
    /// Inietta dati di test direttamente in RAM, bypassa coordinated read/write.
    /// Usato da DebugView per popolare lo store senza dipendere da iCloud
    /// container o file su disco. Nessuna persistenza — i dati spariscono al
    /// kill dell'app. Pensato per validazione L1.b su device.
    /// A448 (03/12/2026, par. 2.2): passa dal negozio. Aspetta il caricamento e i salvataggi in fila, mette da parte i
    /// dati veri e mette in memoria quelli di prova; finche' ci sono, niente si salva (`CatalogPersistence.loadTestData`).
    /// Le @Published le scrive l'accesso alla memoria, come per ogni altra modifica; la riga di registro e' sua.
    func injectTestData(songs: [Song], setlists: [Setlist]) async {
        await persistence.loadTestData(songs: songs, setlists: setlists)
    }
    #endif

    #if DEBUG
    // MARK: - Lo strumento di prova dei file del catalogo (A443 SEGUITO-1, solo DEBUG), tutto in sola lettura

    /// La cartella dei dati scelta al caricamento (nil prima della fine del caricamento).
    var debugCatalogFolderURL: URL? {
        persistence.baseURL
    }

    /// La scrittura permessa: «tutto», «senza-basi» o «niente».
    var debugWriteModeRawValue: String {
        persistence.writeMode.rawValue
    }

    /// Aspetta la fine dei salvataggi gia' in fila.
    func debugWaitForPendingSaves() async {
        await persistence.waitForPendingSaves()
    }
    #endif

    // MARK: - Il registro (A443, par. 2.9)

    private static func writeLog(_ event: CatalogLogEvent) {
        switch event {
        case .loaded(let report):
            os_log("[Q-BEATS][STORE] caricamento songs:%{public}@ setlists:%{public}@ backtracks:%{public}@ scrittura:%{public}@ canzoni:%d scalette:%d basi:%d",
                   log: .default, type: .default,
                   report.songs.logLabel, report.setlists.logLabel, report.backtracks.logLabel,
                   report.mode.rawValue, report.songCount, report.setlistCount, report.backtrackCount)
            for line in report.readErrors {
                os_log("[Q-BEATS][STORE] errore di lettura file:%{public}@ errore:%{public}@",
                       log: .default, type: .error, line.file.rawValue, line.error)
            }
        case .rejected(let gesture, let reason):
            os_log("[Q-BEATS][STORE] modifica rifiutata gesto:%{public}@ motivo:%{public}@",
                   log: .default, type: .default, gesture, reason.rawValue)
        case .saveFailed(let failure):
            os_log("[Q-BEATS][STORE] salvataggio fallito file:%{public}@ errore:%{public}@ originale:%{public}@ temporaneo:%{public}@",
                   log: .default, type: .error,
                   failure.file, failure.error, failure.originalLocation ?? "-", failure.temporaryLeft ?? "-")
        case .writeFailed(let failure, let writeDuration):
            // A454 (par. 2.4) — il salvataggio fallito dentro `writeAll`: la riga di prima, con la durata della scrittura.
            os_log("[Q-BEATS][STORE] salvataggio fallito file:%{public}@ errore:%{public}@ originale:%{public}@ temporaneo:%{public}@ durata-ms:%{public}@",
                   log: .default, type: .error,
                   failure.file, failure.error, failure.originalLocation ?? "-", failure.temporaryLeft ?? "-",
                   CatalogWriteTiming.millisecondsText(writeDuration))
        case .saved(let files, let songs, let setlists, let backtracks, let writeDuration):
            // A454 (par. 2.4) — con la durata della scrittura, da `writeAll` (`CatalogWriteTiming`).
            os_log("[Q-BEATS][STORE] salvataggio ok file:%d canzoni:%d scalette:%d basi:%d durata-ms:%{public}@",
                   log: .default, type: .default, files, songs, setlists, backtracks,
                   CatalogWriteTiming.millisecondsText(writeDuration))
        case .testDataLoaded(let songs, let setlists):
            os_log("[Q-BEATS][STORE] dati di prova in memoria canzoni:%d scalette:%d",
                   log: .default, type: .default, songs, setlists)
        case .realDataBack(let songs, let setlists, let backtracks):
            os_log("[Q-BEATS][STORE] ritorno ai dati veri canzoni:%d scalette:%d basi:%d",
                   log: .default, type: .default, songs, setlists, backtracks)
        case .note(let line):
            // A464 (par. 2.2, 2.3, 2.5, 2.6, 2.1): le messe da parte, i temporanei, la rilettura, le strade.
            os_log("[Q-BEATS][STORE] %{public}@", log: .default, type: .default, line)
        }
    }

    // MARK: - A464 · Le due strade di L1 (mandato A464, par. 2.1, 2.4)

    /// Coi dati di prova in memoria una strada e' rifiutata come una modifica (4.2), prima di toccare qualunque file.
    private func refuseRoadForTestData(_ road: String) -> Bool {
        guard testData.isLoaded else { return false }
        os_log("[Q-BEATS][STRADE] strada rifiutata da:%{public}@ motivo:dati-di-prova", log: .default, type: .default, road)
        alerts.receive(.rifiutato(.datiDiProva), origin: .screen)
        return true
    }

    /// «Restore from backup» (L1, lo schermo vuoto di Songs o di Shows): il selettore dei file di iOS, solo `.qbeats`
    /// (`.fileImporter` in UI/AppRootView.swift).
    func openRestorePicker(from road: String) {
        guard !refuseRoadForTestData(road) else { return }
        os_log("[Q-BEATS][STRADE] selettore aperto da:%{public}@", log: .default, type: .default, road)
        LibraryRestoreSession.shared.isPickerOpen = true
    }

    /// Il file scelto: si apre con `startAccessingSecurityScopedResource` e si chiude con
    /// `stopAccessingSecurityScopedResource` come il Debug (A460, M5), e si legge con la lettura di oggi (`parse`). Se non
    /// si legge o non e' un backup: 6.3. Se si legge: la conferma.
    func restorePicked(_ result: Result<URL, Error>) async {
        switch result {
        case .failure(let error):
            os_log("[Q-BEATS][STRADE] selettore non riuscito errore:%{public}@", log: .default, type: .error,
                   String(describing: error))
        case .success(let url):
            let didAccess = url.startAccessingSecurityScopedResource()
            defer { if didAccess { url.stopAccessingSecurityScopedResource() } }
            do {
                let manifest = try await QBeatsBackupManager.parse(url)
                askRestore(manifest: manifest, origin: .picker)
            } catch {
                os_log("[Q-BEATS][STRADE] ripristino: il file non si legge errore:%{public}@", log: .default, type: .error,
                       String(describing: error))
                alerts.showImmediately(.fileUnreadable)
            }
        }
    }

    /// La conferma «Restore this backup?», col backup gia' letto (dal selettore o dal foglio dell'import, tasto sotto I1).
    func askRestore(manifest: BackupManifest, origin: LibraryRestoreSession.Origin) {
        let session = LibraryRestoreSession.shared
        if refuseRoadForTestData(origin.rawValue) {
            if origin == .picker { QBeatsBackupManager.removeExtracted(manifest, where: "ripristino-rifiutato") }
            return
        }
        if let old = session.pending, old.origin == .picker, old.manifest.extractedDir != manifest.extractedDir {
            QBeatsBackupManager.removeExtracted(old.manifest, where: "ripristino-sostituito")
        }
        let id = UUID()
        session.pending = LibraryRestoreSession.Pending(id: id, manifest: manifest, origin: origin)
        os_log("[Q-BEATS][STRADE] conferma del ripristino da:%{public}@ canzoni:%d show:%d", log: .default,
               type: .default, origin.rawValue, manifest.songs.count, manifest.setlists.count)
        // A474 (28/12/2026; mandato A474, par. 2.4) — la conferma dice anche quale backup: il nome,
        // se c'e', e il giorno e l'ora.
        alerts.showRestoreConfirm(LibraryRestorePrompt(id: id, manifest: manifest, phoneTimeZone: .current))
    }

    /// «Cancel» nella conferma: niente cambia; la cartella estratta dal selettore si toglie (quella del foglio la toglie
    /// la chiusura del foglio).
    func cancelRestore(_ promptID: UUID) {
        let session = LibraryRestoreSession.shared
        guard let pending = session.pending, pending.id == promptID else { return }
        session.pending = nil
        os_log("[Q-BEATS][STRADE] ripristino annullato da:%{public}@", log: .default, type: .default,
               pending.origin.rawValue)
        if pending.origin == .picker { QBeatsBackupManager.removeExtracted(pending.manifest, where: "ripristino-annullato") }
    }

    /// «Restore»: la messa da parte e la libreria vuota (`CatalogPersistence.beginRestore`), poi TUTTE le canzoni e TUTTI
    /// gli show del backup col passo dell'import di oggi (stessi controlli: l'ammissibile, lo show accorciato, la regola
    /// delle basi di A462), con le basi audio e senza le impostazioni; il risultato col titolo «Library restored».
    func restoreLibrary(_ promptID: UUID) async {
        let session = LibraryRestoreSession.shared
        guard let pending = session.pending, pending.id == promptID else { return }
        session.pending = nil
        session.begin(pending.manifest)
        let start = await persistence.beginRestore()
        switch start {
        case .refused:
            break   // 4.2 e' gia' in fila (CatalogPersistence.beginRestore)
        case .notNeeded, .asideFailed:
            alerts.showImmediately(.restoreFailed)
        case .ready:
            do {
                let result = try await QBeatsBackupManager.importSelected(
                    manifest: pending.manifest,
                    importSettings: false,
                    songIDs: Set(pending.manifest.songs.map(\.song.id)),
                    setlistIDs: Set(pending.manifest.setlists.map(\.setlist.id)),
                    // A472 (22/12/2026; mandato A472, par. 2.1): la libreria e' vuota, non c'e' niente da sostituire.
                    replaceSongIDs: [],
                    replaceSetlistIDs: [],
                    includeAudio: true,
                    store: self)
                os_log("[Q-BEATS][STRADE] ripristino fatto canzoni:%d show:%d basi:%d non-salvato:%d", log: .default,
                       type: .default, result.songsImported, result.setlistsImported, result.audioFilesImported,
                       result.notSavedToDevice ? 1 : 0)
                persistence.forgetRestoreUndo()
                session.finish(pending.manifest, result: result)
                if pending.origin == .picker {
                    session.sheetManifest = pending.manifest
                    ImportSheetPresence.shared.isOpen = true
                }
            } catch {
                // Non succede: a messa da parte fatta la scrittura e' «tutto» e i dati di prova non entrano. Se succede, il
                // registro e l'avviso del rifiuto di oggi.
                // ⚠️ CORRETTO A464 seguito 2 (16/12/2026; seguito 2, 2.3; N1 della verifica del seguito 1; risposta al
                // fermo, 1.1): «l'avviso del rifiuto di oggi» non c'era, e la libreria restava vuota senza che lo schermo
                // lo dicesse. Puo' succedere coi dati di prova caricati in mezzo (QBeatsBackupManager.importSelected, i
                // due punti del rifiuto) e, nelle build DEBUG, col guasto a comando. Ora: la riga del rifiuto; il ritorno
                // della libreria com'era (`CatalogPersistence.undoRestore`, con la sua riga); «Couldn't restore» ·
                // «Nothing changed. Try again.». Se il ritorno non e' completo vale il limite N2: niente si toglie,
                // quello che resta e' in MessiDaParte, il registro lo dice.
                os_log("[Q-BEATS][STRADE] ripristino: import rifiutato errore:%{public}@", log: .default, type: .error,
                       error.localizedDescription)
                _ = await persistence.undoRestore()
                alerts.showImmediately(.restoreFailed)
            }
        }
        session.end()
        if pending.origin == .picker { QBeatsBackupManager.removeExtracted(pending.manifest, where: "ripristino") }
    }

    /// «Start new library» in L1 o nello schermo vuoto di Q-Stage: la conferma «Start a new library?».
    func askNewLibrary(from road: String) {
        guard !refuseRoadForTestData(road) else { return }
        os_log("[Q-BEATS][STRADE] conferma della libreria nuova da:%{public}@", log: .default, type: .default, road)
        alerts.showImmediately(.newLibraryConfirm)
    }

    /// Il tasto «Start new library» della conferma: riuscita «New library ready», non riuscita «Couldn't start a new
    /// library».
    func startNewLibrary() async {
        switch await persistence.startNewLibrary() {
        case .done:
            alerts.showImmediately(.newLibraryReady)
        case .refused:
            break   // 4.2 e' gia' in fila
        case .notNeeded, .failed:
            alerts.showImmediately(.newLibraryFailed)
        }
    }

    // MARK: - Private

    nonisolated private static func resolveBaseURL() -> URL {
        if let container = FileManager.default.url(forUbiquityContainerIdentifier: iCloudContainerID) {
            return container.appendingPathComponent("Documents", isDirectory: true)
        }
        logger.warning("iCloud container unavailable — using local Documents")
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

// MARK: - A464 · Il ripristino in corso (mandato A464, par. 2.1 a, 2.4)

/// Il backup letto in attesa della conferma, il ripristino in corso e il suo risultato; il selettore dei file aperto.
/// Lo leggono AppRootView (il selettore), QBeatsApp (il foglio del risultato per la strada dal selettore) e ImportView
/// (il titolo «Library restored», il foglio che non si chiude durante il ripristino). Sul filo principale.
@MainActor
final class LibraryRestoreSession: ObservableObject {
    static let shared = LibraryRestoreSession()

    enum Origin: String {
        case picker = "selettore"
        case importSheet = "foglio-dell-import"
    }

    struct Pending {
        let id: UUID
        let manifest: BackupManifest
        let origin: Origin
    }

    /// Il selettore dei file di iOS, aperto da L1 o dagli schermi vuoti di Q-Stage.
    @Published var isPickerOpen = false
    /// La cartella estratta del backup che si sta rimettendo; nil se nessun ripristino e' in corso.
    @Published private(set) var runningDir: URL?
    /// La cartella estratta del backup rimesso e il suo risultato.
    @Published private(set) var restoredDir: URL?
    @Published private(set) var restoredResult: ImportResult?
    /// Il backup del foglio del risultato quando la strada e' partita dal selettore (il foglio della radice).
    @Published var sheetManifest: BackupManifest?

    var pending: Pending?

    private init() {}

    func begin(_ manifest: BackupManifest) {
        runningDir = manifest.extractedDir
    }

    func finish(_ manifest: BackupManifest, result: ImportResult) {
        restoredDir = manifest.extractedDir
        restoredResult = result
    }

    func end() {
        runningDir = nil
    }

    /// Il risultato del ripristino di questo backup, se c'e'.
    func result(for manifest: BackupManifest) -> ImportResult? {
        guard let dir = manifest.extractedDir, dir == restoredDir else { return nil }
        return restoredResult
    }

    func isRestoring(_ manifest: BackupManifest) -> Bool {
        guard let dir = manifest.extractedDir else { return false }
        return dir == runningDir
    }

    /// Il foglio di questo backup si e' chiuso: il suo risultato e il foglio della radice non servono piu'.
    func sheetClosed(_ manifest: BackupManifest) {
        if let dir = manifest.extractedDir, dir == restoredDir {
            restoredDir = nil
            restoredResult = nil
        }
        if sheetManifest?.extractedDir == manifest.extractedDir {
            sheetManifest = nil
        }
    }
}
