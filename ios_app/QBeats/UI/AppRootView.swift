import SwiftUI
import os

struct AppRootView: View {
    @EnvironmentObject var audioEngine: AudioEngine
    @Environment(\.scenePhase) private var scenePhase
    @State private var showSplash = true
    @State private var screen: Screen = .home
    /// Nodo A N1a — valore precedente di `screen` per il handler `.onChange`
    /// (iOS 16 dà solo il valore NUOVO). Serve a sapere DA DOVE si viene, così
    /// il handler può fermare l'audio quando la transizione LASCIA `.qLive`.
    @State private var previousScreen: Screen = .home

    /// Routing top-level della Home: commutazione di schermata (NON push).
    /// Nodo A N1b: Q-Live è una schermata dell'enum come Q-Stage — la porta
    /// della Home fa `screen = .qLive` (entry-point canonico unico); la
    /// modale UIKit è stata ritirata.
    private enum Screen { case home, qStage, qLive }

    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            withAnimation(.easeOut(duration: 0.4)) {
                                showSplash = false
                            }
                        }
                    }
            } else {
                switch screen {
                case .home:
                    HomeRootView(onOpenQStage: { screen = .qStage },
                                 onOpenQLive: { screen = .qLive })
                case .qStage:
                    // Specchio di `.qLive`. Le closure `{ screen = .home }` / `{ screen = .qLive }`
                    // vivono SOLO qui (E2, `Screen` private enum). `.qLive` ESPLICITO, non un toggle.
                    // ASIMMETRIA AUDIO VOLUTA — NON "correggere": entrare in `.qLive` NON ferma il
                    // click (solo promemoria DND, `.onChange(of: screen)` sotto); USCIRE da `.qLive`
                    // lo ferma. È il modello ratificato «sessione ≡ stanza» (BOX3 V96 punto (d)):
                    // lo stop vive al bordo-stanza, non sulla navigazione.
                    QStageRootView(onExit: { screen = .home },
                                   onSwitchToLive: { screen = .qLive })
                        .environmentObject(audioEngine)
                case .qLive:
                    // Nodo A — specchio di `.qStage`. QLiveRootView possiede il seam
                    // onExit e lo inoltra alla gerarchia Q-Live; le closure
                    // `{ screen = .home }` / `{ screen = .qStage }` vivono SOLO qui
                    // (E2, `Screen` private enum). `.qStage` ESPLICITO, non un toggle.
                    QLiveRootView(onExit: { screen = .home },
                                  onSwitchToStage: { screen = .qStage })
                        .environmentObject(audioEngine)
                }
            }
        }
        // A443 (28/11/2026, par. 2.8) — il solo presentatore degli avvisi del catalogo, sopra le schermate; sa se
        // la schermata e' Q-Live (sul palco nessun avviso del negozio). Legge `screen`, non tocca i blocchi qui sotto.
        .background {
            CatalogAlertPresenter(queue: QBeatsStore.shared.alerts, inQLive: screen == .qLive)
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onChange(of: scenePhase) { newPhase in
            UIApplication.shared.isIdleTimerDisabled = (newPhase == .active)
        }
        // Nodo A — stop-audio CANONICO su transizione + DND all'ingresso Q-Live.
        // Al PUNTO-DI-MUTAZIONE dell'enum, DETERMINISTICO — NON `.onDisappear`
        // (non-deterministico su view riusata/cachata; il vecchio
        // `LiveView.onDisappear{stop()}` è stato RIMOSSO — E1). iOS 16: `onChange`
        // dà solo il valore NUOVO → `previousScreen` fornisce il precedente.
        // Da N1b questo handler è l'UNICO trigger: stop all'uscita da `.qLive`,
        // DND all'ingresso. Copre lo step-3 RoomSwitchBar automaticamente.
        .onChange(of: screen) { newScreen in
            if newScreen == .qLive {
                audioEngine.triggerDNDReminderIfNeeded()
            } else if previousScreen == .qLive {
                audioEngine.stop()
                // A386 · FASE B2A (2D) — uscire dalla stanza chiude lo show (la stanza e il runner
                // muoiono col `switch` qui sopra): la macchina del Follower si azzera (`reset`,
                // Q12). Non è uno Stop di canzone: è la fine dello show per questo apparecchio.
                audioEngine.followerReset(reason: "uscita-dalla-stanza")
                // A386 · B2b (A2) — e «show aperto» si abbassa QUI, in modo esplicito, accanto al
                // reset: non affidato alla morte della stanza. Il Direttore che esce smette di
                // ripetere il proprio stato, e i Follower vanno FUORI (Q14, regola di palco).
                audioEngine.setShowOpen(false, origin: "uscita-dalla-stanza")
            }
            previousScreen = newScreen
        }
    }
}

/// A443 · FASE 1, MANDATO 1 (28/11/2026, par. 2.8) — il presentatore degli avvisi del catalogo. Mostra il primo della
/// fila (`CatalogAlertQueue.visible`: niente durante un tentativo, col foglio dell'import aperto o in Q-Live), un
/// avviso per volta legato al suo identificativo: la vista che porta l'alert cambia identita' (`.id`) a ogni avviso,
/// cosi' fra un avviso e il successivo la presentazione si spegne e si riaccende. Il Binding non toglie mai niente
/// dalla fila: un avviso esce solo nell'azione di «OK», col suo identificativo. Le condizioni dello schermo arrivano
/// alla fila dai valori nuovi (`onChange` con il valore che riceve, `onReceive` dal publisher del foglio), non da
/// valori catturati. Che SwiftUI mostri un alert da questa vista sotto la copertura del Debug o sotto un foglio, e il
/// secondo avviso subito dopo l'«OK» del primo, e' non misurato: sono scene della prova sul telefono.
private struct CatalogAlertPresenter: View {
    @ObservedObject var queue: CatalogAlertQueue
    let inQLive: Bool

    var body: some View {
        alertHost
            .onAppear { queue.setInQLive(inQLive) }
            .onChange(of: inQLive) { newValue in queue.setInQLive(newValue) }
            .onReceive(ImportSheetPresence.shared.$isOpen) { isOpen in queue.setImportSheetOpen(isOpen) }
    }

    private var alertHost: some View {
        let shown = queue.visible
        return Color.clear
            .frame(width: 0, height: 0)
            .alert(shown?.title ?? "",
                   isPresented: Binding(get: { shown != nil }, set: { _ in }),
                   presenting: shown) { item in
                Button(CatalogText.okButton) { queue.confirm(item.id) }
            } message: { item in
                Text(item.message)
            }
            .id(shown?.id)
    }
}
