# Q-BEATS — BOX 5 — Specifiche e Contratti
**Versione:** V65 — 2026-12-02
**Decisione:** 2026-12-02 — ⚠️ **il campo porta il giorno in cui la decisione è stata presa, NON quello del deposito** (R-δ.15, ratificata Mauro 06/09/2026). La data del deposito non si scrive: vive in git. ⇒ **V65 — il giro dei canonici dopo A445 e A446 (mandato A447): un capitolo nuovo in coda, «L'AMMISSIBILE NEI DATI E NEL MOTORE (A445) E LE FORME A SCHERMO DI CD007 (A446) — LE REGOLE, LE DECISIONI DEL REFEREE E I LIMITI»; una riga esistente marcata, l'invariante del DSP del battito in attesa; il riassunto in coda, «Delta V65 vs V64».**

> **Regola di aggiornamento:** aggiornare BOX5 quando cambiano spec, modello dati, token visivi, o invarianti Layer 3. NON aggiornare per avanzamento build o fix — quello va in BOX3.

**Delta V31 vs V30:**

- **Due regole NUOVE nel capitolo R-δ, nessuna delle quali esisteva prima.** **(a)** quando la data che un documento dichiara di se' e quella del suo commit divergono, nel nome della stampa d'archivio va la **prima**: lo sha7 identifica gia' il commit. Prima occorrenza reale `9edc120` (documenti datati 22/08, commit del 23/08). **(b)** le **stringhe di controllo d'integrita'** si scelgono copiandole da **una riga sola**, oppure la sonda gira sul testo **appiattito**: una stringa a cavallo di un a capo rende ZERO su un file integro. Regola nata da **quattro** falsi allarmi in due giorni (A182, A185, A187, A190).

Tutto il resto invariato da V30.

**Delta V30 vs V29:**

- **Capitolo NUOVO «VOCABOLARIO DEI DUE OROLOGI».** Lessico che separa il conteggio del motore audio da quello della grafica, e nomina i due punti dove lo scarto si vede (ACCENTO AUDIO / ACCENTO GRAFICO dentro la battuta; CAMBIO SEZIONE AUDIO / CAMBIO SEZIONE GRAFICO fra le sezioni). **Tutti e sei i nomi sono ratificati da Mauro il 22/08/2026** (mandati A176 + A178). Cinque su sei erano stati proposti diversamente dal referee e corretti da Mauro prima della ratifica: OROLOGIO MOTORE AUDIO (era «orologio motore»), ACCENTO AUDIO (era «accento sonoro»), ACCENTO GRAFICO (era «primo verde»), CAMBIO SEZIONE AUDIO (era «cambio suonato»), CAMBIO SEZIONE GRAFICO (era «cambio scritto»). Solo OROLOGIO GRAFICA è rimasto come proposto.

Tutto il resto invariato da V29.

**Delta V29 vs V28:**

- **Capitolo NUOVO «R-δ — dove vanno i file».** Prima di V29 il regime di consegna non aveva una sede operativa: viveva sparso nei mandati, e fra il 20 e il 21/08/2026 l'indirizzo Drive e' cambiato **tre volte in tre mandati, in direzioni opposte**. Il capitolo dichiara **quattro destinazioni e due sole scritture**: `C:` e `E:` si scrivono, git arriva col push, **Drive arriva da solo** come riflesso di `E:` sotto «Il mio computer». Le righe `LIBRO_MASTRO_QBEATS.md:336` e `:346` non si riscrivono: si circoscrivono. Il capitolo contiene anche il **cartello di rettifica su A159**.

- **⚠️ MARCATURA sul Delta V26 — il bullet «Canonici NON tracciati» e' SCADUTO.** Non e' riscritto: e' marcato in loco. La SCALETTA, unico soggetto rimasto a quel regime, e' tracciata dal **18/07/2026**; oggi **nessun canonico e' non tracciato**, quindi il secondo regime non ha piu' soggetto.

Tutto il resto invariato da V28.

**Delta V28 vs V27:**

- **Capitolo NUOVO «Q-Live › Shows».** Prima di V28 BOX5 non conteneva nulla sulla stanza Q-Live: misurato a fonte sul blob `9a0243447dd04e41930c70c48ff26acf400278d6` (BOX5 V27 a `4b55686c04e3bd14ccf06c31b5e89e74a38341ab`), le stringhe `QL-SHOWS`, `Q-Live`, `Remove`, `Q20` e `alert` rendono **0** tutte e cinque **in quattro notazioni** (righe / occorrenze × sensibile / insensibile al caso); controlli positivi sullo stesso file: `Q-Stage` 5 · `Token` 4 · `metronomo` 5 (righe, insensibile al caso) · `BOX5` 11 (occorrenze). Il capitolo raccoglie il contratto delle dieci righe QL-SHOWS, la forma della riga, il congedo tastiera, il menu «···» e «Remove from Q-Live».

- **⚠️ IL CATALOGO DEI TOKEN COLORE NON ENTRA IN V28 — va in V29.** La sezione «Token visivi — UNICA FONTE DI VERITÀ» resta invariata da V22, byte per byte. Ratifica Mauro 28/07; il motivo è già inciso in `BUGS_QBEATS.md` v44: «Il catalogo completo dei token va misurato contro il codice a HEAD prima di essere inciso — atomo a sé, non in coda a un'altra consegna.» **Conseguenza sulla citazione:** il deliverable CD `2026-07-27_BOX5-V28__Token-Colore-PAYLOAD.md` porta nel proprio nome una versione che NON lo contiene. Il payload resta valido e **non si riemette**; il suo bersaglio è **V29**. Chi lo cita scriva V29, non V28.

- **Nessun nome d'atomo nel capitolo.** Il capitolo descrive il **comportamento dello schermo**, non il calendario di costruzione: nessuna etichetta d'atomo compare, nemmeno dove le fonti la portano — quella che le fonti usano più spesso è sotto disambiguazione (tre lavori distinti la portano), e chi-costruisce-cosa vive nella SCALETTA. Dove una fonte formula una clausola come sequenza («prima si costruisce X, poi Y»), qui se ne incide il **contenuto** — che cosa fa lo schermo, e che cosa a HEAD non esiste — mai la sequenza. La sostituzione è dichiarata riga per riga dove avviene, così che nessun «verbatim» copra un testo trasformato in silenzio.

Tutto il resto invariato da V27.

**Delta V27 vs V26:**

- **BOX3 e BOX5 escono dai «canonici NON tracciati» ed entrano nei TRACCIATI** — commit `edaa80f`, 21/07/2026. Da lì vivono in root come `BOX3_QBEATS.md` e `BOX5_QBEATS.md`, tracciati in git, con `-text` in `.gitattributes`. Si modificano **in place**: il diff si legge riga per riga e le versioni precedenti stanno nella storia git, non in un file separato. Il bullet «Canonici NON tracciati» del Delta V26 è riscritto di conseguenza e resta valido per la sola SCALETTA. Per BOX3/BOX5 vale ora la **prescrizione** del bullet «Canonici TRACCIATI» — estrarre dal blob con `git show <commit>:<path>`, mai copiare dal file di lavoro — ma **non la motivazione scritta lì**: vedi la rettifica qui sotto.

- **RETTIFICA 21/07/2026 — il messaggio di commit di `edaa80f` motiva male il proprio vincolo.** Quel messaggio afferma che seguire il vecchio bullet «Canonici NON tracciati» produrrebbe, per BOX3/BOX5, la corruzione silenziosa descritta nel bullet dei tracciati. **È falso, e la rettifica vive qui perché un messaggio di commit è pushato e non si corregge.** Quella corruzione nasce dal divario CRLF-su-disco / LF-nel-blob, che è reale per `LIBRO_MASTRO_QBEATS.md` e `BUGS_QBEATS.md` ma **non esiste per BOX3 e BOX5**: lo stesso commit `edaa80f` ha messo `-text` su entrambi, e disco e blob coincidono al byte (verificato). Una copia dal disco non li corromperebbe. Il difetto reale del vecchio bullet era un altro, e regge: dichiarava «non esiste blob» — falso da `edaa80f` — e prescriveva una verifica d'impronta sorgente↔destinazione **non ancorata a un commit**, cioè una copia di cui non si sa a quale stato del documento corrisponda. Il vincolo di `edaa80f` era giusto; la ragione scritta accanto no. ⚠️ **STALE dal 2026-08-30.** Il commit `b962c48` estende `.gitattributes` con `-text` anche a `BUGS_QBEATS.md` e `LIBRO_MASTRO_QBEATS.md`: **da quella data disco e blob coincidono su entrambi, CR 0.** Verificato alla punta in `A331`. La riga resta come scritta — si marca, non si riscrive.

- **Formato dei canonici propagati a E:/project — nome PER VERSIONE, con data e commit di estrazione in coda** (ratificato Mauro 21/07/2026). Forma: `BOX3_V98_2026-07-22_edaa80f.md`. Due motivi, entrambi vincolanti. **(1)** Su E: il file è una **stampa**, non l'originale: il nome per-versione lo distingue a colpo d'occhio dal file a nome fisso che vive nel repo, ed evita di ricostruire su E: la trappola-per-nome che ha già prodotto le due `SCALETTA` omonime e divergenti. **(2)** Il commit in coda rende la stampa **verificabile**: la sua impronta deve coincidere con quella del blob a quel commit, e il controllo resta eseguibile con un comando anche fra anni. ⚠️ **L'archivio esistente non si tocca:** i file da V8 a V97 restano col nome che hanno.

Tutto il resto invariato da V26.

**Delta V26 vs V25:**

- **Formato dei canonici propagati a E:/project — due regimi, secondo il tracciamento git.**
  · **Canonici TRACCIATI** (`BUGS_QBEATS.md`, `LIBRO_MASTRO_QBEATS.md`, `HANDOFF/**`): lo snapshot si produce ESTRAENDO DAL BLOB GIT (`git show <commit>:<path>`), MAI con Copy-Item dal file di lavoro. Il file di lavoro in root è CRLF, il blob è LF: i 32 snapshot storici su E: sono tutti LF, e una copia dal disco produrrebbe l'unico CRLF in mezzo a 32 LF — corruzione invisibile, scoperta mesi dopo. La verifica confronta l'impronta con quella del BLOB, non con quella del file su disco. ⚠️ **STALE dal 2026-08-30.** Il commit `b962c48` estende `.gitattributes` con `-text` anche a `BUGS_QBEATS.md` e `LIBRO_MASTRO_QBEATS.md`: **da quella data disco e blob coincidono su entrambi, CR 0.** Verificato alla punta in `A331`. La riga resta come scritta — si marca, non si riscrive.
  · **Canonici NON tracciati** (dal 21/07/2026 la sola SCALETTA — vive fuori da git): l'estrazione da git è IMPOSSIBILE, non esiste blob. La copia dal disco è l'unica via → la verifica è un confronto d'impronta sorgente↔destinazione (stesso sha256 alle due estremità), e il formato del file sorgente È il formato canonico per definizione. ⚠️ **Limite noto del regime, ed è la ragione per cui se ne esce appena possibile:** un'impronta sorgente↔destinazione non è ancorata a un commit, quindi certifica che la copia è fedele ma NON a quale stato del documento corrisponda. **BOX3 e BOX5 sono usciti da questa categoria con `edaa80f` (21/07/2026)** e seguono ora il bullet «Canonici TRACCIATI» qui sopra — con la qualificazione della RETTIFICA nel Delta V27: ne vale la **prescrizione** (estrarre dal blob), non la **motivazione** CRLF/LF, che per loro non si applica.
  ⚠️ **MARCATURA 21/08/2026 — QUESTO BULLET E' SCADUTO, E LO ERA GIA' QUANDO FU SCRITTO.** ⛔ **Non si riscrive: si marca qui.** La SCALETTA — unico soggetto rimasto a questo regime — **e' TRACCIATA dal commit `fe6d34b` del 18/07/2026** («SCALETTA_ATOMI_S6 tracciata in git, cambio di regime, contenuto invariato»), cioe' **tre giorni PRIMA** di `edaa80f` (21/07/2026), in occasione del quale questa frase fu scritta. ⇒ La clausola «dal 21/07/2026 la sola SCALETTA — vive fuori da git» **era gia' falsa nel momento in cui e' stata incisa**. **[M] Verificato a fonte il 21/08/2026:** `git ls-files` rende tracciati **tutti e cinque** i canonici — LIBRO, BUGS, BOX3, BOX5, SCALETTA. ⇒ **Il regime «canonici NON tracciati» non ha piu' alcun soggetto**, e la sua prescrizione — copia dal disco con confronto d'impronta — **non si applica oggi a nulla**. ⚠️ **[A] Il difetto non fu la scadenza, fu la fretta:** la frase enunciava una regola su un file di cui non era stato misurato il tracciamento, tre giorni dopo che era cambiato.
  · **Regola generale:** non si dichiara mai una propagazione «verde» senza aver confrontato un'impronta con la sorgente giusta per il regime del file. Nato 17/07/2026, dopo che un prompt di propagazione diceva «Copy-Item dal disco» per un file tracciato e sarebbe passato verde producendo corruzione silenziosa.

Tutto il resto invariato da V25.

**Delta V25 vs V24:**

- **Invariante `@Published` (riga «@Published assignment») annotato — equivalenza `@MainActor`.** Il testo storico imponeva ESCLUSIVAMENTE `DispatchQueue.main.async`. Un tipo dichiarato `@MainActor` a livello di classe (es. `QBeatsStore`) soddisfa lo stesso invariante con garanzia più forte (compile-time, non runtime) e non richiede `DispatchQueue` esplicito. Annotazione, non cambio di intento. Esito accertamento 13/07 (sha `3c1a21a0…`), verdetto referee [C]. Tutto il resto invariato da V24.

**Delta V24 vs V23:**

- **Fix package Fase D "Rafforzamento modalità Direttore" (28/05/2026):** guard start/stop e BPM estesi a tutti gli stati (`isRunning` rimosso, Bug 5 + Bug 5-BPM fix). Modello fresh play branching evoluto da 3 a 4 rami (Director standalone ratificato — chiude latenza 1.j). Rimosso claim stale "tre callback condividono guard" — ogni callback documentato separatamente. **Default LinkMode corretto da `.direttore` a `.collaborativa`** (commit `cb92faa` 24/05/2026 — BOX5 V23 lo documentava ancora erroneamente come `.direttore`). Tutto il resto invariato da V23. ⛔ **MARCATURA 30/08/2026 (A287) — QUESTA RIGA E' SCADUTA: IL DEFAULT NON E' PIU' `.collaborativa`. Zero parole riscritte sopra: si marca.** A `8a9faad` il codice dichiara **`.standalone`** in **TRE** punti indipendenti, non due: `AppSettings.swift:22` (il valore persistito), `AudioEngine.swift:283` (`_linkMode`, copia privata dell'audioQueue) e `AudioEngine.swift:55` (`currentLinkMode`, la copia pubblicata alla UI). Sonda per EFFETTO su chi **scrive** il campo con un default, non per nome. **La seconda sede di questo stesso fatto e' la riga-spec del capitolo «Invarianti tecnici Layer 3», marcata anch'essa.**

**Delta V23 vs V22:**

- **Correzione baseline scaling responsive 430pt → 390pt.** V22 dichiarava erroneamente `iPhone 13 portrait = 430pt larghezza` e tutte le percentuali in BOX5 erano calcolate su 430. Misurazione empirica 18/05/2026 (commit `adfcc39` Fase 1 TD #23) con `os_log(.default, "[QBEATS][ScaleFactor] geo.size.width = %f", geo.size.width)` su iPhone 13 portrait reale ha riportato **`390.000000`**. La specifica Apple iPhone 13 portrait è 390pt, non 430 (430pt è la specifica di iPhone 14/15 Plus o iPhone 14/15 Pro Max). La calibrazione V22 era teorica e sbagliata.
- **Cambio pattern: percentuali pre-calcolate → `pt_originale * scaleFactor`.** V22 indicava per ogni callsite font la percentuale calibrata (es. `geo.size.width * 0.065`). V23 sostituisce con il pattern moltiplicativo `pt_originale * scaleFactor` dove `scaleFactor = geo.size.width / 390` calcolato una sola volta in `LiveView.swift` e propagato come parametro `CGFloat` esplicito a tutti i sub-View che ne hanno bisogno. Vantaggi: leggibilità (la pt originale resta visibile nel codice = facile cross-reference con il design), unica fonte di verità del denominatore, propagazione esplicita evita catture implicite ambigue. Esempio: `song name 28pt` → `.font(.jbMono(.bold, size: 28 * scaleFactor))` (era `geo.size.width * 0.065`).
- **`scaleFactor` propagation pattern** (V23 — NUOVO): `LiveView` calcola `scaleFactor` dentro il `GeometryReader { geo in ... }` come `let scaleFactor: CGFloat = geo.size.width / 390`. Lo passa come parametro a tutti i sub-View della Vista LIVE che hanno callsite font. ButtonStyle (es. `OverlayStopButtonStyle`) riceve `scaleFactor` come parametro all'init, NON cattura dall'ambiente. Sub-component nested (es. `MixerChannelView` dentro `MixerOverlayView`) ricevono propagazione esplicita dal parent. **Niente cattura implicita.**
- **TD #23 chiuso V63** post-test su iPhone 13 (verde pixel-identico, `scaleFactor = 1.0`) + iPad portrait (verde proporzionato, `scaleFactor ≈ 1.97` su iPad pre-2018 a 768pt). Validato empiricamente, NON più tech debt.
- **Backlog CD raccolto in sessione 17-18/05/2026** (CD-1 schermata iniziale Vista LIVE "standby vestito", CD-2 perimetro rosso pulsante standby tra canzoni, CD-3 bottone "Ricomincia setlist" a fine setlist). Da consegnare a CD nel brief Fase 4 Vista Emergenza.

Tutto il resto invariato da V22: identità progetto (iPhone + iPad universal portrait v1), modello dati, token visivi, contratti Layer 3 esistenti, specifica vincolante L1.b "Fade scatta SOLO a fine vera", Task D (chiuso V53), Limite v1 Modalità Direttore, struttura file, backlog, decisioni UX 09/05, decisioni V22 (Strada A scaling proporzionale, TARGETED_DEVICE_FAMILY universal, API vietate Dynamic Type).

---

## Identità progetto

**Q-BEATS** — metronomo e sequencer live nativo iOS per musicisti professionisti.
**iPhone + iPad universal, portrait v1.** Livello: AUM / Cubasis / Drambo.

| Voce | Valore |
|---|---|
| Bundle ID | `com.bullfrog.qbeats` |
| Team ID | `X42CX3ZP3T` |
| iCloud Container | `iCloud.com.bullfrog.qbeats` |
| iOS deployment target | 16.0 |
| **Device family v22** | **Universal — `TARGETED_DEVICE_FAMILY` non impostato in `project.yml`, default Xcode `1,2` (iPhone + iPad). Decisione esplicita V55** |
| **Orientation v1** | **Portrait obbligato su tutti i device. Landscape iPad ("Vista Bella v2") rimandato a v2 reale** |
| **Layout strategy v1** | **Stesso layout componenti per tutti i device (Strada A — scaling proporzionale). Font/spacing ≥ 20pt tramite `pt_originale * scaleFactor` con `scaleFactor = geo.size.width / 390` (V23). Strada B (layout iPad dedicato multipanel) rimandata a v2 reale** |
| Repository | `github.com/19Bullfrog78/Q-BEATS` |

⚠️ **MARCATURA 14/09/2026 (mandato A348) — LA RIGA «Layout strategy v1» QUI SOPRA È SUPERATA, non cancellata.** Decisione di Mauro dell'11/09/2026, verbatim: «IPAD però è DA FARE A PARTE NON PUO PRENDERSI I CONNATATI DI IPHONE 13. DEFINITO IL FORMATO PER IPHONE DEFINIREMO IL FORMATO PER IPAD.» ⇒ L'iPad si fa a parte, dopo l'iPhone; la Strada A resta la storia di come si è arrivati fin qui. LIBRO v82, Sez.2 riga `2026-09-11`. La scala di palco (capitolo «Token visivi») è **solo iPhone** per la stessa ragione.

**Attori:**
- **Mauro** — supervisore, decisore, tester su device (Windows-only, debug via iMazing Console)
- **Claude referee** — arbitro tecnico senior, review ogni decisione architetturale
- **Claude Code (CC)** — implementazione Swift/SwiftUI Layer 3
- **Claude Design (CD)** — wireframe, mockup, specs visive — nessun codice Swift

**Flusso handoff:** CD produce → referee valida → Mauro approva → CC implementa.

**Device:**

| Device | Ruolo | Connettore | `geo.size.width` portrait |
|---|---|---|---|
| iPhone 13 | Sviluppo e test (baseline scaling — `scaleFactor = 1.0`) | Lightning | **390pt** (misurato empiricamente 18/05/2026) |
| iPhone 15+ | Produzione | USB-C — HDMI + audio interface simultanei via adattatore | ~393pt o 430pt secondo modello |
| iPad mini / iPad pre-2018 | Target leggio piccolo | Lightning/USB-C | **768pt** (`scaleFactor ≈ 1.97`) |
| iPad mini 8.3" (2021+) | Target leggio piccolo | USB-C | **744pt** (`scaleFactor ≈ 1.91`) |
| iPad Pro 11" | Target leggio | USB-C | **834pt** (`scaleFactor ≈ 2.14`) |
| iPad Pro 12.9" | Target leggio fisso | USB-C | **1024pt** (`scaleFactor ≈ 2.63`) |

**Hardware validato:** Behringer UMC404HD (4 uscite, class-compliant) · Adattatore Ticenpe MFi Lightning→USB-A · Akai MPK Mini 3 (validato con tap tempo MIDI Learn 17/05/2026)

---

## Architettura — Strada B (INVIOLABILE)

```
LAYER 3 — Swift / SwiftUI + ObjC++ Bridge        🔄 IN CORSO
LAYER 2 — CoreMIDI C-API + Sequencer PPQN-960 + Ableton Link    ✅ CHIUSO
LAYER 1 — AVAudioEngine (AVFAudio) + C++ DSP Engine      ✅ CHIUSO
```

**REGOLA ASSOLUTA:** qualsiasi problema visivo si risolve ESCLUSIVAMENTE in Layer 3. MAI toccare Layer 1/2 per problemi di carrozzeria.

---

## Modello dati — Ratificato

(invariato da V22, vedi `ARCHIVIO.MD/12_05_2026/BOX5_V22_12_05_2026.md` sezione "Modello dati — Ratificato")

---

## AudioEngine — @Published Properties

(invariato da V22)

---

## AudioEngine — Altri membri esposti (non @Published)

(invariato da V22)

---

## MIDI Learn — Ratificato

(invariato da V22)

---

## Token visivi — UNICA FONTE DI VERITÀ

(invariato da V22)

⚠️ **Da V48 questo capitolo ha la sua prima voce vera.** «(invariato da V22)» qui sopra resta come storia: i token di V22 non sono stati toccati; la scala di palco qui sotto li **supera dove si mette mano** (regola 2.7), non li riscrive.

### SCALA DI PALCO — P = 17, SOLO iPHONE (ratificata Mauro 11/09/2026 · incisa A348, 14/09/2026)
⚠️ **MARCATURA 04/10/2026 (A390) — NEL PLAYER NUOVO FANNO FEDE I CORPI DEL FOGLIO RATIFICATO.** Per il player del Solo vale il foglio `DESIGN/QLive_Nav/2026-10-04_QLive-Player_G1-SOLO-REV17_390x844_1.html` (LIBRO, riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC»). Fra l'altro: niente maiuscolo spaziato (punto 22); il nome della sezione a corpo fisso, Inter 800, 42, sotto la regola del gigante di questa tabella (STAGE-NEXT e «Regola del gigante», punto 51). I pavimenti P = 17 restano. Il resto di Q-Live usa questa tabella finché non si rifà.
**Criterio:** il COMFORT a 30 cm, device in funzione, musicista che suona — non la leggibilità minima. Nasce dalla richiesta di Mauro del 10/09 e da due prove sue su iPhone 13 con schede di CD; i numeri di Mauro (prova 2, a gradini, 11/09, verbatim): «1. etichetta 21 · 2. riga mista 17 · 3. riga lunga 17 · 4. eticheta tasto 17» — **pavimenti, non tetti**. Le ratifiche 2.1-2.7 per intero: LIBRO v82, Sez.2, riga `2026-09-11` «LA SCALA DI PALCO».

**Pavimento P = 17 su base 390. Le scritte in maiuscolo spaziato grigio salgono a 21** (1,25 × 17 = 21,25 → 21): la regola segue lo STILE, non il ruolo. **Perimetro** (Mauro, 11/09): dentro Q-Live vale piena, lista degli show compresa; in Q-Stage, editor e impostazioni basta 17 e non si applica il 21, perché lì il telefono è in mano e non sull'asta. **Applicazione:** dove si mette mano, non come passata su tutta l'app.

| Token — dove vive | Formula | px | Famiglia · peso | Spaziatura | Colore |
|---|---|---|---|---|---|
| **STAGE-SECONDARY** — sottoriga ambra, etichette di tasto in minuscolo, note | 1,00 × 17 | **17** | JetBrains Mono 500-700 | 0,3 | bianco 0,60 |
| **STAGE-CAPS** — occhielli, gesto del velo, chrome della testata | 1,25 × 17 = 21,25 | **21** | JetBrains Mono 600 | 1,5 | bianco 0,60 |
| **STAGE-BODY** — nomi delle canzoni, azioni nei pannelli | 1,25 × 17 = 21,25 | **21** | Inter 600 | −0,1 | bianco 0,82 |
| **STAGE-DATA** — contatore, BPM, metrica | 1,25 × 17 = 21,25 | **21** | JetBrains Mono 500 | 0,6 | bianco 0,82 |
| **STAGE-TITLE** — nome dello show nel dettaglio, titolo del popover | 2,00 × 17 | **34** | Inter 800 | −0,6 | bianco pieno |
| **STAGE-NEXT** — la sezione che viene dopo, pavimento del gigante | 2,60 × 17 = 44,2 | **44** | Inter 900 | −1,2 | bianco pieno |
| **STAGE-HERO** — nome di sezione in play, nome canzone sul velo | 4,00 × 17 | **68** | Inter 900 | −1,6 | bianco pieno |

- **Arrotondamento** all'intero più vicino (0,5 va in su). **Contrasto minimo 4,5:1** sul fondo reale `#0e0e10`; misurati nel foglio: 0,60 = 7,26:1 · 0,82 = 12,97:1 · bianco = 19,29:1.
- **Regola del gigante:** ≤ 12 caratteri una riga (HERO scende da 68 fin dove serve, mai sotto 44) · ≥ 13 caratteri due righe a 44 · oltre 25 caratteri ellissi.
- **Fra device (solo iPhone):** `dimensione = max(pavimento, base × scaleFactor)`, `scaleFactor = larghezza / 390` (Delta V23, righe 68-69 di questo documento). iPhone SE e mini (375): vince il pavimento. Plus e Max (428-430): vince la misura scalata (17 × 1,103 = 18,75 → 19).
- **Le distanze crescono col pavimento:** k = 17/13 = 1,308. Lo scaffale ratificato **41 diventa 54** (Mauro, 11/09 — chiude la «domanda aperta ②» del foglio CD). Vale per ogni distanza incisa quando il pavimento era 13. ⚠️ **Decisione del referee (A348, 3.5): lo scaffale della LAMELLA è 41, non 39.** Misura: il foglio CD del 30/08 (`DESIGN/QLive_Nav/2026-08-30_QLive-Player_IL-VELO-DICE-DA-DOVE__END-SHOW-sullo-scaffale-e-sei-decisioni-incise__390x844.html`) scrive **41** per lo scaffale del bivio (`:348`) e **39** per la lamella delle facce 2 e 3 (`:352-353`).
- **Etichette dei tasti:** minuscolo grassetto a 17, parole corte («Kill», non «Kill base») — il caso che Mauro ha provato.

**Fonte:** foglio CD `2026-09-11_QLive_LA-TABELLA-FINALE__P17-e-le-maiuscole-a-21__1860x3440.html` (mandato CD `QB-2026-09-11-CD5-TABELLA-FINALE`), letto da CC il 14/09/2026 su Drive — cartella `Qbeats_IN_CD`, id `1bs0YWxdQRsMB_EUrq-IXB-fshhoA1Lbb`, 38.233 byte per Drive, caricato il 13/09 alle 17:26 UTC; **non presente su `E:` né in `DESIGN/`**; sha256 `270af77c…abadb4c1` **riportata dal mandato, non rimisurata da CC** (nessuna copia byte-esatta su disco). Verificato da CC valore per valore contro il foglio: **coincide**. Entra nel deposito con mandato separato. ⚠️ Il foglio dichiara (§5.4) una **mano non sua** — l'arrotondamento 19/24/29 — ⇒ R-δ.19. ⚠️ Il foglio afferma che la data dello show sta dentro `Setlist.name` citando CLAUDE.md §4: **falso**, `Setlist` ha `date: Date` separato (`Models/Setlist.swift:5-6` @ `84e21ee1`) e `CLAUDE.md` non lo dice (né è una fonte: `CLAUDE.md:7`).

---

## VOCABOLARIO DEI DUE OROLOGI — ratificato Mauro 22/08/2026

REGOLA UNICA: ogni cosa esiste in versione AUDIO e in versione GRAFICO.
Il difetto è SEMPRE la distanza fra le due, mai una delle due "sbagliata".

I due conteggi:
· OROLOGIO MOTORE AUDIO — il conteggio dei battiti tenuto dal motore audio.
  Riparte da zero SOLO quando il motore viene fermato e riavviato.
· OROLOGIO GRAFICA — il conteggio su cui il display costruisce battute e
  sezioni. Riparte da zero a OGNI rientro nel player.

Dentro la battuta:
· ACCENTO AUDIO — il click a frequenza diversa, prodotto dal motore audio.
· ACCENTO GRAFICO — l'accento reso dalla grafica. Oggi è il primo pallino
  verde della battuta; «primo pallino verde» è COME È RESO OGGI, non il nome
  della cosa. Se il disegno cambia, il nome resta.

Fra le sezioni:
· CAMBIO SEZIONE AUDIO — il motore comincia a suonare la sezione successiva.
· CAMBIO SEZIONE GRAFICO — il display aggiorna nome e numero della sezione.

⛔ VIETATA OGNI FORMA CON UN COLPEVOLE. Sono false due volte: nessuno dei
due orologi sbaglia — ciascuno è corretto rispetto a sé stesso — e una
frase con un soggetto attribuisce comunque la colpa a uno dei due.
⛔ Vietate quindi anche «l'ACCENTO AUDIO non cade sull'ACCENTO GRAFICO» e
«il CAMBIO SEZIONE GRAFICO non coincide col CAMBIO SEZIONE AUDIO»: hanno
un soggetto. Vietate a maggior ragione «l'accento è sfasato», «l'accento è
sbagliato», «la sezione è sbagliata».

LE FORME CORRETTE SONO SIMMETRICHE, senza soggetto:
· «ACCENTO AUDIO e ACCENTO GRAFICO NON COINCIDONO»
· «CAMBIO SEZIONE AUDIO e CAMBIO SEZIONE GRAFICO NON COINCIDONO»
Causa, da nominare sempre insieme: i due orologi sono partiti da punti
diversi. L'oggetto del difetto è LA DISTANZA FRA DUE OROLOGI.

⚠️ REGOLA DI RIPARAZIONE — asimmetrica, e non contraddice quanto sopra:
descrivere è simmetrico, riparare no. L'OROLOGIO MOTORE AUDIO è IL
RIFERIMENTO: è ciò che la band sente, gira in tempo reale, e NON SI TOCCA
per rimediare a uno sfasamento. È l'OROLOGIO GRAFICA che deve riallinearsi
su di lui. ⛔ Chiunque proponga di modificare il motore audio per far
coincidere i due deve prima superare questa riga.
Ratificato Mauro 22/08/2026.

Tutti e sei i nomi sono ratificati da Mauro il 22/08/2026. CINQUE SU SEI
erano stati proposti diversamente dal referee e corretti da Mauro:
OROLOGIO MOTORE AUDIO (era «orologio motore»), ACCENTO AUDIO (era «accento
sonoro»), ACCENTO GRAFICO (era «primo verde»), CAMBIO SEZIONE AUDIO (era
«cambio suonato»), CAMBIO SEZIONE GRAFICO (era «cambio scritto»; quei due
non erano italiano). Solo OROLOGIO GRAFICA è rimasto come proposto.

COMPORTAMENTO ATTESO AL RIENTRO NEL PLAYER — ratificato Mauro 22/08/2026.

Ragionamento di Mauro, nelle sue parole:
(1) premendo STOP prima di uscire, al rientro grafica e audio ripartono
    correttamente;
(2) NON premere STOP è una SCELTA DELL'UTENTE: significa che non vuole
    fermare l'audio, per i più disparati motivi. Il motore infatti continua
    a suonare anche nelle videate Shows e Dettaglio;
(3) ⇒ al rientro nel player, poiché l'utente ha scelto di non fermare la
    canzone, la grafica NON deve ripartire da zero: deve RECUPERARE LA
    POSIZIONE DELL'AUDIO E ALLINEARSI AD ESSO. Ripartire da zero è il
    difetto.

⇒ QUESTO È IL REQUISITO. Non è una preferenza estetica: la grafica che
riparte da zero sta ignorando una scelta esplicita dell'utente.

⚠️ PRECISAZIONE TECNICA DEL REFEREE — RETTIFICATA 22/08/2026, misurata a
`4629ee9`. Una versione precedente di questa riga diceva che il motore
«scarta la posizione senza consegnarla a nessuno» e che la grafica «non ha
modo di chiedere». ERA FALSA, e la falsificazione è di CC (referto A181),
rimisurata dal referee. In realtà:
· il DSP C++ espone un accessore PUBBLICO della posizione dentro la battuta;
· il ponte lo legge in produzione (zero compilazione condizionale nel file);
· il flag di accento per-battito ATTRAVERSA GIÀ il confine C→Swift e viene
  letto dentro AudioEngine;

⇒ CIÒ CHE MANCA È UN SOLO PASSAGGIO, L'ULTIMO: AudioEngine non ripubblica
quell'informazione alla vista — il messaggio che raggiunge la grafica a
ogni battito porta SOLTANTO il numero progressivo del battito.

⛔ CHI RIPARERÀ NON DEVE COSTRUIRE UN CANALE NUOVO: il canale esiste e
arriva già fino a Swift. Va esteso l'ultimo tratto. ⛔ E non deve toccare
il motore audio: vedi la REGOLA DI RIPARAZIONE sopra.

⛔ Questo comportamento atteso NON contraddice la simmetria della
descrizione: descrivere il sintomo resta senza colpevole (i due orologi
partono da punti diversi); il comportamento atteso e la riparazione sono
asimmetrici, e puntano entrambi nella stessa direzione — è la grafica che
si riallinea, il motore audio non si tocca.

---

## Vista LIVE — Spec complete
⚠️ **MARCATURA 04/10/2026 (A390) — IL PLAYER DEL SOLO È RATIFICATO NEL DISEGNO DI CD.** Dal 04/10, per il player nuovo, fanno fede il foglio `DESIGN/QLive_Nav/2026-10-04_QLive-Player_G1-SOLO-REV17_390x844_1.html` e la riga del LIBRO `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC», per tutto questo capitolo: griglia, testata, LED, contatore, gigante, Next, maniglia, tasti, mixer, veli, schermo Stop, fine scaletta. Il capitolo resta la descrizione del player di prima del Giro 1, e della grafica di Direttore e Follower finché non si rifanno. ⚠️ **MARCATURA 05/10/2026 (A396) — PER IL PLAYER DEL SOLO FA FEDE LA REV18.** Dal 05/10 il foglio del player del Solo è `DESIGN/QLive_Nav/2026-10-05_QLive-Player_G1-SOLO-REV18_390x844_1.html`, ratificato da Mauro (LIBRO v89, riga `2026-10-05` «RATIFICA DELLA SOLO REV18 (PLAYER DEL SOLO, GIRO 1)»). Tiene la REV17 come base, con misure, parole e schermi; cambia la console in moto (a canzone in corso restano accesi solo Mixer e Stop) e aggiunge i casi che la REV17 non disegnava (punti 106-114). La REV17 resta in cartella come storia. ⚠️ **MARCATURA 19/10/2026 (A414) — PER IL PLAYER DEL SOLO FA FEDE LA REV22.** Dall'11/10 il foglio del player del Solo è `DESIGN/QLive_Nav/2026-10-11_QLive-Player_G1-SOLO-REV22_390x844_1.html`, ratificato da Mauro (LIBRO v91, riga `2026-10-11` «RATIFICA DELLA SOLO REV22»); prima, dal 10/10, la REV20 (`DESIGN/QLive_Nav/2026-10-10_QLive-Player_G1-SOLO-REV20_390x844_1.html`). La REV21 non è ratificata e non è nel deposito (messaggio di `490a3632` [R]). Il capitolo resta la descrizione del player di prima del Giro 1 e di Direttore e Follower finché non si rifanno.
### Grid verticale fissa

```
8%  header
10% slot metronomo
8%  bar counter
4%  micro bar
35% giant text (teleprompter)
2%  macro bar
10% NEXT zone (ex POI)
2%  handle strip
21% transport
```

Total: 100%.

### Header

```
[ ← BACK ]  [ LED·LED·LED  {song.name}  ·  {bpm}[🔒]  ·  {time sig} ]  [ SVG MUTE ]
```

**V23 — pattern font responsive**: tutti i font in formato `pt_originale * scaleFactor` dove `scaleFactor` è propagato come parametro da `LiveView` (calcolato come `geo.size.width / 390`).

- `song.name` — JetBrains Mono 700, **28pt * scaleFactor**
- BPM — JetBrains Mono 400, **17pt * scaleFactor**. Lucchetto SVG se `backtrackFilename != nil` (opacity 0.45)
- Time sig — JetBrains Mono 400, **15pt * scaleFactor**
- Mute button top-right: SVG speaker. Attivo = onde sonore bianco 85%. Muto = barra diagonale ambra `#f5b820`. Glyph `13pt * scaleFactor`.
- Chevron back: glyph `12pt * scaleFactor`
- 3 LED 5px (pt assoluti, sotto soglia 20pt), invisibili se non attivi
- Separatori `·`: `13pt * scaleFactor`
- Lock icon: `9pt * scaleFactor`
- Stato STOPPED: aggiunge separatore `·` + label "STOP" JBMono 600, **10pt * scaleFactor** caps, opacity 0.35

**Nota V23:** le dimensioni in pt riportate sono valori baseline iPhone 13 portrait (390pt larghezza, misurata empiricamente). Su iPad le stesse pt × scaleFactor producono dimensioni proporzionalmente maggiori (≈ 1.97× su iPad pre-2018, ≈ 2.63× su iPad Pro 12.9"). Calibrazione finale validata empiricamente su iPad portrait 18/05/2026.

### Slot metronomo

N slot = beatsPerBar. Flash singolo frame ~16ms, no decay, no easing.
- **Accento: `#28cd41` (V21)**
- Beat: `rgba(255,255,255,0.85)`
- Subdivisione: `rgba(255,255,255,0.20)`
- Off: `rgba(255,255,255,0.08)`

SubdivisionMultiplier = audio-only, zero impatto visivo.

### Bar counter

"Battuta X di Y". Display "— / —" se total ≤ 0.
- Count-in / Standby → "— / —"
- Loop ∞ → "Battuta X di ∞"
- Font: JetBrains Mono 500, **16pt * scaleFactor**

### Micro bar

Segmentata N segmenti = N battute della sezione corrente. (Niente font, solo Rectangle shapes — non interessato dal refactor V23.)

### Giant text (teleprompter)

`Section.name`. Se vuoto → BPM sezione come fallback. Mai coesistenti.

Font: Inter-Black, logica adattiva per lunghezza testo (in `TeleprompterCapsuleView.swift`):
- **`(56 * scaleFactor)` se `count ≤ 10`** caratteri
- **`(44 * scaleFactor)` altrimenti**

Count-in numero: JetBrains Mono 700, **80pt * scaleFactor**
BPM fallback (no section name): JetBrains Mono 700, **48pt * scaleFactor**
Label "BPM" fallback: JetBrains Mono 400, **11pt * scaleFactor**

### Macro bar (2%)

Segmentata N segmenti = N sezioni canzone. (Niente font.)

### Zona NEXT (10%)

Label statica `NEXT:` (JBMono semibold, **10pt * scaleFactor**, tracking 2, `rgba(255,255,255,0.25)`)
seguita da nome dinamico (Inter ExtraBold, **34pt * scaleFactor**, `rgba(255,255,255,0.45)`).

- Sezione successiva stessa canzone → `NEXT: {nextSection.name}`
- Ultima sezione + canzone successiva → `FINE · NEXT SONG: {nextSong.name}` (JBMono semibold, **10pt * scaleFactor**)
- Ultima sezione ultima canzone → zona vuota

### Handle strip (2%)

- Posizione: tra zona NEXT e Transport
- Contenuto: barretta 32×3pt, `rgba(255,255,255,0.20)`, corner radius 1.5 (pt assoluti, sotto soglia 20pt)
- Funzione: affordance visiva per gesture mixer

### Transport

Tasti: Play/Stop · Loop · KILL BASE · EMERG. Dettagli identici a V19.

Font interni gestiti da `RubberBtnView`: label **8pt * scaleFactor**, glyph **18pt * scaleFactor** se `glyph.count ≤ 3` altrimenti **13pt * scaleFactor**.

📌 **MARCATURA 16/09/2026 (A360/A362) — DUE FASCE, UNA REGOLA. Le due righe qui sopra restano come furono scritte: si marca.** A chi comanda il trasporto (Direttore, Solo) i tasti reali sono **sei** — sezione indietro, play/stop, sezione avanti, loop, KILL BASE, emerg (`TransportView`, `commandStrip`), invariati. Al **Follower** la fascia della lastra ④ del foglio CD 11/09 `IL-FOLLOWER-NON-TOCCA-IL-TRASPORTO`: la riga-regola «TRANSPORT · DIRECTOR ONLY» (STAGE-CAPS, a capo come nella lastra, a sinistra su due celle) e il solo EMERG, nella sua cella di oggi (`TransportView`, `followerStrip`); muto (testata) e maniglia del mixer restano; la fascia conserva la sua altezza (la decide `LiveView`). Ratifica: LIBRO `2026-09-11` «CRITERIO GENERALE DEL PERIMETRO DEL FOLLOWER» (tolti PLAY, STOP, tocco sul velo, KILL BASE; restano muto, mixer, EMERG). Chi è Follower lo dice `FollowerDecision` («Invarianti tecnici Layer 3», riga «Chi comanda il trasporto», marcatura V52); `audioEngine` resta `let` (riga «`let` vs `@ObservedObject` su View figli»): la forma della fascia si legge nel `body`, e a player aperto il ruolo non cambia.

### Overlay mixer

Trigger apertura: swipe DOWN da zona estesa (Teleprompter+MacroBar+NEXT+HandleStrip = 49% schermo).
- DragGesture(minimumDistance: 10), threshold > 15
- Apparizione **istantanea** (zero animazione)

Trigger chiusura: tap.
- Tap sul pannello mixer → chiude
- Tap su `Color.clear` 49% sopra il pannello → chiude
- Sliders consumano gesture propri
- Chiusura **istantanea**

Aspetto:
- Pannello altezza 21% schermo
- Background `#16161a` (Surface token)
- 4 slider verticali: CLICK / BACKT / CH3 / CH4
- CH3/CH4 grayed out in modalità Base hardware
- Label canale (CLICK/BACKT/CH3/CH4): JBMono medium, **9pt * scaleFactor** ⚠️ **MARCATURA 19/10/2026 (A414) — LE RIGHE DI QUESTO PARAGRAFO DESCRIVONO IL PANNELLO DI PRIMA.** Costruito in A397 e A398 (punto 111 della REV18; decisione 9 del capitolo «PLAYER DEL SOLO, GIRO 1»), collaudato: nel Solo il pannello si apre e si chiude solo col tasto, nessuna chiusura a tocco, e sta alla misura del foglio, da 462 a 622 (`ios_app/QBeats/Models/SoloPlayerGeometry.swift:128 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/UI/Live/LiveView.swift:609 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); per Direttore e Follower l'altezza è il 21 % dell'area utile, non dello schermo (`ios_app/QBeats/UI/Live/LiveView.swift:628 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); per tutti si chiude da sé sui veli e alla fine scaletta (`ios_app/QBeats/UI/Live/LiveView.swift:1306 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`) e non si apre in quegli stati, per costruzione (`ios_app/QBeats/Models/MixerOpenDecision.swift:18 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); il registro scrive la causa vera (`ios_app/QBeats/Models/MixerOpenDecision.swift:29 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); `closesOnTap` è diventato `onPanelTap`. Referto A397, §12 (D1, D2); referto A398, §3.9 e §11 [R].

### Overlay Standby (tra canzoni)

`StandbyOverlayView` mostra il nome canzone successiva al centro schermo.
- Font: Inter-Black, **52pt * scaleFactor**
- Pulse animation: `easeInOut(duration: 2.2).repeatForever(autoreverses: true)` su `opacity` (0.45 ↔ 1.0)
- `GeometryReader` interno preservato — serve per layout verticale (`Spacer 0.27 × height`), NON per scaling font (quello arriva da parent via parametro `scaleFactor`)

⚠️ **MARCATURA 15/09/2026 (mandato A355) — LE QUATTRO RIGHE QUI SOPRA DESCRIVONO IL VELO DI PRIMA. Non si riscrivono: si marca qui com'è ADESSO, con le fonti.** Sedi: `StandbyOverlayView` (a schermo), `LiveView` (decisione e tocco), `LiveHeaderView` (testata), tipo puro `StandbyOverlayDecision` in `ios_app/QBeats/Models/` (testato nel banco `QBeatsTests`), token `QLiveStage` accanto a `QLiveTheme` in `QLiveKit.swift`.

- **Tre righe, in tutti i casi, e nessuna riga di count-in** (invariante «Il velo NON porta righe di count-in finché il count-in non suona», V48). **Riga A, relazione:** «Resume from ⟨sezione⟩» se c'è un punto di ripresa (indice di sezione > 0) **e** il nome della sezione, tolti gli spazi, non è vuoto; altrimenti «Next:» — garanzia contro la bugia (foglio CD 11/09 `IL-FOLLOWER-NON-TOCCA-IL-TRASPORTO`, lastra ①). **Riga B:** il nome della canzone. **Riga C, gesto:** «Tap anywhere» a chi comanda il trasporto, «The director starts» al Follower (lastra ⑥). **La riga A va a capo fino a due righe, centrata, a capo sulle parole; ellissi solo oltre la seconda** — il nome della sezione è identificazione come quello della canzone (LA-TABELLA-FINALE §③: una riga in più è meglio di un nome tagliato). **La riga C resta su una riga:** le sue due stringhe sono fisse. Fonti: LIBRO riga `2026-08-30` «⑤ IL VELO DEL PLAYER DEVE DIRE DOVE RIPARTE», LIBRO riga `2026-09-09/11` «IL TRASPORTO È DEL DIRETTORE», LIBRO riga `2026-09-11` «CRITERIO GENERALE DEL PERIMETRO DEL FOLLOWER» (il tocco sul velo è tolto al Follower).
- **Un solo dato per il testo e per il tocco.** Le tre righe e il ramo della ripartenza escono dallo stesso tipo puro: indice e nome della sezione corrente dal runner (lo stesso oggetto che `startCurrentSection` fa suonare), nome della canzone dal caso `.standby(nextSongName:)` — che **non si rinomina**: «la canzone che parte al prossimo tocco» è vero in tutti i casi — e ruolo calcolato dal chiamante con la regola incisa `audioEngine.currentLinkMode == .collaborativa` (riga «Chi comanda il trasporto», V48), **senza `linkEnabled`**, che l'app spegne da sola in background a click fermo. Banco: sezione 0 · > 0 con nome · nome vuoto e di soli spazi · Follower con e senza ripresa · gigante a 12/13/25/26 caratteri.
- **Token della scala di palco, in un posto solo** (`QLiveStage`): righe A e C **STAGE-CAPS** (21, JetBrains Mono 600, spaziatura 1,5, maiuscole, bianco 0,60); riga B **STAGE-HERO** (68, Inter 900, spaziatura −1,6, bianco pieno) con **STAGE-NEXT** (44) come pavimento del gigante — fino a 12 caratteri una riga che scende fino a 44, da 13 a 25 due righe a 44, oltre 25 ellissi; distanze A→B 14 e B→C 34 (11 e 26 della lastra ① × k = 1,308); margine orizzontale 26 (LA-TABELLA-FINALE §③, larghezza utile 338). Fra apparecchi `token × max(1, scaleFactor)` sui corpi; distanze e margine in punti, come il resto della Vista LIVE — legge provvisoria, l'iPad si fa a parte (LIBRO `2026-09-11` «L'iPAD SI FA A PARTE, DOPO L'iPHONE»). ⚠️ La riga «Font: Inter-Black, 52pt * scaleFactor» qui sopra è **superata**: 52 non è nella scala. ⚠️ L'interlinea 1,04 del foglio (`.vnm`) non e' costruita: a schermo vale quella predefinita del carattere. Si guarda al collaudo. ⚠️ **MARCATURA 19/10/2026 (A414) — LE DISTANZE DEL VELO DI DIRETTORE E FOLLOWER.** Da A398 (`a2925505`) fra il nome e la riga del gesto c'è la riga di tempo e metrica: «B→C 34» è diventato B→tempo 14 e tempo→C 40, e il token `QLiveStage.Veil.gapNameToGesture` (34) resta senza lettori, dichiarato (referto A398, §10, voce 7, e §11 [R]). L'interlinea del Solo la costruisce il pezzo del testo; nel velo di Direttore e Follower resta non costruita.
- **Il nome si scrive come è scritto:** cade il maiuscolo forzato, che il foglio (`.vnm`) non ha. La pulsazione di 2,2 s resta (riga «Pulse animation» qui sopra: vale). Il `GeometryReader` e lo spazio in alto 0,27 restano (riga «GeometryReader interno preservato»: vale): il velo parte sotto la testata, ma lo spazio in alto è 0,27 dell'altezza intera (velo + testata) meno la testata — la posizione verticale è quella di prima. ⚠️ **Precisazione 05/10/2026 (A395):** «2,2 s» è la mezza corsa: il periodo è il token `QLiveStage.Veil.pulsePeriod` (`ios_app/QBeats/UI/QLive/QLiveKit.swift:115 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`), usato con `autoreverses: true` (`ios_app/QBeats/UI/Live/StandbyOverlayView.swift:149 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`): il ciclo intero è 4,4 s. Nel foglio di CD 2,2 s è il ciclo intero (referto B2d, §9.6 [R]; referto A393, §4.2 [R]). Per i veli del Solo vale il foglio della Solo REV18, ratificata il 05/10 (marcature A390 e A396 in testa al capitolo «Vista LIVE — Spec complete»), da costruire nel Giro 1 (M3). Voce ferma del giro dei canonici (congedo del referee del 02/10, §3.1 D).
- **Il velo è corto** (decisione 13, capitolo «MODELLO DI SESSIONE Q-LIVE» §1): si ferma sotto la testata; freccia e muto restano pieni e toccabili; il centro della testata e i LED scendono al 10% col resto. Chi comanda il trasporto: il tocco vale sotto la testata, e il ramo lo decide il punto di ripresa, senza seconda condizione. **Follower: il tocco sul velo non fa partire niente** (LIBRO `2026-09-11` «CRITERIO GENERALE DEL PERIMETRO DEL FOLLOWER»); il velo continua a coprire i tasti al 10% sotto di sé; la sua uscita è la freccia (LIBRO `2026-09-09/11` «PERIMETRO DEL FOLLOWER A SHOW ATTIVO»). `leavePlayer()` non è toccato.
- Strumentazione passiva `[Q-BEATS][A355]`: una riga a ogni comparsa del velo (ruolo, caso, indice di sezione, nome vuoto sì/no), una a ogni tocco (ruolo e ramo preso; sul Follower «nessuna azione»).

**Decisioni del referee in questo mandato, ognuna col motivo:**
- **(a) Il velo del Follower nomina la sezione da cui riparte il SUO apparecchio**, letta dallo stesso dato della sua ripartenza (`QLiveSession.orchestrateDirectorPlay`, ramo standby: `runner.currentSectionIdx` → `startCurrentSection`). Se al collaudo non coincide con quella del Direttore, è un difetto di sincronia da riparare alla radice, non un motivo per togliere il nome. Chiude il punto aperto Ⓞ del foglio CD 11/09 («Il velo del Follower può nominare la sezione?»). ⚠️ **MARCATURA 05/10/2026 (A395) — SUPERATA PER IL FOLLOWER.** Sul Follower il velo non scrive mai «Resume from»: la sua riga A è sempre «Next:» (`ios_app/QBeats/Models/StandbyOverlayDecision.swift:86 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`), dalla B2b (`aebc928`; 2D-D6, foglio 2D-QUATER). Il Follower entra solo a inizio canzone (2D). Per chi comanda il trasporto la decisione resta. Voce ferma del giro dei canonici (congedo del referee del 01/10, §7.3).
- **(b) Il velo corto si costruisce ora:** tolto il tocco al Follower, la freccia è la sua unica mossa (LIBRO `2026-09-09/11` «PERIMETRO DEL FOLLOWER A SHOW ATTIVO»).
- **(c) Il nome sul velo si scrive come è scritto**, senza maiuscolo forzato.
- **(d) iPad:** la legge provvisoria del resto della Vista LIVE, `token × max(1, scaleFactor)`, finché l'iPad non si fa a parte (LIBRO `2026-09-11` «L'iPAD SI FA A PARTE, DOPO L'iPHONE»). ⚠️ **MARCATURA 19/10/2026 (A414) — D4: PER IL PLAYER DEL SOLO LA CORNICE.** Nel player del Solo vale la cornice 390 × 766 col fattore unico, il minore fra larghezza utile/390 e altezza utile/766, e le posizioni in punti per il fattore (`ios_app/QBeats/Models/SoloPlayerGeometry.swift:9-10 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); la legge provvisoria qui sopra resta per il resto della Vista LIVE e per Direttore e Follower. Riga di stato e pannello del Solo sono larghi quanto la cornice: confermato dal referee, provvisorio come D4 (decisione d al cancello di A397; referto A397, §12 [R]).

⚠️ **CONSEGUENZA CHE CAMBIA UNA PREMESSA — rivalutazione a Mauro; BUGS non si tocca in questo mandato.** Da questo commit un apparecchio col ruolo Follower **non parte dal velo neanche a Link spento** (il ruolo è `currentLinkMode`, non `linkEnabled`), e in attesa il PLAY del transport è disabilitato (`TransportView`, `disabled: isStandby`). La gravità di `TD-mode-picker-senza-solo` (🟠 OPEN MEDIA / NON BLOCCANTE PALCO, ratificata Mauro 22/08/2026) poggiava su «si può sempre suonare da soli spegnendo Link»: **in Q-Live non vale più** — chi ha scelto Follower una volta, e dal selettore non torna a Solo, non parte da solo nemmeno col Link spento.

📌 **MARCATURA 16/09/2026 (A360/A362) — IL RUOLO DEL VELO E LO SLOT E. Il blocco A355 qui sopra resta come fu scritto: si marca.** «Ruolo calcolato dal chiamante con la regola incisa `audioEngine.currentLinkMode == .collaborativa` … senza `linkEnabled`» è **superato nel meccanismo e rispettato nel motivo**: il ruolo viene da `FollowerDecision` (`Models/`) — ruolo **E** Link acceso dall'utente (`ABLLinkIsEnabled`, mirror `AudioEngine.linkUserEnabled`, scritto solo dal callback di `link_engine_set_is_enabled_callback`, cioè dal pannello Link) — e l'interruttore dell'app, quello che `QBeatsApp` muove in background a click fermo, entra nella regola per essere ignorato: al rientro un Follower legge ancora «The director starts». `LiveView` costruisce `StandbyOverlayDecision` da `audioEngine.followerDecision` (testo, tocco e slot E da un solo dato). **Slot E** (lastra ⑧ del foglio CD 11/09, `.vlink`): Follower senza nessun apparecchio collegato (`linkIsConnected` falso) → sotto la riga C due righe, «No device connected» in STAGE-CAPS ambra `#f5b820` (valore già in uso: muto, lampo di KILL BASE) e «nothing will start from here» in **STAGE-SECONDARY**, entrato in `QLiveStage` con i valori della tabella P = 17 (17 · JetBrains Mono 500 · spaziatura 0,3 · bianco 0,60, minuscola com'è scritta); C→E 26 × k = 34, fra le due righe 5 × k = 7; nessun tocco, nessuna scorciatoia, nessun invito a spegnere Link. Dato: `StandbyOverlayDecision.showsNoDeviceLines` (= Follower E nessuno collegato: a chi comanda lo slot non compare mai, la garanzia sta nel dato). ⚠️ Eredita `TD-link-indicator-stale`: spia dei collegati indietro ⇒ «No device connected» col collegamento in piedi. ⚠️ **MARCATURA 05/10/2026 (A395) — LO SLOT E DI A360 È SUPERATO DAL 2D.** Le due righe «No device connected» e «nothing will start from here» sono uscite con la B2b (`aebc928`), e i loro token `gapStatusLines` e `statusAmber` con la B2b-BIS: a `bd58f621bf60a0c19205b9019141e6290fa2a7c2` vivono solo nel commento che lo dice (`ios_app/QBeats/UI/QLive/QLiveKit.swift:108 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Sul Follower lo slot E è la riga del segnale del Direttore, cinque facce in ordine di precedenza (`FollowerVeilDecision.SlotE`: Start Stop Sync spento, ricerca, nessun segnale, segnale con la band che suona, segnale), e il velo FUORI ha le facce Join, Out e Ready (`FollowerOutView`). Norma: il foglio 2D-QUATER (LIBRO, riga `2026-09-26` «RATIFICA DEL FOGLIO CD A386 · 2D-QUATER») e, per il giro del Follower, la SYNC REV8 (LIBRO, riga `2026-10-04`). Il motore: capitolo «IL 2D NEL MOTORE DOPO LA B2d», in coda. Voci ferme del giro dei canonici (congedi del referee del 25/09, §3.4; del 26/09, §3.5; del 01/10, §7.3).

📌 **MARCATURA 16/09/2026 (A360/A362) — LA PREMESSA TORNA VERA.** Con `FollowerDecision` un ruolo Follower con Link spento dal pannello è Solo in tutto: fascia intera, «Tap anywhere», il tocco fa partire, bivio e RESUME disponibili, il motore parte come Solo (a Link spento `link_engine_probe_session` rende tutto a zero e `start()` prende il ramo standalone). «Si può sempre suonare da soli spegnendo Link» vale di nuovo in Q-Live; la gravità di `TD-mode-picker-senza-solo` si rivaluta in BUGS nel giro del collaudo. ⚠️ L'interruttore Link di `DebugView` non è quello dell'utente (muove `link_engine_set_enabled`, non `ABLLinkIsEnabled`): un Follower acceso da lì si comporta da Solo pur attivo su Link — l'IPA di palco è compilato Debug. ⚠️ **MARCATURA 19/10/2026 (A414) — I VELI DEL SOLO E LE PARTI COMUNI, DA A398.** I veli del Solo: V1 e V2, lo schermo H senza la fila (`SoloScreenDecision`, `ios_app/QBeats/UI/Live/Solo/SoloVeilView.swift:12 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/UI/Live/Solo/SoloResumeView.swift:15 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), col pezzo del testo e il respiro a ciclo intero di 2,2 s, fermo con Riduci movimento (`ios_app/QBeats/UI/Live/Solo/FittedTextView.swift:80 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). Per Direttore e Follower: «Tap to start» con la mano, tempo e metrica 14 sotto il nome, la riga del gesto 40 sotto. Referto A398, §3.5 e §11 [R]; collaudo di M3 del 07-08/10 (referto A399, §2 [R]).

### Overlay Stop (pausedAwaitingChoice)

`OverlayStopView` mostra 2 bottoni "Riprendi da X" / "Dall'inizio · Y".
- Background semi-trasparente `Color.black.opacity(0.65)` (intenzionale — overlay stop intermedio)
- Bottoni con `OverlayStopButtonStyle`: JBMono bold, **15pt * scaleFactor**

📌 **MARCATURA 14/09/2026 (mandato A348) — COS'È DAVVERO `OverlayStopView`, misurato a `84e21ee1`.** **NON è il pannello dell'autostop di fine sezione** (affermazione del referee in chat, smentita dalla misura e incisa qui come misura): è il **pannello superato della decisione 7** (capitolo «MODELLO DI SESSIONE Q-LIVE», §3 «LE TRE SORTI DELLA DECISIONE 7», A260). Catena unica: `AudioEngine.handleStop()` (`AudioEngine.swift:1279`) → `.pausedAwaitingChoice` (`:1288`, unico scrittore) → `LiveView.swift:536-537` → `session.playbackState = .overlayStop` → `OverlayStopView` (`LiveView.swift:220-221`). Chi chiama `handleStop()`: **solo** il pedale MIDI «stop» (`executeMIDIAction`, `AudioEngine.swift:1667`) e `DebugView.swift:187`. Il pulsante STOP del transport non ci arriva. Il suo bottone «Riprendi da X» chiama `resumeFromCurrentSection()` (`OverlayStopView.swift:17`), la strada vietata — vedi «Invarianti tecnici Layer 3», riga «RESUME».

### Overlay Fine Setlist

`FineSetlistView` mostra "FINE SETLIST" + 2 bottoni "TORNA A SETLIST" / "RICOMINCIA".
- Background: `Color(hex: "#0e0e10")` — **V23: deve essere opacity 1.0** (TD #43 aperto in BOX3 V63, da fixare in Step 6: `.opacity(0.95)` è errore di copy-paste da `OverlayStopView`)
- Testo "FINE SETLIST": JBMono bold, **28pt * scaleFactor**, tracking 2
- Bottoni con `OverlayStopButtonStyle` (riusato da OverlayStopView): JBMono bold, **15pt * scaleFactor** ⚠️ **MARCATURA 19/10/2026 (A414) — LA FINE SCALETTA È LA V4, PER TUTTI.** `FineSetlistView` è uscita (A398); al suo posto `EndShowView` (`ios_app/QBeats/UI/Live/EndShowView.swift:22 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`): END SHOW a 360 e «Back to Shows» in fondo; dal punto 117 della Solo REV20 (A401, `3ac44203`) il nome dello show in testata per i tre ruoli, la riga di stato solo nel Solo (`ios_app/QBeats/Models/SoloScreenDecision.swift:174-181 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). Lo stile dei bottoni di prima resta dichiarato e senza uso (BUGS, `TD-valori-morti-del-player-del-solo`). Referto A398, §11 [R]; decisione 5 del capitolo «PLAYER DEL SOLO, GIRO 1».

### Stati Vista LIVE

(invariati da V19)

📌 **MARCATURA 14/09/2026 (mandato A348) — GLI STATI DEL PLAYER SONO NOVE.** `.starting` — avvio comandato, motore non ancora in moto (G1, A345, commit `84e21ee1`) — si aggiunge agli otto di V19: `Models/LivePlaybackState.swift:4-49` conta **nove** `case`. Definizione e transizioni: LIBRO v82, Sez.1 «Stati LiveSession». ⚠️ Il mandato A348 (3.2) chiedeva di aggiornare «ovunque BOX5 dica otto»: **misurato, questo documento non lo dice da nessuna parte**; l'enumerazione vive nel LIBRO ed è lì che la riga è stata aggiunta. RESUME dopo `.starting`: `runner.startCurrentSection`, mai `resumeFromCurrentSection()` — «Invarianti tecnici Layer 3».

📌 **MARCATURA 16/09/2026 (A360/A362) — GLI STATI TORNANO OTTO.** `.waitingForDirector` è uscito da `Models/LivePlaybackState.swift` insieme a `WaitingForDirectorView`, START LOCAL e CANCEL (LIBRO `2026-09-10` «NIENTE START LOCAL»; ticket `TD-waiting-for-director-start-local-da-togliere`, tolta e non lasciata irraggiungibile): il Follower non ha PLAY, nessuno scrive più quell'attesa; il Follower a collegamento caduto aspetta sul velo, informato («The director starts» + slot E), o chiude con END SHOW dal dettaglio. Restano otto `case`, `.starting` compreso; la lista di permessi di `SetlistRunner.primeDisplay` non cambia. L'enumerazione del LIBRO (Sez.1 «Stati LiveSession») si aggiorna nel giro del collaudo. ⚠️ **MARCATURA 05/10/2026 (A395) — L'ATTESA DEL FOLLOWER SUL VELO È SUPERATA DAL 2D.** «Il Follower a collegamento caduto aspetta sul velo, informato («The director starts» + slot E)» non vale più: dal 2D il Follower che non sente il Direttore va FUORI, faccia Out del velo FUORI (`FollowerOutView`, regola `FollowerVeilDecision`; collaudo del 02/10, test H2: faccia Out a 3242 ms [R]), e rientra col tocco. I suoi stati sono quelli della macchina del 2D, che non sono casi di `LivePlaybackState` (LIBRO, sottosezione «Stati del Follower (2D)»). Vedi la marcatura A395 sullo slot E in «Overlay Standby» e il capitolo «IL 2D NEL MOTORE DOPO LA B2d», in coda. Voce ferma del giro dei canonici (congedo del referee del 25/09, §3.4).

### Comportamenti ratificati Vista LIVE — V21

(invariati da V21)

### Invarianti Vista LIVE

(invariati da V19)

---

## Vista LISTA — Spec complete

(invariati da V19)

---

## Modalità Vista — UX-9, UX-10, UX-11

(invariati da V19; UX-11 ratificata 09/05: long press confermato come gesture BPM Vista LIVE.)

---

## Q-Live › Shows — Spec complete

Capitolo NUOVO in V28. Descrive il comportamento dello schermo **Q-Live › Shows**: che cosa fa, che cosa promette all'utente, e che cosa a HEAD non esiste ancora. Non contiene calendario — vedi il terzo bullet del Delta V28.

**Gerarchia delle fonti:** in caso di divergenza fra un deliverable CD e una riga di `LIBRO_MASTRO_QBEATS.md`, **vince LIBRO**. Le righe LIBRO citate qui sono lette dal blob a `8926c2af482dce5f4fa0e0dd36d2ba36eb90c199` (v42), non dal file di lavoro.

**Fonti del capitolo** — verificate il 28/07 a impronta **e a contenuto** (l'impronta di un file non prova che dentro ci sia ciò che si crede):

| Fonte | Impronta e misura | Copre |
|---|---|---|
| `DA_CD_PER_CC\27_07_2026\27_07_2026_g3\2026-07-27_QL-SHOWS-01-10__RIEMISSIONE.html` | sha256 `83c5c51d…8fabdf6c` · 27803 byte(disco) · 250 righe(terminatori) | le dieci righe del contratto, versione corrente |
| `DA_CD_PER_CC\26_07_2026\2026-07-26_QLive-Shows-Keyboard-Dismiss__Q20-RIEMISSIONE.html` | sha256 `5dcfbbfb…5ab9d408` · 37430 byte(disco) · 308 righe(terminatori) | congedo tastiera |
| `DA_CD_PER_CC\24_07_2026\2026-07-24_QLive-Shows-Card-Azione-Overflow-FREEZE.html` | sha256 `a97a4f54…0ee62764` · 45161 byte(disco) · 337 righe(terminatori) | forma della riga, menu, conferma |
| `LIBRO_MASTRO_QBEATS.md` righe 299 · 301 · 302 · 303 · 304 · 306 · 307 · 308 · 311 · 312 · 313 · 314 @ `8926c2af482dce5f4fa0e0dd36d2ba36eb90c199` | — | le ratifiche |

⚠️ **Trappola di nome sulla prima fonte:** esistono **tre** file omonimi `2026-07-27_QL-SHOWS-01-10__RIEMISSIONE.html`. Quello in `…\27_07_2026\UPDATE2\` è byte-identico a quello buono; quello in `…\27_07_2026\UPDATE\` **no** (sha256 `bd23b010…55416bc0`, 26268 byte(disco), 244 righe(terminatori)). Vale **solo** la copia in `27_07_2026_g3\`.

### Contratto QL-SHOWS — le dieci righe

**QL-SHOWS-01 · Persistenza.** «Remove from Q-Live» è PERMANENTE: sopravvive al riavvio dell'app. Persistenza LOCALE sul device (forma tecnica del campo = scelta CC). Default di ogni show, nuovo o esistente: VISIBILE in Q-Live. Campo assente nel JSON ⇒ visibile (retrocompat modello dati).
⚠️ Nessuna promessa cross-device: a HEAD non esiste sync (entitlement iCloud rimossi, zero CloudKit). Il cross-device è **gated sul ticket Opzione B**, non è una riga da incidere oggi.

**QL-SHOWS-02 · Reversibilità.** Reversibile SOLO da Q-Stage: toggle «Show in Q-Live» nell'editor dello show, chip «Not in Q-Live» sulla riga Q-Stage. Nessun ripristino dentro Q-Live. Lo stato è proprietà dello SHOW (non della lista Q-Live): vive nel dato dello show, non in una preferenza di vista.

**QL-SHOWS-03 · Ricerca.** Uno show tolto esce anche dai risultati di RICERCA in Q-Live. Q-Stage li mostra tutti. Nessuna resurrezione automatica: modifica/rinomina non lo rimettono in lista.

**QL-SHOWS-04 · Inerzia di palco.** «Remove from Q-Live» è INERTE con sessione armata o in play (voce disabilitata): è un gesto di preparazione, non di palco. Resta VISIBILE e disabilitato, **non nascosto** — una voce che scompare non insegna nulla, una voce spenta dice «non ora». [postilla 3, LIBRO r.303]
⚠️ Contratto, non descrizione dello stato corrente: a HEAD **non esiste uno stato di sessione armata** — l'unica occorrenza di `armed` è `backtrackArmed` (`ios_app/QBeats/Audio/AudioEngine.swift:370` come citato in LIBRO r.303), flag interno al buffer del backtrack, senza rapporto con l'armamento di uno show. Lo stato nasce insieme all'arma + standby.

**QL-SHOWS-05 · Terzo stato vuoto.** Lista Q-Live vuota ma Q-Stage pieno ⇒ «No shows in Q-Live · N shows are in Q-Stage». Vietato «No shows yet» in questo caso.

**QL-SHOWS-06 · Blocco unico.** Pillola ▶ · «···» a UNA sola voce («Remove from Q-Live») · swipe trailing rosso sulla riga · popup di conferma · campo di persistenza: **cinque pezzi, un blocco solo**. Non si separano, e Remove non si stacca dalla pillola. Motivo aritmetico (LIBRO r.302): tolto Remove, nel «···» resterebbe la sola voce «View songs», che duplica il tap sulla riga — un menu che duplica il gesto sottostante è decorazione, vietata da §6. Lo sheet a 3 voci (View songs · Start options… · Remove) **non appartiene a questo blocco**; il tetto «max 3 voci» del freeze 24/07 (nota ④) resta — una voce sta **sotto** il tetto, non lo viola. [postilla 2 — OK Mauro]
⚠️ **Trasformazione dichiarata:** la fonte formula questa riga come clausola d'ordine (che cosa si costruisce prima, che cosa dopo). Qui se ne incide la sola **composizione del blocco**; la sequenza è calendario e vive nella SCALETTA.

**QL-SHOWS-07 · Confine dello show.** L'ingresso in uno show è SEMPRE arma + standby, qualunque sia il flag standby della prima canzone. Il flag per-canzone (LIBRO 26/06) governa solo le transizioni canzone→canzone. «Standby off» = «non fermarti fra le canzoni», mai «parti senza di me». Il count-in configurato si suona comunque, al tap. Corollario: il flag della canzone in prima posizione è inerte finché è prima.

**QL-SHOWS-08 · Dettaglio e pillola.** Il DETTAGLIO show SARÀ la sede della scelta modalità (Q-Live / LIST / per song) e conserverà il proprio Start: **a HEAD non esiste**. Pillola ▶ della lista = stessa azione, modalità di default, nessuna domanda. Stato prodotto IDENTICO. Un solo componente per la scelta modalità, con due ingressi: dettaglio + «Start options…».
⚠️ Il futuro è normativo: al presente indicativo la riga si leggerebbe come stato del prodotto, e chi implementa cercherebbe una schermata che non c'è.

**QL-SHOWS-09 · Copy del popup Remove.** Ratificata 26/07, bottone confermato 27/07. Verbatim da `LIBRO_MASTRO_QBEATS.md:301 @ 8926c2af482dce5f4fa0e0dd36d2ba36eb90c199`:

> Titolo `Remove "{show}" from Q-Live?` · messaggio `It leaves this list only — you'll find it again in Q-Stage.` (em-dash) · bottoni `Cancel` / `Remove` (destructive).

«Remove» compare **2 volte** in tutto il flusso: voce d'ingresso + bottone di conferma. **MAI nel messaggio** (là si dice «leaves»). Ripristino = toggle «Show in Q-Live» nell'editor show (Q-Stage), **non** nel popup. Questa copy SUPERSEDE la postilla 1 (coda «turn it back on from there»), **non la attua**: la via di ritorno si scopre dal chip «Not in Q-Live» (QL-SHOWS-02).
🔴 **VINCOLO DURO DI SPEDIZIONE (LIBRO r.301): Remove non si spedisce senza il chip «Not in Q-Live».** Tolto dal popup il nome del luogo di ripristino, la scopribilità poggia interamente sul chip: se il chip slitta o cade, il popup deve tornare a nominare il ripristino. È sicurezza d'uso, non layout.
⚠️ **Due chip diversi, da non confondere** (LIBRO r.313): «Read-only», testata della lista Q-Live — **RIMOSSO**; «Not in Q-Live», chip sulla riga in Q-Stage — **RESTA**, ed è il vincolo qui sopra. Toglierne uno non tocca l'altro.

**QL-SHOWS-10 · Congedo tastiera — contratto Q20** (serie Q17–Q22 · taratura 20/07/2026). **RATIFICATO**: 26/07 («ok va bene», LIBRO r.304) e riconfermato sul contenuto riletto per intero il 27/07 («SI VA BENE», LIBRO r.312). Dettaglio nel § «Congedo tastiera» qui sotto.
⚠️ I due deliverable CD che marcano Q20 «APERTA» — la riga QL-SHOWS-10 della riemissione 27/07 e la riemissione 26/07 — sono **superati su questo solo punto** (LIBRO r.312); **non si fa riemettere niente**. Cade con essi la clausola «NON incidere come chiusa finché Mauro non ratifica»: la ratifica c'è.
⚠️ Resta in piedi la distinzione: ratificare il contratto **sblocca** la costruzione, **non la sostituisce**. Finché il congedo non è nell'app e provato su device, in Q-Live › Shows la tastiera non ha via d'uscita che non sia lasciare la stanza — e lasciare la stanza, quando l'avvio setlist sarà cablato, spegnerà la sessione del metronomo.

### Forma della riga

Contratto vigente: freeze CD 24/07, ratificato Mauro — quattro decisioni chiuse, riprese in `LIBRO_MASTRO_QBEATS.md:299 @ 8926c2af482dce5f4fa0e0dd36d2ba36eb90c199`.

- **§1 — forma ③ riga compatta, UNA SOLA.** Nessuna soglia card/riga: una soglia («≤4 card / ≥5 riga») rimodellerebbe lo schermo alla quinta data, e sul palco la prevedibilità batte l'ottimizzazione. La forma ① card resta agli atti come **scartata**, non come stato da costruire. Densità misurata dalla fonte: card ~140pt contro riga ~76pt, cioè 5 show a schermo invece di 2 — e la lista cresce, che è il motivo per cui Remove esiste.
- **§2 — nessuna label a schermo** sulla pillola ▶: la riga è già il nome dello show. VoiceOver = «Start show · {nome}». Se un domani si tornasse alla card ①, la label è «Start».
- **§3 — Start = arma + standby** sulla prima canzone. Il click parte al **secondo** tap (schermo ovunque) o via MIDI: Start non fa danni, è il tap successivo che suona. È lo stesso standby già ratificato fra le canzoni — non un secondo modello di avvio. Un tap dalla lista che facesse partire subito il click manderebbe il click in PA col telefono ancora in mano.
- **§4 — «Remove from Q-Live», semantica (a):** toglie solo da questa lista, la setlist **resta in Q-Stage**, nessuna canzone toccata. La variante (b), cancellazione vera, è **scartata**: aprirebbe la politica UUID orfani, non fissata. **Un solo nome in tutto il contratto: mai «Remove setlist»** — se non cancella, non può chiamarsi così.

Altre proprietà della riga, dalla stessa fonte:

- **Tap sul corpo della riga: invariato** — apre il dettaglio (le canzoni). Si aggiunge una scorciatoia, non se ne sostituisce una: nessuna riabitudine da fare sotto pressione.
- **«···» con tap-area 44×44**, allineato al bordo: separa «vado» da «gestisco».
- **Pillole distanti ~32pt in verticale**, per non sfiorare quella sbagliata.
- **Pillola ▶ in stato «gated» finché l'avvio setlist non è cablato**: tratteggiata, icona spenta, **inerte**. Un'affordance primaria accesa si accende solo quando l'azione esiste; una pillola arancio che non fa nulla è vietata dal contratto vigente.
- ⚠️ **Due frammenti del freeze 24/07 sono superati, le quattro decisioni no** (LIBRO r.299): (i) la coda della decisione §4, «Popup: "leaves this list · stays in Q-Stage"», è superata dalla copy ratificata la sera del 26/07 — vale QL-SHOWS-09; (ii) la fascia-cancello «Riga, meta e "···" sono già vivi — il menu contiene solo letture e il Remove, che esistono», è superata dalla postilla 2 — vale QL-SHOWS-06.
- ⚠️ **Chip «Read-only» in testa alla lista: RIMOSSO** (LIBRO r.313). Dal giorno in cui Remove esiste, «sola lettura» non è più vero. I mockup CD che lo mostrano ancora sono superati **su questo solo punto** e non vanno riemessi ora: si correggono al primo tocco utile di ciascuno.

### Congedo tastiera

Contratto Q20, ratificato (vedi QL-SHOWS-10). Il campo ricerca è un filtro sulla lista show; oggi la tastiera non ha via d'uscita che non sia lasciare la stanza. Il congedo deve vivere **dentro** Shows.

1. **Gesto canonico — «Done» su toolbar accessoria pinnata** sopra la tastiera, **sempre visibile**, tap-area **≥44pt**, **arancio = accento Q-Live** (**non** ambra: in Q-Live l'ambra è ALERT). Azione **unica** della toolbar, a destra. Label EN «Done» (§6). Affordance esplicita: sul palco, sotto pressione, il congedo non si affida alla scoperta di un gesto.
2. **Gesti perdonanti — in aggiunta, non al posto:** tap fuori (lista o area vuota) e swipe giù interattivo sulla lista (`scrollDismissesKeyboard(.interactively)`). Costano ~0 e sono muscle-memory iOS, ma **non sono garantiti come scoperta**: il contratto è il «Done».
3. **Return = «Search» → conferma il filtro E congeda**, conservando la query. Via di comodo, non il canonico.
4. **Il congedo CONSERVA query, filtro, scroll e selezione.** Congedo ≠ cancella (se svuotasse, la lista tornerebbe piena proprio mentre stai per toccare lo show filtrato: ostile) e congedo ≠ tocca la lista (lo show «picked» resta picked). L'unico effetto è la tastiera che scende.
5. **A svuotare è solo la «×»** nel campo, visibile finché c'è query: azione esplicita e separata, riporta la lista completa.
6. **MetroFAB: occluso, non rimosso.** Sta a fondo schermo e la tastiera lo copre, come ogni contenuto in fondo. Non si sposta, non si nasconde con logica propria, non lascia buchi; al congedo ricompare nella sua posizione, **senza animazione dedicata**.
7. **iPad coperto in tutti gli stati.** Software (docked o floating): la toolbar «Done» cavalca la tastiera. Hardware attaccata: non c'è trappola, e la resign resta garantita da tap-fuori + Return + «×». In nessuno stato l'uscita richiede di lasciare la stanza.

⛔ **Vietato affidare il congedo all'uscita dalla stanza.**
⚠️ **Vincolo di deployment — due fatti distinti, di rango diverso.** **[V] Il minimo del progetto è iOS 16.0**, misurato a fonte: `ios_app/project.yml:14 @ 4b55686c04e3bd14ccf06c31b5e89e74a38341ab` rende `deploymentTarget: "16.0"` per il target `QBeats` (dichiarato a `:11`); il target `QBeatsTests` (`:129`) porta lo stesso valore a `:132`. ⚠️ **[R] La disponibilità di `scrollDismissesKeyboard(.interactively)` a partire da iOS 16.0 è DICHIARATA, non misurata:** la fonte non è acquisita e non è acquisibile da qui — vedi PENDENZE DEL CAPITOLO, punto 9. Finché quella misura manca, il «senza margine» è un allarme, non un fatto: **se** le due versioni coincidono, un abbassamento del minimo farebbe cadere questa specifica per prima. «Done» e «×» **non** dipendono da quella API — il congedo resta garantito comunque.

### Menu «···» e «Remove from Q-Live»

**Entrambe le vie sulla riga — opzione A-bis** (`LIBRO_MASTRO_QBEATS.md:308 @ 8926c2af482dce5f4fa0e0dd36d2ba36eb90c199`, con la rettifica di r.314 sulla clausola di deposito della fonte): la riga Q-Live porta il menu «···» con **una sola voce**, «Remove from Q-Live», **più** uno **swipe trailing rosso** sulla riga. «View songs» e «Start options…» non appartengono a questo schermo finché il dettaglio e il selettore di modalità non esistono.

- ⚠️ **Lo swipe è un'affordance NUOVA:** non è nel freeze 24/07. L'unico swipe ratificato in LIBRO è quello della Vista LIVE, **serie CD-5, ratificate `2026-05-21`**, citate per riga: `Q8=A` → `LIBRO_MASTRO_QBEATS.md:219 @ 8926c2af482dce5f4fa0e0dd36d2ba36eb90c199` · `Q9=A` → `:220` · `Q10=A` → `:221` · `R-CD5-06` → `:235` (stesso blob). Altra schermata, altro gesto. **Citare serie E riga è obbligatorio**: nel freeze Q7-Q16 dell'11/07 esistono di nuovo un `Q9` e un `Q10`, con contenuto tutt'altro — e la data da sola non discrimina, perché tutte e quattro le righe qui sopra portano la stessa.
- **Percorso al danno: due gesti intenzionali.** «···» → «Remove from Q-Live» → «Remove». Nessun tap accidentale al buio. Il Remove sta **isolato in fondo**, rosso, mai adiacente a Start.
- **Voce disabilitata con sessione armata o in play**, visibile e non nascosta: vedi QL-SHOWS-04.
- **Confine distruttivo Q-Live / Q-Stage — regola normativa** (LIBRO r.307): **Q-Live non contiene, e non conterrà, alcuna azione distruttiva sui dati dell'utente.** Quando la cancellazione definitiva di una setlist verrà costruita, potrà vivere **solo in Q-Stage**. «Remove from Q-Live» agisce esclusivamente sull'appartenenza dello show alla lista di palco e lascia la setlist **intatta e viva** in Q-Stage.
- **Prima scrittura sui dati utente** (LIBRO r.306): con Remove, Q-Live cessa di essere di sola lettura. La scrittura è **limitata allo stato di appartenenza dello show a Q-Live**; ogni altra scrittura resta vietata in §6.
- **Forma del popup: ② riquadro centrale, due bottoni impilati** (LIBRO r.311, scelta Mauro). Proprietà attribuite al file, non a Mauro: ordine **Remove in alto / Cancel in basso** · default **Cancel**, in basso e in grassetto · distruttivo in cima, isolato · **tap fuori NON chiude**. Nessuna collisione col congedo tastiera. ⚠️ La **fattibilità nativa** di questa forma è APERTA — vedi PENDENZE DEL CAPITOLO, punto 1.
- ⚠️ **Non è incisa** la clausola «pattern per ogni conferma futura» (LIBRO r.311): impegnerebbe ogni conferma distruttiva successiva a un contenitore custom prima di sapere se serve.

### PENDENZE DEL CAPITOLO

Voci aperte. Nessuna di queste è stata riempita con un'ipotesi plausibile: dove una fonte tace, qui c'è una riga, non un'invenzione.

1. **Forma ② del popup Remove — fattibilità nativa APERTA.** (LIBRO r.311) iOS impila i due bottoni da sé **solo con etichette lunghe**; con «Cancel»/«Remove» corte l'esito nativo atteso è **affiancato**. Servirebbe il foglio dal basso (forma ③, non scelta) oppure un contenitore custom, con focus, VoiceOver, tap-fuori e ritorno da rifare a mano. **Si chiude SOLO con documentazione ufficiale Apple (URL) o prova su device.** Finché è aperta, la forma ② è ratificata ma non dimostrata costruibile come nativa.
2. **Debito `#f3e2c0` → `#f3e2b0` in `.q20b`.** (LIBRO r.311) Un carattere di scarto da `.gatebox`, misurato a fonte: stesso fondo `#1c1608`, stesso bordo, diverge solo il testo. Va corretto **alla riemissione del deliverable imposta dalla verifica del punto 1**. **Dipende dal punto 1:** se quella verifica non si fa, la riemissione non parte e il debito resta appeso.
3. **Catalogo dei token colore — NON in questo capitolo, va in V29**, misurato contro il codice a HEAD. Restano quindi fuori anche i valori che le fonti citano di passaggio: il rosso del bottone distruttivo (`#ff453a`, fonte delle dieci righe, QL-SHOWS-09) e il fondo della toolbar di congedo (`#1c1c20`, fonte del congedo tastiera, §1). Nominati qui **come debito**, non incisi.
4. **Placeholder del titolo del popup — due forme in circolazione.** `LIBRO_MASTRO_QBEATS.md:301` (la ratifica) porta `Remove "{show}" from Q-Live?`, con virgolette **dritte**; la riemissione CD del 27/07 porta `Remove “{showName}” from Q-Live?`, con virgolette **curve**. Il capitolo incide la forma di LIBRO, per la gerarchia delle fonti. La divergenza è di un identificatore e di due caratteri, non tocca il messaggio né i bottoni: si risolve alla prima riemissione utile, **non si riemette nulla ora**.
5. **Forma tecnica del campo di persistenza — non decisa da alcuna fonte.** È scelta CC, dichiarata tale da QL-SHOWS-01. Non si incide qui.
6. **Cross-device — nessuna promessa.** A HEAD non esiste sync. Gated sul ticket Opzione B. Quando quel ticket si chiuderà, QL-SHOWS-01 e -02 **non si riscrivono**: la propagazione è una conseguenza del fatto che lo stato è proprietà dello show, già inciso in QL-SHOWS-02.
7. **Swipe trailing — conflitto coi gesti di navigazione non determinabile a fonte.** (LIBRO r.308) È provata solo la metà di codice (zero `swipeActions` in `QLiveShowsView`); il resto **si verifica su device**, con due affordance da provare invece di una.
8. **Stato «sessione armata» — non esiste a HEAD.** (LIBRO r.303) Nasce insieme all'arma + standby. La dipendenza è soddisfatta per costruzione finché i pezzi restano nel blocco unico di QL-SHOWS-06; va scritta perché non si perda **se quel blocco venisse spezzato**.
9. **Disponibilità di `scrollDismissesKeyboard(.interactively)` — fonte NON acquisita.** Il valore «iOS 16.0» circola nei deliverable CD e in `LIBRO_MASTRO_QBEATS.md:304 @ 8926c2af482dce5f4fa0e0dd36d2ba36eb90c199`, ma nessuno lo ha misurato contro l'SDK: è un numero senza fonte. **Non è misurabile da questa macchina**, e la ricerca è stata fatta prima di dirlo — `*.swiftinterface` su **sette dischi** (C D E F G H I) = **0 file**, con controllo positivo nella stessa forma (`Get-ChildItem -Filter -Recurse -File -Force`) su `*.swift` sotto il repo = **66 file**; `xcodebuild`, `xcrun`, `swift`, `swiftc` tutti assenti dal PATH; nessun `SwiftUI.framework`, `SwiftUI.swiftmodule`, `iPhoneOS.sdk` né `Xcode.app` su `C:`. La compilazione avviene su runner CI, non qui. **Si chiude SOLO con l'annotazione `@available` letta nell'interfaccia del modulo SwiftUI dell'SDK usato dalla CI, oppure con documentazione ufficiale Apple (URL).** ⚠️ La distinzione da non riperdere: il minimo del progetto è **[V]** e misurato (`ios_app/project.yml:14 @ 4b55686c04e3bd14ccf06c31b5e89e74a38341ab`); la disponibilità dell'API è **[R]** e non lo è. La formula «esattamente il minimo del progetto» li faceva sembrare un fatto solo.

---

## Invarianti tecnici Layer 3 — INVIOLABILI

| Regola | Dettaglio |
|---|---|
| Feedback visivo beat | Callback C++ → dispatch main via `PassthroughSubject` — MAI timer SwiftUI |
| `beatTickSubject` | `PassthroughSubject<Int, Never>` — MAI `@Published Double` per tick |
| `if isBeat` non `guard...continue` | Il `continue` rompe schedulazione audio subdivision |
| Cambio BPM sezione | `scheduleBPMChange` — sample-accurate al downbeat |
| `setBPM` vs `scheduleBPMChange` | `setBPM` = immediato (UI/Link/tap). `scheduleBPMChange` = cambio sezione |
| Backtrack | `AVAudioPlayerNode` in `AVAudioEngine` — MAI `AVPlayer` |
| Streaming backtrack | VIETATO |
| Route change | Clock C++ non si ferma |
| `midi_engine_start()` | Solo in `init()` — MAI in `start()`. Spostato dopo `setupGraph()` |
| `midi_engine_stop()` | RIMOSSO da `stopSync()` — MIDI sempre attivo |
| `os_log` | Unico debug — `print()` non catturato da iMazing ⚠️ **MARCATURA 19/10/2026 (A414):** una riga di registro scritta da un gestore `onChange(of:perform:)` di iOS 16 riceve la chiusura con le catture del corpo di prima: lo stato si rilegge da adesso (referto A405, §3.2-3.3, e §7, punto 7 [R]; la riga `[SCHERMO]` è rifatta così in A405: `ios_app/QBeats/UI/Live/LiveView.swift:1405 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). |
| `@Published` assignment | ESCLUSIVAMENTE su main. Due forme equivalenti: (a) `DispatchQueue.main.async`; (b) tipo `@MainActor` a livello di classe (vedi `QBeatsStore`) — garanzia più forte, compile-time, non richiede `DispatchQueue` esplicito |
| `UIBackgroundModes: audio` | In `project.yml` — non toccare |
| **Portrait + universal v1 (V22)** | **Portrait obbligato su tutti i device (iPhone + iPad). Universal default Xcode `1,2`. Landscape iPad ("Vista Bella v2") rimandato a v2 reale** |
| `SwiftUI.Section` | Qualificare sempre fino a TD-1 risolto — ⚠️ **Marcatura 29/11/2026 (A444):** TD-1 è risolto (BUGS, «### TD-1 — Rename Section → SongSection», commit `ef03006`); la qualifica resta: la Costituzione V6, §6, dice «Nei contesti SwiftUI si qualifica comunque `SwiftUI.Section(...)`.» |
| DebugView | Solo `#if DEBUG` — mai in produzione |
| RT thread | Zero malloc/free/new/delete/ARC/ObjC/mutex/I-O |
| `MetSlotStripView` contratto | Riceve `pattern: [String]` e `beatActive: Int`. MAI riferimento diretto ad `AudioEngine` |
| `currentAccentPattern` mapping | `2→"accent"`, `1→"beat"`, `0→"subdiv"`. Conversione `[UInt8]→[String]` in LiveView |
| `totalBarsInSection` | Legge `repetitions`, NON `beatsPerBar` |
| Glyph STOP | Sempre "■" — mai "⏹" |
| Mute click UI | SVG speaker — mai emoji |
| `RubberBtnView` | Parametro `accentColor: Color? = nil`. V23: parametro `scaleFactor: CGFloat` (propagato da TransportView) |
| Link — init silente | `ABLLinkSetActive(false)` subito dopo `ABLLinkNew` ⚠️ **MARCATURA 19/10/2026 (A414) — DI NUOVO VERA NEL CODICE.** Da A411 Link si spegne subito dopo la nascita (`ios_app/QBeats/LinkEngine.mm:48 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/LinkEngine.mm:64 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); da B1'' (22/05/2026) non lo era più (referto A411, §2 e Aperto 9 [R]). |
| Link — fresh play branching | Modello a 4 rami: (peers==0 && !isPlaying) → standalone puro; (_linkMode == .direttore, qualsiasi stato peer) → direttore-standalone, detta la timeline con start_at_beat_zero (Director comanda sempre — i peer si adeguano); (collaborativa con peer in play) → join_running_session; resume → start_at_beat. Build #309 esteso 28/05/2026. Nota: in .direttore, start_at_beat_zero è chiamato anche con peers > 0. Comportamento progettato e ratificato. ⚠️ **MARCATURA 16/09/2026 (A361/A362) — IL FOLLOWER È DECISO IN TESTA A `start()`, PRIMA DEI RAMI** (`FollowerStartDecision`, `Models/`, banco `FollowerStartDecisionTests`): Follower (ruolo E Link acceso dall'utente) e sessione che suona (`link_engine_probe_session`) → `join_running_session`, il ramo condiviso di sempre, col beat di ripresa ignorato; Follower e sessione ferma → il motore **non parte** (pubblica `.stopped`, abbassa il gate anti double-emit), qualunque sia l'innesco — callback, ripresa dopo interruzione, cambio di configurazione, reset dei servizi media, risveglio, recupero pendente, pedale, debug. Da un Follower non escono mai `start_at_beat_zero` né `start_at_beat`. ⛔ «Almeno un collegato» (`link_engine_num_peers`) **non decide**: è la spia dei collegati, che può restare indietro (`TD-link-indicator-stale`); alla punta `3d5544d1` un Follower con la spia a zero e la sessione che suona entrava comunque nel ramo condiviso. I quattro rami qui sopra restano quelli di chi comanda il trasporto (Direttore, Solo), riga per riga. ⚠️ **MARCATURA 19/10/2026 (A414) — TRE COSE DA OTTOBRE.** (1) Con un collegato, il battito 0 di Link va al confine di battuta della sessione che c'era già, e l'asserzione lo rimappa al quarto buffer (misura del referto A399, §7.2 [R]): la riga si riscrive col piano della decisione A, in M4 (LIBRO, riga `2026-10-08` «LA DECISIONE A SULLA PARTENZA»). (2) Nel Solo l'avvio fresco e la ripresa vedono Link spento (A411, `SoloInertDecision`). (3) Il Direttore muto in canzone non prende mai il ramo fresco: passa dal coordinatore del rientro (A412; capitolo in coda). |
| Link — `start(resumeAtBeat:)` | Parametro `skipLinkWait` rimosso. Distinzione standalone/shared via probe + num_peers. Build #309 |
| Link — preference pane | `ABLLinkSettingsSheetView` sempre accessibile via Button in SettingsView quando linkEnabled. Commit `a5451bd` ⚠️ **MARCATURA 19/10/2026 (A414):** il bottone «Ableton Link» è sempre visibile (`ios_app/QBeats/SettingsView.swift:24 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); il blocco Mode segue la levetta (`ios_app/QBeats/SettingsView.swift:32 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). Referto A411, Aperto 9 [R]. |
| `isIdleTimerDisabled` | Gestione centralizzata su root view via `onChange(of: scenePhase)`: true se `.active`, false altrimenti. Commit `341559d` |
| AppDelegate — applicationDidBecomeActive | V20 — al ritorno foreground, se `linkEnabled == true` ri-asserisce `setLinkEnabled(true)`. LinkKit best practice. Risolve "Link rotto mid-session". Commit `9a2e529` ⚠️ **MARCATURA 19/10/2026 (A414) — SUPERATA.** `applicationDidBecomeActive` scrive solo una riga di registro (`ios_app/QBeats/AppDelegate.swift:12-14 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`): in un'app SwiftUI a scene non scatta, e il ritorno in primo piano passa da `scenePhase` in `QBeatsApp` (`ios_app/QBeats/QBeatsApp.swift:46 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`) e dalla regola d'accensione di Link (A411); `setLinkEnabled` non esiste più. Referto A411, Aperto 9 [R]; chiude in BUGS `TD-box5-riga-appdelegate-superata`. |
| Link — modalità Direttore/Collaborativa | V20 — `appSettings.linkMode` controlla comportamento Link. `_linkMode` audioQueue-private aggiornato in `applySettings()`. Default `.collaborativa` (cambiato da `.direttore` in `cb92faa` 24/05/2026). Commit `c8434b3`. V24 28/05/2026: guard start/stop e BPM estesi a tutti gli stati (`isRunning` rimosso). Phase guard invariato (implicito in play — vive dentro `scheduleNextBuffer`). Ogni callback documentato separatamente nelle righe seguenti. ⛔ **MARCATURA 30/08/2026 (A287) — «Default `.collaborativa`» E' SCADUTO: a `8a9faad` il codice dice `.standalone` in TRE punti (`AppSettings.swift:22`, `AudioEngine.swift:283`, `AudioEngine.swift:55`). Zero parole riscritte: si marca.** 🚨 **LA CONSEGUENZA NON E' COSMETICA, ed e' la ragione per cui questa marcatura esiste:** chi ha ragionato su `TD-direttore-parte-da-bar2` — o su qualunque difetto di sincronizzazione — leggendo questa riga **ha ragionato sulla modalita' sbagliata**. In `.collaborativa` l'apparecchio **si adegua** alla timeline altrui; in `.standalone` **non la ascolta affatto**: sono due comportamenti diversi al Play, e le misure fatte assumendo il primo vanno rilette. ⚠️ **Il ruolo resta scegliibile a mano a ogni avvio** — cambia il **default**, non le opzioni. |
| Link — Direttore tempo callback | V20 — Re-broadcast del proprio BPM quando peer prova a cambiarlo, vincendo sempre la negoziazione. Check `bpm != _audioBPM` evita loop di re-broadcast quando peer riceve il valore Q-B e ritorna lo stesso. V24 28/05/2026: guard esteso a tutti gli stati — `if _linkMode == .direttore` (rimosso `isRunning`). Pre-fix: Director in stop avrebbe adottato BPM del peer (Bug 5-BPM latente). Director è sorgente unica del tempo in ogni stato. Commit `a42e877` + `4375ee3` |
| Link — Direttore phase sync | V20 — Skip silenzioso del `link_engine_sync_phase` quando in director play |
| Link — Direttore start/stop callback | V20/V24 — Ignora start/stop da peer in ogni stato (anche in stop). Guard: `if _linkMode == .direttore { return }`. Bug 5 fix 28/05/2026: pre-fix richiedeva `isRunning`, Director in stop accettava start da peer Collab via START LOCAL. |
| Link — UI Picker bloccato in play | V20 — Picker modalità in SettingsView ha `.disabled(audioEngine.isPlaying)` |
| Link — `_audioBPM` audioQueue-private | V20 — Mirror BPM su audioQueue. Aggiornato in `setBPM()`. NON aggiornato in `scheduleBPMChange()` (Task D — vedi sezione dedicata) |
| **Pattern reconciliation Layer 2 — Link** | **V21** — Schema `query → apply → propagate` per ogni flag persistito da LinkKit replicato in stato C++ locale. Boot reconciliation come secondo entry point Link (oltre a `ABLLinkSetIsEnabledCallback`). Indispensabile perché alcuni callback LinkKit non scattano se lo stato persistito è già allineato al target. Commit `97e2174` |
| **L1.a — Pattern closure end-of-section** | **V21** — AudioEngine NON deve avere hardcoded la decisione di "cosa fare a fine sezione". Il caller (Layer 3) passa una closure a `loadSection(beatsPerBar:repetitions:onEnd:)` che decide se: caricare prossima sezione, andare in standby, fermarsi. Commit `1da26bf` |
| **L1.a — Drain mode audio** | **V21** — A fine ultima ripetizione di una sezione, il flag `_sectionEndPending` in `scheduleNextBuffer` salta `metronome_processBuffer` per il buffer post-drain. Sample-accurate, deterministico, niente `asyncAfter` nel thread audio. Commit `f652f29` |
| **`AudioEngine.stop()` — allineamento stato** | **V21** — Ogni percorso di stop dispatcha `playbackState = .stopped` su main async dopo `stopSync()`. Pattern già usato in `handleStop()` per `.countIn` e in `restartFromBeginning()`. Senza questo, `TransportView` (che dichiara `let audioEngine` non `@ObservedObject`) non si re-rendera. Commit `217ebac` |
| **Pattern state-aware View — Vista LIVE** | **V21** — Ogni componente visivo che cambia aspetto in funzione dello stato di esecuzione (`BarCounterView`, `MicroSegBarView`, `MacroBarView`) riceve `state: LivePlaybackState` come parametro esplicito. MAI dedurlo implicitamente da campi numerici (es. `currentBar == 1` ≠ "siamo in play"). Commit `7720833` |
| **Pattern `sectionEndedSubject` + `sectionHold`** | **V21** — Per spegnimento sincronizzato di componenti UI multipli a fine ciclo naturale: AudioEngine espone `sectionEndedSubject: PassthroughSubject<Void, Never>`. LiveView riceve il subject, attiva `@State sectionHold: Bool` che funge da OVERRIDE del gate `state==.playing` per la durata del fade. Un `asyncAfter(60.0/currentBPM)` su main resetta `sectionHold` e `beatActive` insieme. Distinzione automatica autostop vs stop manuale via presenza/assenza dell'emissione del subject. Commit `5deabeb` + `89790fa` + `e38416e` |
| **`asyncAfter` cosmetico in UI — chiarimento** | **V21** — Il divieto "no asyncAfter con delay calcolato" stabilito in L1.a si applica al thread audio dove serve precisione al campione. In UI cosmetica su main thread è il meccanismo standard, ammesso. VIETATO invece l'`asyncAfter` "cosmetico per mascherare un problema di stato": va sempre preferito il modello di stato che non genera il problema in origine |
| **`let` vs `@ObservedObject` su View figli** | **V21** — TransportView dichiara `let audioEngine: AudioEngine`, NON si re-rendera sui cambi di proprietà di audioEngine. Si re-rendera solo quando cambia `session` (@ObservedObject). Conseguenza: ogni transizione di stato visibile in UI DEVE passare per `session.playbackState`. Soluzione adottata in P1+P3 invece di cambiare `let` in `@ObservedObject` |
| **Scaling responsive font (V23 — CORRETTO)** | **V23** — Tutti i font Vista LIVE in formato `pt_originale * scaleFactor` dove `scaleFactor: CGFloat = geo.size.width / 390` calcolato una sola volta in `LiveView.swift` (dentro `GeometryReader { geo in ... }`) e propagato come parametro CGFloat esplicito a tutti i sub-View. Pattern moltiplicativo invece di percentuali pre-calcolate (V22 era errato: baseline 430pt teorica, reale è 390pt iPhone 13). Baseline misurata empiricamente: `[QBEATS][ScaleFactor] geo.size.width = 390.000000` su iPhone 13 portrait (commit `adfcc39`). Specifica implementativa completa in BOX3 V63. ButtonStyle ricevono `scaleFactor` come parametro all'init (NON cattura ambiente). Sub-component nested ricevono propagazione esplicita dal parent (NON cattura implicita). |
| **API SwiftUI VIETATE per scaling device-aware (V22)** | **V22** — `@ScaledMetric`, `UIFont.preferredFont(forTextStyle:)`, `Font.preferredFont(...)`, `@Environment(\.sizeCategory)`. Tutte ancorate a Dynamic Type accessibility (preferenza testo dell'utente in Impostazioni iOS), NON a device size. Su iPad con accessibility default = identico a iPhone, esattamente il sintomo da evitare. Quando in futuro si aggiungerà supporto accessibility ipovedenti, allora `@ScaledMetric` SOPRA il geo.size scaling (composizione moltiplicativa) ⚠️ **MARCATURA 19/10/2026 (A414) — IL PEZZO DEL TESTO E IL CARATTERE A GRANDEZZA FISSA.** Il pezzo del testo (`ios_app/QBeats/Models/TextFit.swift:128 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`) misura col modello CSS (`ios_app/QBeats/Models/TextFit.swift:12 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`): avanzamenti con la crenatura e la spaziatura dopo ogni carattere, limite esatto; il banco coi caratteri veri porta cinque `.ttf` nel bersaglio dei test (`ios_app/project.yml:143-152 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`) (referto A398, §11 [R]). Dal seguito 1 di A403 (`490a3632`) `FittedTextView` scrive le righe misurate con `custom(_:fixedSize:)`, che non segue la dimensione del testo di sistema, così scritta e misura coincidono (`ios_app/QBeats/UI/Live/Solo/FittedTextView.swift:53 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; le due pagine Apple nel commento, `ios_app/QBeats/UI/Live/Solo/FittedTextView.swift:12-19 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). Il resto dell'app no: BUGS, `TD-testo-di-sistema-ingrandito-e-caratteri-a-grandezza-variabile`. |
| **Spacing piccoli + frame fissi in pt assoluti (V22)** | **V22** — Spacing interni a `HStack`/`VStack` con valore < 20pt restano in pt assoluti (es. `spacing: 6` in TransportView resta 6, non `geo.size.width * 0.014`). V23 aggiunge: `frame(width:height:)` di bottoni icona (es. back/mute `34×34`) e bottoni overlay (`height: 56`) restano in pt assoluti — sono dimensioni hit-target/touch, non visuali |
| `Bridge MIDIEngineBridge.h` | Singola sorgente di verità. Disallineamento con `MIDIEngine.mm` = build rossa ⚠️ **MARCATURA 05/10/2026 (A395) — IL MOTORE MIDI SI TOCCA SOLO IN LETTURA.** Decisione del referee del 05/10, costruita in A394 (`bd58f62`): nel ponte una lettura e un richiamo, `midi_engine_physical_source_count` (`ios_app/QBeats/MIDIEngineBridge.h:42 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`) e `midi_engine_set_scan_done_callback` (`ios_app/QBeats/MIDIEngineBridge.h:45 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`); nel motore il contatore atomico `_physicalSourceCount`, scritto a fine riconto sulla coda del riconto (`ios_app/QBeats/MIDIEngine.mm:132 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Quali sorgenti si collegano non cambia. Motivo: è una lettura che il motore aveva e non esponeva («SETTE REGOLE DI METODO», n. 5); precedente: Start Stop Sync letto in `LinkEngine.mm` con la B2A (punto ② dei «LIMITI DELLA LIBRERIA LINK», marcatura A390). Sede: capitolo «PLAYER DEL SOLO, GIRO 1 — DECISIONI DEL REFEREE DEL 05/10/2026», punto 2. |
| Count-in BPM | Prima sezione canzone target — ⛔ **MARCATURA 30/08/2026 (A290): QUESTA RIGA DA SOLA DIREBBE IL FALSO A METÀ SHOW.** La regola è cambiata con la ratifica di Mauro del 30/08: vale **la sezione che il conto introduce**, non la prima della canzone. All'inizio della canzone le due coincidono, e lì questa riga resta esatta. Sede della ratifica: `BOX5_QBEATS.md:938` e la marcatura che la segue. ⚠️ **Questa riga è una SECONDA SEDE di D9, trovata rimisurando il 30/08:** la «sede unica» dichiarata a r.920 vale per l'etichetta `D9`, non per il suo contenuto. |
| TempoMap | Campo opzionale in BacktrackFile. `nil` = BPM fisso invariato |
| La backtrack comanda | In modalità adaptive la sorgente di verità è la TempoMap, non il BPM utente |
| **RESUME = `runner.startCurrentSection`** | **V48** — Decisione referee (A348, 3.1): la ripartenza da STOP è `SetlistRunner.startCurrentSection(audioEngine:session:)` (`SetlistRunner.swift:173`), che conserva canzone e sezione (A240, A345). **MAI** `AudioEngine.resumeFromCurrentSection()` (`AudioEngine.swift:1303-1310`): è la strada del pannello superato (decisione 7, A260) — salta il runner, scrive `.countIn` e chiama `startCountIn(for:)`, che è un guscio su `start()` (`:1617-1619`): il count-in non suona. Chiamanti residui a `84e21ee1`: `OverlayStopView.swift:17`, `DebugView.swift:198`. |
| **Chi comanda il trasporto = il predicato del PLAY** | **V48** — Decisione referee (A348, 3.3): la regola è `audioEngine.currentLinkMode == .collaborativa` ⇒ Follower (`TransportView.swift:59` @ `84e21ee1`). Il badge «FOLLOWER» di `LiveView` aggiunge la guardia `linkEnabled` (`LiveView.swift:124-128`): **è veste, non regola**. Ratifiche di Mauro 09-11/09: il trasporto è del Direttore (LIBRO v82, Sez.2). ⚠️ **MARCATURA 16/09/2026 (A360/A362) — SUPERATA:** la regola è `FollowerDecision` (`Models/`, banco `FollowerDecisionTests`): Follower = ruolo `.collaborativa` **E** Link acceso dall'utente (`ABLLinkIsEnabled`, mirror `AudioEngine.linkUserEnabled`); l'interruttore dell'app, mosso in background da `QBeatsApp`, entra nella regola per essere ignorato. La legge `AudioEngine.followerDecision` in `TransportView` (forma della fascia), `LiveView` (velo, parola del badge — la visibilità resta `linkEnabled`), `QLiveRootView` (`leavePlayer`, `onResume`), `QLiveShowDetailView` (`showsResume`, riga ambra), `executeMIDIAction`; in forma nuda su copie di coda in `stopSync` e in `start`. |
| **Il velo NON porta righe di count-in finché il count-in non suona** | **V48** — Decisione referee (A348, 3.6): in nessun caso. Misura: `startCountIn(for:)` è un guscio che chiama `start()` (`AudioEngine.swift:1617-1619` @ `84e21ee1`, «L3 stub»): il conto alla rovescia non è costruito, quindi lo slot D del velo resta assente in tutti e tre i casi (foglio CD LA-TABELLA-FINALE, lastra «VELO», «slot D assente»). Coerente con `TD-countin-ratificato-mai-costruito`. |
| **Consegna dello stato del motore PRIMA di `onAppear` — MISURA, non garanzia** | **V48** — Emersa dal collaudo A345 (10/09/2026, esito riportato dal referee in A348, 5.3): su quell'iPhone, al montaggio del player, la riga della guardia («guardia specchio: scartato .stopped del motore su sessione .starting») **precede** quella del montaggio («player montato») **5 volte su 5**. ⛔ **Un apparecchio solo, un iOS solo, Apple non lo documenta: non è un ordine su cui costruire.** `.starting` resta la garanzia. |
| **Il Follower non manda a Link né stop né avvio** | **V52** — Ratifiche LIBRO `2026-09-09/11` «IL TRASPORTO È DEL DIRETTORE», `2026-09-11` «CRITERIO GENERALE DEL PERIMETRO DEL FOLLOWER», `2026-09-10` «NIENTE START LOCAL». **Stop:** `AudioEngine.stopSync`, subito prima di `link_engine_stop` — la sola riga da cui uno stop esce dall'apparecchio; ogni `stop()` e `handleStop()` (tasto, callback, fine canzone, fine scaletta, END SHOW, uscita dalla stanza, pedale, debug) ci passa, così una porta aggiunta domani non la riapre (A360). **Avvio:** `AudioEngine.start(resumeAtBeat:)`, in testa, prima dei rami (A361/A362, riga «Link — fresh play branching»). Il Follower riceve ancora start e stop del Direttore (callback di `link_engine_set_start_stop_callback` in `init`) e si ferma o parte con lui; il Direttore ignora i peer (stesso callback, guardia `_linkMode == .direttore`). Pedale sul Follower: solo il muto (`executeMIDIAction`). ⚠️ **Restano le scritture di TEMPO del Follower verso Link:** `link_engine_set_bpm` da `setBPM` (chiamato da `SetlistRunner.prepareAndStartCurrentSection` a ogni avvio di sezione orchestrato) e `link_engine_set_bpm_and_beat_at_time` dal beat callback di `scheduleNextBuffer` (al tick dopo lo swap SEAMLESS, senza guardia di ruolo) — ticket da aprire in BUGS nel giro del collaudo (referto A361, mappa B). ⚠️ **MARCATURA 05/10/2026 (A395) — LA W2 SOLO IN SYNC.** Delle scritture di tempo qui sopra, quella al confine di sezione (W2) dal 01/10 vale solo in sync: da solo il Follower non scrive e non segue Link (decisione di Mauro, LIBRO, riga `2026-10-01` «LA W2 SOLO IN SYNC: DA SOLO IL FOLLOWER NON SCRIVE IL TEMPO IN LINK»; B2c, `164a814`; capitolo «IL 2D NEL MOTORE DOPO LA B2d», in coda). Il ticket «da aprire in BUGS» c'è: `TD-follower-scrive-il-tempo-su-link` (A368), marcato in BUGS v91. |

---

## LIMITI DELLA LIBRERIA LINK — cosa l'app NON PUO' SAPERE (misurato al blob `8a9faad`, 30/08/2026)

> ⚠️ **PERCHE' QUESTO CAPITOLO ESISTE E NON STA IN «Invarianti tecnici Layer 3 — INVIOLABILI».** Quel capitolo raccoglie **decisioni nostre**, che noi possiamo cambiare. Queste sono **proprieta' di una libreria di terzi**: non si ratificano e non si violano — **si subiscono**. Metterle la' le farebbe leggere come scelte, e il giorno che qualcuno volesse «cambiarle» non troverebbe nulla da cambiare. ⇒ **Sede separata, di proposito.**

**① L'APP NON PUO' SAPERE QUANTI PEER CI SONO. Puo' sapere solo SE ce n'e' almeno uno.** ⚠️ **MARCATURA 05/10/2026 (A395) — PROPOSTA DA A387 §6.1 E DAL CONGEDO DI CC A388: IL NUMERO ARRIVA ALL'APP, MA SUL PALCO NIENTE DIPENDE DA LUI.** Dalla B2A (`2c01ebe`, 25/09) il motore riceve il numero dei peer da un avviso **non documentato** di LinkKit, «ABLLink.NumberOfPeersChanged», e lo tiene in `linkPeerCount` (`ios_app/QBeats/AudioEngine.swift:101 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`; iscrizione in `registerPeerCountNotification`, `ios_app/QBeats/AudioEngine.swift:2278 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Nessuna vista lo legge. Conta le app con Link acceso, di qualunque marca, non i Follower (congedo del referee del 04/10, §4.1 [R]); nei collaudi a due apparecchi ha valso solo 0 o 1 (referto A387, `HANDOFF/MISURE_CC_2026-10-04_A387-MISURE-PLAYER.md`, §6.1). ⇒ «Il numero non esiste» e «l'app non può sapere quanti peer ci sono» sono superati come fatti; `link_engine_num_peers` resta il sì/no descritto qui sotto. Finché Ableton non risponde alla mail di Mauro del 04/10 a `link-devs@ableton.com` (l'avviso è supportato e resterà? [R]), sul palco niente dipende da quell'avviso. Se la risposta è sì, decide il referee se il numero entra nel disegno del Direttore (aggiornamento al congedo del referee del 04/10, §3.5 [R]). ⚠️ **MARCATURA 22/10/2026 (A417) — ABLETON HA RISPOSTO: IL NUMERO DEI COLLEGATI HA UN'API, NELLA RELEASE LINKKIT 4.1.3; SUL PALCO NIENTE DIPENDE DA LUI FINCHÉ NON È PROVATA.** Florian (Ableton), 07/10, la risposta alla mail di Mauro del 04/10 nominata qui sopra, incollata da Mauro nella chat del referee, verbatim (righe vuote tolte; gli a capo resi con « / »; mandato A417, §2.6 [R]): «Hey Mauro, / Thanks for reaching out! / The existing notification is only used under the hood atm to show slide-over-view. / I understand the use-case and agree it makes sense to expose it on the API. We added it and it should be in the next release. Here's a build you can use: https://github.com/Ableton/LinkKit/actions/runs/37608061643/artifacts/11475673412 / Let me know if it works as expected. / Best, Florian» ⇒ L'avviso che l'app ascolta oggi è usato solo dentro LinkKit; il numero dei collegati ha un'API. La build del 07/10 è su E:, `FILE X CLAUDE.MD\LINKKIT 4.0\LinkKit-4.0-peers-prerelease_2026-10-07.zip` (110082361 B, sha256 `ab7986949e5f16954e1a6f43555999ffe2d6325b964411964daad9042ddeefec`), con `FONTE.txt`, che la dice build intermedia e non release ufficiale [M]. Nel deposito pubblico di LinkKit l'API è entrata coi commit `5d4ed45305b5fc947bc9173d7d881ceaac63ee4e` («Add number of peers getter to API») e `47e4f27b82f726a8613135c40fd123845567a89f` («Add number of peers callback to API») del 06/10, dentro l'etichetta LinkKit-4.1.3 (commit `a3afabba662fac0d21290bd5d20c95a24d2a503e`, 15/10): `LinkKit/ABLLink.h`, righe 77 (`ABLLinkNumPeers`), 145-147 (`ABLLinkNumPeersCallback`) e 192-195 (`ABLLinkSetNumPeersCallback`), @ `a3afabba662fac0d21290bd5d20c95a24d2a503e`, sha256 del file `5ed98f8f8195cf758fff93fb4b2037a2594011c950995ee2b5c9e04815c74fb8` [M: etichetta, commit, impronta e il nome a quelle righe]. **La release** «LinkKit 4.1.3» è pubblicata su GitHub dal 19/10/2026, non bozza e non prerelease, con l'asset `LinkKit.zip` di 110081383 B; le sue note dicono che aggiunge `ABLLinkNumPeers` e `ABLLinkNumPeersCallback`, e che è costruita su Ableton Link `5ba907ae027a8c2ec8824463e37296dcefc5e9be` (Link-4.1.1) [M: API di GitHub, letta da CC il 22/10/2026; il mandato A417 la dava come non uscita, dalla pagina delle release riletta dal referee il 22/10 sera: referto A417, §4]. La risposta di Mauro a Florian, testo dato dal referee il 22/10, mandata (Mauro, 22/10, 17:02, risposta 5), verbatim (righe vuote tolte; mandato A417, §2.6 [R]): «Hi Florian, / thank you again for the LinkKit build with the peer count, and sorry for the silence. / We haven't tested it yet: we are finishing some work on how Q-BEATS handles audio route changes (headphones, Bluetooth, phone calls). Testing your build is planned after that, before we design the connection status for our Director and Follower screens, so the peer count can shape that design. / We'll test it on a separate branch and keep the prerelease framework out of our public repository. / I'll let you know how it works. / Best regards, / Mauro» La prova è in fila (SCALETTA v22, Sezione J, punto 5). Finché una release con l'API non è provata, sul palco niente dipende dal numero; dopo la prova decide il referee se entra nel disegno di Direttore e Follower, come scritto qui sopra. ⚠️ **MARCATURA 01/11/2026 (A422) — LA RISPOSTA DI FLORIAN DEL 23/10: SI USA LA RELEASE UFFICIALE; LA BUILD DEL 07/10 SI TOGLIE.** Florian (Ableton Support #3167257, «Oct 23, 2026, 01:21 PDT»), la risposta alla mail di Mauro del 22/10 riportata qui sopra, girata da Mauro alle 14:37, verbatim (gli a capo resi con « / »; mandato A422, §5.2 [R]): «Hey Mauro, / We released a new version of LinkKit in the meantime. / So you should be able to just go ahead and use tha latest release. / Best, Florian» La prova della SCALETTA J.5 si fa sulla release ufficiale LinkKit 4.1.3, che si scarica come oggi la 4.0 (decisione 1 del referee nel messaggio di `9404fdf6` [R]; SCALETTA v23, Sezione K, punto 4). La build del 07/10 su E: si toglie (Mauro, 01/11, 19:38, domanda 2; LIBRO, riga `2026-11-01`).
- `link_engine_num_peers` **non e' un conteggio, e il nome mente**: rende **0 oppure 1**, mai altro. Misurato per EFFETTO, cercando chi **scrive** il campo: `numPeers_` e' dichiarato a `LinkEngine.mm:13`, **scritto in un solo punto** — `:57`, `le->numPeers_.store(peers)`, dove `peers` viene da `:56` `uint32_t peers = isConnected ? 1 : 0;` — e altrove solo **letto** (`:93`, `:114`, `:511`). **Uno scrittore, booleano.**
- Il codice **lo dichiara da solo** a `:54-55`: la callback di Ableton e' booleana, e la libreria non espone un contatore nativo.
- ⇒ **Ogni targhetta «N peer collegati» e' non costruibile**, e il ritiro deciso il 24/08 era corretto **per una ragione piu' forte di quella data allora**: non «il numero e' inaffidabile», ma **il numero non esiste**.
- ✅ **Regge invece la domanda «almeno uno?»**, che e' esattamente la forma della callback: quello si puo' leggere.

**② L'APP NON PUO' LEGGERE SE LO START/STOP SYNC E' ACCESO.** ⚠️ **MARCATURA 04/10/2026 (A390) — SUPERATO: L'APP LEGGE LO START STOP SYNC.** La lettura è entrata con la B2A (`2c01ebe`, 25/09/2026). Il getter `link_engine_is_start_stop_sync_enabled` (`ios_app/QBeats/LinkEngine.mm:889 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`) chiama `ABLLinkIsStartStopSyncEnabled` (`ios_app/QBeats/LinkEngine.mm:891 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`); la prima lettura è `ios_app/QBeats/AudioEngine.swift:881 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`; il richiamo di cambio scrive `_startStopSyncEnabledQ` (`ios_app/QBeats/AudioEngine.swift:784 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`, dichiarato a `ios_app/QBeats/AudioEngine.swift:403 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`); lo specchio a schermo è `linkStartStopSyncEnabled` (`ios_app/QBeats/AudioEngine.swift:102 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`); la scritta dello slot E del velo del Follower è `startStopSyncOffLine` (`ios_app/QBeats/Models/FollowerVeilDecision.swift:107 @ c1cc62bf9460f14880fa748a5ef003cfc1d38e64`, entrata con la B2b, `aebc928`). Misure del referto A389 (`HANDOFF/MISURE_CC_2026-10-04_A389-RATIFICA-PLAYER-FERMATA-AL-CANCELLO.md`, 33105 byte, sha256 `085ddc1219a1523e839cd8751e2fb1629cff7eed530532e1c05593973ae47881`), par. 5.4.10 e 5.4.13, rimisurate alla punta. Cade la premessa della conseguenza di disegno e del «passo zero» del collaudo, qui sotto.
- `ABLLinkIsStartStopSyncEnabled` **esiste** nell'header Ableton (`Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h:83`, identico nelle altre due varianti dell'xcframework) ma **non e' esposta nel ponte: zero occorrenze in tutto `ios_app/`**. **Controllo positivo della stessa forma:** altre funzioni `ABLLink*` sono usate e la sonda le vede (`AudioEngine.swift` 3 · `LinkEngine.mm` 12 · `MIDIEngineBridge.h` 1).
- ⚠️ **Da non confondere:** `ABLLinkStartStopSyncSupported: true` (`Info.plist:45`, `project.yml:24`) e' un'altra cosa — dichiara che l'app **supporta** la funzione, quindi l'interruttore **compare** nel pannello Link. Non dice, e non puo' dire, **se l'utente l'ha acceso**. L'header dichiara quell'interruttore controllabile **solo dall'utente**.

🚨 **LA CONSEGUENZA DI DISEGNO, ed e' il motivo per cui questo capitolo va letto PRIMA di progettare:** la condizione d'innesco del **velo ambra** ha **due gambe, e una l'app NON PUO' LEGGERLA**. La gamba «c'e' almeno un peer» e' leggibile (①). La gamba «lo Start/Stop Sync e' acceso» **non lo e'** (②). ⇒ **Non e' un dettaglio da risolvere in costruzione: e' un vincolo che cambia cosa quel velo puo' promettere.** Chi lo disegna deve saperlo prima, non scoprirlo dopo.

⚠️ **CONSEGUENZA OPERATIVA SUL COLLAUDO, gia' in uso:** ogni prova a due apparecchi ha un **passo zero** — aprire il pannello Link su **entrambi** e verificare a mano che lo Start/Stop Sync sia acceso. Se e' spento, il Play non propaga e **la prova non misura nulla**. L'app non puo' controllarlo al posto di chi collauda. ⚠️ **MARCATURA 19/10/2026 (A414) — DUE LIMITI IN PIÙ, MISURATI L'08/10 (referto A399, §14 [R]).** **③ L'ora di Play.** Link la conserva come battito e ne ricava l'ora dalla linea corrente: a ogni `ABLLinkSetTempo` o `ABLLinkForceBeatAtTime` l'ora di Play che Link riporta si sposta (referto A399, §7.2: modello verificato sui numeri, da confermare sul sorgente [R]). **④ Le funzioni «App» e il thread principale.** L'intestazione vuole le funzioni «App» sul thread principale; l'app le chiama tutte su `audioQueue` (referto A399, §7.8: misura, nessuna cura; BUGS `TD-linkkit-funzioni-app-fuori-dal-main`). ⚠️ **MARCATURA 22/10/2026 (A417) — IL PUNTO ③ È CONFERMATO SUL CODICE DI LINK.** Lettura del referee del 22/10 sul codice di Ableton Link a `e9a2e414d63f55f1aad158370b007a6fbdc1eeb9` (Link-4.0, su cui è costruita LinkKit 4.0) [R]; CC ha misurato le impronte dei tre file letti, uguali a quelle del referee e uguali al byte a `5ba907ae027a8c2ec8824463e37296dcefc5e9be` (Link-4.1.1). Lo stato d'avvio condiviso è fatto di battiti; un `ABLLinkForceBeatAtTime` o un `ABLLinkSetTempo` in un commit dopo il Play sposta la linea, e ogni apparecchio ricalcola l'ora del Play dallo stesso battito; chi legge prima della linea nuova vede l'ora vecchia. Le conseguenze sul 2D (la falsa partenza di D7-bis e l'ingresso di D6) e le righe: BUGS v93, `TD-presa-della-griglia-al-play-sposta-falsa-partenza-e-ingresso`.

---

## Specifica vincolante L1.b — Fade scatta SOLO a "fine vera"

(invariato da V22, vedi BOX5 V22 sezione "Specifica vincolante L1.b")

**Aggiornamento V23**: L1.b chiuso definitivamente in sessione 17/05/2026 (commit `dc1da0b`). TD #41 `pendingDisplayUpdate` flag + subscribe a `session.$beatActive` filter ==1 in SetlistRunner implementa la regola "fine vera vs transizione intermedia" senza fade spurio.

---

## Limite v1 — Modalità Direttore

(invariato da V22) ⚠️ **MARCATURA 05/10/2026 (A395) — LIMITE NOTO: IL BIS IMPROVVISATO.** Il Direttore non sceglie la canzone da cui parte lo show: START SHOW non porta nessuna canzone, e la scaletta riparte dalla prima (`SetlistRunner.startSetlist`, `ios_app/QBeats/SetlistRunner.swift:140 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Un bis che non è in scaletta non si improvvisa: «Encore» è tolto, e il bis previsto la band lo mette in scaletta (LIBRO, riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC», punti 6, 18 e 30 e parole di Mauro sul bis). Va scritto come limite noto, non è da costruire adesso (congedo del referee del 04/10, §2.3 e §4.12 [R]).

---

## Task D — Section BPM broadcast su Link

(invariato da V22, Task D chiuso V53)

---

## Struttura file Layer 3

```
ios_app/QBeats/
  AudioEngine.swift
  AppSettings.swift
  MIDILearnTypes.swift
  MIDILearnStore.swift
  ContentView.swift               ← V23: $audioEngine.beatsPerBar binding Picker (NON tocca scaling — modalità Studio metronomo libero)
  SettingsView.swift
  AppDelegate.swift               ← applicationWillTerminate + applicationDidBecomeActive
  QBeatsApp.swift
  DebugView.swift                 ← Solo #if DEBUG
  MIDIEngineBridge.h / MIDIEngine.mm
  MetronomeDSPBridge.h / .mm
  BTMIDICentralPickerView.swift
  MIDINetworkViewModel.swift
  LinkEngine.h / .mm
  LinkSettingsPresenter.h / .mm
  QBeats-Bridging-Header.h
  Models/
    Section.swift
    Song.swift
    Setlist.swift
    TimeSignature.swift
    LiveSession.swift
    LivePlaybackState.swift
  Store/
    QBeatsStore.swift
  UI/
    AppRootView.swift             ← onChange(of: scenePhase) per isIdleTimerDisabled
    BivioBoardView.swift
    SplashView.swift
    QStageRootView.swift
    LiveRootView.swift
    Live/
      LiveView.swift              ← GeometryReader principale + scaleFactor calcolo + propagazione (V23)
      LiveHeaderView.swift        ← V23: parametro scaleFactor, 8 callsite font scalati
      MetSlotStripView.swift      ← (no font, no scaleFactor)
      BarCounterView.swift        ← V23: parametro scaleFactor, 2 callsite font scalati
      SegBarViews.swift           ← (no font: MicroSegBarView + MacroBarView solo shapes)
      TeleprompterCapsuleView.swift ← V23: parametro scaleFactor, 4 callsite font scalati
      POIView.swift               ← V23: parametro scaleFactor, 3 callsite font scalati
      MixerOverlayView.swift      ← V23: parametro scaleFactor, propagato a MixerChannelView sub-component (1 callsite font)
      TransportView.swift         ← V23: parametro scaleFactor, propagato ai 6 RubberBtnView
      RubberBtnView.swift         ← V23: parametro scaleFactor, 3 callsite font scalati
      StandbyOverlayView.swift    ← V23: parametro scaleFactor, 1 callsite font (GeometryReader interno preservato per layout)
      OverlayStopView.swift       ← V23: parametro scaleFactor, propagato a OverlayStopButtonStyle (1 callsite font in ButtonStyle)
      FineSetlistView.swift       ← V23: parametro scaleFactor + TD #43 aperto (opacity 0.95 → 1.0 in Step 6)
```

---

## R-δ — DOVE VANNO I FILE

**Sede operativa unica.** La regola e' ratificata in `LIBRO_MASTRO_QBEATS.md:336`
(01/08/2026, le destinazioni) e `:346` (04/08/2026, la quarta destinazione).
Quelle righe non si riscrivono: qui si dice **come si esegue**.

### 1 · QUATTRO DESTINAZIONI, DUE SCRITTURE

| destinazione | come ci arriva |
|---|---|
| `C:\Users\BULLFROG\Desktop\ANTIGRAVITY\Q-BEATS` | CC scrive |
| git online — `github.com/19Bullfrog78/Q-BEATS` | push |
| `E:\HOBBY\MUSICA - BATTERIA -SISTA\Q-BEATS\FILE X CLAUDE.MD` | CC copia |
| drive online | **da solo** — riflesso di `E:` |

⛔ **SU DRIVE NON SI SCRIVE.** Drive non e' una cartella da riempire: e' il
riflesso di `E:`, sotto la sezione **«Il mio computer»**. Un file scritto su `E:`
compare su Drive da solo, per tutto l'albero. **Un mandato che prescrive un
indirizzo Drive e' difettoso: CC non lo esegue, si ferma e lo dichiara.**

⚠️ **Perche' questa riga esiste:** fra il 20 e il 21/08/2026 l'indirizzo Drive e'
cambiato **tre volte in tre mandati, in direzioni opposte**, lasciando i referti
del 21/08 divisi in due cartelle. Non fu distrazione: fu una gamba morta che
nessuno aveva dichiarato morta.

⚠️ **La consegna e' completa con le DUE copie scritte verificate identiche**
(`cmp` exit 0 o sha256). Drive non entra nella verifica di consegna: chi puo'
ispezionarlo e' il referee, non CC.

### 1-bis · QUANDO SI DEPOSITA: ALLA PRODUZIONE, NON A FINE MANDATO

⛔ **Ogni artefatto destinato a Mauro o al referee — referto, diff, stampa,
congedo, contratto — si deposita sulle DUE gambe NELL'ISTANTE IN CUI ESISTE**,
non alla chiusura del mandato.

⚠️ **Il motivo e' misurato, non prudenziale.** Il diff nasce **al cancello**,
cioe' a meta' mandato, ed e' esattamente il momento in cui Mauro e il referee
devono leggerlo. Se R-δ vive nell'ultima sezione del mandato, ogni volta che CC
si ferma al cancello — comportamento **corretto** e imposto dal mandato stesso —
il diff resta **solo su `C:`**, e Mauro deve andarselo a prendere sul disco di
lavoro. **Successo il 21/08/2026** con i due diff di A162, verificato dal referee
sul riflesso: assenti.

⇒ **Un mandato che colloca R-δ soltanto in coda e' DIFETTOSO.** CC deposita
comunque alla produzione, e lo dichiara nel referto.

⛔ **UN COMMIT CHE CAMBIA UN CANONICO NON È COMPLETO FINCHÉ LA SUA STAMPA NON È SU E:.** La tabella del §2 dà l'indirizzo dei canonici su `E:`, ma fino al 01/09/2026 **nessuna riga diceva QUANDO** — l'elenco del §1-bis nominava referto, diff, stampa, congedo e contratto, e **non i canonici**. ⇒ **Indirizzo senza innesco: dipendeva dal fatto che qualcuno se lo ricordasse.** **Caso che l'ha prodotta, misurato:** il 01/09/2026 otto commit hanno portato LIBRO da v70 a v74, BUGS da v78 a v80 e SCALETTA da v16 a v18; **su `E:` non è arrivata nessuna stampa**, e l'ultima restava LIBRO v70 del 31/08 — rilevato da Mauro, non dal referee, che per otto giri non se n'era accorto. **Regola:** ogni giro che porta un canonico a una versione nuova produce **nello stesso giro** la stampa d'archivio di quella versione su `E:`, nella cartella che il §2 gli assegna. **Una versione senza la sua stampa è un giro non finito**, e va dichiarata come tale nel referto. ⚠️ La stampa segue la regola (a) di questo capitolo: nel nome va la **data che il documento dichiara di sé**, non quella del commit, perché lo sha7 identifica già il commit.

### 2 · DOVE VA COSA, PER NATURA

| natura | su C: (repo) | su E: (archivio) |
|---|---|---|
| canonici LIBRO · BUGS · BOX3 · BOX5 | **radice**, in place | `LIBRO_MASTRO/` `BUGS_QBEATS/` `BOX3_Codice/` `BOX5_Test/` |
| SCALETTA | `HANDOFF/` | `HANDOFF/` ⚠️ **MARCATURA 01/11/2026 (A422):** su E: le stampe della SCALETTA stanno in `FILE X CLAUDE.MD\SCALETTA\`, dal 23/10/2026 (decisione di Mauro del 23/10, 10:50; referto A418; LIBRO, riga `2026-10-23` «LE STAMPE DELLA SCALETTA SU E: IN UNA CARTELLA LORO…»); in `HANDOFF\` su E: restano referti, diff e verifiche, anche con «SCALETTA» nel nome. Su C: non cambia niente. |
| referti · congedi · diff | `HANDOFF/` — tutti, zero altrove | `HANDOFF/` |
| contratti e freeze CD | `DESIGN/QLive_Nav/` | `DA_CD_PER_CC/<data>/` |

⛔ **Le due strutture sono DIVERSE, ed e' voluto:** `C:` segue il **repo**, `E:`
segue l'**archivio**. Nessuna delle due copia l'altra, e **nessuna delle due
descrive Drive**. Chi scrive «su Drive si copia la struttura del repo» sta
descrivendo una cosa che non esiste.

### 3 · COME SI PRODUCE LA STAMPA SU E:

Invariato e gia' in questo documento (Delta V26 e Delta V27): **nome per versione
con data e commit** — forma `BOX3_V98_2026-07-22_edaa80f.md` — e per i file
**TRACCIATI** estrazione **dal blob** con `git show <commit>:<path>`, **mai copia
dal disco**.

⚠️ QUANDO LA DATA DELLA VERSIONE E QUELLA DEL COMMIT DIVERGONO —
ratificato dal referee 23/08/2026, prima occorrenza `9edc120`.
Nel nome della stampa d'archivio va LA DATA CHE IL DOCUMENTO DICHIARA DI
SE', non la data di estrazione ne' quella del commit: lo sha7 nel nome
identifica gia' il commit. ⇒ un nome non deve mai contraddire l'intestazione
del file che nomina.

### 4 · CIO' CHE NON E' UNA DESTINAZIONE

- **`I:\Il mio Drive\Qbeats\`** — albero manuale creato il 01/08/2026 alle 13:09,
  due ore e mezza **prima** che nascesse il riflesso di `E:` (15:47). Ha svolto un
  ruolo che il riflesso ha poi assorbito. **Non e' piu' una destinazione: non si
  scrive.** ⛔ **Non si cancella e non si sposta:** resta agli atti. ⚠️ **Marcatura 25/11/2026 (A439):** dal 21/11/2026 la cartella si chiama «Qbeats_VECCHIO_agli-atti_NON-USARE»: il referee l'ha rinominata col collegamento a Drive, con l'OK di Mauro (DECISIONI_MAURO_2026-11-21, punto 1 [R]); dentro non è stato toccato niente, e la regola resta: non si scrive, non si cancella, non si sposta. Il percorso qui sopra è il nome di prima.
- **`F:`** — secondo disco interno, contiene un clone del repo.
  **NON e' una destinazione R-δ.** Regola sua, da scrivere separatamente.

### 4-bis · STRINGHE DI CONTROLLO D'INTEGRITA'

⚠️ STRINGHE DI CONTROLLO D'INTEGRITA' — regola di CC, ratificata 23/08/2026
dopo tre morsi in un giorno solo (A182, A185, A187).
Una stringa di controllo va scelta COPIANDOLA da UNA RIGA SOLA del file,
corta, senza ritorni a capo — oppure la sonda va eseguita sul testo
APPIATTITO (ritorni a capo sostituiti da spazi) prima di contare.
⛔ Una stringa che cade a cavallo di un a capo rende ZERO su un file
perfettamente integro: e' un falso allarme, non una mutilazione.

⚠️ **Quarto morso, misurato il 23/08 mentre si incideva questa regola:** la sonda
ID per contenuto su `A190` non rendeva l'unico hit reale (`HANDOFF/MISURE_CC_2026-08-21_A158-COMMIT-LIBRO-v58.md`),
perche' la riga di tabella che lo contiene va a capo. La stessa ricerca sul testo
appiattito lo trovava. ⇒ **la regola vale anche per le sonde ID, non solo per i
controlli d'integrita' dei referti.**

### 5 · QUARTA COPIA — NAS

Manuale, **nessuna sincronizzazione**, cadenza settimanale, **entrambi gli
alberi** (`C:` e `E:`). E' l'unica copia che non e' un riflesso, quindi l'unica
difesa contro una cancellazione propagata — argomento invariato da
`LIBRO_MASTRO_QBEATS.md:336`. **Invecchia**: fino alla fotografia successiva, il
rischio residuo non e' «assente», e' «vecchia di al massimo sette giorni».

### 6 · CARTELLO DI RETTIFICA — A159

Il referto `HANDOFF/MISURE_CC_2026-08-21_A159-CENSIMENTO-TRE-GAMBE.md` conclude in
prima riga che **la sincronizzazione E: → Drive e' ferma da meta' agosto**.
⛔ **La conclusione e' FALSA. La misura era GIUSTA.**

`I:` e' Drive montato come disco e **non rimonta la sezione «Il mio computer»
della macchina locale**: da li' il riflesso e' **invisibile per costruzione**, e
lo zero misurato su `I:` e' uno zero vero che non dice nulla su Drive. Il
confronto 370 contro 186 metteva a confronto `E:\…\HANDOFF` con
`I:\Il mio Drive\Qbeats\HANDOFF`, cioe' **due cose diverse**, non due copie della
stessa cosa.

**Verificato dal referee dal lato cloud il 21/08/2026:** i tre campioni citati da
A159 — `CONGEDO_CC_2026-08-18.md`, `CONGEDO_CC_2026-08-19.md`,
`MISURE_CC_2026-08-19_A128-STANDBY-CENTRATURA.md` — sono **tutti e tre presenti**
nel riflesso; e **il referto A159 stesso vi e' comparso quattordici secondi dopo
essere stato scritto**.

⛔ **Il difetto era del MANDATO, non dell'esecutore:** A159 chiese una misura con
uno strumento che non la poteva vedere. CC dichiaro' il proprio limite nello
stesso referto — ⚠️ ma **un limite dichiarato a pagina tre non annulla una
conclusione data per certa a pagina uno**, ed e' la lezione che questo cartello
incide.

⛔ **Il file del referto A159 NON si corregge** — stessa forma di A64,
`LIBRO_MASTRO_QBEATS.md:352`: e' depositato e citato, la rettifica vive qui.

⚠️ **LIMITE DICHIARATO, e scade:** il referee ha verificato che il riflesso
riceve, non che sia **completo** file per file contro i 370 di `E:`. Nessuno puo'
citare questo capitolo per affermare che Drive sia una copia integrale.

---

### R-δ.7 — LA TESTA DI UN DOCUMENTO CITATO NON CRESCE MAI (ratificata Mauro 24/08/2026)

⛔ **REGOLA:** ciò che si accumula a ogni versione — riassunti, blocchi Delta, cappelli — va **IN CODA**, mai in testa. La testa di un documento che altri citano **non cresce mai**. Vale per tutti i canonici, **BOX3 compreso**.

**Perché, misurato:** un blocco aggiunto in testa sposta di N righe **tutto** il file, e con esso ogni citazione `FILE:riga` che altri documenti e il **codice di produzione** gli puntano contro. Misura del 24/08 su BOX5: **29 citazioni nude + 7 ancorate = 36**, distribuite su otto sedi — BUGS, LIBRO, SCALETTA e **cinque file `.swift`** (`SetlistRunner`, `LiveView`, `StandbyOverlayView`, `QLiveSession`, `QLiveShowDetailView`). Un solo blocco in testa le avrebbe rotte **tutte e ventinove** in un colpo.

⚠️ **Non è un'ipotesi: è già successo.** Il ticket `TD-box3-citazioni-nude-slittate` in `BUGS_QBEATS.md` nasce esattamente così — BOX3 V100 ha aggiunto 16 righe in testa e ha slittato 27 citazioni. **Stesso difetto, stesso tipo di file, seconda volta.** La regola esiste per non farne una terza.

⚠️ **La convenzione precedente NON era scritta:** cercata il 24/08 nei cinque canonici e nella Costituzione, rende **zero regole** sulla posizione — solo sedici intestazioni `Delta VN vs VN-1:`, che sono **istanze di un'abitudine**, non una prescrizione. Non si sta ribaltando una ratifica: se ne sta scrivendo una dove non ce n'era nessuna.

✅ **Il numero di versione in testa resta in testa**, e si aggiorna **dentro la riga**: sostituire una cifra non sposta nulla.

⛔ **I riassunti già in testa NON si spostano.** Muoverli costerebbe quanto aggiungerne uno. Si marca, non si riscrive — vedi la dichiarazione di transizione in coda a questo documento.

### R-δ.8 — UN ID È OCCUPATO QUANDO È ASSEGNATO A UN LAVORO (ratificata referee, approvata Mauro 26/08/2026)

⛔ **REGOLA:** un identificativo di mandato è **occupato** quando è **assegnato a un lavoro** — un referto, un congedo, un commit, una riga di canonico che lo attribuisce. **NON è occupato** quando compare **nominato come campione** dentro un documento che ne sta verificando la disponibilità.

**Perché:** il cancello ID esiste per impedire che **due lavori diversi portino lo stesso numero**. Una citazione dentro una tabella di sonda non è un secondo lavoro: non ha artefatti, non ha commit, non ha attribuzione. Trattarla come occupazione brucia numeri senza proteggere nulla.

✅ **Precedente misurato, e distinzione operativa:** A213 e A214 erano occupati da **referti veri** — bruciati, correttamente. A218 compariva **una volta sola**, dentro la tabella di controllo del congedo del 25/08, senza alcun lavoro attaccato: **libero**, e infatti è stato usato.

⚠️ **La sonda non distingue da sola.** Rende un numero; è **chi legge** a stabilire se quell'occorrenza è un'assegnazione o una citazione. ⛔ **Un `1` non chiude il cancello: obbliga ad aprire il file e guardare cosa c'è su quella riga.**

### R-δ.9 — IL DOCUMENTO CHE NOMINA UN CAMPIONE LO CONSUMA (rilievo CC, ratificata referee 26/08/2026)

⛔ **REGOLA:** i numeri **candidati** non si scrivono per esteso nei documenti. **Si nomina solo quello assegnato.**

**Perché, misurato:** il congedo del 25/08 dichiarò in tabella un ID «secondo campione» a `0 / 0 / 0`, e **con quella riga lo rese `1`**. La misura era vera nell'istante in cui fu presa e **falsa nell'istante in cui fu pubblicata**: il documento ha invalidato la propria misura nell'atto di scriverla.

⇒ **Come si scrive un cancello ID senza consumarlo:** si riporta la tabella del solo ID **preso**, più i **controlli positivi** — che sono ID **già occupati**, quindi nominarli non costa nulla. I candidati scartati si descrivono **per relazione** («quello immediatamente precedente»), mai per cifra.

⚠️ **Faccia generale della regola:** un documento che descrive il proprio stato **lo altera**. Vale per il conteggio dei non tracciati (un congedo si conta di meno finché non si deposita) e per le stringhe di un controllo d'integrità (la nota che spiega un conteggio entra nel conteggio). ⇒ **Le misure di un documento si dichiarano come scattate PRIMA del suo deposito, e l'auto-test si misura sull'ULTIMA stesura, mai sulla penultima.**

### R-δ.10 — LA GAMBA CONTENUTO DELLA SONDA ID ESCLUDE `DESIGN/` (misurata referee 26/08/2026)

⛔ **REGOLA:** la gamba **CONTENUTO** del cancello ID gira con `-- ':!DESIGN'`. La gamba **NOME** non ha bisogno dell'esclusione.

**Perché, misurato:** la stringa `A219` compare **una sola volta** in tutto il repo, e non è un identificativo: è una **sottostringa dentro il base64 di un font woff2** in `DESIGN/QLive_Nav/2026-07-09_standalone_b23dfc78.html`. Una sonda ingenua dichiara quell'ID **occupato** e lo brucia.

⚠️ **È una polarità NUOVA rispetto a quanto già agli atti: un falso-UNO, non un falso-zero.** Le forme censite in casa producono un **vuoto** che sembra un fatto; questa produce un **riscontro** che sembra un fatto. ⛔ **Non rinumerare le serie esistenti su questa riga:** la classificazione tassonomica non è decisa qui.

✅ **Corollario operativo:** un ID che risulta pulito **solo grazie all'esclusione** è un ID che qualcun altro dichiarerà occupato. **Quando è possibile, si prende quello pulito in ENTRAMBE le letture.**

## Backlog — feature da implementare

| # | Feature | Fase | Priorità | Specs CD |
|---|---|---|---|---|
| F2.1 | Splash animato + bivio Q-STAGE/LIVE | 2 | 🔴 | ✅ |
| F2.2 | Navigazione principale | 2 | 🔴 | ✅ |
| F2.3 | Selezione Setlist | 2 | 🔴 | ⏳ |
| F2.4 | Q-STAGE: libreria canzoni | 2 | 🔴 | ⏳ |
| F2.5 | Q-STAGE: editor canzone | 2 | 🔴 | ⏳ |
| F2.6 | Q-STAGE: libreria backtrack | 2 | 🟡 | ⏳ |
| F2.7 | Q-STAGE: gestione setlist | 2 | 🔴 | ⏳ |
| ~~Task D~~ | ~~`scheduleBPMChange` broadcast su Link~~ | ✅ CHIUSO V53 | — | — |
| ~~L1.b~~ | ~~Multi-section setlist — wiring Layer 3~~ | ✅ CHIUSO V62 + TD#41 v2 commit `dc1da0b` | — | — |
| ~~#23~~ | ~~Refactor font Vista LIVE responsive~~ | ✅ CHIUSO V63 commit `8a5432b` (V23) | — | — |
| **#43 (V63)** | **FineSetlistView opacity 0.95→1.0** | **6 (cleanup)** | 🟡 | — |
| F3.x | Vista LIVE — stati completi (Standby, Fine setlist, Swipe canzone) | 3 | 🔴 | ✅ |
| F4.x | Vista LISTA — completa | 4 | 🔴 | ✅ |
| F5.6 | Metronomo adattivo (aubio) | 5 | 🟡 | ✅ doc B7 |
| F6 | MIDI Learn UI completa | 6 | 🟡 | — |
| UX-1 | Banner post-VoIP | 3+ | 🟡 | — |
| UX-9 | Modalità Vista selezionabile | 2 | 🔴 | ✅ |
| UX-10 | Swipe orizzontale canzoni | 2 | 🟡 | ✅ |
| UX-11 | BPM swipe (solo senza backtrack) | 2 | 🟡 | ✅ (long press ratificato 09/05) |
| **CD-1** | **Schermata iniziale Vista LIVE "standby vestito"** (nome setlist + canzone, tap-anywhere start) | 3 | 🟡 | ⏳ raccolto V63 |
| **CD-2** | **Perimetro rosso sfumato pulsante su standby tra canzoni** | 3 | 🟡 | ⏳ raccolto V63 |
| **CD-3** | **Bottone "Ricomincia setlist" a fine setlist** (UX live) | 3 | 🟡 | ⏳ raccolto V63 |
| UX-12 | Scegliere nei Dettagli, a canzone ferma, da quale canzone partire (Fase 6 del piano a fasi del 19/11; LIBRO v98, riga `2026-11-19` «SCEGLIERE NEI DETTAGLI, A CANZONE FERMA, DA QUALE CANZONE PARTIRE: NELLE COSE DA FARE.») | — | da decidere (Mauro) | ⏳ |
| UX-13 | Il segno di «attesa» nei momenti in cui l'app aspetta, per CD (Fase 6 del piano a fasi del 19/11, nel brief del player di Direttore e Follower; LIBRO v98, riga `2026-11-19` «NEL SOLO, DOPO UN INCIAMPO DEL SUONO, IL CLICK RIENTRA SULL'«UNO» (LA «A»); E IL SEGNO DI «ATTESA»…») | — | da decidere (Mauro) | ⏳ |

**Schermate CD mancanti (bloccano CC):** Selezione Setlist · Lista Canzoni · Editor Canzone · Lista/Editor Setlist · Libreria Backtrack · Settings completi · CD-1/CD-2/CD-3 backlog raccolto. ⚠️ **Marcatura 25/11/2026 (A439):** la colonna «Fase» della tabella qui sopra è di una tabella di marcia di prima del piano a fasi: non sono le fasi del piano. Lo stato e la fase del piano di ogni riga della tabella sono in RICONCILIAZIONE_REFEREE_A439_FASE-0_2026-11-25 (documento del referee in HANDOFF, 104414 B, sha256 `f695c34d14353110364f0adcf531e1a04b92679fdcdd60528c9203a8a3fe8d59`), par. 4-bis [R]: 7 fatte, 1 superata (CD-3), 16 aperte (le schermate di Q-Stage e il metronomo adattivo nella Fase 10, la MIDI Learn fuori dal Debug nella Fase 9, le altre nella Fase 6, pezzi 1 e 3). Di questa riga: Selezione Setlist è fatta (è Q-Live › Shows); Lista Canzoni, Editor Canzone, Lista/Editor Setlist e Libreria Backtrack sono Q-Stage, Fase 10; Settings completi va con `SettingsView — unico ingresso dietro #if DEBUG` (dominio «CC (ingresso) + CD (disegno fronte Settings)»), Fase 9; CD-1, CD-2 e CD-3 sono nella tabella (decisione del referee).

---

## Decisioni UX 09/05/2026 — Ratificate

(invariate da V22)

---

## Decisioni V22 — Ratificate 12/05/2026 sera tardi

(invariate da V22, ma vedi correzione baseline V23 sotto)

---

## Decisioni V23 — Ratificate 18/05/2026 mattina

| Voce | Decisione |
|---|---|
| **Baseline scaling corretta** | iPhone 13 portrait = **390pt** (misurato empiricamente, NON 430pt come V22 dichiarava). Tutte le percentuali pre-calcolate di V22 sono state sostituite con il pattern `pt * scaleFactor` (V23). |
| **Pattern `pt_originale * scaleFactor`** | Sostituisce le percentuali pre-calcolate di V22. La pt originale del design resta visibile nel codice (es. `size: 28 * scaleFactor`), facilitando cross-reference con le specifiche tipografiche. Unica fonte di verità del denominatore (`390` calcolato una volta in `LiveView`). |
| **Propagazione `scaleFactor` esplicita** | Da `LiveView` a tutti i sub-View che ne hanno bisogno (via parametro `CGFloat`). ButtonStyle riceve all'init (NO cattura ambiente). Sub-component nested ricevono propagazione esplicita (NO cattura implicita). |
| **Spacing/padding/frame in pt assoluti** | V22 aveva soglia 20pt per spacing. V23 estende: `frame(width:height:)` di bottoni icona (`34×34`) e bottoni overlay (`height: 56`) restano in pt assoluti — sono dimensioni hit-target/touch, non visuali. |
| **Validazione empirica** | iPhone 13 portrait: `scaleFactor = 390/390 = 1.0` → layout pixel-identico al pre-refactor. iPad pre-2018 portrait (768pt): `scaleFactor ≈ 1.97` → proporzionato. Test verde 18/05/2026. |

---

## Cambio open per ratifica (da V19, invariato)

**Proporzioni layout Vista LIVE** — proposta in attesa di test su device con sessione live attiva e contenuti reali. Vedi V19 per dettagli.

---

## MODELLO DI SINCRONIZZAZIONE — «GLI SCAFFALI» (ratificato Mauro 23/08/2026, riconfermato 24/08)

⛔ **Sede unica del modello.** Le parole sono di Mauro; qui sono messe nella forma di casa, non riformulate.

**D1 · LA TABELLA.** Quando una canzone parte si costruisce la sua tabella: **uno scaffale per ogni battito**. Ogni scaffale dichiara **sezione, battuta, quale battito, se accentato**.

**D2 · UN NUMERO SOLO.** Il motore consegna **UN numero**. La grafica va a quello scaffale e disegna. **Non converte, non divide, non conta: legge.**

**D3 · DOVE STA IL TRADUTTORE.** Il traduttore sta **nello SHOW**, mai nel motore audio. Il motore **non sa cosa sia una canzone e non deve saperlo**.

**D4 · L'ENTITÀ.** Ogni canzone è un'entità a sé, con o senza pausa prima di lei. «Una canzone vive e muore dentro se stessa» — parole di Mauro.

**D5 · COSA SIGNIFICA IL NUMERO.** È sempre «a che battito di **QUESTA** canzone siamo», mai «da quanto suona il motore».

**D6 · CHI CONTA E CHI SOTTRAE.** Il motore **conta e basta**; lo Show **sottrae**. Il motore **non azzera mai niente mentre suona**.

**D7 · DA DOVE COMINCIA.** La numerazione comincia al **PRIMO battito prodotto, conto alla rovescia COMPRESO**. Gli scaffali del conto alla rovescia **dicono «conto alla rovescia»**.

**D8 · L'ATTACCA FRA CANZONI.** 1→250, poi 1→180, **niente in mezzo**. All'orecchio un blocco unico, **sullo schermo due canzoni**. Pausa o non pausa **si decide in Q-Stage, mai dal vivo**. ⚠️ **Oggi l'attacca NON esiste, e la casella nemmeno.**

**D9 · IL CONTO ALLA ROVESCIA — FORMA.** Tre valori: **Off · 1 battuta · 2 battute**. Velocità e metrica **dalla PRIMA SEZIONE della canzone**: 100 BPM in 3/4 → **3-2-1**; 115 BPM in 4/4 → **4-3-2-1**. **Deve chiudersi esattamente sul battito 1 della musica.** ⚠️ **MARCATURA 04/10/2026 (A390):** al Resume dopo lo Stop, con «Off», una battuta comunque (Mauro, 04/10, chat del referee [R]: «si si fallo cmq»); con «1 bar» o «2 bars» come impostato. LIBRO, riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC».

⛔ **MARCATURA 30/08/2026 (A290) — D9 CAMBIA SU UNA GAMBA SOLA, RATIFICATA DA MAURO. Zero parole riscritte sopra: si marca.** La riga di D9 resta agli atti come fu ratificata il 23/08. **Velocità e metrica NON si prendono più «dalla PRIMA SEZIONE della canzone», ma DALLA SEZIONE CHE IL CONTO INTRODUCE.** ✅ **All'inizio della canzone la sezione introdotta È la prima** ⇒ comportamento invariato, e **i due esempi già incisi sopra restano veri parola per parola**. ⚠️ **A metà show la sezione introdotta è quella da cui si riparte**, e lì la regola vecchia sbaglierebbe velocità e numero di click. **Esempi di Mauro, verbatim:** sezione che suonerà a 90 BPM in 3/4 → count-in **3-2-1** a 90; sezione che suonerà a 130 BPM in 4/4 → count-in **4-3-2-1** a 130. ⛔ **Le altre due gambe di D9 sono INTATTE:** i tre valori (**Off · 1 battuta · 2 battute**) e la chiusura esatta sul battito 1 della musica. 🚨 **LA SEDE NON È UNICA — misurato il 30/08, e la «sede unica» di r.920 vale per l'ETICHETTA, non per il CONTENUTO.** La stessa regola vive, senza l'etichetta `D9`, in `BOX5_QBEATS.md:573` (invariante Layer 3, marcato nello stesso giro) e in `LIBRO_MASTRO_QBEATS.md:366` (sotto l'intervallo «D8-D10», marcato nello stesso giro). 🚨 **SONDA CIECA ALL'ETICHETTA — è il difetto che ha tenuto nascoste le altre due sedi per giorni, e si scrive qui perché qui ci arriva chi cerca.** La regola era **irreperibile per ETICHETTA e reperibile solo per CONTENUTO**: `grep 'D9' LIBRO_MASTRO_QBEATS.md` rende **ZERO** — e lo zero è vero, non cecità, perché sullo stesso file `D1` rende **13** righe e `D8` ne rende **2**. Su `BOX5:573` l'etichetta non compare affatto. ⇒ La sonda che le smaschera cerca il **contenuto**: `grep -n 'PRIMA SEZIONE' *.md`. È la polarità **P2** della tassonomia — fatto che sembra vuoto. ⛔ **REGOLA CHE NE ESCE: prima di cambiare una decisione ETICHETTATA, cercarla anche per CONTENUTO — l'etichetta prova dove la decisione è NATA, non dove RISIEDE.** 🚨 **NON COSTRUIBILE OGGI, misurato a HEAD `da7deb03c491f71a684207aad10f842837c3738a`:** `startCountIn(for section: String?)` (`ios_app/QBeats/AudioEngine.swift:1617-1619`) **scarta il parametro `section`** e chiama `start()` — il corpo intero è una riga. ⇒ La sezione non arriva al conto nemmeno oggi, e D9 nuova e D9 vecchia sono **ugualmente non onorate**.

**D10 · IL CONTO ALLA ROVESCIA — NATURA.** È **parte della canzone, non un prefisso**. Ce l'hanno **tutti i dispositivi** e lo producono **uguale**.

⚠️ **Stato a HEAD `8ee5485`, misurato 24/08: il conto alla rovescia è ROVESCIATO rispetto a D9/D10.** Due difetti distinti, agli atti in `BUGS_QBEATS.md`: `TD-countin-rovesciato` e `TD-countin-impostazione-non-letta`.

### D17 — LE SCALETTE IDENTICHE (ratificata Mauro 24/08/2026)

**Le scalette devono essere identiche su tutti i dispositivi, e oggi niente lo verifica.**

⚠️ **Il difetto è ATTIVO ADESSO, non lo introduce l'attacca.** Il passaggio sezione→sezione è **senza interruzione** e **ogni dispositivo decide quando farlo contando la PROPRIA copia**; se due copie divergono **gli schermi si sfasano mentre il click resta insieme**, senza errore né avviso. **L'attacca non crea il problema: toglie la rete di sicurezza**, cioè lo stop di fine canzone che oggi rimette tutti d'accordo.

⛔ **Senza un canale fra i dispositivi la garanzia non esiste** — misurato sull'header LinkKit: Link trasporta **il tempo**; il nome del dispositivo si scrive in `Info.plist`, **non è impostabile a comando e non è leggibile dagli altri peer**.

**QUATTRO MISURE, TUTTE DICHIARATE PROVVISORIE:**
- **(a)** impronta della scaletta calcolata **in locale**, mostrata **IN FORMA DI PAROLE**, non di codice esadecimale;
- **(b)** mostrata **dove il musicista sta già guardando prima di partire**, mai in un menù impostazioni;
- **(c)** condividere una scaletta dev'essere **UN GESTO UNICO** fra dispositivi, non un caricamento manuale su ognuno;
- **(d)** impronta **stabile nel tempo**, così un cambiamento si nota da solo senza confronto.

⚠️ **Si sostituiscono quando arriva il protocollo Q-BEATS.**

⛔ **Misurato a HEAD `8ee5485`, 24/08: nessun meccanismo di verifica identità esiste.** L'unico riscontro su «hash» nel codice è `ios_app/QBeats/Models/TimeSignature.swift:11`, che è `Hashable` di Swift — **falso amico**, altra materia.

---

## TASSONOMIA DEI DIFETTI DI MISURA — sede unica (raccolta A224, 26/08/2026)

⛔ **QUESTA TASSONOMIA NON NUMERA, E L'ASSENZA DI NUMERI È LA REGOLA, NON UNA
DIMENTICANZA.** Gli ordinali sono esattamente ciò che ha prodotto il disordine
che questa sede raccoglie: al 26/08/2026 esistevano **tre «sesta» diverse**, in
tre documenti, riferite a **tre difetti differenti**, e **due erano tracciate in
git**. Nessuna delle tre sapeva delle altre. ⇒ **Ogni difetto ha un NOME e un
INDIRIZZO. Chi ne aggiunge uno gli dà un nome, mai un numero.**

⛔ **Le voci già incise altrove NON sono riscritte né rinumerate.** Restano dove
sono, con i loro ordinali storici, e qui si citano **per indirizzo**. Questa sede
**raccoglie**: non sostituisce, non corregge, non rinumera.

### Le tre polarità — si classifica per ciò che l'esito fa CREDERE, non per lo strumento

| polarità | la sonda dice… | mentre in realtà… |
|---|---|---|
| **P1 — IL VUOTO CHE SEMBRA UN FATTO** | «zero» | la sonda **non ha risposto affatto**: la domanda non è arrivata, o l'output non è mai stato stampato |
| **P2 — IL FATTO CHE SEMBRA UN VUOTO** | «zero» | l'oggetto **c'è**, in una forma che quella sonda non conta |
| **P3 — IL TUTTO CHE SEMBRA UNA PARTE** | un numero **plausibile** | quel numero è **il totale**: il filtro non ha filtrato niente |
| **P4 — LA DIFFERENZA CHE NON C'È** | «diversi» | i due oggetti sono **identici**: la sonda ha confrontato **anche ciò che non doveva** |
| **P5 — LA FORMA PERSA CHE ERA IL DATO** | i valori **giusti** | la sonda ha **tolto la parte che decide**: i numeri tornano, la struttura no |

⚠️ **P4 e P5 sono state aggiunte il 07/09/2026 (mandato A328), e NON stanno dentro le prime tre: le tre incise rendono tutte o «zero» o un numero plausibile — P4 rende un VERDETTO («diversi») e P5 rende i valori GIUSTI.** Si identificano **per polarità, non per numero**, secondo la regola già incisa in `LIBRO_MASTRO_QBEATS.md:352`: una polarità nuova non si forza dentro un ordinale esistente. 🚨 **P5 è la più pericolosa delle cinque, ed è quella che per prima non era stata elencata:** le altre quattro rendono un numero sbagliato, P5 rende **numeri giusti in una forma mutilata**, quindi non insospettisce. ⇒ **Distinzione verbatim, rilievo di CC (A326): «Un falso zero sembra niente e ti rende prudente; una forma storpiata sembra un dato e ti rende sicuro.»**

⚠️ **P1 e P2 rendono entrambe zero, e si distinguono SOLO col controllo
positivo.** ⛔ **P3 è la più pericolosa delle tre, e per una ragione strutturale:
non rende zero — rende un numero che sembra una misura.** Nessun controllo
positivo sull'esistenza dell'oggetto la smaschera, perché l'oggetto c'è e la
sonda risponde. **La smaschera solo la quadratura: la somma delle classi deve
tornare col totale.**

🚨 **REGOLA GENERALE, 30/08/2026 (A287) — ALLARGA LA REGOLA DELLE STRINGHE DI CONTROLLO NATA DAI QUATTRO FALSI ALLARMI, e vale per OGNI sonda:**
**una sonda che rende zero non prova NULLA finche' non l'hai vista rendere
diverso da zero su un caso noto.** ⛔ Non basta che *un'altra* sonda veda
qualcosa: dev'essere **quella sonda**, sullo **stesso tipo di oggetto**.
⚠️ **Tre casi in un giorno solo, il 30/08, e il filo comune e' uno:
le sonde cedono sui caratteri non-ASCII.** (a) `grep -o $'\u2019'` ha reso **0**
su un file che ne conteneva **16** — smascherato solo perche' il conteggio
degli apostrofi dritti cresceva di **+6** invece che di decine; (b) una sonda
sui `.md` in radice ha **perso un file** il cui nome contiene un trattino
lungo, che git quota; (c) il referee ha costruito un file di controllo che
**non conteneva i caratteri che credeva**, e ne ha concluso che la sonda
funzionasse. ⇒ **Il controllo positivo va costruito misurandolo, non
assumendolo: un file di prova va prima verificato che contenga davvero
cio' che deve contenere.**

🚨 **LA REGOLA SI ALLARGA DI UNA GAMBA, 31/08/2026 (A293) — UNO ZERO INATTESO NON PROVA SOLO CHE LA SONDA SIA CIECA: PUÒ PROVARE CHE IL BERSAGLIO NON ESISTA PIÙ.** Misurato durante la scrittura di questo stesso giro (A292): uno script Python scriveva un canonico con `open(P, "wb").write(t.encode("utf-8"))`. **`open(P, "wb")` apre e TRONCA il file PRIMA che `encode()` possa sollevare** — su una coppia surrogata mal formata, `encode()` ha sollevato DOPO l'apertura, e il risultato è stato un canonico a **ZERO BYTE**. Lo stesso schema viveva anche negli script di scrittura di `BOX5` e di `LIBRO_MASTRO`: **sopravvissuto solo perché quei due testi non contenevano surrogati** — non per una proprietà del metodo, per un caso. ⚠️ **La parte che vale davvero, e la ragione per cui questa voce vive QUI e non in un capitolo sulle scritture:** il controllo eseguito subito dopo cercava una parola dentro il file e ha reso **zero**. **Quello zero è stato letto come «il frammento non c'è» invece che come «il file non c'è»** — un P1 vestito da P2, o viceversa: la sonda non era cieca, il bersaglio era **distrutto**. Scoperto due passi dopo, misurando i byte del file anziché il contenuto di una parola. ⇒ **REGOLA ESTESA: uno zero inatteso obbliga a verificare che il BERSAGLIO ESISTA — dimensione, byte totali — PRIMA di leggere lo zero come assenza del frammento cercato.** Vedere che la sonda risponde su un caso noto (il controllo positivo già in regola) non basta quando il caso noto stesso potrebbe essere sparito: il controllo positivo prova che la sonda VEDE, non che il file **c'è**. ✅ **Il rimedio, perché è la parte riusabile:** **codificare PRIMA di aprire** — `dati = t.encode("utf-8")` come riga a sé, e solo se non solleva si apre il file in scrittura — e **rifiutare scritture sospettosamente corte** (un canonico di centinaia di migliaia di byte che ne scriverebbe poche migliaia è quasi certamente un troncamento, non un contenuto).

### Le voci

| nome | polarità | causa meccanica | come si smaschera | dove è già inciso |
|---|---|---|---|---|
| **TRONCAMENTO DA `&&`** | P1 | `grep X && echo "positivo" && grep -c Y` — `grep` esce **1** su nessuna corrispondenza e la catena si spezza: **il controllo positivo non viene stampato proprio quando servirebbe** | separare le sonde con `;`, **mai** con `&&` | `LIBRO_MASTRO_QBEATS.md:323` (30/07/2026, «SESTA FORMA DI FALSO-NEGATIVO») |
| **STDERR SOFFOCATO** | P1 | `2>/dev/null` su un comando che l'ambiente **rifiuta**: `--jq` su un errore rende stringa vuota, e la variabile vuota diventa «ASSENTE» | ⛔ **mai `2>/dev/null` su una sonda il cui esito finisce in un referto**; un risultato **vuoto** e un comando **rifiutato** devono restare distinguibili | `HANDOFF/CONGEDO_CC_2026-08-26_A220.md` §1.2 (righe 105-126) e §8 (riga 350) |
| **RIGHE INVECE DI OCCORRENZE** | P2 | `grep` conta **RIGHE**, non occorrenze: una stringa spezzata da un a-capo **non esiste** per `grep`, e su un documento mandato a capo a 76 colonne ogni frase lunga può nascondersi in mezzo | contare sul **testo appiattito** (`tr '\n' ' '`), oppure scegliere stringhe **copiate da una riga sola** | `HANDOFF/CONGEDO_CC_2026-08-26_A220.md:439` («sesta faccia») |
| **PATTERN DEGENERE** | P3 | `grep -c $'\r'` su un file **senza CR** rende **il numero totale delle righe**, non zero: il pattern matcha ogni riga. ⚠️ Anche la forma ancorata `$'\r$'` mente allo stesso modo  ⛔ **MARCATURA 07/09/2026 (mandato A328) — LO STESSO COMANDO PRODUCE ENTRAMBE LE POLARITÀ. Zero parole riscritte sopra: si marca.** Questa voce è incisa **P3** sulla base di `LIBRO_MASTRO_QBEATS.md:352`, e là rendeva il **totale delle righe**. Il 07/09 lo stesso comando si è presentato con la polarità **OPPOSTA**: ha reso **0** dove doveva rendere **221** — il congedo `HANDOFF/CONGEDO_CC_2026-09-07_A323-TRAPPOLE-DEGLI-STRUMENTI-E-TRE-PREMESSE-FALSE.md`, 221 righe e CR **0** contati sui byte — perché il pattern arrivava **rotto** e non matchava nulla, con uscita non-zero. ⇒ **L'esito «0» non era una prova**, anche se la conclusione che se ne trasse («CR 0») era per altra via **vera**. ⇒ La regola che regge non è «diffida del totale», è quella già scritta accanto: **i CR si contano SUI BYTE, mai con `grep`**, qualunque numero il filtro renda. | confrontare l'esito col **totale** delle righe: se coincide, il filtro non ha filtrato | `LIBRO_MASTRO_QBEATS.md:352` (06/08/2026, «FALSO-*POSITIVO* DA FILTRO — PRIMA DELLA SUA SERIE») |
| **PARAMETRO IGNORATO IN SILENZIO** | P3 | l'API di GitHub Actions accetta parametri **sconosciuti senza errore** e li **scarta**: `?conclusion=success` non filtra nulla e la risposta rende l'insieme intero | **quadratura**: enumerare le classi e verificare che la somma torni col totale non filtrato ⚠️ **QUALIFICA 02/09/2026 (ratificata Mauro):** la quadratura è **necessaria e non sufficiente** — **un totale che torna non prova l'insieme.** Somme uguali si ottengono anche da insiemi diversi: la quadratura smaschera il filtro che non ha filtrato, ma non garantisce né che le classi enumerate siano quelle giuste né che siano tutte. ⇒ **Chi quadra dichiara SU QUALI CLASSI ha quadrato**, o il totale che torna è solo un numero che rassicura. | **misurato qui il 26/08/2026 — prima incisione** |
| **POSITIVO DI FORMA SBAGLIATA** | P2 | la sonda ha un controllo positivo, **e il positivo non è della stessa forma dell'oggetto cercato** ⇒ il positivo vede, la sonda no, e lo zero passa per misura. Due casi misurati il 29/08: **(1)** `= SetlistRunner(` rende zero perché il runner nasce nella forma `install(SetlistRunner(` — il positivo era un'altra costruzione, non un'altra *forma* di costruzione; **(2)** cercare un pannello per **modificatore di sistema** (`confirmationDialog` · `.alert(` · `.sheet(`) in un'app che i pannelli **li disegna a mano** (`ZStack` + velo) — il positivo era un modificatore, l'oggetto è una vista | **il positivo si sceglie nella STESSA FORMA di ciò che si cerca**, non nella stessa famiglia: se cerchi una stringa di UI, il positivo è una stringa di UI che sai esistere; se cerchi una vista fatta a mano, il positivo è una vista fatta a mano | **misurato qui il 29/08/2026 (A258, A260) — prima incisione** |
| **ASSENZA DALLA PROPRIA VISTA** | P2 | l'osservatore **non può vedere** il supporto dove l'oggetto vive, e legge il proprio zero come inesistenza. Non è una sonda mal scritta: è una sonda **giusta puntata dove l'oggetto non è**. Tre occorrenze: `git log --grep` su ID **mai committati** (rende zero per costruzione, ed è stato usato come controllo positivo) · `git grep` sugli **untracked** · un mount che espone «Il mio Drive» e **non** «Il mio computer», dove vive il riflesso  ⛔ **MARCATURA 07/09/2026 (mandato A328) — QUARTA OCCORRENZA, ed è del REFEREE. Zero parole riscritte sopra: si marca.** ⚠️ **La linea non è disco / non-disco: è TRACCIATO / UNTRACKED.** Il referee **misura** ciò che è tracciato e lo dichiara come misura, con l'ancora al commit; sull'**untracked** è cieco **per costruzione**, e da lì non può distinguere «non esiste» da «non lo vedo». **Caso del 07/09:** il §0 del mandato A325 dichiarava «A326 NON è mai stato emesso: è rumore di chat» mentre il referto `HANDOFF/MISURE_CC_2026-09-07_A326-SWIPE-FINE-SCALETTA.md` era depositato **su due dischi da tre ore** (14.176 byte, sha256 `d1c413f6a7c73c7f9da498da8cf1959a5bf39ab8a5b5bfd5c8e909c2fd61ead7`). ⇒ **Forma obbligata: «per quanto ne so», mai «non esiste»** — e CC, davanti a due mandati che si smentiscono, **si ferma** invece di scegliere quale vinca. ⚠️ **La regola di processo referee↔CC che ne discende NON vive qui:** è cross-team, la sua sede è `LIBRO_MASTRO_QBEATS.md` Sezione 2, e **la ratifica Mauro** — al 07/09 è **proposta, non ratificata**. | **dichiarare «invisibile da qui», MAI «non esiste»**, e nominare il supporto che non si è potuto interrogare. Un secondo supporto, o un secondo osservatore, prima di concludere | **§7 della Costituzione** (`FILE.MD/QBEATS_SYSTEM_PROMPT_V5_21_06_2026.md`) ne porta la METÀ SIMMETRICA («niente fonte verificabile, non entra»); questa è **la metà mancante** — vedi la nota sotto ⚠️ **MARCATURA 15/11/2026 (A434):** la Costituzione vigente è la V6, `FILE.MD/QBEATS_SYSTEM_PROMPT_V6_10_11_2026.md` (LIBRO, riga `2026-11-10` «LA COSTITUZIONE V6…»); il suo §7 è quello della V5, con in più che una riga citata porta sempre `@ <commit a 40>`. |

| **SONDA CIECA AI CARATTERI NON-ASCII** | P2 | la sonda e' costruita con una forma che l'ambiente **non interpreta**: `grep -o $'\u2019'` non e' supportata da ogni shell e cerca la **stringa letterale**, rendendo zero **ovunque**; oppure il bersaglio contiene un carattere che lo strumento **quota o riscrive** (git quota i nomi con trattino lungo, em-dash, accenti) e il filtro successivo lo perde. ⚠️ Rende zero **su tutte le gambe insieme**, quindi non c'e' una gamba discorde che insospettisca | ⛔ **si vede rendere la sonda diversa da zero su un caso noto, PRIMA di fidarsene** — e il caso noto va **misurato**, non assunto (il file di prova puo' non contenere cio' che si crede). Per i codepoint: contarli con uno strumento che legga davvero l'UTF-8, non col pattern di shell. Controprova d'appoggio: se una sonda **complementare** cresce molto meno del previsto, la prima sta mentendo | 30/08/2026 (A287) — tre casi in un giorno: apostrofi curvi, `.md` in radice perso per il trattino lungo, file di controllo del referee senza i caratteri attesi |
| **GRAFIA CHE LA SONDA NON CONTA** | P2 | il glob di `git branch --list` è **sensibile alle maiuscole**, e in questo progetto lo stesso ID vive in **due grafie**: i rami lo portano **minuscolo** (`build-check/a320-endshow-scratch`), mentre file, messaggi di commit e referti lo portano **maiuscolo**. Misurato 07/09/2026 (git 2.55.0): `--list "*A320*"` rende **0** · `--list "*a320*"` rende **2** · `--list -i "*A320*"` rende **2**, e il ramo esiste anche su `origin` | ⛔ **`-i` sempre**, su ogni gamba di ricerca di un ID. ⚠️ **La sonda scritta in A321 per chiudere «occupato che sembra libero» lo RIAPRIVA identico dentro la toppa stessa:** la quinta gamba fu incisa come `git branch -a --list` **senza `-i`**, e su un ID maiuscolo rende zero mentre il ramo c'è. ⇒ Una toppa va provata **sul caso che l'ha motivata**, non solo sul caso nuovo | 07/09/2026 (mandati A325/A326) — reperto di CC in apertura di sessione, sulla quinta gamba nata in A321 |
| **IMPRONTA CONTRO IMPRONTA SU FACCE DIVERSE** | P4 | `sha256` del **disco** confrontato con `sha256` del **blob** su un file sorgente rende `DIVERGE` **anche a contenuto identico**, perché confronta anche i **fine-riga**: il disco è CRLF, il blob è LF. Misurato 07/09/2026 (A327) su **tre file su tre**: `FineSetlistView.swift` CR **58** · `LiveView.swift` CR **775** · `TransportView.swift` CR **145**, e in ogni caso **righe disco = righe blob** — firma esatta di un file CRLF, un `0x0D` per riga. ⚠️ Letto alla lettera inviterebbe a **buttare la misura giusta** | ⛔ **mai** confrontare le due facce grezze. **Normalizzare i fine-riga su entrambe** prima dell'impronta; **più una via indipendente**: `git status` e `git diff` sul percorso, che rendono **0** quando l'albero è pulito. Controprova aritmetica: **`byte_disco − byte_blob` deve valere il numero di righe** | 07/09/2026 (A327) — `HANDOFF/MISURE_CC_2026-09-07_A327-APPENDICE-A326.md` §3 |
| **FORMA STORPIATA DALLO STRUMENTO** | P5 | uno strumento di presentazione **rimuove una parte del dato** mentre riporta il resto correttamente: un `awk` di rinumerazione che **azzera l'indentazione** rende tutte le righe giuste e tutti i numeri di riga giusti, e mangia gli **spazi iniziali**. Misurato 07/09/2026 (A326) su `ios_app/QBeats/UI/Live/LiveView.swift`, dove **l'indentazione ERA la risposta**: decide se `.gesture(` pende dal **padre** o dal **fratello**. 🚨 Fidandosene, la risposta al mandato sarebbe stata **SÌ invece di NO** | ⛔ leggere in **forma fedele** — `cat -n`, o `sed` senza post-trattamento — **ogni volta che la struttura È il dato**: annidamento, indentazione, ordine, allineamento, colonne. ⚠️ Il sospetto non arriva dal numero, che è giusto: arriva dal **chiedersi che cosa lo strumento abbia potuto togliere** | 07/09/2026 (A326) — `HANDOFF/MISURE_CC_2026-09-07_A326-SWIPE-FINE-SCALETTA.md` §9 |

### La voce nuova, misurata alla fonte prima di inciderla

**[M]** Sul workflow `iOS Signed Build` (id `257042728`), a parità di istante:

    ?status=success              -> 582      corretto
    ?status=failure              ->  63      corretto
    ?status=cancelled            ->   1      corretto
    ?conclusion=success          -> 646      = IL TOTALE
    ?conclusion=failure          -> 646      = IL TOTALE
    ?zzzparametroinventato=xyz   -> 646      = IL TOTALE
    (nessun filtro)              -> 646
    enumerazione: 582 success + 63 failure + 1 cancelled = 646  ✅ quadra

⇒ **[M] La causa è dimostrata, non supposta:** un parametro **inventato di sana
pianta** rende lo stesso numero di `conclusion` ⇒ `conclusion` **non esiste** in
questo endpoint, e ciò che non esiste **viene scartato senza dirlo**. Il
parametro valido è `status`, che accetta anche i valori di conclusione.
⛔ **Un filtro sbagliato non fallisce: rende TUTTO.**

### La metà mancante del §7 — dove va incisa, e perché NON è stata incisa là (A260, 29/08/2026)

**Il §7 della Costituzione** (`FILE.MD/QBEATS_SYSTEM_PROMPT_V5_21_06_2026.md`, «FONTE O NIENTE») governa **una direzione sola**: cosa fare quando **non trovi la fonte di un claim** — «in assenza di fonte verificabile il default è rimuovere o formulare in modo generico». ⚠️ **MARCATURA 15/11/2026 (A434):** la Costituzione vigente è la V6, `FILE.MD/QBEATS_SYSTEM_PROMPT_V6_10_11_2026.md` (LIBRO, riga `2026-11-10` «LA COSTITUZIONE V6…»); il suo §7 è quello della V5, con in più che una riga citata porta sempre `@ <commit a 40>`.

⛔ **Non dice nulla del caso simmetrico, che è quello che ci è costato caro tre volte il 29/08:** quando **tu non puoi vedere** il supporto su cui l'oggetto vive. Lì il default del §7 non si applica — non stai attribuendo un valore a una libreria: **stai leggendo il tuo stesso zero come un fatto sul mondo.**

⇒ **La regola, in una riga: CHI NON VEDE DICHIARA «INVISIBILE DA QUI», MAI «NON ESISTE».** Il §7 protegge dal claim senza fonte; questa protegge dalla **conclusione senza accesso**. Sono due metà della stessa disciplina.

⚠️ **[A] PERCHÉ STA QUI E NON IN §7, e lo dichiaro invece di deciderlo in silenzio:** il mandato A260 la colloca «§7, la metà mancante», e per contenuto **ha ragione**. **Non ho toccato la Costituzione**: è documento di regime, la sua ultima modifica è di giugno (`bd70783`), e nessun mandato mi ha mai autorizzato a scriverci. ⇒ **Incisa qui, dove vivono i difetti di misura, con il puntatore al §7.** Se il referee vuole che salga in Costituzione, **è un atomo suo e il testo è già scritto: sono le due righe in grassetto qui sopra.**

⚠️ **[A] Perché questa voce ha un predecessore e non apre una serie:** la
meccanica è diversa da `LIBRO:352` — là un pattern degenere che matcha tutto, qui
un parametro scartato — ma **l'esito è identico**: il filtro non filtra e il
totale si presenta come sottoinsieme. ⇒ **La riga `LIBRO:352` si dichiarava
«PRIMA DELLA SUA SERIE»: da oggi quella serie ha un secondo membro**, ed è la
polarità **P3**.

### ⛔ Ciò che è stato OSSERVATO e NON è stato inciso

**[M]** Alle 12:0x del 26/08 la stessa query `?status=success` rese **173**, poi
**494**, poi l'enumerazione rese **580**. Alle 12:2x, **sei chiamate identiche
rendono 582 stabilmente**, e 582 coincide con l'enumerazione.
⇒ **[M] «Numero non riproducibile» NON si riproduce, quindi non è una voce.**
L'ipotesi residua — un indice filtrato che si allinea in ritardo — **è
un'ipotesi**, e in questa sede non entra. ⚠️ **Resta il fatto operativo, che
vale comunque:** un `total_count` filtrato, letto una volta sola e mai
quadrato, ha reso un numero **sbagliato di quattrocento** senza alcun segnale.

### La regola che tiene insieme tutte le voci

⛔ **Il controllo positivo non è un ornamento: è la sonda.** Un oggetto che
**sai** esistere, cercato **con lo stesso identico comando**. Senza, non stai
misurando: stai sperando.
⛔ **E per la polarità P3 il controllo positivo NON BASTA** — lì la sonda
risponde e l'oggetto c'è. **Serve la quadratura della somma col totale.**

⚠️ **Rimando, senza deciderne la collocazione:** `R-δ.10` incide un **falso-UNO**
— un ID che risulta occupato perché è sottostringa del base64 di un font — e
dichiara di **non** decidere lì la tassonomia. È un riscontro **vero su
un'occorrenza reale ma di un altro oggetto**: non è nessuna delle tre polarità
sopra. **Si nomina qui per indirizzo e si lascia aperto.** ⚠️ **MARCATURA 15/11/2026 (A434):** le regole di metodo del referee nate nel pezzo 3c-1 stanno in un capitolo loro, in coda al file: «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)».

---

## ⚠️ DA V32 I RIASSUNTI VANNO IN CODA — dichiarazione di transizione, 24/08/2026

⛔ **Questo documento ha i riassunti VECCHI in testa (`Delta V31` … `Delta V23`, righe 6-64) e i NUOVI qui in coda.** Non è disordine: è una **transizione datata**, ratificata da Mauro il 24/08/2026 insieme alla regola **R-δ.7**. I vecchi **restano dove sono**: spostarli costerebbe quanto aggiungerne uno in testa, cioè rompere ventinove citazioni. **Si marca, non si riscrive.**

**Delta V32 vs V31:**

- **Capitolo NUOVO «MODELLO DI SINCRONIZZAZIONE — GLI SCAFFALI»**, sede unica delle decisioni **D1-D10** e **D17** di Mauro (23/08, riconfermate 24/08). Nessuna di esse esisteva in alcun canonico prima di oggi: vivevano solo in chat.
- **Regola NUOVA `R-δ.7`** nel capitolo R-δ: la testa di un documento citato **non cresce mai**; ciò che si accumula va in coda. Vale per tutti i canonici, BOX3 compreso.
- ⚠️ **La convenzione precedente non era scritta**: misurato il 24/08, zero regole sulla posizione nei cinque canonici e nella Costituzione.


**Delta V33 vs V32:**

- **Tre regole NUOVE nel capitolo R-δ, tutte sul cancello degli identificativi di mandato.** **`R-δ.8`** — un ID è occupato quando è **assegnato a un lavoro**, non quando è **nominato come campione** dentro un documento che ne verifica la disponibilità (ratificata referee, approvata Mauro). **`R-δ.9`** — **il documento che nomina un campione lo consuma**: i numeri candidati non si scrivono per esteso, si nomina solo quello assegnato (rilievo CC, ratificata referee). **`R-δ.10`** — la gamba **contenuto** della sonda esclude `DESIGN/`: la stringa `A219` compare una sola volta nel repo, dentro il **base64 di un font woff2**, ed è un **falso-UNO** — polarità nuova rispetto ai falsi-zero già censiti (misurata referee).
- ⚠️ **Nessuna riga esistente è stata riscritta**: le tre regole sono in coda al capitolo R-δ, il numero di versione è cambiato **dentro la riga** in testa, e questo blocco Delta sta in coda come prescrive `R-δ.7`.
- ✅ **Misurato prima di scrivere: l'inserimento NON sposta alcuna citazione nuda.** Tutte le citazioni `BOX5_QBEATS.md:NN` del corpus puntano a righe **≤ 390**; il punto d'innesto è la **806**.

**Delta V34 vs V33:**

- **Capitolo NUOVO «TASSONOMIA DEI DIFETTI DI MISURA»**, sede unica dei cinque difetti di misura che vivevano sparsi in tre documenti con nomi che si somigliavano. ⛔ **Non numera**: ogni difetto ha un **nome** e un **indirizzo**, perché gli ordinali sono precisamente ciò che ha prodotto il disordine — al 26/08 esistevano **TRE «sesta» diverse**, riferite a tre difetti differenti, **due tracciate in git**. ⛔ **Le due voci già incise (`LIBRO:323` e `LIBRO:352`) NON sono state riscritte né rinumerate:** si citano per indirizzo.
- **Voce NUOVA, prima incisione — «PARAMETRO IGNORATO IN SILENZIO»:** l'API di GitHub Actions scarta i parametri sconosciuti **senza errore** e rende l'insieme intero. Dimostrata per controprova, non supposta: un parametro **inventato** rende lo stesso numero di `?conclusion=`. ⇒ **La riga `LIBRO:352`, che si dichiarava «PRIMA DELLA SUA SERIE», da oggi ha un secondo membro**, ed è la polarità **P3**.
- ⛔ **Una voce candidata NON è stata incisa perché non si riproduce:** «numero non riproducibile» (173 → 494 → 580) rende **582 stabile su sei chiamate identiche**. **Osservata, dichiarata, non incisa.**
- ✅ **Misurato prima di scrivere: l'innesto alla riga 943 NON sposta alcuna citazione nuda.** Le citazioni `BOX5_QBEATS.md:NN` più alte del corpus sono `:564` e `:566`, che **precedono** l'innesto. ⚠️ **Vivono solo sulla gamba `E:`** (`HANDOFF/A58-USCITA-FINESHOW-RICOGNIZIONE.txt`): su `C:` il massimo è **390**, e una sonda che guardi solo `C:` **sottostima**.

**Delta V38 vs V37:**

- **MARCATURA ADDITIVA nel BLOCCO 3 «LE TRE SORTI DELLA DECISIONE 7»:** la metà **«con un OVERLAY DI RIPRESA»** passa da *ratificata e mai costruita* a **SUPERATA** (Mauro, 29/08). ⛔ **Le altre due metà REGGONO e la tabella non è stata riscritta.** Lo stop del player resta **secco, senza pannello**, e il ciclo STOP → Play che riparte da **canzone e sezione** è il comportamento **definitivo, non un ripiego** — costruito in A240 (`d0225ef`), **collaudo device VERDE 28/08**, che chiude anche il «collaudo NON ancora eseguito» della marcatura del 28/08.
- ⚠️ **Divergenza dichiarata dalla lettera del mandato A260**, che chiedeva «la decisione 7 è superata» **in blocco**: in blocco sarebbe **falso**, e questa stessa sede lo dice tre righe sopra. Inciso ciò che è vero — **una metà su tre** — invece di mettere due canonici in contraddizione.
- **Due voci NUOVE nella TASSONOMIA DEI DIFETTI DI MISURA**, entrambe **P2** e misurate il 29/08: **POSITIVO DI FORMA SBAGLIATA** (il controllo positivo vede ma non è della stessa *forma* dell'oggetto cercato — due casi: `= SetlistRunner(` e la ricerca di un pannello per modificatore di sistema in un'app che i pannelli li disegna a mano) e **ASSENZA DALLA PROPRIA VISTA** (`git log --grep` su ID mai committati · `git grep` sugli untracked · il mount che non espone «Il mio computer»).
- **La METÀ MANCANTE DEL §7 incisa qui, con puntatore alla Costituzione:** il §7 governa il claim senza fonte, **non** la conclusione senza accesso. ⛔ **La Costituzione NON è stata toccata** — documento di regime, ultima modifica `bd70783` di giugno, nessun mandato me lo ha mai autorizzato: il testo pronto è nella nota, se il referee vuole farlo salire è un atomo suo.
- ⚠️ **Incoerenza PRE-ESISTENTE dichiarata e NON riparata qui:** il file era a **V37** senza che esistesse un blocco `Delta V37 vs V36` — l'ultimo scritto era V36. **Non l'ho inventato a posteriori** (non so cosa contenesse) e non ho rinumerato niente: V38 segue V37 come da testata.

**Delta V39 vs V38:**

- ⛔ **DUE MARCATURE sul DEFAULT DELLA MODALITA' LINK, sulle due sedi che lo dichiarano** — la riga-spec del capitolo «Invarianti tecnici Layer 3» e la riga di changelog in testa. Il documento diceva **`.collaborativa`**; il codice a `8a9faad` dice **`.standalone`** in **TRE** punti indipendenti (`AppSettings.swift:22`, `AudioEngine.swift:283`, `AudioEngine.swift:55`), non due come riportato nel mandato: **misurato per EFFETTO su chi scrive il campo**. 🚨 **Conseguenza incisa, non cosmetica:** chi ha ragionato su `TD-direttore-parte-da-bar2` leggendo BOX5 **ha ragionato sulla modalita' sbagliata**. Zero parole riscritte: si marca.
- **Capitolo NUOVO «LIMITI DELLA LIBRERIA LINK — cosa l'app NON PUO' SAPERE»**, con due fatti misurati al blob `8a9faad`: **(①)** `link_engine_num_peers` **non e' un conteggio** — rende 0 o 1, scrittore **unico** a `LinkEngine.mm:57` da `:56` (`isConnected ? 1 : 0`), altrove solo letto; **(②)** `ABLLinkIsStartStopSyncEnabled` esiste nell'header Ableton (`ABLLink.h:83`) ma **non e' esposta nel ponte** — zero occorrenze in `ios_app/`, con controllo positivo che vede altre `ABLLink*`. 🚨 **Conseguenza di disegno:** la condizione d'innesco del **velo ambra** ha **due gambe e una l'app non puo' leggerla**. ⚠️ **Sede separata da «Invarianti tecnici Layer 3» di proposito:** quelli sono **nostri** e si possono cambiare, questi sono **di una libreria di terzi** e si subiscono — metterli la' li farebbe leggere come scelte.
- **Voce NUOVA nella TASSONOMIA DEI DIFETTI DI MISURA — «SONDA CIECA AI CARATTERI NON-ASCII» (P2)**, piu' la **regola generale** che allarga quella nata dai quattro falsi allarmi: **una sonda che rende zero non prova nulla finche' non l'hai vista rendere diverso da zero su un caso noto** — e il caso noto va **misurato, non assunto**. Tre episodi in un giorno solo (30/08): apostrofi curvi non visti da `grep -o $'\u2019'` su un file che ne aveva 16, un `.md` in radice perso per il trattino lungo nel nome, e un file di controllo che non conteneva i caratteri che si credeva.

**Delta V41 vs V40:**

- **Estesa la regola generale sulle sonde a zero (`31/08/2026`, A293): uno zero inatteso obbliga a verificare che il BERSAGLIO esista, non solo che la sonda veda.** Nato da un canonico troncato a zero byte durante la scrittura di questo stesso giro (`open(...,"wb")` tronca prima che `encode()` possa sollevare) e da un controllo successivo che ha letto il proprio zero come «frammento assente» invece che «file assente». Rimedio registrato: codificare prima di aprire, rifiutare scritture sospettosamente corte.

**Delta V40 vs V39:**

- **`D9` CAMBIA SU UNA GAMBA, ratificata da Mauro il 30/08/2026** — velocità e metrica del conto alla rovescia si prendono **dalla sezione che il conto introduce**, non più «dalla prima sezione della canzone». All'inizio coincidono (comportamento invariato, esempi vecchi ancora veri); a metà show no. **Marcata, non riscritta** (r.938).
- 🚨 **La «sede unica» di D9 è FALSA per il CONTENUTO, misurato il 30/08.** La stessa regola vive anche in `BOX5_QBEATS.md:573` (invariante Layer 3) e `LIBRO_MASTRO_QBEATS.md:366`, **senza mai usare l'etichetta `D9`** — quindi invisibili a `grep 'D9'`. Entrambe marcate nello stesso giro. ⇒ **Regola che ne esce: prima di cambiare una decisione etichettata, cercarla anche per CONTENUTO.**
- ⛔ **D9 non è onorabile dal codice di oggi**: `startCountIn(for section:)` (`AudioEngine.swift:1617-1619`) scarta il parametro `section`. Vale per la D9 nuova come per la vecchia.

**Delta V36 vs V35:**

- **MARCATURA ADDITIVA nel blocco 3**, riga «STOP nel player è REVERSIBILE»: **[R] Mauro il 28/08 ha sciolto «da dov'eri» in CANZONE e SEZIONE** — opzione (B), la (A) scartata. **Zero parole riscritte:** la riga del 27/08 resta, e la marcatura le sta accanto.
- ⚠️ **La decisione è incisa come CONSEGUENZA, non come voce isolata:** nasce dalla rimozione dell'overlay di ripresa (§2, «nessun pannello sopra») — tolto il pannello, la scelta fra i suoi due bottoni diventa un default silenzioso, e questa è la scelta di quel default. **Chi rimettesse il pannello riaprirebbe una scelta.**
- **[M] Costruita in A240, commit `d0225ef`** (terza partenza che conserva entrambi gli indici, tre siti cablati). ⛔ **Collaudo su device NON eseguito** al momento di questa incisione.
- ✅ **Misurato prima di scrivere: nessuna citazione nuda slitta.** La riga BOX5 più alta citata dal corpus è **`:562`**; entrambi gli innesti di questa versione stanno **oltre la riga 1059**, quindi tutte le citazioni restano a monte e non si muovono. Controllo positivo sulla stessa sonda: le citazioni nel sorgente Swift (`:68 :331 :354 :458`) sono viste.

**Delta V35 vs V34:**

- **Capitolo NUOVO «MODELLO DI SESSIONE Q-LIVE»**, sede unica delle decisioni di sessione che fino a oggi vivevano SOLO in due chat e in un documento su Drive. Contiene: le **decisioni 6-18 del 26/08** di CD (ratificate in chat da Mauro, **nessun device le ha viste**), la **copy della conferma** con la riga ambra, le **decisioni di Mauro del 27/08 sera** che le superano in parte (bivio a tre vie sulla freccia dopo lo stop · le tre facce del dettaglio · «STOP significa una cosa sola» · il pulsante del dettaglio si chiama END SHOW · la decisione 8 regge · l'ambiguità di «gira» sciolta), e le **tre sorti della decisione 7**.
- ⛔ **La decisione 7 è SPACCATA IN TRE, e non è un vezzo:** la reversibilità dello stop REGGE, l'overlay di ripresa è **RATIFICATA E MAI COSTRUITA**, il comando del dettaglio REGGE ma CAMBIA NOME. Una riga sola avrebbe detto una cosa falsa qualunque parola si scegliesse. ⚠️ **«Ratificata e mai costruita» si legge in modo diverso da «superata»**, e fra sei mesi la differenza conta.
- **VINCOLO APERTO inciso, non risolto:** la riga ambra «This will stop the other devices too» ha perso il suo innesco quando l'alert a due bottoni è diventato un bivio a tre vie. **Non è stata ritirata**: deve vivere dentro il bivio, e ora ha DUE inneschi. In mano a CD.
- 🚨 **COLLISIONE rilevata da CC e NON risolta:** «END SHOW» è insieme l'**etichetta di stato** della striscia viva a fine scaletta (decisione 10) e il **pulsante distruttivo** del dettaglio (decisione (d) del 27/08) — stessa schermata, stesse due parole, due significati. Contando il titolo della schermata di fine scaletta dentro il player, i sensi sono **tre**. Stessa forma di collisione che il 26/08 ha portato a rinominare «Mode» in «Role».
- ⛔ **Il puntatore all'indietro da «Vista LISTA» NON è stato messo, ed è una MISURA non una dimenticanza:** inserire una riga in quel capitolo sposterebbe di +1 dodici citazioni nude a BOX5, **due delle quali stanno nel sorgente Swift** (`QLiveShowDetailView.swift` cita `BOX5:458` in due punti, e il mandato era di sola lettura sotto `ios_app/`). Va fatto nello stesso passaggio che ripara quelle citazioni.
- ✅ **Misurato prima e dopo aver scritto: l'innesto in coda NON sposta alcuna citazione nuda.** Le undici righe-bersaglio citate dal corpus (`:253 :324 :328 :331 :354 :390 :401 :404 :458 :532 :562`) sono state confrontate una a una col blob committato: **tutte invariate**. Zero righe esistenti riscritte o cancellate.

**Delta V42 vs V41:**

- **NUOVA CLAUSOLA in §1-bis del capitolo R-δ: un commit che cambia un canonico non è completo finché la sua stampa non è su `E:`.** L'indirizzo dei canonici (§2) non aveva mai un innesco esplicito — l'elenco del §1-bis nominava referto, diff, stampa, congedo e contratto, **mai i canonici**. Caso che l'ha prodotta: otto commit del 01/09 hanno portato LIBRO da v70 a v74, BUGS da v78 a v80 e SCALETTA da v16 a v18, e nessuna stampa era arrivata su `E:` — rilevato da Mauro, non dal referee.
- **Conseguenza dello stesso giro: prodotte su `E:` le nove stampe arretrate** — LIBRO v71-v74, BUGS v79-v80, SCALETTA v17-v18, BOX5 questa stessa V42 — coppie versione→commit e percorsi completi nel referto del mandato.
- ⚠️ **L'inserimento in §1-bis (sopra `### 2`) sposta di due righe tutto ciò che lo segue nel capitolo R-δ.** Sette citazioni **nude** puntavano a righe ≥718: `LIBRO:366`·`:391`(×2)·`:395`·`:476` e `BUGS:360`·`:810`·`:1658`, verso i bersagli `:739-744`·`:930`·`:938`·`:940`. **Non aggiornate: ANCORATE** a `bce44bf` (R-δ.7: il numero non si tocca, l'ancora lo rende immune), stessa forma già usata per `SCALETTA:329`.
- ✅ **Misurato prima di scrivere questo blocco: nessun'altra citazione nuda a `BOX5_QBEATS.md` supera la riga 940** — quindi l'innesto in coda che segue (questo stesso blocco Delta) non ne tocca nessuna. Controllo positivo: la stessa sonda vede le citazioni sotto soglia (`:68`, `:83`, `:324`, `:331`, `:354`) e le lascia intatte.

**Delta V53 vs V52:**

- **Il player del Solo (Giro 1) e il foglio del sync sono ratificati** (LIBRO v88, riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC»). **Sei marcature datate (A390), nessuna riga riscritta:** in testa al capitolo «Vista LIVE — Spec complete» e alla «SCALA DI PALCO», al posto delle righe vuote sotto i due titoli; in coda a ② dei «LIMITI DELLA LIBRERIA LINK» (superato: l'app legge lo Start Stop Sync dalla B2A), a D9 (con «Off», al Resume una battuta comunque), alla decisione 11 del «MODELLO DI SESSIONE Q-LIVE» («List mode»; la dinamica resta `Q-LIVE MODE`, scelta di Mauro del 04/10) e alla riga «Il pannello non torna» del blocco 3 (la fila delle sezioni dopo lo Stop non è il pannello).
- ✅ **Misurato prima di scrivere: nessuna citazione nuda si sposta.** Le marcature stanno in coda a righe esistenti o al posto di righe vuote; questo blocco entra dopo il Delta V42, e la citazione nuda più alta a BOX5 nei file tracciati è `:1223` (44 citazioni nude, 15 nel codice Swift: referto A389 (`HANDOFF/MISURE_CC_2026-10-04_A389-RATIFICA-PLAYER-FERMATA-AL-CANCELLO.md`, 33105 byte, sha256 `085ddc1219a1523e839cd8751e2fb1629cff7eed530532e1c05593973ae47881`), §5.4 e §7).
- ⚠️ **Dalla V43 alla V52 non c'è un blocco Delta:** il riassunto di quelle versioni stava solo nella riga «Decisione» in testa, sostituito a ogni versione, e resta nella storia git. Non si ricostruisce.

**Delta V54 vs V53:**

- **Due capitoli NUOVI in coda, dopo il CONTROLLO PRE-COMMIT.** «PLAYER DEL SOLO, GIRO 1 — DECISIONI DEL REFEREE DEL 05/10/2026»: nove decisioni del referee, ognuna col motivo che porta il mandato (A395, §2; il punto 9, il pannello del mixer, e l'aggiunta al punto 3, il banco da rovesciare in M2, dal mandato A396, §4.3) e con la fonte; le decisioni di prodotto di Mauro dello stesso giorno stanno in SCALETTA v20, in BUGS v91 e nel LIBRO v89, riga `2026-10-05` «RATIFICA DELLA SOLO REV18 (PLAYER DEL SOLO, GIRO 1)». «IL 2D NEL MOTORE DOPO LA B2d»: le voci di BOX5 rimaste ferme nei congedi del referee dal 25/09 al 02/10, coi simboli misurati a `bd58f621bf60a0c19205b9019141e6290fa2a7c2`.
- **Nove marcature datate, ognuna in coda a una riga esistente:** in testa al capitolo «Vista LIVE — Spec complete», in coda alla marcatura A390, per il player del Solo fa fede la REV18 (A396); in «Overlay Standby» la pulsazione (precisazione), la decisione (a) di A355 e lo slot E di A360 (superati per il Follower); in «Stati Vista LIVE» l'attesa del Follower sul velo, nella marcatura A360 (superata dal 2D); in «Invarianti tecnici Layer 3» le righe «Bridge MIDIEngineBridge.h» (il ponte MIDI in sola lettura) e «Il Follower non manda a Link né stop né avvio» (la W2 solo in sync); in «LIMITI DELLA LIBRERIA LINK» il punto ① (proposta da A387 §6.1 e dal congedo A388); in «Limite v1 — Modalità Direttore» il bis improvvisato.
- ✅ **Misurato prima di scrivere: nessuna citazione nuda si sposta.** Le marcature allungano righe esistenti; i capitoli nuovi stanno dopo l'ultima riga; questo blocco entra dopo il Delta V53 e sposta di 7 righe tutto ciò che lo segue, dal capitolo «MODELLO DI SESSIONE Q-LIVE» (da `:1239` a `:1246`) al CONTROLLO PRE-COMMIT. Nei file tracciati a `bd58f621bf60a0c19205b9019141e6290fa2a7c2` la citazione nuda più alta a BOX5 è `:1223` (sonda del referto A395). Rimisurato in A396 dopo le aggiunte: lo stesso. Il punto 9 entra in coda al suo capitolo e sposta di una riga il solo capitolo «IL 2D NEL MOTORE DOPO LA B2d», in coda al file.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V53 → V54, dentro la riga di testa; il campo «Decisione» porta il 05/10 (R-δ.15).

**Delta V55 vs V54:**

- **Un capitolo NUOVO in coda,** dopo «IL 2D NEL MOTORE DOPO LA B2d»: «IL DIRETTORE IN CRISI E IL SOLO INERTE — SCELTE TECNICHE DEL REFEREE E INVARIANTI (A408-A412)», con le scelte T1-T13 del referee (ratifica del 16/10) e il loro stato, gli invarianti dai messaggi di `de215554`, `2e4eadb8`, `67e1d2f5` e `1314127e`, LinkKit fuori dal deposito e, in fondo, la nota su `Vendors/AbletonLink/` e `ABLLink.h` (mandato A414, §5.1 e §5.4).
- **Marcature datate 19/10/2026, in coda a righe esistenti (nelle tabelle dentro l'ultima cella):** «Vista LIVE — Spec complete» (per il player del Solo fa fede la REV22); «Overlay mixer», «Overlay Standby» (le distanze, la legge provvisoria D4, i veli del Solo), «Overlay Fine Setlist» (la V4 per tutti); negli «Invarianti tecnici Layer 3» le righe `os_log` (la lezione di `onChange(of:perform:)`), «Link — init silente», «Link — fresh play branching», «Link — preference pane», «AppDelegate — applicationDidBecomeActive» (superata) e quella delle API vietate (V22: il pezzo del testo e il carattere a grandezza fissa); in «LIMITI DELLA LIBRERIA LINK» i limiti ③ e ④; in R-δ.17 la gamba Drive; nel capitolo «PLAYER DEL SOLO, GIRO 1» l'introduzione (la decisione c di A397) e i punti 3, 4, 5, 6, 7, 8 e 9; nel capitolo «IL 2D NEL MOTORE DOPO LA B2d» l'introduzione e Q17. Le voci vengono dai messaggi di `3ac44203`, `490a3632` e `67e1d2f5`, dai referti A397, A398, A399, A405 e A411 e dalle risposte di Mauro del 19/10.
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V54 e sposta tutto ciò che lo segue; misura nel referto A414, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V54 → V55, dentro la riga di testa; il campo «Decisione» porta il 19/10 (R-δ.15).

**Delta V56 vs V55:**

- **Un capitolo NUOVO in coda,** dopo «IL DIRETTORE IN CRISI E IL SOLO INERTE»: «L'USCITA AUDIO — SCELTE TECNICHE DEL REFEREE E INVARIANTI (A415-A416)», con le scelte 1-15 del referee sul §9.8 del referto A415 (verifica del 20/10, §4) e il loro stato, gli invarianti delle voci per BOX5 dei referti A416 e del seguito 2, la regola del referee del 21/10, le voci da guardare nel passo 2.
- **Marcature datate 22/10/2026, in coda a righe esistenti:** «LIMITI DELLA LIBRERIA LINK», punto ① (la risposta di Ableton, l'API del numero dei collegati, la release LinkKit 4.1.3) e la marcatura A414 dei punti ③ e ④ (il punto ③ confermato sul codice di Link); «IL DIRETTORE IN CRISI E IL SOLO INERTE», T10 (la direzione cambia).
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V55 e sposta tutto ciò che lo segue; misura nel referto A417, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V55 → V56, dentro la riga di testa; il campo «Decisione» porta il 22/10 (R-δ.15).

**Delta V57 vs V56:**

- **Una parte NUOVA in coda al capitolo «L'USCITA AUDIO — SCELTE TECNICHE DEL REFEREE E INVARIANTI (A415-A416)»:** «IL PASSO 2A, PEZZI 1 E 2 (A419-A421 E I SEGUITI 1-4)», con le scelte U1-U16 del referto A419 e il loro stato a `1b7b1a3b`, le regole dei seguiti 2 e 3 di A421, la premessa di U3 che non vale sempre, gli invarianti e le voci da guardare.
- **Marcature datate 01/11/2026, in coda a righe esistenti (nelle tabelle dentro l'ultima cella):** R-δ §2, la riga SCALETTA (la cartella `SCALETTA\` su E:); «LIMITI DELLA LIBRERIA LINK», punto ① (la risposta di Florian del 23/10, la release ufficiale, la build del 07/10 da togliere); «IL DIRETTORE IN CRISI E IL SOLO INERTE», T5 (il margine e il lettore lento); nel capitolo dell'uscita audio le scelte 2, 3 e 4, l'invariante del misuratore, la regola del referee del 21/10 (l'eccezione del seguito 1) e le cinque voci «Da guardare nel passo 2».
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V56 e sposta tutto ciò che lo segue; misura nel referto A422, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V56 → V57, dentro la riga di testa; il campo «Decisione» porta il 01/11 (R-δ.15).

**Delta V58 vs V57:**

- **Una parte NUOVA in coda al capitolo «L'USCITA AUDIO — SCELTE TECNICHE DEL REFEREE E INVARIANTI (A415-A416)»:** «IL PASSO 2A, PEZZO 3A (A425-A427)», con le scelte P1-P35 del disegno del pezzo 3 e del suo seguito, le decisioni del referee e lo stato misurato su master; le regole costruite (P1, P4, P13, P14, P16, A426, A427); gli invarianti del tasto del Direttore muto; la regola per il collaudo sulla riga «ore-mancanti»; le voci da costruire dalla verifica di A425.
- **Due capitoli NUOVI in coda:** «IL PEDALE COME LO SCHERMO — LA REGOLA, LE DECISIONI DEL REFEREE E GLI INVARIANTI (A429)» e «DIRETTORE E FOLLOWER — LE DECISIONI TECNICHE DEL REFEREE SU CD002 (A428)».
- **Marcature datate 08/11/2026, in coda a righe esistenti:** R-δ.17 (la gamba Drive) e R-δ.20 (la lettera del client Drive per desktop); nella parte «IL PASSO 2A, PEZZI 1 E 2», fra le voci «Da guardare», il Play del pedale col Direttore fuori dal silenzio (curato in A429). Le voci vengono dai messaggi di `a7d3a4c0` e `33d1336c`, dai referti A423-A429, dalle verifiche del referee e dal mandato A430.
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V57 e sposta tutto ciò che lo segue; misura nel referto A430, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V57 → V58, dentro la riga di testa; il campo «Decisione» porta l'08/11 (R-δ.15).

**Delta V59 vs V58:**

- **Il blocco «Architettura — Strada B (INVIOLABILE)», riga LAYER 1:** «Core Audio C-API» diventa «AVAudioEngine (AVFAudio)», il resto della riga com'era: lo schema dice il motore che c'è nel codice (`ios_app/QBeats/AudioEngine.swift:479-480 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `ios_app/QBeats/LinkEngine.mm:594 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), come la Costituzione V6, §3. Decisione del referee dell'11/11/2026, confermata il 15/11; LIBRO v96, riga `2026-11-10`.
- **In coda alla parte «IL PASSO 2A, PEZZO 3A (A425-A427)»:** i due invarianti di A427, l'invariante del DSP del battito in attesa con le guardie della 2b, i tre tipi puri, P36-P42 col loro stato a `5639cfbd`, il fatto di `processBuffer`.
- **Due capitoli NUOVI in coda:** «IL CONTO DEL FOLLOWER DALLA BAND — LE REGOLE, LE DECISIONI DEL REFEREE, GLI INVARIANTI E I LIMITI (A431-A432)» e «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)».
- **Marcature datate 15/11/2026, in coda a righe esistenti:** le tre righe che citano la Costituzione al percorso V5 come regola vigente (TASSONOMIA, «ASSENZA DALLA PROPRIA VISTA»; «La metà mancante del §7»; R-δ.21, il congedo di CC), non riscritte (R-δ.7); l'ultima riga di testo della TASSONOMIA e la regola 7 delle SETTE REGOLE DI METODO, con un rimando al capitolo delle regole del referee. Le voci vengono dal messaggio di `5639cfbd`, dalle verifiche del referee di A431 e A432 e dal mandato A434.
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V58 e sposta tutto ciò che lo segue; misura nel referto A434, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V58 → V59, dentro la riga di testa; il campo «Decisione» porta il 15/11 (R-δ.15).

**Delta V60 vs V59:**

- **Due capitoli NUOVI in coda:** «IL PEZZO 3C-2 — IL SILENZIO DEL CONTO NON CERTO (LA (b)), LA CHIUSURA ALLA FINE CANZONE CONSEGNATA, IL TAP TEMPO DEL DIRETTORE, D15: LE REGOLE, LE DECISIONI DEL REFEREE, GLI INVARIANTI E I LIMITI (A435)», con le voci a-i, e «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 15/11 AL 17/11 (A434-A435)», otto regole.
- **Marcature datate 17/11/2026, in coda a righe esistenti:** nel capitolo «IL PEDALE COME LO SCHERMO…» l'ultima riga di testo (il commento della porta), col rimando al tap tempo; nel capitolo «IL CONTO DEL FOLLOWER DALLA BAND…», «I limiti scritti», le voci «A.2 di A431, la (i)» (il silenzio fino alla canzone dopo, la canzone 6 del 17/11, il ticket per toglierlo) e «La deriva degli orologi» (la misura di C24). Le voci vengono dal referto A435, dalle verifiche e dai congedi del referee dal 15/11 al 17/11, dall'esito del collaudo del 17/11 e dal mandato A436.
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V59 e sposta tutto ciò che lo segue; misura nel referto A436, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V59 → V60, dentro la riga di testa; il campo «Decisione» porta il 17/11 (R-δ.15).

**Delta V61 vs V60:**

- **Due capitoli NUOVI in coda:** «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE, IL SOLO IN CANZONE SOTTO IL GUARDIANO, C.1 E IL SEGNO DELLA TOLTA, LE LETTURE DI DELTA: LE REGOLE, LE DECISIONI DEL REFEREE, GLI INVARIANTI E I LIMITI (A437)», con le voci a-e e g, e «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)», quattordici regole.
- **Due righe NUOVE in coda al «Backlog — feature da implementare»:** UX-12 (scegliere nei Dettagli da quale canzone partire) e UX-13 (il segno di «attesa», per CD); la colonna «Fase» è la numerazione vecchia della roadmap e qui vale «—», la fase del piano a fasi sta nella cella della feature; la priorità è di Mauro.
- **Marcature datate 20/11/2026, in coda a righe esistenti:** nella parte «IL PASSO 2A, PEZZI 1 E 2» la testa, U13, U16 e §A.2 del seguito 3; nella parte «IL PASSO 2A, PEZZO 3A (A425-A427)» la testa, P2, P3, P5, P6, P8, P15, P16, P19, P20, il tasto del Solo nella pausa della ripresa, P22, P23, P24, P25, P32, P34, P35, U13 b, C.1, C.8, «canzone in corso» al cambio di ruolo, il test di B.1, P42; nel capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)» la regola del verificatore che rilegge le ultime correzioni e quella del ricontrollo breve. Le voci vengono dal messaggio di `3cb6ba03`, dal referto A437, dalle verifiche e dai congedi del referee dal 18/11 al 20/11, dagli esiti dei collaudi del 19 e del 20/11 e dal mandato A438.
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V60 e sposta tutto ciò che lo segue, come le due righe del backlog; misura nel referto A438, §6.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V60 → V61, dentro la riga di testa; il campo «Decisione» porta il 20/11 (R-δ.15).

**Delta V62 vs V61:**

- **Marcature datate 25/11/2026, in coda a righe esistenti:** nella parte «IL PASSO 2A, PEZZO 3A (A425-A427)» la testa (le righe «Da costruire in 3c» che sono costruite) e P8 (la sua fase); nel capitolo «R-δ — DOVE VANNO I FILE», §4, la riga del vecchio albero su Drive (rinominato il 21/11); sotto la tabella «## Backlog — feature da implementare», la riga delle schermate mancanti (le fasi della tabella non sono quelle del piano; stato e fase di ogni riga nella riconciliazione A439, par. 4-bis).
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V61 e sposta tutto ciò che lo segue.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V61 → V62, dentro la riga di testa; il campo «Decisione» porta il 25/11 (R-δ.15).

**Delta V63 vs V62:**

- **Marcature datate 28/11/2026, in coda a righe esistenti:** nel capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)» la regola del verificatore che rilegge le ultime correzioni (superata) e quella del ricontrollo breve sulle sole correzioni (torna in vigore come rilettura del referee, senza agenti); nel capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)» la terza parte della regola sui chiamanti, il verificatore che guarda sempre il testo intero, la regola di chiusura e il testo intero a un verificatore nuovo (superate). Il motivo: il piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»).
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V62 e sposta tutto ciò che lo segue.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V62 → V63, dentro la riga di testa; il campo «Decisione» porta il 28/11 (R-δ.15).

**Delta V64 vs V63:**

- **Un capitolo nuovo, in coda al file:** «LE LETTURE E I SALVATAGGI DEL CATALOGO (A443) — LE REGOLE, LE DECISIONI DEL REFEREE, LO STRUMENTO DI PROVA E I LIMITI»: le regole 2.1-2.9 del mandato A443 con le righe di `96b6a7034a8d950806e5b258e96e676332e80c95`, le cure del seguito 2, le decisioni D2 e D3 di Mauro del 28/11, lo strumento di prova dei file del catalogo come attrezzo dei mandati 3, 4 e 6 della Fase 1, e i limiti. **Un secondo capitolo nuovo, subito prima di quello:** «LE REGOLE DI LAVORO DEL REFEREE DEL 28/11 (A441): LE ECCEZIONI E I SOTTO-AGENTI», con le due regole del referee del 28/11 (le eccezioni al piano con l'OK di Mauro; la riga dei sotto-agenti nei mandati). **Una marcatura datata 29/11/2026, in coda a una riga esistente:** nella tabella delle invarianti, la riga `SwiftUI.Section` (TD-1 è risolto; la qualifica resta, Costituzione V6, §6).
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V63 e sposta tutto ciò che lo segue.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V63 → V64, dentro la riga di testa; il campo «Decisione» porta il 29/11 (R-δ.15).

**Delta V65 vs V64:**

- **Un capitolo nuovo, in coda al file:** «L'AMMISSIBILE NEI DATI E NEL MOTORE (A445) E LE FORME A SCHERMO DI CD007 (A446) — LE REGOLE, LE DECISIONI DEL REFEREE E I LIMITI»: le regole 2.1-2.10 del mandato A445 parte 1, le regole 2.1-2.9 del mandato A445 parte 2 con le decisioni del suo seguito 1, le regole 2.1-2.9 del mandato A446 con le decisioni del suo seguito 1, con le righe di `e3f4b991527465584c276bb8d9685f0461d3116d`; le decisioni del referee e i limiti. **Una marcatura datata 02/12/2026, in coda a una riga esistente:** l'invariante del DSP del battito in attesa (superata da A445 per il costruttore, `setSampleRate` e il dominio di tempo e battito).
- ⚠️ **Citazioni nude che si spostano:** questo blocco entra dopo il Delta V64 e sposta tutto ciò che lo segue.
- ✅ **CONTROLLO PRE-COMMIT, punto 1 (R-δ.14):** la versione avanza di uno, V64 → V65, dentro la riga di testa; il campo «Decisione» porta il 02/12 (R-δ.15).

---

## MODELLO DI SESSIONE Q-LIVE — ratificato in chat da Mauro 26/08 e 27/08/2026, MAI VISTO SU DEVICE

✅ **MARCATURA 14/09/2026 (mandato A348) — «MAI VISTO SU DEVICE» NON È PIÙ VERO: il titolo resta come storia.** Collaudi su device di Mauro del 10/09/2026, esiti riportati dal referee (A347/A348; i log iMazing li ha letti il referee riga per riga, CC non li ha visti): **A341** (`5ca0c5f`, due porte a show vivo) 4/4 la mattina · **A343** (`c6df789`, bivio a tre vie) sei giri su sei, 16:32-17:01, END SHOW dal pannello alle 17:01:41 · **A345** (`84e21ee1`, RESUME terza faccia + `.starting` + Follower sul bivio) in due parti la sera: 5 RESUME su 3 sezioni con «starting» 5/5, guardia 5/5, nessun velo, contatore giusto; poi iPhone Direttore + iPad Follower, freccia del Follower a show fermo → dettagli, niente RESUME (log iPad 19:48:44), e **il RESUME del Direttore fa ripartire anche il Follower** (osservazione di Mauro, non misura: il log iPad non la mostra). Ticket chiuso in BUGS 86: `TD-follower-parte-cieco-a-player-chiuso`. Collaudi aperti su quei commit: **nessuno**.

### Perché questo capitolo esiste, e cosa è costato non averlo

⛔ **Questo modello è vissuto per un giorno intero soltanto dentro due chat e un documento su Drive.** Nessun canonico lo conteneva.

⚠️ **Il conto è arrivato il 27/08:** il referee, non avendo mai letto il documento di CD, ha fatto **ridecidere a Mauro tre cose che erano già chiuse col 26/08** — il salto di canzone, la striscia viva, il testo della conferma. Mezza serata bruciata a rifare decisioni che esistevano già.

⇒ **La regola di casa dice che una ratifica che non atterra in un canonico non esiste.** Questo capitolo la fa atterrare. Chi lo legge fra un mese deve sapere che è nato da un debito, non da una pianificazione.

**⚠️ STATO — vale per TUTTO ciò che segue:** ratificato **in chat** da Mauro. **Nessun device ha visto niente di tutto questo.** Non è collaudato, non è costruito, e in almeno un caso è ratificato da mesi e mai costruito (vedi le sorti della decisione 7).

⚠️ **Sede:** questo capitolo attraversa il player, il dettaglio, il bivio, la semantica di STOP e la copy di una conferma. **Non appartiene alla «Vista LISTA»**, che è una delle superfici che tocca. ⛔ **Il puntatore all'indietro dal capitolo «Vista LISTA» NON è stato messo, ed è una misura, non una dimenticanza:** inserire una riga lì sposterebbe di +1 dodici citazioni nude a BOX5, **due delle quali stanno nel sorgente Swift** (`QLiveShowDetailView.swift` cita `BOX5:458` in due punti). Va fatto nello stesso passaggio che ripara quelle citazioni, non prima.

---

### 1 · BLOCCO 1 — le decisioni del 26/08/2026 (CD, ratificate in chat da Mauro)

Fonte: documento di chiusura del 26/08 di CD, **revisione 2** (la prima è marcata superata e corregge la 11-bis). Numerazione in continuità col registro di CD.

| # | Decisione | Sorte al 27/08 |
|---|---|---|
| **6** | **La freccia non ferma mai niente.** Player che gira → dettaglio · Player fermo → SHOW / card | ⚠️ **prima metà chiarita, seconda metà SUPERATA** — vedi §2 |
| **7** | **Solo STOP ferma.** Nel player ferma la musica (reversibile, overlay di ripresa) · nel dettaglio ferma tutto **e** esce | ⛔ **SPACCATA IN TRE SORTI DIVERSE** — vedi §3 |
| **8** | **Nel dettaglio entrato dal player la freccia non c'è.** Unica porta: il comando di uscita | ✅ **REGGE** — confermata 27/08 |
| **9** | **Salto di canzone:** tocco su riga = selezione **inerte** · secondo gesto + conferma per agire · dopo la quarta si prosegue con quinta, sesta, settima · sempre in standby | ✅ regge |
| **10** | **Striscia viva** nel dettaglio: sezione in corso · `Standby · ⟨canzone⟩` · `END SHOW` a fine scaletta | ⚠️ regge, **ma vedi la collisione in §5** |
| **11** | **`CHART MODE`** per la modalità statica · **`Q-LIVE MODE`** per la dinamica, così la coppia si legge come coppia | ✅ scelta di Mauro, contro la raccomandazione di CD ⚠️ **MARCATURA 04/10/2026 (A390):** la vista statica si chiama «List mode», col simbolo della lista (Mauro, 04/10, chat del referee [R]: «2. List mode con relativo simbolo che aiuta sempre a capire l'intenzione o l'azione a chi non sa la lingua»). Vale anche dove le decisioni 11-bis, 12 e 17 e la marcatura A322 qui sotto dicono «Chart Mode». La vista dinamica resta `Q-LIVE MODE`: scelta di Mauro del 04/10, fra le strade che CC gli ha messo davanti in chat. LIBRO, riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC». |
| **11-bis** | **`Mode` in Impostazioni → `Role`.** È il selettore del **ruolo Link** (Director / Follower), dentro la sezione «Ableton Link» — **non del metronomo**. Rinominarlo libera la parola «Mode» per Chart Mode | ✅ approvato **sull'intento**; l'indirizzo è stato **corretto il 26/08 sera** dopo una misura falsa. ⚠️ È un cambio di sola stringa **ma nella sezione Link**: CI da guardare |
| **12** | **Riga attiva in Chart Mode: SPENTA di default** | ✅ regge |
| **13** | **Il velo dell'attesa si accorcia:** si ferma sotto la fascia dell'intestazione, **la freccia resta scoperta**. Il tap-per-partire cede circa l'8% sul bordo alto — il più scomodo da raggiungere, e qui è un pregio | ✅ regge. *«dev'essere scomodo da raggiungere per scongiurare chiusure accidentali»* |
| **14** | **La base si ferma col salto.** Abbandonando una canzone si ferma tutto ciò che è suo | ✅ regge — **richiede lavoro che oggi non esiste** |
| **15** | **Overlay SCALETTA assorbito dalla stanza dettaglio.** Riordino durante la sessione **tolto**, non rimandato | ✅ regge |
| **16** | **La conferma sta sul confine, non su un bottone.** Ovunque la sessione stia per morire, chiede. **Due INNESCHI:** il comando di chiusura nel dettaglio · la freccia dal player fermo verso le card | ⚠️ **i due inneschi hanno sorti DIVERSE** — vedi §2 |
| **17** | **`List view` = `Chart Mode`.** Nome vecchio della stessa cosa, non un elenco di canzoni | ✅ regge |
| **18** | **Barra delle stanze: centrata** (decisione Mauro 19/08, riemessa) | ✅ regge |

📌 **MARCATURA 07/09/2026 (mandato A322) — I NOMI DELLE VISTE, E PERCHÉ I FOGLI PORTANO ANCORA QUELLI VECCHI.** Il rinomino del 26/08 è **`Auto view` → `Q-LIVE MODE`** e **`List view` → `CHART MODE`**, ed **era già inciso qui** — decisione **11** (la coppia) e decisione **17** (`List view` = nome vecchio della stessa cosa). ⚠️ **Non è stato riscritto niente: mancava la nota che segue, non il rinomino.** ⛔ **Il freeze normativo `DESIGN/QLive_Nav/2026-08-06_QLive-Shows_FREEZE-CONSOLIDATO_390x844__rev3-NORMATIVA.html` porta ancora i nomi vecchi, ed è CORRETTO che li porti:** è del **06/08**, cioè **venti giorni prima** della decisione del 26/08 che li ha cambiati. Un documento non è sbagliato perché è più vecchio di una decisione — **lo è solo se qualcuno lo legge come se fosse più nuovo**. ⇒ **Chi legge quel freeze traduca i nomi**: dove dice `List view` intende `CHART MODE`, dove dice `Auto view` intende `Q-LIVE MODE`. ⛔ **Il file HTML NON si tocca:** è normativo, e un giro di documenti non modifica i fogli di CD.

📌 **MARCATURA 15/09/2026 (mandato A355) — LA DECISIONE 13 È COSTRUITA:** il velo si ferma sotto la testata; la freccia (e il muto) restano scoperti e toccabili; il centro della testata e i LED scendono al 10% col resto. Com'è fatto, e con quali fonti: capitolo «Overlay Standby (tra canzoni)», marcatura A355. Sul Follower il tocco sotto la testata non fa partire niente (LIBRO `2026-09-11` «CRITERIO GENERALE DEL PERIMETRO DEL FOLLOWER»).

#### 1.1 · La copy della conferma — 26/08, supera quella congelata il 18/07

«Stop & Exit» e «Stop & Switch» non tornano più: non esiste più uno «switch», e le due porte che nominavano sono chiuse.

```
End the show?
You'll lose your place in the setlist.
[ Cancel ] [ End show ]   ← distruttivo
```

Con Link Start/Stop acceso **e almeno un collegato**, si aggiunge la riga ambra asimmetrica:

```
⚠ This will stop the other devices too.
```

**Forma:** coppia `Cancel` / azione distruttiva colorata — modello inciso nel libro mastro il 26/07, dichiarato *«modello per ogni conferma distruttiva successiva»*.

---

### 2 · BLOCCO 2 — le decisioni di Mauro del 27/08/2026 sera, che SUPERANO in parte il blocco 1

⛔ **Superano, non sostituiscono: il blocco 1 resta leggibile sopra, e qui si vede cosa ha superato cosa e quando.**

**(a) 27/08 — Il bivio a tre vie.** La freccia premuta **con lo show fermo** non porta più direttamente alle card: alza un bivio a **tre** vie.

- **X** sul perimetro → annulla, si resta nel player fermo
- **END SHOW** → chiude, si torna alle card
- **SHOW DETAILS** → si entra nel dettaglio con lo show fermo

⚠️ **Il nome di quella terza via è `SHOW DETAILS`, NON «SETLIST» — scelto da Mauro il 27/08.** La parola «setlist» nomina già la struttura dati, e la sezione dell'app si chiama Shows: usarla sul bivio avrebbe creato la terza collisione di nome della giornata.

⇒ **La terza via nasce da un buco:** dopo lo stop, con due sole vie, per guardare la scaletta bisognava chiudere lo show.

⇒ **SUPERA la seconda metà della decisione 6** («Player fermo → SHOW / card»): la destinazione «card» sopravvive, ma come **una delle tre**, non più diretta.

⇒ **SUPERA la copy del §1.1**, che ha due bottoni. ⚠️ **NON supera il conteggio degli inneschi della 16**, che sono un'altra cosa: quelli sono i punti d'ingresso della conferma, non le sue uscite.

⇒ **Delle due porte della 16:** il comando di chiusura nel dettaglio **regge e cambia nome** (vedi (d)); la freccia-dal-player-fermo **è sostituita da questo bivio**.

**(b) 27/08 — Il dettaglio ha TRE facce, non due.**

| da dove si entra | stato dello show | cosa offre |
|---|---|---|
| **dalle card** | nessuno show in corso | lista + **avvio da una canzone a scelta** |
| **dal player** | show attivo | lista + salto + **RESTART** + **RESUME** + **END SHOW** |
| **dal bivio** | show fermo | lista + salto + **RESUME** + **END SHOW** |

🚨 **MARCATURA 07/09/2026 (mandato A322) — `RESUME` È BLOCCATO, E QUESTA TABELLA È INDIETRO. Zero parole riscritte sopra: si marca.** Le due righe qui sopra offrono `RESUME` in **due facce su tre**, ma il **§D del foglio CD rev3 del 28/08 lo VIETA**, ed è **posteriore** alle decisioni del 27/08 incise in questo capitolo. Il divieto è già inciso nel sorgente, `ios_app/QBeats/UI/QLive/QLiveShowDetailView.swift:484-487`, verbatim: «⛔ RESUME NON C'È E NON È UNA DIMENTICANZA: bloccato dal §D del rev3 (28/08) — "finché l'esecutore non onora la sezione, Resume from [section] non va a schermo. Non 'con copy più prudente': assente" — e "la terza faccia eredita il blocco". Costruirlo è un difetto.» ⇒ **Chi legge questa tabella e costruisce `RESUME` introduce un difetto.** ⛔ **Le righe NON si cancellano:** restano perché la decisione del 27/08 fu presa davvero, e perché **il blocco è una condizione, non un ritiro** — cade il giorno in cui l'esecutore onora la sezione. ⇒ **Resta una decisione aperta per Mauro:** far cadere la condizione costruendo l'onoraggio della sezione, oppure ritirare `RESUME` dal modello.

✅ **MARCATURA 14/09/2026 (mandato A348) — IL DIVIETO SU RESUME DEL 28/08 (§D del foglio CD rev3) CADE. La tabella §2(b) torna vera in tutte e tre le righe; la marcatura A322 qui sopra resta come storia.** Decisione del referee (A348, 3.4): la condizione posta da CD — «finché l'esecutore non onora la sezione» — **è soddisfatta** da A240 (`d0225ef`, 28/08: la ripartenza conserva canzone e sezione) e da A345 (`84e21ee1`, 10/09: RESUME dalla terza faccia riparte da canzone e sezione, collaudato device il 10/09 sera — 5 RESUME su 3 sezioni, esito riportato dal referee). RESUME è `runner.startCurrentSection` — «Invarianti tecnici Layer 3», V48.

⛔ **Nella terza faccia NON c'è RESTART**, ed è voluto: **butterebbe via il punto che l'utente sta cercando di non perdere**.

⚠️ **Rettifica di percorso, incisa perché non sembri una svista.** Una formulazione intermedia del 27/08 diceva che dalla terza faccia **non si potesse chiudere lo show**, con la motivazione che *«chiuderlo era possibile un istante prima»*, al bivio. ⇒ **Quella motivazione cade**, e cade **per la decisione (d)**, non per distrazione: da quando END SHOW vive nel dettaglio in **tutte** le facce, la terza non fa eccezione.

**(c) 27/08 — «STOP» significa UNA COSA SOLA, ovunque: ferma tutto.** Mauro non ha scelto fra i due significati: **ha detto che il significato è uno.** L'app poi concede di annullare e di riprendere, **ma è una concessione, non un secondo senso.**

- Parole di Mauro, agli atti: ***«lo show è compromesso, ma è una scelta dell'utente»***.
- ⇒ **CHIUDE l'aperto lasciato dal 26/08** sul doppio significato di STOP.

**(d) 27/08 — Nel dettaglio il pulsante NON si chiama «STOP»: si chiama «END SHOW».** Non si sdoppia il significato di STOP: **si cambia il nome del pulsante.**

- **STOP** vive nel player e ferma il click. **Reversibile.**
- **END SHOW** vive nel dettaglio e chiude la sessione. **Distruttivo.**
- ⚠️ **Vale in TUTTE le facce del dettaglio, anche con lo show che gira.**
- ⇒ **CONSEGUENZA DICHIARATA E RATIFICATA:** dal dettaglio **non si può più fermare il click restando dentro**. Per fermare senza chiudere si torna al player. **È voluto — nel dettaglio non si suona, si decide.**

**(e) 27/08 — La decisione 8 regge, e non era in conflitto col resto.** Nel dettaglio entrato dal player la freccia non c'è, e **la via di ritorno non è la freccia: è il comando di ripresa.** Navigazione e transport restano separati.

**(f) 27/08 — L'ambiguità della parola «gira» è sciolta.** Nella decisione 6, **l'attesa fra due canzoni conta come «player che gira»**, e la freccia da lì porta al **dettaglio**. ⛔ Quella parola non deve restare leggibile in due modi.

**(g) 27/08 — LA REGOLA CHE RENDE LA (d) UNA STRUTTURA E NON UNA CONSEGUENZA SUBITA.** Dal foglio di CD ratificato la sera del 27/08, verbatim:

> **«Nel dettaglio non manca STOP: nel dettaglio non c'è il transport del click.»**

⇒ **Due famiglie di comandi, e non si mescolano:**

| famiglia | comandi | dove vivono |
|---|---|---|
| **spostano lo SHOW** | `RESTART SONG` · `RESUME` · `END SHOW` | nel dettaglio |
| **regolano il CLICK** | `STOP` · `PLAY` | **dove il click si vede**, cioè nel player |

⚠️ **Perché conta:** senza questa riga, l'assenza di STOP nel dettaglio si legge come una **mancanza** — qualcosa che prima o poi qualcuno «aggiusterà» rimettendocelo. Con questa riga si legge come una **divisione**: nel dettaglio non si suona, si decide, e il transport non ci abita per costruzione. ⇒ **Chi in futuro proponesse di aggiungere STOP al dettaglio sta proponendo di rompere questa regola, non di colmare un buco.**

---

### 3 · BLOCCO 3 — LE TRE SORTI DELLA DECISIONE 7

⛔ **La 7 non è «superata» né «riformulata»: le sue tre metà hanno sorti diverse, e una riga sola direbbe una cosa falsa qualunque parola si scegliesse.**

| metà della 7 | sorte | perché |
|---|---|---|
| **«STOP nel player è REVERSIBILE»** | ✅ **REGGE** | confermata da Mauro il 27/08: dopo lo stop si riparte da dov'eri. **Non superata.** |
| **«con un OVERLAY DI RIPRESA»** | ⛔ **RATIFICATA E MAI COSTRUITA** | l'overlay **esiste nel codice** e il pulsante STOP **non lo raggiunge**: si accende da un solo stato, acceso da una sola funzione che ha due soli chiamanti — una schermata di debug e l'esecutore di azioni MIDI. ⚠️ **E il 27/08 Mauro ha deciso una forma DIVERSA:** dopo lo stop **resta la schermata del player**, ferma e pronta a ripartire. **Nessun pannello sopra.** |
| **«nel dettaglio ferma tutto ED ESCE»** | ✅ **REGGE nella sostanza, CAMBIA NOME** | il comportamento non cambia; il pulsante si chiama **END SHOW** — vedi §2(d) |

⚠️ **«Ratificata e mai costruita» si legge in modo diverso da «superata», e fra sei mesi la differenza conta.** La prima dice che qualcuno aveva deciso e nessuno ha eseguito; la seconda dice che la decisione non vale più. **Qui vale la prima.**

⇒ **Il difetto che ne discende è tracciato:** il ticket sul punto perso dopo lo stop, aperto il 27/08 su osservazione device di Mauro.

⇒ ✅ **MARCATURA ADDITIVA 28/08 — «DA DOV'ERI» È SCIOLTO, e la riga sopra resta com'è.** Mauro ha deciso il 28/08 che «da dov'eri» significa **CANZONE e SEZIONE**: opzione **(B)** di un bivio posto dal referee; la **(A)** — canzone giusta, sezione riportata all'inizio — è **scartata come rimedio parziale**. ⇒ **Costruita in A240 (`d0225ef`); collaudo device NON ancora eseguito.**

⚠️ **[A] E la scelta nasce come CONSEGUENZA della riga qui sopra, non a fianco:** tolto l'overlay di ripresa — «nessun pannello sopra», §2 e riga precedente — **la scelta fra i suoi due bottoni smette di essere dell'utente e diventa un default**. ⇒ **Questo è quel default.** Chi un giorno rimettesse il pannello deve sapere che sta riaprendo una scelta, non aggiungendo un comodo.

⇒ ✅ **MARCATURA ADDITIVA 29/08 (A260) — LA SECONDA METÀ PASSA DA «RATIFICATA E MAI COSTRUITA» A SUPERATA. Ratificata da Mauro. Le altre due metà REGGONO INVARIATE e la tabella sopra non si riscrive.**

⛔ **Si marca SOLO la riga «con un OVERLAY DI RIPRESA», e la precisione non è pedanteria:** il mandato A260 chiedeva di incidere «la decisione 7 è superata» **in blocco**, e in blocco sarebbe **falso** — lo dice questa stessa sede tre righe sopra («la 7 non è "superata" né "riformulata": le sue tre metà hanno sorti diverse»). **«STOP nel player è REVERSIBILE» regge** (è anzi ciò che il ciclo STOP → Play realizza), e **«nel dettaglio ferma tutto ed esce» regge** — ora anche COSTRUITO (A253). Scrivere «la 7 è superata» avrebbe messo due canonici in contraddizione su tre quarti del loro contenuto.

**COSA CAMBIA:** l'overlay di ripresa **non è più un lavoro in attesa di esecutore: non si costruisce.** STOP nel player resta uno **stop secco, senza pannello**, e **il ciclo STOP → Play che riparte da CANZONE e SEZIONE è il comportamento DEFINITIVO, non un ripiego in attesa del pannello**. ✅ Costruito in A240 (`d0225ef`), **collaudo device VERDE 28/08** — il collaudo che la marcatura del 28/08 qui sopra dava ancora come non eseguito.

⇒ **La riga «[A] la scelta … diventa un default» qui sopra va letta al presente e senza scadenza:** non è più un default provvisorio in attesa che il pannello torni. **Il pannello non torna.** ⛔ Chi volesse rimetterlo non aggiunge un comodo: **riapre una decisione ratificata due volte** (27/08 «nessun pannello sopra» · 29/08 questa). ⚠️ **MARCATURA 04/10/2026 (A390) — AGGIUNTA PER IL SOLO, NON IL PANNELLO.** Dopo lo Stop compare la fila delle sezioni al posto della barra della canzone; senza scelta, Play riparte dalla sezione dove ci si è fermati, col conto; con un'altra sezione scelta si parte da quella. Non è un pannello sopra il player: non c'è niente da chiudere. LIBRO: la riga `2026-08-29` «L'OVERLAY DI RIPRESA DOPO STOP NON SI COSTRUISCE…», marcata, e la riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC».

⚠️ **E RESTA VERO CHE L'OVERLAY ESISTE NEL CODICE**, irraggiungibile dal transport e raggiungibile da una schermata di debug e da un'azione MIDI assegnabile dall'utente. **Superata la decisione, il codice non è sparito** — ed è ora un difetto con un ticket suo (`TD-restart-song-falsa-ricevuta`, BUGS), non un pezzo di un lavoro futuro.

📌 **MARCATURA 14/09/2026 (mandato A348):** la catena completa che accende quell'overlay, misurata a `84e21ee1`, sta nel capitolo «Vista LIVE — Spec complete», sezione «Overlay Stop (pausedAwaitingChoice)»: solo pedale MIDI «stop» e `DebugView`. Non è il pannello dell'autostop di fine sezione.

---

### 4 · VINCOLO APERTO — la riga ambra ha perso il suo innesco

🟢 **MARCATURA 07/09/2026 (mandato A322) — LA RIGA AMBRA È COSTRUITA. Il titolo qui sopra dice «VINCOLO APERTO, non cosa fatta»: era vero quando fu scritto, oggi non più. Zero parole riscritte: si marca.** Misurato alla fonte in `ios_app/QBeats/UI/QLive/QLiveShowDetailView.swift:556-561`, dentro `endShowRow`: la sottoriga esiste, nasce dal **§B del foglio CD del 29/08**, ed è condizionata a **`audioEngine.linkIsConnected`** con **due varianti di testo** scelte da `audioEngine.isPlaying` — «The show is playing now · this will stop other devices too» se sta suonando, «This will stop other devices too» altrimenti; `nil` se Link è spento. ⚠️ **HA UN INNESCO SU DUE, e il secondo manca.** Il §4 qui sotto ne dichiara due: **END SHOW dal dettaglio** — costruito, è questo — e **END SHOW dal bivio** — **non costruito, perché il bivio a tre vie non esiste**. ⇒ Finché il bivio non c'è, chi arriva a END SHOW da quella strada **non riceve l'avviso**, e il vincolo resta aperto per metà. ⛔ Non cancellare il §4: la metà mancante è ancora in mano a CD.

🚨 **Non è una decisione, ed è la ragione per cui sta qui.** La riga *«This will stop the other devices too»* viveva **dentro l'alert della decisione 16**. Quell'alert, dopo il bivio a tre vie, **non ha più un innesco**.

⛔ **La riga NON è stata ritirata.** Deve vivere **dentro il bivio**, e ora ha **DUE inneschi**: END SHOW dal bivio **e** END SHOW dal dettaglio.

⇒ **È in mano a CD, e qui è inciso come VINCOLO APERTO, non come cosa fatta.** Chi costruisce il bivio senza quella riga toglie all'utente l'unico avviso che sta per fermare anche gli strumenti degli altri.

📌 **MARCATURA 16/09/2026 (A360/A362) — SUL FOLLOWER LA RIGA AMBRA NON COMPARE.** Dopo A360 il Follower non manda STOP a Link (`AudioEngine.stopSync`): il suo END SHOW ferma solo il proprio apparecchio, e «this will stop other devices too» direbbe il falso — la categoria che il §D del rev3 esiste per vietare. `QLiveShowDetailView`, `endShowRow`: la sottoriga compare solo a chi comanda il trasporto (`linkIsConnected` **e** non Follower, `FollowerDecision`); a chi comanda resta identica. Il bivio non la costruiva già (RETTIFICA 1 di A343). Il testo del §4 qui sopra resta come fu scritto.

---

### 5 · ⚠️ COLLISIONE RILEVATA DA CC, NON RISOLTA — «END SHOW» in due sensi sulla stessa schermata

**Nessuno l'aveva nominata, e non è una decisione: è un conflitto fra due decisioni entrambe vigenti.**

- La **decisione 10** prescrive che la **striscia viva del dettaglio** mostri `END SHOW` **a fine scaletta**. Lì è un'**etichetta di stato**: dice *dove sei arrivato*.
- La **decisione (d) del 27/08** chiama `END SHOW` il **pulsante distruttivo del dettaglio**. Lì è un'**azione**: dice *cosa succede se tocchi*.

⇒ **Stessa schermata, stesse due parole, due significati.** ⚠️ **È la stessa forma di collisione che il 26/08 ha portato a rinominare «Mode» in «Role» e «List view» in «Chart Mode».**

⛔ **Inciso come aperto, non risolto: decidono CD e Mauro.** ⚠️ E fuori dal dettaglio le stesse due parole sono **già** il titolo della schermata di fine scaletta dentro il player: **contando quella, i sensi sono tre.**

✅ **MARCATURA 14/09/2026 (mandato A348) — RISOLTA DA MAURO (09-11/09/2026): «END SHOW» in due sensi sulla stessa schermata POSSONO COESISTERE.** Verbatim: «non mi sembra molto ambiguo». Il testo sopra resta come scritto. LIBRO v82, Sez.2, riga (g).


---

## SETTE REGOLE DI METODO — nate misurando, 27-29/08/2026 (raccolta A249)

> **Perché stanno qui e non in un referto:** ognuna è nata da un errore **già commesso** in questi tre giorni, e ognuna sarebbe rifatta da chi non la trova **prima**. Sede unica: questo capitolo. ⛔ **Non si riassumono altrove: si citano.**

**1 · LE CINTURE SI METTONO SULL'ATTO, NON SUL BOTTONE.** I bottoni si moltiplicano, l'atto no. Una guardia appesa a un controllo nasce già dimenticata dal controllo successivo. *(CD — terza migrazione dello stesso tipo in tre giorni. Istanza misurata: gli inneschi dell'avvio sono tre, e uno è il MIDI.)*

**2 · 🚨 UN GUASTO PUÒ ESSERE L'UNICA IMPLEMENTAZIONE DI UNA FUNZIONE CHE NESSUNO HA SCRITTO.** Chiudendolo la si perde, e **nessuna riga dice che è sparita**. ⇒ **Quando si chiude un guasto, si enumera cosa stava facendo per sbaglio, PRIMA che se ne vada.** *(Nato da `TD-show-non-abbandonabile`: la porta rotta ricostruiva il runner, e quella ricostruzione era anche l'unica uscita da uno show. A244 ha chiuso il guasto e ha creato un bloccante palco.)*

**3 · UN VERDETTO SULLA SOPRAVVIVENZA NON È UN VERDETTO SUL FUNZIONAMENTO.** Che un dato sopravviva non dice che il comando che lo usa funzioni. *(Firma A, +1 punto di ripresa: il dato sopravviveva davvero, e l'esecutore non onorava la sezione.)*

**4 · UN VERDETTO CHE NOMINA UNA FONTE NON È UN VERDETTO CHE LA FONTE ESISTE.** ⇒ **Accanto a ogni «si legge da» va il nome di chi lo pubblica, o è un desiderio.** *(C1 fu scritto «si legge dal motore» quando nessuno pubblicava quel numero; ritirato e poi ripristinato quando si è misurato che la fonte c'era, privata.)*

**5 · 🚨 LA DOMANDA È «IL MOTORE LO SA?», NON «LO PUBBLICA?».** ⚠️ **Tre volte su tre, in tre giorni, la cosa che mancava era PRIVATA, non assente** — e le tre volte sono **errori del referee**, che si incidono come tali. **La protesi la paga chi suona ogni sera; l'esposizione la paga chi costruisce, una volta.** *(La terza istanza ha prodotto `snapshotSectionPosition` e la sincronizzazione istantanea al rientro, dopo che «la fonte non esiste» era già stato scritto in un mandato.)*

**6 · GLI ID DEI MANDATI-CODICE VIVONO NEI MESSAGGI DI COMMIT, NON NEI FILE.** Una sonda ID senza `git log --grep` **ha un buco**, e ⛔ **un positivo a zero è una sonda cieca, non un ID libero**. *(Reperto di CC, A247: la prima sonda rendeva zero anche sui controlli positivi, perché A244 e A245 non vivono in nessun file.)* Vedi anche la TASSONOMIA DEI DIFETTI DI MISURA, sopra.

**7 · IL TEST DA APPLICARE A OGNI STATO CHE SI DISEGNA:** se questo stato si apre e l'utente **cambia idea**, con quale gesto esce — **e QUEL GESTO È COSTRUITO?** ⛔ **«Disegnato» non è una risposta.** *(CD. È il test che avrebbe intercettato `TD-show-non-abbandonabile` prima del device.)* ⚠️ **MARCATURA 15/11/2026 (A434):** le regole di metodo del referee nate nel pezzo 3c-1 stanno in un capitolo loro, in coda al file: «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)».

### R-δ.11 — CANCELLO: UNA CITAZIONE NUOVA PORTA L'ANCORA, E L'ANCORA DEVE RISOLVERE (ratificata Mauro 02/09/2026)

⛔ **QUESTO CAPITOLO NON SCRIVE UNA REGOLA NUOVA.** La regola esiste dal 02/08 e non si riscrive: `LIBRO_MASTRO_QBEATS.md:344 @ c504ee4d9a0d1fd2986c64718e65a58b5ecb55d9` dispone «ogni rimando nuovo nomina il documento; se porta un numero di riga, porta `@ <commit a 40>`», ed è a sua volta estensione ai documenti della regola ratificata il 01/08 per i sorgenti, `LIBRO_MASTRO_QBEATS.md:335 @ 7ec6c1b86a7acb869c1f927fa4833374ffabb0cc`. Il 18/08 è stata registrata **viva e non onorata** (`LIBRO_MASTRO_QBEATS.md:359 @ c504ee4d9a0d1fd2986c64718e65a58b5ecb55d9`), con divieto esplicito di riscriverla. ⇒ **Qui non si ripete: le si dà il morso.**

⛔ **CANCELLO — DUE CLAUSOLE.**
**(1) PRESENZA.** Non si scrive in un canonico una citazione `FILE:riga` **nuova** priva di `@ <commit a 40>`.
**(2) RISOLUZIONE.** Non basta che l'ancora ci sia: **il commit citato deve contenere ciò che la citazione afferma**, e chi scrive lo verifica **prima** di consegnare. Un'ancora che non risolve è peggio di una citazione nuda — la nuda si vede, **l'ancora falsa sembra rigore.**
Se un mandato detta una citazione che viola l'una o l'altra, **CC si ferma e lo dichiara**, e la parte restante del mandato non parte. Vale anche quando la citazione è dettata dal referee.

🚨 **PERCHÉ LA CLAUSOLA (2) È OBBLIGATORIA: questa regola nasce dal fallimento della propria prima stesura.** La prima versione di questo capitolo, scritta il 01/09, chiedeva **soltanto** la clausola (1). **Non avrebbe intercettato il difetto trovato il 02/09**, ed è questo: il mandato incaricato di dare il morso alla regola portava una citazione **ancorata e rotta** — `LIBRO_MASTRO_QBEATS.md:344 @ 7ec6c1b86a7acb869c1f927fa4833374ffabb0cc` — copiata da un canonico e mai verificata. **Misurato dal referee il 02/09:** a quel commit la riga citata **non esiste** — la riga 344 è un separatore, e il testo citato rende **zero** sul file appiattito, con controllo positivo passato su un caso noto. Il commit `7ec6c1b8` è quello del **censimento contenuto dentro la riga**, non quello in cui la riga vive. ⇒ Una guardia che verifica la **presenza** dell'ancora invece della sua **risoluzione** controlla l'ingresso e non il risultato: è la R-δ.12, Clausola A, violata dal documento stesso che la detta.

✅ **Il fatto che regge, e il suo limite dichiarato:** la regola esiste dal 02/08; il 18/08 è stata registrata viva e non onorata; e il **primo tentativo di darle il morso** — il mandato del 02/09 — ha **propagato una citazione rotta presa da un canonico**, terza mano nota della stessa citazione. ⛔ **Quanto il difetto sia diffuso NON è misurato**, e nessuno lo dichiari misurato citando questa riga.

⚠️ **UN CANONICO NON È UNA FONTE PER LE PROPRIE CITAZIONI.** Una citazione letta in un canonico si verifica come ogni altra, e con **più** cura, non con meno: **è nei canonici che le citazioni rotte si nascondono meglio, perché nessuno le sospetta.**

⛔ **Non autorizza nessun giro di riparazione.** Le citazioni esistenti sono storia: si marcano e non si riscrivono, come già dispone la riga del 18/08 citata sopra. Il cancello vale **da qui in avanti**.

⚠️ **Perimetro:** vale sulle citazioni a **documenti** e a **sorgenti**. Non vale sui rimandi interni al documento che si sta scrivendo, che si risolvono da soli.

### R-δ.12 — LA GUARDIA SI VERIFICA SUL RISULTATO, E IL PUNTO D'INSERIMENTO SI DESCRIVE (ratificata Mauro 02/09/2026)

**Due clausole, un capitolo solo: sono lo stesso difetto visto da due lati.** Chi scrive il mandato indica una posizione con un dato che non la garantisce; chi esegue la verifica con una guardia che non la controlla. Separarle produce due regole che nessuno collega.

**CLAUSOLA A — la guardia.** ⛔ **Una guardia si verifica sul RISULTATO che produce, non sull'ingresso che riceve.**
**Perché, misurato (A304-v5, 01/09, misura di CC nel suo congedo A313 §6):** una guardia sull'ancora d'inserimento **sarebbe passata** mentre la premessa era già falsa. Il testo della riga-ancora combaciava ancora, ma non era più l'ultima riga: l'inserimento sarebbe finito nel posto sbagliato **con la guardia verde**. Verificava l'**identità** quando serviva la **posizione**.
⇒ **Una guardia verde non dice che stai facendo la cosa giusta: dice che la cosa che ha guardato è come se l'aspettava.** Prima di fidarsene si dichiara **a quale domanda risponde davvero**, non quale domanda si credeva di averle fatto.
⚠️ Identità-contro-riga, identità-contro-posizione e presenza-contro-risoluzione non sono tre regole: sono tre modi in cui fallisce questa.

**CLAUSOLA B — il punto d'inserimento.** ⛔ **Un punto d'inserimento si DESCRIVE, non si indica.**
Un numero di riga passato a chi esegue è un dato che **decade in silenzio**: resta sintatticamente valido mentre punta altrove, e non produce nessun errore. Si descrive per relazione a un contenuto stabile — «in coda al capitolo X», «immediatamente prima dell'intestazione Y» — e chi esegue verifica **che il risultato sia finito dove doveva**, non che il numero esistesse.

### R-δ.13 — DAVANTI A UN NUMERO CHE NON TORNA SI CHIEDE «COSA LO SPIEGHEREBBE» (ratificata Mauro 02/09/2026)

⛔ **REGOLA:** davanti a un numero che non torna, la domanda non è «mi impedisce di procedere?» ma **«cosa lo spiegherebbe?»**. La prima archivia, la seconda misura.

**Perché, misurato il 01/09 — due scarti che sembravano conflitti e non lo erano:** 204 contro 205 righe di Sezione 2 del LIBRO (una conta l'intestazione, l'altra no); 577 contro 578 righe dello stesso file (una conta l'elemento vuoto finale). ⚠️ L'identità del file fra le due misure fu dichiarata da chi le riconciliò e **non è stata rimisurata qui**: quel che questa riga afferma è la meccanica delle convenzioni, non l'impronta.

⇒ **Corollario:** quando due misure attente differiscono di **esattamente uno**, si sospetta la **convenzione** prima del file.
⚠️ Il corollario NON dice che ogni scarto sia una convenzione. Uno scarto può essere reale, e allora la domanda «cosa lo spiegherebbe» è ciò che lo porta a galla invece di seppellirlo.

### R-δ.14 — OGNI COMMIT CHE CAMBIA UN CANONICO NE AVANZA IL NUMERO DI VERSIONE (ratificata Mauro 02/09/2026)

⛔ **REGOLA:** un commit che modifica un canonico — LIBRO, BUGS, BOX3, BOX5, SCALETTA — ne avanza il numero di versione **di uno**, anche se la modifica è una sola marcatura o una sola riga. **Un numero identifica un contenuto e uno solo.** La stampa su `E:` prescritta da §1-bis porta quel numero nuovo. ⛔ Due contenuti diversi sotto lo stesso numero non sono ammessi in nessun canonico, nemmeno «per una correzione dentro la stessa versione».

**Perché:** il numero di versione è **la chiave con cui Mauro segue i documenti**. Il commit nel nome della stampa disambigua per una macchina, non per una persona: chi sceglie «il v74» per nome prende quello che trova — famiglia «trappola per nome-file», già censita in `BUGS_QBEATS.md`.

**Caso che l'ha prodotta, misurato dal referee sul deposito pubblico il 02/09/2026:** `c69dc2c` (01/09) ha modificato `LIBRO_MASTRO_QBEATS.md` e `BUGS_QBEATS.md` lasciando i numeri a 74 e 80 (`LIBRO_MASTRO_QBEATS.md:5 @ 1996476ca85ace86f6c255c74853dc67287bb706` e `BUGS_QBEATS.md:3 @ 1996476ca85ace86f6c255c74853dc67287bb706`). Le stampe su `E:` prodotte nello stesso giro erano ai commit precedenti, `bce44bf` e `388e577` (`HANDOFF/MISURE_CC_2026-09-01_A312-R-DELTA-INNESCO-E-STAMPE-ARRETRATE.md:60 @ 1996476ca85ace86f6c255c74853dc67287bb706` e `HANDOFF/MISURE_CC_2026-09-01_A312-R-DELTA-INNESCO-E-STAMPE-ARRETRATE.md:62 @ 1996476ca85ace86f6c255c74853dc67287bb706`): il referto, nato **prima** del commit, aveva scelto correttamente «l'ultimo commit sotto l'etichetta», e il commit del suo stesso mandato ha reso falsa quella scelta nell'atto di atterrare. Risultato: `E:` porta due «v74» (356.502 e 356.717 byte) e due «v80» (500.659 e 500.788 byte) con contenuti diversi, e il Project di Claude ha ricevuto i vecchi. Rilevato da Mauro, che su `E:` non vedeva le stampe di `c69dc2c` né di `1996476`. ⚠️ Mancava anche `BOX5_V43_2026-09-02_1996476.md`: il giro A314 ha violato §1-bis il giorno dopo la sua incisione. Le tre stampe sono state prodotte il 02/09 da blob, sha256 verificate contro il deposito pubblico. ⚠️ **In che cosa consistesse la modifica, misurato dal referee sul patch pubblico il 02/09/2026:** `c69dc2cde678431caf1e590be3492e3c66ba2f17` ha cambiato il testo di **sette righe** — **quattro nel LIBRO e tre in BUGS** — inserendovi **otto ancore** `@ <commit a 40>` su citazioni che erano nude, in onore di R-δ.11 clausola (1). ⛔ **In questi due file: zero righe aggiunte, zero rimosse, nessun'altra modifica.** 🚨 **Nello stesso commit BOX5 FU portata da V41 a V42** — riga di testa sostituita, misurata nel patch: **due canonici su tre restarono indietro, e la differenza non fu una scelta, fu il fatto che nessuna regola la imponeva.** ⇒ Un commit che ripara soltanto citazioni cambia comunque il testo, e chi cerca «il v74» per nome prende quello che trova.

⇒ **Corollario 1:** il criterio «ultimo commit sotto l'etichetta» del referto A312 **decade**: con questa regola ogni etichetta ha un commit solo.
⇒ **Corollario 2:** le stampe con numero duplicato già su `E:` **restano agli atti**: non si cancellano e non si rinominano, perché a una stampa non si cambia il numero che il blob porta dentro. Il numero si avanza **nel canonico, con un commit** — ed è ciò che fa il commit di questa V44, portando LIBRO a v75 e BUGS a v81 a contenuto invariato.

🚨 **MARCATURA 15/09/2026 (mandato A352) — RECIDIVA: LIBRO E BUGS (A349, 14/09) E BOX5 (A351, 15/09) HANNO DISATTESO QUESTA REGOLA, GIÀ RATIFICATA.** Zero parole riscritte sopra: si marca. A349 ha cambiato LIBRO (Sez.1 + Sez.6) e BUGS (Sez.5) lasciando `Versione` a 82 e 86; A351 ha cambiato BOX5 (R-δ.20) lasciandola a V48 — nei tre casi con un solo commit ciascuno, la stessa forma di `c69dc2c` sopra. Sanato da A352, portando LIBRO a v83, BUGS a v87, BOX5 a V49, a contenuto invariato — stesso rimedio del Corollario 2.

---

### R-δ.15 — IL CAMPO DI TESTA PORTA LA DATA DELLA DECISIONE, NON QUELLA DEL DEPOSITO (ratificata Mauro 06/09/2026)

**La regola.** Il campo di testa dei canonici non si chiama più «Ultima modifica»: si chiama **`Decisione:`** e porta **il giorno in cui la decisione è stata presa**. ⛔ **La data del deposito NON si scrive**: vive in git, ed è lì che si va a leggerla.

**Perché.** Il campo faceva **due lavori con un nome solo**. «Ultima modifica» dice, alla lettera, *quando il file è cambiato* — ma è sempre stato riempito col **giorno del lavoro**. Finché il nome prometteva una cosa e il contenuto ne portava un'altra, ogni lettura rendeva bugiarda l'altra, e nessuno poteva dire se una riga fosse giusta o sbagliata.

**Il caso che l'ha prodotta, misurato il 06/09/2026 su tre gambe concordi** (oggetto commit in locale · run CI · feed del deposito):

| commit | data reale | LIBRO dichiarava | BUGS dichiarava | BOX5 dichiarava |
|---|---|---|---|---|
| `d61e823` | 2026-09-03 | v75 → 2026-09-02 | v81 → 2026-09-02 | V44 → 2026-09-02 |
| `3329f865` | 2026-09-04 | v76 → 2026-09-03 | v82 → 2026-09-03 | — |
| `871de34` | 2026-09-06 | v77 → 2026-09-05 | v83 → 2026-09-05 | — |

**Sei teste su sei, e otto nomi di stampa su otto, scostati di ESATTAMENTE un giorno, sempre nello stesso verso, mai un'eccezione.** ⇒ **Non era un errore sparso: era una pratica non scritta.** Un errore ripetuto sei volte identico, da mani diverse e in sessioni diverse, non è un errore.

⚠️ **Le stampe su `E:` non sbagliavano da sole: copiavano fedelmente la testa.** Un errore solo, propagato — non due.

⇒ **Corollario 1 — le date già scritte NON si correggono.** Sotto questa lettura erano già giuste, e riscriverle renderebbe sbagliate sei teste, otto nomi di stampa e ogni citazione che le riprende. **Il costo della rettifica è più alto del difetto.**

⇒ **Corollario 2 — una marcatura che NOMINA un commit non è coperta dal Corollario 1.** Se il testo dice «quel commit è del ⟨data⟩», la data appartiene al commit e non al campo: è verificabile, e se è falsa **si corregge**. È esattamente ciò che è stato fatto il 07/09 nella coda di `LIBRO_MASTRO_QBEATS.md` v77, dove la marcatura DATE dava `3329f865` al 2026-09-05 mentre il suo author date misurato è `Fri, 4 Sep 2026 16:52:13 +0200`.

⇒ **Corollario 3 — le righe di Sezione 2 del LIBRO e i registri NON si toccano.** Portano la data della decisione, che è ciò che questa regola prescrive: erano già conformi prima di essere scritte.

**Come si applica:** al primo commit che tocca un canonico, la sua testa prende il nome nuovo. Non si fa un giro apposta per rinominare i campi dei canonici non toccati.

### R-δ.16 — L'INDICE DEGLI ID SI SCRIVE QUANDO L'ID SI ASSEGNA, NON QUANDO SI CENSISCE

🚨 **Un elenco che non si aggiorna e' peggio di nessun elenco:** da' una risposta sbagliata con l'aria di essere autorevole.

**Misurato l'08/09/2026, due ore dopo l'istituzione:** l'indice si e' fermato ad `A332` e non ha registrato `A333`, assegnato subito dopo.

⇒ **Ogni mandato scrive la propria riga in `HANDOFF/INDICE_ID_MANDATI.md` come PRIMO ATTO dopo il cancello ID**, prima di qualunque altra sezione. ⇒ **Chi assegna un ID fuori da un mandato lo fa scrivere li' nel primo mandato utile.**

⛔ Un ID assente dall'indice NON e' un ID libero: e' un ID non registrato. Il cancello resta obbligatorio.

⚠️ **Difetto di progettazione del referee**, non di chi ha costruito l'indice: istituito senza la regola di manutenzione.

### R-δ.17 — DOPO `A332` IL CANCELLO ID HA UNA GAMBA IN MENO, E L'INDICE LA SOSTITUISCE

🚨 **La gamba «nome file nel deposito» rende ZERO per qualunque ID di `HANDOFF/`**, controlli positivi compresi. **Non e' una sonda rotta:** e' la conseguenza strutturale della riga `2026-09-08` di `LIBRO` Sez.2, che ha tolto quella cartella dal tracciamento. Misurato da CC in `A334`: `A323` e `A324` rendono zero su quella gamba e positivo su disco e nell'indice.

⛔ **Uno zero su quella gamba NON dice «ID libero»: non dice niente.**

⇒ **Le gambe vive del cancello sono ora: il disco (nome e contenuto) e `HANDOFF/INDICE_ID_MANDATI.md`.** L'indice e' tracciato apposta per questo: e' l'unica gamba che un referee possa girare da solo. ⚠️ **MARCATURA 19/10/2026 (A414):** la gamba su Drive per desktop (`I:\Il mio Drive\Qbeats\HANDOFF\`), che i cancelli girano in più delle gambe vive, non vede gli ID dal 29/08: il positivo di A404 vi rendeva zero, e così quello di A405 (referto A405, §7, punto 7; referto A406, §1 [R]). Non è una gamba viva: uno zero lì non dice niente. ⚠️ **MARCATURA 08/11/2026 (A430) — LA LETTERA DEL CLIENT DRIVE CAMBIA.** Il client Drive per desktop non ha una lettera fissa: il 07/11 era su `J:` nel pomeriggio e su `I:` la sera (VERIFICA_REFEREE_A428_2026-11-07, §6 [R]; il promemoria del referee del giro di CD002 [R]; referto A428, Aperto 2); l'08/11 il referee l'ha misurato su `I:`, e il 09/11 CC pure (`Get-PSDrive`). Si scrive «il client Drive per desktop», senza lettera fissa, e la lettera si misura prima di usarla.

⚠️ **Un referee che legge solo il deposito e' cieco sugli ID:** senza l'indice non avrebbe piu' nessuna gamba. E l'indice vale solo se R-δ.16 viene rispettata.


### R-δ.18 — OGNI ESITO DI COLLAUDO VA SCRITTO A CC (ratificata Mauro 10/09/2026, incisa A348)

🚨 **Un esito di collaudo che vive solo in chat non esiste per chi scrive i canonici.** Il 10/09/2026 Mauro ha collaudato su device quattro commit (A341, A343, A345 in due parti); gli esiti sono rimasti nella chat del referee e **CC, la sera stessa, ha scritto nel congedo A346 «collaudo DA FARE»** — falso nei fatti, vero per la sua vista. Riparato da A347 (marcatura) e da questa versione.

⇒ **Ogni esito di collaudo va scritto a CC, con un mandato breve o dentro il mandato successivo.** Chi lo riceve lo registra come **RIPORTATO** (non misurato) con la fonte: chi ha collaudato, quando, su quale commit, e chi ha letto i log.

⇒ La forma vera, quando un esito non è arrivato, è **«esito non arrivato a CC»**, mai «collaudo non fatto»: l'assenza in una vista parziale non è un'assenza nei fatti (tassonomia dei difetti di misura, P2).

### R-δ.19 — UNA MODIFICA NON ATTRIBUIBILE IN UN FOGLIO CD SI DICHIARA E SI RIMISURA (ratificata Mauro 11/09/2026, incisa A348)

🚨 **Nei fogli di CD compaiono modifiche che CD non ha fatto e non sa attribuire.** Misurato nel foglio LA-TABELLA-FINALE dell'11/09: l'arrotondamento 19/24/29 con la sua regola esplicita (§5.4 «mano non mia») e una riga nel design system di CD (firma del foglio); le icone SVG sono **riportate dal referee in A348, non nel foglio letto da CC**. CD scrive «Chi l'ha fatta non lo so: non vedo l'autore di una modifica». **Mauro dichiara di non aver mai toccato un file.**

⇒ **Ogni modifica non attribuibile va DICHIARATA da CD nel foglio, e RIMISURATA prima che il contenuto entri in un canonico.** Un valore che nessuno sa chi ha scritto non è ratificato finché qualcuno non lo rimisura e lo firma.

⇒ Applicata qui: la tabella P = 17 è entrata nel capitolo «Token visivi» dopo il confronto valore per valore di CC contro il foglio (14/09/2026); la regola d'arrotondamento è quella dichiarata da CD, verificata su 21,25 → 21 e 44,2 → 44.

### R-δ.20 — UN FILE CONSEGNATO DA CD SI PRENDE DAL CLIENT DRIVE DI SISTEMA, NON DAGLI STRUMENTI MCP (misurata A350, 14/09/2026, incisa A351)

🚨 **I due strumenti MCP di Drive non trasportano byte: li riscrivono.** `read_file_content` restituisce testo con escape markdown (`\<`, `\#`, `\_`); `download_file_content` restituisce un base64 che andrebbe ritrascritto. In entrambi i casi il file che arriva è passato dallo scritto di chi trasporta, e **non è più quel file** — la stessa classe di guasto di [[feedback_qbeats_transito_modello_altera_apostrofi|il transito nel contesto-modello che altera gli apostrofi]], qui applicata ai byte.

⇒ **Su questa macchina Google Drive per desktop monta `I:`**, e `I:\Il mio Drive\Qbeats_IN_CD\` è la cartella dove CD deposita i suoi fogli. Un file consegnato da CD si prende da lì con **una copia di sistema** (`shutil.copyfile`, `cp`, Esplora risorse) — mai leggendo il contenuto e riscrivendolo. L'impronta si **rimisura dopo** la copia, non si assume da quella dichiarata prima del trasporto. ⚠️ **MARCATURA 08/11/2026 (A430) — LA LETTERA CAMBIA.** Il client Drive per desktop non ha una lettera fissa (il 07/11 `J:` e poi `I:`; VERIFICA_REFEREE_A428_2026-11-07, §6 [R]): si scrive «il client Drive per desktop», e la cartella `Qbeats_IN_CD` si cerca sotto la lettera misurata in quel momento. La regola della copia di sistema resta com'è.

⚠️ **Non è la stessa cartella del §4 sopra.** `I:\Il mio Drive\Qbeats\` (senza `_IN_CD`) resta quello che il §4 dichiara: un albero **non piu' una destinazione**, su cui non si scrive. `Qbeats_IN_CD` è una cartella diversa, e questa regola riguarda **solo la lettura** da lì — mai la scrittura.

⛔ **Non cambia la regola del 30/08** (LIBRO, riga `2026-08-30`: Drive è un canale di consegna, non un archivio di riferimento; da Drive si verifica la sostanza, l'identità byte per byte no; nessuna ratifica passa da un confronto di byte che ha attraversato Drive). Quella resta intera: riguarda **la verifica** che regge una ratifica. Questa regola riguarda solo **il modo di prendere i byte** quando servono per un deposito.

⇒ **Provato in A350:** sei file, peso = metadato Drive su 6/6, due letture identiche per ciascuno, CR 0, NUL 0; impronta dichiarata da CD prima del trasporto coincidente **per intero** su due file e **sui caratteri dichiarati** su due (i restanti due senza impronta dichiarata, misurati al trasporto). ⚠️ Non prova che il canale sia infallibile — un guasto intermittente non si smentisce coi successi ([[feedback_qbeats_assenza_prova_non_prova_assenza]]): prova che quei sei file erano quelli di CD.

### R-δ.21 — IL CONGEDO DI CC LO SCRIVE CC, DA SOLO (ratificata referee 15/09/2026, incisa A353)

⛔ **Decide CC quando serve, cosa ci mette e come lo organizza.** Né Mauro né il referee gli dettano il contenuto, la forma, il tono o cosa tenere dentro e cosa lasciare fuori. Non si chiede il permesso e non si manda in visione.

⛔ **Il referee non rivede la scelta di cosa scrivere.** Interviene su una cosa sola: se misura che il congedo afferma il falso, lo dice, e CC corregge nel mandato successivo. Non è una revisione del contenuto: è §7 della Costituzione, «FONTE O NIENTE» (`FILE.MD/QBEATS_SYSTEM_PROMPT_V5_21_06_2026.md`) — vale su ogni documento, e il congedo non fa eccezione. ⚠️ **MARCATURA 15/11/2026 (A434):** la Costituzione vigente è la V6, `FILE.MD/QBEATS_SYSTEM_PROMPT_V6_10_11_2026.md` (LIBRO, riga `2026-11-10` «LA COSTITUZIONE V6…»); il suo §7 è quello della V5, con in più che una riga citata porta sempre `@ <commit a 40>`.

⚠️ **Caso che l'ha prodotta:** il congedo `A346` dichiarava «non chiesto e non ratificato» il RESUME del Direttore che fa ripartire il Follower; era falso, e CC non poteva saperlo perché la ratifica non era ancora nel LIBRO — corretto in `A347`, incisa la ratifica in `A348`.

⇒ **Cosa resta addosso al congedo, perché vale su tutto ciò che CC scrive, non perché è un congedo:**

1. ogni valore porta una fonte apribile (§7 Costituzione);
2. il congedo è un **puntatore**, non una fonte: lo stato del progetto (versioni, punta, cosa è in corso) vive nei canonici e si misura da lì, non si tiene nel congedo — [[feedback_qbeats_stato_corrente_puntatore_non_copia]];
3. ciò che CC non ha potuto verificare si dichiara come non verificato, e non si lascia passare per misurato;
4. CC non vede i device: gli esiti dei collaudi arrivano dal referee (regola 10/09/2026, LIBRO, riga `2026-09-10`; R-δ.18). Su un commit di cui non ha notizia scrive «nessuna notizia», mai «collaudo da fare»;
5. il congedo prende un ID e si deposita sulle due gambe nell'istante in cui esiste (§1-bis); nessun ID candidato scritto per esteso (R-δ.9).

### R-δ.22 — IL NUMERO DI UN MANDATO LO ASSEGNA CC AL CANCELLO (decisione del referee 16/09/2026, incisa A362)

🚨 **Dal 16/09/2026 il numero di un mandato lo assegna CC, al cancello ID, nel momento in cui lo usa. Il referee non scrive numeri.** Il mandato arriva senza numero («lo assegna CC al cancello»); CC misura il primo ID libero sulle gambe vive di R-δ.17 — disco per nome e contenuto, indice su disco — con un controllo positivo sull'ultimo assegnato, scrive per prima la riga nell'indice (R-δ.16) e dichiara il numero nel referto e nel messaggio finale.

**Motivo, misurato:** il referee legge solo il deposito, che su `HANDOFF/` è cieco (R-δ.17): un ID preso sul disco per lui non esiste. **Tre collisioni in una settimana:** `A335` (09/09, congedo su disco riassegnato a un mandato di codice, fermato al cancello), `A354` (15/09, il mandato del velo arrivò col numero del congedo e CC prese il primo libero), `A359` (16/09, il mandato del perimetro del Follower arrivò col numero del congedo e fu fermato al cancello).

⛔ **Scartato** il commit della riga d'indice dopo ogni congedo: costerebbe un OK di Mauro e una build per riga, e reggerebbe solo finché nessuno se ne dimentica. Il cancello, invece, lo fa chi ha il disco sotto mano, ogni volta.

⚠️ Il cancello non ha mutua esclusione (`CLAUDE.md`, «Cancello ID dei mandati»): due sessioni concorrenti misurano entrambe zero. Vale R2 del LIBRO: una sola chat CC alla volta.

### CONTROLLO PRE-COMMIT — lista viva, si aggiunge qui (aperta A353, 15/09/2026)

🚨 **Sede nuova: nessuna lista di controlli pre-commit esisteva in un canonico.** I controlli vivevano sparsi nei mandati, riscritti ogni volta — la stessa lacuna che R-δ §1-bis aveva chiuso per le stampe su `E:`. Qui si accumula, non si riscrive: un controllo nuovo si aggiunge in coda alla lista.

1. **Il numero di versione (R-δ.14).** Un canonico è cambiato in questo commit: il suo campo `Versione` si è alzato nello stesso commit? ⚠️ **Perché in lista:** la regola esisteva già ed è stata rotta due volte — `c69dc2c` il 01/09/2026, poi `A349`/`A351` il 14-15/09/2026 (sanate da `A352`). Mancava il controllo, non la regola.

---

## PLAYER DEL SOLO, GIRO 1 — DECISIONI DEL REFEREE DEL 05/10/2026 (incise A395 e A396)

> Decisioni tecniche e di comportamento del referee del 05/10, ognuna col motivo che porta il mandato A395 (referee → CC, §2 [R]); il punto 9 e l'aggiunta al punto 3 vengono dal mandato A396 (§4.3 [R]). Le decisioni di prodotto di Mauro dello stesso giorno (Kill, List mode, l'iPad, la premessa su Q-Stage) stanno in SCALETTA v20, in BUGS v91 e nel LIBRO v89, riga `2026-10-05` «RATIFICA DELLA SOLO REV18 (PLAYER DEL SOLO, GIRO 1)», con la ratifica di Mauro della Solo REV18. Il piano del pezzo 1 è il referto A393 (`HANDOFF/MISURE_CC_2026-10-05_A393-MISURA-E-PIANO-SOLO-G1-PEZZO-1.md`); cosa ha costruito M1, il referto A394 (`HANDOFF/MISURE_CC_2026-10-05_A394-SOLO-G1-PEZZO-1-M1-LE-REGOLE-E-LE-LETTURE.md`). ⚠️ **MARCATURA 19/10/2026 (A414) — UNA DECISIONE IN PIÙ, DAL CANCELLO DI A397.** Next e il nome della sezione nel player del Solo si leggono dalla sessione, che tiene il tempo di TD #41 (`ios_app/QBeats/Models/LiveSession.swift:14-15 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; `ios_app/QBeats/Models/SoloNextDecision.swift:59 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`): decisione c) del referee, 06/10 (referto del commit di A397, §5 [R]).

1. **Chi è Solo:** chi non è Follower né Direttore che comanda. Costruito in A394: `PlayerRoleDecision.playerRole(role:userLinkEnabled:)` (`ios_app/QBeats/Models/PlayerRoleDecision.swift:41 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`) compone `FollowerDecision.isFollower` e `DirectorSongCloseDecision.closesSongOnStop`, senza riscriverle. **Motivo:** un Direttore o un Follower con Link spento dall'utente suona da solo, e il codice già lo tratta da Solo all'avvio e allo Stop (referto A393, §3.2, casi 3 e 4).
2. **Il ponte MIDI si tocca solo in lettura.** Costruito in A394: marcatura in coda alla riga «Bridge MIDIEngineBridge.h» del capitolo «Invarianti tecnici Layer 3». **Motivo:** è una lettura che il motore aveva e non esponeva («SETTE REGOLE DI METODO», n. 5); precedente: Start Stop Sync letto in `LinkEngine.mm` con la B2A.
3. **Uno spegnimento voluto di Link non è una perdita.** Quello fatto dall'app è costruito in A394: `ShowConnectionMemory.updated` azzera il ricordo di Link quando l'interruttore dell'utente è acceso e quello dell'app è spento (`ios_app/QBeats/Models/ShowConnectionMemory.swift:27 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Quello fatto dall'utente è deciso il 05/10 e si costruisce in M2 (referto A394, §8, punto 1): in M2 il banco `testLinkOffByTheUserIsNotAnAppSuspension` (`ios_app/QBeatsTests/ShowConnectionMemoryTests.swift:55 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`), che oggi tiene il ricordo a Link spento dall'utente, va rovesciato (mandato A396, §4.3 [R]). **Motivo:** LIBRO, riga `2026-10-04` «RATIFICA DEL PLAYER DEL SOLO (GIRO 1) E DEL FOGLIO DEL SYNC», punti 42 e 52: una spia diventa ambra, e compare «Link lost», solo se quella cosa era collegata e si è persa durante lo show. ⚠️ **MARCATURA 19/10/2026 (A414):** costruita in A397, col banco rovesciato e rinominato (`ios_app/QBeatsTests/ShowConnectionMemoryTests.swift:58 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`).
4. **Il ricordo dei collegati vale solo a show aperto.** Oggi si aggiorna anche fra uno show e l'altro: l'ascolto vive quanto la stanza (`QLiveSession.attachConnectionMemory`, `ios_app/QBeats/UI/QLive/QLiveSession.swift:213 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`) e il passo del ricordo non guarda se lo show è aperto; `install` ed `endShow` lo azzerano. Si corregge in M2. Il mandato A395 non porta un motivo per questa decisione. ⚠️ **MARCATURA 19/10/2026 (A414):** costruita in A397: lo show aperto entra nel tipo puro (`ios_app/QBeats/Models/ShowConnectionMemory.swift:43 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), e il segnale è il runner nello slot (referto A397, §12 [R]).
5. **Le parti che il Solo condivide con Direttore e Follower.** Ora per tutti: «Tap to start» con la mano sui veli dove il tocco fa partire; List mode al posto di EMERG; la fine scaletta V4 del foglio Solo; tempo e metrica sui veli dove il foglio del sync li disegna. Per ora solo nel Solo: la riga di stato, «Next» senza i due punti, il nome dello show in testata. Il player in moto di Direttore e Follower e i loro gesti del mixer restano fino ai loro giri. **Motivo:** LIBRO, riga `2026-10-04` «LE STESSE PAROLE DAPPERTUTTO, PER TUTTA L'APP»; la grafica di prima del Giro 1 la dichiara il foglio del sync. I pezzi e dove stanno oggi nel codice: referto A393, §5. ⚠️ **MARCATURA 19/10/2026 (A414) — COSTRUITA IN A398; IL 117 E LA RISPOSTA 2 DEL 19/10.** Le parti comuni sono costruite in A398, con quelle che restano ai giri di Direttore e Follower (referto A398, §3.5 [R]). Dal punto 117 della Solo REV20 (A401, `3ac44203`) il nome dello show in testata a fine scaletta è per tutti i ruoli (`ios_app/QBeats/Models/SoloScreenDecision.swift:174 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; LIBRO, riga `2026-10-10` «RATIFICA DELLA SOLO REV20»). List mode su Direttore e Follower: spento come nel Solo, finché non ha una funzione (Mauro, 19/10, domanda 2; LIBRO, riga `2026-10-19` «LE DODICI RISPOSTE DI MAURO DEL 19/10»).
6. **Dopo lo Stop, fino al pezzo 2:** il Solo vede il velo dello schermo H senza la fila e senza tocco, e riparte col Play dalla sezione conservata. **Motivo:** in attesa del pezzo 2 può mancare un pezzo del disegno, ma niente lo contraddice. È la risposta al rischio 1 del piano (referto A393, §12.6). ⚠️ **MARCATURA 19/10/2026 (A414):** costruita in A398 (`ios_app/QBeats/UI/Live/Solo/SoloResumeView.swift:15 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), collaudata al collaudo di M3 del 07-08/10 (referto A399, §2 [R]).
7. **Il pedale nel Solo farà ciò che fanno i tasti della console:** lo Stop porta allo schermo dopo lo Stop, il Play passa dalla scaletta; il pannello UX-3 esce (referto A393, §11 e §12.6, rischi 2 e 3). Si costruisce nel pezzo 2. **Motivo:** «SETTE REGOLE DI METODO», n. 1. In BUGS v91: `TD-restart-song-falsa-ricevuta` e `TD-pedale-midi-play-senza-runner`. ⚠️ **MARCATURA 19/10/2026 (A414) — PER LO STOP SI ANTICIPA A M3.** Decisione del referee del 19/10 (mandato A414, §2.9 [R]): lo Stop del pedale nel Solo come quello della console si fa in M3, non nel pezzo 2; oggi porta ancora al pannello vecchio (`ios_app/QBeats/UI/Live/OverlayStopView.swift:16-23 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). Mauro, 19/10 (domanda 3; LIBRO, riga `2026-10-19` «LE DODICI RISPOSTE DI MAURO DEL 19/10»): il pedale fa sempre quello che fa il tasto, in tutti i ruoli. Fino ad allora, in `.overlayStop` il pannello del mixer resta com'è (decisione b del cancello di A397 [R]).
8. **Le spie del battito:** verde dove il motore accenta, cioè il valore 2 del pattern; bianco per 1 e 0, che il motore suona uguali (`ios_app/QBeats/AudioEngine.swift:3151 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`; `core_engine/MetronomeDSP.cpp:455 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Si costruisce in M2. ⚠️ Le sezioni create nell'editor nascono `[1, 0, 0, 0]` e col motore di oggi non hanno accento: BUGS v91, Sez.3, marcatura sulla voce «Beat read-only»; il nodo va nel fronte Q-Stage (SCALETTA v20, Sezione H). ⚠️ **MARCATURA 19/10/2026 (A414):** costruita in A397 (`ios_app/QBeats/Models/BeatLightsLayout.swift:65 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`).
9. **Il pannello del mixer, punto 111 della Solo REV18.** Col pannello aperto la console resta viva: Stop ferma, il tasto Mixer chiude. Il pannello si chiude da solo quando la console sparisce (veli fra canzoni, fine scaletta). L'altezza si misura sull'area utile, non sullo schermo (BUGS v91, `TD-mixer-copre-endshow`, voce (a)). Si costruisce in M2/M3. **Motivo:** il pannello che copre l'uscita è il difetto ratificato da Mauro il 30/08 (`TD-mixer-copre-endshow`). Sede: LIBRO v89, riga `2026-10-05` «RATIFICA DELLA SOLO REV18 (PLAYER DEL SOLO, GIRO 1)», decisione c; mandato A396, §4.2 e §4.3 [R]. ⚠️ **MARCATURA 19/10/2026 (A414):** costruita in A397 e A398, collaudata; in BUGS v92 `TD-mixer-copre-endshow` è chiuso, e il canale azzerato che passa allo show dopo è un ticket suo (paragrafo «Overlay mixer», marcato).

---

## IL 2D NEL MOTORE DOPO LA B2d — invarianti (voci ferme del giro dei canonici, incise A395)

> Voci di BOX5 rimaste ferme nei congedi del referee (25/09, §3.4; 26/09, §3.5; 01/10, §7.3; 02/10, §3.1 D). Simboli misurati da CC a `bd58f621bf60a0c19205b9019141e6290fa2a7c2`; i fatti di collaudo sono [R]. Le regole e le parole del Follower stanno nel LIBRO (sottosezione «Stati del Follower (2D)» e righe dal `2026-09-23` al `2026-10-02`) e nei fogli ratificati (2D-QUATER; per il giro del Follower la SYNC REV8): qui solo ciò che il motore garantisce. ⚠️ **MARCATURA 19/10/2026 (A414):** il piano della decisione A (referto A399, §7.6 e §14 [R]) porta qui, quando M4 sarà costruito, la finestra D6 col lato futuro e il seme d'ingresso per costruzione.

- **Da solo il Follower non segue Link, né tempo né fase.** `FollowerLinkFollowDecision` (`ios_app/QBeats/Models/FollowerLinkFollowDecision.swift:39 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`): in sync sì, da solo no, FUORI come prima. Le strade da cui Link entra nel click sono due, il richiamo del tempo e la correzione di fase a ogni buffer (referto B2c, `HANDOFF/MISURE_CC_2026-10-01_A386-2D-FASE-B2c-DA-SOLO.md`, §2 [R]). Al loro posto, da solo, c'è la linea del tempo propria, `OwnClockTimeline` (`ios_app/QBeats/Models/OwnClockTimeline.swift:26 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`): un'ancora (ora, battito) e il tempo della propria sezione, riancorata a ogni cambio di tempo; riassorbe i ritardi dei buffer come fa la correzione di fase in sync (referto B2c, §1.4 e §3.5 [R]). Costruita nella B2c (`164a814`); ascoltata a orecchio al collaudo del 01/10, test C1_FIX e C5, con esito positivo (referto `HANDOFF/MISURE_CC_2026-10-02_A386-CANONICI-LIBRO.md`, §1.1 [R]).
- **La W2 solo in sync.** `FollowerLinkWriteDecision.boundaryTempoWrite` (`ios_app/QBeats/Models/FollowerLinkWriteDecision.swift:62 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`): da solo il Follower non scrive il tempo in Link. Decisione di Mauro del 01/10 (LIBRO, riga `2026-10-01` «LA W2 SOLO IN SYNC: DA SOLO IL FOLLOWER NON SCRIVE IL TEMPO IN LINK»), costruita nella B2c-BIS (`164a814`).
- **Il Follower ascolta il Direttore ogni 0,25 s,** su un timer suo, su audioQueue (`AudioEngine.startFollowerListen`, `ios_app/QBeats/AudioEngine.swift:1607 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`; `DirectorSignalCadence.listenPeriodSeconds`, `ios_app/QBeats/Models/DirectorSignalCadence.swift:28 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`). Da Follower su audioQueue i timer sono quindi due, il battito a 1 s e l'ascolto: la scelta di un timer solo (Q17 del 2D) è superata (congedo del referee del 02/10, §2, risposta 1 al referto B2d [R]). La soglia del «non sento» resta 3 s; una perdita vera si vede fra 3,0 e 3,6 s dall'ultimo arrivo (stesso congedo, §1 [R]). ⚠️ **MARCATURA 19/10/2026 (A414) — Q17, DA A412.** Su `audioQueue` i timer sono fino a quattro: due periodici, il battito a 1 s e l'ascolto a 0,25 s, e due a colpo singolo, armati solo nell'attesa di un rientro o di uno Stop di fine canzone (voce 13 del messaggio di `1314127e`; referto del seguito 3 di A412, §5, punto 3 [R]). Il commento di `ios_app/QBeats/AudioEngine.swift:1945 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c` ne conta ancora due.
- **La ripetizione del Direttore gira su quattro valori:** `DirectorReannounceDecision.Cycle.length` (`ios_app/QBeats/Models/DirectorReannounceDecision.swift:54 @ bd58f621bf60a0c19205b9019141e6290fa2a7c2`), uno più delle ripetizioni che stanno nella soglia. L'ora d'avvio ripetuta sta entro 2 ms da quella vera, 3 ms nel caso raro: accettato dal referee (congedo del referee del 02/10, §1 [R]). Costruita nella B2d (`246e98d`).
- **La riga armata pulsa** (`ArmedNamePulse` in `FollowerOutView`, B2d), con lo stesso periodo del gigante del velo: `QLiveStage.Veil.pulsePeriod`, 2,2 s per mezza corsa (precisazione in «Overlay Standby»). Periodo e fase li decide il disegno (congedo del referee del 02/10, §2, risposta 6 al referto B2d [R]).
- **Limiti noti del 2D, in BUGS v91:** `TD-cambio-di-ruolo-a-show-aperto-lascia-valori-vecchi`, `TD-follower-avviato-dal-debug-non-si-ferma`, `TD-interruzione-in-da-solo`, `TD-phase-sync-due-righe-per-buffer`, `TD-campionatore-del-timbro-acceso`, `TD-direttore-ripete-suona-letto-da-link`, `TD-velo-di-mezzo-secondo-fra-ready-e-player`; l'eco di una scrittura propria in `TD-follower-scrive-il-tempo-su-link`; due osservazioni del collaudo A386 in Sez.4.

---

## IL DIRETTORE IN CRISI E IL SOLO INERTE — SCELTE TECNICHE DEL REFEREE E INVARIANTI (A408-A412)

> Le scelte tecniche T1-T13 del referee sul referto A409, dalla sua ratifica del 16/10 (mandato A414, §2.5 [R]), e gli invarianti delle decisioni del referee nei messaggi di `de215554` (A408), `2e4eadb8` (A410), `67e1d2f5` (A411) e `1314127e` (A412), ognuno con lo stato e la riga a `1314127e6c18c5a599cef0d57f40f62f15c02e8c`. Le decisioni di Mauro stanno nel LIBRO: righe `2026-10-16` «IL DIRETTORE IN CRISI» e `2026-10-17` «SOLO E LINK». Il passo 3 e i passi 2B e 2C del Follower sono nella SCALETTA v21, Sezione I, punti 3 e 4.

### Le scelte T1-T13

- **T1 — il coordinatore nel motore, su audioQueue; la stanza muove solo il runner.** Costruita in A412: col Direttore muto in canzone ogni avvio legge il coordinatore (`ios_app/QBeats/AudioEngine.swift:3091-3120 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; `ios_app/QBeats/Models/DirectorRejoinDecision.swift:52 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), e la stanza porta il runner alla sezione senza avviarlo (`ios_app/QBeats/SetlistRunner.swift:349 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`).
- **T2 — il righello primario in battiti di Link, i secondi come controllo, tolleranza 1/8 di battito, disaccordo = non certo.** Costruita in A410: `ios_app/QBeats/Models/ShowClock.swift:187 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/Models/ShowClock.swift:302 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`.
- **T3 — `armSharedJoin` con un bersaglio; il ramo del Follower identico.** Costruita in A412: `ios_app/QBeats/AudioEngine.swift:1383 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`.
- **T4 — dopo il rientro il Direttore segue Link fino al Play dopo; niente `ABLLinkForceBeatAtTime` dopo un rientro.** Costruita in A412: `ios_app/QBeats/AudioEngine.swift:612 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, alzata al fuoco (`ios_app/QBeats/AudioEngine.swift:3508 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`) e abbassata all'avvio dopo (`ios_app/QBeats/AudioEngine.swift:3751-3752 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`).
- **T5 — margine 150 ms e primo buffer a un'ora; se in ritardo, la battuta dopo.** Costruita in A412 e nei seguiti 2 e 3: il margine (`ios_app/QBeats/Models/DirectorRejoinDecision.swift:293 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), al più quattro salti (`ios_app/QBeats/Models/DirectorRejoinDecision.swift:251 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), il primo buffer con `scheduleBuffer(_:at:)` dopo una scorta muta (`ios_app/QBeats/Models/DirectorRejoinDecision.swift:372 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:401 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), l'armamento sul timer stretto (`ios_app/QBeats/AudioEngine.swift:3278 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). ⚠️ **MARCATURA 01/11/2026 (A422) — IL MARGINE È max(150 ms, D + 80 ms); IL LETTORE LENTO.** Seguito 2 di A421, par. 2: il margine del bersaglio e dell'armamento è il più grande fra 150 ms e D più 80 ms (`DirectorRejoinDecision.rejoinMarginSeconds`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:336 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `baseMarginSeconds`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:318 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `marginReserveSeconds`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:321 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), con D la distanza del primo buffer, la scorta più la latenza d'uscita, letta dalla sessione in quel momento (`firstBufferDistanceSeconds`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:327 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), a ogni decisione e all'armamento (`rejoinMarginNowQ`, `ios_app/QBeats/AudioEngine.swift:3304 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). Con le cuffie col filo e l'altoparlante resta 150 ms; con la cassa Bluetooth del 29/10 è 249,6 ms. Un bersaglio già non raggiungibile all'armamento si arma per adesso col segno «lettore-lento» (`slowPlayerAtArming`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:346 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`): al fuoco in ritardo va al coordinatore con lo stesso conto dei salti. Provati sul campo il 31/10-01/11: la strada D5 col lettore lento e, per caso, il lettore lento col cavo (collaudo corto, Passi 5 e 6 [R]).
- **T6 — sessione ferma senza Stop del Direttore: resta muto sul velo della stessa canzone.** Costruita in A412: `ios_app/QBeats/Models/DirectorRejoinDecision.swift:99 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`. Un'altra app Link che ferma la sessione: BUGS, `TD-altra-app-link-ferma-o-avvia-i-follower`, limite noto della V1.
- **T7 — la ripetizione dice l'intenzione del Direttore.** Da costruire, nel passo 3.
- **T8 — un timer singolo per confine, `SetTempo` all'ora del confine.** Da costruire, nel passo 3.
- **T9 — la politica dello sfondo; niente `beginBackgroundTask`.** Costruita in A412 (§2.8 del messaggio): `ios_app/QBeats/Models/LinkActivationDecision.swift:92-93 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, sulla strada d'accensione unica; `beginBackgroundTask` compare solo in due commenti (`ios_app/QBeats/AudioEngine.swift:3831 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/Models/LinkActivationDecision.swift:88 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`).
- **T10 — osservatori di iOS 27 solo di registro, se l'SDK della CI li ha.** Non costruita: la CI compila con l'SDK di iOS 26.5, dove le tre notifiche non ci sono (messaggio di `2e4eadb8` [R]). BUGS, `TD-ios-27-depreca-la-notifica-d-interruzione`. ⚠️ **MARCATURA 22/10/2026 (A417) — LA DIREZIONE CAMBIA: NEL PASSO 2 LE NOTIFICHE DI CICLO DI VITA SERVONO ALLA CURA, NON SOLO AL REGISTRO.** Il 22/10 la fine dell'interruzione non è arrivata in quattro interruzioni, su iOS 27.0.1 e su iPadOS 18.7.10 (BUGS v93, `TD-fine-interruzione-senza-shouldresume`, marcatura del 22/10); il ticket è ora `TD-sessione-audio-spenta-dopo-interruzione-o-sfondo`, che assorbe `TD-ios-27-depreca-la-notifica-d-interruzione`. Nel passo 2 le notifiche di ciclo di vita servono alla cura, con l'SDK di iOS 27 nella CI (oggi 26.5 [R CC]); il disegno è del mandato del passo 2 (decisione del referee del 22/10 [R]; SCALETTA v22, Sezione J, punto 2).
- **T11 — letture nuove di Link in una cattura senza commit, con la guardia `enabled_`; `link_engine_beat_at_time`, che committa, non si usa per leggere.** Costruita in A410, con due campi in più nel seguito 2 di A412: `ios_app/QBeats/LinkEngine.mm:890 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/LinkEngine.mm:919 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`. `link_engine_beat_at_time` resta senza guardia e senza chiamanti (BUGS, `TD-linkkit-funzioni-app-fuori-dal-main`).
- **T12 — superata da Mauro:** il Solo inerte (qui sotto).
- **T13 — il conteggio e l'ingresso per battito costruiti una volta, per Direttore e Follower.** Il conteggio è costruito in A410 senza niente che sia solo del Direttore (`ios_app/QBeats/Models/ShowClock.swift:184 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; messaggio di `2e4eadb8` [R]); l'uso del Follower è nei passi 2B e 2C, da costruire.

### Gli invarianti

- **L'accensione di Link ha una strada sola** (A411): `applyLinkActivationQ` (`ios_app/QBeats/AudioEngine.swift:4905 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`) con `LinkActivationDecision` (`ios_app/QBeats/Models/LinkActivationDecision.swift:23 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`): Link attivo vuol dire levetta accesa, ruolo Director o Follower, non sospeso dallo sfondo e l'app che non si chiude. Alla nascita Link si spegne (riga «Link — init silente», marcata).
- **Nel Solo, il lucchetto** (A411): `SoloInertDecision` (`ios_app/QBeats/Models/SoloInertDecision.swift:26 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`), letto su ogni strada del motore: dal Solo non esce niente verso Link e niente entra.
- **Nessuna crisi manda Stop a Link** (A412): `ios_app/QBeats/Models/CrisisStopDecision.swift:76 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; le chiamate a `link_engine_stop` rimaste sono del Direttore (messaggio di `1314127e`, §2.10 [R]).
- **Il reset dei servizi audio** (A408): tre stati e la loro tabella (`ios_app/QBeats/Models/MediaServicesResetDecision.swift:90 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); motore e nodi si scrivono solo su `audioQueue`; gli oggetti nuovi entrano in uso solo dopo una `setActive` riuscita (decisione 1 del referee, messaggio di `de215554` [R]).
- **Il Direttore muto non ribatte il tempo su Link,** nemmeno mentre aspetta il rientro (A412, seguito 1): `ios_app/QBeats/Models/DirectorTempoRebroadcastDecision.swift:21 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`.
- **Le due attese che mirano a un'ora,** l'armamento del rientro e lo Stop di fine canzone, stanno su un timer a colpo singolo col flag `.strict` e un margine di 1 ms, su `audioQueue` (A412, seguito 3): `ios_app/QBeats/Models/StrictOneShotTimer.swift:28 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/Models/StrictOneShotTimer.swift:57-59 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/AudioEngine.swift:628-629 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`. Le altre attese su `asyncAfter` non mirano a un'ora. Il banco controlla quello che il timer tiene, non quando il sistema lascia il lavoro (BUGS, `TD-lavoro-del-timer-vivo-dopo-lo-scatto`).
- **Il primo click del rientro esce dopo una scorta di buffer muti** (strada B, A412 seguito 2/2): `ios_app/QBeats/Models/DirectorRejoinDecision.swift:372 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `ios_app/QBeats/Models/DirectorRejoinDecision.swift:401 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; le strade A e C le ha scartate il referee (messaggio di `1314127e` [R]).
- **Conto e rientro sulla numerazione della sessione** (A412, seguito 2/1): il quantum 1e6 (`ios_app/QBeats/Models/DirectorRejoinDecision.swift:336 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`). L'intestazione di LinkKit dice che il valore del battito è proprio di ogni istanza, mentre la fase rispetto al quantum è condivisa (`Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h:280-286 @ 490a3632e48ae9778f5f36d3a1e876a6099219b4`). Il limite (voce 13 del messaggio di `1314127e` [R]): vale finché la linea propria e quella della sessione distano meno di mezzo milione di battiti (Ableton Link, include/ableton/link/Phase.hpp, righe 62-82, @ 5ba907ae).
- **L'ingresso del Follower resta su `asyncAfter` fino a M4** (A412, seguito 3; decisione del referee [R]): `ios_app/QBeats/AudioEngine.swift:1692-1693 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`. Quando userà il timer stretto, vale la stessa regola: niente di nostro catturato nel gestore (referto del seguito 3 di A412, §5 [R]).
- **La mappa della canzone arriva al motore a ogni avvio di canzone** (A410), dal runner (`ios_app/QBeats/AudioEngine.swift:2585 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`): il conto in silenzio usa la copia locale della scaletta (BUGS, `TD-scalette-non-verificate`).
- **LinkKit fuori dal deposito** (A404; mandato A414, §2.10 [R]): la CI scarica `LinkKit-4.0/LinkKit.zip` dalla release di Ableton e ne controlla lo sha256 (`.github/scripts/fetch_linkkit.sh:17-19 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`); la storia del deposito resta com'è. Florian (Ableton), verbatim: «Having the framework still in the history is not ideal, but ok. There is no newer build of LinkKit. Let me know if it works for you!»

### Nota di coda — `Vendors/AbletonLink/` e `ABLLink.h` non sono più nel deposito

- Da A404 (`2ad74f8d`, 14/10/2026) le righe di questo file che citano `Vendors/AbletonLink/` o `ABLLink.h` puntano a un file che a `1314127e` non c'è.
- **Inventario** [M] (sonda `Vendors/AbletonLink` e `ABLLink\.h` sul blob di `1314127e`; referto A404, §4.5): `BOX5_QBEATS.md:653 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c` (tutte e due) e `BOX5_QBEATS.md:1195 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`. In V55 la seconda si sposta (referto A414, §6).
- **Come si legge:** dalla storia, `git show 490a3632e48ae9778f5f36d3a1e876a6099219b4:Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h`, o dalla release LinkKit 4.0, uguale (messaggio di `2ad74f8d`). Niente marcature riga per riga.

## L'USCITA AUDIO — SCELTE TECNICHE DEL REFEREE E INVARIANTI (A415-A416)

> Le scelte tecniche 1-15 del referee sul §9.8 del referto A415 (`HANDOFF/MISURE_CC_2026-10-20_A415-INDAGINE-USCITA-AUDIO.md`), dalla sua verifica del 20/10, §4 (mandato A417, §2.4 b [R]: qui in breve, il testo intero è nella verifica), e gli invarianti delle voci per BOX5 dei referti A416 (`HANDOFF/MISURE_CC_2026-10-21_A416-USCITA-AUDIO-PASSO-1.md`, Aperto 13) e del seguito 2 di A416 (`HANDOFF/MISURE_CC_2026-10-21_A416-SEGUITO-2.md`, Aperto 11), con le decisioni del referee sui loro Aperti, del 21/10, nel messaggio di `0df758ea`; ognuno con lo stato e la riga a `0df758ea56451fabb1fae5810acf7799a5807b78`. Le decisioni di Mauro stanno nel LIBRO: righe `2026-10-20` «LE CINQUE RISPOSTE DI MAURO SULL'USCITA AUDIO…», `2026-10-21/22` «LA SUONERIA…» e `2026-10-22` «LE BASI DELLA VERSIONE 2…». I passi 2 e 3 sono nella SCALETTA v22, Sezione J, punti 2 e 7.

### Le scelte 1-15

- **1 — Il buco del render si vede con lo scarto fra l'orologio e i campioni programmati, calcolato su audioQueue.** Costruita in A416, solo registro: `RenderGapMeter` (`ios_app/QBeats/Models/RenderGapMeter.swift`), letto a ogni `scheduleNextBuffer` prima del blocco della fase (`ios_app/QBeats/AudioEngine.swift:6566-6568 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), con la riga `[RENDER]` (`ios_app/QBeats/AudioEngine.swift:6291 @ 0df758ea56451fabb1fae5810acf7799a5807b78`).
- **2 — La soglia del buco: tre buffer sopra la base, provvisoria.** Costruita provvisoria in A416 (`ios_app/QBeats/Models/RenderGapMeter.swift:32 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); si fissa nel passo 2 coi dati del collaudo (decisione 5 del referee sugli Aperti di A416, nel messaggio di `0df758ea` [R]). I dati: BUGS v93, P11, marcatura del 22/10. ⚠️ **MARCATURA 01/11/2026 (A422):** fissata nel passo 2a: la riga del buco resta a tre buffer; la crisi da misuratore del Direttore ha una soglia sua, 75 ms in A421 e dal seguito 2 la soglia della «B» di Mauro (parte «IL PASSO 2A, PEZZI 1 E 2 (A419-A421 E I SEGUITI 1-4)» qui sotto, U7).
- **3 — Il Direttore dopo un buco: crisi, poi coordinatore, poi rientro (T4, T5); nel buffer del buco né assert né correzione; niente click in ritardo** (LIBRO, riga `2026-09-20` «MOTORE IN RITARDO SUL BERSAGLIO…»). Il passo 2 sceglie coi dati il segnale più presto per la crisi: il cambio di percorso con un'uscita tolta o aggiunta, oppure il misuratore. Da costruire, nel passo 2. ⚠️ **MARCATURA 01/11/2026 (A422):** costruita nel passo 2a con U1, U7 e U8 (parte «IL PASSO 2A, PEZZI 1 E 2 (A419-A421 E I SEGUITI 1-4)» qui sotto): il segnale più presto è la notizia del percorso, il misuratore è la rete per il resto. La parte «nel buffer del buco né assert né correzione» vale dentro la crisi; sotto la soglia in canzone, e fuori da una canzone per ogni buco, la correzione nel buffer del buco resta e il Direttore segue Link fino al Play dopo (U8, decisione del referee del 23/10; referto A421, Aperto B.1). Dal seguito 2 la soglia è quella della «B» di Mauro del 30/10, e il silenzio del buco lo dà il guardiano. La premessa «la notizia arriva col render fermo» non vale sempre (stessa parte).
- **4 — Il motore durante la crisi: l'arresto locale, lettore e motore, come all'inizio di un'interruzione; il lettore non si ferma mai dentro il richiamo di completamento; l'arresto gira su audioQueue.** Da costruire, nel passo 2, con BUGS v93 `TD-finestra-dell-arresto-fuori-dalla-coda`. ⚠️ **MARCATURA 01/11/2026 (A422):** diventata U10 (B), una strada d'arresto sola sulla coda (decisione del referee del 23/10, che cambia quella del 21/10 sul contatore; referto A420, Aperto 10), costruita in A420 (`stopPlayerAndEngineQ`, `ios_app/QBeats/AudioEngine.swift:4251 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) e collaudata il 24/10; BUGS v94, `TD-finestra-dell-arresto-fuori-dalla-coda`, chiuso.
- **5 — Il conto del Follower dopo un salto: no, fuori da questo lavoro.** Va alla SCALETTA, Sezione I, punto 4. Sul Follower il buco si misura e si scrive nel registro: lo fa già il misuratore della scelta 1 (il 22/10, righe `[RENDER] … ruolo:follower`: BUGS v93, `TD-control-center-slide-audio`, marcatura del 22/10). Il ticket: BUGS v93, `TD-cuffie-con-filo-sul-follower`.
- **6 — La fonte della frequenza: il formato d'uscita del nodo d'uscita, la sessione di riserva se vale zero.** Costruita in A416: `outputSampleRateQ` (`ios_app/QBeats/AudioEngine.swift:6197-6199 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), la regola in `ios_app/QBeats/Models/SampleRateDecision.swift`, letta da `applySampleRateQ` (`ios_app/QBeats/AudioEngine.swift:6209-6212 @ 0df758ea56451fabb1fae5810acf7799a5807b78`).
- **7 — Frequenza cambiata a motore acceso: arresto esplicito, poi ripartenza dalla regola.** Costruita in A416 al cambio di percorso (`ios_app/QBeats/AudioEngine.swift:7511-7524 @ 0df758ea56451fabb1fae5810acf7799a5807b78`; la ripartenza a `ios_app/QBeats/AudioEngine.swift:7553-7554 @ 0df758ea56451fabb1fae5810acf7799a5807b78`). Sul telefono è passata la strada del cambio di configurazione, non questa (BUGS v93, `TD-nodo-d-uscita-con-la-frequenza-vecchia`).
- **8 — Le due guardie di `handleEngineConfigChange`: via lo «skip» della frequenza; al posto dei 20 s una regola di stato; prima l'origine dei 20 s.** Costruita in A416: `EngineConfigChangeDecision` (`ios_app/QBeats/AudioEngine.swift:7933-7938 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); l'origine, il commit `7c0a8aa6875b1cd836b7ea3c0d12a3b5991aea28` del 22/04/2026 (referto A416, §2.3). BUGS v93, `TD-motore-fermo-con-isrunning-vero`, nato chiuso.
- **9 — «Durante lo show»: show aperto e canzone in corso, anche col Direttore muto.** Confermata da Mauro (20/10, risposta 4). Da costruire nel passo 3, con la regola dell'altra app.
- **10 — La ripresa dell'audio: un tentativo al secondo col Direttore muto in canzone, senza tetto, fino a fine canzone; un solo meccanismo di ripresa vivo alla volta, col gettone di oggi; il battito a 1 s non si somma ai venti tentativi del catch.** Da costruire, nel passo 3.
- **11 — La copia morta del ponte del tap: via.** Costruita in A416: `qbeats_link_pending_set_sample_rate`, `_load_sample_rate` e il campo sono usciti (`ios_app/QBeats/QBeatsAtomics.h:27-28 @ 0df758ea56451fabb1fae5810acf7799a5807b78`, `ios_app/QBeats/QBeatsAtomics.c:13 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); a `0df758ea` il nome compare solo nei commenti [M].
- **12 — La durata del buffer preferita si ricalcola sulla frequenza vera, 512 campioni a ciclo; la frequenza preferita resta 48000, l'app non la insegue.** Costruita in A416: la preferita a 48000 in `setupSession` (`ios_app/QBeats/AudioEngine.swift:6004-6006 @ 0df758ea56451fabb1fae5810acf7799a5807b78`; `ios_app/QBeats/Models/SampleRateDecision.swift:55 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), la durata richiesta alla frequenza vera in `applySampleRateQ` (`ios_app/QBeats/AudioEngine.swift:6232-6235 @ 0df758ea56451fabb1fae5810acf7799a5807b78`). Il limite: la richiede solo quando cambia la frequenza (voce 7 del messaggio di `0df758ea` [R]; BUGS v93, `TD-altra-app-audio-durante-lo-show`, marcatura del 22/10).
- **13 — L'ordine: passo 1 una frequenza sola, col misuratore solo di registro; passo 2 il buco è una crisi; passo 3 l'altra app audio.** Il passo 1 è A416 (`0df758ea`), collaudato il 21-22/10; i passi 2 e 3 sono nella SCALETTA v22, Sezione J, punti 2 e 7, con la cura della presa della griglia fra i due (punto 3).
- **14 — Le righe in più del passo 1: il buco col cambio di percorso vicino (motivo e momento); il formato con la preferita e l'ottenuta.** Costruita in A416: la riga `[RENDER]` porta `percorso`, `percorso_ms` e `configurazione` (`ios_app/QBeats/AudioEngine.swift:6291 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); la riga `[FORMATO]` porta `preferita` e `fonte` (`ios_app/QBeats/AudioEngine.swift:6241 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); la prova della frequenza scrive chiesta, preferita e ottenuta (`ios_app/QBeats/AudioEngine.swift:4721 @ 0df758ea56451fabb1fae5810acf7799a5807b78`).
- **15 — Il collaudo della frequenza riproducibile: un modo solo in Debug, spento di base.** Costruita in A416: `debugRequestPreferredSampleRate` (`ios_app/QBeats/AudioEngine.swift:4711 @ 0df758ea56451fabb1fae5810acf7799a5807b78`, dentro il `#if DEBUG` di `ios_app/QBeats/AudioEngine.swift:4690 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), coi due pulsanti della sezione «USCITA AUDIO · strumenti» (`ios_app/QBeats/DebugView.swift:378-392 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); usata nella prova B4 del 21/10 (messaggio di `0df758ea` [R]).

### Gli invarianti

- **La frequenza ha una fonte sola, il nodo d'uscita (la sessione di riserva), e una mano sola che la porta a tutte le copie, a motore fermo** (A416; referto A416, Aperto 13): `applySampleRateQ` (`ios_app/QBeats/AudioEngine.swift:6201-6209 @ 0df758ea56451fabb1fae5810acf7799a5807b78`). A motore in moto con una copia diversa non scrive niente («fermare-e-ricostruire»): ferma chi chiama. La frequenza si rilegge anche in `start()`, prima del coordinatore (`ios_app/QBeats/AudioEngine.swift:4180 @ 0df758ea56451fabb1fae5810acf7799a5807b78`; Aperto 6 di A416, confermato [R]). Che cosa renda il nodo d'uscita a motore fermo o prima dell'avvio, Apple non lo scrive (Aperto 4 di A416, accettato [R]; BUGS v93, `TD-nodo-d-uscita-con-la-frequenza-vecchia`).
- **Il cambio di configurazione legge solo lo stato: motore fermo con `isRunning` vero ⇒ si riparte, sempre, la ripresa pendente compresa** (A416; Aperto 2 di A416, confermato [R]): `ios_app/QBeats/AudioEngine.swift:7933-7938 @ 0df758ea56451fabb1fae5810acf7799a5807b78`.
- **Il cambio di percorso con la frequenza cambiata a motore in moto ferma prima di ricostruire** (A416): `ios_app/QBeats/AudioEngine.swift:7511-7524 @ 0df758ea56451fabb1fae5810acf7799a5807b78`; la crisi ha la causa «configurazione» (`ios_app/QBeats/AudioEngine.swift:7517 @ 0df758ea56451fabb1fae5810acf7799a5807b78`; Aperto 3 di A416, confermato: le cuffie avranno una causa loro nel passo 2 [R]).
- **Il misuratore del buco è solo di registro, con la soglia provvisoria** (A416): le scelte 1, 2 e 14 qui sopra. ⚠️ **MARCATURA 01/11/2026 (A422):** non più solo di registro. Dal pezzo 2 (A421) il misuratore è anche il segnale della crisi del Direttore (U7, poi la soglia della «B»), e dal seguito 2 dà l'ora al guardiano (parte «IL PASSO 2A, PEZZI 1 E 2 (A419-A421 E I SEGUITI 1-4)» qui sotto).
- **Lo stato «interruzione di sistema in corso» è separato dalla ripresa** (A416, seguito 2; voce 17 del messaggio di `0df758ea`): `_interruptionRouteQ` (`ios_app/QBeats/AudioEngine.swift:900 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), accanto a `isAudioInterrupted`. Si alza all'inizio di ogni interruzione (`ios_app/QBeats/AudioEngine.swift:7156 @ 0df758ea56451fabb1fae5810acf7799a5807b78`) e si abbassa alla fine (`ios_app/QBeats/AudioEngine.swift:7248 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), a ogni attivazione riuscita della sessione (`ios_app/QBeats/AudioEngine.swift:5898 @ 0df758ea56451fabb1fae5810acf7799a5807b78`, `ios_app/QBeats/AudioEngine.swift:6014 @ 0df758ea56451fabb1fae5810acf7799a5807b78`) e a ogni avvio riuscito del motore (`ios_app/QBeats/AudioEngine.swift:4269 @ 0df758ea56451fabb1fae5810acf7799a5807b78`); la regola è `ios_app/QBeats/Models/InterruptionRouteDecision.swift`, la riga [INTERRUZIONE-SISTEMA] è a `ios_app/QBeats/AudioEngine.swift:6255-6266 @ 0df758ea56451fabb1fae5810acf7799a5807b78`. Il terzo abbassamento resta [Probabile] (Aperto 2 del seguito 2, accettato [R]); il 22/10 si è visto come il seguito 2 lo aspettava: al primo Play dopo una fine mai arrivata, «abbassato da:motore-avviato prima:1» con la `AVAudioSessionDidBecomeActiveNotification` di sistema accanto (registro `LOG_COLLAUDI\COLLAUDO PROVE BREVI\QBeats_registro_iPhone_2026-10-22_16-02-39.txt` su E:, 2853879 B, sha256 `46f063156ed8eb22ec898e711ed02d388bea3378f576c2f5259f8c51b8e4796a`, righe 15173 e 15191, 15:53:45) [M].
- **Durante un'interruzione di sistema il cambio di percorso non tocca né la sessione né il motore: si rimanda e si esegue una volta, alla fine che passa dalla ricostruzione o al primo avvio** (A416, seguito 2; referto del seguito 2, Aperto 11): il rimandato a `ios_app/QBeats/AudioEngine.swift:7449-7472 @ 0df758ea56451fabb1fae5810acf7799a5807b78`; eseguito alla fine a `ios_app/QBeats/AudioEngine.swift:7360-7366 @ 0df758ea56451fabb1fae5810acf7799a5807b78` e all'avvio a `ios_app/QBeats/AudioEngine.swift:4172-4179 @ 0df758ea56451fabb1fae5810acf7799a5807b78`. **Provato sul telefono la prima volta il 22/10** (giro di prove brevi [R]; righe rilette da CC [M]): «[ROUTE] rimandato eseguito contesto:avvio», col Direttore alle 15:53:45 (registro `LOG_COLLAUDI\COLLAUDO PROVE BREVI\QBeats_registro_iPhone_2026-10-22_16-02-39.txt` su E:, 2853879 B, sha256 `46f063156ed8eb22ec898e711ed02d388bea3378f576c2f5259f8c51b8e4796a`, riga 15171) e col Solo alle 16:31:33 (registro `LOG_COLLAUDI\COLLAUDO PROVE BREVI\QBeats_registro_iPhone_2026-10-22_16-32-52.txt` su E:, 717312 B, sha256 `ca867f0fe4c27675e5596f9adb15038478e5337c628542e681bf4d52e4f4bf0a`, riga 3932).
- **La regola del referee del 21/10** (congedo del referee del 21/10, §3; voce 17 del messaggio di `0df758ea`; mandato A417, §2.5 i [R]), verbatim: «durante un'interruzione niente che possa attivare la sessione; e un ramo nuovo che tocca sessione o motore si prova anche dentro un'interruzione.» ⚠️ **MARCATURA 01/11/2026 (A422) — LA REGOLA RESTA; UN'ECCEZIONE, DAL SEGUITO 1 DI A421.** Con l'interruzione di sistema in corso nessuna ripartenza automatica tocca sessione o motore (`InterruptionActivationDecision.allowsActivation`, `ios_app/QBeats/Models/InterruptionActivationDecision.swift:117 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), con una sola eccezione: la catena del ritorno in primo piano del Direttore muto in canzone il cui tentativo 0 trova lo stato già alto (D5), coi suoi tentativi e la rete a 5 s (`exceptionHolds`, `ios_app/QBeats/Models/InterruptionActivationDecision.swift:104 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). Il motivo: la fine dell'interruzione che non arriva, e quella catena è la strada d'uscita (referto del seguito 1, Aperto A.2 e B.1; BUGS v94, `TD-sessione-audio-spenta-dopo-interruzione-o-sfondo`, 🔴 ALTA). I prezzi restano in quel ticket, per il passo 2b. Il Play del batterista non è una ripartenza automatica: tocca sessione e motore anche dentro un'interruzione (referto del seguito 1, Aperto C).
- **I testi della vista di debug restano in italiano:** la vista esiste solo in DEBUG (Aperto 11 di A416, accettato [R]).
- **Le righe di registro cambiate da A416** (referto A416, §7.1 e Aperto 8; confermate dal referee il 21/10 [R]): «QA-3 sampleRate aggiornato» non c'è più, la sostituisce `[FORMATO]`; non ci sono più «handleEngineConfigChange: SR mismatch … skip» e «Config change post-interruption skip»; la riga `routeChange reason=` porta il nome del motivo e le uscite di prima e di adesso col loro tipo; ci sono in più `fonte:` in `[FORMATO]` e `tempoCampioni`, `copiaSR`, `dspSR` in `[TEMPO-CLICK]` (Aperto 7, confermati [R]).

### Da guardare nel passo 2

Le note a margine del referto del seguito 2 di A416, Aperto 8 (al giro dei canonici per decisione del referee del 21/10 [R]):
- Apple chiede i canali preferiti dopo l'attivazione, il codice li chiede prima: il commento di `configureSessionChannels` dice «Chiamare DOPO setCategory e PRIMA di setActive — invariante iOS» (`ios_app/QBeats/AudioEngine.swift:6394 @ 0df758ea56451fabb1fae5810acf7799a5807b78`). ⚠️ **MARCATURA 01/11/2026 (A422):** ancora da fare: il commento è a `ios_app/QBeats/AudioEngine.swift:8283 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; nessun mandato l'ha preso (per il referee: referto A422, §5).
- Il commento che lega il formato del nodo d'uscita alla `setActive` (`ios_app/QBeats/AudioEngine.swift:6112-6114 @ 0df758ea56451fabb1fae5810acf7799a5807b78`) non trova appoggio nelle pagine Apple lette. ⚠️ **MARCATURA 01/11/2026 (A422):** ancora da fare: il commento è a `ios_app/QBeats/AudioEngine.swift:7979-7981 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; nessun mandato l'ha preso (referto A422, §5).
- Nella documentazione di iOS 27 `AVAudioEngine.connect(_:to:format:)` e `AVAudioPlayerNode.play()` hanno la disponibilità che finisce a 27.0 (con l'SDK 26.5 della CI oggi niente); con loro `installTap(onBus:bufferSize:format:block:)` (referto A415, doc 37 e doc 61). Anche nella SCALETTA v22, Sezione J, Parte B. ⚠️ **MARCATURA 01/11/2026 (A422):** ancora da fare; resta nella SCALETTA, Sezione J, Parte B (SCALETTA v23, Sezione K, Parte B).
- Il commento «SOLO QUI: reset stato interruzione» (`ios_app/QBeats/AudioEngine.swift:5892 @ 0df758ea56451fabb1fae5810acf7799a5807b78`) è inesatto: le scritture che abbassano `isAudioInterrupted` sono quattro (`ios_app/QBeats/AudioEngine.swift:3951 @ 0df758ea56451fabb1fae5810acf7799a5807b78`, `ios_app/QBeats/AudioEngine.swift:5608 @ 0df758ea56451fabb1fae5810acf7799a5807b78`, `ios_app/QBeats/AudioEngine.swift:5893 @ 0df758ea56451fabb1fae5810acf7799a5807b78`, `ios_app/QBeats/AudioEngine.swift:7257 @ 0df758ea56451fabb1fae5810acf7799a5807b78`). ⚠️ **MARCATURA 01/11/2026 (A422):** ancora da fare: il commento è a `ios_app/QBeats/AudioEngine.swift:7752 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, e le scritture che abbassano `isAudioInterrupted` oggi sono cinque (`ios_app/QBeats/AudioEngine.swift:4350 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, `ios_app/QBeats/AudioEngine.swift:5667 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, `ios_app/QBeats/AudioEngine.swift:7463 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, `ios_app/QBeats/AudioEngine.swift:7753 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, `ios_app/QBeats/AudioEngine.swift:9498 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); una è dell'avvio riuscito, che chiude ogni ripresa in sospeso (seguito 1 di A421, par. 3.5). Nessun mandato l'ha preso (referto A422, §5).

In più, dall'Aperto 9 di A416 (decisione del referee: nel passo 2 [R]): il testo di stato «Click: started SR:…» della vista di debug (`ContentView`) legge la sessione, non la copia del motore. ⚠️ **MARCATURA 01/11/2026 (A422):** fatto in A420 (U14, `9b8803b5`): la riga dice la frequenza della copia, più « sessione:<Hz>» se la sessione ne dice un'altra (`ios_app/QBeats/AudioEngine.swift:6340 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); collaudata il 24/10 (2a.12, «Click: started SR:44100» con la cassa Bluetooth) [R].

### IL PASSO 2A, PEZZI 1 E 2 (A419-A421 E I SEGUITI 1-4)

> Le scelte U1-U16 del referto A419 (`HANDOFF/MISURE_CC_2026-10-23_A419-USCITA-AUDIO-PASSO-2A-DISEGNO.md`, 113892 B, sha256 `b6b961930cbe251a72ecdbcaefda7e3f7e137681ca66de759bc87dbf195d956e`), §3 e §4.1, con le decisioni del referee del 23/10 (referto A420, Aperto 10 [R]), e lo stato di ognuna misurato da CC a `1b7b1a3b4373ee7d45c6938690bc61c49f348c3c` (mandato A422, §5.1). Pezzo 1: A420, `9b8803b5`, collaudato il 24/10. Pezzo 2: A421 e i seguiti 1-4, su master col commit `1b7b1a3b`, collaudato il 28-30/10 e il 31/10-01/11 (messaggio di `1b7b1a3b`, «Collaudo device» [R]). Pezzo 3: U13, da fare (SCALETTA v23, Sezione K, punto 2). Le decisioni di Mauro stanno nel LIBRO, righe dal `2026-10-23` al `2026-11-01`; i ticket in BUGS v94. ⚠️ **Marcatura 20/11/2026 (A438):** il pezzo 3 è fatto: U13 (a) e (c) in 3a (A425), U13 (b) in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`); la parte «IL PASSO 2A, PEZZO 3A (A425-A427)» e il capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61).

#### Le scelte U1-U16

- **U1 — Il segnale: la notizia del cambio di percorso, uscita tolta o aggiunta; il misuratore è la rete per il resto.** Costruita in A421: il gestore del percorso (`handleRouteChange`, `ios_app/QBeats/AudioEngine.swift:9657 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) prende il passo da `OutputRouteDecision.step` (`ios_app/QBeats/Models/OutputRouteDecision.swift:172 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **U2 — «Esterna» è ogni porta che non è l'altoparlante né il ricevitore** (risposta 2 di Mauro del 23/10). Costruita in A421: `OutputRouteDecision.isExternal` (`ios_app/QBeats/Models/OutputRouteDecision.swift:142 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) e `classify` (`ios_app/QBeats/Models/OutputRouteDecision.swift:155 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), dalle porte di prima e di adesso col tipo e l'identificativo, qualunque sia il motivo; l'identificativo non va nel registro.
- **U3 — Il silenzio subito, e il volume con un padrone solo.** Costruita in A421: il volume del mixer principale a 0 nel blocco della coda del gestore del percorso, prima di ogni lettura della sessione, dallo stato puro «uscita zittita» (`OutputSilenceState`, `ios_app/QBeats/Models/OutputRouteDecision.swift:91 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), scritto da una mano sola (`writeOutputVolumeQ`, `ios_app/QBeats/AudioEngine.swift:4498 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); `start()` scrive il volume dallo stato subito prima di `engine.start()` (`applyStartVolumeQ`, `ios_app/QBeats/AudioEngine.swift:4544 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). **Cambiata la parte c (il ritorno del Follower):** nella correzione di A421 il volume torna nella chiamata di `scheduleNextBuffer` che produce il buffer dell'«uno», prima del suo calcolo; dal seguito 1 solo se il primo campione a volume 1 non cade prima della scadenza, se no all'«uno» della battuta dopo (`firstSampleAtVolumeOneTicks`, `ios_app/QBeats/Models/OutputReturnDecision.swift:162 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `checkFollowerReturnQ`, `ios_app/QBeats/AudioEngine.swift:4939 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). La premessa «la notizia arriva col render fermo» non vale sempre: qui sotto.
- **U4 — Le cause nuove: uscita-tolta, uscita-aggiunta, buco-del-render; per il Solo la tolta ferma come lo Stop.** Costruita in A421: `CrisisCause` (`ios_app/QBeats/Models/CrisisStopDecision.swift:44 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), `stopsSolo` (`ios_app/QBeats/Models/CrisisStopDecision.swift:69 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), la causa ricordata (`rememberedCause`, `ios_app/QBeats/Models/CrisisStopDecision.swift:125 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). Per il Solo a motore fermo, dal seguito 3, la memoria della crisi (qui sotto).
- **U5 — «Uscita mancante».** Costruita in A421: lo stato puro con la memoria dell'ultima uscita a volume 1 (`OutputSilenceState`, `ios_app/QBeats/Models/OutputRouteDecision.swift:91 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), riletto a ogni rientro automatico (`refreshOutputMissingQ`, `ios_app/QBeats/AudioEngine.swift:4489 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); col Direttore e l'uscita mancante nessuna ripartenza automatica (`RecoveryDecision.route`, `ios_app/QBeats/Models/RecoveryDecision.swift:87 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), e il suo Play sceglie l'uscita che c'è (D2). **Riscritta dalla «A» di Mauro del 25/10** (LIBRO, riga `2026-10-25`), nel seguito 1: a ogni avvio del Follower che prosegue il percorso si rilegge con la memoria (`ios_app/QBeats/AudioEngine.swift:6042 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), e all'apertura dello show la memoria si azzera (`OutputSilenceEvent.showOpened`, `ios_app/QBeats/Models/OutputRouteDecision.swift:130 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); il Direttore no, il Solo non ha «uscita mancante».
- **U6 — Il ritorno.** Costruita in A421. Il Direttore: 100 ms d'assestamento (`directorSettleSeconds`, `ios_app/QBeats/Models/OutputReturnDecision.swift:97 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), oppure la notifica di configurazione quando la frequenza della sessione è già cambiata, con la riserva a 2 s (`configurationReserveSeconds`, `ios_app/QBeats/Models/OutputReturnDecision.swift:100 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; la scelta, `directorWait`, `ios_app/QBeats/Models/OutputReturnDecision.swift:112 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; il disegno di A419 diceva 1 s), su un timer stretto (`StrictOneShotTimer`, `ios_app/QBeats/Models/StrictOneShotTimer.swift:25 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `armDirectorReturnQ`, `ios_app/QBeats/AudioEngine.swift:4703 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), con le condizioni riguardate allo scatto. Il Follower: il primo «uno» di battuta dopo 0,3 s dalla notizia e dopo la fine d'uscita dei buffer programmati più 40 ms (`followerMinimumSeconds`, `ios_app/QBeats/Models/OutputReturnDecision.swift:102 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `clickTailSeconds`, `ios_app/QBeats/Models/OutputReturnDecision.swift:104 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; la scadenza, `followerDeadlineTicks`, `ios_app/QBeats/Models/OutputReturnDecision.swift:148 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), con le correzioni dei seguiti 1 e 2 (U3 qui sopra; F1, F2, E.1, E.7, E.9 qui sotto).
- **U7 — La soglia della crisi da misuratore.** Costruita in A421 a 75 ms, solo per il Direttore a show aperto in canzone; **cambiata nel seguito 2** dalla «B» di Mauro del 30/10: il tetto è 150 ms (`RenderGapMeter.crisisThresholdSeconds`, `ios_app/QBeats/Models/RenderGapMeter.swift:46 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), e al tempo del motore la soglia è la più piccola fra 150 ms e mezzo battito meno tre buffer del lettore meno P (`ios_app/QBeats/Models/RenderGapMeter.swift:56 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); il verdetto è `RenderGapDecision.verdict` (`ios_app/QBeats/Models/RenderGapDecision.swift:103 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). La riga del buco resta a tre buffer (`thresholdBuffers`, `ios_app/QBeats/Models/RenderGapMeter.swift:37 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **U8 — Il Direttore sotto la soglia segue Link fino al Play dopo (la iii).** Costruita in A421: la riga «[DIR-RIENTRO] segue Link innesco:buco-piccolo|buco-fuori-canzone» (`ios_app/QBeats/AudioEngine.swift:8638 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). Dal seguito 2 sotto la soglia c'è anche il silenzio del buco (il guardiano) e il ritorno dopo il buco (qui sotto).
- **U9 — Il battito in ritardo dopo una correzione che scavalca: contato e non suonato, una regola sola per Direttore e Follower.** Costruita in A421: `LateBeatDecision` (`ios_app/QBeats/Models/LateBeatDecision.swift:25 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; almeno un buffer di ritardo, `mutesLateBeat`, `ios_app/QBeats/Models/LateBeatDecision.swift:62 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). Sotto circa 54,5 BPM una correzione normale che scavalchi il battito pendente potrebbe zittire un battito che a 121 BPM passerebbe (referto A421, Aperto C.4).
- **U10 — (B), una strada d'arresto sola sulla coda.** Costruita in A420: `stopPlayerAndEngineQ` (`ios_app/QBeats/AudioEngine.swift:4251 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); la guardia di `start()` in testa a `reconnectGraphQ` (`ios_app/QBeats/AudioEngine.swift:8043 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **U11 — La generazione della catena dei buffer.** Costruita in A420: `BufferChainGeneration` (`ios_app/QBeats/Models/BufferChainGeneration.swift:29 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), confrontata in `bufferCallbackQ` (`ios_app/QBeats/AudioEngine.swift:8433 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **U12 — «Fermare-e-ricostruire» fusa nella funzione sola della frequenza, tenuta come riserva.** Costruita in A420: `restartForRateChangeQ` (`ios_app/QBeats/AudioEngine.swift:10314 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **U13 — L'accento e la grafica dopo una ripartenza: (a) un'origine sola, (b) la ripartenza automatica del Solo in canzone sulla posizione della canzone, (c) la mappa del Follower per l'avvio in corso.** Da costruire, nel pezzo 3 (SCALETTA v23, Sezione K, punto 2; BUGS v94, `TD-accento-e-grafica-dopo-una-ripartenza-automatica`). ⚠️ **Marcatura 20/11/2026 (A438):** costruita: (a) e (c) in 3a (P1, P4), (b) in 3b (P2), collaudata il 19/11 e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); BUGS v98, `TD-accento-e-grafica-dopo-una-ripartenza-automatica`, chiuso.
- **U14 — La riga di stato della vista di debug dalla copia.** Costruita in A420: «started SR:<copia> buf:<campioni> samples:<n>», più « sessione:<Hz>» se la sessione dice un'altra frequenza (`ios_app/QBeats/AudioEngine.swift:6340 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **U15 — Le righe nuove.** Costruite in A420, A421 e nei seguiti; il catalogo, con un esempio di forma per riga: referto A420, §5; referto A421, §5 e Aperto B.5 (coi valori di `da:` e `attesa:`); referto del seguito 1, §5; referto del seguito 2, §6, con l'errata del referto del seguito 3, §6, punti 2-9 (il punto 1 era sbagliato: la riga «misura buco» del seguito 2 è giusta, referto del seguito 4, §5); referto del seguito 3, §5, dove nei due esempi della misura il terzo buffer si scrive «n+1:-|-» e non «n+1:?» (referto del seguito 4, §5).
- **U16 — Il Direttore fuori da una canzone: tolta ⇒ arresto locale; aggiunta ⇒ come oggi.** Costruita in A421 (`OutputRouteDecision.step`, `ios_app/QBeats/Models/OutputRouteDecision.swift:172 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); dal seguito 1, dopo un «niente» per l'uscita mancante il player va a «fermo». Resta aperto il caso della ripresa pendente lasciata dall'hardware occupato, che a un'aggiunta fa ripartire il click fuori canzone (referto del seguito 1, §5.4 e Aperto D): nel pezzo 3. ⚠️ **Marcatura 20/11/2026 (A438):** il caso aperto della ripresa pendente con la causa «uscita-tolta» è fatto in 3a: con P14 il Direttore fuori canzone fermato dalla tolta non riparte da nessun innesco, ripresa pendente compresa (la parte «IL PASSO 2A, PEZZO 3A (A425-A427)», P14; referto A425 (`HANDOFF/MISURE_CC_2026-11-04_A425-USCITA-AUDIO-PASSO-2A-PEZZO-3A.md`, 95166 B, sha256 `84fb04182e6b664d4d7dffbd378faf1c2d7a1273494142df9132e5ec463c2521`), par. 1, dove il caso «oggi non nasce da solo»); il caso vicino con la causa «interruzione» è C.1, costruita in 3b; le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61).

#### Le regole dei seguiti 2 e 3

- **La soglia della «B»** (seguito 2, par. 4.3; LIBRO, riga `2026-10-30`): la più piccola fra 150 ms e mezzo battito meno tre buffer del lettore meno P, con P la proiezione della correzione di fase (latenza d'uscita più ciclo d'uscita) quando il Direttore non segue ancora Link, zero se lo segue (`ios_app/QBeats/Models/RenderGapMeter.swift:56 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`): a 48 kHz 150 ms fino a circa 165 BPM, 134,7 a 180. Sotto la soglia al più un colpo si conta e non si suona (U9), e il click continua sulla griglia di Link.
- **La somma nella finestra «sync skip»** (seguito 2, par. 4.3; B3 del verificatore): la finestra dei 100 buffer è della catena (si apre con `noteSyncSkipWindowOpenedQ`, `ios_app/QBeats/AudioEngine.swift:5220 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, e la chiudono una catena nuova e l'arresto); la salita dello scarto nella finestra si giudica alla sua chiusura (`windowCloseVerdict`, `ios_app/QBeats/Models/RenderGapDecision.swift:139 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); senza una misura conta il buco.
- **La crisi nella scorta del rientro** (motivo «scorta», `ios_app/QBeats/Models/RenderGapDecision.swift:113 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) e **la crisi per l'uscita esterna sparita** (motivo «uscita-sparita», `ios_app/QBeats/Models/RenderGapDecision.swift:106 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), anche senza la notizia della tolta; la crisi da misuratore la tratta `handleRenderGapCrisisQ` (`ios_app/QBeats/AudioEngine.swift:5123 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **Il guardiano** (seguito 2, par. 4.2): un timer stretto riarmabile (`StrictRearmableTimer`, `ios_app/QBeats/Models/StrictOneShotTimer.swift:135 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) all'ora in cui il misuratore direbbe «buco» (`guardianTicks`, `ios_app/QBeats/Models/RenderGapMeter.swift:128 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), riarmato a ogni chiamata (`armRenderGapGuardianQ`, `ios_app/QBeats/AudioEngine.swift:5167 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); se scatta, il silenzio durante il buco (`fireRenderGapGuardianQ`, `ios_app/QBeats/AudioEngine.swift:5191 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). Il commento del timer cita le fonti di libdispatch (seguito 3, par. 6).
- **Il ritorno dopo il buco, senza aspettare l'«uno»** (decisione del referee del 30/10; LIBRO, riga `2026-10-30`): dopo un buco del render il volume torna alla prima chiamata in cui il primo campione a volume 1, nel caso peggiore, non cade prima della scadenza, cioè la fine d'uscita dei buffer programmati, riletta e mai in discesa, più 40 ms (`checkGapReturnQ`, `ios_app/QBeats/AudioEngine.swift:5344 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `gapReturnStep`, `ios_app/QBeats/Models/OutputReturnDecision.swift:252 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `rereadProgrammedEndTicks`, `ios_app/QBeats/Models/OutputReturnDecision.swift:235 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); mai in una chiamata che salta la correzione; con la memoria esterna e nessuna esterna adesso, la riserva di 2 s che rilegge il percorso. Dopo un cambio d'uscita il Follower torna sull'«uno» (la (a) di Mauro del 23/10).
- **Il margine del rientro e il lettore lento** (seguito 2, par. 2): marcatura del 01/11 a T5, nel capitolo «IL DIRETTORE IN CRISI E IL SOLO INERTE».
- **L'àncora tenuta dal rientro** (seguito 2, par. 3): al fuoco del rientro l'àncora del silenzio resta viva (`_anchorHeldByRejoinQ`, `ios_app/QBeats/AudioEngine.swift:936 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) fino al primo battito contato del rientro uscito (`checkAnchorHeldByRejoinQ`, `ios_app/QBeats/AudioEngine.swift:3192 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), e una crisi in quella finestra la trova; la riga al secondo porta `tenuta:`. Provata sul campo, per caso, al collaudo corto [R].
- **La memoria della crisi del Solo** (seguito 3, par. 2; referto del seguito 3, Aperto A.1): una crisi che non trova niente da fermare non tocca la memoria delle ripartenze; per il Solo a motore fermo, con una causa che non lo ferma, la causa ricordata e «Stop voluto dopo la crisi» restano (`CrisisMemoryDecision`, `ios_app/QBeats/Models/CrisisMemoryDecision.swift:36 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; in `crisisOutcomeQ`, `ios_app/QBeats/AudioEngine.swift:3332 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). BUGS v94, `TD-solo-fermato-riparte-al-cambio-di-modo`.
- **Il silenzio in vigore e chi l'ha scritto** (seguito 3, par. 5): `_lastSilenceWriteQ` (`ios_app/QBeats/AudioEngine.swift:990 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) si scrive solo se lo 0 trova il volume non zittito, e si toglie a ogni passaggio da zittito a non zittito (`noteSilenceLiftedQ`, `ios_app/QBeats/AudioEngine.swift:4526 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); le righe della misura del buco e della tolta lo dicono.
- **F1, F2, E.1, E.7, E.8, E.9, m2, m4, m7** (referto del seguito 2, Aperto A.7), curati nel seguito 2. F1: il volume non torna in una chiamata che salta la correzione, e il ritorno passa alla battuta dopo (`followerReturnStep`, `ios_app/QBeats/Models/OutputReturnDecision.swift:206 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `nextBarInWindow`, `ios_app/QBeats/Models/OutputReturnDecision.swift:81 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), con il riarmo alla prima correzione dopo la finestra che sposta di almeno un buffer (`correctionMovesAtLeastABuffer`, `ios_app/QBeats/Models/OutputReturnDecision.swift:261 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); al collaudo corto non raggiungibile a mano, resta provato dal banco [R]. F2 ed E.8: la scadenza riletta (`rereadProgrammedEndTicks`, `ios_app/QBeats/Models/OutputReturnDecision.swift:235 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`); E.8 curato da lei, decisione del referee del 30/10 [R]. E.1: il ritorno senza un «uno» calcolabile resta prenotato fino all'«uno» calcolabile, al più una battuta dopo la scadenza (`noUnoLimitReached`, `ios_app/QBeats/Models/OutputReturnDecision.swift:274 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). E.7: la memoria prende l'uscita di adesso all'apertura dello show e all'aggiunta col volume a 1 (`showOpened(playingOutputExternal:)`, `ios_app/QBeats/Models/OutputRouteDecision.swift:130 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; `externalPresent(playingAtVolumeOne:)`, `ios_app/QBeats/Models/OutputRouteDecision.swift:110 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). E.9: l'«uno» porta il quantum e riarma col motivo «metro-cambiato» (`refreshUno`, `ios_app/QBeats/Models/OutputReturnDecision.swift:184 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`). m2 e m4: il Solo all'inizio di un'interruzione (`soloAtInterruptionBegin`, `ios_app/QBeats/Models/InterruptionActivationDecision.swift:178 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`): con la ripresa pendente solo lo sgombero, senza riscrivere la causa; a motore fermo la catena chiusa e la causa «interruzione», fermo solo con una ripartenza in corso. m7: i due test riscritti, e due test vuoti tolti. Al collaudo corto [R]: il ritorno del Follower e la «A» del 25/10, superata; il Solo su «Resume from» con la scheda USB e una chiamata, superata.
- **La regola del seguito 1 sulle interruzioni** (con l'eccezione D5): marcatura del 01/11 alla regola del referee del 21/10, qui sopra. E un avvio riuscito chiude ogni ripresa in sospeso: dopo `engine.start()` riuscito `pendingResume`, `pendingResumeBeat` e `isAudioInterrupted` scendono e il contatore della catena sale (seguito 1, par. 3.5; `startClearsPendingWithLine`, `ios_app/QBeats/Models/InterruptionActivationDecision.swift:142 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).

#### La premessa di U3 non vale sempre

La scelta 3 e U3 contavano sulla notizia del percorso arrivata col render fermo. Il 30/10, allo stacco 1 del WAV (collaudo del 28-30/10, Parte 1 · Passo 10 [R]), il render era ripartito prima che l'app leggesse la notizia. Da qui il guardiano del seguito 2, che zittisce all'ora del buco senza aspettare la notizia: il 01/11 ha zittito prima della notizia a tutti gli stacchi (collaudo corto, Passo 5 [R]; mandato A422, §2.2 a e §5.1).

#### Gli invarianti

- **`isRunning` falso su audioQueue ⇒ lettore e motore fermi** (A420; referto A420, Aperto 10): lo stop di lettore e motore sta nello stesso blocco della coda che abbassa `isRunning` (`ios_app/QBeats/AudioEngine.swift:4251 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`), con la riga «[ARRESTO] sulla coda contesto:<…> ms:<…>».
- **La catena dei buffer** (risposta del referee all'Aperto 1 di A420): ogni passaggio di `isRunning` da falso a vero apre una generazione; dentro un avvio ogni catena che comincia ne apre un'altra; un richiamo con una generazione diversa dalla corrente si scarta (`accepts`, `ios_app/QBeats/Models/BufferChainGeneration.swift:42 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **`isPlaying` è lo specchio di `isRunning`** (A421, par. 2.2 e): `ios_app/QBeats/Models/TransportStateDecision.swift:27 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`, pubblicato da una mano sola (`publishIsPlayingQ`, `ios_app/QBeats/AudioEngine.swift:4600 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **Nessun motore in moto a volume 0 senza la sua strada di ritorno** (A421, correzione 2/2, l'invariante del banco `OutputCrisisSequenceTests`): `engineInvariantHolds` (`ios_app/QBeats/Models/OutputRouteDecision.swift:283 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`) e `volumeInvariantHolds` (`ios_app/QBeats/Models/OutputRouteDecision.swift:279 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`).
- **Ogni attesa nuova si annulla** a una tolta, uno Stop, la fine della canzone, la chiusura dello show, l'inizio di un'interruzione, la Lost e il reset, un cambio di ruolo o Link spento, una ripartenza del motore (`cancelOutputReturnsQ`, `ios_app/QBeats/AudioEngine.swift:4551 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; A421, par. 2.3 b); `start()` non annulla il ritorno del Direttore che aspetta (referto del seguito 1, §1.3 e Aperto A.6).
- **Un cambio di ruolo, o Link spento dall'utente, col motore in moto a volume 0:** arresto locale come lo Stop, nessuno Stop a Link, lo stato dell'uscita giù, i ritorni annullati (`handleRoleOrLinkChangeQ`, `ios_app/QBeats/AudioEngine.swift:4676 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`; A421, par. 2.3 c).
- **Un arresto di crisi che trova il drenaggio aperto consegna la chiusura di fine sezione una volta, e il misuratore resta sveglio fino allo Stop** (A421, par. 2.2 j e i; `closeDrainOnCrisisStopQ`, `ios_app/QBeats/AudioEngine.swift:4586 @ 1b7b1a3b4373ee7d45c6938690bc61c49f348c3c`): chiudono gli Aperti 9 e 3 di A420 (referto A421, Aperto B.3). BUGS v94, `TD-arresti-delle-crisi-senza-fine-del-drenaggio`.
- **Le righe di registro:** «[ARRESTO] sulla coda», «[SCHED] richiamo di un'altra catena scartato … catena:» e «[ENGINE] ripartenza per la frequenza» (A420); il catalogo di A421 (referto A421, Aperto B.5); le righe del seguito 1 (`previsto:`, il player a fermo, `rete:1`, `dallUltimoBuffer_ms:-1`; referto del seguito 1, Aperto A.5); quelle del seguito 2 sui buchi dell'iPad durante le chiamate dell'iPhone (le ore dagli ultimi richiami di Link, dai cambi di stato dell'app e dall'ultima notifica della sessione; `bufferIO_ms`, `latenza_ms`, `silenzioSecondario`, `termico`; referto del seguito 2, Aperto A.9), senza una cura finché la causa non si conosce.

#### Da guardare

- **Note del seguito 3, accettate dal referee** (mandato A422, §2.3 d [R]; referto del seguito 3, Aperto §B.3-§B.5): §B.3, il blocco in coda della riga del contesto del buco non ha una guardia, e se fra la chiamata del buco e il blocco arriva un arresto la riga esce lo stesso e legge la sessione a motore fermo (è solo registro); §B.4, la riga «prima chiamata dopo la finestra senza correzione … segno abbassato, nessun riarmo» esce anche nel Solo, a ogni finestra; §B.5, il segno «lettore-lento» scatta anche sulle uscite veloci col bersaglio appena oltre il margine (D 65,9 e 56,0 ms contro 72 ms disponibili): il primo click va alla battuta dopo senza consumare un salto; sul telefono da guardare se capita (`lettoreLento:1` con `D_ms:65.9`).
- **§A.2 del seguito 3, il gestore del timer del guardiano una volta sola:** proposta sensata, tocca il guardiano; si decide nel mandato del pezzo 3 o dopo, non prima (mandato A422, §2.3 d [R]). ⚠️ **Marcatura 20/11/2026 (A438):** è P15 (la parte qui sotto): non costruita; il timer del guardiano ora serve anche il Solo in canzone (referto A437 (`HANDOFF/MISURE_CC_2026-11-18_A437-USCITA-AUDIO-PASSO-2A-PEZZO-3B.md`, 384104 B, sha256 `dd2ad781e6cc81fc065fa4bd4d02df8768d77d3b85bcd1b3edcb3303d4202c96`), par. 27, voce 9); va nella Fase 2 del piano a fasi del 19/11 (SCALETTA v27, Sezione O) (decisione del referee del 20/11, mandato A438, §4.1 f [R]: il timer del guardiano è il codice delle crisi).
- **P al passaggio dall'assert a seguire Link:** la causa di P (le due convenzioni dell'assert e della correzione) e la sua cura stanno nella SCALETTA, J.8 (5.2 M2); qui P entra solo nella soglia (referto del seguito 2, Aperto A.4).
- **Il Play del pedale col Direttore fuori dal silenzio è uno `start()` senza mappa:** il Direttore riparte fuori canzone, senza la protezione delle crisi in canzone (referto del seguito 4, Aperto §A.3, «da decidere»); il caso «dopo lo Stop» è in BUGS v94, `TD-pedale-midi-play-senza-runner`. ⚠️ **MARCATURA 08/11/2026 (A430):** curato in A429 (su master col commit `33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`): fuori dal silenzio il pedale preme il comando che lo schermo mostra (il capitolo «IL PEDALE COME LO SCHERMO…», in coda), e il caso «dopo lo Stop» con lui; collaudato l'08/11 (BUGS v95, `TD-pedale-midi-play-senza-runner`, chiuso per Direttore e Solo).
- **La deviazione e l'aggiunta di A421** (referto A421, Aperto A.1 e A.2): il drenaggio consegnato anche dagli `stopSync` della crisi del Solo e della Reset del Follower resta come costruito; l'aggiunta a U5 della rilettura al primo avvio dopo la ricostruzione è uscita nel seguito 1, sostituita dalla rilettura a ogni avvio del Follower (U5 qui sopra).

### IL PASSO 2A, PEZZO 3A (A425-A427)

> Le scelte P1-P21 del disegno del pezzo 3 (referto A423 (`HANDOFF/MISURE_CC_2026-11-02_A423-USCITA-AUDIO-PASSO-2A-PEZZO-3-DISEGNO.md`, 145420 B, sha256 `ce8e2d5206a49aa0deb8eaae4d049bbad1087c535ad9a762910ca31771bf70fd`), §4.1) con la decisione del referee su ognuna (VERIFICA_REFEREE_A423_2026-11-02, §3 [R]), e le scelte P22-P35 del seguito del disegno (referto A424 (`HANDOFF/MISURE_CC_2026-11-04_A424-USCITA-AUDIO-PASSO-2A-PEZZO-3-SEGUITO-DISEGNO.md`, 214103 B, sha256 `61ccc5adca6886d517cda16536d6f3e9c39bb5f8e3de37cbe4d16bad0ec582e6`), §4.1) con le decisioni del referee (VERIFICA_REFEREE_A424_2026-11-04, §3 [R]). Lo stato lo ha misurato CC sul codice di master `33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`. Il pezzo 3a è costruito in A425, A426 e A427, su master col commit `a7d3a4c06a3997b1aa42994044319de0c1549745` (squash del ramo `build-check/a425-uscita-audio-passo-2a-pezzo-3a` a `2332745d`), collaudato il 05-07/11 (COLLAUDO_A425_ESITI_2026-11-05 [R]). Le risposte di Mauro del 02/11 alle due domande del disegno, per 3b e 3c: LIBRO v95, riga `2026-11-02` «LE DUE DOMANDE DEL DISEGNO DEL PEZZO 3…». Il resto del pezzo, in fila: SCALETTA v24, Sezione L, punto 2. ⚠️ **Marcatura 20/11/2026 (A438):** la fila dei mandati di questa parte è fatta: 3c-1 (A432), 3c-2 (A435) e 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`); da qui l'ordine dei lavori è quello della SCALETTA v27, Sezione O (il piano a fasi del 19/11). Lo stato di ogni scelta che 3b tocca è nella sua riga, marcata il 20/11/2026; le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61). ⚠️ **Marcatura 25/11/2026 (A439):** le righe di questa parte e della sua «Da costruire» che dicono «Da costruire in 3c», «in 3c-1» o «in 3c-2» e non portano una marcatura del 20/11 sono costruite: P7, P9, P10, P11, P21, P26, P27, P28, P31, P33 e `dspPosition` sul DSP vero in 3c-1 (A432, `5639cfbd`; capitolo «IL CONTO DEL FOLLOWER DALLA BAND…»); P12, P29, P30, il tap tempo del Direttore a canzone in corso e P40 in 3c-2 (A435, `d9f37e3d`; capitolo «IL PEZZO 3C-2…», che porta anche la prova di P33 al banco). Riga per riga, con le righe del codice @ `11853676afc6d5f978a778a5a3437b18cf13623f`: RICONCILIAZIONE_REFEREE_A439_FASE-0_2026-11-25 (documento del referee in HANDOFF, 104414 B, sha256 `f695c34d14353110364f0adcf531e1a04b92679fdcdd60528c9203a8a3fe8d59`), par. 4 [R]. P8 e P15 restano da costruire, tutte e due nella Fase 2 della seconda versione del piano a fasi (25/11): P8 con la sua marcatura qui sotto, P15 con la sua del 20/11 (riconciliazione, par. 4 [R]).

#### Le scelte P1-P35 e il loro stato

- **P1 — un'origine sola** (`_startAbsoluteBeat` uguale all'origine del DSP dopo ogni `metronome_reset_for_start`). Il referee: sì; il valore che il Direttore fuori canzone dà a Link alla ripresa cambia, e non è una scrittura nuova. **Costruita in 3a** (regole costruite, qui sotto).
- **P2 — la ripartenza automatica del Solo in canzone sulla posizione della canzone.** Il referee: sì nell'impianto, da chiudere prima di costruire (VR2 C1-C5, C7, C8 e N3: con «canzone finita» o «non certo» la sessione non si accende senza suono). Il seguito del disegno ne ha deciso la strada (P22-P25, P32, P35). **Da costruire in 3b.** Domanda 1 di Mauro: col conto non certo il Solo si ferma come allo Stop (LIBRO v95, riga `2026-11-02`). ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce a.
- **P3 — l'ora dell'àncora del Solo è l'ora d'uscita vera.** Il referee: sì, con un limite di validità per un Δ preso dentro un buco (VR2 C7) e la prova col WAV (C6 del collaudo). **Da costruire in 3b** (P24). ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`) con la regola delle letture di Delta del seguito 5 (capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce d); collaudata il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])), non il 19/11: quel giorno tutte le riprese davano «letture:0 lettura:riserva» (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 3 [R]). Il limite per un Δ preso dentro un buco: BUGS v98, `TD-letture-di-delta-valide-all-inizio-di-un-buco`.
- **P4 — la mappa consegnata con un avvio che trova il motore in moto è dell'avvio in corso.** Il referee: sì. **Costruita in 3a.**
- **P5 — la «B» del Solo a un'uscita che compare in canzone.** Il referee: sì nell'impianto; il ritorno del Solo ha la sua guardia (VR2 C1), le chiusure dell'àncora sono scritte (C2), `percorso_ms` si legge come 154,8 ms dopo l'inizio del buco (C9). **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) (C6 a, b e c, C7, C8) e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce a.
- **P6 — il Solo fuori dal guardiano.** Il referee: no. Il Solo in canzone entra sotto il guardiano, in 3b, e il silenzio del guardiano porta alla ripresa sulla canzone; fuori da una canzone tutto resta come oggi, e la linea propria per il Solo non entra. **Da costruire in 3b**; fuori da una canzone resta BUGS v95, `TD-solo-buco-del-render-click-in-ritardo-fino-allo-stop`. ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b, parte 2 (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata con C19 sull'iPad il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); fuori da una canzone resta come prima (BUGS v98, `TD-solo-buco-del-render-click-in-ritardo-fino-allo-stop`, marcato); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce b.
- **P7 — l'àncora del conto del Follower all'ingresso, col seme misurato su Link dal richiamo del Play.** Il referee: sì, col seme dalla band in 3c (BUGS v95, `TD-seme-d-ingresso-e-il-tempo-d-attesa`, marcatura dell'08/11). **Da costruire in 3c-1.**
- **P8 — il rientro del Follower a metà canzone sulla posizione della band.** Il referee: sì, un mandato a parte dopo 3c. **Da costruire nel mandato a parte di P8**; userà l'àncora e il segno del conto (VERIFICA_REFEREE_A424_2026-11-04, §3.2, A.8 [R]). ⚠️ **Marcatura 20/11/2026 (A438):** non costruita. Né la SCALETTA v26 né il piano dei ticket a fasi del 19/11 la nominano [M, ricerca di «P8» nei due]: dove va lo dice la riconciliazione della Fase 0 del piano a fasi del 19/11 (SCALETTA v27, Sezione O); voce per il referee nel referto A438, §5. ⚠️ **Marcatura 25/11/2026 (A439):** il posto è la Fase 2 della seconda versione del piano a fasi (25/11), coi passi 2B e 2C del Follower (SCALETTA v28, Sezione P; SCALETTA, Sezione I, punto 4).
- **P9 — il riallineo del Follower, senza mai spostare il click nel tempo.** Il referee: sì nell'impianto, con uno strumento nuovo: una funzione del DSP che rinomina i battiti senza toccare la linea dei campioni e tiene il click in attesa, come FIX-B; niente `setBeatPosition`, niente arrotondamento per eccesso; codice di Layer 1, con la verifica real-time (gira su audioQueue prima di `metronome_processBuffer`, sola aritmetica, nessuna allocazione); da chiudere anche VR3 C2, C3 e C4. Niente W2 per un confine passato nel buco. **Da costruire in 3c-1** (P26, P31).
- **P10 — la grafica al riallineo** (un passo di `LiveView`, Layer 3). Il referee: sì, in 3c. **Da costruire in 3c.**
- **P11 — il Follower DA-SOLO: stesso conto, col righello dei secondi.** Il referee: sì, con C4 di VR3. **Da costruire in 3c.**
- **P12 — il conto non certo.** Il referee: secondo la Domanda 2; Mauro ha risposto (b), l'iPad tace fino alla canzone dopo (LIBRO v95, riga `2026-11-02`). **Da costruire in 3c-2** (P29, P33).
- **P13 — il tasto del Direttore muto: il tocco «lascia finire» con la faccia Play.** Il referee: sì, con la regola del tocco: col tasto che mostra Play il tocco rilegge l'esito sulla coda; da una faccia Play non nasce mai un «ferma la band». **Costruita in 3a**, coi seguiti A426 e A427.
- **P14 — U16: la causa ricordata «uscita-tolta» del Direttore fuori canzone ⇒ «niente».** Il referee: sì, con l'azzeramento della causa ricordata anche al fuoco del rientro del Direttore (VR2 N6; VR-3a N-P4-1). **Costruita in 3a.**
- **P15 — il gestore del timer del guardiano una volta sola.** Il referee: dopo il pezzo 3. **Dopo il pezzo 3**; il suo lavoro conterà il timer del Solo in canzone (VERIFICA_REFEREE_A424_2026-11-04, §3.2, A.8 [R]). ⚠️ **Marcatura 20/11/2026 (A438):** non costruita; il timer del guardiano ora serve anche il Solo in canzone (referto A437 (`HANDOFF/MISURE_CC_2026-11-18_A437-USCITA-AUDIO-PASSO-2A-PEZZO-3B.md`, 384104 B, sha256 `dd2ad781e6cc81fc065fa4bd4d02df8768d77d3b85bcd1b3edcb3303d4202c96`), par. 27, voce 9); va nella Fase 2 del piano a fasi del 19/11 (SCALETTA v27, Sezione O) (decisione del referee del 20/11, mandato A438, §4.1 f [R]: il timer del guardiano è il codice delle crisi).
- **P16 — il banco** (i due test della scorta sopra la soglia di Link; la soglia nel rig; B.1, B.2, B.10). Il referee: sì. **Costruita in 3a.** B.3-B.7 e B.9 lasciati; B.8 con 3b. ⚠️ **Marcatura 20/11/2026 (A438):** lo stato al 20/11 (referto A437, par. 23.4): §B.3 è il nome del test di M1 (par. 23.2); §B.4 la scelta 8 del par. 21 (il segno nella scorta messo a mano, più un contatore nel rig); §B.5 e §B.8 hanno un test; §B.7 è sul Follower, chiusa così (VERIFICA_REFEREE_A437_PARTE-2_2026-11-18, par. 3, punto 2 [R]); §B.6 rigiocata da 3a (`HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md:922 @ 3cb6ba039275180ce54c460487044c2d6a756bda`); §B.9 fatta con 3c-1 (MANDATO_PEZZO_3B_COSTRUZIONE_testo-consegnato_2026-11-18 [R]).
- **P17 — i quattro commenti che citavano BOX5 per numero di riga, con la regola per nome.** Il referee: sì. **Costruita in 3a** (messaggio di `a7d3a4c0`, P17 [R]).
- **P18 — il commento falso di `LiveHeaderView.swift` resta.** Il referee: sì. **Fatta: il file non è toccato**; il commento resta in BUGS, `TD-commento-falso-del-tasto-muto`.
- **P19 — le righe nuove** (senza accenti, fuori dal render). Il referee: sì. **Costruite in 3a quelle di 3a** (`origine:` nella riga «[START] tempi», la mappa consumata, «[DIR-TASTO] … lascia-finire», l'azzeramento al fuoco); `[SOLO-RIPRESA]`, `[CONTO-BAND]` e `riallinei:` **da costruire in 3b e 3c**. ⚠️ **Marcatura 20/11/2026 (A438):** le righe di 3b costruite (le righe `[SOLO-RIPRESA]`: referto A437, par. 13 e 25; dal seguito 5 «letture di delta», «letture di delta azzerate», `reset_ms` e `play_ms`: par. 68) e collaudate il 19/11 e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); quelle di 3c ci sono nel codice: `[CONTO-BAND]` (`ios_app/QBeats/AudioEngine.swift:3465 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) e `riallinei:` (`ios_app/QBeats/AudioEngine.swift:11419 @ 3cb6ba039275180ce54c460487044c2d6a756bda`).
- **P20 — il lavoro in tre mandati.** Il referee: sì, nell'ordine 3a → 3c → 3b, con un seguito del disegno prima di 3c e 3b. **3a fatto; il resto in SCALETTA v24, Sezione L, punto 2.** ⚠️ **Marcatura 20/11/2026 (A438):** la fila è fatta: 3c-1 (`HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md:951 @ 3cb6ba039275180ce54c460487044c2d6a756bda`, Sezione M, punto 1), 3c-2 (`HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md:972 @ 3cb6ba039275180ce54c460487044c2d6a756bda`, Sezione N, punto 1), 3b (SCALETTA v27, Sezione O, punto 1). L'ordine dopo: SCALETTA v27, Sezione O.
- **P21 — la rimappatura del Direttore al cambio di metro e il conto del Follower.** Il referee: né (a) né (b) con la finestra; la rinumerazione al cambio di metro è un evento previsto: al confine col cambio di metro il Follower apre lo stato «rinumerazione attesa»; il primo salto della lettura di Link senza un buco del Follower, col contatore d'accordo coi secondi, sposta l'àncora di quel salto e chiude lo stato; un salto fuori da quello stato rende il conto «non certo». Lo spostamento frazionario del click alla rimappatura resta di J.8. Confermato col riferimento fisso (P28) e con lo stato aperto fino al secondo confine dopo il cambio di metro (VERIFICA_REFEREE_A424_2026-11-04, §3.2, A.2 [R]). **Da costruire in 3c.**
- **Il tasto del Solo nella pausa della ripresa** (VR2 C6). Il referee: nella pausa il player resta in moto, il tasto mostra Stop come col click che suona, e un tocco ferma e annulla la ripresa; nessuna parola e nessuno stato nuovo a schermo. **Da costruire in 3b** (P22). ⚠️ **Marcatura 20/11/2026 (A438):** costruito in 3b (la console del Solo legge `soloResumePending`, P22), collaudato con C20 il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]; CONGEDO_REFEREE_2026-11-19_COLLAUDO-3B-PARTE-2-A-META, par. 2 [R]); per CD: BUGS v98, `TD-schermo-del-player-dal-pezzo-3b`.
- **P22 — il segno della pausa della ripresa del Solo, `soloResumePending`, pubblicato a parte** e letto in due punti: la console del Solo (`ios_app/QBeats/UI/Live/LiveView.swift:1487 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) e il pedale, che da A429 legge `isPlaying` nella regola del pedale (`PedalPressDecision.inMotion`, `ios_app/QBeats/Models/PedalPressDecision.swift:111-118 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) [A: il punto in cui 3b lo leggerà]. Il referee: (b); la regola ratificata «`isPlaying` è lo specchio di `isRunning`» (gli invarianti della parte qui sopra) resta. **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) (C20); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce a.
- **P23 — la strada unica.** Il referee: (a). **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce a.
- **P24 — Δ dalle letture in regime**, con la prova del WAV in C6; se il WAV mostra uno scarto fisso di un ciclo, il valore diventa una costante del mandato con la sua misura. Il referee: (a). **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b con la regola delle letture di Delta del seguito 5 (capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce d); collaudata il 20/11 col WAV, non il 19/11 (quel giorno «letture:0 lettura:riserva»: COLLAUDO_A437_3B_ESITI_2026-11-19, par. 3 [R]). L'esito in una riga: sull'iPad, sulla stessa uscita, entro ±6 ms in 4 riprese su 4; sull'iPhone, dall'altoparlante al cavo, fuori dal ±6 ms (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); nessuna costante; i numeri in BUGS v98, `TD-ritardo-vero-delle-uscite-diverso-da-quello-dichiarato-da-ios` e `TD-mezzo-ciclo-delle-letture-di-delta-da-rimisurare`.
- **P25 — nel Solo in canzone la crisi a ogni buco sopra la soglia della riga.** Il referee: (a), da P6 e dalla riga del LIBRO «MAI UN CLICK IN RITARDO» (`2026-09-20`). **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b, parte 2, collaudata con C19 sull'iPad il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce b.
- **P26 — la funzione del DSP che rinomina il battito in attesa** (`renamePendingBeat`). Il referee: confermata; il battito in attesa lo dice il DSP, non lo ricostruisce Swift (R1); il seguito 2 del disegno disegna come. **Da costruire in 3c-1.**
- **P27 — il punto «fine sezione» esce**, con la riga di controllo `accordo:0|1`. Il referee: (a); una `accordo:0` al collaudo è un difetto da aprire. **Da costruire in 3c.**
- **P28 — P21 col riferimento fisso**: «certo» è lo scarto dei due righelli entro 1/8 rispetto al riferimento dell'àncora, che cambia solo con una rinumerazione riconosciuta (R2). Il referee: confermato. **Da costruire in 3c.**
- **P29 — la (b) della Domanda 2**: il silenzio col volume, il segno che blocca ogni ritorno del volume, la W2 che non esce; riparte come la 9.5 (A.4: il confronto del tempo impedisce all'iPad di ripartire su un pezzo sbagliato). Il referee: (a). **Da costruire in 3c-2**; il suo stato si pubblica come segno leggibile dalla vista, e lo schermo lo disegna CD prima che l'app vada sul palco (A.13).
- **P30 — D15 eseguito** (via l'interruttore «Loop ∞» dall'editor). Il referee: sì, come primo commit di 3c-2, prima del suo collaudo. **Da costruire in 3c-2** (BUGS v95, `TD-loop-infinito-da-rimuovere`, marcatura dell'08/11).
- **P31 — un passo della CI che compila ed esegue `core_engine/tests`.** Il referee: sì, nel primo commit di 3c-1, con la funzione del DSP e il suo banco; la CI verde col banco del DSP prima di qualunque riga Swift del conto. **Da costruire in 3c-1.**
- **P32 — l'uscita sparita nel Solo dà E2 con la causa `outputRemoved`.** Il referee: confermata. **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (al ritorno del Solo nella parte 1, alla crisi da misuratore nella parte 2), collaudata il 19/11 (C6 b: alle 11:04:57 «motivo:uscita-sparita», fermo come allo Stop; COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]) e il 20/11 (C6 col WAV, gli stacchi 2, 3 e 4: l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])).
- **P33 — col seme non certo nessun conto e nessun silenzio per tutta la canzone.** Il referee: (a). **Da costruire in 3c-2.**
- **P34 — 3c in due mandati**: 3c-1 il conto certo, 3c-2 il non certo e la (b). Il referee: sì. **Vale per la fila** (SCALETTA v24, Sezione L, punto 2). ⚠️ **Marcatura 20/11/2026 (A438):** la fila è fatta: 3c-1 (A432) e 3c-2 (A435) (3c-1: SCALETTA v25, Sezione M, punto 1, `HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md:951 @ 3cb6ba039275180ce54c460487044c2d6a756bda`; 3c-2: SCALETTA v26, Sezione N, punto 1, `HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md:972 @ 3cb6ba039275180ce54c460487044c2d6a756bda`).
- **P35 — lo stesso valore esteso alla regola e alla memoria delle crisi.** Il referee: (a). **Da costruire in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce a.
- **Il tap tempo del Direttore a canzone in corso** (VERIFICA_REFEREE_A424_2026-11-04, §3.3 [R]): a canzone in corso il pedale tap tempo del Direttore non fa niente, a click fermo come oggi. **Da costruire in 3c-2** (LIBRO, riga `2026-09-23` «IN MODALITÀ DIRETTORE, A CANZONE IN CORSO, SOLO STOP…», marcatura dell'08/11).
- **U13** (la parte «IL PASSO 2A, PEZZI 1 E 2», qui sopra): (a) un'origine sola, **costruita in 3a** (P1); (c) la mappa del Follower per l'avvio in corso, **costruita in 3a** (P4); (b) la ripartenza automatica del Solo in canzone sulla posizione della canzone, **da costruire in 3b** (P2; BUGS v95, `TD-accento-e-grafica-dopo-una-ripartenza-automatica`). ⚠️ **Marcatura 20/11/2026 (A438):** (b) costruita in 3b (A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda`), collaudata il 19/11 e il 20/11 col WAV (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])); BUGS v98, `TD-accento-e-grafica-dopo-una-ripartenza-automatica`, chiuso.

#### Le regole costruite

- **P1 — un'origine sola.** Dopo `metronome_reset_for_start`, al Play (`ios_app/QBeats/AudioEngine.swift:6526 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) e al fuoco dell'ingresso (`ios_app/QBeats/AudioEngine.swift:1784 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), `_startAbsoluteBeat` prende l'origine del DSP; lo scatto della ripresa e il battito verso Link vengono dalla stessa aritmetica pura (`ResumeSnapDecision.snappedBeat`, `ios_app/QBeats/Models/ResumeSnapDecision.swift:23 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; usata in `ios_app/QBeats/AudioEngine.swift:6356 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). La riga «[START] tempi» porta `origine:` (`ios_app/QBeats/AudioEngine.swift:5878 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`): `0.000000` ai Play, `al-fuoco` ai rientri e agli ingressi (C7, collaudato il 05/11). Il valore che il Direttore fuori canzone scrive su Link alla ripresa cambia (il battito 38,5709 a 121 in 4/4 dava 40,094321, da A425 dà 40,0), dichiarato nel messaggio di `a7d3a4c0` [R]; il Solo non scrive (lucchetto di A411).
- **P4 — la mappa consegnata a un avvio in corso è di quell'avvio.** Alla guardia «avvio-gia-in-moto» di `start()`, solo col motore in moto, e al fuoco dell'ingresso del Follower, col segno della mappa alto, «canzone in corso» si alza e il segno si abbassa (`SongInProgressDecision.runningStart`, `ios_app/QBeats/Models/SongInProgressDecision.swift:41 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; nel motore `consumeSongMapForRunningStartQ`, `ios_app/QBeats/AudioEngine.swift:4322-4332 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`, con la riga «[CONTEGGIO] mappa consumata dall'avvio in corso», `ios_app/QBeats/AudioEngine.swift:4330 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **P13 — il tasto del Direttore muto e la regola del tocco.** La faccia viene da una strada sola, per la pubblicazione e per il tocco (`directorFaceNowQ`, `ios_app/QBeats/AudioEngine.swift:3513 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), con la regola pura `DirectorTransportDecision.silence` (`ios_app/QBeats/Models/DirectorTransportDecision.swift:166-193 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) e il suo motivo (`reason`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:197-212 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). L'ordine, dopo A427: chi non è Direttore, o il Direttore né muto in canzone né col primo click in arrivo ⇒ `nil` (`ios_app/QBeats/Models/DirectorTransportDecision.swift:174 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); interruzione in corso o servizi audio persi ⇒ Stop (`ios_app/QBeats/Models/DirectorTransportDecision.swift:175-177 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); rientro armato ⇒ «rientro in arrivo» (`ios_app/QBeats/Models/DirectorTransportDecision.swift:179-181 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); primo click in arrivo ⇒ «rientro in arrivo» (`ios_app/QBeats/Models/DirectorTransportDecision.swift:183-185 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); rientro possibile ⇒ «rientra» (`ios_app/QBeats/Models/DirectorTransportDecision.swift:186-188 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); fine certa ⇒ «lascia finire» (`ios_app/QBeats/Models/DirectorTransportDecision.swift:189-191 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); se no Stop (`ios_app/QBeats/Models/DirectorTransportDecision.swift:192 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Il tocco: la faccia Stop va a `stop()`, ogni faccia Play alla rilettura sulla coda (`tapRoute`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:232-237 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; nel motore `directorTransportTapped`, `ios_app/QBeats/AudioEngine.swift:4470-4481 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); la rilettura decide l'esito (`playFaceTap`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:218-226 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; `directorPlayFaceTappedQ`, `ios_app/QBeats/AudioEngine.swift:4496-4520 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`, con la riga «[DIR-TASTO] tocco faccia:play esito:…», `ios_app/QBeats/AudioEngine.swift:4512 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`): «rientra» fa `start()`, «lascia finire», «niente(stop)», «niente(fuori-dal-silenzio)» e «niente(rientro-in-arrivo)» ripubblicano la faccia, senza sessione, motore o Link. Il pedale Play/Pause passa di lì da sé, il pedale Stop resta `handleStop()`.
- **A426 — il tasto durante l'attesa del rientro** (la «B» di Mauro del 05/11, LIBRO v95, riga `2026-11-05` «IL TASTO DEL DIRETTORE DURANTE L'ATTESA DEL RIENTRO…»): col rientro armato la faccia è «rientro in arrivo» (`DirectorTransportTap.rejoinComing`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:88 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), il tasto mostra Play, e il tocco riletto «rientro in arrivo» non fa niente (`nothingRejoinComing`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:224 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **A427 — il tasto fino al primo click del rientro.** Al fuoco il motore alza lo stato del primo click in arrivo con l'ora d'uscita dell'«uno» (`_rejoinClickUnoTicksQ`, `ios_app/QBeats/AudioEngine.swift:4061 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`, prima che il silenzio finisca); la regola pura dell'ora: in arrivo finché adesso è prima dell'ora d'uscita dell'«uno» (`rejoinClickPending(unoOutputTicks:nowTicks:)`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:243-246 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Va giù all'«uno» uscito (`checkRejoinFirstClickOutQ`, `ios_app/QBeats/AudioEngine.swift:3239-3246 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`, a ogni `scheduleNextBuffer`, `ios_app/QBeats/AudioEngine.swift:8880 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`, con la riga «uno del rientro uscito», `ios_app/QBeats/AudioEngine.swift:3244 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) e in ogni arresto, crisi, Stop voluto e avvio che comincia (`lowerRejoinClickPendingQ`, `ios_app/QBeats/AudioEngine.swift:3257 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **P14 — U16 e l'azzeramento al fuoco.** Il Direttore non muto in canzone con la causa ricordata «uscita-tolta» non riparte da nessun innesco, ripresa pendente compresa (`RecoveryDecision`, `ios_app/QBeats/Models/RecoveryDecision.swift:100 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), col motivo «direttore-fermo-dalla-tolta» (`ios_app/QBeats/Models/RecoveryDecision.swift:118 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); riparte col Play, che azzera la causa. Al fuoco del rientro del Direttore la causa ricordata e lo Stop voluto si azzerano, con la riga «[DIR-RIENTRO] causa ricordata e Stop voluto azzerati al fuoco del rientro» (`ios_app/QBeats/AudioEngine.swift:4066-4071 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), dopo la catena e prima di `leaveDirectorSilenceQ`; il fuoco che non parte non azzera niente.
- **P16 — il banco più vicino al motore.** Nel rig la soglia di Link per tutti i test (`useEngineSyncThreshold`) e l'assert ripreso a ogni avvio (`useEngineAssertAtStart`), ognuno col suo interruttore (`ios_app/QBeatsTests/OutputCrisisSequenceTests.swift:360-372 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); i due test della scorta sopra la soglia di Link; il battito zero del Play nel primo buffer (B.2), la Reset senza Lost (B.10), la mappa consumata (P4), l'azzeramento al fuoco (P14) (messaggio di `a7d3a4c0`, P16 [R]). `DirectorTransportDecisionTests` ha 31 test a master [M].

#### Gli invarianti del tasto del Direttore muto

- **La faccia «lascia finire» viene solo dal coordinatore col conto certo** (VERIFICA_REFEREE_A425_2026-11-05, §4, punto 5 [R]): «fine certa» è il coordinatore che dice «canzone finita» (`.songEnded`, che esce solo col conto certo; il commento di `directorFaceNowQ`, `ios_app/QBeats/AudioEngine.swift:3503-3506 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), e la regola la dà dopo interruzione, servizi persi, rientro armato, primo click in arrivo e rientro possibile (`ios_app/QBeats/Models/DirectorTransportDecision.swift:189-191 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **Un tocco su una faccia Play si rilegge sulla coda e non ferma mai la band** (stesso punto [R]): ogni faccia Play va alla rilettura (`ios_app/QBeats/Models/DirectorTransportDecision.swift:232-237 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), e l'esito della rilettura non ha un caso che fermi la band (`DirectorPlayFaceTapOutcome`, `ios_app/QBeats/Models/DirectorTransportDecision.swift:106-124 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **La finestra di un giro di coda fra rilettura e avvio, accettata** (VERIFICA_REFEREE_A425_2026-11-05, §3.2, prima riga della tabella, e §4, punto 5 [R]): il tocco rilegge sulla coda e poi `start()` accoda un secondo blocco (`ios_app/QBeats/AudioEngine.swift:4515-4516 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); se in mezzo il coordinatore cambia esito, dentro `start()` il coordinatore decide di nuovo: nessun rientro sbagliato, nessuno Stop, niente verso Link; l'unico effetto è che la memoria dell'uscita diventa l'uscita di adesso, come a ogni Play del batterista.
- **Dall'armamento del rientro al primo click uscito il tasto dice Play e un secondo tocco non fa niente** (VERIFICA_REFEREE_A426_2026-11-05, §3 [R]; A426 e A427): `ios_app/QBeats/Models/DirectorTransportDecision.swift:179-185 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b` e `ios_app/QBeats/Models/DirectorTransportDecision.swift:224 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`.
- **Il pedale Stop ferma la band in ogni momento** (la «B» di Mauro del 05/11; VERIFICA_REFEREE_A426_2026-11-05, §3, e VERIFICA_REFEREE_A427_2026-11-05, §2 [R]): col Direttore muto il pedale Stop è `handleStop` (la regola del pedale, punto 2, `ios_app/QBeats/Models/PedalPressDecision.swift:143-144 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), che sul Direttore chiama `stop()` (`ios_app/QBeats/AudioEngine.swift:7031-7035 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), anche durante l'attesa e fra il fuoco e l'«uno»; collaudato il 07/11 (Parte 3, Prova 3 rifatta [R]).

#### La regola per il collaudo

- **Una riga «ore-mancanti» con la faccia Play è un difetto da aprire** (VERIFICA_REFEREE_A425_2026-11-05, §3.2, seconda riga della tabella [R]). La riga è «[DIR-RIENTRO] fine canzone - Stop NON inviato motivo:ore-mancanti …» (`ios_app/QBeats/AudioEngine.swift:4225 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`): col conto certo l'ora della mappa e la scaletta ci sono, e il ponte manca solo con Link spento; al secondo dopo il coordinatore non è più certo e la faccia torna Stop.

#### Da costruire (decisioni del referee sulla verifica di A425)

- **C.1 — la tolta dentro una chiamata conta come tolta** (VERIFICA_REFEREE_A425_2026-11-05, §3.1 [R]; referto A425 (`HANDOFF/MISURE_CC_2026-11-04_A425-USCITA-AUDIO-PASSO-2A-PEZZO-3A.md`, 95166 B, sha256 `84fb04182e6b664d4d7dffbd378faf1c2d7a1273494142df9132e5ec463c2521`), Aperto §C.1): fra due canzoni il click è acceso in cuffia, arriva una telefonata, il batterista stacca le cuffie e a fine chiamata le riattacca: il click deve ripartire col suo Play, come in U16. Si disegna nel seguito 2 del disegno, che controlla anche se il Solo ha lo stesso buco; **si costruisce in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b, parte 2, col segno, il motivo e lo stato fermo; la regola del segno è del seguito 3; collaudata con C25 il 19/11 (COLLAUDO_A437_3B_ESITI_2026-11-19, par. 1 [R]), salvo la strada «ripartenza automatica … -> niente motivo:direttore-tolta-nella-chiamata», al banco; le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voci b e c.
- **C.8 — il test «il fuoco che non parte non azzera niente»** (stesso documento, §3.1 [R]): **in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruito in 3b, parte 2: `testARejoinFireThatDoesNotStartClearsNothing` (referto A437, par. 23.4).
- **«Canzone in corso» giù a ogni cambio di ruolo**, col suo test (§3.2 [R]): oggi non nasce, ma in 3b il Solo in canzone entra sotto il guardiano: **in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruito in 3b, parte 2, ma solo al cambio del ruolo effettivo (`PlayerRoleDecision.effectiveRoleChanges`, `ios_app/QBeats/Models/PlayerRoleDecision.swift:56 @ 3cb6ba039275180ce54c460487044c2d6a756bda`), anche con la levetta accesa (decisione del referee, VERIFICA_REFEREE_A437_PARTE-1_2026-11-18, par. 3 [R]); le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voce b.
- **Il test di B.1** (§3.2 [R]): rientro → segue Link → Stop → Play → l'assert torna, con l'interruttore acceso e spento: **in 3b.** ⚠️ **Marcatura 20/11/2026 (A438):** costruito in 3b, parte 2: `testAfterARejoinTheStopAndThePlayBringTheAssertBack` (referto A437, par. 23.4).
- **Le due debolezze del banco** (§3.2 [R]): l'attesa «non è stopBand» vera per costruzione, e un test che dice «la faccia cambia» e guarda solo l'ingresso; il primo non è un buco (l'esito non ha un caso Stop) e il test lo deve dire così. **Già curate in A426**, su master col commit `a7d3a4c06a3997b1aa42994044319de0c1549745` (il suo messaggio, seguito 1 [R]): l'attesa sempre vera è tolta e la garanzia la dà il tipo (`ios_app/QBeatsTests/DirectorTransportDecisionTests.swift:308-315 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); il test si chiama ora `testATapOnAPlayFaceThatRereadsStopStopsNothingAndTheRereadFaceIsStop` e guarda la faccia riletta (`ios_app/QBeatsTests/DirectorTransportDecisionTests.swift:286-298 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Il mandato del giro le metteva in 3b: errore del referee, corretto prima del commit (09/11/2026).
- **`dspPosition` provato sul DSP vero** (§3.2 [R]): `ResumeSnapDecision.dspPosition` (`ios_app/QBeats/Models/ResumeSnapDecision.swift:39 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) è una copia in Swift del DSP; in 3c-1, col banco di `core_engine/tests` in CI (P31), i casi di `ResumeSnapDecisionTests` sul DSP vero, cogli stessi numeri: **in 3c-1.**
- **I due invarianti del motore di A427** (il testo proposto nel referto della parte 1 di A432, Aperto A, riletto da CC a `5639cfbd`; VERIFICA_REFEREE_A431_2026-11-09, §3.3 [R]; entrano a questo giro e non con lo squash, che ha portato su master l'albero collaudato al byte e nessun canonico: decisione del referee del 15/11, messaggio di `5639cfbd`, voce X1 [R]):
  - **Il click in arrivo del rientro non resta mai alto a motore fermo.** Lo stato (`_rejoinClickUnoTicksQ`) si alza in un punto solo, al fuoco del rientro (`fireDirectorRejoinQ`, `ios_app/QBeats/AudioEngine.swift:4830 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). Va giù all'«uno» uscito (`checkRejoinFirstClickOutQ`, `ios_app/QBeats/AudioEngine.swift:4008-4016 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`) e, con `lowerRejoinClickPendingQ` (`ios_app/QBeats/AudioEngine.swift:4026-4035 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), in ogni strada che ferma o ricomincia: la crisi (`enterDirectorSilenceQ`, `ios_app/QBeats/AudioEngine.swift:4217 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), il fuoco che non parte (`stopRejoinEngineQ`, `ios_app/QBeats/AudioEngine.swift:4871 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), l'avvio (`prepareNormalStartQ`, `ios_app/QBeats/AudioEngine.swift:5132 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), `beginLocalStopQ` (`ios_app/QBeats/AudioEngine.swift:5185 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), `stopForOutputCrisisQ` (`ios_app/QBeats/AudioEngine.swift:5583 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), la pulizia dello Stop (`cleanupAfterStopQ`, `ios_app/QBeats/AudioEngine.swift:5621 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), `handleRoleOrLinkChangeQ` (`ios_app/QBeats/AudioEngine.swift:5703 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), lo Stop voluto (`stopSync`, `ios_app/QBeats/AudioEngine.swift:8784 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), l'interruzione (`handleInterruption`, `ios_app/QBeats/AudioEngine.swift:10766 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f` e `ios_app/QBeats/AudioEngine.swift:10806 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), il ramo del modo (`handleRouteChange`, `ios_app/QBeats/AudioEngine.swift:11281 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`) e la ripartenza per la frequenza (`restartForRateChangeQ`, `ios_app/QBeats/AudioEngine.swift:11687 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). `restartForRateChangeQ` (`ios_app/QBeats/AudioEngine.swift:11675 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`) ha tre chiamate: in `fireStoppedEngineNetQ`, la rete del motore fermo dal sistema (`ios_app/QBeats/AudioEngine.swift:6194 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`); in `handleRouteChange`, la frequenza a un cambio di percorso (`ios_app/QBeats/AudioEngine.swift:11252 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`); in `handleEngineConfigChange`, il cambio di configurazione (`ios_app/QBeats/AudioEngine.swift:11821 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
  - **Ogni `.stopped` del motore arriva dopo la faccia `nil`, e lo specchio della vista lo scarta finché la faccia non è `nil`.** Lo specchio di `LiveView` scarta il `.stopped` col Direttore muto in canzone (`ios_app/QBeats/UI/Live/LiveView.swift:851-855 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). La faccia la pubblica il motore a stato finito (`publishDirectorSilenceQ`, chiamata da `lowerRejoinClickPendingQ` quando `publish` è vero, `ios_app/QBeats/AudioEngine.swift:4031-4033 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). Due chiamate passano `publish: false`, perché lì la faccia la sistema chi chiama: la crisi (`enterDirectorSilenceQ`, `ios_app/QBeats/AudioEngine.swift:4217 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), dove la pubblica chi chiama la crisi, e lo Stop voluto (`stopSync`, `ios_app/QBeats/AudioEngine.swift:8784 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), che la toglie da sé dopo l'avviso alla stanza (lo dice il commento ad `ios_app/QBeats/AudioEngine.swift:4022-4023 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
- **L'invariante del DSP del battito in attesa** (A432, parte 2a; VERIFICA_REFEREE_A432_PARTE1_2026-11-11, §3.2 [R]; messaggio di `5639cfbd`, voce X2 [R]): **dopo ogni scrittura il campione arrotondato del battito in attesa non è mai prima del cursore.** Se `setBPM` o `setBeatPosition` lo mettono alle spalle, il campione va al cursore e l'identità non cambia (`core_engine/MetronomeDSP.cpp:71-73 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `core_engine/MetronomeDSP.cpp:330-332 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`); `setBeatPositionTimeOnly` lo tiene col suo «subito», che confronta il campione esatto. Con le guardie della parte 2b il DSP rifiuta un ingresso fuori dominio senza scrivere nessun campo: `setBPM` e `scheduleBPMChange` un tempo che non sia un numero finito maggiore di zero (`core_engine/MetronomeDSP.cpp:48 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `core_engine/MetronomeDSP.cpp:87 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`); `resetForStart`, `setBeatPosition` e `setBeatPositionTimeOnly` un battito che non sia un numero finito maggiore o uguale a zero (`core_engine/MetronomeDSP.cpp:268 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `core_engine/MetronomeDSP.cpp:305 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `core_engine/MetronomeDSP.cpp:367 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`) (VERIFICA_REFEREE_A432_PARTE2A_OPUS_2026-11-12, §3.3 e §3.7 [R]). Il costruttore e `setSampleRate` restano senza guardia. Quello che faceva prima: BUGS v96, `TD-battito-in-attesa-nel-passato-click-muto`. ⚠️ **Marcatura 02/12/2026 (A447):** superata da A445 per il costruttore e `setSampleRate`, che ora hanno la guardia, e per il dominio di tempo e battito, che ora ha anche un tetto: capitolo «L'AMMISSIBILE NEI DATI E NEL MOTORE (A445) E LE FORME A SCHERMO DI CD007 (A446) — LE REGOLE, LE DECISIONI DEL REFEREE E I LIMITI», parte 2.
- **I tre tipi puri della parte 2** (VERIFICA_REFEREE_A432_PARTE1, §3.3 [R]): `FollowerBandCount` (`ios_app/QBeats/Models/FollowerBandCount.swift:141 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), `SectionPreloadDecision` (`ios_app/QBeats/Models/SectionPreloadDecision.swift:16 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), `SectionRealign` (`ios_app/QBeats/Models/SectionRealign.swift:13 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). Nel motore il conto nasce solo da `enter` (`ios_app/QBeats/AudioEngine.swift:3127 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`); `init(map:anchor:)` è solo per i test (VERIFICA_REFEREE_A432_PARTE2A_OPUS, §3.4 [R]).
- **Le scelte P36-P42** (referto A431; le decisioni del referee: VERIFICA_REFEREE_A431_2026-11-09, §3.1 [R]), e lo stato misurato a `5639cfbd`:
  - **P36 — (a):** l'indice del battito in attesa tenuto nel DSP, coi due getter e la funzione del ponte; il banco prova anche la chiamata dopo un battito messo a «subito» senza correzione, dove il getter deve dire il battito che esce davvero. Il fuori griglia in sé resta di J.8. **Costruita** nella parte 1 (`getPendingBeat`, `core_engine/MetronomeDSP.h:148 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `getPendingSamplesAhead`, `core_engine/MetronomeDSP.h:173 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
  - **P37 — confermata:** l'ora del battito in attesa dai campioni del DSP sull'ora d'uscita del buffer, con una cattura sola di Link. **Costruita** nella 2b (`ios_app/QBeats/AudioEngine.swift:3258 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
  - **P38 — sì:** U9 legge il getter; una regola sola per il conto e per U9. **Costruita** nella 2b (`ios_app/QBeats/AudioEngine.swift:6709 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
  - **P39:** lo «stesso avvio» non si legge mentre l'iPad suona; resta un controllo dell'ingresso. **Costruita** nella 2b: il motore azzera il conto a ogni Play accettato della band (`ios_app/QBeats/AudioEngine.swift:2661 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
  - **P40 — (i), in 3c-2:** il limite scritto, «non certo» col motivo `salto`, la prova C23; dentro la regola di Mauro del 19/10 (LIBRO, riga `2026-10-19`, domanda 6). Nota N3 di V2 [R]: il caso è meno raro di quanto scrive A431, perché la sessione della band rinasce ogni volta che un suo apparecchio resta solo. **Da costruire** (SCALETTA v25, Sezione M, punto 2). Il capitolo «IL CONTO DEL FOLLOWER DALLA BAND…» la cita con un rimando.
  - **P41 — confermata:** il numero della sezione sul precarico e il controllo sulla coda del motore; non scarta niente di legittimo. Il contatore d'epoca (OSS2) resta un debito suo. **Costruita** nella 2b (`SectionPreloadDecision.accepts`, `ios_app/QBeats/AudioEngine.swift:7855 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`).
  - **P42 — confermata,** col motivo nuovo `direttore-tolta-nella-chiamata` (un segno di coda, un ingresso della regola, un motivo e il trattamento del «niente» di C.1). **Da costruire** in 3b: a `5639cfbd` il motivo non c'è. ⚠️ **Marcatura 20/11/2026 (A438):** costruita in 3b, parte 2: il motivo c'è (`ios_app/QBeats/Models/RecoveryDecision.swift:83 @ 3cb6ba039275180ce54c460487044c2d6a756bda`), col segno e il «niente» di C.1 (referto A437 (`HANDOFF/MISURE_CC_2026-11-18_A437-USCITA-AUDIO-PASSO-2A-PEZZO-3B.md`, 384104 B, sha256 `dd2ad781e6cc81fc065fa4bd4d02df8768d77d3b85bcd1b3edcb3303d4202c96`), par. 27), e con la regola del segno del seguito 3; le regole nel capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…» (BOX5 V61), voci b e c.
- **`processBuffer` alloca già oggi** [Certo sulle righe, rilette da CC; VERIFICA_REFEREE_A431, §3.3, e VERIFICA_REFEREE_A432_PARTE1, §4, punto 3 [R]]: il vettore dei battiti (`core_engine/MetronomeDSP.cpp:466 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`) e i due `push_back` (`core_engine/MetronomeDSP.cpp:534 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; `core_engine/MetronomeDSP.cpp:594 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). Non gira nel render ma su audioQueue (la sola chiamata, `ios_app/QBeats/AudioEngine.swift:10183 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`, in `scheduleNextBuffer`): non viola la Costituzione, §4. La garanzia che si chiami solo su audioQueue oggi è solo un commento. Decisione del referee del 15/11 (mandato A434, §4.4): un fatto, nessun ticket.

## IL PEDALE COME LO SCHERMO — LA REGOLA, LE DECISIONI DEL REFEREE E GLI INVARIANTI (A429)

> Costruito in A429 e nei seguiti 1, 2 e 3, su master col commit `33d1336c5fc1f19eee95fa7a5987fd9bd02b061b` (squash del ramo `build-check/a429-pedale-come-lo-schermo` a `87fb8f0b`), collaudato l'08/11 sull'IPA #811 (COLLAUDO_A429_ESITI_2026-11-08 [R]). Le fonti: il referto d'arresto di A429 (`HANDOFF/MISURE_CC_2026-11-07_A429-PEDALE-COME-LO-SCHERMO.md`, 70450 B, sha256 `baa427f08e949f6e1b750d9a47bf0064a00751a900e10fdae1dab5f158b02f80`); le decisioni del referee (VERIFICA_REFEREE_A429_ARRESTO_2026-11-07, par. 2, con le correzioni dopo i verificatori B1 del seguito [R]); i messaggi dei commit di `33d1336c`. In BUGS v95 `TD-pedale-midi-play-senza-runner` è chiuso per Direttore e Solo.

### La regola (`PedalPressDecision`)

Il pedale non ha una strada sua: preme il comando che lo schermo mostra adesso, con la stessa funzione del tocco (`PedalPressDecision.decide`, `ios_app/QBeats/Models/PedalPressDecision.swift:127-161 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; l'ordine nel commento di testa, `ios_app/QBeats/Models/PedalPressDecision.swift:8-19 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). L'ordine, come lo scrive il codice:

1. **Follower:** com'è oggi; passa solo il muto, e non passa di qui (`ios_app/QBeats/Models/PedalPressDecision.swift:134-137 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; la guardia del Follower in `executeMIDIAction`, `ios_app/QBeats/AudioEngine.swift:7631-7641 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
2. **Direttore muto in canzone:** com'è oggi: Play/Pause → il tasto del silenzio, Stop → `handleStop` (`ios_app/QBeats/Models/PedalPressDecision.swift:138-146 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
3. **Click in moto → Stop** (`ios_app/QBeats/Models/PedalPressDecision.swift:147-150 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Per il Play/Pause «in moto» è `isPlaying`; per lo Stop è `isPlaying`, oppure il segno «partenza chiesta» alzato, oppure il motore `.playing` o `.countIn` (`inMotion`, `ios_app/QBeats/Models/PedalPressDecision.swift:111-118 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
4. **Stop a click fermo → niente** (`ios_app/QBeats/Models/PedalPressDecision.swift:151-154 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
5. **Play/Pause con una partenza o un arresto in corso → niente**, su ogni schermo: il segno alzato, oppure il motore `.playing`/`.countIn` con `isPlaying` falso (`ios_app/QBeats/Models/PedalPressDecision.swift:155-158 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
6. **Lo schermo di adesso:** il comando che mostra, o niente: un comando di partenza, oppure BACK TO SHOWS sulla fine scaletta di Direttore e Solo (`screenCommand`, `ios_app/QBeats/Models/PedalPressDecision.swift:166-210 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).

Il lampo esce dalla stessa decisione: fuori dal silenzio c'è se e solo se il pedale ha premuto un comando; nel silenzio com'è oggi (`ios_app/QBeats/Models/PedalPressDecision.swift:212-214 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; `ios_app/QBeats/Models/PedalPressDecision.swift:142-144 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Il motore applica la regola prima del lampo, sugli specchi del principale letti adesso e sullo schermo che la porta aperta legge adesso (`ios_app/QBeats/AudioEngine.swift:7597-7617 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).

### Le decisioni del referee

- **D1 — la fonte «partenza chiesta» è un segno del motore, abbassato dopo l'esito di quell'avvio** (VERIFICA_REFEREE_A429_ARRESTO_2026-11-07, par. 2, D1 [R]). Il segno vive nel motore, si legge e si scrive solo sul principale, con un gettone; nessuna `@Published` (`ios_app/QBeats/AudioEngine.swift:7768-7773 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Lo alza il runner subito prima della partenza (`SetlistRunner.prepareAndStartCurrentSection` chiama `startRequestedByRunner`, `ios_app/QBeats/SetlistRunner.swift:341 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; `ios_app/QBeats/AudioEngine.swift:7785-7803 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); nello stesso giro del principale si accoda su audioQueue un passo che fa solo il `DispatchQueue.main.async` dell'abbassamento (`ios_app/QBeats/AudioEngine.swift:7796-7802 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; `lowerStartRequest`, `ios_app/QBeats/AudioEngine.swift:7806-7811 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`): la coda è seriale, quindi il segno scende dopo che l'esito dell'avvio è arrivato sul principale, anche per un avvio rifiutato o fallito. È l'unico passo nuovo su audioQueue, concesso dal referee: non tocca nessuno stato della coda, né il render, né il DSP, né Link. Correzione dopo i verificatori B1 [R]: sul Follower la funzione chiama solo `start()`, niente segno, niente passo, nessuna riga (`ios_app/QBeats/AudioEngine.swift:7786-7789 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Il tocco alza il segno perché passa dal runner, ma non lo legge.
- **D2 — lo Stop del pedale nella finestra di partenza ferma** (D2 [R]): per lo Stop «in moto» c'è anche il segno alzato (`ios_app/QBeats/Models/PedalPressDecision.swift:115-116 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), e lo Stop chiama `stop()`, che sulla coda seriale gira dopo il blocco d'avvio. Correzione dopo i verificatori B1 [R]: col segno alzato e `isPlaying` già vero vale il click in moto, e il Play/Pause ferma, come il dito sulla fascia; «col segno alzato il Play/Pause non fa niente» vale solo con `isPlaying` falso (regola 5). Lo Stop nella finestra (meno di 90 ms) è provato dal banco; a mano non si raggiunge (COLLAUDO_A429_ESITI_2026-11-08, prova 6 [R]).
- **D3 — il foglio dell'import si legge da `QBeatsApp.swift`, non da UIKit** (D3 [R]): lo stato «foglio dell'import aperto» è leggibile vivo dalla porta, con gli stessi scrittori negli stessi momenti (`ImportSheetPresence`, `ios_app/QBeats/QBeatsApp.swift:99-100 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; `ios_app/QBeats/QBeatsApp.swift:13 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); col foglio aperto la porta legge «coperto-foglio-import» (`ios_app/QBeats/Models/PedalPressDecision.swift:47-48 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **D5 — sulla schermata di debug il pedale a click fermo non fa niente** (D5 [R]): il debug è uno strumento di prova, non uno schermo di palco; non ha una porta (`PedalScreen.noDoor`, `ios_app/QBeats/Models/PedalPressDecision.swift:61-62 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`); a click in moto vale la regola 3.
- **La porta del player si chiude prima che la fine scaletta chiuda lo show** (seguito 2; messaggio di `b1dd4ea9` nel messaggio di `33d1336c` [R]): col dito (BACK TO SHOWS, la freccia «<») e col pedale, `LiveView.leaveEndShow` chiude la porta e poi chiude lo show (`ios_app/QBeats/UI/Live/LiveView.swift:1539-1542 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), così un secondo colpo trova «nessuna-porta»; collaudato l'08/11 (prove 3, 15 e 16 [R]).
- **Tutte le porte si chiudono a ogni cambio di pagina** (seguito 3; messaggio di `87fb8f0b` nel messaggio di `33d1336c` [R]): `QLiveRootView.navigate(to:)`, la porta unica di `page`, chiama `AudioEngine.closeAllPedalDoors` solo se la pagina cambia davvero, prima di cambiarla (`ios_app/QBeats/UI/QLive/QLiveRootView.swift:146-149 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`; `ios_app/QBeats/AudioEngine.swift:7761-7766 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`, con la riga «[Q-BEATS][PEDALE] porte chiuse:<n> motivo:pagina-<pagina>»); la pagina nuova apre la sua porta quando compare (`openPedalDoor`, `ios_app/QBeats/AudioEngine.swift:7745-7749 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Così il pedale non preme mai il comando di uno schermo che se ne sta andando; collaudato l'08/11 (prove 8 e 13 [R]).

### Le decisioni di Mauro che la regola applica

- LIBRO, riga `2026-10-19` «LE DODICI RISPOSTE DI MAURO DEL 19/10», domanda 3: il pedale fa quello che fa il tasto sullo schermo, in tutti i ruoli (marcata l'08/11).
- LIBRO v95, riga `2026-11-07` «IL PEDALE SUL VELO FA COME IL TOCCO (LA «A»).»: la regola 6 sui veli.
- LIBRO v95, riga `2026-11-07` «LO STOP DEL PEDALE FUORI DAL PLAYER FERMA LO STESSO…»: la regola 3 su ogni schermo, l'eccezione voluta.
- LIBRO v95, riga `2026-11-08` «IL PEDALE NEI DETTAGLI CON START SHOW O BACK TO SHOW FA COME IL TASTO…»: la regola 6 nei dettagli.
- LIBRO v95, riga `2026-11-08` «IL PEDALE SULLA FINE SCALETTA PREME BACK TO SHOWS (LA «A»).»: la regola 6 sulla fine scaletta.
- La «B» del 05/11, «Il pedale Stop ferma la band in ogni momento» (LIBRO v95, riga `2026-11-05` «IL TASTO DEL DIRETTORE DURANTE L'ATTESA DEL RIENTRO…»): le regole 2 e 3.

### Gli invarianti

I referti di A429 e dei seguiti non ne segnano nessuno «per BOX5» [M: nei quattro referti la parola «BOX5» compare due volte, nessuna su un invariante]. Il codice ne scrive due in loco [M]:

- **Per il tocco niente cambia nelle righe:** le righe dei tocchi escono come prima, e solo il pedale aggiunge « origine:pedale» (`originSuffix`, `ios_app/QBeats/Models/PedalPressDecision.swift:265-269 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`).
- **Il tocco alza il segno «partenza chiesta» ma nessun tasto e nessun velo lo legge** (`ios_app/QBeats/AudioEngine.swift:7768-7771 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`): il segno è un ingresso del pedale, non della grafica.

### Da guardare

- **La porta non è nel banco:** il banco compila solo `QBeats/Models` (`ios_app/QBeats/Models/PedalPressDecision.swift:24 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), e le porte stanno nelle viste e nel motore; la prova è il telefono (VERIFICA_REFEREE_A429_SEGUITO_2_RITORNO_2026-11-08 [R]; il collaudo dell'08/11).
- **Il pedale CC:** ogni messaggio CC conta come un colpo, anche il rilascio (BUGS v95, `TD-pedale-cc-ogni-messaggio-e-un-colpo`).
- **Il doppio tocco nella finestra di partenza** rifà la preparazione (BUGS v95, `TD-doppio-tocco-nella-finestra-di-partenza-rifa-la-preparazione`).
- **Il pedale sul Follower:** oggi solo il muto; il Join e il Rejoin col pedale sono la domanda di prodotto CD-Q20 (LIBRO v95, Sez.4), e la prova sul telefono si fa col suo collaudo (mandato A430, §2.3 a [R]).
- **Il commento della porta** (`ios_app/QBeats/AudioEngine.swift:7733-7734 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`) dice ancora «vale anche in sfondo e a schermo bloccato»; dopo un cambio di pagina la porta nuova si apre solo quando la pagina compare (VERIFICA_REFEREE_A429_SEGUITO_3_RITORNO_2026-11-08, N2 [R]): si corregge al primo lavoro che tocca il file (SCALETTA v24, Sezione L, punto 2). ⚠️ **Marcatura 17/11/2026 (A436):** il tap tempo del pedale del Direttore a canzone in corso, costruito in A435, sta nel capitolo «IL PEZZO 3C-2 …», voce c.

## DIRETTORE E FOLLOWER — LE DECISIONI TECNICHE DEL REFEREE SU CD002 (A428)

> Le scelte tecniche del referto A428 (`HANDOFF/MISURE_CC_2026-11-07_A428-MISURA-CD002-FOLLOWER-STOP-ENDSHOW-FRECCIA-IPAD.md`, 129453 B, sha256 `e13cb05dff38825c6818024ab20ad55e1775b1e5947572b88caed0b151f24b12`), §3, e le decisioni del referee, copiate da VERIFICA_REFEREE_A428_2026-11-07, §3 e §4 [R]; «Come si rispetta la soglia» dei 7 secondi, copiato da RISPOSTA_REFEREE_A_CD002_v2_2026-11-07, §2.3 [R], con le righe di Q-BEATS rimisurate da CC @ `33d1336c5fc1f19eee95fa7a5987fd9bd02b061b` (i file citati sono uguali fra `a7d3a4c06a3997b1aa42994044319de0c1549745` e master) e quelle di `ABLLink.h` (LinkKit 4.0, fuori dal deposito dal 14/10) @ `490a3632e48ae9778f5f36d3a1e876a6099219b4`, antenato di master; il percorso dei file scritto per intero. Della seconda frase di `ABLLink.h` che la risposta cita fra virgolette qui resta solo il rimando alla riga: le fonti di Ableton si riportano in sintesi, con una sola citazione breve. Le righe di prodotto firmate da Mauro: LIBRO v95, le cinque righe «(CD002, RIGA 1-5)».

### B1-B9

- **B1 — accolta, strada (i).** L'iPad fuori conta gli Stop del Direttore che non sono falsa partenza, partendo dal runner all'uscita, con un tipo puro nuovo in `Models/` e il suo banco. La fase del Play ricevuto si registra anche in FUORI (è solo una lettura). Con un buco di segnale dall'uscita in poi il conto non è più certo, e allora niente chiusura automatica. Il Direttore in crisi che chiude la canzone senza Stop rende il conto non certo.
- **B2 — accolta.** A scaletta chiusa END SHOW vince sulla faccia FUORI: la regola sta in `FollowerVeilDecision`, non nella vista. Costruisce la marcatura del 04/10 di 2D-A2 e chiude `TD-follower-lascia-la-fine-show-quando-perde-il-direttore`.
- **B3 — accolta:** i tempi di 2D-A2 non si toccano.
- **B4 — accolta**, alla firma della riga 1: `HoldToStopButton` anche nella fascia IN SYNC, con la stessa porta; nel banco il caso IN SYNC col runner a metà canzone; nel collaudo la riga «stop NON inviato a Link» e la band che continua.
- **B5 — dipende dalla risposta di Mauro** (domanda 3). ⚠️ **Cade** (mandato A430, §5.3): Mauro, 07/11, 15:26, «A», il rientro col tocco (DECISIONI_MAURO_2026-11-07_CD002, par. 1 [R]; LIBRO v95, riga `2026-11-07` «DOPO LO STOP SI RIENTRA COL TOCCO, COME DA OGNI RE-ENTRY (CD002, RIGA 2).»).
- **B6 — accolta.** La proposta viene dal conto di B1, nella forma incerta quando il conto non è certo. Alla partenza in sync si costruisce la regola 9.5, già ratificata (LIBRO `2026-09-18` «DECISIONE 9.5»): se il tempo della sessione non combacia con la prima sezione della canzone armata, l'iPad resta fermo.
- **B7 — accolta:** la riga del rifiuto sparisce quando la causa finisce (decisione del 04/10, SCALETTA J.6), nel giro di costruzione.
- **B8 — accolta:** la tonda da 44 su Direttore e Follower riusa la faccia della testata del Solo, col bersaglio sul tasto (lezione del gate S3, LIBRO `2026-07-14`), con l'anello deciso da Mauro (CD002, «2. B»). Come scala su iPad lo decide il giro dell'iPad.
- **B9 — accolta come direzione, Parte B:** Xcode fisso nella CI; la famiglia degli apparecchi dichiarata in `project.yml`; prima dell'SDK 27 una prova su un ramo (misura minima della finestra, orientazioni come sono). Oggi la CI compila con Xcode 26.6 e SDK 26.5 (`DTXcode` 2660, `DTSDKName` iphoneos26.5, IPA #807) [Certo, misura CC].

### La domanda 5 del referto A428

- **Domanda 5:** la decide il referee applicando le regole ratificate. Fino a quando la band non finisce, chi si è fermato sull'ultima canzone resta in Re-entry, e la freccia porta ai Dettagli come a show vivo (LIBRO `2026-08-30` ① e righe del 09/09). END SHOW arriva insieme agli altri (decisione 3a; «più cose trasversali e uguali ci sono meglio è», 04/10). Questo diverge dalla raccomandazione di CC (END SHOW subito). Mauro può obiettare.

### La soglia dei 7 secondi

- **Come si rispetta la soglia** (decisione del referee; si prova nel banco e sull'apparecchio nel giro di costruzione):
  - il buco si misura fra due colpi del Direttore (`ios_app/QBeats/Models/DirectorHeardTracker.swift:104-113 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), che ne manda uno al secondo (A428, b.1);
  - il richiamo di Link arriva solo «if Session transport start/stop state changes» (`Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h:96-102 @ 490a3632e48ae9778f5f36d3a1e876a6099219b4`): uno Stop e un Play caduti tutti e due dentro il buco possono non arrivare come eventi [Probabile];
  - per questo, al ritorno del segnale l'iPad guarda l'ora dell'ultimo Play o Stop che Link tiene nella sessione (`ABLLinkTimeForIsPlaying`, `Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h:385-386 @ 490a3632e48ae9778f5f36d3a1e876a6099219b4`), che l'app legge già (`ios_app/QBeats/LinkEngine.mm:816-818 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`). Se è cambiata di più dei pochi millesimi della ripetizione del Direttore (`ios_app/QBeats/Models/DirectorReannounceDecision.swift:84-92 @ 33d1336c5fc1f19eee95fa7a5987fd9bd02b061b`), nel buco il Direttore ha fermato e fatto ripartire, e l'iPad conta la canzone chiusa;
  - un buco cominciato subito dopo un Play, dentro la finestra della falsa partenza (2D-D7-bis), non si può leggere con certezza: in quel caso il conto è «non sicuro» anche sotto i 7 secondi;
  - se la prova non regge, il referee torna da Mauro.

### Stato

- **Tutto da costruire**, nella costruzione del giro di Direttore e Follower (SCALETTA v24, Sezione L, punto 6; I.7.2), dopo il disegno di CD (I.7.1); B9 nella Parte B (SCALETTA v24, Sezione L, Parte B). In BUGS v95 i ticket che la costruzione chiude: `TD-follower-lascia-la-fine-show-quando-perde-il-direttore` (B2) e `TD-follower-sulla-canzone-sbagliata-sposta-il-tempo-della-band` (B6 e la regola 9.5).

---

## IL CONTO DEL FOLLOWER DALLA BAND — LE REGOLE, LE DECISIONI DEL REFEREE, GLI INVARIANTI E I LIMITI (A431-A432)

> Il pezzo 3c-1 di A432, su master con `5639cfbd`, collaudato il 15/11/2026 sull'IPA #829. Fonti: il messaggio di `5639cfbd`, voci X3-X6, B7 e B10 [R]; le verifiche e le decisioni del referee delle parti 2b, 2c e 2d [R]; i referti di CC. Una sede per voce: il DSP, i tipi puri e P36-P42 stanno nella parte «IL PASSO 2A, PEZZO 3A (A425-A427)»; i difetti in BUGS v96; le parole di Mauro nel LIBRO v96. Mandato A434.

### Le regole e le decisioni del referee

- **A.2 — col posto uguale e un tempo armato, nessun riallineo** (ratificata: VERIFICA_REFEREE_A432_PARTE2B_2026-11-12, §3 [R]). Lettera nuova di A424 par. 3.3 b: il caricamento della sezione esiste perché il riallineo che alza il contatore dei tick lascia il tempo armato senza scatto; col posto uguale il contatore non si tocca, il tempo armato scatta da sé e la W2 esce come prima.
- **A.3 — l'àncora all'istante della battuta di Link**, non all'ora d'uscita del primo buffer (ratificata, stesso §3 [R]). Lettera nuova di A424 par. 3.3 a. La fonte, verbatim: «All host time values used in the Link API refer to host times at output.» (https://ableton.github.io/linkkit/); e il README di Link (https://github.com/Ableton/link) (VERIFICA_REFEREE_A432_PARTE2B_2026-11-12, §3 [R]). Il danno della lettera di prima comincia già a 1/8 di battito, la tolleranza del contatore d'accordo.
- **Il caso 4 dentro la finestra «sync skip»** (ratificato, stesso §3 [R]): il riallineo dovuto «ingresso» e «al-secondo» gira anche dentro la finestra. Dopo un ingresso il DSP riparte all'«uno» sull'ora di Link e l'ora del battito in attesa viene dal DSP: il nome si calcola sull'ora vera del click. Se la correzione dopo la finestra sposta il click di mezzo battito o più, il caso 2 rilegge. Lettera nuova di A424 par. 3.3 b, caso 4.
- **Il contatore d'accordo guarda il nome e l'ora: vale solo un battito uscito sulla griglia** (DECISIONI_REFEREE_A432_PARTE2C_ARRESTO_2026-11-13, §0, §1 e §7 [R]). Il battito di controllo è l'ultimo battito contato uscito sulla griglia (sezione, battito, ora d'uscita). Si aggiorna a ogni battito contato, tranne quelli contati mentre un riallineo dovuto «buco» aspetta la sua lettura e il battito uscito «subito»; si azzera col conto, con una mappa diversa e a ogni avvio del motore, salvo quando un «buco» aspetta ancora la lettura. Senza nessun battito sulla griglia il contatore usa l'àncora, solo se è nata nell'avvio in cui si fa la lettura (§3 [R]). Le letture del Direttore dell'ultimo battito contato non cambiano.
- **«Il riallineo non sposta mai un click nel tempo, a meno dello scarto fra sequencer e DSP dopo un cambio di tempo (lo stesso spostamento di ogni correzione di fase).»** Decisione del referee (la risposta a D5-bis [R]); è scritta nel commento di `followerRealignQ` (`ios_app/QBeats/AudioEngine.swift:3380-3384 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), che la limita al riallineo «che riapre la sezione col motore in drenaggio» e il blocco della cura porta il limite misurato (`ios_app/QBeats/AudioEngine.swift:3486 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). La formula (referto della 2c, §2.3): ε = (o / frequenza) · (1 − tempo vecchio / tempo nuovo) secondi, con o lo scostamento dell'«uno» nel suo buffer; il click si sposta di −ε. I massimi a 48 kHz con o = 512: 3,5 ms per 121 → 91, 5,3 ms per 60 → 120, 16,8 ms per 180 → 70. La causa: BUGS v96, `TD-sequencer-non-riancorato-allo-scambio-di-sezione`.
- **La regola dell'ingresso** (DECISIONI_REFEREE_A432_PARTE2D_ARRESTO_2026-11-14, la (i) [R]): il conto nasce al fuoco col conto vivo, col segno della mappa alto o con «canzone in corso» alta (`ios_app/QBeats/AudioEngine.swift:3081 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`). **E1** (DECISIONI_REFEREE_A432_PARTE2D_ARRESTO-2_2026-11-14 [R]): il Play accettato della band abbassa il segno della mappa di prima (`ios_app/QBeats/AudioEngine.swift:2663 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`), prima del primo `start()` e della mappa nuova. Le uscite di `start()` che lasciano il segno alto: BUGS v96, `TD-uscite-di-start-senza-avvio-lasciano-il-segno-della-mappa`. Al collaudo del 15/11: 32 ingressi su 32 con l'àncora presa (COLLAUDO_A432_2D_ESITI_2026-11-15, §1 [R]). Il difetto che la regola cura (il conto che non nasceva mai all'ingresso normale, perché il banco provava un ordine dei blocchi mai visto sugli apparecchi) è nato e morto sul ramo di A432, mai su master: nessun ticket (decisione del referee del 15/11; mandato A434, §4.4).
- **La cura del drenaggio riaperto e la sua soglia** (DECISIONI_REFEREE_A432_PARTE2C_ARRESTO, §5; VERIFICA_REFEREE_A432_PARTE2C_2026-11-13, §3.1, voce 2; CONGEDO_REFEREE_2026-11-15_A432-2D-VERIFICATA-PRONTA-AL-COLLAUDO, §4; VERIFICA_REFEREE_A432_PARTE2D-BIS_2026-11-15, §3 [R]): quando un riallineo riapre una sezione col motore in drenaggio, la posizione del DSP va all'ora vera della chiamata con le due chiamate della correzione di fase e solo quelle; la cura si salta se il sequencer sta lontano dal DSP più di quanto il drenaggio può spiegare. La soglia, a un lato: da −1,575 a +5,575 buffer al tempo della lettura, a 48 kHz da −16,8 a +59,5 ms; il margine è 1,575 buffer alla frequenza vera (`ios_app/QBeats/AudioEngine.swift:3543-3544 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`); copre i cali di tempo fino a 2,575 volte a ogni frequenza; su un sequencer sbagliato il click esce al più 59,5 ms in anticipo o 48,8 ms in ritardo.

### I limiti scritti

- **A.9 — quattro uscite del motore senza un test** (accettata come limite: VERIFICA_REFEREE_A432_PARTE2B, §3 [R]): `ingresso-fuori-battuta`, `ponte-di-link-spento`, `senza-mappa` e la guardia «solo il Follower» del punto R e della riga di fine sezione. Escono senza fare niente: l'iPad va come prima, con la sua riga.
- **Il drenaggio:** la strada del riallineo col motore in drenaggio, che la 2b non percorreva, il rig la modella dalla 2c (VERIFICA_REFEREE_A432_PARTE2B, §4, punto 3 [R]); il drenaggio con tre chiamate ferme è provato dalla 2d (VERIFICA_REFEREE_A432_PARTE2C, §3.3, N4 [R], che chiedeva la prova; la prova: referto della 2d, `testTheReadingAtTheLastDrainCallWithThreeFrozenCallsIsOnTime`). Fuori dal banco resta il drenaggio aperto dal riallineo «oltre la fine» e riaperto mentre una coda di click è ancora in corso (il secondo referto d'arresto della 2c, §1.4: nessuna sequenza trovata che lo produca); e il nome del battito è giusto fino a circa 700 al minuto; la scrittura della posizione fa uscire il click al campione giusto finché un battito dura almeno 2048 campioni, cioè fino a circa 1400 al minuto a 48 kHz (stesso §1.4: «nelle canzoni vere è sempre vera»).
- **Il buco col conto non ancora nato** (DECISIONI_REFEREE_A432_PARTE2C_ARRESTO, §3 [R]): resta com'è; il lato è sicuro (a un salto il contatore dice no e il conto si chiude).
- **La gara di A.5:** il caso «nome sbagliato di un intero con l'ora giusta» resta un limite (DECISIONI_REFEREE_A432_PARTE2C_ARRESTO, §2 [R]); il debito: BUGS v96, `TD-gara-del-conto-col-loadsection-del-runner`.
- **B.2 del rig del ritorno** (VERIFICA_REFEREE_A432_PARTE2C, §3.1, voce 5 [R]): il rig usa l'ora del buffer «della catena» al posto di `_bufferOutTicksQ`; prova il valore (buffer più scostamento), non quando il motore giudica l'«uno» uscito. È un limite del banco, non «la stessa regola».
- **N1, con un'interruzione** (VERIFICA_REFEREE_A432_PARTE2C, §3.3 [R]): il battito di controllo, con un «buco» in attesa, sopravvive a ogni ripartenza, anche dopo un'interruzione lunga. È la regola decisa (S3).
- **N5** (stesso §3.3 [R]): il ramo della cura in cui U9 zittisce il battito non ha un caso nel banco.
- **Un'interruzione fra la guardia e il primo fuoco** (referto della 2d, Aperto A; CONGEDO_REFEREE_2026-11-15_A432-2D-VERIFICATA-PRONTA-AL-COLLAUDO, §4 [R]): un'interruzione o un cambio di configurazione fra la guardia del secondo avvio e il primo fuoco fa ripartire il motore col segno già basso: per quella canzone niente conto, e l'iPad va come prima.
- **Il banco Swift gira solo a 48 kHz** (VERIFICA_REFEREE_A432_PARTE2D-BIS, §3 [R]): il margine in buffer (R3) e le rotture dei bordi della soglia sono provati solo nel modello Python, fuori dal deposito.
- **A.2 di A431, la (i)** (VERIFICA_REFEREE_A431_2026-11-09, §3.3 [R]): due sezioni corte di seguito dopo un cambio di metro: il limite scritto; il banco lo scrive come atteso, la prova C26 lo guarda. La causa dal lato del Direttore (la finestra che si riapre a ogni scambio) è un ingresso di J.3. ⚠️ **Marcatura 17/11/2026 (A436):** dal 3c-2 il suo «non certo» falso fa tacere l'iPad fino alla canzone dopo, al posto di «l'iPad va come prima» (VERIFICA_REFEREE_A435_PEZZO-INTERO_2026-11-16, par. 3.5 [R]); al collaudo del 17/11, canzone 6, è successo come scritto (l'esito del collaudo del 17/11 (testo del referee nel referto A435, par. 9.1 [R]), «Limite A.2» e «Da sapere», punto 4); Mauro chiede di toglierlo: BUGS v97, `TD-due-sezioni-corte-dopo-un-cambio-di-metro-zittiscono-il-follower`.
- **La deriva degli orologi** (stesso §3.3 [R]): P28 non cambia; la prova C24 misura; se la misura dà più di qualche decina di ppm, decisione nuova su P28. ⚠️ **Marcatura 17/11/2026 (A436):** la misura di C24 del 17/11, circa 15 parti per milione nella canzone lunga del pomeriggio e niente la mattina: BUGS v97, `TD-scivolamento-del-conto-nella-canzone-lunga`.
- **P40:** nella parte «IL PASSO 2A, PEZZO 3A (A425-A427)».
- **B.4, B.5 e B.6 del referto della 2b** (accettate come limiti scritti: VERIFICA_REFEREE_A432_PARTE2B, §3 [R]): B.4, il caso di A424 par. 2.2 d è raro a mano (una lettura fra lo scambio e il primo battito della sezione nuova; al banco provato a 50 al minuto); B.5, il rig del ritorno non ha un modello del DSP, e il caso in cui il getter e la ricostruzione differiscono è provato nel rig del conto; B.6, il reset dei servizi audio sul Follower azzera il conto: fino al Play successivo della band l'iPad va come prima.
- **Accanto a B.6, un fatto** (VERIFICA_REFEREE_A432_SCHEDA-C_2026-11-15, §3, C2 N1 [R]; messaggio di `5639cfbd`, voce B10 [R]): il reset dei servizi audio col motore già fermo non azzera il conto (`ios_app/QBeats/AudioEngine.swift:8911 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`, una guardia che c'era già prima di A432), contro il commento di `ios_app/QBeats/AudioEngine.swift:3005-3006 @ 5639cfbdeab8ec3f7a433836814264b9a8ae807f`; nessun danno trovato.
- **Quello che il collaudo del 15/11 non ha provato** (VERIFICA_REFEREE_A432_SCHEDA-C, §3 [R]; COLLAUDO_A432_2D_ESITI_2026-11-15, §5 [R]): il ramo «oltre la fine» e il drenaggio riaperto; un'interruzione vera (la regola del referee del 21/10, «durante un'interruzione niente che possa attivare la sessione…», è provata solo nel rig); il reset dei servizi audio, il cambio di ruolo e la levetta di Link a canzone in corso; il precarico vecchio scartato; l'«uno» del ritorno preso dal conto; il Soundbrenner che esce; C4, C24, C26, E1 (al banco), il lucchetto Play-Stop-Play e C23 b.

### Il collaudo del 15/11: i fatti per chi scrive i copioni

- **I buchi del cavo** (COLLAUDO_A432_2D_ESITI_2026-11-15, §4, punto 8 [R]; messaggio di `5639cfbd`, voce B7 f [R]): da 112 a 184 ms nella Parte 1, da 757 a 813 ms nella Parte 2, stesso iPad e stesse cuffie [Ipotesi sulla causa: nessuna]. La cura sui buchi lunghi è provata solo nella Parte 2. La sede di questa voce è qui.
- **Le righe di registro attese:** NOTE_REFEREE_COLLAUDO_A432_2D_RIGHE-ATTESE_2026-11-15 [R], per rimando. Dopo una ripartenza la lettura dice `motivo:al-secondo` dove il referto della 2c annunciava `motivo:ingresso`: cambia solo l'etichetta (BUGS v96, `TD-motivo-del-riallineo-dopo-una-ripartenza`). I registri esportati dall'app sono cumulativi: BUGS v96, `TD-esportazione-del-registro-vuota-sull-iphone`.

---

## LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)

> Regole di metodo del referee (come si verifica, come si scrive un mandato, un copione, un conteggio), una per voce, verbatim dalla prima fonte in ordine di data, con la seconda fonte dove la stessa regola c'è con parole diverse. Fuori: le note sugli strumenti del PC (restano nei congedi); le regole già scritte nel LIBRO o in BUGS, qui solo per rimando. Mandato A434, §5.3; messaggio di `5639cfbd`, voce W2 [R].

- «quando un ritorno di CC non torna col mandato, prima si chiede quale testo ha ricevuto (o si confronta col suo), poi si giudica.» — VERIFICA_REFEREE_A432_PARTE1_2026-11-11, §5, punto 1 [R]; seconda fonte: CONGEDO_REFEREE_2026-11-11_A432-PARTE-2A-CONSEGNATA, §4, punto 1.
- «una stesura che non è quella da inviare non si consegna come blocco da copiare; se un controllo è in corso, il blocco si consegna solo dopo.» — VERIFICA_REFEREE_A432_PARTE1_2026-11-11, §5, punto 2 [R]; seconda fonte: CONGEDO_REFEREE_2026-11-11_A432-PARTE-2A-CONSEGNATA, §4, punto 2.
- «nei blocchi dei verificatori solo regole scritte nelle schede, nella memoria o nei canonici.» — CONGEDO_REFEREE_2026-11-11_A432-PARTE-2A-CONSEGNATA, §4, punto 3 [R]
- «un mandato di codice di Layer 1 non si consegna come blocco pronto finché un verificatore che non l'ha visto nascere non ha riletto anche le ultime correzioni; se l'ultimo giro è piccolo e lo rileggo solo io, lo dico a Mauro prima del blocco, non dopo.» — CONGEDO_REFEREE_2026-11-11_A432-PARTE-2A-CONSEGNATA, §4, punto 4 [R] ⚠️ **Marcatura 20/11/2026 (A438):** la seconda metà («se l'ultimo giro è piccolo e lo rileggo solo io, lo dico a Mauro prima del blocco, non dopo») è superata dalle regole del 19/11 sul verificatore che guarda sempre il testo intero e sul testo intero a un verificatore nuovo dopo ogni giro di correzioni (capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)»); decisione del referee del 20/11 (mandato A438, §4.3 [R]), nata dall'errore (b) del congedo SEGUITO-4-VERIFICATO. ⚠️ **Marcatura 28/11/2026 (A442):** superata per intero, anche la prima metà, dal piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»): un solo giro di agenti per mandato, ripetuto solo su BLOCCA; le correzioni delle note minori partono senza un altro controllo.
- «dopo ogni interruzione di un comando, controllare subito lo stato degli agenti in sottofondo (file del referto e loro ora), prima di rispondere.» — VERIFICA_REFEREE_A432_PARTE2A_OPUS_2026-11-12, §5, punto 1 [R]; seconda fonte: CONGEDO_REFEREE_2026-11-12_A432-2A-VERIFICATA-SEGUITO-2B-CONSEGNATO, §4, punto 1.
- «le impronte si copiano intere, non si abbreviano a mano.» — CONGEDO_REFEREE_2026-11-12_A432-2A-VERIFICATA-SEGUITO-2B-CONSEGNATO, §4, punto 2 [R]
- «una regola sul conto si prova prima su una sonda del modello (la scena e il suo gemello), poi si scrive nel mandato.» — CONGEDO_REFEREE_2026-11-13_A432-2C-CONSEGNATA-DA-VERIFICARE, §2, punto 1 [R]; la stessa regola, con altre parole, in DECISIONI_REFEREE_A432_PARTE2C_ARRESTO_2026-11-13, §8.
- «dopo le correzioni di un controllo, prima della consegna, un ricontrollo breve sulle sole correzioni, senza aspettare che lo chieda Mauro.» — CONGEDO_REFEREE_2026-11-13_A432-2C-CONSEGNATA-DA-VERIFICARE, §2, punto 2 [R] ⚠️ **Marcatura 20/11/2026 (A438):** superata dalle regole del 19/11 sul verificatore che guarda sempre il testo intero e sul testo intero a un verificatore nuovo dopo ogni giro di correzioni (capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)»); decisione del referee del 20/11 (mandato A438, §4.3 [R]), nata dall'errore (b) del congedo SEGUITO-4-VERIFICATO. ⚠️ **Marcatura 28/11/2026 (A442):** la marcatura del 20/11 cade con le regole che la superavano, superate a loro volta dal piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»). La regola torna in vigore come rilettura del referee, senza agenti: è compatibile col piano, che vieta solo di far verificare la correzione da un altro agente (decisione del referee del 28/11).
- «un prompt che non e' in HANDOFF si dichiara a Mauro prima dell'invio.» — CONGEDO_REFEREE_2026-11-13_A432-2C-CONSEGNATA-DA-VERIFICARE, §2, punto 3 [R]
- «ogni scena d'ingresso o d'avvio del banco si confronta con l'ordine dei registri.» — CONGEDO_REFEREE_2026-11-15_A432-2D-VERIFICATA-PRONTA-AL-COLLAUDO, §2, punto 1 [R]
- «nessun «non raggiungibile» senza aver letto ogni uscita del percorso.» — CONGEDO_REFEREE_2026-11-15_A432-2D-VERIFICATA-PRONTA-AL-COLLAUDO, §2, punto 2 [R]
- «una scena di prova deve far vedere l'effetto che si sente, non solo la scelta interna.» — CONGEDO_REFEREE_2026-11-15_A432-2D-VERIFICATA-PRONTA-AL-COLLAUDO, §2, punto 3 [R]
- «un conteggio si scrive col suo perimetro.» — CONGEDO_REFEREE_2026-11-15_A432-2D-VERIFICATA-PRONTA-AL-COLLAUDO, §2, punto 4 [R]
- «la scritta del teleprompter si legge a fonte sul player del ruolo del passo.» — CONGEDO_REFEREE_2026-11-15_A432-COLLAUDATO-OK-VERSO-LO-SQUASH, §4, punto 1 [R]
- «una domanda nomina l'oggetto (le cuffie, il Wi-Fi).» — CONGEDO_REFEREE_2026-11-15_A432-COLLAUDATO-OK-VERSO-LO-SQUASH, §4, punto 3 [R]
- «quando CC aggiunge testo a un file, il mandato dice di misurare gli a capo del file (conto dei CR) e di usare gli stessi.» — CONGEDO_REFEREE_2026-11-15_A432-SU-MASTER, §4, punto 3 [R]
- **Per rimando:** la regola dei copioni del collaudo (i passi in battute della sezione e con la scritta del teleprompter, non in secondi) è nel LIBRO v96, riga `2026-11-15` «I PASSI DEI COPIONI DEL COLLAUDO…»; il conteggio dei registri per finestra di tempo (CONGEDO_REFEREE_2026-11-15_A432-COLLAUDATO-OK-VERSO-LO-SQUASH, §4, punto 2) è in BUGS v96, `TD-esportazione-del-registro-vuota-sull-iphone`.

---

## IL PEZZO 3C-2 — IL SILENZIO DEL CONTO NON CERTO (LA (b)), LA CHIUSURA ALLA FINE CANZONE CONSEGNATA, IL TAP TEMPO DEL DIRETTORE, D15: LE REGOLE, LE DECISIONI DEL REFEREE, GLI INVARIANTI E I LIMITI (A435)

> Il pezzo 3c-2 di A435, su master con `d9f37e3db9cbd13bb883de87210ac5b520d06341` (squash della punta collaudata, l'albero uguale al byte), collaudato il 17/11/2026 sull'IPA #838 (iOS Signed Build #838, run 43945105775). Fonti: il referto A435 (`HANDOFF/MISURE_CC_2026-11-16_A435-USCITA-AUDIO-PASSO-2A-PEZZO-3C-2.md`, 199729 B, sha256 `0990f6ab17b5b5df2c7b5f2c3655dd7cdafe8ce175526473fc64629e0c5282cb`), par. 6-9; il mandato di costruzione e i seguiti 1-4 di A435 [R]; le verifiche del referee (VERIFICA_REFEREE_A435_PARTE-1_2026-11-16, VERIFICA_REFEREE_A435_PEZZO-INTERO_2026-11-16, VERIFICA_REFEREE_A435_SEGUITO-3_2026-11-17) [R]; i congedi del referee dal 16/11 al 17/11 [R]; l'esito del collaudo del 17/11 (testo del referee nel referto A435, par. 9.1 [R]). Una sede per voce: i difetti in BUGS v97; le parole di Mauro nel LIBRO v97; le regole del conto di prima nel capitolo «IL CONTO DEL FOLLOWER DALLA BAND…». Le righe sono a `d9f37e3db9cbd13bb883de87210ac5b520d06341`. Mandato A436, §4.1.

### a) La (b): il segno del silenzio e le sue regole

- **Dove si alza** (mandato COSTRUZIONE, par. 4 a [R]; referto A435, par. 7.3 a e 7.4): solo al punto R, quando una lettura di un conto vivo e aperto non è certa mentre l'iPad suona. La riga «[Q-BEATS][CONTO-BAND] non certo motivo:… - il click tace fino alla canzone dopo, nessuna scrittura verso Link» (`ios_app/QBeats/AudioEngine.swift:3422 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; col motivo del salto fuori dallo stato porta il salto e il quanto, `ios_app/QBeats/AudioEngine.swift:3419 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), poi `raiseFollowerUncertainSilenceQ` (`ios_app/QBeats/AudioEngine.swift:3439 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`): il segno nello stato puro (`ios_app/QBeats/AudioEngine.swift:3440 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), il silenzio subito, i ritorni annullati. Il conto resta chiuso per la canzone. Alzano il segno i motivi che nascono da una lettura (senza posto, salto fuori dallo stato, salto senza accordo del contatore); quelli del seme no (P33). La riga di controllo di fine sezione e la cura (L) della voce b non lo alzano.
- **Chi lo abbassa** (par. 7.3 e): il Play del Direttore che combacia (`ios_app/QBeats/AudioEngine.swift:2681 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), il reset della macchina del Follower, cioè END SHOW, l'uscita dalla stanza, il cambio di ruolo e la levetta di Link spenta (`ios_app/QBeats/AudioEngine.swift:3062 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, in `followerResetQ`), e lo show chiuso, prima del volume a 1 (`ios_app/QBeats/AudioEngine.swift:3915 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Non lo abbassano lo Stop né la fine della canzone: serve al Play dopo.
- **Un solo padrone del volume** (par. 7.3 b e 7.4): il segno sta nello stato puro del volume (`ios_app/QBeats/Models/OutputRouteDecision.swift:101 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), e si alza solo sul Follower (`ios_app/QBeats/Models/OutputRouteDecision.swift:278 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Lo scrittore unico del mixer principale, `writeOutputVolumeQ` (`ios_app/QBeats/AudioEngine.swift:5681 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), chiede prima di ogni scrittura (`ios_app/QBeats/AudioEngine.swift:5682 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; la regola, `ios_app/QBeats/Models/OutputRouteDecision.swift:299 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`): col segno alto sul Follower nessun volume sopra 0, con la riga «volume non rimesso motivo:silenzio-del-conto strada:…». L'avvio dà 0 (`ios_app/QBeats/Models/OutputRouteDecision.swift:291 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`): una ripartenza dell'iPad nella stessa canzone resta muta (al collaudo, C17).
- **La W2 non esce** (par. 7.3 c): col segno alto il Follower non scrive su Link il tempo di sezione (`ios_app/QBeats/Models/FollowerLinkWriteDecision.swift:58 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; nel motore la riga `ios_app/QBeats/AudioEngine.swift:7930 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). L'ordine dei motivi sul Follower: l'orologio proprio, poi il silenzio del conto, poi l'interruttore di debug.
- **Durante il silenzio** (par. 7.3 d): nessuna scrittura nuova verso Link e nessun arresto nuovo (il silenzio è un volume); la macchina del Follower e il runner non sono toccati; il DSP conta in silenzio, lo schermo va avanti.
- **La ripartenza col tempo che combacia entro un decimo** (par. 7.3 e; la 9.5, LIBRO, riga `2026-09-18` «DECISIONE 9.5 — …»): al Play del Direttore, col segno alto, il tempo della sessione si confronta col tempo della prima sezione della canzone che l'iPad ha davanti (`ios_app/QBeats/AudioEngine.swift:2669 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; la regola pura, `ios_app/QBeats/Models/BandTempoMatchDecision.swift:37 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, con la tolleranza di un decimo, `ios_app/QBeats/Models/BandTempoMatchDecision.swift:28 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, e un margine di un miliardesimo per la virgola mobile, `ios_app/QBeats/Models/BandTempoMatchDecision.swift:34 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Il tempo arriva al motore con la misura, dal runner (`ios_app/QBeats/AudioEngine.swift:3073 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`) e col RIENTRA (`ios_app/QBeats/AudioEngine.swift:3834 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, da `ios_app/QBeats/UI/QLive/QLiveSession.swift:355 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Un tempo che non si sa non combacia. Se combacia, il segno giù prima dell'avvio, l'ingresso di sempre e la riga «play dopo un non certo … combacia:1» (`ios_app/QBeats/AudioEngine.swift:2674 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`).
- **Il Play che non combacia** (seguito 3 di A435, par. 2; referto A435, par. 8.3; la voce d qui sotto): IN SYNC, entro mezza battuta, l'iPad non parte e apre la canzone armata senza avvio (`ios_app/QBeats/Models/FollowerSyncDecision.swift:214 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); allo Stop del Direttore arma la successiva. Da FUORI armato resta armato (`ios_app/QBeats/Models/FollowerSyncDecision.swift:307 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Il prezzo è quello della 9.5: con scalette diverse l'iPad può restare zitto per più canzoni (voce e).
- **Lo stato per la vista** (par. 7.3 f): `ios_app/QBeats/AudioEngine.swift:143 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, scritto solo al cambio del segno (`ios_app/QBeats/AudioEngine.swift:5654 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), con la riga «silenzio del conto:… da:…» (`ios_app/QBeats/AudioEngine.swift:5650 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Nessuna vista lo legge: lo schermo è di CD (BUGS v97, `TD-schermo-del-player-dal-pezzo-3c-2`).
- **P29, P30, P33, P39, P40 col loro stato** (referto A435, par. 7.10, «Per BOX5»; le scelte nella parte «IL PASSO 2A, PEZZO 3A (A425-A427)»): **P29**, la (b), costruita in A435 e collaudata il 17/11 (C15, C17, C23 b); **P30**, D15, eseguito in A435 (la voce f); **P33**, col seme non certo nessun conto e nessun silenzio: provato al banco, il seme non certo non alza il segno; **P39**, il segno non si toglie leggendo il conto, ma solo con un avvio nuovo che combacia o coi reset; **P40**, la (i): la riga del «non certo» col salto e il quanto, provata al collaudo in C23 b (salto 1860.4624; l'esito, C23 b).
- **A.1, il seme fuori battuta con la scaletta a un altro tempo, è un limite** (decisione del referee: CONGEDO_REFEREE_2026-11-16_MANDATO-3C-2-CONSEGNATO, par. 1, punto 4 [R]; referto A435, par. 7.7, la tabella; al banco `ios_app/QBeatsTests/FollowerBandCountTests.swift:620 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`): il seme cammina sulla mappa dell'iPad i secondi fra il richiamo del Play e l'ingresso; dopo N battute della band lo scarto è N × misura × (1 − tempo della mappa / tempo della band) battiti, e oltre un quarto di battuta (1 battito in 4/4, mezzo in 2/4) non nasce nessun conto, quindi nessun silenzio (P33). Dalla tabella: in 4/4 a 121,5 contro 124,5 il conto nasce fino a 10 battute dal Play e non a 11; a 120,5 contro 124,5 fino a 7 e non a 8; a 131,5 contro 141,5 fino a 3 e non a 4; in 2/4 a 120,5 contro 124,5 fino a 7 e non a 8.

### b) La cura (L): «fine-canzone-consegnata» fra i modi in cui il conto finisce

- **La regola** (decisione del referee: MANDATO_PEZZO_3C2_SEGUITO-1_A435, par. 1 [R]; referto A435, par. 6.2 e 6.3): il conto del Follower si chiude alla consegna della chiusura di fine canzone, nei due punti che la consegnano (il controllo del drenaggio e l'arresto di crisi che lo trova aperto), solo se il motore conta l'ultima sezione della mappa (`ios_app/QBeats/AudioEngine.swift:3136 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, in `ios_app/QBeats/AudioEngine.swift:3132 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); il motivo nel registro è «fine-canzone-consegnata» (`ios_app/QBeats/AudioEngine.swift:3137 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Si aggiunge ai modi in cui il conto finisce scritti sopra `resetFollowerBandCountQ` (`ios_app/QBeats/AudioEngine.swift:3094 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Nessuno stato nuovo; la chiusura non alza il segno della (b) (seguito 2 di A435, par. 3 [R]). Il difetto che cura: BUGS v97, `TD-chiusura-del-runner-due-volte-dopo-il-drenaggio`, chiuso nel codice e al banco.
- **La riga «a meta' canzone»** (`ios_app/QBeats/AudioEngine.swift:3139 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`): fuori dall'ultima sezione, con una mappa, per ogni ruolo; il conto resta. **Il limite** (seguito 1, par. 1 [R]; VERIFICA_REFEREE_A435_PARTE-1_2026-11-16, par. 3, punto 3 [R]): motore e runner possono non essere d'accordo sull'ultima sezione solo dopo un drenaggio a metà canzone (il runner un passo avanti), e lì la finestra resta; su Direttore e Solo, senza un conto che riallinei, la riga «a meta' canzone» può uscire anche alla fine vera (seguito 2, par. 4 [R]). Il difetto: BUGS v97, `TD-precarico-in-ritardo-drena-a-meta-canzone`. Una nota accettata (stessa VERIFICA PARTE-1, par. 3, punto 3 [R]; referto A435, par. 6.9, «Cose da sapere», punto 1): la sezione della mappa la scrive solo la consegna del runner, e nessuno la riporta indietro; un avvio dalla vista di debug dopo una canzone di scaletta trova la sezione dell'ultima mappa, e alla fine di una sezione suonata dal debug può uscire una riga «a meta' canzone» che non è di una canzone di scaletta. Solo `#if DEBUG`, nessun effetto sul suono.

### c) Il tap tempo del Direttore

- **La regola** (LIBRO, riga `2026-09-23` «IN MODALITÀ DIRETTORE, A CANZONE IN CORSO, SOLO STOP: NIENTE SALTI NÉ LOOP.», la marcatura dell'08/11): a canzone in corso il pedale tap tempo del Direttore non fa niente; a click fermo funziona come prima. Costruita in A435 con un tipo puro (`ios_app/QBeats/Models/TapTempoPedalDecision.swift:38 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, il ramo del Direttore a `ios_app/QBeats/Models/TapTempoPedalDecision.swift:45 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`).
- **La lettura di «canzone in corso»** è sincrona sulla coda, solo per `.tapTempo` e solo col Direttore (`ios_app/QBeats/AudioEngine.swift:8712 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, `ios_app/QBeats/AudioEngine.swift:8713 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; seguito 1 di A435, par. 2 [R]); col tap ignorato la riga «tap tempo ignorato - canzone in corso ruolo:…» (`ios_app/QBeats/AudioEngine.swift:8772 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`). Il Follower esce prima, alla guardia di A360, come prima.
- **La spia** non lampeggia col tap ignorato: la regola del punto 98, dalla spia del pedale (`ios_app/QBeats/Models/MIDILampDecision.swift:44 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; `ios_app/QBeats/Models/MIDILampDecision.swift:58 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); il disegno a CD: BUGS v97, `TD-schermo-del-player-dal-pezzo-3c-2`, voce 4.
- **Col Direttore muto** (VERIFICA_REFEREE_A435_PARTE-1, par. 3, punto 1 [R]): in canzone il tap tace anche col Direttore muto, perché «canzone in corso» resta alta nel silenzio; sul velo dopo T6 la sessione è ferma, il click è fermo e il tap agisce come a click fermo.
- **Il limite accettato** (stesso par. 3, punto 3 [R]; referto A435, par. 7.10, «Per BUGS»): l'ora del colpo si prende dopo l'attesa della coda; a coda occupata l'intervallo fra due colpi si allunga di quell'attesa. A click fermo la coda di solito è libera.
- **Al collaudo, C16** (l'esito del collaudo del 17/11 (testo del referee nel referto A435, par. 9.1 [R])): col Direttore in canzone il tap è ignorato (13:24:29), anche col Direttore muto in canzone dopo la cassa Bluetooth spenta (13:24:43 e 13:26:16); a click fermo è accettato (66.7, 72.1 e 78.4 al minuto); il Play/Pause del pedale sul velo fa partire la canzone.

### d) La canzone aperta senza avvio e la falsa partenza sull'iPad zittito

- **L'apertura** (seguito 3 di A435, par. 2 [R]; referto A435, par. 8.3 e 8.4): al Play IN SYNC entro mezza battuta col tempo che non combacia la macchina porta l'azione `openSong` (`ios_app/QBeats/Models/FollowerSyncDecision.swift:125 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); il motore la manda alla stanza (`ios_app/QBeats/AudioEngine.swift:2890 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), la stanza al runner (`ios_app/QBeats/UI/QLive/QLiveSession.swift:381 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), e il runner abbassa il cartello della canzone armata, con una riga, e nient'altro (`ios_app/QBeats/SetlistRunner.swift:610 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; la riga a `ios_app/QBeats/SetlistRunner.swift:613 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`): nessun avvio, nessuna scrittura della misura o del tempo. Lo Stop del Direttore trova la canzone aperta e avanza di una; la guardia di `armNextSong` resta com'era (`ios_app/QBeats/SetlistRunner.swift:556 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`).
- **La falsa partenza** (seguito 3, par. 3 [R]; referto A435, par. 8.5; LIBRO, riga `2026-09-24/25` «2D-D7-bis, FALSA PARTENZA.»): allo stesso Play la fase d'avvio si registra (`ios_app/QBeats/AudioEngine.swift:2716 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`, la riga `ios_app/QBeats/AudioEngine.swift:2734 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), così uno Stop entro la prima battuta riarma la stessa canzone. Al collaudo, C15: cinque false partenze riconosciute sulla canzone 2, e nessuna riga «armNextSong - canzone gia' chiusa» in tutto il registro dell'iPad (l'esito, C15).
- **I limiti** (referto A435, par. 8.11, «Limiti, per BOX5»; VERIFICA_REFEREE_A435_SEGUITO-3, par. 3, punto 3 [R]): il margine della falsa partenza è la misura della canzone che l'iPad ha davanti (`ios_app/QBeats/AudioEngine.swift:2760 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`), che dopo un Play rifiutato può non essere quella della band; dopo l'apertura il Follower che va FUORI (il Direttore perso a motore fermo) resta sulla canzone aperta fino al RIENTRA; lo Stop del musicista in IN SYNC, che oggi nessuna porta manda, dopo un'apertura avanzerebbe di una canzone.
- **La lettura del par. 8.2** (seguito 3, par. 6 a [R]; referto A435, par. 8.2): nessun avvio del Direttore non muto a canzone in corso che passi dalla preparazione senza una mappa nuova è raggiungibile dallo schermo; regge finché ruolo e levetta di Link si cambiano solo uscendo dalla stanza. Se un giorno si cambiano dentro, va rifatta.

### e) I limiti della 9.5 con la (b)

- **Il salto di una canzone del Direttore** lascia l'iPad zitto: resta al passo con la scaletta, quindi indietro di una; si esce con END SHOW e START SHOW scegliendo la canzone (VERIFICA_REFEREE_A435_PEZZO-INTERO_2026-11-16, par. 3.5 [R]; il prezzo scritto nella 9.5, LIBRO, riga `2026-09-18` «DECISIONE 9.5 — …»).
- **Con scalette diverse** l'iPad può restare zitto per più canzoni: ogni Play che non combacia lascia il segno (referto A435, par. 7.10, «Cose da sapere», punto 3).
- **Due canzoni con lo stesso tempo all'inizio combaciano:** il confronto guarda solo la prima sezione (punto 4); se la band suona un'altra canzone allo stesso tempo, l'iPad riparte. Al collaudo del 17/11, con le scalette diverse nel «Chorus» della canzone 1, la W2 del Follower ha cambiato il tempo della band: BUGS v97, `TD-follower-sulla-canzone-sbagliata-sposta-il-tempo-della-band`, marcatura del 17/11.
- **Il tap tempo fra due canzoni col segno alto** e **il RIENTRA scelto a mano con un tempo diverso**: casi della 9.5, che confronta il tempo con la canzone che l'iPad ha davanti (VERIFICA_REFEREE_A435_PEZZO-INTERO, par. 3.5 e 4 [R]).
- **Il tempo della prima sezione consegnato in modo asincrono** [Ipotesi] (referto A435, par. 7.10, «Cose da sapere», punto 6): la consegna del runner passa dalla coda del motore e il valore non si azzera; un Play subito dopo lo Stop, prima della consegna della canzone armata, confronterebbe col tempo della canzone di prima. Al collaudo il `tempoSessione:` dei Play dopo un «non certo» era quello della canzone appena partita sul Direttore (voce h).
- **Un cambio di ruolo o Link spento a canzone in corso col segno alto** (punto 7): il Follower zittito ha il volume a 0 e passa dall'arresto locale «col volume a 0» che c'era già da A421; nessun arresto nuovo.
- **Lo show chiuso col motore in moto oggi non avviene** (VERIFICA_REFEREE_A435_PEZZO-INTERO, par. 3.4, punto 4 [R]): le chiamate che chiudono lo show (`ios_app/QBeats/UI/AppRootView.swift:82 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; `ios_app/QBeats/UI/QLive/QLiveSession.swift:639 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`) fermano prima il motore; a show chiuso non c'è una canzone dopo.

### f) D15: l'editor delle ripetizioni

- **Le regole** (decisione di Mauro: LIBRO, riga `2026-08-23` di D15, marcata il 17/11; la strada (a) del referee: MANDATO_PEZZO_3C2_SEGUITO-1_A435, par. 3 [R]; referto A435, par. 7.3 g): l'interruttore «Loop ∞» non c'è più; la riga «Repeat» si vede sempre, con lo `Stepper` a chiusure (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:157 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); una sezione a -1 mostra «∞», lo stesso segno della lista delle sezioni (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:161 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); il primo tocco su + o su − scrive 1 (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:250 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); da 1 a 64 come prima (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:252 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); sopra 64 il + lascia il valore e il − scende di uno (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:251 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; decisione del referee: VERIFICA_REFEREE_A435_PEZZO-INTERO_2026-11-16, par. 3.4, punto 3 [R]). Nessuna parola nuova; nessun dato cambia senza un gesto.
- **Il comando:** `init(label:onIncrement:onDecrement:onEditingChanged:)` di `Stepper` (Apple, SwiftUI, https://developer.apple.com/documentation/swiftui/stepper/init(label:onincrement:ondecrement:oneditingchanged:); in sintesi nel referto A435, par. 7.3 g [R]): esegue la chiusura data al tocco del più e quella data al tocco del meno. La pagina non dice che cosa succede passando `nil` a una delle due: i tasti ai limiti non si spengono (BUGS v97, `TD-editor-delle-ripetizioni-dopo-d15`). La regola del passo sta nella vista e non ha un banco: il banco compila solo `Models/` (referto A435, par. 7.5, scelta 9).
- **Resta fuori dall'editor** il valore -1 nei dati: BUGS v97, `TD-loop-senza-posizione`, marcatura del 17/11.

### g) Il rig resta un rig

- **Le semplificazioni** (referto A435, par. 7.10, «Cose da sapere», punto 8, e par. 8.11, «Cose da sapere», punti 2-4): la memoria dell'ultima uscita è sempre «interna»; i ritorni in attesa non si annullano coi reset e col motore nuovo (nel motore sì); la W2 legge il vecchio segno `inSync` del rig e non la macchina nuova; la copia del runner nel rig è scritta a mano dal codice vero (il banco compila solo `Models/`), e se `SetlistRunner` cambia va riallineata a mano: nessun test lo impone; la nota S2 del verificatore B2-R del referee, lo show chiuso nel rig, è rimandata al prossimo pezzo che tocca il rig; le fasi nel rig sono numeri dati dal caso, non un orologio di sessione. I banchi provano il modello del motore, non il motore: la prova del tap è sul telefono, C16 (VERIFICA_REFEREE_A435_PARTE-1, par. 3, punto 3 [R], limite noto).
- **Dalle note del verificatore B2 di CC** (referto A435, par. 8.11): la corsa fra lo Stop della fine propria dell'iPad e l'evento `ownSongEnded` è stata cercata e non trovata, perché le due chiamate del runner sono di fila sul principale; l'ha letta anche il verificatore S3-M del referee (VERIFICA_REFEREE_A435_SEGUITO-3_2026-11-17, par. 2 [R]). La corsa di fine canzone nel rig ha due ordini; il terzo, a motore in moto, si aggiunge al prossimo pezzo che tocca il rig, se serve.
- **L'ordine della consegna sulla coda** [Probabile] (VERIFICA_REFEREE_A435_SEGUITO-3, par. 3, punto 4 [R]): nel rig la consegna di misura e tempo è immediata, nel codice passa dalla coda del motore (`ios_app/QBeats/AudioEngine.swift:3074 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); l'ordine regge sul fatto che la coda serve i lavori in arrivo. Al collaudo il `tempoCanzone:` della canzone 3 era 101.5000 (l'esito, C15).

### h) Il collaudo del 17/11: i fatti per chi scrive i copioni

- **La scaletta di prova** COLLAUDO 3C-2 D (iPhone, Direttore) e F (iPad, Follower), sotto `#if DEBUG` (`ios_app/QBeats/DebugView.swift:617 @ d9f37e3db9cbd13bb883de87210ac5b520d06341` e `ios_app/QBeats/DebugView.swift:622 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`; la funzione a `ios_app/QBeats/DebugView.swift:1076 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); la tabella delle sette canzoni con tempi, metri e durate: CONGEDO_REFEREE_2026-11-17_A435-PRONTO-PER-IL-COLLAUDO, par. 2 [R]. Con una scaletta di prova caricata non si preme «SAVE» nell'editor: BUGS v97, `TD-injecttestdata-sovrascrive-dati-reali`, marcatura del 17/11.
- **Le righe di registro da guardare:** referto A435, par. 7.9 (la parte 2) e par. 8.10 (il seguito 3), per rimando.
- **Il `tempoSessione:` dei Play dopo un «non certo»** era quello della canzone appena partita sul Direttore (l'esito, C15: 141.5001 contro 131.5000 della canzone dell'iPad): risponde alla domanda del referto A435, par. 8.11, «Dal par. 6 b» (l'header di Link non dice se un peer può ricevere l'avvio prima del tempo nuovo).
- **C23 b** (l'esito): il Soundbrenner con Link acceso fuori rete, la sua stanza nata prima di quella della band, entra durante la canzone 3 (12:59:55): salto 1860.4624, «non certo», silenzio fino alla fine; il Direttore rimette 101.5 in 0,18 s; allo Stop l'iPad arma la 4.
- **Per C23 a** la sincronizzazione di avvio e stop del Soundbrenner va spenta, e controllata due volte: accesa per errore, alle 12:24:16 ha fermato l'iPad (l'esito, «Da sapere», punto 2; CONGEDO_REFEREE_2026-11-17_A435-COLLAUDATO-E-SU-MASTER, par. 4, punto 3 [R]).
- **Quello che il collaudo non ha provato:** delle prove del mandato di costruzione (par. 7) e dei seguiti, fuori dalle «Passate» dell'esito restano il caso «∞» di D15 (nessuna sezione della scaletta di prova lo ha) e B9, che a mano non si provoca (la prova è il rig; la riga della cura c'è alla fine della canzone 4: BUGS v97, `TD-chiusura-del-runner-due-volte-dopo-il-drenaggio`). Delle righe da guardare (referto A435, par. 6.8, 7.9 e 8.10) l'esito non nomina: il tap del pedale nel Solo e sul Follower; la riga «a meta' canzone»; le uscite dopo una canzone aperta senza avvio (il Direttore perso a motore fermo, END SHOW, il cambio di ruolo, un RIENTRA), provate solo al banco; i limiti della 9.5 della voce e.

### i) Le misure del collaudo sui limiti già scritti

- **B10, lo scarto a ogni cambio di tempo:** al collaudo del 17/11 si somma col segno (BUGS v97, `TD-scarto-del-conto-che-si-somma-ai-cambi-di-tempo`, marcatura del 17/11).
- **La deriva in C24:** BUGS v97, `TD-scivolamento-del-conto-nella-canzone-lunga`.

---

## LE REGOLE DI LAVORO DEL REFEREE NATE DAL 15/11 AL 17/11 (A434-A435)

> Regole di metodo del referee, una per voce, verbatim dalla fonte (il testo dopo «Regola:» o, dove la parola manca, la frase della regola), con la fonte. Fuori: le note sugli strumenti del PC e le misure (restano nei congedi). Forma del capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)». Mandato A436, §4.3.

- «l'impronta di un documento del referee si misura su E: al momento di scrivere il mandato, anche se l'apertura ne da' una.» — CONGEDO_REFEREE_2026-11-15_GIRO-CANONICI-V6-MANDATO-CONSEGNATO, par. 2, punto 1 [R]
- «prima di riprendere un mandato fermato, si leggono i suoi resti (`RESTI_*`), non solo il promemoria che lo racconta.» — CONGEDO_REFEREE_2026-11-15_GIRO-CANONICI-V6-MANDATO-CONSEGNATO, par. 2, punto 2 [R]
- «prima di scrivere in una cartella d'archivio, leggere i file di regole che ci stanno.» — CONGEDO_REFEREE_2026-11-16_A434-SU-MASTER, par. 1, punto 1 [R]
- «prima di promettere a Mauro un trasferimento, misurare il canale su un file.» — CONGEDO_REFEREE_2026-11-16_ARCHIVIO-PROGETTO-E-FONTI-3C-2, par. 3, punto 1 [R]
- «ogni file del referee nasce in due posti dallo stesso file locale: `Write` in `/mnt/user-data/outputs/`, poi `device_commit_files` (con `stagedPath`) in HANDOFF e `project_write` (con `local_path`) nel Progetto. Cosi' il prossimo archivio e' solo cancellazione.» — CONGEDO_REFEREE_2026-11-16_ARCHIVIO-PROGETTO-E-FONTI-3C-2, par. 3, punto 2 [R]
- «prima di un passo col pedale, il copione dice quale tasto e come controllare l'assegnazione.» — CONGEDO_REFEREE_2026-11-17_A435-COLLAUDATO-E-SU-MASTER, par. 4, punto 1 [R]
- «Sui pezzi corti dire cosa si prova prima delle azioni.» — CONGEDO_REFEREE_2026-11-17_A435-COLLAUDATO-E-SU-MASTER, par. 4, punto 2 [R]
- «Al punto 3 Mauro aveva scritto «sì» (voce fino a 400), il registro diceva altro: fa fede il registro.» — CONGEDO_REFEREE_2026-11-17_A435-COLLAUDATO-E-SU-MASTER, par. 4, punto 3 [R]: il fatto che la fa nascere e la regola, «fa fede il registro»

---

## IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE, IL SOLO IN CANZONE SOTTO IL GUARDIANO, C.1 E IL SEGNO DELLA TOLTA, LE LETTURE DI DELTA: LE REGOLE, LE DECISIONI DEL REFEREE, GLI INVARIANTI E I LIMITI (A437)

> Il pezzo 3b di A437, su master con `3cb6ba039275180ce54c460487044c2d6a756bda` (squash della punta collaudata, l'albero uguale al byte), collaudato il 19/11/2026 sulle IPA #847 e #849 (iOS Signed Build #847 e #849) e il 20/11/2026 col WAV sull'IPA #853 (iOS Signed Build #853, run 44591232550). Fonti: il referto A437 (`HANDOFF/MISURE_CC_2026-11-18_A437-USCITA-AUDIO-PASSO-2A-PEZZO-3B.md`, 384104 B, sha256 `dd2ad781e6cc81fc065fa4bd4d02df8768d77d3b85bcd1b3edcb3303d4202c96`), par. 0-71; il mandato di costruzione di 3b e i seguiti 1-6 di A437 [R]; le verifiche del referee (VERIFICA_REFEREE_A437_PARTE-1_2026-11-18, VERIFICA_REFEREE_A437_PARTE-2_2026-11-18, VERIFICA_REFEREE_A437_SEGUITO-3_2026-11-19, VERIFICA_REFEREE_A437_SEGUITO-4_2026-11-19, VERIFICA_REFEREE_A437_SEGUITO-5-CODICE_2026-11-19 [R]); i congedi del referee dal 18/11 al 20/11 [R]; gli esiti dei collaudi (COLLAUDO_A437_3B_ESITI_2026-11-19 e COLLAUDO_A437_C6-WAV_ESITI_2026-11-20 [R]; l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R])). Una sede per voce: lo stato delle scelte P nella parte «IL PASSO 2A, PEZZO 3A (A425-A427)» (le marcature del 20/11/2026); i difetti in BUGS v98; le parole di Mauro nel LIBRO v98. mandato A438, §4.1.

### a) La parte 1: la ripresa del Solo sulla posizione della canzone

- **La regola, `SoloResumeDecision`** (`ios_app/QBeats/Models/SoloResumeDecision.swift:331 @ 3cb6ba039275180ce54c460487044c2d6a756bda`): l'àncora, il conto, il ritorno e il fuoco della ripresa del Solo in canzone (referto A437, par. 15, «Per il giro dei canonici», BOX5; le scelte del par. 9).
- **Gli invarianti del seguito 1:** «nessuna pausa senza una strada in volo» (setCategory fallito, hardware occupato, catena finita ⇒ E2) e «ogni chiusura della ripresa col segno alto alza il contatore della catena» (`currentResumeToken`; `ios_app/QBeats/AudioEngine.swift:6157 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) (referto A437, par. 15; CONGEDO_REFEREE_2026-11-18_A437-PARTE-1-CONSEGNATA, par. 4 [R]).
- **Il pre-controllo in un punto solo,** all'ingresso di `activateSessionAndStart` (`ios_app/QBeats/AudioEngine.swift:10314 @ 3cb6ba039275180ce54c460487044c2d6a756bda`), prima di `setCategory` (decisione del referee, congedo PARTE-1-CONSEGNATA, par. 4 [R]).
- **La ripresa non comincia con una causa che ferma il Solo già ricordata** (`ios_app/QBeats/Models/SoloResumeDecision.swift:368 @ 3cb6ba039275180ce54c460487044c2d6a756bda`); **il «non prima di» dopo un ritardo:** il conto rifatto dopo un fuoco in ritardo chiede un bersaglio dopo quello mancato (referto A437, par. 9, scelte 1 e 2). Le tre scelte del par. 9 sono confermate, e le due chiamate `link_engine_…` di `start()` (il quantum e la latenza) restano: scrivono un atomico nel ponte, non la sessione (VERIFICA_REFEREE_A437_PARTE-1, par. 3 e par. 2 [R]).
- **Le decisioni del seguito 1** (congedo PARTE-1-CONSEGNATA, par. 4 [R]): avvio fallito con la ripresa in attesa ⇒ E2 (anche alle due uscite di prima, per difesa); i trattini a schermo nella pausa restano come oggi, con una voce per CD (BUGS v98, `TD-schermo-del-player-dal-pezzo-3b`); col drenaggio aperto l'àncora viva si chiude; P22 = (b), il segno a parte `soloResumePending`; Δ = (a) di P24.
- **Il limite del rig, la finestra di un giro del principale fra E2 e `stopForSoloCrisis`** (`ios_app/QBeats/AudioEngine.swift:5516 @ 3cb6ba039275180ce54c460487044c2d6a756bda`): nel rig lo Stop di E2 arriva subito, nel motore fra E2 e lo Stop sul principale un Play può passare; è la finestra che hanno già tutte le strade che chiamano `stopForSoloCrisis` (VERIFICA_REFEREE_A437_PARTE-1, par. 4 [R]; referto A437, par. 11.3, b). Le differenze fra rig e motore (a)-(f) del par. 11.3 restano dichiarate; (g) e (h) sono entrate col banco della parte 2 (referto A437, par. 23.3).
- **Il banco:** le voci del referto A437, par. 11 (i conti, i test di prima che cambiano col motivo, il rig, le rotture del modello Python).

### b) La parte 2: il Solo in canzone sotto il guardiano, C.1, il ruolo effettivo

- **Il Solo in canzone sotto il guardiano** (P6 e P25): `RenderGapDecision.guardsAgainstHoles(playerRole:showOpen:songInProgress:)` (`ios_app/QBeats/Models/RenderGapDecision.swift:184 @ 3cb6ba039275180ce54c460487044c2d6a756bda`); nel Solo in canzone ogni buco sopra la soglia della riga è una crisi con la ripresa sulla canzone; fuori da una canzone tutto come prima. Il guardiano si arma a ogni chiamata per il Solo in canzone: è il costo dichiarato dal disegno, lo stesso che Direttore e Follower pagano da A421, su audioQueue, fuori dal render e dal tap (VERIFICA_REFEREE_A437_PARTE-2, par. 3, punto 3 [R]). P32 alla crisi da misuratore: costruita (referto A437, par. 27).
- **C.1** col segno (`_removalDuringInterruptionQ`), il motivo «direttore-tolta-nella-chiamata» (`ios_app/QBeats/Models/RecoveryDecision.swift:83 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) e lo stato fermo (`noteNoRestartQ`, `ios_app/QBeats/AudioEngine.swift:7925-7943 @ 3cb6ba039275180ce54c460487044c2d6a756bda`): nello stato fermo dopo il «niente» il player va a «fermo» e lo Stop del pedale dà «fermo». **La ripresa pendente col motivo nuovo** va giù al «niente», solo i due valori `pendingResume` e `pendingResumeBeat` (non `clearPendingResumeQ`, che abbassa anche `isAudioInterrupted`), anche con l'hardware occupato (referto A437, par. 27, «Per il giro dei canonici», BOX5; VERIFICA_REFEREE_A437_PARTE-2, par. 2, punto 1 [R]). Con l'hardware occupato `isAudioInterrupted` resta alto e «fermo per una crisi» è già vero per la causa «interruzione» ricordata: non aggiunge niente (referto A437, par. 27, voce 3; VERIFICA PARTE-2, par. 3, punto 5 [R]).
- **«Canzone in corso» giù al cambio del ruolo effettivo**, anche con la levetta accesa, con la regola pura `PlayerRoleDecision.effectiveRoleChanges` (`ios_app/QBeats/Models/PlayerRoleDecision.swift:56 @ 3cb6ba039275180ce54c460487044c2d6a756bda`): la chiusura della ripresa del Solo e l'annullo dei ritorni in `handleRoleOrLinkChangeQ` (`ios_app/QBeats/AudioEngine.swift:6010 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) restano per ogni chiamata, solo «canzone in corso» sta sotto il ruolo effettivo (`ios_app/QBeats/AudioEngine.swift:6048 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) (VERIFICA_REFEREE_A437_PARTE-1, par. 3 [R]; VERIFICA PARTE-2, par. 2, punto 2 [R]).
- **Lo stato del §2.11 del mandato di 3b** (referto A437, par. 23.4): C.8, B.1, §B.5, §B.8 e la crisi del Direttore a metà canzone hanno un test; §B.3 è il nome del test di M1 (par. 23.2); §B.4 è la scelta 8 del par. 21 (il segno nella scorta messo a mano, più un contatore nel rig); §B.7 è sul Follower, ed è chiusa così (VERIFICA PARTE-2, par. 3, punto 2 [R]). Le differenze fra rig e motore che restano: referto A437, par. 23.3.
- **Le letture e i limiti della VERIFICA PARTE-2, par. 3, punti 5, 6 e 7 [R]:** la voce 3 del referto A437, par. 27 (qui sopra); le voci 2, 4, 11, 15 e 16, letture che tornano (fra queste la 4, col rimando a `TD-segno-della-tolta-abbassato-prima-di-engine-start`, BUGS v98); le voci 5 (g), 6 (§B.4), 8 (la metà delle W2 della crisi del Direttore a metà canzone, non costruita) e 12 (il modello Python senza il rientro del Direttore), che restano come dichiarate.
- **Nel rig** la fine dell'interruzione senza `shouldResume` e la rete a 1 s, con la regola pura che il motore usa (`raisesPendingOnEndedWithoutResume`, `ios_app/QBeats/AudioEngine.swift:12334 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) (referto A437, par. 23.3). La finestra della voce 1 del par. 27 (la ripresa pendente dopo un cambio di ruolo nella chiamata) è chiusa dal seguito 3 (referto A437, par. 39, voce 2).
- **La forma della riga del pedale** (VERIFICA PARTE-2, par. 3, punto 9 [R]) l'ha mostrata il collaudo C20: «[PEDALE] azione:playPause ruolo:solo silenzio:0 inMoto:1 partenza:0 schermo:solo-K -> preme:stop esito:stop()», scritta dopo l'azione (CONGEDO_REFEREE_2026-11-19_COLLAUDO-3B-PARTE-2-A-META, par. 2 [R]).

### c) Il seguito 3: il segno della tolta dentro la chiamata

- **La regola** (referto A437, par. 39, voce 1; CONGEDO_REFEREE_2026-11-19_SEGUITO-3-INVIATO-COLLAUDO-3B-DA-FARE, par. 4, il terzo punto [R]): il segno lo abbassano solo `prepareNormalStartQ` (`ios_app/QBeats/AudioEngine.swift:5411 @ 3cb6ba039275180ce54c460487044c2d6a756bda`; il Play, o la ripartenza «come oggi» di un altro ruolo) e il fuoco del rientro (`ios_app/QBeats/AudioEngine.swift:5103 @ 3cb6ba039275180ce54c460487044c2d6a756bda`); il cambio di ruolo e Link spento non lo abbassano più. Lo legge solo la regola delle ripartenze, e solo per il Direttore non muto in canzone. Col segno alto il click non è mai ripartito dopo la tolta (verificato dal referee e dal verificatore indipendente, congedo SEGUITO-3-INVIATO, par. 4 [R]).
- **La differenza nel registro** (referto A437, par. 39, voce 8): la riga «tolta dentro l'interruzione dimenticata» non esce più al cambio di ruolo né alla levetta spenta; esce al primo avvio che passa da `prepareNormalStartQ`, col motivo «play», anche se quell'avvio è di un Follower.
- **Il limite:** `prepareNormalStartQ` gira prima di `engine.start()` (referto A437, par. 27, voce 4, e par. 68, voce 7): BUGS v98, `TD-segno-della-tolta-abbassato-prima-di-engine-start`.

### d) Il seguito 5: le letture di Delta e l'àncora del Solo

- **La regola, dal referto A437, par. 68, «Per il giro dei canonici di 3b», BOX5, alla lettera:**
  - Δ = (l'ora di `lastRenderTime` − mezzo ciclo d'I/O + la latenza) − la convenzione del primo buffer non ancora dato per consumato; l'errore sta in ± mezzo ciclo, dato il fatto F1 [Probabile a regime];
  - una lettura vale solo se: il buffer di confronto è prodotto da un richiamo (indice nella catena da tre in su: «avvio»); è nella memoria della catena («catena»); il ciclo d'I/O non è più lungo del buffer del lettore, in campioni interi («ciclo»); l'ora è valida («render»), non prima di adesso («indietro») e non oltre tre cicli dopo («avanti»); Δ sta fra −1 ciclo e (buffer in coda + 2) buffer («limiti»). Un motivo solo per lettura, in quest'ordine: avvio, catena, ciclo, render, indietro, avanti, limiti;
  - all'àncora la mediana delle ultime otto valide se sono almeno tre, se no la riserva (com'era); **e Δ si somma solo a un battito di regime** (il suo buffer prodotto da un richiamo della catena corrente dopo l'ultimo azzeramento): se no Δ = 0 e `lettura:avvio`;
  - le letture si azzerano a ogni catena nuova e, a catena viva, quando una notizia di percorso cambia davvero la latenza o il ciclo;
  - le righe: `letture di delta` alla presa dell'àncora, `letture di delta azzerate` all'azzeramento a catena viva, `reset_ms` e `play_ms` nella riga `[START] tempi`;
  - le grandezze decise dal referee: il mezzo ciclo, il tetto di tre cicli, il confronto in campioni con la metà verso l'alto, i tre buffer della partenza.
- **Le decisioni del referee che la fanno** (CONGEDO_REFEREE_2026-11-19_SEGUITO-5-SCRITTO-E-VERIFICATO, par. 2 [R]): Δ = (L − IO/2 + latenza) − conv(wanted), errore ψ − IO/2, IO = il ciclo d'I/O (`bufferDurationTicks`), B = il buffer del lettore (512 campioni), tenuti distinti; il motivo «avvio» (niente letture dai tre buffer della partenza della catena, che hanno un'altra convenzione); l'àncora somma Δ solo a un battito di regime; il motivo «ciclo» con IO > B sempre, in campioni interi, arrotondato con la metà verso l'alto; l'azzeramento solo se latenza o ciclo cambiano davvero a motore acceso; il rig a due modi; tre commit. Nel codice: la regola pura (`ios_app/QBeats/Models/SoloResumeDecision.swift:439 @ 3cb6ba039275180ce54c460487044c2d6a756bda`, `ios_app/QBeats/Models/SoloResumeDecision.swift:455 @ 3cb6ba039275180ce54c460487044c2d6a756bda`), la lettura (`ios_app/QBeats/AudioEngine.swift:6363 @ 3cb6ba039275180ce54c460487044c2d6a756bda`), l'azzeramento a ogni catena (`ios_app/QBeats/AudioEngine.swift:6299 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) e a catena viva (`ios_app/QBeats/AudioEngine.swift:6318 @ 3cb6ba039275180ce54c460487044c2d6a756bda`), `reset_ms` e `play_ms` nella riga «[START] tempi» (`ios_app/QBeats/AudioEngine.swift:7889 @ 3cb6ba039275180ce54c460487044c2d6a756bda`).
- **I due fatti del referto A437**, scritti così, qualificati (BOX5 usa già F1 e F2 per altre voci): il **fatto F1 del referto A437**, L = l'inizio del buffer `wanted` + ψ, con ψ in (0, IO] [Probabile a regime; M sulla catena ancorata], e il **fatto F2 del referto A437**, L − adesso = a, circa 22 ms [M] (referto A437, par. 45 e 46 per i fatti e i loro segni; i due nomi al par. 49.7). La fonte Apple dell'ora del rendering: la pagina di `AURenderBlock`, parametro `timestamp`, https://developer.apple.com/documentation/audiotoolbox/aurenderblock (referto A437, par. 45; CONGEDO_REFEREE_2026-11-19_SEGUITO-4-VERIFICATO-DA-SCRIVERE-IL-CODICE, par. 2 [R]); che `lastRenderTime` porti la stessa ora è [Probabile].
- **Il rig a due modi e i suoi limiti:** referto A437, par. 65.4 e par. 68, voce 10.
- **Le correzioni del referee** (referto A437, par. 71): 256 e 320 campioni non sono casi del motivo «ciclo» (sono sotto 512): con a di circa 22 ms cadono su «avanti»; il motivo «ciclo» riguarda 1024, 4096 e i circa 557 campioni di 11.60 ms (correzione 1); «La cura quindi non peggiora mai il comportamento di prima» è [D] (correzione 2).
- **La scelta della strada A, col mezzo ciclo, e il perché** (VERIFICA_REFEREE_A437_SEGUITO-4_2026-11-19, par. 3, punti 1 e 2 [R]): è la stima con l'errore più piccolo possibile (±IO/2, ±5,3 ms a 48 kHz), perché la fase del rendering dentro il ciclo non si conosce; A′ no (raddoppia l'errore da un lato solo); B e C no (toccano il Play fresco del Solo); la regola del LIBRO «mai un click in ritardo» riguarda il fuoco che arriva tardi al bersaglio, non l'incertezza sotto il ciclo dell'hardware. Le due grandezze (mezzo ciclo, tetto di tre cicli) confermate, con una condizione: la regola deve tenere distinti IO e B, e va provata anche con I/O di 256 e di 1024 campioni, nel rig e nel modello (VERIFICA_REFEREE_A437_SEGUITO-4_2026-11-19, par. 3, punto 2 [R]). Che cosa è stato fatto: al banco del seguito 5 i quattro casi con IO = 256 (VERIFICA_REFEREE_A437_SEGUITO-5-CODICE_2026-11-19, par. 2 [R]); dal referto A437, par. 65.3 e 65.5: nel banco puro `testDeltaWithTheNumbersOfThePhoneIsTwoBuffersPlusTheAdvanceMinusOneCycleAndAHalf` (col ciclo di 256 campioni i quattro casi, col ciclo di 1024 «ciclo») e `testTheGateBeforeTheReadDiscardsTheStartupBuffersThenTheChainThenTheCycle` («ciclo» con 1024 campioni); nel rig `testWithACycleOf256FramesTheRuleAppliesAndItsErrorFollowsThePhase` e `testWithACycleOf1024FramesTheReadingsAreDiscardedAndTheReserveHolds`; il modello Python rifà le prove pure e del rig coi nomi delle prove Swift (7 pure, 9 del rig). Non ci sono: una prova che la regola regga col ciclo più lungo del buffer (con 1024 campioni le letture si scartano per «ciclo»: referto A437, par. 68, voce 3) e una prova della regola delle letture di Delta con 320 campioni.
- **I limiti che restano** (referto A437, par. 68): voce 3, lo scarto con IO > B; voce 8, il bordo di 512,5 campioni (nessun effetto pratico); voce 14, «limiti» senza la Δ in due bordi di traboccamento (sul telefono non si dà); voce 15, i due parametri opzionali di `logStartTimingQ` (un chiamante futuro senza `reset()` passa `nil`, non zero); voce 2, la copia del ciclo che può restare indietro: BUGS v98, `TD-mezzo-ciclo-delle-letture-di-delta-da-rimisurare`. Accettate o prese d'atto (VERIFICA_REFEREE_A437_SEGUITO-5-CODICE, par. 3 [R]): voce 5 (la strada del par. 3 g del seguito 5 che attraversa le righe della ripresa pendente senza eseguirle), voce 6 (l'azzeramento per ogni ruolo, la riga solo col Solo in moto), voce 9 (`soloInSong` e `soloInSongUnderGuardian` non cambiate), voce 11 (una sequenza del modello Python di prima).
- **I limiti con un ticket** (BUGS v98): `TD-mezzo-ciclo-delle-letture-di-delta-da-rimisurare`, `TD-ancora-del-solo-nel-primo-battito-dopo-un-play`, `TD-banco-della-ripresa-del-solo-dopo-3b`, `TD-letture-di-delta-valide-all-inizio-di-un-buco`.
- **Le fonti Apple con una sola citazione alla lettera:** la deroga è accettata, con URL, byte e sha256 di ogni pagina (VERIFICA_REFEREE_A437_SEGUITO-4, par. 3, punto 7 [R]; l'elenco delle pagine A1-A19 nel referto A437, par. 44).

### e) I fatti del collaudo, per chi scrive i copioni

- **La scaletta di prova «COLLAUDO 3B»:** nella schermata di debug, il tasto «Carica dati test COLLAUDO 3B» (`ios_app/QBeats/DebugView.swift:629 @ 3cb6ba039275180ce54c460487044c2d6a756bda`; `ios_app/QBeats/DebugView.swift:1136 @ 3cb6ba039275180ce54c460487044c2d6a756bda`); le cinque canzoni [R]: «1 «1 Two sections» (Verse 4/4 121,5 · 16 battute + Chorus 4/4 91,5 · 16); 2 «2 Six eight» (6/8 101,5 · 16); 3 «3 Short» (4/4 131,5 · 4); 4 «4 Slow» (4/4 71,5 · 24); 5 «5 Odd meter» (Intro 7/8 161,5 · 8 + Main 4/4 121,5 · 8)» (CONGEDO_REFEREE_2026-11-19_SEGUITO-3-INVIATO-COLLAUDO-3B-DA-FARE, par. 2.1 [R]); «2 Six eight» dura 56,7 s (VERIFICA_REFEREE_A437_PARTE-2, par. 3, punto 8 [R]). I dati stanno solo in memoria.
- **Gli attesi giusti di C6:** `motoreMenoBersaglio_ms` da -20 a -35 ms, non «vicino a 0»: è la convenzione, non il suono (VERIFICA_REFEREE_A437_SEGUITO-4, par. 3, punto 6 [R]); `eta_ms` da 175.6 a 186.5 ms sull'iPhone, non «sotto un buffer» (l'esito del collaudo del 20/11 (testo del referee nel referto A437, par. 71 [R]), correzione 3); conta il WAV. Il metodo del WAV: COLLAUDO_A437_C6-WAV_ESITI_2026-11-20, par. 2 [R] (l'inizio di ogni click alla soglia del 10 % del picco, la retta dei click del microfono come griglia, il battito più vicino; un rumore sul microfono a ogni stacco del cavo, [D: rumore dello stacco; un colpo dall'altoparlante non è escluso]). La griglia e la ripresa vanno sulla stessa uscita: con la griglia sull'altoparlante e la ripresa sul cavo il WAV somma l'errore della regola e la differenza fra le latenze vere e quelle dichiarate da iOS (la lezione di C6 contro C19: COLLAUDO_A437_C6-WAV_ESITI_2026-11-20, par. 3 e par. 6 [R]).
- **Le cuffie si attaccano dopo almeno due battiti dal Play** (VERIFICA_REFEREE_A437_SEGUITO-5-CODICE, par. 3, punto 4 [R]; BUGS v98, `TD-ancora-del-solo-nel-primo-battito-dopo-un-play`).
- **Il Centro di Controllo:** sull'iPhone 13 con iOS 27.0.1 non ha fatto buchi del render sopra la soglia della riga (referto A437, par. 54); sull'iPad con iPadOS 18.7.12 sì (COLLAUDO_A437_3B_ESITI_2026-11-19, C19 [R]; CONGEDO_REFEREE_2026-11-19_COLLAUDO-3B-FINITO, par. 3, punto 4 [R]).
- **Lo squillo a banner non interrompe:** il click si ferma quando si risponde, non quando arriva la chiamata (la preferenza `setPrefersNoInterruptionsFromSystemAlerts`, `ios_app/QBeats/AudioEngine.swift:10490-10509 @ 3cb6ba039275180ce54c460487044c2d6a756bda`; congedo COLLAUDO-FINITO, par. 3, punto 5 [R]).
- **Al banco e non sul telefono:** C22 e, in C25, la strada «ripartenza automatica … -> niente motivo:direttore-tolta-nella-chiamata» (iOS non ha mandato la fine dell'interruzione; la coprono le sequenze 1-4 del seguito 3) (referto A437, par. 54).
- **`tempoMisurato` della prima riga dopo un avvio diverso da `tempoCampioni`** è un effetto della misura [Probabile] (referto A437, par. 53). **Una riga doppia nello stesso millesimo in coda a un'esportazione** si ricontrolla con una riga che porta uno stato (referto A437, par. 52; VERIFICA_REFEREE_A437_SEGUITO-4, par. 3, punto 8 [R]).
- **I registri** stanno in `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A437\` su E:, coi nomi di default dell'app (l'elenco del 19/11 con byte e sha256: referto A437, par. 44; quelli del 20/11: par. 71.1).
- **Le note pratiche per i copioni** (congedo COLLAUDO-FINITO, par. 5, le prime quattro voci [R]): «Mauro non usa Non disturbare mentre lavora: nei passi non chiederlo; se arriva una chiamata, il passo si rifà.» «Si arriva a «4 Slow» solo suonando le canzoni 1-3 (~2 min 20 s): nei Dettagli non si sceglie la canzone (è il punto 5 delle decisioni del 19/11).» ««✕ HOME» chiude la schermata di prova e ferma il click (HomeRootView.swift, `onDismiss: { audioEngine.stop() }`).» (`ios_app/QBeats/UI/HomeRootView.swift:46 @ 3cb6ba039275180ce54c460487044c2d6a756bda`) «L'app è stata riaperta più volte oggi (processi 19245, 19679, 19904, 20214): la scaletta «COLLAUDO 3B» va ricaricata se serve.»
- ⚠️ L'ESITI del 19/11 scrive «C6 c su #847», ma sono su #847 tutti e tre i C6 (CONGEDO_REFEREE_2026-11-19_SEGUITO-4-VERIFICATO-DA-SCRIVERE-IL-CODICE, par. 4 [R]; referto A437, par. 54).

### g) Per CD

- BUGS v98, `TD-schermo-del-player-dal-pezzo-3b` (§1.4).

---

## LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)

> Regole di metodo del referee, una per voce, verbatim dalla fonte (il testo dopo «⇒» o, dove manca, la frase della regola), con la fonte. Fuori: le note sugli strumenti e le misure (restano nei congedi). Forma del capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 15/11 AL 17/11 (A434-A435)». mandato A438, §4.3.

- «La prima stesura va controllata riga per riga contro le fonti **prima** di consegnarla, non solo alla seconda verifica.» — CONGEDO_REFEREE_2026-11-18_A437-PARTE-1-CONSEGNATA, par. 5, l'ultimo punto [R]
- «Prima di scrivere una regola su una funzione esistente, leggerne **il corpo intero** (non solo la riga citata) e chiedersi che cosa fanno le altre righe della stessa funzione.» — CONGEDO_REFEREE_2026-11-18_A437-PARTE-1-VERIFICATA-VIA-PARTE-2, par. 5, il primo punto [R]
- «Per ogni frase «solo X fa Y» cercare tutti i chiamanti; per ogni atteso di una sequenza leggere che cosa fa oggi il rig in quel ruolo, non dedurlo; ogni mandato passa dal verificatore indipendente prima di arrivare a Mauro.» — CONGEDO_REFEREE_2026-11-19_SEGUITO-3-INVIATO-COLLAUDO-3B-DA-FARE, par. 5, il primo punto [R]; vicine, nel capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)»: «nessun «non raggiungibile» senza aver letto ogni uscita del percorso.» e la regola del verificatore che rilegge un mandato di codice prima della consegna (marcata il 20/11/2026) ⚠️ **Marcatura 28/11/2026 (A442):** la terza parte («ogni mandato passa dal verificatore indipendente prima di arrivare a Mauro») è superata dal piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»): nessun mandato passa da un verificatore prima di arrivare a Mauro: lo rilegge il referee sulla lista fissa, senza agenti; in classe A il verificatore lavora sul diff di CC. Le prime due parti restano.
- «Nei passi nuovi scrivere «tocca Play», e verificare alla fonte la schermata prima di scrivere.» — CONGEDO_REFEREE_2026-11-19_COLLAUDO-3B-PARTE-2-A-META, par. 2, l'ultimo punto [R]
- «Prima di scrivere un atteso di un passo: cercare nel codice ogni cosa che può cambiare quel comportamento (qui: le preferenze della sessione, il percorso intero del suono, il dispositivo esterno), non solo la strada nuova.» — CONGEDO_REFEREE_2026-11-19_COLLAUDO-3B-FINITO, par. 4, l'ultima riga [R]
- «**Il verificatore guarda sempre il testo intero.**» — CONGEDO_REFEREE_2026-11-19_SEGUITO-4-VERIFICATO-DA-SCRIVERE-IL-CODICE, par. 5, la (b) [R]; supera la seconda metà della regola del 11/11 sul verificatore che rilegge le ultime correzioni e la regola del ricontrollo breve sulle sole correzioni (capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE NEL PEZZO 3C-1 (A432)», marcate il 20/11/2026) ⚠️ **Marcatura 28/11/2026 (A442):** superata dal piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»): in classe A il verificatore lavora sul diff, e si leggono solo le righe che il lavoro tocca.
- «**Mai salvare nello stesso giro di una modifica; misurare sempre lo sha su E: dopo.**» — CONGEDO_REFEREE_2026-11-19_SEGUITO-4-VERIFICATO-DA-SCRIVERE-IL-CODICE, par. 5, la (d) [R]; si sovrappone in parte alla (c) del congedo del 20/11 qui sotto
- «**Regola di chiusura: si consegna solo dopo un giro completo senza BLOCCA e senza correzioni di sostanza.**» — CONGEDO_REFEREE_2026-11-19_SEGUITO-5-SCRITTO-E-VERIFICATO, par. 5, la (b) [R] ⚠️ **Marcatura 28/11/2026 (A442):** superata dal piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»): un solo giro di agenti per mandato, ripetuto solo su BLOCCA.
- «**Dopo ogni giro di correzioni, il testo intero torna a un verificatore nuovo.**» — CONGEDO_REFEREE_2026-11-19_SEGUITO-5-SCRITTO-E-VERIFICATO, par. 5, la (c) [R]; supera, con la (b) del congedo SEGUITO-4-VERIFICATO qui sopra, le due regole marcate del capitolo di A432 ⚠️ **Marcatura 28/11/2026 (A442):** superata dal piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»): dopo le correzioni nessun verificatore nuovo, salvo dopo un BLOCCA (in classe A la scheda A sul diff corretto, SCHEDE_VERIFICATORI_v3_2026-11-28, «CHI LANCIA COSA»).
- «Prima di attribuire un effetto a un meccanismo, guardare il valore che quel meccanismo ha scritto (qui `delta_ms` prima e dopo).» — CONGEDO_REFEREE_2026-11-20_A437-3B-SU-MASTER, par. 4, la (a) [R]
- «Le ore si leggono, non si prevedono; la copia su E: si fa dopo che il file è scritto, mai nello stesso blocco.» — CONGEDO_REFEREE_2026-11-20_A437-3B-SU-MASTER, par. 4, la (c) [R]
- «Prima di scrivere che una prova cade con una rottura, va controllato **dove** la rottura agisce rispetto alle uscite anticipate della regola.» — VERIFICA_REFEREE_A437_SEGUITO-3_2026-11-19, par. 4, il primo punto [R]
- «La regola per me: prima di una condizione su un'ora di Apple, cerco le misure di quella stessa ora nei referti.» — referto A437 (`HANDOFF/MISURE_CC_2026-11-18_A437-USCITA-AUDIO-PASSO-2A-PEZZO-3B.md`, 384104 B, sha256 `dd2ad781e6cc81fc065fa4bd4d02df8768d77d3b85bcd1b3edcb3303d4202c96`), par. 55, voce 11; estesa al referee: «Vale anche per il referee: la regola sbagliata è entrata nel mandato di 3b scritto dal referee senza il confronto con le misure di A412.» — VERIFICA_REFEREE_A437_SEGUITO-4_2026-11-19, par. 3, punto 9 [R]
- «1. Un difetto trovato dentro un pezzo si chiude in quel pezzo, se tocca gli stessi file. / 2. Se tocca altro, entra in BUGS col nome della fase che lo chiude, già in questo piano. Mai più «al primo lavoro che tocca il file» o «da chiudere prima o poi». / 3. Ogni fase si apre con l'inventario di CC sul codice dei suoi ticket, come ogni mandato (§5 dei mandati): un ticket già curato si chiude lì; uno cambiato si riscrive. / 4. Ogni giro dei canonici aggiorna questo piano: quante voci sono chiuse, quante restano, in quale fase.» — la regola di processo del piano dei ticket a fasi, PIANO_TICKET_A_FASI_2026-11-19, par. 5 [R] (gli a capo resi con « / »); decisa dal referee il 19/11, con la decisione di Mauro del 19/11 sui difetti che non si rimandano (LIBRO v98, riga `2026-11-19` «I DIFETTI TROVATI NON SI RIMANDANO PIÙ SENZA DATA.»)

## LE REGOLE DI LAVORO DEL REFEREE DEL 28/11 (A441): LE ECCEZIONI E I SOTTO-AGENTI

> Regole di metodo del referee, una per voce, verbatim dalla fonte, con la fonte; nella forma del capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)». Completano il piano delle verifiche proporzionate (LIBRO, Sez.2, riga `2026-11-28` «PIANO DELLE VERIFICHE PROPORZIONATE»). Entrate col giro dei canonici dopo A443 (A444, 29/11/2026).

- «**Eccezioni:** più agenti di quelli del piano solo su proposta del referee scritta nella testata del mandato (quanti, perché, che cosa si rischia senza) e con l'OK esplicito di Mauro prima dell'invio.» — CONGEDO_REFEREE_2026-11-28_A441-VERIFICATO-PIANO-VERIFICHE, par. 1, il secondo punto [R]; nata dalla domanda di Mauro del 28/11, 07:46, citata nello stesso punto: «se la stesura del codice prevede l'intervento di Agenti ad esempio 4 verrà bloccato? o mi verrà proposto?»
- «**Sotto-agenti di CC:** ogni mandato porta la riga fissa «nessun sotto-agente oltre al verificatore previsto da questo mandato».» — CONGEDO_REFEREE_2026-11-28_A441-VERIFICATO-PIANO-VERIFICHE, par. 1, il terzo punto [R]. Nei mandati senza verificatore (classi C e D) la riga si scrive «⛔ Nessun sotto-agente.» (per esempio i mandati A443 · COMMIT e A444) [R].

---

## LE LETTURE E I SALVATAGGI DEL CATALOGO (A443) — LE REGOLE, LE DECISIONI DEL REFEREE, LO STRUMENTO DI PROVA E I LIMITI

> La Fase 1 della seconda versione del piano a fasi (25/11), mandato 1, su master con `96b6a7034a8d950806e5b258e96e676332e80c95` (squash di `9b9c5e137f74fdb259bd402defdb0ffe26e658cb`), collaudato sul telefono il 28-29/11/2026 (COLLAUDO_A443_SECONDO-GIRO_ESITI_2026-11-29 [R]). Le regole sono quelle del mandato A443, decise dal referee: MANDATO_FASE-1_LETTURE-E-SALVATAGGI_testo-consegnato_2026-11-28 (documento del referee in HANDOFF, 68051 B, sha256 `dc476c19cfa13cb6524a41b9443910a80e81e694e95c13662adb492adc6ef396`), par. 2 [R]. Le cure del seguito 2 vengono dal referto di CC (MISURE_CC_2026-11-28_A443-SEGUITO-2_AVVISO-ALL-AVVIO-E-CONFERMA [R]). Le righe del codice sono rimisurate a `96b6a7034a8d950806e5b258e96e676332e80c95`. Una sede per voce: i ticket chiusi e quelli nuovi in BUGS v100; le parole di Mauro nel LIBRO v101; l'ordine della Fase 1 nella SCALETTA v29, Sezione P, punto 7. Mandato A444.

### 1. Le regole, le cure del seguito 2 e le decisioni di Mauro del 28/11

- **«2.1 LA LETTURA DI UN FILE: QUATTRO ESITI, NESSUN ERRORE PERSO.»** Ogni lettura di uno dei tre file dà uno degli esiti della regola: assente (vale `[]`), letto, oppure illeggibile con un motivo (vuoto, lettura, decodifica, coordinatore, cartella, mancante); un file è assente solo se l'elenco della cartella dei dati è riuscito e il suo nome non c'è, e un file di 0 byte è illeggibile prima di decodificare (`ios_app/QBeats/Models/CatalogPersistence.swift:340-368 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; l'elenco della cartella a `ios_app/QBeats/Models/CatalogPersistence.swift:298 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.2 CHE COSA ENTRA IN MEMORIA E CHE COSA SI PUO' SCRIVERE.»** songs.json e setlists.json vanno insieme: se uno dei due è illeggibile in memoria non entra niente, canzoni, scalette e basi vuote, e la scrittura è «niente»; con backtracks.json illeggibile la scrittura è «senza-basi»; un file della coppia che manca quando un altro dei tre file c'è è illeggibile, motivo mancante; il nuovo tentativo, solo da «niente», rifà il caricamento intero (`ios_app/QBeats/Models/CatalogPersistence.swift:92-112 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; il tentativo a `ios_app/QBeats/Models/CatalogPersistence.swift:595-605 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; la fine del giro e la memoria a `ios_app/QBeats/Models/CatalogPersistence.swift:621-675 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.3 IL CANCELLO: OGNI SCRITTURA PASSA DA UN POSTO SOLO.»** Ogni metodo che cambia il catalogo passa da un cancello unico che decide, sulla memoria di adesso, una di tre risposte: rifiutato (libreria-non-caricata, basi-non-caricate, canzone-assente, scaletta-assente), salvato o non-salvato (`ios_app/QBeats/Models/CatalogPersistence.swift:686-711 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; i metodi del negozio a `ios_app/QBeats/Store/QBeatsStore.swift:95-193 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.4 ASPETTARE LA FINE DEL CARICAMENTO, UNA VOLTA SOLA.»** Il caricamento gira una volta sola per processo, salvo il nuovo tentativo; il cancello, l'import e l'export ne aspettano la fine prima di decidere (`ios_app/QBeats/Models/CatalogPersistence.swift:565-582 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; il chiamante, senza `catch`, a `ios_app/QBeats/QBeatsApp.swift:19-23 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.5 IL SALVATAGGIO.»** Un salvataggio alla volta, nell'ordine in cui sono chiesti, ognuno con la memoria e la scrittura permessa del momento in cui parte; prima si codificano tutti i file, poi si scrivono, e la scrittura si ferma al file che fallisce; il file temporaneo si toglie solo se la destinazione c'è ancora o se prima non c'era (`ios_app/QBeats/Models/CatalogPersistence.swift:780-815 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; la scrittura a `ios_app/QBeats/Models/CatalogPersistence.swift:467-497 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; il temporaneo a `ios_app/QBeats/Models/CatalogPersistence.swift:405-438 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.6 LA CARTELLA, UNA VOLTA.»** La cartella dei dati si sceglie una volta sola, nel caricamento, e il negozio la tiene; la cartella delle basi viene da lei (`ios_app/QBeats/Models/CatalogPersistence.swift:520-521 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/Models/CatalogPersistence.swift:559-561 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/Models/CatalogPersistence.swift:623 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.7 L'IMPORT E L'EXPORT.»** L'import aspetta il caricamento e, se la scrittura non è «tutto», si rifiuta con I1 prima di toccare qualunque cosa; canzoni, scalette e basi vincitrici entrano in un passo solo del cancello, con un salvataggio solo; l'export si rifiuta con «niente» (E1) e con «senza-basi» si fa senza le analisi delle basi, con la sua riga di registro (`ios_app/QBeats/QBeatsBackupManager.swift:213-217 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/QBeatsBackupManager.swift:278-280 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/QBeatsBackupManager.swift:46-49 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/QBeatsBackupManager.swift:155-157 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; il passo unico a `ios_app/QBeats/Models/CatalogPersistence.swift:715-737 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **«2.8 L'APP LO DICE: GLI AVVISI.»** Gli avvisi L1, L2, R1, R2, S1 e i testi I1, I2 ed E1, provvisori, stanno in un posto solo; gli avvisi stanno in una fila e si mostrano uno alla volta, da un solo presentatore sopra le schermate, mai col foglio dell'import aperto né in Q-Live (`ios_app/QBeats/Models/CatalogAlert.swift:13-36 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; la fila a `ios_app/QBeats/Models/CatalogAlert.swift:122-213 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; il presentatore a `ios_app/QBeats/UI/AppRootView.swift:102-125 @ 96b6a7034a8d950806e5b258e96e676332e80c95`). I testi saranno corti: LIBRO, riga `2026-11-29` «GLI AVVISI CORTI, E LA FASE 1 IN SEI MANDATI».
- **«2.9 LE RIGHE DEL REGISTRO.»** Una riga per evento, con `os_log`: il caricamento, gli errori di lettura, le modifiche rifiutate, i salvataggi falliti e riusciti, l'export senza analisi (`ios_app/QBeats/Store/QBeatsStore.swift:299-321 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/Store/QBeatsStore.swift:218-221 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **Le cure del seguito 2** (decise dal referee: CONGEDO_REFEREE_2026-11-28_A443-VERIFICATO-PROVA-A-META-SEGUITO-2-CONSEGNATO, par. 1, punto 3 [R]; le righe dal referto del seguito 2, par. 2 [R], rimisurate):
  - **il nuovo tentativo solo dopo un passaggio vero dallo sfondo**, prima `.background` e poi `.active`: un `.active` senza un `.background` prima, come il primo dell'avvio, non fa partire niente e non si ricorda (`ios_app/QBeats/Models/CatalogPersistence.swift:587-605 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, la condizione a `ios_app/QBeats/Models/CatalogPersistence.swift:596-597 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; il `.background` a `ios_app/QBeats/QBeatsApp.swift:83 @ 96b6a7034a8d950806e5b258e96e676332e80c95`);
  - **l'avviso già a schermo resta**: un tentativo in corso impedisce solo di mettere a schermo un avviso nuovo (`ios_app/QBeats/Models/CatalogAlert.swift:172-182 @ 96b6a7034a8d950806e5b258e96e676332e80c95`; l'avviso a schermo è uno stato della fila, `ios_app/QBeats/Models/CatalogAlert.swift:136 @ 96b6a7034a8d950806e5b258e96e676332e80c95`);
  - **le conferme e le righe di registro dello strumento di prova**: la parte 2 qui sotto.
- **Le decisioni di Mauro del 28/11** (DECISIONI_MAURO_2026-11-28 [R]):
  - **D2, show illeggibili, libreria tutta vuota:** con setlists.json rotto e songs.json sano la libreria a schermo resta tutta vuota, non le canzoni in sola lettura; la regola 2.2 resta com'è;
  - **D3, backup acceso anche con le analisi delle basi illeggibili:** con «senza-basi» l'export si fa, senza le analisi, e il registro lo dice; l'import resta spento; l'avviso nel foglio del backup arriva con l'ingresso del backup in produzione (BUGS v100, `TD-backup-restore-no-ui`, marcato).

### 2. Lo strumento di prova dei file del catalogo, attrezzo dei mandati 3, 4 e 6 della Fase 1

- **Che cos'è e dove sta:** solo DEBUG (`ios_app/QBeats/Models/CatalogTestBench.swift:1 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, fino a `ios_app/QBeats/Models/CatalogTestBench.swift:298 @ 96b6a7034a8d950806e5b258e96e676332e80c95`), nel Debug, sezione «PROVA A443 · FILE DEL CATALOGO» (`ios_app/QBeats/DebugView.swift:260 @ 96b6a7034a8d950806e5b258e96e676332e80c95`). Mette da parte i file veri, rompe un file alla volta, mostra lo stato dei file e rimette i file veri; le sue scritture passano fuori dal cancello apposta e lavorano solo nella cartella dei dati scelta dal negozio (`ios_app/QBeats/Models/CatalogTestBench.swift:5-13 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **I tasti** (`ios_app/QBeats/DebugView.swift:263-274 @ 96b6a7034a8d950806e5b258e96e676332e80c95`): «Aggiorna stato»; «1 · Metti da parte i file veri», che copia i file in `PROVA_CATALOGO_COPIA`, una sottocartella della cartella dei dati (`ios_app/QBeats/Models/CatalogTestBench.swift:68 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/Models/CatalogTestBench.swift:75-77 @ 96b6a7034a8d950806e5b258e96e676332e80c95`); «2a · songs.json vuoto», «2b · songs.json rotto», «2c · Togli setlists.json», «2d · backtracks.json rotto»; «3 · Rimetti i file veri»; «4 · Togli la copia».
- **La conferma e le righe di registro:** 2a-2d, 3 e 4 chiedono una conferma, «Aggiorna stato» e «1» no (`ios_app/QBeats/DebugView.swift:281-288 @ 96b6a7034a8d950806e5b258e96e676332e80c95`, `ios_app/QBeats/DebugView.swift:1446-1451 @ 96b6a7034a8d950806e5b258e96e676332e80c95`); ogni azione salvo «Aggiorna stato» scrive una riga `[Q-BEATS][PROVA-A443]` (`ios_app/QBeats/DebugView.swift:1435-1436 @ 96b6a7034a8d950806e5b258e96e676332e80c95`), e «Annulla» la sua, «annullato» (`ios_app/QBeats/DebugView.swift:1441-1442 @ 96b6a7034a8d950806e5b258e96e676332e80c95`); l'ultimo esito resta fra un'apertura del Debug e l'altra, finché l'app non si chiude (`ios_app/QBeats/DebugView.swift:1416-1420 @ 96b6a7034a8d950806e5b258e96e676332e80c95`).
- **Perché esiste:** sul telefono un file del catalogo non si rompe da fuori, perché l'app non apre la sua cartella a iMazing (CONGEDO_REFEREE_2026-11-28_A443-VERIFICATO-PROVA-A-META-SEGUITO-2-CONSEGNATO, par. 1, punto 2 [R]: niente `UIFileSharingEnabled` in `project.yml` e in `Info.plist`, e iMazing senza quella chiave non legge né scrive la cartella dell'app).
- **Come si usa nei copioni** (COLLAUDO_A443_SECONDO-GIRO_ESITI_2026-11-29 [R]): su iOS 27 la conferma è una finestrella piccola con la scritta rossa dell'azione, e il tocco fuori la chiude e scrive «annullato» (P1 e Nota 5); un `.qbeats` si apre con Condividi → Q-BEATS, non con «Apri» né col tocco semplice, che portano all'app predefinita (Nota 3).

### 3. I limiti

- **Le cinque scene non provocabili con lo strumento** (COLLAUDO_A443_SECONDO-GIRO_ESITI_2026-11-29, «Non misurati» [R]), al carattere: «Un avviso nato sotto la copertura del Debug o sotto il foglio dell'import del Debug; il secondo avviso subito dopo l'«OK» del primo; S1 «Changes not saved»; la lettura annullata dall'app sospesa durante il caricamento; un avviso nascosto in Q-Live e mostrato all'uscita.» Restano non misurate: BUGS v100, `TD-scene-degli-avvisi-del-catalogo-non-provate-sul-telefono`.
- **Le misure del banco sono del simulatore della CI, non del telefono** (referto A443, MISURE_CC_2026-11-28_A443-FASE-1-LETTURE-E-SALVATAGGI, «Aperto per il referee», punto 6 [R]): `replaceItem` su una destinazione assente, una cartella al posto di songs.json (illeggibile, motivo lettura), `createDirectory` sotto un file normale.
- **Il tempo massimo di 60 s del banco** (lo stesso «Aperto», punto 13 [R]; accettato dal referee, CONGEDO_REFEREE_2026-11-28_A443-VERIFICATO-PROVA-A-META-SEGUITO-2-CONSEGNATO, par. 1, punto 1 [R]): le attese del banco del catalogo hanno 60 s, un tempo che viene da una misura del simulatore della CI; se la CI diventa più lenta, una prova può cadere per il tempo senza un difetto.
- **Le 41 rotture girate col banco di prima della correzione 1** (lo stesso «Aperto», punto 12 [R]): non rifatte, decisione del referee del 28/11 (CONGEDO_REFEREE_2026-11-28_A443-VERIFICATO-PROVA-A-META-SEGUITO-2-CONSEGNATO, par. 1, punto 1 [R]: il tempo massimo può solo far cadere di più).

---

## L'AMMISSIBILE NEI DATI E NEL MOTORE (A445) E LE FORME A SCHERMO DI CD007 (A446) — LE REGOLE, LE DECISIONI DEL REFEREE E I LIMITI

> La Fase 1 della seconda versione del piano a fasi (25/11), mandato 2, su master con `9930049af4841385b02a4e9443428b2aef3277e7` (A445, squash di `e09da6aa5f19653efdb577a6722c8836734bc721`, collaudato il 30/11/2026: COLLAUDO_A445_ESITI_2026-11-30 [R]), e CD007 nel codice, su master con `e3f4b991527465584c276bb8d9685f0461d3116d` (A446, squash di `0cd500d56f4a55e415b81c5109f5b47461070f3e`, collaudato il 02/12/2026: COLLAUDO_A446_ESITI_2026-12-02 [R]). Le regole sono decise dal referee: MANDATO_FASE-1_M2-PARTE-1_AMMISSIBILE-NEI-DATI_testo-consegnato_2026-11-29 (44728 B, sha256 `bd772013652b8b22916643908608119cca6e9a99f21141fa6f11431d6dff3fc0`), par. 2; MANDATO_A445_PARTE-2_GUARDIE-DEL-MOTORE_testo-consegnato_2026-11-29 (38719 B, sha256 `ed00e9b10bac503d53372dca783ff97e59d9fc30296e116c6f0034d08722af76`), par. 2, e MANDATO_A445_PARTE-2_SEGUITO-1_I-TRE-FERMI_testo-consegnato_2026-11-30 (9481 B, sha256 `695e990af73a72b733e674ebd6048943622c47e8bc1c9302ee0dcdc683118a7e`), par. 1; MANDATO_CD007-NEL-CODICE_testo-consegnato_2026-12-01 (32094 B, sha256 `b417f6bd639a22e0a1d208c121f0dc72364ad4291a49a181e7fb83c735200f55`), par. 2, e MANDATO_A446_SEGUITO-1_I-DUE-FERMI_testo-consegnato_2026-12-01 (8124 B, sha256 `4f1bc6e1b42e234198ec891359057bd593aee987a25e641328e389ef542868f9`), par. 1-3 (documenti del referee in HANDOFF [R]). Le righe del codice sono rimisurate a `e3f4b991527465584c276bb8d9685f0461d3116d`: dove A446 ha cambiato una regola di A445, la voce lo dice. Una sede per voce: i ticket in BUGS v101; le parole di Mauro nel LIBRO v102; l'ordine dei mandati nella SCALETTA v30, Sezione P, punto 8. Mandato A447.

### 1. L'ammissibile nei dati (A445, parte 1)

- **«2.1 L'AMMISSIBILE: UN POSTO SOLO.»** Una funzione pura dice per ogni sezione e per ogni canzone se è ammessa e, se no, quali violazioni ha; i limiti, estremi compresi, sono BPM 20–500, metro 1–16, ripetizioni -1 (il loop) oppure 1–999, suddivisione 1–4, swing 0,5–0,75, e nessun altro file ripete i numeri (`ios_app/QBeats/Models/SectionAdmissibility.swift:63-69 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Le violazioni vanno nell'ordine delle sezioni, e dentro una sezione BPM, Meter, Repeat, Subdivision, Swing (`ios_app/QBeats/Models/SectionAdmissibility.swift:97-119 @ e3f4b991527465584c276bb8d9685f0461d3116d`). La durata di una sezione non ammessa è 0 (`ios_app/QBeats/Models/SongSection.swift:74-77 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Fuori dalla regola: i valori e la lunghezza degli accenti, `countIn`, `beatUnit`.
- **«2.2 IL CARICAMENTO: LA CANZONE RESTA COM'E'.»** Una canzone fuori misura si decodifica come prima, entra in memoria e resta su disco con gli stessi numeri: nessun decoder cambia (`ios_app/QBeats/Models/SongSection.swift:40-52 @ e3f4b991527465584c276bb8d9685f0461d3116d`); `updateSong` di una canzone ancora fuori misura si salva (`ios_app/QBeats/Store/QBeatsStore.swift:107-115 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.3 NON SUONA: LO DECIDE IL NEGOZIO, IN UN POSTO SOLO.»** `resolve` rende solo le canzoni che suonano, cioè quelle ammesse, e gli id mancanti; una canzone presente ma non ammessa non sta in nessuna delle due (`ios_app/QBeats/Store/QBeatsStore.swift:234-240 @ e3f4b991527465584c276bb8d9685f0461d3116d`; la regola pura a `ios_app/QBeats/Models/ShowResolution.swift:33-46 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Le righe del dettaglio vengono da una regola accanto (`ios_app/QBeats/Models/ShowResolution.swift:49-57 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.4 L'IMPORT (2b, D4-3, 133).»** Il piano dell'import è una funzione pura: si controllano solo le canzoni scelte, quelle non ammesse restano fuori, negli show scelti si tolgono solo i loro id, e analisi e audio si prendono solo dalle ammesse (`ios_app/QBeats/Models/BackupImportPlan.swift:74-150 @ e3f4b991527465584c276bb8d9685f0461d3116d`; chi lo applica a `ios_app/QBeats/QBeatsBackupManager.swift:247-255 @ e3f4b991527465584c276bb8d9685f0461d3116d`). «Nothing imported» quando non è entrato niente (`ios_app/QBeats/Models/BackupImportPlan.swift:154-157 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.5 Q-STAGE: LA LISTA E L'EDITOR.»** Nella lista una canzone non ammessa ha la riga ambra col motivo (`ios_app/QBeats/UI/QStage/SongListView.swift:186-192 @ e3f4b991527465584c276bb8d9685f0461d3116d`); l'editor ha la testata che segue la bozza (`ios_app/QBeats/UI/QStage/SongEditorView.swift:32-34 @ e3f4b991527465584c276bb8d9685f0461d3116d`); da un valore fuori il primo tocco su + o su − scrive il limite più vicino (`ios_app/QBeats/Models/SectionEditorSteps.swift:18-33 @ e3f4b991527465584c276bb8d9685f0461d3116d`); il campo accetta solo un intero ammesso (`ios_app/QBeats/Models/SectionEditorSteps.swift:36-38 @ e3f4b991527465584c276bb8d9685f0461d3116d`); lo Slider dello swing resta attivo finché lo swing è fuori (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:299-302 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.6 Q-LIVE: IL DETTAGLIO DELLO SHOW (138 A, 142).»** Una riga non ammessa resta al suo posto, spenta, col triangolo e «Unavailable» (`ios_app/QBeats/UI/QLive/QLiveShowDetailView.swift:589-623 @ e3f4b991527465584c276bb8d9685f0461d3116d`); con nessuna canzone che suona la testata è «0 playable · N unavailable», N = mancanti + non ammesse (`ios_app/QBeats/Models/ShowResolution.swift:70-79 @ e3f4b991527465584c276bb8d9685f0461d3116d`), e il corpo è la lista spenta se almeno una canzone c'è (`ios_app/QBeats/UI/QLive/QLiveShowDetailView.swift:548-557 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.7 I NUMERI A SCHERMO NON FANNO MAI CHIUDERE L'APP.»** Una funzione sola scrive un tempo a schermo, e fuori dal campo di `Int` non converte (`ios_app/QBeats/Models/ScreenNumber.swift:38-48 @ e3f4b991527465584c276bb8d9685f0461d3116d`); il valore di una violazione non sembra mai ammesso (`ios_app/QBeats/Models/AdmissibilityText.swift:197-207 @ e3f4b991527465584c276bb8d9685f0461d3116d`). I due modi di questa regola, arrotondato e troncato, per il tempo sono superati da A446 (parte 3, 2.6).
- **«2.8 I TESTI, LE ICONE, I COLORI.»** I testi di CD006 _3 stanno in un posto solo (`ios_app/QBeats/Models/AdmissibilityText.swift:15-114 @ e3f4b991527465584c276bb8d9685f0461d3116d`); l'ambra è quella del tema di Q-Stage (`ios_app/QBeats/UI/QStage/QStageKit.swift:21 @ e3f4b991527465584c276bb8d9685f0461d3116d`); il triangolo è `exclamationmark.triangle` (`ios_app/QBeats/UI/QStage/SongListView.swift:188 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Le forme «not valid» e «no songs» sono di A446 (parte 3).
- **«2.9 LE RIGHE DEL REGISTRO.»** Una riga col numero delle canzoni non ammesse dopo ogni caricamento con canzoni (`ios_app/QBeats/Store/QBeatsStore.swift:259-263 @ e3f4b991527465584c276bb8d9685f0461d3116d`); una per import e una per ogni canzone rifiutata (`ios_app/QBeats/QBeatsBackupManager.swift:256-262 @ e3f4b991527465584c276bb8d9685f0461d3116d`); nessuna riga nuova in `resolve`.
- **«2.10 I COMMENTI CHE DIVENTANO FALSI.»** Si correggono nella forma «⚠️ CORRETTO A445», col testo di prima citato (per esempio `ios_app/QBeats/UI/QStage/SectionEditorView.swift:17-24 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Quelli rimasti fuori: BUGS v101, `TD-commenti-falsi-e-nomi-dopo-a445-e-a446`.

### 2. Le guardie del motore (A445, parte 2)

- **«2.1 Il dominio del motore, in un posto solo.»** `core_engine/EngineDomain.h` tiene i numeri del dominio, estremi compresi, e il resto del motore li legge da lì: tempo 20…999 BPM (`core_engine/EngineDomain.h:27-28 @ e3f4b991527465584c276bb8d9685f0461d3116d`), frequenza 1000…1000000 Hz (`core_engine/EngineDomain.h:35-36 @ e3f4b991527465584c276bb8d9685f0461d3116d`), battito fino a 1e11 (`core_engine/EngineDomain.h:46 @ e3f4b991527465584c276bb8d9685f0461d3116d`), metro 1…16 (`core_engine/EngineDomain.h:53-54 @ e3f4b991527465584c276bb8d9685f0461d3116d`), ripieghi 48000 e 120 (`core_engine/EngineDomain.h:60-61 @ e3f4b991527465584c276bb8d9685f0461d3116d`); i confronti rifiutano anche NaN (`core_engine/EngineDomain.h:64-84 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Restano scritti a mano solo il 120 e il 48000 del costruttore del sequencer (`core_engine/MIDISequencer.cpp:31-32 @ e3f4b991527465584c276bb8d9685f0461d3116d`). La mappa del tempo, che il mandato metteva fra i lettori, non lo legge: vedi 1.3.
- **«2.2 Il DSP rifiuta un valore fuori dominio senza scrivere nessun campo, come le guardie di A432»:** la guardia è la prima istruzione: `setBPM` (`core_engine/MetronomeDSP.cpp:58 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `setSampleRate` (`core_engine/MetronomeDSP.cpp:93 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `scheduleBPMChange` (`core_engine/MetronomeDSP.cpp:106 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `scheduleBeatsPerBarChange` (`core_engine/MetronomeDSP.cpp:184 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `setBeatsPerBar` (`core_engine/MetronomeDSP.cpp:265 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `resetForStart` (`core_engine/MetronomeDSP.cpp:319 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `setBeatPosition` (`core_engine/MetronomeDSP.cpp:360 @ e3f4b991527465584c276bb8d9685f0461d3116d`), `setBeatPositionTimeOnly` (`core_engine/MetronomeDSP.cpp:426 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Superano quello che il capitolo del battito in attesa dice del dominio del DSP («Il costruttore e `setSampleRate` restano senza guardia», e il tempo e il battito solo finiti).
- **«2.3 Il costruttore del DSP»:** una frequenza fuori dominio diventa 48000, un tempo fuori dominio 120, anche quello armato (`core_engine/MetronomeDSP.cpp:8-10 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `core_engine/MetronomeDSP.cpp:26 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.4 La porta della mappa»:** sostituita dalla decisione 1.3 qui sotto.
- **«2.5 Il sequencer»:** `setBPM`, `setSampleRate` e `setBeatPosition` rifiutano prima di scrivere (`core_engine/MIDISequencer.cpp:44 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `core_engine/MIDISequencer.cpp:52 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `core_engine/MIDISequencer.cpp:85 @ e3f4b991527465584c276bb8d9685f0461d3116d`); `processBuffer` del sequencer ha la guardia in testa sui campioni per tick (`core_engine/MIDISequencer.cpp:127 @ e3f4b991527465584c276bb8d9685f0461d3116d`) e i cicli a giri contati, con un tetto calcolato prima (`core_engine/MIDISequencer.cpp:157-161 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `core_engine/MIDISequencer.cpp:189-193 @ e3f4b991527465584c276bb8d9685f0461d3116d`); dentro il dominio il tetto non taglia nessun evento.
- **«2.6 MetronomeDSP::processBuffer non cambia di una riga»:** [M] il corpo della funzione è uguale al byte fra `155f0ffb4e94680877a2d26cff46d96d66098dc4` e `e3f4b991527465584c276bb8d9685f0461d3116d` (`core_engine/MetronomeDSP.cpp:515-666 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.7 L'editor: le caselle di accento sono al massimo quelle di un metro ammesso.»** Il tetto è `accentCellCount` (`ios_app/QBeats/Models/SectionAdmissibility.swift:154-158 @ e3f4b991527465584c276bb8d9685f0461d3116d`), usato a `ios_app/QBeats/UI/QStage/SectionEditorView.swift:418 @ e3f4b991527465584c276bb8d9685f0461d3116d`; da A446, col metro fuori dai limiti, le caselle non si disegnano (parte 3, 2.3), e il tetto resta come protezione.
- **«2.8 I commenti che il codice nuovo rende falsi si correggono»** nella forma «⚠️ CORRETTO A445» (per esempio `core_engine/MetronomeDSP.cpp:52-57 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.9 Le guardie non scrivono registri e non rendono un esito»:** che cosa mostra Swift dopo un rifiuto resta fuori: BUGS v101, `TD-specchi-di-swift-dopo-un-rifiuto-del-dsp`.
- **Le decisioni del seguito 1, par. 1:**
  - **«1.1 Fermo 1 (MIDISequencer.cpp:89, lo stato scritto con certi campioni per tick e letto con altri).»** Il tetto del battito scende da 1e12 a 1e11 (`core_engine/EngineDomain.h:46 @ e3f4b991527465584c276bb8d9685f0461d3116d`), e prima della conversione del tick d'inizio c'è una soglia, 2^63 (`core_engine/EngineDomain.h:117-120 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `core_engine/MIDISequencer.cpp:149-151 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
  - **«1.2 Fermo 2 (tests/test_rename_pending_beat.cpp:471-480, il blocco «il modulo e la guardia»).»** La prova dava per buono un metro 0: ora il metro 0 è rifiutato e le attese sono 3 e poi 2 (`core_engine/tests/test_rename_pending_beat.cpp:485-488 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
  - **«1.3 Fermo 3 (tests/test_tempo_map.cpp:105).»** Il limite 20…999 sta alla porta del motore, `setTempoMap`, e non nella mappa, che resta un dato valido come prima (`core_engine/MetronomeDSP.cpp:135-138 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **Il tetto di Link in ricezione** [M dal referee il 29/11]: Link porta fra 20 e 999 anche il tempo che arriva dalla rete, `include/ableton/link/Controller.hpp:343` al tag Link-4.0, commit `e9a2e414…` (VERIFICA_REFEREE_A445_PARTE-2_2026-11-30, par. 2, punto 6). Nelle intestazioni della LinkKit della build il limite non è scritto.

### 3. Le forme a schermo di CD007 (A446)

- **«2.1 «NOT VALID» (CD007 §2.1).»** Un valore che, scritto, ha più di 4 cifre prima del punto, o che non è finito, si scrive «not valid»; un posto solo lo decide (`ios_app/QBeats/Models/AdmissibilityText.swift:150-164 @ e3f4b991527465584c276bb8d9685f0461d3116d`) e lo leggono tutte le righe a schermo (`ios_app/QBeats/Models/AdmissibilityText.swift:170-174 @ e3f4b991527465584c276bb8d9685f0461d3116d`) e l'editor della sezione (`ios_app/QBeats/UI/QStage/SectionEditorView.swift:91-95 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SectionEditorView.swift:197-202 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SectionEditorView.swift:255-261 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SectionEditorView.swift:371-381 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Con un BPM «not valid» il campo è vuoto (`ios_app/QBeats/Models/SectionEditorSteps.swift:46-50 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.2 «NO SONGS» (CD007 §2.2).»** Lo show entrato senza canzoni è «<show> · no songs», qualunque fosse il totale (`ios_app/QBeats/Models/AdmissibilityText.swift:74-76 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.3 LE CASELLE COL METRO FUORI DAI LIMITI (CD007 §2.3).»** Col metro fuori da 1…16 caselle e legenda non si disegnano; al loro posto «Pick a meter to see the accents.» (`ios_app/QBeats/Models/SectionEditorSteps.swift:97-99 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SectionEditorView.swift:209-216 @ e3f4b991527465584c276bb8d9685f0461d3116d`, il testo a `ios_app/QBeats/Models/AdmissibilityText.swift:127 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.4 GLI A CAPO DELLE RIGHE AMBRA (CD007 §2.5).»** Le righe vanno a capo solo dopo un «·»; i testi non cambiano, l'a capo lo fa la schermata (`ios_app/QBeats/Models/AdmissibilityText.swift:179-181 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SongListView.swift:242-261 @ e3f4b991527465584c276bb8d9685f0461d3116d`, la disposizione a `ios_app/QBeats/UI/QStage/SongListView.swift:271-312 @ e3f4b991527465584c276bb8d9685f0461d3116d`); la usano la lista, il risultato dell'import (`ios_app/QBeats/ImportView.swift:179 @ e3f4b991527465584c276bb8d9685f0461d3116d`) e la testata dell'editor (`ios_app/QBeats/UI/QStage/SongEditorView.swift:173 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **«2.5 LA BARRA IN BASSO NEGLI EDITOR (143 A, CD007 §2.6).»** In EDIT SONG e in SECTION la barra Songs · Shows · Media è nascosta (`ios_app/QBeats/UI/QStage/SongEditorView.swift:107 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SectionEditorView.swift:77 @ e3f4b991527465584c276bb8d9685f0461d3116d`); torna nelle liste.
- **«2.6 IL TEMPO COI DECIMALI (144 A, CD007 §2.4).»** Un tempo a schermo si scrive al decimo, col punto, senza lo zero in coda, mai «-0» (`ios_app/QBeats/Models/ScreenNumber.swift:27-30 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/Models/ScreenNumber.swift:53-60 @ e3f4b991527465584c276bb8d9685f0461d3116d`); lo usano tutti i posti che scrivono un tempo, per esempio `ios_app/QBeats/UI/Live/LiveHeaderView.swift:69 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/Live/Solo/SoloBarRowView.swift:48 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/Live/TeleprompterCapsuleView.swift:31 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/Models/SoloScreenDecision.swift:100 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QLive/QLiveShowDetailView.swift:625 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SongListView.swift:223-226 @ e3f4b991527465584c276bb8d9685f0461d3116d`.
- **«2.7 IL CAMPO DEL TEMPO SCRIVE SOLO SE L'UTENTE L'HA CAMBIATO (cura di D1, decisa dal referee).»** Testo uguale a quello mostrato: non si scrive niente, con nessun valore (`ios_app/QBeats/Models/SectionEditorSteps.swift:56-61 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/UI/QStage/SectionEditorView.swift:167-181 @ e3f4b991527465584c276bb8d9685f0461d3116d`). Il difetto: BUGS v101, `TD-campo-del-tempo-riscriveva-il-decimale-senza-un-gesto`.
- **«2.8 I TESTI E I COLORI.»** I testi nuovi stanno con quelli di CD006 (`ios_app/QBeats/Models/AdmissibilityText.swift:118-127 @ e3f4b991527465584c276bb8d9685f0461d3116d`); nessun colore nuovo.
- **«2.9 I COMMENTI CHE DIVENTANO FALSI.»** Si correggono nella forma «⚠️ CORRETTO A446» (per esempio `ios_app/QBeats/Models/ScreenNumber.swift:14-18 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
- **Le decisioni del seguito 1, par. 1-3:**
  - **«1 · FERMO 1: IL TEMPO NELLE DUE SCHERMATE DI PROVA»:** il decimo vale anche in Settings e nel Debug, una riga per file (`ios_app/QBeats/SettingsView.swift:64 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/DebugView.swift:313 @ e3f4b991527465584c276bb8d9685f0461d3116d`).
  - **«2 · FERMO 2: IL METRO NELLA TESTATA DEL PLAYER DI BANDA»:** la testata resta com'è salvo il tempo (`ios_app/QBeats/UI/Live/LiveHeaderView.swift:69 @ e3f4b991527465584c276bb8d9685f0461d3116d`): il metro si sposta col decimale, e lo porta a CD il rifacimento del player.
  - **«3 · LE DECISIONI SUGLI «APERTO» DEL REFERTO DEL FERMO»:** i quattro comandi legati non si curano qui (BUGS v101, `TD-comandi-legati-dell-editor-con-un-valore-fuori`); il registro dell'import tiene il numero vero (`ios_app/QBeats/QBeatsBackupManager.swift:259-261 @ e3f4b991527465584c276bb8d9685f0461d3116d`, `ios_app/QBeats/Models/AdmissibilityText.swift:34-57 @ e3f4b991527465584c276bb8d9685f0461d3116d`); le righe delle sezioni di EDIT SONG scrivono il nome del campo e «not valid» (`ios_app/QBeats/Models/SectionEditorSteps.swift:67-88 @ e3f4b991527465584c276bb8d9685f0461d3116d`).

### 4. Le decisioni del referee e i limiti

- **L'editor non disegna più celle di un metro ammesso** (VERIFICA_REFEREE_A445_PARTE-1_2026-11-29, par. 2, punto 3 [R]): costruito nella parte 2, regola 2.7.
- **`DebugView.swift:313`** (la stessa verifica, punto 4 [R]): niente da curare; il tempo del motore arriva solo da canzoni ammesse, dal tap o da Link.
- **Il numero del dettaglio diverso da quello del player** con una canzone spenta in mezzo (punto 5 [R]): resta; va nel rifacimento del player di Direttore e Follower (CD).
- **`ContentView.swift` con 106 CR** (punto 6 [R]; per A446 VERIFICA_REFEREE_A446_2026-12-01, par. 4, punto 6 [R]): accettato com'è.
- **L'avviso nel registro di `resolve` a ogni disegno** (punto 7 [R]): resta; è degli orfani, mandato 5.
- **Il 120 e il 48000 nel costruttore del sequencer** (VERIFICA_REFEREE_A445_PARTE-2_2026-11-30, par. 2, punto 1 [R]): restano; si allineano a `EngineDomain.h` la prossima volta che un mandato tocca `MIDISequencer.cpp`.
- **I quattro «16» del DSP letti dalla costante** (punto 2 [R]): accettati.
- **La somma `(int64_t)startSample + adj` con uno stato assurdo** (punto 3 [R]): non è un difetto raggiungibile; nessun ticket.
- **La mappa del tempo rifiutata** (punto 8 [R]): che cosa fa l'app si decide quando il Follower adattivo verrà cablato.
- **La nota N2 del verificatore** (punto 10 [R]): tre casi del banco della guardia in testa passerebbero anche senza; accettata.
- **`AccentDisplay` letto, non provato dal banco** (punto 11 [R]): lo prova il collaudo.
- **Il metro «not valid» anche per l'unità** (VERIFICA_REFEREE_A446_2026-12-01, par. 4, punto 1 [R]): accettato (19/10000).
- **«Al piu' due righe» non è un tetto rigido** (la stessa verifica, punto 2 [R]): col testo molto grande la riga può andare su tre; accettato, va a CD.
- **Non provati** (COLLAUDO_A446_ESITI_2026-12-02, «Non provato» [R]): il count-in fuori misura; la capsula del teleprompter col tempo al posto del nome; la testata del player di banda col tempo coi decimali.
- **Non misurati** (COLLAUDO_A445_ESITI_2026-11-30, «Non misurati» [R]): il tempo di Link sopra 500 BPM su apparecchio; lo scarto in millisecondi fra Direttore e Follower.
