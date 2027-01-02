import QuartzCore
import SwiftUI
import UIKit

// A483 · MISURA, MAI SU MASTER. L'anello del tasto in basso mentre la tastiera si chiude: le scelte dell'avvio, lo strumento, e la
// copia del tasto com'e' a master 6ab3bafc con le varianti del mandato A483, par. 2.4.
enum MisuraAnelloScelte {
    enum Variante: String {
        /// La copia e basta.
        case nessuna
        /// La copia con l'anello spostato apposta di 7 punti in giu': lo strumento deve leggere 7.
        case controllo
        case T1, T2, T3, T4, T5
    }

    private static func voce(_ nome: String) -> String { UserDefaults.standard.string(forKey: nome) ?? "" }

    /// Misura l'anello e non le levette.
    static let attivo = voce("strumento") == "anello"
    /// Monta la copia al posto di `BackupPageFooter`.
    static let copia = voce("copia") == "si"
    static let variante = Variante(rawValue: voce("variante")) ?? .nessuna
    static let ruolo: BackupPageButton.Role = voce("ruolo") == "quiet" ? .quiet : .primary
    static var titolo: String {
        if !voce("titolo").isEmpty { return voce("titolo") }
        return ruolo == .quiet ? "Restore from this backup" : BackupPageText.export
    }
    /// Il tasto spento, per le foto.
    static let spento = voce("spento") == "si"
    /// Per quanti secondi dal tocco si guarda.
    static let durata = Double(voce("durata")) ?? 2
    static let contaGiri = voce("contagiri") == "si"
}

// MARK: - Lo strumento

/// A ogni fotogramma legge i livelli che si vedono (`CALayer.presentation()`), dalla finestra in giu', e fra quelli che disegnano
/// riconosce per misura il fondo del tasto e il cerchio dell'anello. Un livello nato e non ancora consegnato allo schermo non si
/// conta. Mentre misura non pubblica niente.
@MainActor
final class MisuraAnelloStrumento: NSObject {
    static let unico = MisuraAnelloStrumento()

    private struct Pezzo {
        let classe: String
        let misura: CGSize
        let riquadro: CGRect
        let alfa: Double
        let colore: String

        var centro: CGPoint { CGPoint(x: riquadro.midX, y: riquadro.midY) }

        var scritto: String {
            let numeri = String(format: "%.1fx%.1f centro %.1f,%.1f alfa %.2f", Double(misura.width), Double(misura.height),
                                Double(centro.x), Double(centro.y), alfa)
            return classe + " " + numeri + (colore.isEmpty ? "" : " colore " + colore)
        }
    }

    private struct Fotogramma {
        let ms: Int
        let tasto: Pezzo?
        let anello: Pezzo?
        /// 0: la scritta non si vede.
        let scritta: Double

        var distanza: Double? {
            guard let tasto, let anello else { return nil }
            return Double(hypot(anello.centro.x - tasto.centro.x, anello.centro.y - tasto.centro.y))
        }
    }

    private(set) var misura = false
    private var giro = 0
    private var inizio = 0.0
    private var link: CADisplayLink?
    private var finestra: UIWindow?
    private var fotogrammi: [Fotogramma] = []
    private var ultimi: [Pezzo] = []
    private var tastiera: [String] = []
    private var anelliPrima = 0
    private var giri = 0
    private var giriPrima = 0

