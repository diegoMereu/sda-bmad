# Documento di Integrazione Mediation – BEP

**Offerta Unica – Integrazione File (Mediation)** · Versione documento: **2.6**

| | Nome e Cognome | Funzione | Data |
|---|---|---|---|
| **Redatto da** | GdL sviluppo | | |

### Registro delle modifiche

| Revisione | Autore | Data | Dettagli |
|---|---|---|---|
| 2.6 | GdL sviluppo | 05/11/2026 | Iniziativa 146023 – EntryType 13 vs USA: aggiunti in request `accountKey` (testata) e `waybills[].data.declared.items[].productId`, con obbligatorietà e formato per le spedizioni di merce verso gli USA; aggiornati i codici 100 e 101. Corretti i nomi dei campi `costCenterCode` e `fileRecordOrder`; riportata l'anagrafica dei servizi accessori. |

---

## Indice

- [1. Tracciato messaggio](#1-tracciato-messaggio)
  - [1.1 Servizio di Mediation per BEP](#11-servizio-di-mediation-per-bep)
  - [1.2 Anagrafica servizi accessori](#12-anagrafica-servizi-accessori)
- [2. Tabelle di Codifica](#2-tabelle-di-codifica)
  - [2.1 Errori](#21-errori)

---

## 1. Tracciato messaggio

Tracciato dei messaggi prodotti da Mediation su Kafka e consumati da BEP, per la gestione di richieste massive per la creazione delle anagrafiche LdV, con e senza creazione dei PDF e con e senza creazione dei codici LdV.

I casi di richiesta massiva si identificano come segue:

- **Invio File**: Il servizio di stampa attraverso l’invio file è rivolto a tutte quelle utenze che non sono in grado di stampare le LdV in autonomia. In questi casi è previsto l’invio di un file con tracciato record concordato contenente la lista delle LdV da produrre. Il Mediation riceverà il file da FTM in un path concordato e produrrà per ogni singola spedizione contenuta nello stesso (ad eccezione di spedizioni multicollo ed andata&ritorno per le quali si prevede di produrre un solo messaggio contenente il dettaglio di tutti i colli) un messaggio su un topic Kafka dedicato. Per questa tipologia di interazione è prevista l’associazione di un segnacollo al quale corrisponderà una LdV da comunicare a SDA. L’interazione tra Mediation e BEP avverrà attraverso un meccanismo Request<->Response che utilizzerà due topic Kafka dedicati. BEP in questo caso si occuperà dei controlli di business, di staccare i codici per ogni collo previsto nella spedizione presente nel messaggio e provvederà anche a produrre l’anagrafica ed il preposte. La produzione del PDF dipenderà dalla valorizzazione del parametro `paperless` in request.
  - Coda Kafka per la request: `PACCHI.MEDIATION.BEP.INVIOFILEREQUEST`
  - Coda Kafka per la response: `PACCHI.BEP.MEDIATION.INVIOFILERESPONSE`
- **Invio System**: Il servizio di stampa attraverso l’invio system è rivolto a tutte quelle utenze che sono in grado autonomamente di procedere alla generazione e alla stampa di LdV compresa la generazione dei codici staccati da range prestabiliti. In questi casi è previsto l’invio di un file con tracciato record concordato contenente la lista delle LdV generate. Il Mediation riceverà il file da FTM in un path concordato e produrrà per ogni singola spedizione contenuta nello stesso (ad eccezione di spedizioni multicollo ed andata&ritorno per le quali si prevede di produrre un solo messaggio contenente il dettaglio di tutti i colli) un messaggio su un topic Kafka dedicato. L’interazione tra CM e BEP avverrà attraverso un meccanismo Request<->Response che utilizzerà due topic Kafka dedicati. BEP in questo caso si occuperà dei controlli di business, di produrre l’anagrafica ed il preposte. La produzione del PDF dipenderà dalla valorizzazione del parametro `paperless` in request.
  - Coda Kafka per la request: `PACCHI.MEDIATION.BEP.INVIOSYSTEMREQUEST`
  - Coda Kafka per la response: `PACCHI.BEP.MEDIATION.INVIOSYSTEMRESPONSE`
- **Invio Easy**: non utilizzato
  - Coda Kafka per la request: `PACCHI.MEDIATION.BEP.INVIOEASYREQUEST`
  - Coda Kafka per la response: `PACCHI.BEP.MEDIATION.INVIOEASYRESPONSE`
- **Stampa Massiva da Portale**: Il servizio di stampa massiva consente all’utente di richiedere la stampa di un numero finito di LdV direttamente attraverso il portale di Poste. In questi casi è previsto l’invio di un file con tracciato record concordato contenente la lista delle LdV da stampare. Il Mediation riceverà il file da FTM in un path concordato e produrrà per ogni singola spedizione contenuta nello stesso (ad eccezione di spedizioni multicollo ed andata&ritorno per le quali si prevede di produrre un solo messaggio contenente il dettaglio di tutti i colli) un messaggio su un topic Kafka dedicato. L’interazione tra Mediation e BEP avverrà attraverso un meccanismo Request<->Response che utilizzerà due topic Kafka dedicati. BEP in questo caso si occuperà dei controlli di business, di staccare i codici per ogni collo previsto nella spedizione presente nel messaggio e provvederà anche a produrre l’anagrafica ed il preposte. La produzione del PDF dipenderà dalla valorizzazione del parametro `paperless` in request.
  - Coda Kafka per la request: `PACCHI.MEDIATION.BEP.RICHMASSIVAREQUEST`
  - Coda Kafka per la response: `PACCHI.BEP.MEDIATION.RICHMASSIVARESPONSE`

Di seguito viene descritto il tracciato unico definito per i casi descritti, identificati mediante il canale chiamante (campo "channel").

### 1.1 Servizio di Mediation per BEP

#### 1.1.1 Request

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Identificativo evento. Identifica il canale da cui arriva la richiesta, Possibilmente da indicare con il nome esteso. Valorizzato: "INVIOSYSTEM, INVIOFILE, INVIOEASY, STAMPAMASSIVA" |
| `contractCode` | string | Sì | Codice del contratto |
| `accountKey` | string | No* | Account key Zonos del cliente, credenziale per le spedizioni di merce verso gli USA.<br>*Obbligatorio per le spedizioni di merce verso gli USA: destinatario con paese USA (`receiver.country` = `USA1`, o `receiver.countryIso2` = `US` dove presente) e codice contenuto diverso da `91` (documenti). <br>Formato: `credential_live_` seguito da un UUID (`^credential_live_[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$`). Valore assente, vuoto o di soli spazi = non valorizzato. È riportato su tutte le LdV della richiesta. |
| `costCenterCode` | string | Sì | codice del centro di costo |
| `fileName` | string | Sì | Nome del file ricevuto da FTM |
| `fileRecordOrder` | string | Sì | Indica il prefisso che deve essere preposto a fileName prima del salvataggio in blobstorage |
| `fileRecordNumber` | string | Sì | Indica il numero dei record presenti nel singolo file e relativi alla stessa spedizione |
| `paperless` | boolean | No | Default false. Se true non viene restituita la stampa della lettera di vettura |
| `priceSimulation` | boolean | No | Default false. Se true non viene staccato il codice della lettera di vettura nè fatta la stampa. Viene restituito invece il pricing della lettera di vettura prepagata |
| `shipmentDate` | date | Sì | Data della spedizione, Formato UTC |
| `transactionDate` | date | Sì | Data in cui viene inserita la richiesta sulla coda Kafka dal Mediation |
| `waybills[]` | array di object | Sì | Elenco di elenchi di codici e relative informazioni per cui si richiede la creazione della lettera di vettura. Le LdV negli elenchi annidati sono in relazione tra loro, es. Andata & Ritorno. Per le lettere di vettura standard si avranno elenchi di un solo oggetto |
| `waybills[].clientReferenceId` | string | No | Identificativo della spedizione univoco per cliente ma che può essere duplicato su altri clienti. Deve essere possibile effettuare le ricerche per cliente |
| `waybills[].shipmentRefNumber` | string | No | Identificativo spedizione multipla. Identifica un gruppo di colli nella request inviata da mediation sulla coda Kafka |
| `waybills[].printFormat` | string | No | Formato di stampa. Attualmente ha senso solo per nazionale. Valido caso di paperless=false. Il campo potrà assumere i seguenti valori: ""A4", "1011","ZPL" " |
| `waybills[].product` | string | Sì | Codice aptus del prodotto |
| `waybills[].send_waybill_by_email` | string | No | Valorizzata con l'email che sarà utilizzata per inviare la ldv |
| `waybills[].data` | object | Sì | Oggetto json che contiene i dati della ldv |
| `waybills[].data.declared` | array di object | Sì | Lista dei pesi e dimensioni dichiarati per i singoli colli |
| `waybills[].data.declared.code` | string | No | Barcode della ldv valorizzato solo in caso di INVIOSYSTEM. In caso di multicollo il primo conterrà il barcode a 13 digit della madre, mentre i successivi conterranno i barcode a 22 digit dei "figli". Nel caso di monocollo viene ripetuto il barcode |
| `waybills[].data.declared.cdrId` | string | Sì | Identificativo progressivo interno CM. Identifica la singola request inviata da mediation sulla coda kafka |
| `waybills[].data.declared.weight` | integer | Sì | espresso in grammi. Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali) |
| `waybills[].data.declared.height` | string | Sì | espressa in centimetri senza decimali. ES: "Per riportare 25 centimetri, il valore sarà "25", mentre per misure come 2.5 centimetri il valore sarà "2"o "3". Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali)" |
| `waybills[].data.declared.length` | string | Sì | espressa in centimetri senza decimali. ES: "Per riportare 25 centimetri, il valore sarà "25", mentre per misure come 2.5 centimetri il valore sarà "2"o "3". Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali)" |
| `waybills[].data.declared.width` | string | Sì | espressa in centimetri senza decimali. Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali)", ES: "Per riportare 25 centimetri, il valore sarà "25", mentre per misure come 2.5 centimetri il valore sarà "2"o "3 |
| `waybills[].data.declared.parcelLabel` | string | No | Segnacollo, che identifica il singolo collo valorizzato solo per INVIOFILE, INVIOEASY |
| `waybills[].data.declared.description` | string | No | Descrizione del contenuto della spedizione inserito a mano dall’utente, campo libero. Obbligatorio per spedizioni internazionali |
| `waybills[].data.declared.contentCode` | string | No | Codice identificativo del tipo di contenuto. Obbligatorio per il prodotto internazionale APT000903 |
| `waybills[].data.declared.packagingCode` | string | No | Codice dell’imballaggio. Obbligatorio per spedizioni internazionali |
| `waybills[].data.declared.items[]` | array di object | No | Array di oggetti json contenenti i dati degli eventuali articoli, obbligatorio solo per internazionale standard sia UE che EUE |
| `waybills[].data.declared.items[].itemNumber` | string | Sì | Numero progressivo dell’articolo. Se presenti gli articoli, prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , o cifre decimali) |
| `waybills[].data.declared.items[].taric` | string | Sì | Codice taric |
| `waybills[].data.declared.items[].productId` | string | No* | Identificativo del prodotto (catalogo Zonos) dell'articolo, lunghezza massima 255 caratteri.<br>*Obbligatorio per le spedizioni di merce verso gli USA: destinatario con paese USA (`receiver.country` = `USA1`, o `receiver.countryIso2` = `US` dove presente) e codice contenuto diverso da `91` (documenti).  In quel caso è obbligatorio per ogni articolo. |
| `waybills[].data.declared.items[].totalValue` | string | Sì | Valore totale dell’articolo in centesimi in euro. Se presenti gli articoli, prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , o cifre decimali) |
| `waybills[].data.declared.items[].quantity` | string | Sì | Quantità articolo. Se presenti gli articoli, prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , o cifre decimali) |
| `waybills[].data.declared.items[].totalWeight` | string | Sì | Peso totale dell’articolo espresso in grammi. Se presenti gli articoli, prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , o cifre decimali) |
| `waybills[].data.declared.items[].originCountry` | string | Sì | Paese di origine ISO2. Se presenti gli articoli, prevedere un controllo che il codice ISO2 sia una stringa contenente 2 caratteri |
| `waybills[].data.declared.nationality` | string | No | Nazionalità ISO 2. Obbligatorio per prodotto internazionale APT000903. Se presenti gli articoli, prevedere un controllo che il codice ISO2 sia una stringa contenente 2 caratteri |
| `waybills[].data.international` | object | No | Oggetto json presente solo per gli internazionali contenente le informazioni di base della spedizione |
| `waybills[].data.international.receiverType` | string | Sì | Obbligatorio solo internazionale. Valori "retailDelivery","businessDelivery" |
| `waybills[].data.international.currency` | string | No | Valuta della spedizione. Codice ISO a tre caratteri, Es. EUR. Obbligatorio per prodotto APT000903 spedizioni EUE |
| `waybills[].data.international.waybillTotalValue` | string | No | Valore totale della spedizione. Obbligatorio per prodotto APT000903 spedizioni EUE |
| `waybills[].data.international.note` | string | No | Campo note della spedizione |
| `waybills[].data.international.contentCode` | string | No | Codice identificativo del tipo di contenuto per internazionale. Obbligatorio per prodotto internazionale APT000904/APT001013 |
| `waybills[].data.content` | string | No | Contenuto della spedizione nazionale (campo libero) |
| `waybills[].data.services` | object | Sì | Può essere vuoto services{}. È costituito da una serie di oggetti chiave valore in cui la chiave è il codice Servizio Accessorio. Ad esempio: "services": {,"APT000918":{"amount":"100";"paymentMode":"ABM"},}. Per il dettaglio di come valorizzare i singoli servizi accessori e dei controlli da effettuare vedere il file allegato al §2.2 |
| `waybills[].data.sender` | object | Sì |  |
| `waybills[].data.sender.zipCode` | string | Sì | Se country è ITA1, il CAP deve essere di 5 caratteri numerici interi. Negli altri casi, la lunghezza del cap internazionale varia in base al vettore utilizzato e può arrivare fino ad un massimo di 25 caratteri alfanumerici |
| `waybills[].data.sender.addressId` | string | No | Id Geopost |
| `waybills[].data.sender.streetNumber` | string | No | Numero civico, max 4 caratteri |
| `waybills[].data.sender.city` | string | Sì | Città, max 30 caratteri |
| `waybills[].data.sender.address` | string | Sì | Indirizzo, max 40 caratteri |
| `waybills[].data.sender.country` | string | Sì | Codice nazione ISO 4 |
| `waybills[].data.sender.countryName` | string | Sì | Nome della nazione |
| `waybills[].data.sender.nameSurname` | string | Sì | Nome e cognome, max 35 caratteri |
| `waybills[].data.sender.contactName` | string | No | Nome del referente, max 35 caratteri. Obbligatorio per spedizioni internazionali |
| `waybills[].data.sender.province` | string | No | provincia |
| `waybills[].data.sender.email` | string | No | Email, obbligatorio per spedizioni internazionali. Prevedere un controllo che si tratti di una mail valida |
| `waybills[].data.sender.phone` | string | No | Telefono, obbligatorio per spedizioni internazionali. Prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.sender.cellphone` | string | No | Cellulare. Se presente il campo, prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.sender.note1` | string | No | Campi a disposizione del cliente |
| `waybills[].data.sender.note2` | string | No | Campi a disposizione del cliente |
| `waybills[].data.receiver` | object | Sì |  |
| `waybills[].data.receiver.zipCode` | string | Sì | Se country è ITA1, il CAP deve essere di 5 caratteri numerici interi. Negli altri casi, la lunghezza del cap internazionale varia in base al vettore utilizzato e può arrivare fino ad un massimo di 25 caratteri alfanumerici |
| `waybills[].data.receiver.addressId` | string | No | Id Geopost |
| `waybills[].data.receiver.streetNumber` | string | No | Numero civico, max 4 caratteri |
| `waybills[].data.receiver.city` | string | Sì | città, max 30 caratteri |
| `waybills[].data.receiver.address` | string | Sì | Indirizzo, max 40 caratteri |
| `waybills[].data.receiver.country` | string | Sì | Codice nazione ISO 4 |
| `waybills[].data.receiver.countryName` | string | Sì | Nome della nazione |
| `waybills[].data.receiver.contactName` | string | No | Nome del referente, max 35 caratteri. Obbligatorio per spedizioni internazionali |
| `waybills[].data.receiver.nameSurname` | string | Sì | Nome e cognome, max 35 caratteri |
| `waybills[].data.receiver.province` | string | No | Provincia,"Nel caso di spedizioni in USA o Canada conterrà la sigla dello stato di destino, es. CA per California" |
| `waybills[].data.receiver.email` | string | No | Email, obbligatorio per spedizioni internazionali. Prevedere un controllo che si tratti di una mail valida |
| `waybills[].data.receiver.phone` | string | No | Telefono,obbligatorio per spedizioni internazionali. Prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.receiver.cellphone` | string | No | Cellulare. Se presente il campo, prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.receiver.note1` | string | No | Campi a disposizione del cliente |
| `waybills[].data.receiver.note2` | string | No | Campi a disposizione del cliente |

