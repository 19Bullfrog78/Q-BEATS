import SwiftUI
import os

@main
struct QBeatsApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var audioEngine = AudioEngine.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var pendingImportManifest: BackupManifest? = nil
    // A429 · SEGUITO 1 (par. 2.3) — era «@State private var showImportView = false»: lo stato «foglio dell'import aperto»
    // vive in `ImportSheetPresence.shared`, cosi' la porta del pedale lo legge vivo. Gli stessi scrittori negli stessi
    // momenti: l'apertura da `onOpenURL` qui sotto e la chiusura del foglio, attraverso il binding del foglio.
    @StateObject private var importSheet = ImportSheetPresence.shared
    /// A464 (mandato A464, par. 2.1 a) — il risultato del ripristino partito dal selettore va nel foglio dell'import.
    @ObservedObject private var restoreSession = LibraryRestoreSession.shared

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(audioEngine)
                .task {
                    // A462 (13/12/2026; mandato A462, par. 2.4) — le righe di registro delle impostazioni e della mappa
                    // del pedale che all'avvio non si leggevano (messe da parte, voci saltate): le tiene pronte
                    // `StartupResetNotice` (Models, senza `os`), qui si scrivono. A questo punto il motore e' gia' nato
                    // (`audioEngine`, qui sopra), e con lui le due letture.
                    for line in StartupResetNotice.shared.takeLogLines() {
                        os_log("[Q-BEATS][AVVIO] %{public}@", log: .default, type: .default, line)
                    }
                    // A462 (par. 2.7, N3) — l'elenco dei file rimasti in Documents/Inbox, preso adesso; si tolgono piu'
                    // tardi (il secondo `.task`, sotto). Sul filo principale.
                    await MainActor.run {
                        ExternalFileIntake.shared.snapshotInboxAtLaunch()
                    }
                    // A443 (28/11/2026, par. 2.4) — il caricamento non lancia piu': l'esito lo tiene il negozio, che
                    // con un file che non si legge non salva e lo dice (L1/L2); la riga di registro e' la sua.
                    await QBeatsStore.shared.load()
                }
                .task {
                    // A462 (mandato A462, par. 2.7, N3) — all'avvio si tolgono i file rimasti in Documents/Inbox. Non
                    // subito: se l'app e' stata aperta proprio toccando un file, quel file e' gia' in Inbox e sta per
                    // arrivare a `onOpenURL`; toglierlo prima lo farebbe sembrare rovinato. Si aspetta, e si tolgono
                    // solo i file che erano li' all'avvio e che nel frattempo non sono arrivati all'app
                    // (`InboxRule.launchSweepTargets`). Quanto dopo l'avvio iOS consegni il file: non misurato; l'attesa
                    // e' larga apposta.
                    try? await Task.sleep(nanoseconds: ExternalFileIntake.launchSweepDelayNanoseconds)
                    await MainActor.run {
                        ExternalFileIntake.shared.sweepInboxLeftovers()
                    }
                }
                // A464 (mandato A464, par. 2.1 a e 2.4) — nello stesso foglio, il risultato di un ripristino partito dal
                // selettore («Library restored»), prima del backup aperto da fuori. La cartella estratta di un backup vive
                // quanto il foglio: la toglie la chiusura del foglio, in ogni modo (ImportView).
                .sheet(isPresented: $importSheet.isOpen) {
                    if let manifest = restoreSession.sheetManifest ?? pendingImportManifest {
                        ImportView(manifest: manifest, store: QBeatsStore.shared)
                    }
                }
                // A462 (13/12/2026; mandato A462, par. 2.6, 2.7 e 2.9; Models/ExternalFileDecision.swift) — IL FILE DA
                // FUORI. Prima il foglio dell'import si apriva sopra qualunque schermo, e un file che non si apriva lo
                // diceva solo il registro. Ora, prima di leggere il file, tre controlli in quest'ordine (D5): (1) uno show
                // aperto in Q-Live → B1; (2) il foglio dell'import gia' aperto, o un altro file che si sta leggendo → B2;
                // (3) solo nelle build DEBUG, la pagina del Debug aperta → il file non si apre e la riga compare nel
                // Debug. Poi la lettura: se non va → 6.3. B1, B2 e 6.3 vanno a schermo subito, sopra il player, sopra il
                // foglio e sopra Q-Live (`CatalogAlertQueue.showImmediately`); il foglio aperto sotto B2 non cambia (il
                // manifesto non si tocca). Niente qui ferma il click.
                // ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.7) — i controlli sono quattro: fra (1) e (2) c'e'
                // l'editor di una canzone aperto → «Finish editing the song first.», a schermo subito come B1.
                .onOpenURL { url in
                    guard url.pathExtension.lowercased() == "qbeats" else {
                        os_log("[QBeatsApp] onOpenURL: ignorato, non finisce in .qbeats: %{public}@",
                               log: .default, type: .default, url.lastPathComponent)
                        return
                    }
                    os_log("[QBeatsApp] onOpenURL: %{public}@", log: .default, type: .default,
                           url.lastPathComponent)
                    Task { @MainActor in
                        await openExternalFile(url)
                    }
                }
        }
        .onChange(of: scenePhase) { newPhase in
            os_log("[Q-BEATS][LIFECYCLE] scenePhase changed: → %{public}@",
                   log: .default, type: .default,
                   String(describing: newPhase))
            // Bug 4 fix: pattern Ableton bidirezionale (vedi LinkHutApp.swift
            // in examples/LinkHut/ del repo Ableton/LinkKit) adattato alla
            // preferenza utente Q-BEATS.
            //
            // LinkHut chiama SetActive(true) unconditional al .active perché
            // Link è sempre attivo quando l'app è aperta — non c'è preferenza
            // utente. Q-BEATS invece accende Link solo con la levetta del pannello
            // E un ruolo Director o Follower (A411 · SOLO-INERTE, regola
            // `LinkActivationDecision` nel motore): riaccendere unconditional al
            // primo .active lo metterebbe in rete contro la levetta o in Solo.
            //
            // Flag linkSuspendedByBackground traccia SOLO le sospensioni
            // autorizzate da noi al .background. La politica è quella di prima; da
            // A411 non accende e non spegne Link da sé: dà alla regola l'ingresso
            // «sospeso dallo sfondo» (`setLinkBackgroundSuspended`), e la regola decide.
            // Casi:
            // - Link fuori rete (levetta spenta, o Solo) → flag mai settato →
            //   .active non tocca niente
            // - Link in rete (Director o Follower) + audio fermo → sospeso al bg,
            //   ripresa al fg (flag traccia il restore)
            // - Link in rete + audio in corso → non tocchiamo (performance
            //   in background deve continuare)
            // - User cambia Link OFF→ON manualmente in foreground → flag
            //   resta false, prossimo ciclo bg/fg gestito correttamente
            // ⚠️ A412 · DIRETTORE IN CRISI, PASSO 2 (18/10/2026) — la politica e il segno «sospeso da noi» stanno
            //    ora nel motore (`AudioEngine.sceneEnteredBackground` / `sceneBecameActive`, regola
            //    `LinkActivationDecision.suspendsOnBackground`), perché c'è un caso in più che vive su audioQueue:
            //    col Direttore muto in canzone il click è fermo ma la canzone suona per la band, e Link non si
            //    sospende (mandato §2.8; BUGS, `TD-link-spento-in-secondo-piano-durante-lo-show`). Qui si passa
            //    solo «il click suona». I casi qui sopra restano veri; il flag `linkSuspendedByBackground` di
            //    questa struttura è uscito (è `_linkBackgroundSuspendedQ` nel motore).
            switch newPhase {
            case .background:
                AudioEngine.shared.sceneEnteredBackground(clickPlaying: AudioEngine.shared.isPlaying)
                QBeatsStore.shared.sceneEnteredBackground()
            case .active:
                AudioEngine.shared.sceneBecameActive()
                QBeatsStore.shared.sceneBecameActive()
            default: break
            }
        }
    }

    /// A462 (mandato A462, par. 2.6, 2.7) — un file `.qbeats` arrivato da fuori: i controlli, poi la lettura, poi il foglio
    /// dell'import oppure la scheda. Sul filo principale; la lettura del file gira fuori
    /// (`QBeatsBackupManager.parseExternal`).
    @MainActor
    private func openExternalFile(_ url: URL) async {
        let intake = ExternalFileIntake.shared
        intake.noteDelivered(url)
        if let block = externalFileBlock(countingAFileBeingRead: true) {
            refuseExternalFile(block)
            // N3: il file non si legge; se e' una copia in Inbox si toglie lo stesso (l'originale resta dov'e'). Salvo
            // un caso (nota 3 del verificatore di A462): se e' proprio il file che si sta gia' leggendo, consegnato una
            // seconda volta, non si toglie, se no la lettura in corso lo troverebbe sparito; lo toglie chi lo legge.
            if !intake.isBeingRead(url) {
                intake.removeIfInInbox(url, after: "non-aperto")
            }
            return
        }
        intake.beginReading(url)
        defer { intake.endReading() }
        do {
            let manifest = try await QBeatsBackupManager.parseExternal(url)
            intake.removeIfInInbox(url, after: "letto")
            // Le condizioni si rileggono dopo la lettura (uno show aperto nel frattempo).
            if let block = externalFileBlock(countingAFileBeingRead: false) {
                QBeatsBackupManager.removeExtracted(manifest, where: "file-da-fuori-non-aperto")
                refuseExternalFile(block)
                return
            }
            pendingImportManifest = manifest
            importSheet.isOpen = true
        } catch {
            intake.removeIfInInbox(url, after: "non-letto")
            os_log("[QBeatsApp] parse error: %{public}@", log: .default, type: .error,
                   error.localizedDescription)
            // 6.3 — il file non si legge, o non e' un backup: l'app lo dice.
            QBeatsStore.shared.alerts.showImmediately(ExternalFileDecision.unreadableAlert)
        }
    }

    /// A462 (mandato A462, par. 2.6 e 2.9) — i segni di adesso passati alla regola (`ExternalFileDecision.block`): la
    /// schermata e' Q-Live (lo stesso segno della fila degli avvisi), la stanza ha uno show (`QLiveShowPresence`), il
    /// foglio dell'import e' aperto (`ImportSheetPresence`; `countingAFileBeingRead`: conta anche un altro file da fuori
    /// che si sta leggendo, che aprirebbe il foglio fra un attimo), e, solo nelle build DEBUG, la pagina del Debug e'
    /// aperta. Sul filo principale.
    /// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.7) — i segni sono uno di piu': l'editor di una canzone e' aperto
    /// (`SongEditorPresence`, UI/QStage/SongEditorView.swift), anche con SECTION sopra. Si legge prima di leggere il file
    /// e di nuovo dopo, come gli altri.
    @MainActor
    private func externalFileBlock(countingAFileBeingRead: Bool) -> ExternalFileBlock? {
        #if DEBUG
        let debugPageOpen = DebugPagePresence.shared.isOpen
        #else
        let debugPageOpen = false
        #endif
        // A464 SEGUITO 2 (16/12/2026; risposta al fermo del seguito 2, 1.3; Models/RestorePendingRule.swift) — un
        // ripristino in sospeso (la conferma «Restore this backup?» aperta) o in corso conta come un backup gia' aperto:
        // B2, e il file non si legge.
        let restore = LibraryRestoreSession.shared
        let sheetOpen = RestorePendingRule.importSheetCountsAsOpen(
            sheetOpen: ImportSheetPresence.shared.isOpen,
            fileBeingRead: countingAFileBeingRead && ExternalFileIntake.shared.isReading,
            restorePending: restore.pending != nil,
            restoreRunning: restore.runningDir != nil)
        return ExternalFileDecision.block(inQLive: QBeatsStore.shared.alerts.isInQLive,
                                          roomHasShow: QLiveShowPresence.shared.isShowOpen,
                                          editorOpen: SongEditorPresence.shared.isEditorOpen,
                                          importSheetOpen: sheetOpen,
                                          debugPageOpen: debugPageOpen)
    }

    /// A462 — il file da fuori non si apre: la riga di registro, e la scheda (B1, B2 o, A472, quella dell'editor) a schermo subito; per la pagina
    /// del Debug nessuna scheda, la riga compare nel Debug (par. 2.9 a). Sul filo principale.
    @MainActor
    private func refuseExternalFile(_ block: ExternalFileBlock) {
        os_log("[QBeatsApp] file da fuori non aperto motivo:%{public}@", log: .default, type: .default,
               block.rawValue)
        if let kind = ExternalFileDecision.alert(for: block) {
            QBeatsStore.shared.alerts.showImmediately(kind)
        }
        #if DEBUG
        if block == .debugPageOpen {
            DebugPagePresence.shared.noteFileNotOpened()
        }
        #endif
    }
}

