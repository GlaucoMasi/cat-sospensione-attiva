# CAT – Sospensione attiva

Progetto di **Controlli Automatici T** (prof. Notarstefano), Tipologia b – Traccia 1: controllo di una sospensione attiva di un veicolo.

Traccia e template della relazione sono in `traccia/`.

## Struttura

La struttura segue quella richiesta per la consegna finale (cartella OneDrive):

```
report/        codice LaTeX della relazione (main.tex) + figs/ con le figure
code/          script MATLAB + README.txt con gli script da eseguire (main.m esegue tutto)
traccia/       PDF della traccia e del template (non consegnare)
```

Alla consegna vanno aggiunti `report_gruppo_XX.pdf` (compilato da `report/main.tex`), `report/` e `code/`.

## Punti del progetto

- [ ] **Punto 1** – forma di stato, coppia di equilibrio (xₑ, uₑ) da zₑ = −0.15 m, linearizzazione (A, B, C, D)
- [ ] **Punto 2** – funzione di trasferimento G(s)
- [ ] **Punto 3** – progetto del regolatore (statico + dinamico) per le specifiche:
  - errore a regime |e∞| ≤ 10⁻³ m con gradini |W| ≤ 5·10⁻³ m e |D| ≤ 10⁻³ m
  - margine di fase Mf ≥ 60°
  - sovraelongazione S% ≤ 20%
  - tempo di assestamento Ta,5% ≤ 0.30 s
  - disturbo d: attenuazione ≥ 10 dB in [0, 0.8] rad/s
  - rumore n: attenuazione ≥ 30 dB in [500, 2000] rad/s
- [ ] **Punto 4** – test sul linearizzato con w, d, n della traccia
- [ ] **Punto 5** – test sul non lineare (nominale, solo d, tutti i segnali), regione di convergenza delle condizioni iniziali, range di ampiezze del riferimento
- [ ] **Opzionale** – animazione della dinamica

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

### Ordine di lavoro

1. **A** completa e pusha subito i punti 1–2 (`modello.m`).
2. **B** progetta il regolatore, mentre **C** prepara il simulatore non lineare.
3. **B** pusha una prima versione funzionante di `regolatore.m`: A e C iniziano le prove.
4. Con il regolatore definitivo, A e C aggiornano risultati e figure.

Se si lavora in momenti del tutto separati: A → B → C, con A che torna infine sul punto 4.

## Note dalla traccia

- Massimo 3 studenti per gruppo.
- Oggetto di ogni email: `[CAT]-Gruppo X: resto dell'oggetto`, con in cc Notarstefano, Carnevale, Dallara, Drudi e gli altri membri del gruppo (indirizzi nella traccia).
- Consegna finale **una settimana prima dell'esame**: email `[CAT]-Gruppo X: Consegna progetto` con il link alla cartella OneDrive condivisa.
