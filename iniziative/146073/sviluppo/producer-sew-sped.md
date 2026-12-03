# `producer-sew-sped` — Documento funzionale per lo sviluppo (int. 09, fase 1)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Fase**: 1 · **Versione**: 0.4 · **Data**: 2026-12-03
**Intervento HLD**: 09 dell'HLD del 09-11; **17** nel nuovo HLD fase 1 (`documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx`, 146023 è un refuso). La numerazione dei documenti non cambia finché non c'è una decisione
**Autrice**: Mary (analyst) · **Destinatario**: sviluppatore del batch
**Repository**: `gitlab.alm.poste.it/esiti/sda-ldv-preadv-consumer`, modulo `producer-sew-sped` (stesso repo di `consumer-sew_sped`, locale `gitposte/SDA/ESITI/sda-ldv-preadv-consumer`)
**Branch**: `develop`, creato a `e60494e` (base `dev202508_preadvising` più la 146073). Commit della
146073: `63ccb3d` (campi sul collo, 26-11), `36ce71c` (colonne del DBA, 03-12). **In corso**:
l'update di `flag_trasmesso_sew` passa su `cli_dati_stampa_tf` invece di `_2` (primo commit `506a2b3`).
Mai sviluppo su `master` né su branch di altre iniziative.
**Stato**: su `develop`, lettura spenta, **non in collaudo** (`documenti/146073_interventi_ACN_fase1.xlsx`).
**Stack**: Java 8, `KafkaProducer<String, JsonNode>`, Jackson (`Include.NON_NULL`), JDBC Informix,
`sdaKafkaLibrary` (`SdaProducer`). Batch a esecuzione singola, schedulato fuori dal repo. Test JUnit
(`LetturaZonosTest`, `TabellaCliTest`).
**Generato da**: [prompt-producer-sew-sped.md](prompt-producer-sew-sped.md)
**Fonti**: [analisi.md](../analisi.md), "Contratto della fase 1" (**vincolante**); SF 0.5 e DP 0.4;
colonne create dal DBA; codice di `develop` al 03-12. **DDL**: [ddl-sew-146073.md](ddl-sew-146073.md)
**Modifiche della 0.4**: campi sul collo (Diego 26-11); lettura delle colonne del DBA
`zonos_accountkey` → `collo.zonos_account_key` e `zonos_productid` → `collo.articolo[0].zonos_product_id`,
dietro la property `compliance-usa.lettura-zonos.abilitata` (spenta); nessun Declaration ID;
`flag_trasmesso_sew` su `cli_dati_stampa_tf` (in corso); branch `develop`; esempi, AC e TC riscritti.

Etichette: **[FATTO]**, **[DECISO]**, **[ASSUNTO]** (ID e default, sezione 10).

---

## 1. Individuazione del producer (PA-06)

HLD: "deve essere modificato il batch che prende i dati di preavviso dei portali e dei webservice per
inviare anche i 3 nuovi campi". **È `producer-sew-sped`** (certezza alta, PRD-01): batch con watermark
in `properties_pt_online`, query `select.query.*` nelle properties, canali `WS` → `SDA_WS`, `MYS` →
`MYSDA`, `IWN` → `INVIO_WEB`, `CLI_DATI_STAMPA_TF` → `IF`, altrimenti `IS`; dopo l'invio imposta
`flag_trasmesso_sew='S'`. Topic da properties (`kafka.topic`): `preadvising.pre-enrichment` (DP).
Esclusi nella ricerca del 16-11: servizi `ce-*`, `consumer-sew-sped-pre-adv-on-out-tot` (palmari),
`Internazionale/partner-ear`, `Altro/`.

## 2. Interventi HLD coperti

| Int. (HLD 09-11 / nuovo HLD) | Cosa chiede | Dove |
|---|---|---|
| 09 / 17 | il batch invia anche i nuovi campi | sezioni 3, 4, 5 |

## 3. Come lavora il batch [FATTO, codice]

- Per ogni `select.query.*`: legge il watermark, esegue la SELECT (fino a `batch.size`) e trasforma ogni
  riga in un `TopicDTO` (`mapRowToTopic`).
