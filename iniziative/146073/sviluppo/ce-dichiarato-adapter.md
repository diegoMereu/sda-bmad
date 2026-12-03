# `ce-dichiarato-adapter` — Documento funzionale per lo sviluppo (fase 1)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Fase**: 1 · **Versione**: 0.3 · **Data**: 2026-12-03
**Intervento HLD**: 05 dell'HLD del 09-11; **14** nel nuovo HLD fase 1 (`documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx`, 146023 è un refuso). La numerazione dei documenti non cambia finché non c'è una decisione
**Autrice**: Mary (analyst) · **Destinatario**: sviluppatore del `ce-dichiarato-adapter`
**Repository**: `gitlab.alm.poste.it/CORRIERE-ESPRESSO/PREADVISING/ce-dichiarato-adapter` (locale `gitposte/SDA/preadvising/ce-dichiarato-adapter`)
**Branch**: `develop` [DECISO, Diego 2026-11-24]. Commit della 146073 su `origin/develop`: `7c85f38`
(canale PDB, 26-11), `09bb240` (Sonar sui test), `6f026ee` (canale PDW e `ZonosLogMasker`, 03-12).
Mai sviluppo su `master` né su branch di altre iniziative.
**Stato**: PDB e PDW sviluppati, **ILP aperto**; PDB **in collaudo** (tag `26.12.01`, contiene `7c85f38` e `09bb240`); PDW (`6f026ee`) **non in collaudo**.
**Stack**: Spring Boot, Java 17, Spring Kafka, Jackson, Lombok
**Generato da**: [prompt-ce-dichiarato-adapter.md](prompt-ce-dichiarato-adapter.md)
**Fonti**: [analisi.md](../analisi.md), "Contratto della fase 1" (**vincolante**); SF 0.5 e DP 0.4
(`documenti/`); ICD BEP canale file v2.6 (`PARAM_CLASS` `ACCOUNT_KEY`, `CUSTOMS_PRODUCT_ID`); tracciato del
cliente `documenti/tracciato-InvioPreWeb-146023-ENTRYTYPE_13_USA.xlsx` (posizioni 76-78); codice di
`origin/develop` al commit `6f026ee`.
**Modifiche della 0.3**: tolta la nota "rimandato al punto 2" e la sorgente provvisoria
`code_accountKey`; campi sul **collo** (Diego 26-11); canale PDB da `PACCHI.BEP.ALL.ANAG_LDV`
(`contract_accountKey`, `customsDeclaration_items[].productId`) e canale PDW (`DECLARATION_ID`,
`ACCOUNT_KEY`, `PRODUCT_ID` diviso sul `|`) sviluppati; valori zonos mascherati nei log
(`ZonosLogMasker`); ILP aperto; esempi, AC e TC riscritti.

Etichette: **[FATTO]** (HLD, codice o documenti del cliente, con la fonte), **[DECISO]** (data e
riferimento), **[ASSUNTO]** (ID e default, da confermare nella sezione 11).

---

## 1. Contesto e obiettivo

L'adapter è uno degli **ingressi** della catena [FATTO, codice]: consuma tre sorgenti, converte ogni
messaggio nel tracciato unico (`DichiaratoOutputDTO`) e lo pubblica.

| Sorgente | Topic | Mapper | Pubblica su | Stato 146073 |
|---|---|---|---|---|
| PDB/BEP (anche EUD) | `PACCHI.BEP.ALL.ANAG_LDV` | `PdbMapper` | `preadvising.pre-enrichment`; esiti BEP (`enrichment_bep`) su `preadvising.enrichment` | **sviluppato** (`7c85f38`) |
| PDW | `PACCHI.PDW.TT.PREWEB` | `PdwMapper` | `preadvising.pre-enrichment` | **sviluppato** (`6f026ee`) |
| ILP | `PACCHI.ILP.ANAGLDV` (solo `inbound`) | `IlpMapper` | `preadvising.pre-enrichment` | **aperto**: nomi e livello dei campi non ricevuti |

