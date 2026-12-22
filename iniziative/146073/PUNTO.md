# 146073 — Compliance USA Entry Type 13 — nuovi campi e controlli sul preadvising

**Data**: 2026-12-22 · **Stato**: in_corso · **Semaforo**: 🟡
**Owner cliente**: da definire · **PRJ**: da assegnare

## In una riga
Fase 1 sviluppata su `develop` in tutti i servizi Accenture (ILP dell'adapter escluso): in collaudo
validatore (`26.11.17`), orchestratore (`26.11.25`) e smistatore (`26.11.19`); restano da portare in
collaudo ldv, bff, `ldv-pdb`, `ldv-pdb-sync`, consumer SDA e producer, consumer Poste.

## Fatto dall'ultimo punto
- 2026-11-26 — Account Key e Declaration ID passano sul **collo** (una per LDV), su `develop` in tutti i servizi (Diego).
- 2026-12-01 — `ce-dichiarato-ldv-pdb` (`2a2de06`) e `-ldv-pdb-sync` (`24cfa58`) su `develop`: invio di `accountKey` e `productId` a BEP; la verifica PDB la fa BEP (errori 100/101).
- 2026-12-03 — Colonne SEW create dal DBA con i nomi del cliente: `zonos_accountkey` e `zonos_productid` su `sew_spedizioni_work`, `cli_dati_stampa_tf` e `sew_spedizioni_poste_extender`; nessuna colonna per il Declaration ID. La DDL 0.3 è superata.
- 2026-12-03 — `sda-ldv-preadv-consumer`: creato `develop` a `e60494e`. Consumer (`6d5da95`) scrive su `sew_spedizioni_work` e `cli_dati_stampa_tf` (insert ora su `cli_dati_stampa_tf`, non `_2`); producer (`36ce71c`) legge le colonne dietro `compliance-usa.lettura-zonos.abilitata` (spenta); in corso `flag_trasmesso_sew` su `cli_dati_stampa_tf`.
- 2026-12-03 — `poste-ldv-preadv-consumer` `056f328` su `develop`: MERGE sull'extender (entrambi i DAO), non sullo scarto.
- 2026-12-03 — Adapter su `develop`: PDB da ANAG_LDV (`7c85f38`, `09bb240`), PDW dal nuovo tracciato InvioPreWeb (`6f026ee`: `PRODUCT_ID` diviso sul `|`, un articolo per ID), valori zonos mascherati nei log. ILP aperto.
- 2026-12-03 — Nuovo HLD fase 1 (interventi 01-17 per Accenture 10-17; nel nome 146023 è un refuso). SF 0.5 e DP 0.4 aggiornati; funzionali di consumer, producer, adapter e DDL riallineati, analisi 0.8.
- 2026-12-09 — `poste-ldv-preadv-consumer` `5127751` su `develop`: extender solo `ZONOS_ACCOUNTKEY`; `ZONOS_PRODUCTID` su ogni riga articolo di `SEW_SPEDIZIONI_POSTE_INTER` (non sullo scarto inter) e `PRTN_ARTICOLO`, col valore dell'articolo (`ColonneZonosTest` 15 OK). Funzionale 0.4, DDL 0.5, analisi 0.9, SF 0.6 e DP 0.5 aggiornati.
- 2026-12-22 — `ce-dichiarato-ldv` `2c1a9a3` su `develop`: errori `1320`…`1323` nel formato standard `Campo: descrizione, valore` (es. `Zonos Account Key: Lunghezza diversa da 52 caratteri, collo 1`); chiusa la doppia parentesi di `1321` (PA-17). Analisi 0.10, funzionali ldv 0.3, event store e monitoring 0.4, SF 0.7 aggiornati; in console il campo in errore è ora `Zonos Account Key` / `Zonos Product Id`.

## Prossimi passi
- Rilascio in collaudo di ldv, bff, `ldv-pdb`, `ldv-pdb-sync`, `sda-ldv-preadv-consumer` (dopo build in Eclipse), `poste-ldv-preadv-consumer` — Diego — da pianificare
- Riconciliare i due commit locali dell'adapter (`d6b92c9`, `db6230c`) con `origin/develop` (conflitto possibile su `PdwMapper`) — Diego — prima del push
- Decidere la regola del Product ID nelle SEW SDA (primo valore o tutti separati da `|`) — Diego — prossimo passo
- Far creare o confermare al DBA `zonos_productid` su `sew_spedizioni_poste_inter` e `prtn_articolo` — Diego / DBA — prima del rilascio del consumer Poste
- Decidere se il Product ID dei preavvisi PDW va storicizzato nelle tabelle Poste (oggi `QueriesManagerDao2` non scrive inter né `PRTN_ARTICOLO`) — Diego / Poste — da pianificare
- Test integrati in svil con messaggi a mano su `preadvising.pre-enrichment` — test manager — dopo i rilasci
- Accendere `COMPLIANCE_USA_ABILITATA` nel ldv — Diego — dopo il chiarimento sui codici prodotto

## Blocchi e rischi
- 🟡 Product ID nelle SEW SDA: una riga per LDV, oggi si scrive solo il primo Product ID del collo; gli altri si perdono finché la regola non è decisa. Lato Poste ogni articolo ha il suo valore (dal 09-12).
- 🟡 Colonna `zonos_productid` su `sew_spedizioni_poste_inter` e `prtn_articolo` non ancora confermata dal DBA: senza, l'INSERT di un articolo con Product ID va in errore.
- 🟡 PDW: il Product ID non arriva nelle tabelle Poste (il DAO PDW non scrive le righe articolo).
- 🟡 PDW: obbligatorietà e ordine dei campi non definiti; con più articoli il valore dichiarato resta sul primo (da confermare con Diego).
- 🟡 Codici prodotto della regola (numerici o di tre lettere) da chiarire prima di accendere la verifica nel ldv.
- 🟡 Tipi delle colonne create dal DBA non noti: se più corte di 52 / 255 caratteri, troncamento o errore.
- 🟡 `sda-ldv-preadv-consumer` mai compilato con le librerie reali (jar di `L:`).
- 🟡 Due commit non pushati di Diego sull'adapter con possibile conflitto su `PdwMapper`.
- 🟡 La verifica gira solo nel processo normale del ldv (IF, IS, IE); PDB la fa BEP; portali, web service e ILP senza verifica. Un solo errore per messaggio.

## Serve dal cliente
- ILP: nomi e livello di Account Key e Product ID nel messaggio sorgente.
- PDW: obbligatorietà dei tre campi e ordine degli articoli in `PRODUCT_ID`.
- Tipi e lunghezze delle colonne create dal DBA; creazione o conferma di `zonos_productid` su `sew_spedizioni_poste_inter` e `prtn_articolo`.
- Conferma dei codici prodotto (elenco CRONO INTERNAZIONALE, formato numerico o di tre lettere).
- Chi adegua i portali per scrivere l'Account Key nelle SEW.
- Riconoscimento di `ce-dichiarato-ldv`, `-ldv-pdb` e `-ldv-pdb-sync` nella stima; numerazione degli interventi (HLD del 09-11 o nuovo HLD).
- PRJ e owner cliente.

## Decisioni prese
- 2026-11-16 — Perimetro Accenture = interventi dell'HLD; si lavora solo sulla fase 1 (Diego).
- 2026-11-16 — Nelle descrizioni degli errori il nome del campo va prima dei due punti.
- 2026-11-23 — Nomi `zonos_account_key` (52), `zonos_product_id` (1-255), `zonos_declaration_id` (13, predisposto); errori `1320`…`1323`; soggette le spedizioni con merce verso USA e prodotti `456-459, 515, 516`, senza "cliente business"; flag spento (Diego).
- 2026-11-24 — Branch `develop` per i servizi preadvising; nomi `zonos_*` anche su MongoDB; spazi di riempimento tolti dal producer (Diego).
- 2026-11-25 — Verifica Compliance USA in `ce-dichiarato-ldv`, processo normale; il validatore porta solo i campi (Diego).
- 2026-11-26 — Account Key e Declaration ID sul collo, una per LDV (Diego).
- 2026-12-01 — Sui canali PDB la verifica la fa BEP (errori 100/101); l'invio di `accountKey` e `productId` a BEP entra nello sviluppo (Diego).
- 2026-12-03 — Colonne SEW quelle create dal DBA con i nomi del cliente (`zonos_accountkey`, `zonos_productid`), nessuna per il Declaration ID; `sda-ldv-preadv-consumer` su `develop`.
- 2026-12-09 — Consumer Poste: Product ID non più sull'extender (solo Account Key), ma su ogni riga articolo di `sew_spedizioni_poste_inter` e `prtn_articolo`; consumer SDA e producer invariati (Diego).
- 2026-12-22 — Errori di `ce-dichiarato-ldv` nel formato standard `Campo: descrizione, valore`, anche `1320`…`1323` (Diego).
