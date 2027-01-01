import UIKit
import XCTest

// A480 · MISURA, MAI SU MASTER. Le prove toccano lo schermo e stampano quello che la sonda ha letto, in righe «MISURA». Non
// cadono se il difetto c'e': cadono solo se lo strumento non funziona.
final class MisuraProve: XCTestCase {

    // MARK: Lo strumento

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

    @MainActor
    private func avvia(_ schermo: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-schermo", schermo, "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        XCTAssertTrue(app.buttons["Leggi"].waitForExistence(timeout: 60), "l'app della misura non si vede")
        pausa(1)
        foto(schermo)
        stampa("\(schermo) | iOS \(UIDevice.current.systemVersion) | "
               + (ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "?"))
        return app
    }

    private func pausa(_ secondi: Double) {
        RunLoop.current.run(until: Date().addingTimeInterval(secondi))
    }

    @MainActor
    private func foto(_ nome: String) {
        let allegato = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        allegato.name = nome
        allegato.lifetime = .keepAlways
        add(allegato)
    }

    @MainActor
    private func leggi(_ app: XCUIApplication) -> [String] {
        let scritta = app.staticTexts["lettura"]
        let prima = scritta.label
        app.buttons["Leggi"].tap()
        let limite = Date().addingTimeInterval(10)
        while scritta.label == prima && Date() < limite { pausa(0.1) }
        let letta = scritta.label
        guard letta != prima, letta.hasSuffix(" FINE"), let spazio = letta.firstIndex(of: " ") else {
            XCTFail("lettura non riuscita: \(letta.suffix(80))")
            stampa("STRUMENTO lettura non riuscita, \(letta.count) caratteri")
            return []
        }
        let corpo = letta[letta.index(after: spazio)...].dropLast(" FINE".count)
        return String(corpo).components(separatedBy: " ; ")
    }

    /// Un tocco vero in mezzo all'elemento.
    @MainActor
    private func tocca(_ elemento: XCUIElement, _ nome: String) {
        guard elemento.waitForExistence(timeout: 10) else {
            XCTFail("non trovo \(nome)")
            stampa("STRUMENTO non trovo \(nome)")
            return
        }
        elemento.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    @MainActor
    private func tasto(_ app: XCUIApplication, _ inizio: String, _ numero: Int = 0) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", inizio)).element(boundBy: numero)
    }

    /// Azzera la sonda, tocca, aspetta la fine del movimento, legge e stampa.
    @MainActor
    private func gesto(_ app: XCUIApplication, _ misura: String, _ nome: String, _ elemento: XCUIElement,
                       attesa: Double = 1.2) {
        app.buttons["Azzera"].tap()
        pausa(0.6)
        tocca(elemento, nome)
        pausa(attesa)
        let righe = leggi(app).dropFirst()
        if !righe.contains(where: { $0.contains("| AZIONE |") }) {
            XCTFail("il tocco non e' arrivato: \(nome)")
            stampa("STRUMENTO il tocco non e' arrivato: \(nome)")
        }
        for riga in righe { stampa("\(misura) | \(nome) | \(riga)") }
    }

    // MARK: M1, il campo

    /// Quante lettere ci sono in «testo=[…]».
    private func quante(_ stato: String) -> Int {
        guard let inizio = stato.range(of: "testo=["), stato.hasSuffix("]") else { return -1 }
        return stato[inizio.upperBound...].count - 1
    }

    @MainActor
    private func campo(_ app: XCUIApplication, _ gesto: String, via: String, lettere: Int) -> Bool {
        // La tastiera del simulatore puo' tardare: senza la lettera nel campo la misura non vale, e si dice.
        let limite = Date().addingTimeInterval(20)
        var stato = leggi(app).first ?? "?"
        while quante(stato) != lettere && Date() < limite {
            pausa(0.5)
            stato = leggi(app).first ?? "?"
        }
        pausa(1)
        stato = leggi(app).first ?? "?"
        if quante(stato) != lettere {
            XCTFail("il testo non e' quello atteso: \(gesto)")
            stampa("STRUMENTO il testo non e' quello atteso, \(lettere) lettere: \(gesto)")
        }
        stampa("M1 | \(gesto) | \(stato) | tastiera=\(app.keyboards.firstMatch.exists) | via \(via)")
        return stato.hasPrefix("fuoco=true")
    }

    /// Un tasto della tastiera a schermo; se non c'e', la scrittura di XCUITest, e si dice.
    @MainActor
    private func batti(_ app: XCUIApplication, _ nomi: [String], se_no: String) -> String {
        _ = app.keyboards.keys.firstMatch.waitForExistence(timeout: 5)
        for nome in nomi {
            let uno = app.keyboards.keys[nome]
            if uno.exists {
                uno.tap()
                return "tasto «\(nome)»"
            }
        }
        app.typeText(se_no)
        return "typeText"
    }