#### 1.1.2 Response

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Stesso canale della request |
| `contractCode` | string | Sì | Codice del contratto passato in input |
| `costCenterCode` | string | Sì | Stesso valore passato in input |
| `fileName` | string | Sì | Stesso valore passato in input |
| `fileRecordNumber` | string | Sì | Stesso valore passato in input |
| `paperless` | boolean | Sì | Stesso valore passato in input |
| `priceSimulation` | boolean | No | Stesso valore passato in input |
| `transactionDate` | date | Sì | Stesso valore passato in input |
| `responseDate` | date | Sì | Indica il momento in cui Bep restituisce la response in merito all’elaborazione dell’oggetto nella coda kafka |
| `result` | object | Sì | Indica l'esito generale della request |
| `result.errorCode` | integer | Sì | non sono i codici di errore http. 0 ok (staus 200), >=1 sono errori. |
| `result.errorDescription` | string | Sì | Possibile messaggio di errore legato al codice |
| `wayBills[]` | array di object | Sì | Elenco dei codici oggetto della request. |
| `wayBills[].code` | string | No | È il codice della ldv |
| `wayBills[].shipmentRefNumber` | string | Sì | Identificativo spedizione multipla. Identifica un gruppo di colli nella request inviata da mediation sulla coda Kafka |
| `wayBills[].cdrId` | string | Sì | Stesso valore passato in input |
| `wayBills[].parcelLabel` | string | No | Segnacollo, che identifica il singolo collo valorizzato solo per INVIOFILE, INVIOEASY |
| `wayBills[].internationalCode` | string | No | È l’eventuale codice LdV del vettore internazionale |
| `wayBills[].internationalCode2` | string | No | E’ l’eventuale secondo codice internazionale |
| `wayBills[].referralId` | string | No | SAS Token. Parametro da passare al servizio descritto insieme al filepath per il download del pdf |
| `wayBills[].filepath` | string | No | Path del pdf. Parametro da passare al servizio insieme al referralId per il download del pdf |
| `wayBills[].downloadUrl` | string | No | Url per il download del PDF della lettera di vettura. Contiene l’hostname, il SAS Token ed il filepath |
| `wayBills[].pricing` | object | No | Oggetto json contenente il pricing delle LdV in input solo per prepagato. La struttura sarà quella restituita da mediation a meno del codice di errore. |
| `wayBills[].errorCode` | integer | Sì | È 0 se tutto ok; >=1 codice sconosciuto, non configurato, ecc. |
| `wayBills[].errorDescription` | string | Sì | Possibile messaggio di errore legato al codice |

