-- =====================================================================================================
-- 138972 Dichiarato non standard - estrazione delle righe originali delle fonti B (UPS), C (RAM) e
-- N (PAC), con i filtri del producer, da eseguire in PRODUZIONE.
-- SOLO SELECT: nessuna scrittura, nessuna tabella temporanea. Esportare ogni risultato dal client
-- (DBeaver: export come INSERT o CSV) nella cartella test/: i file sono esclusi da git.
-- Dai risultati si costruiscono le insert ANONIME per il collaudo (come per la fonte M).
--
-- Dove servono le stesse righe in due query (tabella principale e collegata), le query hanno lo stesso
-- filtro e lo stesso ORDER BY: FIRST n restituisce le stesse n righe.
-- =====================================================================================================


-- =====================================================================================================
-- B - UPS con destinazione Italia (ups_bz0_arch, cco_ups_carica_lista_arch)
-- =====================================================================================================

-- B1. 2 spedizioni senza riga in cco_ups_carica_lista_arch (senza contrassegno)
SELECT FIRST 2 a.*
  FROM ups_bz0_arch a
 WHERE a.data_ins >  CURRENT - 2 UNITS DAY
   AND a.data_ins <= CURRENT - 1 UNITS MINUTE
   AND a.shipment_destination_country_code = 'IT'
   AND NOT ( LENGTH(TRIM(a.z_label)) = 11
             AND TRIM(a.z_label) NOT MATCHES '[A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' )
   AND NOT EXISTS (SELECT 'x' FROM cco_ups_carica_lista_arch b WHERE b.num_tracking = a.z_label)
 ORDER BY a.data_ins DESC, a.z_label;

-- B2. 1 spedizione con riga in cco_ups_carica_lista_arch (contrassegno)...
SELECT FIRST 1 a.*
  FROM ups_bz0_arch a
 WHERE a.data_ins >  CURRENT - 7 UNITS DAY
   AND a.data_ins <= CURRENT - 1 UNITS MINUTE
   AND a.shipment_destination_country_code = 'IT'
   AND NOT ( LENGTH(TRIM(a.z_label)) = 11
             AND TRIM(a.z_label) NOT MATCHES '[A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' )
   AND EXISTS (SELECT 'x' FROM cco_ups_carica_lista_arch b WHERE b.num_tracking = a.z_label AND NVL(b.eur,0) > 0)
 ORDER BY a.data_ins DESC, a.z_label;

-- B2b. ...e la sua riga di cco_ups_carica_lista_arch (stesso filtro e ordinamento della B2)
SELECT FIRST 1 b.*
  FROM ups_bz0_arch a
  JOIN cco_ups_carica_lista_arch b ON b.num_tracking = a.z_label AND NVL(b.eur,0) > 0
 WHERE a.data_ins >  CURRENT - 7 UNITS DAY
   AND a.data_ins <= CURRENT - 1 UNITS MINUTE
   AND a.shipment_destination_country_code = 'IT'
   AND NOT ( LENGTH(TRIM(a.z_label)) = 11
             AND TRIM(a.z_label) NOT MATCHES '[A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' )
 ORDER BY a.data_ins DESC, a.z_label;

-- B3. 2 colli di una spedizione multicollo (z_label_iniziale diversa da z_label: diventa id_ldv_madre)
SELECT FIRST 2 a.*
  FROM ups_bz0_arch a
 WHERE a.data_ins >  CURRENT - 7 UNITS DAY
   AND a.data_ins <= CURRENT - 1 UNITS MINUTE
   AND a.shipment_destination_country_code = 'IT'
   AND NVL(TRIM(a.z_label_iniziale),'') <> ''
   AND TRIM(a.z_label_iniziale) <> TRIM(a.z_label)
 ORDER BY a.data_ins DESC, a.z_label;


