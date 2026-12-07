# Specifica tecnica del deck SAL

> Spostata qui dal `project_log.md` (sezione "Specifica tecnica del deck SAL") il 04/12/2026. Permette di ricostruire `governance/sal/build_sal.js` se andasse perso; l'implementazione fedele resta lo script.
>
> La sezione "Struttura deck" è aggiornata al 04/12 (14 slide con la TODO 2027 su due pagine). Le altre sezioni sono quelle originali del log.
>
> ⚠️ **Disallineamenti noti con lo script** (rilevati il 04/12, non corretti: si sistemano con Diego):
> - **Macro Timeline**: lo script ha l'asse **Giu → Gen** (8 tacche, 4 righe: 138972, 144208, 138975, 144216) e in legenda la fase **Switch clienti** (`PURPLE 7B3FAE`, assente dalla palette qui sotto).
> - **Executive Summary**: 4 righe, non 5; le voci in array possono essere `{t, nw:1}`, rese in **grassetto blu** (novità della settimana, R7).
> - **Deliverable**: 144208 usa `chips208` (tutto prodotto tranne Scheda sicurezza), non `chipsHLD`. Il Gantt di 144213 non c'è più (iniziativa chiusa).
> - **Cruscotto**: la firma reale ha un 13° parametro `naH` (altezza righe PROSSIME AZIONI); le NA possono avere `n` esplicito (es. `n:6`) per mantenere la numerazione dopo una chiusura. Esiste anche `segnalazioniSlide(id, sub, seg, page)`, oggi non usata.

## Ambiente e pipeline (questo repo)
- Node ≥ 18 con `pptxgenjs` installato in locale: `cd governance && npm install` (una volta; `node_modules/` è in `.gitignore`).
- Build: `node governance/sal/build_sal.js [file.pptx]`. Senza argomento usa `SAL_OUT` se impostata, altrimenti `governance/output/SAL_PCL127_<SAL_DATA>.pptx` (costante `SAL_DATA` in testa allo script, da aggiornare con la data del SAL, R10).
- Validazione testuale: `python -I governance/tools/confronta_pptx.py NUOVO.pptx PRECEDENTE.pptx` (numero di slide e testi slide per slide).
- QA visiva e PDF (richiedono LibreOffice e poppler, oggi non installati): `soffice --headless --convert-to pdf --outdir governance/output governance/output/SAL_PCL127_<data>.pptx` → `pdftoppm -jpeg -r 105 governance/output/SAL_PCL127_<data>.pdf governance/output/slide` → guardare `slide-NN.jpg`.

## Palette (hex)
BLUE `0846B8` (titoli) · NAVY `002B7F` · YELLOW `FFDD00` (banda header/footer, pill Go live) · GREEN `2E9E4F` · AMBER `F5A623` · RED `D0021B` · GRAY `B4B6BA` · MGRAY `8A8C90` · DGRAY `58595B` · LGRAY `ECECEE` · TINT `F5F7FB` (fondo tenue) · GREENBG `E6F4EA` · INK `2B2B2E` · WHITE.
RAG: verde=on track, ambra=a rischio, rosso=critico, grigio=non avviato.

## Convenzioni brand/terminologia
- Copertina: cartiglio **RTI** (non "Team Accenture").
- Etichetta rilascio = **Go live** (mai "Release").
- Sezione azioni = **PROSSIME AZIONI**, sigle **NA1/NA2…** (mai "Open Point/OP").
- Dipendenze = sigla **DIP1/DIP2**; le NA che le sciolgono riportano "propedeutica a DIPx".
- Footer giallo: "Posteitaliane" + "ADI PCL-127 · SAL Settimanale · Confidenziale · v1.0" + numero pagina (box grigio).
- Header ogni slide: titolo 26pt blu ("Focus <ID>") + sottotitolo maiuscolo grigio + banda gialla (y≈1.28).

## Struttura deck (ordine e numerazione attuali = 14 slide, dal 04/12)
1. **Cover** (RTI, data SAL + settimana)
2. **Macro Timeline** (roadmap giu 2026 → gen 2027, Giu=0 … Gen=7)
3. **Executive Summary**
4-5. **138972** cruscotto + dettaglio
6-7. **144208** cruscotto + dettaglio
8-9. **138975** cruscotto + dettaglio
10-11. **144216** cruscotto + dettaglio
12-14. **TODO 2027** (fonte `governance/sal/todo-2027.md`, tre pagine)
15. **Iniziative chiuse** (144213, 146055)
> L'ordine iniziative segue l'importanza: 138972, 144208, 138975, 144216. Le iniziative chiuse escono dal corpo e vanno nella slide finale. Inserendo/rimuovendo slide, **rinumerare** le pagine passate come argomento (`cruscotto()`, `focusDetail()`, `footer(s,n)` delle slide fisse).

