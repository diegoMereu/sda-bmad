---
tipo: sf
titolo: "146073 - Compliance USA Entry Type 13 — nuovi campi e controlli sul preadvising"
codice_iniziativa: "146073"
prj: null
ticket: null
compilato_da: "GDL ACN"
verificato_da: ""
approvato_da: ""
versione: "0.4"
distribuito_a: "DTO/IT/BASSPDCB/IT AS COR ESPR"
revisioni:
  - {data: "25/11/2026", versione: "0.1", stato: "Bozza", descrizione: "Prima emissione, fase 1", autore: "ACN"}
  - {data: "25/11/2026", versione: "0.2", stato: "Bozza", descrizione: "Figura 1, allegati allineati al DP (HLD, descrizione, ICD, DDL, schemi drawio)", autore: "ACN"}
  - {data: "26/11/2026", versione: "0.3", stato: "Bozza", descrizione: "Tolti la sezione Riferimenti e vincoli, assunzioni ed esclusioni: resta il solo Open Point sui flussi PDB (informazioni non ancora ricevute); builder non più indicato fuori perimetro", autore: "ACN"}
  - {data: "01/12/2026", versione: "0.4", stato: "Bozza", descrizione: "Nuova sezione Invio verso BEP (ICD BEP canale file v2.6 e web service v2.2, errori 100/101); verifica sui flussi PDB a carico di BEP, Open Point 1 riformulato; Account Key e Declaration ID sul collo; ce-dichiarato-ldv-pdb e ce-dichiarato-ldv-pdb-sync fra i sistemi impattati; ICD BEP negli allegati", autore: "ACN"}
---

# Introduzione

## Scopo

Il presente documento contiene l'analisi degli impatti funzionali relativi all'Iniziativa "146073 - Compliance USA Entry Type 13 — nuovi campi e controlli sul preadvising". Il documento copre la fase 1 dell'iniziativa (dati di accettazione) e l'invio dei nuovi campi a BEP, anticipato dalla fase 2; la lavorazione Zonos della fase 2 sarà oggetto di una revisione successiva.

## Definizione, Acronimi e Abbreviazioni

| Sigla | Significato esteso |
|---|---|
| BEP | Back End Pacchi |
| CE | Corriere Espresso |
| DBA | Database Administrator |
| DDL | Data Definition Language, istruzioni di modifica della struttura delle tabelle |
| DTO | Data Transfer Object, struttura del messaggio scambiato fra i microservizi |
| HLD | High Level Design |
| ICD | Interface Control Document |
| LDV | Lettera di Vettura |
| ms | Microservizio |
| PDB | Poste Delivery Business (canali `PDB_*`, `EUD_*`, PDW, ILP) |
| SEW | Tabelle Informix dei preavvisi SDA e Poste (`sew_spedizioni_work`, `sew_spedizioni_poste`) |
| USA | Stati Uniti d'America |

## Vincoli, Assunzioni, Esclusioni ed Open Point

| Id | Tipo | Descrizione | Riferimento |
|---|---|---|---|
| 1 | Open Point | Flussi PDW e ILP e tabelle SEW Poste: non sono ancora state ricevute le informazioni necessarie (nomi e livello di Account Key e Product ID nei messaggi sorgente PDW e ILP, se ancora pertinenti; dettagli del consumer `sew_spedizioni_poste`). Per l'acquisizione da BEP (canale PDB su ANAG_LDV) i nomi sono già noti, `contract_accountKey` e `customsDeclaration_items[].productId`. L'adeguamento di `ce-dichiarato-adapter` e del consumer `sew_spedizioni_poste` è rimandato a una seconda tranche della fase 1. | Acquisizione; Storicizzazione nelle SEW; Poste |
| 2 | Vincolo | La verifica Compliance USA sui canali PDB (`PDB_*`, `EUD_*`) è a carico di BEP, con gli errori 100 e 101 degli ICD BEP aggiornati. La catena di preadvising non applica regole di compliance a questi canali: propaga i campi e li invia a BEP. | Verifica Compliance USA; Invio verso BEP |

