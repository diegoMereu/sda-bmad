-- =====================================================================================================
-- 138972 Dichiarato non standard - prova in COLLAUDO della fonte M (id_canale PAE, porto assegnato ERMES)
-- Informix di COLLAUDO (questo script SCRIVE: non eseguirlo in produzione).
--
-- Righe costruite dalle estrazioni di produzione del 21/12/2026 (estrazione-pae.sql), con la struttura
-- reale di stampa_ldv_pa (41 colonne). Anonimizzate: ragioni sociali, vie, civici, note e riferimento
-- cliente sono inventati. CAP e localita' sono veri (servono a filiale e matrice_n), nel formato della
-- tabella (CAP + 0000). Gli id_indirizzo di produzione sono NULL (non letti dal producer).
--
-- Contenuto:
--   4 LDV senza sticker  C900099900001 ... C900099900004
--   1 LDV madre          C900099900005 (3 colli) con 2 sticker 999000001, 999000002
--   -> 7 messaggi attesi su preadvising.pre-enrichment (madre + 2 sticker come eventi separati)
-- Se il passo 1 trova LDV o id gia' presenti, cambiarli ovunque in questo file.
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- 1. Controlli preliminari (lettura)
-- -----------------------------------------------------------------------------------------------------

-- 1a. LDV, sticker e id di prova liberi (nessuna riga attesa)
SELECT ldv FROM stampa_ldv_pa WHERE ldv LIKE 'C9000999000%';
SELECT id_stampaldvpa FROM stampa_ldv_pa WHERE id_stampaldvpa LIKE 'PA2026122199%';
SELECT sticker FROM stampa_ldv_pa_sticker WHERE ldv = 'C900099900005' OR sticker IN ('999000001','999000002');

-- 1b. Ritiro di collaudo a cui agganciare le righe: id numerico, cliente pagante risolto e non in blocco.
--     Scriverne l'id al posto di <ID_RITIRO> nel passo 2 (tutte le occorrenze).
SELECT FIRST 5 b.id_ritiro, b.id_cliente_pa, d.id_anagrafico
  FROM ritiri b
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE isnumber(TRIM(b.id_ritiro || '')) = 0
   AND NOT EXISTS (SELECT 'x' FROM cen_blocchi_cliente_attivi k
                    WHERE k.id_anagrafico = d.id_anagrafico AND k.data_a IS NULL AND k.id_livello = '001')
 ORDER BY b.id_ritiro DESC;

-- 1c. Watermark della fonte M: deve esistere ed essere precedente all'ora dell'insert (passo 3)
SELECT classe, chiave, valore FROM properties_pt_online
 WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA';


-- -----------------------------------------------------------------------------------------------------
-- 2. Inserimento (data_ins_dati = 5 minuti fa: il producer legge fino a CURRENT - 1 minuto)
-- -----------------------------------------------------------------------------------------------------

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000001', '<ID_RITIRO>', 'VA', '002', 'XXX', NULL,
       'VIA', 'DELLE PROVE', '210400000', 'GERENZANO', 'VA', 'MITTENTE PROVA UNO SRL', 1, '',
       1.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '200980000', 'SESTO ULTERIANO',
       'MI', 'DESTINATARIO PROVA UNO SRL', 'C900099900001', '1', '1', '041', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '200980000');

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000002', '<ID_RITIRO>', 'VA', '002', 'XXX', NULL,
       'N.D.', 'VIA DELLE PROVE', '210530000', 'CASTELLANZA', 'VA', 'MITTENTE PROVA DUE SRL', 1, '',
       5.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '961000000', 'SIRACUSA',
       'SR', 'DESTINATARIO PROVA DUE SRL', 'C900099900002', '2', '2', '042', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '961000000');

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000003', '<ID_RITIRO>', 'VA', '002', 'XXX', NULL,
       'N.D.', 'VIA DELLE PROVE', '210400000', 'UBOLDO', 'VA', 'MITTENTE PROVA TRE SRL', 1, '',
       0.20, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '290150000', 'CASTEL SAN GIOVANNI',
       'PC', 'DESTINATARIO PROVA TRE SRL', 'C900099900003', '3', '3/T', '045', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '290150000');

