---
iniziativa: 138972
nome_file: TOTALE_ST_SDA_138972_Dichiarato_non_standard_v1.xlsx
titolo_iniziativa: Preadvising Fast - Dichiarato non standard (SDA_INT)
piattaforma: SDA
test_manager: DA DEFINIRE
workpackage: BC-POS
consegna_completa: NO
default_id1: MA01
default_macro: Caricamento Preadvising
default_risk: 2
default_pri: 2
default_durata: 00:20
default_tipologia: Funzionalità
default_livello: Integrato
---

# Test list UAT - Dichiarato non standard (canale SDA_INT)

<!-- Master della test list. Si modifica qui; l'Excel si rigenera con md2xlsx.py (iniziative/136596/uat). -->
<!-- Fonti B (UPS), C (RAM), M (PAE), N (PAC): dalle procedure clicon_selez_dati_sew_pre_fil_sub_b/c/m/n_pp al nuovo -->
<!-- producer-sew-sped-integr e alla catena preadvising. Progetto: iniziative/138972/dichiarato-non-standard.md. -->
<!-- Contiene solo i test eseguiti con esito positivo in collaudo (21/12/2026). Quelli ancora da eseguire, -->
<!-- le anomalie e gli esiti per LDV sono in test/TEST-LIST.md; si aggiungono qui quando passano. -->
<!-- Dati di prova anonimi: iniziative/138972/test/collaudo-*-insert.sql. Esiti della campagna: test/TEST-LIST.md. -->

## C001 - OK - Dichiarato non standard - Fonte B UPS - Spedizione UPS semplice, 1 collo

### C001_TC001

