-- =====================================================================================================
-- 138972 Dichiarato non standard - estrazione di poche righe della fonte M (PAE) per costruire le
-- insert di prova in collaudo. SOLA LETTURA. Informix, da dbaccess.
--
-- I file prodotti contengono dati reali (nomi, indirizzi, P.IVA): NON vanno versionati. Metterli nello
-- scratchpad o in una cartella locale; nel repo entra solo lo script anonimizzato che se ne ricava.
--
-- Struttura delle tabelle (da shell, sulla macchina del DB):
--   dbschema -d <database> -t stampa_ldv_pa         stampa_ldv_pa.ddl
--   dbschema -d <database> -t stampa_ldv_pa_sticker stampa_ldv_pa_sticker.ddl
-- In alternativa, la query 0 qui sotto.
-- =====================================================================================================


-- 0. Colonne, tipo, lunghezza e obbligatorieta' (coltype >= 256 = NOT NULL)
UNLOAD TO 'pae_colonne.unl' DELIMITER '|'
SELECT t.tabname, c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('stampa_ldv_pa','stampa_ldv_pa_sticker')
 ORDER BY t.tabname, c.colno;


-- 1. Due LDV senza sticker, recenti, con ritiro numerico e cliente pagante risolto (come la SELECT del producer)
UNLOAD TO 'pae_righe.unl' DELIMITER '|'
SELECT FIRST 2 a.*
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >= CURRENT - 7 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
   AND NOT EXISTS (SELECT 'x' FROM stampa_ldv_pa_sticker s WHERE s.ldv = a.ldv)
 ORDER BY a.data_ins_dati DESC;


-- 2. Una LDV con sticker (madre) e i suoi sticker: servono a provare gli eventi separati per sticker
UNLOAD TO 'pae_madre.unl' DELIMITER '|'
SELECT FIRST 1 a.*
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >= CURRENT - 30 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
   AND EXISTS (SELECT 'x' FROM stampa_ldv_pa_sticker s WHERE s.ldv = a.ldv AND NVL(s.sticker,'') <> '')
 ORDER BY a.data_ins_dati DESC;

-- sostituire <LDV_MADRE> con la ldv uscita dalla query 2
UNLOAD TO 'pae_sticker.unl' DELIMITER '|'
SELECT s.* FROM stampa_ldv_pa_sticker s WHERE s.ldv = '<LDV_MADRE>';


-- 3. Le stesse LDV come le legge il producer (colonne del messaggio), per confrontare il risultato
--    della prova. Sostituire le tre LDV uscite dalle query 1 e 2.
UNLOAD TO 'pae_vista_producer.unl' DELIMITER '|'
SELECT a.ldv AS id_ldv, a.data_ins_dati AS data_ins,
       CASE WHEN NVL(a.numero_colli,0) = 0 THEN 1 ELSE a.numero_colli END AS numero_colli,
       NVL(a.peso,0) AS peso_colli,
       d.id_anagrafico AS id_anagrafico_cen, d.partita_iva, d.codice_fiscale,
       a.ragione_sociale_mitt, a.tipo_via_mitt, a.indirizzo_mitt, a.civico_mitt, a.cap_mitt, a.localita_mitt, a.provincia_mitt,
       a.ragione_sociale_dest, a.tipo_via_dest, a.indirizzo_dest, a.civico_dest, a.cap_dest, a.localita_dest, a.provincia_dest,
       b.id_ritiro, b.id_cliente_pa
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.ldv IN ('<LDV_1>', '<LDV_2>', '<LDV_MADRE>');
