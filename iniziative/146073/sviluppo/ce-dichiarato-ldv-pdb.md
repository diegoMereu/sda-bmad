# `ce-dichiarato-ldv-pdb` — Documento funzionale per lo sviluppo (Compliance USA, invio a BEP)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Versione**: 0.1 · **Data**: 2026-12-01
**Autrice**: Mary (analyst) · **Destinatario**: sviluppatore di `ce-dichiarato-ldv-pdb` (Amelia)
**Intervento HLD**: 06 della fase 2, "Invio e ricezione verso BEP" (stima TOW 1.2 di 0,54), anticipato nello sviluppo il 2026-12-01 [DECISO, Diego]
**Repository**: `gitlab.alm.poste.it/CORRIERE-ESPRESSO/PREADVISING/ce-dichiarato-ldv-pdb` (in locale `gitposte/SDA/preadvising/CORRIERE-ESPRESSO_PREADVISING_ce-dichiarato-ldv-pdb`)
**Branch**: `146073_bep_zonos` da `origin/develop` (`25ccdf5`), worktree `gitposte/SDA/wt146073/ldv-pdb`. Stato: commit `2a2de06`, **non pubblicato** (lo controlla Diego)
**Stack**: Spring Boot 3, Java 17, Kafka, MongoDB (sola lettura), client SOAP verso SAP-EM
**Generato da**: [prompt-ce-dichiarato-ldv-pdb.md](prompt-ce-dichiarato-ldv-pdb.md)
**Fonti**: `documenti/ICD_BEP_MEDIATION_CanaleFile_KAFKA_v2.6.md` (**vincolante** per la request); [analisi.md](../analisi.md); decisione di Diego del 26-11 sulla posizione dei campi; decisione di Diego del 2026-12-01 sulla verifica PDB a carico di BEP; codice al commit `2a2de06`
**Documento collegato**: [ce-dichiarato-ldv-pdb-sync.md](ce-dichiarato-ldv-pdb-sync.md), stessa modifica sul canale web service

Etichette usate nel documento:
- **[FATTO]**: scritto nell'ICD o nel codice; la fonte è indicata.
- **[DECISO]**: decisione presa, con data e riferimento.
- **[ASSUNTO]**: scelta adottata per non bloccare lo sviluppo, con ID e default. Va confermata (sezione 10).

---

## 1. Contesto e obiettivo

`ce-dichiarato-ldv-pdb` è la lavorazione `ldv-pdb` dell'orchestratore per i flussi PDB (`PDB_*`,
`EUD_INVIOSYSTEM`): consuma `preadvising.enrichment.pdb`, costruisce la request di creazione LDV e la
produce sul topic Kafka di BEP del canale (`PACCHI.MEDIATION.BEP.INVIOFILEREQUEST`,
`…INVIOSYSTEMREQUEST`, `…RICHMASSIVAREQUEST`, `…INVIOEASYREQUEST`); consuma la response, rilegge il
tracciato da `dichiarato_events` e lo ripubblica su `preadvising.enrichment` con `result` `OK`/`KO`
[FATTO, `KafkaConsumer`, `BepRequestProducer`, `BepResponseConsumer`, `TracciatoStoreImpl`].

Con l'ICD canale file **v2.6** BEP accetta due campi nuovi per le spedizioni di merce verso gli USA:
`accountKey` in testata e `waybills[].data.declared.items[].productId` per articolo [FATTO, ICD §1.1.1].

Nella 146073 il servizio deve:

1. **conoscere i campi del tracciato** `zonos_account_key` e `zonos_declaration_id` (collo) e
   `zonos_product_id` (articolo), per non perderli quando ripubblica il tracciato;
2. **inviarli a BEP**: `accountKey` e `productId`;
3. **ricondurre al campo** gli errori 100/101 di BEP sui due campi nuovi.

**La verifica sui flussi PDB la fa BEP [DECISO, Diego 2026-12-01].** Sui canali PDB (`PDB_*`, `EUD_*`)
la catena di preadvising non applica regole di compliance: propaga i campi e li invia a BEP, che
verifica obbligatorietà e formato e risponde con gli errori 100/101. Questo chiude PA-14.

**Non fa**:

