import Foundation

// MARK: - A462 · FASE 1, MANDATO 6, PARTE A (13/12/2026) — LE BASI AUDIO DI UN BACKUP
//
// Mandato A462, par. 2.1 (DECISIONI_MAURO_2026-12-12_SERA, par. 2, punto 1; CD011, D3; BUGS,
// `TD-import-nome-del-file-audio-tocca-le-basi-di-altre-canzoni`; referto A460, ticket 2 e M2).
//
// Prima il nome del file audio di una voce del backup finiva in un percorso senza controlli: con «../songs.json»
// sostituiva la libreria sul disco, con un nome vuoto toglieva la cartella delle basi, e una copia fallita lasciava la
// canzone senza la base di prima. Ora, in due pezzi puri (per il banco) piu' i passi sui file:
//
//   1. LA REGOLA (`BackupBaseRule.decide`). Una base entra solo se:
//        - il nome e' un nome di file semplice: non vuoto, senza «/» ne' «\», diverso da «.» e «..», senza caratteri di
//          controllo;
//        - e' la base della sua canzone: il nome dell'audio della voce e' uguale al `backtrackFilename` della canzone;
//        - non va sopra la base di un'altra canzone dello stesso backup: due voci che entrano col nome uguale, non
//          entra nessuna delle due;
//        - non va sopra la base di un'altra canzone del telefono: un nome che e' gia' la base di una canzone del
//          catalogo (vale anche per la copia rinominata di una canzone gia' presente).
//          ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.5 d): le copie rinominate non nascono piu'. Contano le basi
//          di TUTTE le canzoni del telefono, comprese quelle che si stanno sostituendo, anche se alla fine non le
//          nomineranno piu'.
//      Se no la canzone entra senza la base e senza il nome della base, e la sua analisi non entra.
//      A472 (par. 2.5 a; 157 A) — prima di tutto questo: una canzone che sostituisce quella del telefono e nomina la sua
//      stessa base tiene la base del telefono. Il nome resta scritto com'e' sul telefono, il file e l'analisi non si
//      toccano, dal backup non si copia niente. Vale anche con «Include audio» spento.
//      I nomi si confrontano senza distinguere maiuscole e minuscole e nella forma composta di Unicode: per prudenza
//      (se il disco dell'iPhone le distingua e' non misurato; il confronto largo puo' solo rifiutare una base in piu').
//
//   2. NESSUNA CANZONE ENTRA COL NOME DI UNA BASE CHE NON C'E' (decisione del referee). Le basi si copiano prima del
//      passo unico dell'import, in file temporanei nella cartella delle basi (`BackupBaseFiles.stage`); il passo unico
//      scrive il nome solo per le basi copiate (`BackupBaseRule.songs`, `BackupBaseRule.backtracks`); poi ogni
//      temporaneo prende il posto del suo file con un'operazione sola (`BackupBaseFiles.commit`). Se il passo unico non
//      riesce, i temporanei si tolgono e nessuna base cambia (`BackupBaseFiles.discard`). Una copia fallita non tocca la
//      base che c'era: la destinazione si tocca solo nel passo finale.
//      ⚠️ CORRETTO A462 SEGUITO-2 (14/12/2026): «poi ogni temporaneo prende il posto del suo file» non bastava. Se l'app si
//      chiudeva fra il passo unico e lo scambio, o se lo scambio falliva, il temporaneo era l'unica copia e l'import dopo
//      lo toglieva. Ora il temporaneo porta nel nome la base a cui e' destinato, e all'avvio e prima di ogni import c'e'
//      la ripresa (`BackupBaseFiles.recover`): se una canzone nomina quella base il passo unico e' riuscito (una base
//      entra solo se nessuna canzone del telefono la nomina gia') e il temporaneo va al suo posto; se no si toglie.
//      A472 (par. 2.5 d): la frase fra parentesi resta vera anche con le sostituzioni, ed e' il motivo del «comprese quelle
//      che si stanno sostituendo» qui sopra: con una regola piu' larga, un'app chiusa fra la copia e il passo unico
//      metterebbe il temporaneo sopra la base di una canzone del telefono.
//
// Chi applica: `QBeatsBackupManager.importSelected`. Il risultato a schermo delle basi non entrate («2 backing tracks
// not imported») e' della parte c del mandato 6: qui il motivo va solo nel registro.
// ⚠️ CORRETTO A472 (22/12/2026; mandato A472, par. 2.8 c e d) — il risultato a schermo adesso c'e': quali canzoni lo dice
// `songsWithBaseNotImported`, le parole `ImportResultSummary`. Il motivo resta solo nel registro (CD011 §2.2).
// ⚠️ CORRETTO A475 (28/12/2026; mandato A475, par. 4.3) — prima: «le parole `ImportResultLines`».
// ⚠️ CORRETTO A479 (31/12/2026; mandato A479, par. 4) — le parole adesso le ha `ImportResultPages`; e «Include audio», qui e
// sotto, a schermo e' «Audio».

