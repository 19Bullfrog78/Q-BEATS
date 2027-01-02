import SwiftUI

// A480 · MISURA, MAI SU MASTER. L'app della misura: uno schermo per misura, scelto dalla prova con «-schermo».
@main
struct MisuraApp: App {
    var body: some Scene {
        WindowGroup {
            // A481: la pagina della tastiera sta in un foglio suo, senza la striscia.
            if UserDefaults.standard.string(forKey: "schermo") == "tastiera" {
                MisuraTastieraRadice()
            } else if UserDefaults.standard.string(forKey: "schermo") == "levette" {
                // A482: la stessa pagina, compreso «al lavoro».
                MisuraLevetteRadice()
            } else if UserDefaults.standard.string(forKey: "schermo") == "tasti" {
                // A483: i tasti fermi, per le foto.
                MisuraTasti()
            } else {
                MisuraRadice()
            }
        }
    }
}

struct MisuraRadice: View {
    private let schermo = UserDefaults.standard.string(forKey: "schermo") ?? ""

    var body: some View {
        VStack(spacing: 0) {
            MisuraStriscia()
            GeometryReader { geo in
                contenuto(sf: geo.size.width / 390)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .backupPageTextLimit()
        }
        .background { QStageTheme.bg.ignoresSafeArea() }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func contenuto(sf: CGFloat) -> some View {
        switch schermo {
        case "campo": MisuraCampo(sf: sf)
        case "pagina": MisuraPagina(sf: sf)
        case "versioni": MisuraVersioni(sf: sf)
        case "tasto": MisuraTasto(sf: sf)
        case "stili": MisuraStili(sf: sf)
        case "apertura": MisuraApertura(sf: sf)
        default: Text(verbatim: "nessuno schermo").foregroundColor(.white)
        }
    }
}

// MARK: - I dati

extension Set {
    /// Toglie chi c'e', mette chi non c'e'.
    mutating func gira(_ elemento: Element) {
        if contains(elemento) { remove(elemento) } else { insert(elemento) }
    }
}

enum MisuraDati {
    static let a = UUID(uuidString: "00000000-0000-0000-0000-00000000000A")!
    static let b = UUID(uuidString: "00000000-0000-0000-0000-00000000000B")!
    static let c = UUID(uuidString: "00000000-0000-0000-0000-00000000000C")!
    static let uno = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    static let due = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!

    /// Come nel foglio: tolta la canzone A, nella sua riga compare una riga ambra, e cambiano le scritte di righe non toccate
    /// (la canzone C, gli show).
    static func pagina(canzoni: Set<UUID>, show: Set<UUID>) -> BackupListPage {
        let conto = BackupPageLine.named("\(canzoni.count) songs chosen")
        let haA = canzoni.contains(a)
        let righe = [
            BackupPageRow(id: a, name: "Misura A", detail: .named("120 BPM"),
                          notices: haA ? [] : [.named("Used in Scaletta Uno")], isChosen: haA),
            BackupPageRow(id: b, name: "Misura B", detail: .named("90 BPM"), notices: [], isChosen: canzoni.contains(b)),
            BackupPageRow(id: c, name: "Misura C", detail: conto, notices: [], isChosen: canzoni.contains(c))
        ]
        let scalette = [
            BackupPageRow(id: uno, name: "Scaletta Uno", detail: haA ? .named("3 songs") : nil,
                          notices: haA ? [] : [.named("Without #1 Misura A")], isChosen: show.contains(uno)),
            BackupPageRow(id: due, name: "Scaletta Due", detail: conto, notices: [], isChosen: show.contains(due))
        ]
        return BackupListPage(note: nil, songs: BackupPageSection.choosing(.songs, righe),
                              shows: BackupPageSection.choosing(.shows, scalette))
    }

    static func versioni(_ scelte: [UUID: ImportSheetChoice]) -> ImportVersionsPage {
        func riga(_ id: UUID, _ nome: String, _ qui: String, _ la: String) -> ImportVersionRow {
            ImportVersionRow(id: id, name: nome, note: nil, isNoteAmber: false, choice: scelte[id] ?? .keep,
                             phoneValues: [.named(qui)], backupValues: [.named(la)])
        }
        let righe = [riga(a, "Misura A", "120 BPM", "126 BPM"), riga(b, "Misura B", "90 BPM", "95 BPM")]
        let tutte = Set(righe.map { $0.choice == .keep })
        let insieme: ImportSheetChoice? = tutte.count > 1 ? nil : (tutte.contains(true) ? .keep : .replace)
        return ImportVersionsPage(forAll: insieme,
                                  songs: ImportVersionsPage.Section(title: "Songs (2)", spokenTitle: "Songs, 2", rows: righe),
                                  shows: nil)
    }
}

// MARK: - M1, il campo

struct MisuraCampo: View {
    let sf: CGFloat
    @State private var nome = ""
    @FocusState private var fuoco: Bool

    var body: some View {
        ScrollView(.vertical) {
            VStack(spacing: 0) {
                BackupNameField(name: $nome, isLocked: false, focus: $fuoco, sf: sf)
                    .padding(.top, BackupNameFieldMetrics.belowBar * sf)
            }
        }
        .onChange(of: fuoco) { MisuraSonda.fuoco($0) }
        .onChange(of: nome) { MisuraSonda.testo($0) }
    }
}

// MARK: - M2, il tocco

struct MisuraPagina: View {
    let sf: CGFloat
    @State private var canzoni: Set<UUID> = [MisuraDati.a, MisuraDati.b, MisuraDati.c]
    @State private var show: Set<UUID> = [MisuraDati.uno, MisuraDati.due]
    @AccessibilityFocusState private var titolo: Bool

    var body: some View {
        BackupPageFrame(title: "To import", titleFocus: $titolo, sf: sf, onBack: {}) {
            BackupListPageRows(page: MisuraDati.pagina(canzoni: canzoni, show: show), onTap: { kind, id in
                MisuraSonda.azione("tocco riga")
                if kind == .songs { canzoni.gira(id) } else { show.gira(id) }
            }, onTapAll: { kind in
                MisuraSonda.azione("tocco All")
                if kind == .songs {
                    canzoni = canzoni.count == 3 ? [] : [MisuraDati.a, MisuraDati.b, MisuraDati.c]
                } else {
                    show = show.count == 2 ? [] : [MisuraDati.uno, MisuraDati.due]
                }
            }, sf: sf)
        }
    }
}

struct MisuraVersioni: View {
    let sf: CGFloat
    @State private var scelte: [UUID: ImportSheetChoice] = [:]
    @AccessibilityFocusState private var titolo: Bool

    var body: some View {
        BackupPageFrame(title: "Versions", titleFocus: $titolo, sf: sf, onBack: {}) {
            ImportVersionsRows(page: MisuraDati.versioni(scelte), sf: sf, onForAll: { scelta in
                MisuraSonda.azione("tocco For all")
                scelte = [MisuraDati.a: scelta, MisuraDati.b: scelta]
            }, onSelect: { _, id, scelta in
                MisuraSonda.azione("tocco versione")
                scelte[id] = scelta
            })
        }
    }
}

/// Il tasto in basso: acceso, al tocco va al lavoro, e dopo un secondo e mezzo torna acceso da solo.
struct MisuraTasto: View {
    let sf: CGFloat
    @State private var mode = BackupPageButton.Mode.on

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            BackupPageFooter(title: "Import", role: .primary, mode: mode, safeBottom: 0, isLow: false, sf: sf) {
                MisuraSonda.azione("tocco tasto")
                mode = .busy
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    MisuraSonda.azione("ritorno senza tocco")
                    mode = .on
                }
            }
        }
    }
}

