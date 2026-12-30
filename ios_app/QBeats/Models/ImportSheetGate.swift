import Foundation

// === A475 · FASE 1, MANDATO 6, PARTE C, PEZZO D2 (28/12/2026) — LO STATO DEL FOGLIO DELL'IMPORT ===
// Mandato A475, par. 2.2; CD009 _2 (146 A), CD014 _2 §3.3 (158 A). Se il foglio si puo' usare, se aspetta o se rifiuta si sa
// dall'apertura, prima di «Import». Una funzione pura: il foglio la richiama quando cambia uno dei tre valori.
// Gli stessi motivi, nello stesso ordine, di `CatalogPersistence.importRefusal` (ImportSheetGateA475Tests li confronta uno per
// uno), che resta dentro `importSelected` come seconda linea. All'apertura non si chiama: scrive una riga di registro ogni
// volta, e aspetta il caricamento anche coi dati di prova.
enum ImportSheetGate: Equatable, Sendable {
    /// Che cosa c'e' sul telefono non si sa ancora.
    case waiting
    /// I1, I3 o 4.2: il testo e' quello dell'errore.
    case refused(CatalogAccessError)
    case open

    /// `writeMode`: la scrittura permessa, nil finche' il primo caricamento non e' finito. `isLoadBusy`: un caricamento o un
    /// tentativo in corso (`CatalogAlertQueue.isLoadBusy`).
    static func state(hasTestData: Bool, writeMode: CatalogWriteMode?, isLoadBusy: Bool) -> ImportSheetGate {
        // Prima di tutto e senza aspettare: coi dati di prova l'import si rifiuta comunque finisca il caricamento.
        if hasTestData { return .refused(.importRefusedTestData) }
        guard let writeMode, !isLoadBusy else { return .waiting }
        switch writeMode {
        case .niente: return .refused(.importRefused)
        case .senzaBasi: return .refused(.importRefusedBacktracks)
        case .tutto: return .open
        }
    }

    /// Il nome nella riga di registro «foglio stato:».
    var logLabel: String {
        switch self {
        case .waiting: return "attesa"
        case .open: return "aperto"
        case .refused(.importRefused): return "rifiuto-I1"
        case .refused(.importRefusedBacktracks): return "rifiuto-I3"
        case .refused(.importRefusedTestData): return "rifiuto-4.2"
        // I due dell'export: `state` non li rende.
        case .refused(.exportRefused), .refused(.exportRefusedTestData): return "rifiuto"
        }
    }
}