# Obiettivo dell'iniziativa

La normativa doganale USA Entry Type 13 richiede che le spedizioni verso gli Stati Uniti contenenti merce siano accompagnate da dati identificativi che consentono il calcolo e il pagamento anticipato di dazi e oneri attraverso la piattaforma Zonos. Per rispettarla, i preavvisi dei clienti devono portare un identificativo di account per la spedizione e un identificativo di prodotto per ciascun articolo, e la catena di preadvising deve verificarne la presenza e conservarli fino ai sistemi di destinazione.

L'iniziativa si articola in due fasi. Nella fase 1 (dati di accettazione), oggetto del presente documento, il preavviso porta i nuovi dati, che vengono verificati e propagati lungo la catena fino alle tabelle SEW. Nella fase 2 (lavorazione Zonos) la catena invocherà il microservizio comune verso Zonos per ottenere Declaration ID, dazi e fee.

Gli obiettivi della fase 1 sono:

- acquisire nel tracciato unico l'Account Key (uno per spedizione) e il Product ID (uno per articolo), e predisporre il Declaration ID;
- verificare presenza e lunghezza dei due campi sulle spedizioni soggette, scartando il preavviso con un errore che indica il campo e, per il Product ID, l'articolo;
- propagare i campi senza alterazioni attraverso validazione, orchestrazione e smistamento, mantenendo la loro cardinalità;
- renderli disponibili nella persistenza, negli eventi di stato e nelle API di consultazione;
- storicizzarli nelle tabelle SEW;
- inviarli a BEP nella richiesta di creazione della LDV dei flussi PDB, dove BEP ne verifica obbligatorietà e formato;
- non alterare il comportamento per le spedizioni non soggette e per i preavvisi che non portano i nuovi campi.

# Soluzione

La soluzione descritta di seguito tratta i seguenti temi:

- i nuovi dati del tracciato unico;
- l'acquisizione dei campi nella catena;
- la validazione e la propagazione dei campi nella catena;
- la verifica Compliance USA in fase di associazione della LDV;
- l'invio verso BEP dei flussi PDB;
- lo smistamento verso i sistemi di destinazione;
- il tracciamento, la persistenza e la consultazione;
- la storicizzazione nelle tabelle SEW.

La soluzione è riportata nella figura successiva e nell'allegato 5.

![Figura 1: Catena di preadvising e punti di intervento della fase 1](fig-1-architettura.png)

La figura mostra la catena di preadvising: i sistemi di acquisizione pubblicano il tracciato unico su `preadvising.pre-enrichment`; `ce-dichiarato-validatore` lo valida e lo pubblica su `preadvising.enrichment`; `ce-dichiarato-orchestratore` lo invia alle lavorazioni, fra cui `ce-dichiarato-ldv` che associa la LDV ed esegue la verifica Compliance USA, e a lavorazioni completate lo pubblica su `preadvising.completed`; `ce-dichiarato-smistatore` lo inoltra verso Poste e SDA, dove i consumer lo storicizzano nelle tabelle SEW. Gli stati vengono pubblicati su `preadvising.evensource`, letto dall'event store e dal monitoraggio.

## Dati dell'iniziativa

### Nuovi campi del tracciato unico

I nuovi campi vengono aggiunti al tracciato unico con i nomi seguenti. Sono opzionali: un preavviso che non li contiene viene lavorato come oggi.

| Campo | Posizione nel tracciato | Cardinalità | Lunghezza | Fase |
|---|---|---|---|---|
| `zonos_account_key` | collo (`spedizione[].collo[]`) | una per LDV, ripetuta sui colli della spedizione | 52 caratteri | 1 |
| `zonos_product_id` | articolo (`spedizione[].collo[].articolo[]`) | uno per articolo | da 1 a 255 caratteri | 1 |
| `zonos_declaration_id` | collo (`spedizione[].collo[]`) | una per LDV | 13 caratteri | predisposto in fase 1, valorizzato in fase 2 |

