# Test list: nuovi campi unità di misura (centesimi e grammi, ICD v13)

Iniziativa 141659 "RDS Pacchi", ICD_PREADVISING_LDV v13.

Run `RUN-UM-20261201-1135`, ambiente **sviluppo**, 01/12/2026.

## Oggetto del test

Il validatore calcola, dopo la normalizzazione del telefono, quattro nuovi campi unità di misura dai campi esistenti.
I campi esistenti restano invariati.

| Campo originale | Nuovo campo | Regola |
|---|---|---|
| `contrassegno/importo_contrassegno` (euro) | `importo_contrassegno_centesimi` | ×100, intero, HALF_UP |
| `assicurata/importo_assicurata` (euro) | `importo_assicurata_centesimi` | ×100, intero, HALF_UP |
| `internazionale/valore_spedizione` (euro) | `valore_spedizione_centesimi` | ×100, intero, HALF_UP |
| `collo/peso` | `peso_grammi` | canali in kg ×1000, canali in grammi arrotondato, altri canali non calcolato |

Orchestratore e smistatore propagano i nuovi campi unità di misura fino a `preadvising.completed` e `preadvising.completed.poste` /
`preadvising.completed.sda`.

Versioni in sviluppo e collaudo: validatore `e039828`, orchestratore `ff4e70e`, smistatore `7d747fd`.

## Metodo

- Per ogni caso: copia di un evento reale di `preadvising.pre-enrichment` di sviluppo, con dati personali sostituiti
  (`TEST99 ...`), `id_preadvising` `99000000-...`, `rif_spedizione` `99GEM...` e LDV `99GM...`. La copia viene
  iniettata su `preadvising.pre-enrichment` con gli stessi header dell'originale.
- Lettura in sola lettura, senza consumer group, di `preadvising.enrichment` (uscita del validatore e dei passi),
  `preadvising.completed`, `preadvising.completed.poste` e `preadvising.completed.sda`.
- Non regressione: confronto del `completed` della copia con il `completed` dell'evento originale, escludendo
  identificativi, date, dati anonimizzati e campi di normalizzazione dell'indirizzo.
- Collaudo: **solo lettura** del traffico reale dopo il rilascio (nessuna iniezione).
- JSON completi di ogni passo nella cartella temporanea della sessione (`evidenze-gemelli/`), non versionati perché
  contengono anche dati arricchiti a valle. Qui sotto i soli blocchi di importi e pesi.

## Casi ed esito

| Caso | Canale | Cosa verifica | Esito |
|---|---|---|---|
| TC-UM-001 | PDB | i 4 nuovi campi valorizzati, dal validatore fino a `completed.poste` | **OK** |
| TC-UM-002 | PDW | `peso_grammi` da kg; nuovi campi degli importi assenti se l'importo è vuoto | **OK** |
| TC-UM-003 | OMP | nuovi campi calcolati secondo la configurazione (OMP tra i canali in kg) | **OK rispetto alla regola, da confermare l'unità di OMP** (vedi note) |
| TC-UM-004 | TUP | nessun peso e nessun importo: nessun nuovo campo, nessun errore | **OK** |
| TC-UM-005 | EUD_INVIOSYSTEM | `peso_grammi` uguale al peso già in grammi (nessuna conversione) | **OK sul validatore**; non arriva al `completed` per scarto BEP 101 "barcode non conforme" del dato di test |
| TC-UM-006 | OMP, PDW | non regressione del `completed` rispetto all'evento originale | **OK** (vedi note) |
| TC-UM-007 | PDB (collaudo, traffico reale) | nuovi campi presenti e corretti sul `completed` dopo il rilascio | **OK** dalle 11:43 |

## Evidenze

### TC-UM-001, PDB (`99000000-0000-4000-8000-000012135302`)

Ingresso (`pre-enrichment`), contrassegno e assicurata aggiunti al caso di test:

```json
{"contrassegno": {"importo_contrassegno": 123.45},
 "assicurata": {"importo_assicurata": 258.23},
 "internazionale": {"valore_spedizione": 799.0},
 "collo": [{"peso": 1.0}]}
```

Uscita validatore (`enrichment`, `validato`), `completed` e `completed.poste`, identici:

```json
{"contrassegno": {"importo_contrassegno": 123.45, "importo_contrassegno_centesimi": 12345},
 "assicurata": {"importo_assicurata": 258.23, "importo_assicurata_centesimi": 25823},
 "internazionale": {"valore_spedizione": 799, "valore_spedizione_centesimi": 79900},
 "collo": [{"peso": "1.0", "peso_grammi": 1000}]}
```

### TC-UM-002, PDW (`...000012135303`)

Ingresso: `"collo": [{"peso": 25.0}]`, contrassegno e assicurata senza importo.
Uscita `completed` e `completed.poste`: `"collo": [{"peso": "25.0", "peso_grammi": 25000}]`; i nuovi campi degli importi
non compaiono (importo vuoto).

### TC-UM-003, OMP (`...000012135301`)

Ingresso: `"contrassegno": {"importo_contrassegno": "4720"}`, `"assicurata": {"importo_assicurata": "1560"}`,
`"collo": [{"peso": "128"}]`.

Uscita `completed` e `completed.poste`:

```json
{"contrassegno": {"importo_contrassegno": 4720, "importo_contrassegno_centesimi": 472000},
 "assicurata": {"importo_assicurata": 1560, "importo_assicurata_centesimi": 156000},
 "collo": [{"peso": "128", "peso_grammi": 128000}]}
```

### TC-UM-004, TUP (`...000012135304`)

Ingresso senza peso e senza importi. Uscita validatore: nuovi campi `null`; `completed` e `completed.poste`: nuovi campi assenti.

### TC-UM-005, EUD_INVIOSYSTEM (run precedente, `...000012104704`)

Ingresso: colli con peso `3000`, `5000`, `7000` (grammi); importi `0`.
Uscita validatore: `peso_grammi` `3000`, `5000`, `7000`; `importo_*_centesimi` `0`.
Esito successivo: `ST_R0006`, errore `BEP:101 Collo id_ldv: Dati non conformi: barcode` (LDV inventata, non valida per BEP).

### TC-UM-006, non regressione

| Canale | Campi sul completed originale / copia | Differenze |
|---|---|---|
| OMP | 42 / 47 | +3 nuovi campi; +2 campi di esito normalizzazione (indirizzo inventato); valori uguali con formato diverso: `peso` `"128.0"` -> `"128"` |
| PDW | 67 / 72 | +1 nuovo campo; +4 campi di esito normalizzazione (indirizzo inventato); formato diverso: `lunghezza` `"55.0"` -> `"55"`, `profondita` `"30.0"` -> `"30"`, `articolo.valore` `"0.0"` -> `"0"` |

La differenza di formato non dipende dai nuovi campi unità di misura: validatore e normalizzazione producono gli stessi valori del 25-27/11;
cambia il risultato del merge dell'orchestratore, dove la policy della normalizzazione (`campi-inclusi`) oggi aggiorna
solo i campi dell'indirizzo e il peso resta quello del validatore. Valori numerici identici.
In entrambi i `completed` c'è un campo `x_canary_<casuale>` con nome diverso a ogni messaggio: è presente anche negli
originali, non è legato a questa modifica.

### TC-UM-007, collaudo (sola lettura)

- Fino alle 11:40 nessun messaggio con nuovi campi (rilascio non ancora attivo).
- `preadvising.completed` partizione 1 offset 94077 e partizione 0 offset 94501, canale PDB, 01/12 11:43:
  `{"assicurata": {"importo_assicurata": 100, "importo_assicurata_centesimi": 10000}, "collo": [{"peso": "13.000", "peso_grammi": 13000}]}`.

