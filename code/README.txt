Progetto CAT - Gruppo 7 - Controllo di una sospensione attiva

Richiede MATLAB con Control System Toolbox e Simulink.
Aprire la cartella code in MATLAB ed eseguire main: esegue tutto il progetto e
rigenera le figure in report/figs (alcuni minuti).

Gli script si possono eseguire anche da soli: ognuno richiama quelli da cui dipende.

  parametri.m         parametri della traccia
  modello.m           punti 1-2: equilibrio, linearizzazione, G(s)
  regolatore.m        punto 3: specifiche, progetto e verifica del regolatore
  test_lineare.m      punto 4: prove sul sistema linearizzato
  test_nonlineare.m   punto 5: prove sul sistema non lineare, condizioni
                      iniziali, range di ampiezze del riferimento
  luogo_radici.m      opzionale: luogo delle radici
  animazione.m        opzionale: animazione della sospensione

  dinamica_nl.m       dinamica non lineare, usata da simulatore_nl.slx
  simulatore_nl.slx   schema Simulink del sistema non lineare in anello chiuso