- Mapping **per nome di colonna, se presente** (`rs.findColumn`).
- Una riga = una spedizione con **un collo** e **un solo articolo** (le tabelle sorgente non hanno
  articoli).
- `Include.NON_NULL`: i campi `null` non compaiono nel JSON.
- Dopo l'invio, con `update.enabled`, `updateRecordsSent` imposta `flag_trasmesso_sew='S'` sulla tabella
  di origine.

## 4. Dove si interviene nel codice

| Punto | Cosa c'è / cosa si fa |
|---|---|
| `dto/ColloDTO.java` | `zonos_account_key` (dal 26-11 sul collo); `zonos_declaration_id` tolto (nessuna colonna, `36ce71c`) |
| `dto/ArticoloDTO.java` | `zonos_product_id` |
| `dao/QueriesManagerDao.impostaZonos` | solo con `compliance-usa.lettura-zonos.abilitata=true`: `zonos_accountkey` → `collo.zonos_account_key`, `zonos_productid` → `collo.articolo[0].zonos_product_id` (l'unico articolo della riga) |
| `dao/QueriesManagerDao.valoreZonos` | colonna assente dal ResultSet, `NULL`, vuota o di soli spazi → `null` (campo fuori dal JSON); altrimenti si tolgono solo gli spazi di riempimento a destra del `char` |
| properties | `compliance-usa.lettura-zonos.abilitata` (default `false`); le `select.query.*` vanno estese alle due colonne se elencano le colonne (con `SELECT *` non serve) |
| `dao/QueriesManagerDao.updateRecordsSent` | **in corso** (`506a2b3`): il caso della tabella CLI aggiorna `flag_trasmesso_sew` su `cli_dati_stampa_tf` invece di `cli_dati_stampa_tf_2`, anche nel fallback; riconoscimento della tabella CLI uniforme (maiuscole e spazi ignorati). Allinea il producer al consumer, che ora inserisce su `cli_dati_stampa_tf` |
| `mapCollo` / `mapArticolo` | invariati, salvo l'aggancio di `impostaZonos` |

## 5. Mapping colonna → campo JSON

| Tabella sorgente.colonna | Campo JSON | Regola |
|---|---|---|
| `sew_spedizioni_work.zonos_accountkey` (e `cli_dati_stampa_tf.zonos_accountkey`, se la SELECT la legge) | `spedizione[0].collo[0].zonos_account_key` | con la lettura accesa, se la colonna c'è ed è valorizzata; spazi finali tolti |
| `…zonos_productid` | `spedizione[0].collo[0].articolo[0].zonos_product_id` | come sopra. Sulla riga c'è un solo Product ID (regola di scrittura del consumer, PRD-04) |
| — | `zonos_declaration_id` | non si invia (nessuna colonna) |

## 6. Esempio [dati inventati]

Riga di `sew_spedizioni_work` con `id_canale = 'MYS'`, `id_ldv = 'TST146073003'`,
`zonos_accountkey = 'AK0…03'` (52 caratteri), `zonos_productid = 'PRD-TEST-0003'` seguito da spazi di
riempimento; `compliance-usa.lettura-zonos.abilitata=true`.

```json
{
  "canale": "MYSDA", "flag_autoproduttore": "S", "id_preadvising": "<uuid>",
  "spedizione": [{
    "collo": [{
      "id_ldv": "TST146073003",
      "zonos_account_key": "AK00000000000000000000000000000000000000000000000003",
      "articolo": [ { "posizione": "", "codice_taric": "", "valore": 0, "zonos_product_id": "PRD-TEST-0003" } ]
    }]
  }]
}
```

Con la lettura spenta, o con le colonne vuote: JSON identico a oggi.

## 7. Configurazione e prerequisiti

- Colonne già create dal DBA. Si accende `compliance-usa.lettura-zonos.abilitata` quando portali e web
  service cominciano a scriverle; fino ad allora il batch invia come oggi.
- Se le `select.query.*` elencano le colonne, aggiungere `zonos_accountkey, zonos_productid`.
- Chi valorizza le colonne sorgente sono portali e web service, fuori perimetro (PRD-05).
- Build in Eclipse con i jar di `L:` prima del rilascio.

## 8. Criteri di accettazione

| # | Given / When / Then |
|---|---|
| AC-01 | Con la lettura accesa e la riga dell'esempio, il messaggio ha `collo[0].zonos_account_key` (52 caratteri) e `collo[0].articolo[0].zonos_product_id` senza spazi finali |
| AC-02 | Con la lettura spenta (default) il messaggio è identico a oggi anche se le colonne sono valorizzate |
| AC-03 | Colonna `NULL`, vuota o di soli spazi → campo assente dal JSON (né `""` né `null`) |
| AC-04 | Solo Account Key valorizzata → solo il campo del collo; solo Product ID → solo quello dell'articolo |
| AC-05 | SELECT senza le colonne → messaggio identico a oggi |
| AC-06 | Le colonne con i nomi vecchi (`zonos_account_key`, `zonos_declaration_id`) vengono ignorate |
| AC-07 | Dopo l'invio di righe di `cli_dati_stampa_tf`, `flag_trasmesso_sew` si aggiorna su `cli_dati_stampa_tf` e non su `_2` (in corso) |
| AC-08 | Canali, watermark e header invariati |
| AC-09 | Nessun log applicativo riporta i valori |

## 9. Casi di test

Unit (JUnit): `LetturaZonosTest` (lettura accesa/spenta, solo Product ID, solo Account Key, nomi vecchi
ignorati), `TabellaCliTest` (riconoscimento della tabella CLI, UPDATE su `cli_dati_stampa_tf`). Poi in
svil con `producer.send.enabled=false` (DRY-RUN) e con invio reale.

| TC | Input | Atteso | AC |
|---|---|---|---|
| TC-01 | riga di test valorizzata, lettura accesa, DRY-RUN | campi nel JSON | AC-01 |
| TC-02 | stessa riga, lettura spenta | JSON di oggi | AC-02 |
| TC-03 | colonne `NULL`; `''`; solo spazi | campi assenti | AC-03 |
| TC-04 | solo una delle due colonne | un solo campo | AC-04 |
| TC-05 | SELECT a colonne esplicite senza le nuove | JSON di oggi | AC-05 |
| TC-06 | ResultSet con i nomi vecchi | ignorati | AC-06 |
| TC-07 | sorgente `cli_dati_stampa_tf` con `update.enabled` | UPDATE su `cli_dati_stampa_tf` | AC-07 |
| TC-08 | due esecuzioni consecutive | watermark e flag avanzano come oggi | AC-08 |
| TC-09 | invio reale e catena svil fino alla SEW | valori conservati | AC-01 |

Il DRY-RUN scrive nel log il JSON intero: solo con righe di test.

## 10. Assunzioni e domande aperte

| ID | Assunzione o domanda | Default adottato | Da confermare con |
|---|---|---|---|
| PRD-01 | Il batch dell'intervento è `producer-sew-sped` | si sviluppa qui | chiusa |
| PRD-02 | Spazi di riempimento a destra tolti; vuoto o soli spazi = campo assente | **[DECISO, Diego 24-11]** | chiusa |
| PRD-03 | Tabelle sorgente con le colonne: `sew_spedizioni_work` e `cli_dati_stampa_tf` (DBA); non `_2` né `sew_sped_pre_adv_online_out_tot` | si leggono se la SELECT le porta | — |
| PRD-04 | **Product ID**: la riga ha un solo valore, che va su `articolo[0]`. Dipende dalla regola di scrittura del consumer (primo Product ID del collo, assunzione; alternativa: tutti separati da `\|`, da dividere qui sugli articoli) | `articolo[0]` | Diego (SF, Open Point 3) |
| PRD-05 | Chi scrive le colonne sorgente: portali e web service, fuori perimetro | lettura spenta finché non lo fanno | Poste |
| PRD-06 | SELECT nelle properties esterne | da estendere se elencano le colonne | Diego |
| PRD-07 | Topic e schedulazione | `preadvising.pre-enrichment` da properties | Diego |
| PRD-08 | Tipi delle colonne create dal DBA | presunto `char` con `DEFAULT ''` | DBA |

## 11. Riferimenti

- [consumer-sew-sped.md](consumer-sew-sped.md) (stesso repo).
- [ddl-sew-146073.md](ddl-sew-146073.md).
- [analisi.md](../analisi.md); SF e DP in `documenti/`.
