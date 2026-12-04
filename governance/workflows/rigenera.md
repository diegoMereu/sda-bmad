# Workflow — Rigenera il deck SAL (RG)

> Solo su richiesta esplicita ("rigenera", "aggiorna le slide") — R5. Presuppone log e script già aggiornati (workflow AS). Non tocca la traccia Scadenze (R1).

## Prerequisiti
- `governance/node_modules/` presente; se manca: `cd governance && npm install`.
- python-pptx per la validazione testuale.
- LibreOffice (`soffice`) e poppler (`pdftoppm`) per PDF e QA visiva: **oggi non installati**. Se mancano, si salta il passo 4 e lo si dichiara nella consegna.

## Passi
1. **Controllo pre-build** su `governance/sal/build_sal.js`:
   - `SAL_DATA`, copertina, sottotitolo e nota Exec, linea OGGI (`today.m`, `today.d`) alla data del SAL (R10);
   - grassetto blu (`nw:1`) solo sulle novità della settimana (R7);
   - terminologia R9 (`grep -n "Release\|Open Point\|OP[0-9]\|Fase 1\|mondo new\|mondo old" governance/sal/build_sal.js` non deve trovare testo visibile in slide);
   - numerazione pagine coerente (14 slide al 04/12: TODO 2027 = 12-13, Iniziative chiuse = 14).
2. **Build**:
   ```bash
   node governance/sal/build_sal.js
   # -> governance/output/SAL_PCL127_<SAL_DATA>.pptx (oppure: node governance/sal/build_sal.js <file.pptx>, o SAL_OUT=<file>)
   ```
3. **Validazione testuale** contro il deck precedente (ultimo consegnato in `governance/output/`):
   ```bash
   python -I governance/tools/confronta_pptx.py governance/output/SAL_PCL127_<nuovo>.pptx governance/output/SAL_PCL127_<precedente>.pptx
   ```
   Le differenze devono essere **solo** quelle della settimana (data, voci toccate). Ogni differenza inattesa si spiega o si corregge nello script, non alla cieca.
4. **PDF e QA visiva** (quando LibreOffice e poppler ci sono):
   ```bash
   soffice --headless --convert-to pdf --outdir governance/output governance/output/SAL_PCL127_<data>.pptx
   pdftoppm -jpeg -r 105 governance/output/SAL_PCL127_<data>.pdf governance/output/slide
   ```
   Guardare le `slide-NN.jpg` delle slide toccate e sempre dei cruscotti densi (138972, 144208) e della TODO 2027: nessuna sezione oltre il footer (y=7.02), nessun testo tagliato nelle note (≤ 2 righe a font 8). Se sfora: ridurre `rH`, `naH`, l'altezza delle righe o le milestone (vedi "Regole anti-overflow" nella specifica).
   Finché manca LibreOffice, controllo minimo: nessuna forma oltre y=6.95 sopra il footer (python-pptx, `shape.top + shape.height`).
5. **Consegna**: percorso del `.pptx` (e del PDF se c'è), elenco delle slide cambiate, esito della validazione, QA visiva fatta / non fatta.
6. **Commit**: solo se lo script è cambiato durante la rigenerazione (fix di overflow, ecc.): `SAL gg/mm: rigenerazione deck (<sintesi>)`. I `.pptx`/`.pdf`/`.jpg` restano in `governance/output/`, non versionati.
