# Scadenze — ADI PCL-127

> Traccia **Scadenze**, indipendente dal SAL (R1): attività aperte con owner, data di fine e stato per le iniziative **138972**, **144208** e **146055**. Erede del deliverable "Attività aperte — date di fine" (estratto 31/08, citato nel `project_log.md` alla riga di storico del 02/09).
> Il deck si genera con `node governance/scadenze/build_scadenze.js`, che legge **questo file** (tabella "Attività"): non si duplica nulla nello script.

**Data di riferimento:** 04/12/2026
**Fonte iniziale:** `governance/sal/project_log.md` aggiornato al 25/11/2026 (Azioni Aperte, schede iniziativa, storico). Ricostruita il 04/12/2026; le date "da definire" sono tali anche nel log.

> Aggiornato: 2026-12-04 *(Prima versione, ricavata dal project_log al 25/11. Nessuna data di fine pianificata nota per le attività aperte: tutte "da definire" salvo quelle storiche del log con scadenza superata, marcate da verificare.)*

---

## Regole del file
- Una riga per attività. Le colonne della tabella "Attività" sono lette dallo script: **non rinominarle né riordinarle**.
- `Iniziativa`: solo 138972, 144208, 146055.
- `Tipo`: `P` = data di fine pianificata, `E` = data effettiva (attività chiusa).
- `Data fine`: `gg/mm/aaaa` oppure `da definire`.
- `Stato`: `Aperta`, `Bloccata` oppure `Chiusa`. Le chiuse restano come storico e non entrano nel riepilogo.
- Classificazione nel deck (rispetto alla data di riferimento): **scaduta** (rosso) · **entro 7 giorni** (ambra) · **futura** (verde) · **da definire** (grigio).
- Per **146055** (chiusa il 10/09) si tiene solo lo storico.
- Gli ID `A-xx` sono quelli delle Azioni Aperte del `project_log.md`; `NAx` è la sigla nel cruscotto SAL. Un'attività senza riscontro nel log ha ID `S-xx`.

## Attività

