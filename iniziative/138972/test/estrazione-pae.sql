-- =====================================================================================================
-- 138972 Dichiarato non standard - estrazione delle righe originali della fonte M (PAE), con i filtri del producer, da eseguire in
-- PRODUZIONE. SOLO SELECT: nessuna scrittura, nessuna tabella temporanea. Dai risultati si costruiscono le insert anonimizzate per il collaudo.
-- Informix, SELECT semplici: esportare ogni risultato in CSV dal client.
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
-- C. Madri con sticker: righe originali, stessi filtri. Solo SELECT (nessuna tabella, neanche temporanea).
-- -----------------------------------------------------------------------------------------------------

-- C1. le 3 madri piu' recenti con sticker (stampa_ldv_pa, tutte le colonne)
SELECT FIRST 3 a.*
  FROM stampa_ldv_pa a
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >  CURRENT - 7 UNITS DAY
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
   AND EXISTS (SELECT 'x' FROM stampa_ldv_pa_sticker x WHERE x.ldv = a.ldv AND NVL(x.sticker,'') <> '')
 ORDER BY a.data_ins_dati DESC;

-- C2. gli sticker delle madri recenti (stampa_ldv_pa_sticker, tutte le colonne), dalle piu' recenti.
--     Tenere quelli delle ldv uscite dalla C1.
SELECT FIRST 30 s.*
  FROM stampa_ldv_pa_sticker s
  JOIN stampa_ldv_pa a  ON a.ldv = s.ldv
  JOIN ritiri b         ON b.id_ritiro      = a.id_ritiro
  JOIN clienti c        ON c.id_cliente     = b.id_cliente_pa
  JOIN cen_anagrafica d ON d.codice_cliente = c.codice_cliente
 WHERE a.data_ins_dati >  CURRENT - 7 UNITS DAY
   AND a.data_ins_dati <= CURRENT - 1 UNITS MINUTE
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0
   AND NVL(s.sticker,'') <> ''
 ORDER BY a.data_ins_dati DESC, s.ldv;


-- -----------------------------------------------------------------------------------------------------
-- D. Struttura delle due tabelle (coltype >= 256 = NOT NULL). In alternativa, da shell:
--    dbschema -d <database> -t stampa_ldv_pa   e   dbschema -d <database> -t stampa_ldv_pa_sticker
-- -----------------------------------------------------------------------------------------------------
SELECT t.tabname, c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('stampa_ldv_pa','stampa_ldv_pa_sticker')
 ORDER BY t.tabname, c.colno;


-- -----------------------------------------------------------------------------------------------------
-- E. Le altre tre tabelle della join (ritiri, clienti, cen_anagrafica): righe originali collegate alle LDV
--    gia' estratte il 21/12 con B e C1. Solo SELECT. Servono a creare in collaudo ritiro, cliente e
--    anagrafica di prova (anonimizzati) invece di agganciarsi a quelli esistenti.
-- -----------------------------------------------------------------------------------------------------

-- E1. ritiri
SELECT b.*
  FROM ritiri b
 WHERE b.id_ritiro IN (SELECT a.id_ritiro FROM stampa_ldv_pa a WHERE a.ldv IN ('C900012112573','C900012112574','C900012112575','C900012112576','C900012112577','C900012112791','C900012112796'));

-- E2. clienti (cliente pagante del ritiro)
SELECT c.*
  FROM clienti c
 WHERE c.id_cliente IN (SELECT b.id_cliente_pa FROM ritiri b
                         WHERE b.id_ritiro IN (SELECT a.id_ritiro FROM stampa_ldv_pa a WHERE a.ldv IN ('C900012112573','C900012112574','C900012112575','C900012112576','C900012112577','C900012112791','C900012112796')));

-- E3. cen_anagrafica
SELECT d.*
  FROM cen_anagrafica d
 WHERE d.codice_cliente IN (SELECT c.codice_cliente FROM clienti c
                             WHERE c.id_cliente IN (SELECT b.id_cliente_pa FROM ritiri b
                                                     WHERE b.id_ritiro IN (SELECT a.id_ritiro FROM stampa_ldv_pa a
                                                                            WHERE a.ldv IN ('C900012112573','C900012112574','C900012112575','C900012112576','C900012112577','C900012112791','C900012112796'))));

-- E4. struttura delle tre tabelle (coltype >= 256 = NOT NULL)
SELECT t.tabname, c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('ritiri','clienti','cen_anagrafica')
 ORDER BY t.tabname, c.colno;

-- E5. indici unici delle tre tabelle (per scegliere chiavi di prova libere in collaudo)
SELECT t.tabname, i.idxname, i.idxtype, i.part1, i.part2, i.part3
  FROM systables t JOIN sysindexes i ON i.tabid = t.tabid
 WHERE t.tabname IN ('ritiri','clienti','cen_anagrafica') AND i.idxtype = 'U'
 ORDER BY t.tabname;
