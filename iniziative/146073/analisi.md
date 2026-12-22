# 146073 — Compliance USA Entry Type 13: nuovi campi e controlli sul preadvising — analisi

Versione 0.10 del 2026-12-22. **Modifiche della 0.10** [FATTO, `ce-dichiarato-ldv` `2c1a9a3`]: testi
degli errori `1320`…`1323` nel formato standard `Campo: descrizione, valore` (nome del campo leggibile,
occorrenze dopo `, `, più occorrenze unite con ` | `); chiuso PA-17 (doppia parentesi di `1321`).

Versione 0.9 del 2026-12-09. **Modifiche della 0.9** [DECISO, Diego 2026-12-09;
`poste-ldv-preadv-consumer` `5127751`]: nel consumer Poste il Product ID **non va più sull'extender**;
`sew_spedizioni_poste_extender` riceve solo `zonos_accountkey`, mentre `zonos_productid` va su ogni riga
articolo di `sew_spedizioni_poste_inter` (non sullo scarto inter) e di `prtn_articolo`, col valore
dell'articolo. Colonne su inter e `prtn_articolo` da creare o confermare dal DBA (PA-20); per PDW il
Product ID non si storicizza nelle tabelle Poste (PA-21). Consumer SDA e producer invariati.

Versione 0.8 del 2026-12-03. **Modifiche della 0.8**: Account Key e Declaration ID sul **collo**
(Diego, 26-11); colonne SEW create dal DBA con i nomi del cliente (`zonos_accountkey`, `zonos_productid`
su `sew_spedizioni_work`, `cli_dati_stampa_tf` e `sew_spedizioni_poste_extender`, nessuna per il
Declaration ID); adapter PDB e PDW sviluppati, ILP aperto; consumer SDA e Poste e producer su `develop`;
`ldv-pdb` e `ldv-pdb-sync` su `develop`; stato dei rilasci in collaudo; nuovo HLD fase 1 (interventi
01-17) con rimando alla numerazione; punti aperti aggiornati.

Versione 0.7 del 2026-12-01 (dal 01-12 **invio di Account Key e Product ID a BEP nello sviluppo**,
intervento 06 della fase 2 anticipato, con gli ICD BEP canale file v2.6 e web service v2.2; **verifica
sui flussi PDB a carico di BEP**, errori 100/101. Versioni precedenti: decisioni di Diego del 23 e 24-11 su nomi, regola, colonne SEW, branch e
primo passo della fase 1; dal 24-11 anche colonne SDA solo su `sew_spedizioni_work`, spazi di
riempimento nel producer, nomi su MongoDB e stato dello sviluppo; dal 25-11 flussi PDB rimandati al
punto 2 e **verifica di R-01 spostata dal validatore a `ce-dichiarato-ldv`, processo normale**: il
validatore porta solo i campi).

## Fonti

| Documento | Ruolo |
|---|---|
| `cliente/HLD_146073_dati_preadvising_fase_1.xlsx` e `_fase_2.xlsx` (HLD v.1 del 09/11/2026, "Dazi dati preadvising") | **Perimetro e impatti di Accenture**: si stima e si sviluppa solo quello che c'è qui |
| `cliente/20261116_descrizione_compliance_usa_entry_type_13.md` | Contesto generale dell'iniziativa: dati, regole, flusso Zonos, casi di test. Ha come titolo "146023", probabilmente un refuso |
| `documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx` (nuovo, 146023 è un refuso) | HLD fase 1 con tutte le factory, interventi 01-20; quelli di Accenture sono 10-17. Per la numerazione non c'è ancora una decisione: questo documento usa quella dell'HLD del 09-11, con il rimando (tabella "Fase 1 — interventi") |
| `documenti/146073_interventi_ACN_fase1.xlsx` | Stato di sviluppo e di rilascio in collaudo degli interventi di Accenture |
| `documenti/ICD_PREADVISING_LDV_v13.xlsx` | ICD del tracciato unico v13, con `zonos_account_key` e `zonos_product_id` (senza `zonos_declaration_id`) |
| `documenti/tracciato-InvioPreWeb-146023-ENTRYTYPE_13_USA.xlsx` | Tracciato PDW del cliente con `DECLARATION_ID`, `ACCOUNT_KEY`, `PRODUCT_ID` |
| SF 0.5 e DP 0.4 in `documenti/` | Documenti per il cliente, già aggiornati: riferimento per questo documento |

Sistema impattato: **AP-00988 Corriere Espresso / PK-03089 ce-dichiarato**.

## Obiettivo

Le spedizioni verso gli USA che contengono merce, per i prodotti interessati, devono rispettare la
normativa USA **Entry Type 13**.

- **Fase 1, dati di accettazione**: il preavviso porta due nuovi campi, che vanno validati
  e propagati lungo tutta la catena preadvising fino alle tabelle SEW:
  - **Account Key**: uno per LDV (sul collo, Diego 26-11);
  - **Product ID**: uno per articolo.
- **Fase 2, lavorazione Zonos**: per queste spedizioni la catena chiama **Zonos**
  attraverso un nuovo microservizio comune, realizzato dal team applicativo. Zonos
  restituisce **Declaration ID**, dazi e fee, oppure un errore bloccante. Il risultato
  va salvato e propagato. Nell'HLD Zonos è scritto "SOROS".

Fuori dal nostro perimetro, secondo la descrizione:
- `ce-dichiarato-builder`, che resta al team applicativo: acquisisce i campi dai canali e
  li pubblica su pre-enrichment e cambio stato;
- portali, servizi di spedizione, Internazionale/SLP, Partner, mappe Sterling;
- il microservizio Zonos, salvo l'integrazione per chiamarlo e gestirne gli esiti.

## I dati

| Campo | Fase | Cardinalità | Regola | Posizione proposta nel tracciato unico |
|---|---|---|---|---|
| Account Key | 1 | una per **LDV** | obbligatoria per le spedizioni soggette (vedi R-01); lunghezza **52** | collo `spedizione[].collo[]`, `zonos_account_key` [DECISO, Diego 23-11 il nome, 26-11 il livello collo] |
| Product ID | 1 | uno per **articolo** | obbligatorio per **ogni** articolo delle spedizioni soggette; lunghezza **1–255** | `spedizione[].collo[].articolo[]` (array che esiste già, con `posizione`, `codice_taric`, `valore`, `quantita`…), `zonos_product_id` [DECISO, Diego 23-11] |
| Declaration ID | 2 (predisposto in 1) | uno per LDV | restituito da Zonos; lunghezza 13; fuori dall'ICD v13 | collo `spedizione[].collo[]`, `zonos_declaration_id` [DECISO, Diego 23-11 e 26-11] |
| Dazi, fee | 2 | da contratto Zonos | restituiti da Zonos | da contratto (oggi in `spedizione.importi` ci sono `importo_diritti_doganali`, `importo_oneri`…) |

