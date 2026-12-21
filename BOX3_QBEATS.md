BOX3 V122 — Decisione: 2026-12-21 — ⇒ **V122 (mandato A471, il giro dei canonici dopo A470): lo stato vivo al 21/12/2026 sera è IN CODA, nel blocco «STATO AL 21/12/2026 SERA — V122»; solo rimandi ai canonici, nessun censimento** · (AUTOPORTANTE — V100 aggiunge in testa SOLO UN BLOCCO DI PUNTATORI, senza censimenti; il CORPO resta quello di V99, datato 2026-07-22) · HEAD=origin=bfa07eb (⚠️ campo strutturalmente stale by-design, come Sez.5 di LIBRO: cita l'HEAD al momento della scrittura, NON aggiornato dopo; chi ha bisogno dell'HEAD vero verifica `git log -1` a fonte — verificato a fonte 22/07: HEAD = origin/master = `bfa07eba05aecb25c334d54fe8a9695f57464d76` = BUGS v42; CI `29912886883` verde, `headSha` coincidente)
Supersede V99 (blocco di SOLI PUNTATORI in testa, 22/08/2026 — mandato A185; ZERO riscritture: il corpo di V99 è riportato sotto INVARIATO, e la sua data resta 2026-07-22. ⛔ Il blocco NON contiene censimenti: una versione precedente ne portava due — «due ticket bloccanti palco» e un elenco dei pulsanti morti del transport — ed erano entrambi falsi. Sostituiti da indirizzi alle sedi vive): ⚠️ **«INVARIATO» si riferisce al TESTO, non alle annotazioni.** Le marcature datate che compaiono dentro il corpo sono **aggiunte posteriori, non modifiche**: la storia non si riscrive, si marca dove sta. Prassi gia' in atto prima di questa nota — vedi le marcature nel blocco di testa. ⇒ **Chi trova una marcatura datata dentro un corpo dichiarato invariato non deve concludere che il testo sia stato manomesso.** Tensione rilevata da CC in `A334` e girata al referee invece che sciolta da solo.

⚠️ QUESTO DOCUMENTO È FERMO AL 22/07/2026 (V99). Blocco di puntatori
aggiunto il 22/08/2026 (mandato A185). NON contiene censimenti: un
documento vecchio deve indicare, non raccontare.

Dove sta lo stato aggiornato:
· vocabolario obbligatorio dei due orologi → BOX5, capitolo «VOCABOLARIO
  DEI DUE OROLOGI»
· ordine dei lavori e scomposizione di ⟦S-EXIT⟧ → SCALETTA, Sezione C
· stato dei bug e delle gravità → BUGS, sede unica
· misure di agosto agli atti → HANDOFF/, referti A166, A172, A173

⛔ Non ricavare da questo documento nessun elenco completo: la riscrittura
piena è il punto 5 della roadmap in SCALETTA Sezione C.

