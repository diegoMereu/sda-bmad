# Ripartenza rapida (handoff)

> Spostata qui dal `project_log.md` il 04/12/2026 e riscritta per il repo `sda-iniziative`. Si legge **per prima** quando si riprende il SAL in una sessione nuova (John la carica tramite `governance/README.md`).

## Dove vive il lavoro (sostituisce il "salvataggio in Knowledge")
- Tutto è sotto git nel repo `sda-iniziative`, cartella `governance/`. Non c'è più nulla da ricaricare a mano: le modifiche si salvano con **un commit per sessione SAL**, messaggio `SAL gg/mm: <sintesi>`, poi push su `main`.
- I `.pptx`, i PDF e le immagini di QA si generano in `governance/output/` e **non si versionano** (`.gitignore`). Il deck si consegna da lì.
- Il deck di riferimento dell'ultimo SAL si può tenere in `governance/output/` (es. `RIF_SAL_PCL127_20261125.pptx`) per i confronti testuali.

## File della governance
- `governance/sal/project_log.md` — **fonte di verità** dello stato di progetto (stato, schede, azioni, decisioni, storico).
- `governance/sal/build_sal.js` — **generatore esatto del deck** (Node + pptxgenjs). La [specifica del deck](specifica-deck-sal.md) è la rete di sicurezza per ricrearlo.
- `governance/workflows/*.md` — un file per comando di John (sostituiscono `SKILL_gestione_iniziative.md` e `SKILL_aggiornamento_settimanale.md`, conservate in `docs/skill-originale-*.md` come riferimento storico).
- `governance/scadenze/` — traccia Scadenze, **indipendente** dal SAL (R1).

## Modalità di lavoro dell'utente
- Itera molto: spesso porta un `.pptx` modificato (`SAL_PCL127_N.pptx`) come **nuova baseline** → estrarlo (extract-text), storicizzare nel log, replicare nel `build_sal.js`.
- Rigenerare il deck **solo su richiesta esplicita**; mostrare sempre QA visiva (slide-NN.jpg, oggi non disponibile senza LibreOffice) e controllare l'overflow del footer (y=7.02).
- Lingua italiano, tono diretto.

## Attenzioni ricorrenti (errori da non ripetere)
- **138972**: nel deck si chiama solo "138972", **senza "· Fase 1"**.
- Mantenere terminologia **PROSSIME AZIONI / NA** e **Go live** (mai "Open Point/OP" né "Release").
- `pptxgenjs` non ha TRIANGLE/DIAMOND → OVAL e RECTANGLE `rotate:45`.
- Inserendo/togliendo iniziative, **rinumerare** le pagine passate a `cruscotto()`/`focusDetail()`.

## Dati ancora aperti / da confermare (chiedere all'utente)
- **Owner** della CR "Recupero da PACCHI.ILP.INBOUND.ANAGLDV — preavviso da sistema IPER" (ora "—").
- **"GA"** come segnalatore (138972 segnalazioni) — sciogliere l'iniziale.
- **138972 · S3**: differenze raccolte, da condividere settimana prossima → **data call** da fissare.
- **138972 · segnalazioni residue** (smistatore, validatore): **chiuse entrambe** (21/07).
- **138972 · S5 Generazione LDV**: proposta ripianificazione [FM] — collaudo Fase 1 INVIOFILE **03/08 → 04/09**; da confermare inserimento Katia sui test.
- **144208**: date di produzione workstream Axway (owner Poste); evasione NA1 (credenziali SAP EM) e NA2 (lista clienti ordine switch) da parte di Poste.
- **Palmari PTL** (ex perimetro 144208, DREQ0062697/0062777/0062789/0062803/0062788): **A-18 chiusa** ma il perimetro è **da ricollocare** su altra iniziativa/ID.
- **144216**: referenti PM Poste/PM Tecnico (solo referente fornitore Pellegrino noto).

