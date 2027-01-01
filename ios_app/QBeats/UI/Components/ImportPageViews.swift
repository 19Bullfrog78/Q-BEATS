import SwiftUI

// === A477 · FASE 1, MANDATO 6, PARTE C, PEZZO E2 (31/12/2026) — I PEZZI DEL SOLO IMPORT A PAGINE ===
// Mandato A477, par. 2.3, 2.9, 2.10, 4.3 e 4.4; le misure comuni, i fogli di CD e le regole sono nella testata di
// BackupPageKit.swift. Qui la barra del risultato, chi e' il backup, «Already on this device» coi numeri grandi, «For all:» e le
// voci di «Versions».

enum ImportPageMetrics {
    // La barra del risultato (.ttl)
    static let resultGap: CGFloat = 8             // .ttl
    static let resultCheck: CGFloat = 28          // .ttl svg, la spunta
    static let resultIcon: CGFloat = 26           // .ttl svg, «=» e il triangolo
    static let whiteIconOpacity: Double = 0.86    // «=»
    static let aboveNotSaved: CGFloat = 14        // R1, «Not saved yet…» sotto la barra

    // Chi e' il backup (.big, .ex)
    static let aboveName: CGFloat = 8             // .big
    static let belowName: CGFloat = 2             // .ex, anche fra la data e il conto
    static let aboveDateAlone: CGFloat = 10       // I3: senza nome, sotto la barra
    static let belowNotice: CGFloat = 16          // I4: 8 + 8, sotto la scheda
    static let aboveNotice: CGFloat = 6           // .bn2

    // «Already on this device» (.ico, .tt, .tl)
    static let aboveBadge: CGFloat = 24           // I3
    static let aboveBadgeLow: CGFloat = 16        // la finestra bassa
    static let badgeSize: CGFloat = 72            // .ico
    static let badgeRadius: CGFloat = 20          // .ico
    static let badgeStroke: CGFloat = 1.5         // .ico.w
    static let badgeFillOpacity: Double = 0.06    // .ico.w
    static let badgeStrokeOpacity: Double = 0.14  // .ico.w
    static let badgeIcon: CGFloat = 46            // .ico svg
    static let belowBadge: CGFloat = 14           // .ico
    static let titleSide: CGFloat = 32            // .tt
    static let belowTitle: CGFloat = 18           // I3
    static let numbersGap: CGFloat = 10           // .tl
    static let numbersTop: CGFloat = 14           // .tl div
    static let numbersBottom: CGFloat = 12        // .tl div
    /// Un numero che non ci sta si rimpicciolisce, non va a capo.
    static let numberMinScale: CGFloat = 0.3

    // «For all:» (.fa1, .sg)
    static let aboveForAll: CGFloat = 16          // .fa1
    static let forAllGap: CGFloat = 8             // decisione di CC: fra la scritta e i pulsanti, sulla riga e sotto
    static let choicePadding: CGFloat = 3         // .sg, .v3: dentro, e fra i due
    static let choiceRadius: CGFloat = 12         // .sg, .v3
    static let choiceFillOpacity: Double = 0.04   // .sg, .v3
    static let forAllStrokeOpacity: Double = 0.18 // .sg
    static let voiceMinHeight: CGFloat = 38       // .sg span
    static let voiceSide: CGFloat = 11            // .sg span
    static let voiceVertical: CGFloat = 6         // .sg span
    static let voiceRadius: CGFloat = 9           // .sg span, .v3 div

    // Una voce di «Versions» (.ro.v, .v3)
    static let versionTop: CGFloat = 12           // .ro.v
    static let versionBottom: CGFloat = 14        // .ro.v
    static let aboveChoice: CGFloat = 10          // .v3
    static let valueSide: CGFloat = 4             // .v3 div
    static let valueTop: CGFloat = 6              // .v3 div
    static let valueBottom: CGFloat = 7           // .v3 div
    /// Un pulsante senza valori: 6 + 23 + 7.
    static let emptyVoiceHeight: CGFloat = 36
}