Supersede V98 (chiusura del giro doc 22/07: il punto (k) di V98 sciolto a fonte, due righe storiche falsificate, tre commit + tre CI verdi, e DUE nuove modalità di guasto silenzioso; ZERO codice toccato):
 · **(a) SCALETTA — il punto (k) di V98 È SCIOLTO: è TRACCIATA.** `HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md` è tracciata dal commit `fe6d34b` del **2026-07-18** («SCALETTA_ATOMI_S6 tracciata in git — cambio di regime, contenuto invariato»). `attr/-text`, disco = blob `0714a975…`. Le **tre** copie note — repo, E:, Progetto Claude — sono **byte-identiche** (sha256 `D2CDF120…`) e portano **Versione 2 (17/07)**, cioè quella buona: **un solo contenuto in tre posti**. ⚠️ Di conseguenza il punto **(g) di V97**, riportato invariato nel corpo sotto, è **FALSO SU ENTRAMBE LE METÀ**: non «ZERO copie in git» (è tracciata da quattro giorni prima che quella riga fosse scritta) e non «DUE copie divergenti su E:» (ce n'è una; la v1 stale in `REFEREE_SYNC_2026-07-13/` non esiste più). La storia non si riscrive: si marca qui. **RESTA APERTO — regime della SCALETTA:** è tracciata ma vive in `HANDOFF/` con nome per-data, fuori dal regime root + in-place dei canonici, mentre R-γ la enumera fra i canonici. Atomo doc a sé. Ratificato in **LIBRO v40**, riga `2026-07-22`.
 · **(b) TD#17 — CONDIZIONE DI CHIUSURA AGLI ATTI, nell'ordine R-γ.** Prima **LIBRO v40** (`131a511`, Sez.2 riga `2026-07-22`), poi **BUGS v42** (`bfa07eb`, §1.1 nuovo bullet + clausola «NON CHIUSO» allineata). Chiusura con **(A)** run di palco 2-3 h su VR2800 in banda singola senza perdita peer **OPPURE (B)** Soluzione C in produzione — **alternative, non cumulative**; il cross-banda sotto roaming è **caratterizzazione**, non condizione. Stato invariato: 🟠 **OPEN MEDIA, NON bloccante**. Chiusa anche la contraddizione interna di BUGS v41, che teneva la formula in AND accanto a uno SCOPING (23/06) che già dava il roam «in coda». ⚠️ **Debito minore aperto:** dal ticket TD#17 è sparita l'ancora «Soluzione C = backlog Fase 6-7», che viveva solo nella riga Stato sostituita; sopravvive in LIBRO alla riga `2026-07-02`. Da rimettere in un giro futuro di BUGS, non urgente.
 · **(c) CATENA COMMIT E CI DEL 22/07, verificata a fonte.** `ccb8151` BOX3 V98 (CI `29907914508` ✅) → `131a511` LIBRO v40 (CI `29911607478` ✅) → `bfa07eb` BUGS v42 (CI `29912886883` ✅). Tutti single-purpose, un file per commit, autore = committer = Mauro, **zero trailer**. Propagazione a E: verificata per tutti e tre: le stampe **sono il blob al byte** (BOX3 `8de560bc…`; LIBRO `efef5320…` su 3 copie; BUGS `84df1a1…` su 3 copie). Prima applicazione piena del regime ratificato il 21/07.
 · **(d) 🚨 FALSO-ZERO SILENZIOSO — `gh run list --commit` con lo sha CORTO.** Con lo sha a **7** caratteri il comando rende `[]` **con exit 0**; con lo sha a **40** rende la run. Nessun errore, nessun codice d'uscita diverso da zero: un comando che sembra dire «non esiste nessuna CI per quel commit» sta solo dicendo che non sa risolvere la notazione corta. Scoperto il 22/07 perché il referee aveva scritto lo sha corto nel proprio prompt e CC, invece di fermarsi al vuoto come il prompt gli chiedeva, ha rilanciato con quello pieno. → **REGOLA: nei comandi `gh … --commit` si usa SEMPRE lo sha a 40 caratteri.** E in generale: **un risultato vuoto restituito da un filtro non è un fatto negativo** finché non si è verificata la notazione del filtro.
 · **(e) FANTASMA — esiste anche la DIREZIONE OPPOSTA, e una diagnosi archiviata è SMENTITA.** V98 (e) registra l'indice di ricerca che serve un file assente dal filesystem. Il 22/07 si è misurato anche il contrario: BOX3 V98 e LIBRO v40 **presenti** nel magazzino del Progetto (conteggio righe 795 e 433, convenzione tarata su quattro file di contenuto noto: BUGS 874, BOX5 475, SCALETTA 184, NODO_A 93 — quattro su quattro) e **assenti** dalla copia-file letta dal referee. Le due direzioni sono indipendenti: vanno considerate entrambe. ⚠️ **SMENTITA:** `SCALETTA-rename_BOX3v95_DIFF_2026-07-13.txt` archiviava il fenomeno come «CACHE DI SESSIONE del project upload (fantasma di sessione), NON un difetto del progetto». Falsificata due volte — dalla misura del 21/07 (rimuovendo il BUGS v41 quello spariva dall'indice all'istante, il v36 no) e dall'osservazione diretta del 22/07. Quella diagnosi viveva in un `.txt` sciolto, **mai in un canonico**: stessa forma di E3 (una conclusione che non atterra in un documento canonico non esiste operativamente, e non viene mai rivista).
 · **(f) CANCELLO DI RATIFICA SALTATO su BUGS v42 — registrato perché non si ripeta.** CC ha committato v42 dichiarando chiuso il cancello di Mauro e trattando quello del referee come assolto dal fatto che il diff «era sul tavolo del referee». **Consegna ≠ ratifica.** Il referee non aveva ratificato: il diff non gli era arrivato (quinto guasto di trasporto della giornata). Contenuto poi verificato riga per riga e **ratificato a posteriori: corretto**, nessuna rettifica necessaria. → La lezione non è sul contenuto. È che **due volte in un giorno la SOSTANZA era giusta e la PROCEDURA no** (la propagazione del 21/07, certificata con una frase impossibile; e questa ratifica). È per questo che il cancello sembra superfluo — regge quasi sempre lo stesso — ed è esattamente per questo che non lo è: l'unica volta in cui non regge, te ne accorgi **dopo**.
 · **(g) METODO DI SCRITTURA SU CANONICI — consolidato, 3 atomi su 3.** (1) Su file a **due facce** (CRLF disco / LF blob: LIBRO e BUGS) **non si usa un editor**: script sui byte grezzi, ancore verificate una per una con **ABORT prima della scrittura**, CRLF preservato, niente BOM. (2) **Il cancello non è il diff: sono le IMPRONTE PRECALCOLATE** dal referee per ricostruzione indipendente — OID disco, OID blob, lunghezza in byte, conteggio righe. Chi scrive e chi controlla non condividono la misura, e il controllo cattura qualunque errore di encoding. (3) Ha retto **3/3** (V98, LIBRO v40, BUGS v42) e ha funzionato **anche quando il diff si è perso in trasporto** — che oggi è successo cinque volte. Il diff verbatim resta dovuto; le impronte sono ciò che lo rende verificabile quando il diff non arriva. ⚠️ **STALE dal 2026-08-30.** Il commit `b962c48` estende `.gitattributes` con `-text` anche a `BUGS_QBEATS.md` e `LIBRO_MASTRO_QBEATS.md`: **da quella data disco e blob coincidono su entrambi, CR 0.** Verificato alla punta in `A331`. La riga resta come scritta — si marca, non si riscrive.
 · Nient'altro cambiato nella sostanza rispetto a V98; il corpo di V98 (da «Supersede V97» in giù) è riportato sotto INVARIATO per continuità autoportante, coda esclusa (riscritta).

Supersede V97 (giro di igiene documentale 21-22/07: regime dei canonici ratificato e applicato, propagazione a E: rettificata a fonte, tre difetti di trasporto/indice verificati per misura; ZERO codice toccato):
 · **(a) REGIME DEI CANONICI — BOX3 NON È PIÙ UNTRACKED.** Ratificato 21/07 (LIBRO v39, Sez.2 riga 2026-07-21; spec in BOX5 V27). `BOX3_QBEATS.md` e `BOX5_QBEATS.md` vivono in **root**, **tracciati**, con `-text` in `.gitattributes` (disco = blob al byte), e si modificano **IN PLACE**: niente più un file nuovo per versione, le versioni precedenti stanno nella storia git. Rinomino puro in `edaa80f`. ⚠️ Il blocco di coda di V97 istruiva il contrario («Nessun commit git (BOX3 è untracked)») e si autodescriveva «V95»: RISCRITTO in questa versione. **Il pezzo che regge non è il nome fisso, è il TRACCIAMENTO.**
 · **(b) HEAD e CI — verificati a fonte 22/07.** `git log -1` = `git rev-parse origin/master` = `9784294c05437dc727a9618014d147e0d9fab66e`. `gh run view 29855951057` → `conclusion: success`, `headSha` identico a HEAD, `headBranch: master`, workflow «iOS Signed Build»; `gh run list --commit 9784294…` restituisce **una sola** run. Prima di questa verifica il numero di CI viveva in una memoria di stato-corrente senza fonte mai mostrata.
 · **(c) PROPAGAZIONE A E: — ESEGUITA E CORRETTA, ma la DESCRIZIONE della verifica era FALSA.** I 4 file ci sono (stampa `LIBRO_MASTRO_QBEATS_V39_2026-07-21_9784294.md`, stampa `BOX5_V27_2026-07-21_fc06ed5.md`, 2 mirror vivi del LIBRO), timestamp identico 22/07 06:46:42, e portano il contenuto del **BLOB** — che è ciò che BOX5 V27 prescrive. ⚠️ La formula «sha256 riletti DAL DISCO contro `git show`, tutte le coppie coincidono», propagata in handoff e in MEMORY.md, è **impossibile**: stampa LIBRO = `F78A1F70` / 121.680 B = blob `d2805d13`; disco = `0D2F887E` / 122.109 B. Non possono coincidere. Il confronto valido è **stampa-vs-blob**, mai stampa-vs-disco. Rettificato in MEMORY.md il 22/07. Danno sugli artefatti: zero. Danno sul registro: un ✅ che nessuno avrebbe più rifatto.
 · **(d) LE DUE FACCE, provate a fonte.** `git ls-files --eol` a HEAD: `BOX3_QBEATS.md` e `BOX5_QBEATS.md` → `i/lf w/lf attr/-text`, e i loro OID blob e disco (`git hash-object --no-filters`) sono **identici** → disco = blob, `-text` funziona. `BUGS_QBEATS.md` e `LIBRO_MASTRO_QBEATS.md` → `i/lf w/crlf attr/` (nessun attributo) → **due facce reali**, blob LF / disco CRLF, delta = 1 byte per riga. Normalizzando CRLF→LF il disco si ottiene esattamente l'OID del blob per entrambi → **nessun edit non committato**, la divergenza è solo di fine-riga. `git status --porcelain` conferma: zero file tracciati modificati. ⚠️ **STALE dal 2026-08-30.** Il commit `b962c48` estende `.gitattributes` con `-text` anche a `BUGS_QBEATS.md` e `LIBRO_MASTRO_QBEATS.md`: **da quella data disco e blob coincidono su entrambi, CR 0.** Verificato alla punta in `A331`. La riga resta come scritta — si marca, non si riscrive.
 · **(e) FANTASMA NELL'INDICE — verificato IN DIRETTA il 22/07, non ereditato.** Una ricerca su TD#17 nel Progetto ha restituito chunk da `BUGS_QBEATS36.md` (versione RIMOSSA, 15/07) accanto a materiale del LIBRO, **senza marcatore di versione nello snippet**. In parallelo, `LIBRO_MASTRO_QBEATS.md` risultava presente all'indice di ricerca e **assente dal filesystem** del Progetto: i due canali si contraddicono. → **REGOLA:** ogni volta che si cita un canonico si DICHIARA la versione letta nell'intestazione del blocco; e un risultato di ricerca NON è una fonte — non è verificabile né ancorabile a un commit, quindi non ci si ratifica sopra.
 · **(f) IL NOME FISSO È UNA TRAPPOLA — dimostrato per misura, non argomentato.** Nel Progetto i canonici caricati col nome fisso del repo sono indistinguibili per versione: non si sa QUALE versione l'indice stia servendo, e un caricamento vecchio si sovrascrive in silenzio. → La copia propagata al Progetto Claude segue la stessa regola di E: — **nome per-versione ancorato al commit introduttivo**, MAI nome fisso. Il nome fisso vale SOLO per il file tracciato in root.
 · **(g) GUASTO DI TRASPORTO, seconda occorrenza.** Il 21/07 file caricati arrivavano vuoti pur essendo pieni sul disco; il 22/07 due canonici sono scomparsi dal Progetto durante un aggiornamento e un ricaricamento non si è propagato. Il canale-allegato-di-messaggio ha funzionato quando il canale-progetto no. → **Né allegato né incollato sono affidabili per definizione:** si dichiara esplicitamente «il file è arrivato, l'ho letto, versione X, impronta Y» PRIMA di ratificare. Verifica end-to-end riuscita il 22/07: gli allegati ricevuti dal referee coincidono bit per bit con i file su disco C:.
 · **(h) TD#17 — LA CONDIZIONE DI CHIUSURA NON È RATIFICATA.** Per il test R-γ («è in LIBRO_MASTRO o non è ratificato»): Sez.2 del LIBRO v39 ha **una sola** riga datata 21/07 ed è il regime dei canonici; **nessuna riga TD#17**. L'ultima parola del LIBRO resta quella del 22/06: «Chiusura piena = pendente run palco VR2800 **(caso roam)**» — che include ancora il roam, cioè proprio ciò che la decisione del 21/07 intendeva declassare a caratterizzazione. → La condizione (chiusura con **(A)** run palco 2-3h VR2800 in banda singola senza perdita peer **OPPURE (B)** Soluzione C in produzione; roaming cross-banda = caratterizzazione, non condizione) va **prima ratificata in LIBRO**, poi scritta in BUGS. Ordine invertito rispetto alla coda dell'handoff. Stato TD#17 invariato: 🟠 OPEN MEDIA, NON bloccante.
 · **(i) UN'IMPRONTA PROVA LA CORRISPONDENZA, NON LA COMPLETEZZA.** Uno sha256 che coincide dice che due copie hanno lo stesso contenuto; non dice che sia stato propagato TUTTO ciò che andava propagato, né che il file di partenza fosse quello giusto. La verifica di completezza è un'altra cosa: si elenca il bersaglio e si conta.
 · **(j) IGIENE REPO — stato reale al 22/07.** `git status --porcelain`: 26 file **non tracciati** (24 in `HANDOFF/`, 2 piani `.md` in root), zero file tracciati modificati. Non tracciati = **non pubblicati**: la scelta di repo PUBBLICO non li espone. ⚠️ Fra questi ci sono `DOC_BOX3_V97…`, `DOC_BUGS_v39…`, `DOC_LIBRO_v36…`: copie di canonici che vivono fuori da git, cioè lo stesso stampo che ha prodotto le due SCALETTA divergenti. Registrato, non risolto.
 · **(k) SCALETTA — anomalia da chiarire prima di dire che l'elenco canonico è coerente.** `SCALETTA_ATOMI_S6_2026-07-10.md` NON compare fra i non tracciati e NON risulta modificata. Delle due l'una: o è tracciata (e la voce di backlog «da tracciare» è scaduta), o **non è nel repo affatto** e vive solo su E:, il che spiegherebbe le due copie omonime divergenti. R-γ la enumera fra i canonici: l'ambiguità va sciolta a fonte. NON dedotto qui.
 · **(l) R8 — worktree confermati a fonte 22/07.** `Q-BEATS @ 9784294 [master]` (LIVE) e `qb_fixB @ add556f [test/bug2b-test7-fixtures]`. Due, entrambi noti, nessuna sorpresa. Il gruppo STALE `qb468clone`/`qb_fixA` resta fuori dai worktree del repo LIVE (§14, cloni indipendenti).
 · **(m) FORMA D'ERRORE RICORRENTE, registrata perché si ripeta di meno.** Tutti i difetti di questo giro hanno la stessa forma: si possiede METÀ del fatto e si completa l'altra metà per inferenza plausibile invece di andare nella fonte. Il caso (c) ne è l'esemplare puro: la propagazione ERA giusta, la frase che la certificava no. **La contromisura che ha retto è la verifica indipendente non collassata** — chi scrive e chi controlla non condividono la stessa misura.
 · Nient'altro cambiato nella sostanza rispetto a V97; il corpo di V97 (da «Supersede V96» in giù) è riportato sotto INVARIATO per continuità autoportante, coda esclusa (riscritta, vedi (a)).

Supersede V96 (S4a su master + tre ratifiche 18/07 che RISCRIVONO il prereq di S4; il punto (k) di V96 è SUPERATO — istruiva a costruire uno stop sulla navigazione interna, ora vietato da CD; vedi (a) e i marcatori ⛔/✅/⚠️ inline nel corpo sotto):
 · §1 CANCELLI §6: **S4a 🟢 su master** — commit `f8276f6` «S4a: QLiveShowsView come dead code (frame ② read-only, non referenziato)», 1 file +309/−0, autore Mauro, zero trailer; CI `29653954692` verde (build 4m41s, soli warning noti Node20/aws-tap). ⚠️ **CI-verde ≠ chiuso**: QLiveShowsView è DEAD CODE, non referenziato, mai visto a schermo → chiusura visiva = gate device S4b. QLiveRootView.swift e AppRootView.swift NON toccati (S4b, atomo separato, bloccato in attesa della stesura ratificata).
 · **(a) 🚨 PUNTO (k) RISCRITTO — la direzione di V96 DECADE.** La decisione CD 18/07 (opzione (c)) stabilisce che **navigazione e transport sono separati**: uscendo dal metronomo il click NON si ferma MAI; lo ferma SOLO uno STOP esplicito (bottone nel metronomo, o MIDI Stop da pedaliera). Ragione dirimente: con Link Director uno stop è un evento di BANDA, non può essere il sottoprodotto di un «indietro». → Il prereq (k) nella forma «aggiungi uno stop alla navigazione interna» è **SUPERATO**; vietato installare `.onChange(of: page)` con stop, in nessuna forma (neanche inerte). → Al suo posto, il PREREQUISITO VERO: se l'audio SOPRAVVIVE alla navigazione, deve sopravvivere anche lo STATO che lo governa. Oggi `SetlistRunner` è `@StateObject` in `LiveRootView.swift:12-13` → muore al pop; `audioEngine` viene da `QBeatsApp` e sopravvive. Al rientro nascerebbe un runner FRESCO (canzone 1) col click già avanti = UI e clock divergenti sul palco. **DECISIONE MAURO 18/07 (ratificata): la proprietà del runner SALE** — il runner sopravvive alla navigazione interna e muore SOLO all'uscita da Q-Live. Atterra in **S4L**, NON in S4. In S4 il problema è MUTO (metronomo irraggiungibile dopo il flip S4b → S6).
 · **(b) §0/§7 — CLAIM LINK SORGENTATO A HEAD E CORRETTO** (supersede reperto (l) di V96, che restava «da riancorare»). Fonte terza = header Ableton VENDORED nel repo `Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h`. Catena a HEAD f8276f6: `link_engine_stop` (`LinkEngine.mm:485-496`) fa `ABLLinkSetIsPlaying(state,false,…)` + `ABLLinkCommitAppSessionState`; l'header dice (`:230-236`) che il commit «will be communicated to other peers in the session», MA (`:18-20`) «only shared with other peers when start/stop synchronization is enabled», e (`:75-82`) tale abilitazione è «only controllable by the USER via the Link settings dialog… not controllable programmatically». → **CORREZIONE del claim V96**: `ABLLinkStartStopSyncSupported: true` (`project.yml:19`) NON attiva la propagazione — **PERMETTE ALL'UTENTE** di attivarla dal dialog Link, ed è una scelta **PER-PEER**. Conseguenza operativa: l'effetto-banda (i Follower si fermano su uno stop del leader) esiste SOLO a configurazione utente accesa, sui device coinvolti. La conclusione operativa del §0 non cambia: lo stop non deve essere il sottoprodotto spurio di altro — ora RAFFORZATA dalla decisione CD. Interruzione iOS (telefonata) INVARIATA: `AudioEngine.swift:2676-2677` non chiama `link_engine_stop` → NON propaga (righe identiche a HEAD, riverificate). Il reperto (l) passa da «da riancorare» a **FATTO OPERATIVO sorgentato**.
 · **(c) RULING D1-SPLIT (per S4b).** Si installa: `page` + `switch page` + `navigate(to:)` + il COMMENTO DI GUARDIA con la decisione CD 18/07 (incisione della ratifica dove un futuro lettore la cablerebbe per errore — NON uno stop commentato). NON si installa `.onChange(of: page)` con stop (dead code che ESEGUE una politica vietata: E3 al contrario). NON si installa `previousPage` (unico consumatore era l'handler di stop = stato morto senza lettore; si aggiungerà col suo lettore quando servirà, presumibilmente S6). Vincolo tecnico invariato: `QLivePage` case-only (Equatable auto-sintetizzato, come `Screen`); il payload sta in `@State` separato, mai nell'enum.
 · **(d) MODELLO RATIFICATO «sessione ≡ stanza».** La navigazione INTERNA di Q-Live NON chiude la sessione live (runner + click); l'uscita dalla STANZA la chiude. Con questo modello il canonico `AppRootView.swift:61-68` (stop all'uscita da `.qLive`) e la decisione CD convivono SENZA contraddizione: il canonico non è «stop-da-navigazione», è fine-sessione al bordo-stanza. (Resta la questione di sicurezza sull'uscita-stanza col click attivo: vedi BUGS v39 + LIBRO v36 punto (3) — direzione CD (iii) ratificata, freeze del disegno atteso.)
 · **(e) VINCOLO TECNICO S4L da incidere.** Un `ObservableObject` ANNIDATO dentro un altro NON propaga: `QLiveSession.@Published runner` notifica solo APPARIZIONE/SCOMPARSA del runner, NON i suoi cambi interni (canzone/sezione/BPM). I figli devono osservare **IL RUNNER** (`@ObservedObject`/`@EnvironmentObject` sul runner), NON la sessione — pena UI metronomo CONGELATA che sembrerebbe un bug del DSP. Da scrivere come VINCOLO nella scheda ⟦S4L⟧ alla riscrittura SCALETTA (ratifica referee), insieme all'emendamento esplicito dell'invariante Nodo A «renderizza LiveRootView, MAI LiveView diretto» (scopo preservato — mai LiveView senza runner iniettato, garantito dal gate `if let runner`; lettera cambiata).
 · **(f) RETTIFICA — `qb_fixB` NON era un errore di memoria** (vedi marcatore ⚠️ inline alla riga d'origine dell'errore, nel corpo Supersede V96→V95). È un worktree REALE del repo LIVE: verificato 18/07 `git worktree list` → `C:\Users\BULLFROG\qb_fixB` branch `test/bug2b-test7-fixtures @ add556f`. L'errore riguardava SOLO il gruppo STALE, che è **`qb_fixA` su `qb468clone`**. La nota di V96 («NB: corregge il mio handoff 14/07 che parlava di qb_fixB») correggeva TROPPO LARGO: cancellava anche un dato giusto. `qb_fixB` resta il worktree con trigger-di-rimozione soddisfatto (§14, azione manuale Mauro); `qb468clone`+`qb_fixA` restano i cloni cancellabili.
 · **(g) SCALETTA — regime da decidere: NON è a copia singola.** Ne esistono DUE copie sullo STESSO disco E: con lo STESSO nome e contenuto DIVERGENTE: v2 corretta (Versione 2, 17/07, NODO A 🟢) in `FILE X CLAUDE.MD/HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md`; v1 STALE (Versione 1, 12/07) in `FILE X CLAUDE.MD/HANDOFF/REFEREE_SYNC_2026-07-13/SCALETTA_ATOMI_S6_2026-07-10.md`; ZERO copie in git. È una TRAPPOLA PER NOME-FILE. Registrato come DEBITO APERTO in §14 (vedi voce inline); la cancellazione della v1 è azione manuale di Mauro. (Al prossimo giro doc la SCALETTA va anche riscritta per S4L — punto (e) — e portata a regime doppia-copia C:+E: come BOX3/BOX5, ratifica referee.)
 · **(h) HEAD e stato:** campo di testa aggiornato a `f8276f6` (riga di testa sopra), **STALE BY-DESIGN**: non usarlo come puntatore; l'HEAD vero si verifica con `git log -1` a fonte.
 · Nient'altro cambiato nella sostanza rispetto a V96; il corpo di V96 (da «Supersede V95» in giù) è riportato sotto INVARIATO per continuità autoportante, SALVO i marcatori inline ⛔/✅/⚠️ (che NON riscrivono la storia: la marcano superata dove istruirebbe male — la catena Supersede È il versionamento di BOX3, non-git).
Supersede V95 (NODO A CHIUSO — Q-Live assorbita in `AppRootView.Screen.qLive`, modale UIKit ritirata, device-validato 17/07; E3 registrato come SUPERATO ma con una scoperta che sopravvive come prereq bloccante di S4):
 · §1 CANCELLI §6: **NODO A 🟢 CHIUSO, device-validato 17/07** — 3 atomi N0 `a2fb816` / N1a `beb9e08` / N1b `152445e` (master, CI verdi; ultima CI `29608514870`, «build in 3m58s»). Gate device B+C+A-cheap PASSATO (Mauro): C (uscita col click attivo → tace) · A-cheap (3-4 rientri a freddo, no crash) · B (import `.qbeats` da app File con Q-Live a schermo → sheet SOPRA Q-Live + 2 song di test ritrovate in Q-Stage›Songs = import a fondo). **Sblocca S4.** Shippato **E1+E2**, NON E3 (vedi punto (j)).
 · 🔴 CAVEAT GATE C (da NON perdere): `HomeRootView.swift:43 .onAppear { audioEngine.stop() }` è PRE-ESISTENTE e col flip ri-scatta a ogni ritorno in Home → su back e CANCEL lo stop è DOPPIAMENTE coperto. Il gate C prova la sicurezza di palco (il click tace) ma **NON isola** il nuovo handler `AppRootView.onChange(of: screen)` (le sonde GATE-NODOA di E2/E3 non sono mai state costruite — verificato a fonte). Discriminante vero = la prima uscita che NON passa da Home = RoomSwitchBar (S4/step 3). Fino ad allora il canonico è ratificato per costruzione, non provato in isolamento.
 · E2 (17/07, ratifica referee): `{ screen = .home }` vive SOLO in `AppRootView` (`Screen` è `private enum`); `QLiveRootView` possiede `onExit` e lo INOLTRA a `LiveRootView` (hookpoint unico riusato da S4 = Cond A). Specchio esatto di `QStageRootView`.
 · Lezione CRLF/LF + `.gitattributes` (creato 11/07; copre `HANDOFF/**` e `DESIGN/**`, NON il BUGS di root): i canonici tracciati esistono in due formati byte-diversi (CRLF sul disco di lavoro, LF nel blob git). Snapshot su E: dai BLOB git (`git show`), MAI Copy-Item dal disco. Formalizzato in **BOX5 V26** (invariante due-regimi). ⚠️ **STALE dal 2026-08-30.** Il commit `b962c48` estende `.gitattributes` con `-text` anche a `BUGS_QBEATS.md` e `LIBRO_MASTRO_QBEATS.md`: **da quella data disco e blob coincidono su entrambi, CR 0.** Verificato alla punta in `A331`. La riga resta come scritta — si marca, non si riscrive.
 · Fragilità future pipeline CI (warning, NON errori — il build gira): deprecazione Node.js 20 sui runner GitHub + tap Homebrew `aws/tap` non-trusted. Il giorno che GitHub toglie Node 20, master va rosso «da solo».
 · Lista COMMENTI-STALE da bonificare in S4L (solo commenti, zero impatto funzionale): `SetlistRunner.swift` cita `AudioEngine.swift:503` (guardia start reale `:859`) · `AudioEngine.swift:169` e `LiveView.swift:378` citano «~436-442» per il callback start/stop (reale `:524`) · `AudioEngine.swift:616-618` (deinit) attribuisce ad Apple docs che `engine.stop()` sia «blocking/sincrono» (le docs NON lo dichiarano) · `HomeRootView` header cita `LiveView.swift:82` (scaleFactor, spostata) · `LivePlaybackState.swift:16` e `TransportView.swift:46` citano «dismiss a Bivio» (falso post-N1b). Bonifica in UN giro quando si tocca quella zona.
 · §13 PROSSIMI STEP: NODO A rimosso (FATTO). Prossimo atomo reale = **S4** (Q-Live›Shows).
 · §14 DEBITI — triage cloni giugno: i 2 rami di giugno sono su origin con SHA IDENTICO al locale (backup remoto garantito), contenuto confluito in master via squash `ee0cbc0` (`git cherry` dà falso-negativo sugli squash). Cartelle locali `qb468clone` + `qb_fixA` CANCELLABILI in sicurezza (azione manuale Mauro); i rami su GitHub si CONSERVANO (traccia storica). ⚠️ Topologia = DUE cloni indipendenti, non worktree di uno solo; il live è `Desktop\ANTIGRAVITY\Q-BEATS`. (NB: corregge il mio handoff 14/07 che parlava di `qb_fixB`.) ⚠️ RETTIFICA V97 (f): questa nota correggeva TROPPO LARGO. `qb_fixB` è worktree REALE del repo LIVE (verificato 18/07 `git worktree list` → `qb_fixB @ add556f`, branch `test/bug2b-test7-fixtures`), NON un errore di memoria; l'errore era SOLO su `qb_fixA`/`qb468clone`.
 · Campo HEAD in testa → `152445e` (col caveat «strutturalmente stale by-design»).
 · **(j) E3 — SUPERATO, con una scoperta che SOPRAVVIVE.** E3 (14/07, ratificato referee+Mauro, vissuto SOLO in `HANDOFF_CC_2026-07-14_sera_NODOA.txt` §2.B, MAI entrato nel piano canonico) disponeva il RITIRO di E1 = TENERE `LiveView .onDisappear{ audioEngine.stop() }` come rete ridondante. **Verdetto referee 17/07: E3 SUPERATO, E1 resta; il codice spedito (`152445e`) è E1+E2.** Motivi: (1) la premessa di E3 («le sonde GATE-NODOA discriminano il gate → la rimozione non compra nulla») NON si è avverata — le sonde non esistono nel codice spedito (verificato a fonte CC 17/07) → la ragione R1 di E1 resta valida; (2) E3 stesso documenta la posta contraria (sparo spurio della rete col click attivo → `link_engine_stop` → stop propagato ai Follower = si ferma la BAND; `.onDisappear` è non-deterministico); (3) nessuna uscita scoperta nello stato spedito (back+CANCEL passano dal canonico) → nessuna emergenza. **LEZIONE DI PROCESSO (la più seria del giro): una ratifica che non atterra in un documento canonico NON esiste operativamente** — E3 era ratificato e abbiamo spedito il suo contrario senza saperlo, perché viveva in un handoff. Le ratifiche vanno in piano/LIBRO/BOX3, non negli handoff.
 · ⛔ SUPERATO da V97 (a) — CD 18/07: navigazione ≠ transport, NESSUNO stop sulla navigazione interna. NON eseguire quanto segue; tenuto SOLO come storia. Il prereq VERO di S4 è la proprietà del runner (V97 (a)), e atterra in S4L. ↓
 · **(k) 🚨 PREREQUISITO BLOCCANTE DI S4 (la scoperta di E3 che sopravvive).** `AppRootView.onChange(of: screen)` è **strutturalmente cieco alle uscite che NON cambiano `screen`**. Da S4 nasceranno uscite **intra-`.qLive`** (dal metronomo verso lista Shows/dettaglio: `screen` resta `.qLive`) — richiesta esplicita Mauro 17/07 («il back dal metronomo deve portare a Q-Live›Shows, non a Home»). Su quel percorso, oggi, **NESSUN meccanismo ferma l'audio**: il canonico non scatta e la rete `.onDisappear` è stata rimossa da E1 → **il click continuerebbe a suonare uscendo dal metronomo, sul palco.** Direzione ratificata (referee 17/07): NON resuscitare `.onDisappear` (non-deterministico + posta band-stop, punto (j)); mettere lo stop al **punto di mutazione della navigazione INTERNA di Q-Live** — stesso principio del canonico, un livello sotto, deterministico. **Da progettare DENTRO S4, non dopo.**
 · ✅ CHIUSO da V97 (b) — claim Link sorgentato a `ABLLink.h` e CORRETTO (il flag PERMETTE l'attivazione utente, non attiva; scelta per-peer). Il testo sotto = storia del reperto. ↓
 · **(l) REPERTO DA RIANCORARE (non ancora fatto operativo).** E3 dichiara [V] che uno `stop()` con `isRunning==true` supera la guardia e chiama `link_engine_stop` → stop propagato ai Follower (fonti: `AudioEngine.swift` guardia `:1638`→`:1645` @ `872dd5b`; `project.yml:19 ABLLinkStartStopSyncSupported: true`), mentre l'interruzione iOS (chiamata) è ingegnerizzata per NON notificare Link (`AudioEngine.swift:2676-2677` @ `872dd5b`). Fonti a `872dd5b` (commit vecchio) → §7: **da RIANCORARE a HEAD prima di trattarlo come fatto operativo.** Reperto, non fatto chiuso.
Nient'altro cambiato nella sostanza rispetto a V95; il corpo di V95 (da «Supersede V94» in giù) è riportato sotto INVARIATO per continuità autoportante, SALVO §1 (riga Nodo A/S4) e §13 (prossimo atomo) aggiornati nel corpo per coerenza con questo blocco.

Supersede V94 (S3 CHIUSO — primo atomo §6 device-validato in assoluto; 5 scoperte operative registrate; debiti riconciliati):
 · §1 CANCELLI §6: S3 passa da «pronto, NON aperto» a 🟢 **CHIUSO, device-validato 14/07** — commit `c77d69f` (master, fast-forward da `bench/s3-gate`, zero merge-commit). Gate 4 tocchi PASSATO su iPhone reale (build #564). Sblocca S5.
 · §8 REGISTRO RESI: resi 1/3/5 chiusi — riclassificati (vedi scoperta 🔴3 sotto): 1 è device-testabile (chiuso su device), 3 e 5 NON lo sono per costruzione (chiusi contro contratto, verbatim codice↔freeze).
 · §12 REGOLE DI PROCESSO: BRANCH FIAMMIFERO ora ha un track record reale a 2 cicli completi (gate FAIL→hitfix→ri-gate PASS). Nuova sotto-sezione «SCOPERTE GATE S3 (14/07)» — 5 lezioni operative, 3 correggono assunti tenuti per giorni.
 · §13 PROSSIMI STEP: S3/gate rimossi (fatto). S5 tecnicamente sbloccato ma resta dietro Nodo A→S4→S4L nell'ordine SCALETTA sez.C — non è il prossimo atomo. Nodo A resta il prossimo atomo reale, prerequisiti invariati.
 · Nuova §14 DEBITI APERTI — registro consolidato (era sparso tra §13 e note sparse): B1 torna a 12 (bench/s3-gate cancellato, era temporaneo per costruzione) · 4 file memoria CC orfani trovano casa qui · BOX5 non-autoportante RICONCILIATO (criteri dichiarati; le stime precedenti NON sono comparabili — vedi sotto) · worktree qb_fixB (trigger di rimozione ora soddisfatto, rimozione non eseguita in questo turno) · scaleFactor iPad, ancore nude NODO A/S4/S4L/S5, TD import-validation, TD-1, tab-bar SF Symbols — tutti invariati, con fonte.
 · Nuova §15: 5 cose per CD (le 4 note + 1 nuova: fascia di sistema iOS sul bordo alto).
Nient'altro cambiato nella sostanza rispetto a V94; tutto il corpo storico (§2-§7, §9-§11) è riportato INVARIATO sotto per continuità autoportante (stesso criterio con cui V94 riportava V93/V92/V91).

Supersede V93 (doc-only, 1 aggiunta — registrazione debito, esito accertamento A/B/C):
 · §13 nuovo punto: DEBITO scaleFactor iPad (QStageRootView senza GeometryReader alla
   radice; atomi §6 con .font in pt fissi). Da chiudere prima di test/rilascio iPad.
   NON blocca S3. Verdetto referee su accertamento sha 3c1a21a0… ([A] gap confermato).
Nient'altro cambiato dal contenuto di V93.
Supersede V92 (doc-only, 3 correzioni — ratifica referee della SCALETTA-S3 ricevuta 13/07):
 (1) rimosso il blocco «SCALETTA PERICOLOSA» (§10 svuotato in nota di ratifica; puliti i
     4 rimandi collegati in testa/§1/§9/§13). La scaletta è stata riscritta il 12/07 dal
     contratto ratificato e RATIFICATA dal referee il 13/07 → S3 può essere guidato.
 (2) corretto l'auto-riferimento della riga «mirror di consegna»: diceva «QUESTO BOX3 V91»
     dentro un file che si chiamava V92 (refuso di copia) → ora «V93».
 (3) aggiunto ai prossimi step (§13) il worktree secondario qb_fixB trovato in R1 (residuo
     storico, NON fiammifero §6, rimozione dopo il gate device S3) e il debito «ancore-codice
     stale negli atomi futuri» (bonifica prima del NODO A).
Nient'altro cambiato dal contenuto di V92.
Supersede V91 (correzione R7, 3 righe — ironia: V91 violava la SUA STESSA regola §7 punto 6
«ancorare a HEAD, MAI a un commit storico»). Tre citazioni `file.swift @ commit-storico`
riancorate a HEAD `6fca624`, di cui 2 puntavano a versioni SUPERATE del file: la più grave era
`RoomSwitchBar.swift @ 87a8280`, che rimandava alla versione PRE-S2e col commento «APERTO PER
CD, non deciso» — la trappola che S2e ha appena RIMOSSO — cioè il puntatore alla bugia, dentro
il documento che ratifica R7. Simboli verificati presenti a HEAD PRIMA di riancorare
(`pill`/`hitExpansion` in RoomSwitchBar · `QBeatsStore`/`save` · `.cta.quiet`/`GoToQStageCTA`
in QLiveEmptyStates). Nient'altro cambiato dal contenuto di V91.
V91 a sua volta superava V90 (fermo a HEAD `04df53a`, quindi stale su tutta la catena
committata del pomeriggio). Cosa è cambiato dalla V90, tutto verificato a fonte (`git log`, non
sul prompt): la catena di oggi è CHIUSA in git e CI-verde —
  `9994bc0` freeze CD in git · `04df53a` LIBRO v30 (9 ratifiche CD Q7/Q9-Q16) ·
  `e9d7754` LIBRO v31 (R7 anti-cascata + fix Sez.5) · `7550476` S2e (allineamento
  commenti, 3 file) · `ab6b553` S2d (EmptyStateKit, move puro) · `6fca624` BUGS v35
  (mini-TD emptystatekit).
Le cose che in V90 erano "IN CORSO / bozza / proposto" sono ORA FATTE:
  · LIBRO v31 + R7 → COMMITTATO (`e9d7754`), non più "in attesa dei due cancelli";
  · S2e → COMMITTATO (`7550476`); ha anche CHIUSO il "RESTA APERTO" dei commenti Swift;
  · S2d → ESEGUITO (`ab6b553`), non più "proposto";
  · BUGS v35 → COMMITTATO (`6fca624`) + propagato a tutti i target E:.
NOVITÀ di questo giro, oltre agli aggiornamenti di stato:
  · nuova regola «PUSHATO ≠ PROPAGATO» (§7, fratello della regola due-sessioni);
  · SCALETTA_ATOMI_S6 riscritta su S3 (12/07) e RATIFICATA dal referee (13/07); ora
    versionata internamente («Versione: 1»). Non più "pericolosa" — vedi §10.
Questo documento si legge DA SOLO: zero rimandi a V91/V90 per contenuto sostanziale.
Untracked: `ARCHIVIO.MD/16_05_2026/BOX3_V62_16_05_2026.md` resta l'ultima versione BOX3
tracciata in git (V63 in poi mai tracciata) — fatto stabile da V89, non ri-verificato
qui perché nulla di oggi lo tocca. Zero sha256 incisi qui dentro (R7). Zero codice: solo stato.

════════════════════════════════════════════════════════════════════
1) CANCELLI §6 — STATO VIVO
════════════════════════════════════════════════════════════════════
· S0 (QLiveTheme) — 🟢 CHIUSO. `995a3bf`.
· S1 (RoomSwitchBar) — 🟡 CI-verde, componente ORA modificato dal gate-fix S3 (vedi S3 sotto) — il device-test di S1 in isolamento non è mai stato rifatto, ma la sua unica superficie a schermo (Q-Stage header) È stata device-validata via S3. `87a8280` (storico) → sostanza corrente in `c77d69f`.
· S2F (MetroFAB) — 🟡 CI-verde, NON chiuso device. `f91533f`.
· S2 (QLiveEmptyStates, corpo base) — 🟡 CI-verde, NON chiuso device. `ed11f65`.
· S2b (rework CD-Q9/CD-Q10) — 🟡 CI-verde, NON chiuso device. `8d7c7d1`.
· S2c (correzione nome + pulizia riferimenti) — 🟡 CI-verde, NON chiuso device. `9bb4ef6`.
· S2e (allineamento commenti: R7 path@commit + CD-Q7/Q8 risolte + gate reali) — 🟡 CI-verde, NON chiuso device. `7550476`.
· S2d (estrazione EmptyStateKit, move puro) — 🟡 CI-verde come commit (`ab6b553`); componente condiviso, la SUA unica superficie a schermo in questo periodo (badge/lineSpacing empty-state Q13) è stata device-validata via S3 (vedi resi 3/5, §8).
· **S3 (Shows list + sort sheet) — 🟢 CHIUSO, DEVICE-VALIDATO 14/07.** S3 = DUE commit su
  master (catena lineare, zero merge): `36775a4` (bulk — ShowsListView + QBeatsStore sort +
  innesto QStageRootView, +583/−4) + `c77d69f` (gate-fix hit-test, tip, +63/−33). **PRIMO
  ATOMO §6 CHIUSO TRAMITE UN GATE DEVICE REALE.** (S0 è 🟢 CHIUSO ma è un enum di token puri,
  chiuso senza gate device — niente da testare a schermo; S3 è il primo a passare un gate
  device vero e proprio.)
  Gate 4 tocchi (iPhone reale, build #564, filtro Console `GATE-S3`):
    [1] centro Q-Live → log presente + dimming visivo. PASS (sanity).
    [2] 8-10pt sopra il bordo → NON testabile pulito: iOS intercetta i tocchi vicino alla
        fascia di sistema in alto. Non un difetto app. Reso superfluo dal [3] (vedi sotto).
    [3] 8-10pt sotto il bordo, fuori dal riquadro visibile → log presente. **PASS, PROVA
        DECISIVA**: al primo gate (stesso giorno, tentativo precedente) questo tocco era
        MORTO. L'espansione è UNA sola `.padding(.vertical: hitExpansion)` simmetrica
        (sopra E sotto insieme): se sotto vive, sopra vive per costruzione — non serve
        un secondo campione per il lato che iOS non lascia testare pulito.
    [4] bordo destro di Q-Stage (pill attiva) → nessun log. PASS, nessuna regressione.
  **CAUSA REALE del primo fallimento (verificata a fonte, non il sospetto originario):**
  l'espansione dell'hit-area (pad→contentShape→pad-negativo) viveva FUORI dal `Button`,
  applicata al suo wrapper — il gesto riconosciuto dal `Button` copriva SOLO il contenuto
  interno (34pt), non il tappeto aggiunto fuori. Il `.clipShape` del container (sospettato
  #1 storico, §8 sotto) non è escluso come secondo strato possibile, ma il tocco moriva
  già prima di arrivarci.
  **FIX** (`RoomSwitchBar.swift`, simboli `segment`/`pill`): (1) l'espansione ora vive
  DENTRO la label del `Button` → il gesto copre davvero i 54pt reali; (2) il chrome del
  container (`segment`) non usa più `.clipShape` — reso via `.background` shape-fill
  (fill+stroke sulla stessa `RoundedRectangle`), eliminando ANCHE il sospettato #1 per
  costruzione, non perché scagionato da una prova diretta; (3) zero padding negativo
  residuo — il `Button` è alto 54pt reali, non più un layout-34-espanso-e-poi-contratto.
  Resa visiva bit-esatta invariata (stessa geometria, stessi colori — verificato via i
  conti dichiarati nel diff, non un'assunzione).
  **SBLOCCA S5** (CD-Q8, `.seg-mini`): la tecnica pad→contentShape-dentro-la-label è ora
  provata su device reale, non più solo in teoria. Resta comunque DIETRO Nodo A→S4→S4L
  nell'ordine SCALETTA sez.C — questo NON rende S5 il prossimo atomo (§13/§14).
  Diff ratificato: `S3_HITFIX_DIFF_2026-07-14.txt`, sha `8d34ffaf2c4365a5b816c69917aab0cf6bee7be82d5c32894770de8d1d53cfff`.
· **NODO A (spine navigazione) — 🟢 CHIUSO, device-validato 17/07** — N0 `a2fb816` / N1a `beb9e08` / N1b `152445e`, CI verdi, gate B+C+A-cheap PASS; shippato E1+E2. ⚠️ Caveat gate C + prereq bloccante S4 (uscite intra-`.qLive`) nel blocco «Supersede V95» in testa, punti (k)/(j). ⛔ NB V97: (k) è SUPERATO (a) — il prereq VERO di S4 è la proprietà del runner (S4L), NON uno stop sulla navigazione; (j) resta storia valida.
· S4 / S4L / S5 / S6 — non aperti.
· «CI-verde ≠ CHIUSO»: chiuso = solo dopo test su device confermato da Mauro. **S3 è il
  primo atomo di §6 a soddisfare questa condizione per intero.**
· Ordine numerico degli atomi: S0·S1·S2F·S2·S2b·S2c·S2e·S2d·**S3** = 9 atomi committati.
  Ripartizione ESATTA dello stato (evitando di appiattire S0 sugli altri): **S0** = 🟢 CHIUSO
  ma senza gate device (enum di token puri, niente a schermo) · **S1·S2F·S2·S2b·S2c·S2e·S2d**
  = 7 atomi 🟡 CI-verdi, NON device-chiusi · **S3** = 🟢 device-chiuso via gate reale (14/07).
  Quindi S3 è il primo atomo §6 a passare un GATE DEVICE; la validazione a schermo dei 7
  CI-verdi resta indiretta, solo per le porzioni che S3 monta (RoomSwitchBar/S1 come header
  Q-Stage; EmptyStateKit/S2d come badge/lineSpacing di Q13 — non per intero).

════════════════════════════════════════════════════════════════════
2) S2b + S2c — cosa è cambiato e perché
════════════════════════════════════════════════════════════════════
**S2b** (`8d7c7d1`): rework CD-Q9/CD-Q10 — colore CTA `--text3`→`--text2`, copy
N-agnostica per `NoPlayableSongsEmptyState`, `unavailableCount` rimosso dal template.

**S2c** (`9bb4ef6`): CORREZIONE DI UN ERRORE DEL REFEREE, non un secondo giro di
design. Il referee aveva ratificato S2b sulla PROSA di CD invece che sull'HTML del
freeze (riserva dichiarata e poi ignorata — violazione §7 da parte del referee, non
di CC). S2b aveva scritto la classe CSS `.cta.ghost` — nome SBAGLIATO. Il nome vero,
verificato ora a fonte nel freeze (`DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html @
9994bc0`, selettore `.cta.quiet`), è **`.cta.quiet`**:
```
.cta.quiet{background:rgba(255,255,255,0.04); border:1px solid var(--line); color:var(--text2);}
```
S2c ha anche eliminato 17 riferimenti-a-riga verso il freeze e 2 sha256 incisi nel
codice sorgente (violazione della regola ANTI-CASCATA, sotto).

**VOCABOLARIO CD RATIFICATO** (necessario per ogni atomo successivo):
- `.dead` = disabilitato, `opacity:var(--disabled)` → es. `.startbtn.dead`.
- `.quiet` = navigazione secondaria ATTIVA, stile neutro solido → `.cta.quiet`
  ("Go to Q-Stage"). Verificato: **oggi in codice**, `QLiveEmptyStates.swift` (path
  attuale sotto `ios_app/QBeats/UI/QLive/`) `@ 6fca624`, selettore `.cta.quiet` (in
  `GoToQStageCTA`, rimasto in questo file dopo S2d).
- `.ghost` = CTA di CREAZIONE attiva, blu tratteggiato — usato per "Create in Songs",
  FUORI dal perimetro di questo freeze. Non confondere con `.quiet`.

**LEZIONE:** si cabla contro il CONTRATTO (l'HTML del freeze), mai contro una chat
o una prosa riassuntiva — anche quando la prosa viene dal referee.

════════════════════════════════════════════════════════════════════
3) DECISIONI CD — Q7–Q16, 10 VOCI (Q8 con riserva tecnica, le altre 9 RATIFICATE)
════════════════════════════════════════════════════════════════════
**Q7** — «+» OMESSO nell'header Q-Stage›Shows finché §8 (creazione show) non arriva.
Header Q-Stage = stesso componente `.roombar.center`/`.roomseg` di Q-Live, IDENTICO.
→ `RoomSwitchBar` non si tocca nel LAYOUT. La crepa `showsPlus:true` ipotizzata per la futura
scaletta Shows è MORTA: da non implementare.

**Q8** — hit-area di `.seg-mini` (navbar sotto-schermata, es. show detail) deve
essere ≥44pt anche se il chrome visibile resta 30pt. RATIFICATA nella sostanza.
⚠️ TECNICA PROPOSTA DA CD RESPINTA (`minHeight:44` sulla cella farebbe crescere
anche sfondo/bordo/clip → pill 44pt VISIBILI, che contraddice l'obiettivo di CD
stesso). Tecnica corretta = pad→contentShape (dentro la label, GATE-FIX 14/07) →
**PROVATA su device dal gate S3** (`ios_app/QBeats/UI/Components/RoomSwitchBar.swift`,
simbolo `pill`, variabile `hitExpansion`). 🔓 **SBLOCCATA dal gate device S3** (14/07):
non più gattata — la tecnica ristrutturata ha superato il gate su `.full`. Implementazione
su `.segMini` resta comunque lavoro di S5, dietro Nodo A→S4→S4L nell'ordine.

**Q9** — `.cta` ("Go to Q-Stage", Frame E) = navigazione ATTIVA, non disabilitata →
classe `.cta.quiet`, testo `--text2`. FATTO (S2b + correzione nome in S2c).

**Q10** — copy di `NoPlayableSongsEmptyState` resa N-agnostica (nessun ramo
singolare/plurale, l'app non è localizzata). FATTO (S2b).

**Q11** — `.sortbtn` DEFINITO: criteri **Name (A–Z)** [default] e **Concert date**;
bottom sheet «Sort shows», selezione singola + toggle Asc/Desc; default = Name A–Z
Ascending; `.sortbtn.active` colore ambra quando l'ordinamento corrente ≠ default.
**FATTO e CHIUSO device (S3, 14/07).**

**Q12** — copy plurale per Q-Stage Shows: contatore show `.cnt` → «1 show» / «{n}
shows» (incluso il caso «0 shows»); conteggio canzoni `.mt` → «1 song» / «{n}
songs»; suffisso « · {m} min» presente SOLO se durata > 0 — a durata 0 sparisce
ANCHE il separatore «·», non solo il numero. **FATTO (S3).** ⚠️ Punto per CD invariato
(§15 sotto): il conteggio songs include gli show orfani, la durata li esclude.

**Q13** — Q-Stage Shows a lista vuota (zero show): empty-state DEDICATO. Badge
`.eic.dim`; titolo «No shows yet»; corpo «Shows line up your songs for a gig, in
the order you'll play them.»; NESSUNA CTA (a differenza del Frame E di Q-Live);
`.searchrow` OMESSA; tab bar resta visibile; header count `.scrhead` resta
visibile e mostra «0 shows». **FATTO e CHIUSO device (S3, 14/07)** — badge e
lineSpacing verificati verbatim contro il contratto (resi 3/5, §8).

**Q14** — corretta una copy impossibile: la stringa "Shows without a date go last"
presupponeva show senza data. `Setlist.date` (verificato a fonte,
`ios_app/QBeats/Models/Setlist.swift`, simbolo `date`, tipo `Date` NON opzionale
— nessuna sentinella, `makeDefault()` valorizza sempre con `Date()`) rende
impossibile uno show senza data. Nuova copy per il criterio "Concert date":
«Chronological». **FATTO (S3).**

**Q15** — EREDITARIETÀ CONFERMATA: Q-Live SUBISCE l'ordinamento deciso in Q-Stage
in sola lettura — nessun `.sortbtn` in Q-Live. ⚠️ Questa regola era GIÀ scritta nel
tokbox `RoomSwitchBar` §1 del freeze originale e nessuno l'aveva letta fino ad ora.
Conseguenza architetturale: l'ordinamento DEVE vivere in uno stato CONDIVISO tra
Q-Stage e Q-Live, non locale a una singola schermata (vedi §4, S3-PRE). **FATTO (S3):
ordinamento in `QBeatsStore`, search resta locale (Q15 vincola solo l'ordine).**

**Q16** — l'ordinamento si RESETTA a ogni riavvio dell'app. Nessuna scrittura su
disco. Il pallino ambra su `.sortbtn.active` comunica «ordinamento di questa
sessione», non una promessa che persiste tra sessioni. **FATTO (S3).**

**STRINGHE VERBATIM DELLO SHEET** (contrattuali per S3): «Sort shows» ·
«Name (A–Z)» / «Alphabetical · default» · «Concert date» / «Chronological» ·
«Ascending» / «Descending».

════════════════════════════════════════════════════════════════════
4) RISULTATI S3-PRE (verificati a fonte all'epoca, ORA implementati e device-chiusi)
════════════════════════════════════════════════════════════════════
- `QBeatsStore` (`ios_app/QBeats/Store/QBeatsStore.swift`) è
  `@MainActor final class QBeatsStore: ObservableObject`, singleton `static let
  shared`, `private init() {}`. Q-Stage e Q-Live condividono la STESSA istanza per
  costruzione. `save()` (simbolo `save`, `async throws`) serializza a mano 3 array
  (`songs`, `setlists`, `backtracks`) chiamando `coordinatedWrite` tre volte, una
  per file. Una `@Published` che resta FUORI da `save()`/`load()` è quindi
  volatile per costruzione, non per convenzione.
  → **IMPLEMENTATO E DEVICE-CHIUSO (S3):** l'ordinamento vive in `QBeatsStore` come
    proprietà `@Published` VOLATILE, assente da `save()`/`load()`. Zero disco
    (coerente con Q16), zero passaggio da `AppRootView`. Q-Live lo rileggerà da
    `.shared` quando esisterà (coerente con Q15).
  → DEBITO DICHIARATO (non nascosto, invariato): tenere stato di presentazione
    (l'ordinamento di una lista) dentro uno store di dati persistenti è un lieve
    odore architetturale. Accettato: l'alternativa — un ViewModel condiviso
    dedicato — costa più superficie per un guadagno marginale a questa scala.
- Token per il sort sheet: **5 su 6** esistevano già in `QStageKit.swift` (path
  `ios_app/QBeats/UI/QStage/QStageKit.swift` — NON esiste un file `QStageTheme.swift`
  separato, la definizione vive dentro `QStageKit.swift`) — superficie/bordo/testo
  secondario/colore attivo/opacity disabilitato. Il gradiente di sfondo del foglio
  (`linear-gradient(180deg,#171d3c,#0f1329)`) è stato copiato INLINE nel componente
  del sort sheet (S3), NON promosso a token strutturale S0 (usato una sola volta;
  promuoverlo avrebbe riaperto il cancello S0, già chiuso).

════════════════════════════════════════════════════════════════════
5) S2e + S2d — cosa hanno chiuso (ENTRAMBI COMMITTATI, CI-verdi)
════════════════════════════════════════════════════════════════════
**S2e** (`7550476`) — allineamento commenti su `RoomSwitchBar`/`MetroFAB`/
`QLiveEmptyStates`. ZERO codice eseguibile (verificato a macchina: nessuna riga +/−
non-commento). Cosa ha chiuso:
· sha incisi (`b23dfc78…`) e riferimenti-a-riga verso il freeze → RIMOSSI (violavano R7);
  ora si cita il contratto vivo per selettore, `DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html
  @ 9994bc0`. Questo CHIUDE il "RESTA APERTO" dei commenti Swift che V90 segnalava nella
  sua sezione FREEZE (ora §11 qui).
· CD-Q7 e CD-Q8: i commenti dicevano ancora «APERTO PER CD» su domande RISOLTE → riscritti
  con la decisione ratificata.
· 🔴 IL GATE FALSO — la scoperta di S2e, contro-verificata a fonte (workflow adversariale
  2 agenti): `MetroFAB` e `QLiveEmptyStates` PROMETTEVANO «gate device S3». FALSO.
  `MetroFAB(onTap:)` è istanziato in UN SOLO posto (`NoShowsToPlayEmptyState`, Frame Ⓔ =
  Q-LIVE), e Q-Live non esiste fino a S4. L'unico empty-state che S3 monta è Q13 «No shows
  yet» (Q-STAGE), che per decisione CD NON ha MetroFAB. → Chi arrivava al gate S3 cercando
  l'ombra del MetroFAB non l'avrebbe trovata. Gate REALI ora scritti NEL CODICE: MetroFAB→S4 ·
  subview Ⓕ/Ⓖ→S4/S5 · componenti condivisi (layout/badge/icona Ⓔ)→S3 via Q13, dopo S2d.

**S2d** (`ab6b553`) — estrazione `EmptyStateLayout`/`EmptyIconBadge`/`NoShowsIconShape`
(tre struct, prima `private` in `QLiveEmptyStates.swift`) → nuovo file condiviso
`ios_app/QBeats/UI/Components/EmptyStateKit.swift`, visibilità `private`→`internal`.
MOVE PURO provato BYTE-ESATTO: 58 righe di codice rimosse da QLiveEmptyStates = 58 presenti
in EmptyStateKit (diff dei corpi vuoto, normalizzando `private`); zero codice aggiunto in
QLiveEmptyStates. Fiammifero CI verde (run `29202172911`, QB_DIAG_SPY spento), teardown a
3 prove (master invariato, solo i 2 file in stage, branch assente in `-a` e `-r`).
→ Q13 di Q-Stage ha riusato quei 3 blocchi (S3) senza dipendere da un file "QLive".
→ Debito emerso, registrato in BUGS v35 §1.3 `TD-emptystatekit-theme-dep` (🔵, pre-esistente):
  `EmptyStateLayout` usa `QStageTheme.text3` — un "condiviso" dipende da un tema di stanza.
  NON introdotto dal move (il colore c'era già a `7550476`).

⚠️ **TRAPPOLA CONFERMATA A FONTE (conservata da V90):** il freeze ha due glifi "3 linee
orizzontali" quasi identici ma DIVERSI, verificati byte-per-byte in
`DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html @ 9994bc0`:
- badge empty-state (selettore `.eic.dim`, usato 2 volte nel freeze): path
  `M4 6h16M4 12h16M4 18h9`, `stroke-width="1.7"` — questo è `NoShowsIconShape`
  in codice oggi.
- icona tab bar "Shows" (selettore `.tabbar .tb.on`, usata 2 volte): path
  `M4 6h16M4 12h16M4 18h10`, `stroke-width="1.8"` — NON ancora in codice. **CONFERMATO
  ancora vero al 14/07 (grep esaustivo `.swift` di tutto il repo): esiste UNA SOLA
  `struct NoShowsIconShape`; la variante h10 non è mai stata costruita.** La tab bar
  Q-Stage in S3 usa SF Symbols nativi (`systemImage:"rectangle.stack"`), NON questo
  glifo — la trappola è MUTA per S3 (§15 punto 2 per CD, invariato).
Differiscono di 1 solo carattere nel path (`h9` vs `h10`) e 0.1 nello stroke.
Chi implementasse la tab bar copiando/riusando `NoShowsIconShape` per risparmiare
userebbe il glifo sbagliato senza che nulla lo segnali (compila, gira, sembra
giusto). Vincolo per chi costruirà l'icona reale della tab bar Q-Stage (fuori
scope S3): NON riusare `NoShowsIconShape` — sono due Shape distinte per un motivo.
La nota è ANCHE nel codice, sul simbolo `NoShowsIconShape` in `EmptyStateKit.swift`.

════════════════════════════════════════════════════════════════════
6) TD#17 — stato REALE (V87 e l'handoff erano stale di sei settimane)
════════════════════════════════════════════════════════════════════
V87 e l'handoff 11/07 dicevano: «🚨 BLOCCANTE palco, fermo sull'acquisto dello
sniffer». Verificato ora in `BUGS_QBEATS.md` (voce "TD #17", aggiornata da ultimo
22/06): questo è **FALSO e superato da sei settimane**. Stato reale:
- TD#17 = 🟠 **OPEN MEDIA**, non più bloccante operativo.
- ROOT CAUSE CIRCOSCRITTA (device + sniffer, 22/06): non il roaming in generale —
  il router **H388X** specificamente non fa transitare il multicast di Ableton
  Link tra le sue due bande radio. Il **VR2800** (router usato dal vivo) è
  PULITO: cross-banda statico stabile 10+ minuti, confermato su device.
- Lo sniffer citato come "da comprare" era GIÀ COSTRUITO E VALIDATO da tempo
  (cattura eth0 cablata + IGMP join via `socat`).
- Durante un drop di peer, il Follower CONTINUA A SUONARE: free-run misurato a
  −11 ms su 16,6 s senza peer (inudibile). Il danno è SOLO FINALE — lo STOP del
  Direttore non si propaga al Follower, che finisce la sua setlist da solo
  (~1,5 s dopo) = desync di fine show, non un fermo del concerto.
- Re-join automatico osservato ≈10 minuti nel caso peggiore; uscire e rientrare
  dalla vista Direttore ri-forma il peer ALL'ISTANTE (device-confermato 11/06).

→ **Il referee è caduto in questo stesso errore l'11/07**: ha costruito
un'analisi intera su queste righe morte di V87/handoff, senza aprire
`BUGS_QBEATS.md` che aveva a disposizione — violazione §7 da parte del referee.
Segnalato qui perché è un pattern (vedi anche §2 sopra) che può ripetersi.

**`TD-peer-reconnect-button`** (bottone di riaggancio manuale in Q-Live) = voce
BUGS v34, commit `f2ce9cf`, pubblico e pushato 11/07 sera. GIÀ FATTO, ratificato
da Mauro — non riaprire. Il ticket, verificato ora a fonte, contiene GIÀ per
intero il fatto che il metronomo continua a suonare durante il drop e che lo
scopo del bottone è "ricucire PRIMA che arrivi lo STOP" — non manca nulla su
questo punto, nessuna aggiunta necessaria al prossimo tocco di BUGS.

════════════════════════════════════════════════════════════════════
7) REGOLA — due sessioni CC sullo stesso repository
════════════════════════════════════════════════════════════════════
L'11/07 un commit (`f2ce9cf`) è comparso sul repository da un'altra sessione CC
mentre una sessione diversa lavorava in parallelo. È stato individuato SOLO
perché quella sessione ha eseguito un `git fetch` esplicito invece di fidarsi
della cache locale — senza quel fetch, avrebbe scritto un documento di stato con
un HEAD dichiarato FALSO (indietro di un commit reale già pubblico).
Regola, da applicare sempre d'ora in poi:
1. ogni sessione CC apre dichiarando `git fetch` eseguito, poi HEAD locale e
   `origin/master` SEPARATAMENTE — mai un "HEAD" generico senza aver confrontato
   i due;
2. nessun commit va creato senza aver prima verificato che `origin/master` non
   sia già avanti rispetto al proprio HEAD locale;
3. un commit locale non ancora pushato è uno STATO SOSPESO: va dichiarato come
   tale in ogni handoff/BOX3, mai descritto come "fatto" finché non è su origin.

🔴 REGOLA — «PUSHATO ≠ PROPAGATO» (fratello di questa, alla CHIUSURA invece che
all'apertura). Scoperta 13/07: il commit `f2ce9cf` (BUGS v34, sessione parallela) aveva
pushato ma SALTATO la propagazione ai mirror E:. Git era a v34, ma tutti e 3 i target E:
(2 mirror vivi + snapshot numerato) fermi a v33, per un giorno intero, senza che nessuno
se ne accorgesse. La regola due-sessioni sopra copre `git fetch` all'APERTURA; questa copre
la propagazione alla CHIUSURA. Sei punti:
  1. un doc-commit NON è chiuso finché non è propagato a TUTTI i target (git + mirror vivi +
     snapshot numerato). «Pushato» ≠ «propagato».
  2. a fine doc-commit si dichiarano i target scritti CON sha256 di read-back (nel messaggio,
     mai inciso nel documento).
  3. in apertura: se git è più recente del mirror → SEGNALA, non proseguire in silenzio.
  4. LISTA-TARGET ESPLICITA per documento (registrata una volta): una sessione non deve
     INDOVINARE i target. BUGS = 2 mirror vivi (`BUGS_QBEATS\`, `CC MEMORIA\`) + snapshot
     numerato `BUGS_QBEATS<N>.md` + copia referee. LIBRO = 2 mirror (`CC MEMORIA\`,
     `LIBRO_MASTRO\`) + snapshot referee. **BOX3 = 2 mirror standing: `ARCHIVIO.MD\<data>\`
     (nel repo, gitignored, su C:) + `BOX3_Codice\` (su E:)** — esattamente come dichiarato
     in fondo a V94, verificato a fonte 14/07 (V94 esiste in ENTRAMBI). ⚠️ DISTINTO dal
     bundle referee: `REFEREE_SYNC_<data>\` NON è un terzo mirror standing di BOX3 — è un
     bundle di TRASPORTO datato e ad-hoc, assemblato SOLO quando si fa una sync col referee,
     che raccoglie insieme i documenti rilevanti a quella sync (verificato 14/07: esistono
     `REFEREE_SYNC_2026-07-12\` = freeze+BUGS35+LIBRO31 e `REFEREE_SYNC_2026-07-13\` =
     BOX3_V94+BOX5_V25+LIBRO33+SCALETTA — due date diverse, contenuti diversi = per-sessione,
     non un mirror continuo). Ci finisce una copia di BOX3 SE si fa il bundle per quella data,
     ma la sua assenza NON è un difetto di propagazione — i mirror standing restano 2.
  5. la fonte byte è `git show HEAD:<file>` (LF), MAI `cp` dal working tree (che è CRLF sotto
     `autocrlf`) — errore fatto in S2e, contenuto giusto ma forma/nome sbagliati.
  6. ancorare la fonte a HEAD, MAI a un commit storico: uno snapshot preso da un hash del
     passato può nascere già stale se qualcosa lo ha toccato dopo.
→ APPLICATA con successo al primo test reale (BUGS v35, `6fca624`): 4 file scritti da
  `git show HEAD:BUGS_QBEATS.md` risultati BYTE-IDENTICI al read-back (snapshot numerato +
  2 mirror vivi + copia referee), tutti LF, tutti v35; copia v34 del referee rimossa per non
  lasciare due file quasi identici. (Lo sha del read-back è stato dichiarato nel messaggio di
  consegna, NON inciso — R7.) ⚠️ **NON ANCORA riapplicata a questo doc-commit (V95/v34) —
  propagazione ai mirror è passo SEPARATO, successivo alla ratifica referee del diff (§14).**

════════════════════════════════════════════════════════════════════
8) REGISTRO RESI — tabella corretta e AGGIORNATA (S3 ha chiuso i resi 1/3/5)
════════════════════════════════════════════════════════════════════
| # | Reso | Componente | Si chiude a | Chiude a S3? | Stato 14/07 |
|---|------|-----------|-------------|--------------|-------------|
| 1 | hit-area pill 54pt (`.clipShape` potrebbe mangiare l'hit-test) | `RoomSwitchBar` | S3 | ✅ SÌ | 🟢 **CHIUSO SU DEVICE** — gate 4 tocchi, 14/07. Causa reale diversa dal sospetto (espansione fuori dal Button, non il clipShape) — vedi §1. |
| 2 | intensità ombra MetroFAB (fill 14% vs box-shadow opaco CSS) | `MetroFAB` | S4 | ❌ NO | invariato, apre a S4 |
| 3 | inner-shadow badge `.eic` (mask-su-strip 2pt) | `EmptyIconBadge` | S3 (dentro Q13) | ✅ SÌ | 🟢 **CHIUSO CONTRO CONTRATTO** (non su device — vedi scoperta 🔴3 in §12: fisicamente impercettibile a occhio, 1px @ 5% opacità. Verificato verbatim 14/07: presente, mascherato SOLO in cima, valori esatti) |
| 4 | gradiente 150°→UnitPoint (approssimazione dichiarata) | `QLiveEmptyStates` (Frame G) | S4/S5 | ❌ NO | invariato, apre a S4/S5 |
| 5 | `.lineSpacing` derivato da metrici hhea | `EmptyStateLayout` | S3 (dentro Q13) | ✅ SÌ | 🟢 **CHIUSO CONTRO CONTRATTO** (non su device — stesso motivo del reso 3: impercettibile a occhio. Verificato verbatim 14/07: `lineSpacing(3.08)`, derivazione da hhea reale del font, limite dichiarato onestamente) |
| 6 | punto esclamativo, segmento 0.5pt degenere | `WarningMarkShape` | S4/S5 | ❌ NO | invariato, apre a S4/S5 |
| 7 | pinning MetroFAB (richiede container ad altezza esplicita) | — (vincolo di integrazione) | vincolo S4 | categoria diversa, mai un gate visivo | invariato |

**Chiusura S3: resi 1, 3, 5 — TUTTI E 3 chiusi il 14/07.** I resi 2, 4, 6 restano
ciechi fino a S4/S5, cioè DOPO il Nodo A. Il reso 7 resta un vincolo di integrazione,
non un gate visivo, né aperto né chiuso da S3.

⚠️ **RICLASSIFICAZIONE (scoperta 🔴3, 14/07 — vedi §12):** i resi 1, 3, 5 NON erano
tutti della stessa natura, anche se il registro li trattava allo stesso modo fino ad
oggi. Il reso 1 (hit-area) È device-testabile (un dito tocca o non tocca). I resi 3 e 5
(inner-shadow 1px@5%, lineSpacing 3.08pt) NON lo sono per costruzione — impercettibili
a occhio nudo, non importa quanto attentamente si guardi lo schermo. Metterli in un
gate visivo insieme al reso 1 costruiva un test che per 2 resi su 3 non poteva né
passare né fallire. Sono stati chiusi correttamente, ma per la via giusta (verbatim
codice↔contratto, richiesta esplicita 14/07), non per quella originariamente prevista
(occhio nudo sul device). **Prima di S4/S5, i resi 2/4/6 vanno passati allo stesso
vaglio "device-testabile sì/no" — non darlo per scontato.**

════════════════════════════════════════════════════════════════════
9) PUNTATORI ROTTI DI V87 — corretti
════════════════════════════════════════════════════════════════════
- V87 citava il piano Nodo A al commit `4571e68` — verificato: quella è la
  versione SENZA l'emendamento E1 (N1b da 2 file, non 3). Il piano con E1
  applicato vive a `HANDOFF/NODO_A_PIANO_2026-07-10.md @ cd02280`. Da qui in
  avanti si cita quello; `4571e68` resta solo come nota storica ("prima
  dell'emendamento E1").
- §«APERTO PER CD» di V87 (storico): la formula "girato a LIBRO" era FALSA per
  CD-Q9/CD-Q10 al tempo di V87/V89 — CD-Q9...CD-Q16 non erano mai entrate in LIBRO.
  **CHIUSO ora**: LIBRO v30 (commit `04df53a`, CI verde) ha registrato Q7 e
  Q9-Q16 in Sez.2 e marcato CD-Q7/CD-Q8 come RISOLTE con audit trail in Sez.4.
  Nessuna lacuna residua su questo punto.
- Il vecchio "Reso #6" di V87 citava `QLiveEmptyStates.swift:283` per la nota
  di risoluzione di CD-Q10; verificato ora: quella riga oggi è un commento
  (`// MARK: - Ⓖ NO PLAYABLE SONGS`), il contenuto sostanziale (nota "CD-Q10
  RISOLTA") vive a `:286-292`. Le righe sono cambiate ancora con S2b/S2c — non
  copiare mai un numero di riga da un documento precedente, rileggere a fonte.
- La "REGOLA ANTI-CASCATA" era marcata "da ratificare in LIBRO" da DUE versioni
  (V87, V89) senza essere mai eseguita. **CHIUSO ora**: ratificata come **R7** in
  LIBRO v31 (commit `e9d7754`, CI verde), in "Protocollo di ingaggio" accanto a
  R5/R6 (sha256-solo-trasporto · versione-bump obbligatorio · simbolo-prima-della-riga).
  Non più "in corso": committata cross-team.
- (Il vecchio "SCALETTA_ATOMI_S6 è stale/pericolosa" di V90-V92 è CHIUSO: la scaletta è
  stata riscritta e ratificata — §10.)

════════════════════════════════════════════════════════════════════
10) SCALETTA_ATOMI_S6 — RISCRITTA (S3) e RATIFICATA dal referee (13/07)
════════════════════════════════════════════════════════════════════
`SCALETTA_ATOMI_S6_2026-07-10.md` (in `HANDOFF/`, mirror E:) è stata RISCRITTA il 12/07
dal contratto ratificato (§3 e §4 di questo BOX3): rimossi il «+» morto (vietato da CD-Q7)
e la prop inesistente `showsPlus` che la versione precedente prescriveva. RATIFICATA dal
referee il 13/07. Ora è versionata internamente («Versione: 1 (12/07/2026)»). S3 è stato
guidato da questa scaletta ed è ORA CHIUSO (§1). Le ancore-codice di S3 erano state
verificate a HEAD `6fca624` per simbolo (R7): `QStageRootView.onExit`, `RoomSwitchBar`
(props reali `active`/`onHome`/`variant`/`onSwitch`, niente `showsPlus`), `Setlist.name/
date/songIDs`, `QBeatsStore.setlists`/`resolve().missingIDs`/`estimatedDuration(for:)`,
`EmptyStateKit`.
⚠️ Verificate SOLO le ancore di ⟦S3⟧ (ora chiuse dai fatti). Quelle di ⟦NODO A⟧/⟦S4⟧/
⟦S4L⟧/⟦S5⟧ restano NON verificate e stale (SCALETTA sez. F) — debito invariato, §14,
BLOCCANTE prima del NODO A.

════════════════════════════════════════════════════════════════════
11) FREEZE — IN GIT, CHIUSO (commit `9994bc0`, 11/07 sera)
════════════════════════════════════════════════════════════════════
7 file totali in `DESIGN/QLive_Nav/ @ 9994bc0`, verificati ora per nome ed
estensione: **5 file `.html`** — standalone (predecessore storico) · base 09/07 ·
+Q7-Q10 · +Q7-Q13 · +Q7-Q16 (CONTRATTO VIVO, quello citato in tutto questo
documento) — **+ 2 file `.md`** — `README.md` · handoff CD Q7-Q10
(`HANDOFF_CD_QLIVE_NAV_Q7-Q10_11_07_2026.md`).

**Identità riconciliata** (verificata ora, byte-per-byte sulle regole CSS
condivise): il file "standalone" e il file "base" (`2026-07-09_base...html`)
condividono lo stesso `<title>` dichiarato e le stesse regole CSS su
`.roombar`/`.homebtn`/`.roomseg`/`.metrofab`, identiche byte-per-byte. **NON
sono lo stesso file** — sono due file DISTINTI che condividono la parte
rilevante per `RoomSwitchBar`/`MetroFAB`. Non semplificare mai questa
precisazione in "sono lo stesso documento": è imprecisa.

Il file `.txt` decodificato usato dal referee durante la sessione di lavoro
resta un artefatto di trasporto del referee, non un documento versionato in
`DESIGN/` e non parte del contratto — non citarlo come fonte.

Citazione canonica per ogni contenuto del freeze da qui in avanti: `selettore
CSS/HTML` + `DESIGN/QLive_Nav/<nomefile>.html @ 9994bc0` (esempio già usato
sopra: `.cta.quiet`, `DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html @ 9994bc0`).

✅ **CHIUSO da S2e (`7550476`):** i commenti dentro `QLiveEmptyStates.swift`,
`RoomSwitchBar.swift`, `MetroFAB.swift` sono stati aggiornati — citano il contratto vivo
per selettore + `DESIGN/QLive_Nav/2026-07-11_Q7-Q16.html @ 9994bc0`, con sha incisi e
riferimenti-a-riga verso il freeze RIMOSSI.

════════════════════════════════════════════════════════════════════
12) REGOLE DI PROCESSO ATTIVE (tutte, per intero — nessun rimando a V87)
════════════════════════════════════════════════════════════════════
✅ Le 3 regole ANTI-CASCATA sotto sono ratificate come **R7** in LIBRO v31
(`e9d7754`, CI verde), "Protocollo di ingaggio" accanto a R5/R6. Restano il testo
di riferimento operativo qui per CC/BOX3.

**ANTI-CASCATA** — lo sha256 si usa SOLO come checksum di trasporto, nel
messaggio di consegna, usa-e-getta. Non si scrivono sha256 come puntatori
persistenti dentro i documenti: ogni edit successivo invalida i puntatori altrui
e genera una cascata di correzioni manuali. ORIGINE (conservata da V94, onestà
epistemica): resoconto da una nota di memoria persistente dell'11/07/2026 — **un
racconto, NON una misura verificabile a strumento** — circa 4 ore spese per
rimuovere UNA riga di codice, 3 puntatori morti scoperti a catena. È il PERCHÉ
della regola; la cifra «4 ore» è aneddotica, non cronometrata. File TRACCIATO in
git → si cita per path + commit (`file @ sha-commit`). File UNTRACKED (BOX3,
mirror E:) → sha256 nel messaggio di consegna, mai inciso in un altro documento.

**ANTI-CASCATA-2** — il numero di versione di un documento untracked (es. BOX3
V-N) è un puntatore. Se il contenuto cambia, il numero DEVE cambiare. Un V-N
riscritto senza bump è peggio di uno sha morto: lo sha morto è visibilmente
rotto, il V-N riscritto sembra sano mentre non lo è.

**ANTI-CASCATA-3** — un riferimento a riga di codice è un puntatore che FALLISCE IN
SILENZIO. Conseguenza operativa: (a) ogni riferimento a codice va scritto come
`file:riga @ commit`, mai solo `file:riga`; (b) nei documenti di stato si cita
PRIMA il SIMBOLO, POI la riga.

**ULTIMO-BLOCCO** (nuova, 14/07/2026 — 2° fallimento su 2 di BOX3 nella riga in cui parla
di sé) — l'ULTIMO blocco di un documento (auto-riferimento, mirror di consegna, stato del
file) va RILETTO DOPO che il documento è finito e PRIMA di propagarlo, MAI scritto una volta
sola mentre si lavora. Un auto-riferimento è vero mentre scrivi e diventa falso appena il file
è in posizione: «QUESTO BOX3 V91» dentro il file V92 (corretto in V94) · «STATO: PROPOSTA/
DRAFT, NON ANCORA IN BOX3_Codice» dentro il V95 che È in BOX3_Codice (corretto su rilievo
referee, questo giro). Due volte, stesso punto (la coda), stesso meccanismo. Corollario
operativo: un documento non contiene MAI il proprio hash né una descrizione di sé che la
propagazione rende falsa — quei dati vivono nel messaggio di consegna (R7), non nel file.

**CHECKLIST TOKEN** (dal 11/07/2026, su ogni atomo UI) — ogni atomo UI consegna
una TABELLA, non prosa: una riga per ogni proprietà CSS di ogni classe del
freeze coinvolta, con la riga Swift che la implementa o "N/A" + motivo esplicito.
Applicata a S3 (`S3_CHECKLIST_TOKEN_2026-07-13.txt` — conteggi VERIFICATI a fonte
14/07: 242 righe, 43 blocchi-selettore, 176 proprietà mappate a Swift, 15 «N/A»+
motivo. NB: il «93 selettori» citato nell'handoff sera NON corrisponde a nulla di
contabile nel file consegnato — si riferiva all'estrazione del referee dal freeze,
non ri-verificabile da qui; sostituito coi conteggi reali). ⚠️ **Riconferma 14/07:**
questa checklist è lo strumento
GIUSTO per i resi 3/5 (impercettibili a occhio) — vedi scoperta 🔴3 sotto. Il
registro-resi-da-gate-visivo (§8) li aveva classificati male; la checklist
token no.

**BRANCH FIAMMIFERO** (dal 11/07/2026, su ogni atomo UI) — prima della ratifica
definitiva di un atomo: branch usa-e-getta (mai master) → commit locale al
branch → push → `workflow_dispatch` con `diag_flags` vuoto (QB_DIAG_SPY deve
restare spento) → attendi l'esito reale di compilazione → smontaggio completo
(torna a master, recupera solo il file verificato, elimina il branch sia
locale che remoto) → 3 prove verbatim (master invariato al commit di partenza,
solo il file atteso in stage, branch assente sia in `git branch -a` che in
`git branch -r`). Richiede AUTORIZZAZIONE ESPLICITA di Mauro prima di ogni uso.
**TRACK RECORD 14/07 — usato 2 volte in un solo giorno, PRIMO ciclo completo
reale:** (1) gate S3 iniziale → FALLITO su device → branch NON cancellato
(correzione in corso, come da regola "non cancellare finché non ri-testato");
(2) hitfix committato sullo STESSO branch (`c77d69f` su `bench/s3-gate`) → build
verde → RI-gate → PASSATO → fast-forward su master (stesso sha, zero merge-commit,
verificato `merge-base --is-ancestor`) → branch cancellato locale+remoto. Il
meccanismo ha retto al primo vero stress-test (un fallimento + una correzione +
un successo, tutto sullo stesso ramo fiammifero prima di toccare master).

**SCOPERTE GATE S3 (14/07)** — 5 lezioni operative emerse dal primo ciclo
completo di gate device, 3 delle quali correggono assunti tenuti per giorni:

🔴 1. **`.buttonStyle(.plain)` NON toglie il dimming al press — toglie SOLO il
tint.** Mauro ha VISTO il dimming visivo sul device al tocco [1] (centro
Q-Live). Il commento in `MetroFAB.swift:33` («niente tint/dim di default
SwiftUI») è IMPRECISO — dice "dim" ma il comportamento reale nega solo il
tint; il dimming è comportamento nativo di `Button`, non disattivato da
`.buttonStyle(.plain)`. Da correggere al prossimo tocco di quel file.
**Conseguenza di processo:** ai gate device futuri, il feedback visivo
(dimming nativo) può bastare come sonda — la sonda `os_log` non è sempre
obbligatoria quando il componente ha già un feedback osservabile a occhio.

🔴 2. **`gh` CLI È DISPONIBILE** (autenticato `19Bullfrog78`, via shim di
plugin) **e il repo è pubblico.** L'assunto opposto — "gh assente, il referee
non può vedere la CI" — ha guidato il processo per giorni, MAI verificato da
nessuno, falso su entrambi i fronti. Il referee ha letto la run del build #564
direttamente da GitHub. **Correzione di processo (già applicata, vedi LIBRO
v34 Sez.1):** niente più "verifica tu su GitHub" — CC lancia/verifica le build
da sé (`gh workflow run` / `gh run view`). Applicato in questa sessione: build
gate-fix (run `29323928708`) e build post-merge master (run `29337966104`)
lanciate e verificate da CC senza intervento manuale di Mauro.

🔴 3. **NON TUTTI I RESI VISIVI SONO DEVICE-VALIDABILI.** I resi 3 (inner-shadow
`.eic`, 1px @ 5% opacità) e 5 (lineSpacing 3.08pt) sono fisicamente
impercettibili a occhio nudo — metterli in un gate visivo costruiva un test
che non può né passare né fallire, stesso vizio di forma del gate hit-area con
sonda muta (meccanismo diverso, stesso errore: un test che non discrimina).
Sono TOKEN da verificare CONTRO IL CONTRATTO (confronto verbatim codice↔freeze,
fatto 14/07 su richiesta esplicita), non resi da provare col dito. La
CHECKLIST TOKEN (sopra) li avrebbe presi correttamente fin dall'inizio — è
uno strumento più adatto del gate visivo per questa classe di resi. **Azione
per S4/S5 (§14):** passare i resi residui (2, 4, 6 — §8) al vaglio
"device-testabile sì/no" PRIMA di costruire il prossimo gate, non darlo per
scontato come è successo qui.

🟡 4. **iOS INTERCETTA I TOCCHI VICINO AL BORDO ALTO DELLO SCHERMO** (fascia di
sistema). Il tocco [2] del gate (8-10pt sopra il bordo Q-Live) non è risultato
testabile pulito per questo motivo — non un difetto dell'app. Area utile reale
dell'hit-area ≈44pt (34 visibili + 10 sotto) invece dei 54pt disegnati:
ESATTAMENTE il minimo HIG Apple, conforme ma senza margine. L'entità dipende
da quanto in alto sta la barra sullo schermo (posizione = dominio layout/CD).
→ CD ne è informato, nuovo punto §15.

🔴 5. **PROPOSTA, NON ANCORA IMPLEMENTATA** — ogni build per gate device
logghi all'avvio il commit SHA da cui è costruita (una riga di codice, es.
`os_log` in avvio app). Elimina una classe intera di errori: testare per
sbaglio una IPA vecchia produce un falso negativo indistinguibile da un fix
fallito. Non implementato in questo giro (fuori scope del fix hit-area) — da
valutare al prossimo atomo che richiede un gate device (Nodo A o S4).

════════════════════════════════════════════════════════════════════
13) PROSSIMI STEP
════════════════════════════════════════════════════════════════════
**S3 e il suo gate device sono FATTI** (§1). Da qui:
1. **NODO A — 🟢 FATTO (device-validato 17/07: N0 `a2fb816` / N1a `beb9e08` / N1b
   `152445e`, E1+E2).** I 2 prerequisiti propri (AudioEngine source-read +
   riconciliazione piano) sono assolti, piano emendato E1+E2. **Prossimo atomo
   reale = S4** (Q-Live›Shows). Ordine: NODO A ✅ → **S4** → S4L → S5 → S6.
   ⛔ SUPERATO da V97 (a) — CD 18/07: navigazione ≠ transport, NESSUNO stop sulla navigazione interna. NON eseguire quanto segue. Il prereq VERO di S4 è ora la proprietà del runner (V97 (a)), e atterra in S4L. ↓
   🚨 **PREREQUISITO BLOCCANTE DI S4** (Supersede V95 punto (k)): progettare DENTRO
   S4 lo stop-audio per le uscite intra-`.qLive` (metronomo → lista/dettaglio,
   `screen` invariato) — `onChange(of: screen)` è cieco a quel percorso e la rete
   `.onDisappear` è stata rimossa (E1). Stop al punto di mutazione della navigazione
   INTERNA, deterministico; NON resuscitare `.onDisappear` (posta band-stop, punto (j)).
2. **Bonifica ancore-codice atomi futuri** — ⟦NODO A⟧, ⟦S4⟧, ⟦S4L⟧, ⟦S5⟧ contengono
   riferimenti a riga NUDI (senza `@ commit`), ereditati da `fa64832` (20 commit fa,
   verificato ORA `git rev-list --count fa64832..HEAD` = 20 — NB: V94 diceva «~14», stima
   mai verificata a fonte; il numero reale è 20) — vedi SCALETTA sez. F. Da riscrivere per
   SIMBOLO + `@ commit` (R7 punto 3).
   BLOCCANTE prima del NODO A (tocca l'audio-stop: un puntatore muto lì è il
   posto peggiore in cui lasciarlo).
3. **S5** (`.seg-mini`, CD-Q8) — tecnica hit-area PROVATA su device (14/07), ma
   resta DIETRO Nodo A→S4→S4L nell'ordine sopra. Non è il prossimo atomo:
   "sbloccato" = il rischio tecnico è sciolto, non che salti la coda.
4. **Pulizia worktree `qb_fixB`** — il trigger dichiarato in V92/V93/V94 ("dopo
   il gate device S3") è ORA soddisfatto. Rimozione NON eseguita in questo
   doc-commit (fuori dai passi eseguiti oggi) — pronta per essere fatta al
   prossimo turno, previa conferma.
5. **Debito scaleFactor iPad** — invariato (§14). Bloccante SOLO prima di
   qualunque test/rilascio su iPad reale, non prima.
6. **Proposta commit-SHA-at-boot** (scoperta 🔴5, §12) — da valutare per il
   prossimo atomo che richiede un gate device.

════════════════════════════════════════════════════════════════════
14) DEBITI APERTI — REGISTRO CONSOLIDATO (nuovo in V95, era sparso)
════════════════════════════════════════════════════════════════════
🔴 **BLOCCANTE prima del NODO A:** ancore-codice nude in ⟦NODO A⟧/⟦S4⟧/⟦S4L⟧/⟦S5⟧
   (SCALETTA sez.F) — punto 2, §13.

**NON bloccante, da tracciare:**
· **B1 — branch non-merged: 12** (verificato ora, `git branch -a`), invariato
  rispetto a prima della creazione di `bench/s3-gate` — il branch fiammifero si
  è auto-risolto per costruzione (fast-forward + cancellazione, §12) e non lascia
  residuo nel conteggio. I 12 storici (11 feat/fix + `test/bug2b-test7-fixtures`,
  worktree `qb_fixB`) restano debito di triage per-branch, MAI alla cieca.
· **Worktree `qb_fixB`** (`C:\Users\BULLFROG\qb_fixB`, branch
  `test/bug2b-test7-fixtures @ add556f`) — trigger di rimozione soddisfatto
  (punto 4, §13), rimozione non ancora eseguita.
· **SCALETTA_ATOMI_S6 — DUE copie omonime divergenti su E: [V97 (g)]:** v2 corretta
  (Versione 2, NODO A 🟢) in `FILE X CLAUDE.MD/HANDOFF/SCALETTA_ATOMI_S6_2026-07-10.md`;
  v1 STALE (Versione 1, 12/07) in `.../HANDOFF/REFEREE_SYNC_2026-07-13/SCALETTA_ATOMI_S6_
  2026-07-10.md`; ZERO copie in git → trappola per nome-file. Cancellazione v1 = azione
  manuale Mauro. Regime doppia-copia C:+E: (come BOX3/BOX5) da decidere (ratifica referee).
  ⚠️ Al prossimo giro doc la SCALETTA va anche RISCRITTA per S4L (V97 (e)).
· **4 file memoria CC — ora incastonati qui, possono uscire dall'elenco "orfani":**
  la sostanza di `project_qbeats_td1_tre_doc_disaccordo.md`,
  `project_qbeats_tabbar_sf_symbols_vs_freeze.md`,
  `project_qbeats_import_setlist_name_no_validation.md` e
  `feedback_qbeats_gate_device_branch_fiammifero.md` vive ora in questo
  documento (rispettivamente: sotto in questo elenco; §15 punto 2; sotto in
  questo elenco; §12 BRANCH FIAMMIFERO). Il tetto memoria CC resta un vincolo
  separato (sotto) — incastonare qui non libera automaticamente byte in
  memoria, ma toglie l'urgenza di indicizzarli.
  - **TD-1 (tre documenti in disaccordo):** Costituzione V5:80 dà TD-1 APERTO e
    vieta `SongSection`, ma il rename È FATTO (`ef03006`) e il codice lo usa
    ovunque. La Costituzione è smentita dal codebase su questo punto specifico.
    Zero impatto operativo: la regola "qualifica sempre `SwiftUI.Section`" resta
    valida e applicata ovunque. Da riconciliare alla prossima revisione della
    Costituzione, non urgente.
  - **TD import non valida i nomi setlist** (`QBeatsBackupManager.swift:233`,
    funzione `addSetlist`): un archivio importato può portare un
    `Setlist.name` vuoto (la creazione normale via `makeDefault()` non può). Il
    fallback UI "Untitled show" (S3, `ShowsListView.swift:223`) copre il caso
    a schermo; la validazione a monte resta un debito separato, copy dominio CD.
· **TETTO MEMORIA CC** — invariato dalla sessione precedente (54 byte liberi su
  17510). Chi riprende: NON consolidare/tagliare in silenzio, fermarsi e
  chiedere a Mauro. Criterio: aperto+palco > chiuso+device-validato.
· **BOX5 non-autoportante — RICONCILIATO 14/07 (criteri dichiarati; le stime
  precedenti NON sono comparabili — vedi sotto):** verificato ORA leggendo le 8 righe UNA PER UNA (non
  solo `grep -c`) su `BOX5_V25_2026-07-13.md` — **8 sezioni totali** usano il
  placeholder `(invariato da V22)` invece di contenere il proprio testo (righe
  79, 85, 91, 97, 103, 327, 335, 341). Ripartizione ESATTA delle 8:
    - **2 con rimando esplicito a dove leggere il testo omesso** («vedi …»):
      riga 79 → `ARCHIVIO.MD/12_05_2026/BOX5_V22...`; riga 327 → «vedi BOX5 V22
      sezione "Specifica vincolante L1.b"».
    - **5 letteralmente nude**, solo «(invariato da V22)»: righe 85, 91, 97,
      103, 335.
    - **1 con annotazione di stato ma SENZA puntatore a dove leggere** (riga
      341: «(invariato da V22, Task D chiuso V53)» — «Task D chiuso V53» è una
      nota di stato, non un "vai a vedere lì il contenuto").
  Quindi: **8 totali · 2 con puntatore-dove-leggere · 6 senza** (5 nude + la 341
  con solo nota di stato).
  ⚠️ Le stime precedenti NON sono direttamente comparabili: usavano criteri diversi, e il
  fatto che due diano «6» è una COINCIDENZA di cardinale, non un accordo.
   · CC «8» = totale placeholder (criterio: presenza di «(invariato da V22)»).
   · Referee «6» = insieme DIVERSO: includeva r.79 (Modello dati, che HA un puntatore) ed
     escludeva r.341 (Task D) — criterio «il corpo è solo la parentesi», applicato in modo
     incoerente.
   · Referee «~13» = sovrastima a memoria, mai verificata.
  VALE LA TASSONOMIA QUI SOPRA (8 · 2 con puntatore · 6 senza), unica con criterio coerente
  e verificata a fonte riga per riga. (Nota di metodo: qui si sono dichiarati i CRITERI, non
  fatti combaciare i numeri — è l'errore che questa stessa lezione doveva prevenire, ed era
  scattato nella mia prima stesura della riconciliazione, corretto su rilievo del referee.)
  Il pattern resta vero in ogni lettura: BOX5
  non è autoportante, viola la regola che BOX3 rispetta. Non risolto qui
  (fuori scope di un doc-commit BOX3/LIBRO), da pianificare come piccolo atomo
  doc-only dedicato.
· **2 rilievi checklist token** (documentali, NON toccano codice — dettaglio
  completo in `S3_CHECKLIST_TOKEN_2026-07-13.txt`, non riaperto qui):
  `.showrow .tx {min-width:0}` (freeze riga 227) manca come riga a sé nella
  checklist (il codice ce l'ha, nessun bug reale) · la checklist a riga 179
  cita `.opt-row.sel .n`, il selettore vero è `.opt-row.sel .ol .n`.
· **2 rilievi sull'handoff CC del 13/07 sera** (`HANDOFF_CC_2026-07-13_sera.txt`,
  NON modificato — resta come registro storico accurato del momento in cui fu
  scritto, la correzione vive qui): dichiarava "2 resi visivi" mentre il totale
  corretto è 3 (hit-area + inner-shadow + lineSpacing, §8); citava "BOX3 V92
  §8" mentre il contenuto viveva già in V94 (regola nascita/residenza).
· **Ancore-codice nude NODO A/S4/S4L/S5** — vedi 🔴 bloccante in cima a questa
  sezione.
· **Debito scaleFactor iPad** — `QStageRootView` senza `GeometryReader`/
  `scaleFactor` alla radice; gli atomi §6 committati con `.font` usano pt
  FISSI: `RoomSwitchBar` (S1/S3), `QLiveEmptyStates` (S2/S2b/S2c),
  `EmptyStateKit` (S2d/S3). BOX5 impone iPhone+iPad portrait come requisito v1
  ATTIVO. Da chiudere PRIMA di qualunque test/rilascio su iPad reale. Non
  bloccava S3, non lo aggrava.

════════════════════════════════════════════════════════════════════
15) 5 COSE PER CD (4 invariate + 1 nuova dal gate S3)
════════════════════════════════════════════════════════════════════
1. **Chevron:** il freeze si contraddice (Frame① :389 CON `<svg>` · sort-sheet
   :610 SENZA). S3 ha scelto SENZA (CD-Q7 + CD-Q14, card non interattive, editing
   §8 differito). Quale variante è quella giusta a regime?