## Ultimo stato noto
- Ultimo aggiornamento log: **25/11** (SAL 25/11, settimana 19/11→25/11).
- **138972 — 98% ambra (28/10):** S4 switch palmari ANA_LDV eseguito 24/10 (PDB, PDW, OLP, TUP), bancari attivati 26/10 — NA1 switch totale out_tot e palmari. S5 InvioFile doc per chiusura (NA2). S6 rilascio ricicli CHG0194675 da fare (NA3). S9 Mongo e CR IPER rilasciati, da attivare (NA4). Stradario rilasciato 27/10 → riattivazione SENGI (NA5). Add ON in produzione. S3 dismissione componenti da schedulare. CR InvioEasy: test conclusi, release note in preparazione (NA6, 18/11).
- **144208 — 100% verde · CODICE IN PRODUZIONE dal 24/10, switch non avviato (27/10):** nessun canary né big bang, in attesa di Poste (NA1); UAT completato 19/10; NA6 chiusa (preadvising migliorativo vs mediation); aperte NA1 (lista clienti switch, Poste), NA4, NA5, NA7 (ACN; DDT sotto altra iniziativa). Prossimo SAL: **28/10/2026**.
- **138975 — 40% rosso · RISCHEDULATA:** go live **gennaio 2027**. Ricevuti nuovi mock-up; ICD file (27/10) e **ICD collection record ricevuti** → Collection BE **in attesa pianificazione** (ttREPO). **File esiti: in produzione dal 25/10.**
- **144216 — 10% rosso · RISCHEDULATA:** go live **gennaio 2027**. **Mock-up approvato**; **sviluppi su ICD conclusi e rilasciati in sviluppo** (18/11) — **test di integrazione in corso in ambiente di sviluppo** (25/11).
- **144213 — 100% verde · CHIUSA:** rilascio 10/09. **146055 — 100% verde · CHIUSA:** rilascio 10/09. Entrambe fuori dal corpo del deck, riepilogate nella slide finale "Iniziative chiuse".
- **Ripartenza collaborazione:** Diego cura 138972/138975/144216; Fenaroli cura 144208. Un solo `governance/sal/project_log.md` sotto git: chi chiude la sessione fa commit e push (in caso di conflitto, `git pull --rebase` e si riconcilia a mano).
- **Scheda chiuse:** la data di chiusura **e** la data di rilascio in produzione → etichetta esplicita, niente ripetizione nell'Esito.
- **Terminologia ambienti:** cloud = mondo new · on prem = mondo old → usare **una sola** dicitura.
- ⚠️ **build_sal.js piu recente del .pptx**: la correzione terminologica sulla slide 12 e nello script ma **non nel deck generato** (rigenerazione non richiesta). Alla prossima rigenerazione rientra automaticamente.
- **Deck rigenerato 23/09 — 12 slide:** cover · Macro Timeline (asse giu 2026 → gen 2027) · Exec Summary · 138972 (4-5) · 144208 (6-7) · 138975 (8-9) · 144216 (10-11) · **Iniziative chiuse (12)**.

## Divergenze log ↔ script rilevate il 04/12 (da confermare con Diego, non applicate)
Lo script `build_sal.js` del 25/11 genera un deck **testualmente identico** al `SAL_PCL127_20261125.pptx` consegnato. Le divergenze sono tra lo script (più recente: contiene le correzioni di Diego del 18/11) e alcune sezioni descrittive del log non propagate (R6):
1. **138972 · highlight Exec** — scheda log (riga "aggiornato 04/11"): 2 punti S9 Mongo · SENGI in corso. Script: un punto "CR InvioEasy: test conclusi — documentazione di fine test in preparazione".
2. **138972 · SENGI** — scheda (highlight e tabella filoni) e "Ultimo stato noto": "riattivazione SENGI in corso (NA5)". Script e A-55: SENGI riattivato, NA5 chiusa.
3. **138972 · S6 / NA3** — log (A-53, scheda, filoni): "rilascio ricicli con CHG0194675 da eseguire". Script: "verifiche in corso (ricicli CHG0194675)" (assunto del 25/11 da confermare).
4. **138972 · NA6 InvioEasy** — log (A-23, scheda, nota CR): "release note in preparazione". Script: cruscotto "documentazione di fine collaudi integrati in corso", dettaglio "Doc. fine collaudi integrati in corso", Exec "documentazione di fine test in preparazione" (tre diciture diverse).
5. **138972 · S3** — tabella filoni log: "🟢 In corso". Script: fase "Produzione" (verde), nota "Dismissione componenti da schedulare".
6. **138972 · Ultimo stato noto** — cita ancora "S9 Mongo e CR IPER rilasciati, da attivare (NA4)"; S9 è chiusa dal 04/11 (A-54), NA4 è solo CR IPER.
7. **138975 · Collection BE** — "Punto di attenzione" (11/11) e "Ultimo stato noto": "in attesa di pianificazione"; tabella filoni: "Sviluppo in corso (18/11)" ma con dettaglio "sviluppo da pianificare". Script: "ICD ricevuti · sviluppo in corso".
8. **138975 · File esiti** — log: "in produzione dal 25/10". Script Exec: "File esiti: verifiche ed interventi in prod in corso" (dal 18/11, presente solo nello storico).
9. **144208 · Ultimo stato noto** — "NA1 (lista clienti switch)" e "Prossimo SAL 28/10"; scheda e script: NA1 "decisione Poste su attivazione di un cliente". DIP1 owner: log "Mollo (Fenaroli / BEP)", script "Fenaroli / BEP".
10. **144216 · NA2** — log: NA2 aperta "Emissione Specifica Funzionale e Test List" (Pellegrino). Script: nel cruscotto c'è solo NA1 (test di integrazione).
11. **144216 · nota attività** — log: "sviluppo integrazione ancora bloccato in attesa della Collection BE" (superata dal 18/11). Matrice sintetica: 144216 Sviluppo ⏸, Analisi 🔵, superate.
12. **Specifica deck** — nel log descriveva 13 slide con 144213 e 144216 in coda, ma lo script del 25/11 ne aveva **12** (144213 e 146055 nella slide finale "Iniziative chiuse"). La struttura è stata riallineata il 04/12, con l'aggiunta della **TODO 2027** (ora 14 slide, TODO su due pagine). Gli altri scarti sono nell'avviso in testa a [specifica-deck-sal.md](specifica-deck-sal.md).
Data, %, RAG e linea OGGI sono coerenti: 25/11 ovunque; 138972 98% ambra · 144208 100% verde · 138975 40% rosso · 144216 10% rosso.