| Fuori perimetro | Riferimento |
|---|---|
| Verifica di obbligatorietà o formato di Account Key e Product ID | BEP (errori 100/101); per i canali SDA `ce-dichiarato-ldv` (`1320`…`1323`) |
| Invio del Declaration ID a BEP | fase 2, l'ICD non lo prevede |
| Trasformazione dei valori (`trim`, maiuscole, troncamenti) | R-04 |

## 2. Requisiti coperti

| Fonte | Cosa chiede | Dove nel documento |
|---|---|---|
| HLD fase 2, int. 06: aggiungere alla richiesta verso BEP i due nuovi campi | `accountKey`, `productId` | 4, 5.2, 5.3 |
| ICD v2.6, registro 2.6: codici 100 e 101 aggiornati | errori sui campi nuovi | 5.5 |
| ICD v2.6, registro 2.6: nomi `costCenterCode` e `fileRecordOrder` corretti | verifica dei nomi | 5.6 |
| Descrizione §5: nessun impatto sugli scenari non USA | request invariata senza i campi | 5.4 |

## 3. Dove si interviene nel codice [FATTO, commit `2a2de06`]

| Classe | Modifica |
|---|---|
| `dto/dichiarato/ColloDTO` | `zonosAccountKey`, `zonosDeclarationId`: `@JsonProperty("zonos_…")`, `@ToString.Exclude` |
| `dto/dichiarato/ArticoloDTO` | `zonosProductId`: `@JsonProperty("zonos_product_id")`, `@ToString.Exclude` |
| `dto/bep/BepWaybillRequest` | `accountKey` dopo `contractCode`, `@JsonInclude(NON_NULL)`, `@ToString.Exclude` |
| `dto/bep/ItemRequest` | `productId` dopo `taric`, `@JsonInclude(NON_NULL)`, `@ToString.Exclude` |
| `mapper/BepRequestMapper` | `accountKeyOf(tracciati)` e `productIdOf(articolo)`; `@Slf4j` per il WARN |
| `application.yaml`, `bep.mapping.error-text-labels` | due regole per i testi 100/101 (5.5) |
| `kafka/consumer/KafkaConsumer` | il payload ricevuto si logga con `ZonosLogMasker.mask` |
| `util/ZonosLogMasker` (nuovo) | sostituisce con `***` i valori di `zonos_account_key`, `zonos_product_id`, `zonos_declaration_id`, `accountKey`, `productId` in un JSON da loggare |

`@Field` non serve: il tracciato letto da Mongo si converte con Jackson (`objectMapper.convertValue`
in `TracciatoStoreImpl`), quindi basta `@JsonProperty`. L'`ObjectMapper` del servizio ha `NON_NULL`
(`AppConfig`): i campi assenti non compaiono né nella request né nel tracciato ripubblicato.

## 4. Mapping dei campi

| Tracciato unico | Request BEP (ICD v2.6) | Regola |
|---|---|---|
| `spedizione[].collo[].zonos_account_key` | `accountKey` (testata) | primo valore non vuoto fra i colli della request (5.2) |
| `spedizione[].collo[].articolo[].zonos_product_id` | `waybills[].data.declared[].items[].productId` | stesso articolo da cui nasce l'item, senza trasformazioni (5.3) |
| `spedizione[].collo[].zonos_declaration_id` | — | **non inviato** (fase 2); solo ripubblicato |

Corrispondenze già esistenti, invariate: ogni spedizione → un `waybills[]`; ogni collo → un
`declared[]`; ogni articolo del collo → un `items[]`, nello stesso ordine.

## 5. Regole funzionali

### 5.1 Valori vuoti [DECISO, ICD v2.6 e Diego 2026-12-01]

Un valore assente, vuoto o di soli spazi vale come **non valorizzato** e non viene inviato. Un valore
valorizzato si invia così com'è, senza `trim`.

### 5.2 `accountKey` di testata

La request contiene le LdV di una spedizione: i colli, e nel caso andata/ritorno le due tratte
`[A, R]` in un'unica request. BEP riporta l'`accountKey` su tutte le LdV della richiesta.

