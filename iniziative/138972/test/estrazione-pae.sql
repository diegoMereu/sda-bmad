-- =====================================================================================================
-- 138972 Dichiarato non standard - estrazione delle righe originali della fonte M (PAE), con i filtri del producer, da eseguire in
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
-- B. Righe originali di stampa_ldv_pa (tutte le colonne, senza trasformazioni) con gli stessi filtri e
--    join del producer: watermark = 2 giorni fa, 5 righe. Se esce vuota, allargare "2 UNITS DAY".
--    Le colonne id_ritiro e i dati di b, c, d servono solo per capire il cliente: in collaudo la riga
--    si aggancia a un ritiro esistente.
-- -----------------------------------------------------------------------------------------------------
SELECT FIRST 5 a.*
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >  CURRENT - 2 UNITS DAY
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
 ORDER BY a.data_ins_dati;


-- -----------------------------------------------------------------------------------------------------
-- C. Madri con sticker: righe originali di stampa_ldv_pa e di stampa_ldv_pa_sticker, stessi filtri,
--    al massimo 3 madri. FIRST non si usa nelle subquery Informix: prima una tabella temporanea
--    (eseguire le tre istruzioni nella stessa sessione).
-- -----------------------------------------------------------------------------------------------------
SELECT FIRST 3 a.ldv
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >  CURRENT - 7 UNITS DAY
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
   AND EXISTS (SELECT 'x' FROM stampa_ldv_pa_sticker x WHERE x.ldv = a.ldv AND NVL(x.sticker,'') <> '')
  INTO TEMP t_madri_pae WITH NO LOG;

-- C1. righe madri (originali)
SELECT a.* FROM stampa_ldv_pa a WHERE a.ldv IN (SELECT ldv FROM t_madri_pae);

-- C2. sticker delle madri (originali)
SELECT s.* FROM stampa_ldv_pa_sticker s
 WHERE s.ldv IN (SELECT ldv FROM t_madri_pae) AND NVL(s.sticker,'') <> ''
 ORDER BY s.ldv;

DROP TABLE t_madri_pae;


-- -----------------------------------------------------------------------------------------------------
-- D. Struttura delle due tabelle (coltype >= 256 = NOT NULL). In alternativa, da shell:
--    dbschema -d <database> -t stampa_ldv_pa   e   dbschema -d <database> -t stampa_ldv_pa_sticker
-- -----------------------------------------------------------------------------------------------------
SELECT t.tabname, c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('stampa_ldv_pa','stampa_ldv_pa_sticker')
 ORDER BY t.tabname, c.colno;
