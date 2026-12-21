-- =====================================================================================================
-- 138972 - COLLAUDO, solo SELECT: in quale tabella sorgente stanno le LDV 3813832601072 e 3813832601073
-- e la loro riga completa. Dalla riga si costruiscono le INSERT delle copie 3813832602072 e
-- 3813832602073 con gli indirizzi nuovi. Esportare i risultati non vuoti nella cartella test/.
-- =====================================================================================================

-- 1. Dove sono (una riga per tabella in cui compaiono)
SELECT 'stampa_ldv_pa (M PAE)' AS tabella, COUNT(*) AS righe FROM stampa_ldv_pa
 WHERE ldv IN ('3813832601072','3813832601073')
UNION ALL
SELECT 'stampa_ldv_pa_sticker (M PAE)', COUNT(*) FROM stampa_ldv_pa_sticker
 WHERE ldv IN ('3813832601072','3813832601073') OR sticker IN ('3813832601072','3813832601073')
UNION ALL
SELECT 'spedizioni (N PAC)', COUNT(*) FROM spedizioni
 WHERE lettera_di_vettura IN ('3813832601072','3813832601073')
UNION ALL
SELECT 'cco_anagrafica (C RAM)', COUNT(*) FROM cco_anagrafica
 WHERE id_ldv_pa IN ('3813832601072','3813832601073')
UNION ALL
SELECT 'ups_bz0_arch (B UPS)', COUNT(*) FROM ups_bz0_arch
 WHERE z_label IN ('3813832601072','3813832601073') OR z_label_iniziale IN ('3813832601072','3813832601073');

-- 2. Righe complete: eseguire quella della tabella trovata al passo 1
SELECT * FROM stampa_ldv_pa  WHERE ldv IN ('3813832601072','3813832601073');
SELECT * FROM spedizioni     WHERE lettera_di_vettura IN ('3813832601072','3813832601073');
SELECT * FROM cco_anagrafica WHERE id_ldv_pa IN ('3813832601072','3813832601073');
SELECT * FROM ups_bz0_arch   WHERE z_label IN ('3813832601072','3813832601073');

-- 2b. Se sono in spedizioni (N): anche il ritiro e i suoi indirizzi
SELECT r.* FROM ritiri r
 WHERE r.id_ritiro_ch IN (SELECT sp.id_ritiro FROM spedizioni sp
                           WHERE sp.lettera_di_vettura IN ('3813832601072','3813832601073'));

-- 2c. Se sono in cco_anagrafica (C): anche l'incasso
SELECT b.* FROM cco_incassato b
 WHERE b.id_incassato IN (SELECT a.id_incassato FROM cco_anagrafica a
                           WHERE a.id_ldv_pa IN ('3813832601072','3813832601073'));

-- 3. Le LDV nuove non devono esistere (nessuna riga attesa)
SELECT 'stampa_ldv_pa', ldv FROM stampa_ldv_pa WHERE ldv IN ('3813832602072','3813832602073')
UNION ALL
SELECT 'spedizioni', lettera_di_vettura FROM spedizioni WHERE lettera_di_vettura IN ('3813832602072','3813832602073')
UNION ALL
SELECT 'cco_anagrafica', id_ldv_pa FROM cco_anagrafica WHERE id_ldv_pa IN ('3813832602072','3813832602073')
UNION ALL
SELECT 'ups_bz0_arch', z_label FROM ups_bz0_arch WHERE z_label IN ('3813832602072','3813832602073');
