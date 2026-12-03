# Prompt — documento funzionale del producer dell'int. 09 (146073)

> Prompt per Mary (analyst): documento funzionale di `producer-sew-sped` per la fase 1 dell'iniziativa 146073.
> Output: `iniziative/146073/sviluppo/producer-sew-sped.md`.
> Regola di progetto: un documento funzionale per microservizio.
>
> Aggiornato il 2026-12-03: campi sul collo (Diego, 26-11); lettura delle colonne del DBA
> `zonos_accountkey` e `zonos_productid` dietro `compliance-usa.lettura-zonos.abilitata` (spenta);
> nessun Declaration ID; `flag_trasmesso_sew` su `cli_dati_stampa_tf` (in corso); branch `develop`;
> intervento 17 del nuovo HLD fase 1.

---

# Contesto

Sei l'Analyst del progetto. Iniziativa 146073 "Compliance USA Entry Type 13", **solo la fase 1**. Campi
del tracciato unico: `spedizione[].collo[].zonos_account_key` (52, una per LDV),
`spedizione[].collo[].articolo[].zonos_product_id` (1-255), `spedizione[].collo[].zonos_declaration_id`
(13, fase 2, fuori dall'ICD v13). Il contratto della fase 1 di `iniziative/146073/analisi.md` è
**vincolante**; SF e DP in `documenti/` fanno da riferimento.

HLD del 09-11, int. 09 (int. 17 nel nuovo HLD fase 1, file con il refuso 146023; non rinumerare):
"deve essere modificato il batch che prende i dati di preavviso dei portali e dei webservice per
inviare anche i 3 nuovi campi". Il batch è `producer-sew-sped` (PA-06).

**Colonne SEW** create dal DBA con i nomi del cliente: `zonos_accountkey`, `zonos_productid` su
`sew_spedizioni_work` e `cli_dati_stampa_tf`; nessuna per il Declaration ID. Il producer legge
`zonos_accountkey` → collo e `zonos_productid` → `articolo[0]`, solo con la property
`compliance-usa.lettura-zonos.abilitata` (default spenta); toglie gli spazi di riempimento a destra; un
valore vuoto o di soli spazi vale come campo assente (Diego, 24-11). L'update di `flag_trasmesso_sew`
passa su `cli_dati_stampa_tf` invece di `_2`: è in corso.

**Branch**: `develop` del repo `esiti/sda-ldv-preadv-consumer`. Mai sviluppo su `master` né su branch di
altre iniziative.

# Fonti

- `iniziative/146073/analisi.md`; SF e DP; HLD (`python -I` e openpyxl).
- `contesto/microservizi-preadvising.md`, `contesto/linee-guida-sviluppo.md`.
- Codice in sola lettura: `gitposte/SDA/ESITI/sda-ldv-preadv-consumer/producer-sew-sped` su `develop`:
  `App`, `dao/QueriesManagerDao` (`mapRowToTopic`, `mapCollo`, `impostaZonos`, `valoreZonos`,
  `updateRecordsSent`), DTO, test `LetturaZonosTest`, `TabellaCliTest`; commit `63ccb3d`, `36ce71c`, `506a2b3`.
- [consumer-sew-sped.md](consumer-sew-sped.md) e [ddl-sew-146073.md](ddl-sew-146073.md).

# Cosa ti chiedo

Struttura: intestazione (versione, data, "Modifiche della x.y", branch e commit, stato rilascio),
individuazione, interventi HLD coperti, come lavora, dove si interviene, mapping colonna → campo JSON,
esempio, configurazione e prerequisiti, criteri di accettazione numerati, casi di test, assunzioni e
domande (prefisso PRD-).

Approfondisci:
1. colonne lette, property di abilitazione, valori `NULL`/vuoti/spazi e `NON_NULL`;
2. il Product ID su una riga per LDV e la dipendenza dalla regola di scrittura del consumer;
3. chi valorizza le colonne (portali e web service, fuori perimetro);
4. `flag_trasmesso_sew` su `cli_dati_stampa_tf`.

# Regole

- **[FATTO]**, **[DECISO]**, **[ASSUNTO]** (ID e default), prefisso `PRD-`.
- Niente dati di produzione né secret; esempi inventati.
- Lingua italiana, conciso.
