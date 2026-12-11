# 138972 – Dimensionamento di `sew_spedizioni_integrazioni`

Conteggi eseguiti in produzione l'11/12/2026 (sola lettura), sull'ultimo mese, con gli stessi filtri delle SELECT di
estrazione del producer (`dichiarato-non-standard.md` §4). Proiezione sull'anno: conteggio × 365 / 30.

## 1. Risultati

| Fonte | `id_canale` | Ultimo mese | Media al giorno | Proiezione annua | Quota |
|---|---|---:|---:|---:|---:|
| B – UPS verso Italia | `UPS` | 808.157 | 26.939 | 9.832.577 | 96,8% |
| C – Ritorno amministrativo | `RAM` | 9.202 | 307 | 111.958 | 1,1% |
| M – Porto assegnato ERMES (madri) | `PAE` | 8.167 | 272 | 99.365 | 1,0% |
| M – sticker | `PAE` | 4.594 | 153 | 55.894 | 0,6% |
| N – LDV cartacee porto assegnato | `PAC` | 4.433 | 148 | 53.935 | 0,5% |
| **Totale** | | **834.553** | **27.818** | **10.153.729** | |

Senza B il totale è di 26.396 righe al mese, circa 321.000 all'anno.

## 2. Lettura dei numeri

- **B fa quasi tutto il volume.** Il dimensionamento della tabella dipende di fatto solo da B.
- **B può contenere ripetizioni.** La query conta le righe di `ups_bz0_arch`, non le LDV distinte. Se la stessa
  `z_label` compare più volte, il producer pubblica più messaggi: le copie vengono scartate come `099` dal validatore e
  non finiscono in tabella. Le righe in tabella possono quindi essere meno di quelle contate.
- **Il mese misurato è un mese di picco.** La finestra 11/11–11/12 comprende Black Friday e l'inizio del periodo
  natalizio. La proiezione annua va letta come limite alto.
- **Sticker di M.** Ogni sticker è una riga in più (DP-8): 4.594 al mese, circa 0,56 sticker per madre. Pesano lo
  0,6% del totale.
- **N giornaliero (PA-10).** Circa 150 LDV al giorno: il giro unico senza `FIRST` non è un problema.

## 3. Conseguenze

**Occupazione.** Il valore reale dei byte per riga va confermato con il DBA. Nel frattempo, ecco due ipotesi su 10,2 milioni di righe all'anno:

| Byte medi per riga | Dati | Con indici (× 1,3) |
|---:|---:|---:|
| 1.000 | ~10 GB | ~13 GB |
| 2.000 | ~20 GB | ~26 GB |

Con questi volumi la tabella cresce di 10-25 GB all'anno. La retention o la storicizzazione dopo la trasmissione verso
SEW vanno concordate con il DBA prima dell'avvio, non dopo (PA-21).

**Producer.** B porta in media circa 19 righe al minuto, con picchi più alti nelle ore di carico. Con `limite` 500 e
`max-lotti` 20, ogni giro può smaltire fino a 10.000 righe per fonte. Con un giro ogni pochi minuti la capacità basta,
anche per recuperare qualche ora di arretrato.

**Catena preadvising.** Circa 27.000 messaggi al giorno in più su `preadvising.pre-enrichment` e sui topic a valle.
Va verificato che validatore, orchestratore e smistatore reggano questo volume aggiuntivo sul canale `SDA_INT`.

## 4. Query

Le query usano gli stessi filtri del §4 di `dichiarato-non-standard.md`, con due differenze:
- al posto del watermark c'è una finestra fissa di 30 giorni;
- le JOIN che servono solo ad anagrafiche e indirizzi sono tolte.

Per l'anno si sostituisce `30` con `365`.

```sql
-- B  UPS verso Italia (la LEFT JOIN su cco_ups_carica_lista_arch non filtra)       → 808.157
SELECT COUNT(*)
  FROM ups_bz0_arch a
 WHERE a.data_ins >= TODAY - 30
   AND a.shipment_destination_country_code = 'IT'
   AND NOT ( LENGTH(TRIM(a.z_label)) = 11
             AND TRIM(a.z_label) NOT MATCHES '[A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' );

-- C  Ritorno amministrativo: una riga per id_ldv_pa                                  → 9.202
SELECT COUNT(DISTINCT a.id_ldv_pa)
  FROM cco_anagrafica a
 WHERE a.data_stampa >= TODAY - 30
   AND a.id_ldv_pa IS NOT NULL;

-- M  Porto assegnato ERMES, madri                                                   → 8.167
SELECT COUNT(*)
  FROM stampa_ldv_pa a
 WHERE a.data_ins_dati >= TODAY - 30
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- M  Porto assegnato ERMES, sticker (un evento per sticker)                         → 4.594
SELECT COUNT(*)
  FROM stampa_ldv_pa a
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
 WHERE a.data_ins_dati >= TODAY - 30
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- N  LDV cartacee in porto assegnato (finestra D-30 … D-1)                          → 4.433
SELECT COUNT(*)
  FROM ritiri r
  JOIN spedizioni sp ON sp.id_ritiro = r.id_ritiro_ch
 WHERE r.data_ritiro >= TODAY - 30
   AND r.data_ritiro <= TODAY - 1
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status   = '100'
   AND r.flag_attivo = 'S'
   AND sp.lettera_di_vettura LIKE 'C%';
```

## 5. DDL della tabella

Copia di `sql/ddl/ddl_sew_spedizioni_integrazioni.sql` (ce-db-sync, develop, commit `135d3f8`): 107 colonne,
4 indici compresa la chiave primaria. Il file nel repo resta la fonte da eseguire.

```sql
-- sew_spedizioni_integrazioni: dichiarato non standard (fonti B UPS, C ritorno amministrativo,
-- M porto assegnato ERMES, N porto assegnato cartaceo) scritto da consumer-sew_sped-integr.
-- Iniziativa 138972. Progetto: sda-iniziative/iniziative/138972/dichiarato-non-standard.md (par. 9).
-- Gruppo 2: stessi nomi e tipi di sew_spedizioni; gruppo 3: colonne di normalizzazione di sew_spedizioni_work.
-- Prima del rilascio riallineare i tipi con dbschema -t sew_spedizioni e dbschema -t sew_spedizioni_work.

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


-- Righe di watermark del producer-sew-sped-integr: valori da impostare al passaggio,
-- con l'istante da cui le procedure clicon_selez_dati_sew_pre_fil_sub_b/c/m/n smettono di girare.
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_UPS_BZ0_ARCH',   'data_ins', 'AAAA-MM-GG hh:mm:ss');
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_CCO_ANAGRAFICA', 'data_ins', 'AAAA-MM-GG hh:mm:ss');
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_STAMPA_LDV_PA',  'data_ins', 'AAAA-MM-GG hh:mm:ss');
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_RITIRI_PAC',     'data_ins', 'AAAA-MM-GG 00:00:00');
```