**I 3 campi dell'HLD.** Gli interventi 07, 08 e 09 della fase 1 parlano di "3 nuovi campi"
da salvare nelle SEW e da inviare dal producer. In fase 2 l'HLD presume che il "campo
propagato dal nuovo sistema integrato" sia già predisposto in fase 1. La lettura più
coerente è questa: i 3 campi sono Account Key, Product ID e **Declaration ID**, e il
Declaration ID si predispone nella fase 1 e si valorizza nella fase 2 (PA-01).

### Regole

- **R-01** [DECISO, Diego 23-11]: l'obbligatorietà vale solo per le spedizioni **dirette negli
  USA**, **con merce** (non documenti) e appartenenti ai **prodotti interessati**. La condizione
  "cliente business" non c'è più. Campi del tracciato unico:
  - `tipo_merce` per merce o documenti (documenti = `D`; `tipo_merce` assente = merce);
  - `destinatario.codice_nazione_iso_2` (`US`) / `destinatario.codice_nazione` (`US`, `USA`);
  - `codice_prodotto` **oppure** `id_servizio` per i prodotti: 456, 457 (EXPORT BOX), 458, 459
    (EXPORT BOX PCIM), 515, 516 (CRONO INTERNAZIONALE, 516 = assicurato). I codici vengono da
    `ce_prodotto` di ce-rules; l'elenco di CRONO INTERNAZIONALE è da confermare (PA-12).
  - **Dove si verifica** [DECISO, Diego 25-11]: in **`ce-dichiarato-ldv`, solo nel processo
    normale** (`ProcessLdvService.doProcessEvento`, subito dopo `assegnaLdv`), per AutoProduttore
    (`IS`) e GenerazioneLdv (`IF`, `IE`). Lì `codice_prodotto` è sicuramente valorizzato, perché lo
    calcola ce-rules sulla LDV; in ingresso al validatore i flussi SDA reali non portano i codici
    prodotto in modo affidabile. Non si verifica nel processo semplificato del ldv (preadvising dei
    portali: `MYSDA`, `SDA_WS`, `INVIO_WEB`, `TFI`, `TWS`, `BNC`). Commit `1bd3517` del ldv.
  - Il **validatore** porta solo i campi, senza controlli, su tutti i canali (commit `6cd722a`, che
    supera `090d037`, `43f5cbe`, `c7f82eb`).
  - **Flussi PDB** (`PDB_*`, `EUD_*`): la verifica la fa **BEP**, con gli errori 100/101 degli ICD
    canale file v2.6 e web service v2.2 [DECISO, Diego 2026-12-01]. La catena non applica regole:
    propaga i campi e `ce-dichiarato-ldv-pdb` / `-ldv-pdb-sync` li inviano a BEP (PA-14 chiuso).
- **R-02**: la verifica controlla **solo presenza e lunghezza**. Niente lookup in
  anagrafica, niente chiamate a Zonos.
