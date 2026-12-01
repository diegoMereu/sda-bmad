# Test list: campi gemelli in centesimi e grammi (ICD v13)

Run `RUN-GEM-20261201-1135`, ambiente **sviluppo**, 01/12/2026.

## Oggetto del test

Il validatore calcola, dopo la normalizzazione del telefono, quattro campi gemelli dai campi esistenti.
I campi esistenti restano invariati.

| Campo originale | Gemello | Regola |
|---|---|---|
| `contrassegno/importo_contrassegno` (euro) | `importo_contrassegno_centesimi` | ×100, intero, HALF_UP |
| `assicurata/importo_assicurata` (euro) | `importo_assicurata_centesimi` | ×100, intero, HALF_UP |
| `internazionale/valore_spedizione` (euro) | `valore_spedizione_centesimi` | ×100, intero, HALF_UP |
| `collo/peso` | `peso_grammi` | canali in kg ×1000, canali in grammi arrotondato, altri canali non calcolato |

Orchestratore e smistatore propagano i gemelli fino a `preadvising.completed` e `preadvising.completed.poste` /
`preadvising.completed.sda`.

Versioni in sviluppo e collaudo: validatore `e039828`, orchestratore `ff4e70e`, smistatore `7d747fd`.

## Metodo

- Per ogni caso: copia di un evento reale di `preadvising.pre-enrichment` di sviluppo, con dati personali sostituiti
  (`TEST99 ...`), `id_preadvising` `99000000-...`, `rif_spedizione` `99GEM...` e LDV `99GM...`. La copia viene
  iniettata su `preadvising.pre-enrichment` con gli stessi header dell'originale.
- Lettura in sola lettura, senza consumer group, di `preadvising.enrichment` (uscita del validatore e dei passi),
  `preadvising.completed`, `preadvising.completed.poste` e `preadvising.completed.sda`.
- Non regressione: confronto del `completed` della copia con il `completed` dell'evento originale, escludendo
  identificativi, date, dati anonimizzati e campi di normalizzazione dell'indirizzo.
- Collaudo: **solo lettura** del traffico reale dopo il rilascio (nessuna iniezione).
- JSON completi di ogni passo nella cartella temporanea della sessione (`evidenze-gemelli/`), non versionati perché
  contengono anche dati arricchiti a valle. Qui sotto i soli blocchi di importi e pesi.

## Casi ed esito

| Caso | Canale | Cosa verifica | Esito |
|---|---|---|---|
| TC-GEM-001 | PDB | i 4 gemelli valorizzati, dal validatore fino a `completed.poste` | **OK** |
| TC-GEM-002 | PDW | `peso_grammi` da kg; gemelli degli importi assenti se l'importo è vuoto | **OK** |
| TC-GEM-003 | OMP | gemelli calcolati secondo la configurazione (OMP tra i canali in kg) | **OK rispetto alla regola, da confermare l'unità di OMP** (vedi note) |
| TC-GEM-004 | TUP | nessun peso e nessun importo: nessun gemello, nessun errore | **OK** |
| TC-GEM-005 | EUD_INVIOSYSTEM | `peso_grammi` uguale al peso già in grammi (nessuna conversione) | **OK sul validatore**; non arriva al `completed` per scarto BEP 101 "barcode non conforme" del dato di test |
| TC-GEM-006 | OMP, PDW | non regressione del `completed` rispetto all'evento originale | **OK** (vedi note) |
| TC-GEM-007 | PDB (collaudo, traffico reale) | gemelli presenti e corretti sul `completed` dopo il rilascio | **OK** dalle 11:43 |

## Evidenze

### TC-GEM-001, PDB (`99000000-0000-4000-8000-000012135302`)

Ingresso (`pre-enrichment`), contrassegno e assicurata aggiunti al caso di test:

```json
{"contrassegno": {"importo_contrassegno": 123.45},
 "assicurata": {"importo_assicurata": 258.23},
 "internazionale": {"valore_spedizione": 799.0},
 "collo": [{"peso": 1.0}]}
```

Uscita validatore (`enrichment`, `validato`), `completed` e `completed.poste`, identici:

