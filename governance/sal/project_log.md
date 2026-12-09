# Project Log — ADI PCL-127
> Aggiornato: 2026-11-25 *(SAL 25/11: **144216** → **test di integrazione in corso in ambiente di sviluppo** (collection disponibili in sviluppo — NA1 mail Capitini considerata superata, assunto da confermare); % e RAG **invariati** (10% rosso) in attesa di conferma. Altre iniziative invariate. *build_sal.js in Knowledge era fermo al 28/10: ricostruito lo stato 18/11 (incluse le correzioni di Diego) dalla chat del 18/11.*)*
> Aggiornato: 2026-11-18 *(SAL 18/11: **138972** → **CR InvioEasy: test conclusi, release note in preparazione** (nuova NA6); 98% ambra invariato. **144216** → **sviluppi integrazione effettuati sulla base degli ICD condivisi**; in attesa riscontro alla mail di **Capitini** ("[External] RE: 138975 - Comunicazione esito preadvising ai clienti") su quando le nuove collection saranno in sviluppo per i primi test integrati; 10% rosso invariato. 138975 e 144208 invariate.)*
> Aggiornato: 2026-11-11 *(SAL 11/11: **138975 / 144216** → **ICD collection record ricevuto da ttREPO**; Collection BE ora **in attesa di pianificazione sviluppo** (assunto da confermare). % e RAG invariati (40% rosso · 10% rosso). **138972**: riattivazione SENGI **ancora in corso** (invariata dal 04/11), 98% ambra. 144208 invariata.)*
> Aggiornato: 2026-11-04 *(SAL 04/11: 138972 → **98% ambra** invariato — **S9 Mongo attivato e chiuso**; **riattivazione SENGI in corso** (NA5); NA4 ora solo attivazione CR IPER. **144208**: in attesa di decisione Poste sull'attivazione di un cliente (NA1). **138975 / 144216**: invariate, in attesa ICD collection record (ttREPO). *Recuperato l'11/11 dal deck SAL_PCL127_6.pptx: il log del 04/11 non era stato ricaricato in Knowledge.*)*
> Aggiornato: 2026-10-28 *(SAL 28/10: 138972 → **98% ambra** — S4 switch palmari ANA_LDV eseguito 24/10 (PDB, PDW, OLP, TUP), bancari attivati 26/10, resta switch totale out_tot e palmari (NA1); S6 ricicli rilasciati con CHG0194675; S9 Mongo e CR Add ON in produzione 24/10; CR IPER in produzione, da attivare. **138975**: ricevuti nuovi mock-up, ICD file ricevuto 27/10, in attesa ICD collection record (ttREPO). **144216**: mock-up approvato, in attesa Collection BE da ttREPO.)*
> Aggiornato: 2026-10-27 *(144208 → **codice rilasciato in produzione sabato 24/10**; nessun canary né big bang avviato — **in attesa di Poste per lo switch** (NA1); NA6 chiusa — verifica scarto sticker eseguita, comportamento del preadvising migliorativo rispetto alla mediation; restano aperte NA1, NA4, NA5, NA7. SAL previsto **28/10/2026**. Altre iniziative invariate.)*
> Aggiornato: 2026-10-20 *(144208 → **100% verde** — UAT completato 19/10, collaudo concluso; sviluppi Retrocompatibilità verso nodo e Arricchimento da topic BEP al 100%; Go live X10 confermato; canary dopo il 25/10 su richiesta cliente; 4 punti residui post UAT aperti come NA4–NA7, tutti a carico ACN. Altre iniziative invariate.)*
> Aggiornato: 2026-10-07 *(SAL 07/10: 138972 → **97% ambra** — S4 sew_spedizioni_out_tot switch eseguito, switch palmari pronto da schedulare; S5 InvioFile test conclusi, doc in preparazione; CR IPER test conclusi, doc in preparazione; S6 File Impianti in riciclo collaudo. Altre iniziative invariate.)*
> Aggiornato: 2026-09-22 *(SAL 22/09: 138972 → **95% ambra** — S8 rilasciato in produzione; S3 ce-dichiarato non più alimentato (dismissione componenti da schedulare); S6 produzione parallela attiva; S4 CHG0190464 in attesa slot GA; S5 test multicollo eseguito, collaudo aperto in attesa verifica; CR IPER test integrato 23/09; S9 Mongo in rilascio con 144208 22/09. 138975/144216 bloccate su ttREPO invariate. 144208 da aggiornare con Fenaroli. 144213 e 146055 chiuse. **138975 e 144216 RISCHEDULATE: go live a gennaio 2027**.)*  
> PM: Diego Mereu (Accenture)  
> Cliente: Poste Italiane / SDA  
> Vendor principale: PCL (PCLS)

---

## Nota architetturale trasversale

I rilasci del filone PCL-127 avvengono su **due mondi paralleli**:
- **Mondo NEW** → **on cloud**
- **Mondo OLD** → **on prem**

**Convenzione di scrittura:** *cloud* e *mondo new* sono la stessa cosa, cosi come *on prem* e *mondo old* — nei deck e nei documenti si usa **una sola** delle due diciture, mai entrambe affiancate (no "Cloud (mondo new)").

Fino al completamento della migrazione i rilasci funzionali sono in genere **doppi** (new + old) per mantenere l'allineamento. Nei tracking rilasci va sempre specificato l'ambiente.

---

## Iniziative censite

| ID | Nome | Stato | PRJ | Responsabile ADI |
|----|------|-------|-----|-----------------|
| 138972 | Digital Evolution — Gestione unificata preadvising clienti — **Fase 1** | In conclusione | *(da confermare)* | *(da confermare)* |
| 138975 | Digital Evolution — Comunicazione esiti preadvising al cliente | In corso | PRJ0042841 | Raimondo Malatesta |
| 144208 | Digital Evolution — Gestione unificata preadvising clienti — **Fase 2** *(acquisizione file PDB)* | **Codice in produzione (24/10)** — switch non avviato, in attesa di Poste (NA1); NA4, NA5, NA7 aperte | PRJ0049421 | Raimondo Malatesta |
| 144213 | Area Quadrature — Dashboard tecnica file preavviso | **Chiusa (100%)** | PRJ0049426 | Raimondo Malatesta |
| 144216 | Assistenza Clienti — Customer Journey preavviso | Pending | PRJ0049429 | Raimondo Malatesta |
| 146055 | Validazione del CAP/Località | **Chiusa (100%)** | *(da definire)* | *(da confermare)* |

---

## Referenti

Modello ruoli: **PM Poste** (referente cliente) · **PM Tecnico** (referente tecnico Poste) · **Referente Fornitore** (lato nostro, RTI/Accenture).

| Iniziativa / Fase | PM Poste | PM Tecnico | Referente Fornitore (noi) |
|-------------------|----------|------------|---------------------------|
| **138972 · Fase 1** | Vergeat | Gentile | **Diego Mereu** |
| **144208** *(preadvising Fase 2 — parcheggiata)* | Vergeat | Gentile | Paolo Fenaroli |
| **138975** | Vergeat | Tagliente | **Della Puppa** |
| **144213** | Vergeat | Gentile | **Galileo Colucci** |
| 144216 | *(TBD)* | *(TBD)* | *(TBD)* |
| **146055** | Vergeat | Gentile | **Diego Mereu** |

---

## Modello di Ciclo di Vita

Modello a **due livelli**.

**A) Gate iniziali** — una tantum, a livello iniziativa/fase:

| Gate | Obiettivo | Deliverable |
|------|-----------|-------------|
| **Analisi preliminare** | Fornire la stima | HLD |
| **Analisi** | Specifica funzionale, documento progettuale, test list | SF · DP · TL |

**B) Delivery per filone** — progressiva, a livello di singolo filone/stream. Ogni filone attraversa **Sviluppo → Collaudo → Produzione** con date e milestone proprie. Il rilascio in collaudo è censito da **RITM**, il passaggio in produzione da **CHG**. La **Certificazione** è un checkpoint formale leggero incluso nel passaggio in produzione (non occupa uno stage a sé).

**Regola per iniziative complesse (es. 138972):** i filoni avanzano in parallelo e in modo indipendente → la vista di dettaglio è **per filone lungo Sviluppo → Collaudo → Produzione**, non un'unica riga di fase.

**Legenda stage:** ✅ completato · 🟢 in corso · 🟡 pianificato/atteso · 🔵 da pianificare · ⚪ non avviato · ⏸ bloccato · ➖ n.a.  
**Date:** `P` = pianificata, `E` = effettiva (gg/mm/aaaa).

---

## Avanzamento Fasi per Iniziativa

### Matrice sintetica (portfolio)

| Iniziativa | Analisi prelim. (HLD) | Analisi (SF/DP/TL) | Sviluppo | Collaudo | Produzione |
|-----------|:---:|:---:|:---:|:---:|:---:|
| **138972 · Fase 1** | ✅ | ✅ | 🟢 | 🟢 | 🟢 |
| **138975** | ✅ | ✅ | 🟢 | 🟡 | ⚪ |
| **144213** | ✅ | ✅ | ✅ | ✅ | ✅ **chiusa 10/09** |
| **144216** | ✅ | 🔵 | ⏸ | ➖ | ➖ |
| **144208** | ✅ | ✅ | ✅ | ✅ UAT 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste |
| **146055** | ✅ | 🔵 | ✅ | ✅ | ✅ **chiusa 10/09** |

> Per **138972 Fase 1** e **144213** le colonne Sviluppo/Collaudo/Produzione sono **aggregate**: il dettaglio progressivo è nella vista **per filone** (Schede Fasi). Certificazione = checkpoint formale incluso in Produzione. **144208 = preadvising Fase 2, attiva** (collaudi in corso, canary 22/09). **1275 rimossa** (duplicato di 138975). **144216:** HLD prodotto; **SF/DP da emettere**; collaudo e produzione **N/A** (mock-up). **HLD prodotto per tutte le iniziative.** Legenda: ✅ fatto · 🟢 in corso · 🟡 pianificato/ready · 🔵 da fare · ⚪ non avviato · ➖ N/A. Release di riferimento **X10** per 138975 e 144216.

### Deliverable per fase

Deliverable generici (gate): **HLD · Specifica Funzionale · Documento Progettuale · Test List · Scheda di sicurezza (se applicabile)**. Delivery per filone: SW in collaudo, Esito collaudo, Rilascio PROD (CHG). La Certificazione è un checkpoint formale incluso nel passaggio in produzione.

| Iniziativa | HLD | SF | DP | Test List | Scheda sicurezza |
|-----------|:---:|:--:|:--:|:---------:|:----------------:|
| **138972** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **138975** | ✅ | 🔵 da fare | 🔵 da fare | 🔵 da fare | 🔵 da fare |
| **144213** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **144216** | ✅ | 🔵 da fare | 🔵 da fare | 🔵 da fare | 🔵 da fare |
| **144208** | ✅ | ✅ | ✅ | ✅ | 🔵 da fare |
| **146055** | ✅ | 🔵 da fare | ➖ N/A | 🔵 da fare | 🔵 da fare |

*Solo HLD prodotto su 138975 e 144216; tutto prodotto su 138972 e 144213. Legenda: ✅ prodotto · 🔵 da fare.*

**Delivery per filone (138972 F1):** SW collaudo/RITM *(TBD)*, esito collaudo progressivo, produzione CHG0183133 (parziale).

### Schede Fasi

#### 138972 · Fase 1 — *(attività condivise, in conclusione, progressiva)*
Referente fornitore: **Diego Mereu** · PM Poste: Vergeat · PM Tecnico: Gentile

| Fase | Stato | Date (P/E) | Deliverable | Referente |
|------|-------|------------|-------------|-----------|
| F1 · Analisi preliminare | ✅ Completa | E: — | HLD ✅ | Diego Mereu |
| F2 · Analisi | ✅ Completa | E: — | SF ✅ · DP ✅ · TL ✅ | Diego Mereu |
| F3 · Sviluppo | 🟢 In corso | Inizio E: — · Fine P: — | Macro-sviluppi = **stream S1-S5** (vedi sotto) · RITM: *(TBD)* | Diego Mereu |
| F4 · Collaudo | 🟢 In corso (progressivo) | Inizio E: — | Milestone: collaudo inviofile (issue **285/283 ✅ chiuse** via CHG0183133); collaudo file Impianti (S6) **smarcato** → rilascio in produzione 27/07; fine collaudo Generazione LDV (S5) **da ripianificare** | Diego Mereu |
| F5 · Certificazione | 🟢 Progressiva | — | — | Diego Mereu |
| F6 · Produzione | 🟢 Progressivo | E: 02/07/2026 (parziale) | **CHG0183133** (NEW+OLD) — 100% dichiarato sul new; completamento su old in corso | Diego Mereu |

#### 144208 — preadvising Fase 2 *(PARCHEGGIATA)*
La "Fase 2 del preadvising" è l'iniziativa **144208** (non una tranche di 138972). Non seguita al momento. Referente fornitore: Paolo Fenaroli. Da riprendere quando rientrerà nel perimetro attivo. Interventi: Gestione file PDB + rif. R7/R10 (architettura file PDB, normalizzatore evoluto, mapping campi PDB, stima OTE).

#### 144213 — Area Quadrature
Referente fornitore: **Galileo Colucci** · PM Poste: Vergeat · PM Tecnico: Gentile

| Fase | Stato | Date (P/E) | Deliverable | Referente |
|------|-------|------------|-------------|-----------|
| F1 · Analisi preliminare | ✅ Completa | E: — | HLD ✅ | Galileo Colucci |
| F2 · Analisi | ✅ Completa | E: — | SF ✅ · DP ✅ · TL ✅ | Galileo Colucci |
| F3 · Sviluppo | ✅ Completo | E: — | **Console di monitoraggio** sviluppata | Galileo Colucci |
| F4 · Collaudo | ✅ Concluso | E: — | Collaudo console **concluso** | Galileo Colucci / Irina Fine |
| F5 · Certificazione | 🟢 Inclusa in produzione | — | — | Galileo Colucci |
| F6 · Produzione | 🟡 In attesa | P: prossima sett. | **Rilascio in produzione in attesa** (NA1) | Gentile / Colucci |

#### 144216 — Scheda Fasi (skeleton)
**HLD ✅ Completa**. **Analisi** da valorizzare (data pianificata oppure "da pianificare + vincolo"). Sviluppo/Collaudo/Produzione non avviati. Referenti: *(TBD)*.

---

## Schede Iniziative

### 138972 — Digital Evolution — Gestione unificata preadvising clienti
**Priorità:** *(da confermare)*  
**Stato:** In conclusione (Fase 1)  
**PRJ:** *(da confermare)* | **Vendor:** PCLS  
**Referenziata da:** `DREQ0021225` (iniziativa 138975)  
**Struttura:** 2 tranche di delivery — **Fase 1** (ref. Diego Mereu) e **Fase 2** (ref. Paolo Fenaroli). PM Poste Vergeat, PM Tecnico Gentile.

