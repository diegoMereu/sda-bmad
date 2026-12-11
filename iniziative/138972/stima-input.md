# 138972 – Dichiarato non standard: input per la stima

Input per lo stimatore SDA (`contesto/stima.md`). Fonte: `dichiarato-non-standard.md` (progetto di dettaglio,
dicembre 2026). Codici AP/PK, fase IN/OUT, pesi e giornate li decide la sessione di stima: qui non sono indicati.

## Requisiti

| Codice | Titolo |
|---|---|
| RU-01 | Pubblicare sul nuovo processo preadvising il dichiarato UPS con destinazione Italia (oggi procedura `sub_b`) |
| RU-02 | Pubblicare sul nuovo processo il ritorno amministrativo (oggi `sub_c`) |
| RU-03 | Pubblicare sul nuovo processo il porto assegnato stampato da ERMES, sticker compresi (oggi `sub_m`), con verifica del blocco cliente prima dell'invio |
| RU-04 | Pubblicare sul nuovo processo le LDV cartacee in porto assegnato ritirate (oggi `sub_n`) |
| RU-05 | Canale dedicato `SDA_INT` lungo la catena, con instradamento verso un topic dedicato e verso i palmari reali |
| RU-06 | Scrittura del dichiarato elaborato nella nuova tabella `sew_spedizioni_integrazioni` |

I codici sono provvisori: vanno sostituiti con quelli della SF o della raccolta requisiti del cliente, quando ci
saranno.

## Interventi candidati

### INT-01 – `producer-sew-sped-integr` (modulo nuovo, Java batch)

- **Descrizione**: nuovo producer schedulato che legge quattro fonti Informix e pubblica su
  `preadvising.pre-enrichment` con canale `SDA_INT`. Il watermark per fonte avanza solo con gli invii confermati da
  Kafka.
- **Macro attività**:
  - creazione del modulo (struttura come `producer-sew-sped`, `sdaKafkaLibrary`);
  - 4 SELECT (B, C, M con due rami madre e sticker, N);
  - lettura e salvataggio del watermark con la regola dei pari merito e il recupero degli arretrati;
  - mappatura sul tracciato, note CCR;
  - verifica del blocco cliente con evento 81;
  - invio con conferma;
  - due file di properties, schedulazione, test unitari, packaging e rilascio.
- **Oggetti**: circa 10 classi (`App`, `FonteConfig`, `WatermarkDao`, `SorgenteDao`, `TracciatoMapper`,
  `NoteCcrService`, `BloccoClienteService`, `TracciatoSender`, opzionale `ArricchimentoService`) più i DTO del
  tracciato; 4 query; 2 properties.
- **Fattori di dimensione**: 4 fonti, 1 fonte con due rami, 1 fonte con il blocco cliente, schedulazione su due
  cadenze.
- **Opzionale (PA-4)**: arricchimento con `Db_Id_Prodotto` e `db_CercaVendita`, solo se la catena non valorizza
  prodotto e postazione.

### INT-02 – `consumer-sew_sped-integr` (modulo nuovo, Java consumer Kafka)

- **Descrizione**: nuovo consumer che legge `preadvising.completed.sda.integrazioni` e scrive solo in
  `sew_spedizioni_integrazioni`.
- **Macro attività**:
  - creazione del modulo (struttura come `consumer-sew_sped`);
  - INSERT di 105 colonne (le altre 2 sono `progressivo` e `data_ins_integr`, valorizzate dal DB);
  - giro e filiale da `matrice`, provincia, pulizia dei testi (logica ripresa da `consumer-sew_sped`);
  - commit a lotti con savepoint e retry, scarto dei duplicati su `id_ldv`;
  - test unitari, packaging e rilascio.
- **Oggetti**: circa 6 classi più i DTO e le utilità riprese; 1 INSERT.

### INT-03 – Base dati Informix

- **Descrizione**: nuova tabella `sew_spedizioni_integrazioni` (107 colonne, 4 indici compresa la chiave primaria) e righe di watermark iniziali in
  `properties_pt_online`.