/// Perche' una canzone entra senza la sua base. Il testo e' quello della riga di registro.
enum BackupBaseRefusal: String, Equatable, Sendable {
    /// Il nome non e' un nome di file semplice.
    case notASimpleName = "nome-non-semplice"
    /// Il nome dell'audio della voce non e' il `backtrackFilename` della canzone.
    case notTheSongsBase = "non-e-la-base-della-sua-canzone"
    /// Due voci che entrano hanno lo stesso nome dell'audio.
    case sameNameTwiceInBackup = "nome-uguale-in-due-canzoni-del-backup"
    /// Il nome e' gia' la base di una canzone del telefono.
    case baseOfAPhoneSong = "base-di-un-altra-canzone-del-telefono"
    /// La voce non porta un audio (un backup fatto senza le basi) ma la canzone ha il nome di una base.
    case noAudioInBackup = "nessun-audio-nel-backup"
    /// «Include audio» e' spenta: l'utente non ha chiesto le basi.
    case audioNotRequested = "audio-non-chiesto"
    /// Il nome ha la forma di un temporaneo dell'import (`BackupBaseFiles.isTemporaryName`): la pulizia dei temporanei
    /// rimasti lo toglierebbe all'import dopo (nota 4 del verificatore di A462).
    /// ⚠️ CORRETTO A462 SEGUITO-2 (14/12/2026): la pulizia e' diventata la ripresa (`BackupBaseFiles.recover`); il motivo
    /// resta, per la forma nuova e per quella di prima.
    case temporaryName = "nome-di-un-temporaneo-dell-import"
    /// A462 SEGUITO-2 (14/12/2026) — col nome della base, il nome del temporaneo supererebbe il limite di un nome di file
    /// (`BackupBaseFiles.maximumNameBytes`).
    case nameTooLong = "nome-troppo-lungo"
}

/// La decisione per una canzone che entra: il nome della base da copiare, oppure perche' no.
struct BackupBaseDecision: Equatable, Sendable {
    /// Il nome della base da copiare; nil se la canzone entra senza base.
    let filename: String?
    /// Perche' entra senza base; nil se la base entra, o se la canzone non ha mai avuto una base.
    let refusal: BackupBaseRefusal?
    /// A472 (22/12/2026; mandato A472, par. 2.5 a) — la canzone sostituisce quella del telefono e nomina la stessa base:
    /// tiene questo nome, com'e' scritto sul telefono. Allora non c'e' ne' una base da copiare ne' un rifiuto.
    var keptPhoneBase: String? = nil
}

enum BackupBaseRule {

    /// Un nome di file semplice: non vuoto, senza «/» ne' «\», diverso da «.» e «..», senza caratteri di controllo
    /// (Unicode, categoria Cc: da U+0000 a U+001F e da U+007F a U+009F).
    static func isSimpleFilename(_ name: String) -> Bool {
        if name.isEmpty || name == "." || name == ".." { return false }
        for scalar in name.unicodeScalars {
            if scalar == "/" || scalar == "\\" { return false }
            if scalar.value < 0x20 || (0x7F...0x9F).contains(scalar.value) { return false }
        }
        return true
    }

