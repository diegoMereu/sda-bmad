-- =====================================================================================================
-- 138972 Dichiarato non standard - prova in COLLAUDO delle fonti B (UPS), C (RAM) e N (PAC)
-- Informix di COLLAUDO. QUESTO SCRIPT SCRIVE: non eseguirlo in produzione.
--
-- DATI ANONIMI: nomi, vie e LDV inventati; CAP e localita' veri (servono a filiale e matrice_n).
--
-- La struttura di queste tabelle non e' ancora stata estratta: le insert valorizzano le colonne che il
-- producer legge (dalle sue SELECT). Se Informix risponde -391 "cannot insert a null into column
-- <tabella>.<colonna>", quella colonna e' obbligatoria: aggiungerla all'insert (o mandarmi l'errore).
-- Solo INSERT ... VALUES. I segnaposto <...> si riempiono con le SELECT indicate subito prima.
--
-- Messaggi attesi su preadvising.pre-enrichment:
--   B  4 (Z9999900001 semplice, Z9999900002 con contrassegno, Z9999900003/004 multicollo)
--   C  2 (C900099910001, C900099910002)
--   N  2 (C900099920001, C900099920002), solo dalle 05:00 e con data_ritiro = ieri
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- 0. Controlli preliminari (lettura): nessuna riga attesa
-- -----------------------------------------------------------------------------------------------------
SELECT z_label FROM ups_bz0_arch WHERE z_label LIKE 'Z99999000%';
SELECT num_tracking FROM cco_ups_carica_lista_arch WHERE num_tracking LIKE 'Z99999000%';
SELECT id_ldv_pa FROM cco_anagrafica WHERE id_ldv_pa LIKE 'C9000999100%';
SELECT lettera_di_vettura FROM spedizioni WHERE lettera_di_vettura LIKE 'C9000999200%';
SELECT id_ritiro FROM ritiri WHERE cod_prenotaz = 'PRV138972002';
SELECT classe, chiave, valore FROM properties_pt_online
 WHERE area = 'preadvising' AND classe IN ('INT_UPS_BZ0_ARCH','INT_CCO_ANAGRAFICA','INT_RITIRI_PAC');


-- -----------------------------------------------------------------------------------------------------
-- 1. Watermark delle tre fonti (se il passo 0 ne trova uno, usare l'UPDATE corrispondente)
-- -----------------------------------------------------------------------------------------------------
INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
VALUES (0, 'preadvising', 'INT_UPS_BZ0_ARCH', 'data_ins',
        TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));
INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
VALUES (0, 'preadvising', 'INT_CCO_ANAGRAFICA', 'data_ins',
        TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));
-- N: watermark a mezzanotte di due giorni fa, cosi' i ritiri di ieri vengono letti
INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
VALUES (0, 'preadvising', 'INT_RITIRI_PAC', 'data_ins',
        TO_CHAR(TODAY - 2 UNITS DAY, '%Y-%m-%d') || ' 00:00:00');

-- UPDATE properties_pt_online SET valore = TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S')
--  WHERE area = 'preadvising' AND classe IN ('INT_UPS_BZ0_ARCH','INT_CCO_ANAGRAFICA') AND chiave = 'data_ins';
-- UPDATE properties_pt_online SET valore = TO_CHAR(TODAY - 2 UNITS DAY, '%Y-%m-%d') || ' 00:00:00'
--  WHERE area = 'preadvising' AND classe = 'INT_RITIRI_PAC' AND chiave = 'data_ins';


-- =====================================================================================================
-- B - UPS con destinazione Italia
-- =====================================================================================================

-- B1. spedizione semplice, 1 collo, senza contrassegno
INSERT INTO ups_bz0_arch (z_label, z_label_iniziale, shipment_package_ccl_quantity, data_ins,
       shipment_description_text, shipper_name, address_line_1, address_line_2, address_line_3,
       postal_code, city, state_code, consignee_name, consignee_address_line1, consignee_address_line2,
       consignee_address_line3, consignee_postal_code, consignee_city, consignee_state_code,
       shipment_destination_country_code)
