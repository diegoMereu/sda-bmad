-- =====================================================================================================
-- 138972 Dichiarato non standard - insert puntuali per le fonti che non sono risalite: M (PAE), C (RAM), N (PAC)
-- Informix di COLLAUDO. QUESTO SCRIPT SCRIVE: non eseguirlo in produzione.
--
-- Sostituisce le parti M, C e N di collaudo-pae-insert.sql e collaudo-altre-fonti-insert.sql.
-- NESSUN SEGNAPOSTO: gli id assegnati da Informix (cliente, ritiro) si collegano con UPDATE ... = (SELECT ...).
-- Dati anonimi: anagrafica, cliente, ragioni sociali, vie e LDV inventati; CAP e localita' veri.
--
-- Perche' non erano risalite (21/12): negli script precedenti i segnaposto erano tra apici ('<ID_RITIRO>',
-- '<ID_RITIRO_N>', '<COD_FIL>'). Se uno resta non sostituito l'insert passa lo stesso, ma la riga non esce dalla
-- SELECT del producer:
--   M  stampa_ldv_pa.id_ritiro non numerico: scartato da isnumber(...) = 0, e la join b.id_ritiro = a.id_ritiro
--      puo' dare errore di conversione (-1213) per TUTTA la fonte ("fonte pae interrotta" nel log)
--   N  spedizioni.id_ritiro <> ritiri.id_ritiro_ch: la join non trova niente
--   C  cco_incassato andato in duplicato: senza incasso la join non trova niente
-- Il passo 0 lo conferma sui dati che hai gia' inserito.
--
-- Ordine: 0 (lettura) -> 1 pulizia -> 2..4 insert -> 5 collegamenti -> 6 date e watermark (SUBITO prima del giro)
-- -> 7 verifica -> giro del producer con fonti=ups,ram,pae,pac.
-- Attesi su preadvising.pre-enrichment: 7 PAE (5 LDV + 2 sticker), 2 RAM, 2 PAC.
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- 0. Diagnosi sui dati gia' inseriti (sola lettura)
-- -----------------------------------------------------------------------------------------------------
-- 0.1 watermark: ci devono essere le 4 righe
SELECT classe, chiave, valore FROM properties_pt_online
 WHERE area = 'preadvising'
   AND classe IN ('INT_UPS_BZ0_ARCH','INT_CCO_ANAGRAFICA','INT_STAMPA_LDV_PA','INT_RITIRI_PAC');

-- 0.2 M: id_ritiro deve essere numerico (isnumber = 0) e uguale all'id del ritiro PRV138972001
SELECT ldv, id_ritiro, isnumber(TRIM(id_ritiro)) AS isnumber_0_ok, data_ins_dati
  FROM stampa_ldv_pa WHERE ldv LIKE 'C9000999000%';
SELECT cod_prenotaz, id_ritiro, id_ritiro_ch, id_cliente_pa, id_status, data_ritiro, id_indirizzo, id_indirizzo_p
  FROM ritiri WHERE cod_prenotaz IN ('PRV138972001','PRV138972002');
SELECT id_cliente, codice_cliente FROM clienti WHERE codice_cliente = '999999990001';
SELECT id_anagrafico, codice_cliente FROM cen_anagrafica WHERE codice_cliente = '999999990001';

-- 0.3 M: controllo del blocco cliente, identico a quello del producer. Se va in errore, e' questo che ferma
--     tutta la fonte PAE (fonte.pae.blocco-cliente=true): mandami l'errore.
SELECT FIRST 1 'x' FROM cen_blocchi_cliente_attivi
 WHERE id_anagrafico = 'AN2026122199000000001' AND data_a IS NULL AND id_livello = '001';

-- 0.4 N: spedizioni.id_ritiro deve essere uguale a ritiri.id_ritiro_ch
SELECT id_ritiro, lettera_di_vettura FROM spedizioni WHERE lettera_di_vettura LIKE 'C9000999200%';

-- 0.5 C: incassi e anagrafiche di prova
SELECT id_incassato, id_filiale FROM cco_incassato WHERE id_incassato IN (913897201, 913897202);
SELECT id_ldv_pa, id_incassato, data_stampa FROM cco_anagrafica WHERE id_ldv_pa LIKE 'C9000999100%';

