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