```json
{"contrassegno": {"importo_contrassegno": 123.45, "importo_contrassegno_centesimi": 12345},
 "assicurata": {"importo_assicurata": 258.23, "importo_assicurata_centesimi": 25823},
 "internazionale": {"valore_spedizione": 799, "valore_spedizione_centesimi": 79900},
 "collo": [{"peso": "1.0", "peso_grammi": 1000}]}
```

### TC-GEM-002, PDW (`...000012135303`)

Ingresso: `"collo": [{"peso": 25.0}]`, contrassegno e assicurata senza importo.
Uscita `completed` e `completed.poste`: `"collo": [{"peso": "25.0", "peso_grammi": 25000}]`; i gemelli degli importi
non compaiono (importo vuoto).

### TC-GEM-003, OMP (`...000012135301`)

Ingresso: `"contrassegno": {"importo_contrassegno": "4720"}`, `"assicurata": {"importo_assicurata": "1560"}`,
`"collo": [{"peso": "128"}]`.

Uscita `completed` e `completed.poste`:

```json
{"contrassegno": {"importo_contrassegno": 4720, "importo_contrassegno_centesimi": 472000},
 "assicurata": {"importo_assicurata": 1560, "importo_assicurata_centesimi": 156000},
 "collo": [{"peso": "128", "peso_grammi": 128000}]}
```

### TC-GEM-004, TUP (`...000012135304`)

Ingresso senza peso e senza importi. Uscita validatore: gemelli `null`; `completed` e `completed.poste`: gemelli assenti.

### TC-GEM-005, EUD_INVIOSYSTEM (run precedente, `...000012104704`)

Ingresso: colli con peso `3000`, `5000`, `7000` (grammi); importi `0`.
Uscita validatore: `peso_grammi` `3000`, `5000`, `7000`; `importo_*_centesimi` `0`.
Esito successivo: `ST_R0006`, errore `BEP:101 Collo id_ldv: Dati non conformi: barcode` (LDV inventata, non valida per BEP).

### TC-GEM-006, non regressione

| Canale | Campi sul completed originale / copia | Differenze |
|---|---|---|
| OMP | 42 / 47 | +3 gemelli; +2 campi di esito normalizzazione (indirizzo inventato); valori uguali con formato diverso: `peso` `"128.0"` -> `"128"` |
| PDW | 67 / 72 | +1 gemello; +4 campi di esito normalizzazione (indirizzo inventato); formato diverso: `lunghezza` `"55.0"` -> `"55"`, `profondita` `"30.0"` -> `"30"`, `articolo.valore` `"0.0"` -> `"0"` |

La differenza di formato non dipende dai gemelli: validatore e normalizzazione producono gli stessi valori del 25-27/11;
cambia il risultato del merge dell'orchestratore, dove la policy della normalizzazione (`campi-inclusi`) oggi aggiorna
solo i campi dell'indirizzo e il peso resta quello del validatore. Valori numerici identici.
In entrambi i `completed` c'è un campo `x_canary_<casuale>` con nome diverso a ogni messaggio: è presente anche negli
originali, non è legato a questa modifica.

### TC-GEM-007, collaudo (sola lettura)

- Fino alle 11:40 nessun messaggio con gemelli (rilascio non ancora attivo).
- `preadvising.completed` partizione 1 offset 94077 e partizione 0 offset 94501, canale PDB, 01/12 11:43:
  `{"assicurata": {"importo_assicurata": 100, "importo_assicurata_centesimi": 10000}, "collo": [{"peso": "13.000", "peso_grammi": 13000}]}`.

## Note e punti aperti

1. **Unità di OMP (TC-GEM-003).** Il calcolo segue la regola (OMP tra i canali in kg, importi ×100), ma i valori
   del caso (peso `128`, contrassegno `4720`, assicurata `1560`, interi) fanno pensare a grammi e centesimi già all'origine.
   Da confermare: se OMP è già in grammi va spostato in `UNITA_PESO_CANALI_GRAMMI` (solo configurazione); se anche gli
   importi OMP sono in centesimi serve una regola per canale sugli importi, oggi non prevista.
2. **Canali SDA (IF, IS, IE).** Nessun evento recente nel `pre-enrichment` di sviluppo: non coperti da questo run.
3. **Mongo.** Il salvataggio dei gemelli in `enrichment_events` e `dichiarato_events` è verificato da codice e test
   dell'orchestratore; il database di sviluppo non è raggiungibile dalla postazione.
