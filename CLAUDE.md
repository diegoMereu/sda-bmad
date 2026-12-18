# sda-iniziative

Gestione delle iniziative SDA (Poste Italiane, ADI `PCL-127`) con BMAD
(moduli `core` + `bmm`).

Configurazione **volutamente minima**: si aggiungono regole, cartelle e
template solo quando nascono dal lavoro reale, non in anticipo.

## Regole

- Lingua degli artefatti: **italiano**. Nomi file e ID: ASCII.
- L'id di un'iniziativa è la numerazione **del cliente** (es. `144208`), mai inventata.
- `iniziative.yaml` è l'unica anagrafica: id, titolo, PRJ, stato, referenti, perimetro.
- Ogni artefatto sta in `iniziative/<id>/` dell'iniziativa a cui appartiene.
- Dati di produzione (nomi, indirizzi, CF, P.IVA) **mai** versionati.
- Verso lo sviluppo: **un documento funzionale per microservizio**, in
  `iniziative/<id>/sviluppo/<microservizio>.md`. Il prompt che lo genera sta
  accanto, in `iniziative/<id>/sviluppo/prompt-<microservizio>.md`.
- Verso il cliente: **una Specifica Funzionale (SF) e un Documento di
  Progettazione (DP) per iniziativa**, in `iniziative/<id>/documenti/`. Master
  in markdown, Word generato nel template Poste con
  `contesto/modelli/md2docx.py` (il Word non si tocca a mano). Li scrivono Mary
  (`/sf <id>`) e Winston (`/dp <id>`) seguendo `contesto/modelli/guida-*.md`;
  la fonte sono i documenti di `sviluppo/`.
- Versione esportabile della SF: `iniziative/<id>/specifiche-funzionali/` (SF in md dal Word,
  `immagini/`, `allegati/`), rigenerata con `python contesto/modelli/esporta_sf.py <id>` dopo ogni
  rigenerazione del Word. Non si modifica a mano. Lo stesso per il DP:
  `iniziative/<id>/documento-progettazione/` con `python contesto/modelli/esporta_sf.py <id> dp`.
- Ogni iniziativa attiva ha un `iniziative/<id>/PUNTO.md` per il PM. Lo tiene
  l'agente PM (John, `bmad-agent-pm`, voce di menu `PT`), oppure `/punto <id>`.
  È il primo file da leggere per sapere dove siamo.

## Agenti

Gli agenti BMAD sono skill in `.claude/skills/bmad-agent-*`: analyst (Mary),
pm (John), architect (Winston), dev (Amelia), ux-designer (Sally).
Si personalizzano in `_bmad/custom/<skill>.toml`, mai nei file installati.

## Struttura

```
iniziative.yaml        anagrafica
iniziative/<id>/       lavoro per iniziativa (si crea quando serve)
  PUNTO.md             stato per il PM, una pagina (/punto <id>)
  documenti/           SF e DP per il cliente (.md master + .docx)
governance/            portafoglio del PM: SAL settimanale e TODO 2027 (John)
contesto/              glossario di dominio CE, esempi del cliente
  modelli/             guide SF/DP, template Word, generatore md2docx.py
_bmad/, .claude/       BMAD installato (non modificare a mano: usa _bmad/custom/)
_bmad-output/          output dei workflow BMAD
```

## Dove trovare cosa

- Glossario dominio (LDV, preadvising, EAD, scarti...): `contesto/glossario-ce.md`
- ICD del tracciato unico (versione corrente v13, una sola copia): `iniziative/146073/documenti/ICD_PREADVISING_LDV_v13.xlsx`
- Unità di pesi e importi lungo la catena (g/kg, euro/centesimi, incoerenze): `contesto/pesi-importi.md`
- Impatti dell'adeguamento a importi in centesimi e dimensioni in cm (trascodifica nel validatore): `contesto/impatti-centesimi-cm.md`
- Microservizi della catena preadvising, topic, canali, eventi di stato: `contesto/microservizi-preadvising.md`
- Ambienti svil e collaudo (Kafka, PostgreSQL, cluster, secret per nome, deploy): `contesto/ambienti.md`
- Linee guida per lo sviluppo (stack, Sonar, osservabilita', lavoro in parallelo): `contesto/linee-guida-sviluppo.md`
- OneTracking (portale operatori stato spedizioni: repo, flussi, T&T-Repo, dismissione sda-wrapper): `contesto/onetracking.md`
- Test integrati in svil (test manager, artefatti, regole su Kafka): `contesto/test-integrati.md`
- SAL settimanale, TODO 2027 e comandi di John (regole R1-R10): `governance/README.md`.
  `iniziative/` è operativo, `governance/` è il portafoglio del PM: legge da `iniziative/`, non ci scrive.
- Come lavora Diego con gli agenti (deleghe, autonomia, quando contattarlo): `contesto/modo-di-lavorare.md`
- Stime: stimatore SDA di Paolo, progetto separato in `C:\Users\diego.mereu\estimator-sda`, stime su SharePoint
  `<GoTo - titolo>\stima\` (da qui solo lettura); da qui si prepara `iniziative/<id>/stima-input.md`: `contesto/stima.md`
- Storico, campagne di test e difetti della configurazione precedente:
  `C:\Users\diego.mereu\testfactory` (solo riferimento, non si lavora lì).
