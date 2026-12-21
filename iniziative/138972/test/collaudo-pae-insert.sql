-- =====================================================================================================
-- 138972 Dichiarato non standard - prova in COLLAUDO della fonte M (id_canale PAE, porto assegnato ERMES)
-- Informix di COLLAUDO. QUESTO SCRIPT SCRIVE: non eseguirlo in produzione.
--
-- Costruito dalle estrazioni di produzione del 21/12/2026 (estrazione-pae.sql), con la struttura reale
-- delle tabelle. TUTTI I DATI SONO ANONIMI: anagrafica, cliente, ritiro, ragioni sociali, vie, civici,
-- note, P.IVA e CF sono inventati. CAP e localita' sono veri (servono a filiale e matrice_n).
--
-- Contenuto (tutto collegato da codici di prova):
--   cen_anagrafica  AN2026122199000000001, codice_cliente 999999990001, P.IVA 99999990001 (fittizia)
--   clienti         stesso codice_cliente (id_cliente SERIAL, lo assegna Informix)
--   ritiri          cod_prenotaz PRV138972001 (id_ritiro SERIAL8, lo assegna Informix)
--   stampa_ldv_pa   4 LDV C900099900001..004 + madre C900099900005 (3 colli)
--   stampa_ldv_pa_sticker  2 sticker della madre: 999000001, 999000002
--   properties_pt_online   watermark INT_STAMPA_LDV_PA
--   -> 7 messaggi attesi su preadvising.pre-enrichment (5 LDV + 2 sticker come eventi separati)
--
-- Eseguire in ordine, nella stessa sessione. Se un controllo del passo 1 trova righe, cambiare quel
-- codice OVUNQUE in questo file.
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- 1. Controlli preliminari (lettura): nessuna riga attesa in tutte
-- -----------------------------------------------------------------------------------------------------
SELECT id_anagrafico FROM cen_anagrafica
 WHERE id_anagrafico = 'AN2026122199000000001' OR codice_cliente = '999999990001' OR piva_cfisc = '99999990001';
SELECT id_cliente FROM clienti WHERE codice_cliente = '999999990001';
SELECT id_ritiro  FROM ritiri  WHERE cod_prenotaz = 'PRV138972001';
SELECT ldv FROM stampa_ldv_pa WHERE ldv LIKE 'C9000999000%' OR id_stampaldvpa LIKE 'PA2026122199%';
SELECT ldv FROM stampa_ldv_pa_sticker WHERE ldv = 'C900099900005' OR sticker IN ('999000001','999000002');
SELECT classe, chiave, valore FROM properties_pt_online WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA';


-- -----------------------------------------------------------------------------------------------------
-- 2. Watermark della fonte M (10 minuti fa: le righe di prova sono a 5 minuti fa, quindi vengono lette).
--    Se il passo 1 l'ha trovato, usare l'UPDATE commentato al posto dell'INSERT.
-- -----------------------------------------------------------------------------------------------------
INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
VALUES (0, 'preadvising', 'INT_STAMPA_LDV_PA', 'data_ins',
        TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));

-- UPDATE properties_pt_online
--    SET valore = TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S')
--  WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA' AND chiave = 'data_ins';

-- Le altre fonti: senza la loro riga il producer le salta con un errore nel log e lavora le altre.
-- Per la prova basta fonti=pae; se si lasciano tutte, inserire anche queste (leggono da adesso in poi):
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_UPS_BZ0_ARCH',   'data_ins', TO_CHAR(CURRENT YEAR TO SECOND, '%Y-%m-%d %H:%M:%S'));
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_CCO_ANAGRAFICA', 'data_ins', TO_CHAR(CURRENT YEAR TO SECOND, '%Y-%m-%d %H:%M:%S'));
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore) VALUES (0, 'preadvising', 'INT_RITIRI_PAC',     'data_ins', TO_CHAR(TODAY, '%Y-%m-%d') || ' 00:00:00');


-- -----------------------------------------------------------------------------------------------------
-- 3. Anagrafica e cliente pagante di prova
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


