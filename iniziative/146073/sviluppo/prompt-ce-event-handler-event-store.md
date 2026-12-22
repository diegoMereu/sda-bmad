# Prompt — documento funzionale `ce-event-handler-event-store` (Compliance USA, fase 1)

> Prompt per Mary (analyst): genera il documento funzionale dell'event store per l'iniziativa 146073.
> Output: `iniziative/146073/sviluppo/ce-event-handler-event-store.md`.
> Regola di progetto: un documento funzionale per microservizio.
>
> Aggiornato il 2026-11-24: nomi dei campi `zonos_account_key`, `zonos_product_id`,
> `zonos_declaration_id` e colonne SEW `zonos_*` (decisioni di Diego del 23 e 24-11), branch del 24-11.
>
> Aggiornato il 2026-12-03 (versione 0.3 del documento): `zonos_account_key` e `zonos_declaration_id`
> sul collo (decisione di Diego del 26-11) nei servizi che pubblicano l'evento; errori `1320`…`1323`
> di `ce-dichiarato-ldv` con le occorrenze per collo, uno per messaggio. Nessuna modifica di codice.
>
> Aggiornato il 2026-12-22 (versione 0.4 del documento): testi degli errori `1320`…`1323` nel formato
> standard del ldv `Campo: descrizione, valore` (`2c1a9a3`), per esempio
> `Zonos Product Id: Campo obbligatorio mancante, collo 1 articolo 2`; niente parentesi. Nessuna
> modifica di codice.

---

# Contesto

Sei l'Analyst del progetto sda-iniziative. Iniziativa 146073 "Compliance USA Entry Type 13", **solo
fase 1**: il preavviso porta `zonos_account_key` (ogni `spedizione[].collo[]`, una per LDV),
`zonos_product_id` (ogni `spedizione[].collo[].articolo[]`) e `zonos_declaration_id` (sul collo, solo
predisposto per la fase 2, fuori dall'ICD v13, sempre assente o `null`). I due campi del collo erano
sulla spedizione fino al 26-11 (decisione di Diego: la LDV sta sul collo; validatore `08955e6`,
orchestratore `5a62549`, smistatore `b03bdac`). Gli errori `1320`…`1323` di `ce-dichiarato-ldv`
arrivano nell'evento di scarto come gli altri errori.
L'HLD, intervento 04, chiede di adeguare monitoring, event store e bff per "ricevere e propagare i
nuovi campi". La descrizione generale aggiunge per l'event store: cardinalità per articolo in
serializzazione e deserializzazione, replay e ricostruzione dello stato, compatibilità con gli
eventi storici senza i campi.

Il "Contratto della fase 1" di `iniziative/146073/analisi.md` (AS-01…AS-06) è **vincolante**: il
documento lo dettaglia, non lo cambia. Le incoerenze vanno fra le domande aperte.

# Fonti

- `CLAUDE.md`, `contesto/modo-di-lavorare.md`, `contesto/microservizi-preadvising.md`,
  `contesto/linee-guida-sviluppo.md`, `contesto/test-integrati.md`.
- `iniziative/146073/analisi.md`; `cliente/HLD_146073_dati_preadvising_fase_1.xlsx` (leggilo con
  `python -I` e openpyxl); `cliente/20261116_descrizione_compliance_usa_entry_type_13.md`.
- `iniziative/146073/sviluppo/ce-dichiarato-ldv.md` per codici e forma degli errori (verifica spostata dal validatore il 25-11).
- Codice in sola lettura in `C:\Users\diego.mereu\gitposte\SDA\preadvising\ce-event-handler-event-store`:
  la working copy ha modifiche non committate di altri, quindi leggi `origin/develop` con `git show`
  e dichiara il ref. Non modificare, non fare checkout, non committare.
- ICD dell'evento: `ce-event-handler-monitoring/icd/ICD_preadvising_eventsource.md`.

# Cosa ti chiedo

Struttura come `iniziative/144216/sviluppo/shipment-info.md`: contesto e obiettivo, interventi HLD
coperti, dove si interviene nel codice, regole, esempi, configurazione, RNF e osservabilità, criteri
di accettazione numerati, casi di test, assunzioni e domande aperte.

Approfondisci:

1. il percorso di un evento da `preadvising.evensource` alla collection Mongo: tipo di `eventData`
   (DTO tipizzato o `Object`/`Map`), configurazione dell'`ObjectMapper`, nome della collection;
2. quali DTO ed entity del repo sono davvero usati nel flusso;
3. replay, consultazione e ricostruzione dello stato: chi rilegge l'event store;
4. eventi storici senza i campi;
5. log del payload e dati riservati.

Se scopri che `eventData` è trattato come JSON generico e non serve nessuna modifica, scrivi comunque
un funzionale breve che lo dimostri con [FATTO] e riduca l'intervento a verifica e test di non
regressione, e dillo in testa al documento: è un'informazione importante per la stima.

# Regole

- Intestazione con **Branch** `develop` (decisione di Diego del 2026-11-24, sostituisce il branch dedicato
  `146073_compliance_usa_fase1` del 16-11; il branch dedicato resta solo per `sda-ldv-preadv-consumer`).
  Mai sviluppo su `master` né su branch di altre iniziative.
  Dove basta un test di non regressione non serve nessuna modifica.
- Distingui **[FATTO]** (con la fonte), **[DECISO]** (data e riferimento), **[ASSUNTO]** (ID e default).
- Assunzioni nuove con prefisso `EVS-`, numerate.
- Esempi JSON inventati (chiavi con prefisso `99`), niente dati di produzione né valori di secret.
- Italiano, conciso; nomi file e ID ASCII.
