# `ce-dichiarato-ldv-pdb-sync` — Documento funzionale per lo sviluppo (Compliance USA, invio a BEP)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Versione**: 0.1 · **Data**: 2026-12-01
**Autrice**: Mary (analyst) · **Destinatario**: sviluppatore di `ce-dichiarato-ldv-pdb-sync` (Amelia)
**Intervento HLD**: 06 della fase 2, "Invio e ricezione verso BEP" (stima TOW 1.2 di 0,54), anticipato nello sviluppo il 2026-12-01 [DECISO, Diego]
**Repository**: `gitlab.alm.poste.it/CORRIERE-ESPRESSO/PREADVISING/ce-dichiarato-ldv-pdb-sync` (in locale `gitposte/SDA/preadvising/CORRIERE-ESPRESSO_PREADVISING_ce-dichiarato-ldv-pdb-sync`)
**Branch**: `146073_bep_zonos` da `origin/develop` (`243e486`), worktree `gitposte/SDA/wt146073/ldv-pdb-sync`. Stato: commit `24cfa58`, **non pubblicato** (lo controlla Diego)
**Stack**: Spring Boot 3, Java 17, Kafka, client REST (`RestClient`, Resilience4j)
**Generato da**: [prompt-ce-dichiarato-ldv-pdb-sync.md](prompt-ce-dichiarato-ldv-pdb-sync.md)
**Fonti**: `documenti/ICD_BEP_ALL_CanaleWEBSERVICE_RESTJSON_v2.2.md` (**vincolante** per la request); [analisi.md](../analisi.md); decisione di Diego del 26-11 sulla posizione dei campi; decisione di Diego del 2026-12-01 sulla verifica PDB a carico di BEP; codice al commit `24cfa58`
**Documento collegato**: [ce-dichiarato-ldv-pdb.md](ce-dichiarato-ldv-pdb.md), stessa modifica sul canale file Kafka

Etichette: **[FATTO]** (ICD o codice, con la fonte), **[DECISO]** (data e riferimento), **[ASSUNTO]** (ID e default, sezione 10).

---

## 1. Contesto e obiettivo