    override private init() {
        super.init()
        for (nome, scelta) in [(UIResponder.keyboardWillHideNotification, #selector(tastieraVia(_:))),
                               (UIResponder.keyboardDidHideNotification, #selector(tastieraGiu(_:)))] {
            NotificationCenter.default.addObserver(self, selector: scelta, name: nome, object: nil)
        }
    }

    /// Un ridisegno dentro il `TimelineView` della copia.
    func segnaGiro() { giri += 1 }

    /// I ridisegni in due secondi a tasto acceso e fermo.
    func contaDaFermo() {
        guard MisuraAnelloScelte.contaGiri else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            let prima = giri
            try? await Task.sleep(for: .seconds(2))
            scrivi("giriDaFermo=\(giri - prima) giriPrima=\(prima) FINE")
        }
    }

    /// Il tocco su «Export».
    func parti() {
        guard !misura, let trovata = Self.finestraDelFoglio() else { return }
        finestra = trovata
        misura = true
        giro += 1
        fotogrammi = []
        ultimi = []
        tastiera = []
        giriPrima = giri
        inizio = CACurrentMediaTime()
        let prima = leggi(0)
        anelliPrima = prima.anello == nil ? 0 : 1
        let nuovo = CADisplayLink(target: self, selector: #selector(batti))
        nuovo.add(to: .main, forMode: .common)
        link = nuovo
    }

    @objc private func batti() {
        let ms = Int((CACurrentMediaTime() - inizio) * 1000)
        fotogrammi.append(leggi(ms))
        if Double(ms) > MisuraAnelloScelte.durata * 1000 { finisci() }
    }

    private func leggi(_ ms: Int) -> Fotogramma {
        guard let finestra else { return Fotogramma(ms: ms, tasto: nil, anello: nil, scritta: 0) }
        var pezzi: [Pezzo] = []
        Self.visita(finestra.layer, .identity, 1, &pezzi)
        ultimi = pezzi
        let sf = finestra.bounds.width / 390
        let largo = finestra.bounds.width - 2 * BackupPageMetrics.side * sf
        let alto = max(BackupPageMetrics.minTouch, BackupPageMetrics.buttonHeight * sf)
        // Il tasto e' il piu' basso dei pezzi larghi e alti come lui.
        let larghi = pezzi.filter { abs($0.misura.width - largo) <= 1.5 && abs($0.misura.height - alto) <= 1.5 }
        guard let tasto = larghi.max(by: { $0.centro.y < $1.centro.y }) else {
            return Fotogramma(ms: ms, tasto: nil, anello: nil, scritta: 0)
        }
        let inMezzo = pezzi.filter { abs($0.centro.x - tasto.centro.x) <= 3 }
        // Il cerchio dell'anello, ovunque sia in altezza: il piu' largo dei pezzi quadrati della sua misura.
        let anello = inMezzo
            .filter { abs($0.misura.width - $0.misura.height) < 1.5 && abs($0.misura.width - BackupPageMetrics.spinnerSize * sf) <= 3.5 }
            .max(by: { $0.misura.width < $1.misura.width })
        var scritta = 0.0
        for uno in inMezzo where uno.misura.width > 35 && uno.misura.width < largo - 10 && uno.misura.height < alto - 5 {
            if abs(uno.centro.y - tasto.centro.y) < alto / 2 { scritta = max(scritta, uno.alfa) }
        }
        return Fotogramma(ms: ms, tasto: tasto, anello: anello, scritta: scritta)
    }

    private func finisci() {
        link?.invalidate()
        link = nil
        misura = false
        let conTasto = fotogrammi.filter { $0.tasto != nil }
        guard let primo = conTasto.first?.tasto, let ultimo = conTasto.last?.tasto else {
            scrivi("giro=\(giro) tasto=nessuno | pezzi " + ultimi.prefix(80).map(\.scritto).joined(separator: " ; ") + " FINE")
            return
        }
        let visti = fotogrammi.filter { $0.anello != nil }
        let lontani = visti.filter { ($0.distanza ?? 0) > 1 }
        let peggio = visti.max(by: { ($0.distanza ?? 0) < ($1.distanza ?? 0) })
        let fine = ultimo.centro.y
        // In discesa: prima che il tasto arrivi al suo punto piu' basso. In A+ dopo risale un poco, col foglio che iOS rimpicciolisce.
        let fondo = conTasto.compactMap { $0.tasto?.centro.y }.max() ?? fine
        let arrivato = conTasto.first(where: { ($0.tasto?.centro.y ?? 0) >= fondo - 1 })?.ms ?? 0
        let inDiscesa = visti.filter { $0.ms < arrivato }.count
        var tutto = 0, parte = 0
        for uno in visti {
            guard let t = uno.tasto?.riquadro.insetBy(dx: -0.5, dy: -0.5), let a = uno.anello?.riquadro else { continue }
            if !t.intersects(a) { tutto += 1 } else if !t.contains(a) { parte += 1 }
        }
        let senzaScritta = fotogrammi.first(where: { $0.tasto != nil && $0.scritta == 0 })?.ms
        let primoAnello = visti.first?.ms
        let vuoti = conTasto.filter { $0.scritta == 0 && $0.anello == nil }.count
        let scrittaSfuma = conTasto.filter { $0.scritta > 0.01 && $0.scritta < 0.69 }.count
        let anelloSfuma = visti.filter { ($0.anello?.alfa ?? 1) < 0.69 }.count
        let colori = Set(conTasto.compactMap { $0.tasto?.colore }).count
        let quandoSenza: String = senzaScritta.map { String($0) } ?? "mai"
        let quandoAnello: String = primoAnello.map { String($0) } ?? "mai"
        var quandoLontano = "mai"
        if let da = lontani.first?.ms, let a = lontani.last?.ms { quandoLontano = "da \(da) a \(a) ms" }
        var pezzi: [String] = []
        let persi = fotogrammi.count - conTasto.count
        pezzi.append("giro=\(giro) fotogrammi=\(fotogrammi.count) senzaTasto=\(persi) anelloPrima=\(anelliPrima)")
        pezzi.append(String(format: "tasto da y=%.1f a y=%.1f fondo=%.1f", Double(primo.centro.y), Double(fine), Double(fondo)))
        pezzi.append("senzaScritta=\(quandoSenza) primoAnello=\(quandoAnello) vuoti=\(vuoti)")
        pezzi.append("fotogrammiAnello=\(visti.count) inDiscesa=\(inDiscesa)")
        pezzi.append(String(format: "massima=%.1f a %d ms", peggio?.distanza ?? 0, peggio?.ms ?? 0))
        pezzi.append("oltre1=\(lontani.count) \(quandoLontano)")
        pezzi.append("fuoriTutto=\(tutto) fuoriParte=\(parte)")
        pezzi.append("scrittaSfuma=\(scrittaSfuma) anelloSfuma=\(anelloSfuma) colori=\(colori) giri=\(giri - giriPrima)")
        pezzi.append("tastiera " + (tastiera.isEmpty ? "-" : tastiera.joined(separator: " ")))
        pezzi.append("tasto: \(primo.scritto)")
        pezzi.append("anello: " + (visti.last?.anello?.scritto ?? "-"))
        // ms:tasto/anello/scritta, finche' qualcosa si muove.
        var serie: [String] = []
        for (i, uno) in fotogrammi.enumerated() where serie.count < 90 {
            let y = Double(uno.tasto?.centro.y ?? 0)
            let scorso = fotogrammi[max(0, i - 1)]
            let prima = Double(scorso.tasto?.centro.y ?? 0)
            let nuovo = (scorso.anello == nil) != (uno.anello == nil)
            guard i < 3 || abs(y - prima) > 0.05 || (uno.distanza ?? 0) > 1 || nuovo else { continue }
            var dove = "-"
            if let anello = uno.anello { dove = String(format: "%.1f", Double(anello.centro.y)) }
            serie.append(String(format: "%d:%.1f/", uno.ms, y) + dove + String(format: "/%.2f", uno.scritta))
        }
        pezzi.append("serie " + serie.joined(separator: " "))
        let vicini = ultimi.filter { ultimo.riquadro.insetBy(dx: 2, dy: 2).contains($0.centro) }
        pezzi.append("pezzi nel tasto alla fine " + vicini.prefix(12).map(\.scritto).joined(separator: " ; "))
        scrivi(pezzi.joined(separator: " | ") + " FINE")
        MisuraLevetteStrumento.unico.pubblica()
    }

    private func scrivi(_ testo: String) {
        try? testo.write(toFile: MisuraLevetteScelte.uscita, atomically: true, encoding: .utf8)
    }

    @objc private func tastieraVia(_ avviso: Notification) {
        guard misura else { return }
        tastiera.append("via=\(Int((CACurrentMediaTime() - inizio) * 1000)) ms")
    }

    @objc private func tastieraGiu(_ avviso: Notification) {
        guard misura else { return }
        tastiera.append("giu=\(Int((CACurrentMediaTime() - inizio) * 1000)) ms")
    }

    // MARK: I livelli

    /// La finestra con le levette: quella del foglio, non quella della tastiera.
    private static func finestraDelFoglio() -> UIWindow? {
        for scena in UIApplication.shared.connectedScenes {
            guard let scena = scena as? UIWindowScene else { continue }
            for una in scena.windows where haLevetta(una) { return una }
        }
        return nil
    }

    private static func haLevetta(_ vista: UIView) -> Bool {
        if vista is UISwitch { return true }
        for sotto in vista.subviews where haLevetta(sotto) { return true }
        return false
    }

    private static func visita(_ strato: CALayer, _ base: CGAffineTransform, _ alfa: Double, _ pezzi: inout [Pezzo]) {
        guard !strato.isHidden, let visto = strato.presentation() else { return }
        let quanto = alfa * Double(visto.opacity)
        guard quanto > 0.01 else { return }
        let limiti = visto.bounds
        let perno = visto.anchorPoint
        // Dalle coordinate del livello a quelle dello schermo.
        let su = CGAffineTransform(translationX: -limiti.minX - perno.x * limiti.width, y: -limiti.minY - perno.y * limiti.height)
            .concatenating(visto.affineTransform())
            .concatenating(CGAffineTransform(translationX: visto.position.x, y: visto.position.y))
            .concatenating(base)
        if disegna(strato, visto) {
            var suo = limiti
            if suo.isEmpty, let forma = strato as? CAShapeLayer, let linea = forma.path { suo = linea.boundingBox }
            let fondo = (visto as? CAShapeLayer)?.fillColor ?? visto.backgroundColor
            let colore = (fondo?.components ?? []).map { String(format: "%.2f", Double($0)) }.joined(separator: ",")
            pezzi.append(Pezzo(classe: String(String(describing: type(of: strato)).prefix(40)), misura: suo.size,
                               riquadro: suo.applying(su), alfa: quanto, colore: colore))
        }
        for figlio in strato.sublayers ?? [] { visita(figlio, su, quanto, &pezzi) }
    }

    private static func disegna(_ strato: CALayer, _ visto: CALayer) -> Bool {
        if strato.contents != nil { return true }
        if let fondo = visto.backgroundColor, fondo.alpha > 0 { return true }
        if visto.borderWidth > 0, let bordo = visto.borderColor, bordo.alpha > 0 { return true }
        if let forma = strato as? CAShapeLayer, forma.path != nil { return true }
        return false
    }
}

// MARK: - La copia del tasto

/// Copia di `BackupPageButton` a master 6ab3bafc. Senza varianti e' lui.
struct MisuraCopiaTasto: View {
    let title: String
    let role: BackupPageButton.Role
    let mode: BackupPageButton.Mode
    let sf: CGFloat
    let action: () -> Void

    private var variante: MisuraAnelloScelte.Variante { MisuraAnelloScelte.variante }

    var body: some View {
        Button(action: action) {
            switch variante {
            case .T3:
                etichetta
            case .T5:
                if #available(iOS 17.0, *) {
                    etichetta
                        .animation(nil, value: mode)
                        .geometryGroup()
                } else {
                    etichetta
                        .animation(nil, value: mode)
                }
            default:
                etichetta
                    .animation(nil, value: mode)
            }
        }
        .buttonStyle(BackupPagePressStyle())
        .disabled(mode != .on)
        .accessibilityLabel(Text(verbatim: title))
    }

    private var etichetta: some View {
        let shape = RoundedRectangle(cornerRadius: BackupPageMetrics.radius * sf, style: .continuous)
        return Text(title)
            .backupPageType(.button, sf: sf)
            .foregroundColor(mode == .off ? BackupPageColor.buttonOffText : QStageTheme.text)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .opacity(mode == .busy ? 0 : 1)
            .padding(.horizontal, BackupPageMetrics.buttonSide * sf)
            .padding(.vertical, BackupPageMetrics.buttonVertical * sf)
            .frame(maxWidth: .infinity, minHeight: max(BackupPageMetrics.minTouch, BackupPageMetrics.buttonHeight * sf))
            .background(shape.fill(fill))
            .overlay {
                if role == .quiet {
                    shape.strokeBorder(BackupPageColor.rule, lineWidth: BackupPageMetrics.hairline * sf)
                }
            }
            .overlay { anello }
            .contentShape(shape)
    }

    @ViewBuilder
    private var anello: some View {
        switch variante {
        case .T1:
            MisuraCopiaAnelloMontato(isOn: mode == .busy, sf: sf)
        case .T2:
            if mode == .busy { MisuraCopiaAnelloFermo(sf: sf) }
        case .controllo:
            if mode == .busy { MisuraCopiaAnello(sf: sf).offset(y: 7) }
        default:
            if mode == .busy { MisuraCopiaAnello(sf: sf) }
        }
    }

    private var fill: Color {
        switch role {
        case .primary: return mode == .off ? BackupPageColor.buttonOff : QStageTheme.blue
        case .quiet: return QStageTheme.surface
        }
    }
}

/// Copia di `BackupPageSpinner` a master.
private struct MisuraCopiaAnello: View {
    let sf: CGFloat