| ID | Regola |
|---|---|
| RB-01 | `accountKey` = primo `zonos_account_key` valorizzato, nell'ordine tracciati (andata, ritorno), spedizioni, colli |
| RB-02 | nessun collo valorizzato → `accountKey` assente dal JSON |
| RB-03 | colli con Account Key **diverse** → si invia la **prima** e si scrive un log `WARN` con `idPreadvising`, numero di colli valorizzati e numero di valori distinti, **senza i valori** |

[ASSUNTO, LPB-AS-01] Con valori diversi non si scarta: la spedizione resta una e BEP accetta una sola
Account Key per richiesta. Il caso non dovrebbe presentarsi, perché il builder ripete la stessa
Account Key su tutti i colli.

### 5.3 `productId` dell'item

| ID | Regola |
|---|---|
| RB-04 | ogni item riceve lo `zonos_product_id` del proprio articolo |
| RB-05 | articolo senza valore (o vuoto) → `productId` assente da quell'item; gli altri item non cambiano |

### 5.4 Nessun impatto senza Zonos

Se il tracciato non porta i campi, il JSON della request è **identico a oggi**: nessuna chiave
`accountKey` o `productId` (`@JsonInclude(NON_NULL)` sui due campi, oltre a quello di classe).

### 5.5 Errori 100/101 di BEP

Testi dell'ICD v2.6, §2.1 [FATTO]:

| Codice | Testo |
|---|---|
| 100 | `Dati obbligatori mancanti: accountKey (obbligatorio per spedizioni merce verso USA)` |
| 100 | `Dati obbligatori mancanti: productId articolo <n> (obbligatorio per spedizioni merce verso USA)` |
| 101 | `Dati non conformi: accountKey (formato atteso credential_live_XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX)` |
| 101 | `Dati non conformi: productId articolo <n> (lunghezza massima 255 caratteri)` |

Il meccanismo esiste già: `BepErrorFieldResolver`, per i soli codici 100/101, cerca nel testo
`errorDescription` le regex di `bep.mapping.error-text-labels` (la prima che corrisponde vince) e
mette l'etichetta del campo nella description del tracciato, `BEP:<codice>-<etichetta>: <testo BEP>`.
Si aggiungono in testa due regole:

| Pattern (case-insensitive) | Etichetta |
|---|---|
| `\baccountKey\b` | `zonos_account_key` |
| `\bproductId\b` | `zonos_product_id` |

Esempio: `BEP:100-zonos_account_key: Dati obbligatori mancanti: accountKey (obbligatorio per
spedizioni merce verso USA)`. L'orchestratore separa al primo `-` (chiave `BEP:100`), il monitoring al
primo `:` (campo `zonos_account_key`, descrizione con il testo BEP intero, compreso `articolo <n>`).
L'esito del preavviso è uno scarto come gli altri errori BEP (`PREADVISING_PARZIALE_E_BLOCCATO`). I
nomi dei campi sono quelli del tracciato (gli errori `1320`…`1323` di `ce-dichiarato-ldv` usano invece,
dal 22-12, i nomi leggibili `Zonos Account Key` / `Zonos Product Id`, commit `2c1a9a3`).

### 5.6 Nomi `costCenterCode` e `fileRecordOrder`

Il registro 2.6 dichiara corretti i nomi dei due campi. Nel DTO `BepWaybillRequest` sono già
`costCenterCode` e `fileRecordOrder`, uguali all'ICD v2.6: **nessuna correzione** [FATTO].

## 6. Esempio [dati inventati]

Tracciato (ridotto):

```json
{ "spedizione": [{ "collo": [{
  "segnacollo": "SEG-1",
  "zonos_account_key": "credential_live_11111111-2222-3333-4444-555555555555",
  "zonos_declaration_id": "DECL000000001",
  "articolo": [ { "posizione": "1", "codice_taric": "6109100010", "zonos_product_id": "prod-zonos-001" } ]
}]}]}
```

Request BEP (ridotta):

```json
{ "channel": "INVIOFILE", "contractCode": "CONTR-1",
  "accountKey": "credential_live_11111111-2222-3333-4444-555555555555",
  "waybills": [{ "data": { "declared": [{ "parcelLabel": "SEG-1",
    "items": [ { "itemNumber": "1", "taric": "6109100010", "productId": "prod-zonos-001" } ] }] } }] }
```