**Executive Summary — highlight della settimana (aggiornato 04/11):** *nel deck solo 2 punti: "S9 Mongo: attivato — chiuso" · "Riattivazione SENGI in corso"; gli altri temi restano nel cruscotto.*
- **S4 ANA_LDV**: **switch palmari eseguito sabato 24/10** per PDB, PDW, OLP e TUP; **bancari attivati lunedì 26/10**; prossima azione: **switch totale sew_spedizioni_out_tot e palmari** (NA1)
- **S9 Ottimizz. duplicato Mongo**: ✅ **attivato e chiuso** (04/11)
- **CR Add ON** allarmi/cron: ✅ **rilasciata in produzione** (24/10, con 144208)
- **CR IPER**: **software rilasciato, da attivare** (NA4)
- **S6 File Impianti**: **rilascio ricicli con CHG0194675 ancora da fare** (NA3)
- **Stradario**: rilasciato il 27/10 — **riattivazione SENGI in corso** (NA5)
- **S5 InvioFile**: test conclusi, documentazione per chiusura (NA2) · **S3**: dismissione componenti da schedulare · **CR InvioEasy**: ✅ **test conclusi — release note in preparazione** (NA6, 18/11)

*(Avanzamento **98%** · RAG ambra.)*

#### Fase 1 — Dettaglio filoni
Vista per singolo filone. Colonne: Filone · Ambiente · Stato · Owner · Dettaglio/Descrizione.

| # | Filone | Ambiente | Stato | Owner | Dettaglio / Descrizione |
|---|--------|----------|-------|-------|--------------------------|
| S1 | Pubblicazione new da Ermes *(100% dichiarato sul new)* | cloud + on-prem | 🟢 In produzione | Mereu | Go live 02/07/2026 (CHG0183133); completamento on-prem in corso |
| S2 | Switch PDB e PDW (`sew_spedizioni_poste`) | cloud | ✅ Completato | Mereu | **Rilascio completato con successo** (switch PDB→PDW, 08/07) |
| S3 | Dismissione `PRE_POSTE_NORMALIZZATO` | on-prem | 🟢 In corso | Mereu | `ce-dichiarato` **non più alimentato** (topic spento al 22/09); **dismissione componenti da schedulare** |
| S4 | Pubblicazione diretta `ANA_LDV` — **Business Simulation palmari** | cloud + on-prem | 🟡 In chiusura | Mereu | **Switch palmari eseguito 24/10** (PDB, PDW, OLP, TUP), **bancari attivati 26/10**; resta **switch totale sew_spedizioni_out_tot e palmari** (NA1) |
| S5 | Generazione LDV (invio file da new) | cloud + on-prem | 🟢 Collaudo (aperto) | Mereu | Test mirato su **multicollo** eseguito 17/09; collaudo **ancora aperto** — in attesa di verifica su caso specifico |
| S6 | Generazione e invio file Impianti | cloud + on-prem | 🟡 Rilascio ricicli (da fare) | Irina Fine | **Rilascio ricicli con CHG0194675 ancora da eseguire** (NA3) |
| S7 | Monitoraggio Service Control Room | — | ✅ Chiuso | Mereu | **Presa in carico completa allarmi** (SCR + GA); **chiuso lunedì 20/07**; segnalazioni chiuse |
| S8 | Update dato normalizzato (WS · mySDA · old) | cloud + on-prem | ✅ In produzione | Mereu | **Rilasciato in produzione** (settimana 22/09) — chiuso |
| S9 | Ottimizzazione verifica duplicato per collection Mongo | cloud + on-prem | ✅ Chiuso | Mereu | Software rilasciato in produzione il 24/10 con la Fase 2 (144208); **attivato e chiuso** (SAL 04/11) |
| — | Stradario — riattivazione SENGI | *(da confermare)* | 🟢 Riattivazione SENGI in corso | Mereu *(da confermare)* | **Stradario rilasciato il 27/10**; **riattivazione SENGI in corso** (NA5, SAL 04/11) |

> *Change Request 138972 (fuori dagli stream S1-S9):* Add-on allarmi n. minimo file + Cron verifica stati (**✅ rilasciato in produzione 24/10 con la Fase 2 / 144208**) · InvioEasy — configurazione mancante (HLD prodotto; **test conclusi, release note in preparazione** — NA6, 18/11) · Recupero da `PACCHI.ILP.INBOUND.ANAGLDV` — preavviso da sistema IPER (**rilasciata in produzione, da attivare** — NA4; HLD prodotto, Test List in corso). Vedi tabella Change Request nel cruscotto.
>
> *Nota numerazione:* allineata a quella del deck (S5 = Generazione LDV; S6 = File Impianti; S7 = Monitoraggio SCR; S8 = Update dato normalizzato; S9 = Ottimizzazione duplicato Mongo).

**Proposta rilascio 06/07 (S2 + S3, contestuali):** il 02/07 è previsto un rilascio importante (CHG0183133) e si preferisce non aggiungere carne al fuoco. Week-end per monitorare, attivazione lunedì 06/07 per avere tutta la settimana di monitoraggio.

*Nota: date puntuali di sviluppo/collaudo per filone e RITM da validare con PCLS (A-15).*

#### Fase 2 del preadvising → iniziativa 144208 *(parcheggiata)*
Gli interventi della Fase 2 (Gestione file PDB + rif. R7/R10: architettura file PDB, normalizzatore evoluto, mapping campi PDB, stima OTE) appartengono all'iniziativa **144208**, attualmente parcheggiata. Vedi scheda 144208.

**Note:** Iniziativa non presente nei 4 XLS di knowledge — da recuperare requisito utente e PRJ.

#### Tracking Rilasci — 138972

| Data | CHG | Ambiente | Descrizione | Stato | Impatto altre iniziative |
|------|-----|----------|-------------|-------|--------------------------|
| 2026-07-02 | **CHG0183133** | cloud + on-prem | **Rilascio Corriere Espresso** — Contenuto:<br>• Integrazione recupero e propagazione codici ISO nazione<br>• Risoluzione issue **285** e **283** (collaudo inviofile)<br>• Risoluzione eventi non conformi verso i palmari<br>• Rimozione key per partizionamento cliente da `ce-dichiarato-ldv` → `ce-dichiarato-orchestratore`<br>• **100% dichiarato inviato sul new** (rilascio parallelo su on-prem per completare il 100%) | 🟢 In produzione | Perimetro **palmari PTL** (eventi verso palmari; possibile beneficio su `DREQ0062777` normalizzazione via codici ISO nazione) — *iniziativa da riconciliare: era 144208, ora rinominata preadvising Fase 2* |
| 2026-07-08 | *(CHG)* | cloud | Rilascio **S2** — Switch PDB → PDW (`sew_spedizioni_poste`) | ✅ **Completato con successo** | — |
| 2026-07-08 → sett. prossima | — | on-prem | **S3** — Dismissione `PRE_POSTE_NORMALIZZATO`: **differenze raccolte**, da condividere la settimana prossima; call da schedulare (file DHL da blob storage) | 🟡 In corso (NA1) | Contestuale a S2 (originariamente proposto 06/07) |

#### Avanzamenti — 138972

| Data | Evento | Stream impattati | Note |
|------|--------|------------------|------|
| 2026-07-02 | Avvio tracking dedicato iniziativa in conclusione | tutti | Baseline stato stream S1-S7 |
| 2026-07-02 | Go-live CHG0183133 in produzione (new + old) | S7 + collaterali | Migrazione 100% dichiarato sul new attivata; issue collaudo inviofile 285/283 chiuse |
| 2026-07-15 | **S2 Switch PDB→PDW completato con successo** (08/07) | S2 | Chiuso |
| 2026-07-15 | S3 Dismissione PRE_POSTE_NORM.: **differenze raccolte**, da condividere settimana prossima; call da schedulare | S3 | NA1 |
| 2026-07-15 | S6 File Impianti: **call collaudo smarcata**, rilascio in produzione **27/07** | S6 | NA2 chiusa |
| 2026-07-15 | S5 Generazione LDV: fine collaudo (08/07) **da ripianificare** | S5 | — |
| 2026-07-15 | S7 Monitoraggio SCR: presa in carico quasi completata (parziale), completamento **28/07** | S7 | Al netto delle segnalazioni in risoluzione |
| 2026-07-15 | Segnalazioni: allarme lag **risolto 10/07**; allarme smistatore e allarme validatore **in fix (18/07)** | S7 | — |

---

### 138975 — Digital Evolution — Comunicazione esiti preadvising al cliente
**Priorità:** 2 - High  
**Stato:** In corso  
**PRJ:** PRJ0042841 | **Vendor:** PCLS | **Go live:** **gennaio 2027** *(rischedulato — era release X10)*  
**Referenti:** PM Poste Vergeat · PM Tecnico Tagliente · Referente fornitore Della Puppa  
*(Nome business aggiornato; i requisiti XLS erano censiti come "Dashboard business LdV" — da riconciliare.)*

**Perimetro:** include la **visualizzazione file clienti sui portali** (myPDB, mySDA/Crononline, One Tracking) — attività in precedenza erroneamente censite come iniziativa separata "1275", ora ricondotte qui.

**Punto di attenzione (sintesi — aggiornato 11/11):** ricevuti nuovi mock-up (28/10); lato ttREPO **ICD file ricevuto il 27/10** e **ICD collection record ricevuto** (SAL 11/11) → Collection BE **in attesa di pianificazione sviluppo** *(assunto da confermare)*. Avanzamento iniziativa: **40%** (invariato) · RAG **rosso**.

**Filoni di dettaglio:**

| Filone | Owner | Stato | Dettaglio / Descrizione |
|--------|-------|-------|--------------------------|
| Consumer per popolamento collection | Mereu | 🟢 Sviluppo | Su **PreadNew** per popolare topic ttREPO. **Completato al netto dei ricicli** (restano punti aperti) |
| Collection BE | team ttREPO (ref. Innamorati) | 🟢 Sviluppo in corso (18/11) | Attività a parte lato back-end (BE). **Impatta myPDB e mySDA.** ICD file ricevuto 27/10; **ICD collection record ricevuto** (SAL 11/11) → **sviluppo da pianificare** |
| myPDB | team PDB | 🟢 Sviluppo in corso (18/11) | Dipende dalla Collection BE (ttREPO) |
| mySDA | Della Puppa | 🟡 Condivisione pianificazione | **In condivisione la pianificazione di fine sviluppi** (18/11) |
| File esiti | Della Puppa | ✅ In produzione | **Rilasciato in produzione il 25/10** |

