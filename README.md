# CAT – Sospensione attiva

Progetto del **Gruppo 7** di **Controlli Automatici T** (prof. Notarstefano), Tipologia b – Traccia 1: controllo di una sospensione attiva di un veicolo.

La traccia completa è in [`traccia/sospensione_attiva_1.md`](traccia/sospensione_attiva_1.md); il template della relazione è già in `report/main.tex`.

## Struttura

La struttura segue quella richiesta per la consegna finale (cartella OneDrive):

```
report/        codice LaTeX della relazione (main.tex) + figs/ con le figure
code/          script MATLAB + README.txt con gli script da eseguire (main.m esegue tutto)
traccia/       testo della traccia in Markdown (non va consegnato)
```

Alla consegna vanno aggiunti `report_gruppo_7.pdf` (compilato da `report/main.tex`), `report/` e `code/`.

## Punti del progetto

- [x] **Punto 1** – forma di stato, coppia di equilibrio (xₑ, uₑ) da zₑ = −0.15 m, linearizzazione (A, B, C, D)
- [x] **Punto 2** – funzione di trasferimento G(s)
- [x] **Punto 3** – progetto del regolatore (statico + dinamico) per le specifiche:
  - errore a regime |e∞| ≤ 10⁻³ m con gradini |W| ≤ 5·10⁻³ m e |D| ≤ 10⁻³ m
  - margine di fase Mf ≥ 60°
  - sovraelongazione S% ≤ 20%
  - tempo di assestamento Ta,5% ≤ 0.30 s
  - disturbo d: attenuazione ≥ 10 dB in [0, 0.8] rad/s
  - rumore n: attenuazione ≥ 30 dB in [500, 2000] rad/s
- [x] **Punto 4** – test sul linearizzato con w, d, n della traccia
- [x] **Punto 5** – test sul non lineare (nominale, solo d, tutti i segnali), regione di convergenza delle condizioni iniziali, range di ampiezze del riferimento
- [x] **Opzionale** – luogo delle radici e animazione della dinamica

## Parametri

| m | b | k | β | η | v₀ | g | zₑ |
|---|---|---|---|---|---|---|---|
| 300 kg | 2500 N s/m | 15000 N/m | 400 N s/m | 2 | 0.20 m/s | 9.81 m/s² | −0.15 m |

## Divisione del lavoro

| Ruolo | Membro | Punti | Può iniziare subito | Consegna | Ore stimate |
|---|---|---|---|---|---|
| **A** – Modello e simulazioni lineari | Emil (@emilalves) | 1, 2, 4 | equilibrio, linearizzazione, G(s), script dei segnali | modello lineare, simulazioni del punto 4, relativa sezione LaTeX | 6–9 h (+2–3 h assemblaggio) |
| **B** – Regolatore | Rebecca (@rebeccavicenzi) | 3 | traduzione delle specifiche in vincoli; progetto appena arriva il modello da A | controllore, verifica delle 6 specifiche, relativa sezione LaTeX | 8–13 h |
| **C** – Simulazioni non lineari | Glauco (@GlaucoMasi) | 5 | modello non lineare, preparazione di prove ed esplorazioni | simulazioni e confronti, relativa sezione LaTeX | 8–13 h |

Per bilanciare il carico, **A** cura anche l'assemblaggio finale della relazione, questo README e la verifica che tutti gli script girino da zero (`main.m`). Budget: **circa 10–12 ore a testa**. L'animazione opzionale non è inclusa.

### File di competenza

| File | Ruolo | Lascia nel workspace |
|---|---|---|
| `code/parametri.m` | – | parametri della traccia |
| `code/modello.m` | A | `xe, ue, A, B, C, D, G` |
| `code/regolatore.m` | B | `R, L` |
| `code/test_lineare.m` | A | – |
| `code/dinamica_nl.m`, `code/test_nonlineare.m` | C | – |
| `code/luogo_radici.m`, `code/animazione.m` | C | – |

### Ordine di lavoro

1. **A** completa e pusha subito i punti 1–2 (`modello.m`).
2. **B** progetta il regolatore, mentre **C** prepara il simulatore non lineare.
3. **B** pusha una prima versione funzionante di `regolatore.m`: A e C iniziano le prove.
4. Con il regolatore definitivo, A e C aggiornano risultati e figure.

Se si lavora in momenti del tutto separati: A → B → C, con A che torna infine sul punto 4.

## Workflow con Git

Su `main` non si lavora direttamente: ogni modifica parte da un branch e torna su `main` con un merge.

1. **Parti da `main` aggiornato** e crea un branch con un nome che dica cosa fai:
   ```bash
   git switch main
   git pull
   git switch -c modello-equilibrio
   ```
2. **Lavora e committa** quanto vuoi sul branch. Pusha anche il branch, così gli altri vedono a che punto sei:
   ```bash
   git add -A
   git commit -m "Calcolo coppia di equilibrio"
   git push -u origin modello-equilibrio
   ```
3. **Quando funziona, fai il merge in `main`**:
   ```bash
   git switch main
   git pull
   git merge modello-equilibrio
   git push
   git branch -d modello-equilibrio
   ```

Regole semplici:
- Prima di fare il merge, controlla che `main.m` giri ancora: su `main` deve sempre funzionare tutto.
- Ognuno tocca i propri file (vedi [File di competenza](#file-di-competenza)): così i conflitti sono rari. Se devi modificare un file di un altro, avvisalo prima.
- `report/main.tex` è condiviso: ognuno scrive solo nella propria sezione e fa merge spesso, per non accumulare conflitti.
- Branch piccoli e di vita breve: meglio tre merge al giorno che uno a settimana.
- Messaggi di commit in italiano, che dicano cosa cambia.

## Note dalla traccia

- Massimo 3 studenti per gruppo.
- Oggetto di ogni email: `[CAT]-Gruppo X: resto dell'oggetto`, con in cc Notarstefano, Carnevale, Dallara, Drudi e gli altri membri del gruppo (indirizzi nella traccia).
- Consegna finale **una settimana prima dell'esame**: email `[CAT]-Gruppo X: Consegna progetto` con il link alla cartella OneDrive condivisa.