/// A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026; mandato A462, par. 2.6 e 2.7) — l'arrivo di un file da fuori: il segno
/// «un file si sta leggendo» e le copie in Documents/Inbox (N3). «Inbox» e' la cartella dentro la cartella Documents
/// dell'app, quella che da' FileManager, non una cartella scelta dal negozio. Qui si tolgono solo file dentro Inbox
/// (`InboxRule.isInInbox`): mai un altro file di Documents, che e' la cartella della libreria, e mai l'originale di un
/// file aperto sul posto. Solo sul filo principale; i file di Inbox sono pochi e piccoli.
@MainActor
final class ExternalFileIntake {
    static let shared = ExternalFileIntake()

    /// Quanto si aspetta dopo l'avvio prima di togliere i file rimasti in Inbox: 10 secondi.
    static let launchSweepDelayNanoseconds: UInt64 = 10_000_000_000

    /// Il percorso del file da fuori che si sta leggendo (fra l'arrivo e l'apertura del foglio, o l'errore); nil se
    /// nessuno.
    private var readingPath: String? = nil

    /// Un file da fuori si sta leggendo.
    var isReading: Bool { readingPath != nil }

    func beginReading(_ url: URL) {
        readingPath = url.standardizedFileURL.path
    }

    func endReading() {
        readingPath = nil
    }

