# `consumer-sew_sped_poste` — Documento funzionale per lo sviluppo (int. 08, fase 1)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Fase**: 1 · **Versione**: 0.4 · **Data**: 2026-12-09
**Intervento HLD**: 08 dell'HLD del 09-11; **16** nel nuovo HLD fase 1 (`documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx`, 146023 è un refuso). La numerazione dei documenti non cambia finché non c'è una decisione
**Autrice**: Mary (analyst), DDL con Winston · **Destinatario**: sviluppatore del consumer
**Repository**: `gitlab.alm.poste.it/esiti/poste-ldv-preadv-consumer` (locale `gitposte/SDA/ESITI/poste-ldv-preadv-consumer`), modulo `consumer-sew_sped_poste`
**Branch**: `develop` [DECISO, Diego 2026-11-24]. Commit della 146073: **`056f328`** su `develop` (03-12) e **`5127751`** (09-12, Product ID su
inter e `PRTN_ARTICOLO`).
Mai sviluppo su `master` né su branch di altre iniziative.
**Stato**: su `develop`, **non in collaudo** (`documenti/146073_interventi_ACN_fase1.xlsx`).
**Stack**: Java 8, client Kafka, Jackson, JDBC Informix (`ifxjdbc` 3.70.JC7X1), SQL dinamico (`MERGE …
FROM SYSMASTER:'informix'.SYSDUAL`). Progetto Eclipse senza `pom.xml`. Test JUnit 4 in `src/test/java`
(`ColonneZonosTest`).
**Generato da**: [prompt-consumer-sew-sped-poste.md](prompt-consumer-sew-sped-poste.md)
**Fonti**: [analisi.md](../analisi.md), "Contratto della fase 1" (**vincolante**); SF 0.6 e DP 0.5
(`documenti/`); colonne create dal DBA (nomi decisi dal cliente); codice di `develop` al commit `5127751`.
**DDL**: [ddl-sew-146073.md](ddl-sew-146073.md)
**Modifiche della 0.4** [DECISO, Diego 2026-12-09; codice `5127751`]: il Product ID **non va più
sull'extender**. L'extender scrive solo `ZONOS_ACCOUNTKEY` (come prima, entrambi i DAO, non sullo
scarto). `ZONOS_PRODUCTID` va su **ogni riga articolo** di `SEW_SPEDIZIONI_POSTE_INTER` (non sulla
tabella di scarto inter) e di `PRTN_ARTICOLO`, con il `zonos_product_id` dell'articolo della riga, solo
se valorizzato: per il consumer Poste la regola "primo valorizzato del collo" (SWP-02) non vale più.
Inter e `PRTN_ARTICOLO` li scrive solo `QueriesManagerDao`: per il canale PDW il Product ID non si
storicizza nelle tabelle Poste (SWP-11). Colonne su inter e `PRTN_ARTICOLO` da creare o confermare dal
DBA (SWP-12). Consumer SDA e producer non cambiano.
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

Con la 146073 il consumer scrive l'Account Key **sull'extender** e il Product ID **sulle righe
articolo** di inter e `PRTN_ARTICOLO` [DECISO, Diego 2026-12-09]:

| Campo | Livello nel tracciato | Colonna |
|---|---|---|
| `zonos_account_key` | `spedizione[].collo[]` (una per LDV), 52 caratteri | `SEW_SPEDIZIONI_POSTE_EXTENDER.ZONOS_ACCOUNTKEY` |
| `zonos_product_id` | `spedizione[].collo[].articolo[]`, 1-255 caratteri | `SEW_SPEDIZIONI_POSTE_INTER.ZONOS_PRODUCTID` e `PRTN_ARTICOLO.ZONOS_PRODUCTID`, una riga per articolo (SWP-02) |
| `zonos_declaration_id` | `spedizione[].collo[]`, fase 2, fuori dall'ICD v13 | nessuna: non si scrive |

**Non fa**: validazione, Zonos, palmari, stampe; main e le altre tabelle `PRTN_*` restano come oggi.

## 2. Interventi HLD coperti

| Int. (HLD 09-11 / nuovo HLD) | Titolo HLD | Cosa chiede | Dove |
|---|---|---|---|
| 08 / 16 | Adeguamento consumer `sew_spedizioni_poste` | storicizzare i nuovi campi (stima con voce Database) | sezioni 4, 5 |

