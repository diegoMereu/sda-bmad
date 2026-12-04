# governance/ — portafoglio del PM (ADI PCL-127)

Qui vive il **SAL settimanale di portafoglio** e la traccia **Scadenze** di Diego (PM Accenture su Poste/SDA). La gestisce l'agente PM **John** (`bmad-agent-pm`, personalizzato in `_bmad/custom/bmad-agent-pm.toml`).

**Rapporto con `iniziative/`**: `iniziative/` è la parte **operativa** (funzionali, SF/DP, `PUNTO.md` per iniziativa); `governance/` è il **portafoglio** del PM. La governance può **leggere** `iniziative.yaml` e `iniziative/<id>/PUNTO.md` per gli stati, ma **non scrive mai** in `iniziative/`. Il dato che entra nel SAL passa da Diego o dal `PUNTO.md` e va comunque confermato (R3).

Questo file è la **fonte vincolante** per comandi, regole e flusso: John lo carica all'attivazione.

## Struttura

```
governance/
  README.md                  questo file
  package.json               dipendenza pptxgenjs (npm install qui)
  sal/project_log.md         stato di progetto: fonte di verità del SAL
  sal/build_sal.js           generatore del deck SAL (Node + pptxgenjs)
  sal/todo-2027.md           fonte della slide "TODO 2027" del SAL
  scadenze/scadenze_log.md   traccia Scadenze (138972, 144208, 146055): fonte di verità
  scadenze/build_scadenze.js generatore del deck Scadenze (legge scadenze_log.md)
  docs/specifica-deck-sal.md specifica tecnica del deck (rete di sicurezza per ricreare lo script)
  docs/handoff.md            ripartenza rapida: come si lavora, dati aperti, ultimo stato, divergenze
  docs/skill-originale-*.md  le due SKILL del progetto claude.ai, solo come riferimento storico
  workflows/*.md             un file per comando di John
  tools/confronta_pptx.py    testo di un deck slide per slide e confronto tra due deck
  output/                    gitignored: .pptx, .pdf, immagini, deck di riferimento
```

## Comandi (menu di John)

| Codice | Comando | Workflow |
|--------|---------|----------|
| AS | aggiornamento settimanale | [workflows/aggiornamento-settimanale.md](workflows/aggiornamento-settimanale.md) |
| ST | stato `<iniziativa\|stream>` | [workflows/stato.md](workflows/stato.md) |
| AI | aggiungi iniziativa | [workflows/aggiungi-iniziativa.md](workflows/aggiungi-iniziativa.md) |
| RG | rigenera (deck SAL) | [workflows/rigenera.md](workflows/rigenera.md) |
| SC | scadenze | [workflows/scadenze.md](workflows/scadenze.md) |
| CM | comunicazione (bozza mail) | [workflows/comunicazione.md](workflows/comunicazione.md) |

Si invocano da John (`/bmad-agent-pm`, poi il codice) o in linguaggio naturale ("aggiornamento settimanale", "a che punto è la 144208?", "rigenera"). PT resta la voce del `PUNTO.md` operativo.

## Regole R1–R10 (vincolanti)

- **R1 Due tracce indipendenti.** SAL (`sal/build_sal.js` + `sal/project_log.md`) e Scadenze (`scadenze/build_scadenze.js` + `scadenze/scadenze_log.md`, iniziative 138972, 144208, 146055) non si toccano mai nella stessa operazione. Lo script Scadenze non importa nulla dal SAL: ne copia solo le convenzioni.
- **R2 Input tersi.** Diego scrive aggiornamenti brevi: si propone un recap consolidato con le ambiguità marcate ❓; non ci si blocca, si procede con l'assunto dichiarato e lo si annota nel log come "da confermare".
- **R3 % e RAG.** Le variazioni le propone l'agente; diventano definitive solo con conferma esplicita di Diego. Senza conferma restano invariate (e si scrive "invariati in attesa di conferma").
- **R4 Invarianza.** Ciò che non viene menzionato resta com'era la settimana prima.
- **R5 Prima log e script, poi deck.** Il deck si rigenera solo su "rigenera".
- **R6 Propagazione.** Ogni dato cambiato si aggiorna in tutti i punti dove compare: Executive Summary, milestone, Gantt, workstream, NA/DIP, Macro Timeline (nota e linea OGGI), copertina, TODO 2027, riferimenti incrociati; nel log: scheda, tabella filoni, Azioni Aperte, matrice, "Ultimo stato noto" in `docs/handoff.md`.
- **R7 Executive Summary.** Un punto per iniziativa; le novità della settimana in **grassetto blu** (`{t:"…",nw:1}`), quelle della settimana prima tornano normali; il contesto superato si elimina.
- **R8 Modifiche sicure.** Sostituzioni esatte con guardia di unicità (`assert s.count(old)==1`, oppure Edit con stringa unica), mai riscritture di blocchi.
- **R9 Terminologia.** "PROSSIME AZIONI" con NA1…, "DIPENDENZE" con DIP1…, "Go live" (mai "Release" né "Open Point"/OP); "138972" senza "Fase 1"; ambienti *cloud* oppure *on prem*, mai affiancati a "mondo new/old".
- **R10 Data SAL.** Si sposta la linea OGGI (`today.m = indiceMese + giorno/giorniMese`, Giu=0 … Dic=6, Gen=7; `today.d="gg/mm"`), si aggiornano copertina (data e settimana), sottotitolo e nota dell'Executive Summary e la costante `SAL_DATA` (YYYYMMDD) in testa a `build_sal.js`.