    var body: some View {
        TimelineView(.animation) { context in
            let _ = MisuraAnelloStrumento.unico.segnaGiro()
            MisuraCopiaCerchi(turn: context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1), sf: sf)
        }
        .frame(width: BackupPageMetrics.spinnerSize * sf, height: BackupPageMetrics.spinnerSize * sf)
        .accessibilityHidden(true)
    }
}

/// T1: sempre montato, si vede solo «al lavoro», e da fermo il `TimelineView` non gira.
private struct MisuraCopiaAnelloMontato: View {
    let isOn: Bool
    let sf: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !isOn)) { context in
            let _ = MisuraAnelloStrumento.unico.segnaGiro()
            MisuraCopiaCerchi(turn: context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1), sf: sf)
        }
        .frame(width: BackupPageMetrics.spinnerSize * sf, height: BackupPageMetrics.spinnerSize * sf)
        .opacity(isOn ? 1 : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// T2: montato come a master, senza `TimelineView`.
private struct MisuraCopiaAnelloFermo: View {
    let sf: CGFloat

    var body: some View {
        MisuraCopiaCerchi(turn: 0.125, sf: sf)
            .frame(width: BackupPageMetrics.spinnerSize * sf, height: BackupPageMetrics.spinnerSize * sf)
            .accessibilityHidden(true)
    }
}

/// Il disegno dentro l'anello, uguale in tutti i casi.
private struct MisuraCopiaCerchi: View {
    let turn: Double
    let sf: CGFloat

    var body: some View {
        let stroke = BackupPageMetrics.spinnerStroke * sf
        ZStack {
            Circle()
                .strokeBorder(BackupPageColor.spinnerRing, lineWidth: stroke)
            Circle()
                .trim(from: 0, to: 0.25)
                .stroke(Color.white, lineWidth: stroke)
                .padding(stroke / 2)
                .rotationEffect(.degrees(360 * turn - 135))
        }
    }
}

/// `BackupPageFooter` a master, col tasto vero o con la copia (`-copia si`).
struct MisuraPiede: View {
    let chiesto: BackupPageButton.Mode
    let safeBottom: CGFloat
    let isLow: Bool
    let keyboard: CGFloat
    let sf: CGFloat
    let action: () -> Void

    private var mode: BackupPageButton.Mode { MisuraAnelloScelte.spento ? .off : chiesto }

    var body: some View {
        if MisuraAnelloScelte.copia {
            let fromScreen = CGFloat(BackupSheetRules.buttonFromScreenBottom(sf: Double(sf), safeBottom: Double(safeBottom),
                                                                             isLow: isLow, keyboard: Double(keyboard)))
            let above = keyboard > 0 ? BackupPageMetrics.aboveButtonOnKeyboard : BackupPageMetrics.aboveButton
            MisuraCopiaTasto(title: MisuraAnelloScelte.titolo, role: MisuraAnelloScelte.ruolo, mode: mode, sf: sf, action: action)
                .padding(.horizontal, BackupPageMetrics.side * sf)
                .padding(.top, above * sf)
                .padding(.bottom, fromScreen - max(safeBottom, keyboard))
        } else {
            BackupPageFooter(title: MisuraAnelloScelte.titolo, role: MisuraAnelloScelte.ruolo, mode: mode, safeBottom: safeBottom,
                             isLow: isLow, keyboard: keyboard, sf: sf, action: action)
        }
    }
}

// MARK: - I tasti fermi, per le foto

struct MisuraTasti: View {
    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            VStack(spacing: 40) {
                tasto("Export", .primary, .on, sf)
                tasto("Import", .primary, .off, sf)
                tasto("Restore from this backup", .quiet, .on, sf)
            }
            .padding(.horizontal, BackupPageMetrics.side * sf)
            .padding(.top, 120)
        }
        .backupPageTextLimit()
        .background { QStageTheme.bg.ignoresSafeArea() }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func tasto(_ title: String, _ role: BackupPageButton.Role, _ mode: BackupPageButton.Mode, _ sf: CGFloat) -> some View {
        if MisuraAnelloScelte.copia {
            MisuraCopiaTasto(title: title, role: role, mode: mode, sf: sf) {}
        } else {
            BackupPageButton(title: title, role: role, mode: mode, sf: sf) {}
        }
    }
}
