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
O4: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: riga in sew_spedizioni_integrazioni DA VERIFICARE in collaudo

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (UPS) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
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

### C001_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: 1 riga, id_canale UPS, fonte B, id_ldv Z9999900001, chiave_sorgente = z_label
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C001_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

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
O3: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: contrassegno nella traccia palmari e in tabella DA VERIFICARE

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (UPS) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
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
O4: contrassegno riportato nella traccia ANA_LDV
OP: anomalia A-2 - ID_SERVIZIO = codice prodotto SDA, la procedura scriveva id_servizio vuoto: DA CONFERMARE

### C002_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: flag_contr S, importo_contrass 49,90 (euro), cod_tipo_pagamento VAR
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C002_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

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
O3: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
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

### C003_TC004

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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (UPS) non sovrascritto; filiale di consegna e data prevista valorizzate
O4: codice_prodotto 441 (multicollo con sticker) mantenuto
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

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
O4: ID_LDV_MADRE Z9999900003, NUMERO_COLLI 2
OP: anomalia A-2 - ID_SERVIZIO = codice prodotto SDA, la procedura scriveva id_servizio vuoto: DA CONFERMARE

### C003_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: 2 righe, id_ldv_madre Z9999900003
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C003_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C004 - OK - Dichiarato non standard - Fonte C RAM - Ritorno amministrativo

### C004_TC001