- **R-03**: l'errore deve indicare il campo e, per il Product ID, **l'articolo** non valido
  (collo e `posizione` dell'articolo).
- **R-04**: i servizi Preadvising non normalizzano, non convertono e non ricalcolano i due
  campi. Il Product ID resta legato al suo articolo anche con più articoli, retry, replay e
  reinvii.
- **R-05**: i nuovi campi non devono rompere gli scenari non USA né gli eventi storici che
  non li hanno: sono campi opzionali nei DTO e nel JSON.
- **R-06 (fase 2)**: Zonos si chiama solo attraverso il microservizio comune. Questi esiti
  sono **bloccanti** per il completamento dell'accettazione: timeout, errore tecnico,
  errore di autorizzazione, risposta non valida, esito funzionale negativo.
- **R-07 (fase 2)**: i retry sono idempotenti, con una chiave condivisa. Per la stessa
  versione della spedizione non si crea più di una dichiarazione.
- Niente modifiche alle stampe LDV. Niente nuovo framework di logging né nuovo correlation ID.

## Contratto della fase 1 (base comune dei funzionali)

Decisione di Diego del 2026-11-16: **per ora si lavora solo sulla fase 1**. Le assunzioni
che seguono sono vincolanti per tutti i documenti di `sviluppo/`. Il 23-11 Diego ha deciso nomi,
regola, errori e colonne SEW (AS-01…AS-04), il 24-11 i nomi delle colonne, i branch e il primo passo
della fase 1.

**AS-01, nomi e posizione nel tracciato unico** [DECISO, Diego 23-11]. Stile snake_case dell'ICD,
con il prefisso `zonos_`. I nomi provvisori `account_key`, `product_id`, `declaration_id` non si usano più.

```json
{
  "spedizione": [{
    "collo": [{
      "zonos_account_key": "<52 caratteri>",
      "zonos_declaration_id": null,
      "articolo": [
        { "posizione": "1", "codice_taric": "...", "zonos_product_id": "<1-255 caratteri>" }
      ]
    }]
  }]
}
```

- `zonos_account_key` e `zonos_declaration_id` stanno su ogni elemento di `spedizione[].collo[]` (una
  per LDV: la LDV sta sul collo) [DECISO, Diego 26-11; superata la testata della spedizione].
- `zonos_product_id` sta su ogni elemento di `spedizione[].collo[].articolo[]`.
- `zonos_account_key` e `zonos_product_id` sono nell'ICD del tracciato unico v13; `zonos_declaration_id`
  no (fase 2).
- `zonos_declaration_id` è solo **predisposto**: si propaga nella catena, lo valorizza solo l'adapter dal
  canale PDW (`DECLARATION_ID`), non ha colonna nelle SEW e non va a BEP.
- Tutti e tre sono **opzionali** nei DTO, `String`, senza default e senza trasformazioni
  (niente trim, niente conversioni; R-04, R-05).
- Su **MongoDB** (validatore e orchestratore: `dichiarato_events`, `enrichment_events`) si salvano
  con gli stessi nomi del tracciato `zonos_account_key`, `zonos_declaration_id`, `zonos_product_id`,
  non camelCase [DECISO, Diego 24-11]. Con nomi Java camelCase serve `@Field("zonos_…")` oltre a
  `@JsonProperty`, come già nel bff.
- Esempi di formato (inventati): `zonos_account_key` `credential_live_<uuid>` (52 caratteri),
  `zonos_declaration_id` `0rtvQg6j865xR` (13), `zonos_product_id` da 1 a 255 caratteri.

**AS-02, riconoscimento delle spedizioni soggette (R-01)** [DECISO, Diego 23-11]. Una spedizione
è soggetta se valgono **tutte** queste condizioni:

- `tipo_merce` diverso da "documenti" (`D`); `tipo_merce` assente = merce;
- la nazione del destinatario è USA: `destinatario.codice_nazione_iso_2` = `US`, oppure
  `destinatario.codice_nazione` in (`US`, `USA`), senza spazi e senza distinzione fra maiuscole e
  minuscole;
- `codice_prodotto` **oppure** `id_servizio` appartiene all'elenco dei prodotti interessati:
  `456,457,458,459,515,516` (valori normalizzati con trim e maiuscolo; elenco configurabile,
  `COMPLIANCE_USA_PRODOTTI`).

La verifica si fa **in `ce-dichiarato-ldv`, solo nel processo normale**, dopo l'assegnazione della
LDV [DECISO, Diego 25-11; commit `1bd3517`]. Il validatore propaga i campi senza controlli
(`6cd722a`). Sui flussi PDB la verifica la fa BEP (errori 100/101, Diego 2026-12-01).

La condizione "cliente business" della versione precedente non c'è più. Per le spedizioni
soggette `zonos_account_key` è obbligatorio (esattamente 52 caratteri) e `zonos_product_id` è
obbligatorio su ogni articolo di ogni collo (1-255); `zonos_declaration_id` non si controlla.

I valori e un flag di attivazione generale stanno in **configurazione** del ldv
(prefisso `compliance-usa`: `abilitata`, `tipi-merce-documenti` = `D`, `nazioni-usa` = `US,USA`,
`prodotti` = `456,457,458,459,515,516`). Con il flag spento la regola non scatta: è il default
(`abilitata: 'false'` in `.helm/values.yaml` e `deploy-coll`; `deploy-svil` e `values_TEMPLATE`
cert/prod non hanno le variabili, quindi vale il default) finché il builder non manda i campi.

**AS-03, errori.** Codici numerici di 4 cifre, come `1181` e `1182` delle regole PDB.
I codici e le descrizioni sono decisi da Diego il 23-11. L'esito è lo **scarto** della
spedizione, come per gli altri campi obbligatori mancanti. Nel ldv vale **un solo errore per
messaggio**, come per le altre sue verifiche: il primo nell'ordine `1320`, `1321`, `1322`, `1323`,
con le sue occorrenze, riportato come `result` `KO` e `description` `<codice>-<descrizione>`;
l'orchestratore lo trasforma nella mappa degli errori dell'evento `PREADVISING_PARZIALE_E_BLOCCATO`.
Il cliente vede quindi `1322` solo dopo aver corretto `1320`.
Formato standard degli errori del ldv (`2c1a9a3`, 22-12): `Campo: descrizione, valore`. Il nome
leggibile del campo sta sempre prima dei due punti, perché il monitoring legge così il
"campo in errore"; dopo `, ` le occorrenze (il collo, oppure collo e articolo, con il prefisso
`spedizione <k>` se le spedizioni sono più di una), senza virgolette e unite con ` | ` se più di una:
la mappa degli errori ha una sola voce per codice.

| Codice | Errore | Descrizione |
|---|---|---|
| `1320` | Account Key assente | `Zonos Account Key: Campo obbligatorio mancante, collo <n> \| ...` |
| `1321` | Account Key di lunghezza diversa da 52 | `Zonos Account Key: Lunghezza diversa da 52 caratteri, collo <n> \| ...` |
| `1322` | Product ID assente | `Zonos Product Id: Campo obbligatorio mancante, collo <n> articolo <posizione> \| ...` |
| `1323` | Product ID più lungo di 255 | `Zonos Product Id: Lunghezza superiore a 255 caratteri, collo <n> articolo <posizione> \| ...` |

**AS-04, SEW** [FATTO, colonne create dal DBA con i nomi decisi dal cliente; superano la DDL 0.3 con
le colonne `zonos_*` decise il 23 e 24-11]:

| Colonna | Campo | Tabelle |
|---|---|---|
| `zonos_accountkey` | `collo[].zonos_account_key` | `sew_spedizioni_work`, `cli_dati_stampa_tf`, `sew_spedizioni_poste_extender` |
| `zonos_productid` | `collo[].articolo[].zonos_product_id` | `sew_spedizioni_work`, `cli_dati_stampa_tf` (una riga per LDV); `sew_spedizioni_poste_inter` e `prtn_articolo` (una riga per articolo, colonne da creare o confermare dal DBA, PA-20) |

- **Nessuna colonna per il Declaration ID.** Tipi e default non noti (presunto `DEFAULT ''`).
- Scrivono: `consumer-sew_sped` su `sew_spedizioni_work` e `cli_dati_stampa_tf`;
  `consumer-sew_sped_poste` l'Account Key su `SEW_SPEDIZIONI_POSTE_EXTENDER` (MERGE di
  `QueriesManagerDao` e `QueriesManagerDao2`, non sullo scarto) e il Product ID su ogni riga articolo di
  `SEW_SPEDIZIONI_POSTE_INTER` (non sullo scarto inter) e `PRTN_ARTICOLO` (INSERT di `QueriesManagerDao`;
  per PDW nessuna scrittura, PA-21) [DECISO, Diego 2026-12-09, `5127751`]. Legge: `producer-sew-sped`.
  La colonna `zonos_productid` già creata sull'extender non è più scritta.
- Le colonne entrano nello statement **solo se il campo arriva valorizzato**; senza i campi lo
  statement resta identico a quello di oggi.
- I valori vengono dal collo della riga (`collo[0]`). **Product ID nelle tabelle SDA** [ASSUNTO]:
  `sew_spedizioni_work` e `cli_dati_stampa_tf` hanno una riga per LDV, quindi per ora si scrive il primo
  `zonos_product_id` valorizzato del collo. Alternativa proposta a Diego, non decisa: tutti i valori
  separati da `|` (SF, Open Point 3; PA-15). Nelle tabelle Poste ogni articolo ha il suo valore.
- Il producer toglie gli spazi di riempimento a destra; un valore vuoto o di soli spazi vale come campo
  assente [DECISO, Diego 24-11]. Dettagli in [sviluppo/ddl-sew-146073.md](sviluppo/ddl-sew-146073.md).

