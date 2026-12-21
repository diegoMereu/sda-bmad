-- =====================================================================================================
-- 138972 Dichiarato non standard - COLLAUDO: dati per i casi di test che mancano (uat/testlist.md, test/TEST-LIST.md)
-- Informix di COLLAUDO. QUESTO SCRIPT SCRIVE: non eseguirlo in produzione.
-- DATI ANONIMI. Solo INSERT ... VALUES; i segnaposto <...> si riempiono con la SELECT che li precede.
-- Se Informix risponde -391 "cannot insert a null into column <tabella>.<colonna>", aggiungere quella colonna
-- (le strutture di cen_blocchi_cliente_attivi e ctra_elecliccr_arch non sono ancora note: vedere le SELECT 0).
--
-- Prerequisito: script collaudo-pae-insert.sql gia' eseguito (cliente di prova 999999990001, ritiro PRV138972001).
--
--   Caso                                      Test            LDV di prova
--   1  M cliente in blocco                    C009            C900099900006
--   2  M cliente CCR (prefisso CCR - )        M08 / C007      C900099900007 (cliente 999999990002)
--   3  M LDV coperta da una vendita           X04             <LDV_VENDITA> (da cen_vendite)
--   4  B z_label non conforme (scartata)      B12             ZZ999900005
--   5  B stessa LDV ripubblicata (099)        C011            Z9999900001..004 (gia' inserite)
--   6  N giorno saltato                       N02             C900099920003 (ritiro di 2 giorni fa)
--   7  C LDV di prova RAM                     C004            vedi collaudo-altre-fonti-insert.sql (incassi corretti)
-- Non scriptabili qui: N prima delle 05:00 (N03, basta un giro prima delle 05:00) e invio Kafka fallito che non
-- fa avanzare il watermark (X07, richiede il broker non raggiungibile durante il giro).
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- 0. Struttura delle tabelle nuove (lettura): una riga di esempio per vedere le colonne
-- -----------------------------------------------------------------------------------------------------
SELECT FIRST 1 * FROM cen_blocchi_cliente_attivi WHERE data_a IS NULL AND id_livello = '001';
SELECT FIRST 1 * FROM ctra_elecliccr_arch WHERE flag_attivo = 'S';
SELECT FIRST 3 * FROM ft_evento WHERE id_evento = 81 ORDER BY 3 DESC;

-- Controlli: nessuna riga attesa
SELECT ldv FROM stampa_ldv_pa WHERE ldv IN ('C900099900006','C900099900007');
SELECT z_label FROM ups_bz0_arch WHERE z_label = 'ZZ999900005';
SELECT lettera_di_vettura FROM spedizioni WHERE lettera_di_vettura = 'C900099920003';
SELECT id_anagrafico FROM cen_anagrafica
 WHERE id_anagrafico = 'AN2026122199000000002' OR codice_cliente = '999999990002' OR piva_cfisc = '99999990002';


-- =====================================================================================================
-- 1. M, cliente in blocco (C009)
--    Blocco di livello 001 attivo sul cliente di prova 999999990001 + una LDV nuova sul suo ritiro.
--    Atteso: indirizzi e localita' "CLIENTE IN BLOCCO SERVIZIO", recapiti vuoti, nota di non consegnabilita',
--    servizio accessorio BLS, evento 81 su ft_evento una sola volta.
--    ATTENZIONE: da qui in poi tutte le LDV del cliente 999999990001 escono bloccate; a fine prova togliere
--    il blocco (pulizia in fondo).
-- =====================================================================================================
INSERT INTO cen_blocchi_cliente_attivi (id_anagrafico, id_livello, data_da, data_a)
VALUES ('AN2026122199000000001', '001', TODAY, NULL);

-- id del ritiro di prova PRV138972001: al posto di <ID_RITIRO_M>
SELECT id_ritiro FROM ritiri WHERE cod_prenotaz = 'PRV138972001';

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000006', '<ID_RITIRO_M>', 'VA', '002', 'XXX', NULL,
       'VIA', 'DEL BLOCCO', '210400000', 'GERENZANO', 'VA', 'MITTENTE PROVA BLOCCO SRL', 1, '',
       2.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '200980000', 'SESTO ULTERIANO',
       'MI', 'DESTINATARIO PROVA BLOCCO SRL', 'C900099900006', '6', '6', '041', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '200980000');