-- 0.6 colonne NOT NULL di spedizioni (se l'insert del passo 4 da' -391, questa dice cosa manca)
SELECT c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname = 'spedizioni'
 ORDER BY c.colno;


-- -----------------------------------------------------------------------------------------------------
-- 1. Pulizia dei dati di prova precedenti (solo codici di prova)
-- -----------------------------------------------------------------------------------------------------
DELETE FROM stampa_ldv_pa_sticker WHERE ldv = 'C900099900005';
DELETE FROM stampa_ldv_pa         WHERE ldv IN ('C900099900001','C900099900002','C900099900003','C900099900004','C900099900005');
DELETE FROM spedizioni            WHERE lettera_di_vettura IN ('C900099920001','C900099920002');
DELETE FROM ritiri                WHERE cod_prenotaz IN ('PRV138972001','PRV138972002');
DELETE FROM clienti               WHERE codice_cliente = '999999990001';
DELETE FROM cen_anagrafica        WHERE id_anagrafico = 'AN2026122199000000001';
DELETE FROM cco_anagrafica        WHERE id_ldv_pa IN ('C900099910001','C900099910002');
DELETE FROM cco_incassato         WHERE id_incassato IN (913897201, 913897202);
-- riga di prova finita con id 0 nel tentativo precedente (solo se 0.5 non la mostra come dato reale)
-- DELETE FROM cco_incassato WHERE id_incassato = 0;


-- -----------------------------------------------------------------------------------------------------
-- 2. M - anagrafica, cliente, ritiri (M e N), LDV ERMES e sticker
-- -----------------------------------------------------------------------------------------------------
INSERT INTO cen_anagrafica (id_anagrafico, codice_cliente, ragione_sociale, codice_fiscale, id_cat_merc, id_tipo_iva,
       cod_identificativo, piva_cfisc, partita_iva, cod_nazione, data_operazione, id_tipo_cliente, id_filiale,
       id_operatore, id_tipo_identificativo, flag_attiva, codice_gruppo, data_tx, flag_elaborato, id_fil_ins,
       controllo, flag_consenso, flag_personalizzata, flag_economy, numero_pin, data_prima_sottoscrizione,
       data_prima_sottoscrizione_poste, data_prima_sottoscrizione_pcim, modalita_pagamento, conto_bp_cliente)
VALUES ('AN2026122199000000001', '999999990001', 'CLIENTE PROVA INTEGRAZIONI SRL', '99999990001', 'F1', '001',
       '', '99999990001', '99999990001', 'ITA', CURRENT YEAR TO SECOND, '004', 'XX',
       0, 'ITA', 'S', '', CURRENT YEAR TO SECOND, 'X', 'XX',
       0, 'S', 'N', 'N', '0000000000', TODAY,
       NULL, NULL, 'BON', NULL);

INSERT INTO clienti (id_cliente, id_categoria_merce, id_tipo_iva, id_tipo_cliente, piva_cfisc, codice_fiscale,
       ragione_sociale, partita_iva, flag_attivo, flag_cliente, flag_blocco_serviz, flag_mittente, flag_destinatario,
       flag_ritiri_calendario, codice_convenzione, codice_cliente, cod_nazione, altro_id, codice_cliente_ups,
       data_modifica, codice_cliente_poste)
VALUES (0, 'F1', '001', '001', '99999990001', '99999990001',
       'CLIENTE PROVA INTEGRAZIONI SRL', '99999990001', 'S', ' ', 'N', 'N', 'N',
       'N', '', '999999990001', 'ITA', '', '',
       CURRENT YEAR TO SECOND, NULL);

-- ritiro M di oggi (id_cliente_pa 0: lo collega il passo 5)
INSERT INTO ritiri (id_ritiro, id_filiale, id_tipo_ritiro, id_cliente_pa, id_status, data_ritiro, ora_ritiro,
       data_effettuato, ora_effettuato, flag_ritirato, motivo, numero_colli, note, numero_stampe, fascia_oraria_m_p,
       flag_attivo, data_richiesta, rif_cliente, ora_fine_ritiro, peso, id_tipo_spedizione, flag_ldv_elettronica,
       flag_fattura, canale, inviato_avviso, flag_tx_ups, cod_prenotaz, ultimo_status, id_lavorazione)