`ce-dichiarato-ldv-pdb-sync` è la lavorazione `ldv-bep-sync` dell'orchestratore per EURODIS
(`EUD_INVIOFILE`): consuma `preadvising.enrichment.bepsync`, chiama in modo sincrono il servizio REST
di creazione LDV di BEP (`POST` su `client.pdb-sync.url` + `waybill-create-path`, servizio
`createWaybill` dell'ICD §2.2), arricchisce il tracciato con la response e lo ripubblica su
`preadvising.enrichment` [FATTO, `KafkaConsumer`, `PdbSyncClientImpl`, `PdbResponseMapper`].

Con l'ICD web service **v2.2** BEP accetta `accountKey` in testata e
`waybills[].data.declared[].items[].productId` per articolo [FATTO, ICD §2.2.1].

Nella 146073 il servizio deve conoscere i campi `zonos_*` del tracciato, per non perderli in uscita, e
inviare a BEP `accountKey` e `productId`.

**La verifica sui flussi PDB la fa BEP [DECISO, Diego 2026-12-01].** La catena non applica regole di
compliance sui canali PDB (`PDB_*`, `EUD_*`): propaga i campi e li invia; BEP verifica e risponde con
gli errori 100/101.

**Non fa**: verifiche di obbligatorietà o formato; invio del Declaration ID (fase 2); trasformazioni
dei valori (R-04).

## 2. Requisiti coperti

| Fonte | Cosa chiede | Dove nel documento |
|---|---|---|
| HLD fase 2, int. 06: aggiungere alla richiesta verso BEP i due nuovi campi | `accountKey`, `productId` | 4, 5.2, 5.3 |
| ICD v2.2, registro 2.2: codici 100 e 101 aggiornati | errori sui campi nuovi | 5.5 |
| ICD v2.2, registro 2.2: nome `costCenterCode` corretto | verifica del nome | 5.6 |
| Descrizione §5: nessun impatto sugli scenari non USA | request invariata senza i campi | 5.4 |

## 3. Dove si interviene nel codice [FATTO, commit `24cfa58`]

| Classe | Modifica |
|---|---|
| `dto/dichiarato/ColloDTO` | `zonosAccountKey`, `zonosDeclarationId`: `@JsonProperty("zonos_…")`, `@ToString.Exclude` |
| `dto/dichiarato/ArticoloDTO` | `zonosProductId`: `@JsonProperty("zonos_product_id")`, `@ToString.Exclude` |
| `dto/pdb/PdbWaybillRequest` | `accountKey` dopo `contractCode`, `@JsonInclude(NON_NULL)`, `@ToString.Exclude` |
| `dto/pdb/PdbItemRequest` | `productId` dopo `taric`, `@JsonInclude(NON_NULL)`, `@ToString.Exclude` |
| `mapper/PdbRequestMapper` | `accountKeyOf(payload)` e `productIdOf(articolo)`; costanti `AND`/`RIT` (Sonar) |
| `client/PdbSyncClientImpl` | la request loggata a INFO passa da `ZonosLogMasker.mask` |
| `util/ZonosLogMasker` (nuovo) | sostituisce con `***` i valori Zonos in un JSON da loggare |

L'`ObjectMapper` ha `NON_NULL` (`AppConfig`): i campi assenti non compaiono né nella request né nel
tracciato ripubblicato.

## 4. Mapping dei campi

| Tracciato unico | Request createWaybill (ICD v2.2) | Regola |
|---|---|---|
| `spedizione[].collo[].zonos_account_key` | `accountKey` (testata) | primo valore non vuoto fra i colli (5.2) |
| `spedizione[].collo[].articolo[].zonos_product_id` | `waybills[].data.declared[].items[].productId` | stesso articolo da cui nasce l'item, senza trasformazioni (5.3) |
| `spedizione[].collo[].zonos_declaration_id` | — | **non inviato** (fase 2); solo ripubblicato |

Nel DTO di oggi `waybills` è una lista di liste (un gruppo per spedizione): il percorso effettivo è
`waybills[][].data.declared[].items[].productId`. È la struttura già in uso, non cambia.

## 5. Regole funzionali

### 5.1 Valori vuoti

Assente, vuoto o di soli spazi = non valorizzato, non inviato. Il valore valorizzato si invia così com'è.

### 5.2 `accountKey` di testata

| ID | Regola |
|---|---|
| RS-01 | `accountKey` = primo `zonos_account_key` valorizzato, nell'ordine spedizioni, colli |
| RS-02 | nessun collo valorizzato → `accountKey` assente dal JSON |
| RS-03 | Account Key **diverse** fra i colli → si invia la **prima**, log `WARN` con `idPreadvising`, numero di colli valorizzati e di valori distinti, **senza i valori** [ASSUNTO, LPS-AS-01] |

### 5.3 `productId` dell'item

Ogni item riceve lo `zonos_product_id` del proprio articolo; un articolo senza valore non ha la chiave
`productId`, gli altri non cambiano.

### 5.4 Nessun impatto senza Zonos

Senza i campi il JSON della request è **identico a oggi**: nessuna chiave `accountKey` o `productId`.

### 5.5 Errori 100/101 di BEP

Testi dell'ICD v2.2, §4.1: gli stessi del canale file (`Dati obbligatori mancanti: accountKey (…)`,
`… productId articolo <n> (…)`, `Dati non conformi: accountKey (formato atteso …)`, `… productId
articolo <n> (lunghezza massima 255 caratteri)`).

**Il meccanismo di attribuzione del campo non esiste in questo servizio** [FATTO, `PdbResponseMapper`].
Oggi un errore di BEP (sul `result` o sul singolo waybill) diventa `result` `KO` e description
`PDB:<codice>-<testo BEP>`, per esempio `PDB:100-Dati obbligatori mancanti: accountKey (obbligatorio
per spedizioni merce verso USA)`. A valle l'orchestratore separa al primo `-` (chiave `PDB:100`) e il
monitoring al primo `:`: il "campo in errore" mostrato in console è quindi `Dati obbligatori
mancanti` e la descrizione `accountKey (…)`. Il testo BEP arriva intero e indica il campo e
l'articolo; non c'è il nome `zonos_*`. Non si introduce il meccanismo di `ce-dichiarato-ldv-pdb`
(`BepErrorFieldResolver`) in questa iniziativa [ASSUNTO, LPS-AS-03].

### 5.6 Nome `costCenterCode`