-- =====================================================================================================
-- 2. M, cliente CCR (prefisso "CCR - " nella nota di consegna)
--    Secondo cliente di prova (non bloccato) registrato in ctra_elecliccr_arch, con ritiro e LDV propri.
-- =====================================================================================================
INSERT INTO cen_anagrafica (id_anagrafico, codice_cliente, ragione_sociale, codice_fiscale, id_cat_merc, id_tipo_iva,
       cod_identificativo, piva_cfisc, partita_iva, cod_nazione, data_operazione, id_tipo_cliente, id_filiale,
       id_operatore, id_tipo_identificativo, flag_attiva, codice_gruppo, data_tx, flag_elaborato, id_fil_ins,
       controllo, flag_consenso, flag_personalizzata, flag_economy, numero_pin, data_prima_sottoscrizione,
       data_prima_sottoscrizione_poste, data_prima_sottoscrizione_pcim, modalita_pagamento, conto_bp_cliente)
VALUES ('AN2026122199000000002', '999999990002', 'CLIENTE PROVA CCR SRL', '99999990002', 'F1', '001',
       '', '99999990002', '99999990002', 'ITA', CURRENT YEAR TO SECOND, '004', 'XX',
       0, 'ITA', 'S', '', CURRENT YEAR TO SECOND, 'X', 'XX',
       0, 'S', 'N', 'N', '0000000000', TODAY,
       NULL, NULL, 'BON', NULL);

INSERT INTO clienti (id_cliente, id_categoria_merce, id_tipo_iva, id_tipo_cliente, piva_cfisc, codice_fiscale,
       ragione_sociale, partita_iva, flag_attivo, flag_cliente, flag_blocco_serviz, flag_mittente, flag_destinatario,
       flag_ritiri_calendario, codice_convenzione, codice_cliente, cod_nazione, altro_id, codice_cliente_ups,
       data_modifica, codice_cliente_poste)
VALUES (0, 'F1', '001', '001', '99999990002', '99999990002',
       'CLIENTE PROVA CCR SRL', '99999990002', 'S', ' ', 'N', 'N', 'N',
       'N', '', '999999990002', 'ITA', '', '',
       CURRENT YEAR TO SECOND, NULL);

INSERT INTO ctra_elecliccr_arch (id_anagrafico, flag_attivo) VALUES ('AN2026122199000000002', 'S');

-- id del cliente CCR: al posto di <ID_CLIENTE_CCR>
SELECT id_cliente FROM clienti WHERE codice_cliente = '999999990002';

INSERT INTO ritiri (id_ritiro, id_filiale, id_tipo_ritiro, id_cliente_pa, id_status, data_ritiro, ora_ritiro,
       data_effettuato, ora_effettuato, flag_ritirato, motivo, numero_colli, note, numero_stampe, fascia_oraria_m_p,
       flag_attivo, data_richiesta, rif_cliente, ora_fine_ritiro, peso, id_tipo_spedizione, flag_ldv_elettronica,
       flag_fattura, canale, inviato_avviso, flag_tx_ups, cod_prenotaz, ultimo_status, id_lavorazione)
VALUES (0, 'VA', '002', <ID_CLIENTE_CCR>, '100', TODAY, '1400',
       TODAY, '1100', ' ', '', 1, '', 0, 'P',
       'S', CURRENT YEAR TO SECOND, '', '1400', 1.00, '002', 'N',
       'N', 'ERM', 'S', 'N', 'PRV138972003', 'S', 'A');

-- id del ritiro CCR: al posto di <ID_RITIRO_CCR>
SELECT id_ritiro FROM ritiri WHERE cod_prenotaz = 'PRV138972003';
UPDATE ritiri SET id_ritiro_ch = '<ID_RITIRO_CCR>' WHERE cod_prenotaz = 'PRV138972003';

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000007', '<ID_RITIRO_CCR>', 'VA', '002', 'XXX', NULL,
       'VIA', 'DEI CLIENTI CCR', '211000000', 'VARESE', 'VA', 'MITTENTE PROVA CCR SRL', 1, 'CONSEGNARE AL PIANO TERRA',
       1.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '200630000', 'CERNUSCO SUL NAVIGLIO',
       'MI', 'DESTINATARIO PROVA CCR SRL', 'C900099900007', '7', '7', '063', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '200630000');