VALUES ('Z9999900001', '', '1', CURRENT YEAR TO SECOND - 5 UNITS MINUTE,
       'MERCE VARIA', 'MITTENTE UPS PROVA UNO', 'VIA DELLE PROVE 1', '', '',
       '20121', 'MILANO', 'MI', 'DESTINATARIO UPS PROVA UNO', 'VIA DEI COLLAUDI 1', '',
       '', '00184', 'ROMA', 'RM',
       'IT');

-- B2. spedizione con contrassegno (riga in cco_ups_carica_lista_arch con eur > 0 -> flag_contr S)
INSERT INTO ups_bz0_arch (z_label, z_label_iniziale, shipment_package_ccl_quantity, data_ins,
       shipment_description_text, shipper_name, address_line_1, address_line_2, address_line_3,
       postal_code, city, state_code, consignee_name, consignee_address_line1, consignee_address_line2,
       consignee_address_line3, consignee_postal_code, consignee_city, consignee_state_code,
       shipment_destination_country_code)
VALUES ('Z9999900002', '', '1', CURRENT YEAR TO SECOND - 5 UNITS MINUTE,
       'C - MERCE VARIA', 'MITTENTE UPS PROVA DUE', 'VIA DELLE PROVE 2', '', '',
       '10121', 'TORINO', 'TO', 'DESTINATARIO UPS PROVA DUE', 'VIA DEI COLLAUDI 2', 'SCALA B',
       '', '80133', 'NAPOLI', 'NA',
       'IT');

INSERT INTO cco_ups_carica_lista_arch (num_tracking, eur, id_mod_pagamento)
VALUES ('Z9999900002', 49.90, '');

-- B3. multicollo, 2 colli: z_label_iniziale = primo collo (diventa id_ldv_madre)
INSERT INTO ups_bz0_arch (z_label, z_label_iniziale, shipment_package_ccl_quantity, data_ins,
       shipment_description_text, shipper_name, address_line_1, address_line_2, address_line_3,
       postal_code, city, state_code, consignee_name, consignee_address_line1, consignee_address_line2,
       consignee_address_line3, consignee_postal_code, consignee_city, consignee_state_code,
       shipment_destination_country_code)
VALUES ('Z9999900003', 'Z9999900003', '2', CURRENT YEAR TO SECOND - 5 UNITS MINUTE,
       'MERCE VARIA', 'MITTENTE UPS PROVA TRE', 'VIA DELLE PROVE 3', '', '',
       '40121', 'BOLOGNA', 'BO', 'DESTINATARIO UPS PROVA TRE', 'VIA DEI COLLAUDI 3', '',
       '', '50122', 'FIRENZE', 'FI',
       'IT');

INSERT INTO ups_bz0_arch (z_label, z_label_iniziale, shipment_package_ccl_quantity, data_ins,
       shipment_description_text, shipper_name, address_line_1, address_line_2, address_line_3,
       postal_code, city, state_code, consignee_name, consignee_address_line1, consignee_address_line2,
       consignee_address_line3, consignee_postal_code, consignee_city, consignee_state_code,
       shipment_destination_country_code)
VALUES ('Z9999900004', 'Z9999900003', '2', CURRENT YEAR TO SECOND - 5 UNITS MINUTE,
       'MERCE VARIA', 'MITTENTE UPS PROVA TRE', 'VIA DELLE PROVE 3', '', '',
       '40121', 'BOLOGNA', 'BO', 'DESTINATARIO UPS PROVA TRE', 'VIA DEI COLLAUDI 3', '',
       '', '50122', 'FIRENZE', 'FI',
       'IT');


