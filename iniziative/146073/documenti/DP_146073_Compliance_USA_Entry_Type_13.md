---
tipo: dp
titolo: "Compliance USA Entry Type 13 — nuovi campi e controlli sul preadvising"
codice_iniziativa: "146073"
redazione: {nome: "GDL ACN", struttura: ""}
verifica: {nome: "", struttura: ""}
approvazione: {nome: "", struttura: ""}
revisioni:
  - {versione: "0.1", data: "25/11/2026", paragrafi: "Tutti", motivazioni: "Prima emissione, fase 1 primo passo"}
  - {versione: "0.2", data: "26/11/2026", paragrafi: "1, 1.2, 3.1, Allegati", motivazioni: "Risorse OpenShift di Sviluppo, Collaudo e Produzione lette dai repository dei microservizi, Figure 1 e 2, allineamento alla SF 0.2"}
  - {versione: "0.3", data: "01/12/2026", paragrafi: "1, 1.1, 1.2, 2.1, Allegati", motivazioni: "Invio di Account Key e Product ID a BEP: ce-dichiarato-ldv-pdb (Kafka, ICD canale file v2.6) e ce-dichiarato-ldv-pdb-sync (REST createWaybill, ICD web service v2.2), flussi 23-28; verifica sui flussi PDB a carico di BEP; Account Key e Declaration ID sul collo; allineamento alla SF 0.4"}
  - {versione: "0.4", data: "03/12/2026", paragrafi: "1, 1.1, 1.2, 2.1, 3, 3.1, Allegati", motivazioni: "Account Key e Declaration ID sul collo, Product ID sull'articolo; colonne SEW zonos_accountkey e zonos_productid su sew_spedizioni_work, cli_dati_stampa_tf e sew_spedizioni_poste_extender, già create dal DBA, senza Declaration ID; consumer SEW SDA e Poste; ce-dichiarato-adapter: canale PDB (ANAG_LDV) sviluppato, canale PDW in adeguamento al tracciato InvioPreWeb, resta aperto ILP; flussi 29-34; Tabella 2 ricomposta; ICD tracciato unico v13; allineamento alla SF 0.5"}
---

# Architettura Applicativa