-- =====================================================================================================
-- 3. M, LDV coperta da una vendita (prodotto, vendita, contratti valorizzati end-to-end)
--    Scegliere un range attivo di cen_vendite e una LDV dentro il range non ancora usata; scriverla al posto
--    di <LDV_VENDITA> (13 caratteri). Verificare prima che non esista in stampa_ldv_pa.
-- =====================================================================================================
SELECT FIRST 10 v.id_vendita, v.id_contratto_servizio, v.id_postazione, v.mask, v.id_lvi, v.id_lvf
  FROM cen_vendite v
 WHERE v.flag_annullamento = 'N' AND NVL(TRIM(v.id_lvi),'') <> '' AND LENGTH(TRIM(v.id_lvi)) = 13
 ORDER BY v.id_vendita DESC;

SELECT ldv FROM stampa_ldv_pa WHERE ldv = '<LDV_VENDITA>';

INSERT INTO stampa_ldv_pa (id_stampaldvpa, id_ritiro, id_filiale, id_tipo_ritiro, id_status, id_indirizzo_mitt,
       tipo_via_mitt, indirizzo_mitt, cap_mitt, localita_mitt, provincia_mitt, ragione_sociale_mitt, numero_colli, note,
       peso, data_ritiro, ora_ritiro, id_indirizzo_p, tipo_via_dest, indirizzo_dest, cap_dest, localita_dest,
       provincia_dest, ragione_sociale_dest, ldv, civico_mitt, civico_dest, codice_giro, data_ins_dati, id_operatore,
       fascia_oraria, flag_ins_manuale, status_giustificativo, flag_pa_occasionale, barcode, checkdigit, rif_cliente,
       nazione_dest, cod_giro, id_fil_dest, cap_dest_print)
VALUES ('PA2026122199000000008', '<ID_RITIRO_CCR>', 'VA', '002', 'XXX', NULL,
       'VIA', 'DELLE VENDITE', '210530000', 'CASTELLANZA', 'VA', 'MITTENTE PROVA VENDITA SRL', 1, '',
       3.00, TODAY, '1400', NULL, 'VIA', 'DEI COLLAUDI', '961000000', 'SIRACUSA',
       'SR', 'DESTINATARIO PROVA VENDITA SRL', '<LDV_VENDITA>', '8', '8', '042', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, 0,
       'M', ' ', '   ', '  ', NULL, NULL, '',
       'ITALIA', '', '', '961000000');


-- =====================================================================================================
-- 4. B, z_label di 11 caratteri non conforme (lettera + 10 cifre): la SELECT della fonte la deve scartare
-- =====================================================================================================
INSERT INTO ups_bz0_arch (z_label, z_label_iniziale, shipment_package_ccl_quantity, data_ins,
       shipment_description_text, shipper_name, address_line_1, address_line_2, address_line_3,
       postal_code, city, state_code, consignee_name, consignee_address_line1, consignee_address_line2,
       consignee_address_line3, consignee_postal_code, consignee_city, consignee_state_code,
       shipment_destination_country_code)
VALUES ('ZZ999900005', '', '1', CURRENT YEAR TO SECOND - 5 UNITS MINUTE,
       'MERCE VARIA', 'MITTENTE UPS PROVA SCARTO', 'VIA DELLE PROVE 5', '', '',
       '20121', 'MILANO', 'MI', 'DESTINATARIO UPS PROVA SCARTO', 'VIA DEI COLLAUDI 5', '',
       '', '00184', 'ROMA', 'RM',
       'IT');


-- =====================================================================================================
-- 5. B, stessa LDV ripubblicata (C011): riportare indietro il watermark UPS prima delle righe Z9999900001..004.
--    Atteso: il producer le rimanda con id_preadvising nuovi, il validatore risponde 099 (PREAD_DUPLICATO),
--    nessuna seconda riga in sew_spedizioni_integrazioni.
-- =====================================================================================================
SELECT MIN(data_ins) FROM ups_bz0_arch WHERE z_label LIKE 'Z99999000%';

UPDATE properties_pt_online
   SET valore = '<MIN_DATA_INS_MENO_1_MINUTO>'   -- formato yyyy-MM-dd HH:mm:ss
 WHERE area = 'preadvising' AND classe = 'INT_UPS_BZ0_ARCH' AND chiave = 'data_ins';


