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

    @MainActor
    private func misura(_ caso: Caso) {
        guard let app = prepara(["-cose", caso.cose, "-condividi", caso.condividi ? "si" : "no", "-torna", "3"]) else { return }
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
        stampa("\(caso.nome) | \(ferme ? "FERME" : "SI MUOVONO") | \(letto)")
    }

    // MARK: I casi (mandato A482, par. 3.3)

    @MainActor
    func testL1Export() {
        intesta()
        for giro in 1...3 { misura(Caso(nome: "A, avvio \(giro)", cose: "12345")) }
        misura(Caso(nome: "A+", cose: "12345", condividi: true))
        misura(Caso(nome: "B"))
    }

    @MainActor
    func testL2SenzaUna() {
        let nomi = ["la barra", "i tocchi sul contenuto", "il campo", "il tasto", "il trascinare"]
        for n in 1...5 {
            misura(Caso(nome: "C\(n), senza \(nomi[n - 1])", cose: "12345".replacingOccurrences(of: "\(n)", with: "")))
        }
    }

    @MainActor
    func testL3UnaSola() {
        let nomi = ["la barra", "i tocchi sul contenuto", "il campo", "il tasto", "il trascinare"]
        for n in 1...5 { misura(Caso(nome: "D\(n), solo \(nomi[n - 1])", cose: "\(n)")) }
    }

    @MainActor
    func testL4AltriModi() {
        misura(Caso(nome: "E, il tasto done", tocco: {
            $0.keyboards.buttons.matching(NSPredicate(format: "label ==[c] 'done' OR identifier ==[c] 'done'")).firstMatch
        }))
        misura(Caso(nome: "E, il titolo", tocco: { $0.staticTexts["Export backup"] }))
        misura(Caso(nome: "E, la levetta di App settings", tocco: { $0.switches.element(boundBy: 0) }))
        misura(Caso(nome: "E, la (i)", tocco: { $0.buttons.matching(NSPredicate(format: "label CONTAINS 'more info'")).firstMatch }))
    }

    /// Serve al par. 5: un tocco della prova arriva mentre il foglio e' «al lavoro», o iOS aspetta che l'anello si fermi?
    @MainActor
    func testL5ToccoAlLavoro() {
        for cose in ["12345", "1235"] {
            guard let app = prepara(["-cose", cose, "-condividi", "no", "-torna", "25", "-contatocchi", "si"]) else { continue }
            let songs = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Songs'")).firstMatch.frame
            let export = app.buttons["Export"].frame
            let inizio = Date()
            tocca(app, CGPoint(x: export.midX, y: export.midY))
            let dopoExport = Date().timeIntervalSince(inizio)
            tocca(app, CGPoint(x: songs.midX, y: songs.midY))
            let dopoSongs = Date().timeIntervalSince(inizio)
            pausa(2.5)
            stampa(String(format: "strumento, tocco al lavoro | cose=%@ | export %.1f s, songs %.1f s | ", cose, dopoExport, dopoSongs)
                   + stato(app))
        }
    }
}