    /// La forma con cui due nomi si confrontano: composta di Unicode, senza maiuscole.
    static func comparisonKey(_ name: String) -> String {
        name.precomposedStringWithCanonicalMapping.lowercased()
    }

    /// Una decisione per ogni voce che entra, nello stesso ordine. `entries`: le voci del manifesto delle canzoni che
    /// entrano, nuove e da sostituire (`BackupImportPlan.admittedEntries`). `phoneBaseNames`: i `backtrackFilename` delle canzoni del telefono.
    /// A472 (par. 2.5) — `phoneBaseNames` comprende le canzoni che si stanno sostituendo; `replacedBaseNames`: per id, la
    /// base che la canzone del telefono da sostituire ha adesso (`BackupImportPlan.replacedBaseNames`).
    static func decide(entries: [BackupSongEntry], includeAudio: Bool, phoneBaseNames: Set<String>,
                       replacedBaseNames: [UUID: String]) -> [BackupBaseDecision] {
        let phoneKeys = Set(phoneBaseNames.map(comparisonKey))
        let keptBases = entries.map { keptPhoneBase(of: $0.song, replacedBaseNames: replacedBaseNames) }
        var timesInBackup: [String: Int] = [:]
        for (entry, kept) in zip(entries, keptBases) where kept == nil {
            if let audio = entry.audioFilename {
                timesInBackup[comparisonKey(audio), default: 0] += 1
            }
        }
        return zip(entries, keptBases).map { entry, kept -> BackupBaseDecision in
            if let kept { return BackupBaseDecision(filename: nil, refusal: nil, keptPhoneBase: kept) }
            let songBase = entry.song.backtrackFilename
            guard includeAudio else {
                let hadSomething = entry.audioFilename != nil || songBase != nil
                return BackupBaseDecision(filename: nil, refusal: hadSomething ? .audioNotRequested : nil)
            }
            guard let audio = entry.audioFilename else {
                return BackupBaseDecision(filename: nil, refusal: songBase != nil ? .noAudioInBackup : nil)
            }
            guard isSimpleFilename(audio) else {
                return BackupBaseDecision(filename: nil, refusal: .notASimpleName)
            }
            guard !BackupBaseFiles.isTemporaryName(audio) else {
                return BackupBaseDecision(filename: nil, refusal: .temporaryName)
            }
            guard BackupBaseFiles.temporaryNameFits(base: audio) else {
                return BackupBaseDecision(filename: nil, refusal: .nameTooLong)
            }
            guard audio == songBase else {
                return BackupBaseDecision(filename: nil, refusal: .notTheSongsBase)
            }
            let key = comparisonKey(audio)
            guard (timesInBackup[key] ?? 0) < 2 else {
                return BackupBaseDecision(filename: nil, refusal: .sameNameTwiceInBackup)
            }
            guard !phoneKeys.contains(key) else {
                return BackupBaseDecision(filename: nil, refusal: .baseOfAPhoneSong)
            }
            return BackupBaseDecision(filename: audio, refusal: nil)
        }
    }

    /// A472 (par. 2.5 a) — il nome della base del telefono, se questa canzone la tiene: la sostituita ne ha una e il backup
    /// nomina la stessa (`comparisonKey`).
    private static func keptPhoneBase(of song: Song, replacedBaseNames: [UUID: String]) -> String? {
        guard let phoneBase = replacedBaseNames[song.id], let backupBase = song.backtrackFilename,
              comparisonKey(phoneBase) == comparisonKey(backupBase) else { return nil }
        return phoneBase
    }