**AS-05, ingresso.** Il builder (fuori perimetro), il producer SEW per portali e web service e l'adapter
pubblicano i campi con i nomi di AS-01. L'adapter li legge da PDB (`contract_accountKey`,
`customsDeclaration_items[].productId`) e da PDW (`DECLARATION_ID`, `ACCOUNT_KEY`, `PRODUCT_ID` diviso
sul `|`); ILP è aperto. Finché il builder non è pronto, i test si fanno con messaggi costruiti a mano su
`preadvising.pre-enrichment`.

**Branch.** Tutti i repository della 146073 sono su **`develop`** (decisione di Diego del 24-11 per i
servizi preadvising). `ESITI/sda-ldv-preadv-consumer`, che non aveva `develop`, ora lo ha: creato il
03-12 a `e60494e` da `dev202508_preadvising` più il branch `146073_compliance_usa_fase1`. Non si sviluppa
mai su `master` né su branch di altre iniziative.

**AS-07, campi assenti.** Un campo assente e un campo `null` si trattano allo stesso modo
in tutta la catena. Ogni servizio serializza i campi nuovi secondo la propria convenzione:
il validatore scrive i `null`, orchestratore, smistatore e ldv li omettono (`NON_NULL`). Nessun
consumer deve distinguere i due casi. Nelle SEW un campo assente non entra nello statement e la
colonna resta al default `''` (AS-04).

**AS-06, fuori dalla fase 1.**
- Zonos, valorizzazione del Declaration ID, dazi e fee. L'invio di Account Key e Product ID a BEP
  **non è più escluso**: dal 2026-12-01 è nello sviluppo (sezione "Invio a BEP"). Il Declaration ID
  non va a BEP.
- Stampe.
- Palmari (`sew_sped_pre_adv_online_out_tot`), T&T-Repo e OneTracking.

## Fase 1 — interventi (HLD)

Numerazione dell'HLD del 09-11. Nel nuovo HLD fase 1 (`documenti/HLD_146023_…_FASE_1.xlsx`) gli stessi
interventi sono: 01 → 10, 02 → 11, 03 → 12, 04 → 13, 05 → 14, 07 → 15, 08 → 16, 09 → 17 (gli 01-09 e
18-20 del nuovo HLD sono di Consoft). Finché non c'è una decisione sulla numerazione, non si rinumera.

| Int. | Microservizio | Cosa fa | Indicazioni dalla descrizione | Stima TOW 1.2 | Repo |
|---|---|---|---|---|---|
| 01 | `ce-dichiarato-validatore` | Modifica il DTO, riconosce le spedizioni soggette e aggiunge la validazione dedicata | Account Key in testata, Product ID nella lista degli articoli; regole R-01, R-02, R-03 | 0,80 | `ce-dichiarato-validatore` per il DTO; riconoscimento e validazione **spostati in `ce-dichiarato-ldv`** (Diego 25-11), che non è nell'HLD (PA-10) |
| 02 | `ce-dichiarato-orchestratore` | Modifica il DTO, il salvataggio a DB e il merge | Nessuna perdita dei campi nei rami, nei retry e nelle ripartenze; il Product ID non si appiattisce a livello spedizione | 0,40 | `ce-dichiarato-orchestratore` |
| 03 | `ce-dichiarato-smistatore` | Riceve e propaga i nuovi campi | Inoltro solo ai destinatari previsti dai contratti; compatibilità con i destinatari non adeguati | 0,40 | `ce-dichiarato-smistatore` |
| 04 | monitoring, event store, bff | Riceve e propaga i nuovi campi | Event store: cardinalità per articolo nella serializzazione, replay e ricostruzione dello stato, eventi storici senza i campi | 0,40 | `ce-event-handler-monitoring`, `ce-event-handler-event-store`, `ce-dichiarato-bff` |
| 05 | `ce-dichiarato-adapter` | Riceve e propaga i nuovi campi nei 3 consumer (PDB, PDW, ILP) | Account Key sulla spedizione, ogni Product ID sul suo articolo; campi assenti senza effetti sugli scenari non applicabili | 0,40 | `ce-dichiarato-adapter` (`KafkaConsumerPDB`, `KafkaConsumerPDW`, consumer ILP) |
| 07 | Consumer `sew_spedizioni` | Salva i 3 campi in `sew_spedizioni_work` | — | 0,32 | `ESITI/sda-ldv-preadv-consumer/consumer-sew_sped` |
| 08 | Consumer `sew_spedizioni_poste` | Salva i 3 campi in `sew_spedizioni_poste`; impatto Database M50 | — | 0,32 | `ESITI/poste-ldv-preadv-consumer/consumer-sew_sped_poste` |
| 09 | Producer dei dati da portali e web service | Il batch invia anche i 3 campi | — | 0,45 | `ESITI/sda-ldv-preadv-consumer/producer-sew-sped` |

Nelle SEW le colonne sono quelle di AS-04: Account Key e Product ID su `sew_spedizioni_work` e
`cli_dati_stampa_tf`, una riga per LDV; lato Poste Account Key su `sew_spedizioni_poste_extender` (una
riga per LDV) e Product ID su `sew_spedizioni_poste_inter` e `prtn_articolo` (una riga per articolo,
dal 09-12); il Declaration ID non si scrive.

## Stato dello sviluppo e dei rilasci (2026-12-03)

Fonte: `documenti/146073_interventi_ACN_fase1.xlsx` e git dei repository. Tutto su `develop`.

| Int. (09-11 / nuovo HLD) | Servizio | Commit 146073 | In collaudo |
|---|---|---|---|
| 01 / 10 | `ce-dichiarato-validatore` | campi sul collo e sull'articolo | **sì**, tag `26.11.17` |
| 01 / 10 (spostato) | `ce-dichiarato-ldv` | `1bd3517`, `b3a7319`, `51e0fd4` (verifica spenta) | no |
| 02 / 11 | `ce-dichiarato-orchestratore` | campi protetti nel merge | **sì**, tag `26.11.25` |
| 03 / 12 | `ce-dichiarato-smistatore` | campi su `.completed.poste` e `.completed.sda` | **sì**, tag `26.11.19` |
| 04 / 13 | `ce-dichiarato-bff` | campi nelle API | no |
| 04 / 13 | event store, monitoring | nessuna modifica | — |
| 05 / 14 | `ce-dichiarato-adapter` | PDB `7c85f38`, `09bb240`; PDW e `ZonosLogMasker` `6f026ee`; ILP aperto | sì (PDB tag `26.12.01`, PDW tag `26.12.02`) |
| 07 / 15 | `consumer-sew_sped` | `63ccb3d`, `6d5da95`, `e60494e` | no |
| 08 / 16 | `consumer-sew_sped_poste` | `056f328` | no |
| 09 / 17 | `producer-sew-sped` | `63ccb3d`, `36ce71c`, `0f5c08f` (`cli_dati_stampa_tf` invece di `_2`) | no |
| fase 2, 06 (anticipato) | `ce-dichiarato-ldv-pdb`, `-ldv-pdb-sync` | `2a2de06`, `24cfa58` | no |

