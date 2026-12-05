Progetto CAT - Sospensione attiva (MATLAB)

Punti 1-2 implementati: richiedono MATLAB con Control System Toolbox.
Dalla cartella code eseguire:
  modello            calcola modello ed equilibrio senza produrre figure
  verifica_modello   esegue i controlli dei punti 1-2 e genera il Bode

Da una cartella diversa usare run con il percorso completo dello script,
ad esempio run('C:/percorso/del/progetto/code/verifica_modello.m').
I due script risolvono i percorsi a partire dalla propria posizione.

modello.m carica parametri.m (unica fonte dei parametri) e lascia nel
workspace xe, ue, A, B, C, D, G. Espone inoltre ye e le funzioni anonime
c_smorzamento, f_modello, h_modello per le verifiche del modello.
Stato x = [z; v]; u e' la forza [N], y = z [m]. G lega delta u a delta y
con condizioni iniziali incrementali nulle.

verifica_modello.m controlla residuo di equilibrio, Jacobiani numerici,
corrispondenza tra tf(ss(A,B,C,D)) e G, poli, zeri, stabilita' e guadagno
statico. Salva report/figs/p2_bode_G.pdf, sovrascrivendo la figura se gia'
presente. Non richiama regolatore.m o le simulazioni dei punti 4-5.

Script:
  parametri.m        parametri della traccia
  modello.m          punti 1-2: equilibrio, linearizzazione, G(s)
  verifica_modello.m controlli dei punti 1-2 ed esportazione del Bode
  regolatore.m       punto 3: progetto del regolatore R(s), da completare
  test_lineare.m     punto 4: test sul sistema linearizzato, da completare
  dinamica_nl.m      punto 5: dinamica non lineare f(x,u)
  simulatore_nl.slx  punto 5: schema Simulink dell'anello chiuso con il
                     sistema non lineare (usa R, xe, ue, ye, W, dx0, d_in, n_in,
                     p dal workspace; d_in e n_in sono matrici [t, valore])
  test_nonlineare.m  punto 5: controllo di dinamica_nl, prova nominale, prova
                     lenta con il solo d, prova con w, d, n, condizioni iniziali
                     che convergono, range di W; salva le figure p5_* in
                     report/figs. Per il confronto col lineare usa la struct lin
                     (lin.nominale, lin.solo_d, lin.tutti con t, dy, u) lasciata
                     da test_lineare.m; se manca, mostra solo il non lineare
  main.m             sequenza completa prevista, non ancora una validazione

Per la futura esecuzione completa aprire code in MATLAB ed eseguire main.m,
solo dopo il completamento di regolatore e simulazioni. main.m non richiama
verifica_modello.m: il Bode dei punti 1-2 si rigenera separatamente.

Per compilare la relazione, dalla cartella report eseguire due volte
pdflatex main.tex dopo aver generato il Bode. Le altre sezioni della
relazione contengono ancora i segnaposto del template.