    /// Le canzoni come entrano nel passo unico: il nome della base resta solo a quelle la cui base e' stata copiata
    /// (`copied`: le posizioni, in `decisions`, delle basi copiate nei temporanei); a tutte le altre il nome si toglie.
    /// A472 (par. 2.5 a) — chi tiene la base del telefono ne prende il nome.
    /// `songs` e `decisions` hanno lo stesso ordine e la stessa lunghezza (`BackupImportPlan.songsToAdd`).
    static func songs(_ songs: [Song], decisions: [BackupBaseDecision], copied: Set<Int>) -> [Song] {
        songs.enumerated().map { index, song -> Song in
            var entering = song
            if index < decisions.count, let kept = decisions[index].keptPhoneBase {
                entering.backtrackFilename = kept
            } else if index < decisions.count, copied.contains(index), let filename = decisions[index].filename {
                entering.backtrackFilename = filename
            } else {
                entering.backtrackFilename = nil
            }
            return entering
        }
    }

    /// Le analisi del manifesto che entrano: solo quelle delle basi copiate in questo import (`copied`, come in `songs`).
    /// L'analisi di una canzone entrata senza base non entra.
    /// ⚠️ CORRETTO A472 (par. 2.5 e) — prima: «solo quelle delle basi che entrano (i nomi delle canzoni di `songs`, uscite da
    /// `BackupBaseRule.songs`)»: coi nomi delle canzoni entrerebbe anche l'analisi della base tenuta dal telefono.
    static func backtracks(_ manifestBacktracks: [BacktrackFile]?, decisions: [BackupBaseDecision],
                           copied: Set<Int>) -> [BacktrackFile] {
        let names = Set(decisions.enumerated().compactMap { copied.contains($0.offset) ? $0.element.filename : nil })
        return (manifestBacktracks ?? []).filter { names.contains($0.filename) }
    }

    /// A472 (par. 2.8 d; CD011, A2; CD014 _2, 3.2; VERIFICA_REFEREE_A466, par. 3, punto 3) — le canzoni entrate la cui base
    /// conta come «not imported» nel risultato, che dice com'e' la canzone nel momento in cui lo mostra. `songs` e
    /// `decisions`: come le ha rese il piano e la regola, col nome della base del backup. `report`: che cosa e' entrato
    /// davvero. `inPlace`: le posizioni delle basi arrivate al loro posto.
    ///   - «Include audio» acceso: ogni base che il backup nomina e che non e' arrivata al suo posto: un motivo della
    ///     regola, il file che manca nell'archivio, la copia o lo scambio falliti.
    ///   - Spento: solo quella di una sostituita che sul telefono aveva una base, perche' la perde.
    ///   - Mai: la stessa base del telefono (2.5 a); una canzone che nel backup non nomina nessuna base (2.5 c).
    static func songsWithBaseNotImported(_ songs: [Song], decisions: [BackupBaseDecision], includeAudio: Bool,
                                         replacedBaseNames: [UUID: String], report: CatalogImportReport,
                                         inPlace: Set<Int>) -> [Song] {
        let entered = report.enteredSongIDs
        let replaced = Set(report.songsReplaced)
        return songs.enumerated().compactMap { index, song -> Song? in
            guard index < decisions.count, decisions[index].keptPhoneBase == nil, song.backtrackFilename != nil,
                  entered.contains(song.id), !inPlace.contains(index) else { return nil }
            let losesItsBase = replaced.contains(song.id) && replacedBaseNames[song.id] != nil
            return includeAudio || losesItsBase ? song : nil
        }
    }
}

/// I passi sui file delle basi: la copia in un temporaneo, lo scambio, la pulizia. Girano fuori dal filo principale
/// (`QBeatsBackupManager.importSelected`, in un Task.detached). La copia e lo scambio si passano da fuori: il banco li
/// fa fallire a comando.
/// ⚠️ CORRETTO A462 SEGUITO-2 (14/12/2026): «la pulizia» ora e' la ripresa (`recover`), e la chiama anche il negozio
/// all'avvio (`QBeatsStore.load`), sempre in un Task.detached.
enum BackupBaseFiles {

    typealias Copy = (_ source: URL, _ destination: URL) throws -> Void
    typealias Replace = (_ destination: URL, _ temporary: URL) throws -> Void

    /// La coda del nome di un temporaneo dell'import.
    static let temporarySuffix = ".import.tmp"