L'HLD parla di `sew_spedizioni_poste`; il DBA ha creato le colonne sull'extender con i nomi decisi dal
cliente, quindi l'Account Key si scrive lì. Il Product ID, che è per articolo, va sulle tabelle con una
riga per articolo (inter e `PRTN_ARTICOLO`) [DECISO, Diego 2026-12-09].

## 3. Come lavora il consumer [FATTO, codice]

- `App` sceglie il DAO dal canale: `PDW` → `QueriesManagerDao2`, `PDB` e gli altri → `QueriesManagerDao`
  (`normalizzaCanale` porta `PDB_xxx` ed `EUD_xxx` a `KFK`).
- Il MERGE si costruisce con cinque `StringBuilder` (`fields`, `fakeFields`, `fieldsEquality`,
  `values`, `valuesAndFields`). Una colonna opzionale entra nello statement **solo se il valore non è
  null o blank**. I valori sono letterali fra doppi apici concatenati, e tutto lo statement passa da
  `cleanString`, che toglie i caratteri fuori da `[\x20-\x7e]`.
- Il metodo dell'extender è condiviso con lo scarto, che lo chiama con `id_sew_spedioni_poste = 0`: la
  tabella di scarto non ha le colonne nuove.
- Solo `QueriesManagerDao` (canali non PDW), per le spedizioni internazionali con articoli, scrive una
  riga di inter (`prepareInsertIntoSewInter`, INSERT) e una di `PRTN_ARTICOLO`
  (`prepareInsertIntoPrtnArticolo`, INSERT) per ogni articolo di `spedizione[0].collo[0]`. Lo stesso
  metodo inter scrive anche la tabella di scarto inter (parametro `scarto = true`). `QueriesManagerDao2`
  (PDW) non scrive né inter né `PRTN_ARTICOLO`.

## 4. Dove si interviene nel codice (`056f328` e `5127751`)