- fase: Estrazione fonte B e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_UPS_BZ0_ARCH, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ups
I3: 1 riga in ups_bz0_arch, LDV Z9999900001, destinazione IT, nessuna riga in cco_ups_carica_lista_arch (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge ups_bz0_arch, cco_ups_carica_lista_arch con la SELECT della fonte (colonna watermark data_ins) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale UPS; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: id_prodotto 328 (nessuna z_label_iniziale), numero_colli 1, cod_servizio UPS
O3: contrassegno assente: flag N, cod_tipo_pagamento vuoto

### C001_TC002

- fase: Validazione
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.pre-enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-validatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione validato: flusso TFI (TfiFlussoHandler), nessuna regola Drools, nessun 098/099
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C001_TC003

- fase: Verifiche formali, Arricchimento
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-orchestratore
Azioni del canale SDA_INT: check-ldv e normalizzazione (come IS).

Verifiche:
O1: pubblica su "preadvising.enrichment.ldv" (check-ldv) e "Preadvising.enrichment.normalizzatore"
O2: a passi completati pubblica su "preadvising.completed" (result OK)
O3: pubblica PREAD_COMPLETO sul monitoraggio

### C001_TC004

- fase: check-ldv, semplificato integrazioni (ce-dichiarato-ldv)
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment.ldv"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-ldv
Canale SDA_INT: processo semplificato integrazioni (senza cliente configurato ne' postazione).

Verifiche:
O1: nessun errore per id_postazione assente; pubblica su "preadvising.enrichment" con tipo_lavorazione check-ldv e result OK
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C001_TC005

- fase: Normalizzazione indirizzi
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "Preadvising.enrichment.normalizzatore"

#### Azioni e verifiche

Descrizione:
normalizzatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione NORMALIZZAZIONE: indirizzi di mittente e destinatario normalizzati

### C001_TC006

- fase: Smistatore
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-smistatore
SDA_INT in CANALI_SDA_INTEGRAZIONI (topic dedicato) e in CANALI_SDA (mappatura palmari), non in CANALI_BS_PALMARI.

Verifiche:
O1: pubblica su "preadvising.completed.integrazioni" e NON su "preadvising.completed.sda"
O2: pubblica la traccia sul topic dei palmari reali "PSDA-20-04.SDA.EVENTTT.ANALDV" (non preadvising.bs.ana.ldv), una TRACE per collo
O3: mappatura SDA: ID_PRODOTTO = codice_prodotto_aptus, ID_SERVIZIO = codice_prodotto, BARCODE_SERVIZIO = codice_servizio_accessorio, NOTE = consegna.note; FILIALE_SDA ed EAD valorizzati
OP: anomalia A-2 - ID_SERVIZIO = codice prodotto SDA, la procedura scriveva id_servizio vuoto: DA CONFERMARE

## C002 - OK - Dichiarato non standard - Fonte B UPS - Spedizione UPS con contrassegno

### C002_TC001

- fase: Estrazione fonte B e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_UPS_BZ0_ARCH, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ups
I3: 1 riga in ups_bz0_arch (LDV Z9999900002) + 1 riga in cco_ups_carica_lista_arch con eur 49,90 e id_mod_pagamento vuoto (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge ups_bz0_arch, cco_ups_carica_lista_arch con la SELECT della fonte (colonna watermark data_ins) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale UPS; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: contrassegno: flag_contrassegno S, importo_contrassegno 49,90 (euro), cod_tipo_pagamento VAR

### C002_TC002

- fase: Validazione
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.pre-enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-validatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione validato: flusso TFI (TfiFlussoHandler), nessuna regola Drools, nessun 098/099
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C002_TC003

- fase: Verifiche formali, Arricchimento
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-orchestratore
Azioni del canale SDA_INT: check-ldv e normalizzazione (come IS).

Verifiche:
O1: pubblica su "preadvising.enrichment.ldv" (check-ldv) e "Preadvising.enrichment.normalizzatore"
O2: a passi completati pubblica su "preadvising.completed" (result OK)
O3: pubblica PREAD_COMPLETO sul monitoraggio

### C002_TC004

- fase: check-ldv, semplificato integrazioni (ce-dichiarato-ldv)
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment.ldv"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-ldv
Canale SDA_INT: processo semplificato integrazioni (senza cliente configurato ne' postazione).

Verifiche:
O1: nessun errore per id_postazione assente; pubblica su "preadvising.enrichment" con tipo_lavorazione check-ldv e result OK
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C002_TC005

- fase: Normalizzazione indirizzi
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "Preadvising.enrichment.normalizzatore"

#### Azioni e verifiche

Descrizione:
normalizzatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione NORMALIZZAZIONE: indirizzi di mittente e destinatario normalizzati

### C002_TC006

- fase: Smistatore
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-smistatore
SDA_INT in CANALI_SDA_INTEGRAZIONI (topic dedicato) e in CANALI_SDA (mappatura palmari), non in CANALI_BS_PALMARI.

Verifiche:
O1: pubblica su "preadvising.completed.integrazioni" e NON su "preadvising.completed.sda"
O2: pubblica la traccia sul topic dei palmari reali "PSDA-20-04.SDA.EVENTTT.ANALDV" (non preadvising.bs.ana.ldv), una TRACE per collo
O3: mappatura SDA: ID_PRODOTTO = codice_prodotto_aptus, ID_SERVIZIO = codice_prodotto, BARCODE_SERVIZIO = codice_servizio_accessorio, NOTE = consegna.note; FILIALE_SDA ed EAD valorizzati
OP: anomalia A-2 - ID_SERVIZIO = codice prodotto SDA, la procedura scriveva id_servizio vuoto: DA CONFERMARE

## C003 - OK - Dichiarato non standard - Fonte B UPS - Spedizione UPS multicollo (2 colli)

### C003_TC001

- fase: Estrazione fonte B e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_UPS_BZ0_ARCH, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ups
I3: 2 righe in ups_bz0_arch (LDV Z9999900003, Z9999900004) con z_label_iniziale Z9999900003 e shipment_package_ccl_quantity 2 (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge ups_bz0_arch, cco_ups_carica_lista_arch con la SELECT della fonte (colonna watermark data_ins) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale UPS; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: 2 messaggi, id_ldv_madre Z9999900003 su entrambi, numero_colli 2, id_prodotto 441
OP: anomalia A-1 - ce-dichiarato-ldv sostituisce 441 con il prodotto di ce-rules (328): DA DECIDERE

### C003_TC002

- fase: Validazione
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.pre-enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-validatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione validato: flusso TFI (TfiFlussoHandler), nessuna regola Drools, nessun 098/099
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C003_TC003

- fase: Verifiche formali, Arricchimento
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-orchestratore
Azioni del canale SDA_INT: check-ldv e normalizzazione (come IS).

Verifiche:
O1: pubblica su "preadvising.enrichment.ldv" (check-ldv) e "Preadvising.enrichment.normalizzatore"
O2: a passi completati pubblica su "preadvising.completed" (result OK)
O3: pubblica PREAD_COMPLETO sul monitoraggio

### C003_TC005

- fase: Normalizzazione indirizzi
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "Preadvising.enrichment.normalizzatore"

#### Azioni e verifiche

Descrizione:
normalizzatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione NORMALIZZAZIONE: indirizzi di mittente e destinatario normalizzati

### C003_TC006

- fase: Smistatore
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-smistatore
SDA_INT in CANALI_SDA_INTEGRAZIONI (topic dedicato) e in CANALI_SDA (mappatura palmari), non in CANALI_BS_PALMARI.

Verifiche:
O1: pubblica su "preadvising.completed.integrazioni" e NON su "preadvising.completed.sda"
O2: pubblica la traccia sul topic dei palmari reali "PSDA-20-04.SDA.EVENTTT.ANALDV" (non preadvising.bs.ana.ldv), una TRACE per collo
O3: mappatura SDA: ID_PRODOTTO = codice_prodotto_aptus, ID_SERVIZIO = codice_prodotto, BARCODE_SERVIZIO = codice_servizio_accessorio, NOTE = consegna.note; FILIALE_SDA ed EAD valorizzati
OP: anomalia A-2 - ID_SERVIZIO = codice prodotto SDA, la procedura scriveva id_servizio vuoto: DA CONFERMARE

## C004 - OK - Dichiarato non standard - Fonte C RAM - Ritorno amministrativo

### C004_TC001

- fase: Estrazione fonte C e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_CCO_ANAGRAFICA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ram
I3: righe di cco_anagrafica gia' presenti in collaudo (1.643 righe, data_stampa dal 2022), incassi su filiali esistenti di net_filiali
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge cco_anagrafica, cco_incassato, net_filiali con la SELECT della fonte (colonna watermark data_stampa) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale RAM; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: mittente FILIALE DI <nome filiale> con indirizzo della filiale, destinatario da cco_anagrafica
O3: cod_servizio RITORNO AMMINISTRATIVO, numero_colli 1, una sola riga per id_ldv_pa (ROWID minimo)

### C004_TC002

- fase: Validazione
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.pre-enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-validatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione validato: flusso TFI (TfiFlussoHandler), nessuna regola Drools, nessun 098/099
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C004_TC003

- fase: Verifiche formali, Arricchimento
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-orchestratore
Azioni del canale SDA_INT: check-ldv e normalizzazione (come IS).

Verifiche:
O1: pubblica su "preadvising.enrichment.ldv" (check-ldv) e "Preadvising.enrichment.normalizzatore"
O2: a passi completati pubblica su "preadvising.completed" (result OK)
O3: pubblica PREAD_COMPLETO sul monitoraggio

### C004_TC004

- fase: check-ldv, semplificato integrazioni (ce-dichiarato-ldv)
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment.ldv"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-ldv
Canale SDA_INT: processo semplificato integrazioni (senza cliente configurato ne' postazione).

Verifiche:
O1: nessun errore per id_postazione assente; pubblica su "preadvising.enrichment" con tipo_lavorazione check-ldv e result OK
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C004_TC005

- fase: Normalizzazione indirizzi
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "Preadvising.enrichment.normalizzatore"

#### Azioni e verifiche

Descrizione:
normalizzatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione NORMALIZZAZIONE: indirizzi di mittente e destinatario normalizzati

## C005 - OK - Dichiarato non standard - Fonte C RAM - Lotto pieno con righe a pari merito sul watermark

### C005_TC001

- fase: Estrazione fonte C e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_CCO_ANAGRAFICA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ram
I3: arretrato di cco_anagrafica oltre 500 righe con gruppi di righe con la stessa data_stampa al confine dei lotti (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge cco_anagrafica, cco_incassato, net_filiali con la SELECT della fonte (colonna watermark data_stampa) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale RAM; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: lotti da 500, al massimo max-lotti per giro; watermark del lotto pieno = valore piu' alto strettamente minore dell'ultimo letto
O3: le righe a pari merito si rileggono nel lotto successivo
OP: anomalia A-4 - i duplicati attesi compaiono nel monitoraggio come PREAD_DUPLICATO: DA DECIDERE se evitarli nel producer

### C005_TC002

- fase: Validazione
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.pre-enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-validatore

Verifiche:
O1: le LDV gia' pubblicate nello stesso giro sono scartate come 099 Ldv presente (PREAD_DUPLICATO)
O2: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C005_TC003

- fase: Verifiche formali, Arricchimento
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-orchestratore
Azioni del canale SDA_INT: check-ldv e normalizzazione (come IS).

Verifiche:
O1: pubblica su "preadvising.enrichment.ldv" (check-ldv) e "Preadvising.enrichment.normalizzatore"
O2: a passi completati pubblica su "preadvising.completed" (result OK)
O3: pubblica PREAD_COMPLETO sul monitoraggio

### C005_TC004

- fase: check-ldv, semplificato integrazioni (ce-dichiarato-ldv)
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.enrichment.ldv"

#### Azioni e verifiche

Descrizione:
ce-dichiarato-ldv
Canale SDA_INT: processo semplificato integrazioni (senza cliente configurato ne' postazione).

Verifiche:
O1: nessun errore per id_postazione assente; pubblica su "preadvising.enrichment" con tipo_lavorazione check-ldv e result OK
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C005_TC005

- fase: Normalizzazione indirizzi
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "Preadvising.enrichment.normalizzatore"

#### Azioni e verifiche

Descrizione:
normalizzatore

Verifiche:
O1: pubblica su "preadvising.enrichment" con tipo_lavorazione NORMALIZZAZIONE: indirizzi di mittente e destinatario normalizzati
