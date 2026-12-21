-- =====================================================================================================
-- 138972 Dichiarato non standard - estrazione della fonte M (PAE) COME LA FA IL PRODUCER, da eseguire in
-- PRODUZIONE (sola lettura). Dai risultati si costruiscono le insert anonimizzate per il collaudo.
-- Informix, SELECT semplici: esportare ogni risultato in CSV dal client (con dbaccess si puo' anteporre
-- UNLOAD TO '<file>.unl' DELIMITER '|').
--
-- I CSV contengono dati reali (nomi, indirizzi, P.IVA): NON vanno versionati. Metterli nello scratchpad o
-- in una cartella locale; nel repo entra solo lo script anonimizzato.
-- =====================================================================================================


-- -----------------------------------------------------------------------------------------------------
-- A. Conteggi: dove spariscono le righe (ultimi 7 giorni). Se B non restituisce niente, dice quale
--    condizione o join le scarta.
-- -----------------------------------------------------------------------------------------------------
SELECT 'stampa_ldv_pa ultimi 7 gg' AS passo, COUNT(*) AS righe
  FROM stampa_ldv_pa a WHERE a.data_ins_dati >= CURRENT - 7 UNITS DAY
UNION ALL
SELECT '+ id_ritiro numerico', COUNT(*)
  FROM stampa_ldv_pa a WHERE a.data_ins_dati >= CURRENT - 7 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> '' AND isnumber(TRIM(a.id_ritiro)) = 0
UNION ALL
SELECT '+ ritiri', COUNT(*)
  FROM stampa_ldv_pa a JOIN ritiri b ON b.id_ritiro = a.id_ritiro
 WHERE a.data_ins_dati >= CURRENT - 7 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> '' AND isnumber(TRIM(a.id_ritiro)) = 0
UNION ALL
SELECT '+ clienti', COUNT(*)
  FROM stampa_ldv_pa a JOIN ritiri b ON b.id_ritiro = a.id_ritiro
  JOIN clienti c ON c.id_cliente = b.id_cliente_pa
 WHERE a.data_ins_dati >= CURRENT - 7 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> '' AND isnumber(TRIM(a.id_ritiro)) = 0
UNION ALL
SELECT '+ cen_anagrafica', COUNT(*)
  FROM stampa_ldv_pa a JOIN ritiri b ON b.id_ritiro = a.id_ritiro
  JOIN clienti c ON c.id_cliente = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >= CURRENT - 7 UNITS DAY
   AND NVL(TRIM(a.id_ritiro),'') <> '' AND isnumber(TRIM(a.id_ritiro)) = 0;


-- -----------------------------------------------------------------------------------------------------
-- B. Estrazione del producer: la SELECT di fonte.pae.query della properties, con watermark = 2 giorni fa
--    e lotto di 5 righe. Sono le colonne del messaggio. Se esce vuota, allargare "2 UNITS DAY".
-- -----------------------------------------------------------------------------------------------------
SELECT FIRST 5 * FROM (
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
  WHERE a.data_ins_dati >  CURRENT - 2 UNITS DAY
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
  WHERE a.data_ins_dati >  CURRENT - 2 UNITS DAY
    AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
    AND NVL(TRIM(a.id_ritiro),'') <> ''
    AND isnumber(TRIM(a.id_ritiro)) = 0

) t
ORDER BY data_ins;


-- -----------------------------------------------------------------------------------------------------
-- C. Righe complete delle stesse LDV (tutte le colonne, servono per le insert). Mettere al posto di
--    <LDV_...> gli id_ldv della B (per uno sticker usare la sua id_ldv_madre).
-- -----------------------------------------------------------------------------------------------------
SELECT a.* FROM stampa_ldv_pa a
 WHERE a.ldv IN ('<LDV_1>', '<LDV_2>', '<LDV_3>');

SELECT s.* FROM stampa_ldv_pa_sticker s
 WHERE s.ldv IN ('<LDV_1>', '<LDV_2>', '<LDV_3>');


-- -----------------------------------------------------------------------------------------------------
-- D. Struttura delle due tabelle (coltype >= 256 = NOT NULL). In alternativa, da shell:
--    dbschema -d <database> -t stampa_ldv_pa   e   dbschema -d <database> -t stampa_ldv_pa_sticker
-- -----------------------------------------------------------------------------------------------------
SELECT t.tabname, c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('stampa_ldv_pa','stampa_ldv_pa_sticker')
 ORDER BY t.tabname, c.colno;