    @MainActor
    func testM1Campo() {
        let app = avvia("campo")
        let nome = app.textFields.firstMatch
        XCTAssertTrue(nome.waitForExistence(timeout: 10), "non trovo il campo")
        stampa("M1 | partenza | \(leggi(app).first ?? "?") | tastiera=\(app.keyboards.firstMatch.exists)")

        @MainActor func entra(_ gesto: String, lettere: Int) {
            tocca(nome, "campo")
            _ = app.keyboards.firstMatch.waitForExistence(timeout: 5)
            pausa(1)
            let avanti = app.buttons["Continue"]
            if avanti.exists { avanti.tap() }
            if !campo(app, gesto, via: "tocco", lettere: lettere) {
                XCTFail("il campo non prende il fuoco: \(gesto)")
                stampa("STRUMENTO il campo non prende il fuoco: \(gesto)")
            }
        }

        entra("1 tocco sul campo", lettere: 0)
        pausa(3)
        foto("campo-tastiera")
        let lettera = ["a", "A"]
        let passi: [(String, [String], String, Int)] = [
            ("2 prima lettera", lettera, "a", 1),
            ("3 seconda lettera", lettera, "a", 2),
            ("4 prima cancellata", ["delete", "Delete"], XCUIKeyboardKey.delete.rawValue, 1),
            ("5 ultima cancellata", ["delete", "Delete"], XCUIKeyboardKey.delete.rawValue, 0),
            ("6 lettera scritta di nuovo", lettera, "a", 1)
        ]
        for (gesto, nomi, se_no, quante) in passi {
            let via = batti(app, nomi, se_no: se_no)
            if !campo(app, gesto, via: via, lettere: quante) { entra(gesto + ", ritoccato", lettere: quante) }
        }
        tocca(app.buttons["Clear name"], "la x")
        _ = campo(app, "7 la x", via: "tocco", lettere: 0)
        foto("campo-fine")
    }

    // MARK: M2, il tocco

    @MainActor
    func testM2Riga() {
        let app = avvia("pagina")
        let riga = tasto(app, "Misura A")
        stampa("M2 riga | riquadro della riga \(riga.frame)")
        gesto(app, "M2 riga", "toglie A", riga)
        foto("pagina-senza-A")
        gesto(app, "M2 riga", "rimette A", riga)
        gesto(app, "M2 riga", "toglie A, seconda volta", riga)
        gesto(app, "M2 riga", "rimette A, seconda volta", riga)
    }

    @MainActor
    func testM2All() {
        let app = avvia("pagina")
        let all = app.buttons.matching(NSPredicate(format: "label == 'All'")).element(boundBy: 0)
        gesto(app, "M2 All", "spegne", all)
        gesto(app, "M2 All", "accende", all)
    }

    @MainActor
    func testM2Versioni() {
        let app = avvia("versioni")
        gesto(app, "M2 versioni", "Backup di A", tasto(app, "Backup,"))
        gesto(app, "M2 versioni", "This device di A", tasto(app, "This device,"))
        gesto(app, "M2 versioni", "For all su Backup", app.buttons.matching(NSPredicate(format: "label == 'Backup'")).firstMatch)
        gesto(app, "M2 versioni", "For all su This device",
              app.buttons.matching(NSPredicate(format: "label == 'This device'")).firstMatch)
        foto("versioni-fine")
    }

    @MainActor
    func testM2Tasto() {
        let app = avvia("tasto")
        gesto(app, "M2 tasto", "Import, primo tocco", app.buttons["Import"], attesa: 3)
        gesto(app, "M2 tasto", "Import, secondo tocco", app.buttons["Import"], attesa: 3)
    }

    @MainActor
    func testM2Stili() {
        let app = avvia("stili")
        for nome in ["Stile vero", "Stile senza opacita", "Stile senza premuto"] {
            gesto(app, "M2 stili", "\(nome), toglie", tasto(app, nome))
            gesto(app, "M2 stili", "\(nome), rimette", tasto(app, nome))
        }
    }

    // MARK: M3, l'apertura di una pagina

    @MainActor
    func testM3Apertura() {
        let app = avvia("apertura")
        gesto(app, "M3", "apre", tasto(app, "Songs"))
        foto("apertura-aperta")
        gesto(app, "M3", "chiude", app.buttons["Back"])
        gesto(app, "M3", "riapre", tasto(app, "Songs"))
    }
}