`sda-ldv-preadv-consumer`: `develop` creato a `e60494e` (base `dev202508_preadvising` + 146073, modulo
`consumer-sew-sped-pre-adv-on-out-tot` allineato a `dev202508_preadvising2`, insert su
`cli_dati_stampa_tf` invece di `_2`). Mai compilato con le librerie reali: serve un build in Eclipse
prima del rilascio. Repository e sistema: AP-00988 / PK-03089.

## Esito dei funzionali della fase 1 (2026-11-16, aggiornato il 2026-11-24; superato dove indicato)

I funzionali sono in `sviluppo/`, uno per microservizio, ciascuno con il suo prompt. Il codice è
stato letto sui ref `origin/develop` presenti in locale: il `git fetch` del 16-11 è fallito
per un problema di rete, quindi va ripetuto prima di creare i branch. Il 24-11 tutti i funzionali
sono passati alla versione 0.2 (nomi `zonos_*`, regola, colonne SEW, branch).

**Primo passo e punto 2 della fase 1 (decisione di Diego del 2026-11-24, superata il 03-12: adapter e
consumer Poste sono sviluppati, vedi "Stato dello sviluppo e dei rilasci").** Nel primo passo si
sviluppano validatore, orchestratore, smistatore e bff (su `develop`) e `sda-ldv-preadv-consumer`
(`consumer-sew_sped` e `producer-sew-sped`, branch dedicato). Stato al 24-11: validatore su
`develop` (`090d037`, verifica spenta di default); `sda-ldv-preadv-consumer` su
`146073_compliance_usa_fase1` (`990503a`, pubblicato; da allineare alla scrittura solo su
`sew_spedizioni_work` e da compilare in Eclipse con i jar di `L:` prima del rilascio); orchestratore,
smistatore e bff restano nel primo passo su `develop` e ripartono il 24-11. L'adapter (int. 05) e `consumer-sew_sped_poste` (int. 08) sono **rimandati al
punto 2 della fase 1**: mancano i nomi dei campi nei messaggi sorgente PDB, PDW e ILP e i dettagli
lato Poste (PA-13). I loro funzionali sono comunque allineati ai nomi `zonos_*`. La verifica di
compliance sui flussi PDB non è più nel punto 2: dal 2026-12-01 la fa BEP (PA-14 chiuso). Per il
canale PDB su ANAG_LDV i nomi sono già noti (`contract_accountKey`,
`customsDeclaration_items[].productId`); restano PDW e ILP, se pertinenti, e `sew_spedizioni_poste`.

**Stato al 25-11.** Il 25-11 Diego ha spostato la verifica di R-01 dal validatore a
**`ce-dichiarato-ldv`**, che entra nel primo passo: `1bd3517` su `develop` del ldv (campi, regola,
errori, flag spento), `6cd722a` su `develop` del validatore (solo campi, verifica e configurazione
rimosse). Orchestratore `9a96564`, smistatore `9289aeb`, bff `d2f5027` su `develop`;
`sda-ldv-preadv-consumer` sul branch `146073_compliance_usa_fase1`.

| Int. | Servizio | Modifica di codice | Sintesi |
|---|---|---|---|
| 01 | `ce-dichiarato-validatore` | **sì**, piccola | I DTO tipizzati oggi perdono i campi: si aggiungono a `SpedizioneDTO` e `ArticoloDTO` (`@JsonProperty`, `@Field`, `@ToString.Exclude`), senza Bean Validation. **Nessuna verifica** su nessun canale (Diego 25-11, `6cd722a`). I DRL restano come sono |
| — | `ce-dichiarato-ldv` | **sì** | Campi nei DTO e **verifica di R-01** nel processo normale (`doProcessEvento`, dopo `assegnaLdv`), componente `ComplianceUsaValidator` configurabile, errori `1320`…`1323`, un solo errore per messaggio. Non nel processo semplificato dei portali (`1bd3517`). Non è nell'HLD (PA-10) |
| 02 | `ce-dichiarato-orchestratore` | **sì**, piccola | I campi si perdono in 8 punti (ingresso, Mongo, lavorazioni, merge, uscita): si aggiungono ai DTO. I tre campi vanno esclusi dal merge delle lavorazioni tramite `campi-esclusi` |
| 03 | `ce-dichiarato-smistatore` | **sì**, piccola | Stesso `SmistatoreDTO` per Poste e SDA: si aggiungono i campi ai DTO. I palmari restano esclusi senza logica nuova |
| 04 | `ce-event-handler-event-store` | no | `eventData` è un `Object` generico: i campi arrivano su Mongo così come sono. Solo test di non regressione |
| 04 | `ce-event-handler-monitoring` | no (variante A) | Usa solo identificativi, stato ed errori. Gli errori nuovi arrivano già alla console. Variante B (campi nel `Record`) solo se Poste la chiede |
| 04 | `ce-dichiarato-bff` | **sì**, piccola | Le API di dettaglio e di ricerca leggono `dichiarato_events` con DTO tipizzati: si aggiungono i tre campi. Nessuna modifica al front-end |
| 05 | `ce-dichiarato-adapter` | **sì**, sviluppato (PDB, PDW), ILP aperto | PDB: `contract_accountKey` → collo, `customsDeclaration_items[].productId` → articolo (`productId` in `hasValidProperties()`). PDW: `DECLARATION_ID`, `ACCOUNT_KEY` → collo, `PRODUCT_ID` diviso sul `\|` → un articolo per ID, valore dichiarato solo sul primo (da confermare). Valori mascherati nei log (`ZonosLogMasker`) |
| 07 | `consumer-sew_sped` | **sì**, sviluppato | `zonos_accountkey` e `zonos_productid` su `sew_spedizioni_work` e `cli_dati_stampa_tf` (insert ora su `cli_dati_stampa_tf`, non `_2`), solo se valorizzati; Product ID = primo del collo (assunzione) |
| 08 | `consumer-sew_sped_poste` | **sì**, sviluppato | `ZONOS_ACCOUNTKEY` nel MERGE di `SEW_SPEDIZIONI_POSTE_EXTENDER` (entrambi i DAO), non sullo scarto; dal 09-12 (`5127751`) `ZONOS_PRODUCTID` su ogni riga articolo di `SEW_SPEDIZIONI_POSTE_INTER` (non sullo scarto inter) e `PRTN_ARTICOLO`, solo in `QueriesManagerDao` (PDW escluso, PA-21); main invariata |
| 09 | `producer-sew-sped` | **sì**, sviluppato | Legge `zonos_accountkey` → collo e `zonos_productid` → `articolo[0]`, dietro `compliance-usa.lettura-zonos.abilitata` (spenta); usa `cli_dati_stampa_tf` invece di `_2`, anche per `flag_trasmesso_sew` |
| — | Colonne SEW (`ddl-sew-146073.md`) | Informix | Create dal DBA con i nomi del cliente; la DDL 0.3 è superata. Restano da conoscere i tipi e da creare o confermare `zonos_productid` su `sew_spedizioni_poste_inter` e `prtn_articolo` (PA-20) |