    /// Il nome di un temporaneo nuovo: nascosto, con un identificativo e il nome della base a cui e' destinato,
    /// «.<UUID>.<nome della base>.import.tmp» (A462 SEGUITO-2). Si legge senza ambiguita': l'identificativo ha sempre 36
    /// caratteri e la coda e' fissa, quindi quello che sta in mezzo e' il nome della base, qualunque punto contenga.
    static func temporaryName(for base: String) -> String {
        ".\(UUID().uuidString).\(base)\(temporarySuffix)"
    }

    /// Il limite di un nome di file, in byte: `NAME_MAX`, 255, «max bytes in a file name» (sys/syslimits.h dell'SDK;
    /// https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/syslimits.h, riga 103).
    static let maximumNameBytes = Int(NAME_MAX)

    /// Il temporaneo di questa base ha un nome che sta nel limite. Si conta la forma piu' lunga fra quella scritta e quella
    /// scomposta di Unicode: con quale delle due il nome arrivi al disco non e' misurato.
    static func temporaryNameFits(base: String) -> Bool {
        let name = temporaryName(for: base)
        return max(name.utf8.count, name.decomposedStringWithCanonicalMapping.utf8.count) <= maximumNameBytes
    }

    /// Che temporaneo e' un nome.
    enum TemporaryKind: Equatable, Sendable {
        case notATemporary
        /// «.<UUID>.import.tmp», la forma delle build #967 e #968: non dice a quale base e' destinato.
        case withoutBase
        /// «.<UUID>.<nome della base>.import.tmp».
        case destined(base: String)
    }

    /// Solo le due forme esatte: un file nascosto qualunque che finisce con la stessa coda non e' un temporaneo, e la
    /// ripresa non lo tocca.
    static func temporaryKind(_ name: String) -> TemporaryKind {
        guard name.hasPrefix("."), name.hasSuffix(temporarySuffix) else { return .notATemporary }
        let afterDot = name.dropFirst()
        let identifier = afterDot.prefix(36)
        guard identifier.count == 36, UUID(uuidString: String(identifier)) != nil else { return .notATemporary }
        let rest = String(afterDot.dropFirst(36))
        if rest == temporarySuffix { return .withoutBase }
        guard rest.hasPrefix("."), rest.count > temporarySuffix.count + 1 else { return .notATemporary }
        let base = String(rest.dropFirst().dropLast(temporarySuffix.count))
        guard BackupBaseRule.isSimpleFilename(base) else { return .notATemporary }
        return .destined(base: base)
    }

    /// Un temporaneo dell'import, in una delle due forme.
    static func isTemporaryName(_ name: String) -> Bool {
        temporaryKind(name) != .notATemporary
    }

    /// La copia vera.
    static func liveCopy(_ source: URL, _ destination: URL) throws {
        try FileManager.default.copyItem(at: source, to: destination)
    }

    /// Lo scambio vero: lo stesso metodo dei file del catalogo (`CatalogDiskIO.live`, Models/CatalogPersistence.swift).
    /// Apple: sostituisce il contenuto dell'elemento in un modo che garantisce che non si perdano dati
    /// (https://developer.apple.com/documentation/foundation/filemanager/replaceitem(at:withitemat:backupitemname:options:resultingitemurl:)).
    static func liveReplace(_ destination: URL, _ temporary: URL) throws {
        try FileManager.default.replaceItem(at: destination, withItemAt: temporary,
                                            backupItemName: nil, options: [], resultingItemURL: nil)
    }

    /// Copia `source` in un temporaneo nuovo dentro `folder`, destinato alla base `base`, e rende il temporaneo. Se la
    /// copia fallisce toglie il pezzo di temporaneo e rilancia l'errore. Non tocca nessun altro file della cartella.
    static func stage(source: URL, base: String, in folder: URL, copy: Copy = BackupBaseFiles.liveCopy) throws -> URL {
        let temporary = folder.appendingPathComponent(temporaryName(for: base))
        do {
            try copy(source, temporary)
        } catch {
            try? FileManager.default.removeItem(at: temporary)
            throw error
        }
        return temporary
    }