Tabella 1: Nuovi campi del tracciato unico

Esempio, con valori fittizi:

```json
{
  "spedizione": [{
    "collo": [{
      "zonos_account_key": "credential_live_00000000-0000-0000-0000-000000000001",
      "articolo": [
        { "posizione": "1", "codice_taric": "6109100010", "zonos_product_id": "PRD-TEST-0001" },
        { "posizione": "2", "codice_taric": "6203420000", "zonos_product_id": "PRD-TEST-0002" }
      ]
    }]
  }]
}
```

I servizi di preadvising non richiedono nuovamente i campi e non ne modificano il valore. Il Product ID resta legato al proprio articolo anche in presenza di più colli, di più articoli, di nuovi tentativi e di risottomissioni.

## Acquisizione

### Canali a file

I canali a file (InvioFile, InvioSystem, InvioEasy) sono acquisiti da `ce-dichiarato-builder`, che pubblica i campi su `preadvising.pre-enrichment`.

### Portali e web service

I preavvisi dei portali (MYSDA, INVIO_WEB) e del web service (SDA_WS) vengono scritti dai portali nelle tabelle SEW SDA e da lì inviati alla catena da un processo periodico (`producer-sew-sped`). Il processo viene adeguato per leggere `zonos_account_key` e `zonos_declaration_id` dalla tabella `sew_spedizioni_work` e inviarli nel tracciato unico solo se valorizzati, senza gli spazi di riempimento delle colonne Informix; un valore vuoto o di soli spazi equivale a campo assente.

N.B. L'Account Key arriva alla catena solo se i portali la scrivono nella tabella. Il Product ID non viene inviato, perché le tabelle sorgente hanno una riga per LDV e non contengono gli articoli.

### Canali PDB, PDW e ILP

L'adeguamento di `ce-dichiarato-adapter`, che acquisisce i preavvisi di PDB, PDW e ILP, è rimandato a una seconda tranche della fase 1, in attesa dei nomi dei campi nei messaggi sorgente (Open Point 1). Si prevede che l'adapter riporti l'Account Key sulla spedizione e ogni Product ID sul proprio articolo, senza trasformazioni.

Ulteriori dettagli: il processo periodico è il modulo `producer-sew-sped` del repository `sda-ldv-preadv-consumer`; legge la tabella `sew_spedizioni_work` di Informix SDA e pubblica il tracciato unico sul topic di ingresso della catena.

## Validazione e propagazione

### Validazione del preavviso

`ce-dichiarato-validatore` riceve il tracciato unico da `preadvising.pre-enrichment` e lo valida con le regole esistenti. Con l'iniziativa il validatore riconosce i tre nuovi campi e li propaga, identici e nella loro posizione, verso `preadvising.enrichment`, verso gli eventi di stato e verso la persistenza del preavviso. Senza questo adeguamento i campi andrebbero persi, perché il validatore ripubblica solo i campi che conosce.

Il validatore non esegue controlli sui nuovi campi, su nessun canale: la verifica Compliance USA avviene in fase di associazione della LDV, dove il codice prodotto della spedizione è sicuramente determinato (sezione Verifica Compliance USA). Le regole di validazione esistenti non cambiano e non vengono aggiunti vincoli di lunghezza, che scarterebbero anche spedizioni non soggette.

### Orchestrazione

`ce-dichiarato-orchestratore` salva il preavviso validato, lo invia alle lavorazioni previste per il canale e ne fonde i risultati. I nuovi campi vengono conservati in tutti i passaggi: salvataggio, invio alle lavorazioni, fusione dei risultati, nuovi tentativi, completamento e scarto. Le lavorazioni non possono sovrascrivere i nuovi campi: nella fusione dei risultati prevalgono i valori ricevuti dal validatore, così da non perderli quando una lavorazione restituisce il tracciato senza di essi. A lavorazioni completate il preavviso viene pubblicato su `preadvising.completed` con i nuovi campi.

