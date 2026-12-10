# Documento di Integrazione canale WEBSERVICE – BEP

**Offerta Unica – Integrazione canale WEBSERVICE (REST/JSON)** · Versione documento: **2.2**

| | Nome e Cognome | Funzione | Data |
|---|---|---|---|
| **Redatto da** | Teresa Micillo | Analista Funzionale | 27/03/2020 |
| **Verificato da** | Antonio Mollo | | |
| **Approvato da** | Antonio Mollo | | |

### Registro delle modifiche

| Revisione | Autore | Data | Dettagli |
|---|---|---|---|
| 0.1 | Teresa Micillo | 26/02/2020 | Prima Versione del Documento |
| 0.2 | Teresa Micillo | 04/02/2020 | Rettifica campi |
| 0.3 | Teresa Micillo | 26/03/2020 | Integrazione informazioni per clienti esterni |
| 0.4 | Teresa Micillo | 24/04/2020 | Adeguamento a Last Mile Delivery:; Aggiunto campo “shipmentDate” in request;; Aggiornata anagrafica servizi accessori |
| 0.5 | Teresa Micillo | 21/05/2020 | Revisione del documento per integrazioni informazioni del servizio:; Descrizioni della funzionalità del servizio;; Aggiunta tabella prodotti; Aggiunti endpoint del servizio; Aggiunta matrice di compatibilità |
| 0.6 | Teresa Micillo | 09/06/2020 | Aggiuto campo in response “twoDimensionalCode” per gestione datamatrix per Reso Paperless |
| 0.7 | Teresa Micillo | 25/06/2020 | Specificata valorizzazione del campo in request “printFormat” |
| 0.8 | Mollo Antonio | 03/07/2020 | Inserti il capitolo 5 Endpoint e modificata la parte inerente al download della LdV |
| 0.9 | Mollo Antonio | 29/07/2020 | Modificato endpoint di sviluppo |
| 1.0 | Fincons | 18/09/2020 | Integrazioni per creazione ldv internazionale; Aggiunta di servizi di estrazione dati di supporto; Cambiati gli endpoint |
| 1.1 | Fincons | 19/10/2020 | Correzione di refusi |
| 1.2 | Fincons | 02/12/2020 | Correzione obbligatorietà campi “address”, “cashAmount”,”cashpay” nella request relativa al servizio di estrazione dei servizi accessori |
| 1.3 | Fincons | 08/01/2021 | Aggiunti controlli in input per il servizio di creazione della lettera di vettura.; Aggiunto nuovo paramentro “partnerId” nel servizio di creazione della lettera di vettura. |
| 1.4 | Fincons | 25/01/2020 | Aggiornamento controlli:; Non previsti controlli per il campo “shipmentDate” come precedentemente ipotizzato |
| 1.5 | Fincons | 24/02/2021 | Aggiornamneto campi:; Aggiuto campo “downloadUrlIntra” per download del 2dcomm in caso di Reso Paperless.; Eliminato campo “twoDimensionalCode” precedentemente previsto |
| 1.6 | Fincons | 24/03/2021 | Modifica campo in response per il servizio di creazione della lettera di vettura.; Modificato “downloadUrlIntra” in “downloadUrlImg” |
| 1.7 | Fincons | 03/06/2021 | Aggiornamento della response del servizio di estrazione servizi accessori:; Aggiunto array “services[]” per allineamento a quanto presente in produzione |
| 1.8 | Fincons | 14/06/2021 | Allineamento endpoint |
| 1.9 | Fincons | 17/08/2021 | Aggiornamento valorizzazione campo “printFormat” per il servizio di creazione lettera di vettura per gestione stampa zebra |
| 2.0 | Fincons | 13/09/2022 | 125654 - POU - Milkman anytime APT000988: modifica controlli findService per questo accessorio e modifica parametri restituiti in output. Non devono più essere passati parametri nella request di creazione lettera di vettura (aggiornato file accessori al §3.1) |
| 2.1 | Mollo | 03/10/2024 | Aggiunto il prodotto APT001013 ed lo zipcode a 25 per le destinazioni estere |
| 2.2 | GdL sviluppo | 05/11/2026 | Iniziativa 146023 – EntryType 13 vs USA: nel servizio di creazione della lettera di vettura aggiunti in request `accountKey` (testata) e `waybills[].data.declared[].items[].productId`, con obbligatorietà e formato per le spedizioni di merce verso gli USA; aggiornati i codici 100 e 101. Corretto il nome del campo `costCenterCode`. |

---

## Indice

