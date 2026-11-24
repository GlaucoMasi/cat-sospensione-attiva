# CAT – Sospensione attiva

Progetto di gruppo di Controlli Automatici T: Tipologia b, Traccia 1. La traccia completa è in `traccia/sospensione_attiva_1.md` (convertita dal PDF del prof): è la fonte di riferimento per specifiche e parametri.

## Struttura
- `report/main.tex` – relazione in LaTeX. Deve seguire la struttura del template del prof (stesse sezioni, stesso ordine); le figure vanno in `report/figs/`.
- `code/` – script MATLAB (Simulink solo se serve davvero). Ogni script esegue quelli da cui dipende (`modello` → `regolatore` → test); `main.m` esegue tutto; `code/README.txt` dice quali script eseguire e va tenuto aggiornato.
- `traccia/` – traccia in Markdown con le figure; i PDF originali sono ignorati da git.

## Convenzioni
- Divisione del lavoro e file di competenza di ciascuno (A, B, C): vedi README. Non modificare i file di un altro ruolo senza dirlo.
- Git: mai committare direttamente su `main`; un branch per ogni modifica, poi merge in `main` (vedi "Workflow con Git" nel README).
- Lingua: italiano (relazione, commenti, messaggi di commit).
- I parametri numerici stanno in un solo file in `code/` e tutti gli script li prendono da lì.
- Le figure della relazione si generano dagli script e si salvano direttamente in `report/figs/` (PDF o PNG), mai a mano.
- Non inventare risultati: ogni numero nella relazione deve venire dal codice.
