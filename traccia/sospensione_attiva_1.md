---
source: sospensione_attiva_1.pdf
pages: 3
converted: 2026-11-24
sha256: 2a3d9e135220260e896133a93beade79305208ee1a348fb2ded082669c613a13
tool: pdf-to-md
notes: traccia del progetto CAT (prof. Notarstefano), italiano, 3 pagine. Formule in LaTeX; una formula usa la sintassi $`...`$ di GitHub perché contiene un %.
---

<!-- page 1 -->
# Controlli Automatici - T

**Progetto Tipologia b - Traccia 1**
**Controllo di una sospensione attiva di un veicolo**

### Descrizione del problema

Si consideri un modello semplificato della dinamica verticale di una sospensione attiva, schematizzata come il sistema in figura 1. La parte di veicolo sostenuta dalla sospensione è rappresentata da una massa $m$, collegata a una base fissa tramite una molla lineare e uno smorzatore viscoso. Un attuatore applica alla massa una forza verticale $u(t)$, che costituisce l'ingresso di controllo. Si indichi con $z(t)$ lo spostamento verticale della massa rispetto alla posizione in cui la molla è indeformata, assunto positivo verso l'alto, e con $v(t)$ la relativa velocità. Si supponga che la dinamica sia descritta dalle seguenti equazioni differenziali:

$$\dot z = v \tag{1a}$$

$$m\dot v = -mg - kz - \left[b + \beta\left(\frac{v}{v_0}\right)^2 + \beta\eta\sin^2\left(\eta\frac{v}{v_0}\right)\right]v + u \tag{1b}$$

Il parametro $m > 0$ rappresenta la massa sostenuta dalla sospensione, $g$ l'accelerazione di gravità e $k > 0$ la costante elastica della molla. Lo smorzatore esercita un contributo viscoso di attrito, caratterizzato dai parametri $b > 0$ e $\beta > 0$, entrambi espressi in N s/m, dalla velocità di riferimento $v_0 > 0$ e dal parametro adimensionale $\eta > 0$. La forza di controllo $u(t)$ è positiva quando diretta verso l'alto. Uno schema esplicativo è riportato in Figura 1.

