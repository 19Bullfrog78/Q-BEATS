import UIKit
import XCTest

// A483 · MISURA, MAI SU MASTER. L'anello del tasto in basso mentre la tastiera si chiude: un caso per avvio. Cade se lo strumento
// non funziona o se un caso con un atteso non torna; che cosa fa l'anello lo dicono le righe «MISURA».
final class MisuraAnelloProve: XCTestCase {

    private struct Caso {
        let nome: String
        var copia = false
        var variante = "nessuna"
        var condividi = false
        /// Tastiera aperta al tocco; no: chiusa prima col tasto «done».
        var aperta = true
        var quiet = false
        /// Lo spostamento che lo strumento deve leggere in ogni fotogramma (il controllo).
        var spostato: Double?
        var titolo: String { quiet ? "Restore from this backup" : "Export" }
    }

    private enum Verdetto: String {
        case centrato = "CENTRATO", lontano = "LONTANO", nonDice = "NON DICE NIENTE"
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

    @MainActor
    private func guasto(_ testo: String) {
        stampa("STRUMENTO " + testo)
        let allegato = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        allegato.name = "guasto"
        allegato.lifetime = .keepAlways
        add(allegato)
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
        stampa("anello | iOS \(UIDevice.current.systemVersion) | "
               + (ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "?"))
    }

    private func letto() -> String { (try? String(contentsOfFile: filoApp, encoding: .utf8)) ?? "" }

    /// Il numero scritto dopo «chiave=».
    private func numero(_ chiave: String, _ riga: String) -> Double? {
        guard let posto = riga.range(of: chiave + "=") else { return nil }
        return Double(riga[posto.upperBound...].prefix { "0123456789.-".contains($0) })
    }

    @MainActor
    private func avvia(_ scelte: [String]) -> XCUIApplication {
        try? FileManager.default.removeItem(atPath: filoApp)
        let app = XCUIApplication()
        app.launchArguments = ["-uscita", filoApp, "-AppleLanguages", "(en)", "-AppleLocale", "en_US"] + scelte
        app.launch()
        return app
    }

    /// Il cursore nel campo e la tastiera aperta.
    @MainActor
    private func apri(_ app: XCUIApplication, scrivi: Bool) -> Bool {
        let campo = app.textFields.firstMatch
        guard campo.waitForExistence(timeout: 60) else {
            guasto("non trovo il campo")
            return false
        }
        pausa(1)
        campo.tap()
        guard aspetta(10, { self.stato(app).hasPrefix("fuoco=true") }), app.keyboards.firstMatch.waitForExistence(timeout: 10) else {
            guasto("il campo non prende il fuoco o la tastiera non c'e': \(stato(app))")
            return false
        }
        let avanti = app.buttons["Continue"]
        if avanti.exists { avanti.tap() }
        if scrivi {
            app.typeText("abc def")
            guard aspetta(10, { self.stato(app).contains("testo=[abc def]") }) else {
                guasto("le lettere non arrivano: \(stato(app))")
                return false
            }
        }
        pausa(1)
        guard stato(app).hasPrefix("fuoco=true"), app.keyboards.firstMatch.exists else {
            guasto("prima del tocco non c'e' il fuoco o la tastiera: \(stato(app))")
            return false
        }
        return true
    }

    /// Chiude la tastiera col suo tasto.
    @MainActor
    private func chiudi(_ app: XCUIApplication) -> Bool {
        app.keyboards.buttons.matching(NSPredicate(format: "label ==[c] 'done' OR identifier ==[c] 'done'")).firstMatch.tap()
        pausa(2)
        guard stato(app).hasPrefix("fuoco=false"), !app.keyboards.firstMatch.exists else {
            guasto("la tastiera non si chiude: \(stato(app))")
            return false
        }
        return true
    }

    private func scelte(_ caso: Caso, torna: String = "4") -> [String] {
        ["-schermo", "levette", "-strumento", "anello", "-cose", "12345", "-cura", "si", "-torna", torna,
         "-durata", caso.variante == "T4" ? "3.2" : "2", "-condividi", caso.condividi ? "si" : "no",
         "-copia", caso.copia ? "si" : "no", "-variante", caso.variante, "-ruolo", caso.quiet ? "quiet" : "primary"]
    }