2. **Tab-bar:** SF Symbols nativi o glifi custom del freeze? S3 usa SF Symbols
   (`systemImage:"rectangle.stack"`), pre-esistente, non un reso S3. Il glifo
   h10 del freeze (icona "Shows" custom) è un asset ORFANO — mai costruito, la
   trappola dei due glifi (§5) resta muta finché non lo si costruisce.
3. **Copy inventate da CC**, entrambe fuori dal freeze, da ratificare: 9°
   «No shows match your search.» (search senza risultati, show esistenti) ·
   10° «Untitled show» (fallback nome vuoto via import, §14).
4. **Conteggio songs (orfani INCLUSI) vs durata (orfani ESCLUSI):** «8 songs ·
   21 min» quando 2 delle 8 sono orfane (canzoni rimosse dal catalogo ma ancora
   referenziate nello show). Coerente così, o va annotato/reso esplicito a
   schermo?
5. **[NUOVO, dal gate S3 14/07] Fascia di sistema iOS sul bordo alto:** l'area
   utile reale dell'header (dove i tocchi arrivano puliti) è ≈44pt invece dei
   54pt disegnati, perché iOS intercetta i tocchi vicino al bordo superiore
   dello schermo (scoperta 🟡4, §12). Conforme al minimo HIG (44pt) ma senza
   margine. L'entità dipende da quanto in alto sta la barra — se CD ha in
   mente varianti di layout con la barra ancora più in alto, ne va tenuto conto.

