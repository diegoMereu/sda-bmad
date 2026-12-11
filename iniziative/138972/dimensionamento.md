# 138972 – Dimensionamento di `sew_spedizioni_integrazioni`

Conteggi eseguiti in produzione l'11/12/2026 (sola lettura), sull'ultimo mese, con gli stessi filtri delle SELECT di
estrazione del producer (`dichiarato-non-standard.md` §4). Proiezione sull'anno: conteggio × 365 / 30.

## 1. Risultati

| Fonte | `id_canale` | Ultimo mese | Media al giorno | Proiezione annua | Quota |
|---|---|---:|---:|---:|---:|
| B – UPS verso Italia | `UPS` | 808.157 | 26.939 | 9.832.577 | 97,4% |
| C – Ritorno amministrativo | `RAM` | 9.202 | 307 | 111.958 | 1,1% |
| M – Porto assegnato ERMES (madri) | `PAE` | 8.167 | 272 | 99.365 | 1,0% |
| M – sticker | `PAE` | non eseguita | – | – | – |
| N – LDV cartacee porto assegnato | `PAC` | 4.433 | 148 | 53.935 | 0,5% |
| **Totale** | | **829.959** | **27.665** | **10.097.835** | |

Senza B il totale è di 21.802 righe al mese, circa 265.000 all'anno.

## 2. Lettura dei numeri

- **B fa quasi tutto il volume.** Il dimensionamento della tabella dipende di fatto solo da B.
- **B può contenere ripetizioni.** La query conta le righe di `ups_bz0_arch`, non le LDV distinte. Se la stessa
  `z_label` compare più volte, il producer pubblica più messaggi: le copie vengono scartate come `099` dal validatore e
  non finiscono in tabella. Le righe in tabella possono quindi essere meno di quelle contate. Verifica in §4, query B2.
- **Il mese misurato è un mese di picco.** La finestra 11/11–11/12 comprende Black Friday e l'inizio del periodo
  natalizio. La proiezione annua va letta come limite alto.
- **Sticker di M esclusi.** Ogni sticker è una riga in più (DP-8). Il conteggio va eseguito (§4, query M2). Con il
  volume delle madri, anche un rapporto di 2-3 sticker per madre resta sotto l'1-3% del totale.
- **N giornaliero (PA-10).** Circa 150 LDV al giorno: il giro unico senza `FIRST` non è un problema.

## 3. Conseguenze

**Occupazione.** Il valore reale dei byte per riga si ricava da `sew_spedizioni_work` (§4, query R). In attesa del
dato, ecco due ipotesi su 10,1 milioni di righe all'anno:

| Byte medi per riga | Dati | Con indici (× 1,3) |
|---:|---:|---:|
| 1.000 | ~10 GB | ~13 GB |
| 2.000 | ~20 GB | ~26 GB |

Con questi volumi la tabella cresce di 10-25 GB all'anno. La retention o la storicizzazione dopo la trasmissione verso
SEW vanno concordate con il DBA prima dell'avvio, non dopo (PA-21).

**Producer.** B porta in media circa 19 righe al minuto, con picchi più alti nelle ore di carico. Con `limite` 500 e
`max-lotti` 20, ogni giro può smaltire fino a 10.000 righe per fonte. Con un giro ogni pochi minuti la capacità basta,
anche per recuperare qualche ora di arretrato.

**Catena preadvising.** Circa 27.000 messaggi al giorno in più su `preadvising.pre-enrichment` e sui topic a valle.
Va verificato che validatore, orchestratore e smistatore reggano questo volume aggiuntivo sul canale `SDA_INT`.

## 4. Query

Le query usano gli stessi filtri del §4 di `dichiarato-non-standard.md`, con due differenze:
- al posto del watermark c'è una finestra fissa di 30 giorni;
- le JOIN che servono solo ad anagrafiche e indirizzi sono tolte.

Per l'anno si sostituisce `30` con `365`.

```sql
-- B  UPS verso Italia (la LEFT JOIN su cco_ups_carica_lista_arch non filtra)       → 808.157
SELECT COUNT(*)
  FROM ups_bz0_arch a
 WHERE a.data_ins >= TODAY - 30
   AND a.shipment_destination_country_code = 'IT'
   AND NOT ( LENGTH(TRIM(a.z_label)) = 11
             AND TRIM(a.z_label) NOT MATCHES '[A-Z][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]' );

-- C  Ritorno amministrativo: una riga per id_ldv_pa                                  → 9.202
SELECT COUNT(DISTINCT a.id_ldv_pa)
  FROM cco_anagrafica a
 WHERE a.data_stampa >= TODAY - 30
   AND a.id_ldv_pa IS NOT NULL;

-- M  Porto assegnato ERMES, madri                                                   → 8.167
SELECT COUNT(*)
  FROM stampa_ldv_pa a
 WHERE a.data_ins_dati >= TODAY - 30
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- N  LDV cartacee in porto assegnato (finestra D-30 … D-1)                          → 4.433
SELECT COUNT(*)
  FROM ritiri r
  JOIN spedizioni sp ON sp.id_ritiro = r.id_ritiro_ch
 WHERE r.data_ritiro >= TODAY - 30
   AND r.data_ritiro <= TODAY - 1
   AND r.id_tipo_ritiro IN ('002','051','014','015','016','041','047','053')
   AND r.id_status   = '100'
   AND r.flag_attivo = 'S'
   AND sp.lettera_di_vettura LIKE 'C%';
```

**Da eseguire per completare il quadro:**

```sql
-- M2  sticker (un evento per sticker)                                               → da eseguire
SELECT COUNT(*)
  FROM stampa_ldv_pa a
  JOIN stampa_ldv_pa_sticker s ON s.ldv = a.ldv AND NVL(s.sticker,'') <> ''
 WHERE a.data_ins_dati >= TODAY - 30
   AND NVL(TRIM(a.id_ritiro),'') <> ''
   AND isnumber(TRIM(a.id_ritiro)) = 0;

-- B2  LDV distinte di B (quante righe arrivano davvero in tabella); se lenta: TODAY - 1 → da eseguire
SELECT COUNT(DISTINCT a.z_label)
  FROM ups_bz0_arch a
 WHERE a.data_ins >= TODAY - 30
   AND a.shipment_destination_country_code = 'IT';

-- R  byte medi per riga, dal catalogo (istantanea)                                  → da eseguire
SELECT tabname, rowsize, nrows, npused
  FROM systables
 WHERE tabname IN ('sew_spedizioni_work','sew_spedizioni');
```

I byte medi per riga si ricavano come `npused × dimensione pagina / nrows`. La dimensione della pagina va confermata
con il DBA (2 KB o 4 KB).
