# Workflow — Aggiungi iniziativa (AI)

> Comando: **"aggiungi iniziativa"**. Intake guidato derivato dagli slot reali di un'iniziativa già strutturata (modello: **138972**, poi 138975 / 144216). Slot presi da `docs/skill-originale-gestione-iniziative.md` §3, con la terminologia R9 e il salvataggio su git.

## Principi
- Niente menu a opzioni finte: le domande seguono gli **slot reali**.
- Prima gli **obbligatori A–D e L**; gli **opzionali E–I** si aprono **solo se Diego risponde "sì"** a "ci sono?".
- **Anteprima prima di scrivere**: si mostra lo schema compilato e si lasciano integrare i campi.
- L'ID è la numerazione **del cliente** (es. `144208`): se manca, si chiede, non si inventa.
- Si scrive solo in `governance/` (log, poi script su "rigenera"). `iniziative.yaml` e `iniziative/` si leggono soltanto: se l'iniziativa non è in `iniziative.yaml`, lo si segnala a Diego (l'anagrafica operativa si aggiorna fuori da questo workflow).
- Input tersi (R2): ambiguità marcate ❓, assunto dichiarato, "da confermare" nel log. % e RAG (R3) definitivi solo con conferma.

## Slot di un'iniziativa

**Obbligatori**
- **A) Anagrafica** — ID · Nome business · PRJ · Priorità (1/2/3) · Vendor (default PCLS) · **Go live** (release es. X10 / progressivo / data / da definire).
- **B) Referenti** — PM Poste · PM Tecnico · Referente fornitore (RTI).
- **C) Workstream — elenco libero.** Chiedere: *"Elencami i workstream (nome — owner — fase in corso)"*. Fasi ammesse: Sviluppo / Collaudo / Produzione / Pianificazione / Analisi / In esercizio / Change Request. Poi, per ciascuno: Sviluppo (da–a o ✓) · Collaudo (data / "da schedulare" / ✓) · Produzione (data / CHG / "—") · ambiente *cloud* oppure *on prem* · Note. Non proporre nomi di workstream: farli elencare.
- **D) Deliverable (5)** — HLD · Spec. Funzionale · Doc. Progettuale · Test List · Scheda sicurezza → ciascuno *prodotto / da fare / N/A* (spesso basta "solo HLD" / "tutto" / "nulla"; nello script corrispondono a `chipsHLD`, `chipsFull` o a un set dedicato).
- **L) Executive Summary** — % avanzamento · RAG (verde / ambra / rosso) · highlight della settimana (un punto, R7).

**Opzionali — prima "ci sono?" (sì/no), dettaglio solo se sì**
- **E) Milestone** — data + descrizione (+ RAG).
- **F) PROSSIME AZIONI (NA)** — voce · owner · cosa impatta (+ eventuale "propedeutica a DIPx").
- **G) DIPENDENZE (DIP)** — voce · owner · criticità · stato risoluzione (vincoli di partenza; nel deck in alto, 50/50 con Milestone).
- **H) Change Request** — voce + deliverable in linea (HLD / Spec. Funzionale / Test List: prodotto / da fare / N/A).
- **I) Segnalazioni pending** — voce · segnalatore · stato/note · data prev. ris. · criticità (default "da definire").

## Flusso operativo
1. Recuperare dal log (e in lettura da `iniziative.yaml` / `iniziative/<id>/PUNTO.md`) ciò che è **già noto** sull'ID e **non richiederlo**; segnalare i **conflitti da riconciliare** (es. iniziativa già censita come parcheggiata o con nome diverso).
2. Raccogliere A–D + L in un unico messaggio; per C elenco libero, poi date per workstream.
3. Per E–I chiedere "ci sono?" in blocco; aprire solo i presenti.
4. **Posizione nel deck**: chiedere dove va per importanza (ordine attuale: 138972, 144208, 138975, 144216) e se serve il Gantt nel cruscotto (sì per orizzonti lunghi; 138972 non lo ha).
5. **Anteprima**: mostrare lo schema compilato (slot per slot, con le ❓) e chiedere integrazioni.

## Dopo l'intake (solo dopo l'ok sull'anteprima)
1. Nel `project_log.md` (R8): riga in **Iniziative censite**, **Referenti**, **Matrice sintetica** e **Deliverable per fase**, **scheda completa** (anagrafica, workstream, NA/DIP/CR/segnalazioni, Executive Summary), nuove righe in **Azioni Aperte**, riga di **Storico**.
2. `docs/handoff.md` → "Ultimo stato noto" con la nuova iniziativa.
3. Se l'iniziativa è 138972, 144208 o 146055 e ha scadenze, segnalarlo: la traccia Scadenze si aggiorna separatamente con SC (R1).
4. **Deck solo su "rigenera"** (R5): nella posizione scelta la coppia **Cruscotto** (Gantt se previsto · Milestone | Dipendenze · PROSSIME AZIONI · Change Request · Segnalazioni) + **Dettaglio** (banner Referenti · Go live, 5 chip deliverable, tabella workstream con Note); nuova riga in **Macro Timeline** ed **Executive Summary**; **rinumerare** le pagine (`cruscotto()`, `focusDetail()`, `footer(s,n)` di TODO 2027 e Iniziative chiuse).
5. Commit `SAL gg/mm: aggiunta iniziativa <id>` (o dentro il commit della sessione SAL in corso).

## Manutenzione
Quando Diego integra uno slot nuovo (un campo ricorrente non previsto), aggiungerlo qui tra gli slot, alle domande di [aggiornamento settimanale](aggiornamento-settimanale.md), e annotarlo nello Storico del log.