- **Macro attività**:
  - DDL;
  - allineamento dei tipi con `dbschema`;
  - script delle righe di watermark;
  - query di dimensionamento e verifica dei progressivi sulle tabelle sorgente.
- **Oggetti**: 1 tabella, 4 indici, 4 righe di configurazione. L'esecuzione la fa il DBA.

### INT-04 – `ce-dichiarato-validatore`

- **Descrizione**: `SDA_INT` instradato sul flusso TFI (niente regole, solo controllo LDV e duplicati) e inserito fra i
  canali con peso in kg.
- **Macro attività**: canali TFI in configurazione (`CanaleFlussoResolver`), values svil, coll e helm, test.
- **Oggetti**: 1 classe, configurazione.

### INT-05 – `ce-dichiarato-ldv`

- **Descrizione**: `SDA_INT` sul percorso semplificato delle LDV fornite.
- **Macro attività**: `isPreadvisingPortali`, tag delle metriche, test anche con LDV UPS non SDA.
- **Oggetti**: 2 classi.

### INT-06 – `ce-dichiarato-orchestratore`

- **Descrizione**: passi del canale `SDA_INT` (check-ldv e normalizzazione, come IS) e tag delle metriche.
- **Macro attività**: `application.yaml`, `CANALI_TFI`, verifica degli usi di `isSda`.
- **Oggetti**: configurazione, 1 classe.

### INT-07 – `ce-dichiarato-smistatore`

- **Descrizione**: nuova azione `sda-integrazioni` verso il nuovo topic; `SDA_INT` nella mappatura palmari SDA ma non
  nella business simulation.
- **Macro attività**: instradamento in `SmistatoreConsumerService`, `PalmariMapperService`, `TraceUtil`, metriche,
  `application*.yaml`, values in quattro ambienti, test.
- **Oggetti**: 3-4 classi, configurazione.

### INT-08 – `ce-event-handler-monitoring` e infrastruttura Kafka

- **Descrizione**: `SDA_INT` fra i canali del monitoraggio; creazione del topic
  `preadvising.completed.sda.integrazioni` in svil, collaudo e produzione.
- **Macro attività**: values; richiesta del topic all'infrastruttura.

## Attività trasversali

| Attività | Contenuto |
|---|---|
| Analisi funzionale | Analisi delle 4 procedure (circa 4.500 righe) e progetto di dettaglio: **già svolta** (`dichiarato-non-standard.md`). Restano la SF e il DP per il cliente (`/sf 138972`, `/dp 138972`) |
| Integration test in svil | 12 casi (T-1 … T-12 del progetto): una LDV per fonte lungo tutta la catena, duplicati, sticker, contrassegno UPS, watermark, giorno saltato per N, cliente in blocco, monitoraggio |
| Supporto certificazione | Collaudo con il cliente sulle 4 fonti |
| Passaggio in produzione | Righe di watermark iniziali, spegnimento del timer delle procedure e accensione del producer nello stesso momento, piano di ritorno indietro |

## Dipendenze e punti aperti che cambiano la stima

| Punto | Effetto sulla stima |
|---|---|
| PA-4 prodotto e postazione | Se la catena non li valorizza, si aggiunge l'arricchimento con le procedure Informix in INT-01 |
| PA-7 variazioni del contrassegno UPS (`V07`) | Fuori perimetro. Se entrano, serve un evento di variazione (intervento aggiuntivo) |
| PA-8 bis evento 81 | Incluso in INT-01 come proposta. Se non serve, INT-01 si riduce leggermente |
| PA-20 progressivi | Nessun effetto sulla dimensione: il producer è predisposto per data o progressivo |
| PA-21 dimensionamento | Nessun effetto sulle giornate. Serve al DBA per gli extent |
| Fase successiva | La lettura di `sew_spedizioni_integrazioni` verso SEW **non** è in questa stima |
| Unità del peso, tipi delle date sorgente | Possibile ritocco delle SELECT, nessun effetto sulla dimensione |
