# Prompt — documento funzionale `consumer-sew_sped` (146073, int. 07)

> Prompt per Mary (analyst), con Winston per le colonne SEW: genera il documento funzionale del
> consumer `consumer-sew_sped` per la fase 1 dell'iniziativa 146073.
> Output: `iniziative/146073/sviluppo/consumer-sew-sped.md`, da passare allo sviluppatore.
> Regola di progetto: un documento funzionale per microservizio.
>
> Aggiornato il 2026-12-03: campi sul collo (Diego, 26-11); colonne create dal DBA con i nomi del
> cliente `zonos_accountkey` e `zonos_productid` su `sew_spedizioni_work` e `cli_dati_stampa_tf`, nessuna
> colonna per il Declaration ID; insert su `cli_dati_stampa_tf` invece di `_2`; branch `develop`;
> intervento 15 del nuovo HLD fase 1.

---

# Contesto

Sei l'Analyst del progetto. Iniziativa 146073 "Compliance USA Entry Type 13" (Poste Italiane / SDA,
filone PCL-127), **solo la fase 1**. Campi del tracciato unico:
- `spedizione[].collo[].zonos_account_key`: 52 caratteri, una per LDV;
- `spedizione[].collo[].articolo[].zonos_product_id`: da 1 a 255 caratteri;
- `spedizione[].collo[].zonos_declaration_id`: 13 caratteri, fase 2, fuori dall'ICD v13.

HLD del 09-11, int. 07 (int. 15 nel nuovo HLD `documenti/HLD_146023_Compliance_USA_Entry_Type_13_FASE_1.xlsx`,
146023 è un refuso; non rinumerare, al più un rimando): "I 3 nuovi campi … devono essere storicizzati
dentro la tabella `sew_spedizioni_work`".

Il "Contratto della fase 1" di `iniziative/146073/analisi.md` è **vincolante**. SF e DP in
`documenti/` sono aggiornati e fanno da riferimento.

**Colonne SEW**: le ha create il DBA con i nomi decisi dal cliente: `zonos_accountkey` e
`zonos_productid` su `sew_spedizioni_work` e `cli_dati_stampa_tf` (il consumer Poste, dal 09-12, scrive
solo l'Account Key sull'extender e il Product ID per articolo su inter e `PRTN_ARTICOLO`). Nessuna
colonna per il Declaration ID. Tipi non noti (presunto `DEFAULT ''`). Le colonne entrano nello
statement **solo se il campo arriva valorizzato**. Product ID: per ora il primo `zonos_product_id`
valorizzato del collo della riga (assunzione; alternativa non decisa: tutti separati da `|`).

**Branch**: `develop` del repo `esiti/sda-ldv-preadv-consumer`, creato a `e60494e`. Mai sviluppo su
`master` né su branch di altre iniziative.

# Fonti

- `iniziative/146073/analisi.md`; SF e DP in `iniziative/146073/documenti/`; HLD (con `python -I` e openpyxl).
- `contesto/microservizi-preadvising.md`, `contesto/ambienti.md`, `contesto/linee-guida-sviluppo.md`,
  `contesto/modo-di-lavorare.md`.
- Codice in sola lettura: `gitposte/SDA/ESITI/sda-ldv-preadv-consumer/consumer-sew_sped` su `develop`:
  `App.processRecord`, `constants/AppConstants` (`insertCliDatiStampaTf`, query work), `dao/ColonneZonos`,
  `dao/QueriesManagerDao.insertSewSpedizioni`, `dao/CliDatiStampaTfDao`, `dto/ColloDTO`,
  `dto/ArticoloColloDTO`, test `ColonneZonosTest`; commit `63ccb3d`, `6d5da95`, `e60494e`.

# Cosa ti chiedo

Struttura: intestazione (versione, data, riga "Modifiche della x.y", branch e commit, stato rilascio),
contesto e obiettivo, interventi HLD coperti, come lavora il consumer, dove si interviene nel codice,
mapping campo JSON → tabella.colonna, esempi, configurazione e prerequisiti, criteri di accettazione
numerati, casi di test, assunzioni e domande aperte (prefisso SEW-).

Approfondisci:
1. quali tabelle scrive l'insert (work, `_2`, `sew_spedizioni`, clienti BS, `cli_dati_stampa_tf` per i
   non autoproduttori) e dove entrano le colonne;
2. la regola del Product ID su una riga per LDV;
3. multicollo: quale collo dà i valori;
4. i rami di update (messaggi senza `id_file`): non si toccano;
5. test JUnit nel modulo e prova in svil.

# Regole

- Distingui **[FATTO]** (con la fonte), **[DECISO]** (data e riferimento), **[ASSUNTO]** (ID e default).
- Niente dati di produzione né secret: LDV, ordini e chiavi d'esempio inventati.
- Lingua italiana, conciso. Nomi file e ID ASCII.
