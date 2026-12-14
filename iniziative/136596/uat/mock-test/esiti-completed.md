# Riepilogo esiti test mock

| ID | Scenario | sped | colli | ESITO |
|---|---|---|---|---|
| **A – Base** | | | | |
| S01 | Standard, single parcel: 1 parcel, no deliveryService, no cashOnDeliveryService | 1 | 1 | COMPLETED |
| S02 | Multi-parcel: 3 parcels, each with its own barcodes and weight | 1 | 3 | COMPLETED |
| S03 | Multi-parcel, decimal weights: weightOfUnit 1.5 / 2.25 / 0.4 kg | 1 | 3 | COMPLETED |
| S04 | No contacts: phone, SMS and e-mail empty on shipper and consignee | 1 | 1 | COMPLETED |
| S05 | Long values: streetNumber 10+ chars, city and companyName 40+ chars (within API limits) | 1 | 1 | ERRORI:<br>1289 "Il campo 'ragione_sociale' del destinatario non può superare i 40 caratteri",<br>1294 "Il campo 'localita' del destinatario non può superare i 30 caratteri",<br>1292 "Il campo 'numero_civico' del destinatario non può superare i 4 caratteri" |
| S06 | Zero weight: weightOfUnit = 0 | 1 | 1 | ERRORI: 1083 "Collo Peso fuori range (ammessi valori tra 0 e 9.999.900 grammi)" |
| S07 | Foreign shipper: shipperAddress.countryCode ≠ IT (e.g. AT, DE) | 1 | 1 | COMPLETED |
| S08 | Consignee pre-advice: consigneePreAdvice flags true with matching contact | 1 | 1 | COMPLETED |
| S09 | Shipment type: shipmentTypeIndicator = C, then X | 2 | 1 | 91: COMPLETED<br>92: COMPLETED |
| **B – Delivery services** | | | | |
| S10 | Saturday: deliveryService = 6 | 1 | 1 | COMPLETED |
| S11 | Evening: E | 1 | 1 | COMPLETED |
| S12 | Before 12:00: M | 1 | 1 | COMPLETED |
| S13 | Before 10:00: F | 1 | 1 | COMPLETED |
| S14 | By appointment: B, deliveryBookInRequired = true, consignee phone filled | 1 | 1 | COMPLETED |
| S15 | Delivery window (to be confirmed): W with date and time window | 1 | 1 | COMPLETED |
| S16 | Afternoon: A | 1 | 1 | COMPLETED |
| S17 | Other values (to be confirmed): D, 7, T | 3 | 1 | 172: COMPLETED<br>173: COMPLETED<br>174: COMPLETED |
| S18 | Signature handling: deliveryType = S, N, D | 3 | 1 | 181: COMPLETED<br>182: COMPLETED<br>184: COMPLETED |
| S19 | Pick-up point (to be confirmed): Z + consigneeAddress.pudoID | 1 | 1 | COMPLETED |
| **C – Cash on delivery** | | | | |
| S20 | COD, cash: amount 123.45 EUR, identifierForCODCollection = 3, IBAN and account holder | 1 | 1 | COMPLETED |
| S21 | COD, cheque: identifierForCODCollection = 5, 250.00 EUR | 1 | 1 | COMPLETED |
| S22 | COD amount 0: amount = 0 EUR | 1 | 1 | BEP:100-: Dati obbligatori mancanti: parametri errati in request: APT000918 |
| S23 | COD other currency (if possible): currency = CHF | 1 | 1 | COMPLETED |
| **D – Combinations** | | | | |
| S30 | Before 12:00 + COD: M + COD | 1 | 1 | COMPLETED |
| S31 | Before 10:00 + COD: F + COD | 1 | 1 | COMPLETED |
| S32 | Appointment + COD: B + COD | 1 | 1 | COMPLETED |
| S33 | Before 12:00 + multi-parcel: M, 3 parcels | 1 | 3 | COMPLETED |
| S34 | COD + multi-parcel: COD, 3 parcels | 1 | 3 | COMPLETED |
| S35 | Before 10:00 + COD + multi-parcel: F, COD, 3 parcels | 1 | 3 | COMPLETED |
| S36 | Appointment + multi-parcel: B, 3 parcels | 1 | 3 | COMPLETED |
| S37 | Pick-up point + COD (to be confirmed): Z, pudoID, COD | 1 | 1 | COMPLETED |
| **E – Barcode and date variants** | | | | |
| S40 | Empty consignor barcode: consignorsColloBarcode empty | 1 | 1 | COMPLETED |
| S41 | Empty europlate: europlateBarcode empty | 1 | 1 | COMPLETED |
| S42 | Europlate "0": europlateBarcode = "0" | 1 | 1 | COMPLETED |
| S43 | Multi-parcel, first europlate missing: 3 parcels, first europlate empty | 1 | 3 | COMPLETED |
| S44 | Multi-parcel, no barcodes: 3 parcels, consignor and europlate barcodes empty | 1 | 3 | COMPLETED |
| S45 | No entranceTimestamp: entranceTimestamp absent, clearanceTimestamp filled | 1 | 1 | COMPLETED |
| **F – Error and edge cases** | | | | |
| S50 | Consignee without city: consigneeAddress.city empty | 1 | 1 | Messaggio scartato, non mappabile (motivo=destinatario_assente, campi=[consigneeAddress.city (vuoto) -> spedizione.destinatario.localita] |
| S51 | Consignee without zip code: consigneeAddress.zipcode empty | 1 | 1 | Messaggio scartato, non mappabile (motivo=destinatario_assente, campi=[consigneeAddress.zipcode (vuoto) -> spedizione.destinatario.cap] |
| S52 | No consignee: consigneeAddress = null | 1 | 1 | Messaggio scartato, non mappabile (motivo=destinatario_assente, campi=[consigneeAddress (oggetto assente) -> spedizione.destinatario] |
| S53 | No parcel barcode: deliveryPartnerBarcode absent | 1 | 1 | "BEP:100" : "Collo id_ldv: Dati obbligatori mancanti: code" |
| S54 | Parcel count mismatch: numberOfHandlingUnits = 3 with 2 collis | 1 | 2 | COMPLETED |
| S55 | No shipper: shipperAddress = null | 1 | 1 | ERRORI:<br>1023 "Mittente CAP: Campo obbligatorio mancante",<br>1024 "Mittente Localita: Campo obbligatorio mancante",<br>1039 "Mittente Codice Nazione: Campo obbligatorio mancante",<br>1051 "Mittente Indirizzo: Campo obbligatorio mancante",<br>1052 "Mittente Ragione Sociale: Campo obbligatorio mancante",<br>1063 "Mittente Nazione: Campo obbligatorio mancante" |
| S56 | Shipper, one empty field: companyName, zipcode, city, street, countryCode (one shipment each) | 5 | 1 | 1100000000056: 1024 "Mittente Localita: Campo obbligatorio mancante"<br>2200000000056: 1052 "Mittente Ragione Sociale: Campo obbligatorio mancante"<br>3300000000056: 1039 "Mittente Codice Nazione: Campo obbligatorio mancante" e 1063 "Mittente Nazione: Campo obbligatorio mancante"<br>4400000000056: 1051 "Mittente Indirizzo: Campo obbligatorio mancante"<br>5500000000056: 1023 |
| S57 | Consignee, one empty field: companyName, street, countryCode (one shipment each) | 3 | 1 | 1100000000057: 1019 "Destinatario Ragione Sociale: Campo obbligatorio mancante"<br>2200000000057: 1064 "Destinatario Nazione: Campo obbligatorio mancante"<br>3300000000057: 1042 "Destinatario Indirizzo: Campo obbligatorio mancante" |
| S58 | Consignee, values too long: companyName 45 chars, streetNumber 8 chars, city 40 chars (one shipment each) | 3 | 1 | 1100000000058: 1294 "Il campo 'localita' del destinatario non può superare i 30 caratteri"<br>2200000000058: 1289 "Il campo 'ragione_sociale' del destinatario non può superare i 40 caratteri"<br>3300000000058: 1292 "Il campo 'numero_civico' del destinatario non può superare i 4 caratteri" |
| S59 | Parcel extremes: weightOfUnit = 10000 kg, length = 1000 cm, collis = null (one shipment each) | 3 | 1 | 1100000000059: 1173 "Dati Collo mancanti"<br>2200000000059: 1084 "Dimensioni superiori a 999.99 in Collo"<br>3300000000059: 1083 "Collo Peso fuori range (ammessi valori tra 0 e 9.999.900 grammi)" |
| **G – Customs** | | | | |
| S60 | Customs data: customsService filled, 500.00 EUR, shipper outside the EU, consignee in Italy | 1 | 1 | COMPLETED |
| S61 | Customs, other currency: as S60 with CHF | 1 | 1 | COMPLETED |
