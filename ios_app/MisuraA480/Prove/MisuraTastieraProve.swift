import UIKit
import XCTest

/// Dove si tocca, letto dallo schermo, e che cosa deve esserci nello stato dopo.
private enum Dove {
    static let niente = "songs=0 shows=0 levetta=0 audio=0 info=0 export=0 cancel=0 impostazioni=true testo=[abc def]"

    static func con(_ cambio: String, _ nuovo: String) -> String { niente.replacingOccurrences(of: cambio, with: nuovo) }

    @MainActor
    static func songs(_ app: XCUIApplication) -> CGRect { tasto(app, "Songs").frame }
    @MainActor
    static func shows(_ app: XCUIApplication) -> CGRect { tasto(app, "Shows").frame }
    @MainActor
    static func levetta(_ app: XCUIApplication) -> CGRect { app.switches.element(boundBy: 0).frame }
    @MainActor
    static func campo(_ app: XCUIApplication) -> CGRect { app.textFields.firstMatch.frame }
    @MainActor
    private static func tasto(_ app: XCUIApplication, _ inizio: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", inizio)).firstMatch
    }
    static func mezzo(_ r: CGRect) -> CGPoint { CGPoint(x: r.midX, y: r.midY) }
}

private struct Posto {
    let nome: String
    /// La tastiera si chiude: col pezzo, e senza.
    let chiudeCon: Bool
    let chiudeSenza: Bool
    /// Lo stato dopo il tocco: il comando ha fatto il suo, una volta sola.
    var comando: String = Dove.niente
    let punto: @MainActor (XCUIApplication) -> CGPoint
}

// A481 · MISURA, MAI SU MASTER. Il tocco fuori dal campo del nome: un posto per avvio, un tocco solo. Cade se lo strumento non
// funziona (senza fuoco o senza tastiera prima del tocco la misura non vale) e se l'esito non e' quello atteso.
final class MisuraTastieraProve: XCTestCase {

    private static let posti: [Posto] = [
        Posto(nome: "il titolo", chiudeCon: true, chiudeSenza: false) { Dove.mezzo($0.staticTexts["Export backup"].frame) },
        Posto(nome: "fra i due riquadri", chiudeCon: true, chiudeSenza: false) {
            CGPoint(x: Dove.shows($0).midX, y: Dove.shows($0).maxY + 8)
        },
        Posto(nome: "fra il campo e il primo riquadro", chiudeCon: true, chiudeSenza: false) {
            CGPoint(x: Dove.songs($0).midX, y: Dove.songs($0).minY - 8)
        },
        Posto(nome: "il margine di lato dei riquadri", chiudeCon: true, chiudeSenza: false) { CGPoint(x: 8, y: Dove.songs($0).midY) },
        Posto(nome: "il margine di lato di Export", chiudeCon: true, chiudeSenza: false) {
            CGPoint(x: 8, y: $0.buttons["Export"].frame.midY)
        },
        Posto(nome: "la scritta App settings", chiudeCon: true, chiudeSenza: false) { CGPoint(x: 70, y: Dove.levetta($0).midY) },
        Posto(nome: "la levetta di App settings", chiudeCon: true, chiudeSenza: true,
              comando: Dove.con("levetta=0", "levetta=1").replacingOccurrences(of: "impostazioni=true", with: "impostazioni=false")) {
            CGPoint(x: Dove.levetta($0).maxX - 25, y: Dove.levetta($0).midY)
        },
        Posto(nome: "la (i) di App settings", chiudeCon: true, chiudeSenza: true, comando: Dove.con("info=0", "info=1")) {
            Dove.mezzo($0.buttons.matching(NSPredicate(format: "label CONTAINS 'more info'")).firstMatch.frame)
        },
        Posto(nome: "la riga Songs", chiudeCon: true, chiudeSenza: true, comando: Dove.con("songs=0", "songs=1")) { Dove.mezzo(Dove.songs($0)) },
        Posto(nome: "Export", chiudeCon: true, chiudeSenza: true, comando: Dove.con("export=0", "export=1")) {
            Dove.mezzo($0.buttons["Export"].frame)
        },
        Posto(nome: "il campo stesso", chiudeCon: false, chiudeSenza: false) { CGPoint(x: Dove.campo($0).minX + 1, y: Dove.campo($0).midY) },
        Posto(nome: "la x, con qualcosa scritto", chiudeCon: false, chiudeSenza: false, comando: Dove.con("[abc def]", "[]")) {
            Dove.mezzo($0.buttons["Clear name"].frame)
        },
        // In piu' di quelli del mandato.
        Posto(nome: "(in piu') il riquadro del campo, sopra la scritta", chiudeCon: false, chiudeSenza: false) {
            CGPoint(x: Dove.campo($0).midX, y: Dove.campo($0).minY - 9)
        },
        Posto(nome: "(in piu') Cancel", chiudeCon: false, chiudeSenza: false, comando: Dove.con("cancel=0", "cancel=1")) {
            Dove.mezzo($0.buttons["Cancel"].frame)
        }
    ]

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

    private func guasto(_ testo: String) {
        stampa("STRUMENTO " + testo)
        XCTFail(testo)
    }