## Slide 12-14 — TODO 2027
- Fonte di verità: `governance/sal/todo-2027.md`. Le voci si cambiano **prima nel .md, poi nella slide** (R6); nella slide i testi sono **sintetizzati**, il dettaglio resta nel .md.
- Funzione `todoSlide(sub, sez, page)`, tre pagine: **12** = S switch clienti (avvio attività 2027, S1-S5) + A; **13** = B + C + D1-D4; **14** = D5-D8 ("segue").
- Blocchi tabellari, uno per sezione: titolo di sezione (10pt blu maiuscolo) · testata navy (h 0.28) · righe a font 8 con fondo alternato TINT.
- Colonne: dot · **#** (0.45) · **Iniziativa** (1.05) · **Componente / attività** (1.8) · **Descrizione** (resto, ~5.6; eventuale nota o "da completare" accodata con " · ") · **Inizio** (0.85) · **Fine** (0.85) · **Stato** (1.3). Date "da definire" in grigio corsivo; nei dati della riga `da`, `a`. I **Vincoli** stanno solo nel .md (tolti dalla slide il 07/12).
- Dot e colore dello stato per sezione: **S** switch clienti, da avviare = PURPLE · **A** da rilasciare = AMBER · **B** in produzione, da completare = AMBER · **C** da autorizzare = BLUE · **D** nuove richieste, da pianificare = GRAY.
- Altezza riga in `rh` (0.32-0.36 una o due righe, 0.56 tre righe). Al 04/12 la pagina 12 arriva a y≈6.15, la 13 a y≈4.35: se si sfora il footer (y=7.02) spostare sezioni fra le due pagine.

## Slide 15 — Iniziative chiuse
- Una card per iniziativa chiusa: ID, nome, pill CHIUSA, PRJ; riga meta **Data chiusura · rilascio in produzione** · Ambiente (*cloud* oppure *on prem*, R9) · Referenti; 5 chip deliverable (prodotto / non emesso / Non applicabile); **Esito** senza ripetere la data.

## Slide 2 — Macro Timeline
- Funzione `macroTimeline(page)`. Asse **mesi Giu→Dic** (7 tacche), 1 **riga per iniziativa**.
- Ogni riga: label a sx (width 3.2) + fasi macro contigue **Analisi (NAVY) → Sviluppo (BLUE) → Collaudo (AMBER)** come barre; marker **rilascio in prod** = pallino GREEN (OVAL); **Go live** = quadrato ruotato 45° GREEN + **pill gialla "GO LIVE <data>"** + linea verde tratteggiata (molto evidente).
- **Linea "OGGI"**: linea verticale grigia (MGRAY) che attraversa tutta la griglia + pill grigia "OGGI gg/mm" in alto. Posizione `today.m = meseIndex + giorno/giorniMese` (Giu=0…Dic=6). Aggiornarla ad ogni SAL con la data della settimana.
- Legenda: Analisi · Sviluppo · Collaudo · Rilascio in prod · Go live. Nota "vista macro (indicativa)".
- Nota: `pptxgenjs` **non** supporta TRIANGLE/DIAMOND → usare OVAL e RECTANGLE con `rotate:45`.

## Slide 3 — Executive Summary
- Tabella: colonne **Iniziativa · Stato (dot RAG) · Avanzamento (barra + %) · Highlight della settimana**.
- 1 riga per iniziativa (oggi 5). `hi` può essere stringa **oppure array** (→ reso a **punti puntati**, usato per 138972).
- Sottotitolo con "settimana al gg/mm/aaaa". Legenda RAG in alto a dx. Nota di piede su release/perimetri.

## Cruscotto (per iniziativa) — funzione `cruscotto(id, sub, hasGantt, gRows, mils, imps, page, rowH, cr, seg, dep, gAxis)`
Ordine verticale delle sezioni (cursore `y0`, tutto compatto per non sforare il footer):
1. **GANTT** (solo se `hasGantt`): `drawGantt(s, gTop, gRows, mils, rowH, gAxis)`.
   - Default asse **30/06→28/07** con griglia fitta (30/06·03/07·07/07·10/07·14/07·17/07·21/07·24/07·28/07), `span=28`.
   - `gRows=[{lab, seg:[[startDay,endDay,color,dash]]}]`; `dash=true` → barra tratteggiata grigia = "da pianificare". Colori barre: Sviluppo BLUE, Collaudo AMBER, Produzione GREEN.
   - `mils=[{d,day,rag,desc}]` → linee verticali tratteggiate colore RAG.
   - **Orizzonte lungo** (per iniziative che sforano luglio, es. 144208): passare `gAxis={span, grid:[[lab,day],…]}`. Es. 144208: `span:130, grid:[["Lug",0],["Ago",31],["Set",62],["Ott",92],["Nov",123]]`, con Go live 01/10 (day 92).
