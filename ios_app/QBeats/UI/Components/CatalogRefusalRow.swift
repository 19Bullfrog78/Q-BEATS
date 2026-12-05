import SwiftUI

/// A448 · FASE 1, MANDATO 3 (03/12/2026, par. 2.8) — la riga di un rifiuto nei fogli (I1, I3, E1, 4.2 e la riga provvisoria
/// dell'export): il divieto a sinistra e il rosso di oggi (`.red`), col carattere di sistema delle righe vicine.
struct CatalogRefusalRow: View {
    let text: String

    var body: some View {
        Label {
            Text(text).foregroundColor(.red)
        } icon: {
            Image(systemName: AlertCardIcon.refused.systemName).foregroundColor(.red)
        }
        .font(.caption)
    }
}
