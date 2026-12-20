import SwiftUI
import UIKit
import os

// === A467 SEGUITO 6 (19/12/2026; seguito 6, 2.2 e 2.3; CD017 §2-§4) — LA BARRA «DONE», PEZZO DELLA TASTIERA ===
// Quello che in Q-Live › Shows sta attaccato alla tastiera: la barra «Done», sopra di lei la sfumatura della lista, e
// sotto, fino in fondo allo schermo, il colore del fondo (dietro la tastiera ferma si vede il fondo, non le schede:
// CD017 §3). Le tre cose non stanno nella disposizione di SwiftUI: sono viste di UIKit legate con un vincolo alla guida
// della tastiera (`UIView.keyboardLayoutGuide`, iOS 15.0+,
// https://developer.apple.com/documentation/uikit/uiview/keyboardlayoutguide: «A layout guide that tracks the keyboard's
// position in your app's layout»). Le muove UIKit insieme alla tastiera, in apertura, in chiusura e mentre la tastiera
// segue il dito: «The guide matches keyboard animations, like bring up and dismiss, and it follows height changes too»
// (WWDC21, https://developer.apple.com/videos/play/wwdc2021/10259/); «the keyboard layout guide follows the keyboard
// when it's onscreen and docked […] Finally, the guide will track any keyboard dismiss gestures once the touch point
// intersects with the guide» (WWDC23, https://developer.apple.com/videos/play/wwdc2023/10281/). Qui nessun tempo,
// nessuna curva, nessuna posizione calcolata a mano: solo il vincolo.
// Perche' non lo spazio della tastiera di SwiftUI, come prima: 1) alla chiusura spostava la lista e il movimento
// restava attaccato al suo ritaglio (la fascia scura dei video del 19/12, build #984-#986); 2) sull'iPad della prova
// non segue la tastiera mentre il dito la tira giu' (video del 19/12 16:26: la tastiera scende, barra e lista no).
// La barra e' la stessa vista SwiftUI di prima (`QLiveShowsView.keyboardDoneBar`), ospitata cosi' com'e'
// (`UIHostingController`, iOS 13.0+, https://developer.apple.com/documentation/swiftui/uihostingcontroller: «embedding
// it as a child view controller in your interface»): il disegno non cambia.
// ⚠️ CORRETTO A467 seguito 6 — prima: la barra era un `safeAreaInset(edge: .bottom)` della schermata e la sfumatura un
// disegno sopra la lista (UI/QLive/QLiveShowsView.swift).

/// Che cosa la copertura dice alla schermata.
struct QLiveKeyboardState: Equatable {
    /// La tastiera e' a schermo, attaccata al fondo: ferma, in movimento o dietro il dito. Falso anche con una tastiera
    /// fisica, o staccata dal fondo (iPad): la guida li tratta come una tastiera che non c'e'.
    var isUp = false
    /// A tastiera ferma e aperta: i punti che tastiera e barra «Done» coprono sopra il fondo dell'area sicura
    /// (iPhone 13: 810 − 470 = 340). Serve alla lista per poter scorrere fin sopra la barra.
    var covered: CGFloat = 0
}

/// La copertura nella schermata. Occupa il posto che la schermata le da' (il blocco della lista, fino in fondo allo
/// schermo) e lascia passare i tocchi, salvo sulla barra.
struct QLiveKeyboardCover<Content: View>: UIViewControllerRepresentable {
    /// Il campo di ricerca ha il cursore: senza, la copertura non si vede mai.
    let isActive: Bool
    /// Il bordo alto di questa vista nello spazio dello schermo: le misure che arrivano da SwiftUI sono in quello
    /// spazio.
    let top: CGFloat
    /// Il fondo del contenuto della lista nello spazio dello schermo (−∞ senza misura): decide l'altezza della sfumatura.
    let listContentBottom: CGFloat
    let barHeight: CGFloat
    let backdrop: Color
    let onChange: (QLiveKeyboardState) -> Void
    /// La sfumatura (alta quanto resta) sopra la barra «Done».
    @ViewBuilder let content: () -> Content