### 1.2 Anagrafica servizi accessori

In allegato l’anagrafica dei servizi accessori con il dettaglio dei campi che devono essere inviati.

<details>
<summary>Anagrafica servizi accessori – foglio «Anagrafica Accessori» (102 righe)</summary>

| Codice Aptus | Nome | Selezionabile da portale | Parametri |   | Dati nella lettera di vettura | Limiti |
|---|---|---|---|---|---|---|
| APT000905 | Time Definite Ore 9 | x |  | "APT000905":{} | Sì | CAP Colli e peso??? |
| APT000906 | Time Definite Ore 10 | x |  | "APT000906":{} | Sì | CAP Colli e peso??? |
| APT000907 | Time Definite Ore 12 | x |  | "APT000907":{} | Sì | CAP Colli e peso??? |
| APT000908 | Consegna su appuntamento | x | Numero di telefono del destinatario, quello già presente tra i riferimenti del destinatario e non un ulteriore campo del servizio accessorio | "APT000908":{} | Sì |  |
| APT000909 | Consegna programmata | x | giorni della settimana, AM - PM e fascia oraria, inviare 6 digit secondo la seguente regola: primo digit è G, valore fisso indicante l’accessorio, i restanti 5 digit rappresentano posizionalmente i gg della settimana e possono assumere i seguenti valori: 0 giorno non indicato come utile per la consegna, 1 giorno utile per consegna la mattino, 2 g utile<br>consegna pomeriggio. Le fasce orarie vanno indicate come nota, prima l'eventuale fascia mattutina poi l'eventuale fascia pomeridiana | "APT000909" : {"days":"G02100", "note":"10:00-12:00 15:00-17:00"} | Sì |  |
| APT000910 | Consegna di Sabato | x |  | "APT000910":{} | Sì |  |
| APT000911 | Consegna di Sera | x |  | "APT000911":{} | Sì |  |
| APT000912 | Consegna a giorno - Orario definito<br>( aka Consegna a giorno Stabilito) | x | Giorno di consegna ed indicazione mattina o pomeriggio. Inviare 6 digit, il primo digit è G, valore fisso indicante l’accessorio, i 4 digit successivi, dal secondo al quinto posto, rappresentano nell’ordine giorno (due digit – valori ammessi da 01 a 31) e mese (due digit – valori ammessi da 01 a 12) indicati dal cliente per la consegna, l’ultimo digit indica la fascia oraria scelta dal cliente, M = mattina e P = pomeriggio. Ad esempio G0910M (spedizione con consegna il 9 ottobre al mattino) | "APT000912" : {"days":"G0910M"} | Sì |  |
| APT000913 | Consegna al piano | x | Flag presenza dell'ascensore | "APT000913" : {"note":"ASCENSORE"} | Sì | x |
| APT000914 | Consegna al vicino | x | Nominativo del vicino e Numero di telefono del destinatario, quello già presente tra i riferimenti del destinatario e non un ulteriore campo del servizio accessorio | "APT000914" : {"neighbourName":"Nome del vicino"} | Sì | x |
| APT000915 | Ritiro su appuntamento | x | Numero di telefono del destinatario, quello già presente tra i riferimenti del destinatario e non un ulteriore campo del servizio accessorio | "APT000915":{} |  |  |
| APT000916 | Scegli tu |  |  |  |  |  |
| APT000917 | Ritiro al piano | x | Flag presenza dell'ascensore | "APT000917" : {"note":"ASCENSORE"} | Sì | x |
| APT000918 | Contrassegno | x | valore e tipo contrassegno.<br>Importo del contrassegno in Euro. Sono previsti 6 caratteri per la parte intera uno per il<br>separatore e due per la parte decimale. Il separatore è il punto "."<br>per le modalità di pagamento<br>CON = contanti<br>ACM = assegno circolare intestato al mittente<br>ABM = assegno bancario intestato al mittente<br>Da confermare le modalità e da stabilire compatibilità tra ammontare, modalità ed altri servizi accessori | "APT000918":{"amount":"100000.00", "paymentMode":"ABM"} | Sì | valore contrassegno con modalità di pagamento |
| APT000919 | Copertura full | x | importo | "APT000919":{"amount":"100000.00"} | No |  |
| APT000920 | Copertura basic |  |  |  |  |  |
| APT000921 | Smart alert |  |  |  |  |  |
| APT000922 | Digipod |  |  |  |  |  |
| APT000923 | Apertura dossier di giacenza |  |  |  |  |  |
| APT000924 | Svincolo Proattivo |  |  |  |  |  |
| APT000925 | Svincolo giacenze |  |  |  |  |  |
| APT000926 | Ritiro paperless (ex porto assegnato) |  |  |  |  |  |
| APT000927 | PIN Delivery |  |  |  |  |  |
| APT000928 | Reverse A Domicilio | x |  | "APT000928":{} | Sì |  |
| APT000929 | Andata & Ritorno | x | Indicare sulla lettera di vettuta in andata "AND" e sul ritorno "RIT" | "APT000929":{"roundtrip":"AND"} | Sì |  |
| APT000930 | Ritorno al mittente/abbandono | x | scelta di ritorno a mittente o abbandono<br>restituire A= abbandono o R= restituire | "APT000930":{"return":"A"} | No |  |
| APT000931 | Fuori Sagoma |  |  |  |  |  |
| APT000932 | Supplemento fuori dimensione collo fascia 1 |  |  |  |  |  |
| APT000933 | Non sovrapponibile |  |  |  |  |  |
| APT000934 | Fuel Surcharge |  |  |  |  |  |
| APT000935 | SCS |  |  |  |  |  |
| APT000936 | CAP/Località Disagiate |  |  |  |  |  |
| APT000937 | CAP/Località Periferiche |  |  |  |  |  |
| APT000939 | Cosegna presso punto di prossimità / locker (internazionale) | x | Solo UPS | "APT000939":{"node":"00534","name":"Nome dell'accesso point UPS"} | Sì |  |
| APT000940 | Digipod |  | Per internazionale |  |  |  |
| APT000942 | Supplemento Pacchi grandi |  |  |  |  |  |
| APT000943 | Supplemento Pacchi eccedenti |  |  |  |  |  |
| APT000944 | Correzione indirizzo |  |  |  |  |  |
| APT000945 | Multicollo | x |  | "APT000945":{} | Sì |  |
| APT000946 | A Domicilio | x |  | "APT000946":{} |  |  |
| APT000947 | Punto Poste | x | Selezione del frazionario con compilazione automatica del destinatario | "APT000947":{"node":"00534","name":"Nome Punto Poste"} | Sì |  |
| APT000948 | Cosegna presso punto di prossimità / locker | x | Selezione del frazionario con compilazione automatica del destinatario | "APT000948":{"node":"00534","name":"Nome Locker"} | Sì | solo monocollo limiti dimensioni e peso |
| APT000949 | Consegna Ufficio Postale | x | Selezione del frazionario con compilazione automatica del destinatario | "APT000949":{"node":"00534","name":"Nome ufficio postale"} | Sì | valore contrassegno<br>limiti dimensioni e peso |
| APT000950 | Supplemento fuori dimensione collo fascia 2 |  |  |  |  |  |
| APT000951 | Supplemento fuori dimensione collo fascia 3 |  |  |  |  |  |
| APT000952 | Supplemento fuori dimensione pallet fascia 1 |  |  |  |  |  |
| APT000953 | Supplemento fuori dimensione pallet fascia 2 |  |  |  |  |  |
| APT000954 | Supplemento fuori dimensione pallet fascia 3 |  |  |  |  |  |
| APT000955 | Copertura Full (da zero fino a 1.500 euro) | x | Sarà configurato il constraint per il portale a 1500.00 | "APT000955":{"amount":"1000.00"} | Sì |  |
| APT000956 | Copertura Full (da zero fino a 50.000 euro) | x | Sarà configurato il constraint per il portale a 50000.00 | "APT000956":{"amount":"1000.00"} | Sì |  |
| APT000960 | Prova di consegna |  |  |  |  |  |
| APT000961 | Consegna Fermoposta/Casella Postale/Locker e Punto di Prossimità | x | Nuovo servizio accessorio per internazionale standard | "APT000961":{"node":"00534","name":"Nome locker"} | Sì |  |
| APT000962 | Supplemento import | x | Accessorio per la gestione dell'import Eurodis. Con questo accessorio deve essere passato il parametro relativo alla data di ritiro desiderata, solo giorno senza ora nel formato "YYYY-MM-DD" | "APT000962":{"pickup_date":"2020-06-23"} | No |  |
| APT000963 | Aree remote |  |  |  |  |  |
| APT000964 | Operazioni Doganali |  |  |  |  |  |
| APT000966 | Extra Peso/Extra Dimensioni |  |  |  |  |  |
| APT000967 | Extra Peso/Extra Dimensioni Pallet |  |  |  |  |  |
| APT000968 | Supplemento Pallet |  |  |  |  |  |
| APT000969 | Tariffa Collo aggiuntivo al 1° |  |  |  |  |  |
| APT000970 | Ritorno al mittente |  |  |  |  |  |
| APT000971 | Reverse Internazionale | x | Nuovo servizio accessorio diverso da quello previsto per nazionale | "APT000971":{} |  |  |
| APT000972 | Opzione oneri doganali al mittente | x | Valori parametro da restituire "M" (mittente) o "D" (destinatario) | "APT000972":{"custPayer":"M"} | Sì |  |
| APT000973 | Diritti Postali |  |  |  |  |  |
| APT000974 | Paperless |  |  |  |  |  |
| APT000975 | Servizi di Sdoganamento |  |  |  |  |  |
| APT000976 | Supplemento Carburante |  |  |  |  |  |
| APT000977 | Oneri Doganali |  |  |  |  |  |
| APT000979 | Reverse PuntoPoste | x | Escluso Canale INVIOFILE | "APT000979":{} | Sì |  |
| APT000980 | Reverse PuntoPoste Locker | x | Escluso Canale INVIOFILE | "APT000980":{} | Sì |  |
| APT000981 | Reverse Ufficio Postale | x | Escluso Canale INVIOFILE | "APT000981":{} | Sì |  |
| APT000982 | Scheduled_Day_4 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000982":{"deliveryRangeFrom":"13:30", "deliveryRangeTo":"17:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000983 | Scheduled_Day_3 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000983":{"deliveryRangeFrom":"14:30", "deliveryRangeTo":"17:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000984 | Scheduled_Day_2 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000984":{"deliveryRangeFrom":"15:30", "deliveryRangeTo":"17:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000985 | Scheduled_Day_90 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000985":{"deliveryRangeFrom":"16:00", "deliveryRangeTo":"17:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000986 | Scheduled_Day_60 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000986":{"deliveryRangeFrom":"16:30", "deliveryRangeTo":"17:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000987 | Scheduled_Day_30 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000987":{"deliveryRangeFrom":"17:00", "deliveryRangeTo":"17:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000988 | Scheduled_Day_AnyTime | x |  | "APT000988":{} | Solo tripletta visibile su etichetta |  |
| APT000989 | Scheduled_Night_4 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000989":{"deliveryRangeFrom":"18:30", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000990 | Scheduled_Night_3 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000990":{"deliveryRangeFrom":"19:30", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000991 | Scheduled_Night_2 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000991":{"deliveryRangeFrom":"20:30", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000992 | Scheduled_Night_90 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000992":{"deliveryRangeFrom":"21:00", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000993 | Scheduled_Night_60 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000993":{"deliveryRangeFrom":"21:30", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000994 | Scheduled_Night_30 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000994":{"deliveryRangeFrom":"22:00", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000995 | Scheduled_Night_15 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000995":{"deliveryRangeFrom":"22:15", "deliveryRangeTo":"22:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000996 | Same_Day_4 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000996":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"23:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000997 | Same_Day_3 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000997":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"22:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000998 | Same_Day_2 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000998":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"21:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT000999 | Same_Day_90 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT000999":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"20:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT001000 | Same_Day_60 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT001000":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"20:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT001001 | Same_Day_30 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT001001":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"19:30", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT001002 | Same_Day_15 | solo per canali INVIOFILE e INVIOSYSTEM e WEBSERVICES | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT001002":{"deliveryRangeFrom":"19:00", "deliveryRangeTo":"19:15", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT001003 | Instant_1 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT001003":{"deliveryRangeFrom":"17:00", "deliveryRangeTo":"18:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT001004 | Instant_2 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT001004":{"deliveryRangeFrom":"16:00", "deliveryRangeTo":"18:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APT001005 | Instant_3 | x | Accessorio per Last Mile Delivery che prevedrà i seguenti parametri:<br>“deliveryRangeFrom”:In formato HH24:mm<br>”deliveryRangeTo”:In formato HH24:mm<br>“deliveryDate”: In formato YYYY-MM-dd | "APT001005":{"deliveryRangeFrom":"16:00", "deliveryRangeTo":"19:00", "deliveryDate":"2020-03-28"} | Solo tripletta visibile su etichetta |  |
| APTACTZUP | Accettazione diretta su Ufficio Postale | x | Accessorio per Accettazione Ufficio Postale | "APTACTZUP":{} |  |  |
| APTEROQUA | Erogazione Qualificata | x | Accessorio per Erogazione qualificata che prevede i seguenti parametri:<br>"appointment":In formato ' YYYY-MM-DD hh:mm:ss ' (data dell'appuntamento)<br>"node": in formato stringa (frazionario dell'ufficio di recapito) | "APTEROQUA":{"appointment":"2021-09-04T00:00:00Z", "node":"00534"} |  |  |
| APT001006 | Accettazione diretta su Ufficio Postale | Escluso Canale INVIOFILE |  | "APT001006":{} |  |  |
| APT001007 | Accettazione diretta su Reti Terze | Escluso Canale INVIOFILE |  | "APT001007":{} |  |  |
| APT001008 | Accettazione diretta su Locker | Escluso Canale INVIOFILE |  | "APT001008":{} |  |  |
| APT001009 | Eccedenza peso Tariffa a Collo per Kg |  |  |  |  |  |
| APT001010 | Dimensione Tariffa a collo |  |  |  |  |  |
| APTAGEVER | Age Verification | Solo INVIOSYSTEM | Accessorio utilizzato per segnalare la necessità di verificare l'età del destinatario | "APTAGEVER":{} | Solo tripletta |  |

</details>

## 2. Tabelle di Codifica

Di seguito le tabelle con i campi oggetto di codifica o con valori predeterminati.

### 2.1 Errori

Di seguito la tabella con:

- i codici di errore
- i messaggi estesi che vengono restituiti
- la descrizione dei casi di errore

| ErrorCode | ErrorDescription | Descrizione |
|---|---|---|
| 0 | OK | Operazione andata a buon fine |
| 100 | Dati obbligatori mancanti | Nella request non sono presenti tutti i dati obbligatori previsti nell’ICD<br>Anche: «Dati obbligatori mancanti: accountKey (obbligatorio per spedizioni merce verso USA)» e «Dati obbligatori mancanti: productId articolo &lt;n&gt; (obbligatorio per spedizioni merce verso USA)». |
| 101 | Dati non conformi | Per i dati della request sono stati forniti dati diversi da quelli attesi<br>Anche: «Dati non conformi: accountKey (formato atteso credential_live_XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX)» e «Dati non conformi: productId articolo &lt;n&gt; (lunghezza massima 255 caratteri)». |
| 104 | Canale non autorizzato | La richiesta arriva da un canale non previsto |
| 112 | Errore di sistema |  |
| 114 | Contratto non trovato |  |
| 115 | Centro di Costo non trovato |  |
| 116 | Prodotto non trovato |  |
| 117 | Cliente non trovato |  |
| 130 | Non è stato possibile creare il pdf |  |
| 131 | Barcode non utilizzabile |  |
| 132 | Postazione di stampa terminata |  |
| 133 | Errore di elaborazione da Mediation | Restituito nel result della response nel caso in cui tutte le richieste inviate a Mediation non vadano a buon fine. Se anche una sola LdV va bene su Mediation viene restituito 0 e rimandato l’errore 134 sulle singole LdV non andate a buon fine |
| 134 | <viene riportato il messaggio di errore inviato da Mediation per ogni richiesta> | Per ogni LdV viene restituito il messaggio di errore inviato da Mediation |
| 135 | Nazione non trovata |  |
| 140 | Servizi accessori non previsti da contratto |  |
| 141 | Servizi accessori non compatibili |  |
| 142 | Barcode duplicato |  |
| 143 | Dati di spedizione non compatibili con i servizi accessori |  |
| 144 | Dati del destinatario dell’andata non compatibili con il mittente del ritorno |  |

---

## 3. Allineamento al codice

I tracciati sono allineati ai DTO del consumer BEP dei topic Mediation (`file-dispatcher`, classe `FileManagementRequest`) e alle validazioni dei componenti a valle (`file-management`, `check-file`, `customs-check`).


### 3.1 Base della verifica

Verifica del 05/11/2026 sui repository BEP `posteitaliane.ghe.com/SVILUPPO` (fetch HTTPS, analisi su copie `git archive`).

| Componente | Ruolo | Commit |
|---|---|---|
| `SP-BEP-AP00584_WAYBILL_file-dispatcher` | Consumer dei topic `PACCHI.MEDIATION.BEP.*REQUEST` e producer delle response | `6445068` (03/11/2026) |
| `SP-BEP-AP00584_CHANNEL_file-management` | Elaborazione della richiesta, gestione Trusted | `e7835ea` (02/11/2026) |
| `SP-BEP-AP00584_WAYBILL_mediation-management` | Pricing delle LdV prepagate (`LdvRequest.accountKey`) | `81a968b` (02/11/2026) |
| `SP-BEP-AP00584_WAYBILL_check-file` | Validazione di `accountKey` e `productId` | `4b6c11d` (02/11/2026) |
| `SP-BEP-AP00584_WAYBILL_customs-check` | Validazione internazionale di `accountKey` e `productId` | `eaa54b4` (03/11/2026) |
| `SP-BEP-AP00584_WAYBILL_create-data-ldv` | Riporto su anagrafica LdV (`contract_accountKey`, `customsDeclaration_items[].productId`) | `a6948d0` (02/11/2026) |

Il documento è stato convertito dalla versione md 2.5, priva di registro delle modifiche e di allegati; l'anagrafica dei servizi accessori è la stessa degli altri ICD BEP dei canali.