- fase: Estrazione fonte C e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_CCO_ANAGRAFICA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ram
I3: 1 incasso in cco_incassato su una filiale esistente di net_filiali + 1 riga in cco_anagrafica (LDV C900099910001) (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge cco_anagrafica, cco_incassato, net_filiali con la SELECT della fonte (colonna watermark data_stampa) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale RAM; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: mittente FILIALE DI <nome filiale> con indirizzo della filiale, destinatario da cco_anagrafica
O3: cod_servizio RITORNO AMMINISTRATIVO, numero_colli 1, una sola riga per id_ldv_pa (ROWID minimo)
O4: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: LDV di prova non ancora pubblicate (insert incassi da rieseguire); flusso verificato con le righe gia' presenti in collaudo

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (RITORNO AMMINISTRATIVO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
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

### C004_TC006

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

### C004_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: 1 riga, id_canale RAM, fonte C, chiave_sorgente = id_ldv_pa
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C004_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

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
O4: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (RITORNO AMMINISTRATIVO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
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

### C005_TC006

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

### C005_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: una sola riga per LDV
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C005_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C006 - OK - Dichiarato non standard - Fonte M PAE - Porto assegnato ERMES, LDV semplice

### C006_TC001

- fase: Estrazione fonte M e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_STAMPA_LDV_PA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include pae
I3: anagrafica, cliente e ritiro di prova + 1 riga in stampa_ldv_pa (LDV C900099900001), cliente non bloccato e non CCR (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge stampa_ldv_pa, stampa_ldv_pa_sticker, ritiri, clienti, cen_anagrafica con la SELECT della fonte (colonna watermark data_ins_dati) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale PAE; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: id_anagrafico_cen, partita_iva (11 caratteri) e codice_fiscale del cliente pagante (ritiri.id_cliente_pa)
O3: cod_servizio PORTO ASSEGNATO, peso_colli da stampa_ldv_pa.peso (kg)
O4: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: messaggi dello script di prova non ancora pubblicati dal producer (watermark / fonti DA VERIFICARE)

### C006_TC002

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C006_TC003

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

### C006_TC004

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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (PORTO ASSEGNATO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C006_TC005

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

### C006_TC006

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

### C006_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: 1 riga, id_canale PAE, fonte M, id_anagrafico_cen del cliente di prova
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C006_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C007 - OK - Dichiarato non standard - Fonte M PAE - Porto assegnato ERMES con nota

### C007_TC001

- fase: Estrazione fonte M e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_STAMPA_LDV_PA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include pae
I3: 1 riga in stampa_ldv_pa (LDV C900099900004) con note valorizzata (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge stampa_ldv_pa, stampa_ldv_pa_sticker, ritiri, clienti, cen_anagrafica con la SELECT della fonte (colonna watermark data_ins_dati) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale PAE; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: consegna.note dalla nota (| sostituito da spazio); prefisso CCR - solo per cliente CCR attivo
O3: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: dipende dalla pubblicazione dello script M

### C007_TC002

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C007_TC003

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

### C007_TC004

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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (PORTO ASSEGNATO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C007_TC005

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

### C007_TC006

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
O4: NOTE = consegna.note (mappatura SDA)
OP: anomalia A-2 - ID_SERVIZIO = codice prodotto SDA, la procedura scriveva id_servizio vuoto: DA CONFERMARE

### C007_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: note valorizzata
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C007_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C008 - OK - Dichiarato non standard - Fonte M PAE - Porto assegnato ERMES, madre con sticker

### C008_TC001

- fase: Estrazione fonte M e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_STAMPA_LDV_PA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include pae
I3: 1 riga madre in stampa_ldv_pa (LDV C900099900005, 3 colli) + 2 righe in stampa_ldv_pa_sticker (999000001, 999000002) (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge stampa_ldv_pa, stampa_ldv_pa_sticker, ritiri, clienti, cen_anagrafica con la SELECT della fonte (colonna watermark data_ins_dati) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale PAE; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: 3 messaggi: madre con id_ldv_madre vuoto, ogni sticker con id_ldv = sticker e id_ldv_madre = madre
O3: chiave_sorgente: ldv per la madre, ldv+sticker per gli sticker
O4: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: dipende dalla pubblicazione dello script M; formato reale dei codici sticker DA VERIFICARE

### C008_TC002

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C008_TC003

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

### C008_TC004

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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (PORTO ASSEGNATO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C008_TC005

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

### C008_TC006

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

### C008_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: 3 righe, id_ldv_madre C900099900005 sulle righe sticker
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C008_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C009 - OK - Dichiarato non standard - Fonte M PAE - Porto assegnato ERMES, cliente in blocco

### C009_TC001

- fase: Estrazione fonte M e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_STAMPA_LDV_PA, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include pae
I3: come C006 con il cliente di prova in cen_blocchi_cliente_attivi (id_livello 001, data_a vuota) (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge stampa_ldv_pa, stampa_ldv_pa_sticker, ritiri, clienti, cen_anagrafica con la SELECT della fonte (colonna watermark data_ins_dati) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale PAE; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: indirizzi e localita' sostituiti con CLIENTE IN BLOCCO SERVIZIO, recapiti vuoti, nota di non consegnabilita', servizio accessorio BLS
O3: evento 81 su ft_evento una sola volta, dopo la conferma dell'invio
O4: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: MANCA il dato di prova (blocco del cliente di prova)

### C009_TC002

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C009_TC003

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

### C009_TC004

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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (PORTO ASSEGNATO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C009_TC005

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

### C009_TC006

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

### C009_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: riga con indirizzi di blocco
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C009_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C010 - OK - Dichiarato non standard - Fonte N PAC - LDV cartacee in porto assegnato, ritiro di ieri

### C010_TC001

- fase: Estrazione fonte N e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_RITIRI_PAC, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include pac
I3: 1 ritiro di ieri chiuso (id_status 100, tipo 002, flag_attivo S) con 2 righe in spedizioni (C900099920001, C900099920002), indirizzi esistenti (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge ritiri, spedizioni, indirizzi, strade, tipi_via, clienti, cen_anagrafica con la SELECT della fonte (colonna watermark data_ritiro) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale PAC; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: solo dopo le 05:00 e solo giorni chiusi (data_ritiro <= ieri)
O3: mittente e destinatario da indirizzi/strade/tipi_via, cliente pagante = destinatario, altrimenti mittente
O4: data_ins = data_ritiro (mezzanotte)
O5: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)
OP: messaggi non ancora pubblicati; insert su spedizioni DA VERIFICARE (colonne obbligatorie non note)

### C010_TC002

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
O2: peso_grammi valorizzato (SDA_INT tra i canali in kg)
O3: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO

### C010_TC003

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

### C010_TC004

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
O2: prodotto da ce-rules prodotto-by-ldv; vendita, contratto SDA e Poste, codice SAP da vendite/by-ldv (se la LDV e' coperta da una vendita)
O3: codice_servizio della fonte (PORTO ASSEGNATO) non sovrascritto; filiale di consegna e data prevista valorizzate
OP: vendita e contratto non verificabili in collaudo con LDV di prova senza vendita in cen_vendite
OP: id_postazione e is_odd non valorizzati (serve estendere ce-vendite /vendite/by-ldv)

### C010_TC005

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

### C010_TC006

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

### C010_TC007

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena
I1: Consuma il topic "preadvising.completed.integrazioni"

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr
Scrive solo in sew_spedizioni_integrazioni (DDL ddl_sew_spedizioni_integrazioni.sql).

Verifiche:
O1: 2 righe, id_canale PAC, fonte N
O2: id_preadvising, id_canale, cod_servizio, id_fil_dest e data_ins_integr valorizzati; progressivo assegnato dal DB
OP: verifica della tabella in collaudo DA ESEGUIRE

### C010_TC008

- fase: Monitoring
- sistema: SDA-NEW
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
ce-event-handler-monitoring (MONITORING_FILTRO_CANALE_ALLOWED con SDA_INT)

Verifiche:
O1: eventi del preadvising visibili nel monitoraggio con canale SDA_INT: PREAD_EMESSO, PREAD_COMPLETO
OP: verifica a video DA ESEGUIRE

## C011 - KO - Dichiarato non standard - Fonte B UPS - Stessa LDV pubblicata due volte

### C011_TC001

- fase: Estrazione fonte B e pubblicazione (producer-sew-sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
I1: watermark in properties_pt_online (area preadvising, classe INT_UPS_BZ0_ARCH, chiave data_ins) precedente ai dati di prova
I2: properties producer-sew-sped-integr.xml con fonti che include ups
I3: riga gia' pubblicata in un giro precedente e riletta (o rimandata) (dati anonimi)
Rif.: dichiarato-non-standard.md (par. 3-11); producer-sew-sped-integr README; ICD_PREADVISING_LDV v13

#### Azioni e verifiche

Descrizione:
producer-sew-sped-integr
Legge ups_bz0_arch, cco_ups_carica_lista_arch con la SELECT della fonte (colonna watermark data_ins) e pubblica un messaggio per LDV.

Verifiche:
O1: pubblica su "preadvising.pre-enrichment" con canale SDA_INT e id_canale UPS; chiave del record = id_ldv; header traceId = id_preadvising (UUID), fileId vuoto
O2: secondo messaggio con id_preadvising nuovo
O3: il watermark avanza solo se tutti gli invii sono confermati (log del producer, properties_pt_online)

### C011_TC002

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
O1: 099 Ldv presente, PREAD_DUPLICATO; nessun messaggio su preadvising.enrichment
O2: pubblica su "PRE-ADV.MONITORAGGIO-CAMBIO-STATO" e "preadvising.evensource": PREAD_EMESSO; PREAD_DUPLICATO (ST_R0003)

### C011_TC003

- fase: Scrittura sew_spedizioni_integrazioni (consumer-sew_sped-integr)
- sistema: ACN-OLD
- fornitore: ACN

#### Prerequisiti

Prerequisito:
Esecuzione test precedente in catena

#### Azioni e verifiche

Descrizione:
consumer-sew_sped-integr

Verifiche:
O1: nessuna seconda riga (indice unico su id_ldv; duplicato saltato con log)

