# 136596 — Eurodis autoproduttore · Punti aperti 


## OP-01 · BEP non accetta indirizzi esteri -> in corso

- **Evidenza (S60):** il messaggio supera il mapper e BEP risponde `BEP:101`: "Dati non conformi: zipCode".
- **Conseguenza:** il mittente estero (caso tipico dell'autoproduttore, S60/S61 "mittente fuori UE") non è testabile con il `countryCode` reale. Oggi nel mock si forza `IT` e un CAP di 5 cifre.
- **Collegato:** DF-12 (codice nazione) in `punti-aperti-analisi-2026-10-23.md`; il mapper oggi passa `countryCode` solo in `codice_nazione_iso_2`.

## OP-05 · Log JSON non valido nei ms `ce-` (logback) -> da vedere

- **Evidenza (04-12, send-tracking in svil):** le virgolette nel messaggio non sono escapate, la riga non è JSON valido.
- **Conseguenza:** Datadog non interpreta quelle righe e ne perde i campi; a rischio anche eccezioni e stack trace.
- **Causa:** `includeStandardAsciiEscapesForJSON=false` nel `logback-spring.xml` di send-tracking e di `ce-dichiarato-adapter`, da cui è copiato (forse anche in altri servizi).

## OP-09 · Numero colli dichiarato diverso dai colli presenti -> da vedere

- **Evidenza (S54, 3 colli dichiarati, 2 presenti):** nessun componente scarta il conteggio; il mapper pubblica `numero_colli` 3 con un warning.
- **Conseguenza:** il dato incoerente arriva a `completed`: BEP vede 2 colli, a valle e verso EURODIS (`numberOfParcels`) va 3.
- **Collegato:** specifica mapper 6.3, RF-21 di send-tracking.

## Altri punti dai test del 20-11 (da fare o da chiarire)

| Punto | Stato |
|---|---|
| `ora_spedizione` è `00:00:00`, atteso `06:53:55` da `entranceTimestamp` (AC-01) | da correggere; causa non ancora verificata |
| `no_firma` non visibile nei messaggi, quindi non verificabile (S18-D, S12, S13, S30) | servono S18-S / S18-N |
| `consegna.contactless "S"` e `consegna.modifica_modalita "S"` valorizzati, nessuna regola in specifica | da chiarire con Diego |
| Accessori `T12`/`T10` e servizi `TD3`/`TD0` per M/F: corrispondenza non trovata in specifica | da verificare |
