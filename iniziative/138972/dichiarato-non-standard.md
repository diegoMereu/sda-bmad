# 138972 – Dichiarato non standard sul nuovo processo preadvising

Progetto di dettaglio per portare sul nuovo processo le quattro fonti di dichiarato rimaste fuori dalla
migrazione del preadvising. Oggi le gestiscono le procedure Informix `clicon_selez_dati_sew_pre_fil_sub_b/c/m/n_pp`.

Copia delle procedure: `gitposte/SDA/preadvising/ce-db-sync/sql/procedure/fil/`.
Codice di riferimento: `gitposte/SDA/ESITI/sda-ldv-preadv-consumer` (`producer-sew-sped`, `consumer-sew_sped`).

Fonti analizzate a dicembre 2026, leggendo le procedure per intero e il codice di producer, consumer,
validatore, `ce-dichiarato-ldv`, orchestratore e smistatore. Le righe citate (r.) si riferiscono a quei file.

---

## 1. Le quattro fonti

| Proc | Procedura | Che cosa gestisce | Record principale | Filtro temporale oggi |
|---|---|---|---|---|
| `B` | `..._sub_b_pp` | Spedizioni UPS con destinazione Italia | `ups_bz0_arch a` LEFT `cco_ups_carica_lista_arch b` (`b.num_tracking = a.z_label`) | `a.data_ins` nel periodo di `clicon_sew_fil_log` |
| `C` | `..._sub_c_pp` | Ritorno amministrativo (LDV con cui la filiale restituisce al cliente l'incasso del contrassegno) | `cco_anagrafica a, cco_incassato b, net_filiali c`, una riga per `id_ldv_pa` | `a.data_stampa` nel periodo di `clicon_sew_fil_log` |
| `M` | `..._sub_m_pp` | Porto assegnato stampato da ERMES | `stampa_ldv_pa a, ritiri b, clienti c, cen_anagrafica d` + sticker da `stampa_ldv_pa_sticker` | `a.data_ins_dati` nel periodo di `clicon_sew_fil_log` |
| `N` | `..._sub_n_pp` | LDV cartacee in porto assegnato ritirate | `ritiri r, spedizioni sp` (LDV che iniziano per `C`); indirizzi da `indirizzi`, `strade`, `tipi_via`, `clienti`, `cen_anagrafica` | `r.data_ritiro = today - 1`, solo fra le 05:00 e le 07:00 |

### 1.1 Che cosa scrivono oggi

Ogni procedura scrive in due tabelle:

- **`ana_ldv_online_out_tot`**: anagrafica LDV per i palmari, con il controllo `NOT EXISTS` su `id_ldv`;
- **`sew_spedizioni_fil_out_tot`**: tracciato SEW, senza nessun controllo dei duplicati.

Nel nuovo processo le due uscite diventano:

| Oggi | Nel nuovo processo |
|---|---|
| `ana_ldv_online_out_tot` (palmari) | ramo palmari dello smistatore, che è già attivo per i canali SDA (vedi §7.4) |
| `sew_spedizioni_fil_out_tot` (SEW) | nuova tabella `sew_spedizioni_integrazioni`, scritta dal consumer (§8 e §9) |

Le procedure fanno anche altre scritture, che non si portano nel nuovo processo:

- **B**: variazione del contrassegno su `var_ldv_online_out_tot` (`V07`), quando l'LDV è già in `ana`;
- **B, C, M**: evento 81 su `ft_evento` per il cliente in blocco.

Le procedure leggono `clicon_sew_fil_log` ma non lo chiudono: `data_fine_elab` lo scrive il timer che le lancia. Il
nuovo flusso non ne dipende (DP-9).

### 1.2 Quanto della logica delle procedure è vivo

Molta logica delle procedure è copiata dalla procedura principale e non agisce mai. Non va replicata.

| Logica | B | C | M | N |
|---|---|---|---|---|
| Cliente (`Vl_id_anag`) | sempre `''` | sempre `''` | `cen_anagrafica` del pagante | `cen_anagrafica` del pagante (destinatario, altrimenti mittente) |
| Prefisso `CCR - ` nelle note | spento | spento | **attivo** | **attivo** |
| Cliente in blocco (indirizzi sostituiti, evento 81) | spento | spento | **attivo** | assente |
| Prodotto | costante `441` (con sticker) o `328` | `Db_Id_Prodotto(ldv)` | `Db_Id_Prodotto(ldv)` | assente |
| Postazione e contratto (`db_CercaVendita_6007415_CENV`) | sì, sulla LDV SDA intermedia | sì | sì | assente |
| Filiale di destinazione (`matrice_n`) | sì | sì | sì | solo per `id_utente` della tabella SEW |
| `nota_runsheet`, `is_odd`, `id_cliente_ldv`, `flag_promo_plus` | di fatto sempre vuoti | idem | idem | idem |
| Peso, dimensioni, valore | 0 | 0 | peso letto (`a.peso`) | peso letto (`sp.peso`) |
| Contrassegno | **sì** (`b.eur`, euro) | no | no | no |

Il nuovo processo non deve replicare quattro cose:

- **Filiale e giro**: li calcola già il consumer, con `cliRecgiro` sui dati normalizzati.
- **Pulizia di testi e telefoni** (`db_pul_tel`, `db_pul_mail`, `db_pul_car_sporchi`): la fanno il normalizzatore e il
  consumer (`cleanString*`).
- **Codice morto**: tutto quello che la tabella sopra segna come spento o sempre vuoto.
- **Anomalie delle procedure**: sono elencate al §12.

---

## 2. Soluzione in sintesi

```
Informix (tabelle sorgente B, C, M, N)
   │  producer-sew-sped, istanza "integrazioni" (stesso jar, properties dedicate)
   ▼
preadvising.pre-enrichment        canale = SDA_INT (NUOVO), id_canale = UPS | RAM | PAE | PAC
   ▼
ce-dichiarato-validatore          flusso TFI (come MYSDA/SDA_WS): controllo LDV e duplicati, niente regole
   ▼
ce-dichiarato-orchestratore       canale SDA_INT: check-ldv + normalizzazione (come IS)
   ▼
preadvising.completed
   ▼
ce-dichiarato-smistatore          canale SDA_INT → nuova azione "sda-integrazioni"
   ├──► preadvising.completed.sda.integrazioni  (NUOVO topic)
   │        ▼
   │     consumer-sew_sped, istanza "integrazioni" (stesso jar, kafka.tabella dedicata)
   │        ▼
   │     sew_spedizioni_integrazioni  (NUOVA tabella)
   └──► palmari REALI (SDA_INT non è in CANALI_BS_PALMARI; sostituisce ana_ldv_online_out_tot)
```

### 2.1 Decisioni di progetto

| # | Decisione | Motivo |
|---|---|---|
| DP-1 | **Canale dedicato `SDA_INT` + un `id_canale` per fonte**: `UPS` (B), `RAM` (C), `PAE` (M), `PAC` (N). Decisione di Diego, 10/12/2026 | Un canale proprio rende queste fonti configurabili da sole lungo tutta la catena. Il caso concreto sono i palmari: IS va sul topic della business simulation, `SDA_INT` può andare subito sui palmari reali. Il validatore le manda sul flusso TFI per canale, come MYSDA e SDA_WS: niente regole (queste fonti non hanno cliente né contratto), solo controllo di LDV e duplicati. L'`id_canale` distingue la fonte. È `varchar(3)` in `sew_spedizioni`, quindi i codici stanno in 3 caratteri |
| DP-2 | **Stesso codice di producer e consumer, istanze nuove** | Il producer è già guidato da query in properties e mappa le colonne per nome. Il consumer sceglie già la tabella da `kafka.tabella`. Un modulo copiato duplicherebbe circa 7.000 righe, con le relative segnalazioni Sonar |
| DP-3 | **Una SELECT per fonte, che restituisce le colonne con gli alias del producer** | La logica viva delle procedure (§1.2) si esprime in SQL. Il resto lo fanno la catena e il consumer |
| DP-4 | **Watermark per fonte in `properties_pt_online`**, come per `cli_dati_stampa_tf` | Meccanismo già presente nel producer (`${data_ins}`). Sostituisce il periodo di `clicon_sew_fil_log` |
| DP-5 | **Un messaggio per LDV.** I duplicati li ferma il validatore (`099 Ldv presente`). La tabella ha un indice unico su `id_ldv` | Oggi la protezione è il `NOT EXISTS` su `ana`. Nel nuovo processo la protezione è il controllo duplicati del flusso TFI (`TfiFlussoHandler.isDuplicato`: stesso `id_ldv` su un `id_preadvising` diverso, con stato diverso da 2) |
| DP-6 | **Nuovo topic dedicato** invece di `preadvising.completed.sda` | Su `completed.sda` il consumer attuale tratta i messaggi senza `id_file` come dati nati su ERMES: aggiorna `sew_spedizioni_work` o `sew_spedizioni`, oppure li inserisce lì. Le integrazioni invece devono finire solo in `sew_spedizioni_integrazioni` |
| DP-7 | **Blocco cliente verificato dal producer prima dell'invio** (M). Decisione di Diego, 10/12/2026 | Nella catena nessun passo controlla il blocco per queste fonti. La procedura M lo faceva prima di scrivere. Dettaglio al §3.5 |
| DP-8 | **Sticker di M come eventi separati**: un messaggio per la LDV madre e uno per ogni sticker, con `id_ldv_madre`. Decisione di Diego, 10/12/2026 | Ogni LDV ha la propria storia di preadvising e la propria riga in tabella |
| DP-9 | **La lettura a valle di `sew_spedizioni_integrazioni` è una fase successiva.** Lo schedulatore delle procedure non serve al progetto: il producer ha una schedulazione propria | Decisioni di Diego, 10/12/2026 |

---

## 3. Producer (`producer-sew-sped`)

### 3.1 Come funziona oggi (punti che servono)

- **Query e watermark** (`App.runProducer`): legge ogni `select.query.<nome>` delle properties. Il watermark della fonte
  sta in `properties_pt_online` (`area='preadvising'`, `classe=<select.query.<nome>.table>`, `chiave='data_ins'`).
  Sostituisce `${data_ins}` con il watermark tra apici. Lega l'eventuale `?` a `batch.size`. Dopo l'invio porta il
  watermark al massimo `data_ins` del lotto.
- **Mappatura** (`QueriesManagerDao.mapRowToTopic`):
  - `canale = IS` e `flag_autoproduttore = S` per ogni tabella diversa da `CLI_DATI_STAMPA_TF`;
  - `id_canale` è letto dalla colonna omonima del ResultSet;
  - `id_preadvising` è un UUID nuovo, `id_file` è null;
  - mittente, destinatario, consegna, collo e contrassegno sono mappati per nome di colonna. Un blocco è assente se
    nel ResultSet non c'è nessuna delle sue colonne.
- **Note di consegna** (`componiNoteConsegna`): mette già il prefisso `CCR - ` se `id_anagrafico_cen` è un cliente
  CCR attivo. Per M e N basta esporre `id_anagrafico_cen` e `note`.
- **Esecuzione**: batch che termina (`System.exit`) e va schedulato da fuori.

### 3.2 Modifiche al codice

| # | Modifica | Dove | Perché |
|---|---|---|---|
| P-1 | Il ripiego "colonna mancante" sostituisce `data_ins` con `data_ins_dt` in tutto il testo SQL. Va limitato alla parola intera (regex `\bdata_ins\b`, e viceversa), oppure reso disattivabile (`query.fallback.enabled`, default `true`) | `QueriesManagerDao.getRecordsToSend`, r.113-123 | Su M trasformerebbe `data_ins_dati` in `data_ins_dtati` |
| P-2 | Pari merito sul watermark: se il lotto è pieno (righe = `batch.size`), il watermark va portato al massimo `data_ins` **strettamente minore** dell'ultimo letto, non all'ultimo | `App.runProducer` + `RecordsToSend` | Con `FIRST n` e `> ${data_ins}`, le righe con lo stesso timestamp oltre il lotto si perderebbero. Le righe rilette verrebbero scartate dal validatore come `099` |
| P-3 | (Solo se serve, vedi PA-4) Arricchimento per record con le procedure Informix, tramite `CallableStatement`. Si attiva per fonte con `select.query.<nome>.arricchimento=prodotto,vendita`. `prodotto` chiama `Db_Id_Prodotto(id_ldv,'','')` e valorizza `codice_prodotto`. `vendita` chiama `db_CercaVendita_6007415_CENV(id_ldv,'','','01','CLICON_SEW')` e valorizza `cliente.id_postazione` e `cliente.codice_contratto` | `QueriesManagerDao.mapRowToTopic` | Replica prodotto, postazione e contratto delle procedure senza riscriverne la logica. Le posizioni delle uscite vanno prese dal sorgente delle procedure, che non è nel repo |
| P-4 | Nel log `Topic inviato` aggiungere `canale` e `id_canale` | `App.runProducer` | Rende rintracciabile la fonte nei log |
| P-5 | **Canale dalla SELECT**: se il ResultSet ha la colonna `canale`, il suo valore sostituisce il default (`IS`, oppure `IF` per `CLI_DATI_STAMPA_TF`). Va applicato prima della regola su `WS`/`MYS`/`IWN`, che resta com'è. `flag_autoproduttore` resta `S` | `QueriesManagerDao.mapRowToTopic` r.309-331 | Le SELECT del §4 espongono `'SDA_INT' AS canale`. Le query esistenti non hanno quella colonna, quindi il loro comportamento non cambia |
| P-6 | **Controllo del blocco cliente prima dell'invio**, attivabile per fonte con `select.query.<nome>.blocco-cliente=true` (attivo per M). Nel ciclo che cerca le query, le chiavi di supporto (`.blocco-cliente`, `.arricchimento`) vanno saltate come già si fa per `.table`. Oggi verrebbero lette come query e scartate con un WARN | `QueriesManagerDao.mapRowToTopic` + nuova costante SQL in `AppConstants`; ciclo delle sorgenti in `App.runProducer` r.65-70 | Vedi §3.5 |

**Cosa non serve modificare:**
- **`id_canale`**: arriva dalla SELECT (`'UPS' AS id_canale`) e il producer lo legge già.
- **Mappatura di mittente, destinatario, collo e contrassegno**: basta usare gli alias giusti.

Le SELECT del §4 rispettano due vincoli del consumer:
- espongono sempre almeno una colonna di consegna (`note`) e una di contrassegno (`cod_tipo_pagamento`);
- il consumer scarta un messaggio senza consegna e va in NPE se manca il contrassegno (§8.3).

### 3.3 Configurazione e schedulazione

Le istanze sono due, con lo stesso jar e properties diverse:

| Istanza | Fonti | Properties | Schedulazione |
|---|---|---|---|
| `producer-sew-integrazioni` | B, C, M | `select.query.ups`, `.ram`, `.pae` | Ogni pochi minuti, con la cadenza attuale del ciclo `clicon_sew_fil` |
| `producer-sew-integrazioni-pac` | N | `select.query.pac` | Una volta al giorno dalle 05:00. La finestra 05:00-07:00 non serve più: il watermark recupera i giorni saltati |

Esempio per la prima istanza:

```xml
<entry key="kafka.topic">preadvising.pre-enrichment</entry>
<entry key="kafka.client-id">producer-sew-integrazioni</entry>
<entry key="batch.size">500</entry>
<entry key="update.enabled">false</entry>
<entry key="watermark.upsert.enabled">true</entry>
<entry key="producer.send.enabled">true</entry>

<entry key="select.query.ups">SELECT FIRST ? ... (§4.1)</entry>
<entry key="select.query.ups.table">INT_UPS_BZ0_ARCH</entry>
<entry key="select.query.ram">SELECT FIRST ? ... (§4.2)</entry>
<entry key="select.query.ram.table">INT_CCO_ANAGRAFICA</entry>
<entry key="select.query.pae">SELECT FIRST ? * FROM ( ... ) (§4.3)</entry>
<entry key="select.query.pae.table">INT_STAMPA_LDV_PA</entry>
<entry key="select.query.pae.blocco-cliente">true</entry>
```

Le classi del watermark hanno il prefisso `INT_`. Così non si confondono con eventuali altre istanze e non attivano i
casi speciali che il DAO riserva a `SEW_SPEDIZIONI_WORK` e `CLI_DATI_STAMPA_TF`.

**Watermark iniziale:** se la riga manca, il producer la crea con l'ora corrente. Al passaggio (§10) le quattro righe
vanno quindi inserite a mano, con l'istante dal quale le procedure smettono di girare.

### 3.4 Messaggio prodotto (valori fissi per tutte le fonti)

| Campo del tracciato | Valore |
|---|---|
| `canale` | `SDA_INT` |
| `id_canale` | `UPS`, `RAM`, `PAE` o `PAC` |
| `flag_autoproduttore` | `S` (default del producer; il consumer integrazioni non lo usa) |
| `id_preadvising` | UUID; è anche l'header `traceId` |
| `id_file` | assente (header `fileId` vuoto) |
| `spedizione.flag_stampa_ldv` | `N` |
| `spedizione.flag_attivazione_ritiro` | `N` |
| `consegna.contactless` | `N` |
| `collo.articolo` | un articolo vuoto (comportamento attuale del producer) |

Importi in **euro** e peso in **kg**, come su `pre-enrichment` per i canali SDA. `SDA_INT` va aggiunto a
`UNITA_PESO_CANALI_KG` del validatore (§5). Vedi `contesto/pesi-importi.md` e PA-9.

### 3.5 Blocco cliente prima dell'invio (P-6)

Si applica alle fonti con il cliente pagante in `id_anagrafico_cen`. È attivo per M, come nella procedura (r.670-710).
N ha il cliente, ma la sua procedura non faceva il controllo: si può attivare con la stessa proprietà, se si decide
così. B e C non hanno cliente.

**Controllo**, per ogni riga e prima della mappatura nel messaggio:

```sql
SELECT FIRST 1 'x' FROM cen_blocchi_cliente_attivi
 WHERE id_anagrafico = ? AND data_a IS NULL AND id_livello = '001'
```

La procedura considerava bloccato il cliente anche con un blocco sulla vendita della LDV: `cen_vendite_blocchi` con
`id_vendita = CENV_id_vendita` e `data_a` vuota. Quel controllo richiede `id_vendita` da `db_CercaVendita`, quindi si
aggiunge solo se è attivo l'arricchimento `vendita` (P-3).

Il risultato si tiene in cache per `id_anagrafico` durante l'esecuzione, come la cache CCR esistente. Un errore non va
in cache: si ritenta al record successivo.

**Se il cliente è in blocco**, il messaggio parte comunque, così i palmari sanno che non va consegnata, con gli stessi
valori della procedura:

| Campo | Valore |
|---|---|
| `mittente.indirizzo`, `mittente.localita` | `CLIENTE IN BLOCCO SERVIZIO` |
| `mittente.referente`, `cap`, `provincia`, `codice_nazione`, `telefono`, `cellulare`, `email`, `note1`, `note2` | vuoti |
| `destinatario.indirizzo`, `destinatario.localita` | `CLIENTE IN BLOCCO SERVIZIO` |
| `destinatario.referente`, `cap`, `provincia`, `codice_nazione`, `telefono`, `fax`, `cellulare`, `email`, `note1`, `note2` | vuoti |
| `consegna.note` | `NON CONSEGNABILE, AFFIDARE LA SPEDIZIONE AL PERSONALE DI UPA`, senza prefisso CCR (la procedura lo sovrascriveva) |
| `consegna.codice_servizio_accessorio` | `BLS` (verso SEW; in `ana` la procedura lo riportava a null) |

Le ragioni sociali di mittente e destinatario restano, come nella procedura.

**Evento 81:** la procedura scriveva anche `ft_evento` (stato 81, origine `SE`) se non c'era già. La proposta è che lo
scriva il producer, con la stessa guardia `NOT EXISTS` e solo dopo l'invio riuscito del messaggio:

```sql
-- 1) controllo
SELECT FIRST 1 'x' FROM ft_evento WHERE lettera_di_vettura = ? AND id_stato = 81
-- 2) solo se il controllo non trova righe (stessi valori della procedura, r.708)
INSERT INTO ft_evento VALUES (0, 81, ?, CURRENT, 'SE', '')
```

Da confermare (PA-8 bis): l'evento va bene sulla LDV madre e su ogni sticker. Oggi la procedura lo scriveva sulla LDV del
ciclo, che con gli sticker era l'ultimo sticker.

**Problema da gestire con l'indirizzo vuoto:** con CAP e località sostituiti, la normalizzazione e `cliRecgiro` del
consumer non trovano filiale e giro. È lo stesso effetto della procedura, ma va verificato che la catena non scarti il
messaggio (T-11).

---

## 4. Le quattro SELECT

Le SELECT sono scritte per il producer: alias del ResultSet = nomi riconosciuti da `QueriesManagerDao`, `${data_ins}`
senza apici (li mette il producer), `?` = `batch.size`.

Su tutte le fonti si applicano queste regole:
- la colonna usata come watermark si espone come `data_ins`;
- il limite `<= CURRENT - 1 UNITS MINUTE` evita di leggere righe ancora in inserimento nello stesso secondo;
- ogni SELECT espone `'SDA_INT' AS canale` (letto dal producer con P-5) accanto a `id_canale`;
- maiuscolo e `` ` `` → `'` si replicano come facevano le procedure;
- `db_pul_*` non si replica (§1.2).

### 4.1 B – UPS con destinazione Italia (`id_canale = UPS`)

```sql
SELECT FIRST ?
       'SDA_INT'                                                AS canale,
       'UPS'                                                    AS id_canale,
       TRIM(a.z_label)                                          AS id_ldv,
       CASE WHEN NVL(TRIM(a.shipment_package_ccl_quantity),'') IN ('','0','1')
            THEN '' ELSE NVL(TRIM(a.z_label_iniziale),'') END   AS id_ldv_madre,
       CASE WHEN NVL(TRIM(a.z_label_iniziale),'') <> ''
            THEN '441' ELSE '328' END                           AS id_prodotto,
       'UPS'                                                    AS cod_servizio,
       CASE WHEN NVL(TRIM(a.shipment_package_ccl_quantity),'') IN ('','0')
            THEN '1' ELSE TRIM(a.shipment_package_ccl_quantity) END AS numero_colli,
       a.data_ins                                               AS data_ins,
       -- contrassegno (euro)
       CASE WHEN NVL(TRIM(b.id_mod_pagamento),'') = ''
             AND (SUBSTR(NVL(a.shipment_description_text,''),1,3) = 'C -' OR NVL(b.eur,0) > 0)
            THEN 'VAR' ELSE NVL(TRIM(b.id_mod_pagamento),'') END AS cod_tipo_pagamento,
       CASE WHEN NVL(b.eur,0) > 0 THEN 'S' ELSE 'N' END         AS flag_contr,
       CASE WHEN NVL(b.eur,0) > 0 THEN b.eur END                AS importo_contrass,
       'N'                                                      AS is_ass_percentuale,
       -- mittente
       UPPER(REPLACE(TRIM(a.shipper_name),'`',''''))            AS mitt_intestatario,
       UPPER(REPLACE(TRIM(NVL(a.address_line_1,''))||' '||TRIM(NVL(a.address_line_2,''))
             ||' '||TRIM(NVL(a.address_line_3,'')),'`',''''))   AS mitt_indirizzo,
       UPPER(TRIM(a.postal_code))                               AS mitt_cap,
       UPPER(REPLACE(TRIM(a.city),'`',''''))                    AS mitt_citta,
       UPPER(REPLACE(TRIM(a.state_code),'XX',''))               AS mitt_provincia,
       -- destinatario
       UPPER(REPLACE(TRIM(a.consignee_name),'`',''''))          AS dest_intestatario,
       UPPER(REPLACE(TRIM(NVL(a.consignee_address_line1,''))||' '||TRIM(NVL(a.consignee_address_line2,''))
             ||' '||TRIM(NVL(a.consignee_address_line3,'')),'`','''')) AS dest_indirizzo,
       UPPER(TRIM(a.consignee_postal_code))                     AS dest_cap,
       UPPER(REPLACE(TRIM(a.consignee_city),'`',''''))          AS dest_citta,
       UPPER(REPLACE(TRIM(NVL(a.consignee_state_code,'')),'XX','')) AS dest_provincia,
       'IT'                                                     AS dest_nazione,
       ''                                                       AS note
FROM ups_bz0_arch a
LEFT OUTER JOIN cco_ups_carica_lista_arch b ON b.num_tracking = a.z_label
WHERE a.data_ins >  ${data_ins}
  AND a.data_ins <= CURRENT - 1 UNITS MINUTE
  AND a.shipment_destination_country_code = 'IT'
  AND NOT ( LENGTH(TRIM(a.z_label)) = 11
            AND TRIM(a.z_label) NOT MATCHES '[A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' )
ORDER BY a.data_ins
```

**Note:**
- **`id_ldv` = `z_label`.** La procedura calcola anche una LDV SDA "intermedia" (`genera_ldv_sda_da_ldv_ups`), che
  usa solo per `db_CercaVendita`, per `id_ldv_ups` e per la tabella SEW. L'LDV finale è sempre `z_label`
  (r.1044-1052).
- **Filtro delle LDV a 11 caratteri malformate**: è lo scarto del 16/08/2023 (r.567-573).
- **Contrassegno**: stessa regola della procedura (r.1019-1025, 1077-1086).
  - `flag_contr` è nuovo: la procedura non lo scriveva in `ana`.
  - Con importo 0 il contrassegno resta null.
- **Volutamente diverso dalla procedura:**
  - `country_code` non finisce più in `dest_telefono`: nella procedura era un errore di allineamento della INTO,
    r.481 → r.533;
  - `dest_provincia` vuota resta vuota (la procedura metteva `'IT'`, r.626);
  - `dest_nazione` è sempre `IT` (nella procedura dipendeva dal record precedente).
- **Join con `cco_ups_carica_lista_arch`**: se ci sono più righe per lo stesso `num_tracking`, la join moltiplica il
  record. La seconda copia viene scartata come `099`. Da verificare sui dati (PA-13).
- **Variazioni del contrassegno (`V07`)**: escluse, vedi PA-7.

### 4.2 C – Ritorno amministrativo (`id_canale = RAM`)

```sql
SELECT FIRST ?
       'SDA_INT'                                     AS canale,
       'RAM'                                         AS id_canale,
       a.id_ldv_pa                                   AS id_ldv,
       'RITORNO AMMINISTRATIVO'                      AS cod_servizio,
       '1'                                           AS numero_colli,
       a.data_stampa                                 AS data_ins,
       ''                                            AS cod_tipo_pagamento,
       'N'                                           AS is_ass_percentuale,
       -- mittente: la filiale che ha incassato
       'FILIALE DI ' || TRIM(UPPER(c.nome_fil))      AS mitt_intestatario,
       'FILIALE DI ' || TRIM(UPPER(c.nome_fil))      AS mitt_referente,
       TRIM(UPPER(c.dett_indirizzo))                 AS mitt_indirizzo,
       TRIM(c.cap)                                   AS mitt_cap,
       TRIM(UPPER(c.localita))                       AS mitt_citta,
       REPLACE(TRIM(UPPER(c.prov)),'XX','')          AS mitt_provincia,
       'IT'                                          AS mitt_nazione,
       -- destinatario: il cliente a cui torna l'incasso
       UPPER(REPLACE(TRIM(a.ragione_sociale),'`',''''))  AS dest_intestatario,
       UPPER(REPLACE(TRIM(a.ragione_sociale),'`',''''))  AS dest_referente,
       UPPER(REPLACE(TRIM(a.indirizzo),'`',''''))        AS dest_indirizzo,
       TRIM(a.cap)                                   AS dest_cap,
       UPPER(REPLACE(TRIM(a.localita),'`',''''))     AS dest_citta,
       CASE WHEN LENGTH(REPLACE(UPPER(TRIM(a.provincia)),'XX','')) > 2 THEN ''
            ELSE REPLACE(UPPER(TRIM(a.provincia)),'XX','') END AS dest_provincia,
       'IT'                                          AS dest_nazione,
       ''                                            AS note
FROM cco_anagrafica a
JOIN cco_incassato b ON b.id_incassato = a.id_incassato
JOIN net_filiali  c ON c.cod_fil      = b.id_filiale
WHERE a.data_stampa >  ${data_ins}
  AND a.data_stampa <= CURRENT - 1 UNITS MINUTE
  AND a.id_ldv_pa IS NOT NULL
  AND a.ROWID = ( SELECT MIN(a2.ROWID) FROM cco_anagrafica a2
                   WHERE a2.id_ldv_pa  = a.id_ldv_pa
                     AND a2.data_stampa > ${data_ins} )
ORDER BY a.data_stampa
```

**Note:**
- **Più righe per lo stesso `id_ldv_pa`.** Per un `id_ldv_pa` possono esistere più righe in `cco_anagrafica`, una per
  ogni LDV originale con contrassegno incassato.
  - La sottoquery su `ROWID` prende una sola riga per LDV di ritorno e sostituisce il `FIRST 1` senza ordinamento
    della procedura (r.465).
  - Il producer sostituisce tutte le occorrenze di `${data_ins}`, quindi anche quella nella sottoquery.
  - Se `cco_anagrafica` è frammentata, `ROWID` non c'è e va usata la chiave di riga reale (PA-15).
- **Riga aggiunta più tardi:** se arriva una nuova riga per un `id_ldv_pa` già inviato, il messaggio parte di nuovo e
  il validatore lo scarta come `099`. È corretto: un messaggio per LDV.
- **LDV originale (`id_ldv_ctr`)**: la procedura non la porta, e nemmeno questa SELECT (PA-6).
- **Prodotto, postazione, contratto**: nella procedura vengono da `Db_Id_Prodotto` e `db_CercaVendita`, vedi PA-4.

### 4.3 M – Porto assegnato stampato da ERMES (`id_canale = PAE`)

```sql
SELECT FIRST ? * FROM (
  SELECT 'SDA_INT'                                   AS canale,
         'PAE'                                       AS id_canale,
         a.ldv                                       AS id_ldv,
         ''                                          AS id_ldv_madre,
         a.data_ins_dati                             AS data_ins,
         'PORTO ASSEGNATO'                           AS cod_servizio,
         CASE WHEN NVL(a.numero_colli,0) = 0 THEN 1 ELSE a.numero_colli END AS numero_colli,
         NVL(a.peso,0)                               AS peso_colli,
         ''                                          AS cod_tipo_pagamento,
         'N'                                         AS is_ass_percentuale,
         -- cliente pagante (ritiri.id_cliente_pa -> clienti -> cen_anagrafica)
         d.id_anagrafico                             AS id_anagrafico_cen,
         CASE WHEN LENGTH(TRIM(d.partita_iva))    = 11 THEN TRIM(d.partita_iva)    ELSE '' END AS partita_iva,
         CASE WHEN LENGTH(TRIM(d.codice_fiscale)) = 16 THEN TRIM(d.codice_fiscale) ELSE '' END AS codice_fiscale,
         -- mittente
         UPPER(REPLACE(TRIM(a.ragione_sociale_mitt),'`',''''))  AS mitt_intestatario,
         UPPER(REPLACE(TRIM(a.ragione_sociale_mitt),'`',''''))  AS mitt_referente,
         UPPER(REPLACE(TRIM(a.tipo_via_mitt)||' '||TRIM(a.indirizzo_mitt)||' '||TRIM(a.civico_mitt),'`','''')) AS mitt_indirizzo,
         TRIM(SUBSTR(a.cap_mitt,1,5))                AS mitt_cap,
         UPPER(REPLACE(TRIM(a.localita_mitt),'`',''''))         AS mitt_citta,
         UPPER(REPLACE(TRIM(a.provincia_mitt),'XX',''))         AS mitt_provincia,
         'IT'                                        AS mitt_nazione,
         -- destinatario
         UPPER(REPLACE(TRIM(a.ragione_sociale_dest),'`',''''))  AS dest_intestatario,
         UPPER(REPLACE(TRIM(a.ragione_sociale_dest),'`',''''))  AS dest_referente,
         UPPER(REPLACE(TRIM(a.tipo_via_dest)||' '||TRIM(a.indirizzo_dest)||' '||TRIM(a.civico_dest),'`','''')) AS dest_indirizzo,
         TRIM(SUBSTR(a.cap_dest,1,5))                AS dest_cap,
         UPPER(REPLACE(TRIM(a.localita_dest),'`',''''))         AS dest_citta,
         CASE WHEN LENGTH(REPLACE(TRIM(a.provincia_dest),'XX','')) > 2 THEN ''
              ELSE UPPER(REPLACE(TRIM(a.provincia_dest),'XX','')) END AS dest_provincia,
         'IT'                                        AS dest_nazione,
         ''                                          AS note
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
  WHERE a.data_ins_dati >  ${data_ins}
    AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
    AND NVL(TRIM(a.id_ritiro),'') <> ''
    AND isnumber(TRIM(a.id_ritiro)) = 0

  UNION ALL

  -- sticker: stesse espressioni del ramo sopra, cambiano solo id_ldv e id_ldv_madre
  SELECT 'SDA_INT', 'PAE', s.sticker, a.ldv, a.data_ins_dati, ...
  FROM stampa_ldv_pa a
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
  WHERE <stessi filtri del ramo sopra>
) t
ORDER BY data_ins
```

**Note:**
- **`isnumber`** è la UDF del DB. Restituisce 0 quando la stringa **è** numerica (r.462, 1104-1110), quindi passano
  solo gli id ritiro numerici, come oggi.
- **Prefisso `CCR - `**: lo aggiunge il producer da `id_anagrafico_cen` (§3.1).
- **Sticker come eventi separati** (DP-8): un messaggio per la madre e uno per ogni sticker, con `id_ldv_madre`. Così
  si comportava la tabella SEW. In `ana` la procedura scriveva solo l'ultimo sticker al posto della madre
  (r.817-828, anomalia).
- **Ciclo interno della procedura**: rilegge tutte le LDV del ritiro senza filtro di data (r.568). La SELECT non lo
  replica: lavora riga per riga, con il watermark.
- **Cliente in blocco**: non è nella SELECT. Lo controlla il producer prima dell'invio (P-6, §3.5), con
  `select.query.pae.blocco-cliente=true`.
- **`id_cliente`**: non è esposto. La procedura scriveva `''`. Se serve, la scelta è fra `b.id_cliente_pa` e
  `c.codice_cliente` (PA-17).

### 4.4 N – LDV cartacee in porto assegnato (`id_canale = PAC`)

```sql
SELECT 'SDA_INT'                                      AS canale,
       'PAC'                                          AS id_canale,
       sp.lettera_di_vettura                          AS id_ldv,
       r.data_ritiro                                  AS data_ins,
       'PORTO ASSEGNATO'                              AS cod_servizio,
       CASE WHEN NVL(sp.numero_totale_colli,0) <= 0 THEN 1
            ELSE sp.numero_totale_colli END           AS numero_colli,
       NVL(sp.peso,0)                                 AS peso_colli,
       ''                                             AS cod_tipo_pagamento,
       'N'                                            AS is_ass_percentuale,
       -- cliente pagante: destinatario se trovato, altrimenti mittente
       NVL(da.id_anagrafico, ma.id_anagrafico)        AS id_anagrafico_cen,
       CASE WHEN LENGTH(TRIM(NVL(da.partita_iva, ma.partita_iva))) = 11
            THEN TRIM(NVL(da.partita_iva, ma.partita_iva)) ELSE '' END       AS partita_iva,
       CASE WHEN LENGTH(TRIM(NVL(da.codice_fiscale, ma.codice_fiscale))) = 16
            THEN TRIM(NVL(da.codice_fiscale, ma.codice_fiscale)) ELSE '' END AS codice_fiscale,
       -- mittente: cliente dell'indirizzo del ritiro (r.id_indirizzo)
       UPPER(TRIM(mc.ragione_sociale))                AS mitt_intestatario,
       UPPER(TRIM(mc.ragione_sociale))                AS mitt_referente,
       UPPER(TRIM(mv.descrizione)||' '||TRIM(ms.indirizzo)||' '||TRIM(mi.numero)) AS mitt_indirizzo,
       TRIM(SUBSTR(ms.cap,5,5))                       AS mitt_cap,
       UPPER(TRIM(ms.localita))                       AS mitt_citta,
       UPPER(REPLACE(TRIM(ms.provincia),'XX',''))     AS mitt_provincia,
       'IT'                                           AS mitt_nazione,
       -- destinatario: cliente dell'indirizzo pagante (r.id_indirizzo_p)
       UPPER(TRIM(dc.ragione_sociale))                AS dest_intestatario,
       UPPER(TRIM(dc.ragione_sociale))                AS dest_referente,
       UPPER(TRIM(dv.descrizione)||' '||TRIM(ds.indirizzo)||' '||TRIM(di.numero)) AS dest_indirizzo,
       TRIM(SUBSTR(ds.cap,5,5))                       AS dest_cap,
       UPPER(TRIM(ds.localita))                       AS dest_citta,
       CASE WHEN LENGTH(REPLACE(TRIM(ds.provincia),'XX','')) > 2 THEN ''
            ELSE UPPER(REPLACE(TRIM(ds.provincia),'XX','')) END AS dest_provincia,
       'IT'                                           AS dest_nazione,
       ''                                             AS note
FROM ritiri r
JOIN spedizioni sp ON sp.id_ritiro = r.id_ritiro_ch
LEFT OUTER JOIN ( indirizzi mi
                  JOIN strade ms         ON ms.id_strada      = mi.id_strada
                  JOIN tipi_via mv       ON mv.id_tipo_via    = ms.id_tipo_via
                  JOIN clienti mc        ON mc.id_cliente     = mi.id_cliente
                  JOIN cen_anagrafica ma ON ma.codice_cliente = mc.codice_cliente )
             ON mi.id_indirizzo = r.id_indirizzo
LEFT OUTER JOIN ( indirizzi di
                  JOIN strade ds         ON ds.id_strada      = di.id_strada
                  JOIN tipi_via dv       ON dv.id_tipo_via    = ds.id_tipo_via
                  JOIN clienti dc        ON dc.id_cliente     = di.id_cliente
                  JOIN cen_anagrafica da ON da.codice_cliente = dc.codice_cliente )
             ON di.id_indirizzo = r.id_indirizzo_p
WHERE EXTEND(r.data_ritiro, YEAR TO SECOND) > ${data_ins}
  AND r.data_ritiro <= TODAY - 1 UNITS DAY
  AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
  AND r.id_status   = '100'
  AND r.flag_attivo = 'S'
  AND sp.lettera_di_vettura LIKE 'C%'
ORDER BY r.data_ritiro
```

**Note:**
- **Niente `FIRST`.** Tutte le righe di un giorno hanno lo stesso `data_ritiro`. Con un limite, le righe oltre il lotto
  si perderebbero anche con la correzione P-2, perché il pari merito copre l'intero giorno. I volumi giornalieri vanno
  verificati (PA-10).
- **Watermark** = ultimo giorno elaborato (mezzanotte). Il giro del giorno D prende D-1 e anche i giorni saltati.
- **Ritiro che passa in `id_status = '100'` dopo il giro**: viene perso, come oggi. Rimedio possibile in PA-10.
- **`EXTEND`** rende il confronto valido sia se `data_ritiro` è `DATE` sia se è `DATETIME` (PA-16).
- **CAP**: `SUBSTR(cap,5,5)` presuppone il prefisso di 4 caratteri di `strade.cap`, come la procedura (PA-16).
- **`cen_anagrafica`**: se non è univoca per `codice_cliente`, le LEFT JOIN moltiplicano le righe. Le copie verrebbero
  scartate come `099`.

---

## 5. Validatore (`ce-dichiarato-validatore`)

Il flusso TFI (`TfiFlussoHandler`) si sceglie in `CanaleFlussoResolver.resolve`. Oggi ci arrivano gli `id_canale`
elencati in `ID_CANALI` (`TFI`, `TWS`, `BNC`) e i canali `MYSDA`, `SDA_WS`, `INVIO_WEB`. Per ogni messaggio fa
quattro cose:
- controlla che l'LDV ci sia (errore `098`);
- controlla i duplicati (errore `099`);
- emette l'evento `PREAD_EMESSO`;
- passa il record come valido senza regole Drools.

| Modifica | Dove |
|---|---|
| `SDA_INT` instradato sul flusso TFI, come `MYSDA`. Proposta: portare i canali TFI in configurazione (`config.canali-tfi`, env `CANALI_TFI`, default `MYSDA,SDA_WS,INVIO_WEB,SDA_INT`) invece di aggiungere un'altra costante nel codice | `CanaleFlussoResolver.resolve` r.38-42; `application.yaml`; values `.helm`, `deploy-svil`, `deploy-coll` |
| Aggiungere `SDA_INT` a `UNITA_PESO_CANALI_KG`. Senza, `peso_grammi` non viene valorizzato | `application.yaml` (`unita-peso.canali-kg`), values |
| `aggregateType`: il default è già `ldv` e va bene. Per chiarezza si può aggiungere il `case "SDA_INT" -> "ldv"` | `FlussoHandler.resolveAggregateType`, `MacchinaStatiService` |

Gli `id_canale` (`UPS`, `RAM`, `PAE`, `PAC`) **non** vanno in `ID_CANALI`: basta il canale.

La regola "Canale non valido" di `dominio-rules.drl` non si applica, perché il flusso TFI non esegue regole.

## 6. `ce-dichiarato-ldv`, orchestratore e monitoraggio

| Servizio | Modifica | Dove |
|---|---|---|
| `ce-event-handler-monitoring` | `MONITORING_FILTRO_CANALE_ALLOWED` += `SDA_INT`, altrimenti gli eventi di queste fonti non compaiono nel monitoraggio | values `.helm`, svil, coll; default in `application.yaml` r.52 |
| `ce-dichiarato-ldv` | Aggiungere `SDA_INT` a `isPreadvisingPortali`, accanto a `MYSDA`, `SDA_WS`, `INVIO_WEB` (oggi costanti nel codice). Così l'LDV fornita segue `processEventoSemplificato` | `kafka/consumer/KafkaConsumer.java` r.36-39, 233-240 |
| `ce-dichiarato-ldv` | `CANALI_TFI` += `SDA_INT` (tag delle metriche) | `util/TraceUtil.java` r.417 |
| orchestratore | Passi del canale: `azioni.mappings.SDA_INT` con `check-ldv` e `normalizzazione`, come IS | `application.yaml` r.65-99 |
| orchestratore | `CANALI_TFI` += `SDA_INT` (tag delle metriche) | `OrchestratoreService.java` r.825 |

Sul percorso semplificato restano due verifiche:
- che accetti anche LDV non SDA, cioè le `z_label` UPS (PA-12);
- `verificaMulticollo` gira solo per `IS` (`OrchestratoreService` r.161). Con gli sticker inviati come eventi separati
  (DP-8) non serve, ma va confermato in T-7 che madre e sticker arrivino indipendenti.

`isSda(canale)` dell'orchestratore (r.883, `IS` o `IF`) va controllato nei punti in cui è usato: se un comportamento
lì deve valere anche per `SDA_INT`, il canale va aggiunto.

## 7. Smistatore (`ce-dichiarato-smistatore`)

### 7.1 Instradamento

In `SmistatoreConsumerService.processEvento` il controllo del canale di integrazione va **prima** di `isCaneleSda`,
perché `SDA_INT` entra anche in `CANALI_SDA` (§7.4):

```java
// Canali di integrazione (dichiarato non standard) -> topic dedicato
@Value("${smistatore.canali.sda-integrazioni:SDA_INT}")
private Set<String> canaliSdaIntegrazioni;

if (isCanalePoste(dto.getCanale())) {
    azione = "poste"; ...
} else if (isCanaleSdaIntegrazioni(dto.getCanale())) {
    azione = "sda-integrazioni";
    incrementaSmistamento("kafka_message_total_sda_integrazioni",
        "Numero totale di messaggi da inviare al topic delle integrazioni SDA",
        TraceUtil.TOPIC_PREADVISING_SDA_INTEGRAZIONI, dto);
} else if (isCaneleSda(dto.getCanale())) {
    azione = "sda"; ...
}
```

### 7.2 Configurazione

| Dove | Voce |
|---|---|
| `application.yaml`, `application-prod.yaml` | `routing.azioni.mappings.sda-integrazioni.topic: ${KAFKA_TOPIC_OUTPUT_SDA_INTEGRAZIONI:smistato-sda-integrazioni}`; `smistatore.canali.sda-integrazioni: ${CANALI_SDA_INTEGRAZIONI:SDA_INT}`; `SDA_INT` aggiunto al default di `smistatore.canali.sda` |
| values `.helm`, `deploy-svil`, `deploy-coll`, `deploy-config/values_TEMPLATE.yaml` | `KAFKA_TOPIC_OUTPUT_SDA_INTEGRAZIONI: 'preadvising.completed.sda.integrazioni'`; `CANALI_SDA_INTEGRAZIONI: 'SDA_INT'`; `CANALI_SDA` += `SDA_INT`. **`CANALI_BS_PALMARI` resta senza `SDA_INT`** |
| `SmistatoreConsumerService`, `PalmariMapperService` | `SDA_INT` nei default dei `@Value` di `smistatore.canali.sda` e nella `List.of` di `PalmariMapperService` r.40 |
| `TraceUtil` | `TOPIC_PREADVISING_SDA_INTEGRAZIONI = "preadvising.completed.sda.integrazioni"`; `CANALI_TFI` += `SDA_INT` (tag delle metriche) |
| `inviaErmes` | Durata di pubblicazione: `business_timer_publish_sda_integrazioni_duration_seconds` |

### 7.3 Nuovo topic

`preadvising.completed.sda.integrazioni`. Partizioni e retention come `preadvising.completed.sda`. La creazione va
richiesta all'infrastruttura Kafka per svil, collaudo e produzione. Il nome è una proposta (§13.1).

### 7.4 Palmari

Il ramo palmari (`palmariMapperService.mapFrom` + `inviaEventoPalmari`) parte per ogni canale non escluso da
`CANALI_ESCLUSI_PALMARI`, quindi anche per `SDA_INT`. È il sostituto di `ana_ldv_online_out_tot`.

- **Topic reale.** `SDA_INT` non va in `CANALI_BS_PALMARI`, quindi le tracce vanno sul topic dei palmari reali dal
  primo giorno. È il motivo del canale dedicato (DP-1): IS invece resta sulla business simulation finché non si
  decide altrimenti.
- **Mappatura SDA.** `SDA_INT` va in `CANALI_SDA`, perché `PalmariMapperService.isSda` usa quella lista per tre cose:
  - mappare prodotto e servizio come per i canali SDA (`barcode_servizio`, `id_prodotto` da `codice_prodotto_aptus`,
    `id_servizio` da `codice_prodotto`);
  - normalizzare le note;
  - usare come note palmari le note di consegna. Serve per `CCR - ` e per la nota del cliente in blocco.

  L'instradamento verso `completed.sda` non scatta, perché il controllo di §7.1 viene prima.

## 8. Consumer (`consumer-sew_sped`, istanza integrazioni)

### 8.1 Configurazione della nuova istanza

```xml
<entry key="kafka.topic">preadvising.completed.sda.integrazioni</entry>
<entry key="kafka.tabella">sew_spedizioni_integrazioni</entry>
<entry key="kafka.group-id">consumer-sew-sped-integrazioni</entry>
<entry key="kafka.client-id">consumer-sew-sped-integrazioni</entry>
```

Il resto della configurazione (retry, cache delle filiali, pool) è come nell'istanza attuale.

### 8.2 Modifiche al codice

| # | Modifica | Dove |
|---|---|---|
| C-1 | In testa a `processRecord`: se `tabella` è `sew_spedizioni_integrazioni`, chiamare `queryManager.insertSewSpedizioni(conn, dto, tabella)` e uscire. Non va mai nei rami `gestisciAutoproduttore` o `gestisciNonAutoproduttore`, che lavorano su work, `cli_dati_stampa_tf` e `sew_spedizioni`, e non chiama `inserTempRitiri` | `App.processRecord` |
| C-2 | In `insertSewSpedizioni`: ramo `query.equals("sew_spedizioni_integrazioni")` → `AppConstants.queryInsertSewSpedizioniIntegrazioni` | `QueriesManagerDao.insertSewSpedizioni` r.108-115 |
| C-3 | Per la tabella integrazioni va saltata la deviazione `BsClientCache`, che oggi porta il cliente BS su `sew_spedizioni_work` | `QueriesManagerDao.insertSewSpedizioni` r.117-123 |
| C-4 | Nuova costante `queryInsertSewSpedizioniIntegrazioni`: le stesse 91 colonne di `queryInsertSewSpedizioni`, più `id_preadvising` (parametro 92, valorizzato solo per questa tabella). `data_ins_integr` e `flag_trasmesso_sew` prendono i default del DDL | `AppConstants` |
| C-5 | Null-guard su `getContrassegno()` (parametro 11, oggi NPE se il blocco manca) | `QueriesManagerDao.insertSewSpedizioni` |
| C-6 | Chiave duplicata su `id_ldv` (indice unico) → record saltato con log, senza retry. Va verificato che il percorso usi `isDuplicateKeyException` come gli altri insert | `QueriesManagerDao` r.1238 |

Il consumer riusa così, senza copie, tutta la logica attuale:
- multicollo (parametri 84 e 85);
- giro e filiale da `cliRecgiro` sui dati normalizzati;
- provincia del mittente;
- pulizia dei testi;
- commit a lotti con savepoint.

Il valore di `id_canale` nell'insert va verificato: deve arrivare da `dto.getId_canale()`, perché è l'unico modo per
distinguere la fonte nella tabella.

### 8.3 Vincoli che il producer rispetta

`insertSewSpedizioni` scarta in silenzio un messaggio senza collo, destinatario, consegna o mittente. Va inoltre in NPE
se manca il contrassegno, finché C-5 non è fatta. Per questo ogni SELECT del §4 espone `note` (consegna) e
`cod_tipo_pagamento` (contrassegno).

---

## 9. Tabella `sew_spedizioni_integrazioni`

Le colonne sono le stesse di `sew_spedizioni`, con gli stessi nomi e tipi, così la tabella si può leggere o copiare a
valle senza trascodifiche. A queste si aggiungono le colonne tecniche del flusso.

I tipi vengono dalle variabili `SEW_S_*` di `ce-db-sync/sql/procedure/cli_allinea_stampa_tf_prod.sql`, che rispecchiano
`sew_spedizioni`. Prima del rilascio vanno riallineati con `dbschema -t sew_spedizioni` (PA-14).

```sql
CREATE TABLE sew_spedizioni_integrazioni (
    -- colonne tecniche del flusso
    progressivo            SERIAL NOT NULL,
    id_preadvising         VARCHAR(36),
    data_ins_integr        DATETIME YEAR TO SECOND DEFAULT CURRENT YEAR TO SECOND NOT NULL,
    flag_trasmesso_sew     CHAR(1) DEFAULT 'N' NOT NULL,
    data_trasmesso_sew     DATETIME YEAR TO SECOND,

    -- colonne di sew_spedizioni (stesso ordine della insert del consumer)
    barcode_servizio       CHAR(3),
    casellapostale_cliente VARCHAR(11),
    cc_poste_cliente       CHAR(12),
    cod_accessorio_ttc     CHAR(3),
    cod_associazione       VARCHAR(30),
    cod_bc_cliente         CHAR(3),
    cod_giro               CHAR(3),
    cod_ind_dest           VARCHAR(20),
    cod_rif_collo          VARCHAR(25),
    cod_servizio           VARCHAR(30),
    cod_tipo_pagamento     CHAR(3),
    cod_uff_frazionario    VARCHAR(11),
    contenuto              VARCHAR(50),
    data_emissione         DATETIME YEAR TO SECOND,
    data_ins               DATETIME YEAR TO SECOND,
    descrizione_ttc        VARCHAR(255),
    dest_cap               VARCHAR(10),
    dest_cellulare         VARCHAR(20),
    dest_citta             VARCHAR(50),
    dest_email             VARCHAR(50),
    dest_fax               VARCHAR(20),
    dest_id                CHAR(16),
    dest_id_fisc           VARCHAR(25),
    dest_indirizzo         VARCHAR(255),
    dest_info1             VARCHAR(50),
    dest_info2             VARCHAR(50),
    dest_intestatario      VARCHAR(80),
    dest_nazione           VARCHAR(3),
    dest_provincia         VARCHAR(25),
    dest_referente         VARCHAR(50),
    dest_telefono          VARCHAR(15),
    dest_vicino            VARCHAR(80),
    dettaglio_bs           CHAR(6),
    dim_h                  DECIMAL(5,2),
    dim_l                  DECIMAL(5,2),
    dim_w                  DECIMAL(5,2),
    flag_contr             CHAR(1),
    flag_pread_new         VARCHAR(1),
    id_acc_base            VARCHAR(4),
    id_aggregazione        CHAR(10),
    id_anagrafico          CHAR(16),
    id_anagrafico_cen      VARCHAR(21),
    id_canale              VARCHAR(3),
    id_centro_costo        CHAR(16),
    id_centro_costo_cen    VARCHAR(21),
    id_cliente             VARCHAR(12),
    id_cons                CHAR(2),
    id_fil_dest            CHAR(2),
    id_filiale             CHAR(2),
    id_gruppo              CHAR(16),
    id_ldv                 VARCHAR(30) NOT NULL,
    id_ldv_madre           VARCHAR(30),
    id_postazione          VARCHAR(21),
    id_prodotto            CHAR(3),
    id_servizio            CHAR(3),
    id_sotto_acc           VARCHAR(4),
    id_tipo_fornitura      CHAR(4),
    id_tipo_imballo        CHAR(2),
    id_tipo_spedizione     VARCHAR(2),
    id_utente              INTEGER,
    importo_ass            DECIMAL(8,3),
    importo_contrass       DECIMAL(8,3),
    invoice_number         VARCHAR(20),
    is_ass_percentuale     CHAR(1),
    ldv_partner_master     VARCHAR(30),
    mancata_consegna       VARCHAR(1),
    mitt_cap               VARCHAR(10),
    mitt_cellulare         VARCHAR(20),
    mitt_citta             VARCHAR(50),
    mitt_email             VARCHAR(50),
    mitt_fax               VARCHAR(20),
    mitt_id                CHAR(16),
    mitt_indirizzo         VARCHAR(255),
    mitt_info1             VARCHAR(50),
    mitt_info2             VARCHAR(50),
    mitt_intestatario      VARCHAR(50),
    mitt_nazione           VARCHAR(3),
    mitt_provincia         VARCHAR(3),
    mitt_referente         VARCHAR(50),
    mitt_telefono          VARCHAR(30),
    note                   VARCHAR(80),
    note_ritiro            VARCHAR(30),
    num_ordine             VARCHAR(25),
    numero_colli           VARCHAR(5),
    numero_colli_parz      VARCHAR(5),
    pag_oneri              CHAR(4),
    peso_colli             VARCHAR(10),
    tipo_contenuto         CHAR(1),
    ultimo_stato           VARCHAR(5),
    valore_dich            DECIMAL(8,3),
    valuta                 VARCHAR(3),

    PRIMARY KEY (progressivo) CONSTRAINT pk_sew_sped_integr
);

CREATE UNIQUE INDEX ix_sew_sped_integr_ldv   ON sew_spedizioni_integrazioni (id_ldv);
CREATE INDEX        ix_sew_sped_integr_trasm ON sew_spedizioni_integrazioni (flag_trasmesso_sew, data_ins_integr);
CREATE INDEX        ix_sew_sped_integr_canale ON sew_spedizioni_integrazioni (id_canale, data_ins_integr);
```

| Colonna tecnica | Uso |
|---|---|
| `progressivo` | Chiave tecnica. Serve anche come watermark per chi legge a valle |
| `id_preadvising` | Collega la riga alla storia del preadvising in Mongo (eventi, stati) |
| `data_ins_integr` | Istante di scrittura del consumer. `data_ins` resta la data della fonte, come in `sew_spedizioni` |
| `flag_trasmesso_sew`, `data_trasmesso_sew` | Per il processo che porterà le righe verso SEW (fase successiva, DP-9), con lo stesso schema di `sew_spedizioni_work` |
| `id_canale` | Fonte: `UPS` = B, `RAM` = C, `PAE` = M, `PAC` = N |

Il DDL va aggiunto in `ce-db-sync/sql/ddl/ddl_sew_spedizioni_integrazioni.sql`, ed eseguito su svil, collaudo e
produzione dal DBA Informix.

**Indice unico su `id_ldv` e sticker:** l'indice è corretto anche per M, perché madre e sticker hanno LDV diverse.
Se in futuro una fonte dovesse portare più righe per la stessa LDV, l'indice andrebbe esteso a `(id_ldv, id_canale)`.

---

## 10. Passaggio dalle procedure al nuovo flusso

Lo schedulatore che oggi lancia le procedure resta fuori dal progetto. Il producer ha una schedulazione propria (§3.3)
e al passaggio basta spegnere il timer delle quattro procedure (DP-9).

1. **Prerequisiti in svil e collaudo:**
   - tabella (§9) e topic (§7.3);
   - configurazione e rilascio di validatore, `ce-dichiarato-ldv`, orchestratore, smistatore e monitoraggio per il
     canale `SDA_INT`;
   - consumer integrazioni.
2. **Producer in prova:** con `producer.send.enabled=false` il producer scrive nel log il JSON che manderebbe, senza
   inviarlo. Si controllano i payload delle quattro fonti, compreso un cliente in blocco per M.
3. **Watermark iniziale:** inserire in `properties_pt_online` le quattro righe (`area='preadvising'`,
   `classe='INT_...'`, `chiave='data_ins'`).
   - B, C e M: la fine dell'ultimo periodo di `clicon_sew_fil_log` elaborato dalle procedure.
   - N: il giorno dell'ultimo giro (mezzanotte).
4. **Spegnimento:** si spegne il timer delle quattro procedure e, nello stesso momento, si attivano
   `producer.send.enabled=true` e la schedulazione del producer.
5. **Palmari:** con `SDA_INT` fuori da `CANALI_BS_PALMARI` le tracce vanno sui palmari reali dal primo giorno. Non c'è
   un periodo in cui queste LDV restano senza anagrafica sui palmari.
6. **Ritorno indietro:** si spegne la schedulazione del producer e si riattiva il timer delle procedure. Le LDV già
   passate dal nuovo flusso non vengono reinserite in `ana`, perché le procedure controllano il `NOT EXISTS`. Ai
   palmari queste LDV sono comunque già arrivate.

## 11. Test in svil

Come da prassi, i test li esegue un agente tester in background (`contesto/test-integrati.md`). Per ogni fonte si
inserisce una riga di prova nelle tabelle sorgente di svil (dati sintetici) e si verifica:

| # | Verifica | Dove |
|---|---|---|
| T-1 | Messaggio su `preadvising.pre-enrichment` con `canale=SDA_INT`, `id_canale` corretto, blocchi obbligatori presenti | log del producer, topic |
| T-2 | Validatore: flusso `TfiFlussoHandler`, nessuno `098` o `099` al primo invio, `peso_grammi` valorizzato | log, Mongo `dichiarato_events` |
| T-3 | Orchestratore: `check-ldv` e `normalizzazione` completati; `ce-dichiarato-ldv` sul percorso semplificato, anche con una LDV UPS | log, eventi di stato |
| T-4 | Smistatore: messaggio su `preadvising.completed.sda.integrazioni` e **non** su `completed.sda`; traccia sul topic dei palmari **reali**, con prodotto e note mappati come SDA | topic, log |
| T-5 | Riga in `sew_spedizioni_integrazioni` con `id_canale`, `id_preadvising`, giro e filiale valorizzati | Informix svil |
| T-6 | Secondo invio della stessa LDV → `099` sul validatore, nessuna seconda riga | log, Informix |
| T-7 | M con sticker: un evento e una riga per la madre e per ogni sticker, `id_ldv_madre` corretto | Informix, Mongo |
| T-8 | B con contrassegno: `flag_contr='S'`, `importo_contrass` in euro, `cod_tipo_pagamento` corretto | Informix |
| T-9 | Watermark: avanzamento corretto in `properties_pt_online`; lotto pieno con pari merito (P-2) | Informix |
| T-10 | N: giro dopo un giorno saltato, che recupera entrambi i giorni | Informix |
| T-11 | M con cliente in blocco (`cen_blocchi_cliente_attivi` livello 001 attivo): indirizzi e località a `CLIENTE IN BLOCCO SERVIZIO`, nota di non consegnabilità, `BLS`, evento 81 su `ft_evento` una sola volta. Il messaggio arriva in fondo alla catena senza scarti | log, Informix, topic palmari |
| T-12 | Monitoraggio: gli eventi `SDA_INT` compaiono | monitoraggio |

## 12. Anomalie delle procedure da non replicare

| Proc | Anomalia | Righe |
|---|---|---|
| B | `country_code` finisce in `dest_telefono` (INTO disallineata) | r.481 → r.533 |
| B, C, M | `Vl_dest_nazione` non viene azzerata fra un record e l'altro: `IT` passa ai record successivi | B r.907, C r.876, M r.984 |
| B | `dest_provincia` vuota diventa `'IT'` | r.626 |
| B | Calcolo della LDV intermedia con rami morti; `id_ldv` alla fine è sempre `z_label` | r.578-612, 1044-1052 |
| B, C | `Vl_id_anag` sempre `''`: CCR, blocchi e dati di `cen_anagrafica` sempre spenti | B (49ª colonna del cursore), C r.565 |
| C | `FIRST 1` senza `ORDER BY` e senza filtro di periodo sulla riga scelta | r.465, 569 |
| M | In `ana` resta solo l'ultimo sticker, al posto della madre | r.817-828 |
| M | Il ciclo interno rilegge tutte le LDV del ritiro senza filtro di data (N×N) | r.568 |
| N | Finestra rigida 05:00-07:00 su D-1: i giri saltati perdono le LDV per sempre | r.441, 559 |
| N | `data_ins` scritta NULL (riceve `''`) | r.496, 549 |
| Tutte | `sew_spedizioni_fil_out_tot` senza controllo dei duplicati | — |
| Tutte | `matrice_n` interrogata con la località prima del maiuscolo; con più righe vince l'ultima | — |

## 13. Nomi proposti e punti aperti

### 13.1 Proposta di nomi (da concordare con il cliente e con ERMES)

| Oggetto | Proposta | Motivo |
|---|---|---|
| Canale | `SDA_INT` | Prefisso `SDA_` come `SDA_WS`; `INT` = integrazioni, come la tabella. Una sola sigla per le quattro fonti, così ogni elenco della catena cambia una volta sola |
| `id_canale` B | `UPS` | Spedizioni UPS con destinazione Italia; è già il `cod_servizio` della procedura |
| `id_canale` C | `RAM` | **R**itorno **AM**ministrativo |
| `id_canale` M | `PAE` | **P**orto **A**ssegnato **E**RMES |
| `id_canale` N | `PAC` | **P**orto **A**ssegnato **C**artaceo |
| Topic | `preadvising.completed.sda.integrazioni` | Segue `preadvising.completed.sda` e `.poste`: si capisce subito che è un'uscita dello smistatore |
| Consumer | `consumer-sew-sped-integrazioni` (group-id e client-id) | Stesso jar di `consumer-sew_sped`, istanza riconoscibile |
| Producer | `producer-sew-integrazioni` (B, C, M), `producer-sew-integrazioni-pac` (N) | Due schedulazioni diverse |
| Classi watermark | `INT_UPS_BZ0_ARCH`, `INT_CCO_ANAGRAFICA`, `INT_STAMPA_LDV_PA`, `INT_RITIRI_PAC` | Prefisso comune, nome della tabella sorgente |

Vincoli rispettati: gli `id_canale` stanno nei 3 caratteri di `sew_spedizioni.id_canale` e non collidono con quelli in
uso (`TFI`, `TWS`, `BNC`, `WS`, `MYS`, `IWN`). Il canale non collide con i canali esistenti.

### 13.2 Decisioni prese (10/12/2026)

| Era | Decisione |
|---|---|
| PA-1 (chiamante delle procedure) | Non serve: il producer ha la sua schedulazione. Al passaggio si spegne il timer delle procedure (DP-9, §10) |
| PA-2 (lettura a valle della nuova tabella) | Fase successiva (DP-9) |
| PA-3 (palmari su business simulation) | Canale dedicato `SDA_INT`, fuori da `CANALI_BS_PALMARI` (DP-1, §7.4) |
| PA-5 (sticker di M) | Eventi separati: madre più ogni sticker (DP-8) |
| PA-8 (cliente in blocco) | Verifica del blocco nel producer prima dell'invio (DP-7, §3.5) |
| PA-11 (nomi) | Proposta al §13.1, da concordare |

### 13.3 Punti ancora aperti

| # | Punto | Proposta | Chi |
|---|---|---|---|
| PA-4 | Prodotto (`Db_Id_Prodotto`), postazione e contratto (`db_CercaVendita`) per B, C, M | Verificare in svil (T-5) se la catena li valorizza per queste LDV. Se non lo fa, attivare P-3 | sviluppo |
| PA-6 | C: il legame con le LDV originali (`id_ldv_ctr`) non viene portato | Lasciarlo fuori, come oggi. Se serve, aggiungere `id_ldv_madre` o note | Diego |
| PA-7 | B: variazioni del contrassegno (`V07` su `var_ldv_online_out_tot`). Nel nuovo flusso il secondo invio della stessa LDV è un `099` | Fuori dalla prima fase. Se serve, va progettato un evento di variazione | Diego / cliente |
| PA-8 bis | Blocco cliente: evento 81 scritto dal producer, su madre e su ogni sticker; estensione del controllo a N; blocco sulla vendita (`cen_vendite_blocchi`) solo con P-3 | Proposta del §3.5: evento 81 dal producer dopo l'invio, su ogni LDV; N spento come oggi | Diego |
| PA-9 | Unità di `stampa_ldv_pa.peso` e `spedizioni.peso` | Verificare sui dati (atteso kg, come i canali SDA) | sviluppo |
| PA-10 | N: volumi giornalieri (niente `FIRST`) e ritiri chiusi dopo il giro | Misurare i volumi in produzione (sola lettura). Eventuale finestra a ritroso di 2-3 giorni: i doppioni vengono scartati come `099` | sviluppo |
| PA-12 | `ce-dichiarato-ldv` sul percorso semplificato con LDV UPS (`z_label`, non SDA) | Test in svil (T-3) | sviluppo |
| PA-13 | B: più righe in `cco_ups_carica_lista_arch` per lo stesso `num_tracking`; nazione del mittente UPS non letta | Verificare la DDL di `ups_bz0_arch` e i dati | sviluppo |
| PA-14 | Tipi del DDL presi dalle variabili delle procedure | Riallinearli con `dbschema -t sew_spedizioni` | DBA |
| PA-15 | C: `cco_anagrafica` frammentata (senza `ROWID`) e tipo di `data_stampa` | Verificare la DDL. In alternativa a `ROWID`, usare la chiave di riga reale | sviluppo |
| PA-16 | N: tipo di `ritiri.data_ritiro` e formato di `strade.cap` (prefisso di 4 caratteri) | Verificare la DDL e i dati | sviluppo |
| PA-17 | M: `id_cliente` (la procedura scriveva `''`) | `b.id_cliente_pa`, se serve a valle | Diego |
| PA-18 | Orchestratore: usi di `isSda(canale)` (`IS`/`IF`) | Controllare se qualche comportamento deve valere anche per `SDA_INT` | sviluppo |

## 14. Riferimenti

- Procedure: `gitposte/SDA/preadvising/ce-db-sync/sql/procedure/fil/clicon_selez_dati_sew_pre_fil_sub_{b,c,m,n}_pp`;
  riepilogo delle fonti in `.../fil/tabelle_sorgente_ana_ldv_online_out_tot.md`. Una correzione per quel file:
  per sub_n il periodo non viene da `clicon_sew_fil_log`, il filtro è `data_ritiro = today - 1`.
- Producer: `gitposte/SDA/ESITI/sda-ldv-preadv-consumer/producer-sew-sped` (`App.java`, `dao/QueriesManagerDao.java`).
- Consumer: `gitposte/SDA/ESITI/sda-ldv-preadv-consumer/consumer-sew_sped` (`App.java`, `dao/QueriesManagerDao.java`,
  `constants/AppConstants.java`).
- Catena: `contesto/microservizi-preadvising.md` ("Aggiungere un canale nuovo").
- Unità di misura: `contesto/pesi-importi.md`, `contesto/impatti-centesimi-cm.md`.
- Linee guida e Sonar: `contesto/linee-guida-sviluppo.md`.