**Rischi emersi oltre l'HLD**

- **La verifica non copre tutti i canali.** Gira solo nel processo normale del ldv (IF, IS, IE). I
  flussi PDB/EUD li verifica BEP (errori 100/101, dal 2026-12-01). I portali e il web service
  (MYSDA, SDA_WS, INVIO_WEB, TFI/TWS/BNC) passano dal processo semplificato senza verifica; adapter e
  TUP non passano dal ldv: una spedizione USA che arriva da lì non viene controllata (VAL-DA-04).
- **Un solo errore per messaggio.** Il ldv riporta solo il primo errore (in ordine di codice): il
  cliente scopre gli errori uno alla volta (LDV-AS-01).
- **LDV consumata in IF/IE.** Il KO di compliance arriva dopo la generazione della LDV, come già oggi
  per gli altri errori successivi; non si può anticipare, perché il prodotto è noto solo dopo
  (LDV-AS-03).
- **Le lavorazioni PDB non conoscevano i campi.** Dal 2026-12-01 `-ldv-pdb` (`2a2de06`) e
  `-ldv-pdb-sync` (`24cfa58`), su `develop`, li dichiarano nei DTO, li ripubblicano e li inviano a BEP
  (sezione "Invio a BEP").
- **Due retry li perdono.** `retry-eurodis` e `retry-pread-completo` usano un proprio DTO
  tipizzato (ORC-08).
- **Il merge per indice.** Colli e articoli si fondono per indice nella lista, non per
  `posizione`: oggi non succede, ma se una lavorazione li riordina i Product ID si mescolano
  (ORC-05).
- **Il Product ID nelle SEW SDA è uno per riga.** `sew_spedizioni_work` e `cli_dati_stampa_tf` hanno
  una riga per LDV: per ora si scrive il primo Product ID valorizzato del collo e il producer lo rimette
  su `articolo[0]`; gli altri si perdono finché la regola non è decisa (PA-15). Lato Poste, dal 09-12,
  ogni articolo ha il suo valore su inter e `prtn_articolo`, ma non per il canale PDW (PA-21).
- **Articoli multipli del PDW.** Il PRE_WEB ha un solo record per LDV: gli articoli nascono dalla
  divisione di `PRODUCT_ID`, il valore dichiarato resta sul primo; ordine e obbligatorietà da definire
  con Poste (PA-16).
- **L'Account Key dei portali.** Arriva al producer solo se i portali e il web service, fuori
  perimetro, la scrivono nelle SEW (PRD-05); la lettura resta spenta fino ad allora.
- **Account Key nei log.** Event store e monitoring loggano il messaggio intero (validatore e ldv
  escludono i campi `zonos_*` dal `toString`; adapter, `ldv-pdb` e `ldv-pdb-sync` mascherano i valori).
  Se l'Account Key è un dato riservato va mascherata anche lì (VAL-AS-11, EVS-03).
- **Il carattere non ASCII.** Il consumer Poste toglie i caratteri non ASCII da tutta
  l'istruzione SQL, Product ID compreso (SWP-08).
- **Commit locali dell'adapter.** Sul `develop` locale dell'adapter ci sono due commit di Diego non
  pubblicati (`d6b92c9`, `db6230c`); `d6b92c9` tocca `PdwMapper` come `6f026ee`: possibile conflitto.
- **Build di `sda-ldv-preadv-consumer`.** Mai compilato con le librerie reali (`sdaKafkaLibrary`,
  driver Informix): un errore si vedrebbe solo in Eclipse.

## Fase 2 — interventi (HLD)

| Int. | Microservizio | Cosa fa | Indicazioni dalla descrizione | Stima TOW 1.2 |
|---|---|---|---|---|
| 02 | `ce-dichiarato-orchestratore` | Instrada le spedizioni soggette verso una **nuova lavorazione** (Zonos) e ne riceve l'esito, con l'elenco dei campi che la lavorazione può sovrascrivere | Avvio quando i dati necessari sono disponibili (LDV/S10); esiti positivo, errore funzionale, timeout ed errore tecnico gestiti separatamente; nessun completamento positivo senza successo Zonos; idempotenza; Declaration ID, dazi e fee disponibili alle lavorazioni successive | 1,00 |
| 05 | `ce-dichiarato-adapter` | Riceve il nuovo campo nei 3 consumer (non anticipabile in fase 1) | Declaration ID, dazi e fee solo dove richiesto; importi e valute senza perdita di precisione; niente esiti parziali spacciati per completi | 0,50 |
| 06 | Invio e ricezione verso BEP | Aggiunge alla richiesta verso BEP i **due nuovi campi** che servono alla verifica Zonos (evento Kafka verso BEP) | — | 0,54 |
| 03, 04, 07, 08, 09 | smistatore, monitoring/event store/bff, consumer SEW, producer | Nessuna stima: l'HLD presume che il campo sia già predisposto in fase 1 | Event store: esito e stato della lavorazione Zonos, replay senza chiamate duplicate | — |

I "due nuovi campi" verso BEP sono Account Key e Product ID: confermato dagli ICD BEP aggiornati
(PA-07 chiuso). Verso BEP passano `ce-dichiarato-ldv-pdb` (asincrono, `preadvising.enrichment.pdb`) e
`ce-dichiarato-ldv-pdb-sync` (`createWaybill`).

### Invio a BEP (intervento 06, nello sviluppo dal 2026-12-01)