Il Declaration ID non compare nella request; resta nel tracciato ripubblicato su `preadvising.enrichment`.

## 7. Requisiti non funzionali e osservabilità

- **Log**: i valori Zonos non compaiono mai. Il payload in ingresso (log INFO del `KafkaConsumer`) è
  mascherato con `ZonosLogMasker`; i DTO escludono i campi da `toString`; il WARN di RB-03 non riporta i
  valori. La request BEP non si logga.
- Nessuna nuova configurazione, metrica o variabile d'ambiente. Messaggi più lunghi al massimo di 52
  caratteri per request e 255 per articolo.

## 8. Criteri di accettazione

| ID | Criterio |
|---|---|
| AC-01 | Con i campi nel tracciato, la request ha `accountKey` in testata e `productId` sull'item dell'articolo giusto |
| AC-02 | Senza i campi (o con valori vuoti/di soli spazi), il JSON della request non contiene le chiavi `accountKey` e `productId` |
| AC-03 | Più colli con la stessa Account Key: una sola `accountKey`, nessun WARN |
| AC-04 | Più colli con Account Key diverse: si invia la prima, WARN senza valori |
| AC-05 | Il tracciato ripubblicato contiene `zonos_account_key`, `zonos_declaration_id`, `zonos_product_id` |
| AC-06 | Nessun valore Zonos nei log e in `toString` |
| AC-07 | Errore BEP 100/101 su `accountKey` → description `BEP:<codice>-zonos_account_key: <testo>`; su `productId` → `…-zonos_product_id: …` |

## 9. Casi di test [FATTO, `BepRequestMapperZonosTest`, `BepErrorDescriptionContractTest`]

| Test | Copre |
|---|---|
| `campiPresenti_accountKeyInTestataEProductIdSugliItem` | AC-01, Declaration ID non inviato |
| `campiAssenti_jsonSenzaChiavi`, `valoriVuotiODiSoliSpazi_nonInviati` | AC-02 |
| `piuColliStessaAccountKey_unaInTestataNessunWarn` | AC-03 |
| `piuColliAccountKeyDiverse_primaInTestataEWarnSenzaValori` | AC-04 |
| `andataRitorno_accountKeyDalPrimoColloValorizzatoDellaRequest` | RB-01 su `[A, R]` |
| `piuArticoliConProductIdDiversi_ognunoSulSuoItem` | RB-04, RB-05 |
| `tracciatoRipubblicato_conservaICampiZonos` | AC-05, anche dalla conversione del documento Mongo |
| `toString_senzaValoriZonos`, `logMasker_mascheraTracciatoERequest` | AC-06 |
| `errore100AccountKey_…`, `errore101ProductId_…`, `errore100AccountKey_descriptionSulTracciatoConCampoZonos` | AC-07 con la configurazione reale di `application.yaml` |
| `BepErrorDescriptionContractTest` (due righe nuove) | split di orchestratore e monitoring |

Esito al commit `2a2de06`: **432 test verdi** (416 prima della modifica, nessun fallimento preesistente).

## 10. Assunzioni e domande aperte

| ID | Punto | Default |
|---|---|---|
| LPB-AS-01 | Account Key diverse fra i colli della stessa request | si invia la prima, WARN senza valori |
| LPB-AS-02 | `productId` vuoto o di soli spazi | non inviato, come per `accountKey` (l'ICD lo dice solo per `accountKey`) |
| LPB-DA-01 | Il registro 2.6 dell'ICD cita l'iniziativa "146023": probabilmente un refuso per 146073 (lo stesso refuso è nella descrizione del cliente) | da segnalare a BEP |

## 11. Riferimenti

- `documenti/ICD_BEP_MEDIATION_CanaleFile_KAFKA_v2.6.md` (§1.1.1 request, §2.1 errori).
- [ce-dichiarato-ldv-pdb-sync.md](ce-dichiarato-ldv-pdb-sync.md), [ce-dichiarato-ldv.md](ce-dichiarato-ldv.md) (errori `1320`…`1323` sui canali SDA).
- `contesto/microservizi-preadvising.md`, `contesto/linee-guida-sviluppo.md`.