    /// Vero se `url` e' proprio il file che si sta leggendo adesso.
    func isBeingRead(_ url: URL) -> Bool {
        readingPath == url.standardizedFileURL.path
    }

    /// I nomi dei file di Inbox arrivati all'app in questo avvio: li toglie chi li legge, non la pulizia dell'avvio.
    private var deliveredNames: Set<String> = []
    /// I nomi dei file che erano in Inbox all'avvio; nil finche' l'elenco non e' preso, e dopo la pulizia.
    private var namesAtLaunch: [String]? = nil

    private init() {}

    private var documentsFolder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var inboxFolder: URL {
        documentsFolder.appendingPathComponent(InboxRule.folderName, isDirectory: true)
    }

    private func isInInbox(_ url: URL) -> Bool {
        InboxRule.isInInbox(filePath: url.standardizedFileURL.path,
                            documentsPath: documentsFolder.standardizedFileURL.path)
    }

    private func inboxNames() -> [String] {
        ((try? FileManager.default.contentsOfDirectory(atPath: inboxFolder.path)) ?? []).sorted()
    }

    /// Un file e' arrivato a `onOpenURL`: se sta in Inbox, la pulizia dell'avvio non lo tocca.
    func noteDelivered(_ url: URL) {
        guard isInInbox(url) else { return }
        deliveredNames.insert(url.lastPathComponent)
    }

