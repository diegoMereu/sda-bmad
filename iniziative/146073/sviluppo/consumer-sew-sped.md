# `consumer-sew_sped` — Documento funzionale per lo sviluppo (int. 07, fase 1)

**Iniziativa**: 146073 — Compliance USA Entry Type 13 (AP-00988 Corriere Espresso / PK-03089 ce-dichiarato) · **Fase**: 1 · **Versione**: 0.4 · **Data**: 2026-12-03
**Intervento HLD**: 07 dell'HLD del 09-11; **15** nel nuovo HLD fase 1 (`documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx`, 146023 è un refuso). La numerazione dei documenti non cambia finché non c'è una decisione
**Autrice**: Mary (analyst), DDL con Winston · **Destinatario**: sviluppatore del consumer
**Repository**: `gitlab.alm.poste.it/esiti/sda-ldv-preadv-consumer`, modulo `consumer-sew_sped` (locale `gitposte/SDA/ESITI/sda-ldv-preadv-consumer`)
**Branch**: `develop`, creato a `e60494e` da `dev202508_preadvising` più il lavoro della 146073 (branch
`146073_compliance_usa_fase1` confluito). Commit della 146073: `63ccb3d` (campi sul collo, 26-11), `6d5da95`
(colonne del DBA, 03-12), `79c694f` (modulo `consumer-sew-sped-pre-adv-on-out-tot` allineato a
`dev202508_preadvising2`), `e60494e` (insert su `cli_dati_stampa_tf` invece di `_2`). Mai sviluppo su
`master` né su branch di altre iniziative.
**Stato**: su `develop`, **non in collaudo** (`documenti/146073_interventi_ACN_fase1.xlsx`).
**Stack**: Java 8, client Kafka 2.2, Jackson 2.9, JDBC Informix (`ifxjdbc` 3.70.JC7X1), libreria
`sdaKafkaLibrary` (`SdaConsumer`). Progetto Eclipse senza `pom.xml`, jar su `L:`. Test JUnit nel modulo
(`ColonneZonosTest`).
**Generato da**: [prompt-consumer-sew-sped.md](prompt-consumer-sew-sped.md)
**Fonti**: [analisi.md](../analisi.md), "Contratto della fase 1" (**vincolante**); SF 0.5 e DP 0.4
(`documenti/`); colonne create dal DBA (nomi decisi dal cliente); codice di `develop` al 03-12.
**DDL**: [ddl-sew-146073.md](ddl-sew-146073.md)
**Modifiche della 0.4**: campi sul **collo** (`collo[].zonos_account_key`, Diego 26-11); colonne del DBA
`zonos_accountkey` e `zonos_productid` su `sew_spedizioni_work` **e `cli_dati_stampa_tf`**, nessuna
colonna per il Declaration ID; insert dei non autoproduttori su `cli_dati_stampa_tf` (non più `_2`);
Product ID = primo `zonos_product_id` valorizzato del collo della riga (assunzione, SEW-02); branch
`develop`; stato, esempi, AC e TC riscritti.

Etichette:
- **[FATTO]**: scritto nell'HLD, nel codice o nei documenti del cliente, con la fonte.
- **[DECISO]**: decisione presa, con data e riferimento.
- **[ASSUNTO]**: scelta adottata per non bloccare lo sviluppo, con ID e default, da confermare (sezione 10).

---

## 1. Contesto e obiettivo

`consumer-sew_sped` legge dal topic Kafka della catena preadvising i preavvisi completati di SDA e li
scrive nelle tabelle SEW su Informix. Topic e tabella arrivano dal file di properties esterno
(`kafka.topic`, `kafka.tabella`) [FATTO, `App.runConsumer`]. Il topic atteso è
`preadvising.completed.sda`, uscita SDA dello smistatore.

Campi del tracciato unico (ICD v13, Diego 26-11 per il livello collo):

| Campo | Livello nel tracciato | Fase 1 | Colonna SEW |
|---|---|---|---|
| `zonos_account_key` | `spedizione[].collo[]` (una per LDV) | 52 caratteri | `zonos_accountkey` |
| `zonos_product_id` | `spedizione[].collo[].articolo[]` | da 1 a 255 caratteri | `zonos_productid` (una per riga, SEW-02) |
| `zonos_declaration_id` | `spedizione[].collo[]` | fase 2, fuori dall'ICD v13 | **nessuna**: non si scrive |