L'iniziativa adegua la catena di preadvising del Corriere Espresso alla normativa USA Entry Type 13 per le spedizioni con merce dirette negli USA. Nella fase 1, oggetto di questo documento, il tracciato unico porta tre nuovi campi: `zonos_account_key` (sul collo, una per LDV, 52 caratteri), `zonos_product_id` (sull'articolo, da 1 a 255 caratteri) e `zonos_declaration_id` (sul collo, 13 caratteri, solo predisposto per la fase 2 e fuori dall'ICD del tracciato unico v13). Le fonti dei campi sono il builder per i file dei clienti, il producer SEW per portali e web service e `ce-dichiarato-adapter` per i messaggi PDB (già sviluppato) e PDW (in adeguamento al nuovo tracciato InvioPreWeb). I campi attraversano la catena esistente senza trasformazioni fino alle tabelle SEW, dove i consumer SDA e Poste scrivono Account Key e Product ID nelle colonne `zonos_accountkey` e `zonos_productid` di `sew_spedizioni_work`, `cli_dati_stampa_tf` e `sew_spedizioni_poste_extender`, già create dal DBA (il Declaration ID non ha colonna). La verifica di presenza e lunghezza sulle spedizioni soggette si esegue in `ce-dichiarato-ldv`, nel processo normale dei flussi SDA, e produce gli scarti `1320`…`1323`. Non sono previsti nuovi microservizi né nuove risorse infrastrutturali. Sui flussi PDB i campi vengono inviati a BEP nella richiesta di creazione della LDV, `accountKey` e `productId`: da `ce-dichiarato-ldv-pdb` su Kafka (ICD canale file 2.6) e da `ce-dichiarato-ldv-pdb-sync` con il servizio REST `createWaybill` (ICD web service 2.2). La verifica sui flussi PDB la fa BEP, con gli errori 100 e 101. La lavorazione Zonos appartiene alla fase 2 e non è descritta qui. Le regole funzionali sono descritte nella Specifica Funzionale dell'iniziativa (allegato SF_146073_Compliance_USA_Entry_Type_13, versione 0.5).

## Business Architecture – Preadvising Compliance USA

![Figura 1: Catena di preadvising e punti di intervento della fase 1](fig-1-architettura.png)

| Processo | Fase | Sistema Applicativo (AP) / Applicazione (PK) | Ruolo dell'Applicativo | Impatto Applicativo (S/N) | Applicativo esistente o nuovo |
|---|---|---|---|---|---|
| Preadvising | Acquisizione dei file | CE (AP-00988) / `ce-dichiarato-builder` (PK-03089) | Acquisisce i nuovi campi dai file dei clienti e li pubblica nel tracciato unico su `preadvising.pre-enrichment`. Adeguamento a carico del team applicativo, fuori dal perimetro di questo documento | S | Esistente |
| Preadvising | Acquisizione da portali e web service | SDA (AP DA DEFINIRE) / `sda-ldv-preadv-consumer`, modulo `producer-sew-sped` (PK DA DEFINIRE) | Batch che rilegge i preavvisi di portali e web service (`MYSDA`, `INVIO_WEB`, `SDA_WS`) da `sew_spedizioni_work` e li pubblica nella catena; legge anche l'Account Key (e il Product ID, con regola di valorizzazione da confermare) dalle colonne `zonos_accountkey` e `zonos_productid`, dietro un'abilitazione spenta di default | S | Esistente |
| Preadvising | Inserimento del preavviso da portale | Portali SDA MySDA, Invio Web e web service SDA (AP DA DEFINIRE) | Scrivono il preavviso in `sew_spedizioni_work`; l'Account Key arriva al producer solo se i portali la scrivono. Adeguamento fuori perimetro, DA DEFINIRE | N | Esistente |
| Preadvising | Validazione del tracciato unico | CE (AP-00988) / `ce-dichiarato-validatore` (PK-03089) | Propaga i tre campi su tutti i canali, senza verifiche; li salva su `dichiarato_events` | S | Esistente |
| Preadvising | Orchestrazione | CE (AP-00988) / `ce-dichiarato-orchestratore` (PK-03089) | Conserva i tre campi su MongoDB e attraverso le lavorazioni; li protegge nel merge con le lavorazioni che non li conoscono (`check-ldv`, `ldv-pdb`, `ldv-bep-sync`, `enrichment_bep`); trasforma lo scarto di compliance nell'evento `PREADVISING_PARZIALE_E_BLOCCATO` | S | Esistente |
| Preadvising | Assegnazione LDV e verifica Compliance USA | CE (AP-00988) / `ce-dichiarato-ldv` (PK-03089) | Propaga i tre campi; nel processo normale (`IS`, `IF`, `IE`), dopo l'assegnazione della LDV, riconosce le spedizioni soggette e verifica Account Key e Product ID (errori `1320`…`1323`), con abilitazione spenta di default. Non verifica nel processo semplificato dei portali | S | Esistente |
| Preadvising | Determinazione del prodotto | CE (AP-00988) / ce-rules (PK-03089) | Calcola il codice prodotto della LDV, usato dalla verifica; nessuna modifica | N | Esistente |
| Preadvising | Creazione LDV su PDB/BEP | CE (AP-00988) / `ce-dichiarato-ldv-pdb`, `ce-dichiarato-ldv-pdb-sync` (PK-03089) | Lavorazioni dei flussi PDB: propagano i tre campi e inviano a BEP `accountKey` (primo `zonos_account_key` dei colli) e `productId` (per articolo); `ce-dichiarato-ldv-pdb` riconduce gli errori BEP 100/101 ai campi `zonos_*`. Nessuna verifica lato preadvising | S | Esistente |
| Preadvising | Creazione LDV e verifica Compliance USA dei flussi PDB | BEP (AP DA DEFINIRE) / creazione LDV, canale file e web service | Verifica obbligatorietà e formato di `accountKey` e `productId` per le spedizioni di merce verso gli USA, errori 100/101. Adeguamento a cura di BEP (ICD 2.6 e 2.2), fuori dal perimetro di questo documento | S | Esistente |
| Preadvising | Smistamento | CE (AP-00988) / `ce-dichiarato-smistatore` (PK-03089) | Propaga i campi su `preadvising.completed.sda` e `preadvising.completed.poste`, solo se valorizzati; non li invia ai palmari | S | Esistente |
| Preadvising | Storicizzazione SEW SDA | SDA (AP DA DEFINIRE) / `sda-ldv-preadv-consumer`, modulo `consumer-sew_sped` (PK DA DEFINIRE) | Viene adeguato per scrivere Account Key e Product ID nelle colonne `zonos_accountkey` e `zonos_productid` di `sew_spedizioni_work` e `cli_dati_stampa_tf`, solo quando valorizzati. La regola di valorizzazione del Product ID, che arriva per articolo su una riga per LDV, è da confermare | S | Esistente |
| Preadvising | Base dati SEW SDA | Informix SDA (AP DA DEFINIRE) / tabelle `sew_spedizioni_work`, `cli_dati_stampa_tf` | Nuove colonne `zonos_accountkey` e `zonos_productid`, già create dal DBA; nessuna colonna per il Declaration ID | S | Esistente |
| Preadvising | Consultazione del preavviso | CE (AP-00988) / `ce-dichiarato-bff` (PK-03089) | Restituisce i tre campi nelle API di dettaglio e ricerca e li conserva nella risottomissione del preavviso | S | Esistente |
| Preadvising | Storico degli eventi | CE (AP-00988) / `ce-event-handler-event-store` (PK-03089) | Salva gli eventi così come arrivano: nessuna modifica di codice, solo test di non regressione | N | Esistente |
| Preadvising | Monitoraggio | CE (AP-00988) / `ce-event-handler-monitoring` (PK-03089) | Riceve gli errori `1320`…`1323` come gli altri errori di business: nessuna modifica di codice | N | Esistente |
| Preadvising | Acquisizione PDB, PDW, ILP | CE (AP-00988) / `ce-dichiarato-adapter` (PK-03089) | Canale PDB, già sviluppato: da `PACCHI.BEP.ALL.ANAG_LDV` mappa `contract_accountKey` (PARAM_CLASS `ACCOUNT_KEY`) in `zonos_account_key` e `customsDeclaration_items[].productId` (`CUSTOMS_PRODUCT_ID`) in `zonos_product_id`. Canale PDW in adeguamento al tracciato InvioPreWeb (`DECLARATION_ID`, `ACCOUNT_KEY`, `PRODUCT_ID`). Pubblica su `preadvising.pre-enrichment`. Resta aperto solo il canale ILP | S | Esistente |
| Preadvising | Invio del preavviso web | PDW (AP DA DEFINIRE) / InvioPreWeb (PK DA DEFINIRE) | Aggiunge al tracciato InvioPreWeb su `PACCHI.PDW.TT.PREWEB` i campi `DECLARATION_ID`, `ACCOUNT_KEY` e `PRODUCT_ID` (Product ID degli articoli in una sola stringa, separati dal carattere barra verticale), secondo il nuovo ICD del cliente. Adeguamento a carico del sistema PDW | S | Esistente |
| Preadvising | Storicizzazione SEW Poste | `poste-ldv-preadv-consumer`, modulo `consumer-sew_sped_poste` (AP e PK DA DEFINIRE) | Viene adeguato per scrivere Account Key e Product ID nelle colonne `zonos_accountkey` e `zonos_productid` di `sew_spedizioni_poste_extender`, solo quando valorizzati; regola di valorizzazione del Product ID da confermare | S | Esistente |
| Preadvising | Base dati SEW Poste | Informix Poste (AP DA DEFINIRE) / tabella `sew_spedizioni_poste_extender` | Nuove colonne `zonos_accountkey` e `zonos_productid`, già create dal DBA; nessuna colonna per il Declaration ID | S | Esistente |

Tabella 1: Business Architecture – Preadvising Compliance USA

## Information System Architecture

I campi nascono nei sistemi di acquisizione: il builder per i file dei clienti, fuori perimetro, il producer `producer-sew-sped` per portali e web service e `ce-dichiarato-adapter` per i messaggi PDB su `PACCHI.BEP.ALL.ANAG_LDV` e PDW su `PACCHI.PDW.TT.PREWEB`. Entrano nella catena su `preadvising.pre-enrichment` e la percorrono fino a `preadvising.completed`, con il validatore e l'orchestratore che li conservano su MongoDB. `ce-dichiarato-ldv` li verifica nella lavorazione `ldv`, e l'eventuale scarto raggiunge monitoraggio ed event store tramite `preadvising.evensource`. Lo smistatore li inoltra sulle uscite SDA e Poste; `consumer-sew_sped` li storicizza in `sew_spedizioni_work` e `cli_dati_stampa_tf`, `consumer-sew_sped_poste` in `sew_spedizioni_poste_extender`, nelle colonne `zonos_accountkey` e `zonos_productid`. Sui flussi PDB, `ce-dichiarato-ldv-pdb` e `ce-dichiarato-ldv-pdb-sync` inviano i campi a BEP e restituiscono all'orchestratore il tracciato con i campi e l'esito (flussi 23-28). I flussi 23-34 (BEP, adapter e consumer SEW Poste) non sono ancora disegnati nella Figura 2; il canale ILP dell'adapter, ancora aperto, non è riportato.

![Figura 2: Information System Architecture – Preadvising Compliance USA](fig-2-flussi-dati.png)

| Flusso dati | Descrizione |
|---|---|
| Flusso dati 1 | `ce-dichiarato-builder` pubblica il tracciato unico con i tre campi sul topic `preadvising.pre-enrichment` (adeguamento a carico del team applicativo). |
| Flusso dati 2 | `producer-sew-sped` legge da `sew_spedizioni_work` i preavvisi di portali e web service, comprese le colonne `zonos_accountkey` e `zonos_productid` (solo con la property `compliance-usa.lettura-zonos.abilitata` attiva), e toglie gli spazi di riempimento a destra; l'Account Key va sul collo, la regola con cui il Product ID della riga si riporta sugli articoli è da confermare. |
| Flusso dati 3 | `producer-sew-sped` pubblica il tracciato unico con i campi valorizzati sul topic d'ingresso della catena (atteso `preadvising.pre-enrichment`, DA DEFINIRE sulle properties d'ambiente). |
| Flusso dati 4 | `ce-dichiarato-validatore` consuma il tracciato da `preadvising.pre-enrichment` e lo valida con le regole esistenti, senza verifiche sui nuovi campi. |
| Flusso dati 5 | `ce-dichiarato-validatore` salva il preavviso, con i tre campi, nella collection MongoDB `dichiarato_events`. |
| Flusso dati 6 | `ce-dichiarato-validatore` pubblica il tracciato validato, con i tre campi, sul topic `preadvising.enrichment`. |
| Flusso dati 7 | `ce-dichiarato-orchestratore` consuma il tracciato da `preadvising.enrichment` (ingresso ed esiti delle lavorazioni). |
| Flusso dati 8 | `ce-dichiarato-orchestratore` salva il preavviso e le lavorazioni, con i tre campi, nelle collection MongoDB `dichiarato_events` ed `enrichment_events`. |
| Flusso dati 9 | `ce-dichiarato-orchestratore` invia il tracciato a `ce-dichiarato-ldv` tramite il topic `preadvising.enrichment.ldv` (lavorazione `ldv`, flussi SDA `IS`, `IF`, `IE` e portali). |
| Flusso dati 10 | `ce-dichiarato-ldv` assegna o genera la LDV e ottiene da ce-rules il codice prodotto (chiamata esistente, invariata). |
| Flusso dati 11 | `ce-dichiarato-ldv`, nel processo normale, verifica le spedizioni soggette e pubblica su `preadvising.enrichment` il tracciato con i tre campi invariati e l'esito: `OK`, oppure `KO` con il primo errore fra `1320`…`1323`. |
| Flusso dati 12 | `ce-dichiarato-orchestratore` invia il tracciato alle lavorazioni dei flussi PDB (`preadvising.enrichment.pdb` verso `ce-dichiarato-ldv-pdb`, `preadvising.enrichment.bepsync` verso `ce-dichiarato-ldv-pdb-sync`) e ne fonde gli esiti escludendo i tre campi dal merge (`campi-esclusi`). |
| Flusso dati 13 | In caso di scarto, `ce-dichiarato-orchestratore` pubblica sul topic `preadvising.evensource` l'evento `PREADVISING_PARZIALE_E_BLOCCATO` con la mappa degli errori (es. `1320`). |
| Flusso dati 14 | `ce-event-handler-event-store` e `ce-event-handler-monitoring` consumano gli eventi da `preadvising.evensource`, senza modifiche; il monitoraggio mostra gli errori `1320`…`1323` come gli altri errori di business. |
| Flusso dati 15 | `ce-dichiarato-orchestratore` pubblica il tracciato completato, con i tre campi, sul topic `preadvising.completed`. |
| Flusso dati 16 | `ce-dichiarato-smistatore` consuma il tracciato da `preadvising.completed`. |
| Flusso dati 17 | `ce-dichiarato-smistatore` pubblica il tracciato sui topic `preadvising.completed.sda` e `preadvising.completed.poste`, con i campi solo se valorizzati; il tracciato verso i palmari resta invariato. |
| Flusso dati 18 | `consumer-sew_sped` consuma il tracciato da `preadvising.completed.sda` (topic da confermare sulle properties d'ambiente). |
| Flusso dati 19 | `consumer-sew_sped` scrive Account Key (dal collo) e Product ID (dagli articoli, regola di valorizzazione sulla riga da confermare) nelle colonne `zonos_accountkey` e `zonos_productid` delle tabelle Informix `sew_spedizioni_work` e `cli_dati_stampa_tf`, solo quando valorizzati; il Declaration ID non si scrive. Senza i campi lo statement resta quello di oggi. |
| Flusso dati 20 | `ce-dichiarato-bff` legge il preavviso, con i tre campi, da `dichiarato_events` per le API di dettaglio e ricerca, e lo risottomette su un topic della catena senza perderli. |
| Flusso dati 21 | `ce-dichiarato-validatore` pubblica gli eventi di stato del preavviso, che contengono il tracciato con i tre campi, sul topic `preadvising.evensource`. |
| Flusso dati 22 | `ce-event-handler-monitoring` pubblica i messaggi per la console di monitoraggio sul topic `PRE-ADV.MONITORAGGIO-CAMBIO-STATO`, con i codici `1320`…`1323` come gli altri errori; il messaggio non riceve i nuovi campi. |
| Flusso dati 23 | `ce-dichiarato-ldv-pdb` pubblica la richiesta di creazione LDV sul topic BEP del canale (`PACCHI.MEDIATION.BEP.INVIOFILEREQUEST`, `…INVIOSYSTEMREQUEST`, `…RICHMASSIVAREQUEST`, `…INVIOEASYREQUEST`) con `accountKey` in testata (primo `zonos_account_key` valorizzato fra i colli) e `productId` sugli articoli (`waybills[].data.declared.items[].productId`), solo se valorizzati; senza i campi la richiesta resta quella di oggi. |
| Flusso dati 24 | BEP verifica i campi (spedizioni di merce verso gli USA) e pubblica l'esito sul topic di risposta del canale (`PACCHI.BEP.MEDIATION.<canale>RESPONSE`), con gli errori 100/101 sui campi mancanti o non conformi; `ce-dichiarato-ldv-pdb` lo consuma. |
| Flusso dati 25 | `ce-dichiarato-ldv-pdb` rilegge il tracciato da `dichiarato_events` (lettura esistente, ora con i tre campi). |
| Flusso dati 26 | `ce-dichiarato-ldv-pdb` pubblica su `preadvising.enrichment` il tracciato con i tre campi e l'esito; un errore 100/101 sui nuovi campi diventa `KO` con descrizione `BEP:<codice>-zonos_account_key: …` o `BEP:<codice>-zonos_product_id: …`. |
| Flusso dati 27 | `ce-dichiarato-ldv-pdb-sync` invoca il servizio REST `createWaybill` di BEP con `accountKey` e `productId`, solo se valorizzati, e riceve in risposta l'esito, con gli errori 100/101. |
| Flusso dati 28 | `ce-dichiarato-ldv-pdb-sync` pubblica su `preadvising.enrichment` il tracciato con i tre campi e l'esito; un errore 100/101 diventa `KO` con descrizione `PDB:<codice>-<testo BEP>`. |
| Flusso dati 29 | `ce-dichiarato-adapter` consuma dal topic `PACCHI.BEP.ALL.ANAG_LDV` l'anagrafica LDV di PDB, con `contract_accountKey` (PARAM_CLASS `ACCOUNT_KEY`) e `customsDeclaration_items[].productId` (`CUSTOMS_PRODUCT_ID`). Già sviluppato. |
| Flusso dati 30 | `ce-dichiarato-adapter` pubblica su `preadvising.pre-enrichment` il tracciato unico con `zonos_account_key` sul collo e `zonos_product_id` sugli articoli, senza trasformazioni. Già sviluppato. |
| Flusso dati 31 | `ce-dichiarato-adapter` consuma dal topic `PACCHI.PDW.TT.PREWEB` il tracciato InvioPreWeb, con i nuovi campi `DECLARATION_ID`, `ACCOUNT_KEY` e `PRODUCT_ID` (Product ID di N articoli in una sola stringa, separati dal carattere barra verticale). In adeguamento secondo il nuovo ICD del cliente. |
| Flusso dati 32 | `ce-dichiarato-adapter` pubblica su `preadvising.pre-enrichment` il tracciato unico con `zonos_account_key` e `zonos_declaration_id` sul collo e `zonos_product_id` sugli articoli; la ripartizione della stringa `PRODUCT_ID` sugli articoli è DA DEFINIRE (oggi il mapper PDW crea un solo articolo). In adeguamento. |
| Flusso dati 33 | `consumer-sew_sped_poste` consuma il tracciato da `preadvising.completed.poste` (topic da confermare sulle properties d'ambiente). |
| Flusso dati 34 | `consumer-sew_sped_poste` scrive Account Key e Product ID nelle colonne `zonos_accountkey` e `zonos_productid` della tabella Informix `sew_spedizioni_poste_extender`, solo quando valorizzati (regola di valorizzazione del Product ID da confermare); il Declaration ID non si scrive. |

Tabella 2: Information System Architecture – Flussi dati

# Architettura Tecnica

## Application Technical Architecture

Tutti i componenti sono esistenti. I microservizi `ce-` seguono lo stack standard del preadvising: Java 17 e Spring Boot 3, deploy su OpenShift con chart Helm, integrazione via Kafka e persistenza su MongoDB. `sda-ldv-preadv-consumer` è un'applicazione Java 8 con client Kafka e accesso JDBC a Informix, fuori da OpenShift. Le nuove verifiche e letture sono governate da configurazione, spenta di default: `compliance-usa` (variabili `COMPLIANCE_USA_*`) in `ce-dichiarato-ldv`, `compliance-usa.lettura-zonos.abilitata` in `producer-sew-sped`. Volumi e frequenze non cambiano rispetto all'esistente: i messaggi crescono al massimo di 65 caratteri per collo (Account Key e Declaration ID) e 255 per articolo (Product ID).

| Pacchetto Applicativo | Software | Versione | Layer Applicativo | Applicativo nuovo o esistente |
|---|---|---|---|---|
| `ce-dichiarato-validatore` | Microservizio Java 17 / Spring Boot 3 | DA DEFINIRE | Application | Esistente (DTO) |
| `ce-dichiarato-orchestratore` | Microservizio Java 17 / Spring Boot 3.5.14 | DA DEFINIRE | Application | Esistente (DTO, merge policy) |
| `ce-dichiarato-ldv` | Microservizio Java 17 / Spring Boot 3 | DA DEFINIRE | Application | Esistente (DTO, verifica Compliance USA) |
| `ce-dichiarato-smistatore` | Microservizio Java 17 / Spring Boot 3.5.14 | DA DEFINIRE | Application | Esistente (DTO) |
| `ce-dichiarato-bff` | Microservizio Java 17 / Spring Boot 3 | DA DEFINIRE | Application | Esistente (DTO) |
| `ce-event-handler-event-store` | Microservizio | DA DEFINIRE | Application | Esistente (nessuna modifica) |
| `ce-event-handler-monitoring` | Microservizio | DA DEFINIRE | Application | Esistente (nessuna modifica) |
| `ce-dichiarato-ldv-pdb` | Microservizio Java 17 / Spring Boot 3 | DA DEFINIRE | Application | Esistente (DTO, request BEP, etichette errori 100/101) |
| `ce-dichiarato-ldv-pdb-sync` | Microservizio Java 17 / Spring Boot 3 | DA DEFINIRE | Application | Esistente (DTO, request `createWaybill`) |
| `ce-dichiarato-adapter` | Microservizio Java 17 / Spring Boot 3 | DA DEFINIRE | Application | Esistente (DTO e mapper PDB sviluppati; PDW in adeguamento) |
| PDW, InvioPreWeb | Sistema esterno | Tracciato InvioPreWeb Entry Type 13 | Application | Esistente (nuovi campi a cura di PDW) |
| `PACCHI.BEP.ALL.ANAG_LDV`, `PACCHI.PDW.TT.PREWEB` | Topic Kafka | Non applicabile | Integration | Esistente (nuovi campi) |
| BEP, creazione LDV (canale file e web service) | Sistema esterno | ICD 2.6 e 2.2 | Application | Esistente (adeguamento a cura di BEP) |
| `PACCHI.MEDIATION.BEP.*REQUEST`, `PACCHI.BEP.MEDIATION.*RESPONSE` | Topic Kafka | Non applicabile | Integration | Esistente (nuovi campi e codici di errore) |
| ce-rules | Microservizio | DA DEFINIRE | Application | Esistente (nessuna modifica) |
| `sda-ldv-preadv-consumer` – `consumer-sew_sped` | Applicazione Java 8, client Kafka 2.2, JDBC Informix | DA DEFINIRE | Application | Esistente (scrittura delle nuove colonne) |
| `poste-ldv-preadv-consumer` – `consumer-sew_sped_poste` | Applicazione Java, client Kafka, JDBC Informix | DA DEFINIRE | Application | Esistente (scrittura delle nuove colonne) |
| `sda-ldv-preadv-consumer` – `producer-sew-sped` | Batch Java 8, client Kafka, JDBC Informix | DA DEFINIRE | Application | Esistente (lettura delle nuove colonne) |
| `preadvising.pre-enrichment` | Topic Kafka | Non applicabile | Integration | Esistente |
| `preadvising.enrichment` | Topic Kafka | Non applicabile | Integration | Esistente |
| `preadvising.enrichment.ldv` | Topic Kafka | Non applicabile | Integration | Esistente |
| `preadvising.enrichment.pdb`, `preadvising.enrichment.bepsync` | Topic Kafka | Non applicabile | Integration | Esistente |
| `preadvising.evensource` | Topic Kafka | Non applicabile | Integration | Esistente (nuovi codici di errore) |
| `preadvising.completed` | Topic Kafka | Non applicabile | Integration | Esistente |
| `preadvising.completed.sda`, `preadvising.completed.poste` | Topic Kafka | Non applicabile | Integration | Esistente |
| `PRE-ADV.MONITORAGGIO-CAMBIO-STATO` | Topic Kafka | Non applicabile | Integration | Esistente (nuovi codici di errore) |
| MongoDB preadvising (collection `dichiarato_events`, `enrichment_events`) | MongoDB | Non applicabile | Data | Esistente (nuove chiavi `zonos_*` nei documenti) |
| `sew_spedizioni_work`, `cli_dati_stampa_tf` | Tabelle Informix SDA | Non applicabile | Data | Esistente (nuove colonne `zonos_accountkey`, `zonos_productid`, già create dal DBA) |
| `sew_spedizioni_poste_extender` | Tabella Informix Poste | Non applicabile | Data | Esistente (nuove colonne `zonos_accountkey`, `zonos_productid`, già create dal DBA) |

Tabella 3: Preadvising Compliance USA – dettaglio applicativi

<!-- orientamento: orizzontale -->

| Flusso dati | Protocollo | Origine | Destinazione | Tipologia | Frequenza | Frequenza di picco | Dimensione media dei messaggi | Dimensione massima dei messaggi | Flusso nuovo o esist. |
|---|---|---|---|---|---|---|---|---|---|
| Flusso 1 | Kafka | `ce-dichiarato-builder` | Topic `preadvising.pre-enrichment` | Asincrona | A evento, un tracciato per spedizione; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB (tracciato unico) | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 2 | JDBC | `producer-sew-sped` | Informix, tabella `sew_spedizioni_work` (colonne `zonos_accountkey`, `zonos_productid`) | Sincrona | A ogni esecuzione del batch; schedulazione esistente, DA DEFINIRE | DA DEFINIRE | stima: inferiore a 1 KB per riga | DA DEFINIRE | Esistente (nuove colonne) |
| Flusso 3 | Kafka | `producer-sew-sped` | Topic d'ingresso della catena (atteso `preadvising.pre-enrichment`, DA DEFINIRE) | Asincrona | A ogni esecuzione del batch, un messaggio per preavviso | DA DEFINIRE | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 4 | Kafka | Topic `preadvising.pre-enrichment` | `ce-dichiarato-validatore` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 5 | MongoDB | `ce-dichiarato-validatore` | Collection `dichiarato_events` | Sincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 6 | Kafka | `ce-dichiarato-validatore` | Topic `preadvising.enrichment` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 7 | Kafka | Topic `preadvising.enrichment` | `ce-dichiarato-orchestratore` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 8 | MongoDB | `ce-dichiarato-orchestratore` | Collection `dichiarato_events`, `enrichment_events` | Sincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 9 | Kafka | `ce-dichiarato-orchestratore` | `ce-dichiarato-ldv`, tramite il topic `preadvising.enrichment.ldv` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 10 | https | `ce-dichiarato-ldv` | ce-rules | Sincrona | A evento; invariata (nessuna chiamata aggiuntiva) | DA DEFINIRE (volumi) | stima: inferiore a 1 KB | DA DEFINIRE | Esistente |
| Flusso 11 | Kafka | `ce-dichiarato-ldv` | Topic `preadvising.enrichment` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi e nuovi esiti `KO`) |
| Flusso 12 | Kafka | `ce-dichiarato-orchestratore` | `ce-dichiarato-ldv-pdb`, `ce-dichiarato-ldv-pdb-sync`, tramite i topic `preadvising.enrichment.pdb` e `preadvising.enrichment.bepsync` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente |
| Flusso 13 | Kafka | `ce-dichiarato-orchestratore` | Topic `preadvising.evensource` | Asincrona | A evento, uno per scarto; invariata | DA DEFINIRE (volumi) | stima: circa 1 KB | stima: circa 1 KB | Esistente (nuovi codici di errore) |
| Flusso 14 | Kafka | Topic `preadvising.evensource` | `ce-event-handler-event-store`, `ce-event-handler-monitoring` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: circa 1 KB | DA DEFINIRE | Esistente |
| Flusso 15 | Kafka | `ce-dichiarato-orchestratore` | Topic `preadvising.completed` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 16 | Kafka | Topic `preadvising.completed` | `ce-dichiarato-smistatore` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 17 | Kafka | `ce-dichiarato-smistatore` | Topic `preadvising.completed.sda`, `preadvising.completed.poste` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 18 | Kafka | Topic `preadvising.completed.sda` | `consumer-sew_sped` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 19 | JDBC | `consumer-sew_sped` | Informix, tabelle `sew_spedizioni_work`, `cli_dati_stampa_tf` | Sincrona | A evento, una scrittura per LDV; invariata | DA DEFINIRE (volumi) | stima: inferiore a 1 KB per riga (fino a 52 caratteri di Account Key e 255 di Product ID in più) | DA DEFINIRE | Esistente (nuove colonne) |
| Flusso 20 | MongoDB | `ce-dichiarato-bff` | Collection `dichiarato_events` | Sincrona | Su richiesta dell'operatore; invariata | DA DEFINIRE | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 21 | Kafka | `ce-dichiarato-validatore` | Topic `preadvising.evensource` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 22 | Kafka | `ce-event-handler-monitoring` | Topic `PRE-ADV.MONITORAGGIO-CAMBIO-STATO` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: inferiore a 1 KB | DA DEFINIRE | Esistente (nuovi codici di errore) |
| Flusso 23 | Kafka | `ce-dichiarato-ldv-pdb` | Topic `PACCHI.MEDIATION.BEP.<canale>REQUEST` | Asincrona | A evento, una richiesta per spedizione (andata e ritorno in una richiesta); invariata | DA DEFINIRE (volumi) | stima: 2-3 KB (52 caratteri in più per richiesta, fino a 255 per articolo) | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 24 | Kafka | BEP, topic `PACCHI.BEP.MEDIATION.<canale>RESPONSE` | `ce-dichiarato-ldv-pdb` | Asincrona | A evento, una risposta per richiesta; invariata | DA DEFINIRE (volumi) | stima: circa 1 KB | DA DEFINIRE | Esistente (nuovi codici di errore) |
| Flusso 25 | MongoDB | `ce-dichiarato-ldv-pdb` | Collection `dichiarato_events` | Sincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 26 | Kafka | `ce-dichiarato-ldv-pdb` | Topic `preadvising.enrichment` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 27 | https (REST/JSON) | `ce-dichiarato-ldv-pdb-sync` | BEP, servizio `createWaybill` | Sincrona | A evento, una chiamata per spedizione; invariata | DA DEFINIRE (volumi) | stima: 2-3 KB | DA DEFINIRE | Esistente (nuovi campi e codici di errore) |
| Flusso 28 | Kafka | `ce-dichiarato-ldv-pdb-sync` | Topic `preadvising.enrichment` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 29 | Kafka | Topic `PACCHI.BEP.ALL.ANAG_LDV` | `ce-dichiarato-adapter` | Asincrona | A evento, un messaggio per collo; invariata | DA DEFINIRE (volumi) | stima: 2-3 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 30 | Kafka | `ce-dichiarato-adapter` | Topic `preadvising.pre-enrichment` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 31 | Kafka | Topic `PACCHI.PDW.TT.PREWEB` | `ce-dichiarato-adapter` | Asincrona | A evento, una traccia per spedizione; invariata | DA DEFINIRE (volumi) | stima: 2-3 KB (fino a 13 + 52 + 255 caratteri in più) | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 32 | Kafka | `ce-dichiarato-adapter` | Topic `preadvising.pre-enrichment` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 33 | Kafka | Topic `preadvising.completed.poste` | `consumer-sew_sped_poste` | Asincrona | A evento; invariata | DA DEFINIRE (volumi) | stima: 3-4 KB | DA DEFINIRE | Esistente (nuovi campi) |
| Flusso 34 | JDBC | `consumer-sew_sped_poste` | Informix, tabella `sew_spedizioni_poste_extender` | Sincrona | A evento, una scrittura per LDV; invariata | DA DEFINIRE (volumi) | stima: inferiore a 1 KB per riga (fino a 52 caratteri di Account Key e 255 di Product ID in più) | DA DEFINIRE | Esistente (nuove colonne) |

Tabella 4: Preadvising Compliance USA – dettaglio flussi

# Scheda HW

L'iniziativa non richiede nuove risorse: nessun nuovo microservizio, server, mainframe, HW periferico o risorsa cloud IaaS. I microservizi modificati restano nel namespace esistente `corriere-espresso-preadvising` con il dimensionamento attuale, riportato dai repository dei microservizi. L'unico impatto sul dato sono le colonne Informix `zonos_accountkey` e `zonos_productid` su `sew_spedizioni_work`, `cli_dati_stampa_tf` e `sew_spedizioni_poste_extender`, senza colonna per il Declaration ID. La DDL va eseguita prima che una qualunque fonte invii i campi (builder, adapter per PDB e PDW, producer SEW) e risulta già eseguita dal DBA; i tipi delle colonne vanno riportati dalla DDL eseguita. La collocazione del cluster (on prem o cloud) è DA DEFINIRE: i dimensionamenti sono riportati nella tabella Openshift on prem.

## Risorse on Prem


| (AP/PK) | Ambiente | Server Fisico/Virtuale | Layer | Tipologia | Data Center | Cluster | RAM | Storage | CPU | Core | SO | SW |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Informix SDA (AP DA DEFINIRE) / `sew_spedizioni_work`, `cli_dati_stampa_tf` | Sviluppo, Collaudo, Produzione | Esistente (istanza DA DEFINIRE) | Data | Database Informix | DA DEFINIRE | DA DEFINIRE | Nessuna variazione | Incremento stimato: fino a circa 307 byte per riga (52 + 255 caratteri, `zonos_accountkey` e `zonos_productid`); volume DA DEFINIRE | Nessuna variazione | Nessuna variazione | DA DEFINIRE | Informix (esistente) |
| Informix Poste (AP DA DEFINIRE) / `sew_spedizioni_poste_extender` | Sviluppo, Collaudo, Produzione | Esistente (istanza DA DEFINIRE) | Data | Database Informix | DA DEFINIRE | DA DEFINIRE | Nessuna variazione | Incremento stimato: fino a circa 307 byte per riga (52 + 255 caratteri, `zonos_accountkey` e `zonos_productid`); volume DA DEFINIRE | Nessuna variazione | Nessuna variazione | DA DEFINIRE | Informix (esistente) |
| SDA (AP DA DEFINIRE) / `sda-ldv-preadv-consumer` | Sviluppo, Collaudo, Produzione | Esistente (server DA DEFINIRE) | Application | Applicazione Java 8 | DA DEFINIRE | DA DEFINIRE | Nessuna variazione | Nessuna variazione | Nessuna variazione | Nessuna variazione | DA DEFINIRE | Java 8 (esistente) |
| Poste (AP DA DEFINIRE) / `poste-ldv-preadv-consumer` | Sviluppo, Collaudo, Produzione | Esistente (server DA DEFINIRE) | Application | Applicazione Java | DA DEFINIRE | DA DEFINIRE | Nessuna variazione | Nessuna variazione | Nessuna variazione | Nessuna variazione | DA DEFINIRE | Java (esistente) |

Tabella 5: Risorse on Prem (HW dedicato o Private Cloud)

| Componente | Ambiente | MIPS | Tipologia elaborazione | Capacità di storage | Storage Tape |
|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 6: Mainframe

| Tipologia | Marca | Modello | Caratteristica tecnica 1 | Caratteristica tecnica 2 | Caratteristica tecnica 3 | Caratteristica tecnica 4 |
|---|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 7: HW Periferico

### Openshift

Namespace esistente `corriere-espresso-preadvising`. Nessuna variazione di request, limit e pod rispetto all'esistente. I valori sono letti dai repository dei microservizi, branch `develop`: Sviluppo da `deploy-svil/values.yaml` (per `ce-dichiarato-ldv` e `ce-dichiarato-adapter`, che non lo valorizzano, dai default di `.helm/values.yaml`), Collaudo da `deploy-coll/values.yaml`, Produzione dai valori per ambiente documentati in `deploy-config/values_TEMPLATE.yaml` per la promozione delle configurazioni ALM.

| (AP/PK) | Ambiente | Nome Cluster | Tipologia cluster | Namespace | Gen | Request Core (millicore) | Request Ram (MB) | Limit Core (core) | Limit Ram (MB) | Pod | BlobStorage (GB) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| AP-00988 / `ce-dichiarato-validatore` (PK-03089) | Sviluppo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-validatore` (PK-03089) | Collaudo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-validatore` (PK-03089) | Produzione | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 200 | 256 | 1 | 2048 | 12 | Non applicabile |
| AP-00988 / `ce-dichiarato-orchestratore` (PK-03089) | Sviluppo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 500 | 256 | 2 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-orchestratore` (PK-03089) | Collaudo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 500 | 256 | 2 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-orchestratore` (PK-03089) | Produzione | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 200 | 256 | 1 | 2048 | 12 | Non applicabile |
| AP-00988 / `ce-dichiarato-ldv` (PK-03089) | Sviluppo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-ldv` (PK-03089) | Collaudo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-ldv` (PK-03089) | Produzione | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 200 | 256 | 1 | 2048 | 12 | Non applicabile |
| AP-00988 / `ce-dichiarato-smistatore` (PK-03089) | Sviluppo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-smistatore` (PK-03089) | Collaudo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-smistatore` (PK-03089) | Produzione | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 200 | 256 | 0,5 | 1024 | 12 | Non applicabile |
| AP-00988 / `ce-dichiarato-bff` (PK-03089) | Sviluppo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-bff` (PK-03089) | Collaudo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-bff` (PK-03089) | Produzione | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 200 | 256 | 0,5 | 1024 | 2 | Non applicabile |
| AP-00988 / `ce-dichiarato-adapter` (PK-03089) | Sviluppo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 100 | 256 | 0,5 | 1024 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-adapter` (PK-03089) | Collaudo | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 400 | 512 | 1 | 2048 | 1 | Non applicabile |
| AP-00988 / `ce-dichiarato-adapter` (PK-03089) | Produzione | DA DEFINIRE (esistente) | DA DEFINIRE | `corriere-espresso-preadvising` (esistente) | DA DEFINIRE | 500 | 1024 | 1 | 2048 | 8 | Non applicabile |

Tabella 8: Openshift on Prem

N.B. La verifica Compliance USA di `ce-dichiarato-ldv` è un controllo in memoria, lineare sul numero di articoli e senza chiamate esterne: non richiede risorse aggiuntive. La configurazione `compliance-usa` è spenta di default e non è presente nei `values_TEMPLATE` di certificazione e produzione: va aggiunta quando si decide di attivare la verifica.

## Risorse Cloud


| (AP/PK) | Ambiente | Risorsa | Tipologia | Cloud Provider | Region | Resource Group | FQDN Front Door | FQDN Backend | RAM | Storage | CPU | Core | SO | SW |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 9: Risorse Cloud IaaS

### Openshift

| (AP/PK) | Ambiente | Nome Cluster | Tipologia cluster | Namespace | Gen | Request Core (millicore) | Request Ram (MB) | Limit Core (core) | Limit Ram (MB) | Pod | BlobStorage (GB) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| DA DEFINIRE: da compilare con i valori della Tabella 8 se il cluster è in cloud | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 10: Openshift Cloud

<!-- orientamento: verticale -->

# Allegati

| Codice Documento | Nome |
|---|---|
| SF_146073_Compliance_USA_Entry_Type_13 | Specifica Funzionale dell'iniziativa 146073 - Compliance USA Entry Type 13 — nuovi campi e controlli sul preadvising, versione 0.5 |
| HLD_146023_Compliance_USA_Entry_Type_13_FASE_1 | HLD "Compliance USA Entry Type 13", fase 1 (interventi 01-17; nel nome del file 146023 va letto 146073) |
| 20261116_descrizione_compliance_usa_entry_type_13 | Descrizione generale dell'iniziativa Compliance USA Entry Type 13 |
| ddl-sew-146073 | Script DDL Informix della fase 1 (versione 0.3): superato per nomi e tabelle dalle colonne `zonos_accountkey` e `zonos_productid` già create dal DBA su `sew_spedizioni_work`, `cli_dati_stampa_tf` e `sew_spedizioni_poste_extender` |
| ICD_PREADVISING_LDV_v13 | ICD del tracciato unico preadvising, versione 13, con `zonos_account_key` sul collo e `zonos_product_id` sull'articolo; `zonos_declaration_id` (fase 2) non è nella v13 |
| tracciato-InvioPreWeb-146023-ENTRYTYPE_13_USA | ICD del cliente del tracciato InvioPreWeb di PDW per l'Entry Type 13 (nuovi campi `DECLARATION_ID`, `ACCOUNT_KEY`, `PRODUCT_ID`); il codice 146023 nel nome del file è un refuso per 146073 |
| fig-1-architettura | Schema drawio della catena di preadvising e dei punti di intervento della fase 1 (Figura 1) |
| fig-2-flussi-dati | Schema drawio dei flussi dati, frecce numerate da 1 a 22 come la Tabella 2 (Figura 2); i flussi 23-28 verso BEP e 29-34 dell'adapter e del consumer SEW Poste non sono ancora disegnati |
| ICD_BEP_MEDIATION_CanaleFile_KAFKA_v2.6 | ICD BEP Mediation, canale file su Kafka, versione 2.6 (`accountKey` in testata, `waybills[].data.declared.items[].productId`, errori 100 e 101) |
| ICD_BEP_ALL_CanaleWEBSERVICE_RESTJSON_v2.2 | ICD BEP canale web service REST/JSON, versione 2.2 (`accountKey`, `productId`, errori 100 e 101) |
