# SKILL — Aggiornamento Settimanale SAL (ADI PCL-127)

> Skill operativa per il comando **"aggiornamento settimanale"** (o "prepariamo il SAL").
> Obiettivo: raccogliere gli avanzamenti con le domande giuste, storicizzarli nel `project_log.md`
> e — su richiesta esplicita — rigenerare il deck. Fonte di verità = `project_log.md`.

---

## 0. Principi
1. **La fonte di verità è `project_log.md`.** Leggerlo interamente prima di iniziare.
2. **Modalità guidata:** chiedere **iniziativa per iniziativa**; saltare quelle dichiarate "invariate".
3. **Non inventare stati:** date/%/RAG si aggiornano solo con quanto comunicato. Ciò che manca resta "da definire" / "da consolidare con PCLS".
4. **Rigenerazione deck SOLO se richiesta esplicitamente** ("rigenera", "aggiorna le slide"). Altrimenti fermarsi allo storico + log scaricabile.
5. Lingua **italiano**, tono diretto.

---

## 1. Avvio — dati trasversali del SAL
Chiedere prima le informazioni di intestazione:

1. **Data del SAL** (settimana di riferimento) → aggiorna:
   - la **linea "OGGI"** della Macro Timeline (slide 2): impostare `today.d = "gg/mm"` e `today.m = meseIndex + giorno/giorniMese` (Giu=0, Lug=1, Ago=2, Set=3, Ott=4, Nov=5, Dic=6);
   - la **settimana di riferimento** nell'Executive Summary / copertina.
2. **Ci sono nuove iniziative?** Se sì → usare l'intake della skill *Gestione Iniziative* ("aggiungi iniziativa"), poi tornare qui.
3. **Quali iniziative hanno avuto avanzamenti** questa settimana? (le altre si saltano)

---

## 2. Per ogni iniziativa con avanzamenti — domande guidate
Porre solo le domande pertinenti; se una sezione è invariata, passare oltre.

### A. Workstream / Stream
Per ogni stream toccato:
- **Fase in corso** cambiata? (Sviluppo / Collaudo / Produzione / Pianificazione / Analisi / In esercizio / Change Request)
- **Date**: sviluppo (da–a o ✓ concluso) · collaudo (data / "da schedulare" / ✓) · produzione (data / CHG / "—")
- **Owner** cambiato?
- **Note** da aggiungere?
- Nuovi stream da aggiungere?
### B. Milestone
- Milestone **raggiunte** (spuntare), **spostate** (nuova data), **nuove** (data + descrizione + RAG)?
### C. Prossime Azioni (NA)
- NA **chiuse**? NA **nuove** (voce · owner · cosa impatta · RAG)?
- Qualche NA è **propedeutica a una dipendenza**? → aggiungere rimando "propedeutica a DIPx".
### D. Dipendenze (DIP) — *vincoli di partenza*
- Nuove dipendenze (voce · owner · **criticità** · **stato risoluzione**)?
- Dipendenze **risolte** o cambiate di stato/criticità?
- (Nel deck: riga in alto **50/50 Milestone | Dipendenze**, presente solo dove valorizzata.)
### E. Change Request
- Nuove CR (voce + deliverable HLD/Spec. Funzionale/Test List: prodotto / da fare / N/A)?
- Avanzamento deliverable su CR esistenti?
### F. Segnalazioni Pending *(solo dove previste — oggi 138972)*
- Nuove segnalazioni / aggiornamento stato?
- **Data prevista risoluzione** e **Criticità** (se non note → "da definire").
### G. Sintesi per Executive Summary
- **% avanzamento** e **RAG** (verde / ambra / rosso) aggiornati?
- **Highlight della settimana** (1 frase o elenco puntato; per 138972 può essere a più punti).
- **Go live**: confermato o spostato?

---

## 3. Storicizzazione (sempre, prima di rispondere)
1. Riga in **Storico Attività** (data SAL, cosa è cambiato, esito).
2. Aggiornare le **schede iniziativa** (stream, date, owner, deliverable).
3. Aggiornare/chiudere/aprire **Azioni Aperte (NA)**, **Dipendenze (DIP)**, **Change Request**, **Segnalazioni**.
4. Aggiornare **stato/percentuale/RAG** nella matrice e nell'Executive Summary.
5. Aggiungere eventuali **Decisioni**.
6. Confermare a voce cosa è stato storicizzato (sintesi 3-5 righe) e **fornire il `project_log.md` scaricabile**.
> Promemoria all'utente: il log va **ricaricato in Knowledge** per rendere permanente l'aggiornamento.

---

## 4. Rigenerazione deck — solo se richiesta
Se (e solo se) l'utente chiede di rigenerare:
1. Aggiornare `build_sal.js` con i nuovi contenuti (inclusa la **data linea OGGI** e la settimana in copertina/Exec).
2. Generare, convertire in PDF e fare **QA visiva** (LibreOffice → pdftoppm) delle slide toccate.
3. Verificare che nessuna sezione **sfori il footer** (cruscotti densi: milestone/PA/CR/segnalazioni).
4. Fornire **deck + log scaricabili**.
Pipeline: `export NODE_PATH=$(npm root -g) && node build_sal.js` → `rezip.py` → `soffice --convert-to pdf` → `pdftoppm -jpeg -r 105` → `view slide-NN.jpg`.

---

## 5. Struttura deck di riferimento (convenzioni correnti)
- **Slide 1** Copertina (RTI) · **Slide 2** Macro Timeline (giu→dic, fasi Analisi/Sviluppo/Collaudo, rilasci prod, **Go live evidenziato**, **linea OGGI**) · **Slide 3** Executive Summary · poi per ogni iniziativa **Cruscotto + Dettaglio**.
- **Cruscotto**: (Gantt dove previsto) · testata **Milestone | Dipendenze (50/50 se presenti)** · **PROSSIME AZIONI** (NA1/NA2…) · **CHANGE REQUEST** (tabella con deliverable in linea) · **SEGNALAZIONI PENDING** (dove previste, con Data prev. ris. e Criticità).
- **Dettaglio**: banner **Referenti · Go live** (evidente) · **5 chip deliverable** (prodotto / da fare / N/A) · tabella **Workstream · Owner · Fase in corso · Sviluppo · Collaudo · Produzione · Note** (✓ verde = fase completata; rimandi NA/DIP nei testi).
- Terminologia: **PROSSIME AZIONI** (non "Open Point"), **Go live** (non "Release"). Brand Poste (blu titoli, banda gialla, "Posteitaliane", cartiglio RTI).

---

## 6. Manutenzione
Quando emerge un campo ricorrente non previsto, aggiungerlo alle domande (sez. 2) e annotarlo nello Storico. Tenere allineata questa skill con la skill *Gestione Iniziative*.
