import QuartzCore
import SwiftUI
import UIKit

// A480 · MISURA, MAI SU MASTER. La memoria della sonda: sta fuori dalle viste e non ne cambia lo stato. La mostra solo la
// striscia in cima (`MisuraStriscia`), quando la prova tocca «Leggi».
enum MisuraSonda {
    private struct Voce {
        let fase: String
        let punto: String
        let valore: String
        let prima: Int
        var ultima: Int
        var volte: Int
    }

    private static let lock = NSLock()
    private static var voci: [Voce] = []
    private static var fase = "prima"
    private static var zero = Date()
    private static var fuocoOra = false
    private static var cadute = 0
    private static var comparse = 0
    private static var scomparse = 0
    private static var testoOra = ""
    private static var passi: [String: Passo] = [:]
    private static var ordinePassi: [String] = []
    private static var tracce: [String] = []

    private struct Passo {
        var intermedi = 0
        var valori: [Double] = []
        var prima = 0
        var ultima = 0
    }

    private static func dentro(_ fai: () -> Void) {
        lock.lock()
        fai()
        lock.unlock()
    }

    private static func aggiungi(_ punto: String, _ valore: String) {
        let ms = Int(Date().timeIntervalSince(zero) * 1000)
        if let i = voci.firstIndex(where: { $0.fase == fase && $0.punto == punto && $0.valore == valore }) {
            voci[i].ultima = ms
            voci[i].volte += 1
        } else {
            voci.append(Voce(fase: fase, punto: punto, valore: valore, prima: ms, ultima: ms, volte: 1))
        }
    }

    // MARK: M2 e M3

    /// Legge l'animazione che arriva in quel punto e non la cambia.
    static func animazione(_ punto: String, _ transaction: Transaction) {
        let nome = transaction.animation.map { String(describing: $0) } ?? "nil"
        let pulito = nome.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: ";", with: ",")
        dentro { aggiungi(punto, "anim=" + pulito + (transaction.disablesAnimations ? " disablesAnimations" : "")) }
    }

    /// L'azione di un tasto e' partita: quello che si legge dopo sta in un'altra fase.
    static func azione(_ nome: String) {
        dentro {
            fase = "dopo " + nome
            aggiungi("AZIONE", nome)
        }
    }

    static func premuto(_ punto: String, _ isPressed: Bool) {
        dentro { aggiungi(punto, "isPressed=\(isPressed)") }
    }

    /// Un valore che va da 0 a 1 o da 1 a 0 insieme al disegno: se passa per i valori di mezzo il disegno sfuma, se no salta.
    static func passo(_ punto: String, _ valore: Double) {
        dentro {
            let chiave = fase + " | " + punto
            let ms = Int(Date().timeIntervalSince(zero) * 1000)
            if passi[chiave] == nil { ordinePassi.append(chiave) }
            var uno = passi[chiave] ?? Passo(prima: ms)
            if valore != 0 && valore != 1 { uno.intermedi += 1 }
            uno.valori.append(valore)
            uno.ultima = ms
            passi[chiave] = uno
        }
    }

    static func traccia(_ riga: String) { dentro { tracce.append(riga) } }

    // MARK: M1

    static func campoComparso() { dentro { comparse += 1 } }
    static func campoSparito() { dentro { scomparse += 1 } }
    static func testo(_ nuovo: String) { dentro { testoOra = nuovo } }
    static func fuoco(_ nuovo: Bool) {
        dentro {
            if fuocoOra && !nuovo { cadute += 1 }
            fuocoOra = nuovo
        }
    }

    // MARK: La striscia

    static func azzera() {
        dentro {
            voci = []
            passi = [:]
            ordinePassi = []
            tracce = []
            fase = "prima"
            zero = Date()
        }
    }

    static func lettura() -> String {
        var righe: [String] = []
        dentro {
            righe.append("fuoco=\(fuocoOra) cadute=\(cadute) comparse=\(comparse) scomparse=\(scomparse) testo=[\(testoOra)]")
            for v in voci {
                righe.append("\(v.fase) | \(v.punto) | \(v.valore) | volte=\(v.volte) ms=\(v.prima)-\(v.ultima)")
            }
        }
        dentro {
            for chiave in ordinePassi {
                guard let uno = passi[chiave] else { continue }
                righe.append("\(chiave) | passo intermedi=\(uno.intermedi) fine=\(uno.valori.last ?? -1) | ms=\(uno.prima)-\(uno.ultima)")
            }
            righe += tracce.map { "traccia | " + $0 }
        }
        return righe.joined(separator: " ; ")
    }
}

extension View {
    /// La sonda del par. 2.4: https://developer.apple.com/documentation/swiftui/view/transaction(_:), iOS 13.
    func misura(_ punto: String) -> some View {
        transaction { transaction in
            MisuraSonda.animazione(punto, transaction)
        }
    }
}

