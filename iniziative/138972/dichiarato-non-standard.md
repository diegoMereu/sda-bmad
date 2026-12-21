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
   │  producer-sew-sped-integr (modulo NUOVO, schedulato)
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
   ├──► preadvising.completed.integrazioni  (NUOVO topic)
   │        ▼
   │     consumer-sew_sped-integr (modulo NUOVO)
   │        ▼
   │     sew_spedizioni_integrazioni  (NUOVA tabella)
   └──► palmari REALI (SDA_INT non è in CANALI_BS_PALMARI; sostituisce ana_ldv_online_out_tot)
```

### 2.1 Decisioni di progetto

| # | Decisione | Motivo |
|---|---|---|
| DP-1 | **Canale dedicato `SDA_INT` + un `id_canale` per fonte**: `UPS` (B), `RAM` (C), `PAE` (M), `PAC` (N). Decisione di Diego, 10/12/2026 | Un canale proprio rende queste fonti configurabili da sole lungo tutta la catena. Il caso concreto sono i palmari: IS va sul topic della business simulation, `SDA_INT` può andare subito sui palmari reali. Il validatore le manda sul flusso TFI per canale, come MYSDA e SDA_WS: niente regole (queste fonti non hanno cliente né contratto), solo controllo di LDV e duplicati. L'`id_canale` distingue la fonte. È `varchar(3)` in `sew_spedizioni`, quindi i codici stanno in 3 caratteri |
| DP-2 | **Producer e consumer dedicati, in moduli nuovi**: `producer-sew-sped-integr` e `consumer-sew_sped-integr`, nel repository `sda-ldv-preadv-consumer` accanto agli altri. Decisione di Diego, 10/12/2026 | `producer-sew-sped` e `consumer-sew_sped` sono in uso e restano intatti: nessun rischio di regressione sui flussi attuali. I moduli nuovi contengono solo la logica delle integrazioni. Il costo sono le parti in comune (DTO, instradamento), da controllare con Sonar (§3.2, §8.2) |
| DP-3 | **Una SELECT per fonte, che restituisce le colonne con gli alias del producer** | La logica viva delle procedure (§1.2) si esprime in SQL. Il resto lo fanno la catena e il consumer |
| DP-4 | **Watermark per fonte in `properties_pt_online`**, come per `cli_dati_stampa_tf` | Meccanismo già presente nel producer (`${watermark}`). Sostituisce il periodo di `clicon_sew_fil_log` |
| DP-5 | **Un messaggio per LDV.** I duplicati li ferma il validatore (`099 Ldv presente`). La tabella ha un indice unico su `id_ldv` | Oggi la protezione è il `NOT EXISTS` su `ana`. Nel nuovo processo la protezione è il controllo duplicati del flusso TFI (`TfiFlussoHandler.isDuplicato`: stesso `id_ldv` su un `id_preadvising` diverso, con stato diverso da 2) |
| DP-6 | **Nuovo topic dedicato** invece di `preadvising.completed.sda` | Su `completed.sda` il consumer attuale tratta i messaggi senza `id_file` come dati nati su ERMES: aggiorna `sew_spedizioni_work` o `sew_spedizioni`, oppure li inserisce lì. Le integrazioni invece devono finire solo in `sew_spedizioni_integrazioni` |
| DP-7 | **Blocco cliente verificato dal producer prima dell'invio** (M). Decisione di Diego, 10/12/2026 | Nella catena nessun passo controlla il blocco per queste fonti. La procedura M lo faceva prima di scrivere. Dettaglio al §3.5 |
| DP-8 | **Sticker di M come eventi separati**: un messaggio per la LDV madre e uno per ogni sticker, con `id_ldv_madre`. Decisione di Diego, 10/12/2026 | Ogni LDV ha la propria storia di preadvising e la propria riga in tabella |
| DP-9 | **La lettura a valle di `sew_spedizioni_integrazioni` è una fase successiva.** Lo schedulatore delle procedure non serve al progetto: il producer ha una schedulazione propria | Decisioni di Diego, 10/12/2026 |

---

## 3. Producer dedicato (`producer-sew-sped-integr`)

**Modulo nuovo** nel repository `sda-ldv-preadv-consumer`, accanto a `producer-sew-sped`, che resta com'è (DP-2). La
struttura di progetto è la stessa degli altri moduli:
- progetto Eclipse/Maven, Java 8, pacchetto `com.kafka`;
- librerie nel `.classpath`: `ifxjdbc`, `kafka-clients 2.2.0`, `jackson 2.9.5`, `connect-json`, `log4j`;
- `sdaKafkaLibrary.jar`, da cui arrivano `SdaProducer`, `Utility`, la connessione Informix (`conn`), `props` e
  `commonProps` (broker).

Batch che termina: si lancia con il percorso delle properties ed è schedulato da fuori, come oggi `producer-sew-sped`.

### 3.1 Cosa riprende da `producer-sew-sped` e cosa fa diversamente

| Tema | `producer-sew-sped` (oggi) | `producer-sew-sped-integr` |
|---|---|---|
| Sorgenti | Chiavi `select.query.*`, casi speciali per `CLI_DATI_STAMPA_TF` e `SEW_SPEDIZIONI_WORK` | Elenco esplicito `fonti=ups,ram,pae` e chiavi `fonte.<nome>.*`. Nessun caso speciale |
| Canale | `IS`/`IF` cablati in base alla tabella | Colonne `canale` e `id_canale` della SELECT (`'SDA_INT'`, `'UPS'`…). Una riga senza `canale = SDA_INT` è scartata con log |
| Watermark | `${data_ins}` sostituito nel testo; se manca, la riga viene creata con l'ora corrente | `${watermark}` diventa un parametro `?` legato come `Timestamp`. **Se la riga di watermark manca, la fonte non parte** (errore nel log): il valore iniziale si inserisce sempre a mano (§10) |
| Pari merito | Watermark = massimo del lotto (le righe con lo stesso timestamp oltre il lotto si perdono) | Se il lotto è pieno, il watermark si ferma al massimo **strettamente minore** dell'ultimo valore letto (§3.6) |
| Invio fallito | Il watermark avanza comunque | Il watermark avanza solo se **tutti** gli invii del lotto sono confermati (callback senza errori dopo `flush`). Altrimenti il lotto si rilegge al giro dopo e i doppioni vengono scartati come `099` |
| Ripiego "colonna mancante" | Sostituisce `data_ins` ↔ `data_ins_dt` nel testo SQL | Assente: serviva solo per le query di `producer-sew-sped` |
| Mappatura | Generica, molte colonne alternative | Solo gli alias usati dalle quattro SELECT (§4), elencati al §9.2 |
| Note CCR | `componiNoteConsegna` | Stessa regola (`|` → spazio, prefisso `CCR - ` se `id_anagrafico_cen` è in `ctra_elecliccr_arch` attivo), con cache per esecuzione |
| Blocco cliente | — | P-6, §3.5 |
| Arricchimento con procedure | — | P-3, attivabile per fonte (PA-4) |

### 3.2 Classi

| Classe | Compito |
|---|---|
| `App extends SdaProducer` | `main(args[0])`; per ogni fonte: legge il watermark, esegue la SELECT, mappa, controlla il blocco, invia, aggiorna il watermark |
| `config/FonteConfig` | Configurazione di una fonte, letta da `fonte.<nome>.*`: query, classe watermark, limite, `blocco-cliente`, `arricchimento` |
| `dao/WatermarkDao` | Lettura e aggiornamento di `properties_pt_online` (`area='preadvising'`, `classe=<classe-watermark>`, `chiave='data_ins'`). Un solo formato: `yyyy-MM-dd HH:mm:ss` |
| `dao/SorgenteDao` | Prepara la SELECT: `${limite}` → numero da configurazione, ogni `${watermark}` → `?` legato al watermark. Restituisce le righe e il massimo di `data_ins` |
| `mapper/TracciatoMapper` | ResultSet → `TopicDTO` (alias del §9.2). Valori fissi del §3.4 |
| `service/NoteCcrService` | Prefisso `CCR - ` nelle note di consegna |
| `service/BloccoClienteService` | Controllo e trasformazione del §3.5, evento 81 dopo l'invio |
| `service/ArricchimentoService` | (P-3, opzionale) `Db_Id_Prodotto` e `db_CercaVendita_6007415_CENV` via `CallableStatement` |
| `kafka/TracciatoSender` | Invio su `preadvising.pre-enrichment` con chiave `id_ldv`, header `traceId = id_preadvising` e `fileId` vuoto. Raccoglie gli esiti delle callback |
| `dto/*` | DTO del tracciato (`TopicDTO`, `SpedizioneDTO`, `MittenteDTO`, …), uguali a quelli di `producer-sew-sped`. Il JSON deve essere identico |

**P-3, arricchimento con le procedure Informix** (opzionale, PA-4). Si attiva per fonte con
`fonte.<nome>.arricchimento=prodotto,vendita`:
- `prodotto` chiama `Db_Id_Prodotto(id_ldv,'','')` e valorizza `spedizione.codice_prodotto`;
- `vendita` chiama `db_CercaVendita_6007415_CENV(id_ldv,'','','01','CLICON_SEW')` e valorizza `cliente.id_postazione`
  e `cliente.codice_contratto`.

Le posizioni delle uscite vanno prese dal sorgente delle due procedure, che non è nel repo.

**P-6, blocco cliente**: §3.5.

**Sonar e duplicazioni:** i DTO sono necessariamente uguali a quelli di `producer-sew-sped`, e Sonar segnala i blocchi
duplicati fra moduli dello stesso progetto. Prima del push va fatta la scansione dei duplicati (prassi del repo). Se i
DTO risultano duplicati, si possono escludere dal controllo duplicazioni, oppure in un secondo momento portarli in
`sdaKafkaLibrary`.

### 3.3 Configurazione e schedulazione

Un jar e un solo file di properties, `producer-sew-sped-integr.xml`, con le quattro fonti (`fonti=ups,ram,pae,pac`),
lanciato ogni pochi minuti con la cadenza attuale del ciclo `clicon_sew_fil` (decisione di Diego, 21/12/2026).
N trova righe una volta al giorno: la sua SELECT legge giorni chiusi (fino a D-1) e solo dalle 05:00
(`CURRENT >= oggi 05:00`), perché i ritiri di D-1 si chiudono anche nella notte. Il watermark recupera i giorni saltati.
Una finestra a ritroso per N (PA-10) non si può usare così: a ogni giro rimanderebbe gli stessi giorni.

```xml
<entry key="kafka.topic">preadvising.pre-enrichment</entry>
<entry key="kafka.client-id">producer-sew-sped-integr</entry>
<entry key="producer.send.enabled">true</entry>   <!-- false = prova: JSON nel log, niente invio -->

<entry key="fonti">ups,ram,pae</entry>

<entry key="fonte.ups.query">SELECT FIRST ${limite} ... WHERE a.data_ins > ${watermark} ... (§4.1)</entry>
<entry key="fonte.ups.classe-watermark">INT_UPS_BZ0_ARCH</entry>
<entry key="fonte.ups.limite">500</entry>

<entry key="fonte.ram.query">... (§4.2)</entry>
<entry key="fonte.ram.classe-watermark">INT_CCO_ANAGRAFICA</entry>
<entry key="fonte.ram.limite">500</entry>

<entry key="fonte.pae.query">... (§4.3)</entry>
<entry key="fonte.pae.classe-watermark">INT_STAMPA_LDV_PA</entry>
<entry key="fonte.pae.limite">500</entry>
<entry key="fonte.pae.blocco-cliente">true</entry>
<entry key="fonte.pae.arricchimento"></entry>     <!-- prodotto,vendita se serve (PA-4) -->
```

Le SELECT del §4 usano i segnaposto `${watermark}` e `${limite}`. La SELECT di N non ha `FIRST` (§4.4).

**Watermark iniziale:** le quattro righe di `properties_pt_online` si inseriscono a mano al passaggio (§10). Se una
manca, la fonte non parte.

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

### 3.6 Watermark: come si salva e come si riprende

Il watermark è il segno di "fin qui ho già pubblicato" di ogni fonte. Il producer lo legge all'inizio del giro, lo usa
come limite inferiore della SELECT e lo aggiorna alla fine, **solo dopo** che Kafka ha confermato tutti gli invii.

#### Dove sta

Una riga per fonte nella tabella `properties_pt_online`, che `producer-sew-sped` usa già per `cli_dati_stampa_tf` e
`sew_spedizioni_work`:

| `area` | `classe` | `chiave` | `valore` (testo) | Fonte |
|---|---|---|---|---|
| `preadvising` | `INT_UPS_BZ0_ARCH` | `data_ins` | `2026-12-15 06:00:00` | B, ultimo `ups_bz0_arch.data_ins` pubblicato |
| `preadvising` | `INT_CCO_ANAGRAFICA` | `data_ins` | `2026-12-15 06:00:00` | C, ultimo `cco_anagrafica.data_stampa` |
| `preadvising` | `INT_STAMPA_LDV_PA` | `data_ins` | `2026-12-15 06:00:00` | M, ultimo `stampa_ldv_pa.data_ins_dati` |
| `preadvising` | `INT_RITIRI_PAC` | `data_ins` | `2026-12-14 00:00:00` | N, ultimo giorno di ritiro elaborato |

- **Formato**: sempre `yyyy-MM-dd HH:mm:ss`, ora locale del DB.
- **Nome della chiave**: resta `data_ins` anche se la colonna sorgente si chiama diversamente. Nella SELECT la colonna
  è sempre esposta come `data_ins`.
- **Progressivo** (se il §4.0 lo trova): `chiave = 'progressivo'` e `valore` numerico.

#### Ciclo di un giro, per ogni fonte

1. **Lettura**
   ```sql
   SELECT valore FROM properties_pt_online
    WHERE area = 'preadvising' AND classe = ? AND chiave = 'data_ins'
   ```
   Se la riga non c'è o il valore non è leggibile: errore nel log, la fonte **non parte** e il giro passa alla fonte
   successiva. Non si crea mai una riga con l'ora corrente: è quello che fa oggi `producer-sew-sped`, e farebbe perdere
   tutto quello che c'è prima.
2. **Estrazione.** La SELECT della fonte, con `${watermark}` legato al valore letto (`data_ins > watermark`), il
   limite superiore `<= CURRENT - 1 UNITS MINUTE`, `ORDER BY data_ins` e al massimo `${limite}` righe. N non ha limite
   di righe.
3. **Invio.** Per ogni riga: mappatura, eventuale controllo del blocco cliente, invio asincrono su Kafka. Il producer
   tiene l'esito di ogni callback.
4. **Conferma.** `flush()` del producer Kafka, poi controllo degli esiti.
   - **Anche un solo invio fallito:** il watermark **non si aggiorna**, errore nel log, la fonte si ferma per questo
     giro. Il giro successivo riparte dallo stesso watermark e rimanda il lotto. I messaggi già arrivati vengono
     scartati dal validatore come `099`, quelli persi arrivano.
5. **Calcolo del nuovo watermark**, solo se tutti gli invii sono confermati:

   | Caso | Nuovo watermark |
   |---|---|
   | Nessuna riga | Invariato |
   | Righe lette < `limite` | `data_ins` massimo del lotto |
   | Righe lette = `limite` (lotto pieno) | Il `data_ins` più alto **strettamente minore** dell'ultimo letto. Le righe con l'ultimo timestamp si rileggono al giro dopo, così nessuna resta fuori. Quelle già inviate vengono scartate come `099` |
   | Lotto pieno e **tutte le righe con lo stesso `data_ins`** | Il producer rilegge senza limite le righe con `data_ins = quel valore`, le invia tutte e solo allora porta il watermark a quel valore. Evita di rileggere all'infinito lo stesso lotto |

6. **Salvataggio**
   ```sql
   UPDATE properties_pt_online SET valore = ?
    WHERE area = 'preadvising' AND classe = ? AND chiave = 'data_ins'
   ```
   In autocommit, una UPDATE per fonte a fine lotto. Se la UPDATE fallisce: errore nel log, il giro dopo rimanda lo
   stesso lotto e i doppioni vengono scartati come `099`. Non si perde nulla.
7. **Arretrati.** Se il lotto era pieno, la fonte ripete subito i passi 2-6, fino a un lotto non pieno oppure a
   `fonte.<nome>.max-lotti` lotti per giro (default 20). Così un arretrato si smaltisce senza aspettare i giri
   successivi.
8. **Evento 81** (solo M, cliente in blocco): si scrive dopo il passo 4, per le sole righe confermate.

L'ordine "prima invio, poi watermark" garantisce che **ogni riga sia pubblicata almeno una volta**. Un doppione è
possibile solo dopo un errore, e lo ferma il validatore. Il contrario (prima il watermark, poi l'invio) perderebbe le
righe di un invio fallito.

#### Esempio (B, `limite = 3`)

| Giro | Watermark letto | Righe estratte (`data_ins`) | Esito | Watermark salvato |
|---|---|---|---|---|
| 1 | `10:00:00` | `10:01`, `10:02`, `10:02` | lotto pieno; l'ultimo valore è `10:02`, il più alto minore è `10:01` | `10:01:00` |
| 1 (arretrato) | `10:01:00` | `10:02`, `10:02`, `10:03` | lotto pieno: i due `10:02` vanno di nuovo (`099` sul validatore), più alto minore `10:02` | `10:02:00` |
| 1 (arretrato) | `10:02:00` | `10:03` | lotto non pieno | `10:03:00` |
| 2 | `10:03:00` | — | nessuna riga | `10:03:00` |
| 3 | `10:03:00` | `10:05`, `10:06` | **un invio fallito** | `10:03:00` (invariato) |
| 4 | `10:03:00` | `10:05`, `10:06` | tutto confermato (`10:05` era già arrivato: `099`) | `10:06:00` |

#### N: watermark per giorno

Per N il valore è il giorno di ritiro (`yyyy-MM-dd 00:00:00`). La SELECT prende `data_ritiro > watermark` fino a
`TODAY - 1`, senza limite di righe. A fine giro il watermark diventa l'ultimo giorno estratto. Se il giro del 16
salta, il giro del 17 prende sia il 15 sia il 16.

#### Esecuzioni sovrapposte

Due giri della stessa properties non devono girare insieme, altrimenti leggerebbero lo stesso watermark e invierebbero
due volte (con scarti `099`). La schedulazione non deve permettere una nuova esecuzione finché la precedente non è
finita: è la stessa regola di `producer-sew-sped`, ed è un vincolo dello schedulatore, non del codice.

#### Operazioni manuali

```sql
-- valore iniziale al passaggio (§10): una riga per fonte
INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
VALUES (0, 'preadvising', 'INT_UPS_BZ0_ARCH', 'data_ins', '2026-12-15 06:00:00');

-- dove è arrivata ogni fonte
SELECT classe, chiave, valore FROM properties_pt_online
 WHERE area = 'preadvising' AND classe LIKE 'INT_%' ORDER BY classe;

-- ripubblicare da un istante (es. dopo un incidente): le LDV già presenti vengono scartate come 099,
-- arrivano solo quelle mancanti
UPDATE properties_pt_online SET valore = '2026-12-15 08:00:00'
 WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA' AND chiave = 'data_ins';

-- ritardo di una fonte rispetto alla sorgente (esempio B)
SELECT MAX(a.data_ins) AS ultimo_in_sorgente,
       (SELECT valore FROM properties_pt_online
         WHERE area='preadvising' AND classe='INT_UPS_BZ0_ARCH' AND chiave='data_ins') AS watermark
  FROM ups_bz0_arch a WHERE a.shipment_destination_country_code = 'IT';
```

Ogni giro scrive nel log, per ogni fonte: watermark letto, righe estratte, inviate e confermate, lotti, watermark
salvato.


---

## 4. Le quattro SELECT

Le SELECT sono scritte per `producer-sew-sped-integr`: gli alias del ResultSet sono i nomi che il mapper riconosce
(§9.2), `${watermark}` diventa un parametro legato dal producer, `${limite}` il numero di righe del lotto.

Su tutte le fonti si applicano queste regole:
- la colonna usata come watermark si espone come `data_ins`;
- il limite `<= CURRENT - 1 UNITS MINUTE` evita di leggere righe ancora in inserimento nello stesso secondo;
- ogni SELECT espone `'SDA_INT' AS canale` (letto dal producer con P-5) accanto a `id_canale`;
- maiuscolo e `` ` `` → `'` si replicano come facevano le procedure;
- `db_pul_*` non si replica (§1.2).

### 4.0 Watermark: date o progressivo?

Un progressivo (colonna `SERIAL`, `SERIAL8` o `BIGSERIAL`) è un watermark migliore di una data, ma solo se il numero
viene assegnato **quando nasce l'evento che vogliamo pubblicare**. In quel caso evita i pari merito e le righe inserite
in ritardo con una data vecchia.

Il DDL delle tabelle sorgente non è nel repo. Dal codice delle procedure risulta questo:

| Fonte | Candidato | Che cosa si vede | Utilizzabile? |
|---|---|---|---|
| B | nessuno visibile | `shipment_id` è l'identificativo UPS (stringa), `z_label` è la LDV | Da verificare sul catalogo |
| C | `cco_incassato.id_incassato` | Chiave di join, probabilmente seriale | **No**: nasce all'incasso, mentre l'evento è la stampa della LDV di ritorno (`data_stampa`). Un incasso vecchio può essere stampato dopo uno nuovo |
| C | seriale su `cco_anagrafica` | Non visibile | Sì, se esiste e la riga nasce alla stampa |
| M | seriale su `stampa_ldv_pa` | Non visibile; `id_ritiro` è `char` e viene da `ritiri` | Sì, se esiste: la riga nasce alla stampa |
| N | `ritiri.id_ritiro` (`int8`) | Numerico, probabilmente seriale; `id_ritiro_ch` è la stringa `FN`+data+sequenza | **No**: nasce alla prenotazione del ritiro, mentre l'evento è la chiusura (`id_status = '100'`) su D-1. Un ritiro prenotato prima può chiudersi dopo |

**Verifica certa sul catalogo Informix** (sola lettura, va eseguita sul DB di produzione o collaudo):

```sql
-- colonne seriali delle tabelle sorgente (6 = SERIAL, 18 = SERIAL8, 53 = BIGSERIAL)
SELECT t.tabname, c.colname, MOD(c.coltype,256) AS tipo
  FROM systables t
  JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('ups_bz0_arch','cco_ups_carica_lista_arch','cco_anagrafica','cco_incassato',
                     'stampa_ldv_pa','stampa_ldv_pa_sticker','ritiri','spedizioni')
   AND MOD(c.coltype,256) IN (6,18,53)
 ORDER BY 1, 2;

-- tipi delle colonne usate come watermark oggi (10 = DATETIME, 7 = DATE)
SELECT t.tabname, c.colname, MOD(c.coltype,256) AS tipo, c.collength
  FROM systables t
  JOIN syscolumns c ON c.tabid = t.tabid
 WHERE (t.tabname = 'ups_bz0_arch'   AND c.colname = 'data_ins')
    OR (t.tabname = 'cco_anagrafica' AND c.colname = 'data_stampa')
    OR (t.tabname = 'stampa_ldv_pa'  AND c.colname = 'data_ins_dati')
    OR (t.tabname = 'ritiri'         AND c.colname = 'data_ritiro');
```

**Regola:** se la prima query trova un seriale su `ups_bz0_arch`, `cco_anagrafica` o `stampa_ldv_pa`, quella fonte usa
il seriale come watermark. Il producer è predisposto: `fonte.<nome>.tipo-watermark=progressivo`, con la stessa riga in
`properties_pt_online` e `chiave='progressivo'`. Altrimenti resta la data. N resta comunque sulla data.

### 4.1 B – UPS con destinazione Italia (`id_canale = UPS`)

```sql
SELECT FIRST ${limite}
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
WHERE a.data_ins >  ${watermark}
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
SELECT FIRST ${limite}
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
WHERE a.data_stampa >  ${watermark}
  AND a.data_stampa <= CURRENT - 1 UNITS MINUTE
  AND a.id_ldv_pa IS NOT NULL
  AND a.ROWID = ( SELECT MIN(a2.ROWID) FROM cco_anagrafica a2
                   WHERE a2.id_ldv_pa  = a.id_ldv_pa
                     AND a2.data_stampa > ${watermark} )
ORDER BY a.data_stampa
```

**Note:**
- **Più righe per lo stesso `id_ldv_pa`.** Per un `id_ldv_pa` possono esistere più righe in `cco_anagrafica`, una per
  ogni LDV originale con contrassegno incassato.
  - La sottoquery su `ROWID` prende una sola riga per LDV di ritorno e sostituisce il `FIRST 1` senza ordinamento
    della procedura (r.465).
  - Il producer sostituisce tutte le occorrenze di `${watermark}`, quindi anche quella nella sottoquery.
  - Se `cco_anagrafica` è frammentata, `ROWID` non c'è e va usata la chiave di riga reale (PA-15).
- **Riga aggiunta più tardi:** se arriva una nuova riga per un `id_ldv_pa` già inviato, il messaggio parte di nuovo e
  il validatore lo scarta come `099`. È corretto: un messaggio per LDV.
- **LDV originale (`id_ldv_ctr`)**: la procedura non la porta, e nemmeno questa SELECT (PA-6).
- **Prodotto, postazione, contratto**: nella procedura vengono da `Db_Id_Prodotto` e `db_CercaVendita`, vedi PA-4.

### 4.3 M – Porto assegnato stampato da ERMES (`id_canale = PAE`)

```sql
SELECT FIRST ${limite} * FROM (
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
  WHERE a.data_ins_dati >  ${watermark}
    AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
    AND NVL(TRIM(a.id_ritiro),'') <> ''
    AND isnumber(TRIM(a.id_ritiro)) = 0

  UNION ALL

  -- sticker: un evento per ogni sticker, con la LDV madre in id_ldv_madre
  SELECT 'SDA_INT'                                   AS canale,
         'PAE'                                       AS id_canale,
         s.sticker                                   AS id_ldv,
         a.ldv                                       AS id_ldv_madre,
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
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
  WHERE a.data_ins_dati >  ${watermark}
    AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
    AND NVL(TRIM(a.id_ritiro),'') <> ''
    AND isnumber(TRIM(a.id_ritiro)) = 0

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
WHERE EXTEND(r.data_ritiro, YEAR TO SECOND) > ${watermark}
  AND r.data_ritiro <= TODAY - 1 UNITS DAY
  AND CURRENT >= EXTEND(TODAY, YEAR TO SECOND) + 5 UNITS HOUR
  AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
  AND r.id_status   = '100'
  AND r.flag_attivo = 'S'
  AND sp.lettera_di_vettura LIKE 'C%'
ORDER BY r.data_ritiro
```

**Note:**
- **Niente `FIRST`.** Tutte le righe di un giorno hanno lo stesso `data_ritiro`. Con un limite, le righe oltre il lotto
  si perderebbero anche con la regola del lotto pieno (§3.6), perché il pari merito copre l'intero giorno. I volumi giornalieri vanno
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
| `ce-dichiarato-ldv` | Processo dedicato **semplificato integrazioni** (`processEventoSemplificatoIntegrazioni`, canali in `DICHIARATO_CANALI_SEMPLIFICATO_INTEGRAZIONI`, default `SDA_INT`), separato dal semplificato dei portali che resta invariato. Senza postazione: prodotto da `prodotto-by-ldv`, vendita da `vendite/by-ldv`, conto contrattuale, filiale e data prevista, come `Db_Id_Prodotto`/`db_CercaVendita` delle procedure; il codice servizio della fonte resta. Nato dal collaudo del 21/12/2026: il semplificato falliva con `id_postazione` vuoto (PA-4) | `kafka/consumer/KafkaConsumer.java` r.36-39, 233-240 |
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
| values `.helm`, `deploy-svil`, `deploy-coll`, `deploy-config/values_TEMPLATE.yaml` | `KAFKA_TOPIC_OUTPUT_SDA_INTEGRAZIONI: 'preadvising.completed.integrazioni'`; `CANALI_SDA_INTEGRAZIONI: 'SDA_INT'`; `CANALI_SDA` += `SDA_INT`. **`CANALI_BS_PALMARI` resta senza `SDA_INT`** |
| `SmistatoreConsumerService`, `PalmariMapperService` | `SDA_INT` nei default dei `@Value` di `smistatore.canali.sda` e nella `List.of` di `PalmariMapperService` r.40 |
| `TraceUtil` | `TOPIC_PREADVISING_SDA_INTEGRAZIONI = "preadvising.completed.integrazioni"`; `CANALI_TFI` += `SDA_INT` (tag delle metriche) |
| `inviaErmes` | Durata di pubblicazione: `business_timer_publish_sda_integrazioni_duration_seconds` |

### 7.3 Nuovo topic

`preadvising.completed.integrazioni`. Partizioni e retention come `preadvising.completed.sda`. La creazione va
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

## 8. Consumer dedicato (`consumer-sew_sped-integr`)

**Modulo nuovo** nel repository `sda-ldv-preadv-consumer`, accanto a `consumer-sew_sped`, che resta com'è (DP-2).
Stessa struttura di progetto: Eclipse/Maven, Java 8, `sdaKafkaLibrary.jar` (`SdaConsumer`, `Utility`, connessione,
`commonProps`).

### 8.1 Cosa fa

Legge `preadvising.completed.integrazioni` e scrive **solo** in `sew_spedizioni_integrazioni`. Non contiene niente
di quello che il consumer attuale fa per gli altri flussi:
- aggiornamento di `sew_spedizioni_work`, `sew_spedizioni` e `cli_dati_stampa_tf`;
- `temp_ritiri_clienti`;
- deviazione dei clienti business simulation (`BsClientCache`);
- calcolo del multicollo su work.

### 8.2 Classi

| Classe | Compito | Origine |
|---|---|---|
| `App extends SdaConsumer` | Ciclo di poll. Commit del DB una volta per lotto, poi commit Kafka. Savepoint e retry per record, riconnessione su errore di connessione | Stessa struttura del ciclo di `consumer-sew_sped.App.runConsumer`, senza i rami work e `cli_dati_stampa` |
| `dao/IntegrazioniDao` | INSERT in `sew_spedizioni_integrazioni` (§9): 105 colonne, tutte tranne `progressivo` e `data_ins_integr`, che valorizza il DB. Chiave duplicata su `id_ldv` → record saltato con log, senza retry | Nuova |
| `service/InstradamentoService` | Giro e filiale di destinazione da `matrice` su CAP e località normalizzati (`cliRecgiro`); provincia (`getProvincia`) | Logica di `consumer-sew_sped.QueriesManagerDao` |
| `util/StringCleaner`, `util/FilialeCache`, `util/BatchMetrics` | Pulizia dei testi, cache delle filiali, metriche di lotto | Copie da `consumer-sew_sped/util` |
| `dto/*` | DTO del tracciato in ingresso | Come in `consumer-sew_sped` |

Regole del consumer:
- **Canale**: un messaggio con `canale` diverso da `SDA_INT` viene scartato con log (difesa in caso di
  instradamento sbagliato).
- **Contrassegno e assicurata assenti**: valori di default senza eccezioni (nel consumer attuale il contrassegno
  assente dà NPE).
- **Ritiro**: nessuna scrittura (`flag_attivazione_ritiro = N` per tutte le fonti).

**Sonar e duplicazioni:** `InstradamentoService` e le classi di `util` sono copie di codice di `consumer-sew_sped`.
Prima del push va fatta la scansione dei duplicati. La soluzione stabile è portare quelle classi in `sdaKafkaLibrary`
e usarle da entrambi i consumer; si può fare in un secondo passo.

### 8.3 Configurazione

```xml
<entry key="kafka.topic">preadvising.completed.integrazioni</entry>
<entry key="kafka.group-id">consumer-sew_sped-integr</entry>
<entry key="kafka.client-id">consumer-sew_sped-integr</entry>
<entry key="kafka.autocommit">false</entry>
<entry key="kafka.max-poll-records">300</entry>
<entry key="record.retry.max-attempts">3</entry>
<entry key="record.retry.interval-ms">5000</entry>
<entry key="filiale.cache.ttl-minutes">30</entry>
```

---

## 9. Tabella `sew_spedizioni_integrazioni`

### 9.1 Struttura

La tabella è pensata per essere letta a valle come le tabelle di passaggio verso SEW (fase successiva, DP-9). Ha tre
gruppi di colonne:

1. **Colonne tecniche del flusso**: chiave, collegamento al preadvising, fonte e riferimenti alla riga sorgente.
2. **Colonne di `sew_spedizioni`**: stessi nomi e tipi, così la riga si può copiare in SEW senza trascodifiche.
3. **Colonne di normalizzazione** di `sew_spedizioni_work`: esito della normalizzazione e tipo dei numeri di telefono.

I tipi del gruppo 2 vengono dalle variabili `SEW_S_*` di `ce-db-sync/sql/procedure/cli_allinea_stampa_tf_prod.sql`,
che rispecchiano `sew_spedizioni`. I tipi del gruppo 3 sono proposti. Prima del rilascio vanno riallineati entrambi con
`dbschema -t sew_spedizioni` e `dbschema -t sew_spedizioni_work` (PA-14).

```sql
CREATE TABLE sew_spedizioni_integrazioni (
    -- 1. colonne tecniche del flusso
    progressivo                       SERIAL8 NOT NULL,
    id_preadvising                    VARCHAR(36)  NOT NULL,
    fonte                             CHAR(1)      NOT NULL,   -- B, C, M, N
    chiave_sorgente                   VARCHAR(50),             -- chiave del record sorgente (vedi 9.2)
    data_rif_sorgente                 DATETIME YEAR TO SECOND, -- valore del watermark della riga sorgente
    data_ins_integr                   DATETIME YEAR TO SECOND DEFAULT CURRENT YEAR TO SECOND NOT NULL,

    -- 2. colonne di sew_spedizioni
    id_ldv                            VARCHAR(30)  NOT NULL,
    id_ldv_madre                      VARCHAR(30),
    id_canale                         VARCHAR(3)   NOT NULL,   -- UPS, RAM, PAE, PAC
    num_ordine                        VARCHAR(25),
    cod_rif_collo                     VARCHAR(25),
    id_prodotto                       CHAR(3),
    id_servizio                       CHAR(3),
    cod_servizio                      VARCHAR(30),
    id_tipo_spedizione                VARCHAR(2),
    id_tipo_fornitura                 CHAR(4),
    id_acc_base                       VARCHAR(4),
    id_sotto_acc                      VARCHAR(4),
    cod_accessorio_ttc                CHAR(3),
    descrizione_ttc                   VARCHAR(255),
    data_emissione                    DATETIME YEAR TO SECOND,
    data_ins                          DATETIME YEAR TO SECOND,
    ultimo_stato                      VARCHAR(5),
    flag_pread_new                    VARCHAR(1),
    -- cliente
    id_cliente                        VARCHAR(12),
    id_anagrafico                     CHAR(16),
    id_anagrafico_cen                 VARCHAR(21),
    id_postazione                     VARCHAR(21),
    id_centro_costo                   CHAR(16),
    id_centro_costo_cen               VARCHAR(21),
    id_gruppo                         CHAR(16),
    id_aggregazione                   CHAR(10),
    id_utente                         INTEGER,
    casellapostale_cliente            VARCHAR(11),
    cc_poste_cliente                  CHAR(12),
    cod_associazione                  VARCHAR(30),
    invoice_number                    VARCHAR(20),
    ldv_partner_master                VARCHAR(30),
    -- mittente
    mitt_id                           CHAR(16),
    mitt_intestatario                 VARCHAR(50),
    mitt_referente                    VARCHAR(50),
    mitt_indirizzo                    VARCHAR(255),
    mitt_cap                          VARCHAR(10),
    mitt_citta                        VARCHAR(50),
    mitt_provincia                    VARCHAR(3),
    mitt_nazione                      VARCHAR(3),
    mitt_telefono                     VARCHAR(30),
    mitt_cellulare                    VARCHAR(20),
    mitt_fax                          VARCHAR(20),
    mitt_email                        VARCHAR(50),
    mitt_info1                        VARCHAR(50),
    mitt_info2                        VARCHAR(50),
    -- destinatario
    dest_id                           CHAR(16),
    dest_intestatario                 VARCHAR(80),
    dest_referente                    VARCHAR(50),
    dest_indirizzo                    VARCHAR(255),
    dest_cap                          VARCHAR(10),
    dest_citta                        VARCHAR(50),
    dest_provincia                    VARCHAR(25),
    dest_nazione                      VARCHAR(3),
    dest_telefono                     VARCHAR(15),
    dest_cellulare                    VARCHAR(20),
    dest_fax                          VARCHAR(20),
    dest_email                        VARCHAR(50),
    dest_id_fisc                      VARCHAR(25),
    dest_info1                        VARCHAR(50),
    dest_info2                        VARCHAR(50),
    dest_vicino                       VARCHAR(80),
    -- collo
    numero_colli                      VARCHAR(5),
    numero_colli_parz                 VARCHAR(5),
    peso_colli                        VARCHAR(10),
    dim_h                             DECIMAL(5,2),
    dim_l                             DECIMAL(5,2),
    dim_w                             DECIMAL(5,2),
    tipo_contenuto                    CHAR(1),
    id_tipo_imballo                   CHAR(2),
    contenuto                         VARCHAR(50),
    valore_dich                       DECIMAL(8,3),
    valuta                            VARCHAR(3),
    -- contrassegno, assicurata, oneri
    flag_contr                        CHAR(1),
    cod_tipo_pagamento                CHAR(3),
    importo_contrass                  DECIMAL(8,3),
    importo_ass                       DECIMAL(8,3),
    is_ass_percentuale                CHAR(1),
    pag_oneri                         CHAR(4),
    -- consegna e instradamento
    id_filiale                        CHAR(2),
    id_fil_dest                       CHAR(2),
    cod_giro                          CHAR(3),
    cod_ind_dest                      VARCHAR(20),
    cod_uff_frazionario               VARCHAR(11),
    barcode_servizio                  CHAR(3),
    cod_bc_cliente                    CHAR(3),
    dettaglio_bs                      CHAR(6),
    mancata_consegna                  VARCHAR(1),
    id_cons                           CHAR(2),
    note                              VARCHAR(80),
    note_ritiro                       VARCHAR(30),

    -- 3. colonne di normalizzazione (come sew_spedizioni_work)
    mitt_descrizione_normalizzazione  VARCHAR(255),
    dest_descrizione_normalizzazione  VARCHAR(255),
    mitt_telefono_tipo                VARCHAR(20),
    mitt_cellulare_tipo               VARCHAR(20),
    mitt_telefono_normalizzato_tipo   VARCHAR(20),
    mitt_cellulare_normalizzato_tipo  VARCHAR(20),
    dest_telefono_tipo                VARCHAR(20),
    dest_cellulare_tipo               VARCHAR(20),
    dest_telefono_normalizzato_tipo   VARCHAR(20),
    dest_cellulare_normalizzato_tipo  VARCHAR(20),

    PRIMARY KEY (progressivo) CONSTRAINT pk_sew_sped_integr
);

CREATE UNIQUE INDEX ix_sew_sped_integr_ldv    ON sew_spedizioni_integrazioni (id_ldv);
CREATE INDEX        ix_sew_sped_integr_fonte  ON sew_spedizioni_integrazioni (fonte, data_ins_integr);
CREATE INDEX        ix_sew_sped_integr_pread  ON sew_spedizioni_integrazioni (id_preadvising);
```

| Colonna tecnica | Uso |
|---|---|
| `progressivo` | Chiave tecnica `SERIAL8`. È anche il watermark naturale per chi leggerà la tabella a valle |
| `id_preadvising` | Collega la riga alla storia del preadvising in Mongo (eventi, stati, errori) |
| `fonte` | `B`, `C`, `M`, `N`, ricavata da `id_canale` (`UPS`→B, `RAM`→C, `PAE`→M, `PAC`→N). È la sigla `proc` delle procedure, comoda per confronti con lo storico di `ana_ldv_online_out_tot` |
| `chiave_sorgente` | Chiave del record di origine, per risalire alla riga sorgente (§9.2) |
| `data_rif_sorgente` | Data della riga sorgente usata come watermark. Serve perché `data_ins` la scrive il consumer con l'ora corrente, come in `sew_spedizioni` |
| `data_ins_integr` | Istante di scrittura del consumer |

`chiave_sorgente` e `data_rif_sorgente` devono viaggiare nel tracciato. Il producer le mette in due campi tecnici del
messaggio, che la catena porta fino al consumer senza modificarli. La proposta è `spedizione.rif_prodotto_cliente` per
la chiave e `spedizione.data_inserimento` per la data; da verificare in T-5 che arrivino intatti a valle.

**Indice unico su `id_ldv`:** è corretto anche per M, perché madre e sticker hanno LDV diverse. Se in futuro una fonte
portasse più righe per la stessa LDV, l'indice andrebbe esteso a `(id_ldv, id_canale)`.

Il DDL va in `ce-db-sync/sql/ddl/ddl_sew_spedizioni_integrazioni.sql` e lo esegue il DBA Informix su svil, collaudo e
produzione.

### 9.2 Da dove arriva ogni campo

Il percorso di ogni campo è: **colonna sorgente → alias della SELECT (§4) → campo del tracciato → (catena: normalizzazione)
→ colonna della tabella**. Nella tabella che segue:
- "consumer" indica un valore che il consumer calcola o mette fisso, come fa oggi `consumer-sew_sped`;
- "norm." indica che il consumer scrive il valore normalizzato dalla catena, se c'è, altrimenti quello originale;
- `—` indica una colonna vuota per quella fonte.

**Identificativi e spedizione**

| Colonna | Campo del tracciato | B (UPS) | C (RAM) | M (PAE) | N (PAC) |
|---|---|---|---|---|---|
| `id_ldv` | `collo.id_ldv` | `ups_bz0_arch.z_label` | `cco_anagrafica.id_ldv_pa` | `stampa_ldv_pa.ldv`; per lo sticker `stampa_ldv_pa_sticker.sticker` | `spedizioni.lettera_di_vettura` |
| `id_ldv_madre` | `collo.id_ldv_madre` | `z_label_iniziale` se i colli sono più di 1 | — | per lo sticker `stampa_ldv_pa.ldv` | — |
| `id_canale` | `id_canale` | `'UPS'` | `'RAM'` | `'PAE'` | `'PAC'` |
| `fonte` | (da `id_canale`, consumer) | `B` | `C` | `M` | `N` |
| `chiave_sorgente` | campo tecnico (§9.1) | `z_label` | `id_ldv_pa` | `ldv` (+ `sticker`) | `ritiri.id_ritiro` |
| `data_rif_sorgente` | campo tecnico (§9.1) | `ups_bz0_arch.data_ins` | `cco_anagrafica.data_stampa` | `stampa_ldv_pa.data_ins_dati` | `ritiri.data_ritiro` |
| `id_preadvising` | `id_preadvising` | UUID generato dal producer | ← | ← | ← |
| `cod_servizio` | `spedizione.codice_servizio` | `'UPS'` | `'RITORNO AMMINISTRATIVO'` | `'PORTO ASSEGNATO'` | `'PORTO ASSEGNATO'` |
| `id_prodotto` | `spedizione.codice_prodotto` | `'441'` (con sticker) / `'328'` | — (o `Db_Id_Prodotto`, P-3) | — (o `Db_Id_Prodotto`, P-3) | — |
| `numero_colli` | `spedizione.numero_colli` | `shipment_package_ccl_quantity` (vuoto/0 → 1) | `'1'` | `stampa_ldv_pa.numero_colli` (0 → 1) | `spedizioni.numero_totale_colli` (0 → 1) |
| `peso_colli` | `collo.peso` | — | — | `stampa_ldv_pa.peso` | `spedizioni.peso` |
| `data_emissione` | `spedizione.data_spedizione` | consumer: data odierna (la SELECT non la manda) | ← | ← | ← |
| `data_ins` | — | consumer: istante di scrittura | ← | ← | ← |
| `note` | `consegna.note` | `''` | `''` | `'CCR - '` se cliente CCR; nota di blocco (§3.5) | `'CCR - '` se cliente CCR |
| `num_ordine`, `cod_rif_collo`, `contenuto`, `dim_*`, `valore_dich` | `rif_spedizione`, `collo.id_collo`, `descrizione_contenuto`, `collo.*`, `valore` | — | — | — | — |

**Contrassegno e assicurata**

| Colonna | Campo del tracciato | B | C | M | N |
|---|---|---|---|---|---|
| `flag_contr` | `contrassegno.flag` | `'S'` se `cco_ups_carica_lista_arch.eur` > 0, altrimenti `'N'` | `'N'` (consumer) | `'N'` | `'N'` |
| `importo_contrass` | `contrassegno.importo_contrassegno` | `cco_ups_carica_lista_arch.eur` (euro) | 0 (consumer) | 0 | 0 |
| `cod_tipo_pagamento` | `contrassegno.tipo_pagamento_contrassegno` | `cco_ups_carica_lista_arch.id_mod_pagamento`; vuoto con contrassegno → `'VAR'` | `''` | `''` | `''` |
| `importo_ass`, `is_ass_percentuale` | `assicurata.*` | consumer: 0 e `'N'` | ← | ← | ← |
| `valuta` | `internazionale.valuta` | consumer: `'EU'` | ← | ← | ← |

**Cliente pagante**

| Colonna | Campo del tracciato | B | C | M | N |
|---|---|---|---|---|---|
| `id_anagrafico_cen` | `cliente.id_anagrafico_cen` | — | — | `cen_anagrafica.id_anagrafico` (via `ritiri.id_cliente_pa` → `clienti`) | `cen_anagrafica.id_anagrafico` del destinatario, altrimenti del mittente |
| `id_cliente` | `cliente.id_cliente` | — | — | — (PA-17) | — |
| `id_postazione` | `cliente.id_postazione` | — (o `db_CercaVendita`, P-3) | — (P-3) | — (P-3) | — |
| P.IVA e CF (solo nel tracciato, nessuna colonna in tabella) | `cliente.partita_iva`, `codice_fiscale` | — | — | `cen_anagrafica`, solo se di 11 / 16 caratteri | idem |

**Mittente**

| Colonna | Campo del tracciato | B | C | M | N |
|---|---|---|---|---|---|
| `mitt_intestatario` | `mittente.ragione_sociale` | `shipper_name` | `'FILIALE DI ' ‖ net_filiali.nome_fil` | `stampa_ldv_pa.ragione_sociale_mitt` | `clienti.ragione_sociale` dell'indirizzo `ritiri.id_indirizzo` |
| `mitt_referente` | `mittente.referente` | — | come intestatario | come intestatario | come intestatario |
| `mitt_indirizzo` | `mittente.indirizzo` (norm.) | `address_line_1..3` | `net_filiali.dett_indirizzo` | `tipo_via_mitt ‖ indirizzo_mitt ‖ civico_mitt` | `tipi_via.descrizione ‖ strade.indirizzo ‖ indirizzi.numero` |
| `mitt_cap` | `mittente.cap` (norm.) | `postal_code` | `net_filiali.cap` | `SUBSTR(cap_mitt,1,5)` | `SUBSTR(strade.cap,5,5)` |
| `mitt_citta` | `mittente.localita` (norm.) | `city` | `net_filiali.localita` | `localita_mitt` | `strade.localita` |
| `mitt_provincia` | `mittente.provincia` (norm.) | `state_code` | `net_filiali.prov` | `provincia_mitt` | `strade.provincia` |
| `mitt_nazione` | `mittente.codice_nazione` | — (PA-13) | `'IT'` | `'IT'` | `'IT'` |
| `mitt_telefono`, `mitt_cellulare`, `mitt_email`, `mitt_info*` | `mittente.*` | — | — | — | — |

**Destinatario**

| Colonna | Campo del tracciato | B | C | M | N |
|---|---|---|---|---|---|
| `dest_intestatario` | `destinatario.ragione_sociale` | `consignee_name` | `cco_anagrafica.ragione_sociale` | `ragione_sociale_dest` | `clienti.ragione_sociale` dell'indirizzo `ritiri.id_indirizzo_p` |
| `dest_referente` | `destinatario.referente` | — | come intestatario | come intestatario | come intestatario |
| `dest_indirizzo` | `destinatario.indirizzo` (norm. + civico) | `consignee_address_line1..3` | `cco_anagrafica.indirizzo` | `tipo_via_dest ‖ indirizzo_dest ‖ civico_dest` | `tipi_via ‖ strade ‖ indirizzi.numero` |
| `dest_cap` | `destinatario.cap_normalizzato` | `consignee_postal_code` | `cco_anagrafica.cap` | `SUBSTR(cap_dest,1,5)` | `SUBSTR(strade.cap,5,5)` |
| `dest_citta` | `destinatario.localita` (norm.) | `consignee_city` | `cco_anagrafica.localita` | `localita_dest` | `strade.localita` |
| `dest_provincia` | `destinatario.provincia` (norm.) | `consignee_state_code` | `cco_anagrafica.provincia` | `provincia_dest` | `strade.provincia` |
| `dest_nazione` | `destinatario.codice_nazione` | `'IT'` | `'IT'` | `'IT'` | `'IT'` |
| `dest_telefono`, `dest_cellulare`, `dest_email`, `dest_info*`, `dest_vicino`, `dest_id*` | `destinatario.*` | — | — | — | — |

**Instradamento e valori fissi del consumer**

| Colonna | Origine (uguale per tutte le fonti) |
|---|---|
| `cod_giro`, `id_fil_dest` | Consumer: `matrice` su CAP e località normalizzati del destinatario (`cliRecgiro`) |
| `id_filiale` | `consegna.filiale_ritiro`, vuota per queste fonti |
| `barcode_servizio` | `consegna.codice_servizio_accessorio`: `'BLS'` per il cliente in blocco (M), altrimenti vuoto |
| `flag_pread_new` | `'S'` |
| `id_gruppo` | `'GRP0610100000002'`, come `consumer-sew_sped` (da confermare per queste fonti) |
| `id_utente` | `1`, come `consumer-sew_sped` |
| `ultimo_stato` | `'STA'` |
| `mitt_email`, `mitt_fax`, `dest_fax`, `id_aggregazione`, `id_anagrafico`, `id_centro_costo`, `id_cons`, `invoice_number` | `' '`, come `consumer-sew_sped` |
| colonne del gruppo 3 | Esiti della normalizzazione della catena (`descrizione_normalizzazione`, `*_tipo`) |

### 9.3 Dimensionamento

> **Misurato l'11/12/2026** (ultimo mese, stessi filtri del §4): circa 835.000 righe al mese (sticker di M compresi),
> proiezione di circa 10,2 milioni all'anno, di cui il 97% da B. Dettaglio, proiezione e query semplificate in
> [`dimensionamento.md`](dimensionamento.md).

Le righe della nuova tabella sono tante quante le LDV pubblicate dalle quattro SELECT. Per M si aggiungono gli sticker,
per B si tolgono i duplicati di join. Le query seguenti contano i volumi alla fonte con gli stessi filtri del §4.
Sono di sola lettura e vanno eseguite su produzione: se le tabelle sono grandi, conviene lanciarle fuori orario.

**Righe al giorno, ultimi 90 giorni, per fonte:**

```sql
-- B: UPS verso Italia (LDV distinte al giorno)
SELECT DATE(a.data_ins) AS giorno, COUNT(DISTINCT TRIM(a.z_label)) AS ldv
  FROM ups_bz0_arch a
 WHERE a.data_ins >= TODAY - 90 UNITS DAY
   AND a.shipment_destination_country_code = 'IT'
 GROUP BY 1 ORDER BY 1;

-- C: ritorno amministrativo (LDV di ritorno distinte al giorno)
SELECT DATE(a.data_stampa) AS giorno, COUNT(DISTINCT a.id_ldv_pa) AS ldv
  FROM cco_anagrafica a
 WHERE a.data_stampa >= TODAY - 90 UNITS DAY
   AND a.id_ldv_pa IS NOT NULL
 GROUP BY 1 ORDER BY 1;

-- M: porto assegnato ERMES, LDV madri
SELECT DATE(a.data_ins_dati) AS giorno, COUNT(DISTINCT a.ldv) AS ldv
  FROM stampa_ldv_pa a
 WHERE a.data_ins_dati >= TODAY - 90 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> ''
 GROUP BY 1 ORDER BY 1;

-- M: sticker (righe in più rispetto alle madri)
SELECT DATE(a.data_ins_dati) AS giorno, COUNT(DISTINCT s.sticker) AS sticker
  FROM stampa_ldv_pa a
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
 WHERE a.data_ins_dati >= TODAY - 90 UNITS DAY
 GROUP BY 1 ORDER BY 1;

-- N: porto assegnato cartaceo (LDV al giorno di ritiro)
SELECT r.data_ritiro AS giorno, COUNT(DISTINCT sp.lettera_di_vettura) AS ldv
  FROM ritiri r
  JOIN spedizioni sp ON sp.id_ritiro = r.id_ritiro_ch
 WHERE r.data_ritiro >= TODAY - 90 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status   = '100'
   AND r.flag_attivo = 'S'
   AND sp.lettera_di_vettura LIKE 'C%'
 GROUP BY 1 ORDER BY 1;
```

**Sintesi per fonte: media, picco giornaliero e totale annuo** (esempio su B, le altre si ottengono cambiando la
sottoquery con quella della fonte):

```sql
SELECT 'B' AS fonte,
       ROUND(AVG(ldv),0) AS media_giorno,
       MAX(ldv)          AS picco_giorno,
       SUM(ldv)          AS totale_periodo,
       ROUND(SUM(ldv) * 365 / COUNT(*),0) AS stima_anno
  FROM ( SELECT DATE(a.data_ins) AS giorno, COUNT(DISTINCT TRIM(a.z_label)) AS ldv
           FROM ups_bz0_arch a
          WHERE a.data_ins >= TODAY - 365 UNITS DAY
            AND a.shipment_destination_country_code = 'IT'
          GROUP BY 1 ) t;
```

**Confronto con quanto le procedure scrivono oggi** (verifica incrociata dei conteggi):

```sql
SELECT proc, DATE(data_insert_tab) AS giorno, COUNT(*) AS righe
  FROM ana_ldv_online_out_tot
 WHERE proc IN ('B','C','M','N')
   AND data_insert_tab >= TODAY - 90 UNITS DAY
 GROUP BY 1, 2 ORDER BY 2, 1;
```

**Duplicati di join per B** (righe che il validatore scarterebbe come `099`):

```sql
SELECT COUNT(*) AS z_label_con_piu_righe
  FROM ( SELECT a.z_label
           FROM ups_bz0_arch a
           LEFT OUTER JOIN cco_ups_carica_lista_arch b ON b.num_tracking = a.z_label
          WHERE a.data_ins >= TODAY - 90 UNITS DAY
            AND a.shipment_destination_country_code = 'IT'
          GROUP BY a.z_label HAVING COUNT(*) > 1 ) t;
```

**Dimensione della riga:** il riferimento è la riga reale di `sew_spedizioni_work`, che ha quasi le stesse colonne.

```sql
SELECT tabname, rowsize, nrows, npused,
       ROUND(npused * 2048 / NULLIF(nrows,0), 0) AS byte_medi_per_riga   -- pagina da 2 KB: verificare
  FROM systables
 WHERE tabname IN ('sew_spedizioni_work','sew_spedizioni','ana_ldv_online_out_tot');
```

`rowsize` è la dimensione massima della riga. Con le colonne VARCHAR l'occupazione reale è quella media
(`byte_medi_per_riga`), aggiornata all'ultimo `UPDATE STATISTICS`.

**Stima:** righe all'anno (somma delle `stima_anno` delle quattro fonti) × byte medi per riga × 1,3 per gli indici
(4 indici compresa la chiave primaria, di cui uno unico su `id_ldv`). Per l'extent iniziale conviene prevedere un anno di righe e decidere con il
DBA se servono una retention o una storicizzazione dopo la trasmissione verso SEW (fase successiva).

---

## 10. Passaggio dalle procedure al nuovo flusso

Lo schedulatore che oggi lancia le procedure resta fuori dal progetto. Il producer ha una schedulazione propria (§3.3)
e al passaggio basta spegnere il timer delle quattro procedure (DP-9).

1. **Prerequisiti in svil e collaudo:**
   - tabella (§9) e topic (§7.3);
   - configurazione e rilascio di validatore, `ce-dichiarato-ldv`, orchestratore, smistatore e monitoraggio per il
     canale `SDA_INT`;
   - consumer integrazioni.
2. **Watermark iniziale** (serve anche per la prova: senza la riga la fonte non parte): inserire in `properties_pt_online` le quattro righe (`area='preadvising'`,
   `classe='INT_...'`, `chiave='data_ins'`).
   - B, C e M: la fine dell'ultimo periodo di `clicon_sew_fil_log` elaborato dalle procedure.
   - N: il giorno dell'ultimo giro (mezzanotte).
3. **Producer in prova:** con `producer.send.enabled=false` il producer scrive nel log il JSON che manderebbe, senza
   inviarlo, non aggiorna il watermark, non scrive `ft_evento` e fa un solo lotto. Si controllano i payload delle
   quattro fonti, compreso un cliente in blocco per M.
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
| T-4 | Smistatore: messaggio su `preadvising.completed.integrazioni` e **non** su `completed.sda`; traccia sul topic dei palmari **reali**, con prodotto e note mappati come SDA | topic, log |
| T-5 | Riga in `sew_spedizioni_integrazioni` con `id_canale`, `id_preadvising`, giro e filiale valorizzati | Informix svil |
| T-6 | Secondo invio della stessa LDV → `099` sul validatore, nessuna seconda riga | log, Informix |
| T-7 | M con sticker: un evento e una riga per la madre e per ogni sticker, `id_ldv_madre` corretto | Informix, Mongo |
| T-8 | B con contrassegno: `flag_contr='S'`, `importo_contrass` in euro, `cod_tipo_pagamento` corretto | Informix |
| T-9 | Watermark: avanzamento corretto in `properties_pt_online`; lotto pieno con pari merito, invio fallito che non fa avanzare il watermark (§3.6) | Informix |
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
| Topic | `preadvising.completed.integrazioni` | Segue `preadvising.completed.sda` e `.poste`: si capisce subito che è un'uscita dello smistatore |
| Consumer | `consumer-sew_sped-integr` (modulo, group-id e client-id) | Modulo dedicato (DP-2) |
| Producer | `producer-sew-sped-integr` (modulo); properties `producer-sew-sped-integr.xml` (B, C, M) e `producer-sew-sped-integr-pac.xml` (N) | Modulo dedicato (DP-2), due schedulazioni |
| Classi watermark | `INT_UPS_BZ0_ARCH`, `INT_CCO_ANAGRAFICA`, `INT_STAMPA_LDV_PA`, `INT_RITIRI_PAC` | Prefisso comune, nome della tabella sorgente |

Vincoli rispettati: gli `id_canale` stanno nei 3 caratteri di `sew_spedizioni.id_canale` e non collidono con quelli in
uso (`TFI`, `TWS`, `BNC`, `WS`, `MYS`, `IWN`). Il canale non collide con i canali esistenti.

### 13.2 Decisioni prese (10-11/12/2026)

| Era | Decisione |
|---|---|
| PA-1 (chiamante delle procedure) | Non serve: il producer ha la sua schedulazione. Al passaggio si spegne il timer delle procedure (DP-9, §10) |
| PA-2 (lettura a valle della nuova tabella) | Fase successiva (DP-9) |
| PA-3 (palmari su business simulation) | Canale dedicato `SDA_INT`, fuori da `CANALI_BS_PALMARI` (DP-1, §7.4) |
| PA-5 (sticker di M) | Eventi separati: madre più ogni sticker (DP-8) |
| PA-8 (cliente in blocco) | Verifica del blocco nel producer prima dell'invio (DP-7, §3.5) |
| PA-11 (nomi) | Proposta al §13.1, da concordare |
| Colonne `flag_trasmesso_sew`, `data_trasmesso_sew` | Colonne di trasmissione verso SEW tolte, decisione di Diego 11/12/2026: la lettura a valle è una fase successiva (DP-9) e le colonne che servono si aggiungeranno allora. La tabella ha 107 colonne (6 tecniche) e 4 indici compresa la chiave primaria |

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
| PA-19 | Trasporto di `chiave_sorgente` e `data_rif_sorgente` nel tracciato fino al consumer | Proposta del §9.1 (`rif_prodotto_cliente`, `data_inserimento`), da verificare in T-5 | sviluppo |
| PA-20 | Progressivo al posto delle date per B, C, M | Eseguire la query sul catalogo del §4.0 | DBA / sviluppo |
| PA-21 | Dimensionamento della tabella | Misurato l'11/12: ~10,2 milioni di righe all'anno, 97% da B ([`dimensionamento.md`](dimensionamento.md)). Mancano LDV distinte di B e byte per riga; poi extent e retention con il DBA | DBA / Diego |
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