// MARK: - La barra del risultato (.ttl)

struct ImportResultBar: View {
    let heading: ImportResultHeading
    let titleFocus: AccessibilityFocusState<Bool>.Binding
    let sf: CGFloat

    private var iconSize: CGFloat {
        heading.tone == .green ? ImportPageMetrics.resultCheck : ImportPageMetrics.resultIcon
    }

    private var iconColor: Color {
        switch heading.tone {
        case .green: return QStageTheme.green
        case .neutral: return Color.white.opacity(ImportPageMetrics.whiteIconOpacity)
        case .amber: return QStageTheme.amber
        }
    }

    var body: some View {
        HStack(spacing: ImportPageMetrics.resultGap * sf) {
            BackupPageSymbol(systemName: heading.systemIcon, size: iconSize, color: iconColor, sf: sf)
            Text(heading.title)
                .backupPageType(.barTitle, sf: sf)
                .foregroundColor(QStageTheme.text)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused(titleFocus)
        }
        .padding(.horizontal, BackupPageMetrics.side * sf)
        .frame(maxWidth: .infinity)
        .frame(height: BackupPageBar.height(sf))
        .padding(.top, BackupPageMetrics.aboveBar * sf)
        .backupBarTextLimit()
    }
}

// MARK: - Chi e' il backup (.big, .ex)

/// Il nome, se c'e'; «Exported on …» in una scritta sola; il conto, dove le righe non lo dicono (rifiuto e attesa).
struct ImportPageIdentity: View {
    /// Quello di `BackupName.shown`; nil: la riga non c'e' e non lascia un vuoto.
    let name: String?
    let moment: BackupMoment
    /// «9 songs · 5 shows» (`BackupPageText.counts`).
    let counts: String?
    /// Sotto una scheda di avviso, e non sotto la barra.
    let isUnderNotice: Bool
    let sf: CGFloat

    private var aboveDate: CGFloat {
        if name != nil { return ImportPageMetrics.belowName }
        return isUnderNotice ? ImportPageMetrics.belowNotice : ImportPageMetrics.aboveDateAlone
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let name {
                Text(verbatim: name)
                    .backupPageType(.backupName, sf: sf)
                    .foregroundColor(QStageTheme.text)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(verbatim: BackupName.spokenInSheet(name)))
                    .padding(.top, (isUnderNotice ? ImportPageMetrics.belowNotice : ImportPageMetrics.aboveName) * sf)
            }
            line("\(ImportSheetText.exportedOn) \(moment.text)", spoken: moment.spokenInSheet)
                .padding(.top, aboveDate * sf)
            if let counts {
                line(counts, spoken: BackupPageText.spoken(written: counts))
                    .padding(.top, ImportPageMetrics.belowName * sf)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, BackupPageMetrics.side * sf)
    }

    /// Va a capo solo dopo un «·».
    private func line(_ text: String, spoken: String) -> some View {
        AdmissibilityWrappedLine(line: text)
            .backupPageType(.data, sf: sf)
            .foregroundColor(BackupPageColor.grey)
            .multilineTextAlignment(.leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: spoken))
    }
}

// MARK: - «Already on this device» (.ico, .tt, .tl)