Ulteriori dettagli: i ms `ce-dichiarato-validatore` e `ce-dichiarato-orchestratore`, namespace OpenShift `corriere-espresso-preadvising`. Il validatore legge `preadvising.pre-enrichment` e scrive `preadvising.enrichment` e `preadvising.evensource`; l'orchestratore legge `preadvising.enrichment`, scrive i topic delle lavorazioni (fra cui `preadvising.enrichment.ldv`), `preadvising.completed` e `preadvising.evensource`.

## Verifica Compliance USA

### Punto della verifica

La verifica viene eseguita da `ce-dichiarato-ldv`, la lavorazione che assegna o genera la LDV dei preavvisi SDA, dopo l'associazione della LDV e prima degli altri controlli di business (tipo di azzeramento, contrassegno, consegna, filiale). In quel punto il codice prodotto della spedizione è determinato dalle regole di prodotto sulla LDV, sia per i preavvisi con LDV fornita dal cliente (InvioSystem) sia per quelli con LDV generata (InvioFile, InvioEasy). In ingresso al validatore, invece, i flussi SDA non portano il codice prodotto in modo affidabile.

La verifica non si applica:

- ai preavvisi dei portali e del web service, lavorati da `ce-dichiarato-ldv` con il processo semplificato;
- ai flussi PDB (`PDB_*`, `EUD_*`), che non passano da `ce-dichiarato-ldv`: per questi la verifica la fa BEP alla creazione della LDV, con gli errori 100 e 101 (Vincolo 2, sezione Invio verso BEP).

### Spedizioni soggette

La verifica considera ogni spedizione del preavviso. Una spedizione è soggetta se valgono tutte le condizioni seguenti.

| Condizione | Regola |
|---|---|
| Merce | `tipo_merce` diverso da `D` (documenti); un `tipo_merce` assente vale come merce |
| Destinatario USA | `codice_nazione_iso_2` del destinatario uguale a `US`, oppure `codice_nazione` uguale a `US` o `USA` |
| Prodotto interessato | `codice_prodotto` oppure `id_servizio` fra i prodotti 456, 457 (EXPORT BOX), 458, 459 (EXPORT BOX PCIM), 515, 516 (CRONO INTERNAZIONALE) |

Tabella 2: Condizioni di assoggettamento

I confronti non distinguono maiuscole e minuscole e ignorano gli spazi iniziali e finali dei campi di riconoscimento. L'elenco dei prodotti è configurabile senza modifiche al software ed è da confermare. La verifica è attivabile da configurazione e resta disattivata finché i sistemi di acquisizione non pubblicano i nuovi campi: da disattivata, nessuna spedizione è soggetta e i campi vengono comunque propagati.

### Controlli ed errori

Sulle spedizioni soggette vengono controllate solo presenza e lunghezza dei due campi, sul valore così come ricevuto, senza ricerche in anagrafica né chiamate a Zonos. Un campo vuoto o di soli spazi vale come mancante.

| Codice | Controllo | Descrizione dell'errore |
|---|---|---|
| 1320 | `zonos_account_key` mancante | `zonos_account_key: Campo obbligatorio mancante` |
| 1321 | `zonos_account_key` di lunghezza diversa da 52 caratteri | `zonos_account_key: lunghezza non valida (attesi 52 caratteri)` |
| 1322 | `zonos_product_id` mancante su un articolo | `zonos_product_id: Campo obbligatorio mancante (collo <n> articolo <posizione>)` |
| 1323 | `zonos_product_id` più lungo di 255 caratteri | `zonos_product_id: lunghezza non valida, attesi 1-255 caratteri (collo <n> articolo <posizione>)` |

