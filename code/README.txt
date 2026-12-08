Progetto CAT - Sospensione attiva (MATLAB)

Richiede MATLAB con Control System Toolbox e Simulink.
Aprire code come cartella corrente di MATLAB.

  modello          punti 1-2: equilibrio, matrici, G e salvataggio del Bode
  regolatore       punto 3: progetto e verifiche del regolatore
  test_lineare     punto 4: richiama regolatore e simula i segnali assegnati
  test_nonlineare  punto 5: richiama test_lineare e ripete le prove sul
                   sistema non lineare (simulatore_nl.slx)
  main             esegue test_nonlineare (che richiama test_lineare) e
                   animazione

Non occorre eseguire prima modello e regolatore: test_lineare li richiama.
Da un'altra cartella usare run('/percorso/progetto/code/test_lineare.m').
modello.m carica parametri.m, unica fonte dei parametri.

test_lineare.m definisce L=R*G, S=1/(1+L), F=L/(1+L).
Le tre risposte con condizioni iniziali nulle sono F*w, S*d e -F*n.
Durata 70 s, passo 1e-4 s; nei grafici lunghi sono diradati solo i punti
disegnati. Il calcolo e lo zoom del rumore mantengono il passo originale.
Per un controllo di convergenza si puo' dimezzare dt_p4 e confrontare
risposte ed estremi, senza modificare il regolatore.

Figure del punto 4 in report/figs/:
  p4_risposta.pdf   uscita, transitorio ed errore
  p4_disturbo.pdf   disturbo lento e suo contributo all'uscita
  p4_rumore.pdf     zoom sul rumore e sul contributo all'uscita
  p4_schema.png    schema della traccia, copiato senza modifiche
Tabella p4_armonici.csv: attenuazioni e ampiezze dei singoli armonici.

I valori stampati di sovraelongazione e assestamento sono nominali,
senza disturbi. L'errore con sinusoidi e' invece periodico dopo il transitorio.

Punto 5:
  dinamica_nl.m      dinamica non lineare f(x,u)
  simulatore_nl.slx  anello chiuso con il sistema non lineare (usa R, xe, ue,
                     ye, W, dx0, d_in, n_in, p dal workspace; d_in e n_in sono
                     matrici [t, valore])
  test_nonlineare.m  controllo di dinamica_nl, prova nominale, prova con il
                     solo d, prova con w, d, n (stessi segnali t_p4, d_p4, n_p4
                     di test_lineare, confrontati con F, y_d_p4, y_p4),
                     condizioni iniziali che convergono, range di W
Figure del punto 5 in report/figs/: p5_*.pdf.

Punto opzionale:
  animazione.m       richiama regolatore, simula con simulatore_nl.slx un
                     gradino W = 0.1 m e anima la sospensione (massa, molla,
                     smorzatore) insieme a delta y(t); salva l'ultimo frame in
                     report/figs/opz_animazione.pdf

Relazione: compilare report/main.tex dopo la generazione delle figure.
Ad esempio, dalla cartella report eseguire due volte pdflatex main.tex.
Non sono richiesti nuovi pacchetti rispetto al preambolo esistente.

Stato della verifica della copia preparata:
- risultati del punto 3 ricalcolati indipendentemente dallo stesso regolatore;
- punto 4 verificato con risposta continua a poli/residui e controllo RK4;
- figure incluse generate da quei dati; test_lineare le rigenera con lsim;
- MATLAB non eseguito qui per indisponibilita' dei servizi di licenza;
- LaTeX non compilato qui per assenza del bundle TeX nella cache.
Prima del commit eseguire test_lineare in MATLAB e compilare la relazione.
