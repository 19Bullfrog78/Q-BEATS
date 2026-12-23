import Foundation

// MARK: - A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026) — IL FILE CHE ARRIVA DA FUORI
//
// Mandato A462, par. 2.6, 2.7 e 2.9 (DECISIONI_MAURO_2026-12-12_SERA, par. 2, punti 6, 7 e 8, con le decisioni del
// referee del 13/12; CD011 §3, 151 A, D5; BUGS, `TD-import-fallito-senza-avviso`,
// `TD-runner-con-la-sua-copia-del-catalogo-dopo-un-import`, `TD-foglio-dell-import-in-coda-dietro-un-altro-foglio`,
// `TD-qbeats-aperto-come-cartella-zip-o-con-un-altra-app`; referto A460, ticket 7, 9, 11, 17, N2, N3).
//
// Due regole pure, per il banco; chi le applica e' `QBeatsApp.onOpenURL`.

/// Perche' un file arrivato da fuori non si apre, prima ancora di leggerlo.
enum ExternalFileBlock: String, Equatable, Sendable {
    /// B1 — c'e' uno show aperto in Q-Live.
    case showOpen = "show-aperto"
    /// A472 (22/12/2026; mandato A472, par. 2.7; 156 A; CD014 _2, 3.1) — EDIT SONG e' aperto, anche con SECTION sopra.
    case editorOpen = "editor-aperto"
    /// B2 — il foglio dell'import e' gia' aperto (o un altro file da fuori si sta leggendo).
    case importSheetOpen = "foglio-gia-aperto"
    /// Solo nelle build DEBUG — la pagina del Debug e' aperta (mandato A462, par. 2.9 a).
    case debugPageOpen = "debug-aperto"
}

enum ExternalFileDecision {

    /// L'ordine dei controlli, prima di leggere il file (D5): (1) show aperto in Q-Live → B1; (2) foglio dell'import
    /// gia' aperto → B2; (3) la pagina del Debug aperta (chi chiama passa falso nelle build senza DEBUG); se nessuno dei
    /// tre, nil: il file si legge, e se non va e' 6.3.
    /// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.7; CD014 _2, 3.1) — i controlli sono quattro: fra lo show e il
    /// foglio c'e' l'editor di una canzone (`editorOpen`, `SongEditorPresence`). L'editor lavora su una copia e la
    /// riscrive all'uscita: con una canzone sostituita sotto, la freccia rimetterebbe la vecchia.
    ///
    /// «Show aperto» chiede due segni insieme: la schermata e' Q-Live (`inQLive`, lo stesso segno della fila degli
    /// avvisi) e la stanza ha il runner (`roomHasShow`, `QLiveShowPresence`). Uscire da Q-Live chiude lo show
    /// (UI/AppRootView.swift): fuori da Q-Live nessuno show e' aperto, qualunque cosa dica il secondo segno.
    static func block(inQLive: Bool, roomHasShow: Bool, editorOpen: Bool, importSheetOpen: Bool,
                      debugPageOpen: Bool) -> ExternalFileBlock? {
        if inQLive && roomHasShow { return .showOpen }
        if editorOpen { return .editorOpen }
        if importSheetOpen { return .importSheetOpen }
        if debugPageOpen { return .debugPageOpen }
        return nil
    }

    /// La scheda del blocco: B1, B2 o quella dell'editor (A472); per la pagina del Debug nessuna scheda (la riga sta nel Debug).
    static func alert(for block: ExternalFileBlock) -> CatalogAlertKind? {
        switch block {
        case .showOpen: return .fileShowOpen
        case .editorOpen: return .fileEditorOpen
        case .importSheetOpen: return .fileBackupOpen
        case .debugPageOpen: return nil
        }
    }

    /// La scheda di un file che non si legge, o che non e' un backup: 6.3.
    static let unreadableAlert: CatalogAlertKind = .fileUnreadable
}

// MARK: - N3 — le copie in Documents/Inbox
//
// «Documents/Inbox»: la cartella dove iOS mette i file che l'app e' chiamata ad aprire da fuori (la posta ci mette gli
// allegati; anche i controllori di interazione coi documenti); l'app puo' leggerli e toglierli, non crearne
// (File System Programming Guide, «File System Basics», tabella delle cartelle di un'app iOS:
// https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html).
// La regola (mandato A462, par. 2.7): solo i file dentro Inbox, dentro la cartella Documents dell'app (quella che da'
// FileManager). Nessun altro file di Documents, che e' la cartella della libreria.

enum InboxRule {

    static let folderName = "Inbox"

    /// I pezzi di un percorso, senza il «/private» in testa (lo stesso file puo' arrivare come «/private/var/…» e come
    /// «/var/…») e senza i pezzi vuoti, «/» e «.». Un «..» resta: un percorso che lo contiene non e' mai «dentro Inbox».
    static func components(_ path: String) -> [String] {
        var parts = path.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        parts.removeAll { $0 == "." }
        if parts.first == "private" { parts.removeFirst() }
        return parts
    }

    /// Vero solo per un file che sta direttamente dentro `<Documents>/Inbox`.
    static func isInInbox(filePath: String, documentsPath: String) -> Bool {
        let file = components(filePath)
        let inbox = components(documentsPath) + [folderName]
        guard !inbox.contains(".."), !file.contains("..") else { return false }
        guard file.count == inbox.count + 1 else { return false }
        return Array(file.prefix(inbox.count)) == inbox
    }

    /// I file da togliere nella pulizia dell'avvio: quelli che erano in Inbox all'avvio (`atLaunch`, i nomi), che ci
    /// sono ancora (`present`) e che non sono arrivati all'app in questo avvio (`delivered`: quelli li toglie chi li
    /// legge, dopo la lettura). Un file arrivato dopo l'avvio non e' fra quelli dell'avvio e non si tocca qui.
    static func launchSweepTargets(atLaunch: [String], present: [String], delivered: Set<String>) -> [String] {
        let stillThere = Set(present)
        return atLaunch.filter { stillThere.contains($0) && !delivered.contains($0) }
    }
}
