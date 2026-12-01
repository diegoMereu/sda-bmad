# Prompt — documento funzionale `ce-dichiarato-ldv-pdb-sync` (Compliance USA, invio a BEP)

> Prompt per Mary (analyst): genera il documento funzionale di `ce-dichiarato-ldv-pdb-sync` per
> l'iniziativa 146073. Output: `iniziative/146073/sviluppo/ce-dichiarato-ldv-pdb-sync.md`, da
> passare allo sviluppatore (Amelia). Regola di progetto: un documento funzionale per microservizio.
>
> Creato il 2026-12-01, insieme a quello di `ce-dichiarato-ldv-pdb`.

---

# Contesto

Sei l'Analyst del progetto. Scrivi il **documento funzionale per lo sviluppo** di
`ce-dichiarato-ldv-pdb-sync` (lavorazione `ldv-bep-sync`, EURODIS, chiamata REST sincrona
`createWaybill` di BEP) per l'iniziativa 146073 "Compliance USA Entry Type 13".

L'ICD BEP del canale web service REST passa alla **v2.2**: in request `accountKey` (testata) e
`waybills[].data.declared[].items[].productId`, con le stesse condizioni e gli stessi formati del
canale file; testi nuovi degli errori 100 e 101; nome `costCenterCode` corretto.

Decisioni da rispettare: le stesse del prompt di `ce-dichiarato-ldv-pdb`
([prompt-ce-dichiarato-ldv-pdb.md](prompt-ce-dichiarato-ldv-pdb.md)): campi sul collo e
sull'articolo (26-11), verifica PDB a carico di BEP (2026-12-01), `accountKey` dal primo collo
valorizzato con WARN senza valori se diversi, `productId` senza trasformazioni, request invariata
senza Zonos, valori mai nei log.

Stato del codice: branch `146073_bep_zonos` da `origin/develop`, commit `24cfa58`, worktree
`gitposte/SDA/wt146073/ldv-pdb-sync`, non pubblicato. Descrivi quello che c'è: DTO, mapper,
`ZonosLogMasker` sul log INFO della request in `PdbSyncClientImpl`, test `PdbRequestMapperZonosTest`.
Per gli errori 100/101 spiega che il servizio **non** ha un meccanismo di attribuzione del campo
(`PdbResponseMapper` scrive `PDB:<codice>-<testo BEP>`) e cosa vede quindi la console.

Segnala, senza proporre modifiche, le differenze preesistenti con l'ICD (`channel` `POU`,
`operatorId`, assenza di `shipmentDate`, `waybills` lista di liste).

# Fonti

- `iniziative/146073/documenti/ICD_BEP_ALL_CanaleWEBSERVICE_RESTJSON_v2.2.md` (vincolante).
- `iniziative/146073/sviluppo/ce-dichiarato-ldv-pdb.md`, `iniziative/146073/analisi.md`.
- Codice in **sola lettura**: `git show 24cfa58:<path>` nel repo del servizio.

# Cosa ti chiedo

Stessa struttura del funzionale di `ce-dichiarato-ldv-pdb`, con assunzioni `LPS-`.

# Regole

- Distingui **[FATTO]**, **[DECISO]**, **[ASSUNTO]**.
- Niente dati di produzione: esempi inventati.
- Nei repo dei servizi solo lettura. Il commit in `sda-iniziative` lo fa chi ti ha chiamato.
- Lingua italiana, prosa chiara e concisa; nomi file e ID ASCII.
