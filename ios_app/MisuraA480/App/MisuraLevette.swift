import QuartzCore
import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

// A482 · MISURA, MAI SU MASTER. La prima pagina di «Export backup» montata come `BackupView`, compreso «al lavoro», in un foglio
// come nell'app. «-cose» dice quali delle cinque cose del mandato A482, par. 1, cambiano insieme al fuoco:
// 1 la barra, 2 i tocchi sul contenuto, 3 il campo, 4 il tasto in basso, 5 il trascinare il foglio.
enum MisuraLevetteScelte {
    static let cose = Set((UserDefaults.standard.string(forKey: "cose") ?? "").compactMap { Int(String($0)) })
        .intersection(1...5)
    static let condividi = UserDefaults.standard.string(forKey: "condividi") == "si"
    static let contaTocchi = UserDefaults.standard.string(forKey: "contatocchi") == "si"
    /// Con la cura: il velo di `backupPageVeil`. Senza: `.allowsHitTesting` sul contenuto, com'era in BackupView a 7c4f19e0.
    static let cura = UserDefaults.standard.string(forKey: "cura") == "si"
    /// (in piu') «Songs» e «Shows» aprono una pagina sopra, come `BackupView.open`.
    static let apre = UserDefaults.standard.string(forKey: "apre") == "si"
    /// Dopo quanti secondi il banco torna normale da solo.
    static let torna = Double(UserDefaults.standard.string(forKey: "torna") ?? "") ?? 3
    static let uscita = UserDefaults.standard.string(forKey: "uscita") ?? ""
}

// MARK: - Lo strumento

/// Fuori dalle viste: mentre misura non pubblica niente, cosi' non ridisegna lo schermo misurato.
@MainActor
final class MisuraLevetteStrumento: NSObject, ObservableObject {
    static let unico = MisuraLevetteStrumento()

    private enum Tempo { case prima, misura, dopo }

    /// Una levetta, seguita da prima del tocco.
    private struct Pista {
        var vista: UISwitch
        let y0: Double
        /// Nelle coordinate del foglio: quando iOS lo rimpicciolisce sotto la condivisione questo non cambia.
        let netto0: Double
        let dentro0: Double
        var catena: [UIView]
        var cambiPadre = 0
        var cambiCatena = 0
        var cambiIstanza = 0
        var fuori = 0
        var massimo = 0.0
        var netto = 0.0
        var dentro = 0.0
        var primo: Int?
        var ultimo: Int?
        var note: [String] = []
    }

    @Published private(set) var riga = "avvio"
    private var tempo = Tempo.prima
    private var fuoco = false
    private var cadute = 0
    private var testo = ""
    private var impostazioni = true
    private var lavoro = false
    private var conta: [String: Int] = [:]
    private var tocchiLavoro = 0
    private var tocchiLiberi = 0
    private var guardia: CADisplayLink?
    private var guardato: UIScrollView?
    private var guardato0 = 0.0
    private var scorso = 0.0
    private var spia: MisuraTocchi?

    private var link: CADisplayLink?
    private var inizio = 0.0
    private var evento = ""
    private var piste: [Pista] = []
    private var foglio: UIView?
    private var foglio0 = 0.0
    private var foglioMassimo = 0.0
    private var scorre: UIScrollView?
    private var scorre0 = 0.0
    private var scorreMassimo = 0.0
    private var campioni = 0
    private var serie: [String] = []
    private var tastiera: [String] = []
    /// Le viste gia' viste restano vive: se no un indirizzo riusato sembrerebbe la stessa vista.
    private var tenute: [UIView] = []

