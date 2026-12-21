# 138972 — Test dichiarato non standard (`SDA_INT`), collaudo

Esiti al 21/12/2026, letti dai topic Kafka di collaudo. Test list formale (solo i test OK): [../uat/testlist.md](../uat/testlist.md).

Dati di prova anonimi:
- UPS: [collaudo-altre-fonti-insert.sql](collaudo-altre-fonti-insert.sql)
- PAE, RAM, PAC: [collaudo-insert-puntuali.sql](collaudo-insert-puntuali.sql)
- casi particolari: [collaudo-casi-mancanti.sql](collaudo-casi-mancanti.sql)

Catena: producer → validatore → ce-dichiarato-ldv → orchestratore → smistatore → `preadvising.completed.integrazioni`
e palmari (`PSDA-20-04.SDA.EVENTTT.ANALDV`) → consumer → `sew_spedizioni_integrazioni`.

## Casi

| # | Fonte | Caso | LDV di prova | Esito |
|---|---|---|---|---|
| 1 | B UPS | semplice | `Z9999900001` | OK fino ai palmari |
| 2 | B UPS | contrassegno 49,90 € | `Z9999900002` | OK fino ai palmari; tipo contrassegno diverso dalla procedura (A-6) |
| 3 | B UPS | multicollo | `Z9999900003`, `…004` | KO: il prodotto 441 diventa 328 (A-1) |
| 4 | C RAM | ritorno amministrativo | 1.643 righe già in collaudo | OK fino ai palmari; traccia senza prodotto (A-8) |
| 5 | C RAM | pari merito ai confini del lotto | stesse righe | OK: 21 duplicati attesi (A-4) |
| 6 | C RAM | LDV di prova | `C900099910001`, `…002` | da rifare con lo script puntuale |
| 7 | M PAE | semplice, con nota, madre con sticker | `C900099900001`..`005`, sticker `999000001`, `…002` | da rifare con lo script puntuale |
| 8 | N PAC | ritiro di ieri | `C900099920001`, `…002` | da rifare con lo script puntuale |
| 9 | M PAE | cliente in blocco | `C900099900006` | da fare (casi mancanti) |
| 10 | M PAE | cliente CCR | `C900099900007` | da fare (casi mancanti) |
| 11 | B UPS | z_label non conforme scartata | `ZZ999900005` | da fare (casi mancanti) |
| 12 | B UPS | stessa LDV ripubblicata (099) | `Z9999900001` | da fare (casi mancanti) |
| 13 | N PAC | giorno saltato | `C900099920003` | da fare (casi mancanti) |

## Perché PAE, PAC e RAM di prova non sono risalite

Negli script precedenti i segnaposto erano tra apici (`'<ID_RITIRO>'`, `'<ID_RITIRO_N>'`, `'<COD_FIL>'`). Un
segnaposto non sostituito non dà errore nell'insert, ma la riga non esce dalla SELECT del producer:
- **PAE**: `id_ritiro` non numerico, quindi scartato da `isnumber`; la join con `ritiri` può anche fermare
  tutta la fonte con un errore di conversione;
- **PAC**: `spedizioni.id_ritiro` diverso da `ritiri.id_ritiro_ch`;
- **RAM**: l'incasso è andato in duplicato.

Lo script puntuale non ha segnaposto: gli id si collegano con `UPDATE ... = (SELECT ...)`. Il passo 0 conferma la
causa sui dati già inseriti, il passo 7 esegue le SELECT del producer sulle LDV di prova.

## Verifiche ancora da fare sui casi OK

- Riga in `sew_spedizioni_integrazioni` (tutte le fonti).
- Avanzamento del watermark in `properties_pt_online`.
- `peso_grammi`: le UPS di prova hanno peso 0, serve una riga con peso.
- Vendita e contratto: serve un'LDV coperta da una vendita.
- Regressione dei canali portali (MYSDA, SDA_WS, INVIO_WEB).

## Anomalie aperte

| # | Dove | Cosa | Proposta |
|---|---|---|---|
| A-1 | ce-dichiarato-ldv | Multicollo UPS: il 441 della fonte diventa 328 | Non sovrascrivere il prodotto già valorizzato dalla fonte |
| A-2 | Palmari | `ID_SERVIZIO` = codice prodotto; la procedura lo lasciava vuoto | Confermare con chi legge `ana` |
| A-3 | Smistatore collaudo | Immagine senza la costante del topic nuovo (solo etichetta delle metriche) | Ridistribuire da `develop` |
| A-4 | Producer | Righe a pari merito al confine del lotto rimandate: 099 e `PREAD_DUPLICATO` | Accettarlo o tenere le chiavi già inviate |
| A-5 | Palmari | Alle 15:42 la procedura B ancora attiva in collaudo ha ritracciato `Z9999900001..004`: doppia traccia | Confermare se girano in parallelo; in produzione la B si spegne al rilascio |
| A-6 | Palmari, contrassegno | Catena nuova `CA1 - Contrassegno Ass. Post/Banc`, procedura B `CA3 - Contrassegno C/C` | Allineare la trascodifica alla procedura B |
| A-7 | Palmari, UPS | Manca `ID_LDV_UPS` (z_label) che la procedura B valorizza | Valorizzarlo se chi legge `ana` lo usa |
| A-8 | ce-dichiarato-ldv, RAM | Le RAM arrivano senza `codice_prodotto`: traccia senza `ID_PRODOTTO` e `ID_SERVIZIO` | Regola ce-rules per `SDA_INT`/RAM o prodotto fisso per il ritorno amministrativo |
| — | ce-vendite | `id_postazione` e `is_odd` non valorizzati | Estendere `/vendite/by-ldv` |