    /// Il temporaneo prende il posto di `destination`, con un'operazione sola. Se fallisce rilancia l'errore; il
    /// temporaneo si toglie solo se la destinazione c'e' ancora (allora la base di prima e' al suo posto), se no resta:
    /// potrebbe essere l'unica copia.
    /// ⚠️ CORRETTO A462 SEGUITO-2 (14/12/2026): se lo scambio fallisce il temporaneo resta sempre, anche con un file al
    /// posto della destinazione. Una base entra solo se nessuna canzone del telefono la nomina (`BackupBaseRule.decide`; con
    /// A472 anche le canzoni che si stanno sostituendo):
    /// quel file quindi non e' «la base di prima» della canzone ma un orfano con lo stesso nome, e il temporaneo e'
    /// l'unica copia di quella giusta. Lo mette al posto, o lo toglie, la ripresa (`recover`).
    static func commit(temporary: URL, destination: URL,
                       replace: Replace = BackupBaseFiles.liveReplace) throws {
        try replace(destination, temporary)
    }

    /// Toglie i temporanei (il passo unico dell'import non e' riuscito): nessuna base cambia.
    static func discard(_ temporaries: [URL]) {
        for temporary in temporaries {
            try? FileManager.default.removeItem(at: temporary)
        }
    }

    // MARK: La ripresa (A462 SEGUITO-2, 14/12/2026; mandato A462 SEGUITO-2, par. 3)
    //
    // ⚠️ CORRETTO A462 SEGUITO-2 (14/12/2026): qui c'era `removeLeftovers`, «Toglie i temporanei rimasti da un import
    // interrotto». Li toglieva tutti, anche quello che era l'unica copia della base di una canzone gia' entrata.

    /// Che cosa fa la ripresa di un file della cartella delle basi.
    enum RecoveryAction: Equatable, Sendable {
        /// Non e' un temporaneo: non si tocca.
        case leave
        /// Una canzone nomina la sua base: prende il posto del file con questo nome, scritto come lo scrive la canzone.
        case takePlace(of: String)
        /// Nessuna canzone nomina la sua base, o il nome non dice quale: si toglie.
        case remove
    }

    /// La decisione, pura. `songBaseNames`: i `backtrackFilename` delle canzoni del catalogo. Il confronto e' quello della
    /// regola (`BackupBaseRule.comparisonKey`); se piu' nomi tornano, prima quello uguale alla lettera.
    static func recoveryAction(for name: String, songBaseNames: Set<String>) -> RecoveryAction {
        switch temporaryKind(name) {
        case .notATemporary: return .leave
        case .withoutBase: return .remove
        case .destined(let base):
            let key = BackupBaseRule.comparisonKey(base)
            let matches = songBaseNames.filter { BackupBaseRule.comparisonKey($0) == key }.sorted()
            guard let target = matches.first(where: { $0 == base }) ?? matches.first else { return .remove }
            return .takePlace(of: target)
        }
    }

    /// Da dove parte la ripresa. Il testo e' quello della riga di registro.
    enum RecoveryPlace: String, Sendable {
        case launch = "avvio"
        case importing = "import"
    }

    struct RecoveryPlaced: Equatable, Sendable {
        let filename: String
        /// Letti dal file al suo posto, dopo lo scambio; nil se non si leggono.
        let bytes: Int64?
    }

    struct RecoveryFailure: Equatable, Sendable {
        let filename: String
        let reason: String
        let domain: String
        let code: Int

        init(filename: String, reason: String, error: Error) {
            self.filename = filename
            self.reason = reason
            domain = (error as NSError).domain
            code = (error as NSError).code
        }
    }

    struct RecoveryReport: Equatable, Sendable {
        var temporaries = 0
        var placed: [RecoveryPlaced] = []
        var removed = 0
        var failures: [RecoveryFailure] = []
    }

