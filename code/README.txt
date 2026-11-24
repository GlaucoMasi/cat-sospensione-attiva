Progetto CAT - Sospensione attiva (MATLAB)

Per riprodurre tutti i risultati: aprire questa cartella in MATLAB ed eseguire main.m.

Script:
  parametri.m        parametri della traccia
  modello.m          punti 1-2: equilibrio, linearizzazione, G(s)
  regolatore.m       punto 3: progetto del regolatore R(s)
  test_lineare.m     punto 4: test sul sistema linearizzato
  dinamica_nl.m      punto 5: dinamica non lineare f(x,u)
  test_nonlineare.m  punto 5: test sul sistema non lineare
  main.m             esegue tutto

Ogni script esegue quelli da cui dipende, quindi si può lanciare anche da solo.
Le figure vengono salvate in ../report/figs/.
