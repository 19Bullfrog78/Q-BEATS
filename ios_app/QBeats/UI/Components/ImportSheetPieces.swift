import SwiftUI

// === A475 · FASE 1, MANDATO 6, PARTE C, PEZZO D2 (28/12/2026) — I PEZZI DEL FOGLIO DELL'IMPORT ===
// Quelli che mancavano a BackupSheetKit.swift e BackupSheetNotices.swift (mandato A475, par. 2.5): chi e' il backup, la riga
// delle uguali, la testata del risultato e di «Already on this device». In fondo, per `ImportView`: lo scorrimento con la
// sfumatura (par. 3.3) e l'elenco delle righe, con l'ordine e gli spazi (par. 3.6). Stessa regola: ricevono testi e misure e non leggono il
// negozio; i margini di lato stanno dentro, le distanze in verticale fuori; tutto × sf (larghezza / 390).
// I fogli di CD: «CD021» e' CD021_2026-12-23_IL-BACKUP-CHE-C-E-GIA_390x844_2.html, «CD019» e «CD020» i due resoconti del 22/12.

enum ImportSheetMetrics {
    // Chi e' il backup
    static let nameText: CGFloat = 16             // .bname, CD021 (CD020 §4)
    static let nameTracking: CGFloat = -0.2       // .bname, CD021
    static let nameGap: CGFloat = 6               // .bname + .info, CD021: fra il nome e «Exported on»
    static let infoText: CGFloat = 12             // .info, .cnt, CD021 (CD019 §2)
    static let infoGap: CGFloat = 4               // il margin-top di .cnt e di .info.two b, CD021

    // La riga delle uguali
    static let sameInnerSide: CGFloat = 14        // .same, CD021
    static let sameInnerVertical: CGFloat = 10    // .same, CD021
    static let sameGap: CGFloat = 10              // .same, CD021
    static let sameText: CGFloat = 12             // .same, CD021
    static let sameIconSlot: CGFloat = 18         // .eq, CD021

    // La testata
    static let badgeSize: CGFloat = 72            // .res .big, CD021
    static let badgeRadius: CGFloat = 20          // .res .big, CD021
    static let badgeStroke: CGFloat = 1.5         // .big.ok, .big.eqb, CD021
    static let badgeIcon: CGFloat = 36            // .res .big, CD021 (mandato A475, par. 2.5 c)
    static let badgeGap: CGFloat = 12             // .res .big, CD021
    static let badgeWhiteIconOpacity: Double = 0.86 // .big.eqb, CD021
    static let headlineText: CGFloat = 20         // .res .tt, CD021
    static let headlineTracking: CGFloat = -0.4   // .res .tt, CD021

    // Le distanze che `BackupSheetSpacing` non ha
    static let aboveBar: CGFloat = 11             // .grab, CD021: 6 e 5, il posto della maniglia
    static let aboveProblems: CGFloat = 4         // .top, CD013
    static let belowProblems: CGFloat = 6         // .top, .hd.amb, CD013: sotto «Can't be imported» e prima del filo
    static let aboveIdentity: CGFloat = 12        // .bname, CD021; senza nome, dopo il filo, CD013 e CD014
    static let aboveDateUnderBar: CGFloat = 4     // .info, CD013: senza nome, sotto la barra
    static let belowIdentity: CGFloat = 14        // mandato A475, par. 3.6
    // .foot e lo spazio dopo, CD021, disegno «174 A · niente di nuovo, una diversa»: 10 sotto «Keep yours, or replace it with
    // the backup's.» e 14. ⚠️ CORRETTO A475 SEGUITO 1 — prima: «aboveSameAlone», 14, sopra ogni riga delle uguali da sola.
    static let aboveSameAfterChoiceNote: CGFloat = 24
    static let aboveHeadline: CGFloat = 34        // .res di «Already on this device», CD021
    static let belowHeadline: CGFloat = 18        // sotto .res, CD021
    static let aboveToggleAllHere: CGFloat = 14   // mandato A475, par. 3.6
    static let aboveRestore: CGFloat = 10         // mandato A475, par. 3.4 (CD009, R)
    static let aboveIdentityRefused: CGFloat = 18 // mandato A475, par. 3.4 (CD009, R)
    // .grab (6 e 5) e .res (26), CD021, i disegni del risultato: 37 dal bordo del foglio.
    // ⚠️ CORRETTO A475 SEGUITO 1 — prima: 26, «.res, CD021», senza il posto della maniglia.
    static let aboveResult: CGFloat = 37
    static let closeBottom: CGFloat = 34          // .close, CD021: dal fondo dello schermo
    static let closeBottomMin: CGFloat = 16       // mandato A475, par. 4.1
    static let fadeHeight: CGFloat = 40           // .fade, CD021
}

