import XCTest

// === A477 · FASE 1, MANDATO 6, PARTE C, PEZZO E2 (31/12/2026) — LE REGOLE DELLA VISTA DEI FOGLI A PAGINE: IL BANCO ===
// Mandato A477, par. 3 e 6: ogni regola col suo caso e col caso accanto.

final class RegoleVistaA477Tests: XCTestCase {

    private typealias Rules = BackupSheetRules

    private func row(_ id: UUID, _ name: String = "Song", chosen: Bool? = true, amber: Bool = false) -> BackupPageRow {
        BackupPageRow(id: id, name: name, detail: .written("120 BPM \u{00B7} 4/4"),
                      notices: amber ? [.written("Without backing track")] : [], isChosen: chosen)
    }

    // MARK: a) la finestra bassa

    func testLaFinestraBassaComincaSotto600() {
        XCTAssertTrue(Rules.isLow(height: 599, sf: 1))
        XCTAssertFalse(Rules.isLow(height: 600, sf: 1), "600 e' gia' il foglio normale")
    }

    func testLaFinestraBassaSiMisuraA390() {
        XCTAssertTrue(Rules.isLow(height: 1_198, sf: 2), "599 a 390")
        XCTAssertFalse(Rules.isLow(height: 1_200, sf: 2), "600 a 390")
        XCTAssertFalse(Rules.isLow(height: 599, sf: 0.96), "un telefono stretto non e' una finestra bassa")
    }

    func testLiPadDiOggiELiPhone13() {
        XCTAssertTrue(Rules.isLow(height: 431, sf: 1))
        XCTAssertFalse(Rules.isLow(height: 790, sf: 1), "844 meno il posto sopra il foglio")
    }

    func testSenzaMisuraNonEBassa() {
        XCTAssertFalse(Rules.isLow(height: 0, sf: 0))
        XCTAssertFalse(Rules.isLow(height: .nan, sf: 1))
        XCTAssertFalse(Rules.isLow(height: 500, sf: .infinity))
    }

    // MARK: b) il tasto dal fondo dello schermo

