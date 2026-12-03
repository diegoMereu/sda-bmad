# Prompt — documento funzionale `ce-dichiarato-adapter` (146073, fase 1)

> Prompt per Mary (analyst): genera il documento funzionale del `ce-dichiarato-adapter` per
> l'iniziativa 146073, solo fase 1.
> Output: `iniziative/146073/sviluppo/ce-dichiarato-adapter.md`, da passare allo sviluppatore.
> Regola di progetto: un documento funzionale per microservizio.
>
> Aggiornato il 2026-12-03: non più rimandato; canale PDB (`7c85f38`, `09bb240`) e canale PDW
> (`6f026ee`) sviluppati su `develop`, valori zonos mascherati nei log, ILP aperto; campi sul collo;
> intervento 14 del nuovo HLD fase 1.

---

# Contesto

Sei l'Analyst del progetto. Documento funzionale per lo sviluppatore del `ce-dichiarato-adapter`,
iniziativa 146073 "Compliance USA Entry Type 13" (Poste Italiane / SDA, filone PCL-127), **solo fase 1**.

Campi del tracciato unico: `spedizione[].collo[].zonos_account_key` (52, una per LDV),
`spedizione[].collo[].articolo[].zonos_product_id` (1-255), `spedizione[].collo[].zonos_declaration_id`
(13, fase 2, fuori dall'ICD v13). Il livello collo è una decisione di Diego del 26-11.

L'adapter è un ingresso della catena: consuma PDB/BEP (`PACCHI.BEP.ALL.ANAG_LDV`), PDW
(`PACCHI.PDW.TT.PREWEB`) e ILP (`PACCHI.ILP.ANAGLDV`), converte nel tracciato unico e pubblica su
`preadvising.pre-enrichment` (esiti BEP su `preadvising.enrichment`). HLD del 09-11 int. 05 (int. 14 nel
nuovo HLD fase 1, file con il refuso 146023; non rinumerare).

Stato da descrivere:
- **PDB**: `contract_accountKey` (`PARAM_CLASS` `ACCOUNT_KEY`) → collo `zonos_account_key`;
  `customsDeclaration_items[].productId` (`CUSTOMS_PRODUCT_ID`) → articolo `zonos_product_id`.
- **PDW** (tracciato del cliente `documenti/tracciato-InvioPreWeb-146023-ENTRYTYPE_13_USA.xlsx`):
  `DECLARATION_ID` → `collo.zonos_declaration_id`, `ACCOUNT_KEY` → `collo.zonos_account_key`,
  `PRODUCT_ID` diviso sul `|` → un articolo per ID nello stesso ordine; valore dichiarato solo sul primo
  articolo (da confermare con Diego).
- `ZonosLogMasker`: valori zonos mascherati nei log.
- **ILP** aperto: nomi non ricevuti.
- Due commit locali non pubblicati di Diego (`d6b92c9`, `db6230c`), con possibile conflitto su `PdwMapper`.

Il contratto della fase 1 di `analisi.md` è **vincolante**; SF e DP in `documenti/` fanno da riferimento.

# Fonti

- `iniziative/146073/analisi.md`; SF (Open Point 1) e DP (flussi 26-29); HLD (`python -I` e openpyxl).
- ICD BEP canale file v2.6 in `documenti/`; tracciato InvioPreWeb.
- `CLAUDE.md`, `contesto/modo-di-lavorare.md`, `contesto/microservizi-preadvising.md`,
  `contesto/linee-guida-sviluppo.md`.
- Codice in sola lettura: `gitposte/SDA/preadvising/ce-dichiarato-adapter`, `origin/develop` con
  `git show`: `mapper/{Pdb,Pdw,Ilp}Mapper`, `utils/ZonosLogMasker`, DTO in `kafka/dto` (`ColloDTO`,
  `ArticoloDTO`, `pdb/PdbMessageDTO`, `pdb/DeclarationItem`, `pdw/PreWebDTO`), test `PdbMapperZonosTest`,
  `PdwMapperZonosTest`, `ZonosLogMaskerTest`.

# Cosa ti chiedo

Struttura: intestazione (versione, data, "Modifiche della x.y", branch e commit, stato rilascio),
contesto e obiettivo, interventi HLD coperti, dove si interviene nel codice, contratto in uscita, regole
e mapping per sorgente, esempi, configurazione, RNF e osservabilità, criteri di accettazione numerati,
casi di test, assunzioni e domande aperte (prefisso ADA-).

# Regole

- **Branch** `develop`. Mai sviluppo su `master` né su branch di altre iniziative.
- Distingui **[FATTO]** (con la fonte), **[DECISO]** (data e riferimento), **[ASSUNTO]** (ID e default).
- Niente dati di produzione né valori di secret: messaggi d'esempio inventati (Account Key d'esempio di
  52 caratteri).
- Lingua italiana, conciso; nomi file e ID ASCII. Non committare: lo fa chi ti ha chiamato.
