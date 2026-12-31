import SwiftUI

// === A477 · FASE 1, MANDATO 6, PARTE C, PEZZO E2 (31/12/2026) — LA PRIMA PAGINA DEL RISULTATO DI UN IMPORT ===
// Mandato A477, par. 5; le misure comuni, i fogli di CD e le regole sono nella testata di BackupPageKit.swift. Dall'import o
// da «Restore this backup?»: la testata ferma nella barra, l'avviso, i due riquadri, le uguali e «Close». Che cosa dicono lo
// rende `ImportResultPages` (Models). Le pagine dietro le monta `ImportView`, come quelle prima di «Import».
struct ImportResultSheet: View {
    let page: ImportResultFirstPage
    let titleFocus: AccessibilityFocusState<Bool>.Binding
    /// Il fondo sicuro del telefono, in punti.
    let safeBottom: CGFloat
    let isLow: Bool
    let sf: CGFloat
    let onOpen: (ImportSheetPage) -> Void
    let onClose: () -> Void

    var body: some View {
        let cases = caseEntries
        VStack(spacing: 0) {
            ImportResultBar(heading: page.heading, titleFocus: titleFocus, sf: sf)
            BackupFirstPageScroll(sf: sf) {
                VStack(spacing: 0) {
                    if let notSaved = page.notSaved {
                        BackupPageNotice(text: notSaved.text, tone: .attention, sf: sf)
                            .padding(.top, ImportPageMetrics.aboveNotSaved * sf)
                    }
                    BackupSummaryBox(entries: cases, sf: sf)
                    if let alreadyHere = page.alreadyHere {
                        BackupPageCaption(line: alreadyHere, sf: sf)
                            .padding(.top, (cases.isEmpty ? BackupPageMetrics.aboveBox : BackupPageMetrics.aboveCaption) * sf)
                    }
                    BackupSummaryBox(entries: otherEntries, sf: sf)
                }
            }
            BackupPageFooter(title: ImportSheetText.close, role: .quiet, mode: .on, safeBottom: safeBottom, isLow: isLow,
                             sf: sf, action: onClose)
        }
    }

    private var caseEntries: [BackupSummaryBox.Entry] {
        let rows: [(BackupSummaryRow?, ImportSheetPage)] = [(page.imported, .imported), (page.replaced, .replaced),
                                                            (page.keptYours, .kept), (page.notImported, .notImported)]
        return rows.compactMap { row, target in
            row.map { BackupSummaryBox.Entry(row: $0, side: .opens { onOpen(target) }) }
        }
    }

    /// «App settings» non si apre; «Audio» solo se manca una base.
    private var otherEntries: [BackupSummaryBox.Entry] {
        var entries: [BackupSummaryBox.Entry] = []
        if let row = page.appSettings { entries.append(.init(row: row, side: .none)) }
        if let row = page.audio {
            entries.append(.init(row: row, side: page.audioOpens ? .opens { onOpen(.audio) } : .none))
        }
        return entries
    }
}