Tabella 3: Errori della verifica Compliance USA

Il nome del campo precede sempre i due punti, perché la console di monitoraggio legge così il campo in errore. Per il Product ID la descrizione indica il collo (numero d'ordine, da 1) e la posizione dell'articolo (se assente, il numero d'ordine dell'articolo preceduto da `#`); più articoli con lo stesso errore vengono elencati nella stessa descrizione, separati da punto e virgola, per esempio `(collo 1 articolo 2; collo 2 articolo #1)`. Le descrizioni non riportano mai i valori dei campi.

### Esiti

| Esito/Stato | Descrizione |
|---|---|
| Spedizione non soggetta | Nessun controllo; il preavviso prosegue e i campi presenti vengono propagati |
| Spedizione soggetta, campi corretti | Il preavviso prosegue con gli altri controlli di `ce-dichiarato-ldv` |
| Spedizione soggetta, campi errati | Il preavviso viene scartato con l'errore della Tabella 3; i controlli successivi non vengono eseguiti. L'orchestratore registra l'errore e pubblica lo stato `PREADVISING_PARZIALE_E_BLOCCATO` con codice e descrizione dell'errore, come per gli altri scarti delle lavorazioni |
| Verifica disattivata | Nessun controllo, campi propagati |

Tabella 4: Esiti della verifica

Ulteriori dettagli: il ms `ce-dichiarato-ldv`, namespace OpenShift `corriere-espresso-preadvising`, legge `preadvising.enrichment.ldv` e scrive l'esito della lavorazione, con i nuovi campi, su `preadvising.enrichment`.

## Invio verso BEP

### Servizi e canali

Per i flussi PDB la LDV viene creata da BEP. Due lavorazioni dell'orchestratore costruiscono la richiesta di creazione e ne ricevono l'esito:

| Lavorazione | Canali | Interfaccia BEP | ICD |
|---|---|---|---|
| `ce-dichiarato-ldv-pdb` | `PDB_*` (InvioFile, InvioSystem, InvioEasy, Stampa Massiva), `EUD_INVIOSYSTEM` | richiesta su topic Kafka `PACCHI.MEDIATION.BEP.<canale>REQUEST`, esito su `PACCHI.BEP.MEDIATION.<canale>RESPONSE` | Canale file Kafka, versione 2.6 |
| `ce-dichiarato-ldv-pdb-sync` | `EUD_INVIOFILE` (EURODIS) | servizio REST sincrono di creazione della lettera di vettura (`createWaybill`) | Canale web service REST/JSON, versione 2.2 |

Tabella 5: Lavorazioni verso BEP

Con l'iniziativa le due lavorazioni riconoscono i nuovi campi, li inviano a BEP e li conservano nel tracciato che restituiscono all'orchestratore su `preadvising.enrichment`.

### Campi inviati

| Campo del tracciato unico | Campo della richiesta BEP | Regola |
|---|---|---|
| `spedizione[].collo[].zonos_account_key` | `accountKey`, in testata | Il primo valore presente fra i colli della richiesta (anche nel caso andata e ritorno, inviato in un'unica richiesta); BEP lo riporta su tutte le LdV della richiesta |
| `spedizione[].collo[].articolo[].zonos_product_id` | `waybills[].data.declared[].items[].productId` | Sull'articolo della richiesta che corrisponde all'articolo del tracciato, senza trasformazioni |
| `spedizione[].collo[].zonos_declaration_id` | non inviato | Riservato alla fase 2 |

Tabella 6: Campi inviati a BEP

Un valore vuoto o di soli spazi vale come non valorizzato e non viene inviato. Una richiesta per una spedizione senza i nuovi campi resta identica a quella di oggi. Se i colli della stessa richiesta portano Account Key diverse, viene inviata la prima e la differenza viene segnalata nei log applicativi, senza riportare i valori. I valori dei nuovi campi non compaiono mai nei log.

Le lavorazioni non verificano obbligatorietà e formato: la verifica è di BEP (Vincolo 2). Per BEP i campi sono obbligatori per le spedizioni di merce verso gli USA, cioè con destinatario USA (`receiver.country` uguale a `USA1`) e codice contenuto diverso da `91` (documenti); l'`accountKey` ha il formato `credential_live_` seguito da un UUID (52 caratteri) e il `productId` è lungo al massimo 255 caratteri.

### Errori di BEP sui nuovi campi

BEP segnala i nuovi campi mancanti o non conformi con gli errori 100 e 101:

| Codice | Testo restituito da BEP |
|---|---|
| 100 | `Dati obbligatori mancanti: accountKey (obbligatorio per spedizioni merce verso USA)` |
| 100 | `Dati obbligatori mancanti: productId articolo <n> (obbligatorio per spedizioni merce verso USA)` |
| 101 | `Dati non conformi: accountKey (formato atteso credential_live_XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX)` |
| 101 | `Dati non conformi: productId articolo <n> (lunghezza massima 255 caratteri)` |

Tabella 7: Errori BEP sui nuovi campi

L'errore torna nel tracciato come esito `KO` della lavorazione e il preavviso viene scartato come per gli altri errori di BEP: l'orchestratore registra l'errore e pubblica lo stato `PREADVISING_PARZIALE_E_BLOCCATO`.

| Lavorazione | Descrizione dell'errore nel tracciato | Campo in errore in console |
|---|---|---|
| `ce-dichiarato-ldv-pdb` | `BEP:<codice>-<campo>: <testo BEP>`, con il campo ricondotto al nome del tracciato, per esempio `BEP:100-zonos_account_key: Dati obbligatori mancanti: accountKey (obbligatorio per spedizioni merce verso USA)` o `BEP:101-zonos_product_id: Dati non conformi: productId articolo 2 (lunghezza massima 255 caratteri)` | `zonos_account_key` o `zonos_product_id` |
| `ce-dichiarato-ldv-pdb-sync` | `PDB:<codice>-<testo BEP>`, come oggi per tutti gli errori di BEP, per esempio `PDB:100-Dati obbligatori mancanti: accountKey (obbligatorio per spedizioni merce verso USA)` | il testo prima dei due punti (`Dati obbligatori mancanti` o `Dati non conformi`); il nome del campo e l'articolo sono nella descrizione |

Tabella 8: Errori BEP nel tracciato

I nomi dei campi `costCenterCode` e `fileRecordOrder`, corretti nelle nuove versioni degli ICD, coincidono con quelli già inviati: non richiedono interventi.

Ulteriori dettagli: i ms `ce-dichiarato-ldv-pdb` e `ce-dichiarato-ldv-pdb-sync`, namespace OpenShift `corriere-espresso-preadvising`. `ce-dichiarato-ldv-pdb` legge `preadvising.enrichment.pdb`, scrive i topic di richiesta BEP del canale, legge i topic di esito e scrive `preadvising.enrichment`; `ce-dichiarato-ldv-pdb-sync` legge `preadvising.enrichment.bepsync`, invoca il servizio REST di BEP e scrive `preadvising.enrichment`.

## Smistamento

`ce-dichiarato-smistatore` legge il preavviso completato e lo inoltra su `preadvising.completed.poste` o su `preadvising.completed.sda` secondo il canale. I nuovi campi vengono inoltrati identici su entrambi i topic, ciascuno nella propria posizione; per i preavvisi che non li contengono il messaggio resta quello di oggi, senza le nuove chiavi. Il tracciato verso i palmari non riceve i nuovi campi.

Ulteriori dettagli: il ms `ce-dichiarato-smistatore`, namespace OpenShift `corriere-espresso-preadvising`, legge `preadvising.completed` e scrive `preadvising.completed.poste`, `preadvising.completed.sda` e il flusso verso i palmari, invariato.

## Tracciamento, persistenza e consultazione

### Eventi di stato

Gli eventi di stato pubblicati su `preadvising.evensource` contengono il preavviso completo e quindi, dopo l'adeguamento dei ms che li pubblicano, anche i nuovi campi. `ce-event-handler-event-store` li memorizza così come ricevuti, senza modifiche: conserva la cardinalità per articolo e resta compatibile con gli eventi già memorizzati, che non hanno i campi. La ricostruzione dello stato e il replay restituiscono i campi senza ulteriori interventi.

### Monitoraggio

`ce-event-handler-monitoring` trasforma gli eventi di stato in messaggi per la console di monitoraggio sul topic `PRE-ADV.MONITORAGGIO-CAMBIO-STATO`. I nuovi errori 1320-1323 arrivano alla console senza modifiche, con codice, campo in errore (il testo prima dei due punti) e descrizione. Il messaggio verso la console non contiene dati di spedizione e di articolo e non riceve i nuovi campi, salvo diversa richiesta.

### Persistenza e consultazione

Il preavviso viene salvato con i nuovi campi, con gli stessi nomi del tracciato. `ce-dichiarato-bff` restituisce i nuovi campi nelle API di dettaglio e di ricerca dei preavvisi e li conserva quando un preavviso viene risottomesso alla catena. Non sono previsti nuovi filtri di ricerca né modifiche al front-end.

Ulteriori dettagli: i ms `ce-event-handler-event-store`, `ce-event-handler-monitoring` e `ce-dichiarato-bff`, namespace OpenShift `corriere-espresso-preadvising`. L'event store e il monitoraggio leggono `preadvising.evensource`; il monitoraggio scrive `PRE-ADV.MONITORAGGIO-CAMBIO-STATO`.

## Storicizzazione nelle SEW

### Tabelle SDA

Il consumer `sew_spedizioni` legge i preavvisi SDA completati e li scrive nelle tabelle SEW su Informix SDA. Con l'iniziativa scrive `zonos_account_key` e `zonos_declaration_id` nella sola tabella `sew_spedizioni_work`. Le colonne vengono incluse nell'inserimento solo quando il campo arriva valorizzato; altrimenti l'istruzione resta quella di oggi e la colonna mantiene il valore di default (stringa vuota).

| Colonna | Tipo | Tabella |
|---|---|---|
| `zonos_account_key` | `char(52)`, default `''` | `sew_spedizioni_work` |
| `zonos_declaration_id` | `char(13)`, default `''` | `sew_spedizioni_work` |

Tabella 9: Nuove colonne lato SDA

Le colonne vengono aggiunte con istruzioni DDL eseguite dal DBA prima che i campi arrivino valorizzati; lo script è nell'allegato 4. Il Product ID non viene storicizzato lato SDA, perché il consumer non scrive una tabella articoli.

### Tabelle Poste

L'adeguamento del consumer `sew_spedizioni_poste` è rimandato alla seconda tranche della fase 1 (Open Point 1). Si prevede di scrivere Account Key e Declaration ID in `sew_spedizioni_poste` e il Product ID nella tabella degli articoli internazionali che il consumer già alimenta (`sew_spedizioni_poste_inter`), con le stesse colonne e la stessa regola di scrittura.

Ulteriori dettagli: il consumer `consumer-sew_sped` del repository `sda-ldv-preadv-consumer` legge `preadvising.completed.sda` e scrive `sew_spedizioni_work`; il consumer `consumer-sew_sped_poste` del repository `poste-ldv-preadv-consumer` legge `preadvising.completed.poste` e scrive le tabelle SEW Poste.

# Elenco Sistemi Impattati

| Sistema | Componente | Tipo intervento | Nuovo/Esistente |
|---|---|---|---|
| Catena preadvising | `ce-dichiarato-validatore` | Propagazione dei nuovi campi | Esistente |
| Catena preadvising | `ce-dichiarato-ldv` | Propagazione dei nuovi campi e verifica Compliance USA | Esistente |
| Catena preadvising | `ce-dichiarato-orchestratore` | Propagazione e protezione dei nuovi campi nella fusione delle lavorazioni | Esistente |
| Catena preadvising | `ce-dichiarato-smistatore` | Propagazione dei nuovi campi verso Poste e SDA | Esistente |
| Catena preadvising | `ce-dichiarato-bff` | Nuovi campi nelle API di consultazione e nella risottomissione | Esistente |
| Catena preadvising | `ce-event-handler-event-store` | Nessuna modifica al software, verifica di non regressione | Esistente |
| Catena preadvising | `ce-event-handler-monitoring` | Nessuna modifica al software, verifica di non regressione | Esistente |
| Catena preadvising | `ce-dichiarato-ldv-pdb` | Propagazione dei nuovi campi e invio a BEP (`accountKey`, `productId`) sul canale file Kafka; errori BEP 100/101 ricondotti ai nuovi campi | Esistente |
| Catena preadvising | `ce-dichiarato-ldv-pdb-sync` | Propagazione dei nuovi campi e invio a BEP (`accountKey`, `productId`) sul servizio REST di creazione LDV | Esistente |
| BEP | Creazione LDV (canale file e web service) | Verifica dei nuovi campi ed errori 100/101 (adeguamento a cura di BEP, ICD versioni 2.6 e 2.2) | Esistente |
| Catena preadvising | `ce-dichiarato-adapter` | Acquisizione dei campi da PDB, PDW e ILP (seconda tranche) | Esistente |
| SDA | `consumer-sew_sped` | Scrittura dei nuovi campi in `sew_spedizioni_work` | Esistente |
| SDA | `producer-sew-sped` | Invio dei nuovi campi da portali e web service | Esistente |
| Poste | `consumer-sew_sped_poste` | Scrittura dei nuovi campi nelle SEW Poste (seconda tranche) | Esistente |
| Informix SDA | `sew_spedizioni_work` | Nuove colonne (DDL) | Esistente |
| Informix Poste | `sew_spedizioni_poste`, `sew_spedizioni_poste_inter` | Nuove colonne (DDL, seconda tranche) | Esistente |

Tabella 10: Sistemi impattati

# Allegati

| ID Documento | Tipo Documento | Titolo e Contenuto | Allegato |
|---|---|---|---|
| 1 | HLD | HLD v.1 del 09/11/2026 "Dazi dati preadvising", fase 1 | HLD_146073_dati_preadvising_fase_1.xlsx |
| 2 | Descrizione | Descrizione generale dell'iniziativa Compliance USA Entry Type 13 | 20261116_descrizione_compliance_usa_entry_type_13 |
| 3 | ICD | ICD del tracciato unico di preadvising, da aggiornare con i campi `zonos_*`; versione DA DEFINIRE | ICD_PREADVISING_LDV_EVENT_SOURCE |
| 4 | DDL | Script DDL Informix delle colonne `zonos_*` su `sew_spedizioni_work`, con verifica e rollback, versione 0.3 | ddl-sew-146073.md |
| 5 | Figura | Schema drawio della soluzione: catena di preadvising e punti di intervento (Figura 1) | fig-1-architettura.drawio |
| 6 | Figura | Schema drawio dei flussi dati, con la numerazione del Documento di Progettazione | fig-2-flussi-dati.drawio |
| 7 | ICD | ICD BEP Mediation, canale file su Kafka, versione 2.6 (`accountKey`, `productId`, errori 100 e 101) | ICD_BEP_MEDIATION_CanaleFile_KAFKA_v2.6 |
| 8 | ICD | ICD BEP canale web service REST/JSON, versione 2.2 (`accountKey`, `productId`, errori 100 e 101) | ICD_BEP_ALL_CanaleWEBSERVICE_RESTJSON_v2.2 |