    override private init() {
        super.init()
        for (nome, scelta) in [(UIResponder.keyboardWillHideNotification, #selector(tastieraVia(_:))),
                               (UIResponder.keyboardDidHideNotification, #selector(tastieraGiu(_:)))] {
            NotificationCenter.default.addObserver(self, selector: scelta, name: nome, object: nil)
        }
    }

    // MARK: Lo stato che la prova legge

    func segna(_ gesto: String) {
        conta[gesto, default: 0] += 1
        pubblica()
    }

    func nuovoTesto(_ nuovo: String) {
        testo = nuovo
        pubblica()
    }

    func nuovaImpostazione(_ nuova: Bool) {
        impostazioni = nuova
        pubblica()
    }

    func alLavoro(_ nuovo: Bool) {
        lavoro = nuovo
        if MisuraLevetteScelte.contaTocchi {
            guardia?.invalidate()
            guardia = nil
            if nuovo, let levetta = Self.levette().first {
                guardato = Self.catena(levetta).compactMap { $0 as? UIScrollView }.first
                guardato0 = guardato.map { Self.scorrimento($0) } ?? 0
                let nuova = CADisplayLink(target: self, selector: #selector(guarda))
                nuova.add(to: .main, forMode: .common)
                guardia = nuova
            }
        }
        pubblica()
    }

    func nuovoFuoco(_ nuovo: Bool) {
        if fuoco && !nuovo {
            // «done» e il titolo non passano da un comando del banco: comincia qui.
            parti("fuoco")
            cadute += 1
        }
        fuoco = nuovo
        if nuovo && MisuraLevetteScelte.contaTocchi && spia == nil, let finestra = Self.levette().first?.window {
            let nuova = MisuraTocchi(target: nil, action: nil)
            nuova.cancelsTouchesInView = false
            nuova.delaysTouchesEnded = false
            finestra.addGestureRecognizer(nuova)
            spia = nuova
        }
        pubblica()
    }

    /// Quanto e' scorso il contenuto «al lavoro».
    @objc private func guarda() {
        guard let guardato else { return }
        scorso = max(scorso, abs(Self.scorrimento(guardato) - guardato0))
        // Subito, se no la prova legge quello di prima.
        pubblica()
    }

    fileprivate func tocco() {
        if lavoro { tocchiLavoro += 1 } else { tocchiLiberi += 1 }
        pubblica()
    }

    /// A483: la chiama anche lo strumento dell'anello, quando ha finito; mentre misura lui non si pubblica niente.
    func pubblica() {
        guard tempo != .misura, !MisuraAnelloStrumento.unico.misura else { return }
        let gesti = ["songs", "shows", "levetta", "audio", "info", "export", "cancel"]
            .map { "\($0)=\(conta[$0] ?? 0)" }.joined(separator: " ")
        let nuova = "fuoco=\(fuoco) cadute=\(cadute) \(gesti) impostazioni=\(impostazioni) testo=[\(testo.lowercased())] "
            + "lavoro=\(lavoro) tocchiLavoro=\(tocchiLavoro) tocchiLiberi=\(tocchiLiberi) "
            + String(format: "scorso=%.0f", scorso)
        if nuova != riga { riga = nuova }
    }

    // MARK: La misura

    /// Il tocco: la posizione di partenza e' quella che si vede adesso. Vale solo la prima volta.
    func parti(_ nome: String) {
        // A483: con «-strumento anello» si misura l'anello, e solo dal tocco su «Export».
        if MisuraAnelloScelte.attivo {
            if nome == "export" { MisuraAnelloStrumento.unico.parti() }
            return
        }
        guard tempo == .prima, fuoco else { return }
        tempo = .misura
        evento = nome
        inizio = CACurrentMediaTime()
        let trovate = Self.levette()
        foglio = trovate.first.flatMap { Self.foglio($0) }
        for vista in trovate {
            let catena = Self.catena(vista)
            tenute += catena
            piste.append(Pista(vista: vista, y0: Self.y(vista), netto0: Self.y(vista, in: foglio),
                               dentro0: Self.y(Self.dentro(vista), in: foglio), catena: catena))
        }
        if let prima = piste.first {
            foglio0 = foglio.map { Self.y($0) } ?? 0
            scorre = prima.catena.compactMap { $0 as? UIScrollView }.first
            scorre0 = scorre.map { Self.scorrimento($0) } ?? 0
        }
        let nuovo = CADisplayLink(target: self, selector: #selector(batti))
        nuovo.add(to: .main, forMode: .common)
        link = nuovo
    }

    @objc private func batti() {
        let ms = Int((CACurrentMediaTime() - inizio) * 1000)
        campioni += 1
        let ora = Self.levette()
        let mossaFoglio = foglio.map { Self.y($0) - foglio0 } ?? 0
        if abs(mossaFoglio) > abs(foglioMassimo) { foglioMassimo = mossaFoglio }
        let mossaScorre = scorre.map { Self.scorrimento($0) - scorre0 } ?? 0
        if abs(mossaScorre) > abs(scorreMassimo) { scorreMassimo = mossaScorre }
        var mosse: [Double] = []
        for i in piste.indices {
            if ora.count == piste.count, ora[i] !== piste[i].vista {
                piste[i].vista = ora[i]
                piste[i].cambiIstanza += 1
                tenute.append(ora[i])
            }
            let vista = piste[i].vista
            guard vista.window != nil else {
                piste[i].fuori += 1
                continue
            }
            let catena = Self.catena(vista)
            if catena.first !== piste[i].catena.first { piste[i].cambiPadre += 1 }
            if catena.count != piste[i].catena.count || zip(catena, piste[i].catena).contains(where: { $0 !== $1 }) {
                piste[i].cambiCatena += 1
                if piste[i].note.count < 4 {
                    piste[i].note.append("a \(ms) ms: \(Self.nomi(piste[i].catena)) -> \(Self.nomi(catena))")
                }
                piste[i].catena = catena
                tenute += catena
            }
            let mossa = Self.y(vista) - piste[i].y0
            let netta = Self.y(vista, in: foglio) - piste[i].netto0
            let interna = Self.y(Self.dentro(vista), in: foglio) - piste[i].dentro0
            if abs(mossa) > abs(piste[i].massimo) { piste[i].massimo = mossa }
            if abs(netta) > abs(piste[i].netto) { piste[i].netto = netta }
            if abs(interna) > abs(piste[i].dentro) { piste[i].dentro = interna }
            if max(abs(netta), abs(interna)) > 1 {
                if piste[i].primo == nil { piste[i].primo = ms }
                piste[i].ultimo = ms
            }
            mosse.append(netta)
        }
        if campioni <= 3 || (mosse.contains { abs($0) > 1 } && serie.count < 60) {
            serie.append("\(ms):" + mosse.map { String(format: "%.1f", $0) }.joined(separator: "/"))
        }
        if ms > 2000 { finisci() }
    }

    private func finisci() {
        link?.invalidate()
        link = nil
        tempo = .dopo
        var pezzi = ["evento=\(evento) campioni=\(campioni) levette=\(piste.count)"]
        for (pista, nome) in zip(piste, ["App settings", "Audio"]) {
            let durata = pista.primo.map { "da \($0) a \(pista.ultimo ?? $0) ms" } ?? "mai"
            pezzi.append(nome + String(format: " y=%.1f schermo=%.1f netto=%.1f dentro=%.1f", pista.y0, pista.massimo, pista.netto,
                                       pista.dentro)
                         + " mossa=\(durata) contenitore=\(pista.cambiPadre) catena=\(pista.cambiCatena) "
                         + "nuova=\(pista.cambiIstanza) fuori=\(pista.fuori)")
        }
        pezzi.append(String(format: "foglio=%.1f scorre=%.1f", foglioMassimo, scorreMassimo))
        pezzi.append("tastiera " + (tastiera.isEmpty ? "-" : tastiera.joined(separator: " ")))
        pezzi.append("serie " + serie.joined(separator: " "))
        pezzi.append("catene " + (piste.first?.note.isEmpty == false ? piste[0].note.joined(separator: " // ") : "ferme, "
                                  + Self.nomi(piste.first?.catena ?? [])))
        let tutto = pezzi.joined(separator: " | ") + " FINE"
        try? tutto.write(toFile: MisuraLevetteScelte.uscita, atomically: true, encoding: .utf8)
        pubblica()
    }

    @objc private func tastieraVia(_ avviso: Notification) {
        guard tempo == .misura else { return }
        let durata = avviso.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? -1
        tastiera.append("via=\(Int((CACurrentMediaTime() - inizio) * 1000)) ms dura=\(Int(durata * 1000)) ms")
    }

    @objc private func tastieraGiu(_ avviso: Notification) {
        guard tempo == .misura else { return }
        tastiera.append("giu=\(Int((CACurrentMediaTime() - inizio) * 1000)) ms")
    }

    // MARK: Dove sono le viste

    /// Le levette di UIKit di tutte le finestre, dall'alto in basso.
    private static func levette() -> [UISwitch] {
        var trovate: [UISwitch] = []
        func cerca(_ vista: UIView) {
            if let levetta = vista as? UISwitch { trovate.append(levetta) } else { vista.subviews.forEach(cerca) }
        }
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows).forEach(cerca)
        return trovate.map { ($0, $0.convert($0.bounds.origin, to: nil).y) }.sorted { $0.1 < $1.1 }.map(\.0)
    }

    private static func catena(_ vista: UIView) -> [UIView] {
        var catena: [UIView] = []
        var sopra = vista.superview
        while let una = sopra {
            catena.append(una)
            sopra = una.superview
        }
        return catena
    }

    private static func nomi(_ catena: [UIView]) -> String {
        catena.prefix(7).map { String(String(describing: type(of: $0)).prefix(44)) }.joined(separator: "<")
    }

    /// La parte che si disegna, dentro la levetta.
    private static func dentro(_ vista: UIView) -> UIView { vista.subviews.first ?? vista }

    /// La vista del foglio che contiene la levetta.
    private static func foglio(_ vista: UIView) -> UIView? {
        var risponde: UIResponder? = vista
        while let uno = risponde {
            if let controllo = uno as? UIViewController, controllo.presentingViewController != nil, controllo.parent == nil {
                return controllo.view
            }
            risponde = uno.next
        }
        return nil
    }

    private static func scorrimento(_ vista: UIScrollView) -> Double {
        Double((vista.layer.presentation() ?? vista.layer).bounds.minY)
    }

    /// La cima della vista sullo schermo, coi livelli che si vedono (`CALayer.presentation()`), da lei fino alla finestra o
    /// fino al foglio.
    private static func y(_ vista: UIView, in foglio: UIView? = nil) -> Double {
        var punto = (vista.layer.presentation() ?? vista.layer).bounds.origin
        var strato: CALayer? = vista.layer
        while let uno = strato, uno !== foglio?.layer {
            let visto = uno.presentation() ?? uno
            let riquadro = visto.bounds
            let daPerno = CGPoint(x: punto.x - riquadro.minX - visto.anchorPoint.x * riquadro.width,
                                  y: punto.y - riquadro.minY - visto.anchorPoint.y * riquadro.height)
                .applying(visto.affineTransform())
            punto = CGPoint(x: daPerno.x + visto.position.x, y: daPerno.y + visto.position.y)
            strato = uno.superlayer
        }
        return Double(punto.y)
    }
}

/// Conta i tocchi che arrivano alla finestra, e non ne ferma nessuno.
private final class MisuraTocchi: UIGestureRecognizer {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        MisuraLevetteStrumento.unico.tocco()
        state = .failed
    }
}

private struct MisuraLevetteStato: View {
    @ObservedObject var strumento: MisuraLevetteStrumento

    var body: some View {
        Text(verbatim: strumento.riga)
            .font(.system(size: 4))
            .foregroundColor(.white)
            .lineLimit(1)
            .allowsHitTesting(false)
            .accessibilityIdentifier("stato")
    }
}

/// Legge il fuoco fuori dalla pagina, che cosi' non ne dipende piu' di `BackupView`.
private struct MisuraFuoco: View {
    let focus: FocusState<Bool>.Binding

    var body: some View {
        Color.clear
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onChange(of: focus.wrappedValue) { MisuraLevetteStrumento.unico.nuovoFuoco($0) }
    }
}

// MARK: - La pagina

struct MisuraLevetteRadice: View {
    @State private var aperto = true

    var body: some View {
        QStageTheme.bg
            .ignoresSafeArea()
            .sheet(isPresented: $aperto) { MisuraLevette() }
            .preferredColorScheme(.dark)
            .onAppear { MisuraAnelloStrumento.unico.contaDaFermo() }
    }
}

struct MisuraLevette: View {
    private struct File: Identifiable {
        let id: Int
        let url: URL
    }

    private let strumento = MisuraLevetteStrumento.unico
    private let cose = MisuraLevetteScelte.cose
    @State private var nome = ""
    @State private var impostazioni = true
    @State private var audio = true
    @State private var isInfoShown = false
    /// `BackupView.frozen` e `BackupView.isExporting`.
    @State private var lavoro = false
    @State private var gira = false
    /// A483, T4: il tasto «al lavoro» un secondo prima di tutto il resto.
    @State private var tastoPrima = false
    @State private var condiviso: File? = nil
    @State private var pagina: Int? = nil
    @State private var wholeHeight: CGFloat? = nil
    @State private var heightWithoutKeyboard: CGFloat? = nil
    @FocusState private var isNameFocused: Bool
    @AccessibilityFocusState private var titolo: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// «Al lavoro» per quella delle cinque cose.
    private func occupato(_ cosa: Int) -> Bool { lavoro && cose.contains(cosa) }

    var body: some View {
        GeometryReader { geo in
            let sf = geo.size.width / 390
            let space = BackupSheetSpace(content: Double(geo.size.height), top: Double(geo.safeAreaInsets.top),
                                         bottom: Double(geo.safeAreaInsets.bottom), whole: wholeHeight.map { Double($0) },
                                         withoutKeyboard: heightWithoutKeyboard.map { Double($0) })
            ZStack {
                primoStrato(space: space, sf: sf)
                    .allowsHitTesting(pagina == nil)
                    .accessibilityHidden(pagina != nil)
                ZStack {
                    if pagina != nil { QStageTheme.bg.transition(.move(edge: .trailing)) }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: pagina)
            }
            .backupPageTextLimit()
        }
        .background { heightProbe { wholeHeight = $0 }.ignoresSafeArea() }
        .background { heightProbe { heightWithoutKeyboard = $0 }.ignoresSafeArea(.keyboard) }
        .background { QStageTheme.bg.ignoresSafeArea() }
        .background { MisuraFuoco(focus: $isNameFocused) }
        .overlay(alignment: .top) { MisuraLevetteStato(strumento: strumento) }
        .onChange(of: nome) { strumento.nuovoTesto($0) }
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(gira && cose.contains(5))
        .sheet(item: $condiviso, onDismiss: { smetti() }) { file in
            MisuraCondivisione(url: file.url) { smetti() }
        }
    }

    private func heightProbe(_ found: @escaping (CGFloat) -> Void) -> some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { found(geo.size.height) }
                .onChange(of: geo.size.height) { found($0) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func primoStrato(space: BackupSheetSpace, sf: CGFloat) -> some View {
        VStack(spacing: 0) {
            BackupPageBar(title: BackupPageText.exportBackup, left: .text("Cancel"), isLeftOn: !occupato(1), showsRule: false,
                          titleFocus: $titolo, sf: sf) { strumento.segna("cancel") }
            VStack(spacing: 0) {
                ScrollViewReader { _ in
                    BackupFirstPageScroll(sf: sf) {
                        if MisuraLevetteScelte.cura {
                            contenuto(sf: sf)
                                .backupPageVeil(isOn: occupato(2))
                        } else {
                            contenuto(sf: sf)
                                .allowsHitTesting(!occupato(2))
                        }
                    }
                    .scrollDismissesKeyboard(.immediately)
                }
                // A483: `BackupPageFooter`, o la sua copia con «-copia si».
                MisuraPiede(chiesto: occupato(4) || tastoPrima ? .busy : .on,
                            safeBottom: CGFloat(space.safeBottom),
                            isLow: BackupSheetRules.isLow(height: space.height, sf: Double(sf)),
                            keyboard: CGFloat(space.keyboard), sf: sf) { esporta() }
            }
        }
        .backupNameTapAway(focus: $isNameFocused)
        .backupInfoBubble(BackupPageText.settingsInfo, isShown: isInfoShown, sf: sf) { isInfoShown = false }
    }

    private func contenuto(sf: CGFloat) -> some View {
        VStack(spacing: 0) {
            BackupNameField(name: $nome, isLocked: occupato(3), focus: $isNameFocused, sf: sf)
                .padding(.top, BackupNameFieldMetrics.belowBar * sf)
            BackupSummaryBox(entries: elenchi, sf: sf)
            BackupSummaryBox(entries: levette, sf: sf)
        }
    }

    private var elenchi: [BackupSummaryBox.Entry] {
        [.init(row: BackupSummaryRow(title: "Songs", detail: .named("24 songs")), side: .opens { apri("songs") }),
         .init(row: BackupSummaryRow(title: "Shows", detail: .named("22 shows")), side: .opens { apri("shows") })]
    }

    // Le guardie di `BackupView` (`touch`, `open`, la (i)) qui non ci sono: un tocco che passa si conta.
    private var levette: [BackupSummaryBox.Entry] {
        [.init(row: BackupSummaryRow(title: "App settings"), side: .toggle(levetta("levetta", $impostazioni), onInfo: {
            strumento.parti("info")
            isNameFocused = false
            isInfoShown = true
            strumento.segna("info")
        })),
         .init(row: BackupSummaryRow(title: "Audio", detail: .named("12 MB")), side: .toggle(levetta("audio", $audio), onInfo: nil))]
    }

    private func apri(_ gesto: String) {
        strumento.parti(gesto)
        isNameFocused = false
        if MisuraLevetteScelte.apre { pagina = 1 }
        strumento.segna(gesto)
    }

    private func levetta(_ gesto: String, _ valore: Binding<Bool>) -> Binding<Bool> {
        Binding(get: { valore.wrappedValue }, set: { isOn in
            strumento.parti(gesto)
            isNameFocused = false
            valore.wrappedValue = isOn
            if gesto == "levetta" { strumento.nuovaImpostazione(isOn) }
            strumento.segna(gesto)
        })
    }

    /// L'ordine di `BackupView.doExport`: il fuoco, `frozen`, `isExporting`, poi il lavoro in un `Task`.
    private func esporta() {
        guard !lavoro, !tastoPrima else { return }
        strumento.parti("export")
        if MisuraAnelloScelte.variante == .T4 {
            tastoPrima = true
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1))
                lavora()
                tastoPrima = false
            }
        } else {
            lavora()
        }
    }

