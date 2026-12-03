# `consumer-sew_sped_poste` — Documento funzionale per lo sviluppo (int. 08, fase 1)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Fase**: 1 · **Versione**: 0.3 · **Data**: 2026-12-03
**Intervento HLD**: 08 dell'HLD del 09-11; **16** nel nuovo HLD fase 1 (`documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx`, 146023 è un refuso). La numerazione dei documenti non cambia finché non c'è una decisione
**Autrice**: Mary (analyst), DDL con Winston · **Destinatario**: sviluppatore del consumer
**Repository**: `gitlab.alm.poste.it/esiti/poste-ldv-preadv-consumer` (locale `gitposte/SDA/ESITI/poste-ldv-preadv-consumer`), modulo `consumer-sew_sped_poste`
**Branch**: `develop` [DECISO, Diego 2026-11-24]. Commit della 146073: **`056f328`** su `develop` (03-12).
Mai sviluppo su `master` né su branch di altre iniziative.
**Stato**: su `develop`, **non in collaudo** (`documenti/146073_interventi_ACN_fase1.xlsx`).
**Stack**: Java 8, client Kafka, Jackson, JDBC Informix (`ifxjdbc` 3.70.JC7X1), SQL dinamico (`MERGE …
FROM SYSMASTER:'informix'.SYSDUAL`). Progetto Eclipse senza `pom.xml`. Test JUnit 4 in `src/test/java`
(`ColonneZonosTest`).
**Generato da**: [prompt-consumer-sew-sped-poste.md](prompt-consumer-sew-sped-poste.md)
**Fonti**: [analisi.md](../analisi.md), "Contratto della fase 1" (**vincolante**); SF 0.5 e DP 0.4
(`documenti/`); colonne create dal DBA (nomi decisi dal cliente); codice di `develop` al commit `056f328`.
**DDL**: [ddl-sew-146073.md](ddl-sew-146073.md)
**Modifiche della 0.3**: tolta la nota "rimandato al punto 2": l'intervento è sviluppato (`056f328`). Le
colonne sono `ZONOS_ACCOUNTKEY` e `ZONOS_PRODUCTID` su **`SEW_SPEDIZIONI_POSTE_EXTENDER`** (create dal
DBA), non più main e inter; campi sul collo; nessun Declaration ID; nessuna scrittura sullo scarto;
Product ID = primo valorizzato del collo (assunzione, SWP-02); esempi, AC e TC riscritti.

Etichette: **[FATTO]** (HLD o codice, con la fonte), **[DECISO]** (data e riferimento), **[ASSUNTO]**
(ID e default, da confermare nella sezione 10).

---

## 1. Contesto e obiettivo

`consumer-sew_sped_poste` legge i preavvisi completati con destinazione Poste (topic atteso
`preadvising.completed.poste`, uscita Poste dello smistatore) e li scrive nelle tabelle SEW Poste su
Informix. I nomi delle tabelle arrivano dalle properties `kafka.tabella.*` (file esterno al repo) e
sostituiscono `${TABLE}` [FATTO, `App`]: `.main` (`SEW_SPEDIZIONI_POSTE`), `.extender`
(`SEW_SPEDIZIONI_POSTE_EXTENDER`, MERGE su `FK_ID_RECORD`), `.inter`, `.articolo`, `.collo`,
`.spedizione`, `.scarto`, `.interscarto` e altre.

Con la 146073 il consumer scrive Account Key e Product ID **sull'extender**:

| Campo | Livello nel tracciato | Colonna |
|---|---|---|
| `zonos_account_key` | `spedizione[].collo[]` (una per LDV), 52 caratteri | `SEW_SPEDIZIONI_POSTE_EXTENDER.ZONOS_ACCOUNTKEY` |
| `zonos_product_id` | `spedizione[].collo[].articolo[]`, 1-255 caratteri | `SEW_SPEDIZIONI_POSTE_EXTENDER.ZONOS_PRODUCTID` (uno per riga, SWP-02) |
| `zonos_declaration_id` | `spedizione[].collo[]`, fase 2, fuori dall'ICD v13 | nessuna: non si scrive |

**Non fa**: validazione, Zonos, palmari, stampe; main, inter e PRTN restano come oggi.

## 2. Interventi HLD coperti

| Int. (HLD 09-11 / nuovo HLD) | Titolo HLD | Cosa chiede | Dove |
|---|---|---|---|
| 08 / 16 | Adeguamento consumer `sew_spedizioni_poste` | storicizzare i nuovi campi (stima con voce Database) | sezioni 4, 5 |

