# Workflow — Aggiornamento settimanale SAL (AS)

> Comando: **"aggiornamento settimanale"** (o "prepariamo il SAL"). Raccoglie gli avanzamenti con le domande giuste, li storicizza nel `project_log.md` e nello script e, **solo su richiesta esplicita**, rigenera il deck.
> Derivato da `docs/skill-originale-aggiornamento-settimanale.md`, adeguato alle regole R1–R10 del [README](../README.md) e al repo git.

## 0. Principi
1. **Fonte di verità: `governance/sal/project_log.md`.** Leggerlo interamente prima di iniziare, insieme a `docs/handoff.md`, `sal/todo-2027.md` e `sal/build_sal.js`.
2. **Coerenza prima di tutto.** Se log e script divergono (data, NA, % e RAG, highlight, TODO 2027), **segnalarlo per primo** con l'elenco puntuale; non correggere senza conferma.
3. **Modalità guidata:** iniziativa per iniziativa; si saltano quelle dichiarate "invariate" (R4).
4. **Input tersi (R2):** non bloccarsi. Si propone un recap con le ambiguità marcate ❓, si procede con l'assunto dichiarato e lo si annota nel log come "da confermare".
5. **% e RAG (R3):** si propongono, diventano definitivi solo con conferma esplicita.
6. **Deck solo su "rigenera" (R5).** Altrimenti ci si ferma a log + script + commit.
7. **Solo traccia SAL (R1):** in questo workflow non si tocca `governance/scadenze/`. Se un aggiornamento riguarda una scadenza, lo si segnala e si rimanda al comando SC.
8. Fonti operative in sola lettura: `iniziative.yaml` e `iniziative/<id>/PUNTO.md` possono suggerire novità; si propongono a Diego, non si scrivono in `iniziative/`.
9. Italiano, tono diretto.