extension View {
    /// Sta piu' dentro di `misura`, nello stesso punto: dice se quello che si disegna li' passa per valori di mezzo.
    func misuraPasso(_ punto: String, _ valore: Double) -> some View {
        modifier(MisuraPasso(punto: punto, valore: valore))
    }

    /// Solo nello schermo «apertura»: una vista UIKit vuota dietro, per leggere la transazione quando nasce e dov'e' mentre
    /// la pagina si muove.
    @ViewBuilder
    func misuraPosto(_ punto: String) -> some View {
        if MisuraTraccia.attiva {
            background(MisuraPosto(punto: punto))
        } else {
            self
        }
    }
}

/// https://developer.apple.com/documentation/swiftui/geometryeffect, iOS 13: «An effect that changes the visual appearance of a
/// view, largely without changing its ancestors or descendants». Il valore serve per disegnare, quindi SwiftUI lo chiede a
/// ogni valore di mezzo; senza animazione una volta, col valore nuovo. La trasformazione e' l'identita': non si vede niente.
struct MisuraPasso: GeometryEffect {
    let punto: String
    var valore: Double

    var animatableData: Double {
        get { valore }
        set { valore = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        MisuraSonda.passo(punto, valore)
        return ProjectionTransform()
    }
}

/// `context.transaction`: https://developer.apple.com/documentation/swiftui/uiviewrepresentablecontext/transaction, iOS 13.
struct MisuraPosto: UIViewRepresentable {
    let punto: String

    func makeUIView(context: Context) -> UIView {
        MisuraSonda.animazione(punto + " nasce", context.transaction)
        let vista = UIView()
        vista.isUserInteractionEnabled = false
        MisuraTraccia.segui(punto, vista)
        return vista
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        MisuraSonda.animazione(punto + " aggiornata", context.transaction)
    }
}

/// Dov'e' la pagina e dov'e' la scritta di una riga, a ogni fotogramma per 0,6 s: se la riga stesse gia' al suo posto mentre la
/// pagina scorre, lo scarto fra le due non sarebbe costante.
@MainActor
enum MisuraTraccia {
    nonisolated static let attiva = UserDefaults.standard.string(forKey: "schermo") == "apertura"
    private static let riga = "riga[Misura A]"
    private static var viste: [String: UIView] = [:]
    private static var orologio: Orologio?

    static func segui(_ punto: String, _ vista: UIView) { viste[punto] = vista }

    static func parti() {
        orologio?.ferma()
        orologio = Orologio()
    }

    fileprivate static func x(_ punto: String) -> Double? {
        guard let vista = viste[punto], let finestra = vista.window else { return nil }
        let strato = vista.layer.presentation() ?? vista.layer
        let fondo = finestra.layer.presentation() ?? finestra.layer
        return Double(strato.convert(strato.bounds.origin, to: fondo).x)
    }

    @MainActor
    private final class Orologio: NSObject {
        private var link: CADisplayLink?
        private let inizio = CACurrentMediaTime()
        private var campioni: [(Int, Double, Double)] = []

        override init() {
            super.init()
            let nuovo = CADisplayLink(target: self, selector: #selector(batti))
            nuovo.add(to: .main, forMode: .common)
            link = nuovo
        }

        @objc private func batti() {
            let ms = Int((CACurrentMediaTime() - inizio) * 1000)
            if let pagina = MisuraTraccia.x("pagina"), let scritta = MisuraTraccia.x(MisuraTraccia.riga) {
                campioni.append((ms, pagina, scritta))
            }
            if ms > 600 { ferma() }
        }

        func ferma() {
            guard link != nil else { return }
            link?.invalidate()
            link = nil
            let scarti = campioni.map { $0.2 - $0.1 }
            MisuraSonda.traccia(String(format: "campioni=%d scarto riga-pagina min=%.1f max=%.1f", campioni.count,
                                       scarti.min() ?? -1, scarti.max() ?? -1))
            MisuraSonda.traccia("ms:pagina/riga " + campioni.filter { $0.0 < 400 }.map {
                String(format: "%d:%.0f/%.0f", $0.0, $0.1, $0.2)
            }.joined(separator: " "))
        }
    }
}

/// «Azzera», «Leggi» e la scritta con la lettura. Ha il suo stato: toccarla non ridisegna lo schermo misurato.
struct MisuraStriscia: View {
    @State private var numero = 0
    @State private var lettura = "#0"

    var body: some View {
        HStack(spacing: 16) {
            Button("Azzera") { MisuraSonda.azzera() }
                .accessibilityIdentifier("Azzera")
            Button("Leggi") {
                numero += 1
                lettura = "#\(numero) " + MisuraSonda.lettura() + " FINE"
            }
            .accessibilityIdentifier("Leggi")
            Text(verbatim: lettura)
                .font(.system(size: 9))
                .foregroundColor(.white)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("lettura")
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
    }
}
