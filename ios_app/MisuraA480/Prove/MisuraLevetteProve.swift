import UIKit
import XCTest

// A482 · MISURA, MAI SU MASTER. Le levette di «Export backup» mentre la tastiera si chiude: un caso per avvio, un tocco solo. Cade
// solo se lo strumento non funziona; che cosa fanno le levette lo dicono le righe «MISURA».
final class MisuraLevetteProve: XCTestCase {

    private struct Caso {
        let nome: String
        /// Le cose che cambiano insieme al fuoco (`MisuraLevetteScelte.cose`).
        var cose = "0"
        var condividi = false
        var cura = false
        var apre = false
        var tocco: @MainActor (XCUIApplication) -> XCUIElement? = { $0.buttons["Export"] }
    }

    // MARK: Lo strumento

    private var filoApp: String {
        (ProcessInfo.processInfo.environment["MISURA_FILE"] ?? NSTemporaryDirectory() + "misura.txt") + ".app"
    }

    private func stampa(_ riga: String) {
        let intera = "MISURA " + riga
        print(intera)
        guard let posto = ProcessInfo.processInfo.environment["MISURA_FILE"] else { return }
        let dati = Data((intera + "\n").utf8)
        if let file = FileHandle(forWritingAtPath: posto) {
            file.seekToEndOfFile()
            file.write(dati)
            file.closeFile()
        } else {
            _ = FileManager.default.createFile(atPath: posto, contents: dati)
        }
    }

    private func pausa(_ secondi: Double) {
        RunLoop.current.run(until: Date().addingTimeInterval(secondi))
    }

    private func guasto(_ testo: String) {
        stampa("STRUMENTO " + testo)
        XCTFail(testo)
    }

    @MainActor
    private func stato(_ app: XCUIApplication) -> String { app.staticTexts["stato"].label }

    @MainActor
    private func aspetta(_ secondi: Double, _ vero: @MainActor () -> Bool) -> Bool {
        let limite = Date().addingTimeInterval(secondi)
        while Date() < limite {
            if vero() { return true }
            pausa(0.2)
        }
        return vero()
    }

    private func intesta() {
        continueAfterFailure = true
        stampa("levette | iOS \(UIDevice.current.systemVersion) | "
               + (ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "?"))
    }

    /// Un avvio pulito, il cursore nel campo, «abc def» scritto, la tastiera aperta e ferma.
    @MainActor
    private func prepara(_ scelte: [String]) -> XCUIApplication? {
        try? FileManager.default.removeItem(atPath: filoApp)
        let app = XCUIApplication()
        app.launchArguments = ["-schermo", "levette", "-uscita", filoApp, "-AppleLanguages", "(en)", "-AppleLocale", "en_US"] + scelte
        app.launch()
        let campo = app.textFields.firstMatch
        guard campo.waitForExistence(timeout: 60) else {
            guasto("non trovo il campo")
            return nil
        }
        pausa(1)
        campo.tap()
        guard aspetta(10, { self.stato(app).hasPrefix("fuoco=true") }), app.keyboards.firstMatch.waitForExistence(timeout: 10) else {
            guasto("il campo non prende il fuoco o la tastiera non c'e': \(stato(app))")
            return nil
        }
        let avanti = app.buttons["Continue"]
        if avanti.exists { avanti.tap() }
        app.typeText("abc def")
        guard aspetta(10, { self.stato(app).contains("testo=[abc def]") }) else {
            guasto("le lettere non arrivano: \(stato(app))")
            return nil
        }
        pausa(1)
        guard stato(app).hasPrefix("fuoco=true cadute=0"), app.keyboards.firstMatch.exists else {
            guasto("prima del tocco non c'e' il fuoco o la tastiera: \(stato(app))")
            return nil
        }
        return app
    }