Il registro 2.2 dichiara corretto il nome `costCenterCode`. Il DTO `PdbWaybillRequest` usa già
`costCenterCode`: **nessuna correzione** [FATTO]. Il servizio non invia `fileRecordOrder` (non previsto
dall'ICD web service).

Differenze preesistenti con l'ICD, **non toccate**: `channel` vale `POU` (l'ICD indica `WEBSERVICES`),
c'è `operatorId` e manca `shipmentDate`. Sono il comportamento di oggi in produzione.

## 6. Esempio [dati inventati]

```json
{ "channel": "POU", "contractCode": "CONTR-1",
  "accountKey": "credential_live_11111111-2222-3333-4444-555555555555",
  "costCenterCode": "CC-1",
  "waybills": [[{ "data": { "declared": [{ "parcelLabel": "SEG-1",
    "items": [ { "itemNumber": "1", "taric": "6109100010", "productId": "prod-zonos-001" } ] }] } }]] }
```

Nel log INFO `PDB waybillCreate REQUEST` la stessa request appare con `"accountKey":"***"` e
`"productId":"***"`.

## 7. Requisiti non funzionali e osservabilità

- **Log**: la request è loggata per intero a INFO da sempre; ora con i valori Zonos mascherati. I DTO
  escludono i campi da `toString`; il WARN di RS-03 non riporta i valori. La response non contiene i
  campi.
- Nessuna nuova configurazione o metrica.

## 8. Criteri di accettazione

| ID | Criterio |
|---|---|
| AC-01 | Con i campi, la request ha `accountKey` in testata e `productId` sull'item giusto |
| AC-02 | Senza i campi (o vuoti), il JSON non contiene `accountKey` e `productId` |
| AC-03 | Più colli con la stessa Account Key: una sola, nessun WARN |
| AC-04 | Account Key diverse: si invia la prima, WARN senza valori |
| AC-05 | Il tracciato ripubblicato (dopo la response) contiene i tre campi `zonos_*` |
| AC-06 | Nessun valore Zonos nei log e in `toString` |
| AC-07 | Errore BEP 100/101 sui campi nuovi → `KO` con description `PDB:<codice>-<testo BEP>` integro |

## 9. Casi di test [FATTO, `PdbRequestMapperZonosTest`]

| Test | Copre |
|---|---|
| `campiPresenti_accountKeyInTestataEProductIdSugliItem` | AC-01, Declaration ID non inviato |
| `campiAssenti_jsonSenzaChiavi`, `valoriVuotiODiSoliSpazi_nonInviati` | AC-02 |
| `piuColliStessaAccountKey_unaInTestataNessunWarn` | AC-03 |
| `piuColliAccountKeyDiverse_primaInTestataEWarnSenzaValori` | AC-04 |
| `piuArticoliConProductIdDiversi_ognunoSulSuoItem` | 5.3 |
| `tracciatoRipubblicato_conservaICampiZonos` | AC-05 |
| `toString_senzaValoriZonos`, `logMasker_mascheraLaRequestLoggataDalClient` | AC-06 |
| `errore100AccountKey_descriptionConTestoBep`, `errore101ProductId_descriptionConTestoBep` | AC-07 |

Esito al commit `24cfa58`: **14 test verdi** (2 prima della modifica, nessun fallimento preesistente).

## 10. Assunzioni e domande aperte

| ID | Punto | Default |
|---|---|---|
| LPS-AS-01 | Account Key diverse fra i colli | si invia la prima, WARN senza valori |
| LPS-AS-02 | `productId` vuoto o di soli spazi | non inviato |
| LPS-AS-03 | Attribuzione del campo negli errori 100/101 | non introdotta: la console mostra il testo BEP intero. Se serve il nome `zonos_*` come per `ce-dichiarato-ldv-pdb`, va portato `BepErrorFieldResolver` qui |
| LPS-DA-01 | `channel` `POU`, `operatorId` e assenza di `shipmentDate` diversi dall'ICD v2.2 | preesistenti, non toccati: da confermare con BEP se l'ICD è aggiornato |

## 11. Riferimenti

- `documenti/ICD_BEP_ALL_CanaleWEBSERVICE_RESTJSON_v2.2.md` (§2.2.1 request, §4.1 errori).
- [ce-dichiarato-ldv-pdb.md](ce-dichiarato-ldv-pdb.md), [ce-dichiarato-orchestratore.md](ce-dichiarato-orchestratore.md).