struct ImportAllHere: View {
    let numbers: [BackupBigNumber]
    /// Nella finestra bassa niente riquadro con «=», cosi' i numeri si vedono.
    let isLow: Bool
    let sf: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            if !isLow {
                badge
                    .padding(.bottom, ImportPageMetrics.belowBadge * sf)
            }
            Text(ImportSheetText.alreadyOnThisDevice)
                .backupPageType(.bigTitle, sf: sf)
                .foregroundColor(QStageTheme.text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, ImportPageMetrics.titleSide * sf)
                .padding(.bottom, ImportPageMetrics.belowTitle * sf)
            HStack(spacing: ImportPageMetrics.numbersGap * sf) {
                ForEach(numbers.indices, id: \.self) { index in
                    tile(numbers[index])
                }
            }
            .padding(.horizontal, BackupPageMetrics.side * sf)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, (isLow ? ImportPageMetrics.aboveBadgeLow : ImportPageMetrics.aboveBadge) * sf)
    }

    private var badge: some View {
        let shape = RoundedRectangle(cornerRadius: ImportPageMetrics.badgeRadius * sf, style: .continuous)
        return BackupPageSymbol(systemName: ImportResultHeading.nothingChanged.systemIcon, size: ImportPageMetrics.badgeIcon,
                                color: .white.opacity(ImportPageMetrics.whiteIconOpacity), sf: sf)
            .frame(width: ImportPageMetrics.badgeSize * sf, height: ImportPageMetrics.badgeSize * sf)
            .background(shape.fill(Color.white.opacity(ImportPageMetrics.badgeFillOpacity)))
            .overlay(shape.strokeBorder(Color.white.opacity(ImportPageMetrics.badgeStrokeOpacity),
                                        lineWidth: ImportPageMetrics.badgeStroke * sf))
            .accessibilityHidden(true)
    }

    private func tile(_ number: BackupBigNumber) -> some View {
        let shape = RoundedRectangle(cornerRadius: BackupPageMetrics.radius * sf, style: .continuous)
        return VStack(spacing: 0) {
            Text(verbatim: number.number)
                .lineLimit(1)
                // https://developer.apple.com/documentation/swiftui/view/minimumscalefactor(_:), iOS 13
                .minimumScaleFactor(ImportPageMetrics.numberMinScale)
                .backupPageType(.number, sf: sf)
                .foregroundColor(QStageTheme.text)
            Text(verbatim: number.word)
                .backupPageType(.numberWord, sf: sf)
                .foregroundColor(BackupPageColor.grey)
                .lineLimit(1)
        }
        .padding(.top, (ImportPageMetrics.numbersTop + BackupPageMetrics.hairline) * sf)
        .padding(.bottom, (ImportPageMetrics.numbersBottom + BackupPageMetrics.hairline) * sf)
        .padding(.horizontal, BackupPageMetrics.rowSide * sf)
        .frame(maxWidth: .infinity)
        .background(shape.fill(QStageTheme.surface))
        .overlay(shape.strokeBorder(BackupPageColor.edge, lineWidth: BackupPageMetrics.hairline * sf))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: number.spoken))
    }
}

// MARK: - «For all:» (.fa1, .sg)

struct ImportForAllRow: View {
    /// nil: scelte miste, nessuno dei due e' acceso.
    let selected: ImportSheetChoice?
    let sf: CGFloat
    let onSelect: (ImportSheetChoice) -> Void