VALUES (0, 'VA', '002', 0, '100', TODAY, '1400',
       TODAY, '1100', ' ', '', 7, '', 0, 'P',
       'S', CURRENT YEAR TO SECOND, '', '1400', 27.20, '002', 'N',
       'N', 'ERM', 'S', 'N', 'PRV138972001', 'S', 'A');

-- ritiro N di IERI, chiuso (cliente e indirizzi: passo 5)
INSERT INTO ritiri (id_ritiro, id_filiale, id_tipo_ritiro, id_cliente_pa, id_status, id_indirizzo, id_indirizzo_p,
       data_ritiro, ora_ritiro, data_effettuato, ora_effettuato, flag_ritirato, motivo, numero_colli, note,
       numero_stampe, fascia_oraria_m_p, flag_attivo, data_richiesta, rif_cliente, ora_fine_ritiro, peso,
       id_tipo_spedizione, flag_ldv_elettronica, flag_fattura, canale, inviato_avviso, flag_tx_ups, cod_prenotaz,
       ultimo_status, id_lavorazione)
VALUES (0, 'VA', '002', 0, '100', 0, 0,
       TODAY - 1 UNITS DAY, '1400', TODAY - 1 UNITS DAY, '1100', ' ', '', 3, '',
       0, 'P', 'S', CURRENT YEAR TO SECOND - 2 UNITS DAY, '', '1400', 6.50,
       '002', 'N', 'N', 'ERM', 'S', 'N', 'PRV138972002',
       'S', 'A');

-- LDV stampate da ERMES (id_ritiro vuoto: lo collega il passo 5; data_ins_dati: passo 6)
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000001', '', 'VA', '002', 'XXX', NULL,
       'VIA', 'DELLE PROVE', '210400000', 'GERENZANO', 'VA', 'MITTENTE PROVA UNO SRL', 1, '',
       1.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '200980000', 'SESTO ULTERIANO',
       'MI', 'DESTINATARIO PROVA UNO SRL', 'C900099900001', '1', '1', '041', CURRENT YEAR TO SECOND, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '200980000');

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000002', '', 'VA', '002', 'XXX', NULL,
       'VIA', 'DELLE PROVE', '210530000', 'CASTELLANZA', 'VA', 'MITTENTE PROVA DUE SRL', 1, '',
       5.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '961000000', 'SIRACUSA',
       'SR', 'DESTINATARIO PROVA DUE SRL', 'C900099900002', '2', '2', '042', CURRENT YEAR TO SECOND, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '961000000');

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000003', '', 'VA', '002', 'XXX', NULL,
       'VIA', 'DELLE PROVE', '210400000', 'UBOLDO', 'VA', 'MITTENTE PROVA TRE SRL', 1, '',
       0.20, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '290150000', 'CASTEL SAN GIOVANNI',
       'PC', 'DESTINATARIO PROVA TRE SRL', 'C900099900003', '3', '3/T', '045', CURRENT YEAR TO SECOND, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '290150000');

-- con nota (diventa la nota di consegna)
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000004', '', 'VA', '002', 'XXX', NULL,
       'VIA', 'DELLE PROVE', '211000000', 'VARESE', 'VA', 'MITTENTE PROVA QUATTRO SRL', 1, 'RITIRO C/O UFFICIO PROVE',
       1.00, TODAY, '0900', NULL, 'VIA', 'DEI COLLAUDI', '200630000', 'CERNUSCO SUL NAVIGLIO',
       'MI', 'DESTINATARIO PROVA QUATTRO SRL', 'C900099900004', '4', '4', '063', CURRENT YEAR TO SECOND, 0,
       'M', ' ', '   ', '  ', NULL, NULL, 'RIF-PROVA-4',
       'ITALIA', '', '', '200630000');

-- madre con sticker, 3 colli
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000005', '', 'AN', '016', 'XXX', NULL,
       'VIA', 'DELLE PROVE', '600190000', 'SENIGALLIA', 'AN', 'MITTENTE PROVA CINQUE SRL', 3, 'RESO PROVA',
       20.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '200640000', 'GORGONZOLA',
       'MI', 'DESTINATARIO PROVA CINQUE SPA', 'C900099900005', '5', '5', '027', CURRENT YEAR TO SECOND, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '200640000');