-- -----------------------------------------------------------------------------------------------------
-- 4. Ritiro di prova (porto assegnato, chiuso: id_status 100), pagato dal cliente di prova
-- -----------------------------------------------------------------------------------------------------
INSERT INTO ritiri (id_ritiro, id_filiale, id_tipo_ritiro, id_cliente_pa, id_status, data_ritiro, ora_ritiro,
       data_effettuato, ora_effettuato, flag_ritirato, motivo, numero_colli, note, numero_stampe, fascia_oraria_m_p,
       flag_attivo, data_richiesta, rif_cliente, ora_fine_ritiro, peso, id_tipo_spedizione, flag_ldv_elettronica,
       flag_fattura, canale, inviato_avviso, flag_tx_ups, cod_prenotaz, ultimo_status, id_lavorazione)
SELECT 0, 'VA', '002', c.id_cliente, '100', TODAY, '1400',
       TODAY, '1100', ' ', '', 7, '', 0, 'P',
       'S', CURRENT YEAR TO SECOND, '', '1400', 27.20, '002', 'N',
       'N', 'ERM', 'S', 'N', 'PRV138972001', 'S', 'A'
  FROM clienti c
 WHERE c.codice_cliente = '999999990001';

-- id_ritiro_ch come in produzione (l'id del ritiro in testo)
UPDATE ritiri SET id_ritiro_ch = id_ritiro::VARCHAR(16) WHERE cod_prenotaz = 'PRV138972001';


-- -----------------------------------------------------------------------------------------------------
-- 5. LDV stampate da ERMES sul ritiro di prova (data_ins_dati 5 minuti fa: il producer legge fino a
--    CURRENT - 1 minuto). Tutte le colonne di stampa_ldv_pa; id_indirizzo a NULL (non letti).
-- -----------------------------------------------------------------------------------------------------
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
SELECT 'PA2026122199000000001', r.id_ritiro::VARCHAR(16), 'VA', '002', 'XXX', NULL::INTEGER,
       'VIA', 'DELLE PROVE', '210400000', 'GERENZANO', 'VA', 'MITTENTE PROVA UNO SRL', 1, '',
       1.00, TODAY, '1400', NULL::INTEGER, 'VIA', 'DEI COLLAUDI', '200980000', 'SESTO ULTERIANO',
       'MI', 'DESTINATARIO PROVA UNO SRL', 'C900099900001', '1', '1', '041', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL::VARCHAR(3), NULL::CHAR(1), '',
       'ITALIA', '', '', '200980000'
  FROM ritiri r WHERE r.cod_prenotaz = 'PRV138972001';

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
SELECT 'PA2026122199000000002', r.id_ritiro::VARCHAR(16), 'VA', '002', 'XXX', NULL::INTEGER,
       'N.D.', 'VIA DELLE PROVE', '210530000', 'CASTELLANZA', 'VA', 'MITTENTE PROVA DUE SRL', 1, '',
       5.00, TODAY, '1400', NULL::INTEGER, 'VIA', 'DEI COLLAUDI', '961000000', 'SIRACUSA',
       'SR', 'DESTINATARIO PROVA DUE SRL', 'C900099900002', '2', '2', '042', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL::VARCHAR(3), NULL::CHAR(1), '',
       'ITALIA', '', '', '961000000'
  FROM ritiri r WHERE r.cod_prenotaz = 'PRV138972001';

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
SELECT 'PA2026122199000000003', r.id_ritiro::VARCHAR(16), 'VA', '002', 'XXX', NULL::INTEGER,
       'N.D.', 'VIA DELLE PROVE', '210400000', 'UBOLDO', 'VA', 'MITTENTE PROVA TRE SRL', 1, '',
       0.20, TODAY, '1400', NULL::INTEGER, 'VIA', 'DEI COLLAUDI', '290150000', 'CASTEL SAN GIOVANNI',
       'PC', 'DESTINATARIO PROVA TRE SRL', 'C900099900003', '3', '3/T', '045', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL::VARCHAR(3), NULL::CHAR(1), '',
       'ITALIA', '', '', '290150000'
  FROM ritiri r WHERE r.cod_prenotaz = 'PRV138972001';

-- con nota (diventa la nota di consegna)
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
SELECT 'PA2026122199000000004', r.id_ritiro::VARCHAR(16), 'VA', '002', 'XXX', NULL::INTEGER,
       'N.D.', 'VIA DELLE PROVE', '211000000', 'VARESE', 'VA', 'MITTENTE PROVA QUATTRO SRL', 1, 'RITIRO C/O UFFICIO PROVE',
       1.00, TODAY, '0900', NULL::INTEGER, 'N.D.', 'STRADA PROVINCIALE DEI COLLAUDI', '200630000', 'CERNUSCO SUL NAVIGLIO',
       'MI', 'DESTINATARIO PROVA QUATTRO SRL', 'C900099900004', '4', '4', '063', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL::VARCHAR(3), NULL::CHAR(1), 'RIF-PROVA-4',
       'ITALIA', '', '', '200630000'
  FROM ritiri r WHERE r.cod_prenotaz = 'PRV138972001';

-- madre con sticker (reso), 3 colli
INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
SELECT 'PA2026122199000000005', r.id_ritiro::VARCHAR(16), 'AN', '016', 'XXX', NULL::INTEGER,
       'STRADA PROVINCIALE', 'DELLE PROVE', '600190000', 'SENIGALLIA', 'AN', 'MITTENTE PROVA CINQUE SRL', 3, 'RESO PROVA',
       20.00, TODAY, '1400', NULL::INTEGER, 'N.D.', 'DEI COLLAUDI SS 11', '200640000', 'GORGONZOLA',
       'MI', 'DESTINATARIO PROVA CINQUE SPA', 'C900099900005', '5/B', '.', '027', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL::VARCHAR(3), NULL::CHAR(1), '',
       'ITALIA', '', '', '200640000'
  FROM ritiri r WHERE r.cod_prenotaz = 'PRV138972001';

-- sticker della madre (id SERIAL8: 0 = valore assegnato da Informix)
INSERT INTO stampa_ldv_pa_sticker (id, ldv, sticker) VALUES (0, 'C900099900005', '999000001');
INSERT INTO stampa_ldv_pa_sticker (id, ldv, sticker) VALUES (0, 'C900099900005', '999000002');


-- -----------------------------------------------------------------------------------------------------
-- 6. Verifica: la SELECT della fonte M deve restituire 7 righe con il cliente di prova
-- -----------------------------------------------------------------------------------------------------
SELECT a.ldv AS id_ldv, '' AS id_ldv_madre, a.data_ins_dati, d.id_anagrafico, d.partita_iva
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.ldv LIKE 'C9000999000%'
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND isnumber(TRIM(a.id_ritiro)) = 0
UNION ALL
SELECT s.sticker, a.ldv, a.data_ins_dati, d.id_anagrafico, d.partita_iva
  FROM stampa_ldv_pa a
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.ldv LIKE 'C9000999000%'
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- Poi giro del producer (con fonti=pae basta). Lungo la catena si cercano le LDV C90009990000x:
-- validatore (flusso TFI) -> ce-dichiarato-ldv (semplificato integrazioni) -> orchestratore -> smistatore
-- -> preadvising.completed.integrazioni e palmari PSDA-20-04.SDA.EVENTTT.ANALDV
-- -> consumer-sew_sped-integr -> sew_spedizioni_integrazioni.

-- Dopo il giro
SELECT classe, valore FROM properties_pt_online WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA';
SELECT id_ldv, id_ldv_madre, id_canale, cod_servizio, id_anagrafico_cen, id_fil_dest, data_ins_integr
  FROM sew_spedizioni_integrazioni
 WHERE id_ldv LIKE 'C9000999000%' OR id_ldv IN ('999000001','999000002');


-- -----------------------------------------------------------------------------------------------------
-- 7. Pulizia a fine prova (facoltativa), in ordine inverso
-- -----------------------------------------------------------------------------------------------------
-- DELETE FROM sew_spedizioni_integrazioni WHERE id_ldv LIKE 'C9000999000%' OR id_ldv IN ('999000001','999000002');
-- DELETE FROM stampa_ldv_pa_sticker       WHERE ldv = 'C900099900005';
-- DELETE FROM stampa_ldv_pa               WHERE ldv LIKE 'C9000999000%';
-- DELETE FROM ritiri                      WHERE cod_prenotaz = 'PRV138972001';
-- DELETE FROM clienti                     WHERE codice_cliente = '999999990001';
-- DELETE FROM cen_anagrafica              WHERE id_anagrafico = 'AN2026122199000000001';
-- il watermark si lascia: e' la riga che il producer usa da qui in avanti