-- =====================================================================================================
-- 6. N, giorno saltato (N02): un ritiro di DUE giorni fa oltre a quello di ieri, watermark a tre giorni fa.
--    Atteso: un solo giro pubblica le LDV di entrambi i giorni e il watermark arriva a ieri.
-- =====================================================================================================
-- cliente pagante di prova e indirizzi esistenti (come nello script delle altre fonti)
SELECT id_cliente FROM clienti WHERE codice_cliente = '999999990001';
SELECT id_indirizzo, id_indirizzo_p FROM ritiri WHERE cod_prenotaz = 'PRV138972002';

INSERT INTO ritiri (id_ritiro, id_filiale, id_tipo_ritiro, id_cliente_pa, id_status, id_indirizzo, id_indirizzo_p,
       data_ritiro, ora_ritiro, data_effettuato, ora_effettuato, flag_ritirato, motivo, numero_colli, note,
       numero_stampe, fascia_oraria_m_p, flag_attivo, data_richiesta, rif_cliente, ora_fine_ritiro, peso,
       id_tipo_spedizione, flag_ldv_elettronica, flag_fattura, canale, inviato_avviso, flag_tx_ups, cod_prenotaz,
       ultimo_status, id_lavorazione)
VALUES (0, 'VA', '002', <ID_CLIENTE>, '100', <ID_INDIRIZZO_MITT>, <ID_INDIRIZZO_DEST>,
       TODAY - 2 UNITS DAY, '1400', TODAY - 2 UNITS DAY, '1100', ' ', '', 1, '',
       0, 'P', 'S', CURRENT YEAR TO SECOND - 3 UNITS DAY, '', '1400', 1.50,
       '002', 'N', 'N', 'ERM', 'S', 'N', 'PRV138972004',
       'S', 'A');

SELECT id_ritiro FROM ritiri WHERE cod_prenotaz = 'PRV138972004';
UPDATE ritiri SET id_ritiro_ch = '<ID_RITIRO_N2>' WHERE cod_prenotaz = 'PRV138972004';

INSERT INTO spedizioni (id_ritiro, lettera_di_vettura, numero_totale_colli, peso)
VALUES ('<ID_RITIRO_N2>', 'C900099920003', 1, 1.50);

UPDATE properties_pt_online
   SET valore = TO_CHAR(TODAY - 3 UNITS DAY, '%Y-%m-%d') || ' 00:00:00'
 WHERE area = 'preadvising' AND classe = 'INT_RITIRI_PAC' AND chiave = 'data_ins';


-- -----------------------------------------------------------------------------------------------------
-- Verifiche dopo il giro del producer
-- -----------------------------------------------------------------------------------------------------
SELECT id_ldv, id_canale, mitt_indirizzo, dest_indirizzo, note, data_ins_integr
  FROM sew_spedizioni_integrazioni
 WHERE id_ldv IN ('C900099900006','C900099900007','<LDV_VENDITA>','ZZ999900005','C900099920003');
SELECT * FROM ft_evento WHERE id_evento = 81 AND id_ldv = 'C900099900006';   -- atteso: 1 riga
SELECT classe, valore FROM properties_pt_online WHERE area = 'preadvising' AND classe LIKE 'INT_%' ORDER BY classe;


-- -----------------------------------------------------------------------------------------------------
-- Pulizia a fine prova (facoltativa)
-- -----------------------------------------------------------------------------------------------------
-- togliere il blocco PRIMA di altre prove con il cliente 999999990001:
-- DELETE FROM cen_blocchi_cliente_attivi WHERE id_anagrafico = 'AN2026122199000000001';
-- DELETE FROM sew_spedizioni_integrazioni WHERE id_ldv IN ('C900099900006','C900099900007','<LDV_VENDITA>','C900099920003');
-- DELETE FROM ft_evento                  WHERE id_evento = 81 AND id_ldv = 'C900099900006';
-- DELETE FROM stampa_ldv_pa              WHERE ldv IN ('C900099900006','C900099900007','<LDV_VENDITA>');
-- DELETE FROM ups_bz0_arch               WHERE z_label = 'ZZ999900005';
-- DELETE FROM spedizioni                 WHERE lettera_di_vettura = 'C900099920003';
-- DELETE FROM ritiri                     WHERE cod_prenotaz IN ('PRV138972003','PRV138972004');
-- DELETE FROM ctra_elecliccr_arch        WHERE id_anagrafico = 'AN2026122199000000002';
-- DELETE FROM clienti                    WHERE codice_cliente = '999999990002';
-- DELETE FROM cen_anagrafica             WHERE id_anagrafico = 'AN2026122199000000002';
