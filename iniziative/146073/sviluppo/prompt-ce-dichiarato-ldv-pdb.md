# Prompt — documento funzionale `ce-dichiarato-ldv-pdb` (Compliance USA, invio a BEP)

> Prompt per Mary (analyst): genera il documento funzionale di `ce-dichiarato-ldv-pdb` per
> l'iniziativa 146073. Output: `iniziative/146073/sviluppo/ce-dichiarato-ldv-pdb.md`, da passare
> allo sviluppatore (Amelia). Regola di progetto: un documento funzionale per microservizio.
>
> Creato il 2026-12-01, quando Diego ha aggiornato gli ICD BEP con i campi Zonos e ha portato
> l'invio a BEP (intervento 06 della fase 2 dell'HLD) nello sviluppo.

---

# Contesto

Sei l'Analyst del progetto. Scrivi il **documento funzionale per lo sviluppo** di
`ce-dichiarato-ldv-pdb` per l'iniziativa 146073 "Compliance USA Entry Type 13" (AP-00988 Corriere
Espresso / PK-03089 ce-dichiarato).

L'ICD BEP del canale file su Kafka passa alla **v2.6**: in request `accountKey` (testata) e
`waybills[].data.declared.items[].productId`, obbligatori per le spedizioni di merce verso gli USA
(`receiver.country` `USA1` o `countryIso2` `US`, codice contenuto diverso da `91`); `accountKey` nel
formato `^credential_live_<UUID>$`, `productId` fino a 255 caratteri; testi nuovi degli errori 100 e
101; nomi `costCenterCode` e `fileRecordOrder` corretti.

Decisioni da rispettare:
- campi nel tracciato unico (Diego, 26-11): `spedizione[].collo[].zonos_account_key` (una per LDV),
  `spedizione[].collo[].articolo[].zonos_product_id`, `spedizione[].collo[].zonos_declaration_id`
  (fase 2, **non** va a BEP);
- **la verifica sui canali PDB la fa BEP** con gli errori 100/101 (Diego, 2026-12-01): lato
  preadvising nessuna regola o verifica, solo propagazione e invio;
- `accountKey` di testata = primo `zonos_account_key` non vuoto fra i colli della request; se diversi,
  WARN senza valori e si usa il primo; vuoto o soli spazi = non inviato;
- `productId` = `zonos_product_id` dell'articolo, senza trasformazioni;
- senza Zonos la request resta identica (`@JsonInclude(NON_NULL)`);
- valori Zonos mai nei log.

Stato del codice: branch `146073_bep_zonos` da `origin/develop`, commit `2a2de06`, worktree
`gitposte/SDA/wt146073/ldv-pdb`, non pubblicato. Descrivi quello che c'è: DTO, mapper, regole
`error-text-labels` per gli errori 100/101 (`BepErrorFieldResolver`), `ZonosLogMasker` sul log del
payload in ingresso, test `BepRequestMapperZonosTest`.

# Fonti

- `iniziative/146073/documenti/ICD_BEP_MEDIATION_CanaleFile_KAFKA_v2.6.md` (vincolante).
- `iniziative/146073/analisi.md`; `sviluppo/ce-dichiarato-ldv.md` (errori `1320`…`1323` sui canali SDA).
- Codice in **sola lettura**: `git show 2a2de06:<path>` nel repo del servizio.

# Cosa ti chiedo

Struttura come gli altri funzionali della cartella: intestazione (branch, commit), contesto e
obiettivo, requisiti coperti, dove si interviene nel codice, mapping campi tracciato → request BEP,
regole (valori vuoti, `accountKey` con più colli e andata/ritorno, `productId`, nessun impatto senza
Zonos, errori 100/101, nomi `costCenterCode`/`fileRecordOrder`), esempio JSON inventato, RNF e log,
criteri di accettazione, casi di test con l'esito, assunzioni (`LPB-`) e riferimenti.

# Regole

- Distingui **[FATTO]**, **[DECISO]**, **[ASSUNTO]**.
- Niente dati di produzione e niente valori reali di Account Key: esempi inventati.
- Nei repo dei servizi solo lettura. Il commit in `sda-iniziative` lo fa chi ti ha chiamato.
- Lingua italiana, prosa chiara e concisa; nomi file e ID ASCII.