    func makeUIViewController(context: Context) -> QLiveKeyboardCoverController {
        QLiveKeyboardCoverController(barHeight: barHeight, backdrop: UIColor(backdrop))
    }

    // «SwiftUI calls this method for any changes affecting the corresponding UIKit view controller»
    // (https://developer.apple.com/documentation/swiftui/uiviewcontrollerrepresentable/updateuiviewcontroller(_:context:),
    // iOS 13.0+): a ogni passo dello scorrimento, perche' cambia `listContentBottom`.
    func updateUIViewController(_ controller: QLiveKeyboardCoverController, context: Context) {
        controller.update(content: AnyView(content()), isActive: isActive, top: top,
                          listContentBottom: listContentBottom, onChange: onChange)
    }
}

/// Il contenitore di UIKit: tiene barra, sfumatura e fondo sulla guida della tastiera e dice alla schermata se la
/// tastiera c'e'.
final class QLiveKeyboardCoverController: UIViewController {
    private let barHeight: CGFloat
    private let host: UIHostingController<AnyView>
    private let backdrop: UIView
    private var hostHeight: NSLayoutConstraint?

    private var isActive = false
    private var top: CGFloat = 0
    private var listContentBottom: CGFloat = -.infinity
    private var onChange: ((QLiveKeyboardState) -> Void)?

    /// L'ultima misura, e l'ultima consegnata alla schermata.
    private var measured = QLiveKeyboardState()
    private var delivered = QLiveKeyboardState()
    private var deliveryPending = false
    /// iOS ha annunciato una tastiera ferma o in arrivo: alla prossima disposizione si rimisura `covered`.
    private var restNeedsMeasure = false
    /// La tastiera ha finito di aprirsi: alla prossima disposizione le righe «A467-S3» nel registro.
    private var restNeedsLog = false
    private var loggedGuideTop: CGFloat = -1
    private var loggedShown = false

    init(barHeight: CGFloat, backdrop backdropColor: UIColor) {
        self.barHeight = barHeight
        self.host = UIHostingController(rootView: AnyView(EmptyView()))
        self.backdrop = UIView()
        super.init(nibName: nil, bundle: nil)
        backdrop.backgroundColor = backdropColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("QLiveKeyboardCoverController nasce solo dal codice")
    }

    override func loadView() {
        let cover = QLiveKeyboardCoverView()
        cover.backgroundColor = .clear
        cover.touchArea = { [weak self] in self?.barFrame ?? .null }
        view = cover
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        backdrop.translatesAutoresizingMaskIntoConstraints = false
        backdrop.isUserInteractionEnabled = false
        backdrop.isHidden = true
        view.addSubview(backdrop)

        // «This relationship is necessary when embedding the child view controller's view into the current view
        // controller's content» (https://developer.apple.com/documentation/uikit/uiviewcontroller/addchild(_:), iOS 5.0+).
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        host.view.backgroundColor = .clear
        host.view.isHidden = true
        view.addSubview(host.view)
        host.didMove(toParent: self)

        let guide = view.keyboardLayoutGuide
        // Da iOS 17, senza tastiera la guida sta sul fondo della vista e non sul fondo dell'area sicura («Set to false to
        // tie the layout guide to the bottomAnchor of the view instead», `usesBottomSafeArea`, iOS 17.0+,
        // https://developer.apple.com/documentation/uikit/uikeyboardlayoutguide/usesbottomsafearea): la barra entra ed
        // esce dal fondo dello schermo attaccata alla tastiera, senza fermarsi 34 punti prima. Su iOS 16, il minimo del
        // progetto (ios_app/project.yml), la proprieta' non c'e': la guida si ferma sul fondo dell'area sicura e li' la
        // barra sparisce (`measure`).
        if #available(iOS 17.0, *) {
            guide.usesBottomSafeArea = false
        }
        let height = host.view.heightAnchor.constraint(equalToConstant: barHeight)
        hostHeight = height
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            host.view.bottomAnchor.constraint(equalTo: guide.topAnchor),
            height,
            backdrop.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backdrop.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backdrop.topAnchor.constraint(equalTo: guide.topAnchor),
            backdrop.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Gli avvisi servono solo a sapere quando la tastiera e' ferma (o sta arrivando alla sua altezza): mentre segue il
        // dito iOS non ne manda. Nessuna misura viene dal loro contenuto.
        let center = NotificationCenter.default
        for name in [UIResponder.keyboardWillShowNotification, UIResponder.keyboardDidShowNotification,
                     UIResponder.keyboardDidChangeFrameNotification] {
            center.addObserver(self, selector: #selector(keyboardSettled(_:)), name: name, object: nil)
        }
    }