INSERT INTO stampa_ldv_pa_sticker (id, ldv, sticker) VALUES (0, 'C900099900005', '999000001');
INSERT INTO stampa_ldv_pa_sticker (id, ldv, sticker) VALUES (0, 'C900099900005', '999000002');


-- -----------------------------------------------------------------------------------------------------
-- 3. C - incassi (id_incassato non seriale: valori fissi di prova; filiale: passo 5) e anagrafiche
-- -----------------------------------------------------------------------------------------------------
INSERT INTO cco_incassato (id_incassato, id_filiale) VALUES (913897201, '');
INSERT INTO cco_incassato (id_incassato, id_filiale) VALUES (913897202, '');

INSERT INTO cco_anagrafica (id_ldv_pa, data_stampa, id_incassato, ragione_sociale, indirizzo, cap, localita, provincia)
VALUES ('C900099910001', CURRENT YEAR TO SECOND, 913897201,
        'DESTINATARIO RITORNO PROVA UNO SRL', 'VIA DEI RITORNI 1', '20121', 'MILANO', 'MI');
INSERT INTO cco_anagrafica (id_ldv_pa, data_stampa, id_incassato, ragione_sociale, indirizzo, cap, localita, provincia)
VALUES ('C900099910002', CURRENT YEAR TO SECOND, 913897202,
        'DESTINATARIO RITORNO PROVA DUE SRL', 'VIA DEI RITORNI 2', '09030', 'ELMAS', 'CA');


-- -----------------------------------------------------------------------------------------------------
-- 4. N - spedizioni del ritiro di ieri (id_ritiro: passo 5). Se da' -391, aggiungere le colonne NOT NULL di 0.6
-- -----------------------------------------------------------------------------------------------------
INSERT INTO spedizioni (id_ritiro, lettera_di_vettura, numero_totale_colli, peso) VALUES ('', 'C900099920001', 1, 2.50);
INSERT INTO spedizioni (id_ritiro, lettera_di_vettura, numero_totale_colli, peso) VALUES ('', 'C900099920002', 2, 4.00);


-- -----------------------------------------------------------------------------------------------------
-- 5. Collegamenti con gli id assegnati da Informix (nessun valore da copiare a mano)
-- -----------------------------------------------------------------------------------------------------
UPDATE ritiri SET id_cliente_pa = (SELECT id_cliente FROM clienti WHERE codice_cliente = '999999990001')
 WHERE cod_prenotaz IN ('PRV138972001','PRV138972002');

UPDATE ritiri SET id_ritiro_ch = id_ritiro WHERE cod_prenotaz IN ('PRV138972001','PRV138972002');

UPDATE stampa_ldv_pa SET id_ritiro = (SELECT id_ritiro_ch FROM ritiri WHERE cod_prenotaz = 'PRV138972001')
 WHERE ldv IN ('C900099900001','C900099900002','C900099900003','C900099900004','C900099900005');

UPDATE spedizioni SET id_ritiro = (SELECT id_ritiro_ch FROM ritiri WHERE cod_prenotaz = 'PRV138972002')
 WHERE lettera_di_vettura IN ('C900099920001','C900099920002');

-- N: mittente e destinatario su due indirizzi esistenti e completi (strada, tipo via, cliente, anagrafica)
UPDATE ritiri
   SET id_indirizzo   = (SELECT MIN(i.id_indirizzo) FROM indirizzi i
                           JOIN strade s         ON s.id_strada      = i.id_strada
                           JOIN tipi_via v       ON v.id_tipo_via    = s.id_tipo_via
                           JOIN clienti c        ON c.id_cliente     = i.id_cliente
                           JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
                          WHERE NVL(TRIM(s.cap),'') <> '' AND NVL(TRIM(s.localita),'') <> ''),
       id_indirizzo_p = (SELECT MAX(i.id_indirizzo) FROM indirizzi i
                           JOIN strade s         ON s.id_strada      = i.id_strada
                           JOIN tipi_via v       ON v.id_tipo_via    = s.id_tipo_via
                           JOIN clienti c        ON c.id_cliente     = i.id_cliente
                           JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
                          WHERE NVL(TRIM(s.cap),'') <> '' AND NVL(TRIM(s.localita),'') <> '')
 WHERE cod_prenotaz = 'PRV138972002';