- [1. Introduzione](#1-introduzione)
  - [1.1 Scopo](#11-scopo)
  - [1.2 Acronimi e definizioni](#12-acronimi-e-definizioni)
- [2. Servizi REST per il canale WEBservice](#2-servizi-rest-per-il-canale-webservice)
  - [2.1 Prodotti PosteDelivery Business](#21-prodotti-postedelivery-business)
  - [2.2 Servizio per la creazione lettera di vettura](#22-servizio-per-la-creazione-lettera-di-vettura)
  - [2.3 Servizio per estrazione nazioni/prodotti](#23-servizio-per-estrazione-nazioniprodotti)
  - [2.4 Servizio per estrazione dettaglio nazione/prodotto](#24-servizio-per-estrazione-dettaglio-nazioneprodotto)
  - [2.5 Servizio per estrazione taric](#25-servizio-per-estrazione-taric)
  - [2.6 Servizio per estrazione servizi accessori e vettore](#26-servizio-per-estrazione-servizi-accessori-e-vettore)
- [3. Struttura Servizi accessori](#3-struttura-servizi-accessori)
  - [3.1 Anagrafica servizi accessori](#31-anagrafica-servizi-accessori)
- [4. Tabelle di Codifica](#4-tabelle-di-codifica)
  - [4.1 Errori](#41-errori)
- [5. EndPoint](#5-endpoint)

---

## 1. Introduzione

### 1.1 Scopo

Il documento descrive le interfacce dei servizi REST che verranno esposti su API Gateway per la creazione delle lettere di Offerta Unica. Saranno inoltre esposti dei servizi per dedicati all’estrazione di informazioni necessarie per la creazione delle ldv per i prodotti internazionali.

### 1.2 Acronimi e definizioni

| Acronimo/Definizione | Descrizione |
|---|---|
| BEP | BackEnd Poste |
| LDV | Lettera di vettura |
| PDB | PosteDelivery Business |

## 2. Servizi REST per il canale WEBservice

BEP esporrà una serie di servizi rest che permetteranno a sistemi esterni di integrare alcune funzionalità necessarie alla creazione di una lettera di vettura nei propri sistemi informativi

Di seguito vengono riportati i prodotti nazionali e internazionali gestiti.

Endpoint swagger file

`http://waybill-service-ou.app.svil.pcl.openshift.aztestposte/swagger-ui.html`

### 2.1 Prodotti PosteDelivery Business

Ad ogni prodotto PDB è associato un codice identificativo, definito codice “APTUS”,

| Prodotto | Codice Prodotto |
|---|---|
| PosteDelivery Business Standard | APT000902 |
| PosteDelivery Business Express | APT000901 |
| PosteDelivery Business Standard Reverse | APT000902 |
| PosteDelivery Business Express Reverse | APT000901 |
| PosteDelivery Business International Standard | APT000904 |
| PosteDelivery Business International Express | APT000903 |
| PosteDelivery Business International Plus | APT001013 |

Per i prodotti PosteDelivery Business Reverse sarà necessario associare alla spedizione il servizio accessorio reverse (APT000928)

### 2.2 Servizio per la creazione lettera di vettura

Di seguito i tracciati di request e response per la creazione della lettera di vettura.

Tramite tale servizio è possibile creare una lettera di vettura per ciascuno dei prodotti PdB sia nazionali che internazionali. La request contiene la creazione di una sola lettera di vettura alla volta tranne il caso di Andata e Ritorno per cui sono previste due lettere di vettura.

Sviluppo

`http://waybill-service-ou.app.svil.pcl.openshift.aztestposte/waybill/create`

Collaudo

`http://waybill-service-ou.app.coll.pcl.openshift.aztestposte/waybill/create`

Certificazione

`https://waybill-service-ou.app.pcl.openshift.azpostecert/waybill/create`

Produzione

`http://waybill-service-ou.apppcl.az.prod.digital.poste/waybill/create`

#### 2.2.1 Request

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Canale da cui proviene la richiesta “WEBSERVICES” |
| `contractCode` | string | Sì, valorizzato in assenza di apiKey | Codice del contratto |
| `accountKey` | string | No* | Account key Zonos del cliente, credenziale per le spedizioni di merce verso gli USA.<br>*Obbligatorio per le spedizioni di merce verso gli USA: destinatario con paese USA (`receiver.country` = `USA1`, o `receiver.countryIso2` = `US` dove presente) e codice contenuto diverso da `91` (documenti). <br>Formato: `credential_live_` seguito da un UUID (`^credential_live_[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$`). Valore assente, vuoto o di soli spazi = non valorizzato. È riportato su tutte le LdV della richiesta. |
| `costCenterCode` | string | Sì, valorizzato in assenza di apiKey | codice del centro di costo |
| `paperless` | boolean | No | Default false. Se true non viene restituita la stampa della lettera di vettura |
| `shipmentDate` | datetime | Sì | Data della spedizione.<br>Formato UTC<br>Esempio:<br>YYYY-MM-DDTH24:mm:ssZ |
| `partnerId` | string | No | Identificativo del partner che effettua la spedizione per conto del cliente |
| `waybills[]` | array di object | Sì | Elenco di informazioni per cui si richiede la creazione della lettera di vettura. Le LdV negli elenchi sono in relazione tra loro, es. Andata & Ritorno. Per le lettere di vettura standard si avrà un solo oggetto nell’elenco |
| `waybills[].clientReferenceId` | string | No | Identificativo della spedizione univoco per cliente ma che può essere duplicato su altri clienti. Deve essere possibile effettuare le ricerche per cliente |
| `waybills[].printFormat` | string | Sì | Parametro che indica il formato della LDV da stampare.<br>Valorizzato:<br>“A4”, “1011”, “ZPL”, “ZXL”, “1015”, “1020” |
| `waybills[].product` | string | Sì | Codice aptus del prodotto |
| `waybills[].data` | object | Sì | Oggetto json che contiene i dati della ldv |
| `waybills[].data.declared` | array di object | Sì | Lista dei pesi e dimensioni dichiarati per i singoli colli |
| `waybills[].data.declared.weight` | integer | Sì | Espresso in grammi. Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali) |
| `waybills[].data.declared.height` | string | Sì | Espressa in centimetri. Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali) |
| `waybills[].data.declared.length` | string | Sì | Espressa in centimetri. Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali) |
| `waybills[].data.declared.width` | string | Sì | Espressa in centimetri. Prevedere un controllo che sia un numero intero maggiore di 0 (non previsti . , e cifre decimali) |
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
| `waybills[].data.declared.nationality` | string | No | Nazionalità ISO 2. Obbligatorio per prodotto internazionale APT000903. Se presente prevedere un controllo che sia una stringa contenente 2 caratteri. |
| `waybills[].data.international` | object | No | Oggetto json presente solo per gli internazionali contenente le informazioni di base della spedizione |
| `waybills[].data.international.carrier` | string | No | Vettore internazionale Obbligatorio solo per internazionale, se assente il calcolo viene fatto dall’applicativo |
| `waybills[].data.international.receiverType` | string | Sì | Obbligatorio solo internazionale.<br>Valori<br>“retailDelivery”<br>“businessDelivery” |
| `waybills[].data.international.currency` | string | No | Valuta della spedizione.<br>Codice ISO a tre caratteri<br>Es. EUR. Obbligatorio per prodotto APT000903 spedizioni EUE |
| `waybills[].data.international.waybillTotalValue` | string | No | Valore totale della spedizione. Obbligatorio per prodotto APT000903 spedizioni EUE |
| `waybills[].data.international.note` | string | No | Campo note della spedizione |
| `waybills[].data.international.contentCode` | string | No | Codice identificativo del tipo di contenuto per internazionale. Obbligatorio per i prodotti internazionali APT000904 e APT001013 |
| `waybills[].data.content` | string | No | Contenuto della spedizione nazionale (campo libero) |
| `waybills[].data.services` | object | Sì | Può essere vuoto services{}. È costituito da una serie di oggetti chiave valore in cui la chiave è il codice Servizio Accessorio.<br>Ad esempio:<br>“services”: {<br>“APT000918”:{“amount”:”100”;”paymentMode”:”ABM”}<br>}<br>Per il dettaglio di come valorizzare i singoli servizi accessori e i controlli da prevedere vedere il file allegato al §3.1. |
| `waybills[].data` | object | Sì | Oggetto json contenente le informazioni del mittente |
| `waybills[].data.sender.zipCode` | string | Sì | CAP,max 25 caratteri. Se il country è ITA1 allora prevedere controllo che il CAP sia di 5 caratteri numerici interi |
| `waybills[].data.sender.addressId` | string | No | Id Geopost |
| `waybills[].data.sender.streetNumber` | string | No | Numero civico, max 4 caratteri |
| `waybills[].data.sender.city` | string | Sì | Città, max 30 caratteri |
| `waybills[].data.sender.address` | string | Sì | Indirizzo, max 40 caratteri |
| `waybills[].data.sender.country` | string | Sì | Codice nazione ISO 4 |
| `waybills[].data.sender.countryName` | string | Sì | Nome della nazione |
| `waybills[].data.sender.nameSurname` | string | Sì | Nome e cognome, max 35 caratteri |
| `waybills[].data.sender.contactName` | string | No | Nome del referente, max 35 caratteri. Obbligatorio per spedizioni internazionali |
| `waybills[].data.sender.province` | string | No | provincia |
| `waybills[].data.sender.email` | string | No | email, obbligatorio per spedizioni internazionali. Prevedere un controllo che si tratti di una mail valida |
| `waybills[].data.sender.phone` | string | No | telefono, obbligatorio per spedizioni internazionali. Prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.sender.cellphone` | string | No | Cellulare. Se presente il campo, prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.sender.note1` | string | No | Campi a disposizione del cliente |
| `waybills[].data.sender.note2` | string | No | Campi a disposizione del cliente |
| `waybills[].data.sender` |  |  |  |
| `waybills[].data.receiver` | object |  | Oggetto json contenente le informazioni del destinatario |
| `waybills[].data.receiver.zipCode` | string | Sì | CAP,max 25 caratteri. Se il country è ITA1 allora prevedere controllo che il CAP sia di 5 caratteri numerici interi |
| `waybills[].data.receiver.addressId` | string | No | Id Geopost |
| `waybills[].data.receiver.streetNumber` | string | No | Numero civico, max 4 caratteri |
| `waybills[].data.receiver.city` | string | Sì | Città, max 30 caratteri |
| `waybills[].data.receiver.address` | string | Sì | Indirizzo, max 40 caratteri |
| `waybills[].data.receiver.country` | string | Sì | Codice nazione ISO 4 |
| `waybills[].data.receiver.countryName` | string | Sì | Nome della nazione |
| `waybills[].data.receiver.nameSurname` | string | Sì | Nome e cognome, max 35 caratteri |
| `waybills[].data.receiver.contactName` | string | No | Nome del referente, max 35 caratteri. Obbligatorio per spedizioni internazionali |
| `waybills[].data.receiver.province` | string | No | Provincia. Nel caso di spedizioni in USA o Canada conterrà obbligatoriamente la sigla dello stato di destino, es. CA per California |
| `waybills[].data.receiver.email` | string | No | email, obbligatorio per spedizioni internazionali. Prevedere un controllo che si tratti di una mail valida |
| `waybills[].data.receiver.phone` | string | No | telefono,obbligatorio per spedizioni internazionali. Prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.receiver.cellphone` | string | No | Cellulare. Se presente il campo, prevedere un controllo che sia di al massimo di 15 caratteri numerici ed eventuale + in testa |
| `waybills[].data.receiver.note1` | string | No | Campi a disposizione del cliente |
| `waybills[].data.receiver.note2` | string | No | Campi a disposizione del cliente |

#### 2.2.2 Response

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Stesso canale della request |
| `contractCode` | string | Sì | Codice del contratto passato in input |
| `costCenterCode` | string | Sì | Stesso valore passato in input |
| `paperless` | boolean | Sì | Stesso valore passato in input |
| `result` | object | Sì | Indica l'esito generale della request |
| `result.errorCode` | integer | Sì | non sono i codici di errore http.<br>0 ok (staus 200), >=1 sono errori. |
| `result.errorDescription` | string | Sì | Possibile messaggio di errore legato al codice |
| `waybills[]` | array di object | Sì | Elenco dei codici oggetto della request. |
| `waybills[].code` | string | No | È il codice della ldv |
| `waybills[].internationalCode` | string | No | È l’eventuale codice LdV del vettore internazionale |
| `waybills[].internationalCode2` | string | No | E’ l’eventuale secondo codice internazionale |
| `waybills[].referralId` | string | No | SAS Token. Parametro da passare al servizio descritto insieme al filepath per il download del pdf |
| `waybills[].filepath` | string | No | Path del pdf. Parametro da passare al servizio insieme al referralId per il download del pdf |
| `waybills[].downloadURL` | string | No | URL che punta al file pdf. Contiene l’hostname, il SAS Token ed il filepath |
| `waybills[].downloadUrlImg` | string | No | Url per il download del 2dcomm prodotto in caso di Reverse Paperless, in particolare in presenza dei seguenti accessori reverse:<br>• "product_code":"APT000979",<br>"product_name":"Reverse PuntoPoste";<br>• "product_code":"APT000981",<br>"product_name":"Reverse Ufficio Postale"<br>Il link permetterà il download del 2dcomm in formato gif |
| `waybills[].errorCode` | integer | Sì | È 0 se tutto ok; >=1 codice sconosciuto, non configurato, ecc. |
| `waybills[].errorDescription` | string | Sì | Possibile messaggio di errore legato al codice |

### 2.3 Servizio per estrazione nazioni/prodotti

Di seguito i tracciati di request e response per l’estrazione delle nazioni/prodotti gestiti nel caso internazionale.

Tramite tale servizio è possibile estrarre l’elenco delle nazioni attive e non con le relative informazioni di base, es. se la nazione è attiva, se il paese è UE o EUE, le codifiche ISO4 (unica codifica riconosciuta dai sistemi Poste) e ISO2, ecc.

Sviluppo

`http://waybill-service-ou.app.svil.pcl.openshift.aztestposte/international/nations`

Collaudo

`http://waybill-service-ou.app.coll.pcl.openshift.aztestposte/international/nations`

Certificazione

`https://waybill-service-ou.app.pcl.openshift.azpostecert/international/nations`

Produzione

`http://waybill-service-ou.apppcl.az.prod.digital.poste/international/nations`

#### 2.3.1 Request

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Canale da cui proviene la richiesta “WEBSERVICES” |
| `contractCode` | string | Sì | Codice contratto SFA. |

#### 2.3.2 Response

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Stesso canale passato in request |
| `contractCode` | string | Sì | Codice contratto SFA passato in input. |
| `result` | object | Sì | Indica l'esito generale della request |
| `result.errorCode` | integer | Sì | non sono i codici di errore http. 0 ok (staus 200), >=1 sono errori. La tabella dei codici di errore è definita al § 4.1 |
| `result.errorDescription` | string | Sì | Il messaggio di errore legato al codice |
| `countries[]` | array di object | Sì | elenco di oggetti contenenti i dati delle nazioni |
| `countries[].iso4` | string | Sì | Codice ISO4 della nazione |
| `countries[].iso2` | string | Sì | Codice ISO2 della nazione |
| `countries[].active` | boolean | Sì | Indica se la nazione è attuva oppure no |
| `countries[].name` | string | Sì | Nome della nazione in italiano |
| `countries[].intName` | string | Sì | Nome della nazione in inglese |
| `countries[].extraue` | boolean | Sì | Se true si tratta di un paese al di fuori della comunità europea |
| `countries[].states[{}]` | array di object | No | Elenco degli aventuali stati e relativa sigla (presente ad esempio per USA e Canada) |
| `countries[].states[{}].state_code` | string | Sì | Sigla dello stato |
| `countries[].states[{}].state_name` | string | Sì | Nome dello stato |
| `countries[].news` | string | No | Eventuali notizie riguardanti il paese |
| `countries[].products[]` | array di string |  | Elenco dei codici prodotto ammessi nella nazione. Valori possibili APT000903, APT000904, APT001013, APT000962 e APT000971 |

### 2.4 Servizio per estrazione dettaglio nazione/prodotto

Di seguito i tracciati di request e response per l’estrazione del dettaglio della scheda paese della singola nazione e del prodotto desiderato per il caso internazionale.

Tramite tale servizio è possibile, dato il codice ISO4 ed il codice prodotto, estrarre il dettaglio della scheda paese per il singolo prodotto con il dettaglio dei tipi contenuto, della documentazione necessaria per singolo vettore, ecc.

Sviluppo

`http://waybill-service-ou.app.svil.pcl.openshift.aztestposte/international/nation/details`

Collaudo

`http://waybill-service-ou.app.coll.pcl.openshift.aztestposte/international/nation/details`

Certificazione

`https://waybill-service-ou.app.pcl.openshift.azpostecert/international/nation/details`

Produzione

`http://waybill-service-ou.apppcl.az.prod.digital.poste/international/nation/details`

#### 2.4.1 Request

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Canale da cui proviene la richiesta “WEBSERVICES” |
| `contractCode` | string | Sì | Codice del contratto |
| `countryCode` | string | Sì | Codice ISO4 della nazione per cui si vogliono estrarre i prodotti (mittenza per reverse, destino per gli altri) |
| `productCode` | string | Sì | Codice del prodotto internazionale selezionato o del servizio accessorio Reverse ERS se previsto per la nazione |

#### 2.4.2 Response

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Stesso valore passato in input |
| `contractCode` | string | Sì | Stesso valore passato in input |
| `countryCode` | string | Sì | Stesso valore passato in input |
| `result` | object | Sì | Indica l'esito generale della request |
| `result.errorCode` | integer | Sì | non sono i codici di errore http.<br>0 ok (staus 200), >=1 sono errori.<br>Per gli errori vedi § 4.1 |
| `result.errorDescription` | string | Sì | Il messaggio di errore legato al codice VARCHAR(255) |
| `carriers{}` |  | Sì | Json contenente tutti i vettori che servono una data nazione/prodotto |
| `carriers{}.<Vettori>{ems}` |  | No | Mappa chiave valore dei vettori.<br>Chiave: Vettore.<br>I vettori estratti saranno solo quelli previsti per il prodotto in request |
| `carriers{}.<Vettori>{ems}.delivery_info` |  | No | Informazioni relative alla consegna |
| `carriers{}.<Vettori>{ems}.delivery_exception_info` |  | No | Informazioni relative alle zone servite e possibili eccezioni |
| `carriers{}.<Vettori>{ems}.ldv_copies` |  | Sì | Indica il numero di stampa delle ldv |
| `carriers{}.<Vettori>{ems}.content[]` |  | Sì | Indicazione delle categorie merceologiche |
| `carriers{}.<Vettori>{ems}.content[].content_code` |  | Sì | Codice delle categorie merceologiche |
| `carriers{}.<Vettori>{ems}.content[].content_type` |  | Sì | Descrizione della categoria merceologica |
| `carriers{}.<Vettori>{ems}.content[].content_description` |  | No | Nota aggiuntiva contenente informazioni relative alla spedizione e se è necessaria ulteriore documentazione doganale |
| `carriers{}.<Vettori>{ems}.content[].content_allowed` |  | Sì | Indica se si tratta di una categoria merceologica consentite per la spedizione |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[]` |  | No | Documenti allegati previsti per determinate categorie |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[].attachment_name` |  | No | Denominazione degli allegati |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[].attachment_description` |  | No | Descrizione deli allegati |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[].attachment_url` |  | No | Url del possibile allegato da scricare, se scricabile |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[].attachment_downloadable` |  | No | Indica se l’allegato previsto è scaricabile |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[].attachment_copies_number` |  | No | Indica il numero delle copie richieste per l’allegato |
| `carriers{}.<Vettori>{ems}.content[].category_attachments[].attachment_copies_number_dts` |  | No | Presente e valorizzato nel caso in cui è presente e velorizzzato il valore soglia DTS, quindi il campo “content_threshould_dts” |
| `carriers{}.<Vettori>{ems}.content[].delivery_times[]` |  | No | Array contenente i tempi di consegna minimi e massimi |
| `carriers{}.<Vettori>{ems}.content[].delivery_times[].destination` |  | No | Località a cui si applicano i tempi minimi e massimi di transito.Può assumere il valore ALTRO per tutte le altre destinazioni della nazione |
| `carriers{}.<Vettori>{ems}.content[].delivery_times[].default` |  | No | Se true indica se si tratta del valore di default. |
| `carriers{}.<Vettori>{ems}.content[].delivery_times[].min` |  | No | Numero minimo di giorni per raggiungere la destinazione |
| `carriers{}.<Vettori>{ems}.content[].delivery_times[].max` |  | No | Numero massimo di giorni per raggiungere la destinazione |
| `carriers{}.epg{}` |  | Sì | Stessa struttura descritta per EMS, ripetura per ogni vettore e caratterizzata dalle info di quel vettore |
| `carriers{}.eurodis{}` |  | Sì | Stessa struttura descritta per EMS, ripetura per ogni vettore e caratterizzata dalle info di quel vettore |
| `carriers{}.sparx{}` |  | Sì | Stessa struttura descritta per EMS, ripetura per ogni vettore e caratterizzata dalle info di quel vettore |
| `<Aptusprodotto>{}` | object | Sì | Mappa di mappe chiave valore relative ai prodotti, dove:<br>Chiave: Aptus prodotto presente in request;<br>(Valorizzato con APT000903, APT000904, APT001013, APT000962, APT000971)<br>Valore: customs_info,<br>general_info |
| `<Aptusprodotto>{}.customs_info` | object | Sì | Struttura dei prodotti |
| `<Aptusprodotto>{}.general_info` | string | No | Descrizione delle informazione doganali necessarie |

### 2.5 Servizio per estrazione taric

Di seguito i tracciati di request e response per l’estrazione dell’elenco dei taric da utilizzare solo per prodotto standard nel caso EUE

L’elenco dei taric conterra oltre al codice anche la descrizione estesa della merce in spedizione sia in italiano che in inglese.

Sviluppo

`http://waybill-service-ou.app.svil.pcl.openshift.aztestposte/international/taric`

Collaudo

`http://waybill-service-ou.app.coll.pcl.openshift.aztestposte/international/taric`

Certificazione

`https://waybill-service-ou.app.pcl.openshift.azpostecert/international/taric`

Produzione

`http://waybill-service-ou.apppcl.az.prod.digital.poste/international/taric`

#### 2.5.1 Request

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Canale da cui proviene la richiesta “WEBSERVICES” |
| `contractCode` | string | Sì | Codice contratto SFA. |

#### 2.5.2 Response

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Stesso canale passato in request |
| `contractCode` | string | Sì | Codice contratto SFA passato in input. |
| `result` | object | Sì | Indica l'esito generale della request |
| `result.errorCode` | integer | Sì | non sono i codici di errore http. 0 ok (staus 200), >=1 sono errori. La tabella dei codici di errore è definita al § 4.1 |
| `result.errorDescription` | string | Sì | Il messaggio di errore legato al codice |
| `taric[]` | array di object | Sì | elenco di oggetti contenenti i dati dei taric |
| `taric[].taric_code` | string | Sì | Codice del taric |
| `taric[].italian_description` | string | Sì | Descrizione in italiano |
| `taric[].english_description` | string | Sì | Descrizione in inglese |

### 2.6 Servizio per estrazione servizi accessori e vettore

Di seguito i tracciati di request e response per l’estrazione dell’elenco dei servizi accessori compatibili con i dati di spedizione. Vengono inoltre restituiti gli eventuali limiti su tali servizii e la matrice di compatibilità.

Per le spedizioni internazionali viene restituito anche il vettore che può effettuare la spedizione

Sviluppo

`http://waybill-service-ou.app.svil.pcl.openshift.aztestposte/waybill/services`

Collaudo

`http://waybill-service-ou.app.coll.pcl.openshift.aztestposte/waybill/services`

Certificazione

`https://waybill-service-ou.app.pcl.openshift.azpostecert/waybill/services`

Produzione

`http://waybill-service-ou.apppcl.az.prod.digital.poste/waybill/services`

#### 2.6.1 Request

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Canale da cui proviene la richiesta “WEBSERVICES” |
| `contractCode` | string | Sì | Codice del contratto |
| `costCenterCode` | string | Sì | codice del centro di costo |
| `product` | string | Sì | Codice prodotto |
| `sender` | object | Sì | Dati del mittente |
| `sender.zipCode` | string | Sì | CAP obbligatorio per country Italia (ITA1) |
| `sender.addressId` | string | No | Id Geopost |
| `sender.streetNumber` | string | No | Numero civico |
| `sender.city` | string | Sì | città |
| `sender.dug` | string | No | Via, piazza ecc. |
| `sender.address` | string | No | Indirizzo, nel caso di non normalizzato dug+via+civico |
| `sender.country` | string | Sì | Codice nazione ISO 4 |
| `sender.province` | string | No | provincia |
| `sender.email` | string | No | email |
| `sender.phone` | string | No | telefono |
| `sender.cellphone` | string | No | cellulare |
| `receiver` | object | Sì | Dati del destinatario |
| `receiver.zipCode` | string | Sì | CAP obbligatorio per country Italia (ITA1 |
| `receiver.addressId` | string | No | Id Geopost |
| `receiver.streetNumber` | string | No | Numero civico |
| `receiver.city` | string | Sì | città |
| `receiver.dug` | string | No | Via, piazza ecc. |
| `receiver.address` | string | No | Indirizzo, nel caso di non normalizzato dug+via+civico |
| `receiver.country` | string | Sì | Codice nazione ISO 4 |
| `receiver.province` | string | No | provincia |
| `receiver.email` | string | No | email |
| `receiver.phone` | string | No | telefono |
| `receiver.cellphone` | string | No | cellulare |
| `declared[]` | Array di oggetti declared | Sì | Elenco dei pesi e dimensioni dei singoli colli |
| `declared[].weight` | integer | Sì | espresso in grammi |
| `declared[].height` | string | Sì | espressa in centimetri |
| `declared[].length` | string | Sì | espressa in centimetri |
| `declared[].width` | string | Sì | espressa in centimetri |
| `declared[].contentCode` | string | No | Codice identificativo del tipo di contenuto. Solo per prodotto APT000903 |
| `declared[].packagingCode` | string | No | Codice dell’imballaggio solo per prodotti internazionali |
| `cashAmount` | string | No | Importo del contrassegno, Eventualmente vuoto |
| `cashType` | string | No | Tipo contrassegno. Eventualmente vuoto.<br>Valori:<br>CON = contanti<br>ACM = assegno circolare intestato al mittente<br>ABM = assegno bancario intestato al mittente |
| `amount` | string | No | Valore della spedizione per internazionali in dollari |
| `declaredShipmentDate` | datetime | No | formato UTC: YYYY-MM-DDTH24:mm:ssZ -> indica l'orario UTC (greenwich) |
| `international` | object | No | Oggetto json presente solo per gli internazionali contenente le informazioni di base della spedizione |
| `international.receiverType` | string | Sì | Obbligatorio solo per internazionali.<br>Valori<br>“retailDelivery”<br>“businessDelivery” |
| `international.contentCode` | string | No | Codice identificativo del tipo di contenuto. Obbligatorio solo per i prodotti internazionali APT000904 e APT001013 |

#### 2.6.2 Response

| Campo | Tipo | Obbl. | Descrizione |
|---|---|---|---|
| `channel` | string | Sì | Stesso valore passato in request |
| `contractCode` | string | Sì | Codice del contratto passato in input |
| `costCenterCode` | string | Sì | Stesso valore passato in request |
| `product` | string | Sì | Stesso valore passato in request |
| `services[]` | array di string | Sì | Elenco dei codici servizio accessorio compatibili per la configurazione in input |
| `serviceMap{}` | map | No | Mappa di mappe dei servizi accessori. Sono gli stessi del campo precedente ma con eventuali parametri di dettaglio. Al momento vengono riportati i parametri previsti per Last Mile Delivery. Per LMD AnyTime (APT000988) non verranno restituiti parametri |
| `serviceMap{}.<CodiceServizioAccessorio>{}` | object | Sì | Mappa json del servizio accessorio. Se il servizio accessorio non prevede parametri viene restituito come mappa vuota es. “APT000905”:{} |
| `serviceMap{}.<CodiceServizioAccessorio>{}.deliveryDate` | date | No | Data di consegna minima, formato YYYY-MM-dd.<br>Es. ”2020-03-28” |
| `serviceMap{}.<CodiceServizioAccessorio>{}.deliveryRangeFromMin` | string | No | In formato HH24:mm<br>Es. 14:30<br>Orario minimo di consegna nella giornata delivery_date |
| `serviceMap{}.<CodiceServizioAccessorio>{}.deliveryRangeFromMax` | string | No | In formato HH24:mm<br>Es. 18:30<br>Orario massimo selezionabile come orario di inizio consegna nella giornata delivery_date |
| `serviceMap{}.<CodiceServizioAccessorio>{}.deliveryPeriod` | integer | No | Fascia oararia di consegna in minuti |
| `serviceMap{}.<CodiceServizioAccessorio>{}.deliveryPeriodStep` | integer | No | Step di modifica della fascia oraria in minuti |
| `serviceMap{}.<CodiceServizioAccessorio>{}.fixedDeliveryDate` | boolean | No | Indica se la data di consegna restituita in output (delivery_date) può essere modificata |
| `compatibilities` | object | Sì | Per detail>=2<br>Oggetto composto da elementi chiave valore, in cui la chiave è il codice del servizio accessorio ed il valore è l’array di stringhe dei codici servizio accessorio compatibili |
| `compatibilities.<codiceServizioAccessorio>[]` | array di string | Sì | Elenco dei servizi accessori compatibili. |
| `constraint` | object | No | Per detail>=2<br>Oggetto composto da elementi chiave valore, in cui la chiave è il codice del servizio accessorio ed il valore è un elenco di oggetti json con i dati di constraint. Al momento solo per i sevizi accessori<br>- Contrassegno APT000918<br>- Copertura Full APT000919 |
| `constraint.<codiceServizioAccessorio>` | object | No | Elenco degli oggetti con i dati di constraint |
| `constraint.<codiceServizioAccessorio>.<codiceNazione>` | object | Sì | Paese su cui è possibile avere il contrassegno |
| `constraint.<codiceServizioAccessorio>.<codiceNazione>.<CodiceDelModoDiPagamento>oppure“amount”perCoperturaFull` | string | Sì | Soglia massima per il metodo di pagamento abilitato o per la Copertura Full |
| `carrier` | string | No | Solo per prodotti internazionali. È il vettore individuato per la spedizione. Deve essere riportato nella request di creazione della ldv |
| `Items_number` | integer | No | Solo per prodotti internazionali. Se maggiore di zero indica che devono essere inseriti gli articoli nella spedizione EUE |

## 3. Struttura Servizi accessori

### 3.1 Anagrafica servizi accessori

Ogni spedizione prevede la possibilità di associare al prodotto uno o più servizio accessori, a seconda della compatibilità sia con il prodotto che con altri servizi accessori.

Anche per i servizi accessori è previsto un codice aptus identificativo, che talvolta può prevedere dei parametri caratteristici del servizio.

Inoltre, ogni servizio è caratterizzato da un codice alfanumerico di 3 caratteri definito tripletta. Ogni tripletta identifica il singolo servizio accessorio, oppure la combinazione tra più servizi accessori.

Negli allegati viene riportato l’elenco dei servizi accessori previsti per le spedizioni nazionali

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

<details>
<summary>Matrice di compatibilità tra servizi accessori (6 KB)</summary>

```json
{
  "APT000905": [
    "APT000905",
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000914",
    "APT000913",
    "APT000927",
    "APT000930",
    "APT000946"
  ],
  "APT000906": [
    "APT000906",
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000914",
    "APT000913",
    "APT000927",
    "APT000930",
    "APT000945",
    "APT000946"
  ],
  "APT000907": [
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000914",
    "APT000913",
    "APT000927",
    "APT000930",
    "APT000945",
    "APT000946"
  ],
  "APT000918": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000949",
    "APT000946",
    "APT000955",
    "APT000956"
  ],
  "APT000919": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000928",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000949",
    "APT000947",
    "APT000948",
    "APT000946"
  ],
  "APT000912": [
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000914",
    "APT000913",
    "APT000927",
    "APT000930",
    "APT000945",
    "APT000946"
  ],
  "APT000929": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946"
  ],
  "RIT": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946"
  ],
  "APT000908": [
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000945",
    "APT000946"
  ],
  "APT000914": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946"
  ],
  "APT000913": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946"
  ],
  "APT000910": [
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000930",
    "APT000945",
    "APT000946"
  ],
  "APT000911": [
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000911",
    "APT000930",
    "APT000945",
    "APT000946"
  ],
  "APT000927": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946"
  ],
  "APT000928": [
    "APT000919",
    "APT000928",
    "APT000930",
    "APT000946"
  ],
  "APT000930": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000928",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000949",
    "APT000947",
    "APT000948",
    "APT000946"
  ],
  "APT000909": [
    "APT000918",
    "APT000919",
    "APT000929",
    "RIT",
    "APT000914",
    "APT000913",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946"
  ],
  "APT000945": [
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000949",
    "APT000946",
    "APT000962",
    "APT000955",
    "APT000956",
    "APT000972"
  ],
  "APT000949": [
    "APT000918",
    "APT000919",
    "APT000930",
    "APT000945",
    "APT000949"
  ],
  "APT000947": [
    "APT000919",
    "APT000930",
    "APT000947"
  ],
  "APT000948": [
    "APT000919",
    "APT000930",
    "APT000948"
  ],
  "APT000946": [
    "APT000905",
    "APT000906",
    "APT000907",
    "APT000918",
    "APT000919",
    "APT000912",
    "APT000929",
    "RIT",
    "APT000908",
    "APT000914",
    "APT000913",
    "APT000910",
    "APT000911",
    "APT000927",
    "APT000930",
    "APT000909",
    "APT000945",
    "APT000946",
    "APT000962",
    "APT000971",
    "APT000955",
    "APT000956",
    "APT000972",
    "APT000928",
    "APT000979",
    "APT000980",
    "APT000981"
  ],
  "APT000939": [
    "APT000939",
    "APT000955",
    "APT000956",
    "APT000972"
  ],
  "APT000955": [
    "APT000939",
    "APT000955",
    "APT000972",
    "APT000945",
    "APT000946",
    "APT000961",
    "APT000962",
    "APT000918"
  ],
  "APT000956": [
    "APT000939",
    "APT000956",
    "APT000972",
    "APT000945",
    "APT000946",
    "APT000961",
    "APT000962",
    "APT000918"
  ],
  "APT000972": [
    "APT000939",
    "APT000955",
    "APT000956",
    "APT000972",
    "APT000945",
    "APT000946"
  ],
  "APT000971": [
    "APT000971",
    "APT000946"
  ],
  "APT000961": [
    "APT000961",
    "APT000955",
    "APT000956"
  ],
  "APT000962": [
    "APT000962",
    "APT000945",
    "APT000946",
    "APT000955",
    "APT000956"
  ],
  "APT000979": [
    "APT000919",
    "APT000979",
    "APT000946"
  ],
  "APT000980": [
    "APT000919",
    "APT000980",
    "APT000946"
  ],
  "APT000981": [
    "APT000919",
    "APT000981",
    "APT000946"
  ]
}
```

</details>

## 4. Tabelle di Codifica

Di seguito le tabelle con i campi oggetto di codifica o con valori predeterminati.

### 4.1 Errori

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
| 140 | Servizi accessori non previsti da contratto |  |
| 141 | Servizi accessori non compatibili |  |
| 142 | Barcode duplicato |  |
| 143 | Dati di spedizione non compatibili con i servizi accessori |  |
| 144 | Dati del destinatario dell’andata non compatibili con il mittente del ritorno |  |

## 5. EndPoint

Di seguito la risoluzione degli endpoint

I servizi devono essere sempre richiamati tramite hostname e mai da IP

| Ambiente | Ip | Endpoint |
|---|---|---|
| Sviluppo | 10.60.168.69<br>(risolto da DNS) | http://waybill-service-ou.app.svil.pcl.openshift.aztestposte |
| Collaudo | 10.60.168.133<br>(risolto da DNS) | http://waybill-service-ou.app.coll.pcl.openshift.aztestposte |
| Certificazione | 10.60.170.69<br>(risolto da DNS) | https://waybill-service-ou.app.pcl.openshift.azpostecert |
| Produzione | 10.60.97.117 | http://waybill-service-ou.apppcl.az.prod.digital.poste |

---

## 6. Allineamento al codice

I tracciati del servizio di creazione della lettera di vettura sono allineati al DTO `CreateWaybillWSRequest` di `waybill-service-ou` e alle validazioni a valle (`check-file`, `customs-check`).


### 6.1 Base della verifica

Verifica del 05/11/2026 sui repository BEP `posteitaliane.ghe.com/SVILUPPO` (fetch HTTPS, analisi su copie `git archive`). Il contenuto della versione 2.0 è interamente compreso nella 2.1 (verifica per confronto dei due docx).

| Componente | Ruolo | Commit |
|---|---|---|
| `SP-BEP-AP00584_CHANNEL_waybill-service-ou` | Servizi REST del canale WEBSERVICE (`CreateWaybillWSRequest`) | `6099a8e` (02/11/2026) |
| `SP-BEP-AP00584_CHANNEL_waybill-maker` | Creazione della lettera di vettura | `c3e2ff3` (02/11/2026) |
| `SP-BEP-AP00584_WAYBILL_check-file` | Validazione di `accountKey` e `productId` | `4b6c11d` (02/11/2026) |
| `SP-BEP-AP00584_WAYBILL_customs-check` | Validazione internazionale di `accountKey` e `productId` | `eaa54b4` (03/11/2026) |
| `SP-BEP-AP00584_WAYBILL_create-data-ldv` | Riporto su anagrafica LdV (`contract_accountKey`, `customsDeclaration_items[].productId`) | `a6948d0` (02/11/2026) |
