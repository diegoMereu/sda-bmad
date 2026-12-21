# 138972 — TEST-LIST dichiarato non standard (`SDA_INT`), collaudo

Progetto: [dichiarato-non-standard.md](../dichiarato-non-standard.md) (§11, casi T-1..T-12). Ambiente: **collaudo**.
Esiti al 21/12/2026, letti dai topic Kafka di collaudo (sola lettura, senza consumer group).

Esito: ✅ OK · ❌ KO · ⚠️ anomalia da decidere · ⏳ da eseguire · **⛔ MANCA** (dato, script, verifica o rilascio che
non c'è ancora). Priorità: **C** critico, **A** alto, **M** medio.

Dati di prova anonimi: [collaudo-pae-insert.sql](collaudo-pae-insert.sql) (M),
[collaudo-altre-fonti-insert.sql](collaudo-altre-fonti-insert.sql) (B, C, N). Le estrazioni di produzione da cui
sono costruiti restano in questa cartella, fuori da git.

Catena di ogni fonte: producer → `preadvising.pre-enrichment` → validatore (flusso TFI) → `ce-dichiarato-ldv`
(semplificato integrazioni) → orchestratore (`check-ldv`, `normalizzazione`) → `preadvising.completed` → smistatore →
`preadvising.completed.integrazioni` + palmari reali `PSDA-20-04.SDA.EVENTTT.ANALDV` → `consumer-sew_sped-integr` →
`sew_spedizioni_integrazioni`.

## Riepilogo

| Fonte | Messaggi su `pre-enrichment` | Fino a `completed.integrazioni` | Palmari | Tabella |
|---|---|---|---|---|
| B UPS | ✅ 5 (4 di prova alle 15:10, 1 reale alle 13:50) | ✅ 5/5, `PREAD_COMPLETO` | ✅ 4/4 di prova (⚠️ A-1, A-6, A-7); ⚠️ A-5 traccia doppia dalla procedura B alle 15:42 | **⛔ MANCA verifica** |
| C RAM | ✅ 1.643 (13:50, 1.622 LDV distinte, dati gia' in collaudo) | ✅ 1.622/1.622, `PREAD_COMPLETO`; 21 `PREAD_DUPLICATO` attesi (A-4) | ⚠️ 1.622/1.622 tracce, senza `ID_PRODOTTO`/`ID_SERVIZIO` (A-8) | **⛔ MANCA verifica** |
| C RAM, LDV di prova | **⛔ MANCA** (insert incassi da rieseguire) | ⏳ | ⏳ | ⏳ |
| M PAE, script | **⛔ MANCA** (nessun messaggio) | ⏳ | ⏳ | ⏳ |
| M PAE, iniettati a mano | n.a. (7 messaggi 09:11-11:42) | ✅ l'ultimo, dopo le correzioni del 21/12 | ✅ | **⛔ MANCA verifica** |
| N PAC | **⛔ MANCA** (nessun messaggio) | ⏳ | ⏳ | ⏳ |


## B — UPS con destinazione Italia (`id_canale = UPS`)

| LDV di prova | Casistica |
|---|---|
| `Z9999900001` | semplice, 1 collo |
| `Z9999900002` | contrassegno 49,90 € |
| `Z9999900003`, `Z9999900004` | multicollo, madre `Z9999900003` |

| ID | P | Tappa | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-B01 | C | Producer | 4 messaggi `SDA_INT`/`UPS`; madre solo sulla multicollo; contrassegno sulla `…002` | ✅ 15:10 |
| TC-138972-B02 | C | Validatore | `validato`, nessun 098/099 | ✅ 5/5 |
| TC-138972-B03 | C | `ce-dichiarato-ldv` | `check-ldv` OK senza `id_postazione` | ✅ 5/5 |
| TC-138972-B04 | A | `ce-dichiarato-ldv`, prodotto | `codice_prodotto` `441` per la multicollo, `328` per le altre (come la procedura B) | ⚠️ A-1: la multicollo arriva con `328` |
| TC-138972-B05 | C | Orchestratore e smistatore | su `completed` e `completed.integrazioni`, non su `completed.sda` | ✅ 5/5 |
| TC-138972-B06 | C | Palmari | traccia sul topic reale, mappatura SDA (`ID_PRODOTTO` `SINT`, `ID_SERVIZIO` `328`), `FILIALE_SDA` ed `EAD` valorizzati | ✅ 4/4 |
| TC-138972-B07 | M | Palmari, contrassegno | importo e flag nella traccia della `…002` | ⚠️ 16:05: `IMPORTO_CONTRASS` 4990 e `COD_TIPO_PAGAMENTO` `VAR` come la procedura B; `SERVIZI` `CA1 - Contrassegno Ass. Post/Banc` contro `CA3 - Contrassegno C/C` della procedura B (A-6) |
| TC-138972-B08 | M | Monitoraggio | `PREAD_EMESSO` → `PREAD_COMPLETO` | ✅ topic; **⛔ MANCA** a video |
| TC-138972-B09 | C | Tabella | 4 righe, `id_canale` `UPS`, `id_fil_dest` | **⛔ MANCA verifica** |
| TC-138972-B10 | A | Tabella, contrassegno | `flag_contr` `S`, `importo_contrass` 49,90 (euro), `cod_tipo_pagamento` `VAR` | **⛔ MANCA verifica** |
| TC-138972-B11 | A | Tabella, multicollo | `id_ldv_madre` `Z9999900003` sulle due righe | **⛔ MANCA verifica** |
| TC-138972-B12 | M | Producer, filtro z_label | z_label di 11 caratteri non conforme scartata | **⛔ MANCA** riga di prova (`ZZ999900005` non vista su nessun topic fino alle 16:05: da confermare che la riga sia stata inserita) |


## C — Ritorno amministrativo (`id_canale = RAM`)

| LDV | Casistica |
|---|---|
| 1.643 righe gia' in collaudo (`cco_anagrafica`, `data_stampa` dal 2022) | arretrato letto al primo giro |
| `C900099910001`, `C900099910002` (prova) | mittente = filiale da `net_filiali` |

| ID | P | Tappa | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-C01 | C | Producer | `SDA_INT`/`RAM`, `cod_servizio` RITORNO AMMINISTRATIVO, mittente `FILIALE DI …` | ✅ 1.643 messaggi alle 13:50 (dati di collaudo); **⛔ MANCA** con le LDV di prova (rieseguire l'insert di `cco_incassato`, corretta in `8199a0d`) |
| TC-138972-C02 | A | Producer, lotti pieni e pari merito | righe con la stessa `data_stampa` al confine del lotto rilette, scartate come `099` | ✅ 21 LDV rilette ai confini dei lotti da 500 (7, 8 e 9/12/2022), 21 `PREAD_DUPLICATO` (A-4) |
| TC-138972-C03 | A | Producer, watermark | avanza al massimo letto | **⛔ MANCA verifica** (Informix) |
| TC-138972-C04 | C | Validatore e `ce-dichiarato-ldv` | `validato`, `check-ldv` OK | ✅ 1.622/1.622 |
| TC-138972-C05 | C | Orchestratore e smistatore | su `completed.integrazioni` | ✅ 1.622/1.622 |
| TC-138972-C06 | C | Palmari | traccia sul topic reale | ⚠️ 16:05: 1.622 tracce (1.622 LDV distinte) tra le 13:50 e le 14:30, mittente `FILIALE DI …`; mancano `ID_PRODOTTO` e `ID_SERVIZIO` (A-8), 128 senza `FILIALE_SDA`, `EAD` su 573 |
| TC-138972-C07 | C | Tabella | una riga per LDV distinta, nessun doppione | **⛔ MANCA verifica** |


## M — Porto assegnato stampato da ERMES (`id_canale = PAE`)

| LDV di prova | Casistica |
|---|---|
| `C900099900001`..`003` | semplici, cliente pagante di prova (`AN2026122199000000001`) |
| `C900099900004` | con nota (nota di consegna) |
| `C900099900005` + sticker `999000001`, `999000002` | madre con sticker: un evento per madre e sticker |
| messaggi iniettati a mano il 21/12 (`3c65c64b…` e precedenti) | primo test, errore poi corretto in `ce-dichiarato-ldv` |

| ID | P | Tappa | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-M01 | C | Producer | 7 messaggi `SDA_INT`/`PAE` (5 LDV + 2 sticker), `id_anagrafico_cen` e P.IVA del cliente di prova | **⛔ MANCA**: nessun messaggio. Verificare watermark `INT_STAMPA_LDV_PA` rispetto a `data_ins_dati`, `fonti` con `pae`, log del producer |
| TC-138972-M02 | C | `ce-dichiarato-ldv` senza postazione | `check-ldv` OK (prima del 21/12: 099 dopo 3 retry) | ✅ manuale, dopo `cffa91f` |
| TC-138972-M03 | C | Orchestratore e smistatore | su `completed.integrazioni` (nome corretto in `49b52e1`) | ✅ manuale |
| TC-138972-M04 | A | Palmari, mappatura SDA (`CANALI_SDA` con `SDA_INT`) | `ID_PRODOTTO` aptus, `ID_SERVIZIO` codice prodotto, note da `consegna.note` | ⚠️ manuale inviato prima della ConfigMap (mappatura generica); **⛔ MANCA** con lo script |
| TC-138972-M05 | A | Palmari, nota di consegna | `NOTE` valorizzata per la `…004` | **⛔ MANCA** (dipende da M01) |
| TC-138972-M06 | A | Tabella, sticker | una riga per madre e per ogni sticker, `id_ldv_madre` sulle righe sticker | **⛔ MANCA** (dipende da M01) |
| TC-138972-M07 | A | Cliente in blocco (T-11) | indirizzi `CLIENTE IN BLOCCO SERVIZIO`, nota, `BLS`, evento 81 una volta | **⛔ MANCA**: cliente di prova in `cen_blocchi_cliente_attivi` livello 001 |
| TC-138972-M08 | A | Cliente CCR | prefisso `CCR - ` nelle note | **⛔ MANCA**: cliente di prova in `ctra_elecliccr_arch` attivo |


## N — LDV cartacee in porto assegnato (`id_canale = PAC`)

| LDV di prova | Casistica |
|---|---|
| `C900099920001`, `C900099920002` | ritiro di ieri chiuso (`id_status 100`), cliente pagante di prova |

| ID | P | Tappa | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-N01 | C | Producer | 2 messaggi `SDA_INT`/`PAC` dopo le 05:00, `data_ins` = data del ritiro | **⛔ MANCA**: nessun messaggio. Verificare l'insert su `spedizioni` (colonne obbligatorie non note), watermark `INT_RITIRI_PAC`, `fonti` con `pac` |
| TC-138972-N02 | M | Producer, giorno saltato | il giro recupera entrambi i giorni | ⏳ |
| TC-138972-N03 | M | Producer, prima delle 05:00 | nessuna riga N | ⏳ |
| TC-138972-N04 | C | Catena fino alla tabella | come B e C | ⏳ (dipende da N01) |


## Casi comuni

| ID | P | Caso | Verifica | Esito |
|---|---|---|---|---|
| TC-138972-X01 | A | Seconda pubblicazione della stessa LDV (T-6) | `099 Ldv presente`, nessuna seconda riga | ✅ osservato con i pari merito RAM (C02); in tabella **⛔ MANCA verifica** |
| TC-138972-X02 | A | `peso_grammi` (canale in kg) | `collo.peso_grammi` = peso × 1000 | **⛔ MANCA**: le UPS di prova hanno peso 0 (`peso_totale` "0" su `completed`, `PESO_COLLI` 0 anche nella procedura B), `peso_grammi` assente; serve una riga con peso |
| TC-138972-X03 | A | `codice_servizio` della fonte non sovrascritto | `UPS`, `RITORNO AMMINISTRATIVO`, `PORTO ASSEGNATO` restano su `completed` | ✅ 16:05 `UPS` 4/4, `RITORNO AMMINISTRATIVO` 1.622/1.622; **⛔ MANCA** `PORTO ASSEGNATO` (M, N) |
| TC-138972-X04 | A | Vendita e contratto dall'LDV | `id_vendita`, contratto SDA e Poste, SAP | **⛔ MANCA**: LDV di prova coperta da una vendita in `cen_vendite` di collaudo |
| TC-138972-X05 | M | `id_postazione`, `is_odd` | valorizzati | **⛔ MANCA**: serve estendere `ce-vendite /vendite/by-ldv` |
| TC-138972-X06 | A | Regressione canali portali (MYSDA, SDA_WS, INVIO_WEB) | esito invariato | **⛔ MANCA**: non eseguita |
| TC-138972-X07 | M | Invio fallito non fa avanzare il watermark (§3.6) | watermark invariato, rilettura al giro dopo | ⏳ |


## Anomalie aperte

| # | Dove | Descrizione | Proposta |
|---|---|---|---|
| A-1 | `ce-dichiarato-ldv` | Multicollo UPS: il producer mette `441`, `calcolaCodiceProdotto` lo sostituisce con il prodotto di ce-rules (`328`, `SINT`). La procedura B usava le costanti | Nel semplificato integrazioni non sovrascrivere `codice_prodotto` gia' valorizzato dalla fonte (come per `codice_servizio`). Da decidere |
| A-2 | Palmari, ramo SDA | `ID_SERVIZIO` = codice prodotto SDA; la procedura M scriveva `id_servizio` vuoto | Confermare con chi legge `ana` |
| A-3 | Smistatore collaudo | Immagine senza la costante del topic nuovo: solo l'etichetta della metrica e' sbagliata | Ridistribuire da `develop` (`49b52e1`) |
| A-4 | Producer, lotti pieni | Le righe a pari merito al confine del lotto si rimandano per scelta: `099` sul validatore e `PREAD_DUPLICATO` nel monitoraggio (21 su 1.643 nel giro RAM) | Accettarlo, oppure tenere nel producer le chiavi gia' inviate nel giro. Da decidere |
| A-5 | Palmari, procedura B legacy ancora attiva in collaudo | Alle 15:42 un messaggio senza `traceparent` (14 tracce, formato procedura B: `ID_LDV_UPS`, `PESO_COLLI`, `DIM_*`) ripubblica `Z9999900001..004` gia' tracciate dalla catena nuova alle 15:10: doppia traccia `ANA_LDV` per LDV | Confermare se in collaudo le due procedure girano in parallelo per confronto; in produzione la B va spenta al rilascio |
| A-6 | Palmari, contrassegno UPS | `Z9999900002`: catena nuova `SERVIZI` `CA1 - Contrassegno Ass. Post/Banc`, procedura B `CA3 - Contrassegno C/C` (stesso importo 4990, `VAR`) | Allineare la trascodifica del tipo contrassegno alla procedura B |
| A-7 | Palmari, UPS | La traccia nuova non ha `ID_LDV_UPS` (procedura B: z_label, es. `99990033334` per la `…001`, l'LDV stessa per la multicollo); manca anche `IMPORTO_ASS` 0 | Valorizzare `ID_LDV_UPS` dalla z_label se chi legge `ana` lo usa |
| A-8 | `ce-dichiarato-ldv` / palmari, RAM | Su `completed` le 1.622 RAM non hanno `codice_prodotto` ne' `codice_prodotto_aptus` (le UPS si': `328`/`SINT`), quindi la traccia palmari esce senza `ID_PRODOTTO` e `ID_SERVIZIO` | Verificare la regola ce-rules per `SDA_INT`/RAM o una costante di prodotto per il ritorno amministrativo |
