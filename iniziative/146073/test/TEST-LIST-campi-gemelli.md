# Test list: campi gemelli in centesimi e grammi (ICD v13)

Run `RUN-GEM-20261201-1135`, ambiente **sviluppo**, 01/12/2026.

## Oggetto del test

Il validatore calcola, dopo la normalizzazione del telefono, quattro campi gemelli dai campi esistenti.
I campi esistenti restano invariati.

| Campo originale | Gemello | Regola |
|---|---|---|
| `contrassegno/importo_contrassegno` (euro) | `importo_contrassegno_centesimi` | ×100, intero, HALF_UP |
| `assicurata/importo_assicurata` (euro) | `importo_assicurata_centesimi` | ×100, intero, HALF_UP |
| `internazionale/valore_spedizione` (euro) | `valore_spedizione_centesimi` | ×100, intero, HALF_UP |
| `collo/peso` | `peso_grammi` | canali in kg ×1000, canali in grammi arrotondato, altri canali non calcolato |

Orchestratore e smistatore propagano i gemelli fino a `preadvising.completed` e `preadvising.completed.poste` /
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
| TC-GEM-001 | PDB | i 4 gemelli valorizzati, dal validatore fino a `completed.poste` | **OK** |
| TC-GEM-002 | PDW | `peso_grammi` da kg; gemelli degli importi assenti se l'importo è vuoto | **OK** |
| TC-GEM-003 | OMP | gemelli calcolati secondo la configurazione (OMP tra i canali in kg) | **OK rispetto alla regola, da confermare l'unità di OMP** (vedi note) |
| TC-GEM-004 | TUP | nessun peso e nessun importo: nessun gemello, nessun errore | **OK** |
| TC-GEM-005 | EUD_INVIOSYSTEM | `peso_grammi` uguale al peso già in grammi (nessuna conversione) | **OK sul validatore**; non arriva al `completed` per scarto BEP 101 "barcode non conforme" del dato di test |
| TC-GEM-006 | OMP, PDW | non regressione del `completed` rispetto all'evento originale | **OK** (vedi note) |
| TC-GEM-007 | PDB (collaudo, traffico reale) | gemelli presenti e corretti sul `completed` dopo il rilascio | **OK** dalle 11:43 |

## Evidenze

### TC-GEM-001, PDB (`99000000-0000-4000-8000-000012135302`)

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

### TC-GEM-002, PDW (`...000012135303`)

Ingresso: `"collo": [{"peso": 25.0}]`, contrassegno e assicurata senza importo.
Uscita `completed` e `completed.poste`: `"collo": [{"peso": "25.0", "peso_grammi": 25000}]`; i gemelli degli importi
non compaiono (importo vuoto).

### TC-GEM-003, OMP (`...000012135301`)

Ingresso: `"contrassegno": {"importo_contrassegno": "4720"}`, `"assicurata": {"importo_assicurata": "1560"}`,
`"collo": [{"peso": "128"}]`.

Uscita `completed` e `completed.poste`:

```json
{"contrassegno": {"importo_contrassegno": 4720, "importo_contrassegno_centesimi": 472000},
 "assicurata": {"importo_assicurata": 1560, "importo_assicurata_centesimi": 156000},
 "collo": [{"peso": "128", "peso_grammi": 128000}]}
```

### TC-GEM-004, TUP (`...000012135304`)

Ingresso senza peso e senza importi. Uscita validatore: gemelli `null`; `completed` e `completed.poste`: gemelli assenti.

### TC-GEM-005, EUD_INVIOSYSTEM (run precedente, `...000012104704`)

Ingresso: colli con peso `3000`, `5000`, `7000` (grammi); importi `0`.
Uscita validatore: `peso_grammi` `3000`, `5000`, `7000`; `importo_*_centesimi` `0`.
Esito successivo: `ST_R0006`, errore `BEP:101 Collo id_ldv: Dati non conformi: barcode` (LDV inventata, non valida per BEP).

### TC-GEM-006, non regressione

| Canale | Campi sul completed originale / copia | Differenze |
|---|---|---|
| OMP | 42 / 47 | +3 gemelli; +2 campi di esito normalizzazione (indirizzo inventato); valori uguali con formato diverso: `peso` `"128.0"` -> `"128"` |
| PDW | 67 / 72 | +1 gemello; +4 campi di esito normalizzazione (indirizzo inventato); formato diverso: `lunghezza` `"55.0"` -> `"55"`, `profondita` `"30.0"` -> `"30"`, `articolo.valore` `"0.0"` -> `"0"` |

La differenza di formato non dipende dai gemelli: validatore e normalizzazione producono gli stessi valori del 25-27/11;
cambia il risultato del merge dell'orchestratore, dove la policy della normalizzazione (`campi-inclusi`) oggi aggiorna
solo i campi dell'indirizzo e il peso resta quello del validatore. Valori numerici identici.
In entrambi i `completed` c'è un campo `x_canary_<casuale>` con nome diverso a ogni messaggio: è presente anche negli
originali, non è legato a questa modifica.

