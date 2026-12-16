import SwiftUI
import UIKit
import Combine

// === A448 · FASE 1, MANDATO 3 (03/12/2026) — LA SCHEDA SOPRA QUALUNQUE SCHERMO ===
// La scheda sta in una finestra sua, al livello degli avvisi. Perche' sta sopra la copertura del Debug e i fogli: quelli
// vivono nella finestra dell'app, e «All windows assigned to the same window level appear in front of (or behind) all
// windows assigned to a different window level»
// (https://developer.apple.com/documentation/uikit/uiwindow/windowlevel); il livello degli avvisi e' «The level for an
// alert view. Windows at this level appear on top of the status bar»
// (https://developer.apple.com/documentation/uikit/uiwindow/level/alert).
// La finestra diventa quella chiave: «The key window receives keyboard and other non-touch related events»
// (https://developer.apple.com/documentation/uikit/uiwindow/makekey()), cosi' una tastiera aperta sotto non riceve piu'
// niente; chiuso l'avviso torna chiave quella di prima.

/// Mostra e toglie la finestra con una scheda.
@MainActor
final class AlertCardWindow {
    private var window: UIWindow?
    private weak var previousKeyWindow: UIWindow?

    /// Rende falso se non c'e' ancora una scena su cui mostrarla.
    func show(_ content: AlertCardContent, onButton: @escaping (Int) -> Void) -> Bool {
        hide()
        guard let scene = Self.scene() else { return false }
        previousKeyWindow = scene.keyWindow
        let host = UIHostingController(rootView: AlertCardView(content: content, onButton: onButton))
        host.view.backgroundColor = .clear
        let card = UIWindow(windowScene: scene)
        card.windowLevel = .alert
        card.backgroundColor = .clear
        card.accessibilityViewIsModal = true
        card.rootViewController = host
        card.makeKeyAndVisible()
        window = card
        // VoiceOver va sulla scheda («for VoiceOver to move to after processing the notification»,
        // https://developer.apple.com/documentation/uikit/uiaccessibility/notification/screenchanged).
        UIAccessibility.post(notification: .screenChanged, argument: host.view)
        return true
    }

    func hide() {
        guard let card = window else { return }
        window = nil
        card.isHidden = true
        // La scheda si smonta al giro dopo: `hide` puo' arrivare dall'azione di un suo tasto.
        Task { @MainActor in card.rootViewController = nil }
        previousKeyWindow?.makeKey()
        previousKeyWindow = nil
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }

    private static func scene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first { $0.activationState == .foregroundActive }
            ?? scenes.first { $0.activationState == .foregroundInactive }
    }
}

/// Il solo presentatore degli avvisi del catalogo: mostra quello che la fila dice (`CatalogAlertQueue.visible`), uno alla
/// volta. Ascolta la fila direttamente, non attraverso il disegno di una vista: sotto una copertura a tutto schermo la
/// radice non e' nella finestra, e che SwiftUI continui ad aggiornarla li' e' non misurato. Un avviso esce dalla fila solo
/// col suo tasto.
@MainActor
final class CatalogAlertPresenter {
    static let shared = CatalogAlertPresenter()

    private let card = AlertCardWindow()
    private var queueSubscription: AnyCancellable?
    private var sceneSubscription: AnyCancellable?
    private var wanted: CatalogAlertItem?
    private var shownID: UUID?

    private init() {}

    func start() {
        guard queueSubscription == nil else { return }
        // Il valore che arriva e' quello nuovo («visible» sta ancora cambiando): si usa lui, non la proprieta'.
        queueSubscription = QBeatsStore.shared.alerts.$visible.sink { [weak self] item in
            self?.update(item)
        }
        // All'avvio la scena puo' non essere ancora davanti: si riprova quando lo diventa.
        sceneSubscription = NotificationCenter.default.publisher(for: UIScene.didActivateNotification)
            .sink { [weak self] _ in self?.apply() }
    }

    private func update(_ item: CatalogAlertItem?) {
        wanted = item
        apply()
    }

    private func apply() {
        guard wanted?.id != shownID else { return }
        guard let item = wanted else {
            shownID = nil
            card.hide()
            return
        }
        let shown = card.show(item.card) { [weak self] index in self?.tapped(item, index) }
        shownID = shown ? item.id : nil
    }

    private func tapped(_ item: CatalogAlertItem, _ index: Int) {
        guard shownID == item.id, item.actions.indices.contains(index) else { return }
        let store = QBeatsStore.shared
        let action = item.actions[index]
        // Prima il ritorno e poi la chiusura: cosi' un 4.2 dietro questo non va a schermo in mezzo.
        if action == .backToMyData {
            store.returnToRealData()
        }
        store.alerts.confirm(item.id)
        // A464 (mandato A464, par. 2.1) — le strade di L1 e le loro conferme. Chiusa la scheda: «Restore from backup» apre
        // il selettore dei file, «Start new library» la conferma; nelle conferme «Restore» e «Start new library» fanno la
        // strada, «Cancel» la lascia stare. «Not now» fa quello che faceva «OK». Sul filo principale.
        switch action {
        case .restoreFromBackup:
            store.openRestorePicker(from: "L1")
            return
        case .startNewLibrary:
            store.askNewLibrary(from: "L1")
            return
        case .restore:
            if let prompt = item.restore {
                Task { @MainActor in await store.restoreLibrary(prompt.id) }
            }
            return
        case .confirmNewLibrary:
            Task { @MainActor in await store.startNewLibrary() }
            return
        case .cancel:
            if let prompt = item.restore {
                store.cancelRestore(prompt.id)
                return
            }
        case .ok, .backToMyData, .delete, .notNow:
            break
        }
        // A456 (mandato A456, par. 2.1, 2.2) — la conferma di una cancellazione: chiusa la scheda, «Delete» chiede la
        // cancellazione al negozio (dal cancello; un rifiuto lo dice l'avviso di oggi, dopo), «Cancel» la lascia stare.
        // Sul filo principale (questa classe e' @MainActor).
        guard let deletion = item.deletion else { return }
        switch action {
        case .delete:
            Task { @MainActor in await store.confirmDeletion(deletion.target) }
        case .cancel:
            store.cancelDeletion(deletion.target)
        case .ok, .backToMyData, .restoreFromBackup, .startNewLibrary, .notNow, .restore, .confirmNewLibrary:
            break
        }
    }
}