    var body: some View {
        // Se su una riga non ci sta, i pulsanti vanno sotto la scritta
        // (https://developer.apple.com/documentation/swiftui/viewthatfits, iOS 16).
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                label.lineLimit(1)
                Spacer(minLength: ImportPageMetrics.forAllGap * sf)
                choice
            }
            VStack(alignment: .leading, spacing: ImportPageMetrics.forAllGap * sf) {
                label
                choice
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, BackupPageMetrics.side * sf)
        .padding(.top, ImportPageMetrics.aboveForAll * sf)
    }

    private var label: some View {
        Text(ImportSheetText.forAll)
            .backupPageType(.data, sf: sf)
            .foregroundColor(BackupPageColor.grey)
            // A schermo si vede che nessuna delle due e' accesa, a voce bisogna dirlo (CD021 _2 §6).
            .accessibilityLabel(Text(verbatim: ImportSheetText.forAllSpoken(isMixed: selected == nil)))
    }

    private var choice: some View {
        let shape = RoundedRectangle(cornerRadius: ImportPageMetrics.choiceRadius * sf, style: .continuous)
        return HStack(spacing: ImportPageMetrics.choicePadding * sf) {
            voice(.keep)
            voice(.replace)
        }
        .padding((ImportPageMetrics.choicePadding + BackupPageMetrics.hairline) * sf)
        .background(shape.fill(Color.white.opacity(ImportPageMetrics.choiceFillOpacity)))
        .overlay(shape.strokeBorder(Color.white.opacity(ImportPageMetrics.forAllStrokeOpacity),
                                    lineWidth: BackupPageMetrics.hairline * sf))
        .fixedSize()
    }

    private func voice(_ side: ImportSheetChoice) -> some View {
        let isOn = selected == side
        let shape = RoundedRectangle(cornerRadius: ImportPageMetrics.voiceRadius * sf, style: .continuous)
        // Il di piu' fino a 44 e' solo area di tocco: si aggiunge dentro il tasto e si toglie fuori, il disegno non cambia.
        let extraTouch = max(0, (BackupPageMetrics.minTouch - ImportPageMetrics.voiceMinHeight * sf) / 2)
        return Button {
            onSelect(side)
        } label: {
            Text(BackupPageText.choice(side))
                .backupPageType(.choice, sf: sf)
                .foregroundColor(isOn ? QStageTheme.text : BackupPageColor.grey)
                .lineLimit(1)
                .padding(.horizontal, ImportPageMetrics.voiceSide * sf)
                .padding(.vertical, ImportPageMetrics.voiceVertical * sf)
                .frame(minHeight: ImportPageMetrics.voiceMinHeight * sf)
                .background(shape.fill(isOn ? QStageTheme.blue : Color.clear))
                .misuraPasso("perTutte[\(BackupPageText.choice(side))]", isOn ? 1 : 0) // MISURA A480
                .misura("perTutte[\(BackupPageText.choice(side))]") // MISURA A480
                .padding(.vertical, extraTouch)
                .contentShape(Rectangle())
                // Al tocco non sfuma: `BackupPagePressStyle`.
                .animation(nil, value: isOn)
        }
        .buttonStyle(BackupPagePressStyle())
        .padding(.vertical, -extraTouch)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - Le voci di «Versions» (.ro.v, .v3)

struct ImportVersionRowView: View {
    let row: ImportVersionRow
    let isFirst: Bool
    let isLast: Bool
    let sf: CGFloat
    let onSelect: (ImportSheetChoice) -> Void

    /// Il foglio si ferma alla settima tacca (`backupPageTextLimit`): li' e oltre vale la forma C2 (177).
    @Environment(\.dynamicTypeSize) private var textSize

    init(row: ImportVersionRow, isFirst: Bool, isLast: Bool, sf: CGFloat, onSelect: @escaping (ImportSheetChoice) -> Void) {
        self.row = row
        self.isFirst = isFirst
        self.isLast = isLast
        self.sf = sf
        self.onSelect = onSelect
    }

    var body: some View {
        let isBare = textSize >= .xxxLarge
        VStack(alignment: .leading, spacing: ImportPageMetrics.aboveChoice * sf) {
            texts
            choice
        }
        .padding(.horizontal, isBare ? 0 : BackupPageMetrics.rowSide * sf)
        .padding(.top, ImportPageMetrics.versionTop * sf)
        .padding(.bottom, ImportPageMetrics.versionBottom * sf)
        .modifier(BackupBoxPiece(isFirst: isFirst, isLast: isLast, isBare: isBare, sf: sf))
        .accessibilityElement(children: .contain)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: row.name)
                .backupPageType(.name, sf: sf)
                .foregroundColor(QStageTheme.text)
                .multilineTextAlignment(.leading)
                .lineLimit(BackupRowMetrics.nameLines)
                .fixedSize(horizontal: false, vertical: true)
            if let note = row.note {
                BackupPageLineText(line: note, color: row.isNoteAmber ? QStageTheme.amber : BackupPageColor.grey, sf: sf)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: row.spoken))
    }

    private var choice: some View {
        let shape = RoundedRectangle(cornerRadius: ImportPageMetrics.choiceRadius * sf, style: .continuous)
        return HStack(spacing: ImportPageMetrics.choicePadding * sf) {
            voice(.keep, values: row.phoneValues, spoken: row.spokenThisDevice)
            voice(.replace, values: row.backupValues, spoken: row.spokenBackup)
        }
        // Alti uguali: la riga prende l'altezza del piu' alto e tutti e due la riempiono.
        .fixedSize(horizontal: false, vertical: true)
        .padding((ImportPageMetrics.choicePadding + BackupPageMetrics.hairline) * sf)
        .background(shape.fill(Color.white.opacity(ImportPageMetrics.choiceFillOpacity)))
        .overlay(shape.strokeBorder(BackupPageColor.rule, lineWidth: BackupPageMetrics.hairline * sf))
    }

    private func voice(_ side: ImportSheetChoice, values: [BackupPageLine], spoken: String) -> some View {
        let isOn = row.choice == side
        let color = isOn ? QStageTheme.text : BackupPageColor.grey
        let shape = RoundedRectangle(cornerRadius: ImportPageMetrics.voiceRadius * sf, style: .continuous)
        // Come in «For all:»; coi valori il pulsante e' gia' piu' alto di 44.
        let extraTouch = values.isEmpty
            ? max(0, (BackupPageMetrics.minTouch - ImportPageMetrics.emptyVoiceHeight * sf) / 2) : 0
        return Button {
            onSelect(side)
        } label: {
            VStack(spacing: 0) {
                Text(BackupPageText.choice(side))
                    .backupPageType(.choice, sf: sf)
                ForEach(values.indices, id: \.self) { index in
                    Text(verbatim: values[index].text)
                        .backupPageType(.value, sf: sf)
                        .lineLimit(BackupRowMetrics.nameLines)
                }
            }
            .foregroundColor(color)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, ImportPageMetrics.valueSide * sf)
            .padding(.top, ImportPageMetrics.valueTop * sf)
            .padding(.bottom, ImportPageMetrics.valueBottom * sf)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(shape.fill(isOn ? QStageTheme.blue : Color.clear))
            .misuraPasso("versione[\(row.name)][\(BackupPageText.choice(side))]", isOn ? 1 : 0) // MISURA A480
            .misura("versione[\(row.name)][\(BackupPageText.choice(side))]") // MISURA A480
            .padding(.vertical, extraTouch)
            .contentShape(Rectangle())
            // Al tocco non sfuma: `BackupPagePressStyle`.
            .animation(nil, value: isOn)
        }
        .buttonStyle(BackupPagePressStyle())
        .padding(.vertical, -extraTouch)
        .accessibilityLabel(Text(verbatim: spoken))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Il contenuto di «Versions»: «For all:», poi le canzoni e gli show, senza «All», nell'ordine della regola.
struct ImportVersionsRows: View {
    let page: ImportVersionsPage
    let sf: CGFloat
    let onForAll: (ImportSheetChoice) -> Void
    let onSelect: (BackupPageSection.Kind, UUID, ImportSheetChoice) -> Void

    var body: some View {
        ImportForAllRow(selected: page.forAll, sf: sf, onSelect: onForAll)
        if let songs = page.songs {
            heading(songs, isFirst: true)
            rows(songs, .songs)
        }
        if let shows = page.shows {
            heading(shows, isFirst: page.songs == nil)
            rows(shows, .shows)
        }
    }

    private func heading(_ section: ImportVersionsPage.Section, isFirst: Bool) -> some View {
        BackupPageHeading(title: section.title, spoken: section.spokenTitle, isAllOn: nil, onTapAll: {}, isFirst: isFirst,
                          sf: sf)
    }

    private func rows(_ section: ImportVersionsPage.Section, _ kind: BackupPageSection.Kind) -> some View {
        ForEach(BackupSheetRules.placed(section.rows)) { placed in
            ImportVersionRowView(row: placed.row, isFirst: placed.isFirst, isLast: placed.isLast, sf: sf) { choice in
                onSelect(kind, placed.row.id, choice)
            }
        }
    }
}
