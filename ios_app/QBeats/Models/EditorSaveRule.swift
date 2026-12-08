import Foundation

// === A454 · FASE 1, MANDATO 4 (08/12/2026) — L'EDITOR CHE SALVA DA SOLO: LE REGOLE (mandato A454, par. 2.1, 2.2 d, 2.9) ===
// La decisione di Mauro del 27/11/2026 (LIBRO, riga 2026-11-27 «LE TRE DECISIONI DI PRODOTTO DELLA FASE 1 E
// L'AMMISSIBILE 20–500.», punto (3)): l'editor salva da solo, con la freccia, col cambio di stanza, con l'app in sfondo
// o chiusa, senza nessuna domanda. Qui le regole pure, per il banco: «c'e' da salvare», la scena che salva una volta sola
// per uscita, e la riga di registro di ogni punto di salvataggio. Le schermate (UI/QStage/SongEditorView.swift,
// UI/QStage/SectionEditorView.swift) le chiamano; il salvataggio passa sempre dal cancello (`QBeatsStore.updateSong`).

/// La risposta della regola «c'e' da salvare».
enum EditorSaveDecision: Equatable {
    case nothingToSave   // la copia e' uguale alla canzone con lo stesso id nella libreria: niente cancello
    case toSave          // diversa, oppure la canzone nella libreria non c'e' (il cancello risponde canzone-assente)
}

enum EditorSaveRule {

    /// I campi salvati di `Song` che il confronto guarda, coi nomi delle proprieta'. Una prova del banco li confronta con
    /// quelli che `Mirror` trova nel tipo: un campo nuovo di `Song` che il confronto non guarda fa cadere la prova.
    static let comparedSongFields = ["id", "name", "sections", "countIn", "backtrackFilename", "metronomeMode"]

    /// I campi salvati di `SongSection` che il confronto guarda (come sopra).
    static let comparedSectionFields = ["id", "name", "bpm", "beatsPerBar", "beatUnit", "repetitions", "notes",
                                        "accentPattern", "subdivisionMultiplier", "swingRatio"]

    /// La regola del par. 2.1: «niente da salvare» se la copia e' uguale alla canzone con lo stesso id nella libreria
    /// (la prima con quell'id, come la cerca `updateSong`); «da salvare» se e' diversa, o se la canzone non c'e'.
    static func decide(draft: Song, library: [Song]) -> EditorSaveDecision {
        guard let saved = library.first(where: { $0.id == draft.id }) else { return .toSave }
        return sameSaved(draft, saved) ? .nothingToSave : .toSave
    }

    /// Uguali in ogni campo salvato. I `Double` si confrontano bit per bit (`bitPattern`): un valore non toccato e'
    /// uguale a se stesso anche se non e' finito (NaN), e lo zero negativo resta diverso dallo zero.
    static func sameSaved(_ a: Song, _ b: Song) -> Bool {
        a.id == b.id
            && a.name == b.name
            && a.countIn == b.countIn
            && a.backtrackFilename == b.backtrackFilename
            && a.metronomeMode == b.metronomeMode
            && a.sections.count == b.sections.count
            && zip(a.sections, b.sections).allSatisfy { sameSaved($0, $1) }
    }

    static func sameSaved(_ a: SongSection, _ b: SongSection) -> Bool {
        a.id == b.id
            && a.name == b.name
            && a.bpm.bitPattern == b.bpm.bitPattern
            && a.beatsPerBar == b.beatsPerBar
            && a.beatUnit == b.beatUnit
            && a.repetitions == b.repetitions
            && a.notes == b.notes
            && a.accentPattern == b.accentPattern
            && a.subdivisionMultiplier == b.subdivisionMultiplier
            && a.swingRatio.bitPattern == b.swingRatio.bitPattern
    }
}

// MARK: - I punti di salvataggio e la riga di registro (par. 2.2, 2.9)

