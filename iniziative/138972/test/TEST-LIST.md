# 138972 — TEST-LIST dichiarato non standard (`SDA_INT`), collaudo

Progetto: [dichiarato-non-standard.md](../dichiarato-non-standard.md) (§11 casi T-1..T-12). Ambiente: **collaudo**, 21/12/2026.

Priorità: **C** critico (blocca l'arrivo su `preadvising.completed.integrazioni` / tabella), **A** alto, **M** medio.
Esito: ✅ OK · ❌ KO · ⚠️ anomalia da decidere · ⏳ da eseguire · **⛔ MANCA** (dato, script o rilascio che non c'è ancora).

Dati: tutti anonimi. Script: [collaudo-pae-insert.sql](collaudo-pae-insert.sql) (M),
[collaudo-altre-fonti-insert.sql](collaudo-altre-fonti-insert.sql) (B, C, N). Le estrazioni di produzione da cui sono
costruiti restano in questa cartella fuori da git.

| Fonte | `id_canale` | LDV di prova | Casistica |
|---|---|---|---|
| B | `UPS` | `Z9999900001` | semplice, 1 collo |
| B | `UPS` | `Z9999900002` | contrassegno 49,90 € |
| B | `UPS` | `Z9999900003`, `Z9999900004` | multicollo, madre `Z9999900003` |
| C | `RAM` | `C900099910001`, `C900099910002` | ritorno amministrativo, mittente = filiale |
| M | `PAE` | `C900099900001`..`003` | semplici, cliente pagante di prova |
| M | `PAE` | `C900099900004` | con nota (nota di consegna) |
| M | `PAE` | `C900099900005` + sticker `999000001`, `999000002` | madre con sticker (eventi separati) |
| M | `PAE` | messaggio manuale del 21/12 (`3c65c64b…`) | iniettato a mano su `pre-enrichment` |
| N | `PAC` | `C900099920001`, `C900099920002` | ritiro di ieri chiuso, 2 LDV cartacee |

## Riepilogo

| Fonte | Producer → `pre-enrichment` | Catena fino a `completed.integrazioni` | Palmari | `sew_spedizioni_integrazioni` |
|---|---|---|---|---|
| B UPS | ✅ 4/4 | ✅ 4/4, `PREAD_COMPLETO` | ✅ 4/4 (⚠️ prodotto multicollo) | **⛔ MANCA verifica** |
| C RAM (dati di collaudo) | ✅ 1.643 messaggi (13:50), 1.622 LDV distinte | ✅ 1.622/1.622, `PREAD_COMPLETO`; 21 `PREAD_DUPLICATO` attesi (A-4) | **⛔ MANCA verifica** | **⛔ MANCA verifica** |
| C RAM (LDV di prova `C90009991000x`) | **⛔ MANCA** (insert incassi da rieseguire) | ⏳ | ⏳ | ⏳ |
| M PAE (script) | **⛔ MANCA** (nessun messaggio) | ⏳ | ⏳ | ⏳ |
| M PAE (manuali, 7 messaggi 09:11-11:42) | n.a. | ✅ l'ultimo dopo le correzioni del 21/12 | ✅ | **⛔ MANCA verifica** |
| N PAC | **⛔ MANCA** (nessun messaggio) | ⏳ | ⏳ | ⏳ |

## 1. Producer `producer-sew-sped-integr` (T-1, T-9, T-10)

| ID | P | Caso | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-001 | C | B: le 4 LDV UPS escono su `preadvising.pre-enrichment` | `canale=SDA_INT`, `id_canale=UPS`, madre valorizzata solo per la multicollo, contrassegno sulla `…002` | ✅ 15:10, 4 messaggi |
| TC-138972-002 | C | C: le LDV RAM escono | `id_canale=RAM`, `cod_servizio` RITORNO AMMINISTRATIVO | ✅ con i dati gia' in collaudo: 1.643 messaggi alle 13:50 (arretrato dal 2022, watermark vecchio). **⛔ MANCA** con le LDV di prova `C90009991000x`: rieseguire l'insert di `cco_incassato` (corretta in `8199a0d`) |
| TC-138972-002b | A | C: lotti pieni con pari merito | righe con la stessa `data_stampa` al confine del lotto rilette, scartate dal validatore come `099` | ✅ 21 LDV rilette ai confini dei lotti da 500 (`data_stampa` 7, 8 e 9/12/2022), 21 `PREAD_DUPLICATO`; vedi A-4 |
| TC-138972-003 | C | M: 5 righe + 2 sticker escono (7 messaggi) | `id_canale=PAE`, `id_anagrafico_cen` del cliente di prova, P.IVA 11 caratteri | **⛔ MANCA**: nessun messaggio. Verificare watermark `INT_STAMPA_LDV_PA` rispetto a `data_ins_dati`, `fonti` con `pae`, log del producer |
| TC-138972-004 | C | N: 2 LDV PAC escono dopo le 05:00 | `id_canale=PAC`, `data_ins` = data del ritiro (ieri) | **⛔ MANCA**: nessun messaggio. Verificare insert di `spedizioni` (colonne obbligatorie non note), watermark `INT_RITIRI_PAC`, `fonti` con `pac` |
| TC-138972-005 | A | Watermark avanza dopo il giro | `properties_pt_online`: nuovo valore = massimo letto | **⛔ MANCA verifica** (Informix) |
| TC-138972-006 | A | Lotto pieno con pari merito; invio fallito non fa avanzare il watermark (§3.6) | watermark invariato, rilettura al giro dopo | ⏳ (richiede dati costruiti apposta) |
| TC-138972-007 | M | N dopo un giorno saltato recupera entrambi i giorni | 2 giorni letti in un giro | ⏳ |
| TC-138972-008 | M | Una sola properties: N non legge prima delle 05:00 | giro prima delle 05:00 senza righe N | ⏳ |

## 2. Validatore (T-2, T-6)

| ID | P | Caso | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-010 | C | `SDA_INT` sul flusso TFI | `validato` su `preadvising.enrichment`, nessuna regola Drools, nessun 098/099 | ✅ B (5/5), C (1.622/1.622), M manuale |
| TC-138972-011 | A | `peso_grammi` valorizzato (canale in kg) | `collo.peso_grammi` = peso × 1000 | **⛔ MANCA verifica** del campo |
| TC-138972-012 | A | Secondo invio della stessa LDV | `099 Ldv presente`, nessuna seconda riga | ⏳ |
| TC-138972-013 | M | Lunghezze campi (es. `dug` ≤ 5) | scarto con errore di validazione | ✅ osservato sul canale IS (`PIAZZA` → errore `dug`) |

## 3. `ce-dichiarato-ldv`, semplificato integrazioni (T-3)

| ID | P | Caso | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-020 | C | Messaggio senza `id_postazione` non va in errore | `check-ldv` OK (prima del 21/12: errore 099 dopo 3 retry) | ✅ B 5/5, C 1.622/1.622, M manuale (`cffa91f`) |
| TC-138972-021 | A | Prodotto dall'LDV (`prodotto-by-ldv`) | `codice_prodotto`, `codice_prodotto_aptus` | ⚠️ multicollo UPS: il producer manda `441`, ce-rules lo sostituisce con `328` (vedi §7) |
| TC-138972-022 | A | Vendita e contratto dall'LDV (`vendite/by-ldv`) | `id_vendita`, `codice_contratto_sda`, conto Poste, SAP | **⛔ MANCA**: in collaudo nessuna vendita per le LDV di prova; serve un'LDV coperta da `cen_vendite` |
| TC-138972-023 | A | `codice_servizio` della fonte non sovrascritto | `PORTO ASSEGNATO` / `UPS` / `RITORNO AMMINISTRATIVO` restano | **⛔ MANCA verifica** del campo su `completed` |
| TC-138972-024 | M | Filiale e data prevista di consegna | `id_fil_dest`, `data_prevista_consegna` | ✅ B: `FILIALE_SDA` e `EAD` valorizzati ai palmari |
| TC-138972-025 | M | Canali portali invariati (MYSDA, SDA_WS, INVIO_WEB) | stesso esito di prima del rilascio | **⛔ MANCA**: regressione non eseguita |

## 4. Orchestratore e smistatore (T-3, T-4)

| ID | P | Caso | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-030 | C | Passi `check-ldv` e `normalizzazione` completati | messaggio su `preadvising.completed` | ✅ B 5/5, C 1.622/1.622, M manuale |
| TC-138972-031 | C | Smistatore: topic delle integrazioni | su `preadvising.completed.integrazioni`, **non** su `completed.sda` | ✅ B 5/5, C 1.622/1.622, M manuale (topic rinominato in `49b52e1`, ConfigMap aggiornata) |
| TC-138972-032 | C | Palmari reali (non business simulation) | traccia su `PSDA-20-04.SDA.EVENTTT.ANALDV` | ✅ B 4/4, M manuale |
| TC-138972-033 | A | Mappatura SDA verso i palmari (`CANALI_SDA` con `SDA_INT`) | `ID_PRODOTTO` = aptus, `ID_SERVIZIO` = codice prodotto, note = `consegna.note` | ✅ B (`SINT` / `328`) dopo la ConfigMap delle 11:05; ⚠️ M manuale inviato prima (mappatura generica) |
| TC-138972-034 | A | Note di consegna e prefisso `CCR - ` ai palmari | `NOTE` valorizzata per M con nota / cliente CCR | **⛔ MANCA**: M da script non risalita; nessun cliente CCR di prova |
| TC-138972-035 | M | Contrassegno ai palmari (B `…002`) | importo e flag nella traccia | **⛔ MANCA verifica** del campo |
| TC-138972-036 | M | Monitoraggio: eventi `SDA_INT` visibili (T-12) | `PREAD_EMESSO`, `PREAD_COMPLETO` | ✅ su `PRE-ADV.MONITORAGGIO-CAMBIO-STATO`; **⛔ MANCA** verifica a video |

## 5. Consumer `consumer-sew_sped-integr` e tabella (T-5, T-7, T-8)

| ID | P | Caso | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-040 | C | Riga in `sew_spedizioni_integrazioni` per ogni messaggio | `id_canale`, `id_preadvising`, filiale, `data_ins_integr` | **⛔ MANCA**: consumer in collaudo con il topic nuovo (`bc66e19`) da verificare; query nel passo "Dopo il giro" degli script |
| TC-138972-041 | A | M con sticker: una riga per madre e sticker | `id_ldv_madre` = madre sulle righe sticker | ⏳ dipende da TC-138972-003 |
| TC-138972-042 | A | B con contrassegno | `flag_contr='S'`, `importo_contrass` 49,90 (euro), `cod_tipo_pagamento` `VAR` | **⛔ MANCA verifica** (Informix) |
| TC-138972-043 | A | B multicollo | `id_ldv_madre` = `Z9999900003` sulle due righe | **⛔ MANCA verifica** (Informix) |
| TC-138972-044 | M | Duplicato `id_ldv` | record saltato con log, nessun retry | ⏳ |

## 6. Casi non ancora coperti da dati di prova

| ID | P | Caso | Cosa manca |
|---|---|---|---|
| TC-138972-050 | A | M con cliente in blocco (T-11): indirizzi `CLIENTE IN BLOCCO SERVIZIO`, nota, `BLS`, evento 81 una volta | **⛔ MANCA**: cliente di prova in `cen_blocchi_cliente_attivi` (livello 001) |
| TC-138972-051 | A | Cliente CCR: prefisso `CCR - ` nelle note (M, N) | **⛔ MANCA**: cliente di prova in `ctra_elecliccr_arch` attivo |
| TC-138972-052 | A | Prodotto e vendita valorizzati end-to-end | **⛔ MANCA**: LDV di prova in un range coperto da una vendita in `cen_vendite` di collaudo |
| TC-138972-053 | M | `id_postazione` / `is_odd` | **⛔ MANCA**: non arrivano (serve estendere `ce-vendite /vendite/by-ldv`) |
| TC-138972-054 | M | B: z_label di 11 caratteri non conforme scartata dalla SELECT | **⛔ MANCA**: riga di prova |

## 7. Anomalie aperte

| # | Dove | Descrizione | Proposta |
|---|---|---|---|
| A-1 | `ce-dichiarato-ldv` | Multicollo UPS: il producer mette `441` (con sticker), `calcolaCodiceProdotto` lo sostituisce con il prodotto di ce-rules (`328`, `SINT`). La procedura B usava le costanti `441`/`328` | Nel semplificato integrazioni, non sovrascrivere `codice_prodotto` se già valorizzato dalla fonte (come per `codice_servizio`). Da decidere |
| A-2 | Palmari, ramo SDA | `ID_SERVIZIO` = codice prodotto SDA, mentre la procedura M scriveva `id_servizio` vuoto | Confermare con chi legge `ana` |
| A-4 | Producer, lotti pieni | Le righe a pari merito al confine del lotto vengono rimandate per scelta (non si perdono righe): il validatore le scarta come `099` e nel monitoraggio compaiono come `PREAD_DUPLICATO` (21 su 1.643 nel giro RAM) | Accettarlo, oppure nel producer tenere le chiavi gia' inviate nel giro e non rimandarle. Da decidere |
| A-3 | Smistatore collaudo | Immagine senza la costante del topic nuovo: solo l'etichetta della metrica è sbagliata | Ridistribuire da `develop` (`49b52e1`) |