## 1. Avvio — dati trasversali del SAL
Chiedere in un unico messaggio:
1. **Data del SAL** (settimana di riferimento, di solito dal giorno dopo il SAL precedente alla data). Aggiorna (R10):
   - linea **OGGI** della Macro Timeline: `today.d="gg/mm"`, `today.m = indiceMese + giorno/giorniMese` con **Giu=0, Lug=1, Ago=2, Set=3, Ott=4, Nov=5, Dic=6, Gen=7** (l'asse oggi arriva a gennaio 2027); controllare anche le righe con barra o nota "fino a oggi" (es. tratteggio 138972);
   - **copertina** (data estesa + "Aggiornamento al gg/mm/aaaa · settimana gg/mm → gg/mm") e **sottotitolo** e nota dell'Executive Summary ("Dati al gg/mm");
   - costante `SAL_DATA` (YYYYMMDD) in testa a `build_sal.js`.
2. **Nuove iniziative?** Se sì → workflow [aggiungi iniziativa](aggiungi-iniziativa.md), poi si torna qui.
3. **Quali iniziative hanno avuto avanzamenti** questa settimana? Le altre restano invariate (R4).
4. **TODO 2027: voci nuove, chiuse o cambiate di stato?** (vedi §2.H)

## 2. Per ogni iniziativa con avanzamenti — domande guidate
Solo le domande pertinenti; le sezioni invariate si saltano.

### A. Workstream / stream
Per ogni stream toccato:
- **fase in corso** cambiata? (Sviluppo / Collaudo / Produzione / Pianificazione / Analisi / In esercizio / Change Request);
- **date**: sviluppo (da–a o ✓ concluso) · collaudo (data / "da schedulare" / ✓) · produzione (data / CHG / "—"); ambiente *cloud* oppure *on prem* (R9);
- **owner** cambiato? **note** da aggiungere? nuovi stream?
### B. Milestone
- Raggiunte (spuntare), spostate (nuova data), nuove (data + descrizione + RAG)?
### C. PROSSIME AZIONI (NA)
- NA chiuse? NA nuove (voce · owner · cosa impatta · RAG)? Una NA chiusa **non** rinumera le altre: le successive tengono il numero (`n:` esplicito nello script).
- Qualche NA è propedeutica a una dipendenza? → rimando "propedeutica a DIPx".
### D. DIPENDENZE (DIP) — vincoli di partenza
- Nuove (voce · owner · criticità · stato risoluzione)? Risolte o cambiate di stato/criticità?
- Nel deck: testata 50/50 **Milestone | Dipendenze**, solo dove valorizzata.
### E. Change Request
- Nuove CR (voce + HLD / Spec. Funzionale / Test List: prodotto / da fare / N/A)? Avanzamento dei deliverable sulle CR esistenti?
### F. Segnalazioni pending *(dove previste; oggi nessuna attiva, 138972 le ha avute)*
- Nuove segnalazioni o cambi di stato? Data prevista risoluzione e criticità (se ignote: "da definire").
### G. Sintesi per l'Executive Summary
- **% avanzamento** e **RAG** proposti (R3: conferma esplicita);
- **highlight della settimana**: un punto per iniziativa (R7), novità in grassetto blu;
- **Go live** confermato o spostato?
### H. TODO 2027
- Voci **nuove**, **chiuse** (es. rilasciate in produzione, autorizzate) o **cambiate di stato/sezione** (S switch clienti in produzione · A da rilasciare · B in produzione da completare · C da autorizzare · D nuove richieste)?
- **Date e vincoli**: per le voci toccate chiedere **Inizio** e **Fine** pianificate e i **Vincoli** (finestre, approvazioni, dipendenze); finché mancano restano "da definire".
- Regola: la voce si aggiorna **prima in `sal/todo-2027.md`** (data in "Aggiornato"), **poi nelle slide 12-13** di `build_sal.js` (`todoSlide`), sintetizzando il testo (R6). Una voce che passa di sezione cambia dot e colore di stato. Nessun dato di produzione: solo nomi di campo.

## 3. Recap prima di scrivere
Un unico recap consolidato per iniziativa, con:
- cosa cambia e dove si propaga (R6);
- ❓ su ogni ambiguità, con l'assunto che si adotta (R2);
- % e RAG: "proposta X → Y, da confermare" oppure "invariati" (R3).
Senza risposta su una ❓ si procede con l'assunto e lo si scrive nel log come "da confermare".

## 4. Storicizzazione (sempre, prima di chiudere)
Modifiche secondo R8 (sostituzioni esatte, guardia di unicità), in quest'ordine:
1. riga in testa allo **Storico** del log: data SAL, cosa è cambiato per iniziativa, esito, assunti "da confermare";
2. riga `> Aggiornato: <data> *(…)*` in testa al log (la più recente sopra);
3. **schede iniziativa** (stream, date, owner, deliverable, punto di attenzione, highlight);
4. **Azioni Aperte** (A-xx) e NA/DIP/CR/segnalazioni nella scheda; **matrice** e **deliverable per fase** se cambiano;
5. **Decisioni**, se ce ne sono;
6. `sal/todo-2027.md` se toccato (§2.H);
7. `docs/handoff.md` → "Ultimo stato noto" e "Dati ancora aperti";
8. `sal/build_sal.js`: dati della settimana in tutti i punti (Exec, Macro Timeline, cruscotto, dettaglio, TODO 2027, chiuse), data SAL (R10), grassetto blu solo sulle novità (R7).

## 5. Conferma e commit
- Confermare in **3-5 righe** cosa è stato storicizzato e cosa resta "da confermare".
- Commit: `git add` dei soli file di `governance/` toccati, messaggio **`SAL gg/mm: <sintesi>`**, poi `git pull --rebase --autostash` e `git push`. Un commit per sessione SAL (se la sessione prosegue con "rigenera" o correzioni, si fa un commit aggiuntivo con lo stesso prefisso).

## 6. Rigenerazione — solo se richiesta
Su "rigenera" / "aggiorna le slide" → workflow [rigenera](rigenera.md).

## 7. Struttura del deck (riferimento)
Cover (RTI) · Macro Timeline (giu 2026 → gen 2027: Analisi / Sviluppo / Collaudo / Switch clienti, rilasci in prod, Go live evidenziato, linea OGGI) · Executive Summary · per ogni iniziativa attiva **Cruscotto** (Gantt dove previsto · Milestone | Dipendenze 50/50 · PROSSIME AZIONI · CHANGE REQUEST · SEGNALAZIONI PENDING dove previste) + **Dettaglio** (banner Referenti · Go live · 5 chip deliverable · tabella Workstream · Owner · Fase in corso · Sviluppo · Collaudo · Produzione · Note) · **TODO 2027** · **Iniziative chiuse**. Dettagli in [specifica-deck-sal.md](../docs/specifica-deck-sal.md).

## Manutenzione
Quando emerge un campo ricorrente non previsto, aggiungerlo alle domande del §2 e annotarlo nello Storico del log. Tenere allineato con [aggiungi iniziativa](aggiungi-iniziativa.md).