    @MainActor
    private func tocca(_ app: XCUIApplication, _ punto: CGPoint) {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: punto.x, dy: punto.y)).tap()
    }

    /// Lo spostamento piu' grande delle due levette, tolto quello del foglio; nil se la riga non si legge.
    private func mossa(_ riga: String) -> Double? {
        let numeri = riga.components(separatedBy: " ").filter { $0.hasPrefix("netto=") || $0.hasPrefix("dentro=") }
            .compactMap { Double($0.components(separatedBy: "=")[1]) }
        return numeri.count == 4 ? numeri.map { abs($0) }.max() : nil
    }

    /// `atteso`: le levette restano ferme; nil: si guarda e basta.
    @MainActor
    private func misura(_ caso: Caso, atteso: Bool?) {
        guard let app = prepara(["-cose", caso.cose, "-condividi", caso.condividi ? "si" : "no", "-torna", "3",
                                 "-cura", caso.cura ? "si" : "no", "-apre", caso.apre ? "si" : "no"]) else { return }
        guard let elemento = caso.tocco(app), elemento.exists else {
            guasto("non trovo che cosa toccare: \(caso.nome)")
            return
        }
        let riquadro = elemento.frame
        tocca(app, CGPoint(x: riquadro.midX, y: riquadro.midY))
        var letto = ""
        let arrivata = aspetta(90) {
            letto = (try? String(contentsOfFile: self.filoApp, encoding: .utf8)) ?? ""
            return letto.hasSuffix("FINE")
        }
        guard arrivata, let quanto = mossa(letto), !letto.contains("campioni=0") else {
            guasto("la misura non arriva: \(caso.nome): \(letto)")
            return
        }
        let ferme = quanto <= 1 && letto.components(separatedBy: "fuori=0").count == 3 && letto.contains("levette=2")
        stampa("\(caso.nome) | \(ferme ? "FERME" : "SI MUOVONO")\(atteso == nil || atteso == ferme ? "" : ", NON TORNA") | \(letto)")
        if let atteso { XCTAssertEqual(ferme, atteso, "non torna: \(caso.nome)") }
    }

    // MARK: La prova della cura (mandato A482, par. 5)

    /// Uno stato atteso, o una foto e una riga rossa.
    @MainActor
    private func controlla(_ che: String, _ vero: Bool, _ letto: String) {
        stampa("\(che) | \(letto) | \(vero ? "TORNA" : "NON TORNA")")
        if !vero {
            let allegato = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            allegato.name = "non torna, \(che)"
            allegato.lifetime = .keepAlways
            add(allegato)
            XCTFail("non torna: \(che)")
        }
    }

    @MainActor
    func testP1Levette() {
        intesta()
        misura(Caso(nome: "A, senza la cura", cose: "12345"), atteso: false)
        for giro in 1...3 { misura(Caso(nome: "A, con la cura, avvio \(giro)", cose: "12345", cura: true), atteso: true) }
        misura(Caso(nome: "A+, senza la cura", cose: "12345", condividi: true), atteso: false)
        misura(Caso(nome: "A+, con la cura", cose: "12345", condividi: true, cura: true), atteso: true)
    }

    /// A483: le levette di A482 restano ferme anche col tasto curato per l'anello.
    @MainActor
    func testP6ColTastoCurato() {
        intesta()
        misura(Caso(nome: "A, con la cura di A482 e il tasto curato di A483", cose: "12345", cura: true), atteso: true)
    }

    @MainActor
    func testP2AltriModi() {
        misura(Caso(nome: "E, con la cura, il tasto done", cura: true, tocco: {
            $0.keyboards.buttons.matching(NSPredicate(format: "label ==[c] 'done' OR identifier ==[c] 'done'")).firstMatch
        }), atteso: true)
        misura(Caso(nome: "E, con la cura, il titolo", cura: true, tocco: { $0.staticTexts["Export backup"] }), atteso: true)
        misura(Caso(nome: "E, con la cura, la levetta di App settings", cura: true, tocco: { $0.switches.element(boundBy: 0) }),
               atteso: true)
        misura(Caso(nome: "E, con la cura, la (i)", cura: true, tocco: {
            $0.buttons.matching(NSPredicate(format: "label CONTAINS 'more info'")).firstMatch
        }), atteso: true)
        // In piu': la riga «Songs» chiude la tastiera e apre una pagina, e li' cambia `.allowsHitTesting` su tutta la prima pagina.
        misura(Caso(nome: "(in piu') la riga Songs che apre la pagina, con la cura", cura: true, apre: true, tocco: {
            $0.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Songs'")).firstMatch
        }), atteso: nil)
    }

    /// «Al lavoro» niente risponde; tornato normale tutto risponde. Le guardie di BackupView nel banco non ci sono: un tocco che
    /// passa si conta. Con «1245» anche il campo e' senza la sua (`isLocked`): resta solo il velo.
    @MainActor
    func testP3AlLavoro() {
        for (cose, chi) in [("12345", "come nell'app"), ("1245", "(in piu') senza isLocked")] {
            guard let app = prepara(["-cose", cose, "-condividi", "no", "-torna", "30", "-contatocchi", "si", "-cura", "si"]) else {
                continue
            }
            let levetta = app.switches.element(boundBy: 0).frame
            let punti: [(String, CGPoint)] = [
                ("la levetta", CGPoint(x: levetta.maxX - 25, y: levetta.midY)),
                ("la riga Songs", mezzo(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Songs'")).firstMatch)),
                ("il campo", mezzo(app.textFields.firstMatch)),
                ("la x", mezzo(app.buttons["Clear name"])),
                ("Cancel", mezzo(app.buttons["Cancel"])),
                ("la (i)", mezzo(app.buttons.matching(NSPredicate(format: "label CONTAINS 'more info'")).firstMatch))
            ]
            let cancel = app.buttons["Cancel"].frame
            let export = mezzo(app.buttons["Export"])
            let fotoPrima = XCUIScreen.main.screenshot().image
            tocca(app, export)
            pausa(1)
            let fotoLavoro = XCUIScreen.main.screenshot().image
            for (_, punto) in punti { tocca(app, punto) }
            // In piu': lo scorrere resta.
            let da = app.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: levetta.minX - 60, dy: levetta.maxY + 60))
            da.press(forDuration: 0.05, thenDragTo: da.withOffset(CGVector(dx: 0, dy: -120)))
            pausa(1)
            let fermo = stato(app)
            controlla("al lavoro, \(chi), sei tocchi e uno scorrere",
                      fermo.hasPrefix("fuoco=false cadute=1 songs=0 shows=0 levetta=0 audio=0 info=0 export=1 cancel=0 "
                                      + "impostazioni=true testo=[abc def] lavoro=true tocchiLavoro=7 ")
                      && !fermo.hasSuffix("scorso=0"), fermo)
            if cose == "12345" { confronta(fotoPrima, fotoLavoro, cancel: cancel, largo: app.frame.width) }
            guard aspetta(60, { self.stato(app).contains("lavoro=false") }) else {
                guasto("il banco non torna normale: \(stato(app))")
                continue
            }
            let attesi = ["levetta=1 ", "songs=1 ", "fuoco=true ", "testo=[] ", "cancel=1 ", "info=1 "]
            for (i, (nome, punto)) in punti.enumerated() {
                tocca(app, punto)
                pausa(1)
                let dopo = stato(app)
                controlla("tornato normale, \(chi), \(nome)", dopo.contains(attesi[i]), dopo)
            }
        }
    }

    @MainActor
    private func mezzo(_ elemento: XCUIElement) -> CGPoint {
        let riquadro = elemento.frame
        return CGPoint(x: riquadro.midX, y: riquadro.midY)
    }

    /// I punti dell'immagine dentro un riquadro dello schermo.
    private func punti(_ foto: UIImage, _ riquadro: CGRect, largo: CGFloat) -> (CGImage, [UInt8])? {
        guard let intera = foto.cgImage else { return nil }
        let scala = CGFloat(intera.width) / largo
        let taglio = CGRect(x: riquadro.minX * scala, y: riquadro.minY * scala, width: riquadro.width * scala,
                            height: riquadro.height * scala).integral
        guard let pezzo = intera.cropping(to: taglio) else { return nil }
        var byte = [UInt8](repeating: 0, count: pezzo.width * pezzo.height * 4)
        let fatto = byte.withUnsafeMutableBytes { spazio -> Bool in
            guard let tela = CGContext(data: spazio.baseAddress, width: pezzo.width, height: pezzo.height, bitsPerComponent: 8,
                                       bytesPerRow: pezzo.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                       bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            tela.draw(pezzo, in: CGRect(x: 0, y: 0, width: pezzo.width, height: pezzo.height))
            return true
        }
        return fatto ? (pezzo, byte) : nil
    }

    /// «Cancel» prima e «al lavoro», punto per punto. Lo stesso riquadro spostato di un punto dice che il confronto vede.
    @MainActor
    private func confronta(_ prima: UIImage, _ dopo: UIImage, cancel: CGRect, largo: CGFloat) {
        func diversi(_ altra: UIImage, _ riquadro: CGRect, _ nome: String) -> (Int, Int, Int)? {
            guard let a = punti(prima, cancel, largo: largo), let b = punti(altra, riquadro, largo: largo), a.1.count == b.1.count else { return nil }
            for (quale, pezzo) in [("prima", a.0), ("l'altra", b.0)] {
                let allegato = XCTAttachment(image: UIImage(cgImage: pezzo))
                allegato.name = "\(nome), \(quale)"
                allegato.lifetime = .keepAlways
                add(allegato)
            }
            var quanti = 0, chiari = 0
            for i in stride(from: 0, to: a.1.count, by: 4) {
                if a.1[i] != b.1[i] || a.1[i + 1] != b.1[i + 1] || a.1[i + 2] != b.1[i + 2] { quanti += 1 }
                if a.1[i] > 100 { chiari += 1 }
            }
            return (quanti, chiari, a.1.count / 4)
        }
        guard let c = diversi(dopo, cancel, "Cancel"),
              let e = diversi(prima, cancel.offsetBy(dx: 1, dy: 0), "Cancel spostato di un punto") else {
            guasto("le foto non si leggono")
            return
        }
        controlla("la foto di Cancel", c.0 == 0 && c.1 > 50 && e.0 > 0,
                  "Cancel: \(c.0) punti diversi su \(c.2), \(c.1) chiari | controllo, spostata di un punto: \(e.0) diversi")
    }

    /// In piu': «al lavoro» lo scorrere resta come senza la cura.
    @MainActor
    func testP5Scorrere() {
        intesta()
        for cura in ["no", "si"] {
            guard let app = prepara(["-cose", "12345", "-condividi", "no", "-torna", "20", "-contatocchi", "si", "-cura", cura]) else {
                continue
            }
            let levetta = app.switches.element(boundBy: 0).frame
            tocca(app, mezzo(app.buttons["Export"]))
            pausa(2.5)
            let da = app.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: levetta.minX - 60, dy: levetta.maxY + 60))
            da.press(forDuration: 0.05, thenDragTo: da.withOffset(CGVector(dx: 0, dy: -120)))
            pausa(1)
            let dopo = stato(app)
            controlla("al lavoro, lo scorrere, cura \(cura)", dopo.contains("lavoro=true") && !dopo.hasSuffix("scorso=0"), dopo)
        }
    }

    /// Il tocco fuori dal campo di A481, con la cura montata e il foglio non «al lavoro».
    @MainActor
    func testP4FuoriDalCampo() {
        let posti: [(String, Bool, @MainActor (XCUIApplication) -> CGPoint)] = [
            ("il titolo", true, { self.mezzo($0.staticTexts["Export backup"]) }),
            ("la scritta App settings", true, { CGPoint(x: 70, y: $0.switches.element(boundBy: 0).frame.midY) }),
            ("il campo", false, { CGPoint(x: $0.textFields.firstMatch.frame.minX + 1, y: $0.textFields.firstMatch.frame.midY) }),
            ("la x", false, { self.mezzo($0.buttons["Clear name"]) })
        ]
        for (nome, chiude, dove) in posti {
            guard let app = prepara(["-cose", "12345", "-condividi", "no", "-torna", "3", "-cura", "si"]) else { continue }
            tocca(app, dove(app))
            pausa(2.5)
            let dopo = stato(app), aperta = app.keyboards.firstMatch.exists
            let gesti = "songs=0 shows=0 levetta=0 audio=0 info=0 export=0 cancel=0 impostazioni=true"
            controlla("fuori dal campo, con la cura, \(nome), atteso \(chiude ? "si chiude" : "resta")",
                      aperta != chiude && dopo.hasPrefix(chiude ? "fuoco=false cadute=1 " : "fuoco=true cadute=0 ")
                      && dopo.contains(gesti), "tastiera=\(aperta) \(dopo)")
        }
    }
}