-- =====================================================================================================
-- C - Ritorno amministrativo (mittente = filiale da net_filiali, gia' presente in collaudo)
-- =====================================================================================================

-- filiale esistente: scegliere un cod_fil e scriverlo al posto di <COD_FIL>
SELECT FIRST 5 cod_fil, nome_fil, cap, localita, prov FROM net_filiali ORDER BY cod_fil;

-- incasso di prova. id_incassato NON e' seriale (con 0 va in duplicato): si usano i due valori dopo il
-- massimo attuale. Scrivere MAX+1 al posto di <ID_INCASSATO_1> e MAX+2 al posto di <ID_INCASSATO_2>.
SELECT MAX(id_incassato) FROM cco_incassato;

-- se una prova precedente ha inserito la riga con id 0, controllarla: se e' quella di prova (solo
-- id_filiale valorizzato), si puo' cancellare
-- SELECT * FROM cco_incassato WHERE id_incassato = 0;
-- DELETE FROM cco_incassato WHERE id_incassato = 0 AND id_filiale = '<COD_FIL>';

INSERT INTO cco_incassato (id_incassato, id_filiale) VALUES (<ID_INCASSATO_1>, '<COD_FIL>');
INSERT INTO cco_incassato (id_incassato, id_filiale) VALUES (<ID_INCASSATO_2>, '<COD_FIL>');

INSERT INTO cco_anagrafica (id_ldv_pa, data_stampa, id_incassato, ragione_sociale, indirizzo, cap, localita, provincia)
VALUES ('C900099910001', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, <ID_INCASSATO_1>,
        'DESTINATARIO RITORNO PROVA UNO SRL', 'VIA DEI RITORNI 1', '20121', 'MILANO', 'MI');

INSERT INTO cco_anagrafica (id_ldv_pa, data_stampa, id_incassato, ragione_sociale, indirizzo, cap, localita, provincia)
VALUES ('C900099910002', CURRENT YEAR TO SECOND - 5 UNITS MINUTE, <ID_INCASSATO_2>,
        'DESTINATARIO RITORNO PROVA DUE SRL', 'VIA DEI RITORNI 2', '09030', 'ELMAS', 'CA');


-- =====================================================================================================
-- N - LDV cartacee in porto assegnato: ritiro di IERI chiuso, con le sue spedizioni.
--     Indirizzi di mittente e destinatario: due indirizzi esistenti in collaudo con strada, tipo via,
--     cliente e anagrafica (non si creano strade nuove). Cliente pagante: quello di prova della fonte M.
-- =====================================================================================================

-- indirizzi esistenti completi: sceglierne due per <ID_INDIRIZZO_MITT> e <ID_INDIRIZZO_DEST>
SELECT FIRST 5 i.id_indirizzo, s.localita, SUBSTR(s.cap,5,5) AS cap, s.provincia, d.id_anagrafico
  FROM indirizzi i
  JOIN strade s         ON s.id_strada      = i.id_strada
  JOIN tipi_via v       ON v.id_tipo_via    = s.id_tipo_via
  JOIN clienti c        ON c.id_cliente     = i.id_cliente
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE NVL(TRIM(s.cap),'') <> '' AND NVL(TRIM(s.localita),'') <> ''
 ORDER BY i.id_indirizzo DESC;

-- cliente pagante di prova (creato dallo script della fonte M): id al posto di <ID_CLIENTE>
SELECT id_cliente FROM clienti WHERE codice_cliente = '999999990001';

INSERT INTO ritiri (id_ritiro, id_filiale, id_tipo_ritiro, id_cliente_pa, id_status, id_indirizzo, id_indirizzo_p,
       data_ritiro, ora_ritiro, data_effettuato, ora_effettuato, flag_ritirato, motivo, numero_colli, note,
       numero_stampe, fascia_oraria_m_p, flag_attivo, data_richiesta, rif_cliente, ora_fine_ritiro, peso,
       id_tipo_spedizione, flag_ldv_elettronica, flag_fattura, canale, inviato_avviso, flag_tx_ups, cod_prenotaz,
       ultimo_status, id_lavorazione)
VALUES (0, 'VA', '002', <ID_CLIENTE>, '100', <ID_INDIRIZZO_MITT>, <ID_INDIRIZZO_DEST>,
       TODAY - 1 UNITS DAY, '1400', TODAY - 1 UNITS DAY, '1100', ' ', '', 3, '',
       0, 'P', 'S', CURRENT YEAR TO SECOND - 2 UNITS DAY, '', '1400', 6.50,
       '002', 'N', 'N', 'ERM', 'S', 'N', 'PRV138972002',
       'S', 'A');