    func update(content: AnyView, isActive: Bool, top: CGFloat, listContentBottom: CGFloat,
                onChange: @escaping (QLiveKeyboardState) -> Void) {
        host.rootView = content
        self.onChange = onChange
        guard isActive != self.isActive || top != self.top || listContentBottom != self.listContentBottom else { return }
        self.isActive = isActive
        self.top = top
        self.listContentBottom = listContentBottom
        viewIfLoaded?.setNeedsLayout()
    }

    @objc private func keyboardSettled(_ note: Notification) {
        restNeedsMeasure = true
        if note.name == UIResponder.keyboardDidShowNotification {
            restNeedsLog = true
        }
        viewIfLoaded?.setNeedsLayout()
    }

    // La guida ha una misura valida quando la vista si dispone («This property contains a valid CGRect value by the time
    // its owning view's layoutSubviews() method is called»,
    // https://developer.apple.com/documentation/uikit/uilayoutguide/layoutframe, iOS 9.0+).
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        measure()
    }

    /// La barra nello spazio di questa vista: il solo posto dove la copertura prende i tocchi.
    private var barFrame: CGRect {
        guard isViewLoaded, !host.view.isHidden else { return .null }
        let frame = host.view.frame
        return CGRect(x: frame.minX, y: frame.maxY - barHeight, width: frame.width, height: barHeight)
    }

    private func measure() {
        guard view.window != nil, view.bounds.height > 0 else { return }
        let guideTop = view.keyboardLayoutGuide.layoutFrame.minY
        let safeBottom = view.bounds.maxY - view.safeAreaInsets.bottom
        // Dove sta la guida quando la tastiera non c'e' (`viewDidLoad`).
        let restingTop: CGFloat
        if #available(iOS 17.0, *) {
            restingTop = view.bounds.maxY
        } else {
            restingTop = safeBottom
        }
        let isUp = guideTop < restingTop - 0.5
        let barTop = guideTop - barHeight

        // La sfumatura: la regola di sempre (`ListContinuesBelow`, Models), col bordo alto della barra come fondo della
        // parte che si vede. Si ricalcola a ogni disposizione, quindi anche mentre la barra scende col dito.
        let fade = CGFloat(ListContinuesBelow.fadeHeight(contentBottom: Double(listContentBottom - top),
                                                         viewportBottom: Double(barTop)) ?? 0)
        if let hostHeight, abs(hostHeight.constant - (barHeight + fade)) > 0.01 {
            hostHeight.constant = barHeight + fade
        }

        // La barra «Done» senza tastiera sotto non si vede mai (CD017 §4), e quando la tastiera comincia a chiudersi va
        // via al primo fotogramma (CD017 §2): alla chiusura la guida ha subito la misura finale, e `isHidden` non e' un
        // movimento («A hidden view disappears from its window»,
        // https://developer.apple.com/documentation/uikit/uiview/ishidden).
        let shown = isActive && isUp
        if host.view.isHidden == shown {
            host.view.isHidden = !shown
            backdrop.isHidden = !shown
        }

        // `covered` si misura quando la tastiera arriva e quando iOS la annuncia ferma: mentre segue il dito resta
        // quella di tastiera aperta.
        if isUp, !measured.isUp || restNeedsMeasure {
            measured.covered = max(0, safeBottom - barTop)
        }
        measured.isUp = isUp
        restNeedsMeasure = false

        // Seguito 6, 2.3 a e 2.6 — nel registro il bordo alto della guida a ogni disposizione in cui cambia: mentre la
        // tastiera segue il dito, una riga per fotogramma se iOS da' all'app la posizione; nessuna se non la da'.
        if abs(guideTop - loggedGuideTop) > 0.05 || shown != loggedShown {
            loggedGuideTop = guideTop
            loggedShown = shown
            os_log("[Q-BEATS][A467-S6] guida-tastiera alto:%.1f su:%{public}@ barra:%{public}@", log: .default,
                   type: .default, Double(top + guideTop), isUp ? "si" : "no", shown ? "si" : "no")
        }
        // Seguito 3, 2.1 c — le posizioni finali a tastiera aperta, come prima: il bordo alto della barra e il fondo
        // della sfumatura devono essere lo stesso numero (iPhone 13: 470.0; iPad della prova: 714.0).
        if restNeedsLog {
            restNeedsLog = false
            if shown {
                os_log("[Q-BEATS][A467-S3] barra-Done bordo-alto:%.1f", log: .default, type: .default,
                       Double(top + barTop))
                os_log("[Q-BEATS][A467-S3] sfumatura tastiera:aperta fondo:%.1f altezza:%.1f", log: .default,
                       type: .default, Double(top + barTop), Double(fade))
            }
        }
        deliver()
    }

    /// Dice alla schermata che cosa e' cambiato, un giro dopo: la disposizione puo' avvenire dentro il blocco in cui iOS
    /// muove la tastiera, e quello che la schermata cambia li' dentro si muoverebbe con lei (e' la fascia scura delle
    /// build #984-#986). Un giro dopo il blocco e' chiuso, e la schermata cambia di colpo.
    /// A467 SEGUITO 8 (20/12/2026; seguito 8, 2.1) — misurato sui fotogrammi della #989 (e della #988): «di colpo» vale
    /// per la linea e il tondo, che spariscono in un fotogramma; il riquadro della lista invece cresce in piu'
    /// fotogrammi mentre la tastiera sale (il suo ritaglio in basso a 704, poi a 721, verso 810). Una scheda che la
    /// lista creava in quel tratto nasceva dentro il movimento della tastiera: era la scheda volante. Ora la lista le ha
    /// tutte dalla nascita (UI/QLive/QLiveShowsView.swift, `showList`). Il giro in piu' resta: senza, torna la fascia.
    private func deliver() {
        guard measured != delivered, !deliveryPending else { return }
        deliveryPending = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.deliveryPending = false
            guard self.measured != self.delivered else { return }
            self.delivered = self.measured
            os_log("[Q-BEATS][A467-S6] stato-tastiera su:%{public}@ coperto:%.1f", log: .default, type: .default,
                   self.measured.isUp ? "si" : "no", Double(self.measured.covered))
            self.onChange?(self.measured)
        }
    }
}

/// La vista della copertura: prende i tocchi solo sulla barra. Fuori, `point(inside:with:)` risponde no e
/// `hitTest(_:with:)` salta tutto il ramo («If a view doesn't contain the point, this method ignores its branch of the
/// view hierarchy», https://developer.apple.com/documentation/uikit/uiview/hittest(_:with:)): i tocchi arrivano alla
/// lista e al resto della schermata, che stanno sotto.
private final class QLiveKeyboardCoverView: UIView {
    var touchArea: () -> CGRect = { .null }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        touchArea().contains(point)
    }
}
