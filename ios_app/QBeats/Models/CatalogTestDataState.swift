import Foundation
import Combine

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LO STATO DEI DATI DI PROVA E LA REGOLA DELLA STRISCIA ===
// Finche' in memoria ci sono i dati di prova (i tasti del Debug) niente di quello che c'e' in memoria va su disco: la
// guardia sta nel negozio, dove si scrive (Models/CatalogPersistence.swift), e legge lo stato da qui; lo leggono anche
// l'import, l'export, la striscia e l'avviso 4.2. Lo stato e' uno solo: i contenuti veri messi da parte. Se ci sono,
// in memoria ci sono i dati di prova.

/// Lo stato «dati di prova», di sola lettura per le schermate: lo cambia solo `CatalogPersistence` (`begin`, `end`).
/// Un oggetto a parte dal negozio: la striscia osserva solo lui, e non si ridisegna a ogni cambio del catalogo.
@MainActor
final class CatalogTestDataState: ObservableObject {
    /// I contenuti veri com'erano in memoria (canzoni, scalette, basi; anche una modifica non ancora salvata) quando
    /// sono arrivati i dati di prova. nil: in memoria ci sono i dati veri.
    @Published private(set) var setAside: CatalogContents?

    init() {}

    /// In memoria ci sono i dati di prova.
    var isLoaded: Bool { setAside != nil }

    /// Arrivano i dati di prova: i contenuti veri si mettono da parte una volta sola. Con dati di prova gia' in
    /// memoria restano quelli di prima: mai i dati di prova messi da parte come veri.
    func begin(real contents: CatalogContents) {
        guard setAside == nil else { return }
        setAside = contents
    }

    /// Il ritorno ai dati veri: rende i contenuti messi da parte e li dimentica.
    func end() -> CatalogContents? {
        let contents = setAside
        setAside = nil
        return contents
    }
}

// MARK: - La striscia (CD006 _3, 4.1; il foglio, A1)

/// I posti dell'app dove la striscia si puo' vedere o no.
enum TestDataStripPlace: String, CaseIterable, Sendable {
    case home
    case qStage
    case qLiveShows
    case qLiveDetail
    case debugCover
    case appSheet     // i fogli dell'app: import, backup, Settings, Debug
    case player       // la Vista LIVE: Solo, Direttore, Follower
}

enum TestDataStripRule {
    /// La striscia c'e' finche' ci sono i dati di prova, su ogni schermo fuori dal player. Nel player mai (Mauro,
    /// 29/11, 137 «B»).
    static func isShown(hasTestData: Bool, on place: TestDataStripPlace) -> Bool {
        hasTestData && place != .player
    }
}

/// I testi e l'icona della striscia (CD006 _3, 4.1).
enum TestDataStripText {
    static let iconName = "testtube.2"
    static let label = "Test data \u{00B7} not saved"
    static let backButton = CatalogText.backToMyData
}