![Figura 1: massa m su una base fissa, collegata da una molla, un attuatore u (freccia verso l'alto) e uno smorzatore; z positivo verso l'alto, g verso il basso](sospensione_attiva_1_assets/p001_fig1.png)

*Figura 1: Rappresentazione della sospensione come massa-molla-smorzatore.*

Si supponga di poter misurare lo spostamento $z(t)$. Ai fini del progetto del regolatore, si considerino un disturbo additivo sull'uscita $d(t)$ e un rumore di misura $n(t)$, secondo lo schema di controllo riportato di seguito. Il disturbo $d(t)$ rappresenta in forma semplificata l'effetto delle irregolarità stradali.

### Punto 1

Si riporti il sistema (1) nella forma di stato

$$\dot x = f(x, u) \tag{2a}$$

$$y = h(x, u). \tag{2b}$$

In particolare, si dettagli la variabile di stato, la variabile d'ingresso, la variabile d'uscita e la forma delle funzioni $f$ e $h$. A partire dal valore di equilibrio $z_e$ (fornito in tabella), si trovi l'intera coppia di equilibrio $(x_e, u_e)$ e si linearizzi il sistema non lineare (2) nell'equilibrio, così da ottenere un sistema linearizzato del tipo

$$\delta\dot x = A\delta x + B\delta u \tag{3a}$$

$$\delta y = C\delta x + D\delta u, \tag{3b}$$

con opportune matrici $A$, $B$, $C$ e $D$.

### Punto 2

Si calcoli la funzione di trasferimento da $\delta u$ a $\delta y$, ovvero la funzione $G(s)$ tale che $\delta Y(s) = G(s)\delta U(s)$.

<!-- page 2 -->
![Figura 2: schema di controllo in retroazione unitaria con rumore n sulla misura e disturbo d sull'uscita](sospensione_attiva_1_assets/p002_fig2.png)

*Figura 2: Schema di controllo.*

> [converter note: lettura dello schema] $e = w - \delta y$; all'ingresso di $R(s)$ arriva $e - n$; $R(s)$ produce $\delta u$, che entra in $G(s)$; all'uscita di $G(s)$ si somma $d$, ottenendo $\delta y$, che torna indietro con segno $-$ sul primo nodo.

### Punto 3

Si progetti un regolatore fisicamente realizzabile considerando le seguenti specifiche:

1. Errore a regime $|e_\infty| \le e^\star = 1 \cdot 10^{-3}$ m in risposta a gradini $w(t) = W \cdot 1(t)$ e $d(t) = D \cdot 1(t)$ con ampiezze $|W| \le 5 \cdot 10^{-3}$ m e $|D| \le 1 \cdot 10^{-3}$ m.
2. Margine di fase $M_f \ge 60^\circ$.
3. Sovraelongazione percentuale della risposta al gradino di riferimento al massimo pari al 20%.
4. Tempo di assestamento nella fascia del 5% del valore finale $`T_{a,5\%} \le 0.30\,\mathrm{s}`$.
5. Attenuazione di almeno 10 dB del disturbo sull'uscita $d(t)$ nella banda $[0, 0.8]$ rad/s.
6. Attenuazione di almeno 30 dB del rumore di misura $n(t)$ nella banda $[500, 2000]$ rad/s.

Le specifiche temporali si riferiscono alla risposta al gradino in assenza di disturbi e con condizioni iniziali nulle del modello incrementale.

### Punto 4

Testare il sistema di controllo sul sistema linearizzato con

$$w(t) = 5 \cdot 10^{-3} \cdot 1(t), \qquad d(t) = \sum_{k=1}^{4} 2.5 \cdot 10^{-4} \sin(0.2kt), \qquad n(t) = \sum_{k=1}^{4} 5 \cdot 10^{-5} \sin(500kt).$$

I segnali $w$, $d$ e $n$ sono espressi in metri.

### Punto 5

- Testare il regolatore sul modello non lineare. Eseguire una prova nominale senza disturbi, una prova lenta con il solo $d(t)$ e una prova con tutti i segnali del punto 4.
- Con $w = d = n = 0$, esplorare le condizioni iniziali nell'intorno dell'equilibrio per cui l'uscita converge a $h(x_e, u_e)$.
- Esplorare il range di ampiezza di riferimenti a gradino tali per cui il controllore rimane efficace sul sistema non lineare.

### Punti opzionali

Sviluppare (in Matlab o Python) un'animazione in cui si mostri la dinamica del sistema.

## Note

1. Ogni gruppo deve essere composto da al massimo 3 studenti (per casi eccezionali contattare il docente).
2. Il report del progetto deve essere scritto in LaTeX e seguire la struttura del template fornito.
3. Ogni email relativa al progetto deve avere il seguente oggetto:

   "[CAT]-Gruppo X: resto dell'oggetto".

4. In tutte le email devono essere messi in cc il professor Notarstefano (`giuseppe.notarstefano@unibo.it`), il professor Carnevale (`guido.carnevale@unibo.it`), il dr. Dallara (`c.dallara@unibo.it`), il dr. Drudi (`andrea.drudi4@unibo.it`) e gli altri membri del gruppo.

<!-- page 3 -->
## IMPORTANTE: Istruzioni per la consegna finale

1. La scadenza per la consegna finale è una settimana prima della data dell'esame.
2. Un membro di ogni gruppo deve inviare un'email con oggetto:

   "[CAT]-Gruppo X: Consegna progetto",

   allegando un link a una cartella OneDrive condivisa con il professor Notarstefano (`giuseppe.notarstefano@unibo.it`), il professor Carnevale (`guido.carnevale@unibo.it`), il dr. Dallara (`c.dallara@unibo.it`), il dr. Drudi (`andrea.drudi4@unibo.it`) e gli altri membri del gruppo.
3. La cartella di consegna finale deve contenere:
   - `report_gruppo_XX.pdf`
   - `report` – una cartella contenente il codice LaTeX e una cartella `figs` con le figure (se presenti)
   - `code` – una cartella contenente il codice, incluso un file `README.txt` in cui si spiega brevemente quali script eseguire.

| Parametro | Valore | Unità |
|:---:|:---:|:---:|
| $m$ | 300 | kg |
| $b$ | 2500 | N s/m |
| $k$ | 15000 | N/m |
| $\beta$ | 400 | N s/m |
| $\eta$ | 2 | − |
| $v_0$ | 0.20 | m/s |
| $g$ | 9.81 | m/s² |
| $z_e$ | −0.15 | m |

*Tabella 1: Parametri del progetto.*