## Flusso di una sessione SAL

1. Leggere `sal/project_log.md`, `docs/handoff.md` e `sal/todo-2027.md`; verificare la coerenza log ↔ `build_sal.js` (data, NA, % e RAG, highlight). Se divergono, **segnalarlo prima di tutto**.
2. Raccogliere gli aggiornamenti iniziativa per iniziativa ([aggiornamento settimanale](workflows/aggiornamento-settimanale.md)).
3. Recap consolidato con le ❓ (R2) e le proposte di % e RAG (R3).
4. Modifiche secondo R8 sul log (storico, schede, azioni, decisioni), su `todo-2027.md` e sullo script (R6, R7, R10).
5. Conferma in 3-5 righe.
6. Solo su "rigenera": build, validazione, PDF, QA, consegna ([rigenera](workflows/rigenera.md)).
7. Commit git: **un commit per sessione SAL**, messaggio `SAL gg/mm: <sintesi>`, solo file di `governance/`, poi `git pull --rebase --autostash` e `git push`. Mai `git add -A`.

## Pipeline e prerequisiti

- **Node ≥ 18** (in uso v24) e `pptxgenjs` locale: `cd governance && npm install` (crea `node_modules/`, ignorato da git).
- **Python con python-pptx** per la validazione testuale.
- **LibreOffice e poppler** per PDF e QA visiva: **oggi non installati**. Finché mancano, la QA visiva non si fa e va dichiarato nella consegna.

```bash
# SAL (output di default: governance/output/SAL_PCL127_<SAL_DATA>.pptx; oppure argomento o SAL_OUT)
node governance/sal/build_sal.js
# Scadenze (output di default: governance/output/SCADENZE_PCL127_<data riferimento>.pptx; oppure argomento o SCAD_OUT)
node governance/scadenze/build_scadenze.js

# Validazione testuale: numero di slide e testi, contro il deck precedente
python -I governance/tools/confronta_pptx.py governance/output/SAL_PCL127_<nuovo>.pptx governance/output/SAL_PCL127_<precedente>.pptx

# PDF e QA visiva (quando LibreOffice e poppler ci saranno)
soffice --headless --convert-to pdf --outdir governance/output governance/output/SAL_PCL127_<data>.pptx
pdftoppm -jpeg -r 105 governance/output/SAL_PCL127_<data>.pdf governance/output/slide
# poi guardare governance/output/slide-NN.jpg: nessuna sezione oltre il footer (y=7.02)
```

Su Windows: LibreOffice da <https://www.libreoffice.org> (o `winget install TheDocumentFoundation.LibreOffice`), `soffice.exe` in `C:\Program Files\LibreOffice\program\`; poppler da `winget install oschwartz10612.Poppler` (o pacchetto "poppler-windows"), con `pdftoppm` nel PATH.

## Regole di repo

- Nessun dato di produzione (nomi clienti, indirizzi, CF, P.IVA) nei file di `governance/`, neanche negli esempi: solo nomi di campo.
- I `.pptx`, i PDF e le immagini restano in `output/` e non si versionano.
- Lingua italiana; nomi file ASCII.
