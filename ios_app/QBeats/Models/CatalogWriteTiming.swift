import Foundation

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — LA DURATA DELLA SCRITTURA (mandato A454, par. 2.4) ===
// BUGS, `TD-salvataggi-dell-app-a-priorita-utility`: la priorita' della scrittura non cambia; si misura. La durata va
// dall'inizio alla fine di `CatalogDiskIO.writeAll` (Models/CatalogPersistence.swift), presa dentro il Task della
// scrittura con `ContinuousClock`, l'orologio di Swift che va sempre avanti e non si ferma col telefono addormentato
// (https://developer.apple.com/documentation/swift/continuousclock). Non contiene l'attesa prima che il Task parta.
// Qui la forma con cui va nella riga di registro: millisecondi con tre decimali, il punto come separatore, senza la
// lingua del telefono («12.345»).

enum CatalogWriteTiming {
    /// I millisecondi di una durata, con tre decimali (al microsecondo, troncato).
    static func millisecondsText(_ duration: Duration) -> String {
        let parts = duration.components
        let micro = parts.seconds * 1_000_000 + parts.attoseconds / 1_000_000_000_000
        let sign = micro < 0 ? "-" : ""
        let magnitude = micro.magnitude
        let fraction = String(magnitude % 1000)
        return sign + String(magnitude / 1000) + "." + String(repeating: "0", count: 3 - fraction.count) + fraction
    }
}