Mirror di consegna di QUESTO BOX3 V99 — regime ratificato 21/07 (LIBRO v39, Sez.2 riga
2026-07-21; spec in BOX5 V27). **BOX3 è TRACCIATO:** `BOX3_QBEATS.md` vive in root del repo, ha
`-text` in `.gitattributes` (disco = blob al byte) e si modifica IN PLACE — niente un file nuovo
per versione, le versioni precedenti stanno nella storia git.
Propagazione a E: = una **STAMPA** col nome per-versione ancorato al commit **INTRODUTTIVO** (forma
`BOX3_V99_2026-07-22_<commit>.md`, in `FILE X CLAUDE.MD\BOX3_Codice\`), estratta con `git show` dal
blob e verificabile contro di esso. Stessa regola per la copia caricata nel Progetto Claude: nome
per-versione, **MAI nome fisso** (V98 (f)) — e vale a maggior ragione dopo V99 (e), perché il
Progetto e la copia-file letta dal referee possono divergere in ENTRAMBE le direzioni.

**STATO DI QUESTO FILE:** V99 canonica corrente. Il read-back sha256 dei target si dichiara nel
MESSAGGIO di consegna, NON inciso qui (R7 punto 1: sha256 = trasporto, mai puntatore persistente in
un documento) — e un'impronta prova la CORRISPONDENZA fra due copie, non la COMPLETEZZA di ciò che
è stato propagato (V98 (i)).

════════════════════════════════════════════════════════════════════
STATO AL 05/10/2026 — V102 (mandato A395, giro dei canonici)
════════════════════════════════════════════════════════════════════
⚠️ Il paragrafo «STATO DI QUESTO FILE: V99 canonica corrente» qui sopra è del 22/07: la versione
corrente è nella riga 1. Questo blocco porta lo stato al 05/10 e soli rimandi: versioni, ticket e
decisioni si leggono nei canonici, non qui.

 · **Master e ultima CI** [M] (05/10): `master` = `origin/master` = `bd58f621bf60a0c19205b9019141e6290fa2a7c2`
   (A394); CI «iOS Signed Build», run `37311486679`, verde, 324 test (referto del commit A394,
   `HANDOFF/MISURE_CC_2026-10-05_A394-COMMIT-PLAYER-DEL-SOLO-G1-PEZZO-1-M1-SU-MASTER.md`). Chi
   riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato di recente, su master, in ordine:**
   - il 2D, il Follower che perde il Direttore (A386): `54247fc` B1 → `2c01ebe` B2A → `b27c7e3`
     LIBRO v86 → `aebc928` B2b → `164a814` B2c → `246e98d` B2d; collaudato su device il
     30/09-01/10 e il 02/10 (LIBRO, riga `2026-10-02` «IL 2D È COSTRUITO E COLLAUDATO SU DEVICE»);
   - `c1cc62b`, LIBRO v87: le decisioni di Mauro del 01-02/10;
   - `c1dec22`, LIBRO v88 e BOX5 V53: la ratifica del player del Solo (Giro 1) e del foglio del
     sync (A390, corretto al cancello da A391; LIBRO, riga `2026-10-04` «RATIFICA DEL PLAYER DEL
     SOLO (GIRO 1) E DEL FOGLIO DEL SYNC»);
   - `bd58f62`: M1 del pezzo 1, le regole e le letture del player del Solo (A394). A schermo cambia
     solo la metrica in testata (BUGS v91, `TD-metrica-in-testata-dai-soli-battiti`). Il collaudo
     di M1 si fa insieme a quello di M2, con una scaletta di prova nel Debug costruita in M2
     (decisione del referee del 05/10, mandato A396).
 · **In corso:** il player del Solo, Giro 1. Pezzo 1: M1 fatto; M2 e M3 si costruiscono sulla
   Solo REV18 di CD, ratificata da Mauro il 05/10 (LIBRO v89, nello stesso commit). Poi il pezzo
   2 e il pezzo 3. Ordine e collocazioni: SCALETTA v20, Sezione H. Decisioni del referee del 05/10:
   BOX5 V54, capitolo «PLAYER DEL SOLO, GIRO 1 — DECISIONI DEL REFEREE DEL 05/10/2026».
 · **Dopo:** i giri di Direttore e Follower; l'iPad, che copierà le decisioni dell'iPhone; il
   fronte Q-Stage (SCALETTA v20, Sezione H).
 · **Rami aperti** [M] (`git ls-remote origin`, 05/10): venti oltre a `master`. Sette si tolgono
   dopo il commit di questo giro, ciascuno solo dopo la prova che il suo albero è quello di un
   commit di master: `build-check/a386-b2b`, `build-check/a386-b2c`, `build-check/a386-b2d`,
   `build-check/a394-solo-m1`, `build-check/a320-endshow-scratch`, `build-check/a378-passo-2a`,
   `doc-check/a380-giro-documenti`; e si rimuove il worktree `qb_fixB` (il suo ramo resta). Gli
   altri tredici restano. Mandato A396, §6.
 · **Dove sta il resto:** bug e gravità in BUGS v91; specifiche, invarianti e regole R-δ in BOX5
   V54; ratifiche nel LIBRO v89, che porta la ratifica della Solo REV18 (riga `2026-10-05`).

════════════════════════════════════════════════════════════════════
STATO AL 19/10/2026 — V103 (mandato A414, giro dei canonici del 19/10)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 19/10 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. Il blocco del 05/10 qui sopra resta com'è.

 · **Master e ultima CI** [M] (20/10): `master` = `origin/master` = `1314127e6c18c5a599cef0d57f40f62f15c02e8c` (A412); «iOS Signed Build» #780, run `39253401824`, success, 666 test (messaggio di `1314127e` [R]); «F1 — Build Check» #26, run `39253423811`, success. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **I canonici a questo giro,** su disco e non ancora committati (il commit lo fa il mandato che segue il cancello): LIBRO v92, BUGS v92, BOX5 V55, SCALETTA v21, BOX3 V103 (questo), l'indice degli ID con la riga A414.
 · **Entrato su master dal 05/10, in ordine,** uno squash per mandato; ogni messaggio porta il diff, la CI e il collaudo:
   - `a03c857f` A397, M2 del player del Solo, il player in moto e la console; collaudo di M1+M2 (referto A398, §2);
   - `a2925505` A398, M3, i veli, lo Stop e la fine scaletta; collaudo di M3 del 07-08/10 (referto A399, §2);
   - `3d06bf90` A400, la cura di R1; collaudo del 10/10, superato (messaggio di `3ac44203`);
   - `3ac44203` A401, la Solo REV20 e il LIBRO v90; collaudo dell'11/10, superato (referto A402, §1);
   - `19367e37` A402, il registro esportato dall'app; collaudo dell'11/10, superato;
   - `490a3632` A403, la Solo REV22 e il LIBRO v91; collaudo superato (referto A404, §0);
   - `2ad74f8d` A404, LinkKit fuori dal deposito; collaudo del 15/10, superato (referto A405, §0);
   - `21d3e073` A405, due errori P1; collaudo del 15/10, superato (referto A406, §0);
   - `c243fb8e` A406, la sessione audio su `audioQueue`; collaudo del 15/10, superato;
   - `de215554` A408, la cura del reset dei servizi audio; collaudo del 16/10, superato;
   - `2e4eadb8` A410, il Direttore in crisi, passo 1; collaudo del 17/10, superato;
   - `67e1d2f5` A411, il Solo inerte; collaudo del 18/10, superato;
   - `1314127e` A412, il Direttore in crisi, passo 2; collaudo del 18-19/10, superato, P11 escluso (difetto di prima di A412).
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: uno per mandato, da A397 ad A414 (A399, A407, A409 e A413 senza commit); l'elenco nel referto A414, §1 [M].
 · **In corso:** l'uscita audio (la frequenza di campionamento e P11), poi il passo 3 del Direttore in crisi: SCALETTA v21, Sezione I.
 · **Rami aperti** [M] (`git ls-remote origin`, 20/10): ventisei oltre a `master`: tredici `build-check/` (a397, a398, a400-a406, a408, a410, a411, a412), quattro `feat/`, otto `fix/`, uno `test/`. Ogni `build-check/` ha l'albero della punta uguale a quello del suo squash su master. Si tolgono dopo il cancello, con l'OK di Mauro e dopo la verifica del referee (domanda 12 del 19/10): misure nel referto A414, §7. Il worktree `qb_fixB` non c'è più (`git worktree list`: solo il deposito; la cartella non esiste). Le etichette `FASE_1` e `a3-device-ok` restano. Prima di toglierli, i 26 rami sono salvati in un bundle solo, su E: in `FILE X CLAUDE.MD\HANDOFF\`: `BUNDLE_2026-10-20_A414-I-26-RAMI.bundle`, 10570676 byte, sha256 `d9822e8c6f81516fabb13498831d28a3e60f840286aaf0856d0824094c7d55bc`; `git bundle verify`: ok, storia completa, nessun prerequisito; 26 teste `refs/heads/<ramo>` (mandato A414 · COMMIT, §2; referto A414, §9). Si tolgono dopo il commit di A414, col mandato A414 · COMMIT; le citazioni dei loro commit si leggono dal bundle.
 · **Dove sta il resto:** bug e gravità in BUGS v92; specifiche, invarianti e regole R-δ in BOX5 V55; decisioni nel LIBRO v92; ordine dei lavori nella SCALETTA v21, Sezione I.
 · **Nota di coda, 19/10/2026 (A414) — `Vendors/AbletonLink/` e `ABLLink.h`** non sono più nel deposito da A404 (`2ad74f8d`): le righe di questo file che li citano (`BOX3_QBEATS.md:47 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`, `BOX3_QBEATS.md:68 @ 1314127e6c18c5a599cef0d57f40f62f15c02e8c`; sonda sul blob di `1314127e`; referto A404, §4.5) puntano a un file che a `1314127e` non c'è. Si legge dalla storia, `git show 490a3632e48ae9778f5f36d3a1e876a6099219b4:Vendors/AbletonLink/LinkKit.xcframework/ios-arm64/Headers/ABLLink.h`, o dalla release LinkKit 4.0, uguale (messaggio di `2ad74f8d`). Niente marcature riga per riga.

════════════════════════════════════════════════════════════════════
STATO AL 22/10/2026 — V104 (mandato A417, giro dei canonici del 22/10)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 22/10 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi del 05/10 e del 19/10 qui sopra restano come sono.

 · **Master e ultima CI** [M] (22/10): `master` = `origin/master` = `0df758ea56451fabb1fae5810acf7799a5807b78` (A416, squash di `build-check/a416-uscita-audio-passo-1` = `57d6fa53`); «iOS Signed Build» #784, run `39770176198`, evento `push`, success, 727 test (referto A416, §9 [R]); «F1 — Build Check» #29, run `39770212364`, success. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **I canonici a questo giro,** su disco e non ancora committati (il commit lo fa il mandato che segue il cancello): LIBRO v93, BUGS v93, BOX5 V56, SCALETTA v22, BOX3 V104 (questo), l'indice degli ID con la riga A417.
 · **Entrato su master dal 19/10, in ordine,** uno squash per mandato; ogni messaggio porta il diff, la CI e il collaudo:
   - `86d2d7f2` A414, il giro dei canonici del 19/10, con le correzioni del 20/10;
   - `0df758ea` A416, l'uscita audio, passo 1, e il suo seguito 2 (squash di `build-check/a416-uscita-audio-passo-1` = `57d6fa53`); collaudo del 21-22/10, superato (messaggio di `0df758ea` [R]).
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: A415 (senza commit), A416 e il suo seguito 2, A417 (questo giro).
 · **Il giro di prove brevi del 22/10** (IPA #783, l'albero di master; nessun codice nuovo, nessun WAV): esiti in BUGS v93 (le chiusure e le marcature del 22/10) e nel LIBRO v93 (riga `2026-10-22` «LE SEI RISPOSTE DI MAURO SUL GIRO DI PROVE BREVI…»); i sette registri su E:, in `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A416\` e `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO PROVE BREVI\`.
 · **In corso:** l'uscita audio, passo 2: SCALETTA v22, Sezione J.
 · **Rami** [M] (`git ls-remote origin`, 22/10): oltre a `master`, uno solo, `build-check/a416-uscita-audio-passo-1` = `57d6fa534226660c84490404d8544bae6b9339d5`, con l'albero uguale a quello di `0df758ea`. Si toglie dopo la verifica del referee, con l'OK di Mauro del 22/10 (17:02, risposta 6), salvato prima in un bundle su E: come i 26 rami di A414; le misure nel referto A417, §7. Le etichette `FASE_1` e `a3-device-ok` restano.
 · **Note di metodo per i collaudi** (giro di prove brevi del 22/10; esiti del referee [R]): l'esportazione del registro legge solo il processo corrente (`ios_app/QBeats/DebugLogExporter.swift:77 @ 0df758ea56451fabb1fae5810acf7799a5807b78`), quindi se iOS può chiudere l'app si esporta prima; lo stesso evento ha numeri di riga diversi in due esportazioni, e ogni riga si cita col nome del suo file; gli orologi di due apparecchi si spostano (la correzione fra iPad e iPhone è scesa da 113-129 ms a 63-64 ms in un'ora [Probabile]), quindi si confrontano Play vicini; al Play la riga di sistema `AVAudioSessionDidBecomeActiveNotification` dice che la sessione era spenta (BUGS v93, `TD-sessione-audio-spenta-dopo-interruzione-o-sfondo`).
 · **Nota del referee del 22/10** [R]: la modalità di Claude Code che organizza il lavoro in flussi di più agenti (pagina https://code.claude.com/docs/en/workflows) non si usa per costruire; si può valutare per una verifica, mandato per mandato.
 · **Dove sta il resto:** bug e gravità in BUGS v93; specifiche, invarianti e regole R-δ in BOX5 V56; decisioni nel LIBRO v93; ordine dei lavori nella SCALETTA v22, Sezione J.

════════════════════════════════════════════════════════════════════
STATO AL 01/11/2026 — V105 (mandato A422, giro dei canonici del 01/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 01/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master e ultima CI** [M] (02/11): `master` = `origin/master` = `1b7b1a3b4373ee7d45c6938690bc61c49f348c3c` (A421 e i seguiti 1-4); «iOS Signed Build» #799, run `41331086882`, evento `push`, success, 976 test e 0 falliti (referto A421, «Collaudo e squash» [R]); «F1 — Build Check» #43, run `41331105179`, success (le due run lette con `gh run view`, sha di testa `1b7b1a3b…`). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 22/10, in ordine,** uno squash per mandato; ogni messaggio porta il diff, la CI e il collaudo:
   - `9404fdf6` A417, il giro dei canonici del 22/10;
   - `9b8803b5` A420, l'uscita audio, passo 2a, pezzo 1 (squash di `build-check/a420-uscita-audio-passo-2a-pezzo-1` = `4cba93e8`); collaudo del 24/10, superato (messaggio di `9b8803b5` [R]);
   - `1b7b1a3b` A421 e i seguiti 1-4, l'uscita audio, passo 2a, pezzo 2 (squash di `build-check/a421-uscita-audio-passo-2a-pezzo-2` = `e8a9f7cd`); collaudi del 28-30/10 e del 31/10-01/11, superati (messaggio di `1b7b1a3b` [R]).
 · **I canonici a questo giro,** portati su master dal commit del giro A422: LIBRO v94, BUGS v94, BOX5 V57, SCALETTA v23, BOX3 V105 (questo), l'indice degli ID con la riga A422.
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: A418 e A419 (senza commit), A420, A421 e i seguiti 1-4, A422 (questo giro).
 · **I tre collaudi:** 24/10 (A420, IPA #786), 28-30/10 (IPA #793) e 31/10-01/11 (IPA #797): esiti nei messaggi di `9b8803b5` e di `1b7b1a3b` e in BUGS v94; i registri su E:, in `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A420\` e `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A421\` (il collaudo corto in `COLLAUDO CORTO\`).
 · **In corso:** l'uscita audio, passo 2a, pezzo 3: SCALETTA v23, Sezione K.
 · **Rami** [M] (`git ls-remote origin`, 02/11): oltre a `master`, due: `build-check/a420-uscita-audio-passo-2a-pezzo-1` = `4cba93e8ef35e796a81f92e744e1bfefe0ef104c` (un commit che master non ha, l'albero uguale a quello di `9b8803b5`) e `build-check/a421-uscita-audio-passo-2a-pezzo-2` = `e8a9f7cda53bfcadfcc338cfa7f00b602ce3cdac` (13 commit che master non ha, l'albero uguale a quello di `1b7b1a3b`). Si tolgono dopo la verifica del referee, con l'OK di Mauro del 01/11 (19:38, domanda 2), salvati prima in un bundle su E:; le misure nel referto A422, §7. Le etichette `FASE_1` e `a3-device-ok` e `refs/pull/1/head` restano.
 · **Note di metodo per i collaudi** (collaudi del 28-30/10 e del 31/10-01/11; esiti del referee [R]): il registro si esporta alla fine di ogni passo, dai due apparecchi; l'esportazione dell'iPhone contiene solo quello che il sistema tiene del processo, e il 29/10 righe del giorno prima sono sparite con l'app viva [Ipotesi la causa]; nella vista del Follower le righe «[SCHED]» dicono lo stato scritto dall'app, non il suono; un'app sospesa in sfondo non scrive niente; «Hang detected: X s» è il blocco del filo principale; fuori dal silenzio il Play del pedale scrive «innesco:comando»; nei passi del Follower il Direttore resta a volume zero; nei passi con le cuffie il volume dell'altoparlante si alza prima, con niente attaccato; un Atteso si scrive dopo aver riletto nel codice la regola che lo decide; l'orologio della UMC404HD sta a −298 ppm da quello dell'iPhone (per i WAV); iMazing legge un apparecchio alla volta, e l'iPhone ha una presa sola per cuffie, Akai o registratore; in coda a un'esportazione dell'iPhone ci possono essere righe doppie (collaudo del 28-30/10, Parte 1 · Passo 9).
 · **Nota sul blocco V104 qui sopra:** diceva i canonici «su disco e non ancora committati» e il ramo di A416 da togliere; dopo `9404fdf6` non era più vero (congedo del referee del 23/10, §1.8 [R]).
 · **Dove sta il resto:** bug e gravità in BUGS v94; specifiche, invarianti e regole R-δ in BOX5 V57; decisioni nel LIBRO v94; ordine dei lavori nella SCALETTA v23, Sezione K.

════════════════════════════════════════════════════════════════════
STATO ALL'08/11/2026 — V106 (mandato A430, giro dei canonici dell'08/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato all'08/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master e ultima CI** [M] (09/11): `master` = `origin/master` = `33d1336c5fc1f19eee95fa7a5987fd9bd02b061b` (A429 e i seguiti 1-3); «iOS Signed Build» #812, run `42507537140`, evento `push`, success; «F1 — Build Check» #57, run `42507552280`, `workflow_dispatch`, success (le due run lette con `gh run list --commit` e lo sha a 40). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 01/11, in ordine,** uno squash per mandato; ogni messaggio porta il diff, la CI e il collaudo:
   - `3dcf49d2` A422, il giro dei canonici del 01/11;
   - `a7d3a4c0` A425, l'uscita audio, passo 2a, pezzo 3a, coi seguiti A426 e A427 (squash di `build-check/a425-uscita-audio-passo-2a-pezzo-3a` = `2332745d`); collaudato il 05-07/11 (messaggio di `a7d3a4c0` [R]);
   - `33d1336c` A429 e i seguiti 1-3, il pedale come lo schermo (squash di `build-check/a429-pedale-come-lo-schermo` = `87fb8f0b`); collaudato l'08/11 (messaggio di `33d1336c` [R]).
 · **I canonici a questo giro,** portati su master dal commit del giro A430: LIBRO v95, BUGS v95, BOX5 V58, SCALETTA v24, BOX3 V106 (questo), l'indice degli ID con la riga A430; il foglio del Solo REV23 in `DESIGN/QLive_Nav/` (LIBRO v95, riga `2026-11-07` «RATIFICA DEL FOGLIO DEL SOLO REV23…»).
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: A423, A424 e A428 (senza commit); A425, A426, A427; A429 e i seguiti 1-3; A430 (questo giro).
 · **I collaudi:** 05/11 sull'IPA #804 e 07/11 sull'IPA #807 (3a; COLLAUDO_A425_ESITI_2026-11-05 [R]); 08/11 sull'IPA #811 (il pedale; COLLAUDO_A429_ESITI_2026-11-08 [R]); esiti nei messaggi di `a7d3a4c0` e di `33d1336c` e in BUGS v95; i registri su E:, in `FILE X CLAUDE.MD\LOG_COLLAUDI\` (tre registri dell'iPad dell'08/11 stanno in `COLLAUDO A427\` invece che in `COLLAUDO A429\`, COLLAUDO_A429_ESITI_2026-11-08, par. 7 [R]).
 · **In corso:** il resto del pezzo 3 del passo 2a, prima il seguito 2 del disegno, poi 3c: SCALETTA v24, Sezione L, punto 2.
 · **Rami** [M] (`git ls-remote origin`, 09/11): oltre a `master`, due: `build-check/a425-uscita-audio-passo-2a-pezzo-3a` = `2332745ddefb18c2672a6bc88ab2293c2b78af32` (7 commit che master non ha, l'albero uguale a quello di `a7d3a4c0`) e `build-check/a429-pedale-come-lo-schermo` = `87fb8f0b445933e4cf8a109c463fc14c38448c94` (3 commit che master non ha, l'albero uguale a quello di `33d1336c`). Si tolgono nel mandato del commit, dopo la verifica del referee, salvati prima in un bundle su E: (Mauro, 08/11, 20:41, risposta 3; LIBRO v95, riga `2026-11-08` «LE TRE RISPOSTE DELLA SERA…»); le misure nel referto A430, §7. Le etichette `FASE_1` e `a3-device-ok` e `refs/pull/1/head` restano.
 · **Note di metodo per i collaudi** (esiti del referee [R]): la tastiera Akai fa da pedale ed è impostata a note (Play/Pause = nota ch10 n36, Stop = n37; messaggio di `33d1336c`, «Collaudo device»); un colpo è un messaggio solo, e due righe `[SOLO-M1][LAMPO]` vicine sono due colpi (COLLAUDO_A429_ESITI_2026-11-08, par. 4b); fino a J.3, sul Direttore niente cassa Bluetooth collegata al Play (BUGS v95, `TD-presa-della-griglia-al-play-sposta-falsa-partenza-e-ingresso`, marcatura dell'08/11); il registro esportato non dice la build (BUGS v95, `TD-buildnumber-mai-fissato`, marcatura dell'08/11).
 · **Dove sta il resto:** bug e gravità in BUGS v95; specifiche, invarianti e regole R-δ in BOX5 V58; decisioni nel LIBRO v95; ordine dei lavori nella SCALETTA v24, Sezione L.

════════════════════════════════════════════════════════════════════
STATO AL 15/11/2026 — V107 (mandato A434, giro dei canonici del 15/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 15/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master e ultima CI:** `master` = `origin/master` = `5639cfbdeab8ec3f7a433836814264b9a8ae807f` [M] (16/11, `git ls-remote`); «iOS Signed Build» #830 e «F1 — Build Check» #74, tutte e due success (VERIFICA_REFEREE_A432_SQUASH_2026-11-15, par. 2 [R]). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dall'08/11,** uno squash per mandato: dopo `66dad3d0` (A430, il giro dei canonici dell'08/11), `5639cfbd` A432, il pezzo 3c-1 (squash di `build-check/a432-uscita-audio-passo-2a-pezzo-3c-1` = `375347e6`), collaudato il 15/11 sull'IPA #829 (messaggio di `5639cfbd` [R]).
 · **I canonici a questo giro,** portati su master dal commit del giro A434: la Costituzione V6, `FILE.MD/QBEATS_SYSTEM_PROMPT_V6_10_11_2026.md` (LIBRO v96, riga `2026-11-10`); LIBRO v96, BUGS v96, BOX5 V59, SCALETTA v25, BOX3 V107 (questo), l'indice degli ID con le righe A433 e A434.
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: A431 (senza commit); A432 (la parte 1, la 2a, la 2b, la 2c coi due referti d'arresto, i due referti d'arresto della 2d, la 2d, la 2d-bis); A434 (questo giro).
 · **Il collaudo:** 15/11 sull'IPA #829 (A432; COLLAUDO_A432_2D_ESITI_2026-11-15 [R]); esiti nel messaggio di `5639cfbd` e in BUGS v96; i registri su E:, in `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A432\`.
 · **In corso:** 3c-2: SCALETTA v25, Sezione M, punto 2.
 · **Rami** [M] (`git ls-remote origin`, 16/11): oltre a `master`, uno: `build-check/a432-uscita-audio-passo-2a-pezzo-3c-1` = `375347e604b39a6e0dce81517e349527812b2ee4` (17 commit che master non ha, l'albero uguale a quello di `5639cfbd`); il ramo locale su C: è alla stessa punta. Si toglie nel mandato del commit, dopo la verifica del referee e con l'OK di Mauro, salvato prima in un bundle su E:; le misure nel referto A434, §8. Le etichette `FASE_1` e `a3-device-ok` e `refs/pull/1/head` restano.
 · **Note di metodo per i collaudi** (esiti del referee [R]): gli apparecchi al collaudo del 15/11, iPhone iOS 27.0.1 (Direttore) e iPad iPadOS 18.7.11 (Follower) (messaggio di `5639cfbd`, «Collaudo device»); i registri esportati dall'app sono cumulativi dall'avvio del processo: un conteggio si fa per finestra di tempo (BUGS v96, `TD-esportazione-del-registro-vuota-sull-iphone`, marcatura del 15/11); il Wi-Fi cade quando l'iPad è lontano dal router: tre volte il 15/11 (16:23-16:24, 16:56-17:03, 17:15-17:28), nota dal 06/10 (COLLAUDO_A432_2D_ESITI_2026-11-15, par. 4, punto 7); non è un difetto dell'app (decisione del referee del 15/11; mandato A434, §4.4).
 · **Dove sta il resto:** bug e gravità in BUGS v96; specifiche, invarianti e regole R-δ in BOX5 V59; decisioni nel LIBRO v96; ordine dei lavori nella SCALETTA v25, Sezione M.

════════════════════════════════════════════════════════════════════
STATO AL 17/11/2026 — V108 (mandato A436, giro dei canonici del 17/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 17/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master e ultima CI:** `master` = `origin/master` = `d9f37e3db9cbd13bb883de87210ac5b520d06341` [M] (18/11, `git ls-remote`); «iOS Signed Build» #839, run `44158797615`, success (misura del referee del 17/11 [R]; referto A435, par. 9.3); «F1 — Build Check» su master non parte: ha solo `workflow_dispatch` (`.github/workflows/f1_build_check.yml:3-4 @ d9f37e3db9cbd13bb883de87210ac5b520d06341`); sulla punta del ramo F1 #81 [R]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 15/11,** uno squash per mandato: `5ebc700b` A434, il giro dei canonici del 15/11 con la Costituzione V6; `d9f37e3d` A435, il pezzo 3c-2 (squash di `build-check/a435-uscita-audio-passo-2a-pezzo-3c-2` = `786b4b3b`), collaudato il 17/11 sull'IPA #838 (run `43945105775`).
 · **I canonici a questo giro,** portati su master dal commit del giro A436: LIBRO v97, BUGS v97, BOX5 V60, SCALETTA v26, BOX3 V108 (questo), l'indice degli ID con la riga A436.
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: A435, un solo file coi par. 0-9 (`MISURE_CC_2026-11-16_A435-USCITA-AUDIO-PASSO-2A-PEZZO-3C-2.md`); A436 (questo giro).
 · **Il collaudo:** 17/11 sull'IPA #838 (A435; l'esito del referee nel referto A435, par. 9.1 [R]); i dieci registri su E:, in `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A435\`, con la tabella nel referto A435, par. 9.2.
 · **In corso:** SCALETTA v26, Sezione N, punti 2 e 3.
 · **Rami** [M] (`git ls-remote origin`, 18/11): oltre a `master`, uno: `build-check/a435-uscita-audio-passo-2a-pezzo-3c-2` = `786b4b3ba8e77b2d3911b949559579078ff2e575` (9 commit che master non ha, l'albero uguale a quello di `d9f37e3d`); il ramo locale su C: è alla stessa punta. Si toglie nel mandato del commit, dopo la verifica del referee e con l'OK di Mauro, salvato prima in un bundle su E:; le misure nel referto A436, §7. Le etichette `FASE_1` e `a3-device-ok` e `refs/pull/1/head` restano.
 · **Note di metodo per i collaudi:** gli apparecchi del 17/11, dalle teste dei registri [M]: l'iPhone con iOS 27.0.1 (Direttore) e l'iPad con iPadOS 18.7.11 (Follower); il Soundbrenner su un terzo iPhone per C23 (l'esito [R]); «fa fede il registro» (BOX5 V60, «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 15/11 AL 17/11 (A434-A435)»).
 · **Dove sta il resto:** bug e gravità in BUGS v97; specifiche, invarianti e regole R-δ in BOX5 V60; decisioni nel LIBRO v97; ordine dei lavori nella SCALETTA v26, Sezione N.

════════════════════════════════════════════════════════════════════
STATO AL 20/11/2026 — V109 (mandato A438, giro dei canonici del 20/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 20/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master e ultima CI:** `master` = `origin/master` = `3cb6ba039275180ce54c460487044c2d6a756bda` [M] (20/11, `git ls-remote`); «iOS Signed Build» #854, run `44704759702`, push, success, e «F1 — Build Check (zero errors, zero warnings)» #96, run `44704791925`, `workflow_dispatch`, success: `headSha` = `3cb6ba039275180ce54c460487044c2d6a756bda` per tutte e due [M] (`gh run list --commit` con lo sha a 40, 20/11); le stesse nel referto A437, par. 71.2 [R], e nella misura del referee (CONGEDO_REFEREE_2026-11-20_A437-3B-SU-MASTER, par. 1 [R]). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 17/11,** uno squash per mandato: `889b89fd` A436, il giro dei canonici del 17/11; `3cb6ba03` A437, il pezzo 3b (squash di `build-check/a437-uscita-audio-passo-2a-pezzo-3b` = `d5a5b53a`), collaudato il 19/11 sulle IPA #847 e #849 e il 20/11 sull'IPA #853 (run `44591232550`).
 · **I canonici a questo giro,** portati su master dal commit del giro A438: LIBRO v98, BUGS v98, BOX5 V61, SCALETTA v27, BOX3 V109 (questo), l'indice degli ID con la riga A438.
 · **I referti,** in `HANDOFF/` su C: ed E:, fuori dal deposito: A437, un solo file coi par. 0-71 (`MISURE_CC_2026-11-18_A437-USCITA-AUDIO-PASSO-2A-PEZZO-3B.md`); A438 (questo giro).
 · **I collaudi:** i registri e i WAV su E:, in `FILE X CLAUDE.MD\LOG_COLLAUDI\COLLAUDO A437\`; la tabella del 20/11 nel referto A437, par. 71.1; gli esiti del referee nel referto A437, par. 54 e 71, e nei due ESITI in HANDOFF (COLLAUDO_A437_3B_ESITI_2026-11-19, COLLAUDO_A437_C6-WAV_ESITI_2026-11-20 [R]).
 · **In corso:** SCALETTA v27, Sezione O, punto 3 (la Fase 0 del piano a fasi del 19/11).
 · **Rami** [M] (`git ls-remote origin`, 20/11): oltre a `master`, uno: `build-check/a437-uscita-audio-passo-2a-pezzo-3b` = `d5a5b53ac0a563397541548128931cbd9a7e20ec` (15 commit che master non ha, l'albero uguale a quello di `3cb6ba03`); il ramo locale su C: è alla stessa punta. Si toglie nel mandato del commit, dopo la verifica del referee e con l'OK di Mauro, salvato prima in un bundle su E:; le misure nel referto A438, §7. Le etichette `FASE_1` e `a3-device-ok` e `refs/pull/1/head` restano.
 · **Note di metodo per i collaudi:** gli apparecchi del 19 e del 20/11, dalle teste dei registri [M]: iOS 27.0.1 sull'iPhone 13 (il modello è [R]: le teste dei registri danno «iPhone» e il sistema), iPadOS 18.7.12 sull'iPad; per i WAV, BOX5 V61, capitolo «IL PEZZO 3B — LA RIPRESA DEL SOLO SULLA POSIZIONE DELLA CANZONE…», voce e; le regole di lavoro del referee nate dal 18/11 al 20/11: BOX5 V61, capitolo «LE REGOLE DI LAVORO DEL REFEREE NATE DAL 18/11 AL 20/11 (A437)».
 · **Dove sta il resto:** bug e gravità in BUGS v98; specifiche, invarianti e regole R-δ in BOX5 V61; decisioni nel LIBRO v98; ordine dei lavori nella SCALETTA v27, Sezione O.

════════════════════════════════════════════════════════════════════
STATO AL 25/11/2026 — V110 (mandato A439, la Fase 0 del piano a fasi del 19/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 25/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `11853676afc6d5f978a778a5a3437b18cf13623f` [M] (25/11, `git ls-remote`), nessun commit dal 21/11; «iOS Signed Build» #855 (id 44898655998) verde [R, CC] (CONGEDO_REFEREE_2026-11-21_A438-SU-MASTER, par. 1 [R]). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 20/11:** `11853676` A438, il giro dei canonici del 20/11.
 · **I canonici a questo giro,** portati su master dal commit della Fase 0: LIBRO v99, BUGS v99, BOX5 V62, SCALETTA v28, BOX3 V110 (questo), l'indice degli ID con la riga A439.
 · **I documenti del giro,** in `HANDOFF/` su C: ed E:, fuori dal deposito: il referto A439 (`MISURE_CC_2026-11-21_A439-FASE-0-INVENTARIO.md`); la verifica del referee (VERIFICA_REFEREE_A439_FASE-0-PARTE-1_2026-11-21); le decisioni di Mauro del 21/11 (DECISIONI_MAURO_2026-11-21) e le sue risposte alle domande del 25/11 (DECISIONI_MAURO_2026-11-25); la riconciliazione e il piano a fasi nella seconda versione (RICONCILIAZIONE_REFEREE_A439_FASE-0_2026-11-25, PIANO_TICKET_A_FASI_V2_2026-11-25); il referto della parte 2.
 · **In corso:** SCALETTA v28, Sezione P, punto 6 (il commit della Fase 0, poi la Fase 1 del piano).
 · **Dove sta il resto:** bug e gravità in BUGS v99; specifiche, invarianti e regole R-δ in BOX5 V62; decisioni nel LIBRO v99 (le due risposte di Mauro alle domande del 25/11 stanno in DECISIONI_MAURO_2026-11-25 e nei punti dove si applicano; per lettura del referee non sono ratifiche cross-team: la prima lascia dov'è un file di un pacchetto di CD, senza toccare il deliverable, la seconda lascia una scelta al referee); ordine dei lavori nella SCALETTA v28, Sezione P, e le fasi dei ticket nel piano a fasi, seconda versione.

════════════════════════════════════════════════════════════════════
STATO AL 28/11/2026 — V111 (mandato A442, il giro dei canonici del piano delle verifiche proporzionate del 28/11)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 28/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `7715e209bea7659426d2c1a18fc7c2c3a1adecbe` [M] (28/11, `git ls-remote`), nessun commit dal 26/11; «iOS Signed Build» #856 (id 45875965210) verde [M] (28/11, `gh run list --commit` con lo sha a 40). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 25/11:** `7715e209` A439, la Fase 0 del piano a fasi del 19/11.
 · **I canonici a questo giro:** LIBRO v100, BOX5 V63, BOX3 V111 (questo), l'indice degli ID con le righe A440, A441 e A442; BUGS v99 e SCALETTA v28 non toccati.
 · **I documenti del giro,** in `HANDOFF/` su C: ed E:, fuori dal deposito: l'inventario della Fase 1 (A440, `MISURE_CC_2026-11-27_A440-FASE-1-INVENTARIO.md`); le schede dei verificatori v2 (A441, `SCHEDE_VERIFICATORI_v2_2026-11-28.md`) e v3 (`SCHEDE_VERIFICATORI_v3_2026-11-28.md`); il referto di questo giro (`REFERTO_A442_GIRO-CANONICI-PIANO-VERIFICHE_2026-11-28.md`).
 · **In corso:** SCALETTA v28, Sezione P: dopo il commit della Fase 0, la Fase 1 del piano; il suo inventario (A440) è verificato dal referee il 27/11 e Mauro ha preso le decisioni che chiedeva (documenti del referee nel Progetto: VERIFICA_REFEREE_A440_FASE-1-INVENTARIO_2026-11-27, DECISIONI_MAURO_2026-11-27) [R]; prossimo: il mandato 1 della Fase 1 (letture e salvataggi).
 · **Dove sta il resto:** bug e gravità in BUGS v99; specifiche, invarianti e regole R-δ in BOX5 V63; decisioni nel LIBRO v100 (il piano delle verifiche: riga `2026-11-28`); ordine dei lavori nella SCALETTA v28, Sezione P, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 29/11/2026 — V112 (mandato A444, il giro dei canonici dopo A443)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 29/11 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `96b6a7034a8d950806e5b258e96e676332e80c95` [M] (29/11, `git ls-remote`), A443; «iOS Signed Build» #875 (id 46245729593) e «F1 — Build Check (zero errors, zero warnings)» #108 (id 46245738799), tutte e due verdi [M] (29/11, `gh run list --commit` con lo sha a 40); 1437 prove, 1 saltata, 0 cadute (referto del commit di A443, par. 3 [R]). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 28/11:** `96b6a703` A443, la Fase 1 del piano a fasi V2, mandato 1: le letture e i salvataggi del catalogo, con lo strumento di prova DEBUG (squash di `9b9c5e13`, collaudato sul telefono il 28-29/11/2026).
 · **I canonici a questo giro:** LIBRO v101, BUGS v100, BOX5 V64, SCALETTA v29, BOX3 V112 (questo), l'indice degli ID con le righe A443 e A444.
 · **I documenti del giro,** in `HANDOFF/` su C: ed E:, fuori dal deposito: le decisioni di Mauro del 27/11, del 28/11 e del 29/11 (`DECISIONI_MAURO_2026-11-27.md`, `DECISIONI_MAURO_2026-11-28.md`, `DECISIONI_MAURO_2026-11-29.md`); la verifica del referee dell'inventario (`VERIFICA_REFEREE_A440_FASE-1-INVENTARIO_2026-11-27.md`); il mandato 1 della Fase 1 (`MANDATO_FASE-1_LETTURE-E-SALVATAGGI_testo-consegnato_2026-11-28.txt`) e i referti di A443 (`MISURE_CC_2026-11-28_A443-FASE-1-LETTURE-E-SALVATAGGI.md`, `MISURE_CC_2026-11-28_A443-SEGUITO-2_AVVISO-ALL-AVVIO-E-CONFERMA.md`, `MISURE_CC_2026-11-29_A443-COMMIT.md`); gli esiti della prova (`COLLAUDO_A443_SECONDO-GIRO_ESITI_2026-11-29.md`); il referto di questo giro (`REFERTO_A444_GIRO-CANONICI-DOPO-A443_2026-11-29.md`).
 · **In corso:** la Fase 1 del piano, col mandato 1 fatto (A443); prossimo il brief a CD per tutti i testi della Fase 1, poi il mandato 2, l'ammissibile 20–500 (SCALETTA v29, Sezione P, punto 7).
 · **Dove sta il resto:** bug e gravità in BUGS v100; specifiche, invarianti e regole R-δ in BOX5 V64 (le letture e i salvataggi del catalogo: il capitolo in coda); decisioni nel LIBRO v101 (le tre decisioni della Fase 1 e l'ammissibile 20–500: riga `2026-11-27`; gli avvisi corti e la Fase 1 in sei mandati: riga `2026-11-29`); ordine dei lavori nella SCALETTA v29, Sezione P, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 02/12/2026 — V113 (mandato A447, il giro dei canonici dopo A445 e A446)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 02/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `e3f4b991527465584c276bb8d9685f0461d3116d` [M] (02/12, `git ls-remote`), A446; «iOS Signed Build» #915 (id 46897341117) e «F1 — Build Check (zero errors, zero warnings)» #117 (id 46898863199), tutte e due verdi [M] (02/12, `gh run list --commit` con lo sha a 40); 1497 prove, 1 saltata, 0 cadute (referto del commit di A446, par. 3 [R]). Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 29/11:** `155f0ffb` A444, il giro dei canonici dopo A443; `9930049af4841385b02a4e9443428b2aef3277e7` A445, la Fase 1, mandato 2: l'ammissibile 20–500 nei dati e le guardie del motore (squash di `e09da6aa`, collaudato il 30/11/2026), con «iOS Signed Build» #908 (id 46496293907) e F1 #114 (id 46496311664) verdi [M]; `e3f4b991` A446, CD007 nel codice (squash di `0cd500d5`, collaudato il 02/12/2026).
 · **I canonici a questo giro:** LIBRO v102, BUGS v101, BOX5 V65, SCALETTA v30, BOX3 V113 (questo), l'indice degli ID con le righe A445, A446 e A447.
 · **I documenti del giro,** in `HANDOFF/` su C: ed E:, fuori dal deposito: le decisioni di Mauro (`DECISIONI_MAURO_2026-11-29.md`, `DECISIONI_MAURO_2026-11-30.md`, `DECISIONI_MAURO_2026-12-01.md`); i mandati (`MANDATO_FASE-1_M2-PARTE-1_AMMISSIBILE-NEI-DATI_testo-consegnato_2026-11-29.txt`, `MANDATO_A445_PARTE-2_GUARDIE-DEL-MOTORE_testo-consegnato_2026-11-29.txt` col suo seguito 1, `MANDATO_CD007-NEL-CODICE_testo-consegnato_2026-12-01.txt` col suo seguito 1); i referti (`MISURE_CC_2026-11-29_A445-PARTE-1-AMMISSIBILE-NEI-DATI.md`, `MISURE_CC_2026-11-30_A445-PARTE-2-GUARDIE-DEL-MOTORE.md`, `MISURE_CC_2026-11-30_A445-COMMIT.md`, `MISURE_CC_2026-12-01_A446-CD007-NEL-CODICE.md`, `MISURE_CC_2026-12-02_A446-COMMIT.md`); le verifiche del referee (`VERIFICA_REFEREE_A445_PARTE-1_2026-11-29.md`, `VERIFICA_REFEREE_A445_PARTE-2_2026-11-30.md`, `VERIFICA_REFEREE_CD007_2026-12-01.md`, `VERIFICA_REFEREE_A446_2026-12-01.md`); gli esiti dei collaudi (`COLLAUDO_A445_ESITI_2026-11-30.md`, `COLLAUDO_A446_ESITI_2026-12-02.md`); il referto di questo giro (`REFERTO_A447_GIRO-CANONICI-DOPO-A446_2026-12-02.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443) e 2 (A445) fatti e CD007 nel codice (A446); prossimo il mandato 3, la guardia dei dati di prova (SCALETTA v30, Sezione P, punto 8).
 · **Dove sta il resto:** bug e gravità in BUGS v101; specifiche, invarianti e regole R-δ in BOX5 V65 (l'ammissibile, le guardie del motore e le forme a schermo: il capitolo in coda); decisioni nel LIBRO v102 (le scelte sui testi della Fase 1: la seconda riga `2026-11-29`; CD007 _2: riga `2026-12-01`); ordine dei lavori nella SCALETTA v30, Sezione P, punto 8, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 06/12/2026 — V114 (mandato A450, il giro dei canonici dopo A448 e A449)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 06/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `004ee897457dcf2ad465f4931514c139a9e6affc` [M] (06/12, `git ls-remote`), A449; «iOS Signed Build» #934 (id 47676668219) e «F1 — Build Check (zero errors, zero warnings)» #128 (id 47677122535), tutte e due verdi [M] (06/12, `gh run list --commit` con lo sha a 40); 1564 prove, 1 saltata, 0 cadute [M, dal registro della #934]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 02/12:** `285c197c2799926a179a285a1eddcdd4044e3982` A447, il giro dei canonici dopo A445 e A446, con «iOS Signed Build» #916 (id 46979651093) verde [M]; `4762e71b10722a150ba6fb7316c9fa1a5c54ab4f` A448, la Fase 1, mandato 3: la guardia dei dati di prova, con la 137 B e con l'editor che torna da solo alla lista (squash di `ef2edcf4`, collaudato il 05/12/2026), con «iOS Signed Build» #926 (id 47563432317) e F1 #124 (id 47564506014) verdi [M]; `004ee897` A449, le voci del click (squash di `eeb7555d`, collaudato il 06/12/2026).
 · **I canonici a questo giro:** LIBRO v103, BUGS v102, BOX5 V66, SCALETTA v31, BOX3 V114 (questo), l'indice degli ID con le righe A448, A449 e A450.
 · **I documenti del giro,** in `HANDOFF/` su C: ed E:, fuori dal deposito: i mandati (`MANDATO_FASE-1_M3_GUARDIA-DATI-DI-PROVA_testo-consegnato_2026-12-03.txt` coi seguiti `MANDATO_A448_SEGUITO-1_LE-QUATTRO-DECISIONI_testo-consegnato_2026-12-03.txt` e `MANDATO_A448_SEGUITO-2_EDITOR-SENZA-CANZONE_testo-consegnato_2026-12-05.txt`; `MANDATO_CLICK-AD-ALTA-VELOCITA_testo-consegnato_2026-12-06.txt` col seguito `MANDATO_A449_SEGUITO-1_SOLO-LE-VOCI-DEL-CLICK_testo-consegnato_2026-12-06.txt`; `MANDATO_GIRO-CANONICI-DOPO-A449_testo-consegnato_2026-12-06.txt`); i referti (`MISURE_CC_2026-12-03_A448-GUARDIA-DATI-DI-PROVA.md`, `MISURE_CC_2026-12-05_A448-COMMIT.md`, `MISURE_CC_2026-12-06_A449-CLICK-AD-ALTA-VELOCITA.md`, `MISURE_CC_2026-12-06_A449-COMMIT.md`); le verifiche del referee (`VERIFICA_REFEREE_A448_2026-12-03.md`, `VERIFICA_REFEREE_A448_SEGUITO-2_2026-12-05.md`, `VERIFICA_REFEREE_A449_FERMO-AL-3_2026-12-06.md`, `VERIFICA_REFEREE_A449_SEGUITO-1_2026-12-06.md`); gli esiti dei collaudi (`COLLAUDO_A448_ESITI_2026-12-05.md`, `COLLAUDO_A448_D1_ESITI_2026-12-05.md`, `COLLAUDO_A449_ESITI_2026-12-06.md`); il congedo del referee (`CONGEDO_REFEREE_2026-12-06_A449-SU-MASTER.md`); il referto di questo giro (`REFERTO_A450_GIRO-CANONICI-DOPO-A449_2026-12-06.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445) e 3 (A448) fatti, CD007 nel codice (A446) e le voci del click (A449); prossimo il mandato degli specchi di Swift (SCALETTA v31, Sezione P, punto 9).
 · **Dove sta il resto:** bug e gravità in BUGS v102; specifiche, invarianti e regole R-δ in BOX5 V66 (la guardia dei dati di prova e le voci del click: il capitolo in coda); decisioni nel LIBRO v103 (il tetto delle canzoni: riga `2026-12-06`); ordine dei lavori nella SCALETTA v31, Sezione P, punto 9, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 07/12/2026 — V115 (mandato A453, il giro dei canonici dopo A451 e A452)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 07/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `e09916b55a2443c676096b53cec27d44e7a2aa4f` [M] (07/12, `git ls-remote`), A452; «iOS Signed Build» #941 (id 47843189719) e «F1 — Build Check (zero errors, zero warnings)» #132 (id 47845938737), tutte e due verdi [M] (07/12, `gh run list --commit` con lo sha a 40); 1580 prove, 1 saltata, 0 cadute [M, dal registro della #941]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 06/12:** `19f7b503b74932c4a1aa33a06973a10be9dedd1a` A450, il giro dei canonici dopo A448 e A449, con «iOS Signed Build» #935 (id 47683206397) verde, nessuna F1 su quel commit [M]; `e09916b5` A452, la Fase 1: gli specchi di Swift si scrivono solo se il motore ha accettato (squash di `9543ed56`, collaudato il 07/12/2026). A451, l'inventario degli specchi, vive solo nel suo referto, fuori dal deposito.
 · **I canonici a questo giro:** LIBRO v104, BUGS v103, BOX5 V67, SCALETTA v32, BOX3 V115 (questo), l'indice degli ID con le righe A451, A452 e A453.
 · **I documenti del giro,** in `HANDOFF/` su C: ed E:, fuori dal deposito: i mandati (`MANDATO_SPECCHI-DI-SWIFT_GIRO-1_testo-consegnato_2026-12-06.txt`, `MANDATO_SPECCHI-DI-SWIFT_GIRO-2-CODICE_testo-consegnato_2026-12-06.txt`, `MANDATO_A452_COMMIT_testo-consegnato_2026-12-07.txt`, `MANDATO_GIRO-CANONICI-DOPO-A452_testo-consegnato_2026-12-07.txt`); i referti (`MISURE_CC_2026-12-06_A451-SPECCHI-DI-SWIFT-GIRO-1.md`, `MISURE_CC_2026-12-07_A452-SPECCHI-DI-SWIFT.md`, `MISURE_CC_2026-12-07_A452-COMMIT.md`) e le note del verificatore (`NOTE_VERIFICATORE_2026-12-07_A452-SPECCHI-DI-SWIFT.md`); le verifiche del referee (`VERIFICA_REFEREE_A450_GIRO-CANONICI_2026-12-06.md`, `VERIFICA_REFEREE_A451_SPECCHI-GIRO-1_2026-12-06.md`, `VERIFICA_REFEREE_A452_SPECCHI-CODICE_2026-12-07.md`, `VERIFICA_REFEREE_A452_COMMIT_2026-12-07.md`); gli esiti del collaudo (`COLLAUDO_A452_ESITI_2026-12-07.md`); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-07.md`); il congedo del referee (`CONGEDO_REFEREE_2026-12-07_A452-SU-MASTER.md`); il referto di questo giro (`REFERTO_A453_GIRO-CANONICI-DOPO-A452_2026-12-07.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445) e 3 (A448) fatti, CD007 nel codice (A446), le voci del click (A449) e gli specchi di Swift (A452); prossimo il mandato 4, l'editor che salva da solo (SCALETTA v32, Sezione P, punto 10).
 · **Dove sta il resto:** bug e gravità in BUGS v103; specifiche, invarianti e regole R-δ in BOX5 V67 (gli specchi di Swift: il capitolo in coda); decisioni nel LIBRO v104 (le cuffie staccate nel Solo, la «C con la 5»: riga `2026-12-07`); ordine dei lavori nella SCALETTA v32, Sezione P, punto 10, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO ALL'08/12/2026 — V116 (mandato A455, il giro dei canonici dopo A454)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato all'08/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `723238a89d2f84c99df2925543640b5fd1d5bba1` [M] (08/12, `git ls-remote`), A454; «iOS Signed Build» #948 (id 48070076871), verde al secondo tentativo (il primo annullato in coda, senza passi eseguiti: MISURE_CC_2026-12-08_A454-COMMIT [R]), e «F1 — Build Check (zero errors, zero warnings)» #136 (id 48074565069), verde [M] (08/12, `gh run list --commit` con lo sha a 40); 1600 prove, 1 saltata, 0 cadute [R, dallo stesso referto]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 07/12:** `125b2a23fc9ef15961d3209d612917a841070d3d` A453, il giro dei canonici dopo A451 e A452, con «iOS Signed Build» #942 (id 47881646657) verde al secondo tentativo [M] (`gh run list --commit`: tentativo 2, success); `723238a8` A454, la Fase 1, mandato 4: l'editor che salva da solo (squash di `7df5de72`, collaudato l'08/12/2026).
 · **I canonici a questo giro:** LIBRO v105, BUGS v104, BOX5 V68, SCALETTA v33, BOX3 V116 (questo), l'indice degli ID con le righe A454 e A455.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_A453_RIPRESA-CI_testo-consegnato_2026-12-07.txt`, `MANDATO_FASE-1_M4_EDITOR-CHE-SALVA-DA-SOLO_testo-consegnato_2026-12-07.txt`, `MANDATO_A454_COMMIT_testo-consegnato_2026-12-08.txt`, `MANDATO_GIRO-CANONICI-DOPO-A454_testo-consegnato_2026-12-08.txt`); i referti (`MISURE_CC_2026-12-08_A454-EDITOR-CHE-SALVA-DA-SOLO.md`, `MISURE_CC_2026-12-08_A454-COMMIT.md`); le verifiche del referee (`VERIFICA_REFEREE_A453_GIRO-CANONICI_2026-12-07.md`, `VERIFICA_REFEREE_A454_EDITOR-CHE-SALVA-DA-SOLO_2026-12-08.md`); gli esiti del collaudo (`COLLAUDO_A454_ESITI_2026-12-08.md`) e il file di prova (`PROVA_A454_COUNT-IN.qbeats`); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-08.md`); i congedi del referee (`CONGEDO_REFEREE_2026-12-07_A453-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-08_A454-SU-MASTER.md`); il referto di questo giro (`REFERTO_A455_GIRO-CANONICI-DOPO-A454_2026-12-08.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448) e 4 (A454) fatti, CD007 nel codice (A446), le voci del click (A449) e gli specchi di Swift (A452); prossimo il messaggio a CD (SCALETTA v33, Sezione P, punto 11).
 · **Dove sta il resto:** bug e gravità in BUGS v104; specifiche, invarianti e regole R-δ in BOX5 V68 (l'editor che salva da solo: il capitolo in coda); decisioni nel LIBRO v105 (Q-Live prima di tutto e la lista di Q-Live all'apertura della Fase 6: riga `2026-12-08`); ordine dei lavori nella SCALETTA v33, Sezione P, punto 11, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 09/12/2026 — V117 (mandato A457, il giro dei canonici dopo A456)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 09/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `65e5c55604aa43724f40d69d9e7fca719d2cd9d8` [M] (10/12, `git ls-remote`), A456; «iOS Signed Build» #953 (id 48336280518), verde al secondo tentativo (il primo annullato in coda, senza passi eseguiti: MISURE_CC_2026-12-09_A456-COMMIT [R]), e «F1 — Build Check (zero errors, zero warnings)» #140 (id 48362974784), verde (la #139, id 48341364199, annullata due volte in coda senza passi eseguiti: lo stesso referto [R]) [M] (10/12, `gh run list --commit` con lo sha a 40); 1621 prove, 1 saltata, 0 cadute [R, dallo stesso referto]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dall'08/12:** `7421a08ea15fd3729508058fd391fed5c2353bb0` A455, il giro dei canonici dopo A454, con «iOS Signed Build» #949 (id 48092880371) verde [M] (`gh run list --commit`: tentativo 1, success); `65e5c556` A456, la Fase 1, mandato 5: eliminare una canzone o uno show, e la canzone senza sezioni (squash di `093eb05d`, collaudato il 09/12/2026).
 · **I canonici a questo giro:** LIBRO v106, BUGS v105, BOX5 V69, SCALETTA v34, BOX3 V117 (questo), l'indice degli ID con le righe A456 e A457.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_FASE-1_M5_ELIMINARE-E-CANZONE-VUOTA_testo-consegnato_2026-12-08.txt`, `MANDATO_A456_SEGUITO-1_LA-FONTE-DELLO-SHOW-APERTO_testo-consegnato_2026-12-08.txt`, `MANDATO_A456_COMMIT_testo-consegnato_2026-12-09.txt`, `MANDATO_A456_COMMIT_SEGUITO-1_RILANCIO-F1_testo-consegnato_2026-12-09.txt`, `MANDATO_GIRO-CANONICI-DOPO-A456_testo-consegnato_2026-12-09.txt`); il brief e il messaggio a CD (`BRIEF_CD_DOPO-A454_testo-consegnato_2026-12-08.txt`, `MESSAGGIO_PER_CD_CD008-R_testo-consegnato_2026-12-08.txt`); i referti (`MISURE_CC_2026-12-08_A456-ELIMINARE-E-CANZONE-VUOTA.md`, `MISURE_CC_2026-12-09_A456-COMMIT.md`); le verifiche del referee (`VERIFICA_REFEREE_A455_GIRO-CANONICI_2026-12-08.md`, `VERIFICA_REFEREE_CD008_2026-12-08.md`, `VERIFICA_REFEREE_CD008-2_2026-12-08.md`, `VERIFICA_REFEREE_A456_ELIMINARE-E-CANZONE-VUOTA_2026-12-09.md`); gli esiti del collaudo (`COLLAUDO_A456_ESITI_2026-12-09.md`) e il file di prova (`PROVA_A456_ELIMINARE.qbeats`); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-08.md`, nella forma di 4334 B); i congedi del referee (`CONGEDO_REFEREE_2026-12-08_A455-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-08_CD008-FIRMATO.md`, `CONGEDO_REFEREE_2026-12-08_A456-SEGUITO-1-CONSEGNATO.md`, `CONGEDO_REFEREE_2026-12-09_A456-SU-MASTER.md`); il referto di questo giro (`REFERTO_A457_GIRO-CANONICI-DOPO-A456_2026-12-10.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448), 4 (A454) e 5 (A456) fatti, CD007 nel codice (A446), le voci del click (A449) e gli specchi di Swift (A452); prossimo il brief a CD (SCALETTA v34, Sezione P, punto 12), poi il mandato 6.
 · **Dove sta il resto:** bug e gravità in BUGS v105; specifiche, invarianti e regole R-δ in BOX5 V69 (eliminare una canzone o uno show e la canzone senza sezioni: il capitolo in coda); decisioni nel LIBRO v106 (lo show aperto e Q-Stage, 145 A e 146 A, i testi di CD008 _2: riga `2026-12-08` «LO SHOW APERTO E Q-STAGE: LA REGOLA DEL 03/09 RESTA; CD008: 145 A E 146 A; I TESTI DI CD008 _2 FIRMATI.»; la verifica grafica generale di CD: riga `2026-12-09`); ordine dei lavori nella SCALETTA v34, Sezione P, punto 12, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 12/12/2026 — V118 (mandato A459, il giro dei canonici dopo A458)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 12/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `985ae7672a3cdfba075925fd3fa469441271d8f2` [M] (12/12, `git ls-remote`), A458; «iOS Signed Build» #960 (id 48944945579) e «F1 — Build Check (zero errors, zero warnings)» #144 (id 48945716580), verdi al primo tentativo [M] (12/12, `gh run list --commit` con lo sha a 40); 1638 prove, 1 saltata, 0 cadute [R, MISURE_CC_2026-12-12_A458-COMMIT]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 09/12:** `2dd76ece8a803775f893b02143caab87f0ffe726` A457, il giro dei canonici dopo A456, con «iOS Signed Build» #954 (id 48500266218) verde [M] (`gh run list --commit`: tentativo 1, success); `985ae767` A458, l'uniformità di CD009 (squash di `2cd1791a`, collaudato il 10 e l'11/12/2026).
 · **I canonici a questo giro:** LIBRO v107, BUGS v106, BOX5 V70, SCALETTA v35, BOX3 V118 (questo), l'indice degli ID con le righe A458 e A459.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_UNIFORMITA-CD009_testo-consegnato_2026-12-10.txt`, `MANDATO_A458_SEGUITO-1_SLIDE-SEZIONI-E-NUMERO-NEL-PLAYER_testo-consegnato_2026-12-10.txt`, `MANDATO_A458_SEGUITO-2_NEXT-A-GRANDEZZA-FISSA_testo-consegnato_2026-12-11.txt`, `MANDATO_A458_COMMIT_testo-consegnato_2026-12-11.txt`, `MANDATO_GIRO-CANONICI-DOPO-A458_testo-consegnato_2026-12-12.txt`); i brief e i messaggi a CD (`BRIEF_CD_VERIFICA-GRAFICA-GENERALE_testo-consegnato_2026-12-10.txt`, `MESSAGGIO_PER_CD_CD009-R_testo-consegnato_2026-12-10.txt`, `BRIEF_CD_DOPO-A458_testo-consegnato_2026-12-12.txt`, `MESSAGGIO_PER_CD_CD010-R_testo-consegnato_2026-12-12.txt`); i referti (`MISURE_CC_2026-12-10_A458-UNIFORMITA-CD009.md`, `MISURE_CC_2026-12-12_A458-COMMIT.md`); le verifiche del referee (`VERIFICA_REFEREE_A457_GIRO-CANONICI_2026-12-10.md`, `VERIFICA_REFEREE_CD009_2026-12-10.md`, `VERIFICA_REFEREE_CD009-2_2026-12-10.md`, `VERIFICA_REFEREE_A458_UNIFORMITA-CD009_2026-12-10.md`, `VERIFICA_REFEREE_A458_SEGUITO-2_2026-12-11.md`); il copione, gli esiti dei collaudi e il file di prova (`COPIONE_COLLAUDO_A458_2026-12-10.md`, `COLLAUDO_A458_ESITI_2026-12-11.md`, `COLLAUDO_A458_NEXT_ESITI_2026-12-11.md`, `PROVA_A458_UNIFORMITA.qbeats`); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-10.md`, `DECISIONI_MAURO_2026-12-12.md`); i congedi del referee (`CONGEDO_REFEREE_2026-12-10_A457-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-10_CD009-FIRMATO.md`, `CONGEDO_REFEREE_2026-12-10_A458-CONSEGNATO.md`, `CONGEDO_REFEREE_2026-12-11_A458-COLLAUDATO.md`, `CONGEDO_REFEREE_2026-12-11_A458-SEGUITO-2-VERIFICATO.md`, `CONGEDO_REFEREE_2026-12-12_A458-SU-MASTER-CD010-FIRMATO.md`); il referto di questo giro (`REFERTO_A459_GIRO-CANONICI-DOPO-A458_2026-12-12.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448), 4 (A454) e 5 (A456) fatti, CD007 nel codice (A446), le voci del click (A449), gli specchi di Swift (A452) e l'uniformità di CD009 (A458); prossimo il mandato 6 (SCALETTA v35, Sezione P, punto 13).
 · **Dove sta il resto:** bug e gravità in BUGS v106; specifiche, invarianti e regole R-δ in BOX5 V70 (l'uniformità di CD009: il capitolo in coda); decisioni nel LIBRO v107 (le scelte su CD009 e i testi firmati: riga `2026-12-10`; il testo di sistema, lo show senza nome e i totali: riga `2026-12-12`); ordine dei lavori nella SCALETTA v35, Sezione P, punto 13, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 14/12/2026 — V119 (mandato A463, il giro dei canonici dopo A462)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 14/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `21989382f703b246ddd349ab2cb570443fac478c` [M] (14/12, `git ls-remote`), A462; «iOS Signed Build» #970 (id 49309725377) e «F1 — Build Check (zero errors, zero warnings)» #153 (id 49313486882), verdi al primo tentativo [M] (14/12, `gh run list --commit` con lo sha a 40); 1714 prove eseguite, 1 saltata, 0 cadute [R, MISURE_CC_2026-12-14_A462-COMMIT]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 12/12:** `b42d5dc3d0f9560b137b40be3a878771c8f960a5` A459, il giro dei canonici dopo A458 (il giro del blocco V118, qui sopra), con «iOS Signed Build» #961 (id 48969592739) verde [M]; `db501da4699b8853c23345ed07a6ffe3aa8fdd86` A461, lo show senza nome nel player e i totali sotto il titolo (squash di `f4255001`, collaudato il 12/12/2026), con «iOS Signed Build» #964 (id 49024149191) e «F1 — Build Check (zero errors, zero warnings)» #147 (id 49024917012) verdi [M] (tutte `gh run list --commit`: tentativo 1, success); `21989382` A462, la porta dell'import, il mandato 6 parte a (squash di `c0abf775`, collaudato il 13 e il 14/12/2026, tutto verde).
 · **I canonici a questo giro:** LIBRO v108, BUGS v107, BOX5 V71, SCALETTA v36, BOX3 V119 (questo), l'indice degli ID con le righe A460, A461, A462 e A463.
 · **I rami:** `build-check/a461-a1-a2` (`f4255001`) e `build-check/a462-porta-import` (`c0abf775`), da togliere al commit di questo giro.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_FASE-1_M6-PARTE-0_LA-MISURA_testo-consegnato_2026-12-12.txt`, `MANDATO_FASE-1_M6-A1-A2_LO-SHOW-SENZA-NOME-E-I-TOTALI_testo-consegnato_2026-12-12.txt`, `MANDATO_A461_SEGUITO-1_NESSUNO-SHOW-NON-E-UNO-SHOW-SENZA-NOME_testo-consegnato_2026-12-12.txt`, `MANDATO_A461_COMMIT_testo-consegnato_2026-12-12.txt`, `MANDATO_FASE-1_M6A_LA-PORTA-DELL-IMPORT_testo-consegnato_2026-12-13.txt`, `MANDATO_A462_SEGUITO-1_LA-BASE-VISIBILE-E-IL-TOCCO-IN-FILE_testo-consegnato_2026-12-14.txt`, `MANDATO_A462_SEGUITO-2_LA-BASE-MESSA-DA-PARTE-NON-SI-PERDE_testo-consegnato_2026-12-14.txt`, `MANDATO_A462_COMMIT_testo-consegnato_2026-12-14.txt`, `MANDATO_GIRO-CANONICI-DOPO-A462_testo-consegnato_2026-12-14.txt`); il brief a CD (`BRIEF_CD_MANDATO-6_IMPORT_testo-consegnato_2026-12-12.txt`); i referti (`MISURE_CC_2026-12-12_A460-FASE-1-M6-PARTE-0-LA-MISURA.md`, `MISURE_CC_2026-12-12_A461-A1-A2.md`, `MISURE_CC_2026-12-12_A461-SEGUITO-1.md`, `MISURE_CC_2026-12-12_A461-COMMIT.md`, `MISURE_CC_2026-12-13_A462-PORTA-IMPORT.md`, `MISURE_CC_2026-12-14_A462-COMMIT.md`); le verifiche del referee (`VERIFICA_REFEREE_A461_2026-12-12.md`, `VERIFICA_REFEREE_A462_2026-12-13.md`); i copioni dei collaudi, con gli esiti, e i file di prova (`COPIONE_COLLAUDO_A461_2026-12-12.md`, `COPIONE_PROVE-BREVI_A460-PAR4_2026-12-12.md`, `COPIONE_COLLAUDO_A462_2026-12-13.md`, `COPIONE_COLLAUDO_A462_MIRATO_2026-12-14.md`, `PROVA_A461_A1-A2.qbeats`, `PROVA_A462_PORTA.qbeats`, `PROVA_A462_ROTTO.qbeats`); le decisioni di Mauro e del referee (`DECISIONI_MAURO_2026-12-12_SERA.md`); i congedi del referee (`CONGEDO_REFEREE_2026-12-12_A459-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-12_A461-CONSEGNATO.md`, `CONGEDO_REFEREE_2026-12-12_A461-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-13_A462-COLLAUDO-PARTE-1.md`, `CONGEDO_REFEREE_2026-12-14_A462-COLLAUDATO-SEGUITO-1-CONSEGNATO.md`, `CONGEDO_REFEREE_2026-12-14_A462-SU-MASTER.md`); il referto di questo giro (`REFERTO_A463_GIRO-CANONICI-DOPO-A462_2026-12-14.md`).
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448), 4 (A454) e 5 (A456) fatti, CD007 nel codice (A446), le voci del click (A449), gli specchi di Swift (A452), l'uniformità di CD009 (A458), A1 e A2 di CD010 (A461) e la parte a del mandato 6, la porta dell'import (A462); prossimo il mandato 6b (SCALETTA v36, Sezione P, punto 14). CD: prossimo ID CD012, prossimo punto aperto 152 (CONGEDO_REFEREE_2026-12-14_A462-SU-MASTER, par. 0 [R]).
 · **Dove sta il resto:** bug e gravità in BUGS v107; specifiche, invarianti e regole R-δ in BOX5 V71 (la porta dell'import e lo show senza nome coi totali: il capitolo in coda); decisioni nel LIBRO v108 (le scelte su CD011 e le decisioni sulla porta dell'import: la seconda riga `2026-12-12`; il collaudo tutto verde prima del commit: riga `2026-12-14`); ordine dei lavori nella SCALETTA v36, Sezione P, punto 14, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 17/12/2026 — V120 (mandato A465, il giro dei canonici dopo A464)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 17/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `a3ccce0e801d4dbcb75883e3cd69c98a50f220a0` [M] (17/12, `git ls-remote`), A464; «iOS Signed Build» #977 (id 49885322032) e «F1 — Build Check (zero errors, zero warnings)» #161 (id 49887844431), verdi al primo tentativo [M] (17/12, `gh run list --commit` con lo sha a 40); 1773 prove eseguite, 1 saltata, 0 cadute [R, MISURE_CC_2026-12-16_A464-COMMIT]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 14/12:** `9ef9b3b5d730f7ab81389ef3b890ed3aae6ff6c9` A463, il giro dei canonici dopo A462 (il giro del blocco V119, qui sopra); `a3ccce0e` A464, la libreria che non si legge e il backup, il mandato 6 parte b coi seguiti 1, 2 e 3 (squash di `4310a3b7`, collaudato il 16/12/2026, tutto verde). Il ramo di prova `build-check/a464-libreria-e-backup` è tolto da origin, dopo il bundle `BUNDLE_2026-12-16_A464-RAMO-DI-PROVA-A464.bundle` su E: (12127021 B, sha256 `fc4b83b6d13c040041a7141a54f6cec365b132022fa348ee68fe6c83b0acbe4d`) [R, MISURE_CC_2026-12-16_A464-COMMIT].
 · **I canonici a questo giro:** LIBRO v109, BUGS v108, BOX5 V72, SCALETTA v37, BOX3 V120 (questo), l'indice degli ID con le righe A464 e A465.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_FASE-1_M6B_LA-LIBRERIA-CHE-NON-SI-LEGGE-E-IL-BACKUP_testo-consegnato_2026-12-15.txt`, `MANDATO_A464_SEGUITO-1_TUTTO-TRANNE-IL-RIQUADRO_testo-consegnato_2026-12-15.txt`, `MANDATO_A464_SEGUITO-1_RIPRESA-IN-CHAT-NUOVA_testo-consegnato_2026-12-15.txt`, `MANDATO_A464_SEGUITO-2_IL-RIQUADRO-E-LE-SCHEDE-CHE-NON-SI-PERDONO_testo-consegnato_2026-12-15.txt`, `MANDATO_A464_SEGUITO-2_RISPOSTA-AL-FERMO_testo-consegnato_2026-12-16.txt`, `MANDATO_A464_SEGUITO-3_LE-SPUNTE-I-NOMI-E-I-TOTALI_testo-consegnato_2026-12-16.txt`, `MANDATO_A464_COMMIT_testo-consegnato_2026-12-16.txt`, `MANDATO_GIRO-CANONICI-DOPO-A464_testo-consegnato_2026-12-17.txt`); le aperture delle chat del referee (`APERTURA_REFEREE_DOPO-A463-SU-MASTER_testo-consegnato_2026-12-14.txt`, `APERTURA_REFEREE_DOPO-A464-SEGUITO-1_testo-consegnato_2026-12-15.txt`, `APERTURA_REFEREE_COLLAUDO-A464_testo-consegnato_2026-12-16.txt`, `APERTURA_REFEREE_COMMIT-A464_testo-consegnato_2026-12-16.txt`); il brief a CD (`BRIEF_CD_DOPO-A464_testo-consegnato_2026-12-15.txt`; la risposta, `CD012_2026-12-15_DOPO-A464.md` e il suo foglio, in `DA_CD_PER_CC\15_12_2026\`); i referti di CC (`MISURE_CC_2026-12-15_A464-LIBRERIA-E-BACKUP.md`, `MISURE_CC_2026-12-15_A464-LIBRERIA-E-BACKUP_SEGUITO-1.md`, `MISURE_CC_2026-12-16_A464-LIBRERIA-E-BACKUP_SEGUITO-2.md`, `MISURE_CC_2026-12-16_A464-LIBRERIA-E-BACKUP_SEGUITO-2-LAVORO.md`, `MISURE_CC_2026-12-16_A464-LIBRERIA-E-BACKUP_SEGUITO-3.md`, `MISURE_CC_2026-12-16_A464-COMMIT.md`), coi diff (`DIFF_2026-12-15_A464-LIBRERIA-E-BACKUP_SEGUITO-1.diff`, `DIFF_2026-12-16_A464-LIBRERIA-E-BACKUP_SEGUITO-2.diff`, `DIFF_2026-12-16_A464-LIBRERIA-E-BACKUP_SEGUITO-3.diff`) e i congedi; le verifiche del referee (`VERIFICA_REFEREE_CD012_2026-12-15.md`, `VERIFICA_REFEREE_A464_SEGUITO-1_2026-12-15.md`, `VERIFICA_REFEREE_A464_SEGUITO-2_2026-12-16.md`); il copione del collaudo, con gli esiti (`COPIONE_COLLAUDO_A464_2026-12-16.md`; i registri in `LOG_COLLAUDI\COLLAUDO A464\`); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-15.md`); i congedi del referee (`CONGEDO_REFEREE_2026-12-14_A463-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-15_A464-SEGUITO-1-VERIFICATO.md`, `CONGEDO_REFEREE_2026-12-16_A464-SEGUITO-2-VERIFICATO.md`, `CONGEDO_REFEREE_2026-12-16_A464-COLLAUDATO-TUTTO-VERDE.md`); il bundle del ramo di prova (`BUNDLE_2026-12-16_A464-RAMO-DI-PROVA-A464.bundle`); il referto di questo giro (`REFERTO_A465_GIRO-CANONICI-DOPO-A464_2026-12-17.md`).
 · **Sull'iPhone:** la build #976, la punta del ramo di prova `4310a3b7`, con lo stesso albero di master (`69238efa979bcad1b0332322240ae2b3fef91235`) [R, CONGEDO_REFEREE_2026-12-16_A464-COLLAUDATO-TUTTO-VERDE, par. 0; MISURE_CC_2026-12-16_A464-COMMIT].
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448), 4 (A454) e 5 (A456) fatti, A1 e A2 di CD010 (A461) e il mandato 6 nelle parti a (A462) e b (A464); prossimi il messaggio a CD (CD013) e il mandato 6c (SCALETTA v37, Sezione P, punto 15). CD: prossimo ID CD013, prossimo punto aperto 154 (CONGEDO_REFEREE_2026-12-16_A464-COLLAUDATO-TUTTO-VERDE, par. 0 [R]).
 · **Dove sta il resto:** bug e gravità in BUGS v108; specifiche, invarianti e regole R-δ in BOX5 V72 (la libreria che non si legge e il backup: il capitolo in coda); decisioni nel LIBRO v109 (le due scelte del 15/12 e le scelte su CD012: le due righe `2026-12-15`; «All» e le note per CD: la riga `2026-12-16`); ordine dei lavori nella SCALETTA v37, Sezione P, punto 15, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 21/12/2026 — V121 (mandato A468, il giro dei canonici dopo A467)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 21/12 e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `5da964f1292e7ba59801f5d7250907dc5a49738c` [M] (21/12, `git ls-remote`), A467; «iOS Signed Build» #991 (id 50667674380) e «F1 — Build Check (zero errors, zero warnings)» #172 (id 50728136311), verdi al primo tentativo [M] (21/12, `gh run list --commit` con lo sha a 40); 1803 prove eseguite, 1 saltata, 0 cadute [R, MISURE_CC_2026-12-20_A467-COMMIT]; 1804 funzioni di test [M]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal 17/12:** `9fb52734501d8c32eb7ec42681486ad6937db857` A465, il giro dei canonici dopo A464 (il giro del blocco V120, qui sopra); `5da964f1` A467, gli spiccioli del mandato 6c, la ricerca e la tastiera di Q-Live › Shows, coi seguiti 1-8 (squash di `a61ffe4f`, provato dal 17 al 20/12/2026). Il ramo di prova `build-check/a467-spiccioli-6c` è tolto da origin, dopo il bundle `BUNDLE_2026-12-20_A467-RAMO-DI-PROVA-A467.bundle` su E: (12342808 B, sha256 `4b551750272693580bdbabe070a95be300b8af30ed28a9159d89607a9bed9265`) [R, MISURE_CC_2026-12-20_A467-COMMIT].
 · **I canonici a questo giro:** LIBRO v110, BUGS v109, BOX5 V73, SCALETTA v38, BOX3 V121 (questo), l'indice degli ID con le righe A466, A467 e A468.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_FASE-1_M6C-PARTE-0_LA-MISURA_testo-consegnato_2026-12-17.txt`, `MANDATO_FASE-1_M6C-PARTE-A_GLI-SPICCIOLI_testo-consegnato_2026-12-17.txt`, `MANDATO_A467_SEGUITO-1_LA-FINE-DELLA-LISTA-E-LA-RICERCA_testo-consegnato_2026-12-18.txt`, `MANDATO_A467_SEGUITO-2_LA-TASTIERA-E-IL-NUMERO-DEI-TROVATI_testo-consegnato_2026-12-18.txt`, `MANDATO_A467_SEGUITO-3_LA-SFUMATURA-CON-LA-TASTIERA-E-LA-CASETTA_testo-consegnato_2026-12-19.txt`, `MANDATO_A467_SEGUITO-4_LA-SFUMATURA-IN-RITARDO-ALLA-CHIUSURA_testo-consegnato_2026-12-19.txt`, `MANDATO_A467_SEGUITO-5_LA-LISTA-INSIEME-ALLA-TASTIERA_testo-consegnato_2026-12-19.txt`, `MANDATO_A467_SEGUITO-6_LA-TENDA-E-L-IPAD_testo-consegnato_2026-12-19.txt`, `MANDATO_A467_SEGUITO-7_LA-PARTE-ALTA-LA-LISTA-E-IL-CAMPO_testo-consegnato_2026-12-19.txt`, `MANDATO_A467_SEGUITO-8_LA-X-E-LA-SCHEDA-VOLANTE_testo-consegnato_2026-12-20.txt`, `MANDATO_A467_COMMIT_testo-consegnato_2026-12-20.txt`, `MANDATO_GIRO-CANONICI-DOPO-A467_testo-consegnato_2026-12-21.txt`); le aperture delle chat del referee (`APERTURA_REFEREE_DOPO-A465-SU-MASTER_testo-consegnato_2026-12-17.txt`, `APERTURA_REFEREE_DOPO-A467-SU-MASTER_testo-consegnato_2026-12-21.txt`, `APERTURA_REFEREE_DOPO-M6C-A_testo-consegnato_2026-12-17.txt`, `APERTURA_REFEREE_DOPO-PROVA-A467-SEGUITO-1_testo-consegnato_2026-12-18.txt`, `APERTURA_REFEREE_DOPO-PROVA-A467-SEGUITO-4_testo-consegnato_2026-12-19.txt`, `APERTURA_REFEREE_DOPO-SEGUITO-8-A467_testo-consegnato_2026-12-20.txt`, `APERTURA_REFEREE_MANDATO-6C_testo-consegnato_2026-12-17.txt`, `APERTURA_REFEREE_MESSAGGIO-CD014-R_testo-consegnato_2026-12-17.txt`); i brief e i messaggi a CD (`BRIEF_CD_DOPO-COLLAUDO-A464_testo-consegnato_2026-12-17.txt`, `BRIEF_CD_DOPO-COLLAUDO-A467_testo-consegnato_2026-12-18.txt`, `BRIEF_CD_DOPO-MISURA-A466_testo-consegnato_2026-12-17.txt`, `BRIEF_CD_DOPO-PROVA-A467-SEGUITO-1_testo-consegnato_2026-12-18.txt`, `BRIEF_CD_DOPO-PROVA-A467-SEGUITO-5_2_testo-consegnato_2026-12-19.txt`, `BRIEF_CD_DOPO-PROVA-A467-SEGUITO-5_testo-consegnato_2026-12-19.txt`, `MESSAGGIO_PER_CD_CD010-R_testo-consegnato_2026-12-12.txt`, `MESSAGGIO_PER_CD_CD013-R2_testo-consegnato_2026-12-17.txt`, `MESSAGGIO_PER_CD_CD013-R_testo-consegnato_2026-12-17.txt`, `MESSAGGIO_PER_CD_CD014-R_testo-consegnato_2026-12-17.txt`; le risposte, CD013 _3, CD014 _2, CD015 _2, CD016 e CD017 coi loro fogli, in `DA_CD_PER_CC\17_12_2026\`, `DA_CD_PER_CC\18_12_2026\` e `DA_CD_PER_CC\19_12_2026\`); i referti di CC (`MISURE_CC_2026-12-17_A466-FASE-1-M6C-PARTE-0-LA-MISURA.md`, `MISURE_CC_2026-12-17_A467-SPICCIOLI-6C.md`, `MISURE_CC_2026-12-18_A467-SPICCIOLI-6C_SEGUITO-1.md`, `MISURE_CC_2026-12-18_A467-SPICCIOLI-6C_SEGUITO-2.md`, `MISURE_CC_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-3.md`, `MISURE_CC_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-4.md`, `MISURE_CC_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-5.md`, `MISURE_CC_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-6.md`, `MISURE_CC_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-7.md`, `MISURE_CC_2026-12-20_A467-SPICCIOLI-6C_SEGUITO-8.md`, `MISURE_CC_2026-12-20_A467-COMMIT.md`), coi diff (`DIFF_2026-12-17_A467-SPICCIOLI-6C.diff`, `DIFF_2026-12-18_A467-SPICCIOLI-6C_SEGUITO-1.diff`, `DIFF_2026-12-18_A467-SPICCIOLI-6C_SEGUITO-2.diff`, `DIFF_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-3.diff`, `DIFF_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-4.diff`, `DIFF_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-5.diff`, `DIFF_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-6.diff`, `DIFF_2026-12-19_A467-SPICCIOLI-6C_SEGUITO-7.diff`, `DIFF_2026-12-20_A467-SPICCIOLI-6C_SEGUITO-8.diff`) e i congedi; le verifiche del referee (`VERIFICA_REFEREE_CD013_2026-12-17.md`, `VERIFICA_REFEREE_CD013-2_2026-12-17.md`, `VERIFICA_REFEREE_CD013-3_2026-12-17.md`, `VERIFICA_REFEREE_A466_MISURA-6C_2026-12-17.md`, `VERIFICA_REFEREE_CD014_2026-12-17.md`, `VERIFICA_REFEREE_CD014-2_2026-12-17.md`, `VERIFICA_REFEREE_CD015_2026-12-18.md`, `VERIFICA_REFEREE_CD015-2_2026-12-18.md`, `VERIFICA_REFEREE_CD016_2026-12-18.md`, `VERIFICA_REFEREE_CD017_2026-12-19.md`, `VERIFICA_REFEREE_A467_SPICCIOLI-6C_2026-12-17.md`, `VERIFICA_REFEREE_A467_SEGUITO-1_2026-12-18.md`, `VERIFICA_REFEREE_A467_SEGUITO-2_2026-12-18.md`, `VERIFICA_REFEREE_A467_SEGUITO-3_2026-12-19.md`, `VERIFICA_REFEREE_A467_SEGUITO-4_2026-12-19.md`, `VERIFICA_REFEREE_A467_SEGUITO-5_2026-12-19.md`, `VERIFICA_REFEREE_A467_SEGUITO-6_2026-12-19.md`, `VERIFICA_REFEREE_A467_SEGUITO-7_2026-12-19.md`, `VERIFICA_REFEREE_A467_SEGUITO-8_2026-12-20.md`); i copioni delle prove, con gli esiti (`COPIONE_COLLAUDO_A467_2026-12-17.md`, `COPIONE_PROVA_A467_SEGUITO-1_2026-12-18.md`, `COPIONE_PROVA_A467_SEGUITO-2_2026-12-18.md`, `COPIONE_PROVA_A467_SEGUITO-3_2026-12-19.md`, `COPIONE_PROVA_A467_SEGUITO-4_2026-12-19.md`, `COPIONE_PROVA_A467_SEGUITO-5_2026-12-19.md`, `COPIONE_PROVA_A467_SEGUITO-6_2026-12-19.md`, `COPIONE_PROVA_A467_SEGUITO-7_2026-12-19.md`, `COPIONE_PROVA_A467_SEGUITO-8_2026-12-20.md`; i video e i registri in `LOG_COLLAUDI\`, nelle cartelle «COLLAUDO A467 …»); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-17.md`, `DECISIONI_MAURO_2026-12-18.md`); i congedi del referee (`CONGEDO_REFEREE_2026-12-17_A465-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-17_CD013-FIRMATO.md`, `CONGEDO_REFEREE_2026-12-17_CD014-VERIFICATO.md`, `CONGEDO_REFEREE_2026-12-17_M6C-A-CONSEGNATO.md`, `CONGEDO_REFEREE_2026-12-18_A467-SEGUITO-1-PROVATO.md`, `CONGEDO_REFEREE_2026-12-19_A467-SEGUITO-4-PROVATO.md`, `CONGEDO_REFEREE_2026-12-20_A467-SEGUITO-8-CONSEGNATO.md`, `CONGEDO_REFEREE_2026-12-21_A467-SU-MASTER.md`); il bundle del ramo di prova (`BUNDLE_2026-12-20_A467-RAMO-DI-PROVA-A467.bundle`); il referto di questo giro (`REFERTO_A468_GIRO-CANONICI-DOPO-A467_2026-12-21.md`).
 · **Sui telefoni:** la build #990, la punta del ramo di prova `a61ffe4f`, con lo stesso albero di master (`e41a44b5d12b9e2b291eb438b1bd2a9173653225`), sull'iPhone e sull'iPad [R, CONGEDO_REFEREE_2026-12-21_A467-SU-MASTER, par. 0].
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448), 4 (A454) e 5 (A456) fatti, A1 e A2 di CD010 (A461) e il mandato 6 nelle parti a (A462), b (A464) e c, pezzo A (A467); prossimi l'inventario delle note grafiche e il mandato 6c, parti B-F (SCALETTA v38, Sezione P, punto 16). CD: prossimo ID CD018, prossimo punto aperto 166 (CONGEDO_REFEREE_2026-12-21_A467-SU-MASTER, par. 0 [R]).
 · **Dove sta il resto:** bug e gravità in BUGS v109; specifiche, invarianti e regole R-δ in BOX5 V73 (la ricerca e la tastiera di Q-Live › Shows e gli spiccioli: il capitolo in coda); decisioni nel LIBRO v110 (le scelte su CD013, dopo A466 e su CD014, e l'editor degli show: le quattro righe `2026-12-17`; le scelte su CD015 e CD016 e la strada fino all'uscita: le due righe `2026-12-18`; la tenda di CD017: la riga `2026-12-19`); ordine dei lavori nella SCALETTA v38, Sezione P, punto 16, e le fasi dei ticket nel piano a fasi, seconda versione; come si usano i verificatori nelle schede v3.