| Punto | Cosa c'è |
|---|---|
| `dto/ColloDTO.java` | `zonos_account_key` |
| `dto/ArticoloColloDTO.java` | `zonos_product_id` |
| `dao/ColonneZonos.java` | `daScrivere`: solo l'Account Key del collo della riga (`spedizione[0].collo[0]`, lo stesso di `id_ldv`), per il MERGE dell'extender. `aggiungiProductId(articolo, fields, values)`: `ZONOS_PRODUCTID` con il `zonos_product_id` dell'articolo, solo se valorizzato. Letterale fra doppi apici con il doppio apice raddoppiato (`"` → `""`), nessun'altra trasformazione |
| `dao/QueriesManagerDao` (metodo dell'extender) | `ColonneZonos.aggiungiAlMerge(...)` solo se `id_sew_spedioni_poste != 0`, cioè non sullo scarto |
| `dao/QueriesManagerDao` (`prepareInsertIntoSewInter`) | `ColonneZonos.aggiungiProductId(...)` solo se `scarto == false`: non sulla tabella di scarto inter |
| `dao/QueriesManagerDao` (`prepareInsertIntoPrtnArticolo`) | `ColonneZonos.aggiungiProductId(...)` |
| `dao/QueriesManagerDao2` (PDW) | MERGE dell'extender con la sola Account Key; nessuna scrittura di inter né `PRTN_ARTICOLO` (SWP-11) |
| main, altre `PRTN_*`, scarto | **nessuna modifica** |
| log | nessuna riga nuova con i valori |

## 5. Mapping campo JSON → colonna

| Campo JSON | Colonna | Regola |
|---|---|---|
| `spedizione[0].collo[0].zonos_account_key` | `SEW_SPEDIZIONI_POSTE_EXTENDER.ZONOS_ACCOUNTKEY` | entra nel MERGE solo se valorizzata; nessun trim né troncamento |
| `spedizione[0].collo[0].articolo[i].zonos_product_id` | `SEW_SPEDIZIONI_POSTE_INTER.ZONOS_PRODUCTID` e `PRTN_ARTICOLO.ZONOS_PRODUCTID` della riga dell'articolo `i` | **[DECISO, Diego 2026-12-09]** il valore dell'articolo della riga; non valorizzato → colonna fuori dall'INSERT di quella riga; mai sulla tabella di scarto inter |
| `zonos_declaration_id` | — | non si scrive |

- **MERGE e ripetizioni** (extender): se un messaggio successivo della stessa LDV arriva senza il campo,
  la colonna non entra nello statement e il valore salvato resta (come per tutte le colonne opzionali).
  Le righe di inter e `PRTN_ARTICOLO` sono INSERT, con lo stesso comportamento di oggi.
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

Frammento atteso nel MERGE sull'extender: `… "AK0…02" AS ZONOS_ACCOUNTKEY …`, con
`SSP.ZONOS_ACCOUNTKEY = FAKE.ZONOS_ACCOUNTKEY` nell'aggiornamento; nessun `ZONOS_PRODUCTID`. Riga
extender attesa: `ZONOS_ACCOUNTKEY = 'AK0…02'`.

INSERT attese, una per articolo, su inter e su `PRTN_ARTICOLO`: articolo 1 con `…, ZONOS_PRODUCTID` /
`…, "PRD ""TEST"" 0001"`, riga con `ZONOS_PRODUCTID = 'PRD "TEST" 0001'` (doppio apice conservato);
articolo 2 con `ZONOS_PRODUCTID = 'PRD-TEST-0002'`. Main invariata. Senza i campi gli statement sono
identici a quelli di oggi.

## 7. Configurazione e prerequisiti

- `ZONOS_ACCOUNTKEY` già creata dal DBA su `SEW_SPEDIZIONI_POSTE_EXTENDER`; resta da conoscere il tipo
  (SWP-09).
- **Prerequisito** [ASSUNTO, SWP-12]: colonna `ZONOS_PRODUCTID` su `SEW_SPEDIZIONI_POSTE_INTER` e su
  `PRTN_ARTICOLO`, da creare o confermare dal DBA (nome come gli altri del DBA; tipo e lunghezza li
  decide il DBA, almeno 255 caratteri). Senza la colonna l'INSERT di un articolo con Product ID va in
  errore SQL: il rilascio va dopo la DDL.
- I nomi reali delle tabelle stanno in `kafka.tabella.extender`, `kafka.tabella.inter` e
  `kafka.tabella.articolo` dell'ambiente.
- Nessuna property nuova. Build in Eclipse e pacchetto su SVN come oggi.

## 8. Criteri di accettazione

| # | Given / When / Then |
|---|---|
| AC-01 | Dato l'esempio, l'extender ha `ZONOS_ACCOUNTKEY` uguale al valore del collo e nessun `ZONOS_PRODUCTID`; ogni riga di inter e di `PRTN_ARTICOLO` ha `ZONOS_PRODUCTID` uguale al Product ID del proprio articolo, doppio apice conservato |
| AC-02 | Lo stesso messaggio con canale `PDW` (`QueriesManagerDao2`) scrive `ZONOS_ACCOUNTKEY` sull'extender; il Product ID non si storicizza (SWP-11) |
| AC-03 | Senza campi (non USA o storico) MERGE e INSERT sono identici a oggi |
| AC-04 | Solo Account Key → solo `ZONOS_ACCOUNTKEY` sull'extender; solo Product ID → extender come oggi e `ZONOS_PRODUCTID` sulle righe articolo |
| AC-05 | Primo articolo senza Product ID, secondo con → riga del primo senza `ZONOS_PRODUCTID`, riga del secondo con il suo valore |
| AC-06 | Un messaggio che finisce nello scarto non aggiunge colonne zonos allo statement di scarto né alle righe della tabella di scarto inter |
| AC-07 | Main e le altre `PRTN_*` scritte come prima; `zonos_declaration_id` ignorato |
| AC-08 | Due volte lo stesso messaggio: una riga extender, valori invariati; un messaggio successivo senza campi non cancella i valori |
| AC-09 | Nei log non compaiono i valori |

## 9. Casi di test

Unit (JUnit 4, `ColonneZonosTest`, già nel modulo: 15 test OK al `5127751`, compilati con
`javac --release 8` senza `App` e senza il consumer, con uno stub di `Utility`, perché in locale manca il
disco `L:`): frammenti del MERGE con e senza Account Key, `aggiungiProductId` con e senza valore, escape.
Poi prova in svil su Informix con messaggi costruiti a mano e LDV di test, dopo la DDL di SWP-12.

| TC | Input | Atteso | AC |
|---|---|---|---|
| TC-01 | sezione 6, canale PDB | extender con Account Key; inter e `PRTN_ARTICOLO` con un Product ID per riga | AC-01 |
| TC-02 | sezione 6, canale PDW | extender con Account Key; nessuna riga inter né `PRTN_ARTICOLO` | AC-02 |
| TC-03 | messaggio senza campi; spedizione nazionale | statement uguali a prima | AC-03 |
| TC-04 | solo Account Key; solo Product ID | solo le colonne del campo presente | AC-04 |
| TC-05 | primo articolo senza Product ID | solo la riga del secondo con `ZONOS_PRODUCTID` | AC-05 |
| TC-06 | messaggio che va in errore (scarto) | scarto e scarto inter senza colonne zonos, nessun errore SQL | AC-06 |
| TC-07 | regressione su un messaggio internazionale con articoli | main e altre `PRTN_*` invariate | AC-07 |
| TC-08 | TC-01 due volte; poi senza campi | valori invariati | AC-08 |
| TC-09 | log di TC-01 | nessun valore | AC-09 |
| TC-10 | catena svil verso Poste fino alla SEW | valori uguali a quelli inviati | AC-01 |

## 10. Assunzioni e domande aperte

| ID | Assunzione o domanda | Default adottato | Da confermare con |
|---|---|---|---|
| SWP-01 | **Tabelle**: Account Key sull'extender (colonna del DBA), Product ID sulle righe articolo di inter e `PRTN_ARTICOLO` | extender in entrambi i DAO; inter e `PRTN_ARTICOLO` solo in `QueriesManagerDao` | chiusa [DECISO, Diego 2026-12-09] |
| SWP-02 | **Regola del Product ID**: una riga per articolo, ciascuna con il proprio valore; la regola "primo valorizzato del collo" non vale più per il consumer Poste (resta per consumer SDA e producer) | valore dell'articolo della riga, solo se valorizzato | chiusa [DECISO, Diego 2026-12-09] |
| SWP-03 | Messaggio multicollo: si scrive solo il collo della riga (`collo[0]`) | come oggi per gli altri campi di collo | — |
| SWP-04 | **Scarto**: nessuna colonna nuova, il metodo condiviso dell'extender salta le colonne con id 0; il metodo inter le salta con `scarto = true` | chiusa | — |
| SWP-06 | Il MERGE non cancella un valore già salvato | comportamento standard | — |
| SWP-07 | Escape `"` → `""` invece di `cleanDoubleQuotesForInsert` | `""` | — |
| SWP-08 | `cleanString` toglie i non ASCII anche da Account Key e Product ID | accettato per la fase 1 | Poste |
| SWP-09 | **Tipi delle colonne** create dal DBA: non noti | presunto `DEFAULT ''`, lunghezze ≥ 52 (Account Key) e 255 (Product ID) | DBA |
| SWP-10 | Topic `preadvising.completed.poste` e nomi tabelle nelle properties | da verificare | Diego |
| SWP-11 | **Canale PDW**: `QueriesManagerDao2` non scrive inter né `PRTN_ARTICOLO`, quindi per PDW il Product ID non si storicizza nelle tabelle Poste | **aperta**: nessuna scrittura per PDW | Diego / Poste |
| SWP-12 | **Colonne su inter e `PRTN_ARTICOLO`**: oggi le colonne note sono sull'extender; `ZONOS_PRODUCTID` su `SEW_SPEDIZIONI_POSTE_INTER` e `PRTN_ARTICOLO` è un nome assunto (come gli altri del DBA), tipo non noto | **[ASSUNTO]** `ZONOS_PRODUCTID`, almeno 255 caratteri; non sulle tabelle di scarto | DBA |
| SWP-13 | La colonna `ZONOS_PRODUCTID` già creata sull'extender non è più scritta dal consumer | resta, non scritta | DBA / Diego |

## 11. Riferimenti

- [analisi.md](../analisi.md), "Contratto della fase 1"; SF e DP in `documenti/`.
- [ddl-sew-146073.md](ddl-sew-146073.md).
- [consumer-sew-sped.md](consumer-sew-sped.md), [producer-sew-sped.md](producer-sew-sped.md).
