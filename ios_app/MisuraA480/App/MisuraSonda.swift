import SwiftUI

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