    func testIlTastoA34() {
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 34, isLow: false), 34)
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 0, isLow: false), 34)
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 2, safeBottom: 0, isLow: false), 68)
    }

    func testIlTastoMaiSottoIlFondoSicuro() {
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 35, isLow: false), 35)
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 20, isLow: true), 20)
    }

    func testIlTastoNellaFinestraBassa() {
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 1, safeBottom: 0, isLow: true), 16)
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 2, safeBottom: 0, isLow: true), 32)
    }

    func testIlTastoMaiMenoDi16() {
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 0.5, safeBottom: 0, isLow: true), 16)
        XCTAssertEqual(Rules.buttonFromScreenBottom(sf: 0.25, safeBottom: 0, isLow: false), 16)
    }

    // MARK: c) il riquadro della (i)

    func testIlRiquadroSopraSeCiSta() {
        XCTAssertTrue(Rules.opensAboveInfo(barBottom: 67, infoTop: 128, bubbleHeight: 53, gap: 8), "ci sta giusto")
        XCTAssertTrue(Rules.opensAboveInfo(barBottom: 67, infoTop: 129, bubbleHeight: 53, gap: 8), "ci sta per un punto")
        XCTAssertFalse(Rules.opensAboveInfo(barBottom: 67, infoTop: 127, bubbleHeight: 53, gap: 8), "manca un punto")
    }

    func testIlRiquadroConLaIFuoriDallAlto() {
        XCTAssertFalse(Rules.opensAboveInfo(barBottom: 67, infoTop: -20, bubbleHeight: 53, gap: 8))
    }

    // MARK: d) l'identita' delle righe

    func testDueRigheConLoStessoIdSonoDue() {
        let a = UUID(), b = UUID()
        let placed = Rules.placed([row(a, "Prima"), row(b), row(a, "Seconda"), row(a, "Terza")])
        XCTAssertEqual(placed.map(\.id), [BackupRowIdentity(id: a, before: 0), BackupRowIdentity(id: b, before: 0),
                                          BackupRowIdentity(id: a, before: 1), BackupRowIdentity(id: a, before: 2)])
        XCTAssertEqual(Set(placed.map(\.id)).count, 4)
        XCTAssertEqual(placed.map { $0.row.name }, ["Prima", "Song", "Seconda", "Terza"], "nessuna riga persa o spostata")
    }

    func testLIdentitaNonCambiaDopoUnTocco() {
        let a = UUID(), b = UUID()
        let before = [row(a, "Prima"), row(b), row(a, "Seconda")]
        let after = [row(a, "Prima", chosen: false, amber: true), row(b), row(a, "Seconda", chosen: false, amber: true)]
        XCTAssertNotEqual(before, after)
        XCTAssertEqual(Rules.placed(before).map(\.id), Rules.placed(after).map(\.id))
    }

    func testLaPrimaELUltima() {
        XCTAssertEqual(Rules.placed([row(UUID()), row(UUID()), row(UUID())]).map(\.isFirst), [true, false, false])
        XCTAssertEqual(Rules.placed([row(UUID()), row(UUID()), row(UUID())]).map(\.isLast), [false, false, true])
        let alone = Rules.placed([row(UUID())])
        XCTAssertEqual([alone.first?.isFirst, alone.first?.isLast], [true, true])
        XCTAssertTrue(Rules.placed([BackupPageRow]()).isEmpty)
    }

    // MARK: L'ordine 187 A di una pagina intera

    func testLaPaginaTieneLOrdineDiQuandoSiEAperta() {
        let quiet = UUID(), amber = UUID(), show = UUID()
        func page(quietIsAmber: Bool) -> BackupListPage {
            BackupListPage(note: nil,
                           songs: BackupPageSection.choosing(.songs, [row(quiet, "Q", amber: quietIsAmber),
                                                                      row(amber, "A", chosen: false, amber: true)]),
                           shows: BackupPageSection.choosing(.shows, [row(show, "S")]))
        }
        let opened = page(quietIsAmber: false)
        let order = BackupListOrder(opening: opened)
        XCTAssertEqual(order.arranged(opened).songs?.rows.map(\.name), ["A", "Q"], "l'avviso in cima")
        let touched = page(quietIsAmber: true)
        XCTAssertEqual(order.arranged(touched).songs?.rows.map(\.name), ["A", "Q"], "un avviso nuovo non muove niente")
        XCTAssertEqual(BackupListOrder(opening: touched).arranged(touched).songs?.rows.map(\.name), ["Q", "A"],
                       "riaprendola si decide di nuovo")
        XCTAssertEqual(order.arranged(opened).songs?.title, "Songs (1 of 2)")
        XCTAssertEqual(order.arranged(opened).songs?.isAllOn, false)
        XCTAssertEqual(order.arranged(opened).shows, opened.shows)
    }

    func testLOrdineDiUnaPaginaVuota() {
        let empty = BackupListPage(note: .written("Your version stayed on this device."), songs: nil, shows: nil)
        XCTAssertEqual(BackupListOrder(opening: empty).arranged(empty), empty)
    }

    // MARK: e) la pagina aperta che non c'e' piu'

    func testLaPaginaCEFincheCELaSuaRiga() {
        let new = A476.song("Nuova"), mine = A476.song("Mia", bpm: 120)
        let theirs = A476.song("Mia", id: mine.id, bpm: 126.5)
        let outside = A476.song("Fuori", bpm: 640)
        func first(_ songs: [Song], phone: [Song]) -> ImportFirstPage {
            ImportPages(manifest: A476.manifest(songs), phoneSongs: phone, phoneSetlists: [], choices: ImportSheetChoices(),
                        backupBaseFiles: []).firstPage()
        }
        let all = first([new, theirs, outside], phone: [mine])
        XCTAssertEqual(ImportSheetPage.allCases.filter { $0.isThere(in: all) }, [.toImport, .versions, .cantImport])
        // La libreria cambia sotto il foglio: la nuova c'e' gia', la diversa e' diventata uguale.
        let later = first([new, theirs, outside], phone: [theirs, new])
        XCTAssertEqual(ImportSheetPage.allCases.filter { $0.isThere(in: later) }, [.cantImport])
        let same = first([new], phone: [new])
        XCTAssertTrue(ImportSheetPage.allCases.filter { $0.isThere(in: same) }.isEmpty)
    }

    func testINomiDellePagine() {
        XCTAssertEqual(ImportSheetPage.allCases.map(\.rawValue),
                       ["to-import", "versions", "cant-import", "imported", "replaced", "kept", "not-imported", "audio"])
        XCTAssertEqual(ImportSheetPage.allCases.map(\.title),
                       ["To import", "Versions", "Can't import", "Imported", "Replaced", "Kept yours", "Not imported", "Audio"])
        XCTAssertEqual(ImportSheetPage.allCases.filter(\.isOfResult), [.imported, .replaced, .kept, .notImported, .audio])
    }

    // MARK: Dove va a capo una riga

    func testLeRigheDellAppVannoACapoDopoIlPunto() {
        XCTAssertTrue(Rules.wrapsOnlyAtDots(.written("3 of 4 songs \u{00B7} 2 shows")))
        XCTAssertTrue(Rules.wrapsOnlyAtDots(.written("BPM 640 \u{00B7} allowed 20\u{2013}500")))
        XCTAssertFalse(Rules.wrapsOnlyAtDots(.named("Without #2 Intro \u{00B7} Outro")), "il punto e' del nome")
        XCTAssertFalse(Rules.wrapsOnlyAtDots(.written("1 incomplete show")), "senza punto va a capo dove serve")
    }
}