// MARK: - M2, i tre stili

/// Come `BackupPagePressStyle`, ma premuto non cambia l'opacita'.
struct MisuraStileSenzaOpacita: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let _ = MisuraSonda.premuto("stile senza opacita", configuration.isPressed)
        configuration.label
            .opacity(configuration.isPressed ? 1 : 1)
    }
}

/// Non legge `isPressed`.
struct MisuraStileSenzaPremuto: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

/// Copia di `BackupRowSpace` (privata in BackupPageRows.swift).
private struct MisuraRigaSpazio: ViewModifier {
    let sf: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, BackupPageMetrics.rowSide * sf)
            .padding(.vertical, BackupPageMetrics.rowVertical * sf)
            .frame(maxWidth: .infinity, minHeight: BackupPageMetrics.rowMinHeight * sf, alignment: .leading)
    }
}

/// Copia di `BackupPageRowView` (941bf4f0) con lo stile da fuori. Non riceve la cura: dopo, dice se la sonda vede ancora.
struct MisuraRigaCopia<Stile: ButtonStyle>: View {
    let row: BackupPageRow
    let stile: Stile
    let sf: CGFloat
    let onTap: () -> Void

    private var isOff: Bool { row.isChosen == false }

    var body: some View {
        Button(action: onTap) {
            line
        }
        .buttonStyle(stile)
        .accessibilityRepresentation {
            Button(action: onTap) { Text(verbatim: row.spoken) }
        }
    }