    @MainActor
    private func stato(_ app: XCUIApplication) -> String { app.staticTexts["stato"].label }

    @MainActor
    private func aspetta(_ app: XCUIApplication, _ secondi: Double, _ vero: (String) -> Bool) -> Bool {
        let limite = Date().addingTimeInterval(secondi)
        while Date() < limite {
            if vero(stato(app)) { return true }
            pausa(0.2)
        }
        return vero(stato(app))
    }

    /// Un avvio pulito, il cursore nel campo, «abc def» scritto, la tastiera aperta e ferma.
    @MainActor
    private func prepara(pezzo: Bool) -> XCUIApplication? {
        let app = XCUIApplication()
        app.launchArguments = ["-schermo", "tastiera", "-pezzo", pezzo ? "si" : "no", "-AppleLanguages", "(en)",
                               "-AppleLocale", "en_US"]
        app.launch()
        let campo = app.textFields.firstMatch
        guard campo.waitForExistence(timeout: 60) else {
            guasto("non trovo il campo")
            return nil
        }
        pausa(1)
        campo.tap()
        guard aspetta(app, 10, { $0.hasPrefix("fuoco=true") }), app.keyboards.firstMatch.waitForExistence(timeout: 10) else {
            guasto("il campo non prende il fuoco o la tastiera non c'e': \(stato(app))")
            return nil
        }
        let avanti = app.buttons["Continue"]
        if avanti.exists { avanti.tap() }
        app.typeText("abc def")
        guard aspetta(app, 10, { $0.hasSuffix("testo=[abc def]") }) else {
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
        app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: punto.x, dy: punto.y)).tap()
    }

    @MainActor
    private func misura(_ posto: Posto, pezzo: Bool) {
        let chi = "\(pezzo ? "con" : "senza") il pezzo | \(posto.nome)"
        guard let app = prepara(pezzo: pezzo) else { return }
        let punto = posto.punto(app)
        let tastiera = app.keyboards.firstMatch.frame
        let export = app.buttons["Export"].frame
        let nelContenuto = punto.y > Dove.campo(app).maxY && !export.insetBy(dx: -20, dy: -8).contains(punto)
        guard punto.y > 0, punto.y < tastiera.minY, !(nelContenuto && punto.y >= export.minY - 8) else {
            guasto("non in vista: \(chi) punto=\(punto) tastiera=\(tastiera) export=\(export)")
            return
        }
        tocca(app, punto)
        pausa(1.5)
        let dopo = stato(app)
        let aperta = app.keyboards.firstMatch.exists
        let chiusa = dopo.hasPrefix("fuoco=false") && !aperta
        let restata = dopo.hasPrefix("fuoco=true cadute=0") && aperta
        let attesa = pezzo ? posto.chiudeCon : posto.chiudeSenza
        let torna = (attesa ? chiusa : restata) && dopo.hasSuffix(posto.comando)
        stampa("\(chi) | punto=\(Int(punto.x)),\(Int(punto.y)) tastiera da \(Int(tastiera.minY)) | atteso "
               + "\(attesa ? "si chiude" : "resta") | tastiera=\(aperta) \(dopo) | \(torna ? "TORNA" : "NON TORNA")")
        if !torna {
            foto("non torna, \(chi)")
            XCTFail("non torna: \(chi)")
        }
        if posto.nome == "il campo stesso", torna {
            // Il cursore era in fondo: se il tocco lo ha spostato in cima la x sta davanti.
            app.typeText("x")
            _ = aspetta(app, 5) { !$0.hasSuffix("[abc def]") }
            let scritto = stato(app)
            stampa("\(chi), poi «x» | \(scritto) | \(scritto.hasSuffix("[xabc def]") ? "TORNA" : "NON TORNA")")
            XCTAssertTrue(scritto.hasSuffix("[xabc def]"), "il cursore non si e' spostato")
        }
    }

    @MainActor
    private func tutti(pezzo: Bool) {
        continueAfterFailure = true
        stampa("tastiera | iOS \(UIDevice.current.systemVersion) | "
               + (ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "?"))
        if let app = prepara(pezzo: pezzo) {
            foto("pagina \(pezzo ? "con" : "senza") il pezzo")
            // In piu': lo scorrere la chiude come oggi.
            let da = app.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: Dove.shows(app).midX, dy: Dove.shows(app).maxY + 8))
            da.press(forDuration: 0.05, thenDragTo: da.withOffset(CGVector(dx: 0, dy: -90)))
            pausa(1.5)
            let chiusa = stato(app).hasPrefix("fuoco=false") && !app.keyboards.firstMatch.exists
            stampa("\(pezzo ? "con" : "senza") il pezzo | (in piu') lo scorrere | atteso si chiude | \(stato(app)) | "
                   + (chiusa ? "TORNA" : "NON TORNA"))
            XCTAssertTrue(chiusa, "lo scorrere non chiude la tastiera")
        }
        for posto in Self.posti { misura(posto, pezzo: pezzo) }
    }

    @MainActor
    func testT1SenzaPezzo() { tutti(pezzo: false) }

    @MainActor
    func testT2ConPezzo() { tutti(pezzo: true) }
}