*(Nota: nell'ultima baseline `allineato` la 138975 **non** ha una sezione DIPENDENZE separata; Collection BE è **NA1** nelle Prossime Azioni, owner **team ttREPO (Innamorati)**, criticità Alta, impatta myPDB/mySDA.)*

**Requisiti principali (baseline XLS):** `DREQ0018305`, `DREQ0018301`, `DREQ0018303`, `DREQ0018302`, `DREQ0018306`, `DREQ0018300`, `DREQ0018299`, `DREQ0018307`, `DREQ0018298`, `DREQ0018315`, `DREQ0021225`.

**Note:** —

---

### 144208 — Digital Evolution — Gestione unificata preadvising clienti — Fase 2 (acquisizione file PDB)
**Priorità:** 2 - High  
**Stato:** **Codice in produzione dal 24/10** — switch non avviato, in attesa di Poste *(attivata 07/07, era parcheggiata)* · **Posizione deck: 2**  
**PRJ:** PRJ0049421 | **Vendor:** PCLS | **Go live:** X10  
**Referenti:** PM Poste Vergeat · PM Tecnico Gentile · Referente fornitore **Paolo Fenaroli**

**Perimetro:** Fase 2 del preadvising = **acquisizione dei file PDB** (gestione/architettura file PDB, normalizzatore, mapping campi PDB).

**Deliverable:** HLD ✅ prodotto · Specifica Funzionale ✅ prodotta · Doc. Progettuale ✅ prodotto · Test List ✅ prodotta · Scheda sicurezza → **da fare**.

**Workstream:**

| Workstream | Owner | Fase in corso | Sviluppo | Collaudo | Produzione | Note |
|------------|-------|---------------|----------|----------|------------|------|
| Acquisizione file PDB | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | Collaudo/UAT concluso |
| Dichiarato-builder — implementazione mappe PDB | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | UAT concluso |
| ce-dichiarato-validatore — implementazione validatore BEP | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | UAT concluso |
| Integrazione con BEP | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | DIP1 (Sistema BEP) operativo · UAT concluso |
| Integrazione con SAP EM | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | UAT concluso |
| Gestione e creazione file di esiti | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | UAT concluso |
| **Retrocompatibilità verso nodo** | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | Sviluppo **100%** · UAT concluso |
| **Arricchimento da topic BEP** | Fenaroli | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | Sviluppo **100%** · UAT concluso |
| Sviluppo Axway | Poste | 🟡 Attesa switch (Poste) | ✅ concluso | ✅ UAT completato 19/10 | ✅ codice in prod. 24/10 · switch in attesa Poste | In carico a Poste · UAT concluso · NA1 (lista clienti switch) |

**Rilascio del codice in produzione effettuato sabato 24/10.** **Nessun canary né big bang avviato**: lo switch dei clienti è in attesa di Poste (NA1, lista clienti con ordine di switch). Storico: **Go live:** **X10 confermato** *("R10" nella comunicazione del 20/10 — interpretato come X10, da confermare)*. **UAT completato il 19/10**; switch incrementale (canary) **dopo il 25/10 su richiesta del cliente** (precedente: 15/09, poi slittato per certificazione T&A e collaudi).

**Dipendenze:** **DIP1 · Sistema BEP** — owner: **Mollo** (Fenaroli / BEP) — criticità: **Alta** — stato: **Implementato tramite reverse engineering codice mediation**.

**Prossime Azioni (NA):**
- **NA1** · **In attesa di Poste: decisione se attivare un cliente** (avvio switch) — owner Poste — impatta: **avvio dello switch clienti** (codice già in produzione dal 24/10, nessuno switch avviato) — *aperta, bloccante (aggiornata 04/11; era "lista clienti con ordine di switch")*
- ~~**NA2** · Retrocompatibilità verso nodo~~ → ✅ **CHIUSA** (sviluppo al 100%, UAT completato 19/10)
- ~~**NA3** · Deploy ambiente collaudo~~ → ✅ **CHIUSA** (risolto)
- **NA4** · **Caricamento e validazione DDT** — da lavorare **sotto altra iniziativa** (ID da definire) — owner **ACN** — impatta: funzionalità residua post UAT
- **NA5** · **Propagazione errori multipli sui file di feedback clienti, configurabile per cliente** — owner **ACN** — impatta: funzionalità residua post UAT
- ~~**NA6** · Verifica scarto sticker già usato~~ → ✅ **CHIUSA (27/10)**: verifica eseguita, comportamento del preadvising **migliorativo rispetto alla mediation** — owner ACN
- **NA7** · **Riportare il campo relativo a un errore verificato su sistema esterno** — owner **ACN** — impatta: funzionalità residua post UAT

**Executive Summary:** **100%** · 🟢 verde · highlight (27/10): **codice in produzione dal 24/10, switch non avviato — in attesa di Poste**; UAT completati 19/10; NA6 chiusa (comportamento preadvising migliorativo rispetto alla mediation); resta NA1 (lista clienti switch, Poste) e 3 punti residui post UAT (NA4, NA5, NA7, tutti ACN).

**Nota A-18 (risolta):** 144208 = preadvising Fase 2 (acquisizione file PDB). Il perimetro **palmari PTL** (DREQ0062697, DREQ0062777, DREQ0062789, DREQ0062803, DREQ0062788) **NON** appartiene a 144208 → resta da ricollocare su altra iniziativa/ID.

**Note:** —

---

### 144213 — Area Quadrature — Dashboard tecnica file preavviso
**Priorità:** 2 - High  
**Stato:** **CHIUSA** — rilascio in produzione effettuato 10/09 (solo mondo **new**)  
**PRJ:** PRJ0049426 | **Vendor:** PCLS  
**Referenti:** PM Poste Vergeat · PM Tecnico Michele Gentile · Referente fornitore Galileo Colucci

**Avanzamento:** **100%** · 🟢 verde · highlight "**Rilascio sul new effettuato (10/09)** — iniziativa chiusa". *(Perimetro: solo mondo **new**, nessuna attività sul old.)*

**Deliverable:** HLD ✅ · Specifica Funzionale ✅ · Documento Progettuale ✅ · Test List ✅ · Scheda sicurezza ✅ (tutto prodotto).

**Attività (unica):**

| Attività | Owner | Stato | Dettaglio / Descrizione |
|----------|-------|-------|--------------------------|
| Console di monitoraggio (nuove richieste) | Irina Fine | ✅ In produzione | **Collaudo concluso**; **rilascio unico effettuato 10/09** (con 138972 S4+S6) — **100% sul new**, nessun rilascio previsto sul old |

*(Owner console nel dettaglio deck = **Irina Fine**; **Galileo Colucci** resta referente fornitore dell'iniziativa; PM Tecnico Michele Gentile.)*

**Prossime Azioni (NA):**
- ~~**NA1** · Invio rilascio unico~~ → ✅ **CHIUSA** (rilascio effettuato 10/09). **Nessuna NA aperta.**

**Requisiti principali (baseline XLS):** `DREQ0062824`, `DREQ0062838`, `DREQ0062836`, `DREQ0062830`, `DREQ0062848`, `DREQ0062850`.

**Note:** —

---

### 144216 — Assistenza Clienti — Customer Journey preavviso
**Priorità:** 2 - High  
**Stato:** Pending  
**PRJ:** PRJ0049429 | **Vendor:** PCLS  

**Requisiti principali:**
- `DREQ0062862` — Creazione nuovo Customer Journey su NFEA/PIX per dati preavviso. Mondo clienti PACCHI, solo clientela Business. Due viste: (1) LDV o Collo, (2) File di preavviso. In alternativa implementabile in OT (One Tracking).
- `DREQ0062865` — Vista File di preavviso per Assistenza Clienti
- `DREQ0062864` — Vista LDV o Collo per Assistenza Clienti
- `DREQ0062867` — Classificazione LDV in tempo o in ritardo
- `DREQ0062866` — Vista One Tracking per Assistenza Clienti

**Go live:** **gennaio 2027** *(rischedulato — era release X10; allineato a 138975)*.

**Deliverable:** HLD **prodotto**; Specifica Funzionale e Documento Progettuale → **da emettere**.

**Attività:**

| Attività | Owner | Stato | Dettaglio / Descrizione |
|----------|-------|-------|--------------------------|
| Sviluppo integrazione | Pellegrino | ✅ Conclusi | **Sviluppi effettuati sulla base degli ICD condivisi** e **rilasciati in sviluppo con mock-up** (SAL 18/11) |
| Test integrati | Pellegrino / ttREPO | 🟢 In corso | **Test di integrazione in corso in ambiente di sviluppo** (SAL 25/11) |
| Mock-up | Pellegrino | ✅ Approvato | Condiviso il 03/09 — **approvato** (comunicato 28/10) |

*(Mock-up approvato; sviluppo integrazione ancora bloccato in attesa della Collection BE da ttREPO.)*

**Prossime Azioni (NA):**
- **NA1** · **Test di integrazione in corso in ambiente di sviluppo** — owner **Pellegrino / ttREPO** — impatta: chiusura test integrati e avvio collaudo *(aggiornata 25/11)*
- ~~**NA1 (18/11)** · Riscontro mail Capitini~~ → considerata **superata** (collection disponibili in sviluppo) *(assunto da confermare)*. Testo originale: **Riscontro mail Capitini** ("[External] RE: 138975 - Comunicazione esito preadvising ai clienti"): sapere **quando le nuove collection saranno in sviluppo** per i **primi test integrati** — owner **Capitini / ttREPO** *(da confermare)* — impatta: avvio test integrati · propedeutica a DIP1 *(aggiornata 18/11)*
- **NA2** · Emissione Specifica Funzionale e Test List — owner Pellegrino — deliverable propedeutici all'avvio del collaudo

**Punto di attenzione / OP (aggiornato 25/11):** **test di integrazione in corso in ambiente di sviluppo**; RAG **rosso** invariato, avanzamento **90%** (Diego, 07/12; era 10%) — in attesa di conferma. *Precedente (18/11):* **mock-up approvato**; **sviluppi effettuati sulla base degli ICD condivisi**; in attesa di sapere da Capitini quando le **nuove collection** saranno in sviluppo per i **primi test integrati**. RAG **rosso**, avanzamento **10%** invariato.

**Dipendenze:** **DIP1** — dipendenza da 138975 (rel. X10), sviluppi vincolati — owner **Tagliente** (DIP owner, subentra a Pellegrino) — criticità **Alta** — stato: **collection disponibili in sviluppo — test integrati in corso** (25/11); owner deck **Tagliente / ttREPO**.

**Note:** —

---

### 146055 — Validazione del CAP/Località
**Priorità:** 2 - High  
**Stato:** **CHIUSA** — rilasciata in produzione il **10/09**  
**PRJ:** *(da definire)* | **Vendor:** PCLS | **Posizione deck: 6**  
**Referenti:** PM Poste Vergeat · PM Tecnico Gentile · Referente fornitore **Diego Mereu**

**Perimetro:** Validazione del CAP / Località.

**Executive Summary — highlight della settimana (aggiornato 16/09):**
- **Rilascio in produzione effettuato il 10/09** — iniziativa **chiusa**
- Collaudo utente 31/08 superato, riciclo sviluppato e verificato
- Autorizzazione formale e sviluppo completati

*(Avanzamento **100%** · RAG verde — in produzione.)*

**Pianificazione (indicativa, da consolidare con PCLS):**
- **Analisi:** prime due settimane di agosto
- **Sviluppo:** fine **30/08**
- **Collaudo:** **4 giorni** di test post-sviluppo
- **Go live:** a valle dei test (~**05/09**, indicativo)

**Deliverable:** HLD **prodotto** (stima 28/07); Specifica Funzionale / Test List / Scheda sicurezza → **da fare**; Documento Progettuale → **N/A**.

**Attività:**

| Attività | Owner | Stato | Dettaglio / Descrizione |
|----------|-------|-------|--------------------------|
| Validazione CAP/Località — richiesta iniziale | Mereu | ✅ In produzione | **Rilascio in produzione effettuato il 10/09**. Autorizzazione ricevuta, sviluppo completato, collaudo utente 31/08 superato |

**Dipendenze:** ~~**DIP1** — PCL deve fornire la lista dei CAP generici~~ → ✅ **SUPERATA** (rilascio 10/09 effettuato). Nessuna dipendenza aperta.

**Prossime Azioni (NA):** **nessuna NA aperta** — iniziativa chiusa.
- ~~**NA1** · Autorizzazione formale all'avvio~~ → ✅ **CHIUSA**
- ~~**NA2** · Fornitura lista CAP generici (PCL)~~ → ✅ **CHIUSA / superata** dal rilascio
- ~~**NA3** · Rilascio in produzione~~ → ✅ **CHIUSA** (rilascio effettuato **10/09**)

**Note:** Iniziativa entrata il 28/07; PRJ da recuperare.

---

| Data | Attività | Esito | Note |
|------|----------|-------|------|
| 2026-12-07 | **TODO 2027 — S6 switch file impianti** (Diego): switch definitivo della generazione e dell'invio dei file impianti (138972 S6, NA3). | ✅ | — |
| 2026-12-07 | **144208 — Gantt ripulito** (Diego): tolte le attività chiuse da più di due mesi. Asse da **ottobre a gennaio** (era luglio → novembre): spariscono le barre di sviluppo (luglio) e la parte di collaudo precedente; restano coda del collaudo fino al 19/10, produzione 24/10 e switch clienti da pianificare (tratteggio esteso fino al 09/12). Milestone, NA e dettaglio workstream invariati. | ✅ | Interpretazione ❓: pulizia applicata al Gantt |
| 2026-12-07 | **TODO 2027 — D8**: nella slide ogni tipo riporta la procedura di estrazione (`clicon_selez_dati_sew_pre_fil_sub_<tipo>_pp`). | ✅ | — |
| 2026-12-07 | **TODO 2027 — D8**: componente "Preadvising · sorgenti non standard SDA"; nella slide i tipi A, B, C, M, N, P vanno a capo. | ✅ | — |
| 2026-12-07 | **TODO 2027 — sezione D rinominata "Nuove attività"** (era "Nuove richieste (backlog)"); D2 impatti: **acquisizione variazioni** (era acquisizione preavviso · console). | ✅ | — |
| 2026-12-07 | **TODO 2027 — S4 e S5** (Diego): S4 switch definitivo dei palmari portando i canali SDA (NA1 138972); S5 attivazione CR IPER/ILP ❓ (testo ricevuto "attivazione del il…", NA4 138972). Sezione B spostata in pagina 13 per spazio. | ✅ | S5 da confermare ❓ |
| 2026-12-07 | **TODO 2027 — S1 descrizione** (Diego): proposta di partire dalle postazioni dei clienti che inviavano IF anche da login IS, perché con la generazione LDV abilitata ci passerebbero comunque. | ✅ | Frase finale da completare ❓; descrizioni S2 e S3 da ricevere |
| 2026-12-07 | **TODO 2027 — D8 pubblicazione del preadvising da canali non standard** (Diego): procedure `clicon_selez_dati_sew_pre_fil_sub_*_pp` tipi A e-commerce ARES web, B UPS Italia, C ritorno amministrativo, M porto assegnato da ERMES, N LDV cartacee porto assegnato, P bancario ❓ (dovrebbe già arrivare da `sew_spedizioni_work` canale BNC). Sezione D su due pagine: TODO alle slide 12-14, Iniziative chiuse alla **15**. | ✅ | Tipo P da verificare ❓ |
| 2026-12-07 | **144216 — avanzamento 10% → 90%** (Diego) nell'Executive Summary. RAG **rosso invariato** ❓ (da confermare se va rivisto). | ✅ | R3: % confermata da Diego |
| 2026-12-07 | **TODO 2027 — colonna Vincoli tolta dalla slide** (Diego): la Descrizione si allarga; i vincoli restano in `todo-2027.md`. | ✅ | — |
| 2026-12-07 | **TODO 2027 — D7** (Diego): normalizzazione indirizzo, nuova configurazione (tabella) per comportamento dedicato su indirizzi particolari (es. Amazon "rue Pilates"). | ✅ | Componente, interna/esterna e origine da confermare ❓ |
| 2026-12-04 | **TODO 2027 — nuove richieste D2-D6** (Diego): D2 variazione del preadvising (PCL, esterna), D3 recupero del preavviso (interna), D4 eventi di monitoraggio dell'acquisizione (PCL, esterna), D5 divisione di ce-dichiarato-smistatore con nuovo ce-dichiarato-palmari (vincolo: ANA_LDV non dismessa a breve), D6 data di caricamento nell'evento di chiusura file (PCL). Esclusa la separazione della normalizzazione dell'indirizzo da ce-dichiarato: è già nella lista delle stimate. | ✅ | Iniziative da assegnare |
| 2026-12-04 | **SAL 09/12 predisposto** (Diego): `SAL_DATA` 20261209, copertina "9 Dicembre 2026 · settimana 03/12 → 09/12", sottotitolo e nota Exec al 09/12, linea OGGI 09/12 (`today.m=6+9/31`), tratteggio 138972 esteso a oggi (R10). Contenuti e highlight **invariati**: si aggiornano con la sessione del 09/12. | ✅ | Settimana di riferimento 03/12→09/12 ❓ (ultimo SAL 25/11) |
| 2026-12-04 | **Traccia Scadenze eliminata** (Diego: documento non necessario). Tolti `governance/scadenze/`, il workflow e il comando SC di John; R1 diventa "governance separata dall'operativo". | ✅ | — |
| 2026-12-04 | **TODO 2027 — switch clienti e vincoli.** Nuova sezione **S · Switch clienti in produzione** come avvio delle attività 2027: S1 switch clienti invio file SDA, S2 switch clienti InvioEasy SDA (iniziativa 138972 ❓ da confermare), S3 switch clienti PDB (144208, in attesa decisione Poste NA1). Colonna **Vincoli** aggiunta a tutte le sezioni, da compilare ("da definire"). La TODO passa su **due pagine** (12: S+A+B · 13: C+D), Iniziative chiuse diventa la **14**. | ✅ | Deck generato in locale (14 slide), contenuto entro il footer; QA visiva non eseguita (manca LibreOffice) |
| 2026-12-04 | **TODO 2027 — nuova slide nel deck SAL.** Fonte di verità: `governance/sal/todo-2027.md` (4 sezioni: A da rilasciare in produzione · B in produzione da completare · C da autorizzare · D nuove richieste; 6 voci: A1 ce-dichiarato 26.11.04, A2 ce-stradario 26.11.05, B1 ce-stradario 26.11.03, C1 nuovo microservizio file impianti, C2 CAP fittizio, D1 rimozione id_postazione/codice_postazione per i PDB). Slide **12 "TODO 2027"** inserita prima di **Iniziative chiuse**, che diventa la **13**. Le voci si aggiornano prima nel .md, poi nella slide (R6). | ✅ | Deck generato in locale (13 slide), parità testuale slide 1-11 con il deck del 25/11; QA visiva non eseguita (manca LibreOffice) |
| 2026-12-04 | **Governance portata nel repo `sda-iniziative`** (`governance/`, gestita da John). Log copiato dalla versione del 25/11 senza modifiche di stato; **Specifica tecnica del deck** e **Ripartenza rapida** spostate in `governance/docs/`; il salvataggio in Knowledge è sostituito da git (un commit per sessione SAL). `build_sal.js` con output parametrizzato: rigenerato senza modifiche, **testo identico** al deck SAL 25/11 (12 slide). Traccia **Scadenze** avviata in `governance/scadenze/` (R1). | ✅ | Divergenze log ↔ script elencate in `governance/docs/handoff.md`, da confermare con Diego |
| 2026-11-25 | **SAL 25/11/2026** (settimana 19/11→25/11). **144216:** **test di integrazione in corso in ambiente di sviluppo** → workstream **Test integrati** in corso (verde); Gantt: test integrati avviati, prosecuzione da pianificare; **NA1** → test di integrazione in corso (owner Pellegrino / ttREPO); **DIP1** → collection disponibili in sviluppo, test integrati in corso (owner Tagliente / ttREPO, criticità Alta invariata); Exec: **solo** "Test di integrazione in corso in ambiente di sviluppo" in grassetto blu (rimosso il punto sugli sviluppi conclusi, su indicazione Diego). % e RAG **invariati** (10% rosso). **138972 / 138975 / 144208:** invariate (highlight Exec del 18/11 tornati in testo normale). Cover/Exec/linea OGGI al 25/11, tratteggio 138972 esteso a oggi. | ✅ | Deck rigenerato (12 slide), validazione e QA visiva effettuate. **build_sal.js ricostruito** dalla versione 28/10 in Knowledge + chat 18/11 (04/11, 11/11, 18/11, riscrittura Exec e correzioni Diego). **Assunti da confermare:** NA1 Capitini superata (collection rilasciate in sviluppo) · 138975 Collection BE non toccata · % e RAG 144216 invariati · NA3 S6 riformulata "verifiche in corso (ricicli CHG0194675)" |
| 2026-11-18 | **Correzioni Diego su cruscotti/dettagli (SAL 18/11)** *(recuperate il 25/11: non erano nel log ricaricato)*. **Exec riscritto da Diego** (un punto per iniziativa): 138972 "CR InvioEasy: test conclusi — documentazione di fine test in preparazione" · 144208 "In produzione dal 24/10" · 138975 "ICD ricevuti, sviluppi in corso" + "File esiti: verifiche ed interventi in prod in corso" · 144216 "Sviluppi effettuati, test su mock". **138972:** S3 fase → **Produzione** (verde); S5 **Doc. chiusura in verde**; S6 → **Verifiche in corso**; CR InvioEasy → **Doc. fine collaudi integrati in corso** (NA6 riallineata); **Stradario: SENGI riattivato** (verde) → **NA5 chiusa** (NA6 mantiene il numero). **138975:** **Collection BE in sviluppo** (ambra, NA1 "ICD ricevuti — sviluppo in corso"); **myPDB in sviluppo**; **mySDA: condivisione pianificazione fine sviluppi**; Gantt Collection BE/myPDB con sviluppo da metà novembre. **144216:** workstream diviso in **Sviluppo integrazione** (conclusi, rilasciati in sviluppo con mock-up — verde) e **Test integrati** (in attesa rilascio collection — ambra). | ✅ | **Assunti:** S3 nota "dismissione componenti da schedulare" mantenuta · S4 ambra "In chiusura" · % e RAG iniziative invariati |
| 2026-11-18 | **SAL 18/11/2026** (settimana 12/11→18/11). **138972 (98% ambra, invariato):** **CR InvioEasy — test conclusi, release note in preparazione** → nuova **NA6** (owner Della Puppa); CR table Test List → prodotto; dettaglio fase "Release note", sviluppo ✓ / collaudo ✓; nota Macro Timeline aggiornata. SENGI invariato (in corso). **144216 (10% rosso, invariato):** **sviluppi integrazione effettuati sulla base degli ICD condivisi**; **NA1** = riscontro alla mail di **Capitini** ("[External] RE: 138975 - Comunicazione esito preadvising ai clienti") su quando le nuove collection saranno in sviluppo per i **primi test integrati**; DIP1 aggiornata; Gantt: sviluppo su ICD + "Primi test integrati" da pianificare; workstream → "Attesa test integrati" (RAG riga ambra). **138975 / 144208:** invariate. Exec: nuovi avanzamenti in grassetto blu (quelli dell'11/11 tornano normali). Cover/Exec/linea OGGI al 18/11. | ✅ | Deck rigenerato (12 slide), validazione e QA visiva effettuate (cruscotto 138972: righe NA compattate a 0.33 per la NA6, evitato overflow della tabella CR sul footer). **Assunti da confermare:** Test List InvioEasy = prodotta · owner NA6 Della Puppa · owner NA1 144216 Capitini/ttREPO · 138975 non toccata nonostante la mail citi 138975 |
| 2026-11-11 | **SAL 11/11/2026** (settimana 05/11→11/11). **138975 / 144216:** **ICD collection record ricevuto da ttREPO** → Collection BE da "Attesa ICD" ad **"Attesa pianificazione"** (NA1 138975, A-39, dettaglio Collection BE, NA1 e DIP1 144216, highlight Exec). % e RAG **invariati** (138975 40% rosso · 144216 10% rosso). **138972:** riattivazione SENGI **ancora in corso** (nessuna variazione rispetto al 04/11), 98% ambra. **144208:** invariata. Cover/Exec al 11/11, linea OGGI 11/11, tratteggio 138972 esteso a oggi. **Executive Summary:** avanzamenti della settimana (riattivazione SENGI · ICD collection record ricevuto) **in prima posizione e in grassetto blu**, con legenda in nota. | ✅ | Deck rigenerato (12 slide), validazione e QA visiva effettuate. **Assunti da confermare:** prossimo passo Collection BE = pianificazione sviluppo ttREPO · data ricezione ICD collection record non comunicata · RAG 138975/144216 resta rosso |
| 2026-11-04 | **SAL 04/11/2026** (settimana 29/10→04/11). **138972 (98% ambra, invariato):** **S9 Ottimizz. duplicato Mongo attivato e chiuso** (A-54 chiusa) → NA4 ridotta alla sola **attivazione CR IPER**; **Stradario: riattivazione SENGI in corso** (NA5). Highlight Exec ridotto a 2 punti (S9 Mongo attivato — chiuso · Riattivazione SENGI in corso). **144208:** NA1 → **Poste: decidere se attivare un cliente (avvio switch)**, milestone switch allineata. **138975 / 144216:** invariate, in attesa ICD collection record. Macro Timeline: tratteggio 138972 fino a oggi, nota "dal 21/10 test InvioEasy · riattivazione SENGI". | ✅ | Deck rigenerato (12 slide). **Recuperato l'11/11** da SAL_PCL127_6.pptx (log 04/11 non ricaricato in Knowledge). Assunti da confermare: CR IPER ancora da attivare · owner SENGI Mereu · NA1 144208 = decisione su un primo cliente |
| 2026-10-28 | **144208 — highlight Executive Summary semplificato:** riportato solo "In produzione dal 24/10" (rimossi switch/NA dall'highlight; restano nel cruscotto). | ✅ | Solo build_sal.js e log |
| 2026-10-28 | **138975 — File esiti in produzione dal 25/10.** Filone chiuso: dettaglio → Produzione ✓ 25/10; NA2 (collaudo File esiti) rimossa dal cruscotto; A-44 chiusa; Gantt e Macro Timeline con rilascio 25/10; highlight Exec aggiornato. % e RAG invariati (40% rosso) in attesa di conferma. | ✅ | Solo log e build_sal.js — deck da rigenerare su richiesta |
| 2026-10-28 | **Macro Timeline — riga 138972.** Barra fermata a **oggi (28/10)** e divisa: Collaudo pieno fino al **21/10**, poi segmento tratteggiato **21/10 → 28/10** con nota "dal 21/10 solo test InvioEasy" (nell'ultima settimana l'unica attività in corso è il **test InvioEasy**). Marker Go live progr. allineato a oggi. | ✅ | Deck rigenerato (12 slide), QA visiva effettuata |
| 2026-10-28 | **138972 — rettifiche e nuovo workstream.** **S9 Mongo:** software in produzione dal 24/10 ma **da attivare** (era registrato come attivo). **CR IPER:** software rilasciato, da attivare (invariato) → NA4 ora **attivazione CR IPER + S9**. **S6 File Impianti:** **rilascio ricicli con CHG0194675 ancora da fare** (non eseguito) → NA3 riformulata. **Nuovo workstream Stradario:** **rilasciato 27/10** per la **riattivazione SENGI** → **nuova NA5 riattivazione SENGI**. % e RAG invariati (98% ambra). | ✅ | Solo log e build_sal.js — deck da rigenerare su richiesta. Owner stradario/SENGI ipotizzato Mereu, da confermare |
| 2026-10-28 | **SAL 28/10/2026 — 138972 (97% → 98% ambra).** **S4 ANA_LDV:** switch palmari eseguito **sabato 24/10** per PDB, PDW, OLP e TUP; **bancari attivati lunedì 26/10**; **nuova NA1: switch totale sew_spedizioni_out_tot e palmari**. **S6 File Impianti:** ricicli rilasciati con **CHG0194675** (NA3 → verifica esito). **S9 Mongo:** ✅ in produzione (24/10, con 144208). **CR Add ON** allarmi/cron: ✅ in produzione (24/10, con 144208). **CR IPER:** rilasciata in produzione, **da attivare** (NA4). Milestone cruscotto "ott" sostituita da "24/10" + "da definire" (switch totale + attivazione IPER). Invariati S1, S3, S5, InvioEasy. 138975/144216 invariate. | ✅ | Deck rigenerato (12 slide), QA visiva effettuata. Bancari attivati 26/10 (corretto da "pancari") |
| 2026-10-28 | **SAL 28/10 — 138975 e 144216.** **138975:** **ricevuti nuovi mock-up**; **ICD file ricevuto 27/10**; Collection BE → **in attesa ICD collection record** (ttREPO). **144216:** **mock-up approvato** (A-41 chiusa, NA mock-up rimossa dal cruscotto); resta in attesa della **Collection BE da ttREPO**. % e RAG invariati (138975 40% rosso · 144216 10% rosso). | ✅ | Solo log e build_sal.js — deck da rigenerare su richiesta |
| 2026-10-27 | **144208 — codice in produzione (sabato 24/10), switch non avviato.** Il rilascio è avvenuto **24/10**; **nessun canary né big bang partito**: si è **in attesa di Poste per lo switch** (NA1 lista clienti con ordine di switch, ora bloccante). Workstream → fase **Attesa switch (Poste)**, sviluppo/UAT ✅, produzione = codice rilasciato 24/10. **NA6 chiusa**: verifica scarto sticker già usato eseguita, comportamento del preadvising **migliorativo rispetto alla mediation**. **Restano aperte** NA1 (Poste), NA4 (DDT, ACN, altra iniziativa), NA5 (errori multipli su feedback, ACN), NA7 (campo errore da sistema esterno, ACN). Avanzamento 100% verde invariato. Sostituisce l'interpretazione iniziale 'in produzione/canary dopo 25/10'. | ✅ | Solo log — deck da rigenerare per SAL 28/10 su richiesta (linea OGGI → 28/10) |
| 2026-10-20 | **144208 — aggiornamento (UAT completato).** **Collaudo concluso, UAT completato 19/10**; **canary dopo il 25/10 su richiesta del cliente** (era 15/09). Workstream **Retrocompatibilità verso nodo** e **Arricchimento da topic BEP**: sviluppo **95% → 100%** → NA2 chiusa. **Go live X10 confermato** ("R10" da conferma). Avanzamento **75% → 100%**, RAG **ambra → verde**. **Aperti post UAT (NA4–NA7):** caricamento e validazione DDT (da lavorare sotto altra iniziativa) · propagazione errori multipli su file feedback clienti configurabile per cliente · verifica scarto sticker già usato · riporto campo errore verificato su sistema esterno — **tutti a carico ACN**. Deliverable invariati (Scheda sicurezza da fare). NA1 lista clienti switch non aggiornata. | ✅ | Solo log — deck da rigenerare su richiesta |
| 2026-09-23 | **Scheda Iniziative chiuse (slide 12) — etichette.** Campo data rinominato **"Data chiusura · rilascio in produzione"**: per le iniziative chiuse la data di chiusura **coincide con la data di rilascio in produzione**, e va esplicitato. Rimossa di conseguenza la ripetizione "Rilascio in produzione effettuato" dall'Esito (146055) e "in produzione" da quello di 144213. | ✅ | Solo `build_sal.js` e log — **deck NON rigenerato** |
| 2026-09-23 | **Convenzione terminologica.** *cloud* = *mondo new* e *on prem* = *mondo old*: nei deliverable si usa **una sola** dicitura, mai la forma ridondante "Cloud (mondo new)". Corretta la scheda **Iniziative chiuse** (slide 12): 144213 ambiente → **Cloud**; esito → "nessuna attivita prevista on prem". | ✅ | Solo `build_sal.js` e log — **deck NON rigenerato** su indicazione |
| 2026-10-07 | **SAL 07/10/2026** (settimana 01/10→07/10). **138972 (95% → **97%** ambra):** S4 · sew_spedizioni_out_tot switch eseguito ✅ — switch palmari pronto, da schedulare (A-46). S5 · InvioFile: test conclusi, in preparazione documentazione e Test List per chiusura formale. CR IPER: test conclusi, in preparazione documentazione e Test List per chiusura formale. S6 · File Impianti: in riciclo collaudo. **144208/138975/144216:** invariate. | ✅ | Deck rigenerato (12 slide), QA visiva effettuata |
| 2026-09-30 | **SAL 30/09/2026** (settimana 24/09→30/09). **138972 (95% ambra):** CHG0190464 eseguita — differenze residue ANA_LDV (switch palmari e sew_spedizioni_out_tot da schedulare); S5 InvioFile in chiusura — esecuzione no regression; CR IPER documentazione test in stesura; S6 produzione parallela attiva; S9 Mongo con 144208. **138975/144216:** invariate (bloccate su ttREPO, go live gennaio 2027). **144208:** invariata (75% ambra). | ✅ | Deck rigenerato (12 slide) e QA visiva effettuata | (uscita dalla release X10) per il blocco Collection BE ttREPO — Macro Timeline estesa a gen 2027, Gantt di entrambe riportati su asse Set→Gen. **138975 · File esiti**: sviluppo **concluso**, **collaudo da avviare**. **138972 · CR IPER** (Recupero da PACCHI.ILP.INBOUND.ANAGLDV): **HLD prodotto**, **Test List in corso**. **138972 · Add ON** (Allarmi n. minimo file · Cron verifica stati): **testato e Test List condivisa**, **in attesa di rilascio in produzione con la Fase 2 (144208)**. | ✅ | Deck rigenerato (12 slide) e QA visiva effettuata |
| 2026-09-22 | **SAL 22/09/2026** (settimana 17/09→22/09). **138972** (90% → **95%**): **S8 rilasciato in produzione** (chiuso); **S3** `ce-dichiarato` non più alimentato (topic spento), dismissione componenti da schedulare; **S6** produzione parallela attiva (file passati manualmente ai software impianti old+new); **S4** CHG0190464 pronto per segnalazioni minori, **in attesa slot GA**; **S5** test mirato su multicollo eseguito (17/09), collaudo ancora aperto in attesa verifica caso specifico; **S9 Mongo** in rilascio con 144208 il 22/09; **CR IPER** in chiusura test integrato 23/09; CR InvioEasy Test List in stesura. **138975/144216**: nessun passo avanti, bloccate su ttREPO. **144208**: da aggiornare con Fenaroli. **144213/146055**: confermate chiuse. | ✅ | Solo log — deck da rigenerare su richiesta |
| 2026-09-16 | **SAL 16/09/2026** (settimana 10/09→16/09). **138972** (80% → **90%**): **rilascio unico S4 ANA_LDV + S6 File Impianti effettuato 10/09** → in produzione, con **produzione file anche dal new in BS verso Impianti**; **S5 InvioFile** non chiuso l'11/09 → **riciclo casi particolari**, approfonditi con **Allegrini 15/09**, **re-test 17/09** poi nuovo feedback; **S3** richiesta **nuova disattivazione `ce-dichiarato`** in corso, **dismissione topic entro la settimana**; **S8** **in rilascio 16–17/09** (vincolo rilascio unico sul new sciolto); **S9 Mongo** confermato in rilascio con 144208 il **22/09**. **144213:** **rilascio sul new effettuato** → **100%**, **iniziativa chiusa** (solo mondo new, nessuna attività sul old); NA1 chiusa. **146055:** **rilascio in produzione 10/09** → **100%**, **iniziativa chiusa**; **DIP1 lista CAP generici superata**; NA1/NA2/NA3 chiuse. **138975:** call ttREPO 09/09 e 11/09 svolte → **ancora bloccata**, nuove call di approfondimento, in attesa di pianificazione ttREPO; RAG **rosso**, 40% invariato (file esiti **non aggiornato**, da verificare). **144216:** invariata — vincolata a 138975 (attesa pianificazione ttREPO) + **mock-up ancora in attesa di approvazione**; RAG **rosso**, 10%. **144208:** nessun update — canary/fine collaudo **22/09** (slittamento già recepito la settimana scorsa), 75% ambra. | ✅ | Solo log — deck da rigenerare su richiesta |
| 2026-09-08 | **Aggiornamento operativo 08/09.** **138972:** rilascio unico **S6 File Impianti + S4 ANA_LDV (fix BS palmari)** inviato, in attesa go live prod; S5 InvioFile chiusura **11/09**; CR InvioEasy Test List in stesura (Zanghi). **138975:** RAG **rosso** — soluzione ttREPO ri-bloccata, call 09/09 e 11/09 in agenda; file esiti in corso (15/09). **144216:** RAG **rosso** — ri-bloccato per ttREPO, rischedulazione necessaria. **146055:** richiesta rilascio prod inviata, avanzamento **95%**. **144213:** stesso rilascio unico già inviato, invariato. | ✅ | Solo log — deck da rigenerare su richiesta |
| 2026-09-02 | **138972 — Prossime Azioni riorganizzate + smarcature.** NA sostituite integralmente, ora **tre**: **NA1** Collaudo Impianti (S6) — Mereu; **NA2** Collaudo InvioFile (S5), in corso — Mereu (chiusura 11/09); **NA3** Stesura Test List InvioEasy, in corso — **Zanghi**. **Smarcate e rimosse:** S4 Palmari (**deciso: rilascio unico con S6**, in attesa) · S8 vincolo 146055 (**vincolo confermato**: S8 in attesa del rilascio unico sul **new** per poter essere rilasciato sul **old**) · CR IPER (**collaudo pianificato 11/09 → 23/09**) · S3 Dismissione (esce dalle NA, resta nel dettaglio con data 09/09). **CR InvioEasy:** Test List **da fare → in stesura** (tabella CR, nota dettaglio, highlight Exec). | ✅ | Deck rigenerato e QA visiva effettuata |
| 2026-09-02 | **Aggiornamenti finali sessione.** **144216:** highlight Exec → "avanzamento come da pianificazione — **03/09 condivisione mock-up**; fine sviluppo 11/09"; **Mock-up reinserito** come workstream nel dettaglio (slide 13, owner Pellegrino, condivisione 03/09). **146055:** rimosso **Add on — logica provincia** da Executive, workstream (slide 15), Prossime Azioni e riga Gantt (slide 14) → resta la sola NA1 nuovo collaudo utente. **138972 Exec:** aggiunti i due highlight mancanti — **Generazione LDV** (collaudo INVIOFILE ripianificato 11/09) e **CR InvioEasy** (in attesa di pianificazione, HLD prodotto); riga Exec allungata e font ridotto per contenere 6 bullet senza overflow. | ✅ | Date/note da "Attività aperte — date di fine" (deliverable separato) |
| 2026-09-02 | **138972 — aggiornamento S6 e S9.** **S6 File Impianti**: rilascio inviato → **in attesa di nuovo test con Allegrini** (fase "Collaudo (nuovo test)"); aggiornati Exec, NA1 cruscotto e dettaglio. **S9 Ottimizz. verifica duplicato collection Mongo**: **sviluppo concluso**, **in rilascio con la Fase 2 (144208)** — rilascio 15/09 con inizio Business Simulation. | ✅ | — |
| 2026-09-02 | **144213 — aggiornamento avanzamento.** Avanzamento **95% → 97%**. Stato: **rilascio con le ultime fix pronto al rilascio**, in attesa degli stream (138972) per **invio rilascio unico**. Aggiornati Exec (slide 3), cruscotto (slide 10) e dettaglio (slide 11: fase "Rilascio pronto (attesa)", banner Go live, nota workstream). | ✅ | — |
| 2026-09-02 | **Integrazione date puntuali nel SAL** da "Attività aperte — date di fine" (estratto 31/08, deliverable separato). **138972 dettaglio:** S3 → **09/09 · NA5** (post rilascio 02/09 che copre l'ultimo 0,02% errori acquisizione BEP); S5 collaudo INVIOFILE **03/08 → 11/09** (era 04/09); S6 → **02/09 · NA1** (condivisione release note se test 01 ok); S9 Mongo → **15/09, con inizio BS**; CR IPER collaudo → **12/09 → 23/09** (release note 23/09). Corretto rimando NA di S3 nel dettaglio (era NA4, ora **NA5**, coerente col cruscotto). **146055:** fa fede il SAL (resta in attesa nuovo collaudo utente). **144208:** BS 15/09 non esplicitata (già coperta dal canary). | ✅ | Il documento resta un deliverable separato, non storicizzato col SAL |
| 2026-09-02 | **Delta SAL 02/09 (aggiornamenti operativi).** **138972:** S6 File Impianti → **rilascio inviato, in attesa go live prod** (unico con 144213), primo test effettuato/riciclo in corso; S5 Gen. LDV ripianificazione 03/08→04/09, chiusura **11/09**; S3 dismissione differenze raccolte, call da schedulare, post prossimo rilascio; **palmari** differenze old verificate col PM, in risoluzione su thread, rilascio in attesa chiusura test S6 + test 144216 (rilascio unico). **138975:** avanzamento **30% → 40%** (file esiti in corso, rilascio 15/09); ttREPO/mySDA in attesa riscontri (mail Tagliente). **146055:** collaudo utente **31/08**, riciclo sviluppato → in attesa nuovo collaudo utente. | ✅ | Delta da altra chat |
| 2026-09-02 | **Recupero contenuti SAL 26/08 non recepiti nel log** (il log 02/09 era ripartito dalla baseline 22/07, saltando il 26/08 per le iniziative non-144208). **138972:** aggiunti **S8 Update dato normalizzato** (WS·mySDA·old, sviluppo concluso, NA3 vincolo 146055), **S9 Ottimizz. verifica duplicato collection Mongo** (in collaudo, rilascio con 138972); S4 rinominato **ANA_LDV — Business Simulation palmari** (rilascio pronto, NA2); **CR IPER** → sviluppo concluso, collaudo da pianificare (NA4); **Add ON** allarmi/cron → rilascio in conclusione. **144213:** allineata al PPT 26/08 → **95%**, rilascio ultime modifiche **in produzione**, iniziativa in chiusura, NA1 chiusa, matrice produzione ✅. **144216:** corretta reintroduzione errata del **Mock-up** (rimosso dal 29/07) → resta solo **Sviluppo integrazione** in corso; aggiunte NA1 (allineamento 138975) e NA2 (emissione SF/Test List). **146055:** aggiunto workstream **Add on — logica provincia** (da valutare). **144208 invariata** (resta la versione Fenaroli: 75%, sviluppi 95%). | ✅ | Fonte: SAL_PCL127_20260826.pptx |
| 2026-09-02 | **144208 — aggiornamento avanzamento.** Avanzamento Exec Summary **55% → 75%**. Workstream **Retrocompatibilità verso nodo** e **Arricchimento da topic BEP**: sviluppo **80% → 95%**. NA2 aggiornata a 95%. build_sal.js e log aggiornati; deck rigenerato (slide 3 e 7). | ✅ | — |
| 2026-09-02 | **SAL 02/09/2026** (settimana 27/08→02/09). **138972:** S5 Gen. LDV test in corso, chiusura ripianificata **11/09**; S6 File Impianti primo test effettuato, riciclo in corso; S3 dismissione post prossimo rilascio; **palmari**: rilascio in attesa chiusura test S6 + test 144216 (rilascio unico). **138975:** avanzamento **30%**, file esiti in corso rilascio 15/09; ttREPO/mySDA in attesa riscontri (mail Tagliente). **144216:** mock-up condivisione prevista 03/09, sviluppi futuri. **146055:** **90%**, autorizzazione ricevuta, sviluppo completato, collaudo utente 31/08 effettuato, riciclo sviluppato → in attesa nuovo collaudo. 144208/144213 invariate. | ✅ | Log aggiornato |
| 2026-08-25 | **144208 — aggiornamenti finali sessione.** SF → ✅ prodotta. Retrocompatibilità verso nodo: sviluppo **80%** (era 60%). Aggiunto workstream **Arricchimento da topic BEP** (Fenaroli, Sviluppo in corso 80%). Slide 7 aggiornata (rH 0.36 per 9 righe). | ✅ | build_sal.js e log aggiornati |
| 2026-08-25 | **144208 — allineamento da SAL_PCL127_20260731.pptx** (fonte di verità). Slide 6: NA2 owner → **Fenaroli** (sviluppo avviato in autonomia, nessun commitment ttREPO, 90%); NA3 **deploy risolto** (ritardo 2 sett. assorbito da shift T&A, canary 15/09 confermato). Slide 7: aggiunto workstream **Retrocompatibilità verso nodo** (Fenaroli, Sviluppo in corso 60%); note workstream collaudo → "Deploy risolto — ritardo assorbito da shift T&A"; **SF**: confermata *da fare* (non prodotta). A-30 chiusa. | ✅ | build_sal.js e log aggiornati; deck da rigenerare su richiesta |
| 2026-08-25 | **144208 — Specifica Funzionale completata** (slide 7 consegnata). Chip SF: da fare → ✅ prodotta. Deliverable 144208 ora: HLD ✅ · SF ✅ · DP ✅ · Test List ✅ · Scheda sicurezza da fare. **Retrocompatibilità verso nodo**: sviluppo **90% completato** (NA2 aggiornata). | ⚠ Parzialmente errato — SF confermata *da fare* dalla PPT 31/07; NA2 owner era ttRepo (corretto in questa sessione) | Superato da riga sopra |
| 2026-07-29 | **Nuova iniziativa 146055 — Validazione del CAP/Località** (entrata 28/07). Priorità **2-High**, referenti Vergeat/Gentile/**Mereu**, posizione deck **6**. **Stima prodotta 28/07** (HLD). Pianificazione: analisi prime 2 sett. agosto · sviluppo fine **30/08** · **4 gg** test · go live a valle (~05/09 indicativo). **DIP1**: PCL fornisce lista CAP generici. **NA1** autorizzazione formale (in attesa). Highlight: richiesta entrata 28/07, stima+pianificazione fornite, in attesa autorizzazione formale. | ✅ | Deck da rigenerare su richiesta (inserimento pos. 6 + rinumerazione) |
| 2026-07-29 | **SAL 29/07/2026** (settimana di riferimento 23/07→29/07). Sessione di preparazione: consolidati gli aggiornamenti sotto (138972 rilascio S6+campo qualità / palmari / segnalazioni chiuse; 144213 rilascio unico; 138975 call ttREPO; 144216 fine sviluppo 11/09 + rimozione mock-up). Alla rigenerazione: **cover, linea OGGI (29/07) e sottotitolo Exec** da portare a 29/07. | ✅ | Deck da rigenerare su richiesta |
| 2026-07-29 | **144216 — rimossa attività Mock-up.** Eliminata l'attività "Mock-up da far approvare" dalla tabella attività. Resta il solo workstream **Sviluppo integrazione** (fine sviluppo 11/09). | ✅ | Deck da rigenerare su richiesta |
| 2026-07-29 | **144216 — fine sviluppo 11/09.** Definita data **fine sviluppo integrazione = 11/09**. Aggiornata attività Sviluppo integrazione e riga Storico. | ✅ | Deck da rigenerare su richiesta |
| 2026-07-29 | **138975 — call ttREPO fatta.** Call con ttREPO svolta: **smarcati alcuni punti aperti** su **struttura collection**, **nomi** e **pianificazioni**. Restano punti aperti → **nuova call di aggiornamento 30/07**. Aggiornati highlight e NA1 (Collection BE / call ttREPO). | ✅ | Deck da rigenerare su richiesta |
| 2026-07-29 | **138972 — segnalazioni pending chiuse.** Tutte le segnalazioni del monitoraggio Service Control Room (smistatore · validatore · lag) **chiuse**. Sezione Segnalazioni Pending confermata **rimossa** dal cruscotto. | ✅ | Deck da rigenerare su richiesta |
| 2026-07-29 | **138972 — palmari: differenze dal old verificate con il PM.** Le discrepanze rispetto al mondo old sono state **verificate con il PM**, sono **in risoluzione** e le risoluzioni sono **tracciate su thread dedicato**. Aggiornata NA2 (A-27, parte palmari). | ✅ | Deck da rigenerare su richiesta |
| 2026-07-29 | **Rilascio unico File Impianti (138972 · S6) + console (144213).** Rilascio **inviato**: contenuto **campo qualità** normalizzazione + **correzione scarti in produzione**. Stato: **inviato, in attesa go live prod** per entrambe. **NA1 138972** (Invio rilascio File Impianti + campo qualità) e **NA1 144213** (Rilascio in produzione) **restano aperte** fino a conferma prod. Aggiornati dettaglio S6, scheda/attività 144213, azioni A-03/A-26/A-07. | ✅ | Rilascio unico per le due iniziative; deck da rigenerare su richiesta |
| 2026-07-27 | **144208 — aggiornamento stato collaudi.** (1) **Canary posticipato al 15/09**: T&A ha bisogno di tempo per certificazione; collaudi integrati possono continuare fino a tale data. (2) **Collaudo in difficoltà**: problemi di deploy sull'ambiente di collaudo → RAG tutti i workstream in collaudo verde → **ambra**. (3) **NA1 chiusa**: credenziali SAP EM ricevute da Poste → Integrazione SAP EM sbloccata. Nuova NA3 aperta (deploy amb. collaudo). (4) **Doc. Progettuale completato** → chip deliverable aggiornato (HLD ✅ · DP ✅ · Test List ✅; SF e Scheda sicurezza da fare). Gantt e Macro Timeline aggiornati. % avanzamento 50% → 55%. | ✅ | build_sal.js aggiornato; deck da rigenerare su richiesta |
| 2026-07-22 | **SAL 22/07** (data corretta: settimana 16/07→22/07; cover, linea OGGI e sottotitolo Exec aggiornati). **138972 — Prossime Azioni riorganizzate:** NA1 = **Invio rilascio File Impianti + campo qualità normalizzazione** (azione unica); NA2 = **call dismissione PRE_POSTE + call approfondimento differenze residue palmari**. **S5** nota ripianificazione accorciata. **Layout dettaglio:** allargata la **colonna Note** (x 10.6, ~2.18") restringendo le colonne date/owner; `rH` dettaglio 138972 0.33→**0.38** per leggibilità note su 2 righe. | ✅ | build_sal.js aggiornato; deck rigenerato (senza PDF/QA su richiesta) |
| 2026-07-21 | **138975 — aggiornamento (SAL 15/07).** Highlight settimana: **call con ttREPO lunedì 27/07** (al rientro dalle ferie di Muru); **consumer su PreadNew** per popolare topic ttREPO **completato al netto dei ricicli** (ancora punti aperti); **soluzione file esiti condivisa con Fabrizio (Allegrini)**, da consolidare al suo rientro. **Prossime Azioni** sostituite: NA1 **call con ttREPO 27/07**, NA2 **call con Allegrini per consolidare file esiti**. | ✅ | build_sal.js aggiornato; deck rigenerato (senza PDF/QA) |
| 2026-07-21 | **138972 — aggiornamento (SAL 15/07, sessione consolidamento).** Highlight settimana: **presa in carico completa allarmi** da Service Control Room e GA · **InvioFile proposta ripianificazione** · **palmari differenze residue condivise**. **Segnalazioni pending**: smistatore + validatore **entrambe chiuse** → sezione rimossa dal cruscotto. **Prossime Azioni** sostituite: NA1 **invio rilascio File Impianti**, NA2 **campo qualità normalizzazione** (rimosse le precedenti S3 dismissione + check palmari). **S5 Generazione LDV**: proposta ripianificazione [FM] — collaudo Fase 1 INVIOFILE **03–07/08** (affiancamento Sara), poi **31/08–04/09** (intera attività 03/08→04/09). **S7 Monitoraggio SCR**: tutto **chiuso al 20/07**. **Add ON** allarmi/cron: fase **Sviluppo in corso** (era da pianificare). | ✅ | build_sal.js aggiornato; deck rigenerato (senza PDF/QA su richiesta) |
| 2026-07-21 | **Consolidamento log unico.** Merge del branch **Fenaroli** (autorevole su **144208**) con il PPTX **`SAL_PCL127_20260715.pptx`** di Diego (autorevole su **138972 / 138975 / 144213 / 144216 / Macro Timeline**). Verificata coerenza: 144208 identica tra le due fonti. Allineamenti dal PPTX: **144213** avanzamento **85%**, owner console dettaglio **Irina Fine** (Colucci resta referente iniziativa), collaudo **concluso** → produzione in attesa (NA1); **144216** aggiunta alternativa **mock-up** per avanzare; matrice fasi 144213 → collaudo concluso/produzione in attesa. Eliminati i log duplicati precedenti (`project_log.md` 02/07 + `project_log_1.md` 15/07) → **file unico**. | ✅ | Fonte di verità unica ristabilita. Convenzione: chi chiude la sessione ricarica `project_log.md` **sovrascrivendo**, non aggiungendo un nuovo file |
| 2026-07-15 | **Acquisito baseline `SAL_PCL127_6.pptx`** (modifiche manuali sopra il merge). **138972:** S6 File Impianti collaudo **smarcato → concluso**; CR *Recupero da PACCHI.ILP.INBOUND.ANAGLDV* **da pianificare → In corso**; NA2 palmari owner **Mereu / Vergeat**. **138975:** NA1 Collection BE **+ Sollecito 13/07**; NA2 File esiti call **da rischedulare** (era 08/07). **144213:** console **collaudo concluso**, produzione **in attesa (prossima settimana)**; NA1 → **Rilascio in produzione**. | ✅ | build_sal.js allineato al baseline (2 micro-uniformazioni: nota S6 'concluso'; formato 'NA1 · ') |
| 2026-07-15 | **138972 — highlight settimana + prossima azione.** Highlight Exec (3 punti): switch PDB→PDW; presa in carico monitoraggi da **SVC e GA**; **InvioFile in ripianificazione**. Nuova **prossima azione (NA2)**: *richiedere check a palmari sulle ultime pubblicazioni* → sostituisce la NA2 File Impianti. | ✅ | — |
| 2026-07-15 | **138972 aggiornata.** **S2** Switch PDB→PDW **completato con successo** (08/07). **S3** Dismissione PRE_POSTE_NORM.: differenze raccolte, da condividere settimana prossima → **NA1** call da schedulare (file DHL da blob storage). **S6** File Impianti: **collaudo concluso** (era smarcato) → rilascio in produzione **27/07**. **S5** Generazione LDV: fine collaudo 08/07 **da ripianificare**. **S7** Monitoraggio SCR: presa in carico quasi completata (parziale), completamento **28/07** al netto delle segnalazioni. **Segnalazioni:** allarme lag **risolto (10/07)** → rimosso dai pending; allarme smistatore e allarme validatore **in fix, data prev. ris. 18/07**. Numerazione dettaglio filoni allineata al deck (S5 Gen. LDV · S6 File Impianti · S7 Monitoraggio). | ✅ | — |
| 2026-07-14 | **144208 — Gantt Axway e DIP1:** barra sviluppo Axway accorciata (inizio sviluppo posticipato rispetto agli altri workstream). DIP1 · Sistema BEP: criticità → **Alta**; stato → **Implementato tramite reverse engineering codice mediation**. | ✅ | Deck rigenerato |
| 2026-07-14 | **144208 — aggiornamenti workstream:** Acquisizione PDB e Dichiarato-builder → fase **Collaudo** (sviluppo ✅ concluso). Workaround integrazione BEP **rimosso**. Sviluppo Axway → sviluppo ✅ concluso, fase **Collaudo**. | ✅ | Deck rigenerato |
| 2026-07-14 | **144208 — aggiornamenti:** milestone fine collaudi spostata **01/08 → 07/08**. Workstream **ce-dichiarato-validatore** e **Integrazione con BEP**: sviluppo concluso (✓ verde), fase → Collaudo. **Test List**: da fare → **prodotto**. | ✅ | Deck rigenerato |
| 2026-07-07 | **144208 — aggiornamento collaudo/produzione e NA:** collaudi integrati **15/07 → inizio agosto**. Go live completo **ottobre**; produzione con **switch canary da agosto** (clienti piccoli per primi). Aperte **NA1** (credenziali SAP EM da Poste, blocca collaudo SAP EM) e **NA2** (lista clienti con ordine di switch, blocca avvio canary). | ✅ | — |
| 2026-07-07 | **144208 — NA1 definita:** collaudi integrati di tutti i workstream (escluso Axway) al **15/07**, data coincidente con fine sviluppi. Colonna Collaudo aggiornata per tutti i workstream Fenaroli. | ✅ | — |
| 2026-07-07 | **144208 aggiornata:** avanzamento **10% → 50%**, RAG ambra. Fine sviluppo workstream ce-dichiarato-validatore / Integrazione BEP / Integrazione SAP EM / File esiti: **01/08 → 15/07** (tutti allineati). Aggiunto workstream **Sviluppo Axway** (owner Poste). DIP1 · Sistema BEP: stato aggiornato a **"Workaround operativo, rischio ridotto"**. Highlight Exec: "Avanzamento sviluppi al 50%; workaround BEP operativo, rischio ridotto". | ✅ | Deck da rigenerare su richiesta |
| 2026-07-07 | **144208 aggiornata:** avanzamento **10%** (era 80%), RAG ambra; highlight "Sviluppi stream in corso". Aggiunto workstream **Workaround per integrazione BEP** (avviata, owner Fenaroli). | ✅ | Slide non rigenerate (solo log) |
| 2026-07-07 | **144208 — aggiunti workstream** (owner Fenaroli): ce-dichiarato-validatore (validatore BEP), Integrazione con BEP, Integrazione con SAP EM, Gestione e creazione file di esiti — **fine sviluppo 01/08**. Totale 6 workstream (i primi due Acquisizione file PDB e Dichiarato-builder mappe PDB restano fine 15/07). | ✅ | — |
| 2026-07-07 | **144208 attivata** (esce da parcheggiata) come **Fase 2 — acquisizione file PDB**, in **2ª posizione**. Referenti Vergeat/Gentile/**Fenaroli**, priorità 2-High, Go live **X10**. Workstream: **Acquisizione file PDB** e **Dichiarato-builder — implementazione mappe PDB** (fase Sviluppo, **fine 15/07**; collaudo/produzione da definire). Deliverable: solo **HLD** prodotto. **Dipendenza DIP1 · Sistema BEP**. Exec ~80% verde. **Conflitto A-18 risolto:** 144208 = preadvising Fase 2 (file PDB), il perimetro palmari PTL NON le appartiene. | ✅ | Deck da rigenerare su richiesta (inserimento in pos. 2 + rinumerazione) |
| 2026-07-07 | **SAL 07/07** (linea OGGI → 07/07). **138972:** Switch PDB/PDW (S2) spostato **06/07 → 08/07** (milestone, dettaglio S2, highlight Exec). **138975:** File esiti — call di condivisione soluzione **schedulata 08/07** (NA aggiornata). **144213:** call di collaudo con PM Gentile **schedulata 09/07** (NA1 aggiornata, collaudo console 09/07). **144216:** invariata (10% ambra). RAG invariati: 138972 70% ambra, 138975 10% ambra, 144213 85% verde. | ✅ | Deck rigenerato su richiesta |
| 2026-07-02 | **Macro Timeline:** aggiunta **linea "OGGI" (02/07)** grigia verticale che attraversa la timeline con etichetta. **138975** allineata a **144216** nelle fasi macro (Analisi/Sviluppo/Collaudo) e Go live **X10**. **Banner Referenti · Go live** nel dettaglio reso più grande/evidente (fascia con sfondo, 12pt). | ✅ | — |
| 2026-07-02 | **Dipendenze riposizionate.** La sezione **DIPENDENZE** ora è in alto, **in linea con MILESTONE (layout 50/50)**, come vincoli di partenza: tabella compatta **Dipendenza (DIP1/DIP2) · Owner · Criticità · Stato**. Le **Prossime Azioni** che sciolgono un vincolo riportano il rimando **"propedeutica a DIPx"** (144216: NA1 pianif. SF e NA2 pianif. Mock-up → propedeutiche a DIP1). Milestone resta a tutta larghezza dove non ci sono dipendenze. | ✅ | — |
| 2026-07-02 | **Richieste cliente.** Nuova **slide 2 · Macro Timeline** (giu→dic): 1 riga per iniziativa con fasi macro Analisi/Sviluppo/Collaudo, rilasci in produzione e **Go live evidenziato**. Aggiunta sezione **DIPENDENZE** accanto a Prossime Azioni (popolata solo in **144216**: "Sviluppi fermi per dipendenza da 138975 rel. X10, in attesa di ttREPO"); su 144216 le Prossime Azioni diventano **pianificazione Specifica Funzionale + Mock-up**. **Segnalazioni Pending** arricchite con **Data prevista risoluzione** e **Criticità** ("da definire" dove non note). | ✅ | — |
| 2026-07-02 | **138972 — nuova Change Request:** "Recupero da PACCHI.ILP.INBOUND.ANAGLDV — preavviso da sistema IPER". Deliverable **tutti da fare** (HLD/SF/Test List). Fase **Pianificazione (da avviare)**. Aggiunta alla tabella Change Request del cruscotto e come workstream nel dettaglio. | ✅ | — |
| 2026-07-02 | **Recepite modifiche file utente (_10).** Generazione LDV (S5): fine collaudo **08/07/2026** (era 15/07) — aggiornata milestone e colonna collaudo. **Dettaglio 138972:** riga **Add ON** separata da **InvioEasy** (due workstream distinti): Add ON = Allarmi n. minimo file · Cron verifica stati (deliverable N/A); InvioEasy = configurazione mancante (HLD fatto). Nota S7 → rimando a cruscotto (segnalazioni sulla stessa slide). | ✅ | — |
| 2026-07-02 | **138972 cruscotto — Change Request come tabellina** con deliverable in linea per voce: riga **Add ON** (Allarmi n. minimo file · Cron verifica stati) = HLD/SF/Test List **N/A**; riga **InvioEasy — configurazione mancante** = **HLD prodotto**, SF/Test List da fare. **Segnalazioni pending** riportate sulla **stessa slide** (compatte) oltre che nelle note di S7. Cruscotto 138972 di nuovo su **slide unica** (deck a 10 slide). | ✅ | — |
| 2026-07-02 | **138972 arricchita.** Aggiunto workstream **S5 · Generazione LDV (invio file da new)** (fine collaudo 15/07/2026) → rinumerati S6 File Impianti, S7 Monitoraggio SCR. **Change Request**: S7/S8 allarmi+cron collassati con **InvioEasy (config. mancante, HLD fatto)** in un'unica voce **Add ON** (deliverable CR: HLD ✓, Spec. Funzionale/Test List da fare). **Segnalazioni pending** (monitoraggio SCR): errore gen. allarme smistatore (Mereu, bug fix da rilasciare) · allarme validatore (GA, in verifica sviluppo) · allarme lag (GA, in sviluppo, infra generica Poste). Cruscotto 138972 diviso in **(1/2)** milestone+prossime azioni+change request e **(2/2)** segnalazioni pending. | ✅ | Deck a 11 slide |
| 2026-07-02 | **Terminologia:** "OPEN POINT" → **"PROSSIME AZIONI"** ovunque, sigle **NA1/NA2/NA3…** (le NA sono le cose da fare per avanzare); aggiornati i riferimenti incrociati nel dettaglio (es. S3→NA1, S5→NA2, S9→NA3). **Dettaglio workstream:** aggiunta colonna **Note** dopo Produzione (info libere). | ✅ | — |
| 2026-07-02 | **Recepite modifiche da file utente (_4) + correzioni.** Etichetta "Release (teorica)" → **"Go live"** in tutti i dettagli. **InvioEasy** aggiunto anche come **workstream** nel dettaglio 138972 (oltre che OP3). Exec Summary: highlight 138972 reso a **2 punti puntati**. 144213: workstream "Console di monitoraggio (nuove richieste)", owner **Irina Fine**. 144216: **Doc. Progettuale = Non applicabile**; workstream "Specifica funzionale con Mock-up da far approvare"; milestone 20/07 = "deadline arrivo pianificazione ttREPO, poi mock-up per avanzare". | ✅ | — |
| 2026-07-02 | **Correzioni:** nel deck "138972 · Fase 1" → **138972** (rimosso "Fase 1"). **Deliverable rettificati:** 138972 e 144213 = tutto prodotto (HLD·SF·DP·Test List·Scheda sicurezza); **138975 e 144216 = solo HLD prodotto**, il resto da fare. | ✅ | — |
| 2026-07-02 | **Recepite modifiche dal file utente (SAL_PCL127_2) come standard.** Terminologia: "Impedimenti & Decisioni attese" → **OPEN POINT**, voci numerate **OP1/OP2…** con riferimento incrociato nel dettaglio (es. S3 Produzione → OP1). Copertina **RTI**. Deliverable generici estesi a **5**: HLD · SF · DP · **Test List** (prodotta per tutte) · **Scheda di sicurezza** (fatta su 138975/144213, da fare su 138972/144216). 138975 al **10%**. Nuovi OP: **InvioEasy** (138972, owner Della Puppa, attesa pianificazione) e **Collection BE** (138975, team ttREPO, impatta myPDB/mySDA). Owner corretti 138975: **myPDB → team PDB**, mySDA → Della Puppa. Timeline con griglia date più fitta. | ✅ | Deck rigenerato su queste basi |
| 2026-07-02 | Setup progetto Claude PCL-127. Caricati 4 file XLS requisiti utente. Censimento iniziative completato. | ✅ | Prima configurazione |
| 2026-07-02 | Censite 2 nuove iniziative del filone: **138972** e **1275**. Aggiornato stato **144213** e **144208** a *In corso*. Aperte 10 azioni per attività da concludere. | ✅ | ID e PRJ delle nuove iniziative da confermare |
| 2026-07-02 | **Rilascio in produzione CHG0183133** — Corriere Espresso (mondo NEW cloud + OLD on prem). Attivata migrazione 100% dichiarato sul new. Chiuse issue collaudo inviofile 285/283. Risolti eventi non conformi verso palmari. Integrata propagazione codici ISO nazione. Refactor partizionamento cliente `ce-dichiarato-ldv` → `ce-dichiarato-orchestratore`. | 🟢 In produzione | Milestone maggiore 138972; impatto positivo anche su 144208 |
| 2026-07-02 | Avviato tracking dedicato avanzamenti **138972** (iniziativa in conclusione) con log rilasci e stato per stream S1-S7. | ✅ | Cadenza aggiornamenti: continua |
| 2026-07-02 | Definito **modello di ciclo di vita a 6 fasi** (F1 Analisi prelim./HLD → F2 Analisi → F3 Sviluppo → F4 Collaudo → F5 Certificazione → F6 Produzione) con referente per fase. Popolata matrice fasi: F1/HLD ✅ per tutte; F2/Analisi ✅ per 138972 e 144213. Agganciati gli stream S1-S7 come macro-sviluppi di F3 della 138972. | ✅ | Referenti, date F2 e RITM da raccogliere |
| 2026-07-02 | **138972 divisa in Fase 1 e Fase 2** (tranche di delivery). Attività condivise (stream S1-S7, CHG0183133) → Fase 1 (ref. Diego Mereu). Fase 2 impostata come contenitore (ref. Paolo Fenaroli), attività da valorizzare. Confermato nome iniziativa da SAL PreAdv. | ✅ | — |
| 2026-07-02 | Acquisiti **referenti**: 138972 Fase 1 (Vergeat/Gentile/Mereu), Fase 2 (Vergeat/Gentile/Fenaroli), 144213 (Vergeat/Gentile/Colucci), 138975 (Vergeat/Tagliente/Della Puppa). Aggiornato nome 138975. | ✅ | Referenti mancanti: 144208, 144216, 1275 |
| 2026-07-02 | Dettagliata **138972 Fase 1** per SAL: riordino stream (Migrazione 100% new in cima, in prod da CHG0183133), S2+S3 contestuali con rilascio **proposto 06/07**, S5 ANA_LDV (verifica BS 14/07, attivazione 20/07), S6 file Impianti in attesa collaudo (call da schedulare). Gestione file PDB spostato in Fase 2. | ✅ | Base per SAL del 03/07 |
| 2026-07-02 | Rettifiche 138972 Fase 1: etichette ambiente → **cloud/on-prem**; `sew_spedizioni_poste` = **solo cloud**; **unificati** "Migrazione 100% dichiarato sul new" e "Completamento pubblicazione new da Ermes" nel nuovo **S1** (migrazione tra parentesi). Rinumerati stream S1-S5. Aggiornate azioni A-02/A-03/A-04/A-05. | ✅ | PPT non rigenerato — modifiche storicizzate nel log |
| 2026-07-02 | Aggiunti referenti **call collaudo file Impianti (S5)**: Allegrini (Poste) / Irina Fine (fornitore). Creata **matrice "Deliverable per fase"** (F1 HLD → F6 CHG) per la sezione di sintesi del SAL. | ✅ | Deliverable per fase ora tracciati; PPT da aggiornare al prossimo rebuild |
| 2026-07-02 | Rimodellata **138972 Fase 1** con la granularità richiesta: ogni filone (S1-S5) tracciato sulle sotto-fasi **Sviluppo → Collaudo → Produzione** (progressive, indipendenti) con deliverable RITM/CHG e date. Due viste: avanzamento generico (F1-F6) + dettaglio filoni. Deck: **rimossa temporaneamente "Rilasci della settimana"** (da riaggiungere). | ✅ | Date/stati per sotto-fase da validare con PCLS (A-15) |
| 2026-07-02 | **Correzione perimetro:** rimossa iniziativa **1275** (duplicato di 138975 — errore); attività portali (myPDB/mySDA/OT) ricondotte a 138975. **138972 Fase 2 parcheggiata** (non seguita al momento). Perimetro attivo ora: 5 righe. | ✅ | Deck rigenerato senza 1275 e Fase 2 |
| 2026-07-02 | **Correzione:** la "Fase 2 del preadvising" è l'iniziativa **144208** (non una tranche di 138972). 144208 rinominata "Gestione unificata preadvising clienti — Fase 2", interventi Fase 2 spostati dentro, **parcheggiata** (fuori lista). ⚠️ Perimetro precedente di 144208 (palmari PTL, DREQ0062697...) conservato con flag **da riconciliare** (A-18). Perimetro attivo: 4 iniziative. | ✅ | Conferma su conflitto palmari PTL richiesta a Diego |
| 2026-07-02 | Aggiornamento **138975**: attività **Riciclo vista** — sviluppi conclusi, ultime modifiche/fine collaudi richieste, **pending schedulazione test congiunto**. Stato iniziativa → In corso. | ✅ | Si traccia solo questa attività (non le precedenti) |
| 2026-07-02 | Deck ristrutturato: **reintegrato Executive Summary** come slide 2 (rimossa la slide "avanzamento generico" phase-gate). Aggiunta slide 4 **Deliverable per filone** (stessa granularità del dettaglio, focus sui deliverable). | ✅ | Struttura: Cover · Exec Summary · Dettaglio filoni · Deliverable per filone |
| 2026-07-02 | **Aggiornamento multi-iniziativa.** 138972 F1: aggiunti filoni **S6** (monitoraggio Service Control Room, in corso), **S7** (add-on allarmi n. minimo file) e **S8** (cron verifica stati) in pianificazione; owner per filone (Mereu; S5 Irina Fine); su S3 aperta questione **file DHL da blob storage** (migrazione?). Colonne date+OP fuse in **Dettaglio/Descrizione**. 138975: release **X10**, punto di attenzione, filoni Consumer collection (Mereu, 13-17/07), myPDB (team ttREPO, critico), mySDA (Della Puppa), File esiti (Della Puppa). 144216: release **X10**, attività Mock-up (Pellegrino) e Sviluppo integrazione (Pellegrino, **fermo** per OP 138975, deadline ttREPO 20/07). Rimossa colonna Trend dall'Exec Summary e RITM dai deliverable. | ✅ | — |
| 2026-07-02 | **Uniformazione Focus per iniziativa** (stesso schema: Referenti+Release · Deliverable HLD/SF/DP · Punto di attenzione · tabella attività con Owner/Stato/Dettaglio). Aggiunta slide **Focus 144213** (mancava): unica attività **console di monitoraggio** sviluppata, in attesa di collaudo → call con PM Michele Gentile. **Correzione: HLD prodotto per TUTTE** le iniziative (144216: HLD ✅, SF/DP da emettere). | ✅ | Deck a 7 slide |

---

## Azioni Aperte

| ID | Iniziativa | Azione | Owner | Scadenza | Stato |
|----|-----------|--------|-------|----------|-------|
| A-01 | 138972 F1 | **S2** (`sew_spedizioni_poste`, switch PDB→PDW) **completato con successo (08/07)**. Resta **S3** (dismissione `PRE_POSTE_NORMALIZZATO`): differenze raccolte, da condividere settimana prossima → vedi A-20 | Diego / PCLS | 2026-07-08 | 🟢 S2 chiusa · S3 in corso |
| A-02 | 138972 F1 | **S4 · ANA_LDV (fix BS palmari)**: **rilascio unico effettuato 10/09** → in produzione | PCLS / Mereu | 2026-09-10 | ✅ Chiusa |
| A-03 | 138972 F1 | **S6 · File Impianti**: **rilascio effettuato 10/09** → in produzione; produzione file anche dal new in BS verso Impianti | Allegrini / Irina Fine | 2026-09-10 | ✅ Chiusa |
| A-04 | 138972 F1 | **S1 · Ermes / Migrazione 100% new**: completamento pubblicazione su **on-prem** (100% su new già live via CHG0183133) | PCLS | TBD | 🟡 In corso |
| A-05 | 138972 F1 | *(confluita in A-04 — S1 unifica "Completamento pubblicazione new da Ermes" e "Migrazione 100% dichiarato sul new")* | — | — | ✅ Chiusa |
| A-06 | 144208 | **Gestione file PDB** — interventi Fase 2, confluiti in 144208 (parcheggiata) | Paolo Fenaroli | — | ⏸ Parcheggiata |
| A-28 | 144208 | **NA1 · Credenziali SAP EM** — ✅ **CHIUSA**: credenziali ricevute da Poste; collaudo Integrazione SAP EM sbloccato | Poste | 2026-07-27 | ✅ Chiusa |
| A-29 | 144208 | **NA1 · Decisione Poste su attivazione di un cliente** (avvio switch; era lista clienti ordine di switch) — codice in produzione dal 24/10, nessuno switch avviato — **bloccante** | Poste | TBD | 🟡 Aperta |
| A-47 | 144208 | **NA2 · Retrocompatibilità verso nodo** — sviluppo al 100%, UAT completato 19/10 | Fenaroli | 2026-10-19 | ✅ Chiusa |
| A-48 | 144208 | **NA4 · Caricamento e validazione DDT** — da lavorare sotto altra iniziativa (ID da definire) | ACN | TBD | 🟡 Aperta |
| A-49 | 144208 | **NA5 · Propagazione errori multipli** sui file feedback clienti, configurabile per cliente | ACN | TBD | 🟡 Aperta |
| A-50 | 144208 | **NA6 · Verifica scarto sticker già usato** — verifica eseguita, comportamento del preadvising migliorativo rispetto alla mediation | ACN | 2026-10-27 | ✅ Chiusa |
| A-51 | 144208 | **NA7 · Riportare il campo relativo a un errore verificato su sistema esterno** | ACN | TBD | 🟡 Aperta |
| A-30 | 144208 | **NA3 · Deploy ambiente collaudo** — ✅ **RISOLTO**: ritardo 2 settimane assorbito da shift T&A, canary 15/09 confermato, nessun impatto residuo | Fenaroli / Poste | 2026-07-31 | ✅ Chiusa |
| A-07 | 144213 | **Console di monitoraggio**: **rilascio effettuato 10/09** (unico con 138972 S4+S6) — 100% sul new, iniziativa **chiusa** | Colucci / Gentile | 2026-09-10 | ✅ Chiusa |
| A-08 | 138975 | **myPDB** (owner team PDB): sviluppi dipendenti dalla **Collection BE** (team ttREPO) | team PDB | TBD | 🟡 Sviluppo |
| A-09 | 138975 | **mySDA** (owner Della Puppa): recuperare info specifiche; pianificazione da condividere | Della Puppa | TBD | 🟡 In corso |
| A-10 | 138975 | **Consumer per popolamento collection** (owner Mereu): su PreadNew per popolare topic ttREPO — **completato al netto dei ricicli** (restano punti aperti) | Mereu | — | 🟢 Completato (con ricicli) |
| A-11 | 138972 | Recupero XLS requisiti utente e PRJ ufficiali per censimento completo | Diego / ADI | TBD | 🟡 Aperta |
| A-12 | 138972 | Post-CHG0183133 — verifica in produzione: propagazione ISO nazione, chiusura issue 285/283, eventi palmari, partizionamento orchestratore, % effettivo dichiarato migrato sul new | PCLS + Diego | 2026-07-09 | 🟡 Aperta |
| A-13 | 144216 | Raccogliere **referenti** (PM Poste, PM Tecnico, Referente fornitore) — acquisiti per 138972 F1, 144208, 144213, 138975 | Diego | TBD | 🟡 Aperta (parziale) |
| A-14 | 138975 / 144216 | Valorizzare **Analisi**: data pianificata oppure "da pianificare + vincolo" per ciascuna | Diego / PCLS | TBD | 🟡 Aperta |
| A-15 | 138972 / 144213 | Recuperare **per singolo filone** le date di Sviluppo / Collaudo / Produzione e i **RITM/CHG**; confermare gli stati sviluppo/collaudo marcati "da confermare" | PCLS | TBD | 🟡 Aperta |
| A-16 | 138972 | Definire milestone di **collaudo progressivo** con date | PCLS | TBD | 🟡 Aperta |
| A-17 | 144208 | Censire attività preadvising Fase 2 — **parcheggiata**, da riprendere quando rientra nel perimetro | Paolo Fenaroli | — | ⏸ Parcheggiata |
| A-18 | 144208 / palmari PTL | **RISOLTA:** 144208 = preadvising Fase 2 (acquisizione file PDB). Il perimetro **palmari PTL** (DREQ0062697...) NON appartiene a 144208 → da ricollocare su altra iniziativa/ID | Diego | 2026-07-07 | ✅ Chiusa (palmari da ricollocare) |
| A-19 | 138975 | **File esiti** (owner Della Puppa): **soluzione condivisa con Fabrizio (Allegrini)** → **call con Allegrini per consolidare** al suo rientro dalle ferie | Della Puppa / Allegrini | al rientro Allegrini | 🔵 Analisi (da consolidare) |
| A-20 | 138972 F1 (S3) | Dismissione `PRE_POSTE_NORMALIZZATO`: **differenze raccolte**, da **condividere la settimana prossima** → **call da schedulare** (file DHL da blob storage). Corrisponde a NA1 del cruscotto | Diego / PCLS | sett. prossima | 🟡 Aperta (call da schedulare) |
| A-21 | 144216 | Sviluppi **fermi** per dipendenza da 138975 (rel. X10): intersecare la fine degli sviluppi con la **deadline team ttREPO (20/07)** prima di procedere con i mock-up nei collaudi | Pellegrino / Diego | 2026-07-20 | ⏸ Bloccata |
| A-22 | 138972 F1 (S7) | Monitoraggio Service Control Room: **presa in carico completa degli allarmi** (SCR + GA) → **chiuso lunedì 20/07**. Segnalazioni allarme **smistatore** e **validatore**: **entrambe chiuse**. Add-on allarmi n. minimo file + cron verifica stati = **Sviluppo in corso** | Mereu | 2026-07-20 | ✅ Chiusa |
| A-23 | 138972 F1 | **InvioEasy** — test conclusi; **NA6 · predisposizione release note** per il rilascio in produzione | Della Puppa | TBD | 🟡 Aperta (release note) |
| A-24 | 138975 | **Collection BE** (team ttREPO / Innamorati): **call ttREPO fatta** — smarcati punti su struttura collection, nomi, pianificazioni; **impatta myPDB e mySDA** — **nuova call 30/07** sui punti aperti restanti | team ttREPO | 2026-07-30 | 🟡 In pianificazione (call 30/07) |
| A-25 | 138972 F1 | **Palmari**: differenze residue **condivise** (chiusa la NA "check palmari"). Nuove Prossime Azioni del cruscotto: **NA1 invio rilascio File Impianti**, **NA2 campo qualità normalizzazione** | Mereu / Vergeat | — | ✅ Chiusa (sostituita da NA1/NA2 nuove) |
| A-26 | 138972 F1 | **NA1 · Invio rilascio File Impianti + campo qualità normalizzazione**: **rilascio effettuato 10/09**, go live confermato | Mereu / Irina Fine | 2026-09-10 | ✅ Chiusa |
| A-27 | 138972 F1 | **NA2 · Call dismissione PRE_POSTE + call approfondimento differenze residue palmari**. Palmari: discrepanze dal old **verificate con il PM**, **in risoluzione**, risoluzioni **tracciate su thread dedicato** | Mereu / Gentile | TBD | 🟡 Aperta (palmari in risoluzione su thread) |
| A-31 | 146055 | **NA1 · Autorizzazione formale** all'avvio — ✅ **CHIUSA**: autorizzazione ricevuta, sviluppo completato, collaudo utente 31/08 effettuato | Poste | 2026-08-31 | ✅ Chiusa |
| A-32 | 146055 | **NA2 / DIP1 · Fornitura lista CAP generici** — **superata**: rilascio in produzione effettuato 10/09 | PCL | 2026-09-10 | ✅ Chiusa (superata) |
| A-33 | 146055 | Recuperare **PRJ** ufficiale e confermare responsabile ADI per 146055 | Diego / ADI | TBD | 🟡 Aperta |
| A-34 | 146055 | **NA3 · Rilascio in produzione** — **effettuato 10/09** → iniziativa **chiusa al 100%** | Mereu / Poste | 2026-09-10 | ✅ Chiusa |
| A-35 | 138972 | **Palmari: rilascio unico** — **effettuato 10/09** (S4 + S6 + console 144213) | Mereu | 2026-09-10 | ✅ Chiusa |
| A-36 | 138972 (S5) | **InvioFile**: test conclusi — in preparazione documentazione e Test List per chiusura formale | Mereu / Allegrini | TBD | 🟡 Aperta (doc in preparazione) |
| A-37 | 138972 (S3) | **Dismissione `ce-dichiarato`**: topic **non più alimentato** (spento al 22/09) → **dismissione componenti da schedulare** | Mereu / PCLS | TBD | 🟡 Aperta (componenti da dismettere) |
| A-38 | 138972 (S8) | **Rilascio Update dato normalizzato** (WS · mySDA · old) — ✅ **rilasciato in produzione** (settimana 22/09) | Mereu | 2026-09-22 | ✅ Chiusa |
| A-39 | 138975 | **Collection BE ttREPO**: ICD file ricevuto 27/10; **ICD collection record ricevuto (SAL 11/11)** → **sviluppo in corso (18/11)**; collection disponibili in sviluppo per i test integrati 144216 (25/11). Abilita myPDB, mySDA e 144216 | team ttREPO (Innamorati) / Tagliente | TBD | 🔴 Aperta (critica) |
| A-40 | 138975 | **File esiti**: stato verificato → sviluppo concluso, collaudo da avviare (vedi A-44) | Della Puppa / Mereu | 2026-09-23 | ✅ Chiusa (superata da A-44) |
| A-41 | 144216 | **Mock-up** condiviso 03/09 → ✅ **approvato** | Pellegrino / Tagliente | 2026-10-28 | ✅ Chiusa |
| A-43 | 138975 / 144216 | **Rischedulazione go live a gennaio 2027** — uscita dalla release X10 per blocco Collection BE ttREPO; da formalizzare con Poste | Mereu / Tagliente | TBD | 🟡 Aperta |
| A-44 | 138975 | **File esiti**: ✅ **in produzione dal 25/10** | Della Puppa / Allegrini | 2026-10-25 | ✅ Chiusa |
| A-45 | 138972 (Add ON) | **Allarmi n. minimo file · Cron verifica stati**: ✅ **rilasciato in produzione 24/10** con la Fase 2 (144208) | Mereu | 2026-10-24 | ✅ Chiusa |
| A-52 | 138972 (CR IPER) | **NA4 · Attivazione CR IPER**: software rilasciato, attivazione da schedulare (S9 chiusa a parte il 04/11) | Mereu | TBD | 🟡 Aperta |
| A-53 | 138972 (S6) | **NA3 · File Impianti**: **rilascio ricicli con CHG0194675 da eseguire** | Mereu / Irina Fine | TBD | 🟡 Aperta |
| A-54 | 138972 (S9) | **Ottimizz. duplicato Mongo**: software in produzione 24/10 con 144208 — ✅ **attivato e chiuso** | Mereu | 2026-11-04 | ✅ Chiusa |
| A-55 | 138972 (Stradario) | **NA5 · Riattivazione SENGI**: stradario rilasciato 27/10 → ✅ **SENGI riattivato** | Mereu | 2026-11-18 | ✅ Chiusa |
| A-42 | 138972 (S4) | **CHG0190464 eseguita (21/09)**; **switch palmari ANA_LDV eseguito 24/10** (PDB, PDW, OLP, TUP), bancari attivati 26/10 — resta switch totale (A-46) | Mereu / GA | 2026-10-26 | ✅ Chiusa (residuo in A-46) |
| A-46 | 138972 (S4) | **NA1 · Switch totale sew_spedizioni_out_tot e palmari** — chiusura definitiva S4 | Mereu / GA | TBD | 🟡 Aperta |

---

## Decisioni

| Data | Decisione | Razionale |
|------|-----------|-----------|
| 2026-07-02 | Progetto Claude usato come PM assistant per ADI PCL-127 | Supporto raccolta requisiti, storico attività, produzione SAL |
| 2026-07-02 | Perimetro filone esteso a 6 iniziative (aggiunte 138972 e 1275) | Attività da concludere comunicate riferiscono a iniziative del medesimo filone PCL-127 |
| 2026-07-02 | Tracking dedicato per 138972 (log rilasci + stream) e classificazione ambiente per ogni rilascio (NEW cloud / OLD on prem) | Iniziativa in conclusione con rilasci paralleli sui due mondi; necessaria visibilità puntuale per SAL |
| 2026-07-02 | Adottato modello di **ciclo di vita a 6 fasi** con referente per fase, date pianificate/effettive, macro-sviluppi in F3 e milestone progressive in F4 | Iniziative complesse con avanzamento non lineare; serve un tracciamento uniforme e a gate per SAL e governance |
| 2026-07-02 | **138972 gestita come 2 tranche di delivery** (Fase 1 / Fase 2), ciascuna con referente fornitore e ciclo di vita F1-F6 proprio | Struttura già usata nei SAL storici (FASE 1 in corso / FASE 2 R7-R10); separa perimetro maturo da perimetro da valorizzare |
| 2026-07-02 | **Avanzamento generico (rollup F1-F6) confermato** per la 138972 nella versione attuale. Il **dettaglio per filone** (sotto-fasi Sviluppo/Collaudo/Produzione con date e deliverable) sarà **approfondito nel prossimo giro** | La vista di sintesi è sufficiente ora; il dettaglio richiede i dati per sotto-fase da PCLS (A-15) |

---

## Note SAL

*Sezione da compilare prima di ogni SAL settimanale. Riportare: attività della settimana, stati aggiornati, impedimenti, prossime milestone.*

**Prossimo SAL — punti da coprire:**
- 🟢 **Milestone 138972 F1**: Rilascio **CHG0183133** in produzione (NEW + OLD) — highlight della settimana. Contenuti chiave: 100% dichiarato sul new (S1), ISO nazione, chiusura issue collaudo inviofile 285/283, eventi palmari, refactor partizionamento orchestratore.
- 🟡 **Proposta rilascio 06/07**: S2 (`sew_spedizioni_poste`) + S3 (dismissione `PRE_POSTE_NORMALIZZATO`) contestuali. **Razionale:** il 02/07 è previsto un rilascio importante (CHG0183133), si preferisce non aggiungere carne al fuoco; si lascia il week-end per monitorare e si attiva la funzionalità il lunedì, per avere l'intera settimana di monitoraggio.
- **S5 · ANA_LDV**: verifica BS in chiusura 14/07, attivazione 20/07.
- **S6 · File Impianti**: schedulare call di collaudo con il PM (impedimento a sbloccare).
- **Impostazione:** SAL identificati **per data** (non numerati). Cover: data SAL + settimana di riferimento.

---

# Specifica del deck e ripartenza

La specifica tecnica del deck SAL è in [`governance/docs/specifica-deck-sal.md`](../docs/specifica-deck-sal.md); la ripartenza rapida (handoff) è in [`governance/docs/handoff.md`](../docs/handoff.md). Regole, comandi e flusso della sessione SAL: [`governance/README.md`](../README.md).

---
## Nota merge baseline (15/07) — allineato + branch 144208 + update 138972

Riconciliati i due rami confrontando il file reale `SAL_PCL127_20260706_allineato.pptx` con il `build_sal.js` corrente. **Target di merge:**

**Da `allineato` (più recente su questi punti):**
- **138972**: avanzamento **80%**; highlight con date; **Go live ANA_LDV 22/07** nel cruscotto milestone ↔ **20/07** in dettaglio S4 e Macro Timeline (**incoerenza da sciogliere**); S1 produzione split **03/07 cloud / 06/07 on-prem**; S4 nota "Da schedulare call di approfondimento". Segnalazioni con **Criticità**: smistatore = Bassa, validatore = Media, lag = Media.
- **138975**: **nessuna** DIPENDENZE separata; Collection BE = **NA1**, owner **team ttREPO (Innamorati)**; referenti dettaglio **Vergeat · Tagliente · Mereu / Della Puppa**.
- **144213**: collaudo console dettaglio = **In corso** (vs "da schedulare"); resta NA1 call Gentile 09/07 (incoerenza exec "call schedulata" vs dettaglio "in corso" — nota).
- **144216**: DIP1 owner **Tagliente / ttREPO**; referenti dettaglio **Vergeat · Michele Gentile · Mereu**.
- **Macro Timeline**: go live **condizionale** — 138972 solo **pill "GO LIVE 20/07"** (niente diamante/linea) + 3 pallini produzione; **144213 marker rimosso** (solo pallino verde).

**Dal branch corrente (più recente su 144208):**
- **144208**: **50%**, workstream in **Collaudo** (15/07→07/08), **Sviluppo Axway** (Poste), Workaround rimosso, **Test List prodotta**, DIP1 owner **Mollo (Fenaroli/BEP)** criticità Alta "reverse engineering codice mediation", NA1 credenziali SAP EM / NA2 lista clienti switch, Go live ottobre (canary da agosto).

**Dagli update 138972 del 15/07 (questa sessione), sopra al target:**
- S2 **completato**; S3 differenze raccolte → call da schedulare (NA1); S5 Gen. LDV fine collaudo 08/07 **da ripianificare**; S6 File Impianti **collaudo smarcato** → **rilascio prod 27/07**; S7 monitoraggio **parziale**, completamento **28/07** (presa in carico SVC e GA); segnalazioni: lag **risolto 10/07** (rimosso), smistatore + validatore **in fix 18/07**; highlight Exec = 3 punti (switch PDB→PDW · presa in carico monitoraggi SVC e GA · InvioFile in ripianificazione); NA2 = **richiedere check a palmari su ultime pubblicazioni** (sostituisce File Impianti).

**Incoerenze aperte da sciogliere (al 21/07):** (1) **Go live 138972**: **22/07** nel cruscotto milestone (slide 4) vs **20/07** nel dettaglio S4 e nella Macro Timeline → da riconciliare; (2) **"GA"** — sciogliere l'iniziale (segnalatore allarme validatore; ora anche co-owner monitoraggi con SVC); (3) **owner CR** "Recupero da PACCHI.ILP.INBOUND.ANAGLDV" (ora "In corso" ma owner ancora "—"); (4) **144216 owner NA**: nel PPTX le NA1/NA2 (SF + Mock-up) sono su **Pellegrino**, mentre il DIP1 owner è **Tagliente** ("subentra a Pellegrino") → confermare se anche le NA passano a Tagliente.

*(Risolta rispetto al 15/07: 144213 collaudo console — ora **concluso**, in attesa di rilascio in produzione.)*