-- C: mittente = una filiale esistente con indirizzo
UPDATE cco_incassato
   SET id_filiale = (SELECT MIN(cod_fil) FROM net_filiali
                      WHERE NVL(TRIM(nome_fil),'') <> '' AND NVL(TRIM(cap),'') <> '' AND NVL(TRIM(localita),'') <> '')
 WHERE id_incassato IN (913897201, 913897202);


-- -----------------------------------------------------------------------------------------------------
-- 6. Date e watermark: SUBITO PRIMA del giro del producer.
--    Righe a 5 minuti fa, watermark a 10 minuti fa (N: due giorni fa, legge il ritiro di ieri dopo le 05:00).
--    Se 0.1 non ha trovato una riga di watermark, usare l'INSERT commentato al posto dell'UPDATE.
-- -----------------------------------------------------------------------------------------------------
UPDATE stampa_ldv_pa  SET data_ins_dati = CURRENT YEAR TO SECOND - 5 UNITS MINUTE
 WHERE ldv IN ('C900099900001','C900099900002','C900099900003','C900099900004','C900099900005');
UPDATE cco_anagrafica SET data_stampa   = CURRENT YEAR TO SECOND - 5 UNITS MINUTE
 WHERE id_ldv_pa IN ('C900099910001','C900099910002');

UPDATE properties_pt_online SET valore = TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S')
 WHERE area = 'preadvising' AND classe IN ('INT_STAMPA_LDV_PA','INT_CCO_ANAGRAFICA') AND chiave = 'data_ins';
UPDATE properties_pt_online SET valore = TO_CHAR(TODAY - 2 UNITS DAY, '%Y-%m-%d') || ' 00:00:00'
 WHERE area = 'preadvising' AND classe = 'INT_RITIRI_PAC' AND chiave = 'data_ins';

-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_STAMPA_LDV_PA',  'data_ins', TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_CCO_ANAGRAFICA', 'data_ins', TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_RITIRI_PAC',     'data_ins', TO_CHAR(TODAY - 2 UNITS DAY, '%Y-%m-%d') || ' 00:00:00');