    /// La ripresa: ogni temporaneo va al suo posto o si toglie (`recoveryAction`); nessun altro file si tocca. Un
    /// temporaneo che non va al posto, o che non si toglie, resta per la ripresa dopo. Senza la cartella: niente da fare.
    static func recover(in folder: URL, songBaseNames: Set<String>,
                        replace: Replace = BackupBaseFiles.liveReplace) -> RecoveryReport {
        var report = RecoveryReport()
        guard FileManager.default.fileExists(atPath: folder.path) else { return report }
        let names: [String]
        do {
            names = try FileManager.default.contentsOfDirectory(atPath: folder.path).sorted()
        } catch {
            report.failures.append(RecoveryFailure(filename: "-", reason: "cartella-non-si-legge", error: error))
            return report
        }
        for name in names {
            let temporary = folder.appendingPathComponent(name)
            switch recoveryAction(for: name, songBaseNames: songBaseNames) {
            case .leave:
                continue
            case .takePlace(let filename):
                report.temporaries += 1
                let destination = folder.appendingPathComponent(filename)
                do {
                    try commit(temporary: temporary, destination: destination, replace: replace)
                    report.placed.append(RecoveryPlaced(filename: filename, bytes: PhoneBaseFiles.bytes(at: destination)))
                } catch {
                    report.failures.append(RecoveryFailure(filename: filename, reason: "scambio-fallito", error: error))
                }
            case .remove:
                report.temporaries += 1
                do {
                    try FileManager.default.removeItem(at: temporary)
                    report.removed += 1
                } catch {
                    report.failures.append(RecoveryFailure(filename: name, reason: "non-si-toglie", error: error))
                }
            }
        }
        return report
    }

    /// Le righe di registro della ripresa: il conto, sempre; poi una riga per ogni base andata al posto e una per ogni
    /// temporaneo non riuscito. Le scrive chi chiama (qui niente `os`).
    static func recoveryLogLines(_ report: RecoveryReport, place: RecoveryPlace) -> [String] {
        let prefix = "[Q-BEATS][BASI] ripresa"
        var lines = ["\(prefix) dove:\(place.rawValue) temporanei:\(report.temporaries) al-posto:\(report.placed.count)"
                     + " tolti:\(report.removed) non-riusciti:\(report.failures.count)"]
        for placed in report.placed {
            let bytes = placed.bytes.map { String($0) } ?? "non-letti"
            lines.append("\(prefix) base al posto file:\(placed.filename) byte:\(bytes)")
        }
        for failure in report.failures {
            lines.append("\(prefix) non riuscita file:\(failure.filename) motivo:\(failure.reason)"
                         + " errore:\(failure.domain) \(failure.code)")
        }
        return lines
    }
}

/// A472 (par. 2.10) — che cosa e' successo alla base di una canzone sostituita: il testo e' quello della riga di registro.
enum ReplacedSongBase: String, Equatable, Sendable {
    /// La stessa base nel backup e sul telefono (2.5 a): resta quella del telefono.
    case keptFromPhone = "resta-quella-del-telefono"
    /// E' arrivata al suo posto quella del backup.
    case fromBackup = "entra-quella-del-backup"
    /// Copiata, ma lo scambio e' fallito: il temporaneo resta, e lo mette al posto la ripresa.
    case waitingForRecovery = "scambio-fallito"
    /// La canzone del telefono ne aveva una, e adesso e' senza.
    case removed = "tolta"
    /// Non ne aveva, e resta senza.
    case none = "nessuna"

    /// `index`: la posizione in `decisions`. `copied` e `inPlace`: le posizioni delle basi copiate nei temporanei e di quelle
    /// arrivate al loro posto. `hadPhoneBase`: la canzone del telefono sostituita ne aveva una.
    static func outcome(at index: Int, decisions: [BackupBaseDecision], copied: Set<Int>, inPlace: Set<Int>,
                        hadPhoneBase: Bool) -> ReplacedSongBase {
        if index < decisions.count, decisions[index].keptPhoneBase != nil { return .keptFromPhone }
        if inPlace.contains(index) { return .fromBackup }
        if copied.contains(index) { return .waitingForRecovery }
        return hadPhoneBase ? .removed : .none
    }
}