### TC-GEM-007, collaudo (sola lettura)

- Fino alle 11:40 nessun messaggio con gemelli (rilascio non ancora attivo).
- `preadvising.completed` partizione 1 offset 94077 e partizione 0 offset 94501, canale PDB, 01/12 11:43:
  `{"assicurata": {"importo_assicurata": 100, "importo_assicurata_centesimi": 10000}, "collo": [{"peso": "13.000", "peso_grammi": 13000}]}`.

## Note e punti aperti

1. **Unità di OMP (TC-GEM-003).** Il calcolo segue la regola (OMP tra i canali in kg, importi ×100), ma i valori
   del caso (peso `128`, contrassegno `4720`, assicurata `1560`, interi) fanno pensare a grammi e centesimi già all'origine.
   Da confermare: se OMP è già in grammi va spostato in `UNITA_PESO_CANALI_GRAMMI` (solo configurazione); se anche gli
   importi OMP sono in centesimi serve una regola per canale sugli importi, oggi non prevista.
2. **Canali SDA (IF, IS, IE).** Nessun evento recente nel `pre-enrichment` di sviluppo: non coperti da questo run.
3. **Mongo.** Il salvataggio dei gemelli in `enrichment_events` e `dichiarato_events` è verificato da codice e test
   dell'orchestratore; il database di sviluppo non è raggiungibile dalla postazione.

## Run in collaudo (sola lettura)

Run `RUN-GEM-COLL-20261201`, ambiente **collaudo**, 01/12/2026, lettura alle 12:05 (messaggi fino alle 12:03:52).

EUD_INVIOSYSTEM escluso su indicazione di Diego.

### Metodo

- Nessuna produzione, nessuna iniezione, nessuna scrittura su DB. Consumer Kafka senza group id (`assign` + `seek` da
  `max(beginning, end - 2500)` per partizione), `enable_auto_commit=False`.
- Topic letti: `preadvising.pre-enrichment`, `preadvising.enrichment`, `preadvising.completed`,
  `preadvising.completed.poste`, `preadvising.completed.sda` (pre-enrichment dal 20/11, completed dal 23/11).
- Per ogni `id_preadvising` entrato in `pre-enrichment` dopo le 11:43: uscita del validatore in `enrichment` (messaggio
  senza header `__TypeId__`), uscita della normalizzazione (header `PreAdvisingKafkaDTO`), `completed`,
  `completed.poste`, `completed.sda`. Il gemello atteso è calcolato dal campo originale del `pre-enrichment` con la regola
  (×100 o ×1000 con `HALF_UP` su `Decimal`, canali in grammi arrotondati, altri canali nessun gemello) e confrontato,
  spedizione per spedizione e collo per collo, con ogni topic; si verifica anche che il campo originale non cambi valore.
- Non regressione: per PDB, 200 `completed` / `completed.poste` prima delle 11:43 contro i 46 dopo; confronto dei
  percorsi dei campi e della firma tipo/formato dei valori, esclusi identificativi, date, dati personali e campi di
  normalizzazione dell'indirizzo.
- JSON completi (raw per topic e per id, passo per passo) solo nella cartella temporanea della sessione
  (`evidenze-gemelli-collaudo/`), non versionati. Qui sotto solo importi e pesi.

### Traffico dopo il rilascio