L'HLD parla di `sew_spedizioni_poste`; il DBA ha creato le colonne sull'extender con i nomi decisi dal
cliente, quindi si scrive lì.

## 3. Come lavora il consumer [FATTO, codice]

- `App` sceglie il DAO dal canale: `PDW` → `QueriesManagerDao2`, `PDB` e gli altri → `QueriesManagerDao`
  (`normalizzaCanale` porta `PDB_xxx` ed `EUD_xxx` a `KFK`).
- Il MERGE si costruisce con cinque `StringBuilder` (`fields`, `fakeFields`, `fieldsEquality`,
  `values`, `valuesAndFields`). Una colonna opzionale entra nello statement **solo se il valore non è
  null o blank**. I valori sono letterali fra doppi apici concatenati, e tutto lo statement passa da
  `cleanString`, che toglie i caratteri fuori da `[\x20-\x7e]`.
- Il metodo dell'extender è condiviso con lo scarto, che lo chiama con `id_sew_spedioni_poste = 0`: la
  tabella di scarto non ha le colonne nuove.

## 4. Dove si interviene nel codice (fatto in `056f328`)

| Punto | Cosa c'è |
|---|---|
| `dto/ColloDTO.java` | `zonos_account_key` |
| `dto/ArticoloColloDTO.java` | `zonos_product_id` |
| `dao/ColonneZonos.java` | collo della riga = `spedizione[0].collo[0]` (lo stesso di `id_ldv`); Account Key = campo del collo; Product ID = **primo `zonos_product_id` valorizzato** fra gli articoli del collo; colonna solo se il valore c'è; letterale fra doppi apici con il doppio apice raddoppiato (`"` → `""`), nessun'altra trasformazione |
| `dao/QueriesManagerDao` (metodo dell'extender) | `ColonneZonos.aggiungiAlMerge(...)` solo se `id_sew_spedioni_poste != 0`, cioè non sullo scarto |
| `dao/QueriesManagerDao2` (PDW) | idem |
| main, inter, `PRTN_*`, scarto | **nessuna modifica** |
| log | nessuna riga nuova con i valori |

## 5. Mapping campo JSON → colonna

| Campo JSON | Colonna | Regola |
|---|---|---|
| `spedizione[0].collo[0].zonos_account_key` | `ZONOS_ACCOUNTKEY` | entra nel MERGE solo se valorizzata; nessun trim né troncamento |
| `spedizione[0].collo[0].articolo[].zonos_product_id` | `ZONOS_PRODUCTID` | **[ASSUNTO, SWP-02]** il primo valorizzato del collo; nessuno → colonna fuori |
| `zonos_declaration_id` | — | non si scrive |

- **MERGE e ripetizioni**: se un messaggio successivo della stessa LDV arriva senza il campo, la colonna
  non entra nello statement e il valore salvato resta (come per tutte le colonne opzionali).
- **Non ASCII**: `cleanString` toglie i caratteri non ASCII stampabili anche dai valori nuovi (SWP-08).
- Tipi e default delle colonne: decisi dal DBA, non ancora noti (presunto `DEFAULT ''`).

## 6. Esempi [dati inventati]

Messaggio (estratto), canale `PDB`:

```json
{
  "canale": "PDB",
  "spedizione": [{
    "rif_spedizione": "ORD-TEST-146073-02",
    "collo": [{
      "id_ldv": "6UTST1460730002",
      "zonos_account_key": "AK00000000000000000000000000000000000000000000000002",
      "articolo": [
        { "posizione": "1", "codice_taric": "6109100010", "zonos_product_id": "PRD \"TEST\" 0001" },
        { "posizione": "2", "codice_taric": "6203423100", "zonos_product_id": "PRD-TEST-0002" }
      ]
    }]
  }]
}
```

Frammento atteso nel MERGE sull'extender: `… "AK0…02" AS ZONOS_ACCOUNTKEY, "PRD ""TEST"" 0001" AS
ZONOS_PRODUCTID …`, con `SSP.ZONOS_ACCOUNTKEY = FAKE.ZONOS_ACCOUNTKEY` nell'aggiornamento. Riga attesa:
`ZONOS_ACCOUNTKEY = 'AK0…02'`, `ZONOS_PRODUCTID = 'PRD "TEST" 0001'` (doppio apice conservato). Main,
inter e PRTN invariati. Senza i campi lo statement è identico a quello di oggi.

## 7. Configurazione e prerequisiti

- Colonne già create dal DBA su `SEW_SPEDIZIONI_POSTE_EXTENDER`; resta da conoscere il tipo (SWP-09).
- I nomi reali delle tabelle stanno in `kafka.tabella.extender` dell'ambiente.
- Nessuna property nuova. Build in Eclipse e pacchetto su SVN come oggi.

## 8. Criteri di accettazione

| # | Given / When / Then |
|---|---|
| AC-01 | Dato l'esempio, l'extender ha `ZONOS_ACCOUNTKEY` uguale al valore del collo e `ZONOS_PRODUCTID` uguale al primo Product ID valorizzato, doppio apice conservato |
| AC-02 | Lo stesso messaggio con canale `PDW` (`QueriesManagerDao2`) scrive le stesse colonne |
| AC-03 | Senza campi (non USA o storico) il MERGE è identico a oggi |
| AC-04 | Solo Account Key → solo `ZONOS_ACCOUNTKEY`; solo Product ID → solo `ZONOS_PRODUCTID` |
| AC-05 | Primo articolo senza Product ID → si scrive quello del secondo |
| AC-06 | Un messaggio che finisce nello scarto non aggiunge colonne zonos allo statement di scarto |
| AC-07 | Main, inter e `PRTN_*` scritti come prima; `zonos_declaration_id` ignorato |
| AC-08 | Due volte lo stesso messaggio: una riga extender, valori invariati; un messaggio successivo senza campi non cancella i valori |
| AC-09 | Nei log non compaiono i valori |

## 9. Casi di test

Unit (JUnit 4, `ColonneZonosTest`, già nel modulo): frammenti del MERGE con e senza campi, regola del
Product ID, escape. Poi prova in svil su Informix con messaggi costruiti a mano e LDV di test.

| TC | Input | Atteso | AC |
|---|---|---|---|
| TC-01 | sezione 6, canale PDB | extender valorizzato | AC-01 |
| TC-02 | sezione 6, canale PDW | extender valorizzato | AC-02 |
| TC-03 | messaggio senza campi; spedizione nazionale | statement uguale a prima | AC-03 |
| TC-04 | solo Account Key; solo Product ID | una colonna | AC-04 |
| TC-05 | primo articolo senza Product ID | secondo Product ID | AC-05 |
| TC-06 | messaggio che va in errore (scarto) | scarto senza colonne zonos, nessun errore SQL | AC-06 |
| TC-07 | regressione su un messaggio internazionale con articoli | main, inter, PRTN invariati | AC-07 |
| TC-08 | TC-01 due volte; poi senza campi | valori invariati | AC-08 |
| TC-09 | log di TC-01 | nessun valore | AC-09 |
| TC-10 | catena svil verso Poste fino alla SEW | valori uguali a quelli inviati | AC-01 |

## 10. Assunzioni e domande aperte

| ID | Assunzione o domanda | Default adottato | Da confermare con |
|---|---|---|---|
| SWP-01 | **Tabella**: le colonne stanno sull'extender (create dal DBA), non su main né inter | extender, in entrambi i DAO | chiusa (colonne del DBA) |
| SWP-02 | **Regola del Product ID**: la riga extender è per LDV, il Product ID per articolo | **[ASSUNTO]** primo valorizzato del collo. Alternativa proposta a Diego, non decisa: tutti i valori separati da `\|` | Diego / Poste (SF, Open Point 3) |
| SWP-03 | Messaggio multicollo: si scrive solo il collo della riga (`collo[0]`) | come oggi per gli altri campi di collo | — |
| SWP-04 | **Scarto**: nessuna colonna nuova, il metodo condiviso salta le colonne con id 0 | chiusa | — |
| SWP-06 | Il MERGE non cancella un valore già salvato | comportamento standard | — |
| SWP-07 | Escape `"` → `""` invece di `cleanDoubleQuotesForInsert` | `""` | — |
| SWP-08 | `cleanString` toglie i non ASCII anche da Account Key e Product ID | accettato per la fase 1 | Poste |
| SWP-09 | **Tipi delle colonne** create dal DBA: non noti | presunto `DEFAULT ''`, lunghezze ≥ 52 e 255 | DBA |
| SWP-10 | Topic `preadvising.completed.poste` e nomi tabelle nelle properties | da verificare | Diego |

## 11. Riferimenti

- [analisi.md](../analisi.md), "Contratto della fase 1"; SF e DP in `documenti/`.
- [ddl-sew-146073.md](ddl-sew-146073.md).
- [consumer-sew-sped.md](consumer-sew-sped.md), [producer-sew-sped.md](producer-sew-sped.md).