/// I punti da cui l'editor salva. Il valore e' la parola della riga di registro.
enum EditorSavePoint: String, Equatable, CaseIterable {
    case freccia = "freccia"                          // «‹ SONGS» di EDIT SONG (2.2 a)
    case save = "save"                                // «SAVE» (2.2 b)
    case sezioneSong = "sezione-song"                 // «‹ SONG» di SECTION (2.2 c)
    case sezioneDone = "sezione-done"                 // «DONE» di SECTION (2.2 c)
    case scenaInactive = "scena-inactive"             // la scena va in .inactive (2.2 d)
    case scenaBackground = "scena-background"         // la scena va in .background (2.2 d)
    case altraUscitaCanzone = "altra-uscita-canzone"  // EDIT SONG lasciato per un'altra strada (2.2 e)
    case altraUscitaSezione = "altra-uscita-sezione"  // SECTION lasciato per un'altra strada (2.2 e)
}

/// L'esito di un punto di salvataggio, per la riga di registro.
enum EditorSaveResult: Equatable {
    case nothingToSave                      // la regola del 2.1: niente cancello
    case gate(CatalogGateResponse)          // la risposta del cancello
    case songGoneStackTrimmed               // un'altra uscita con la canzone non piu' nella libreria: e' la pila di
                                            // A448 (SongListView), che non salva (decisione di A448)
    case sceneAlreadySaved                  // la scena ha gia' salvato in questa uscita (par. 2.2 d)
}

enum EditorSaveLog {
    /// La riga «[Q-STAGE][EDITOR] salvataggio …» di un punto di salvataggio: il punto, la canzone, l'esito e, per un
    /// rifiuto, il motivo.
    static func line(point: EditorSavePoint, songID: UUID, result: EditorSaveResult) -> String {
        let head = "[Q-STAGE][EDITOR] salvataggio punto:" + point.rawValue + " canzone:" + songID.uuidString
        switch result {
        case .nothingToSave:
            return head + " esito:niente-da-salvare"
        case .songGoneStackTrimmed:
            return head + " esito:niente canzone-non-nella-libreria (pila di A448)"
        case .sceneAlreadySaved:
            return head + " esito:niente gia'-salvato-in-questa-uscita-dalla-scena"
        case .gate(.salvato):
            return head + " esito:salvato"
        case .gate(.nonSalvato(let failure)):
            return head + " esito:non-salvato file:" + failure.file
        case .gate(.rifiutato(let reason)):
            return head + " esito:rifiutato motivo:" + reason.rawValue
        }
    }
}

// MARK: - La scena: una volta sola per uscita (par. 2.2 d)

/// La fase della scena, come la legge l'editor (`ScenePhase` di SwiftUI, tradotta nella vista: qui niente SwiftUI).
enum EditorScenePhase: Equatable {
    case active, inactive, background
}

/// Che cosa fa l'editor a un cambio della scena.
enum EditorSceneStep: Equatable {
    case save                   // la prima uscita da .active: prima il campo BPM, poi il salvataggio
    case alreadySavedThisExit   // un'altra fase fuori da .active nella stessa uscita: non si salva di nuovo
    case sameAsBefore           // la stessa fase di prima (la leggono due viste): niente, e niente riga
    case backActive             // di nuovo .active: la prossima uscita salvera'
}

/// Una volta sola per uscita dalla scena: .inactive e poi .background (e, al ritorno, .inactive prima di .active) non
/// salvano di nuovo. L'uscita finisce quando la scena torna .active.
struct EditorSceneExitGate: Equatable {
    private(set) var lastPhase: EditorScenePhase = .active
    private(set) var savedThisExit = false

    init() {}

    mutating func step(_ phase: EditorScenePhase) -> EditorSceneStep {
        defer { lastPhase = phase }
        if phase == lastPhase { return .sameAsBefore }
        switch phase {
        case .active:
            savedThisExit = false
            return .backActive
        case .inactive, .background:
            if savedThisExit { return .alreadySavedThisExit }
            savedThisExit = true
            return .save
        }
    }
}