-- -----------------------------------------------------------------------------------------------------
-- 7. Verifica con le SELECT del producer (copiate dalla properties, watermark a 3 giorni fa, filtrate sulle
--    LDV di prova). Attese: 7 righe PAE, 2 RAM, 2 PAC (PAC solo dopo le 05:00). Se una va in errore, e' lo
--    stesso errore che ferma la fonte nel producer.
-- -----------------------------------------------------------------------------------------------------
-- 7.1 M (PAE)
SELECT id_canale, id_ldv, id_ldv_madre, chiave_sorgente, data_ins, id_anagrafico_cen, partita_iva, dest_citta
  FROM (
    SELECT * FROM (
      SELECT 'SDA_INT'                                   AS canale,
             'PAE'                                       AS id_canale,
             a.ldv                                       AS id_ldv,
             TRIM(a.ldv)                                 AS chiave_sorgente,
             ''                                          AS id_ldv_madre,
             a.data_ins_dati                             AS data_ins,
             'PORTO ASSEGNATO'                           AS cod_servizio,
             CASE WHEN NVL(a.numero_colli,0) = 0 THEN 1 ELSE a.numero_colli END AS numero_colli,
             NVL(a.peso,0)                               AS peso_colli,
             ''                                          AS cod_tipo_pagamento,
             'N'                                         AS is_ass_percentuale,
             d.id_anagrafico                             AS id_anagrafico_cen,
             CASE WHEN LENGTH(TRIM(d.partita_iva))    = 11 THEN TRIM(d.partita_iva)    ELSE '' END AS partita_iva,
             CASE WHEN LENGTH(TRIM(d.codice_fiscale)) = 16 THEN TRIM(d.codice_fiscale) ELSE '' END AS codice_fiscale,
             UPPER(REPLACE(TRIM(a.ragione_sociale_mitt),'`',''''))  AS mitt_intestatario,
             UPPER(REPLACE(TRIM(a.ragione_sociale_mitt),'`',''''))  AS mitt_referente,
             UPPER(REPLACE(TRIM(a.tipo_via_mitt)||' '||TRIM(a.indirizzo_mitt)||' '||TRIM(a.civico_mitt),'`','''')) AS mitt_indirizzo,
             TRIM(SUBSTR(a.cap_mitt,1,5))                AS mitt_cap,
             UPPER(REPLACE(TRIM(a.localita_mitt),'`',''''))         AS mitt_citta,
             UPPER(REPLACE(TRIM(a.provincia_mitt),'XX',''))         AS mitt_provincia,
             'IT'                                        AS mitt_nazione,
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
      WHERE a.data_ins_dati >  (CURRENT YEAR TO SECOND - 3 UNITS DAY)
        AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
        AND NVL(TRIM(a.id_ritiro),'') <> ''
        AND isnumber(TRIM(a.id_ritiro)) = 0

      UNION ALL

      SELECT 'SDA_INT'                                   AS canale,
             'PAE'                                       AS id_canale,
             s.sticker                                   AS id_ldv,
             TRIM(a.ldv) || '+' || TRIM(s.sticker)       AS chiave_sorgente,
             a.ldv                                       AS id_ldv_madre,
             a.data_ins_dati                             AS data_ins,
             'PORTO ASSEGNATO'                           AS cod_servizio,
             CASE WHEN NVL(a.numero_colli,0) = 0 THEN 1 ELSE a.numero_colli END AS numero_colli,
             NVL(a.peso,0)                               AS peso_colli,
             ''                                          AS cod_tipo_pagamento,
             'N'                                         AS is_ass_percentuale,
             d.id_anagrafico                             AS id_anagrafico_cen,
             CASE WHEN LENGTH(TRIM(d.partita_iva))    = 11 THEN TRIM(d.partita_iva)    ELSE '' END AS partita_iva,
             CASE WHEN LENGTH(TRIM(d.codice_fiscale)) = 16 THEN TRIM(d.codice_fiscale) ELSE '' END AS codice_fiscale,
             UPPER(REPLACE(TRIM(a.ragione_sociale_mitt),'`',''''))  AS mitt_intestatario,
             UPPER(REPLACE(TRIM(a.ragione_sociale_mitt),'`',''''))  AS mitt_referente,
             UPPER(REPLACE(TRIM(a.tipo_via_mitt)||' '||TRIM(a.indirizzo_mitt)||' '||TRIM(a.civico_mitt),'`','''')) AS mitt_indirizzo,
             TRIM(SUBSTR(a.cap_mitt,1,5))                AS mitt_cap,
             UPPER(REPLACE(TRIM(a.localita_mitt),'`',''''))         AS mitt_citta,
             UPPER(REPLACE(TRIM(a.provincia_mitt),'XX',''))         AS mitt_provincia,
             'IT'                                        AS mitt_nazione,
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
      WHERE a.data_ins_dati >  (CURRENT YEAR TO SECOND - 3 UNITS DAY)
        AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
        AND NVL(TRIM(a.id_ritiro),'') <> ''
        AND isnumber(TRIM(a.id_ritiro)) = 0

    ) t
  ) q
 WHERE id_ldv LIKE 'C9000999000%' OR id_ldv IN ('999000001','999000002');

-- 7.2 C (RAM)
SELECT id_canale, id_ldv, data_ins, mitt_intestatario, dest_citta
  FROM (
    SELECT
           'SDA_INT'                                     AS canale,
           'RAM'                                         AS id_canale,
           a.id_ldv_pa                                   AS id_ldv,
           a.id_ldv_pa                                              AS chiave_sorgente,
           'RITORNO AMMINISTRATIVO'                      AS cod_servizio,
           '1'                                           AS numero_colli,
           a.data_stampa                                 AS data_ins,
           ''                                            AS cod_tipo_pagamento,
           'N'                                           AS is_ass_percentuale,
           'FILIALE DI ' || TRIM(UPPER(c.nome_fil))      AS mitt_intestatario,
           'FILIALE DI ' || TRIM(UPPER(c.nome_fil))      AS mitt_referente,
           TRIM(UPPER(c.dett_indirizzo))                 AS mitt_indirizzo,
           TRIM(c.cap)                                   AS mitt_cap,
           TRIM(UPPER(c.localita))                       AS mitt_citta,
           REPLACE(TRIM(UPPER(c.prov)),'XX','')          AS mitt_provincia,
           'IT'                                          AS mitt_nazione,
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
    WHERE a.data_stampa >  (CURRENT YEAR TO SECOND - 3 UNITS DAY)
      AND a.data_stampa <= CURRENT - 1 UNITS MINUTE
      AND a.id_ldv_pa IS NOT NULL
      AND a.ROWID = ( SELECT MIN(a2.ROWID) FROM cco_anagrafica a2
                       WHERE a2.id_ldv_pa  = a.id_ldv_pa
                         AND a2.data_stampa > (CURRENT YEAR TO SECOND - 3 UNITS DAY) )
  ) q
 WHERE id_ldv LIKE 'C9000999100%';

-- 7.3 N (PAC)
SELECT id_canale, id_ldv, chiave_sorgente, data_ins, id_anagrafico_cen, mitt_citta, dest_citta
  FROM (
    SELECT 'SDA_INT'                                      AS canale,
           'PAC'                                          AS id_canale,
           sp.lettera_di_vettura                          AS id_ldv,
           r.id_ritiro                                              AS chiave_sorgente,
           r.data_ritiro                                  AS data_ins,
           'PORTO ASSEGNATO'                              AS cod_servizio,
           CASE WHEN NVL(sp.numero_totale_colli,0) <= 0 THEN 1
                ELSE sp.numero_totale_colli END           AS numero_colli,
           NVL(sp.peso,0)                                 AS peso_colli,
           ''                                             AS cod_tipo_pagamento,
           'N'                                            AS is_ass_percentuale,
           NVL(da.id_anagrafico, ma.id_anagrafico)        AS id_anagrafico_cen,
           CASE WHEN LENGTH(TRIM(NVL(da.partita_iva, ma.partita_iva))) = 11
                THEN TRIM(NVL(da.partita_iva, ma.partita_iva)) ELSE '' END       AS partita_iva,
           CASE WHEN LENGTH(TRIM(NVL(da.codice_fiscale, ma.codice_fiscale))) = 16
                THEN TRIM(NVL(da.codice_fiscale, ma.codice_fiscale)) ELSE '' END AS codice_fiscale,
           UPPER(TRIM(mc.ragione_sociale))                AS mitt_intestatario,
           UPPER(TRIM(mc.ragione_sociale))                AS mitt_referente,
           UPPER(TRIM(mv.descrizione)||' '||TRIM(ms.indirizzo)||' '||TRIM(mi.numero)) AS mitt_indirizzo,
           TRIM(SUBSTR(ms.cap,5,5))                       AS mitt_cap,
           UPPER(TRIM(ms.localita))                       AS mitt_citta,
           UPPER(REPLACE(TRIM(ms.provincia),'XX',''))     AS mitt_provincia,
           'IT'                                           AS mitt_nazione,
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
    WHERE EXTEND(r.data_ritiro, YEAR TO SECOND) > (CURRENT YEAR TO SECOND - 3 UNITS DAY)
      AND r.data_ritiro <= TODAY - 1 UNITS DAY
      AND CURRENT >= EXTEND(TODAY, YEAR TO SECOND) + 5 UNITS HOUR
      AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
      AND r.id_status   = '100'
      AND r.flag_attivo = 'S'
      AND sp.lettera_di_vettura LIKE 'C%'
  ) q
 WHERE id_ldv LIKE 'C9000999200%';

-- Poi giro del producer con fonti=ups,ram,pae,pac. Nel log, per ogni fonte:
--   "fonte pae: watermark letto ..."  poi "lotto 1 ..."           -> letta
--   "fonte pae interrotta: ..."                                  -> errore SQL (mandamelo)
--   "Watermark assente in properties_pt_online ..."              -> manca la riga del passo 6
--   "nessuna riga, watermark invariato"                          -> le date del passo 6 sono troppo vecchie


-- -----------------------------------------------------------------------------------------------------
-- 8. Pulizia a fine prova (facoltativa): il passo 1. Il watermark si lascia.
-- -----------------------------------------------------------------------------------------------------
