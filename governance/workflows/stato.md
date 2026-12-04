# Workflow — Stato di un'iniziativa o di uno stream (ST)

> Comando: **"stato <iniziativa|stream>"** o "a che punto è <…>?". Risposta a **formato fisso**, letta dal log. Derivato da `docs/skill-originale-gestione-iniziative.md` §1, con la terminologia R9.

## Passi
1. Leggere `governance/sal/project_log.md` (scheda dell'iniziativa, Azioni Aperte, ultime righe di Storico) e, per conferma, i dati della stessa iniziativa in `governance/sal/build_sal.js` (Exec, cruscotto, dettaglio).
2. Se log e script divergono sul dato richiesto, rispondere con il dato dello script (è quello presentato al cliente) e aggiungere una riga `⚠️ Divergenza log ↔ script: …`.
3. Facoltativo, in sola lettura: se esiste `iniziative/<id>/PUNTO.md` ed è più recente dell'ultimo SAL, aggiungere una riga `Dal PUNTO.md (gg/mm): …` senza mescolarla con lo stato SAL.
4. Non scrivere nulla: è un comando di sola lettura. Se Diego aggiunge novità, proporre l'aggiornamento (workflow AS).

## Formato fisso — iniziativa

```
<ID> — <nome>            Stato: <🟢|🟡|🔴|⚪> <verde|ambra|rosso|non avviato>   Avanzamento: <%>
Go live: <valore>                         Ultimo SAL: <gg/mm>
Fase per stream:
  • <stream> — <fase in corso> (<sviluppo> / <collaudo> / <produzione>)
  ...
PROSSIME AZIONI: NA1 <voce> (<owner>) ; NA2 <…>
DIPENDENZE: DIP1 <voce> — <owner> — criticità <…> — <stato>   | oppure: nessuna
Prossima milestone: <data> — <descrizione>
```

Regole: "138972" senza "Fase 1"; ambienti *cloud* oppure *on prem*; "Go live", mai "Release"; righe vuote → "nessuna". Per un'iniziativa chiusa: `Stato: chiusa · Data chiusura · rilascio in produzione: <data>` e nessun'altra riga oltre a Esito.

## Formato fisso — singolo stream
Es. "S4 della 138972": solo

```
<ID> · <stream> — <fase in corso> (<sviluppo> / <collaudo> / <produzione>) · owner <…>
NA collegate: NAx <…>            | oppure: nessuna
Milestone impattata: <data> — <descrizione>
```

Niente giri di parole. Lo stream può essere anche una voce della TODO 2027 (es. "A1"): in quel caso `<#> — <componente versione> — <stato> — <da completare>` da `governance/sal/todo-2027.md`.