## Note e punti aperti

1. **Unità di OMP (TC-UM-003).** Il calcolo segue la regola (OMP tra i canali in kg, importi ×100), ma i valori
   del caso (peso `128`, contrassegno `4720`, assicurata `1560`, interi) fanno pensare a grammi e centesimi già all'origine.
   Da confermare: se OMP è già in grammi va spostato in `UNITA_PESO_CANALI_GRAMMI` (solo configurazione); se anche gli
   importi OMP sono in centesimi serve una regola per canale sugli importi, oggi non prevista.
2. **Canali SDA (IF, IS, IE).** Nessun evento recente nel `pre-enrichment` di sviluppo: non coperti da questo run.
3. **Mongo.** Il salvataggio dei nuovi campi unità di misura in `enrichment_events` e `dichiarato_events` è verificato da codice e test
   dell'orchestratore; il database di sviluppo non è raggiungibile dalla postazione.

## Run in collaudo (sola lettura)

Run `RUN-UM-COLL-20261201`, ambiente **collaudo**, 01/12/2026, lettura alle 12:05 (messaggi fino alle 12:03:52).

EUD_INVIOSYSTEM escluso su indicazione di Diego.

Esiti aggiornati con la seconda lettura del traffico (run `RUN-UM-COLL2-20261201`, messaggi fino alle 14:49): vedi
"Seconda lettura (01/12/2026 ore 14:52)" in fondo a questa sezione.

### Metodo

- Nessuna produzione, nessuna iniezione, nessuna scrittura su DB. Consumer Kafka senza group id (`assign` + `seek` da
  `max(beginning, end - 2500)` per partizione), `enable_auto_commit=False`.
- Topic letti: `preadvising.pre-enrichment`, `preadvising.enrichment`, `preadvising.completed`,
  `preadvising.completed.poste`, `preadvising.completed.sda` (pre-enrichment dal 20/11, completed dal 23/11).
- Per ogni `id_preadvising` entrato in `pre-enrichment` dopo le 11:43: uscita del validatore in `enrichment` (messaggio
  senza header `__TypeId__`), uscita della normalizzazione (header `PreAdvisingKafkaDTO`), `completed`,
  `completed.poste`, `completed.sda`. Il nuovo campo atteso è calcolato dal campo originale del `pre-enrichment` con la regola
  (×100 o ×1000 con `HALF_UP` su `Decimal`, canali in grammi arrotondati, altri canali nessun nuovo campo) e confrontato,
  spedizione per spedizione e collo per collo, con ogni topic; si verifica anche che il campo originale non cambi valore.
- Non regressione: per PDB, 200 `completed` / `completed.poste` prima delle 11:43 contro i 46 dopo; confronto dei
  percorsi dei campi e della firma tipo/formato dei valori, esclusi identificativi, date, dati personali e campi di
  normalizzazione dell'indirizzo.
- JSON completi (raw per topic e per id, passo per passo) solo nella cartella temporanea della sessione
  (`evidenze-gemelli-collaudo/`), non versionati. Qui sotto solo importi e pesi.

### Traffico dopo il rilascio

Primo nuovo campo: `enrichment` p0/408272 alle 11:43:50, `completed` p1/94077 alle 11:43:51, `completed.poste` p1/86986 alle
11:43:52. Nessun nuovo campo prima delle 11:43:50 su nessun topic.

Dalle 11:43 alle 12:03 sono entrati in `pre-enrichment` **46 preadvising, tutti PDB** (una spedizione e un collo
ciascuno). Nessun messaggio su `completed.sda` dal 25/11. Ultimo evento degli altri canali, tutti prima del rilascio:

| Canale | Ultimo `pre-enrichment` | Nel periodo letto |
|---|---|---|
| EUD_INVIOFILE | 01/12 11:40 | 134 |
| ILP | 01/12 11:36 | 34 |
| TUP | 01/12 09:28 | 8 |
| PDW | 30/11 16:57 | 40 |
| PDB_INVIOFILE | 30/11 16:50 | 1 |
| PDB_INVIOEASY | 30/11 15:45 | 1 |
| RTZ | 30/11 15:08 | 42 |
| PDB_INVIOSYSTEM | 30/11 12:10 | 1 |
| OMP | 30/11 10:43 (`completed` 30/11 18:18) | 49 |
| IE | 25/11 12:19 | 8 |
| IS | 24/11 18:03 | 4 |
| IF | nessuno in `pre-enrichment` (1 in `enrichment`) | 0 |
| BNC, PDB_STAMPAMASSIVA | nessuno | 0 |

### Casi ed esito

| Caso | Canale | Cosa verifica | Esito in collaudo |
|---|---|---|---|
| TC-UM-001 | PDB | nuovi campi valorizzati dal validatore a `completed.poste` | **OK** su 46/46: `peso_grammi` 46, `importo_assicurata_centesimi` 2, `valore_spedizione_centesimi` 1. **Contrassegno non coperto**: nessun PDB con contrassegno dopo il rilascio |
| TC-UM-002 | PDW | `peso_grammi` da kg, importi vuoti senza nuovo campo | **Non eseguito**: nessun PDW dopo il rilascio |
| TC-UM-003 | OMP | nuovi campi secondo la configurazione (OMP in kg) | **Non eseguito**: nessun OMP dopo il rilascio. Valori reali pre-rilascio riportati sotto |
| TC-UM-004 | TUP | nessun peso e nessun importo, nessun nuovo campo | **Non eseguito** su TUP (nessun evento dopo il rilascio). La parte "importo vuoto, nuovo campo assente" è **OK** su PDB: 44 assicurate vuote, 45 valori spedizione vuoti, nuovo campo `null` sul validatore e assente su `completed`/`completed.poste` |
| TC-UM-005 | EUD_INVIOSYSTEM | `peso_grammi` uguale al peso in grammi | **Escluso** su indicazione di Diego |
| TC-UM-006 | PDB | non regressione del `completed` | **OK** (vedi note): stessi percorsi e formati dei campi originali; nuovi solo i 3 nuovi campi più campi di normalizzazione indirizzo |
| TC-UM-007 | PDB | nuovi campi sul `completed` dopo il rilascio | **OK** dalle 11:43:51, nessun nuovo campo prima |
| TC-UM-C-001 | PDB | stessi valori tra validatore, `completed`, `completed.poste` | **OK** su 46/46 |
| TC-UM-C-002 | PDB | arrotondamento `peso_grammi` con pesi piccoli e decimali | **OK**: `0.001` -> `1`, `0.01` -> `10`, `0.1` -> `100`, `0.5` -> `500`, `4.74` -> `4740`. Nessun caso con mezzo grammo (HALF_UP non esercitato al limite) |
| TC-UM-C-003 | IF, IS, IE | nuovi campi su `completed.sda` (canali SDA in kg) | **Non eseguito**: nessun evento dopo il rilascio, `completed.sda` fermo al 25/11 |
| TC-UM-C-004 | PDB_INVIOEASY, PDB_INVIOFILE, PDB_INVIOSYSTEM, EUD_INVIOFILE | `peso_grammi` = peso arrotondato, senza conversione | **Non eseguito**: nessun evento dopo il rilascio |
| TC-UM-C-005 | ILP | `peso_grammi` da kg, `valore_spedizione_centesimi` | **Non eseguito**: ultimo ILP alle 11:36 |
| TC-UM-C-006 | RTZ, TUP | canali fuori dalle liste: nessun `peso_grammi` | **Non eseguito**: nessun evento dopo il rilascio |
| TC-UM-C-007 | tutti | errore su un campo non blocca gli altri | **Non eseguito**: nessun valore non numerico dopo il rilascio (prima del rilascio IE ne aveva, vedi punti aperti) |