Primo gemello: `enrichment` p0/408272 alle 11:43:50, `completed` p1/94077 alle 11:43:51, `completed.poste` p1/86986 alle
11:43:52. Nessun gemello prima delle 11:43:50 su nessun topic.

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
| TC-GEM-001 | PDB | gemelli valorizzati dal validatore a `completed.poste` | **OK** su 46/46: `peso_grammi` 46, `importo_assicurata_centesimi` 2, `valore_spedizione_centesimi` 1. **Contrassegno non coperto**: nessun PDB con contrassegno dopo il rilascio |
| TC-GEM-002 | PDW | `peso_grammi` da kg, importi vuoti senza gemello | **Non eseguito**: nessun PDW dopo il rilascio |
| TC-GEM-003 | OMP | gemelli secondo la configurazione (OMP in kg) | **Non eseguito**: nessun OMP dopo il rilascio. Valori reali pre-rilascio riportati sotto |
| TC-GEM-004 | TUP | nessun peso e nessun importo, nessun gemello | **Non eseguito** su TUP (nessun evento dopo il rilascio). La parte "importo vuoto, gemello assente" è **OK** su PDB: 44 assicurate vuote, 45 valori spedizione vuoti, gemello `null` sul validatore e assente su `completed`/`completed.poste` |
| TC-GEM-005 | EUD_INVIOSYSTEM | `peso_grammi` uguale al peso in grammi | **Escluso** su indicazione di Diego |
| TC-GEM-006 | PDB | non regressione del `completed` | **OK** (vedi note): stessi percorsi e formati dei campi originali; nuovi solo i 3 gemelli più campi di normalizzazione indirizzo |
| TC-GEM-007 | PDB | gemelli sul `completed` dopo il rilascio | **OK** dalle 11:43:51, nessun gemello prima |
| TC-GEM-C-001 | PDB | stessi valori tra validatore, `completed`, `completed.poste` | **OK** su 46/46 |
| TC-GEM-C-002 | PDB | arrotondamento `peso_grammi` con pesi piccoli e decimali | **OK**: `0.001` -> `1`, `0.01` -> `10`, `0.1` -> `100`, `0.5` -> `500`, `4.74` -> `4740`. Nessun caso con mezzo grammo (HALF_UP non esercitato al limite) |
| TC-GEM-C-003 | IF, IS, IE | gemelli su `completed.sda` (canali SDA in kg) | **Non eseguito**: nessun evento dopo il rilascio, `completed.sda` fermo al 25/11 |
| TC-GEM-C-004 | PDB_INVIOEASY, PDB_INVIOFILE, PDB_INVIOSYSTEM, EUD_INVIOFILE | `peso_grammi` = peso arrotondato, senza conversione | **Non eseguito**: nessun evento dopo il rilascio |
| TC-GEM-C-005 | ILP | `peso_grammi` da kg, `valore_spedizione_centesimi` | **Non eseguito**: ultimo ILP alle 11:36 |
| TC-GEM-C-006 | RTZ, TUP | canali fuori dalle liste: nessun `peso_grammi` | **Non eseguito**: nessun evento dopo il rilascio |
| TC-GEM-C-007 | tutti | errore su un campo non blocca gli altri | **Non eseguito**: nessun valore non numerico dopo il rilascio (prima del rilascio IE ne aveva, vedi punti aperti) |

### Evidenze

Formato: `[originale, gemello]`; `ASSENTE` = chiave non presente nel messaggio.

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

Campi nuovi dopo il rilascio: i 3 gemelli e, fuori perimetro gemelli, `destinatario/mittente.indirizzo_completo_normalizzato`
e (solo `completed`) `nome_via_normalizzato`. Campi "spariti" (`contrassegno/*`, `internazionale/b2b_b2c`, `articolo/*_descr`,
`cliente/swift` ecc.): dipendono dal contenuto dei 46 messaggi (nessun contrassegno, pochi internazionali), non dal rilascio.
`int_routing_barcode` valorizzato in 11/46: arriva già valorizzato dal `pre-enrichment` (presente anche prima, ultimo il 30/11).

### OMP: valori reali osservati (pre-rilascio, nessun gemello calcolato)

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

Nessuna sui gemelli: su 46/46 preadvising PDB gemello corretto, presente dove atteso, assente dove l'originale è vuoto,
uguale fra validatore, `completed` e `completed.poste`; campi originali con lo stesso valore.

Osservazioni, non legate ai gemelli:

1. **`null` contro assente.** Il validatore serializza il gemello non calcolato come `null` (`importo_assicurata_centesimi: null`),
   `completed` e `completed.poste` omettono la chiave. Coerente con lo sviluppo (TC-GEM-004).
2. **Formato di `valore_spedizione` su `completed.poste`.** Stringa (`"12"`) mentre su `completed` è numero (`12`); il gemello
   è intero (`1200`) su entrambi. Formato già presente prima del rilascio.
3. **Normalizzazione indirizzo sul `completed`.** `indirizzo_completo_normalizzato` compare sul `completed` dalle 11:45 (15/46);
   la normalizzazione lo produceva già dal 24/11 ma prima non arrivava al `completed`. Effetto del merge
   dell'orchestratore `ff4e70e`, fuori perimetro dei gemelli: da confermare che sia voluto.

### Punti aperti

1. **Canali non coperti in collaudo**: PDW, OMP, TUP, ILP, RTZ, IF/IS/IE, BNC, PDB_INVIOEASY/FILE/SYSTEM, PDB_STAMPAMASSIVA,
   EUD_INVIOFILE e il contrassegno su PDB. Da ripetere la lettura quando c'è traffico di questi canali (stessi script).
2. **Unità di OMP**: in collaudo convivono le due forme della tabella sopra; dal 27/11 12:54 solo interi senza decimali.
3. **Valori sospetti sui canali SDA (pre-rilascio)**: IS con `peso` `1000` (4 eventi) e IE con `peso` `100000`/`100080`
   (6 eventi): stesso dubbio grammi/kg di OMP (IF/IS/IE sono configurati in kg: `1000` darebbe `1000000` g). IE ha anche
   valori non numerici negli importi e nel peso (`importo_contrassegno` `"EU"`, `valore_spedizione` `"T"`, `peso` `"AQ001"`),
   probabile disallineamento del tracciato in ingresso: quando arriveranno, sono il caso per verificare TC-GEM-C-007.