**Non fa**: validazione dei campi (`ce-dichiarato-ldv`), Zonos, palmari
(`consumer-sew-sped-pre-adv-on-out-tot`), stampe.

## 2. Interventi HLD coperti

| Int. (HLD 09-11 / nuovo HLD) | Titolo HLD | Cosa chiede | Dove nel documento |
|---|---|---|---|
| 07 / 15 | Adeguamento consumer `sew_spedizioni` | "I 3 nuovi campi … devono essere storicizzati dentro la tabella `sew_spedizioni_work`" | sezioni 3, 4, 5 |

Le colonne le ha create il DBA con i nomi decisi dal cliente; oltre a `sew_spedizioni_work` c'è anche
`cli_dati_stampa_tf`, quindi il consumer le scrive in entrambe.

## 3. Come lavora il consumer [FATTO, codice]

`App.processRecord` decide la tabella così:

| Messaggio | Ramo | Scrittura |
|---|---|---|
| `id_file` valorizzato, `flag_autoproduttore` `S`/`Y` | insert | `QueriesManagerDao.insertSewSpedizioni`: tabella da `kafka.tabella` (`sew_spedizioni_work`, `sew_spedizioni_work_2` o `sew_spedizioni`); i clienti BS vanno sempre su `sew_spedizioni_work` |
| `id_file` valorizzato, non autoproduttore | insert | `CliDatiStampaTfDao.insert` su **`cli_dati_stampa_tf`** (`e60494e`: prima `cli_dati_stampa_tf_2`, mentre update e find usavano già `cli_dati_stampa_tf`). Anche l'allineamento multicollo `updateNumColliStessoOrdine` passa su `cli_dati_stampa_tf` |
| `id_file` assente (preavviso rientrato dal producer) | update | solo indirizzi, telefoni e normalizzazione: **nessuna modifica** |

- Una riga per messaggio: `spedizione.get(0)` e `collo.get(0)` (la riga porta `id_ldv` del primo collo).
- Insert `PreparedStatement` posizionale: nelle work 102 parametri.
- Un duplicato di chiave viene saltato (idempotenza); gli altri errori vanno in retry sul savepoint.
- Il mapper Jackson ignora i campi sconosciuti: un campo ritirato dal DTO (es. `zonos_declaration_id`)
  non dà errore.

## 4. Dove si interviene nel codice (fatto su `develop`)

| Punto | Cosa c'è |
|---|---|
| `dto/ColloDTO.java` | `zonos_account_key` (dal collo, `63ccb3d`). `zonos_declaration_id` tolto (`6d5da95`): nessuna colonna |
| `dto/ArticoloColloDTO.java` | `zonos_product_id` |
| `dao/ColonneZonos.java` | regole comuni: colonne `zonos_accountkey` e `zonos_productid`; collo della riga = `collo[0]`; Account Key = campo del collo; Product ID = **primo `zonos_product_id` valorizzato** fra gli articoli del collo, nell'ordine del messaggio; una colonna entra nello statement solo se il valore c'è (non `null`, non `""`); valori come parametri, senza trasformazioni |
| `dao/QueriesManagerDao.insertSewSpedizioni` | colonne aggiunte in coda all'insert e parametri da 103 in poi, **solo se la tabella risolta è `sew_spedizioni_work`**. Su `sew_spedizioni_work_2` e `sew_spedizioni` lo statement resta quello di oggi |
| `dao/CliDatiStampaTfDao.insert` | stesse colonne in coda all'insert su `cli_dati_stampa_tf`, solo se valorizzate |
| `constants/AppConstants.insertCliDatiStampaTf` | `INSERT INTO cli_dati_stampa_tf` (`e60494e`) |
| update (`QueriesManagerDao`, `CliDatiStampaTfDao`) | nessuna modifica |
| log | solo i nomi delle colonne aggiunte (`colonne_zonos=[…]`), mai i valori |

## 5. Mapping campo JSON → colonna