Decisione di Diego del 2026-12-01: l'invio dei campi a BEP **rientra ora nello sviluppo**, prima
della fase 2. Fonti: `documenti/ICD_BEP_MEDIATION_CanaleFile_KAFKA_v2.6.md` (Kafka, `-ldv-pdb`) e
`documenti/ICD_BEP_ALL_CanaleWEBSERVICE_RESTJSON_v2.2.md` (REST `createWaybill`, `-ldv-pdb-sync`).

| Tracciato unico | Request BEP | Regola |
|---|---|---|
| `spedizione[].collo[].zonos_account_key` | `accountKey` (testata) | primo valore non vuoto fra i colli della request (andata/ritorno compresa); se diversi si invia il primo, WARN senza valori |
| `spedizione[].collo[].articolo[].zonos_product_id` | `waybills[].data.declared[].items[].productId` | dall'articolo da cui nasce l'item, senza trasformazioni |
| `spedizione[].collo[].zonos_declaration_id` | — | non inviato (fase 2) |

- I campi stanno sul **collo** (Account Key e Declaration ID, uno per LDV) e sull'articolo: decisione
  di Diego del 26-11, già su `develop` negli altri servizi.
- Vuoto o di soli spazi = non valorizzato, non inviato; senza Zonos la request è identica a oggi.
- **Verifica PDB a carico di BEP [DECISO, Diego 2026-12-01].** Sui canali PDB (`PDB_*`, `EUD_*`) la
  catena non fa regole né verifiche: BEP controlla obbligatorietà (destinatario USA, contenuto diverso
  da `91`) e formato e risponde con gli errori 100/101. Nel tracciato l'errore torna come scarto:
  `-ldv-pdb` lo riconduce al campo (`BEP:100-zonos_account_key: Dati obbligatori mancanti: accountKey
  (…)`, `…-zonos_product_id: …productId articolo <n>…`), `-ldv-pdb-sync` riporta il testo BEP intero
  (`PDB:100-Dati obbligatori mancanti: accountKey (…)`).
- I valori Zonos non vanno nei log: payload e request loggati sono mascherati.
- Nomi `costCenterCode` e `fileRecordOrder` già conformi agli ICD: nessuna correzione.
- Per l'acquisizione da BEP (canale PDB su ANAG_LDV) i nomi sono già noti, `contract_accountKey` e
  `customsDeclaration_items[].productId`, gestiti dall'adapter.

Funzionali: [ce-dichiarato-ldv-pdb.md](sviluppo/ce-dichiarato-ldv-pdb.md),
[ce-dichiarato-ldv-pdb-sync.md](sviluppo/ce-dichiarato-ldv-pdb-sync.md). Commit `2a2de06` e
`24cfa58` su `develop`, non in collaudo.

### Differenze fra la descrizione e l'HLD

Vale l'HLD. Le differenze sono da allineare con Poste:

| Nella descrizione, non nell'HLD | Nell'HLD, non nella descrizione |
|---|---|
| `ce-dichiarato-ldv`: mantenere i campi nell'associazione della LDV (fase 1); coordinare la chiamata Zonos e associare il Declaration ID (fase 2) | Consumer `sew_spedizioni_work` e `sew_spedizioni_poste` (int. 07, 08) |
| `ce-dichiarato-state-machine-handler`: stati della lavorazione Zonos (fase 2) | Producer da portali e web service (int. 09) |
| Event store: persistenza dell'esito Zonos (fase 2) | `ce-event-handler-monitoring` e `ce-dichiarato-bff` (int. 04) |
| Dazi e fee da persistere e propagare | Invio dei due campi a BEP (int. 06 fase 2) |

Ci sono anche due punti da chiarire nel contenuto:

- La descrizione chiede all'adapter di aggiornare "i mapping verso PDB, IPER". Nel codice e
  nell'HLD, invece, l'adapter è un ingresso: consuma PDB, PDW e ILP e pubblica su
  `preadvising.pre-enrichment`.
- Il passaggio dei campi da `ce-dichiarato-ldv` / `ldv-pdb` serve anche alla fase 1, perché
  la LDV si crea lì. L'HLD della fase 1 però non lo stima.

## Punti aperti