### Evidenze

Formato: `[originale, nuovo campo]`; `ASSENTE` = chiave non presente nel messaggio.

PDB con assicurata. `pre-enrichment` p0/283532, `enrichment` validato p0/408272, `completed` p1/94077,
`completed.poste` p1/86986 (stesso esito per `pre-enrichment` p0/283531, `completed` p0/94501):

```json
{"pre-enrichment":  {"importo_assicurata": [100.0, "ASSENTE"], "valore_spedizione": [null, "ASSENTE"], "collo": [[13.0, "ASSENTE"]]},
 "validato":        {"importo_assicurata": [100.0, 10000],     "valore_spedizione": [null, null],      "collo": [[13.0, 13000]]},
 "completed":       {"importo_assicurata": [100, 10000],       "valore_spedizione": [null, "ASSENTE"], "collo": [["13.000", 13000]]},
 "completed.poste": {"importo_assicurata": [100, 10000],       "valore_spedizione": [null, "ASSENTE"], "collo": [["13.000", 13000]]}}
```

PDB con valore spedizione. `pre-enrichment` p0/283543, validato p2/397682, `completed` p2/92976, `completed.poste`
p0/87001:

```json
{"pre-enrichment":  {"importo_assicurata": [null, "ASSENTE"], "valore_spedizione": [12.0, "ASSENTE"], "collo": [[0.1, "ASSENTE"]]},
 "validato":        {"importo_assicurata": [null, null],      "valore_spedizione": [12.0, 1200],      "collo": [[0.1, 100]]},
 "completed":       {"importo_assicurata": [null, "ASSENTE"], "valore_spedizione": [12, 1200],        "collo": [["0.100", 100]]},
 "completed.poste": {"importo_assicurata": [null, "ASSENTE"], "valore_spedizione": ["12", 1200],      "collo": [["0.100", 100]]}}
```

PDB peso piccolo, importi vuoti. `pre-enrichment` p0/283533, validato p0/408274, `completed` p0/94502,
`completed.poste` p1/86987:

```json
{"pre-enrichment":  {"importo_assicurata": [null, "ASSENTE"], "valore_spedizione": [null, "ASSENTE"], "collo": [[0.01, "ASSENTE"]]},
 "validato":        {"importo_assicurata": [null, null],      "valore_spedizione": [null, null],      "collo": [[0.01, 10]]},
 "completed":       {"importo_assicurata": [null, "ASSENTE"], "valore_spedizione": [null, "ASSENTE"], "collo": [["0.010", 10]]},
 "completed.poste": {"importo_assicurata": [null, "ASSENTE"], "valore_spedizione": [null, "ASSENTE"], "collo": [["0.010", 10]]}}
```

Pesi in ingresso dei 46 PDB: `1.0` (21), `4.74` (10), `0.5` (4), `2.0` (4), `0.001` (2), `0.01` (2), `13.0` (2), `0.1` (1);
tutti con `peso_grammi` = peso × 1000. Blocco `contrassegno` assente in tutti i 46.

Non regressione PDB (200 prima / 46 dopo):

| Topic | Campo originale | Firma prima | Firma dopo |
|---|---|---|---|
| `completed` | `collo/peso` | stringa a 3 decimali (200) | stringa a 3 decimali (46) |
| `completed` | `assicurata/importo_assicurata` | intero (4) | intero (2) |
| `completed` | `internazionale/valore_spedizione` | intero (8), decimale (2) | intero (1) |
| `completed.poste` | `collo/peso` | stringa a 3 decimali (200) | stringa a 3 decimali (46) |
| `completed.poste` | `assicurata/importo_assicurata` | `null` (199), intero (1) | `null` (44), intero (2) |
| `completed.poste` | `internazionale/valore_spedizione` | `null` (191), stringa intera (7), stringa a 1 decimale (2) | `null` (45), stringa intera (1) |

Campi nuovi dopo il rilascio: i 3 nuovi campi e, fuori perimetro nuovi campi, `destinatario/mittente.indirizzo_completo_normalizzato`
e (solo `completed`) `nome_via_normalizzato`. Campi "spariti" (`contrassegno/*`, `internazionale/b2b_b2c`, `articolo/*_descr`,
`cliente/swift` ecc.): dipendono dal contenuto dei 46 messaggi (nessun contrassegno, pochi internazionali), non dal rilascio.
`int_routing_barcode` valorizzato in 11/46: arriva già valorizzato dal `pre-enrichment` (presente anche prima, ultimo il 30/11).

### OMP: valori reali osservati (pre-rilascio, nessun nuovo campo calcolato)

49 eventi OMP in `pre-enrichment` dal 23/11 al 30/11, `id_canale` `RDS` (3 senza `id_canale`), un collo ciascuno, blocco
`internazionale` sempre assente. Il `completed` riporta gli stessi valori. Due forme distinte:

| Periodo | Esempi `peso` | Esempi `importo_contrassegno` | Esempi `importo_assicurata` | Eventi |
|---|---|---|---|---|
| 23/11 13:00 - 27/11 11:55 | `"0.044"`, `"0.05"`, `"0.08"`, `"0.25"`, `"0.8"`, `"1.5"` | `"120.00"`, `"250.00"`, `"550.00"` | `"120.00"`, `"280.00"`, `"1200.00"` | 39 |
| 27/11 12:54 - 30/11 18:18 | `"250"`, `"200"`, `"1500"`, `"20"`, `"1"`, `"5"` | `"25000"`, `"26000"`, `"20522"`, `"2626"`, `"40000"` | `"25000"`, `"28000"`, `"10525"`, `"2525"`, `"35000"` | 10 |

Con la configurazione attuale (OMP tra i canali in kg, importi ×100) un evento della seconda forma darebbe, per esempio,
`peso` `"250"` -> `peso_grammi` `250000` e `importo_assicurata` `"25000"` -> `2500000`. Non osservato in collaudo
dopo il rilascio perché non è arrivato nessun OMP. Si riporta senza decidere.

### Anomalie

Nessuna sui nuovi campi unità di misura: su 46/46 preadvising PDB nuovo campo corretto, presente dove atteso, assente dove l'originale è vuoto,
uguale fra validatore, `completed` e `completed.poste`; campi originali con lo stesso valore.

Osservazioni, non legate ai nuovi campi unità di misura:

1. **`null` contro assente.** Il validatore serializza il nuovo campo non calcolato come `null` (`importo_assicurata_centesimi: null`),
   `completed` e `completed.poste` omettono la chiave. Coerente con lo sviluppo (TC-UM-004).
2. **Formato di `valore_spedizione` su `completed.poste`.** Stringa (`"12"`) mentre su `completed` è numero (`12`); il nuovo campo
   è intero (`1200`) su entrambi. Formato già presente prima del rilascio.
3. **Normalizzazione indirizzo sul `completed`.** `indirizzo_completo_normalizzato` compare sul `completed` dalle 11:45 (15/46);
   la normalizzazione lo produceva già dal 24/11 ma prima non arrivava al `completed`. Effetto del merge
   dell'orchestratore `ff4e70e`, fuori perimetro dei nuovi campi unità di misura: da confermare che sia voluto.

### Punti aperti

