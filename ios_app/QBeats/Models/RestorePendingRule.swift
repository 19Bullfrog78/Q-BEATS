import Foundation

// === A464 SEGUITO 2 (16/12/2026) — UN RIPRISTINO IN SOSPESO CONTA COME UN BACKUP GIA' APERTO ===
// Risposta del referee al fermo del seguito 2, 1.3. Un ripristino e' in sospeso dalla conferma «Restore this backup?»
// (il backup letto aspetta il tasto, `LibraryRestoreSession.pending`) alla fine del ripristino (`runningDir`), o a
// «Cancel». In quel tempo un .qbeats aperto da fuori non si legge: la risposta e' B2, «Can't open this file» · «Another
// backup is already open.» (CD011 B2, firmato), che copre la conferma; la conferma torna dopo «OK» (seguito 2, 2.2).
// Prima il file si leggeva e il foglio dell'import si apriva sotto la conferma; dopo «Restore» il foglio passava al
// backup rimesso e il file da fuori si perdeva in silenzio (referto del fermo, §2). La regola pura sta qui per il banco;
// chi la usa e' QBeatsApp.swift, `externalFileBlock`, sul filo principale.

enum RestorePendingRule {
    /// Se, per i controlli del file da fuori (`ExternalFileDecision.block`), il foglio dell'import conta come aperto: il
    /// foglio aperto, un altro file da fuori che si sta leggendo (solo quando chi chiama lo conta), oppure un ripristino in
    /// sospeso (la conferma aperta) o in corso.
    static func importSheetCountsAsOpen(sheetOpen: Bool, fileBeingRead: Bool, restorePending: Bool,
                                        restoreRunning: Bool) -> Bool {
        sheetOpen || fileBeingRead || restorePending || restoreRunning
    }
}