2. **Testata Milestone | Dipendenze**:
   - Se `dep` presente → **50/50**: sx **MILESTONE** (chip verticali compatti), dx **DIPENDENZE** tabella `Dipendenza(DIP1…) · Owner · Criticità · Stato`. `dep=[{voce, owner, crit, stato, rag}]`.
   - Se `dep` assente → **MILESTONE a tutta larghezza** (chip orizzontali). `mils` come sopra (usa `d` e `desc`).
3. **PROSSIME AZIONI**: tabella navy `Prossima azione(NA1…) · Owner · Cosa impatta`. `imps=[{rag,voce,owner,impatto}]`.
4. **CHANGE REQUEST** (opz., `cr`): tabellina `Change Request · HLD · Spec. Funzionale · Test List`; ogni cella = dot+testo con stato `done`(prodotto/verde) / `todo`(da fare/blu) / `na`(N/A/grigio). `cr={rows:[{name,hld,spec,test}]}`.
5. **SEGNALAZIONI PENDING** (opz., `seg`): tabella `Segnalazione · Segnalatore · Stato/Note · Data prev. ris. · Criticità`. `seg=[{voce,seg,note,data,crit,rag}]`; default "da definire" per data/crit mancanti.

## Dettaglio (per iniziativa) — funzione `focusDetail(id, sub, ref, rel, chips, rows, page, opts)`
1. **Banner Referenti · Go live** (fascia evidente: fondo TINT, barra accento NAVY, testo 12pt bold). `relLine(s, ref, rel)`.
2. **5 chip deliverable**: HLD · Spec. Funzionale · Doc. Progettuale · Test List · Scheda sicurezza. Set:
   - `chipsFull` = tutti prodotti (Scheda "fatta").
   - `chipsHLD` = solo HLD prodotto, resto "da fare".
   - `chips216` = HLD prodotto, SF "da fare", **DP = N/A ("na")**, Test List "da fare", Scheda "da fare".
   - Assegnazione attuale: 138972→chipsFull; 144208→chipsHLD; 138975→chipsHLD; 144213→chipsFull; 144216→chips216.
3. **Tabella workstream**: `Workstream · Owner · Fase in corso · Sviluppo · Collaudo · Produzione · Note`.
   - `rows=[{name, owner, rag, stato, svil, coll, prod, note}]`; `svil/coll/prod` accettano stringa **o** `{t,done:true}` → rende **✓ verde**. Testi tipo "da schedulare/da definire/da pianificare/N/A/—" resi in grigio (muted). `note` = testo libero.
   - **Colonne** (`focusCols`): la **colonna Note** è stata allargata (x 10.6, w ~2.18") restringendo owner/date, per far entrare note su 2 righe senza taglio. Tenere le note **brevi** (≤ ~2 righe a font 8).
   - `opts.rH` regola l'altezza riga (ridurla se molte righe: es. 138972 rH **0.38** con 10 righe; 144208 rH 0.40 con 7 righe).

## Regole anti-overflow (importante)
- Il footer è a y=7.02: ogni cruscotto/dettaglio va verificato via QA immagine. Se una sezione sfora, ridurre `rH`, l'altezza righe delle tabelle o le milestone.
- Cruscotti densi (es. 138972: milestone+PA+CR+segnalazioni) richiedono dimensioni compatte (font 8-8.5). Le segnalazioni hanno colonne Data prev. ris./Criticità.

## Stato assegnazioni correnti (dati che popolano lo script)
- **Deliverable**: 138972 e 144213 = tutto prodotto; **144208** = HLD ✅ · SF ✅ · DP ✅ · Test List ✅ · Scheda sicurezza da fare; 138975 e 144216 = solo HLD.
- **Gantt**: presente su 144208 (orizzonte lungo), 138975, 144213, 144216; **assente su 138972** (troppo compresso, usa solo milestone chip).
- **Dipendenze**: valorizzate su 144216 (DIP1 ttREPO) e 144208 (DIP1 Sistema BEP).
- **Change Request + Segnalazioni Pending**: solo su 138972.
- **Macro Timeline righe**: 138972, 144208, 138975, 144213, 144216. Linea OGGI = data ultimo SAL.

