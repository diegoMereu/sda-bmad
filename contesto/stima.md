# Stime delle iniziative: raccordo con lo stimatore SDA

Le stime si fanno con lo **stimatore SDA** di Paolo Fenaroli (`github.com/paolo-fenaroli/sda-estimator`, privato). È un
progetto **separato e autonomo**: ha un suo repository, il suo `AGENTS.md` e la sua sessione di Claude Code. Questo
repository non ne contiene il codice e non scrive nei suoi file.

## Dove sta cosa

| Cosa | Dove | Chi lo scrive |
|---|---|---|
| Codice dello stimatore | `C:\Users\diego.mereu\estimator-sda` (clone accanto agli altri progetti, **non** dentro `sda-iniziative`) | Paolo |
| Riferimenti condivisi (catalogo AP/PK, capitolato, template) | SharePoint SDA - General, aggiornati con `py -I stima.py riferimenti aggiorna` | Stimatore |
| Documenti dell'iniziativa | SharePoint `07.  Iniziative\<anno>\02.Documenti\<GoTo - titolo>\` | Noi (SF, DP, documenti di progetto, input per la stima) |
| File di stima, `decisioni.md`, `fonti\` | SharePoint `...\<GoTo - titolo>\stima\` | **Solo lo stimatore** |
| Analisi, progetto, documenti per lo sviluppo | `sda-iniziative/iniziative/<id>/` | Noi |
| Input per la stima (master) | `sda-iniziative/iniziative/<id>/stima-input.md` | Noi |

La cartella SharePoint di ogni iniziativa è registrata in `iniziative.yaml`, campo `sharepoint`.

## Regole

- **Due sessioni separate.** Le stime si fanno aprendo Claude Code nella root di `estimator-sda` ("stimiamo
  l'iniziativa 138972"), non da questo repository. Lo stimatore fa una domanda per volta, registra ogni decisione in
  `decisioni.md` prima di toccare il file di stima e genera gli Excel ACN e HLD solo su richiesta.
- **Il ponte è la cartella SharePoint dell'iniziativa.** Da qui si prepara `stima-input.md` e lo si copia nella
  cartella dell'iniziativa su SharePoint, accanto agli altri documenti, mai dentro `stima\`. Lo stimatore lo legge da
  lì insieme a SF e DP.
- **Da qui `stima\` si legge soltanto.** Il risultato (data, file, stato della quadratura) si riporta nel `PUNTO.md`
  dell'iniziativa come riferimento, senza copiare il file di stima. Le cifre economiche si riportano solo se Diego lo
  chiede.
- **Nello stimatore non si committa niente dell'iniziativa** (regola di Paolo): documenti, capitolato, catalogo e
  template restano su SharePoint.

## Che cosa deve contenere `stima-input.md`

È scritto nella forma in cui lo stimatore ragiona (vedi le stime già fatte, es. 146757):

1. **Requisiti**: elenco con codice e titolo, presi dalla SF o dalla raccolta requisiti del cliente.
2. **Interventi candidati**: uno per sistema impattato (lo stimatore li accorpa per AP/PK e fase). Per ciascuno:
   - sistema e tecnologia;
   - descrizione in due o tre righe;
   - macro attività;
   - oggetti toccati (classi, query, tabelle, configurazioni);
   - fattori di dimensione (quante query, classi, servizi, colonne).
3. **Attività trasversali**: analisi funzionale, test integrati, supporto alla certificazione, passaggio in produzione.
4. **Dipendenze e punti aperti** che cambiano la stima.

Codici AP/PK, fase IN/OUT, pesi e giornate li decide la sessione di stima, con il catalogo e il capitolato. Nell'input
si lasciano vuoti oppure come ipotesi esplicite.

## Prima installazione dello stimatore (una volta)

```
cd C:\Users\diego.mereu
git clone https://github.com/paolo-fenaroli/sda-estimator.git estimator-sda
cd estimator-sda
py -m pip install -r requirements.txt
py -I stima.py riferimenti aggiorna
py -I stima.py riferimenti stato      (deve rispondere OK)
```

Il repository è privato: per il clone serve l'accesso concesso da Paolo. La libreria SharePoint è nel percorso
predefinito (`%USERPROFILE%\Accenture\SDA - General`), quindi `ESTIMATOR_SDA_ROOT` non serve.