| Campo JSON | Tabella.colonna | Regola |
|---|---|---|
| `spedizione[0].collo[0].zonos_account_key` | `sew_spedizioni_work.zonos_accountkey`, `cli_dati_stampa_tf.zonos_accountkey` | così com'è (niente trim, maiuscole, troncamenti). Assente, `null` o `""` → colonna fuori dallo statement |
| `spedizione[0].collo[0].articolo[].zonos_product_id` | `sew_spedizioni_work.zonos_productid`, `cli_dati_stampa_tf.zonos_productid` | **[ASSUNTO, SEW-02]** il primo valorizzato fra gli articoli del collo; nessuno valorizzato → colonna fuori |
| `spedizione[].collo[].zonos_declaration_id` | — | non si scrive (nessuna colonna) |

- Tipi e default delle colonne li ha decisi il DBA e non sono ancora noti (presunto `DEFAULT ''`, vedi
  [ddl-sew-146073.md](ddl-sew-146073.md)).
- Messaggio multicollo: gli altri colli non hanno riga in questo consumer, i loro valori non si scrivono qui.
- Una stringa di soli spazi si scrive com'è; sulle spedizioni soggette `ce-dichiarato-ldv` la scarta prima.

## 6. Esempi [dati inventati]

Messaggio (estratto), autoproduttore, `kafka.tabella=sew_spedizioni_work`:

```json
{
  "canale": "IS", "id_file": "f1460730-0000-4000-8000-000000000001", "flag_autoproduttore": "S",
  "spedizione": [{
    "rif_spedizione": "ORD-TEST-146073-01",
    "destinatario": { "codice_nazione": "USA", "codice_nazione_iso_2": "US" },
    "collo": [{
      "id_ldv": "TST146073001",
      "zonos_account_key": "AK00000000000000000000000000000000000000000000000001",
      "articolo": [
        { "posizione": "1", "codice_taric": "6109100010", "zonos_product_id": "PRD-TEST-0001" },
        { "posizione": "2", "codice_taric": "6203423100", "zonos_product_id": "PRD-TEST-0002" }
      ]
    }]
  }]
}
```

Riga attesa in `sew_spedizioni_work` (solo le colonne nuove): `zonos_accountkey = 'AK0…01'` (52
caratteri), `zonos_productid = 'PRD-TEST-0001'`. Le altre colonne restano identiche a oggi.

Lo stesso messaggio non autoproduttore (`flag_autoproduttore` `N`): stessa coppia di colonne su
`cli_dati_stampa_tf`. Con il primo articolo senza Product ID: `zonos_productid = 'PRD-TEST-0002'`.
Senza i campi (spedizione non USA): statement identico a oggi.

## 7. Configurazione e prerequisiti

- **DDL**: le colonne esistono già (create dal DBA su `sew_spedizioni_work` e `cli_dati_stampa_tf`).
  Resta da conoscere tipo e lunghezza per verificare che 52 e 255 caratteri ci stiano (SEW-06).
- Nessuna property nuova. `kafka.tabella` resta com'è.
- Prima del rilascio: build in Eclipse con i jar di `L:`; pacchetto su SVN come oggi.

## 8. Criteri di accettazione

| # | Given / When / Then |
|---|---|
| AC-01 | Dato il messaggio della sezione 6 con `kafka.tabella=sew_spedizioni_work`, la riga ha `zonos_accountkey` uguale al valore del collo, carattere per carattere, e `zonos_productid` uguale al primo Product ID valorizzato del collo |
| AC-02 | Lo stesso messaggio non autoproduttore va su `cli_dati_stampa_tf` (non su `_2`) con le stesse due colonne |
| AC-03 | Con `kafka.tabella=sew_spedizioni_work_2` o `sew_spedizioni` (cliente non BS) l'insert è quello di oggi, senza colonne nuove e senza errori, anche se i campi arrivano valorizzati |
| AC-04 | Un cliente BS va su `sew_spedizioni_work` con le colonne nuove, qualunque sia `kafka.tabella` |
| AC-05 | Senza campi, con `null` o `""`, lo statement è identico a quello di oggi (su work e su `cli_dati_stampa_tf`) |
| AC-06 | Solo Account Key valorizzata → solo `zonos_accountkey` nello statement; solo Product ID → solo `zonos_productid` |
| AC-07 | Primo articolo senza Product ID, secondo valorizzato → `zonos_productid` = Product ID del secondo |
| AC-08 | `zonos_declaration_id` nel messaggio viene ignorato: nessuna colonna, nessun errore |
| AC-09 | Messaggi senza `id_file` (update): comportamento identico a prima |
| AC-10 | Nessun log riporta i valori di Account Key o Product ID |
| AC-11 | Duplicato di chiave ancora saltato (idempotenza invariata) |

