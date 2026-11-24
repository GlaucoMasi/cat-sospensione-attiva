# CAT – Sospensione attiva

Progetto di **Controlli Automatici T** (prof. Notarstefano), Tipologia b – Traccia 1: controllo di una sospensione attiva di un veicolo.

Traccia e template della relazione sono in `traccia/`.

## Struttura

La struttura segue quella richiesta per la consegna finale (cartella OneDrive):

```
report/        codice LaTeX della relazione (main.tex) + figs/ con le figure
code/          script (Matlab o Python) + README.txt con gli script da eseguire
traccia/       PDF della traccia e del template (non consegnare)
```

Alla consegna vanno aggiunti `report_gruppo_XX.pdf` (compilato da `report/main.tex`), `report/` e `code/`.

## Punti del progetto

- [ ] **Punto 1** – forma di stato, coppia di equilibrio $(x_e, u_e)$ da $z_e = -0.15$ m, linearizzazione (A, B, C, D)
- [ ] **Punto 2** – funzione di trasferimento $G(s)$
- [ ] **Punto 3** – progetto del regolatore (statico + dinamico) per le specifiche:
  - $|e_\infty| \le 10^{-3}$ m con $|W| \le 5\cdot10^{-3}$, $|D| \le 10^{-3}$
  - $M_f \ge 60°$
  - $S\% \le 20\%$
  - $T_{a,5\%} \le 0.30$ s
  - disturbo d: attenuazione ≥ 10 dB in $[0, 0.8]$ rad/s
  - rumore n: attenuazione ≥ 30 dB in $[500, 2000]$ rad/s
- [ ] **Punto 4** – test sul linearizzato con w, d, n della traccia
- [ ] **Punto 5** – test sul non lineare (nominale, solo d, tutti i segnali), regione di convergenza delle condizioni iniziali, range di ampiezze del riferimento
- [ ] **Opzionale** – animazione della dinamica

## Parametri

| m | b | k | β | η | v0 | g | z_e |
|---|---|---|---|---|---|---|---|
| 300 kg | 2500 N s/m | 15000 N/m | 400 N s/m | 2 | 0.20 m/s | 9.81 m/s² | −0.15 m |

## Gruppo

| Membro | Compiti |
|---|---|
| Glauco Masi | |
| | |
| | |

## Note dalla traccia

- Massimo 3 studenti per gruppo.
- Oggetto di ogni email: `[CAT]-Gruppo X: resto dell'oggetto`, con in cc Notarstefano, Carnevale, Dallara, Drudi e gli altri membri del gruppo (indirizzi nella traccia).
- Consegna finale **una settimana prima dell'esame**: email `[CAT]-Gruppo X: Consegna progetto` con il link alla cartella OneDrive condivisa.