-- id del ritiro: al posto di <ID_RITIRO_N> qui sotto e nelle spedizioni
SELECT id_ritiro FROM ritiri WHERE cod_prenotaz = 'PRV138972002';

UPDATE ritiri SET id_ritiro_ch = '<ID_RITIRO_N>' WHERE cod_prenotaz = 'PRV138972002';

INSERT INTO spedizioni (id_ritiro, lettera_di_vettura, numero_totale_colli, peso)
VALUES ('<ID_RITIRO_N>', 'C900099920001', 1, 2.50);

INSERT INTO spedizioni (id_ritiro, lettera_di_vettura, numero_totale_colli, peso)
VALUES ('<ID_RITIRO_N>', 'C900099920002', 2, 4.00);


-- -----------------------------------------------------------------------------------------------------
-- 2. Verifica: le righe escono dalle SELECT delle fonti (forma ridotta delle query del producer)
-- -----------------------------------------------------------------------------------------------------
SELECT 'UPS' AS fonte, TRIM(a.z_label) AS id_ldv, a.z_label_iniziale, NVL(b.eur,0) AS eur
  FROM ups_bz0_arch a LEFT OUTER JOIN cco_ups_carica_lista_arch b ON b.num_tracking = a.z_label
 WHERE a.z_label LIKE 'Z99999000%' AND a.shipment_destination_country_code = 'IT'
   AND a.data_ins <= CURRENT - 1 UNITS MINUTE;

SELECT 'RAM' AS fonte, a.id_ldv_pa, c.nome_fil, a.data_stampa
  FROM cco_anagrafica a
  JOIN cco_incassato b ON b.id_incassato = a.id_incassato
  JOIN net_filiali  c ON c.cod_fil      = b.id_filiale
 WHERE a.id_ldv_pa LIKE 'C9000999100%' AND a.data_stampa <= CURRENT - 1 UNITS MINUTE;

SELECT 'PAC' AS fonte, sp.lettera_di_vettura, r.data_ritiro, r.id_indirizzo, r.id_indirizzo_p
  FROM ritiri r JOIN spedizioni sp ON sp.id_ritiro = r.id_ritiro_ch
 WHERE r.cod_prenotaz = 'PRV138972002' AND r.id_status = '100' AND r.flag_attivo = 'S'
   AND r.data_ritiro <= TODAY - 1 UNITS DAY;

-- Dopo il giro del producer
SELECT classe, valore FROM properties_pt_online
 WHERE area = 'preadvising' AND classe IN ('INT_UPS_BZ0_ARCH','INT_CCO_ANAGRAFICA','INT_RITIRI_PAC');
SELECT id_ldv, id_ldv_madre, id_canale, cod_servizio, id_fil_dest, data_ins_integr
  FROM sew_spedizioni_integrazioni
 WHERE id_ldv LIKE 'Z99999000%' OR id_ldv LIKE 'C9000999100%' OR id_ldv LIKE 'C9000999200%';


-- -----------------------------------------------------------------------------------------------------
-- 3. Pulizia a fine prova (facoltativa), in ordine inverso
-- -----------------------------------------------------------------------------------------------------
-- DELETE FROM sew_spedizioni_integrazioni WHERE id_ldv LIKE 'Z99999000%' OR id_ldv LIKE 'C9000999100%' OR id_ldv LIKE 'C9000999200%';
-- DELETE FROM spedizioni               WHERE lettera_di_vettura LIKE 'C9000999200%';
-- DELETE FROM ritiri                   WHERE cod_prenotaz = 'PRV138972002';
-- DELETE FROM cco_anagrafica           WHERE id_ldv_pa LIKE 'C9000999100%';
-- DELETE FROM cco_incassato            WHERE id_incassato IN (<ID_INCASSATO_1>, <ID_INCASSATO_2>);
-- DELETE FROM cco_ups_carica_lista_arch WHERE num_tracking LIKE 'Z99999000%';
-- DELETE FROM ups_bz0_arch             WHERE z_label LIKE 'Z99999000%';