## 9. Casi di test

Unit (JUnit, `ColonneZonosTest`, già nel modulo): nomi colonne, regola del Product ID, multicollo,
insert su work e su `cli_dati_stampa_tf`, nessuno statement su `_2`. Poi prova in svil su Informix con
messaggi costruiti a mano sul topic del consumer e LDV di test.

| TC | Input | Atteso | AC |
|---|---|---|---|
| TC-01 | sezione 6, tabella work | due colonne valorizzate | AC-01 |
| TC-02 | sezione 6, non autoproduttore | riga su `cli_dati_stampa_tf` con le due colonne; nessuno statement su `_2` | AC-02 |
| TC-03 | `kafka.tabella=sew_spedizioni_work_2`; `=sew_spedizioni` | statement di oggi | AC-03 |
| TC-04 | cliente BS con `kafka.tabella=sew_spedizioni_work_2` | riga su work con le colonne | AC-04 |
| TC-05 | senza campi; `null`; `""` | statement di oggi | AC-05 |
| TC-06 | solo Account Key; solo Product ID | una sola colonna | AC-06 |
| TC-07 | 3 articoli, il primo senza Product ID | Product ID del secondo | AC-07 |
| TC-08 | con `zonos_declaration_id` | ignorato | AC-08 |
| TC-09 | messaggio senza `id_file` | regressione | AC-09 |
| TC-10 | log DEBUG di TC-01 | solo nomi delle colonne | AC-10 |
| TC-11 | stesso messaggio due volte | secondo saltato | AC-11 |
| TC-12 | catena svil fino alla SEW (messaggio a mano su `preadvising.pre-enrichment`) | valori uguali a quelli inviati | AC-01 |

## 10. Assunzioni e domande aperte

| ID | Assunzione o domanda | Default adottato | Da confermare con |
|---|---|---|---|
| SEW-01 | **Tabelle.** Colonne su `sew_spedizioni_work` e `cli_dati_stampa_tf` (create dal DBA); non su `sew_spedizioni_work_2` né `sew_spedizioni` | come detto | chiusa (colonne del DBA) |
| SEW-02 | **Regola del Product ID.** Il Product ID è per articolo, la riga è per LDV | **[ASSUNTO]** primo `zonos_product_id` valorizzato del collo della riga. Alternativa proposta a Diego, non decisa: tutti i valori del collo separati da `\|` (attenzione alla lunghezza della colonna) | Diego / Poste (SF, Open Point 3) |
| SEW-03 | **Declaration ID**: nessuna colonna | non si scrive | chiusa |
| SEW-04 | Update dei messaggi senza `id_file` | invariati | — |
| SEW-05 | Campi assenti, `null` o `""` | colonna fuori dallo statement | chiusa |
| SEW-06 | **Tipi delle colonne** create dal DBA: non noti. Se più corte di 52 / 255 l'esito dipende da Informix (troncamento o errore e skip) | presunto `char`/`varchar` con `DEFAULT ''` | DBA |
| SEW-07 | **Branch**: `develop` creato il 03-12 a `e60494e` | chiusa | — |
| SEW-08 | Topic e tabella nelle properties dell'ambiente | `preadvising.completed.sda`, `kafka.tabella=sew_spedizioni_work`, da verificare | Diego |
| SEW-09 | Build con le librerie reali (`sdaKafkaLibrary`, driver Informix) mai fatta | build in Eclipse prima del rilascio | Diego |

## 11. Riferimenti

- [analisi.md](../analisi.md), "Contratto della fase 1"; SF e DP in `documenti/`.
- [ddl-sew-146073.md](ddl-sew-146073.md): colonne create dal DBA.
- [producer-sew-sped.md](producer-sew-sped.md): il producer dello stesso repo, che rilegge le colonne.
- [consumer-sew-sped-poste.md](consumer-sew-sped-poste.md): l'equivalente lato Poste.
- [contesto/microservizi-preadvising.md](../../../contesto/microservizi-preadvising.md).
