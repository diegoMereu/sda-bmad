Documento di Progettazione

146073 - Compliance USA Entry Type 13 — nuovi campi e controlli sul preadvising

**Poste Italiane**

| ***Redazione*** | GDL ACN |  |
|---|---|---|
| ***Verifica*** |  |  |
| ***Approvazione*** |  |  |

| **N. Versione** | **Data di Approvazione** | **Paragrafi modificati** | **Motivazioni dell’aggiornamento** |
|---|---|---|---|
| 0.1 | 25/11/2026 | Tutti | Prima emissione, fase 1 primo passo |
| 0.2 | 26/11/2026 | 1, 1.2, 3.1, Allegati | Risorse OpenShift di Sviluppo, Collaudo e Produzione lette dai repository dei microservizi, Figure 1 e 2, allineamento alla SF 0.2 |
| 0.3 | 01/12/2026 | 1, 1.1, 1.2, 2.1, Allegati | Invio di Account Key e Product ID a BEP: ce-dichiarato-ldv-pdb (Kafka, ICD canale file v2.6) e ce-dichiarato-ldv-pdb-sync (REST createWaybill, ICD web service v2.2), flussi 23-28; verifica sui flussi PDB a carico di BEP; Account Key e Declaration ID sul collo; allineamento alla SF 0.4 |
| 0.4 | 03/12/2026 | 1, 1.1, 1.2, 2.1, 3, 3.1, Allegati | Account Key e Declaration ID sul collo, Product ID sull'articolo; colonne SEW zonos_accountkey e zonos_productid su sew_spedizioni_work, cli_dati_stampa_tf e sew_spedizioni_poste_extender, già create dal DBA, senza Declaration ID; consumer SEW SDA e Poste; ce-dichiarato-adapter: canale PDB (ANAG_LDV) sviluppato, canale PDW in adeguamento al tracciato InvioPreWeb, resta aperto ILP; flussi 29-34; Tabella 2 ricomposta; solo i sistemi realmente impattati (tolti ce-rules, event-store, monitoring, portali e relativi flussi, flussi rinumerati 1-31); Openshift e allegati non applicabili; allineamento alla SF 0.5 |
| 0.5 | 09/12/2026 | 1, 1.1, 1.2, 2.1, 3, 3.1 | consumer-sew_sped_poste: Account Key in sew_spedizioni_poste_extender, Product ID su ogni riga articolo di sew_spedizioni_poste_inter e prtn_articolo (nuova colonna zonos_productid); dimensionamento delle tabelle Poste aggiornato; allineamento alla SF 0.6 |

Sommario

| **Documento ad uso interno** <br> Le informazioni contenute nel presente documento possono essere acquisite ed utilizzate dal personale aziendale con ordinaria diligenza per esclusive finalità lavorative, consapevole che queste costituiscono un bene da proteggere. È quindi vietato qualsiasi utilizzo delle stesse per finalità personali. <br> I documenti “ad uso interno” possono circolare liberamente nell’ambito di Poste Italiane ma non sono destinati alla diffusione. <br> L’eventuale divulgazione esterna può risultare inopportuna rispetto agli interessi aziendali. Pertanto, a tal fine è necessario richiedere un’autorizzazione al responsabile della classificazione. |
|---|

# Architettura Applicativa