| # | Punto | Serve per |
|---|---|---|
| PA-01 | **Deciso internamente il 23-11 (Diego)**: `zonos_declaration_id` (13) si predispone in fase 1. Resta la conferma di Poste che i "3 nuovi campi" dell'HLD sono Account Key, Product ID e Declaration ID, e che il Declaration ID si predispone in fase 1 | DTO, DDL, ICD |
| PA-02 | **Chiuso il 23-11 (Diego).** Regola R-01: niente condizione "business"; USA da `codice_nazione_iso_2` / `codice_nazione`; documenti da `tipo_merce` = `D`; prodotti `456,457,458,459,515,516` su `codice_prodotto` o `id_servizio` (resta PA-12) | `ce-dichiarato-ldv` (configurazione) |
| PA-03 | **Chiuso il 23-11 (Diego)** per i nomi: `zonos_account_key`, `zonos_product_id`, `zonos_declaration_id`. Resta l'aggiornamento dell'ICD con il team del builder | Tutti |
| PA-04 | **Chiuso il 23-11 (Diego).** Codici `1320`…`1323` con le descrizioni di AS-03, esito scarto | `ce-dichiarato-ldv`, scarti |
| PA-05 | **Superato il 03-12**: le colonne le ha create il DBA con i nomi del cliente (`zonos_accountkey`, `zonos_productid` su `sew_spedizioni_work`, `cli_dati_stampa_tf`, `sew_spedizioni_poste_extender`; nessuna per il Declaration ID). Restano i tipi (PA-18), la regola del Product ID lato SDA (PA-15) e, dal 09-12, le colonne Poste su inter e `prtn_articolo` (PA-20) | Int. 07, 08, 09 |
| PA-06 | Repo del batch producer dei preavvisi da portali e web service | Int. 09 |
| PA-07 | **Chiuso il 2026-12-01.** I due campi verso BEP sono `accountKey` e `productId` (ICD canale file v2.6, web service v2.2), inviati da `ldv-pdb` e `ldv-pdb-sync` | Int. 06 |
| PA-08 | Fase 2: contratto del microservizio comune Zonos (sincrono o su topic, chiave di idempotenza, formato di dazi e fee, codici di errore) e punto del processo in cui si avvia la lavorazione | Orchestratore fase 2 |
| PA-09 | Fase 2: elenco dei campi che la lavorazione Zonos può sovrascrivere nel preavviso; dazi e fee rientrano? | Orchestratore fase 2 |
| PA-10 | `ce-dichiarato-ldv` e `ce-dichiarato-state-machine-handler` compaiono nella descrizione ma non nell'HLD: chi li fa? **Per il ldv deciso internamente il 25-11 (Diego)**: in fase 1 lo adegua Accenture (campi e verifica di R-01, `1bd3517`). Resta da allineare con Poste la stima, che nell'HLD è sull'intervento 01, e `-ldv-pdb`, `-ldv-pdb-sync` e la state machine | Perimetro, stima |
| PA-11 | Palmari (`sew_sped_pre_adv_online_out_tot`), T&T-Repo e OneTracking: sono fuori perimetro? | Perimetro |
| PA-12 | **Nuovo (23-11).** Diego ha elencato CRONO INTERNAZIONALE quattro volte, ma in `ce_prodotto` di ce-rules risultano solo `515` e `516` (516 = assicurato): l'elenco dei prodotti va confermato. Si cambia in configurazione | `ce-dichiarato-ldv` (configurazione) |
| PA-13 | **In parte chiuso il 03-12**: PDB (ICD BEP) e PDW (tracciato InvioPreWeb) sviluppati nell'adapter, consumer Poste sviluppato (Account Key sull'extender; dal 09-12 Product ID su inter e `PRTN_ARTICOLO`). Resta aperto **ILP**: nomi e livello dei campi non ricevuti (SF, Open Point 1) | Int. 05 |
| PA-14 | **Chiuso il 2026-12-01 (Diego): la verifica sui flussi PDB la fa BEP** con gli errori 100/101; la catena propaga e invia i campi. Testo originale: regola di compliance per i flussi PDB (PDB, PDW, ILP, EUD): la verifica è nel processo normale di `ce-dichiarato-ldv` (flussi SDA) e sui flussi PDB non si fa; il validatore propaga i campi senza controlli. Servono da Poste le informazioni sui flussi PDB (quali spedizioni sono soggette, su quale campo prodotto, es. `id_servizio`) e il punto della catena dove verificarli (`ce-dichiarato-ldv-pdb`?). Va nel punto 2 della fase 1 | Punto 2 |
| PA-15 | **Nuovo (03-12).** Regola del Product ID nelle tabelle SEW con una riga per LDV: oggi il primo `zonos_product_id` valorizzato del collo (assunzione); alternativa proposta a Diego, tutti i valori separati da `\|` (servirebbe una colonna più lunga). **Dal 09-12 non riguarda più il consumer Poste** (una riga per articolo su inter e `prtn_articolo`, Diego) | Consumer SDA, producer (SF, Open Point 3) |
| PA-16 | **Nuovo (03-12).** PDW: obbligatorietà dei tre campi e ordine degli articoli in `PRODUCT_ID`; valore dichiarato solo sul primo articolo (da confermare con Diego) | Adapter (SF, Open Point 1) |
| PA-17 | **Chiuso il 22-12-2026** (`ce-dichiarato-ldv` `2c1a9a3`): con il formato standard `Campo: descrizione, valore` il testo di `1321` è `Zonos Account Key: Lunghezza diversa da 52 caratteri, collo 1`, senza parentesi. Testo originale: la descrizione conteneva già `(attesi 52 caratteri)` e le occorrenze aggiungevano una seconda parentesi (LDV-AS-07) | `ce-dichiarato-ldv` |
| PA-18 | **Nuovo (03-12).** Tipi, lunghezze e default delle colonne create dal DBA (presunto `DEFAULT ''`) | Consumer SDA e Poste, producer |
| PA-19 | **Nuovo (03-12).** Codici prodotto della regola: numerici (`456`…`516`) o di tre lettere? Va chiarito prima di accendere `COMPLIANCE_USA_ABILITATA` nel ldv (vedi anche PA-12) | `ce-dichiarato-ldv` (configurazione) |
| PA-20 | **Nuovo (09-12).** Colonna `zonos_productid` su `sew_spedizioni_poste_inter` e `prtn_articolo`: nome assunto come gli altri del DBA, da creare o confermare dal DBA, tipo non noto (almeno 255). Senza la colonna l'INSERT di un articolo con Product ID va in errore: la DDL precede il rilascio. La colonna già creata sull'extender non è più scritta | Consumer Poste (SWP-12, SWP-13) |
| PA-21 | **Nuovo (09-12).** Canale PDW: `QueriesManagerDao2` non scrive inter né `prtn_articolo`, quindi il Product ID dei preavvisi PDW non si storicizza nelle tabelle Poste (l'Account Key sì, sull'extender) | Consumer Poste (SWP-11) |

## Casi di test minimi (fase 1, dalla descrizione)

- Spedizione USA con un articolo, Account Key e Product ID validi.
- Spedizione USA con più articoli e Product ID distinti.
- Account Key assente o di lunghezza non valida.
- Un solo articolo senza Product ID.
- Retry e replay senza perdita dei nuovi campi.
- Ricostruzione dello stato dall'event store.
- Spedizione non USA, e spedizione USA con soli documenti: i campi non sono obbligatori.
- Eventi storici privi dei nuovi campi.
- Propagazione a valle con la cardinalità corretta (spedizione / articolo), fino alle SEW.

## Stime HLD (Accenture)

| | TOW 1.1 Analisi | TOW 1.2 Sviluppo | TOW 1.3 Collaudo | TOW 1.4 Delivery | Importo |
|---|---|---|---|---|---|
| Fase 1 | 1,89 | 3,49 | 1,25 | 1,10 | 22.388,73 € |
| Fase 2 | 1,08 | 2,04 | 0,71 | 0,61 | 12.969,62 € |

Catalogo:
- Fase 1: 11 Servizio/API/Microservizio medio 0,5 e 1 Database medio 0,5.
- Fase 2: 6 Servizio/API/Microservizio medio 0,5.

Le voci Integration SFTP e Sterling Integrator (basso 0,3) non sono legate a nessun
intervento: sembrano un residuo del template.

## Incongruenze negli HLD

- Il file della fase 2 ha come titolo interno "…dati preadvising_fase1".
- Nel foglio Impatti la numerazione non corrisponde a quella del foglio HLD:
  - in fase 1 l'intervento 04 compare solo come "monitoring";
  - in fase 2 gli interventi sono numerati 01, 02 e 03, mentre nel foglio HLD sono 02, 05 e 06.
- In fase 1 non esiste un intervento 06.
- Il nuovo HLD fase 1 (03-12) ha nel nome il codice 146023 (refuso) e rinumera gli interventi di
  Accenture da 10 a 17 (vedi "Fase 1 — interventi"); la numerazione da usare non è ancora decisa.
