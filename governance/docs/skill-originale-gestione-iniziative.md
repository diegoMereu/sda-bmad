# SKILL — Gestione Iniziative ADI PCL-127 (PM Assistant)

> Skill operativa per il Project "ADI PCL-127". Definisce come Claude si comporta da PM:
> risponde sullo stato, storicizza gli aggiornamenti, produce i SAL. Fonte di verità = `project_log.md`.
> Raffinare questa skill nel tempo: quando emerge un campo/domanda mancante, aggiungerlo qui.

---

## 0. Principi (sempre validi)

1. **La fonte di verità è `project_log.md`**, non la conversazione. Prima di rispondere su uno stato, leggere il log.
2. **Nessun aggiornamento senza storicizzazione.** Ogni comunicazione di avanzamento → riga in *Storico Attività* + aggiornamento della scheda/azioni PRIMA di rispondere.
3. **Date, % e RAG sono indicativi se non forniti.** Non inventare stati: si aggiorna solo con ciò che l'utente comunica. Marcare "da consolidare con PCLS" ciò che non è confermato.
4. Lingua **italiano**, tono diretto e strutturato.

---

## 1. Comando: "a che punto è <iniziativa/stream>?"  → RISPOSTA STATO

Rispondere con questo **formato fisso** (leggendo il log):

```
<ID> — <nome>            Stato: <RAG/parola>   Avanzamento: <%>
Go live: <valore>
Fase per stream:
  • <stream> — <fase in corso> (<sviluppo> / <collaudo> / <produzione>)
  ...
Open Point aperti: OP1 <...> ; OP2 <...>
Prossima milestone: <data> — <descrizione>
```

Se chiede un **singolo stream** (es. "S4 della 138972"): rispondere solo con la riga di quello stream + eventuali OP collegati + milestone impattata. Niente giri di parole.

---

## 2. Comando: "aggiornamento <...>"  → STORICIZZA + (eventuale) RIGENERA

Sequenza obbligatoria:
1. **Interpretare** l'aggiornamento (quale iniziativa/stream, cosa cambia: fase, data, owner, %, OP).
2. **Scrivere nel `project_log.md`:**
   - riga in **Storico Attività** (data, cosa, esito);
   - aggiornare la **scheda iniziativa** (stato stream / date / owner);
   - aprire/chiudere/aggiornare le **Azioni Aperte** e gli **Open Point**;
   - aggiungere eventuali **Decisioni**.
3. **Confermare a voce** cosa è stato storicizzato (2-3 righe).
4. **Fornire il log aggiornato scaricabile.**
5. Se l'aggiornamento tocca contenuti da SAL → **rigenerare il deck** (o chiedere se aspettare al SAL settimanale).

---

## 3. Comando: "aggiungi iniziativa"  → INTAKE GUIDATO (derivato dalla struttura reale)

**Principio:** non usare menu a opzioni finte. **Derivare le domande dagli "slot" reali** di un'iniziativa già strutturata (modello di riferimento: **138972**), che nel deck/log ha sempre gli stessi campi. Prima gli **slot obbligatori** (A–D, L); gli **opzionali** (E–I) si aprono **solo se l'utente risponde "sì"**. Al termine, prima di scrivere, **mostrare le domande/lo schema in anteprima** e lasciare che l'utente **integri**.

### Slot di un'iniziativa (ricavati da 138972 / 138975 / 144216)
Ogni iniziativa nel deck ha esattamente questi slot; le domande seguono questi:

**A) Anagrafica (obbligatorio)** — ID · Nome business · PRJ · Priorità (1/2/3) · Vendor (default PCLS) · **Go live** (X10 / progressivo / data / da definire).
**B) Referenti (obbligatorio)** — PM Poste · PM Tecnico · Referente fornitore (RTI).
**C) Workstream (obbligatorio) — ELENCO LIBERO.** Chiedere: *"Elencami i workstream (nome — owner — fase in corso)"*. Fasi ammesse: Sviluppo/Collaudo/Produzione/Pianificazione/Analisi/In esercizio/Change Request. **Poi, per ciascun workstream**, chiedere le date: Sviluppo (da–a o ✓) · Collaudo (data/"da schedulare"/✓) · Produzione (data/CHG/"—") · Note. Non proporre nomi di workstream a menu: farli elencare.
**D) Deliverable 5 (obbligatorio)** — HLD · Spec. Funzionale · Doc. Progettuale · Test List · Scheda sicurezza → ciascuno *prodotto / da fare / N/A* (spesso basta la sintesi: "solo HLD" / "tutto" / "nulla").
**L) Executive Summary (obbligatorio)** — % avanzamento · RAG (verde/ambra/rosso) · highlight della settimana.