L'iniziativa adegua la catena di preadvising del Corriere Espresso alla normativa USA Entry Type 13 per le spedizioni con merce dirette negli USA. Nella fase 1, oggetto di questo documento, il tracciato unico porta tre nuovi campi: zonos_account_key (sul collo, una per LDV, 52 caratteri), zonos_product_id (sull'articolo, da 1 a 255 caratteri) e zonos_declaration_id (sul collo, 13 caratteri, solo predisposto per la fase 2 e fuori dall'ICD del tracciato unico v13). Le fonti dei campi sono il builder per i file dei clienti, il producer SEW per portali e web service e ce-dichiarato-adapter per i messaggi PDB (già sviluppato) e PDW (in adeguamento al nuovo tracciato InvioPreWeb). I campi attraversano la catena esistente senza trasformazioni fino alle tabelle SEW: il consumer SDA scrive Account Key e Product ID nelle colonne zonos_accountkey e zonos_productid di sew_spedizioni_work e cli_dati_stampa_tf, già create dal DBA; il consumer Poste scrive l'Account Key nella colonna zonos_accountkey di sew_spedizioni_poste_extender, già creata dal DBA, e il Product ID nella nuova colonna zonos_productid di ogni riga articolo di sew_spedizioni_poste_inter e prtn_articolo (il Declaration ID non ha colonna). La verifica di presenza e lunghezza sulle spedizioni soggette si esegue in ce-dichiarato-ldv, nel processo normale dei flussi SDA, e produce gli scarti 1320…1323. Non sono previsti nuovi microservizi né nuove risorse infrastrutturali. Sui flussi PDB i campi vengono inviati a BEP nella richiesta di creazione della LDV, accountKey e productId: da ce-dichiarato-ldv-pdb su Kafka (ICD canale file 2.6) e da ce-dichiarato-ldv-pdb-sync con il servizio REST createWaybill (ICD web service 2.2). La verifica sui flussi PDB la fa BEP, con gli errori 100 e 101. La lavorazione Zonos appartiene alla fase 2 e non è descritta qui. Le regole funzionali sono descritte nella Specifica Funzionale dell'iniziativa (SF_146073_Compliance_USA_Entry_Type_13, versione 0.6).

## Business Architecture – Preadvising Compliance USA

![Figura 1](immagini/figura-1.png)

Figura 1: Catena di preadvising e punti di intervento della fase 1

| **Processo** | **Fase** | **Sistema Applicativo (AP) / Applicazione (PK)** | **Ruolo dell'Applicativo** | **Impatto Applicativo (S/N)** | **Applicativo esistente o nuovo** |
|---|---|---|---|---|---|
| Preadvising | Acquisizione dei file | CE (AP-00988) / ce-dichiarato-builder (PK-03089) | Acquisisce i nuovi campi dai file dei clienti e li pubblica nel tracciato unico su preadvising.pre-enrichment. Adeguamento a carico del team applicativo, fuori dal perimetro di questo documento | S | Esistente |
| Preadvising | Acquisizione da portali e web service | CE (AP-00988) / sda-ldv-preadv-consumer, modulo producer-sew-sped (PK-03089) | Batch che rilegge i preavvisi di portali e web service (MYSDA, INVIO_WEB, SDA_WS) da sew_spedizioni_work e li pubblica nella catena; legge anche l'Account Key (e il Product ID, con regola di valorizzazione da confermare) dalle colonne zonos_accountkey e zonos_productid, dietro un'abilitazione spenta di default | S | Esistente |
| Preadvising | Validazione del tracciato unico | CE (AP-00988) / ce-dichiarato-validatore (PK-03089) | Propaga i tre campi su tutti i canali, senza verifiche; li salva su dichiarato_events | S | Esistente |
| Preadvising | Orchestrazione | CE (AP-00988) / ce-dichiarato-orchestratore (PK-03089) | Conserva i tre campi su MongoDB e attraverso le lavorazioni; li protegge nel merge con le lavorazioni che non li conoscono (check-ldv, ldv-pdb, ldv-bep-sync, enrichment_bep); trasforma lo scarto di compliance nell'evento PREADVISING_PARZIALE_E_BLOCCATO | S | Esistente |
| Preadvising | Assegnazione LDV e verifica Compliance USA | CE (AP-00988) / ce-dichiarato-ldv (PK-03089) | Propaga i tre campi; nel processo normale (IS, IF, IE), dopo l'assegnazione della LDV, riconosce le spedizioni soggette e verifica Account Key e Product ID (errori 1320…1323), con abilitazione spenta di default. Non verifica nel processo semplificato dei portali | S | Esistente |
| Preadvising | Creazione LDV su PDB/BEP | CE (AP-00988) / ce-dichiarato-ldv-pdb, ce-dichiarato-ldv-pdb-sync (PK-03089) | Lavorazioni dei flussi PDB: propagano i tre campi e inviano a BEP accountKey (primo zonos_account_key dei colli) e productId (per articolo); ce-dichiarato-ldv-pdb riconduce gli errori BEP 100/101 ai campi zonos_*. Nessuna verifica lato preadvising | S | Esistente |
| Preadvising | Smistamento | CE (AP-00988) / ce-dichiarato-smistatore (PK-03089) | Propaga i campi su preadvising.completed.sda e preadvising.completed.poste, solo se valorizzati; non li invia ai palmari | S | Esistente |
| Preadvising | Storicizzazione SEW SDA | CE (AP-00988) / sda-ldv-preadv-consumer, modulo consumer-sew_sped (PK-03089) | Viene adeguato per scrivere Account Key e Product ID nelle colonne zonos_accountkey e zonos_productid di sew_spedizioni_work e cli_dati_stampa_tf, solo quando valorizzati. La regola di valorizzazione del Product ID, che arriva per articolo su una riga per LDV, è da confermare | S | Esistente |
| Preadvising | Base dati SEW SDA | Informix SDA / tabelle sew_spedizioni_work, cli_dati_stampa_tf | Nuove colonne zonos_accountkey e zonos_productid, già create dal DBA; nessuna colonna per il Declaration ID | S | Esistente |
| Preadvising | Consultazione del preavviso | CE (AP-00988) / ce-dichiarato-bff (PK-03089) | Restituisce i tre campi nelle API di dettaglio e ricerca e li conserva nella risottomissione del preavviso | S | Esistente |
| Preadvising | Acquisizione PDB, PDW, ILP | CE (AP-00988) / ce-dichiarato-adapter (PK-03089) | Canale PDB, già sviluppato: da PACCHI.BEP.ALL.ANAG_LDV mappa contract_accountKey (PARAM_CLASS ACCOUNT_KEY) in zonos_account_key e customsDeclaration_items[].productId (CUSTOMS_PRODUCT_ID) in zonos_product_id. Canale PDW in adeguamento al tracciato InvioPreWeb (DECLARATION_ID, ACCOUNT_KEY, PRODUCT_ID). Pubblica su preadvising.pre-enrichment. Resta aperto solo il canale ILP | S | Esistente |
| Preadvising | Storicizzazione SEW Poste | CE (AP-00988) / poste-ldv-preadv-consumer, modulo consumer-sew_sped_poste (PK-03089) | Viene adeguato per scrivere l'Account Key nella colonna zonos_accountkey di sew_spedizioni_poste_extender e il Product ID nella colonna zonos_productid di ogni riga articolo di sew_spedizioni_poste_inter e prtn_articolo, con il valore dell'articolo, solo quando valorizzati | S | Esistente |
| Preadvising | Base dati SEW Poste | Informix Poste / tabelle sew_spedizioni_poste_extender, sew_spedizioni_poste_inter, prtn_articolo | Nuova colonna zonos_accountkey su sew_spedizioni_poste_extender, già creata dal DBA; nuova colonna zonos_productid su sew_spedizioni_poste_inter e prtn_articolo; nessuna colonna per il Declaration ID | S | Esistente |

Tabella 1: Business Architecture – Preadvising Compliance USA

## Information System Architecture

I campi nascono nei sistemi di acquisizione: il builder per i file dei clienti, fuori perimetro, il producer producer-sew-sped per portali e web service e ce-dichiarato-adapter per i messaggi PDB su PACCHI.BEP.ALL.ANAG_LDV e PDW su PACCHI.PDW.TT.PREWEB. Entrano nella catena su preadvising.pre-enrichment e la percorrono fino a preadvising.completed, con il validatore e l'orchestratore che li conservano su MongoDB. ce-dichiarato-ldv li verifica nella lavorazione ldv e l'orchestratore pubblica l'eventuale scarto su preadvising.evensource. Lo smistatore li inoltra sulle uscite SDA e Poste; consumer-sew_sped li storicizza nelle colonne zonos_accountkey e zonos_productid di sew_spedizioni_work e cli_dati_stampa_tf; consumer-sew_sped_poste scrive l'Account Key in sew_spedizioni_poste_extender e il Product ID sulle righe articolo di sew_spedizioni_poste_inter e prtn_articolo. Sui flussi PDB, ce-dichiarato-ldv-pdb e ce-dichiarato-ldv-pdb-sync inviano i campi a BEP e restituiscono all'orchestratore il tracciato con i campi e l'esito (flussi 20-25). Il canale ILP dell'adapter, ancora aperto, non è riportato.

![Figura 2](immagini/figura-2.png)

Figura 2: Information System Architecture – Preadvising Compliance USA

| **Flusso dati** | **Descrizione** |
|---|---|
| Flusso dati 1 | ce-dichiarato-builder pubblica il tracciato unico con i tre campi sul topic preadvising.pre-enrichment (adeguamento a carico del team applicativo). |
| Flusso dati 2 | producer-sew-sped legge da sew_spedizioni_work i preavvisi di portali e web service, comprese le colonne zonos_accountkey e zonos_productid (solo con la property compliance-usa.lettura-zonos.abilitata attiva), e toglie gli spazi di riempimento a destra; l'Account Key va sul collo, la regola con cui il Product ID della riga si riporta sugli articoli è da confermare. |
| Flusso dati 3 | producer-sew-sped pubblica il tracciato unico con i campi valorizzati sul topic preadvising.pre-enrichment. |
| Flusso dati 4 | ce-dichiarato-validatore consuma il tracciato da preadvising.pre-enrichment e lo valida con le regole esistenti, senza verifiche sui nuovi campi. |
| Flusso dati 5 | ce-dichiarato-validatore salva il preavviso, con i tre campi, nella collection MongoDB dichiarato_events. |
| Flusso dati 6 | ce-dichiarato-validatore pubblica il tracciato validato, con i tre campi, sul topic preadvising.enrichment. |
| Flusso dati 7 | ce-dichiarato-orchestratore consuma il tracciato da preadvising.enrichment (ingresso ed esiti delle lavorazioni). |
| Flusso dati 8 | ce-dichiarato-orchestratore salva il preavviso e le lavorazioni, con i tre campi, nelle collection MongoDB dichiarato_events ed enrichment_events. |
| Flusso dati 9 | ce-dichiarato-orchestratore invia il tracciato a ce-dichiarato-ldv tramite il topic preadvising.enrichment.ldv (lavorazione ldv, flussi SDA IS, IF, IE e portali). |
| Flusso dati 10 | ce-dichiarato-ldv, nel processo normale, verifica le spedizioni soggette e pubblica su preadvising.enrichment il tracciato con i tre campi invariati e l'esito: OK, oppure KO con il primo errore fra 1320…1323. |
| Flusso dati 11 | ce-dichiarato-orchestratore invia il tracciato alle lavorazioni dei flussi PDB (preadvising.enrichment.pdb verso ce-dichiarato-ldv-pdb, preadvising.enrichment.bepsync verso ce-dichiarato-ldv-pdb-sync) e ne fonde gli esiti escludendo i tre campi dal merge (campi-esclusi). |
| Flusso dati 12 | In caso di scarto, ce-dichiarato-orchestratore pubblica sul topic preadvising.evensource l'evento PREADVISING_PARZIALE_E_BLOCCATO con la mappa degli errori (es. 1320). |
| Flusso dati 13 | ce-dichiarato-orchestratore pubblica il tracciato completato, con i tre campi, sul topic preadvising.completed. |
| Flusso dati 14 | ce-dichiarato-smistatore consuma il tracciato da preadvising.completed. |
| Flusso dati 15 | ce-dichiarato-smistatore pubblica il tracciato sui topic preadvising.completed.sda e preadvising.completed.poste, con i campi solo se valorizzati; il tracciato verso i palmari resta invariato. |
| Flusso dati 16 | consumer-sew_sped consuma il tracciato da preadvising.completed.sda (topic da confermare sulle properties d'ambiente). |
| Flusso dati 17 | consumer-sew_sped scrive Account Key (dal collo) e Product ID (dagli articoli, regola di valorizzazione sulla riga da confermare) nelle colonne zonos_accountkey e zonos_productid delle tabelle Informix sew_spedizioni_work e cli_dati_stampa_tf, solo quando valorizzati; il Declaration ID non si scrive. Senza i campi lo statement resta quello di oggi. |
| Flusso dati 18 | ce-dichiarato-bff legge il preavviso, con i tre campi, da dichiarato_events per le API di dettaglio e ricerca, e lo risottomette su un topic della catena senza perderli. |
| Flusso dati 19 | ce-dichiarato-validatore pubblica gli eventi di stato del preavviso, che contengono il tracciato con i tre campi, sul topic preadvising.evensource. |
| Flusso dati 20 | ce-dichiarato-ldv-pdb pubblica la richiesta di creazione LDV sul topic BEP del canale (PACCHI.MEDIATION.BEP.INVIOFILEREQUEST, …INVIOSYSTEMREQUEST, …RICHMASSIVAREQUEST, …INVIOEASYREQUEST) con accountKey in testata (primo zonos_account_key valorizzato fra i colli) e productId sugli articoli (waybills[].data.declared.items[].productId), solo se valorizzati; senza i campi la richiesta resta quella di oggi. |
| Flusso dati 21 | BEP verifica i campi (spedizioni di merce verso gli USA) e pubblica l'esito sul topic di risposta del canale (PACCHI.BEP.MEDIATION.<canale>RESPONSE), con gli errori 100/101 sui campi mancanti o non conformi; ce-dichiarato-ldv-pdb lo consuma. |
| Flusso dati 22 | ce-dichiarato-ldv-pdb rilegge il tracciato da dichiarato_events (lettura esistente, ora con i tre campi). |
| Flusso dati 23 | ce-dichiarato-ldv-pdb pubblica su preadvising.enrichment il tracciato con i tre campi e l'esito; un errore 100/101 sui nuovi campi diventa KO con descrizione BEP:<codice>-zonos_account_key: … o BEP:<codice>-zonos_product_id: …. |
| Flusso dati 24 | ce-dichiarato-ldv-pdb-sync invoca il servizio REST createWaybill di BEP con accountKey e productId, solo se valorizzati, e riceve in risposta l'esito, con gli errori 100/101. |
| Flusso dati 25 | ce-dichiarato-ldv-pdb-sync pubblica su preadvising.enrichment il tracciato con i tre campi e l'esito; un errore 100/101 diventa KO con descrizione PDB:<codice>-<testo BEP>. |
| Flusso dati 26 | ce-dichiarato-adapter consuma dal topic PACCHI.BEP.ALL.ANAG_LDV l'anagrafica LDV di PDB, con contract_accountKey (PARAM_CLASS ACCOUNT_KEY) e customsDeclaration_items[].productId (CUSTOMS_PRODUCT_ID). Già sviluppato. |
| Flusso dati 27 | ce-dichiarato-adapter pubblica su preadvising.pre-enrichment il tracciato unico con zonos_account_key sul collo e zonos_product_id sugli articoli, senza trasformazioni. Già sviluppato. |
| Flusso dati 28 | ce-dichiarato-adapter consuma dal topic PACCHI.PDW.TT.PREWEB il tracciato InvioPreWeb, con i nuovi campi DECLARATION_ID, ACCOUNT_KEY e PRODUCT_ID (Product ID di N articoli in una sola stringa, separati dal carattere barra verticale). Sviluppato secondo il nuovo ICD del cliente. |
| Flusso dati 29 | ce-dichiarato-adapter pubblica su preadvising.pre-enrichment il tracciato unico con zonos_account_key e zonos_declaration_id sul collo e zonos_product_id sugli articoli; la stringa PRODUCT_ID si divide sul carattere barra verticale e ogni Product ID va su un articolo, nello stesso ordine. Sviluppato. |
| Flusso dati 30 | consumer-sew_sped_poste consuma il tracciato da preadvising.completed.poste (topic da confermare sulle properties d'ambiente). |
| Flusso dati 31 | consumer-sew_sped_poste scrive l'Account Key (dal collo) nella colonna zonos_accountkey della tabella Informix sew_spedizioni_poste_extender e il Product ID nella colonna zonos_productid di ogni riga articolo delle tabelle Informix sew_spedizioni_poste_inter e prtn_articolo, con il valore dell'articolo, solo quando valorizzati; il Declaration ID non si scrive. |

Tabella 2: Information System Architecture – Flussi dati

# Architettura Tecnica

## Application Technical Architecture

Tutti i componenti sono esistenti. I microservizi ce- seguono lo stack standard del preadvising: Java 17 e Spring Boot 3, deploy su OpenShift con chart Helm, integrazione via Kafka e persistenza su MongoDB. sda-ldv-preadv-consumer è un'applicazione Java 8 con client Kafka e accesso JDBC a Informix, fuori da OpenShift. Le nuove verifiche e letture sono governate da configurazione, spenta di default: compliance-usa (variabili COMPLIANCE_USA_*) in ce-dichiarato-ldv, compliance-usa.lettura-zonos.abilitata in producer-sew-sped. Volumi e frequenze non cambiano rispetto all'esistente: i messaggi crescono al massimo di 65 caratteri per collo (Account Key e Declaration ID) e 255 per articolo (Product ID).

| **Pacchetto Applicativo** | **Software** | **Versione** | **Layer Applicativo** | **Applicativo nuovo o esistente** |
|---|---|---|---|---|
| ce-dichiarato-validatore | Microservizio Java 17 / Spring Boot 3 | N/A | Application | Esistente |
| ce-dichiarato-orchestratore | Microservizio Java 17 / Spring Boot 3.5.14 | N/A | Application | Esistente |
| ce-dichiarato-ldv | Microservizio Java 17 / Spring Boot 3 | N/A | Application | Esistente |
| ce-dichiarato-smistatore | Microservizio Java 17 / Spring Boot 3.5.14 | N/A | Application | Esistente |
| ce-dichiarato-bff | Microservizio Java 17 / Spring Boot 3 | N/A | Application | Esistente |
| ce-dichiarato-ldv-pdb | Microservizio Java 17 / Spring Boot 3 | N/A | Application | Esistente |
| ce-dichiarato-ldv-pdb-sync | Microservizio Java 17 / Spring Boot 3 | N/A | Application | Esistente |
| ce-dichiarato-adapter | Microservizio Java 17 / Spring Boot 3 | N/A | Application | Esistente |
| PACCHI.BEP.ALL.ANAG_LDV, PACCHI.PDW.TT.PREWEB | Topic Kafka | N/A | Integration | Esistente |
| PACCHI.MEDIATION.BEP.*REQUEST, PACCHI.BEP.MEDIATION.*RESPONSE | Topic Kafka | N/A | Integration | Esistente |
| sda-ldv-preadv-consumer – consumer-sew_sped | Applicazione Java 8, client Kafka 2.2, JDBC Informix | N/A | Application | Esistente |
| poste-ldv-preadv-consumer – consumer-sew_sped_poste | Applicazione Java, client Kafka, JDBC Informix | N/A | Application | Esistente |
| sda-ldv-preadv-consumer – producer-sew-sped | Batch Java 8, client Kafka, JDBC Informix | N/A | Application | Esistente |
| preadvising.pre-enrichment | Topic Kafka | N/A | Integration | Esistente |
| preadvising.enrichment | Topic Kafka | N/A | Integration | Esistente |
| preadvising.enrichment.ldv | Topic Kafka | N/A | Integration | Esistente |
| preadvising.enrichment.pdb, preadvising.enrichment.bepsync | Topic Kafka | N/A | Integration | Esistente |
| preadvising.evensource | Topic Kafka | N/A | Integration | Esistente |
| preadvising.completed | Topic Kafka | N/A | Integration | Esistente |
| preadvising.completed.sda, preadvising.completed.poste | Topic Kafka | N/A | Integration | Esistente |
| MongoDB preadvising (collection dichiarato_events, enrichment_events) | MongoDB | N/A | Data | Esistente |
| sew_spedizioni_work, cli_dati_stampa_tf | Tabelle Informix SDA | N/A | Data | Esistente |
| sew_spedizioni_poste_extender | Tabella Informix Poste | N/A | Data | Esistente |
| sew_spedizioni_poste_inter, prtn_articolo | Tabelle Informix Poste | N/A | Data | Esistente |

Tabella 3: Preadvising Compliance USA – dettaglio applicativi

| **Flusso dati** | **Protocollo** | **Origine** | **Destinazione** | **Tipologia** | **Frequenza** | **Frequenza di picco** | **Dimensione media dei messaggi** | **Dimensione massima dei messaggi** | **Flusso nuovo o esist.** |
|---|---|---|---|---|---|---|---|---|---|
| Flusso 1 | Kafka | ce-dichiarato-builder | Topic preadvising.pre-enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 2 | JDBC | producer-sew-sped | Informix, tabella sew_spedizioni_work (colonne zonos_accountkey, zonos_productid) | Sincrona |  |  |  |  | Esistente |
| Flusso 3 | Kafka | producer-sew-sped | Topic preadvising.pre-enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 4 | Kafka | Topic preadvising.pre-enrichment | ce-dichiarato-validatore | Asincrona |  |  |  |  | Esistente |
| Flusso 5 | MongoDB | ce-dichiarato-validatore | Collection dichiarato_events | Sincrona |  |  |  |  | Esistente |
| Flusso 6 | Kafka | ce-dichiarato-validatore | Topic preadvising.enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 7 | Kafka | Topic preadvising.enrichment | ce-dichiarato-orchestratore | Asincrona |  |  |  |  | Esistente |
| Flusso 8 | MongoDB | ce-dichiarato-orchestratore | Collection dichiarato_events, enrichment_events | Sincrona |  |  |  |  | Esistente |
| Flusso 9 | Kafka | ce-dichiarato-orchestratore | ce-dichiarato-ldv, tramite il topic preadvising.enrichment.ldv | Asincrona |  |  |  |  | Esistente |
| Flusso 10 | Kafka | ce-dichiarato-ldv | Topic preadvising.enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 11 | Kafka | ce-dichiarato-orchestratore | ce-dichiarato-ldv-pdb, ce-dichiarato-ldv-pdb-sync, tramite i topic preadvising.enrichment.pdb e preadvising.enrichment.bepsync | Asincrona |  |  |  |  | Esistente |
| Flusso 12 | Kafka | ce-dichiarato-orchestratore | Topic preadvising.evensource | Asincrona |  |  |  |  | Esistente |
| Flusso 13 | Kafka | ce-dichiarato-orchestratore | Topic preadvising.completed | Asincrona |  |  |  |  | Esistente |
| Flusso 14 | Kafka | Topic preadvising.completed | ce-dichiarato-smistatore | Asincrona |  |  |  |  | Esistente |
| Flusso 15 | Kafka | ce-dichiarato-smistatore | Topic preadvising.completed.sda, preadvising.completed.poste | Asincrona |  |  |  |  | Esistente |
| Flusso 16 | Kafka | Topic preadvising.completed.sda | consumer-sew_sped | Asincrona |  |  |  |  | Esistente |
| Flusso 17 | JDBC | consumer-sew_sped | Informix, tabelle sew_spedizioni_work, cli_dati_stampa_tf | Sincrona |  |  |  |  | Esistente |
| Flusso 18 | MongoDB | ce-dichiarato-bff | Collection dichiarato_events | Sincrona |  |  |  |  | Esistente |
| Flusso 19 | Kafka | ce-dichiarato-validatore | Topic preadvising.evensource | Asincrona |  |  |  |  | Esistente |
| Flusso 20 | Kafka | ce-dichiarato-ldv-pdb | Topic PACCHI.MEDIATION.BEP.<canale>REQUEST | Asincrona |  |  |  |  | Esistente |
| Flusso 21 | Kafka | BEP, topic PACCHI.BEP.MEDIATION.<canale>RESPONSE | ce-dichiarato-ldv-pdb | Asincrona |  |  |  |  | Esistente |
| Flusso 22 | MongoDB | ce-dichiarato-ldv-pdb | Collection dichiarato_events | Sincrona |  |  |  |  | Esistente |
| Flusso 23 | Kafka | ce-dichiarato-ldv-pdb | Topic preadvising.enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 24 | https (REST/JSON) | ce-dichiarato-ldv-pdb-sync | BEP, servizio createWaybill | Sincrona |  |  |  |  | Esistente |
| Flusso 25 | Kafka | ce-dichiarato-ldv-pdb-sync | Topic preadvising.enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 26 | Kafka | Topic PACCHI.BEP.ALL.ANAG_LDV | ce-dichiarato-adapter | Asincrona |  |  |  |  | Esistente |
| Flusso 27 | Kafka | ce-dichiarato-adapter | Topic preadvising.pre-enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 28 | Kafka | Topic PACCHI.PDW.TT.PREWEB | ce-dichiarato-adapter | Asincrona |  |  |  |  | Esistente |
| Flusso 29 | Kafka | ce-dichiarato-adapter | Topic preadvising.pre-enrichment | Asincrona |  |  |  |  | Esistente |
| Flusso 30 | Kafka | Topic preadvising.completed.poste | consumer-sew_sped_poste | Asincrona |  |  |  |  | Esistente |
| Flusso 31 | JDBC | consumer-sew_sped_poste | Informix, tabelle sew_spedizioni_poste_extender, sew_spedizioni_poste_inter, prtn_articolo | Sincrona |  |  |  |  | Esistente |

Tabella 4: Preadvising Compliance USA – dettaglio flussi

# Scheda HW

L'iniziativa non richiede nuove risorse: nessun nuovo microservizio, server, mainframe, HW periferico o risorsa cloud IaaS. I microservizi modificati restano nel namespace esistente corriere-espresso-preadvising con il dimensionamento attuale. L'unico impatto sul dato sono le colonne Informix zonos_accountkey e zonos_productid su sew_spedizioni_work e cli_dati_stampa_tf, zonos_accountkey su sew_spedizioni_poste_extender e zonos_productid su sew_spedizioni_poste_inter e prtn_articolo, senza colonna per il Declaration ID. La DDL va eseguita prima che una qualunque fonte invii i campi (builder, adapter per PDB e PDW, producer SEW): sulle tabelle SDA e su sew_spedizioni_poste_extender risulta già eseguita dal DBA, su sew_spedizioni_poste_inter e prtn_articolo va eseguita, o confermata, dal DBA prima del rilascio di consumer-sew_sped_poste; i tipi delle colonne vanno riportati dalla DDL eseguita.

## Risorse on Prem

| **(AP/PK)** | **Ambiente** | **Server Fisico/Virtuale** | **Layer** | **Tipologia** | **Data Center** | **Cluster** | **RAM** | **Storage** | **CPU** | **Core** | **SO** | **SW** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Informix SDA / sew_spedizioni_work, cli_dati_stampa_tf | Sviluppo, Collaudo, Produzione | Esistente | Data | Database Informix | N/A | N/A | Nessuna variazione | Incremento stimato: fino a circa 307 byte per riga (52 + 255 caratteri, zonos_accountkey e zonos_productid) | Nessuna variazione | Nessuna variazione | N/A | Informix |
| Informix Poste / sew_spedizioni_poste_extender | Sviluppo, Collaudo, Produzione | Esistente | Data | Database Informix | N/A | N/A | Nessuna variazione | Incremento stimato: fino a circa 52 byte per riga (zonos_accountkey) | Nessuna variazione | Nessuna variazione | N/A | Informix |
| Informix Poste / sew_spedizioni_poste_inter, prtn_articolo | Sviluppo, Collaudo, Produzione | Esistente | Data | Database Informix | N/A | N/A | Nessuna variazione | Incremento stimato: fino a circa 255 byte per riga articolo (zonos_productid) | Nessuna variazione | Nessuna variazione | N/A | Informix |
| AP-00988 / sda-ldv-preadv-consumer (PK-03089) | Sviluppo, Collaudo, Produzione | Esistente | Application | Applicazione Java 8 | N/A | N/A | Nessuna variazione | Nessuna variazione | Nessuna variazione | Nessuna variazione | N/A | Java 8 |
| AP-00988 / poste-ldv-preadv-consumer (PK-03089) | Sviluppo, Collaudo, Produzione | Esistente | Application | Applicazione Java | N/A | N/A | Nessuna variazione | Nessuna variazione | Nessuna variazione | Nessuna variazione | N/A | Java |

Tabella 5: Risorse on Prem (HW dedicato o Private Cloud)

| **Componente** | **Ambiente** | **MIPS** | **Tipologia elaborazione** | **Capacità di storage** | **Storage Tape** |
|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 6: Mainframe

| **Tipologia** | **Marca** | **Modello** | **Caratteristica tecnica 1** | **Caratteristica tecnica 2** | **Caratteristica tecnica 3** | **Caratteristica tecnica 4** |
|---|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 7: HW Periferico

### Openshift

| **(AP/PK)** | **Ambiente** | **Nome Cluster** | **Tipologia cluster** | **Namespace** | **Gen** | **Request Core (millicore)** | **Request Ram (MB)** | **Limit Core (core)** | **Limit Ram (MB)** | **Pod** | **BlobStorage (GB)** |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 8: Openshift on Prem

## Risorse Cloud

| **(AP/PK)** | **Ambiente** | **Risorsa** | **Tipologia** | **Cloud Provider** | **Region** | **Resource Group** | **FQDN Front Door** | **FQDN Backend** | **RAM** | **Storage** | **CPU** | **Core** | **SO** | **SW** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 9: Risorse Cloud IaaS

### Openshift

| **(AP/PK)** | **Ambiente** | **Nome Cluster** | **Tipologia cluster** | **Namespace** | **Gen** | **Request Core (millicore)** | **Request Ram (MB)** | **Limit Core (core)** | **Limit Ram (MB)** | **Pod** | **BlobStorage (GB)** |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile | Non applicabile |

Tabella 10: Openshift Cloud

# Allegati

| **Codice Documento** | **Nome** |
|---|---|
| Non applicabile | Non applicabile |