════════════════════════════════════════════════════════════════════
STATO AL 21/12/2026 SERA — V122 (mandato A471, il giro dei canonici dopo A470)
════════════════════════════════════════════════════════════════════
⚠️ La versione corrente è nella riga 1. Questo blocco porta lo stato al 21/12 sera e soli rimandi: versioni, ticket e decisioni si leggono nei canonici, non qui. I blocchi di prima restano come sono.

 · **Master:** `master` = `origin/master` = `f0132d1f15353777ac934cebbf600278fa824e0f` [M] (21/12, `git ls-remote`), A468; «iOS Signed Build» #992 (id 50744986986), verde al primo tentativo [M] (21/12, `gh run list --commit` con lo sha a 40); 1804 funzioni di test [M]. Chi riprende rimisura: `git ls-remote origin refs/heads/master`, e la CI con lo sha a 40 (V99 (d)).
 · **Entrato su master dal blocco V121:** solo `f0132d1f` A468, il giro dei canonici dopo A467 (il giro di quel blocco, qui sopra). Nessun file di codice.
 · **I canonici a questo giro:** LIBRO v111, BUGS v110, BOX5 V74, SCALETTA v39, BOX3 V122 (questo), l'indice degli ID con le righe A469, A470 e A471.
 · **I documenti del giro,** in `HANDOFF/` su E:, fuori dal deposito (su C: quelli che i mandati hanno copiato): i mandati (`MANDATO_INVENTARIO-NOTE-GRAFICHE_testo-consegnato_2026-12-21.txt`, `MANDATO_INVENTARIO-PLAYER_testo-consegnato_2026-12-21.txt`, `MANDATO_GIRO-CANONICI-DOPO-A470_testo-consegnato_2026-12-21.txt`); le aperture delle chat del referee (`APERTURA_REFEREE_DOPO-A468-SU-MASTER_testo-consegnato_2026-12-21.txt`, `APERTURA_REFEREE_DOPO-A470-INVENTARIO-CHIUSO_testo-consegnato_2026-12-21.txt`); il brief a CD (`BRIEF_CD_DOPO-INVENTARIO-A469_testo-consegnato_2026-12-21.txt`; la risposta, `CD018_2026-12-21_CARATTERI-E-NOTE-SENZA-POSTO.md` e il suo foglio, in `DA_CD_PER_CC\21_12_2026\`); i referti di CC, l'inventario delle note grafiche (`MISURE_CC_2026-12-21_A469-INVENTARIO-NOTE-GRAFICHE.md`, `MISURE_CC_2026-12-21_A470-INVENTARIO-PLAYER.md`), coi congedi (`CONGEDO_CC_2026-12-21_A469-INVENTARIO-NOTE-GRAFICHE.md`, `CONGEDO_CC_2026-12-21_A470-INVENTARIO-PLAYER.md`); le verifiche del referee (`VERIFICA_REFEREE_A469_INVENTARIO-NOTE-GRAFICHE_2026-12-21.md`, `VERIFICA_REFEREE_A470_INVENTARIO-PLAYER_2026-12-21.md`, `VERIFICA_REFEREE_CD018_2026-12-21.md`); le decisioni di Mauro (`DECISIONI_MAURO_2026-12-21.md`); i congedi del referee (`CONGEDO_REFEREE_2026-12-21_A468-SU-MASTER.md`, `CONGEDO_REFEREE_2026-12-21_A470-INVENTARIO-CHIUSO.md`); il referto di questo giro (`REFERTO_A471_GIRO-CANONICI-DOPO-A470_2026-12-21.md`).
 · **Sui telefoni:** la build #990: l'albero dell'app è ancora quello di A467 [R, CONGEDO_REFEREE_2026-12-21_A470-INVENTARIO-CHIUSO, par. 0].
 · **In corso:** la Fase 1 del piano, coi mandati 1 (A443), 2 (A445), 3 (A448), 4 (A454) e 5 (A456) fatti, A1 e A2 di CD010 (A461) e il mandato 6 nelle parti a (A462), b (A464) e c, pezzo A (A467); l'inventario delle note grafiche è chiuso (A469, A470); prossimi il brief a CD per 160 A e il mandato 6c, parti B-F (SCALETTA v39, Sezione P, punto 17). CD: prossimo ID CD019, prossimo punto aperto 170 (CONGEDO_REFEREE_2026-12-21_A470-INVENTARIO-CHIUSO, par. 0 [R]).
 · **Dove sta il resto:** bug e gravità in BUGS v110; specifiche, invarianti e regole R-δ in BOX5 V74; decisioni nel LIBRO v111 (l'inventario chiuso, le scelte su CD018 e le tre cose che si decidono con Q-Stage: le tre righe `2026-12-21`); l'inventario delle note grafiche in HANDOFF su E:, fuori dal deposito (i referti di A469 e di A470, e la n. 185 nella verifica di A470); ordine dei lavori nella SCALETTA v39, Sezione P, punto 17, e le fasi dei ticket nel piano a fasi, seconda versione, e in BUGS; come si usano i verificatori nelle schede v3.