-- con nota (diventa nota di consegna; prefisso CCR - se il cliente del ritiro e' CCR)
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000004', '<ID_RITIRO>', 'VA', '002', 'XXX', NULL,
       'N.D.', 'VIA DELLE PROVE', '211000000', 'VARESE', 'VA', 'MITTENTE PROVA QUATTRO SRL', 1, 'RITIRO C/O UFFICIO PROVE',
       1.00, TODAY, '0900', NULL, 'N.D.', 'STRADA PROVINCIALE DEI COLLAUDI', '200630000', 'CERNUSCO SUL NAVIGLIO',
       'MI', 'DESTINATARIO PROVA QUATTRO SRL', 'C900099900004', '4', '4', '063', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, 'RIF-PROVA-4',
       'ITALIA', '', '', '200630000');

-- madre con sticker (reso), 3 colli
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000005', '<ID_RITIRO>', 'AN', '016', 'XXX', NULL,
       'STRADA PROVINCIALE', 'DELLE PROVE', '600190000', 'SENIGALLIA', 'AN', 'MITTENTE PROVA CINQUE SRL', 3, 'RESO PROVA',
       20.00, TODAY, '1400', NULL, 'N.D.', 'DEI COLLAUDI SS 11', '200640000', 'GORGONZOLA',
       'MI', 'DESTINATARIO PROVA CINQUE SPA', 'C900099900005', '5/B', '.', '027', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '200640000');

-- sticker della madre (id SERIAL8: 0 = valore assegnato da Informix)
INSERT INTO stampa_ldv_pa_sticker (id, ldv, sticker) VALUES (0, 'C900099900005', '999000001');
INSERT INTO stampa_ldv_pa_sticker (id, ldv, sticker) VALUES (0, 'C900099900005', '999000002');


-- -----------------------------------------------------------------------------------------------------
-- 3. Watermark (solo se 1c non ha trovato la riga o il valore e' successivo all'insert)
-- -----------------------------------------------------------------------------------------------------

-- riga mancante:
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
-- VALUES (0, 'preadvising', 'INT_STAMPA_LDV_PA', 'data_ins', TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));

-- valore successivo all'insert:
-- UPDATE properties_pt_online
--    SET valore = TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S')
--  WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA' AND chiave = 'data_ins';


-- -----------------------------------------------------------------------------------------------------
-- 4. Verifica: le righe escono dalla SELECT della fonte M (attese 7: 5 righe + 2 sticker)
-- -----------------------------------------------------------------------------------------------------

SELECT a.ldv AS id_ldv, '' AS id_ldv_madre, a.data_ins_dati, d.id_anagrafico
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.ldv LIKE 'C9000999000%'
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND isnumber(TRIM(a.id_ritiro)) = 0
UNION ALL
SELECT s.sticker, a.ldv, a.data_ins_dati, d.id_anagrafico
  FROM stampa_ldv_pa a
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.ldv LIKE 'C9000999000%'
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- Poi giro del producer (fonti con pae). Lungo la catena: validatore (flusso TFI) -> ce-dichiarato-ldv
-- (semplificato integrazioni) -> orchestratore -> smistatore -> preadvising.completed.integrazioni e palmari
-- PSDA-20-04.SDA.EVENTTT.ANALDV -> consumer-sew_sped-integr -> sew_spedizioni_integrazioni.

-- Dopo il giro
SELECT classe, valore FROM properties_pt_online WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA';
SELECT id_ldv, id_ldv_madre, id_canale, cod_servizio, id_fil_dest, data_ins_integr
  FROM sew_spedizioni_integrazioni
 WHERE id_ldv LIKE 'C9000999000%' OR id_ldv IN ('999000001','999000002');


-- -----------------------------------------------------------------------------------------------------
-- 5. Pulizia a fine prova (facoltativa)
-- -----------------------------------------------------------------------------------------------------

-- DELETE FROM sew_spedizioni_integrazioni WHERE id_ldv LIKE 'C9000999000%' OR id_ldv IN ('999000001','999000002');
-- DELETE FROM stampa_ldv_pa_sticker       WHERE ldv = 'C900099900005';
-- DELETE FROM stampa_ldv_pa               WHERE ldv LIKE 'C9000999000%';