    /// Un tocco sul tasto e la riga dello strumento.
    @MainActor
    private func toccaEleggi(_ app: XCUIApplication, _ caso: Caso, giro: Int, _ nome: String) -> Verdetto? {
        let tasto = app.buttons[caso.titolo]
        guard tasto.exists else {
            guasto("non trovo il tasto: \(nome)")
            return nil
        }
        let riquadro = tasto.frame
        let punto = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: riquadro.midX, dy: riquadro.midY))
        punto.tap()
        // Lo strumento scrive dopo la durata: se dopo 20 secondi non c'e' niente e il banco non e' «al lavoro», il tocco si e' perso (run
        // #204, simulatore inceppato). Niente e' cominciato: si ripete una volta, e si dice.
        if !aspetta(20, { self.letto().hasPrefix("giro=\(giro) ") }), stato(app).contains("export=\(giro - 1) ") {
            stampa("(tocco perso, ripetuto) \(nome)")
            punto.tap()
        }
        guard aspetta(90, { self.letto().hasPrefix("giro=\(giro) ") && self.letto().hasSuffix("FINE") }) else {
            guasto("la misura non arriva: \(nome): \(letto())")
            return nil
        }
        let riga = letto()
        guard let massima = numero("massima", riga), let visti = numero("fotogrammiAnello", riga),
              let discesa = numero("inDiscesa", riga), let prima = numero("anelloPrima", riga) else {
            guasto("lo strumento non riconosce il tasto: \(nome): \(riga)")
            return nil
        }
        var verdetto = Verdetto.centrato
        if massima > 1 {
            verdetto = .lontano
        } else if visti < 1 || (caso.aperta && discesa < 1) || prima > 0 {
            // Senza un fotogramma con l'anello mentre il tasto scende, o con un anello gia' li' prima del tocco, non si sa.
            verdetto = .nonDice
        }
        stampa("\(nome) | \(verdetto.rawValue) | \(riga)")
        return verdetto
    }

    @MainActor
    @discardableResult
    private func misura(_ caso: Caso, atteso: Verdetto? = nil) -> Verdetto? {
        let app = avvia(scelte(caso))
        guard apri(app, scrivi: true) else { return nil }
        if !caso.aperta { guard chiudi(app) else { return nil } }
        guard let verdetto = toccaEleggi(app, caso, giro: 1, caso.nome) else { return nil }
        if let spostato = caso.spostato {
            let quanto = numero("massima", letto()) ?? 0
            XCTAssertEqual(quanto, spostato, accuracy: 0.5, "il controllo dello strumento: \(caso.nome)")
        }
        if let atteso { XCTAssertEqual(verdetto, atteso, "non torna: \(caso.nome)") }
        return verdetto
    }

    // MARK: La causa (mandato A483, par. 2.4)

    @MainActor
    func testA1Causa() {
        intesta()
        for giro in 1...3 { misura(Caso(nome: "A, il tasto vero, avvio \(giro)")) }
        misura(Caso(nome: "P, il tasto vero a tastiera chiusa", aperta: false), atteso: .centrato)
        misura(Caso(nome: "(controllo) la copia a tastiera chiusa, anello spostato apposta di 7", copia: true, variante: "controllo",
                    aperta: false, spostato: 7))
        // Tre avvii per ogni caso, non uno: un avvio solo potrebbe tornare centrato per caso.
        for giro in 1...3 {
            misura(Caso(nome: "A, copia, avvio \(giro)", copia: true))
            for variante in ["T1", "T2", "T3", "T4", "T5"] {
                misura(Caso(nome: "\(variante), avvio \(giro)", copia: true, variante: variante))
            }
        }
    }

    /// I ridisegni del `TimelineView` in due secondi, a tasto acceso e fermo.
    @MainActor
    func testA2Giri() {
        for variante in ["nessuna", "T1"] {
            _ = avvia(["-schermo", "levette", "-strumento", "anello", "-cose", "12345", "-cura", "si", "-copia", "si",
                       "-variante", variante, "-contagiri", "si"])
            guard aspetta(60, { self.letto().hasSuffix("FINE") }) else {
                guasto("il conto dei giri non arriva: \(variante)")
                continue
            }
            stampa("giri da fermo, copia, variante \(variante) | \(letto())")
        }
    }

    // MARK: La prova della cura (mandato A483, par. 4, e seguito 1, par. 3)

    /// Il tasto vero curato: centrato, e l'anello c'e' dal primo fotogramma senza la scritta; la scritta e il fondo non sfumano.
    @MainActor
    private func curato(_ nome: String, _ riga: String) {
        let torna = numero("vuoti", riga) == 0 && numero("senzaScritta", riga) != nil
            && numero("senzaScritta", riga) == numero("primoAnello", riga) && numero("scrittaSfuma", riga) == 0
            && numero("anelloSfuma", riga) == 0 && numero("colori", riga) == 1
        stampa("di colpo, \(nome) | \(torna ? "TORNA" : "NON TORNA")")
        XCTAssertTrue(torna, "l'anello non compare di colpo, o qualcosa sfuma: \(nome)")
    }

    @MainActor
    func testB1Cura() {
        intesta()
        var fondi: [String: [Double]] = [:]
        for giro in 1...3 {
            let vero = Caso(nome: "A, il tasto curato, avvio \(giro)")
            if misura(vero, atteso: .centrato) != nil {
                curato(vero.nome, letto())
                fondi["curato", default: []].append(numero("fondo", letto()) ?? 0)
            }
            if misura(Caso(nome: "A, copia, senza la cura, avvio \(giro)", copia: true), atteso: .lontano) != nil {
                fondi["copia", default: []].append(numero("fondo", letto()) ?? 0)
            }
        }
        let tutti = fondi.values.flatMap { $0 }
        let scarto = (tutti.max() ?? 99) - (tutti.min() ?? 0)
        stampa("dove si ferma il tasto | curato \(fondi["curato"] ?? []) copia \(fondi["copia"] ?? []) | "
               + (tutti.count == 6 && scarto <= 1 ? "TORNA" : "NON TORNA"))
        XCTAssertTrue(tutti.count == 6 && scarto <= 1, "il tasto curato non si ferma dove si ferma la copia")
        for giro in 1...3 { misura(Caso(nome: "A+, il tasto curato, avvio \(giro)", condividi: true), atteso: .centrato) }
        for quiet in [false, true] {
            let caso = Caso(nome: "P, il tasto curato a tastiera chiusa" + (quiet ? ", .quiet" : ""), aperta: false, quiet: quiet)
            if misura(caso, atteso: .centrato) != nil { curato(caso.nome, letto()) }
        }
    }

    /// La P persa nella run #204, tre avvii.
    @MainActor
    func testB3Chiusa() {
        intesta()
        for giro in 1...3 {
            let caso = Caso(nome: "P, il tasto curato a tastiera chiusa, avvio \(giro)", aperta: false)
            if misura(caso, atteso: .centrato) != nil { curato(caso.nome, letto()) }
        }
    }

    /// Le foto nei posti dell'app: il tasto in basso nel foglio, coi titoli e i ruoli dei quattro posti che lo usano, curato e copia.
    @MainActor
    func testB4FotoNeiPosti() {
        intesta()
        let posti: [(nome: String, titolo: String, ruolo: String, spento: Bool, tastiera: Bool)] = [
            ("Export", "Export", "primary", false, false), ("Export, tastiera aperta", "Export", "primary", false, true),
            ("Import", "Import", "primary", false, false), ("Import spento", "Import", "primary", true, false),
            ("Restore from this backup", "Restore from this backup", "quiet", false, false), ("Close", "Close", "quiet", false, false)
        ]
        for posto in posti {
            var foto: [(UIImage, CGRect)] = []
            var largo: CGFloat = 0
            for copia in ["no", "si"] {
                let app = avvia(["-schermo", "levette", "-strumento", "anello", "-cose", "12345", "-cura", "si", "-copia", copia,
                                 "-titolo", posto.titolo, "-ruolo", posto.ruolo, "-spento", posto.spento ? "si" : "no"])
                guard app.buttons[posto.titolo].waitForExistence(timeout: 60) else {
                    guasto("non trovo il tasto: \(posto.nome)")
                    return
                }
                if posto.tastiera { guard apri(app, scrivi: false) else { return } }
                pausa(2)
                foto.append((XCUIScreen.main.screenshot().image, app.buttons[posto.titolo].frame))
                largo = app.frame.width
            }
            let riquadro = foto[0].1
            guard riquadro == foto[1].1, let quanti = diversi(foto[0].0, riquadro, foto[1].0, riquadro, largo: largo, posto.nome),
                  let mossi = diversi(foto[0].0, riquadro, foto[0].0, riquadro.offsetBy(dx: 1, dy: 0), largo: largo, nil) else {
                guasto("le foto non si leggono o il tasto non e' nello stesso posto: \(posto.nome): \(riquadro) \(foto[1].1)")
                continue
            }
            let dove = spostata(foto[0].0, foto[1].0, riquadro, largo: largo)
            let esito = quanti.0 == 0 && mossi.0 > 0 ? "TORNA" : "NON TORNA"
            stampa("foto nel foglio, \(posto.nome) | y \(riquadro.minY) alto \(riquadro.height) | \(quanti.0) punti diversi su "
                   + "\(quanti.1) | scritta curata: \(dove) | controllo, spostata di un punto: \(mossi.0) diversi | \(esito)")
        }
    }

    /// Di quanti pixel va spostata la scritta della copia per essere quella curata, guardando solo l'interno del tasto.
    private func spostata(_ curata: UIImage, _ copia: UIImage, _ riquadro: CGRect, largo: CGFloat) -> String {
        let scala = (copia.cgImage.map { CGFloat($0.width) } ?? largo) / largo
        let interno = riquadro.insetBy(dx: 30, dy: 13)
        let (x0, y0) = ((interno.minX * scala).rounded(), (interno.minY * scala).rounded())
        let (w, h) = ((interno.width * scala).rounded(), (interno.height * scala).rounded())
        // Un quarto di pixel dentro: `integral` rende sempre gli stessi pixel interi.
        func pezzo(_ dx: Int, _ dy: Int) -> CGRect {
            CGRect(x: (x0 - CGFloat(dx) + 0.25) / scala, y: (y0 - CGFloat(dy) + 0.25) / scala,
                   width: (w - 0.5) / scala, height: (h - 0.5) / scala)
        }
        guard let a = punti(curata, pezzo(0, 0), largo: largo) else { return "non si legge" }
        for (x, y) in [(0, 0), (0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)] {
            if let b = punti(copia, pezzo(x, y), largo: largo), a.1 == b.1 { return "spostata di \(x),\(y) pixel" }
        }
        return "diversa, non solo spostata"
    }

    /// Tornato normale: niente anello, la scritta com'era; poi un secondo «Export» a tastiera aperta.
    @MainActor
    func testB2Ritorno() {
        let caso = Caso(nome: "il primo Export")
        let app = avvia(scelte(caso, torna: "6"))
        let tasto = app.buttons["Export"]
        guard tasto.waitForExistence(timeout: 60) else {
            guasto("non trovo Export")
            return
        }
        pausa(2)
        let posto = tasto.frame, largo = app.frame.width
        let prima = XCUIScreen.main.screenshot().image
        guard apri(app, scrivi: true), toccaEleggi(app, caso, giro: 1, caso.nome) == .centrato else {
            guasto("il primo Export non e' centrato o non si legge")
            return
        }
        let alLavoro = XCUIScreen.main.screenshot().image
        guard aspetta(60, { self.stato(app).contains("lavoro=false") }) else {
            guasto("il banco non torna normale: \(stato(app))")
            return
        }
        pausa(1)
        let dopo = XCUIScreen.main.screenshot().image
        guard let quanti = diversi(prima, posto, dopo, posto, largo: largo, "tornato normale"),
              let vede = diversi(prima, posto, alLavoro, posto, largo: largo, "al lavoro") else {
            guasto("le foto del ritorno non si leggono")
            return
        }
        let torna = quanti.0 == 0 && vede.0 > 0 && tasto.frame == posto
        stampa("tornato normale, il tasto come prima del tocco | \(quanti.0) punti diversi su \(quanti.1) | controllo, al lavoro: "
               + "\(vede.0) diversi | \(torna ? "TORNA" : "NON TORNA")")
        XCTAssertTrue(torna, "tornato normale il tasto non e' quello di prima")
        let secondo = "il secondo Export a tastiera aperta"
        guard apri(app, scrivi: false) else { return }
        XCTAssertEqual(toccaEleggi(app, caso, giro: 2, secondo), .centrato, "non torna: \(secondo)")
        curato(secondo, letto())
    }

    // MARK: Le foto

    /// Il tasto acceso, spento e `.quiet`: vero e copia, punto per punto.
    @MainActor
    func testA3Foto() {
        var foto: [(UIImage, [CGRect], CGFloat)] = []
        let titoli = ["Export", "Import", "Restore from this backup"]
        for copia in ["no", "si"] {
            let app = avvia(["-schermo", "tasti", "-copia", copia])
            guard app.buttons["Export"].waitForExistence(timeout: 60) else {
                guasto("non trovo i tasti fermi")
                return
            }
            pausa(2)
            foto.append((XCUIScreen.main.screenshot().image, titoli.map { app.buttons[$0].frame }, app.frame.width))
        }
        for (i, titolo) in titoli.enumerated() {
            let posto = foto[0].1[i]
            guard let quanti = diversi(foto[0].0, posto, foto[1].0, posto, largo: foto[0].2, titolo),
                  let mossi = diversi(foto[0].0, posto, foto[0].0, posto.offsetBy(dx: 1, dy: 0), largo: foto[0].2, nil) else {
                guasto("le foto non si leggono: \(titolo)")
                continue
            }
            let torna = quanti.0 == 0 && mossi.0 > 0 && foto[1].1[i] == posto
            stampa("foto, \(titolo), vero e copia | \(quanti.0) punti diversi su \(quanti.1) | controllo, spostata di un punto: "
                   + "\(mossi.0) diversi | \(torna ? "TORNA" : "NON TORNA")")
            XCTAssertTrue(torna, "non torna la foto: \(titolo)")
        }
    }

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

    /// Quanti punti cambiano fra due riquadri, e quanti sono; col nome, i due pezzi restano fra i risultati.
    @MainActor
    private func diversi(_ prima: UIImage, _ uno: CGRect, _ dopo: UIImage, _ due: CGRect, largo: CGFloat,
                         _ nome: String?) -> (Int, Int)? {
        guard let a = punti(prima, uno, largo: largo), let b = punti(dopo, due, largo: largo), a.1.count == b.1.count else {
            return nil
        }
        if let nome {
            for (quale, pezzo) in [("prima", a.0), ("dopo", b.0)] {
                let allegato = XCTAttachment(image: UIImage(cgImage: pezzo))
                allegato.name = "\(nome), \(quale)"
                allegato.lifetime = .keepAlways
                add(allegato)
            }
        }
        var quanti = 0
        for i in stride(from: 0, to: a.1.count, by: 4)
        where a.1[i] != b.1[i] || a.1[i + 1] != b.1[i + 1] || a.1[i + 2] != b.1[i + 2] { quanti += 1 }
        return (quanti, a.1.count / 4)
    }

    // MARK: In piu', il filmato

    /// Gira da solo, mentre la macchina registra lo schermo: il tasto curato, e la copia senza la cura.
    @MainActor
    func testZFilmato() {
        intesta()
        misura(Caso(nome: "filmato, il tasto curato"))
        misura(Caso(nome: "filmato, la copia senza la cura", copia: true))
    }
}