// MARK: - Chi e' il backup (.bname, .info, .cnt)

/// Il nome, se c'e'; «Exported on» col giorno e l'ora; il conto.
struct ImportSheetIdentity: View {
    /// Quello di `BackupName.shown`; nil: la riga non c'e' e non lascia un vuoto.
    let name: String?
    let moment: BackupMoment
    /// «48 songs · 6 shows».
    let totals: String
    let sf: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let name {
                Text(verbatim: name)
                    .font(.custom("Inter-SemiBold", size: ImportSheetMetrics.nameText * sf))
                    .tracking(ImportSheetMetrics.nameTracking * sf)
                    .foregroundColor(QStageTheme.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, ImportSheetMetrics.nameGap * sf)
                    .accessibilityLabel(Text(verbatim: BackupName.spokenInSheet(name)))
            }
            exportedOn
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: moment.spokenInSheet))
            AdmissibilityWrappedLine(line: totals)
                .foregroundColor(QStageTheme.text2)
                .padding(.top, ImportSheetMetrics.infoGap * sf)
        }
        .font(.jbMono(.medium, size: ImportSheetMetrics.infoText * sf))
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, BackupSheetMetrics.side * sf)
    }

    /// Su una riga se etichetta e valore ci stanno interi con almeno un carattere in mezzo; se no il valore va sotto, a
    /// sinistra. Decide la larghezza vera: `ViewThatFits` prende «the first child whose ideal size on the constrained axes
    /// fits within the proposed size» (https://developer.apple.com/documentation/swiftui/viewthatfits, iOS 16).
    private var exportedOn: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                label.lineLimit(1)
                // Un carattere di spazio, almeno: nascosto, conta solo per la disposizione
                // (https://developer.apple.com/documentation/swiftui/view/hidden()).
                Text(verbatim: "0").hidden()
                Spacer(minLength: 0)
                Text(verbatim: moment.text)
                    .foregroundColor(QStageTheme.text)
                    .lineLimit(1)
            }
            VStack(alignment: .leading, spacing: ImportSheetMetrics.infoGap * sf) {
                label.fixedSize(horizontal: false, vertical: true)
                // Se nemmeno da solo ci sta, va a capo dopo il «·».
                AdmissibilityWrappedLine(line: moment.text)
                    .foregroundColor(QStageTheme.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var label: some View {
        Text(ImportSheetText.exportedOn)
            .foregroundColor(QStageTheme.text2)
    }
}

// MARK: - La riga delle uguali nel foglio (.same)

struct ImportSheetSameRow: View {
    let text: String
    let sf: CGFloat

    /// Il posto dell'icona cresce col testo, come in `BackupSheetLine`.
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    init(text: String, sf: CGFloat) {
        self.text = text
        self.sf = sf
    }

    var body: some View {
        HStack(spacing: ImportSheetMetrics.sameGap * sf) {
            // Lo stesso simbolo, grande uguale, delle righe del risultato (`BackupSheetLine`).
            Image(systemName: "equal.circle")
                .font(.jbMono(.regular, size: BackupSheetMetrics.lineIcon * sf))
                .frame(width: ImportSheetMetrics.sameIconSlot * sf * textScale)
                .accessibilityHidden(true)
            Text(verbatim: text)
                .font(.jbMono(.medium, size: ImportSheetMetrics.sameText * sf))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundColor(QStageTheme.text2)
        .padding(.horizontal, ImportSheetMetrics.sameInnerSide * sf)
        .padding(.vertical, ImportSheetMetrics.sameInnerVertical * sf)
        .padding(.horizontal, BackupSheetMetrics.side * sf)
    }
}

// MARK: - La testata (.res)

/// Il riquadro col simbolo e il titolo al centro: il risultato, e «Already on this device» prima di «Import».
struct ImportSheetHeadline: View {
    let systemIcon: String
    let title: String
    let tone: ImportResultHeading.Tone
    let sf: CGFloat

    /// Il fondo e il bordo del riquadro sono quelli delle schede di avviso (`AlertCardIconFamily`): verde e ambra al 10% col
    /// bordo al 30%, bianco al 6% col bordo al 14%, gli stessi numeri di .big.ok e .big.eqb.
    private var family: AlertCardIconFamily {
        switch tone {
        case .green: return .green
        case .neutral: return .white
        case .amber: return .amber
        }
    }

    var body: some View {
        let color = Color(hex: family.fullHex)
        let shape = RoundedRectangle(cornerRadius: ImportSheetMetrics.badgeRadius * sf, style: .continuous)
        VStack(spacing: ImportSheetMetrics.badgeGap * sf) {
            Image(systemName: systemIcon)
                .resizable()
                .scaledToFit()
                .frame(width: ImportSheetMetrics.badgeIcon * sf, height: ImportSheetMetrics.badgeIcon * sf)
                .foregroundColor(tone == .neutral ? color.opacity(ImportSheetMetrics.badgeWhiteIconOpacity) : color)
                .frame(width: ImportSheetMetrics.badgeSize * sf, height: ImportSheetMetrics.badgeSize * sf)
                .background(shape.fill(color.opacity(family.fillOpacity)))
                .overlay(shape.strokeBorder(color.opacity(family.strokeOpacity),
                                            lineWidth: ImportSheetMetrics.badgeStroke * sf))
                .accessibilityHidden(true)
            Text(title)
                .font(.custom("Inter-ExtraBold", size: ImportSheetMetrics.headlineText * sf))
                .tracking(ImportSheetMetrics.headlineTracking * sf)
                .foregroundColor(QStageTheme.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, BackupSheetMetrics.side * sf)
    }
}

// MARK: - Lo scorrimento con la sfumatura (.fade)

/// Il contenuto che scorre, e in fondo la sfumatura verso il fondo del foglio quando continua sotto: alta 40 al piu', si
/// accorcia con quello che manca e a fine corsa non c'e' (`ListContinuesBelow.fadeHeight`). Il modo di misurare i due fondi e'
/// quello di QLiveShowsView (A467), dove stanno le fonti.
struct ImportSheetScroll<Content: View>: View {
    let sf: CGFloat
    private let content: Content

    init(sf: CGFloat, @ViewBuilder content: () -> Content) {
        self.sf = sf
        self.content = content()
    }

    var body: some View {
        ScrollView(.vertical) {
            content
                .frame(maxWidth: .infinity)
                .background {
                    GeometryReader { geo in
                        Color.clear.preference(key: ImportSheetContentBottomKey.self, value: Self.bottom(geo))
                    }
                }
        }
        .overlayPreferenceValue(ImportSheetContentBottomKey.self) { contentBottom in
            GeometryReader { geo in
                let height = ListContinuesBelow.fadeHeight(
                    contentBottom: Double(contentBottom), viewportBottom: Double(Self.bottom(geo)),
                    maxHeight: Double(ImportSheetMetrics.fadeHeight * sf)) ?? 0
                LinearGradient(colors: [QStageTheme.bg.opacity(0), QStageTheme.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: CGFloat(height))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            // Fino al fondo del foglio: li' sotto il contenuto si vede ancora, anche se a fine corsa sta tutto sopra il fondo
            // sicuro (https://developer.apple.com/documentation/swiftui/view/ignoressafearea(_:edges:), iOS 14).
            .ignoresSafeArea(.container, edges: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Il fondo di una vista nello spazio dello schermo: come `QLiveShowsView.globalFrame`, coi due rami per lo stesso motivo.
    private static func bottom(_ geo: GeometryProxy) -> CGFloat {
        if #available(iOS 17.0, *) {
            let space: GlobalCoordinateSpace = .global
            return geo.frame(in: space).maxY
        } else {
            return geo.frame(in: .global).maxY
        }
    }
}

/// Senza misura: −∞, che `ListContinuesBelow` legge come «nessuna sfumatura».
private struct ImportSheetContentBottomKey: PreferenceKey {
    static let defaultValue: CGFloat = -.infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

// MARK: - Le righe del foglio prima di «Import», in ordine

/// Una riga del foglio, col posto vuoto sopra (× sf).
struct ImportSheetRow: Identifiable {
    enum Item {
        case refusal(String)
        case restoreButton
        /// Una riga ambra col triangolo, nella zona dei problemi.
        case problem(text: String, sub: String?, showsRule: Bool)
        case outOfRangeCard(ImportSheetContent.Card)
        case rule
        case identity
        /// «Already on this device», e le sue righe.
        case allHere
        case allHereLine(text: String, showsRule: Bool)
        case appSettings
        case includeAudio
        case note(String)
        case header(String)
        case forAll(ImportSheetContent.Kind, ImportSheetContent.Different)
        case differentCard(ImportSheetContent.Kind, ImportSheetContent.Card)
        case same(String)
        case all(ImportSheetContent.Kind, ImportSheetContent.New)
        case newCard(ImportSheetContent.Kind, ImportSheetContent.Card)
    }

    let id: String
    let item: Item
    let space: CGFloat
}

/// L'elenco delle righe. Fra due pezzi vale il piu' grande fra lo spazio sotto il primo e quello sopra il secondo: e' la regola
/// dei margini di CSS, con cui CD ha disegnato i fogli. Una parte che non c'e' non lascia un vuoto.
struct ImportSheetRows {
    static let errorID = "error"

    private var rows: [ImportSheetRow] = []
    private var spaceBelow: CGFloat = 0

    private init() {}

    private mutating func add(_ id: String, _ item: ImportSheetRow.Item, above: CGFloat = 0, below: CGFloat = 0) {
        rows.append(ImportSheetRow(id: id, item: item, space: max(spaceBelow, above)))
        spaceBelow = below
    }

    static func waiting(hasName: Bool) -> [ImportSheetRow] {
        var list = ImportSheetRows()
        list.addIdentity(hasName: hasName)
        return list.rows
    }

    static func refused(_ error: CatalogAccessError) -> [ImportSheetRow] {
        var list = ImportSheetRows()
        list.add(errorID, .refusal(error.localizedDescription), above: BackupSheetSpacing.aboveRefusal)
        if error == .importRefused {
            list.add("restore", .restoreButton, above: ImportSheetMetrics.aboveRestore)
        }
        list.add("identity", .identity, above: ImportSheetMetrics.aboveIdentityRefused)
        return list.rows
    }

    /// `error`: un import non riuscito.
    static func open(_ content: ImportSheetContent, error: String?, hasName: Bool) -> [ImportSheetRow] {
        var list = ImportSheetRows()
        list.addProblems(content, error: error)
        list.addIdentity(hasName: hasName)
        if content.isAlreadyAllHere {
            list.add("allHere", .allHere, above: ImportSheetMetrics.aboveHeadline, below: ImportSheetMetrics.belowHeadline)
            let lines = [content.songs.same, content.shows.same].compactMap { $0 }
            for (index, line) in lines.enumerated() {
                list.add("allHere.\(index)", .allHereLine(text: line, showsRule: index > 0))
            }
            if content.showsAppSettings { list.addAppSettings() }
        } else {
            if content.showsAppSettings { list.addAppSettings() }
            if content.showsIncludeAudio {
                list.add("audio", .includeAudio, below: BackupSheetSpacing.belowCard)
            }
            list.addPart(.songs, content.songs, showsChoiceNote: content.keepOrReplaceUnder == .songs)
            list.addPart(.shows, content.shows, showsChoiceNote: content.keepOrReplaceUnder == .shows)
        }
        return list.rows
    }

    private mutating func addProblems(_ content: ImportSheetContent, error: String?) {
        if let error {
            add(Self.errorID, .refusal(error), above: BackupSheetSpacing.aboveRefusal)
        }
        if let outOfRange = content.outOfRange {
            add("outOfRange", .problem(text: outOfRange.title, sub: nil, showsRule: false),
                above: rows.isEmpty ? ImportSheetMetrics.aboveProblems : 0, below: ImportSheetMetrics.belowProblems)
            for card in outOfRange.cards {
                add("outOfRange.\(card.id)", .outOfRangeCard(card), below: BackupSheetSpacing.belowCard)
            }
        }
        if let bases = content.basesLeftOut {
            add("bases", .problem(text: bases.title, sub: bases.names, showsRule: content.outOfRange != nil),
                above: rows.isEmpty ? ImportSheetMetrics.aboveProblems : 0)
        }
        if !rows.isEmpty {
            add("rule", .rule, above: ImportSheetMetrics.belowProblems)
        }
    }

    private mutating func addIdentity(hasName: Bool) {
        let isUnderTheBar = rows.isEmpty && !hasName
        add("identity", .identity,
            above: isUnderTheBar ? ImportSheetMetrics.aboveDateUnderBar : ImportSheetMetrics.aboveIdentity,
            below: ImportSheetMetrics.belowIdentity)
    }

    private mutating func addAppSettings() {
        add("settings", .appSettings, above: ImportSheetMetrics.aboveToggleAllHere, below: BackupSheetSpacing.aboveNote)
        add("settings.note", .note(ImportSheetText.appSettingsNote), below: BackupSheetSpacing.belowNote)
    }

    /// L'ultima riga messa e' «Keep yours, or replace it with the backup's.».
    private var isAfterChoiceNote: Bool {
        guard case .note(let text)? = rows.last?.item else { return false }
        return text == ImportSheetText.keepOrReplace
    }

    /// Le canzoni, o gli show: le diverse, le uguali, le nuove.
    private mutating func addPart(_ kind: ImportSheetContent.Kind, _ part: ImportSheetContent.Part, showsChoiceNote: Bool) {
        let prefix = kind == .songs ? "songs" : "shows"
        if let different = part.different {
            add("\(prefix).different", .header(different.title), above: BackupSheetSpacing.aboveHeader,
                below: BackupSheetSpacing.belowHeader)
            add("\(prefix).forAll", .forAll(kind, different), below: BackupSheetSpacing.belowForAll)
            for card in different.cards {
                add("\(prefix).different.\(card.id)", .differentCard(kind, card), below: BackupSheetSpacing.belowCard)
            }
        }
        if let same = part.same {
            // Da sola sta al posto della sezione delle diverse. Sopra vale lo spazio sotto il pezzo di prima: 14 dopo il conto e 8
            // dopo un'altra riga delle uguali (CD021, disegno P6), 8 dopo «Include audio» (disegno P5); chiede spazio solo dopo
            // la frase della scelta. ⚠️ CORRETTO A475 SEGUITO 1 — prima: da sola, sempre 14 sopra (aboveSameAlone).
            add("\(prefix).same", .same(same), above: isAfterChoiceNote ? ImportSheetMetrics.aboveSameAfterChoiceNote : 0,
                below: BackupSheetSpacing.belowCard)
        }
        if showsChoiceNote {
            add("\(prefix).choice", .note(ImportSheetText.keepOrReplace), below: BackupSheetSpacing.belowNote)
        }
        if let new = part.new {
            add("\(prefix).new", .header(new.title), above: BackupSheetSpacing.aboveHeader,
                below: BackupSheetSpacing.belowHeader)
            add("\(prefix).all", .all(kind, new), below: BackupSheetSpacing.belowAll)
            for card in new.cards {
                add("\(prefix).new.\(card.id)", .newCard(kind, card), below: BackupSheetSpacing.belowCard)
            }
        }
    }
}