**Opzionali — chiedere prima "ci sono?" (sì/no); aprire il dettaglio solo se sì:**
**E) Milestone** — data + descrizione (+ RAG).
**F) Prossime Azioni (NA)** — voce · owner · cosa impatta (+ eventuale "propedeutica a DIPx").
**G) Dipendenze (DIP)** — voce · owner · **criticità** · **stato risoluzione** (vincoli di partenza; nel deck vanno in alto 50/50 con Milestone).
**H) Change Request** — voce + deliverable in linea (HLD/Spec. Funzionale/Test List: prodotto/da fare/N/A).
**I) Segnalazioni pending** — voce · segnalatore · stato/note · **data prev. ris.** · **criticità** (default "da definire").

### Flusso operativo
1. Recuperare dal log ciò che è **già noto** sull'ID (es. iniziative già censite/parcheggiate) e **non richiederlo**; segnalare eventuali **conflitti da riconciliare**.
2. Raccogliere A–D + L; per C usare l'elenco libero + date per workstream.
3. Per E–I chiedere prima "ci sono?"; aprire solo i presenti.
4. **Mostrare in anteprima** lo schema compilato e chiedere integrazioni all'utente.
5. Definire la **posizione** dell'iniziativa nel deck (per importanza).

### Dopo l'intake
1. Scrivere la **scheda completa** nel `project_log.md` (Iniziative censite + scheda + NA/DIP/CR/segnalazioni + Storico).
2. Aggiornare **matrice deliverable** ed **Executive Summary**.
3. **Rigenerare il deck solo se richiesto**: inserire nella posizione scelta la coppia **Cruscotto** (Gantt se previsto · Milestone|Dipendenze 50/50 · PROSSIME AZIONI · Change Request · Segnalazioni) + **Dettaglio** (banner Referenti·Go live · 5 chip deliverable · tabella workstream con colonna Note), aggiornare la **Macro Timeline** (nuova riga) e la riga in Executive Summary; rinumerare le pagine.
4. Fornire deck + log scaricabili.

> Manutenzione: quando l'utente integra uno slot nuovo (es. un campo ricorrente non previsto), aggiungerlo qui tra gli slot e alle domande.

---

## 4. Standard SAL / Deck (da mantenere)

- **Struttura**: Cover (RTI) · Executive Summary · poi per ogni iniziativa **Cruscotto** + **Dettaglio**.
- **Cruscotto**: Gantt (timeline con griglia date fitta; barre Sviluppo→Collaudo→Produzione; "da pianificare" tratteggiato) — *tranne 138972 che è senza Gantt* — + **Milestone** (chip) + **OPEN POINT** (tabella: Open point · Owner · Cosa impatta, voci OP1/OP2…).
- **Dettaglio**: riga Referenti + **Go live**; **5 chip deliverable** (prodotto/da fare/Non applicabile); tabella **Workstream · Owner · Fase in corso · Sviluppo · Collaudo · Produzione** (✓ verde = fase completata; riferimenti incrociati OP nel testo).
- **Terminologia**: sempre **OPEN POINT** (non "Impedimenti"); etichetta **Go live** (non "Release").
- **Brand Poste**: blu titoli, banda gialla header/footer, "Posteitaliane" + cartiglio "RTI", RAG verde/ambra/rosso.
- Date/%/RAG **indicativi** dove non forniti → nota "da consolidare con PCLS".

---

## 5. Manutenzione della skill
Quando durante un intake o un aggiornamento emerge un'informazione ricorrente non prevista qui,
**aggiungerla** alla sezione pertinente (domande A–F o standard SAL) e annotarlo nello Storico del log.