    private func lavora() {
        isNameFocused = false
        strumento.segna("export")
        guard !cose.isEmpty else { return }
        lavoro = true
        gira = true
        strumento.alLavoro(true)
        Task { @MainActor in
            if MisuraLevetteScelte.condividi {
                let url = FileManager.default.temporaryDirectory.appendingPathComponent("misura.txt")
                try? Data("misura".utf8).write(to: url)
                try? await Task.sleep(for: .milliseconds(100))
                condiviso = File(id: 1, url: url)
            } else {
                try? await Task.sleep(for: .seconds(MisuraLevetteScelte.torna))
                lavoro = false
                strumento.alLavoro(false)
            }
            gira = false
        }
    }

    /// `shareShown` e `shareClosed`.
    private func smetti() {
        guard lavoro, !gira else { return }
        lavoro = false
        strumento.alLavoro(false)
    }
}

/// Copia di `ActivitySheet` con `onShown` (BackupView.swift, che qui non si compila).
private struct MisuraCondivisione: UIViewControllerRepresentable {
    let url: URL
    let onShown: () -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = MisuraCondivisioneController(activityItems: [url], applicationActivities: nil)
        controller.onShown = onShown
        return controller
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

private final class MisuraCondivisioneController: UIActivityViewController {
    var onShown: (() -> Void)?

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        onShown?()
    }
}
