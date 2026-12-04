# Workflow — Comunicazione (CM)

> Comando: **"comunicazione"** (o "scrivimi una mail a …"). Bozza di mail **formale** verso il cliente (Poste/SDA) o verso un vendor (PCL/PCLS, team ttREPO, …). Schema **problema → risoluzione**, senza dettagli tecnici interni. Non si invia nulla: si consegna il testo.

## Raccolta (un solo messaggio, solo ciò che manca)
1. **Destinatari** (A / CC) e ruolo: PM Poste, PM Tecnico, referente vendor… I nomi si prendono dalla tabella Referenti del `project_log.md`.
2. **Iniziativa** e **argomento** (es. NA aperta, dipendenza, rischedulazione, rilascio).
3. **Obiettivo** della mail: informare, chiedere una decisione, sollecitare, confermare una data.
4. Eventuale **scadenza** della richiesta e mail precedente a cui rispondere (oggetto).
Il contesto (stato, NA/DIP, date) si legge da `project_log.md`, `sal/todo-2027.md` e, se pertinente, `scadenze/scadenze_log.md`; in sola lettura anche `iniziative/<id>/PUNTO.md`.

## Regole di scrittura
- Italiano formale, frasi brevi, registro cortese e diretto ("Gentile …", "Cordiali saluti").
- **Oggetto**: `<ID iniziativa> - <tema>` (es. `144208 - Avvio switch clienti`); se si risponde, si mantiene l'oggetto originale.
- Struttura: **contesto** (1-2 righe) → **problema / punto aperto** → **risoluzione proposta o richiesta**, con owner e data → **prossimi passi**.
- **Niente dettagli tecnici interni**: niente nomi di topic, tabelle, microservizi, repo, branch, commit, CHG/RITM interni non noti al destinatario, niente stime di effort o problemi interni del team. Si parla di funzionalità, impatti e date.
- **Nessun dato di produzione** (nomi di clienti finali, indirizzi, CF, P.IVA).
- Terminologia R9: "Go live", "prossime azioni", "dipendenza"; ambienti *cloud* oppure *on prem*.
- Date e impegni solo se presenti nel log o confermati da Diego; altrimenti segnaposto `[data da confermare]` e ❓ nel messaggio a Diego.
- Verso un vendor: richiesta puntuale, con cosa serve, entro quando e perché (impatto sul Go live), senza riportare valutazioni interne sul cliente.

## Consegna
- Oggetto, destinatari e corpo, pronti da incollare; sotto, le ❓ e gli assunti.
- Nessuna modifica ai file. Se la mail apre o chiude un'azione, proporre l'aggiornamento del log (workflow AS) dopo l'invio confermato da Diego.