    /// Dopo la lettura, riuscita o no (o dopo il rifiuto): se il file sta in Inbox si toglie. Una riga di registro.
    func removeIfInInbox(_ url: URL, after outcome: String) {
        guard isInInbox(url) else {
            os_log("[Q-BEATS][INBOX] file non in Inbox, resta dov'e' esito:%{public}@", log: .default, type: .default,
                   outcome)
            return
        }
        do {
            try FileManager.default.removeItem(at: url)
            os_log("[Q-BEATS][INBOX] copia tolta esito:%{public}@ nome:%{public}@ rimasti:%d",
                   log: .default, type: .default, outcome, url.lastPathComponent, inboxNames().count)
        } catch {
            os_log("[Q-BEATS][INBOX] copia non tolta esito:%{public}@ nome:%{public}@ errore:%{public}@",
                   log: .default, type: .error, outcome, url.lastPathComponent, String(describing: error))
        }
    }

    /// All'avvio: l'elenco dei file che sono in Inbox adesso.
    func snapshotInboxAtLaunch() {
        guard namesAtLaunch == nil else { return }
        let names = inboxNames()
        namesAtLaunch = names
        os_log("[Q-BEATS][INBOX] avvio trovati:%d", log: .default, type: .default, names.count)
    }

    /// Dopo l'attesa: toglie i file che erano in Inbox all'avvio, ci sono ancora e non sono arrivati all'app in questo
    /// avvio. Una riga di registro col conto.
    func sweepInboxLeftovers() {
        guard let atLaunch = namesAtLaunch else { return }
        namesAtLaunch = nil
        let targets = InboxRule.launchSweepTargets(atLaunch: atLaunch, present: inboxNames(), delivered: deliveredNames)
        var removed = 0
        for name in targets {
            if (try? FileManager.default.removeItem(at: inboxFolder.appendingPathComponent(name))) != nil {
                removed += 1
            }
        }
        os_log("[Q-BEATS][INBOX] pulizia dell'avvio all'avvio:%d da-togliere:%d tolti:%d rimasti:%d",
               log: .default, type: .default, atLaunch.count, targets.count, removed, inboxNames().count)
    }
}

/// A429 · SEGUITO 1 (08/11/2026, par. 2.3) — «il foglio dell'import e' aperto», in un oggetto solo. Lo scrivono l'apertura
/// in `onOpenURL` e la chiusura del foglio, attraverso il binding `$importSheet.isOpen` di `.sheet(isPresented:)`; lo legge
/// anche la porta del pedale (un foglio sopra il player copre il suo comando di partenza). Solo main, come lo `@State` di
/// prima.
final class ImportSheetPresence: ObservableObject {
    static let shared = ImportSheetPresence()
    @Published var isOpen = false
}
