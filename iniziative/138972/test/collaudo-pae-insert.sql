-- =====================================================================================================
-- 138972 Dichiarato non standard - prova in collaudo della fonte M (id_canale PAE, porto assegnato ERMES)
-- Informix di COLLAUDO. Da eseguire a passi, nell'ordine, con dbaccess o un client SQL.
--
-- Dati anonimizzati, ricavati dal messaggio di prova del 21/12/2026: ragioni sociali e vie inventate.
-- CAP e localita' sono veri (servono a filiale di consegna e matrice_n): mittente 07041 FERTILIA,
-- destinatario 09030 ELMAS (filiale CA). Peso 2,00 kg, 1 collo.
--
-- La DDL di stampa_ldv_pa non e' nel repo: la riga nuova si ottiene copiando una riga gia' presente
-- (passo 2), cosi' le colonne obbligatorie che non conosciamo restano valorizzate. Si cambiano solo le
-- colonne che la SELECT del producer legge.
--
-- Cliente pagante: arriva dal ritiro della riga copiata (ritiri.id_cliente_pa -> clienti -> cen_anagrafica).
-- Nessun dato anagrafico viene inserito.
--
-- LDV di prova: C900011022412. Se il passo 1b la trova gia', sostituirla OVUNQUE in questo file con
-- un'altra LDV libera (stessa lunghezza, prefisso C). La C900011022411 e' gia' stata usata il 21/12.
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- 1. Controlli preliminari (sola lettura)
-- -----------------------------------------------------------------------------------------------------

-- 1a. Watermark della fonte M: deve esistere. Il valore deve essere precedente all'ora dell'insert,
--     altrimenti la riga non viene letta (il producer legge data_ins_dati > watermark).
SELECT classe, chiave, valore
  FROM properties_pt_online
 WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA';

-- 1b. La LDV di prova non deve esistere (nessuna riga attesa in entrambe).
SELECT ldv FROM stampa_ldv_pa         WHERE ldv     = 'C900011022412';
SELECT ldv FROM stampa_ldv_pa_sticker WHERE sticker = 'C900011022412';

-- 1c. Riga modello: una riga esistente con id_ritiro numerico, ritiro e cliente pagante risolti e
--     cliente NON in blocco (con il blocco il producer sostituisce gli indirizzi). Prenderne una e
--     scriverne la ldv al posto di <LDV_MODELLO> nel passo 2.
SELECT FIRST 5 a.ldv, a.id_ritiro, a.data_ins_dati, d.id_anagrafico
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
   AND NOT EXISTS (SELECT 'x' FROM stampa_ldv_pa_sticker s WHERE s.ldv = a.ldv)
   AND NOT EXISTS (SELECT 'x' FROM cen_blocchi_cliente_attivi k
                    WHERE k.id_anagrafico = d.id_anagrafico AND k.data_a IS NULL AND k.id_livello = '001')
 ORDER BY a.data_ins_dati DESC;


-- 1d. Colonne seriali di stampa_ldv_pa (6 = SERIAL, 18 = SERIAL8, 53 = BIGSERIAL). Se ne esce una,
--     nel passo 2 aggiungere all'UPDATE "<colonna> = 0": Informix assegna il valore nuovo all'insert,
--     altrimenti la copia duplica quello della riga modello.
SELECT c.colname, MOD(c.coltype,256) AS tipo
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname = 'stampa_ldv_pa' AND MOD(c.coltype,256) IN (6,18,53);


-- -----------------------------------------------------------------------------------------------------
-- 2. Inserimento della LDV di prova (copia della riga modello con i dati anonimizzati)
-- -----------------------------------------------------------------------------------------------------

SELECT * FROM stampa_ldv_pa WHERE ldv = '<LDV_MODELLO>' INTO TEMP t_prova_pae WITH NO LOG;

-- deve aggiornare esattamente 1 riga
UPDATE t_prova_pae SET
       ldv                  = 'C900011022412',
       data_ins_dati        = CURRENT YEAR TO SECOND - 5 UNITS MINUTE,  -- il producer legge fino a CURRENT - 1 minuto
       numero_colli         = 1,
       peso                 = 2.00,
       ragione_sociale_mitt = 'MITTENTE PROVA INTEGRAZIONI SRL',
       tipo_via_mitt        = 'VIA',
       indirizzo_mitt       = 'DELLE PROVE',
       civico_mitt          = '1',
       cap_mitt             = '07041',
       localita_mitt        = 'FERTILIA',
       provincia_mitt       = 'SS',
       ragione_sociale_dest = 'DESTINATARIO PROVA INTEGRAZIONI SRL',
       tipo_via_dest        = 'VIA',
       indirizzo_dest       = 'DEI COLLAUDI',
       civico_dest          = '2',
       cap_dest             = '09030',
       localita_dest        = 'ELMAS',
       provincia_dest       = 'CA';

INSERT INTO stampa_ldv_pa SELECT * FROM t_prova_pae;
DROP TABLE t_prova_pae;


-- -----------------------------------------------------------------------------------------------------
-- 3. Watermark (solo se il passo 1a non ha trovato la riga, o se il valore e' successivo all'insert)
-- -----------------------------------------------------------------------------------------------------

-- 3a. Riga mancante:
-- INSERT INTO properties_pt_online (id, area, classe, chiave, valore)
-- VALUES (0, 'preadvising', 'INT_STAMPA_LDV_PA', 'data_ins', TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S'));

-- 3b. Riga presente ma con valore successivo all'insert:
-- UPDATE properties_pt_online
--    SET valore = TO_CHAR(CURRENT YEAR TO SECOND - 10 UNITS MINUTE, '%Y-%m-%d %H:%M:%S')
--  WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA' AND chiave = 'data_ins';


-- -----------------------------------------------------------------------------------------------------
-- 4. Verifica: la riga deve uscire dalla SELECT della fonte M (stessa logica del producer)
-- -----------------------------------------------------------------------------------------------------

SELECT a.ldv, a.data_ins_dati, a.numero_colli, a.peso, d.id_anagrafico AS id_anagrafico_cen,
       a.cap_mitt, a.localita_mitt, a.cap_dest, a.localita_dest
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.ldv = 'C900011022412'
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- Poi lanciare il producer con la properties di collaudo (fonti=pae basta per la prova; con
-- producer.send.enabled=false il JSON va solo nel log). Lungo la catena si cerca la LDV C900011022412:
-- validatore (flusso TFI) -> ce-dichiarato-ldv (semplificato integrazioni) -> orchestratore ->
-- smistatore -> preadvising.completed.integrazioni e palmari PSDA-20-04.SDA.EVENTTT.ANALDV
-- -> consumer-sew_sped-integr -> sew_spedizioni_integrazioni.

-- Dopo il giro: il watermark e' avanzato e la riga e' in sew_spedizioni_integrazioni.
SELECT classe, valore FROM properties_pt_online WHERE area = 'preadvising' AND classe = 'INT_STAMPA_LDV_PA';
SELECT id_ldv, id_canale, cod_servizio, id_fil_dest, data_ins_integr
  FROM sew_spedizioni_integrazioni WHERE id_ldv = 'C900011022412';


-- -----------------------------------------------------------------------------------------------------
-- 5. Pulizia a fine prova (facoltativa)
-- -----------------------------------------------------------------------------------------------------

-- DELETE FROM sew_spedizioni_integrazioni WHERE id_ldv = 'C900011022412';
-- DELETE FROM stampa_ldv_pa               WHERE ldv    = 'C900011022412';