    private var line: some View {
        HStack(spacing: BackupRowMetrics.circleGap * sf) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: row.name)
                    .backupPageType(isOff ? .nameOff : .name, sf: sf)
                    .foregroundColor(isOff ? BackupPageColor.off : QStageTheme.text)
                    .multilineTextAlignment(.leading)
                    .lineLimit(BackupRowMetrics.nameLines)
                    .fixedSize(horizontal: false, vertical: true)
                    .misuraPasso("copia[\(row.name)]", isOff ? 0 : 1)
                    .misura("copia[\(row.name)].nome")
                if let detail = row.detail {
                    BackupPageLineText(line: detail, color: isOff ? BackupPageColor.off : BackupPageColor.grey, sf: sf)
                        .misura("copia[\(row.name)].grigia")
                }
                ForEach(row.notices.indices, id: \.self) { index in
                    BackupPageLineText(line: row.notices[index], color: QStageTheme.amber, sf: sf)
                        .misura("copia[\(row.name)].ambra")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            BackupPageCircle(isOn: row.isChosen == true, sf: sf)
                .misura("copia[\(row.name)].cerchio")
        }
        .modifier(MisuraRigaSpazio(sf: sf))
        .modifier(BackupBoxPiece(isFirst: true, isLast: true, fill: isOff ? QStageTheme.bg : QStageTheme.surface, sf: sf))
    }
}

struct MisuraStili: View {
    let sf: CGFloat
    @State private var spente: Set<Int> = []

    var body: some View {
        BackupPageScroll(sf: sf) {
            LazyVStack(spacing: 0) {
                MisuraRigaCopia(row: riga(1, "Stile vero"), stile: BackupPagePressStyle(), sf: sf) { tocca(1) }
                MisuraRigaCopia(row: riga(2, "Stile senza opacita"), stile: MisuraStileSenzaOpacita(), sf: sf) { tocca(2) }
                MisuraRigaCopia(row: riga(3, "Stile senza premuto"), stile: MisuraStileSenzaPremuto(), sf: sf) { tocca(3) }
            }
        }
    }

    private func tocca(_ n: Int) {
        MisuraSonda.azione("tocco stile \(n)")
        spente.gira(n)
    }

    /// La scritta grigia conta le righe accese: cambia a ogni tocco in tutte e tre.
    private func riga(_ n: Int, _ nome: String) -> BackupPageRow {
        let accesa = !spente.contains(n)
        return BackupPageRow(id: UUID(uuidString: "00000000-0000-0000-0000-00000000010\(n)")!, name: nome,
                             detail: .named("\(3 - spente.count) rows on"),
                             notices: accesa ? [] : [.named("Used in Scaletta Uno")], isChosen: accesa)
    }
}

// MARK: - M3, l'apertura di una pagina

/// Gli strati di `BackupView` (righe 132-148 a 941bf4f0): stesso `.transition`, stessa `.animation`, stessa durata.
struct MisuraApertura: View {
    enum Pagina: Equatable { case songs }

    let sf: CGFloat
    @State private var shown: Pagina?
    @State private var canzoni: Set<UUID> = [MisuraDati.a, MisuraDati.b, MisuraDati.c]
    @AccessibilityFocusState private var titolo: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let pageSeconds: Double = 0.25

    var body: some View {
        ZStack {
            BackupSummaryBox(entries: [.init(row: BackupSummaryRow(title: "Songs", detail: .named("3 songs")), side: .opens {
                MisuraSonda.azione("apre la pagina")
                MisuraTraccia.parti()
                shown = .songs
            })], sf: sf)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(shown == nil)
                .accessibilityHidden(shown != nil)
            ZStack {
                if shown != nil {
                    pagina
                        .misuraPosto("pagina")
                        .transition(.move(edge: .trailing))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(reduceMotion ? nil : .easeInOut(duration: Self.pageSeconds), value: shown)
        }
    }

    private var pagina: some View {
        BackupPageFrame(title: "To import", titleFocus: $titolo, sf: sf, onBack: {
            MisuraSonda.azione("chiude la pagina")
            MisuraTraccia.parti()
            shown = nil
        }) {
            BackupListPageRows(page: MisuraDati.pagina(canzoni: canzoni, show: [MisuraDati.uno, MisuraDati.due]),
                               onTap: { _, id in canzoni.gira(id) }, onTapAll: { _ in }, sf: sf)
        }
    }
}