Campi del tracciato unico (ICD v13; livello collo deciso da Diego il 26-11):

| Campo | Livello | Lunghezza |
|---|---|---|
| `zonos_account_key` | `spedizione[].collo[]`, una per LDV | 52 |
| `zonos_product_id` | `spedizione[].collo[].articolo[]` | 1-255 |
| `zonos_declaration_id` | `spedizione[].collo[]` | 13, fase 2, fuori dall'ICD v13; valorizzato solo da PDW |

**Non fa**: verifiche di presenza e lunghezza (sui flussi PDB le fa BEP con gli errori 100/101, Diego
01-12; sui flussi SDA `ce-dichiarato-ldv`); Zonos; invio a BEP (`-ldv-pdb`, `-ldv-pdb-sync`).

## 2. Interventi HLD coperti

| Int. (HLD 09-11 / nuovo HLD) | Testo HLD [FATTO] | Copertura |
|---|---|---|
| 05 / 14 | "adeguato il ms ce-dichiarato-adapter per la ricezione dei nuovi campi nei consumer in lettura pdb e pdw, ilp — modifica dei 3 consumer" | PDB e PDW fatti; ILP aperto |

## 3. Dove si interviene nel codice (fatto su `develop`)

| Punto | Cosa c'è |
|---|---|
| `kafka/dto/ColloDTO.java` | `zonosAccountKey` → `zonos_account_key`, `zonosDeclarationId` → `zonos_declaration_id` (`@JsonProperty`, `@Field`); `NON_NULL` sui soli campi zonos: se assenti non compaiono nel JSON |
| `kafka/dto/ArticoloDTO.java` | `zonosProductId` → `zonos_product_id` |
| `kafka/dto/pdb/PdbMessageDTO.java` | `contract_accountKey` (Account Key, `PARAM_CLASS` `ACCOUNT_KEY` dell'ICD BEP), `@ToString.Exclude` |
| `kafka/dto/pdb/DeclarationItem.java` | `productId` (`CUSTOMS_PRODUCT_ID`); considerato da `hasValidProperties()`: un articolo con il solo Product ID non viene scartato |
| `mapper/PdbMapper.java` | Account Key sul collo di ogni messaggio (anche nel multicollo degli esiti BEP, `toOutputPDBFase2`: ogni collo porta la sua); Product ID in `convertToOutputItem` |
| `kafka/dto/pdw/PreWebDTO.java` | `DECLARATION_ID`, `ACCOUNT_KEY`, `PRODUCT_ID`, `@ToString.Exclude` |
| `mapper/PdwMapper.java` | Declaration ID e Account Key sul collo (il PRE_WEB ha un collo per LDV); `toArticoli`: un articolo per ogni ID di `PRODUCT_ID` diviso sul `\|`, stesso ordine; `VALORE_DICH` solo sul primo articolo; senza `PRODUCT_ID` un solo articolo come oggi |
| `utils/ZonosLogMasker.java` | maschera con `***` i valori di `zonos_*`, `ACCOUNT_KEY`, `DECLARATION_ID`, `PRODUCT_ID`, `contract_accountKey`, `productId` nei JSON loggati da `KafkaConsumerPDB`, `KafkaConsumerPDW`, `AdapterPDBService`, `AdapterPDWService`, `PDBFase2Service` |
| `mapper/IlpMapper.java`, DTO ILP | **nessuna modifica**: aperto |
| test | `PdbMapperZonosTest`, `PdwMapperZonosTest`, `ZonosLogMaskerTest`; `PDBFase2ServiceTest` adeguato |

## 4. Il contratto in uscita

```json
{
  "spedizione": [{
    "collo": [{
      "id_ldv": "...",
      "zonos_account_key": "<52 caratteri>",
      "zonos_declaration_id": "<13 caratteri, solo PDW>",
      "articolo": [
        { "posizione": "1", "codice_taric": "...", "zonos_product_id": "<1-255 caratteri>" }
      ]
    }]
  }]
}
```

Tutti `String`, opzionali; se non valorizzati non compaiono (`NON_NULL`).

## 5. Regole e mapping

### 5.0 Regole comuni

| ID | Regola |
|---|---|
| RF-01 | Valori copiati **così come arrivano**: niente trim, maiuscolo, troncamento |
| RF-02 | Campo assente, `null` (PDB) o stringa vuota (PDW) → campo non valorizzato, nessun errore, nessun WARN |
| RF-03 | Il Product ID resta sull'articolo da cui viene; l'ordine degli articoli non cambia |
| RF-04 | Nessuna verifica né scarto |
| RF-05 | `ID_PRODOTTO` (PDW) e `services.product` (ILP) restano `codice_prodotto`: non sono il Product ID |
| RF-06 | I valori zonos non compaiono mai in chiaro nei log (`ZonosLogMasker`) |

### 5.1 PDB/BEP (`PACCHI.BEP.ALL.ANAG_LDV`) — sviluppato

| Campo sorgente | Campo tracciato unico |
|---|---|
| `contract_accountKey` (`PARAM_CLASS` `ACCOUNT_KEY`) | `spedizione[0].collo[i].zonos_account_key` (collo del messaggio) |
| `customsDeclaration_items[].productId` (`CUSTOMS_PRODUCT_ID`) | `collo[i].articolo[j].zonos_product_id` (stesso articolo, `posizione` = `itemNumber`) |

Negli esiti BEP i messaggi dello stesso `code_externalId` (uno per collo) si uniscono in una spedizione:
ogni collo conserva la sua Account Key e i suoi Product ID. Non c'è più un merge dell'Account Key in
testata.

### 5.2 PDW (`PACCHI.PDW.TT.PREWEB`) — sviluppato

Tracciato InvioPreWeb del cliente, campi nuovi in coda (posizioni 76-78, `String`, facoltativi):

| Campo sorgente | Campo tracciato unico | Regola |
|---|---|---|
| `DECLARATION_ID` | `collo[0].zonos_declaration_id` | così com'è |
| `ACCOUNT_KEY` | `collo[0].zonos_account_key` | così com'è |
| `PRODUCT_ID` (ID separati da `\|`) | `collo[0].articolo[k].zonos_product_id` | diviso sul `\|`: un articolo per ID, nello stesso ordine. Un segmento vuoto dà un articolo senza Product ID |

- Il valore dichiarato (`VALORE_DICH`) è della LDV e resta **solo sul primo articolo** [ASSUNTO, ADA-04].
- `posizione` degli articoli PDW resta `null`, come oggi.
- Obbligatorietà dei tre campi e ordine degli articoli in `PRODUCT_ID` sono da definire con Poste (SF,
  Open Point 1; ADA-03).

### 5.3 ILP — aperto

Nessun campo nel messaggio ILP per Account Key e Product ID: i nomi non sono stati ricevuti (SF, Open
Point 1). Finché non arrivano, l'adapter pubblica i messaggi ILP come oggi.

## 6. Esempi [dati inventati]

### UC-01 — PDB, spedizione USA con 2 articoli

```json
[{
  "code_barcode": "TST000000001", "code_externalId": "ORD-TEST-0001", "booking_channel": "WEBSERVICES",
  "contract_accountKey": "AKTEST0000000000000000000000000000000000000000000001",
  "customsDeclaration_items": [
    { "itemNumber": "1", "taric": "6109100010", "quantity": "2", "productId": "SKU-TEST-001" },
    { "itemNumber": "2", "taric": "4202920000", "quantity": "1", "productId": "SKU-TEST-002" }
  ]
}]
```

Uscita (estratto): `collo[0].zonos_account_key` = `AKTEST…01`, articoli `posizione` 1 e 2 con
`SKU-TEST-001` e `SKU-TEST-002`; nessun `zonos_declaration_id`.

### UC-02 — PDB, esiti BEP con 2 colli

Due messaggi con lo stesso `code_externalId`: collo A con `contract_accountKey` AK1 e `SKU-A1`, collo B
senza Account Key e con `SKU-B1`, `SKU-B2`. Uscita su `preadvising.enrichment`: due colli, A con AK1 e
`[SKU-A1]`, B senza Account Key e con `[SKU-B1, SKU-B2]`.

### UC-03 — PDW con tre Product ID

```json
{ "HEADER": { "channel": "PDW" },
  "TRACES": [ { "TRACE": { "PRE_WEB": {
    "ID_LDV": "TST000000003", "ID_PRODOTTO": "PRODTEST", "VALORE_DICH": 5000,
    "DECLARATION_ID": "DECLTEST00003",
    "ACCOUNT_KEY": "AKTEST0000000000000000000000000000000000000000000003",
    "PRODUCT_ID": "SKU-1|SKU-2|SKU-3" } } } ] }
```

Uscita: `collo[0].zonos_declaration_id` `DECLTEST00003`, `collo[0].zonos_account_key` `AKTEST…03`, tre
articoli con `zonos_product_id` `SKU-1`, `SKU-2`, `SKU-3`; `valore` 50 solo sul primo;
`codice_prodotto` come oggi.

### UC-04 — Messaggio di oggi, senza i campi

Uscita identica a quella di oggi: i campi zonos non compaiono (`NON_NULL`).

### UC-05 — Log

Il payload di UC-03 loggato in ingresso riporta `"ACCOUNT_KEY":"***"`, `"PRODUCT_ID":"***"`,
`"DECLARATION_ID":"***"`; il JSON in uscita `"zonos_account_key":"***"` e simili.

## 7. Configurazione

Nessuna proprietà nuova, nessuna modifica ai values Helm.

## 8. Requisiti non funzionali e osservabilità

- **Compatibilità**: nessun cambiamento per i messaggi senza i campi; test esistenti verdi.
- **Log**: valori mascherati (RF-06). Nessun attributo di span o tag di metrica con i valori.
- **Metriche**: il contatore proposto nella 0.2 non è stato implementato; non è richiesto.
- **Sonar**: costanti al posto dei letterali duplicati nei test (`09bb240`).

## 9. Criteri di accettazione

| # | Given / When / Then |
|---|---|
| AC-01 | Dato UC-01, il tracciato ha `collo[0].zonos_account_key` uguale a `contract_accountKey` e il Product ID su ogni articolo, nell'ordine |
| AC-02 | Dato UC-02, ogni collo ha la sua Account Key (o nessuna) e i suoi Product ID |
| AC-03 | Un articolo PDB con il solo `productId` non viene scartato |
| AC-04 | Dato UC-03, Declaration ID e Account Key sono sul collo, tre articoli con i Product ID nell'ordine di `PRODUCT_ID`, `valore` solo sul primo |
| AC-05 | PDW senza `PRODUCT_ID` (o vuoto): un solo articolo con il valore dichiarato, come oggi |
| AC-06 | Dato UC-04 per PDB, PDW e ILP, il tracciato è identico a oggi |
| AC-07 | I valori escono identici all'ingresso (spazi compresi); stringa vuota PDW = non valorizzato |
| AC-08 | Nei log di ingresso e uscita PDB e PDW i valori zonos sono `***` |
| AC-09 | ILP: nessun cambiamento finché i nomi non arrivano |
| AC-10 | I test esistenti sono verdi |

## 10. Casi di test

| TC | Tipo | Input | Atteso | AC |
|---|---|---|---|---|
| TC-01 | unit `PdbMapperZonosTest` | UC-01 | AC-01 | AC-01 |
| TC-02 | unit `PdbMapperZonosTest` / `PdbMapperFase2Test` | UC-02 | AC-02 | AC-02 |
| TC-03 | unit `PdbMapperZonosTest` | articolo con il solo `productId`; articolo tutto `null` | il primo c'è, il secondo no | AC-03 |
| TC-04 | unit `PdwMapperZonosTest` | UC-03; `PRODUCT_ID` con un solo ID; con segmento vuoto | AC-04 | AC-04 |
| TC-05 | unit `PdwMapperZonosTest` | senza `PRODUCT_ID`; `PRODUCT_ID` vuoto | AC-05 | AC-05 |
| TC-06 | unit | esempi di oggi delle tre sorgenti | AC-06 | AC-06 |
| TC-07 | unit | valori con spazi; stringhe vuote | AC-07 | AC-07 |
| TC-08 | unit `ZonosLogMaskerTest` | JSON con i nomi tracciato, PRE_WEB e BEP | valori `***`, resto invariato | AC-08 |
| TC-09 | regressione | `mvn -o test` | verde | AC-09, AC-10 |
| TC-10 | integrato svil | un messaggio a mano su `PACCHI.BEP.ALL.ANAG_LDV` e su `PACCHI.PDW.TT.PREWEB` | campi su `preadvising.pre-enrichment` e fino a `preadvising.completed` | AC-01, AC-04 |

Per TC-10 valgono le regole di [contesto/test-integrati.md](../../../contesto/test-integrati.md).

## 11. Assunzioni e domande aperte

| ID | Assunzione o domanda | Default adottato | Da confermare con |
|---|---|---|---|
| ADA-01 | Nomi sorgente PDB: `contract_accountKey`, `customsDeclaration_items[].productId` (ICD BEP) | sviluppato | chiusa |
| ADA-02 | Nomi sorgente PDW: `DECLARATION_ID`, `ACCOUNT_KEY`, `PRODUCT_ID` (tracciato InvioPreWeb) | sviluppato | chiusa |
| ADA-03 | **PDW, obbligatorietà e ordine**: il tracciato li dà facoltativi; l'ordine degli ID in `PRODUCT_ID` deve corrispondere a quello degli articoli, che PDW oggi non ha | ordine del valore, nessuna verifica | Poste (SF, Open Point 1) |
| ADA-04 | **PDW, articoli multipli**: il valore dichiarato è della LDV | solo sul primo articolo | Diego |
| ADA-05 | **ILP**: nomi e livello dei campi non ricevuti | nessuna modifica | Poste (SF, Open Point 1) |
| ADA-06 | Esiti BEP senza i campi: l'orchestratore non deve cancellare i valori già presenti | campi protetti nel merge dell'orchestratore | — |
| ADA-07 | **Commit locali non pubblicati** di Diego sul `develop` locale: `d6b92c9` (fix PDW: ritiro, codici nazione, nuovi campi PRE_WEB) e `db6230c` (documentazione mapping). `d6b92c9` tocca `PdwMapper`, come `6f026ee`: possibile conflitto al rebase | da riconciliare prima del push di Diego | Diego |
| ADA-08 | Account Key come dato riservato | mascherata nei log | — |
| ADA-09 | "Mapping verso PDB, IPER" della descrizione: l'adapter è solo ingresso | vale l'HLD | Poste |

## 12. Riferimenti

- [analisi.md](../analisi.md); SF (Open Point 1) e DP (flussi 26-29) in `documenti/`.
- [ce-dichiarato-ldv-pdb.md](ce-dichiarato-ldv-pdb.md), [ce-dichiarato-ldv-pdb-sync.md](ce-dichiarato-ldv-pdb-sync.md): invio a BEP.
- [contesto/microservizi-preadvising.md](../../../contesto/microservizi-preadvising.md), [contesto/linee-guida-sviluppo.md](../../../contesto/linee-guida-sviluppo.md).
- Repo: `documenti/Mapping_anag_ldv_tracciato_unico.md`, `documenti/Mapping_pre_web_tracciato_unico.md`.
