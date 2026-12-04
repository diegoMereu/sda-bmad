# Workflow — Scadenze (SC)

> Traccia **Scadenze**, separata dal SAL (R1): attività aperte con owner, data di fine e stato per **138972**, **144208** e **146055** (quest'ultima chiusa: solo storico). Fonte di verità: `governance/scadenze/scadenze_log.md`; deck generato da `governance/scadenze/build_scadenze.js`, che legge la tabella "Attività" del log (nessun dato duplicato nello script).

## Principi
- **R1**: in questo workflow non si toccano `governance/sal/` né il deck SAL; nello stesso commit non entrano file della traccia SAL. Se un aggiornamento cambia anche lo stato SAL (es. una NA chiusa), lo si segnala e si rimanda ad AS.
- Il `project_log.md` si **legge** per allineare ID e diciture (A-xx, NAx); non si scrive.
- Input tersi (R2) con ❓ e assunti "da confermare"; invarianza (R4); modifiche sicure (R8); terminologia R9.
- Il deck si genera solo su richiesta ("genera le scadenze", "rigenera le scadenze").

## Passi
1. **Lettura**: `scadenze/scadenze_log.md` (tabella Attività e Storico) e, in sola lettura, Azioni Aperte e schede 138972 / 144208 / 146055 del `project_log.md`.
2. **Coerenza**: segnalare per prime le attività aperte nel log SAL che mancano qui, o chiuse lì e ancora aperte qui (con ID).
3. **Raccolta** (un solo messaggio a Diego):
   - **data di riferimento** (default: oggi);
   - per le attività **da definire**: c'è una data di fine pianificata?
   - attività **scadute** (rosse): chiuse, ripianificate (nuova data) o ancora aperte?
   - attività **nuove** (iniziativa · attività · owner · data) o **chiuse** (data effettiva)?
4. **Recap** con ❓ e assunti; poi modifiche su `scadenze_log.md` (R8):
   - riga della tabella Attività: `Tipo` P→E e `Stato` → `Chiusa` alla chiusura, con la data effettiva in `Data fine`; nuova riga con `ID` A-xx se esiste nel log SAL, altrimenti `S-xx` progressivo;
   - `**Data di riferimento:**` aggiornata;
   - riga `> Aggiornato: …` e riga di **Storico**.
   Le colonne della tabella non si rinominano né si riordinano: lo script le verifica e si ferma se cambiano.
5. **Generazione** (su richiesta):
   ```bash
   node governance/scadenze/build_scadenze.js
   # -> governance/output/SCADENZE_PCL127_<YYYYMMDD della data di riferimento>.pptx
   # varianti: argomento <file.pptx>, SCAD_OUT=<file>, SCAD_DATA=gg/mm/aaaa (data di riferimento senza toccare il log)
   python -I governance/tools/confronta_pptx.py governance/output/SCADENZE_PCL127_<data>.pptx
   ```
   Struttura attesa: **Cover** · **Riepilogo scadenze** (tessere scadute / entro 7 giorni / future / da definire, poi le aperte in ordine di data, 12 righe per slide) · **una slide per iniziativa** (aperte per data, poi chiuse dalla più recente; si divide oltre 12 righe). Con i dati al 04/12: 7 slide.
   QA visiva come nel workflow [rigenera](rigenera.md) quando LibreOffice e poppler ci saranno; intanto controllo che nessuna forma superi y=6.95.
6. **Consegna**: percorso del deck, conteggi per classe, attività scadute in evidenza.
7. **Commit** separato dal SAL: `Scadenze gg/mm: <sintesi>`, solo file di `governance/scadenze/`, poi `git pull --rebase --autostash` e `git push`.

## Classificazione (rispetto alla data di riferimento)
| Classe | Regola | Colore |
|--------|--------|--------|
| Scaduta | data di fine < riferimento, attività non chiusa | rosso |
| Entro 7 giorni | 0–7 giorni dalla data di riferimento | ambra |
| Futura | oltre 7 giorni | verde |
| Da definire | data "da definire" | grigio |
| Chiusa | `Stato = Chiusa` (solo nelle slide per iniziativa) | navy |