1. **Canali non coperti in collaudo**: PDW, OMP, TUP, ILP, RTZ, IF/IS/IE, BNC, PDB_INVIOEASY/FILE/SYSTEM, PDB_STAMPAMASSIVA,
   EUD_INVIOFILE e il contrassegno su PDB. Da ripetere la lettura quando c'è traffico di questi canali (stessi script).
2. **Unità di OMP**: in collaudo convivono le due forme della tabella sopra; dal 27/11 12:54 solo interi senza decimali.
3. **Valori sospetti sui canali SDA (pre-rilascio)**: IS con `peso` `1000` (4 eventi) e IE con `peso` `100000`/`100080`
   (6 eventi): stesso dubbio grammi/kg di OMP (IF/IS/IE sono configurati in kg: `1000` darebbe `1000000` g). IE ha anche
   valori non numerici negli importi e nel peso (`importo_contrassegno` `"EU"`, `valore_spedizione` `"T"`, `peso` `"AQ001"`),
   probabile disallineamento del tracciato in ingresso: quando arriveranno, sono il caso per verificare TC-UM-C-007.

### Esempio completo di completed (anonimizzato)

`preadvising.completed` partizione 1 offset 94077, 01/12/2026 11:43:51, canale PDB, primo messaggio dopo il rilascio con `peso_grammi` e `importo_assicurata_centesimi` (nessun PDB dopo il rilascio ha anche `valore_spedizione_centesimi` insieme all'assicurata). Anonimizzato: anagrafiche, indirizzi, telefoni, CF/P.IVA e normalizzazione indirizzo in `TEST99 ...`; id, LDV, codici cliente e coordinate sostituiti con `99...` della stessa lunghezza; tolto `x_canary_*`. Importi, pesi, canale, prodotto, servizi, CAP e provincia reali. Il `completed.poste` dello stesso id è nel foglio "Esempio PDB completed" dell'Excel di collaudo.

```json
{
 "canale": "PDB",
 "id_preadvising": "99000000-0000-4000-8000-990000000001",
 "cliente": {
  "id_cliente_ldv": "99002",
  "codice_auc": "9999999003",
  "partita_iva": "99999999999",
  "codice_fiscale": "99999999999",
  "ragione_sociale": "TEST99 RAGIONE_SOCIALE",
  "iban": "TEST99 IBAN",
  "codice_contratto_poste": "999-99999004",
  "codice_postazione": "99002",
  "id_postazione": "99002",
  "id_listino": "9999-9999-99005",
  "technical_id": "999999-99999006",
  "logica_prezzo": "Volumi Promessi"
 },
 "ritiro": [
  {}
 ],
 "spedizione": [
  {
   "numero_colli": 2,
   "rif_spedizione": "99999007",
   "id_ldv_tt": "9999999999999999999008",
   "centro_costo": "999-99999009",
   "nome_centro_costo": "TEST99 NOME_CENTRO_COSTO",
   "descrizione_contenuto": "DDT ",
   "ora_spedizione": "10:42:53",
   "codice_servizio_pagamento": "ZPOS",
   "tipo_spedizione": "NAZ",
   "data_ordine": "2026-12-01 10:43:45",
   "data_spedizione": "2026-12-01",
   "data_inserimento": "2026-12-01",
   "ultimo_stato": "Emessa",
   "codice_prodotto": "PBE",
   "codice_prodotto_aptus": "APT000901",
   "flag_stampa_ddt": "N",
   "url_pdf_ddt": "9999999/999-99999999/9999-99-99/9999999999999.010",
   "mittente": {
    "ragione_sociale": "TEST99 RAGIONE_SOCIALE",
    "dug_normalizzato": "VIA",
    "indirizzo": "TEST99 INDIRIZZO",
    "descrizione_normalizzazione": "OK",
    "indirizzo_normalizzato": "TEST99 INDIRIZZO_NORMALIZZA",
    "numero_civico": "99",
    "cap": "20085",
    "cap_normalizzato": "20085",
    "provincia": "MI",
    "provincia_normalizzato": "MILANO",
    "localita": "TEST99 LOCALITA",
    "localita_normalizzato": "TEST99 LOCALITA_NORMALIZZAT",
    "indirizzo_normalizzato_tipo": "normalizzato",
    "codice_nazione": "ITA",
    "codice_nazione_iso_2": "IT",
    "codice_nazione_poste": "ITA1",
    "id_civico_normalizzato": "99",
    "longitudine_normalizzato": "9.99999011",
    "latitudine_normalizzato": "99.99999012",
    "frazionario_ufi_normalizzato": "99013",
    "cellulare_tipo": "vuoto",
    "cellulare_normalizzato_tipo": "vuoto",
    "telefono_tipo": "vuoto",
    "telefono_normalizzato_tipo": "vuoto",
    "id_cap_normalizzato": "9999",
    "id_comune_normalizzato": "9999",
    "id_provincia_normalizzato": "13",
    "dizione_telegrafica_comune_normalizzato": "TEST99 DIZIONE_TELEGRAFICA_",
    "id_toponimo_normalizzato": "9999016",
    "zone_id_normalizzato": "17",
    "frazionario_normalizzato": "99017",
    "ur_normalizzato": "TEST99 UR_NORMALIZZATO",
    "subzone_id_normalizzato": "B",
    "zone_type_normalizzato": "A",
    "esito_normalizzato": "1",
    "entita_normalizzato": "Civico",
    "qualita_normalizzato": "140",
    "frazionario_inesito_normalizzato": [
     {
      "frazionario": "99013",
      "categoria": 99,
      "descrizione": "Descritta"
     },
     {
      "frazionario": "99013",
      "categoria": 98,
      "descrizione": "Pacchi"
     }
    ],
    "indirizzo_completo_normalizzato": "TEST99 INDIRIZZO_COMPLETO_N",
    "nome_via_normalizzato": "TEST99 NOME_VIA_NORMALIZZAT",
    "esponente_normalizzato": "9",
    "fonte_normalizzato": "M",
    "civico_numerico_normalizzato": "99",
    "codice_tecnico_normalizzato": "9999",
    "codice_Belfiore_normalizzato": "9999",
    "cd_normalizzato": "TEST99 CD_NORMALIZZATO",
    "frazionario_cd_normalizzato": "99017",
    "modificato_normalizzato": "000011"
   },
   "destinatario": {
    "ragione_sociale": "TEST99 RAGIONE_SOCIALE",
    "referente": "TEST99 REFERENTE",
    "indirizzo": "TEST99 INDIRIZZO",
    "indirizzo_normalizzato": "TEST99 INDIRIZZO_NORMALIZZA",
    "descrizione_normalizzazione": "AMBIGUO",
    "cap": "80121",
    "cap_normalizzato": "80121",
    "provincia": "NA",
    "provincia_normalizzato": "NA",
    "localita": "TEST99 LOCALITA",
    "localita_normalizzato": "TEST99 LOCALITA_NORMALIZZAT",
    "indirizzo_normalizzato_tipo": "preavviso",
    "codice_nazione": "ITA",
    "codice_nazione_iso_2": "IT",
    "codice_nazione_poste": "ITA1",
    "telefono": "0600000099",
    "cellulare_tipo": "vuoto",
    "cellulare_normalizzato": "0600000099",
    "cellulare_normalizzato_tipo": "fisso",
    "telefono_tipo": "fisso",
    "telefono_normalizzato_tipo": "vuoto",
    "esito_normalizzato": "3"
   },
   "internazionale": {},
   "assicurata": {
    "spedizione_assicurata": "S",
    "importo_assicurata": 100,
    "importo_assicurata_centesimi": 10000
   },
   "consegna": {
    "filiale": "NF",
    "modifica_modalita": "S",
    "codice_servizio_accessorio": "MAP",
    "servizi_spedizione": "PP0|GSP",
    "contactless": "S",
    "id_fil_dest": "NF"
   },
   "collo": [
    {
     "id_ldv": "999999021",
     "id_ldv_madre": "9999999999022",
     "id_ldv_figlio": "9999999999999999999008",
     "tipo_collo": "F",
     "numero_colli_parz": "2",
     "peso": "13.000",
     "peso_grammi": 13000,
     "lunghezza": "1",
     "altezza": "1",
     "profondita": "1",
     "articolo": []
    }
   ],
   "transito": "N",
   "ritiro_contestuale": "N",
   "spedizione_a_valore": false
  }
 ],
 "id_canale": "WEBSERVICES",
 "dataInizioFlusso": "2026-12-01T10:43:46.596",
 "instantInizioFlusso": "2026-12-01T10:43:46.596Z",
 "flag_autoproduttore": "N",
 "versione_tracciato": 1
}
```

### Seconda lettura (01/12/2026 ore 14:52)

Run `RUN-UM-COLL2-20261201`, ambiente **collaudo**, lettura alle 14:52 del 01/12/2026, messaggi dalle 11:43 alle
14:49:23. Stesso perimetro e stesse regole del primo run; EUD_INVIOSYSTEM escluso (nessun evento comunque).

#### Metodo

- Sola lettura come nel primo run: consumer senza group id (`assign` + `seek` da `max(beginning, end - 2500)` per
  partizione), `enable_auto_commit=False`, nessuna produzione, nessuna scrittura su DB.
- Stessi topic: `preadvising.pre-enrichment`, `preadvising.enrichment`, `preadvising.completed`,
  `preadvising.completed.poste`, `preadvising.completed.sda`.
- Due correzioni allo script di verifica, emerse dai canali nuovi:
  1. uscita del validatore presa dall'header `source` = `/ce-dichiarato-validatore`: sui canali PDB_INVIO* e
     EUD_INVIOFILE su `enrichment` scrivono anche `ce-dichiarato-adapter`, `ce-dichiarato-ldv-pdb` e
     `ce-dichiarato-ldv-pdb-sync` (senza nuovi campi, peso già in kg per l'adapter), e il criterio del primo run
     ("senza header `__TypeId__`") prendeva l'ultimo di questi;
  2. `completed.poste` di EUD_INVIOFILE arriva **un messaggio per collo** (10 preadvising da 3 colli -> 3 messaggi
     da un collo): i colli dei messaggi dello stesso id vengono riuniti prima del confronto.
- Canali in grammi: su `completed` e `completed.poste` il `peso` originale è in kg (`500` -> `"0.500"`), come prima
  del rilascio (vedi non regressione). Il controllo "originale invariato" su quei topic usa quindi peso / 1000; il nuovo
  campo `peso_grammi` è confrontato con il valore in grammi del `pre-enrichment`.
- Non regressione: per ogni canale, fino a 300 `completed` / `completed.poste` prima delle 11:43 contro quelli dopo,
  stesso confronto di percorsi e firma tipo/formato del primo run.
- JSON completi solo nella cartella temporanea della sessione (`evidenze-unita-misura-collaudo-2/`), non versionati.

#### Traffico dopo il rilascio

| Canale | `pre-enrichment` dalle 11:43 | Ultimo evento | Colli |
|---|---|---|---|
| PDB | 270 | 14:49 | 1 per preadvising |
| EUD_INVIOFILE | 42 | 13:40 | 32 da 1 collo, 10 da 3 colli (62 colli) |
| PDW | 3 | 12:52 | 1 |
| PDB_INVIOEASY | 3 | 14:27 | 1 |
| PDB_INVIOFILE | 1 | 14:21 | 1 |

Nessun evento dopo il rilascio per OMP, TUP, ILP, RTZ, IF, IS, IE, BNC, PDB_INVIOSYSTEM, PDB_STAMPAMASSIVA,
EUD_INVIOSYSTEM. `completed.sda` fermo al 25/11 (nessun messaggio nuovo).

#### Casi ed esito

Esiti complessivi dopo le due letture.

| Caso | Canale | Cosa verifica | Esito in collaudo |
|---|---|---|---|
| TC-UM-001 | PDB | nuovi campi valorizzati dal validatore a `completed.poste`, compreso il contrassegno | **OK** su 270/270: `peso_grammi` 270, `importo_contrassegno_centesimi` 8, `importo_assicurata_centesimi` 11, `valore_spedizione_centesimi` 40. Contrassegno ora coperto: `25.5` -> `2550`, `50.0` -> `5000`, `100.0` -> `10000`, `2999.0` -> `299900` |
| TC-UM-002 | PDW | `peso_grammi` da kg, importi vuoti senza nuovo campo | **OK** su 3/3: `3.0` -> `3000`, `4.0` -> `4000`; contrassegno e assicurata vuoti, nuovo campo `null` sul validatore e assente su `completed`/`completed.poste` |
| TC-UM-003 | OMP | nuovi campi secondo la configurazione (OMP in kg) | **Non eseguito**: nessun OMP dopo il rilascio (ultimo `pre-enrichment` il 30/11 10:43) |
| TC-UM-004 | TUP | nessun peso e nessun importo, nessun nuovo campo | **Non eseguito** su TUP (nessun evento dopo il rilascio). La parte "importo vuoto, nuovo campo assente" è **OK** su PDB e PDW: 262 assicurate e 230 valori spedizione vuoti, 3 contrassegni vuoti, nuovo campo `null` sul validatore e assente su `completed`/`completed.poste` |
| TC-UM-005 | EUD_INVIOSYSTEM | `peso_grammi` uguale al peso in grammi | **Escluso** su indicazione di Diego |
| TC-UM-006 | PDB, PDW, EUD_INVIOFILE, PDB_INVIOFILE | non regressione del `completed` | **OK**: stessi percorsi e formati dei campi originali; nuovi solo i nuovi campi più campi di normalizzazione indirizzo. PDB_INVIOEASY senza `completed` prima del rilascio nel periodo letto (confronto non possibile) |
| TC-UM-007 | PDB | nuovi campi sul `completed` dopo il rilascio | **OK** dalle 11:43:51, nessun nuovo campo prima |
| TC-UM-C-001 | PDB, PDW, EUD_INVIOFILE, PDB_INVIOEASY, PDB_INVIOFILE | stessi valori tra validatore, `completed`, `completed.poste` | **OK** su 319/319 preadvising, collo per collo (EUD_INVIOFILE con `completed.poste` spezzato per collo) |
| TC-UM-C-002 | PDB | arrotondamento `peso_grammi` con pesi piccoli e decimali | **OK**: `0.001` -> `1`, `0.01` -> `10`, `0.017` -> `17`, `0.15` -> `150`, `0.847` -> `847`, `2.597` -> `2597`, `4.74` -> `4740`. Nessun caso con mezzo grammo né importo con mezzo centesimo (HALF_UP non esercitato al limite) |
| TC-UM-C-003 | IF, IS, IE | nuovi campi su `completed.sda` (canali SDA in kg) | **Non eseguito**: nessun evento dopo il rilascio, `completed.sda` fermo al 25/11 |
| TC-UM-C-004 | PDB_INVIOEASY, PDB_INVIOFILE, EUD_INVIOFILE | `peso_grammi` = peso arrotondato, senza conversione | **OK** su 46/46 (EUD_INVIOFILE 42, PDB_INVIOEASY 3, PDB_INVIOFILE 1): `500` -> `500`, `750` -> `750`, `2000` -> `2000`, `20520` -> `20520`; importi `0` -> `0`, contrassegni `123.45` -> `12345`, `543` -> `54300`, `1000` -> `100000`, `9876` -> `987600`, `12345.67` -> `1234567`. PDB_INVIOSYSTEM e PDB_STAMPAMASSIVA non coperti (nessun evento) |
| TC-UM-C-005 | ILP | `peso_grammi` da kg, `valore_spedizione_centesimi` | **Non eseguito**: nessun ILP dopo il rilascio (ultimo alle 11:36) |
| TC-UM-C-006 | RTZ, TUP | canali fuori dalle liste: nessun `peso_grammi` | **Non eseguito**: nessun evento dopo il rilascio |
| TC-UM-C-007 | tutti | errore su un campo non blocca gli altri | **Non eseguito**: nessun valore non numerico dopo il rilascio |

#### Evidenze

Formato: `[originale, nuovo campo]`; `ASSENTE` = chiave non presente nel messaggio.

PDB con contrassegno decimale. `pre-enrichment` p2/297826, validato p0/408337, `completed` p2/92997, `completed.poste`
p0/87024:

```json
{"pre-enrichment":  {"importo_contrassegno": [25.5, "ASSENTE"], "importo_assicurata": [null, "ASSENTE"], "collo": [[1.5, "ASSENTE"]]},
 "validato":        {"importo_contrassegno": [25.5, 2550],      "importo_assicurata": [null, null],      "collo": [[1.5, 1500]]},
 "completed":       {"importo_contrassegno": [25.5, 2550],      "importo_assicurata": [null, "ASSENTE"], "collo": [["1.500", 1500]]},
 "completed.poste": {"importo_contrassegno": [25.5, 2550],      "importo_assicurata": [null, "ASSENTE"], "collo": [["1.500", 1500]]}}
```

PDB con contrassegno intero. `pre-enrichment` p2/297891, validato p2/397878, `completed` p0/94569, `completed.poste`
p1/87075: `importo_contrassegno` `2999.0` -> `299900` su validato, `completed` (`2999`, `299900`) e `completed.poste`
(`2999`, `299900`); collo `1.0` -> `1000`.

PDB con valore spedizione decimale. `pre-enrichment` p2/297804, validato p2/397693, `completed` p1/94103,
`completed.poste` p1/87001: `valore_spedizione` `150.5` -> `15050` su tutti i topic (`completed.poste` con originale
stringa `"150.5"`); collo `5.0` -> `5000`.

PDW. `pre-enrichment` p2/297846, validato p0/408372, `completed` p1/94130, `completed.poste` p1/87036:

```json
{"pre-enrichment":  {"importo_contrassegno": [null, "ASSENTE"], "importo_assicurata": [null, "ASSENTE"], "collo": [[3.0, "ASSENTE"]]},
 "validato":        {"importo_contrassegno": [null, null],      "importo_assicurata": [null, null],      "collo": [[3.0, 3000]]},
 "completed":       {"importo_contrassegno": [null, "ASSENTE"], "importo_assicurata": [null, "ASSENTE"], "collo": [["3.000", 3000]]},
 "completed.poste": {"importo_contrassegno": [null, "ASSENTE"], "importo_assicurata": [null, "ASSENTE"], "collo": [["3.000", 3000]]}}
```

EUD_INVIOFILE con contrassegno decimale. `pre-enrichment` p2/297853, validato p2/397787, `completed` p1/94137,
`completed.poste` p1/87041:

```json
{"pre-enrichment":  {"importo_contrassegno": [12345.67, "ASSENTE"], "importo_assicurata": [0, "ASSENTE"], "valore_spedizione": [0, "ASSENTE"], "collo": [[500, "ASSENTE"]]},
 "validato":        {"importo_contrassegno": [12345.67, 1234567],   "importo_assicurata": [0, 0],         "valore_spedizione": [0, 0],         "collo": [[500, 500]]},
 "completed":       {"importo_contrassegno": [12345.67, 1234567],   "importo_assicurata": [0, 0],         "valore_spedizione": [0, 0],         "collo": [["0.500", 500]]},
 "completed.poste": {"importo_contrassegno": [12345.67, 1234567],   "importo_assicurata": [0, 0],         "valore_spedizione": ["0", 0],       "collo": [["0.500", 500]]}}
```

EUD_INVIOFILE da 3 colli. `pre-enrichment` p1/460652, validato p0/408402, `completed` p0/94552, `completed.poste`
p0/87060, p0/87061, p0/87062 (un collo per messaggio): peso `20520` per collo -> `peso_grammi` `20520` su validato,
`completed` (3 colli, `"20.520"`) e sui 3 `completed.poste`; importi `0` -> `0`.

PDB_INVIOEASY con contrassegno. `pre-enrichment` p2/297906, validato p0/408496, `completed` p1/94205 (pubblicato da
`ce-dichiarato-ldv-pdb`), `completed.poste` p0/87115: `importo_contrassegno` `1000` -> `100000`, collo `2000` ->
`2000` (`completed` `"2.000"`).

PDB_INVIOFILE. `pre-enrichment` p1/460698, validato p2/397888, `completed` p2/93065, `completed.poste` p2/86696: collo
`2000` -> `2000` (`completed` `"2.000"`), importi `0` -> `0`.

Non regressione (300 prima al massimo, tutti quelli dopo):

| Canale | Topic | Prima / dopo | Campo originale | Firma prima | Firma dopo |
|---|---|---|---|---|---|
| PDB | `completed` | 300 / 270 | `collo/peso` | stringa a 3 decimali | stringa a 3 decimali |
| PDB | `completed` | 300 / 270 | `assicurata/importo_assicurata` | intero | intero |
| PDB | `completed` | 300 / 270 | `internazionale/valore_spedizione` | intero, decimale | intero, decimale |
| PDB | `completed.poste` | 300 / 270 | `internazionale/valore_spedizione` | `null`, stringa intera, stringa a 1 decimale | stessi formati |
| PDW | `completed`, `completed.poste` | 24 / 3 | `collo/peso` | stringa a 3 decimali (19), a 1 decimale (5, solo 23/11) | stringa a 3 decimali |
| EUD_INVIOFILE | `completed` | 105 / 42 | `collo/peso` | stringa a 3 decimali (77), a 1 decimale (28, solo 23-24/11) | stringa a 3 decimali |
| EUD_INVIOFILE | `completed` | 105 / 42 | `assicurata`, `valore_spedizione` | intero | intero |
| EUD_INVIOFILE | `completed.poste` | 136 / 62 | `valore_spedizione` | stringa intera | stringa intera |
| PDB_INVIOFILE | `completed`, `completed.poste` | 1 / 1 | `collo/peso`, importi | stringa a 3 decimali, intero | stessi formati |

Il peso a 1 decimale compare solo nei messaggi del 23-24/11, poi sempre 3 decimali già prima del rilascio: non è
un effetto del rilascio. Su tutti i canali i percorsi nuovi sono i nuovi campi unità di misura e, fuori perimetro,
`indirizzo_completo_normalizzato` / `nome_via_normalizzato` (già osservati nel primo run). I percorsi "spariti" e le
altre firme diverse (`articolo/*`, `codice_taric`, `servizi_spedizione`, `internazionale/descrizione`, campi di
normalizzazione) dipendono dal contenuto dei messaggi, non dai nuovi campi.

#### OMP

Nessun OMP dopo il rilascio: il controllo dei decimali (kg ed euro con decimali, decisione di Diego) resta da fare.
Ultimo OMP in `pre-enrichment` il 30/11 10:43, nella forma intera (`peso` `"250"`, importi `"25000"`) descritta sopra.

#### Anomalie

Nessuna sui nuovi campi unità di misura: 319/319 preadvising (PDB 270, EUD_INVIOFILE 42, PDW 3, PDB_INVIOEASY 3,
PDB_INVIOFILE 1) con nuovo campo corretto, presente dove atteso, assente dove l'originale è vuoto, uguale fra
validatore, `completed` e `completed.poste`.

Osservazioni, non legate ai nuovi campi unità di misura:

1. **Peso dei canali in grammi in kg sul `completed`.** Su EUD_INVIOFILE e PDB_INVIO* il `peso` arriva in grammi
   (`500`) e il `completed` lo riporta in kg (`"0.500"`), come prima del rilascio; `peso_grammi` riporta il valore in
   grammi (`500`). Coerente con la regola.
2. **`completed.poste` spezzato per collo su EUD_INVIOFILE.** Un messaggio per collo (stesso id), già così prima del
   rilascio; i nuovi campi sono corretti su ogni messaggio.
3. **Importi a zero su EUD_INVIOFILE e PDB_INVIO*.** Assicurata e valore spedizione arrivano `0`, non vuoti: il nuovo
   campo vale `0` ed è presente. Conforme alla regola (zero non è vuoto).
4. **Contrassegni EUD_INVIOFILE e PDB_INVIOEASY interi grandi** (`9876`, `1000`, `543`): convertiti ×100 come da
   regola (`987600`, `100000`, `54300`). Da confermare con la sorgente che siano euro e non centesimi.

#### Punti aperti

1. **Canali non coperti in collaudo**: OMP, TUP, ILP, RTZ, IF/IS/IE (con `completed.sda`), BNC,
   PDB_INVIOSYSTEM, PDB_STAMPAMASSIVA; HALF_UP al limite (mezzo grammo, mezzo centesimo) e valori non numerici
   (TC-UM-C-007). Da ripetere la lettura quando c'è traffico, con gli stessi script.
2. **OMP con i decimali**: alla prima lettura OMP dopo il rilascio verificare che pesi e importi arrivino con i
   decimali; se arrivano interi è un'anomalia della sorgente OMP.
3. **Valori sospetti IS/IE** (pre-rilascio, vedi primo run): nessun nuovo evento, il punto resta aperto.

## Run in sviluppo, altri canali

Run `RUN-UM-SVIL2-20261201`, ambiente **sviluppo**, 01/12/2026, iniezioni tra le 12:20 e le 12:50.

EUD_INVIOSYSTEM escluso su indicazione di Diego.

### Canali presenti in sviluppo

Letto tutto `preadvising.pre-enrichment` di sviluppo (3.090 messaggi conservati, dal 18/11): ci sono solo **TUP** (2.587),
**EUD_INVIOSYSTEM** (493), **PDB** (4), **OMP** (3), **PDW** (3). Su tutti i topic `preadvising.*` di sviluppo non c'è
nessun evento di IF, IS, IE, BNC, ILP, PDB_INVIOSYSTEM, PDB_INVIOEASY, PDB_STAMPAMASSIVA, PDB_INVIOFILE, EUD_INVIOFILE;
RTZ e SDA_WS compaiono solo su `preadvising.completed` (1 messaggio ciascuno, nessun `pre-enrichment` da copiare).

### Metodo

- Per i canali senza eventi propri: **variante di canale** di un evento reale di sviluppo della stessa famiglia del
  validatore, con dati personali sostituiti (`TEST99 ...`), `id_preadvising` `99000000-...`, `rif_spedizione` `99GEM...`,
  LDV `99GM...`, stessi header dell'originale. Cambiano solo `canale`, pesi e importi del caso (scelti per esercitare
  l'arrotondamento `HALF_UP` al limite e gli importi vuoti). Nessun tracciato costruito da zero.
  - PDB_INVIOSYSTEM, PDB_INVIOEASY, PDB_STAMPAMASSIVA, PDB_INVIOFILE, EUD_INVIOFILE: dall'EUD_INVIOSYSTEM reale del 26/11
    (3 colli in grammi; stesso handler PDB e stesse regole Drools, `PdbChannel.canaleRegole`).
  - ILP: dal PDB reale delle 11:05 (1 collo in kg; ILP è nei `canali-pdb` del validatore insieme a PDB e PDW).
  - TUP (canale fuori dalle due liste): da TUP reali, uno con peso e importi aggiunti, uno invariato per la non regressione.
- Lettura senza consumer group (`assign` + `seek`) di `preadvising.enrichment`, `preadvising.completed`,
  `preadvising.completed.poste`, `preadvising.completed.sda`; stati ed errori da `preadvising.evensource`.
- Valore atteso calcolato dall'ingresso con `Decimal` e `ROUND_HALF_UP` e confrontato collo per collo su ogni topic.
- JSON completi nella cartella temporanea della sessione (`evidenze-gemelli-svil-altri/`), non versionati.

### Casi ed esito

| Caso | Canale | Cosa verifica | Esito |
|---|---|---|---|
| TC-UM-008 | PDB_INVIOSYSTEM | `peso_grammi` = peso arrotondato (canale in grammi), importi ×100 | **OK sul validatore**; non arriva al `completed`: scarto BEP 101 "barcode non conforme" sulla LDV inventata |
| TC-UM-009 | PDB_INVIOEASY | come sopra, assicurata vuota | **OK** dal validatore a `completed.poste` (3 messaggi, uno per collo) |
| TC-UM-010 | PDB_STAMPAMASSIVA | come sopra, contrassegno vuoto | **OK** dal validatore a `completed.poste` |
| TC-UM-011 | PDB_INVIOFILE | come sopra, valore spedizione vuoto | **OK** dal validatore a `completed.poste` |
| TC-UM-012 | EUD_INVIOFILE | come sopra | **OK sul validatore**; non arriva al `completed`: blocco di ambiente sul passo `ldv-bep-sync` (`PDB:65534` timeout verso `pdb-endpoint.placeholder`, endpoint non configurato in sviluppo) |
| TC-UM-013 | ILP | `peso_grammi` da kg, i 3 importi ×100 | **OK** dal validatore a `completed.poste` |
| TC-UM-014 | TUP | canale fuori lista: `peso_grammi` non calcolato, importi in centesimi sì | **OK**: `peso_grammi` `null` sul validatore e assente a valle; importi in centesimi presenti e uguali su tutti i topic |
| TC-UM-015 | TUP, ILP | non regressione del `completed` rispetto all'originale | **OK** (vedi sotto). Per i 5 canali in grammi non confrontabile: l'originale EUD_INVIOSYSTEM non ha `completed` (scarto BEP 101) |
| TC-UM-016 | tutti i precedenti | `HALF_UP` al mezzo centesimo e al mezzo grammo | **OK**: `10.005` -> `1001`, `0.995` -> `100`, `33.335` -> `3334`, `7.125` -> `713`, `12.344` -> `1234`, `0.01` -> `1`; `2500.5` -> `2501`, `99.5` -> `100`, `2000.49` -> `2000`, `2.3456` kg -> `2346` |
| TC-UM-017 | PDB_INVIOEASY, PDB_STAMPAMASSIVA, PDB_INVIOFILE, TUP | importo vuoto: nuovo campo assente | **OK**: `null` sul validatore, chiave assente su `completed` e `completed.poste`; importo `0` -> `0` (EUD_INVIOFILE) |
| — | IF, IS, IE, BNC | — | **Non coperti**: nessun evento sorgente in sviluppo |
| — | RTZ, SDA_WS | canali fuori lista | **Non coperti**: nessun evento in `pre-enrichment` di sviluppo |

`preadvising.completed.sda`: nessun messaggio per i casi del run (i canali provati vanno su Poste); la propagazione su
`completed.sda` resta da verificare con un canale SDA.

Primo tentativo dei canali a file (PDB_INVIOEASY, PDB_STAMPAMASSIVA, PDB_INVIOFILE, EUD_INVIOFILE) con LDV valorizzata:
scarto del validatore 2007 "Collo id_ldv: campo non previsto per il canale utilizzato (deve essere vuoto)", regola
corretta per quei canali (la LDV la genera BEP). Ripetuti con id nuovi e `id_ldv` vuoto: sono i casi della tabella.

### Evidenze

Formato: `[originale, nuovo campo]`; `ASSENTE` = chiave non presente. Uscita del validatore (`enrichment`, `validato`)
e `completed`; `completed.poste` ha gli stessi valori, un messaggio per collo.

TC-UM-008 PDB_INVIOSYSTEM (`...000012404951`), solo validatore:

```json
{"contrassegno": [10.005, 1001], "assicurata": [258.23, 25823], "valore_spedizione": [799.99, 79999],
 "collo": [[3000, 3000], [2500.5, 2501], [7000, 7000]]}
```

TC-UM-009 PDB_INVIOEASY (`...000012474772`):

```json
{"validato":  {"contrassegno": [45.5, 4550], "assicurata": [null, null], "valore_spedizione": [0.01, 1],
               "collo": [[1200, 1200], [800.4, 800], [99.5, 100]]},
 "completed": {"contrassegno": [45.5, 4550], "assicurata": [null, "ASSENTE"], "valore_spedizione": [0.01, 1],
               "collo": [["1.200", 1200], ["0.800", 800], ["0.099", 100]]}}
```

TC-UM-010 PDB_STAMPAMASSIVA (`...000012474773`):

```json
{"validato":  {"contrassegno": [null, null], "assicurata": [1500, 150000], "valore_spedizione": [12.344, 1234],
               "collo": [[1000, 1000], [2000, 2000], [3000, 3000]]},
 "completed": {"contrassegno": [null, "ASSENTE"], "assicurata": [1500, 150000], "valore_spedizione": [12.344, 1234],
               "collo": [["1.000", 1000], ["2.000", 2000], ["3.000", 3000]]}}
```

TC-UM-011 PDB_INVIOFILE (`...000012474774`):

```json
{"validato":  {"contrassegno": [0.995, 100], "assicurata": [33.335, 3334], "valore_spedizione": [null, null],
               "collo": [[2000.49, 2000], [2000.5, 2001], [1, 1]]},
 "completed": {"contrassegno": [0.995, 100], "assicurata": [33.335, 3334], "valore_spedizione": [null, "ASSENTE"],
               "collo": [["2.000", 2000], ["2.000", 2001], ["0.001", 1]]}}
```

TC-UM-012 EUD_INVIOFILE (`...000012474775`), solo validatore:

```json
{"contrassegno": [19.99, 1999], "assicurata": [0, 0], "valore_spedizione": [120, 12000],
 "collo": [[2000, 2000], [4500.5, 4501], [650, 650]]}
```

TC-UM-013 ILP (`...000012404956`):

```json
{"validato":  {"contrassegno": [7.125, 713], "assicurata": [100.5, 10050], "valore_spedizione": [799.0, 79900], "collo": [[2.3456, 2346]]},
 "completed": {"contrassegno": [7.125, 713], "assicurata": [100.5, 10050], "valore_spedizione": [799, 79900], "collo": [["2.3456", 2346]]}}
```

TC-UM-014 TUP (`...000012404957`):

```json
{"validato":  {"contrassegno": [25.5, 2550], "assicurata": [50, 5000], "valore_spedizione": [null, null], "collo": [[3.5, null]]},
 "completed": {"contrassegno": [25.5, 2550], "assicurata": [50, 5000], "valore_spedizione": [null, "ASSENTE"], "collo": [["3.5", "ASSENTE"]]}}
```

TC-UM-015, non regressione (`completed` copia contro `completed` originale):

| Canale | Campi originale / copia | Differenze |
|---|---|---|
| TUP (`...000012530958`, copia invariata) | 54 / 54 | nessuna, a parte `x_canary_<casuale>` e `instantInizioFlusso` (data) |
| ILP (contro l'originale PDB) | 116 / 122 | +4 nuovi campi; +2 importi aggiunti dal caso; `canale`, `peso` cambiati dal caso; `articolo.peso_totale` `"1.000"` -> `"1.0"` (stessa differenza di formato da merge dell'orchestratore già vista in TC-UM-006, valore identico) |

### Anomalie e osservazioni

Nessuna anomalia sui nuovi campi: valori corretti su tutti i casi, identici fra validatore, `completed` e
`completed.poste`, assenti dove l'originale è vuoto, campi originali invariati all'uscita del validatore.

Osservazioni:

1. **Canali in grammi: `peso` e `peso_grammi` sul `completed` non sono sempre coerenti al grammo.** Su questi canali il
   `peso` del `completed` è quello restituito da BEP in kg a 3 decimali, mentre `peso_grammi` è calcolato dal validatore sul
   peso in grammi in ingresso. Al limite differiscono di 1 g: `99.5` g -> `peso` `"0.099"` kg, `peso_grammi` `100`;
   `2000.5` g -> `peso` `"2.000"` kg, `peso_grammi` `2001`. Comportamento di `ldv-pdb`/BEP preesistente, non dei nuovi
   campi; da tenere presente per chi a valle userà `peso_grammi` al posto di `peso`.
2. **Passi intermedi dell'orchestratore.** I messaggi di `ldv-pdb`, `enrichment_bep`, `ldv-bep-sync` e della
   normalizzazione su `preadvising.enrichment` non portano i nuovi campi; il merge dell'orchestratore conserva quelli del
   validatore fino al `completed`. Atteso.
3. **EUD_INVIOFILE in sviluppo**: `ldv-bep-sync` punta a `pdb-endpoint.placeholder`; blocco di ambiente, non difetto.
4. Le varianti di canale verificano il calcolo per canale nel validatore e la propagazione; non sostituiscono un
   tracciato reale di quei canali (campi tipici del canale non esercitati).

### Punti aperti

1. **Chiuso il punto aperto 1 (unità di OMP, TC-UM-003), 01/12/2026.** Decisione di Diego: OMP torna a mandare i dati
   come prima del 27/11, peso in kg con decimali e importi in euro con decimali. La configurazione attuale (OMP tra i
   canali in kg, importi ×100) è corretta e non va cambiata.
2. **Non coperti in sviluppo**: IF, IS, IE, BNC (nessun evento sorgente), RTZ e SDA_WS (nessun `pre-enrichment`), e la
   propagazione su `completed.sda`. Coprirli quando arriva traffico di quei canali o con un tracciato fornito dal cliente.
3. **Al `completed` per PDB_INVIOSYSTEM ed EUD_INVIOFILE**: servono una LDV valida per BEP di sviluppo (PDB_INVIOSYSTEM)
   e l'endpoint PDB sincrono configurato (EUD_INVIOFILE).
