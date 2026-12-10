# Prompt — documento funzionale `consumer-sew_sped_poste` (146073, int. 08)

> Prompt per Mary (analyst), con Winston per le colonne SEW: genera il documento funzionale del
> consumer `consumer-sew_sped_poste` per la fase 1 dell'iniziativa 146073.
> Output: `iniziative/146073/sviluppo/consumer-sew-sped-poste.md`, da passare allo sviluppatore.
> Regola di progetto: un documento funzionale per microservizio.
>
> Aggiornato il 2026-12-03: non più rimandato, sviluppato (`056f328` su `develop`); colonne del DBA
> `ZONOS_ACCOUNTKEY` e `ZONOS_PRODUCTID` su `SEW_SPEDIZIONI_POSTE_EXTENDER`; campi sul collo; nessun
> Declaration ID; intervento 16 del nuovo HLD fase 1.
>
> Aggiornato il 2026-12-09 (decisione di Diego, commit `5127751`): extender solo `ZONOS_ACCOUNTKEY`;
> `ZONOS_PRODUCTID` su ogni riga articolo di `SEW_SPEDIZIONI_POSTE_INTER` (non sullo scarto inter) e di
> `PRTN_ARTICOLO`, con il valore dell'articolo; PDW senza Product ID nelle tabelle Poste (punto aperto).

---

# Contesto

Sei l'Analyst del progetto. Iniziativa 146073 "Compliance USA Entry Type 13" (Poste Italiane / SDA,
filone PCL-127), **solo la fase 1**. Campi del tracciato unico: `spedizione[].collo[].zonos_account_key`
(52, una per LDV), `spedizione[].collo[].articolo[].zonos_product_id` (1-255),
`spedizione[].collo[].zonos_declaration_id` (13, fase 2, fuori dall'ICD v13).

HLD del 09-11, int. 08 (int. 16 nel nuovo HLD fase 1, file con il refuso 146023; non rinumerare):
"I 3 nuovi campi … devono essere storicizzati dentro la tabella `sew_spedizioni_poste`".

Il contratto della fase 1 di `iniziative/146073/analisi.md` è **vincolante**; SF e DP in `documenti/`
fanno da riferimento.

**Colonne SEW** [decisione di Diego del 2026-12-09]: `ZONOS_ACCOUNTKEY` (colonna del DBA) su
`SEW_SPEDIZIONI_POSTE_EXTENDER`, aggiunta al MERGE dell'extender in `QueriesManagerDao` e
`QueriesManagerDao2`, solo se valorizzata, non sullo scarto. `ZONOS_PRODUCTID` su ogni riga articolo di
`SEW_SPEDIZIONI_POSTE_INTER` (non sulla tabella di scarto inter) e di `PRTN_ARTICOLO`, con il
`zonos_product_id` dell'articolo della riga, solo se valorizzato: per il consumer Poste non vale la
regola "primo valorizzato del collo" (resta per consumer SDA e producer). Inter e `PRTN_ARTICOLO` li
scrive solo `QueriesManagerDao`: per PDW il Product ID non si storicizza (punto aperto). Le colonne su
inter e `PRTN_ARTICOLO` sono da creare o confermare dal DBA (nome assunto, tipo non noto). Nessuna
colonna per il Declaration ID.

**Branch**: `develop`. Mai sviluppo su `master` né su branch di altre iniziative.

# Fonti

- `iniziative/146073/analisi.md`; SF e DP; HLD (`python -I` e openpyxl).
- `contesto/microservizi-preadvising.md`, `contesto/ambienti.md`, `contesto/linee-guida-sviluppo.md`.
- Codice in sola lettura: `gitposte/SDA/ESITI/poste-ldv-preadv-consumer/consumer-sew_sped_poste` su
  `develop`, commit `5127751` (dopo `056f328`): `App`, `dao/ColonneZonos`, `dao/QueriesManagerDao`
  (metodo dell'extender, `prepareInsertIntoSewInter`, `prepareInsertIntoPrtnArticolo`),
  `dao/QueriesManagerDao2` (metodo dell'extender e ramo scarto), `cleanString`, `dto/ColloDTO`,
  `dto/ArticoloColloDTO`, test `ColonneZonosTest`.

# Cosa ti chiedo

Struttura: intestazione (versione, data, "Modifiche della x.y", branch e commit, stato rilascio),
contesto, interventi HLD coperti, come lavora il consumer, dove si interviene nel codice, mapping campo
JSON → colonna, esempi, configurazione e prerequisiti, criteri di accettazione numerati, casi di test,
assunzioni e domande aperte (prefisso SWP-).

Approfondisci:
1. MERGE dell'extender (solo Account Key) in entrambi i DAO e salto dello scarto;
2. Product ID su ogni riga articolo di inter e `PRTN_ARTICOLO`, non sullo scarto inter; caso PDW;
3. SQL dinamico: escape del doppio apice, `cleanString` sui non ASCII;
4. MERGE e ripetizioni: un valore già salvato sull'extender non si cancella.

# Regole

- Distingui **[FATTO]** (con la fonte), **[DECISO]**, **[ASSUNTO]** (ID e default).
- Niente dati di produzione né secret: esempi inventati. `App.java` contiene una stringa di test con
  nomi di persona e indirizzi: non riportarla.
- Lingua italiana, conciso. Nomi file e ID ASCII.