| ID | Iniziativa | Attività | Owner | Tipo | Data fine | Stato | Note |
|----|-----------|----------|-------|------|-----------|-------|------|
| A-46 | 138972 | NA1 · S4 ANA_LDV: switch totale sew_spedizioni_out_tot e palmari (chiusura definitiva S4) | Mereu / GA | P | da definire | Aperta | Switch palmari eseguito 24/10, bancari 26/10 |
| A-36 | 138972 | NA2 · S5 InvioFile: documentazione e Test List per chiusura formale | Mereu / Allegrini | P | da definire | Aperta | Test conclusi |
| A-53 | 138972 | NA3 · S6 File Impianti: ricicli CHG0194675 | Mereu / Irina Fine | P | da definire | Aperta | Log: rilascio da fare; deck SAL: verifiche in corso (da confermare) |
| A-52 | 138972 | NA4 · CR IPER: attivazione in produzione | Mereu | P | da definire | Aperta | Software rilasciato, attivazione da schedulare |
| A-23 | 138972 | NA6 · CR InvioEasy: release note / documentazione di fine collaudi | Della Puppa | P | da definire | Aperta | Test conclusi (18/11) |
| A-37 | 138972 | S3 · Dismissione componenti ce-dichiarato (PRE_POSTE_NORMALIZZATO) | Mereu / PCLS | P | da definire | Aperta | Topic non più alimentato dal 22/09 |
| A-04 | 138972 | S1 · Completamento pubblicazione on prem (100% già sul cloud con CHG0183133) | PCLS | P | da definire | Aperta | — |
| A-27 | 138972 | Call dismissione PRE_POSTE e differenze residue palmari | Mereu / Gentile | P | da definire | Aperta | Palmari in risoluzione su thread; verificare se superata |
| A-12 | 138972 | Verifica in produzione post CHG0183133 (ISO nazione, issue 285/283, eventi palmari, partizionamento) | PCLS / Mereu | P | 09/07/2026 | Aperta | Scadenza storica del log: da verificare se superata |
| A-11 | 138972 | Recupero XLS requisiti utente e PRJ ufficiali | Mereu / ADI | P | da definire | Aperta | — |
| A-15 | 138972 | Date Sviluppo/Collaudo/Produzione e RITM/CHG per singolo filone | PCLS | P | da definire | Aperta | — |
| A-16 | 138972 | Milestone di collaudo progressivo con date | PCLS | P | da definire | Aperta | — |
| A-55 | 138972 | NA5 · Stradario: riattivazione SENGI | Mereu | E | 18/11/2026 | Chiusa | SENGI riattivato |
| A-54 | 138972 | S9 · Ottimizzazione duplicato Mongo: attivazione | Mereu | E | 04/11/2026 | Chiusa | Rilasciato 24/10 con 144208 |
| A-42 | 138972 | S4 · Switch palmari ANA_LDV (PDB, PDW, OLP, TUP) e bancari | Mereu / GA | E | 26/10/2026 | Chiusa | Residuo in A-46 |
| A-45 | 138972 | Add ON · Allarmi n. minimo file e cron verifica stati | Mereu | E | 24/10/2026 | Chiusa | Rilasciato con 144208 |
| A-38 | 138972 | S8 · Update dato normalizzato (WS · mySDA · old) | Mereu | E | 22/09/2026 | Chiusa | — |
| A-35 | 138972 | Rilascio unico S4 + S6 + console 144213 | Mereu | E | 10/09/2026 | Chiusa | — |
| A-29 | 144208 | NA1 · Decisione Poste sull'attivazione di un cliente (avvio switch) | Poste | P | da definire | Bloccata | Codice in produzione dal 24/10, nessuno switch avviato |
| A-48 | 144208 | NA4 · Caricamento e validazione DDT (sotto altra iniziativa, ID da definire) | ACN | P | da definire | Aperta | Punto residuo post UAT |
| A-49 | 144208 | NA5 · Propagazione errori multipli sui file di feedback, configurabile per cliente | ACN | P | da definire | Aperta | Punto residuo post UAT |
| A-51 | 144208 | NA7 · Riportare il campo relativo a un errore verificato su sistema esterno | ACN | P | da definire | Aperta | Punto residuo post UAT |
| S-01 | 144208 | Scheda sicurezza | da definire | P | da definire | Aperta | Unico deliverable "da fare"; owner da confermare |
| A-50 | 144208 | NA6 · Verifica scarto sticker già usato | ACN | E | 27/10/2026 | Chiusa | Preadvising migliorativo rispetto alla mediation |
| S-02 | 144208 | Rilascio del codice in produzione | Fenaroli | E | 24/10/2026 | Chiusa | Switch in attesa di Poste (A-29) |
| A-47 | 144208 | NA2 · Retrocompatibilità verso nodo · UAT completato | Fenaroli | E | 19/10/2026 | Chiusa | — |
| A-34 | 146055 | NA3 · Rilascio in produzione | Mereu / Poste | E | 10/09/2026 | Chiusa | Iniziativa chiusa al 100% |
| A-32 | 146055 | NA2 / DIP1 · Fornitura lista CAP generici | PCL | E | 10/09/2026 | Chiusa | Superata dal rilascio |
| A-31 | 146055 | NA1 · Autorizzazione formale e collaudo utente | Poste | E | 31/08/2026 | Chiusa | Collaudo utente 31/08 superato |

> Non riportate: A-06 e A-17 (144208 "parcheggiata", superate dall'attivazione del 07/07); A-33 (146055, recupero PRJ: azione di anagrafica, non una scadenza di delivery).

---

## Storico

| Data | Attività | Esito | Note |
|------|----------|-------|------|
| 2026-12-04 | Creazione della traccia Scadenze nel repo: tabella attività ricavata dal project_log al 25/11 (Azioni Aperte A-xx, NA dei cruscotti, deliverable da fare). | ✅ | Nessuna data di fine pianificata disponibile per le aperte: da raccogliere con il comando "scadenze" |