-- =====================================================================================================
-- C - Ritorno amministrativo (cco_anagrafica, cco_incassato; net_filiali e' anagrafica delle filiali,
--     gia' presente in collaudo)
-- =====================================================================================================

-- C1. 3 LDV di ritorno stampate negli ultimi 2 giorni
SELECT FIRST 3 a.*
  FROM cco_anagrafica a
  JOIN cco_incassato b ON b.id_incassato = a.id_incassato
  JOIN net_filiali  c ON c.cod_fil      = b.id_filiale
 WHERE a.data_stampa >  CURRENT - 2 UNITS DAY
   AND a.data_stampa <= CURRENT - 1 UNITS MINUTE
   AND a.id_ldv_pa IS NOT NULL
 ORDER BY a.data_stampa DESC, a.id_ldv_pa;

-- C2. le righe di cco_incassato delle stesse LDV (stesso filtro e ordinamento della C1)
SELECT FIRST 3 b.*
  FROM cco_anagrafica a
  JOIN cco_incassato b ON b.id_incassato = a.id_incassato
  JOIN net_filiali  c ON c.cod_fil      = b.id_filiale
 WHERE a.data_stampa >  CURRENT - 2 UNITS DAY
   AND a.data_stampa <= CURRENT - 1 UNITS MINUTE
   AND a.id_ldv_pa IS NOT NULL
 ORDER BY a.data_stampa DESC, a.id_ldv_pa;


-- =====================================================================================================
-- N - LDV cartacee in porto assegnato (ritiri chiusi di ieri, spedizioni; indirizzi, strade, tipi_via,
--     clienti, cen_anagrafica per mittente e destinatario)
-- Tutte le query N hanno lo stesso filtro sui ritiri e lo stesso ORDER BY r.id_ritiro DESC.
-- =====================================================================================================

-- N1. 2 ritiri chiusi ieri con LDV cartacea
SELECT FIRST 2 r.*
  FROM ritiri r
 WHERE r.data_ritiro = TODAY - 1 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status = '100' AND r.flag_attivo = 'S'
   AND EXISTS (SELECT 'x' FROM spedizioni sp WHERE sp.id_ritiro = r.id_ritiro_ch AND sp.lettera_di_vettura LIKE 'C%')
 ORDER BY r.id_ritiro DESC;

-- N2. le spedizioni (LDV) di quei ritiri; tenere quelle dei 2 id_ritiro_ch della N1
SELECT FIRST 10 sp.*
  FROM ritiri r
  JOIN spedizioni sp ON sp.id_ritiro = r.id_ritiro_ch AND sp.lettera_di_vettura LIKE 'C%'
 WHERE r.data_ritiro = TODAY - 1 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status = '100' AND r.flag_attivo = 'S'
 ORDER BY r.id_ritiro DESC;

-- N3. indirizzo del mittente (r.id_indirizzo) e del destinatario (r.id_indirizzo_p) di quei ritiri
SELECT FIRST 2 'mittente' AS ruolo, r.id_ritiro, i.*
  FROM ritiri r JOIN indirizzi i ON i.id_indirizzo = r.id_indirizzo
 WHERE r.data_ritiro = TODAY - 1 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status = '100' AND r.flag_attivo = 'S'
   AND EXISTS (SELECT 'x' FROM spedizioni sp WHERE sp.id_ritiro = r.id_ritiro_ch AND sp.lettera_di_vettura LIKE 'C%')
 ORDER BY r.id_ritiro DESC;

SELECT FIRST 2 'destinatario' AS ruolo, r.id_ritiro, i.*
  FROM ritiri r JOIN indirizzi i ON i.id_indirizzo = r.id_indirizzo_p
 WHERE r.data_ritiro = TODAY - 1 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status = '100' AND r.flag_attivo = 'S'
   AND EXISTS (SELECT 'x' FROM spedizioni sp WHERE sp.id_ritiro = r.id_ritiro_ch AND sp.lettera_di_vettura LIKE 'C%')
 ORDER BY r.id_ritiro DESC;

-- N4. strade e tipi_via degli indirizzi del mittente (per sapere se in collaudo esistono gia')
SELECT FIRST 2 r.id_ritiro, s.*, v.*
  FROM ritiri r
  JOIN indirizzi i ON i.id_indirizzo = r.id_indirizzo
  JOIN strade s    ON s.id_strada    = i.id_strada
  JOIN tipi_via v  ON v.id_tipo_via  = s.id_tipo_via
 WHERE r.data_ritiro = TODAY - 1 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status = '100' AND r.flag_attivo = 'S'
   AND EXISTS (SELECT 'x' FROM spedizioni sp WHERE sp.id_ritiro = r.id_ritiro_ch AND sp.lettera_di_vettura LIKE 'C%')
 ORDER BY r.id_ritiro DESC;

-- N5. clienti e cen_anagrafica del mittente (servono solo i valori delle colonne obbligatorie)
SELECT FIRST 2 r.id_ritiro, c.*
  FROM ritiri r
  JOIN indirizzi i ON i.id_indirizzo = r.id_indirizzo
  JOIN clienti c   ON c.id_cliente   = i.id_cliente
 WHERE r.data_ritiro = TODAY - 1 UNITS DAY
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status = '100' AND r.flag_attivo = 'S'
   AND EXISTS (SELECT 'x' FROM spedizioni sp WHERE sp.id_ritiro = r.id_ritiro_ch AND sp.lettera_di_vettura LIKE 'C%')
 ORDER BY r.id_ritiro DESC;


-- =====================================================================================================
-- S - Struttura e indici unici delle tabelle nuove (coltype >= 256 = NOT NULL)
-- =====================================================================================================
SELECT t.tabname, c.colno, c.colname, MOD(c.coltype,256) AS tipo, c.collength,
       CASE WHEN c.coltype >= 256 THEN 'NOT NULL' ELSE '' END AS obbligatoria
  FROM systables t JOIN syscolumns c ON c.tabid = t.tabid
 WHERE t.tabname IN ('ups_bz0_arch','cco_ups_carica_lista_arch','cco_anagrafica','cco_incassato',
                     'spedizioni','indirizzi','strade','tipi_via')
 ORDER BY t.tabname, c.colno;

SELECT t.tabname, i.idxname, i.idxtype, i.part1, i.part2, i.part3
  FROM systables t JOIN sysindexes i ON i.tabid = t.tabid
 WHERE t.tabname IN ('ups_bz0_arch','cco_ups_carica_lista_arch','cco_anagrafica','cco_incassato',
                     'spedizioni','indirizzi','strade','tipi_via')
   AND i.idxtype = 'U'
 ORDER BY t.tabname;
