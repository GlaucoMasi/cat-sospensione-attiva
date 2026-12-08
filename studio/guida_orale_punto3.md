# Guida di studio – Punto 3: progetto del regolatore

Guida per l'orale, separata dalla relazione. Segue l'ordine dei blocchi di `code/regolatore.m`.
Tutti i numeri vengono dall'esecuzione dello script (MATLAB R2026b).

**Come leggere i riferimenti**

- "Parte 6 / 7a / 7b" = slide di teoria `CAT_parte6`, `CAT_parte7a`, `CAT_parte7b`.
- "Lab 1 / 4 / 5 / 6 / 7 / 8" = slide di laboratorio: *Introduzione a Matlab* (1), *Funzioni di trasferimento in Matlab* (4), *Risposta in frequenza su Matlab* (5), *Funzioni di sensitività in Matlab* (6), *Stabilità robusta e mappature delle specifiche in Matlab* (7), *Progetto regolatore per controllo di un carrello* (8).
- "carrello" = `Codice_Parte_8/progetto_carrello_soluzione.m`, con i numeri di riga.
- Le slide del Lab 8 riportano a piè di pagina "Parte 9" e sono numerate da 1 a 7: i numeri citati qui sono quelli.
- I numeri di slide sono stati ricontrollati sul testo delle slide. Dove una spiegazione è nostra e non delle slide, è scritto esplicitamente.

**Classificazione usata anche nei commenti del codice**

- **[A]** ripreso direttamente dal materiale del corso
- **[B]** procedimento del corso adattato alla nostra traccia
- **[C]** verifica aggiuntiva, non presente negli esempi
- **[D]** scelta implementativa (repository, figure, errori, compatibilità)

**Risultato finale**

R(s) = 90000 · (1 + 0.07526894 s) / (1 + 0.01217504 s)

| Specifica | Limite | Ottenuto |
|---|---|---|
| 1. Errore a regime | ≤ 1·10⁻³ m | 8.571·10⁻⁴ m |
| 2. Margine di fase | ≥ 60° | 65.0° a ωc = 25.0 rad/s |
| 3. Sovraelongazione | ≤ 20% | 17.25% |
| 4. Tempo di assestamento al 5% | ≤ 0.30 s | 0.205 s |
| 5. Disturbo d in [0, 0.8] rad/s | ≥ 10 dB | ≥ 16.9 dB |
| 6. Rumore n in [500, 2000] rad/s | ≥ 30 dB | ≥ 42.6 dB |

---

## 0. Il sistema da controllare

G(s) = 1 / (m s² + b s + k) = 1 / (300 s² + 2500 s + 15000)

In forma standard (Lab 4, slide 19): G(s) = µ ωn² / (s² + 2ξωn s + ωn²) con

- µ = 1/k = 6.667·10⁻⁵ m/N (guadagno statico)
- ωn = √(k/m) = 7.07 rad/s
- ξ = b / (2√(km)) = 0.589

Due poli complessi coniugati a parte reale negativa (−4.17 ± 5.71j), nessuno zero, nessun polo nell'origine (tipo g = 0). È lo stesso tipo di sistema del carrello con attrito.

**Schema di controllo** (Parte 6, slide 11–13; traccia, Figura 2): retroazione unitaria, R agisce su e − n, d si somma all'uscita.

- Y = F·W + S·D − F·N
- E = S·W − S·D + F·N
- S = 1/(1+L), F = L/(1+L), L = R·G

**Domande possibili**

- *Perché il regolatore lavora sulle variabili incrementali?* Perché R è progettato sul linearizzato, che descrive gli scostamenti dall'equilibrio. Sul sistema vero si applica u = ue + δu e si retroaziona y − ye (Lab 8, slide 6–7).
- *Il linearizzato è stabile anche senza controllo?* Sì, i poli di G hanno parte reale negativa. Il regolatore serve per le prestazioni, non per stabilizzare.

---

## 1. Specifiche — blocco `%% Specifiche` [B]

**Riferimento**: carrello righe 56–80; Parte 7a, slide 16–17.

Stessi nomi di variabile del carrello, valori della traccia:

| Variabile | Valore | Significato |
|---|---|---|
| `WW`, `DD` | 5·10⁻³, 1·10⁻³ | ampiezze massime dei gradini di w e d |
| `e_star` | 1·10⁻³ | errore a regime massimo |
| `A_d`, `omega_d_MAX` | 10, 0.8 | attenuazione e banda di d |
| `A_n`, `omega_n_min`, `omega_n_MAX` | 30, 500, 2000 | attenuazione e banda di n |
| `S_star`, `T_star` | 20, 0.30 | sovraelongazione e tempo di assestamento |
| `Mf_esp` | 60 | margine di fase esplicito |

**Differenza dal carrello**: il tempo di assestamento è al 5% e non all'1%.

---

## 2. Mappatura delle specifiche — blocco `%% Mappatura` [A]/[B]

L'idea (Parte 7a, slide 21–32): ogni specifica diventa un vincolo sulla funzione d'anello L(jω), cioè una "zona proibita" sul diagramma di Bode.

### 2.1 Sovraelongazione → margine di fase [A]

**Riferimento**: carrello righe 113–115; Parte 7a, slide 13 e 23; Lab 4, slide 19–21; Lab 7, slide 11.

1. Per un sistema del secondo ordine con poli complessi: S% = 100·exp(−πξ/√(1−ξ²)).
2. Invertendo: S% ≤ S⋆ se ξ ≥ ξ⋆ = |ln(S⋆/100)| / √(π² + ln²(S⋆/100)). Con S⋆ = 20 si ha ξ⋆ = 0.4559.
3. Se F(s) ha una coppia di poli complessi dominanti con ωn ≈ ωc, allora ξ ≈ Mf/100 (Parte 7a, slide 13). Quindi Mf ≥ 100·ξ⋆ = 45.59°.
4. La traccia chiede anche Mf ≥ 60°: `Mf_min = max(45.59, 60) = 60`.

**Da dove viene ξ ≈ Mf/100 e quali approssimazioni contiene** (Parte 7a, slide 12–13)

Passaggio esatto: in ωc vale |L(jωc)| = 1, quindi L(jωc) = e^(jφc) con φc = Mf − 180°, e |F(jωc)| = 1/|1 + e^(jφc)| = 1/(2 sin(Mf/2)). Questo vale sempre.

Da qui in poi sono tutte approssimazioni:

1. **Poli dominanti**: si assume che F(s) si comporti come un sistema del secondo ordine con una sola coppia di poli complessi, senza altri poli o zeri che contino (Lab 5, slide 19). Solo così ha senso parlare di "lo smorzamento ξ di F".
2. **ωn ≈ ωc**: si assume che la pulsazione naturale di quei poli coincida con la pulsazione critica di L. Con questa ipotesi si scrive |F(jωc)| = 1/(2ξ), che è il valore in ωn di un secondo ordine con guadagno statico 1. Da noi F(0) = 6/7, non 1: è un'ulteriore piccola differenza.
3. **Angolo piccolo**: uguagliando si ottiene ξ = sin(Mf/2) e poi si sostituisce il seno con il suo argomento in radianti, ξ ≈ Mf/2 · π/180.
4. **Arrotondamento**: π/360 ≈ 1/114.6 viene arrotondato a 1/100.

Con Mf = 60° i passaggi 3 e 4 danno: sin(30°) = 0.50, poi 0.524, poi 0.60. Quindi la formula finale non è nemmeno l'esatta conseguenza delle ipotesi 1 e 2: è una regola pratica.

5. **Formula di S%**: anche S% = 100·exp(−πξ/√(1−ξ²)) vale solo per un secondo ordine senza zeri (Lab 4, slide 19–20).

Conseguenza: Mf ≥ 100ξ⋆ è un'indicazione di progetto, non una garanzia su S%. La sezione 7 mostra che da noi l'ipotesi 1 non vale.

### 2.2 Tempo di assestamento → pulsazione critica minima [B]

**Riferimento**: Lab 4, slide 20 (Ta,5 ≈ 3/(ξωn)); Parte 7a, slide 23 (versione all'1%); carrello riga 129.

- Il professore scrive Ta,1 ≈ 4.6/(ξωn), da cui Mf·ωc ≥ 460/T⋆.
- La nostra traccia è al 5%: Ta,5 ≈ 3/(ξωn). Con ξ ≈ Mf/100 e ωn ≈ ωc: ωc ≥ 300/(Mf⋆·T⋆) = 300/(60·0.30) = **16.67 rad/s**.

Il 300 non è scritto esplicitamente nelle slide della Parte 7: è lo stesso ragionamento con la formula al 5% del Lab 4. Va detto così all'orale.

### 2.3 Disturbo d → |L| grande in bassa frequenza [A]

**Riferimento**: Parte 7a, slide 25–26; Lab 7, slide 7–8; Parte 6, slide 18.

- L'uscita dovuta a d è S·d. Vogliamo |S(jω)|dB ≤ −10 dB nella banda.
- Per ω ≪ ωc: |S| ≈ 1/|L|. Quindi basta |L(jω)|dB ≥ 10 dB per ω ≤ 0.8 rad/s.

### 2.4 Rumore n → |L| piccolo in alta frequenza [A]

**Riferimento**: Parte 7a, slide 27–28; Lab 7, slide 9–10; Parte 6, slide 17.

- L'uscita dovuta a n è −F·n. Vogliamo |F(jω)|dB ≤ −30 dB nella banda.
- Per ω ≫ ωc: |F| ≈ |L|. Quindi basta |L(jω)|dB ≤ −30 dB in [500, 2000] rad/s.
- Conseguenza: ωc deve stare sotto 500 rad/s (`omega_c_max = omega_n_min`).

### 2.5 Intervallo ammissibile

ωc ∈ [16.67, 500] rad/s, con arg L(jωc) ≥ −180° + 60° = −120°.
La zona proibita sulla fase va evitata **solo in ωc** (Parte 7a, slide 24).

### Comandi MATLAB

- `patch(x, y, colore, 'FaceAlpha', ...)`: disegna i rettangoli delle zone proibite (Lab 7, slide 5).
- Colori come nel carrello: rosso = d, verde in alto = n, blu = tempo di assestamento, verde in basso = margine di fase.

### Differenze dal carrello

- La zona di d parte da `omega_plot_min` e non da `omega_d_min`, perché la nostra banda parte da 0 e lo zero non esiste in scala logaritmica [B].
- Le coordinate dei `patch` sono calcolate una volta e riusate in tre figure [D].

### Domande possibili

- *Queste relazioni sono esatte?* No. ξ ≈ Mf/100, |S| ≈ 1/|L| e |F| ≈ |L| sono approssimazioni di progetto. Per questo alla fine verifichiamo tutto sulle funzioni vere.
- *Perché il limite superiore di ωc è 500?* Perché sopra ωc vale |F| ≈ |L| < 1: per attenuare n da 500 rad/s in poi, L deve aver già attraversato 0 dB.
- *Cosa succede se alzo troppo ωc?* Si amplifica il rumore di misura e cresce lo sforzo di controllo: |Q| ≈ |R| sopra ωc (Parte 7a, slide 29).

---

## 3. Regolatore statico — blocco `%% Regolatore statico` [A]

**Riferimento**: carrello righe 92–106; Parte 7b, slide 2–3; Parte 6, slide 20–21. (La Parte 7a, slide 22, tratta solo il caso e∞ = 0.)

Struttura: R(s) = Rs(s)·Rd(s). Rs sistema la precisione statica e l'attenuazione di d; Rd sistema il resto.

**Errore a regime** (teorema del valore finale, Parte 6, slide 20–21). Con L di tipo 0 e guadagno µ = L(0):

- e∞ = S(0)·W − S(0)·D, con S(0) = 1/(1+µ) (formula esatta, Parte 6, slide 21)
- caso peggiore (segni opposti): |e∞| = (W⋆ + D⋆)/(1+µ)

Da qui due vincoli diversi, da non confondere:

| | Condizione | Guadagno d'anello | Regolatore statico |
|---|---|---|---|
| **Vincolo esatto** | (W⋆ + D⋆)/(1+µ) ≤ e⋆ | µ ≥ (W⋆ + D⋆)/e⋆ − 1 = **5** | Rs ≥ 75000 |
| **Vincolo conservativo** (carrello, riga 95: `mu_s_error = (DD+WW)/e_star`) | (W⋆ + D⋆)/µ ≤ e⋆ | µ ≥ (W⋆ + D⋆)/e⋆ = **6** | Rs ≥ 90000 |

Il vincolo conservativo trascura l'1 al denominatore: chiede un guadagno più alto del necessario, quindi chi lo rispetta rispetta anche quello esatto. Noi usiamo quello conservativo, come il professore: µ = L(0) = 6.

Poiché L(0) = Rs·G(0) e G(0) = 1/15000: **Rs ≥ 90000**.

**Disturbo d**: serve |L| ≥ 10^(10/20) = 3.162 in banda. Diviso |G(j0.8)| = 6.692·10⁻⁵ dà Rs ≥ 47252.

**Scelta**: `RR_s = max(90000, 47252) = 90000`. Comanda l'errore a regime.

### Comandi MATLAB

- `evalfr(GG, 0)` e `evalfr(GG, 1j*omega)`: valutano G in un punto del piano complesso (Lab 5, slide 1).
- `abs(...)`: modulo.

### Scelte e motivazioni

- **Senza integratore**. La Parte 7b, slide 3, ammette Rs = µs oppure Rs = µs/s. La traccia chiede |e∞| ≤ e⋆, non e∞ = 0: il guadagno basta, come in `progetto_carrello_soluzione.m`. L'integratore è l'altra soluzione del professore (`..._errore_nullo_soluzione.m`). Un polo nell'origine sottrae 90° di fase a tutte le pulsazioni, quindi servirebbe più anticipo di fase dal regolatore dinamico. Nell'esempio del professore, per il carrello, la soluzione con integratore usa due reti anticipatrici. Per il nostro sistema **non abbiamo verificato** quante reti servirebbero: non possiamo affermare che ne servano per forza due.
- **µd non è libero**: avendo fissato µs al minimo, il regolatore dinamico deve avere guadagno statico 1 (Parte 7b, slide 2).

### Su cosa soffermarsi

- Con µ = 6 l'errore esatto è 6·10⁻³/7 = 0.857·10⁻³ m, sotto il limite di 1·10⁻³ m. Il margine viene proprio dall'aver usato il vincolo conservativo (µ ≥ 6) invece di quello esatto (µ ≥ 5): con µ = 5 l'errore sarebbe esattamente 1·10⁻³ m.
- Il carrello valuta |G| in `omega_d_MAX`. Da noi |G| in [0, 0.8] cresce leggermente (ξ = 0.59 < 0.707, c'è un lieve picco di risonanza), quindi il punto più critico della banda è ω = 0, dove |L| = 6 = 15.6 dB. Il vincolo è comunque rispettato.

### Domande possibili

- *Perché il valore finale della risposta al gradino non è W?* Senza integratore F(0) = µ/(1+µ) = 6/7: l'uscita va a 0.857·W = 4.286·10⁻³ m. L'errore residuo 0.714·10⁻³ m rispetta la specifica.
- *Come avresti ottenuto errore nullo?* Con un polo nell'origine in R (principio del modello interno, Parte 6, slide 22–23).
- *Perché W e D si sommano?* Perché la specifica vale per qualunque segno: il caso peggiore è W e D di segno opposto, e allora i due contributi a e = S·W − S·D si sommano.

---

## 4. Sistema esteso e scenario — blocco `%% Diagrammi di Bode di Ge` [A]/[C]

**Riferimento**: carrello righe 109–149; Parte 7b, slide 4, 5 e 14.

Ge(s) = Rs·G(s) = 90000 / (300 s² + 2500 s + 15000). Moltiplicare per un guadagno trasla il modulo di 20·log(90000) = 99.1 dB e **non cambia la fase**.

Risultati (`margin(GG_e)`):

- Ge attraversa 0 dB a ωc = 17.65 rad/s
- lì Mf = 29.36° (ne servono 60)
- fase di Ge: −148.63° in ωc,min = 16.67 rad/s, −179.04° in 500 rad/s

**Scenario B** (Parte 7b, slide 14): nell'intervallo ammissibile non esiste nessuna pulsazione in cui la fase di Ge rispetta il vincolo. La fase è decrescente, quindi il suo massimo nell'intervallo è −148.63°, sotto i −120° richiesti. Attenuare (Scenario A) non basta: bisogna **aumentare la fase**.

### Comandi MATLAB

- `margin(sys, {wmin, wmax})`: Bode con margini indicati (Lab 7, slide 2).
- `[Ma, Mf, omega_pi, omega_c] = margin(sys)`: valori numerici; Ma è in scala lineare, Mf in gradi.
- `rad2deg(angle(evalfr(...)))`: fase in gradi (carrello riga 159).

### Differenze dal carrello

- Il carrello legge lo scenario dal grafico. Noi stampiamo anche la fase agli estremi dell'intervallo [C]: è una conferma numerica, non indispensabile.

### Domande possibili

- *Cos'è lo Scenario A?* Esiste un sotto-intervallo in cui la fase va già bene: basta abbassare il modulo, con µd < 1 o con una rete ritardatrice (Parte 7b, slide 5–8).
- *Perché non abbassare semplicemente il guadagno?* Perché µs è vincolato dall'errore a regime, e comunque la fase non va bene in nessun punto dell'intervallo.
- *Perché il margine di ampiezza è infinito?* Un sistema del secondo ordine senza zeri ha fase che tende a −180° senza raggiungerla: non esiste ωπ.

---

## 5. Regolatore dinamico: rete anticipatrice — blocco `%% Design del regolatore dinamico` [A]/[B]

**Riferimento**: carrello righe 152–177; Parte 7b, slide 15, 18, 22–23; Lab 8, slide 2–3.

Rete anticipatrice: Rd(s) = (1 + τs)/(1 + ατs), con 0 < α < 1. Lo zero (in −1/τ) viene prima del polo (in −1/(ατ)): tra i due la rete aggiunge fase e amplifica.

### Scelta di ωc⋆ e Mf⋆ [B]

- `Mf_star = Mf_min + 5 = 65°`: 5° di margine, come nel carrello (riga 155).
- `omega_c_star = 25 rad/s`: dentro [16.67, 500], sopra il minimo per avere margine sul tempo di assestamento, ma bassa per non amplificare il rumore.

### Formule di inversione [A]

Vogliamo che in ωc⋆ la rete valga Rd(jωc⋆) = M⋆·e^(jφ⋆), in modo che |L(jωc⋆)| = 1 e arg L(jωc⋆) = −180° + Mf⋆.

1. Ge(j25) = 90000/(−172500 + j62500): |Ge| = 0.490534, arg = −160.0836°
2. M⋆ = 1/|Ge(jωc⋆)| = 2.038594
3. φ⋆ = Mf⋆ − 180° − arg Ge(jωc⋆) = 65 − 180 + 160.0836 = 45.0836°
4. Condizioni (slide 23): M⋆ > 1 ✓, 0 < φ⋆ < 90° ✓, cos φ⋆ = 0.7061 > 1/M⋆ = 0.4905 ✓
5. τ = (M⋆ − cos φ⋆)/(ωc⋆ sin φ⋆) = **0.07526894**
6. ατ = (cos φ⋆ − 1/M⋆)/(ωc⋆ sin φ⋆) = **0.01217504**
7. α = ατ/τ = **0.161754**

Da dove vengono (derivazione nel Lab 8, slide 2; la Parte 7b, slide 22, riporta solo le formule finali): si scrive (1 + jτω)/(1 + jατω) = M(cos φ + j sin φ), si moltiplica per il denominatore e si uguagliano parte reale e immaginaria:

- 1 = M cos φ − M ατω sin φ
- τω = M ατω cos φ + M sin φ

Dalla prima si ricava ατ, sostituendo nella seconda si ricava τ.

Zero in −13.29 rad/s, polo in −82.14 rad/s.

### Nessun fattore aggiuntivo [B]

Il carrello aggiunge `R_high_frequency = 1/(1 + s/4e3)`. Da noi non serve:

- il rumore è già attenuato di 42.6 dB contro 30;
- la rete ha un polo e uno zero, quindi R è già proprio (fisicamente realizzabile, Parte 7a, slide 31).

### Differenze dal carrello

- `error(...)` al posto di `fprintf` + `return` [D]: lo script è richiamato da altri script, che devono fermarsi.
- Il controllo è completo: τ > 0 e 0 < α < 1 (il carrello controlla solo che non siano negativi).

### Su cosa soffermarsi

- Sapere ricavare le formule di inversione a mano.
- Sapere spiegare perché la rete **amplifica** (M⋆ > 1): è il prezzo dell'anticipo di fase. In alta frequenza la rete guadagna 1/α = 6.18, cioè 15.8 dB.

### Domande possibili

- *Cosa succede se cos φ⋆ < 1/M⋆?* Verrebbe α < 0: la rete non è realizzabile con quelle richieste. Si cambia ωc⋆ o si usano due reti (Parte 7b, slide 18; `..._errore_nullo_soluzione.m`).
- *Qual è l'anticipo massimo di una rete singola?* Meno di 90°: le formule di inversione richiedono 0 < φ⋆ < π/2 (Parte 7b, slide 22). Per un anticipo maggiore la slide 18 propone due reti.
- *Cosa cambia scegliendo ωc⋆ più alta?* Risposta più veloce, ma serve più anticipo di fase e si amplifica di più il rumore.
- *Che differenza c'è con un PD?* Il PD ideale è una rete anticipatrice con il polo all'infinito, non realizzabile; la rete anticipatrice è la sua versione realizzabile (Parte 7b, slide 27 per il PD; slide 25 per la non realizzabilità del PID ideale).
- *Siamo nel caso B1 o B2?* B1 (Parte 7b, slide 19): dopo la rete, ωc è nell'intervallo e il margine di fase è rispettato. Il progetto è terminato.

---

## 6. Stabilità, attraversamenti, realizzabilità — blocco `%% Check stabilita'` [C]

Blocco **non presente nel carrello**: sono controlli aggiuntivi, il progetto non ne dipende.

**Riferimento teorico**: criterio di Bode, Parte 7a, slide 7; Lab 7, slide 3.

Criterio di Bode. Se (1) L non ha poli a parte reale positiva e (2) |L(jω)| attraversa 0 dB una sola volta, allora il sistema retroazionato è asintoticamente stabile se e solo se µ > 0 e Mf > 0.

| Controllo | Risultato | Comando |
|---|---|---|
| Ipotesi 1: poli di L | parte reale massima −4.17 | `pole(LL)` (Lab 4, slide 3) |
| Ipotesi 2: attraversamenti di 0 dB | 1 | `bode` con uscita numerica (vedi sezione 11.4) |
| Guadagno statico | L(0) = 6 > 0 | `evalfr(LL, 0)` |
| Margine di fase | 65.0° > 0 | `margin(LL)` |
| Poli in anello chiuso | −50.43, −20.02 ± 13.01j | `zero(1+LL)`, stampati con `disp` |
| Grado relativo di R | 1 polo − 1 zero = 0 | `pole(RR)`, `zero(RR)` |

Il conteggio degli attraversamenti è una **verifica aggiuntiva delle ipotesi del criterio di Bode**: negli esempi del corso il numero di attraversamenti si legge dal grafico di `margin`.

**Limiti del conteggio numerico.** Non è una dimostrazione: è un controllo su un numero finito di punti.

- Guarda solo l'intervallo [10⁻⁴, 10⁶] rad/s. Fuori da lì non calcola nulla: ci si affida al ragionamento sugli asintoti (in bassa frequenza |L| tende a L(0) = 6, cioè 15.6 dB; in alta frequenza L ha due poli in più degli zeri e il modulo scende a −40 dB/decade).
- Usa 20000 punti, cioè 2000 per decade. Se il modulo attraversasse 0 dB due volte **tra due punti consecutivi**, il conteggio non se ne accorgerebbe.
- Se il modulo toccasse 0 dB senza attraversarlo, o se un punto cadesse esattamente su |L| = 1, il risultato potrebbe essere sbagliato (`sign` vale 0 in quel punto).
- Per questo il conteggio va letto insieme al grafico di `margin(LL)` e alla forma di L: tre poli, uno zero, modulo che dopo il lieve picco di risonanza di G decresce. Un andamento così regolare non può nascondere oscillazioni tra due punti distanti lo 0.1% in pulsazione; ma questa è un'argomentazione, non un calcolo.

La stabilità in anello chiuso non dipende comunque da questo conteggio: è confermata in modo indipendente dai poli di 1 + L.

### Domande possibili

- *Come dimostri che l'anello chiuso è stabile?* Con il criterio di Bode (le due ipotesi valgono, µ > 0, Mf > 0), e in più con i poli in anello chiuso, tutti a parte reale negativa.
- *Che robustezza dà Mf = 65°?* Massimo ritardo tollerabile τmax = Mf/ωc in radianti = (65·π/180)/25 ≈ 0.045 s (Parte 7a, slide 9).
- *Cosa significa Ma = ∞?* Il margine di ampiezza è la massima incertezza tollerabile sul guadagno statico µ (Parte 7a, slide 8): variare µ trasla il diagramma delle ampiezze e non tocca quello delle fasi. Da noi la fase di L non raggiunge mai −180° a pulsazione finita (ci tende solo per ω → ∞), quindi ωπ non esiste e `margin` restituisce Ma = Inf. Significato: **per il modello nominale** L(s), aumentando il guadagno d'anello di un fattore qualsiasi il margine di fase resta positivo e l'anello chiuso resta asintoticamente stabile. Tre precisazioni:
  - vale per il modello nominale lineare: non è un'affermazione sul sistema reale. Dinamiche non modellate o ritardi (attuatore, sensore), se presenti, aggiungerebbero sfasamento e **potrebbero** portare la fase ad attraversare −180°, rendendo finito il margine di ampiezza. Non abbiamo modellato né misurato questi effetti, quindi non possiamo dire quanto valga il margine di ampiezza del sistema reale: possiamo solo dire che Ma = ∞ non lo garantisce;
  - riguarda solo la stabilità. Cambiando il guadagno cambiano ωc e Mf, quindi le specifiche su S%, Ta e rumore non sono garantite;
  - riguarda gli aumenti di guadagno. Una riduzione abbassa L(0) sotto 6 e viola la specifica sull'errore a regime; inoltre, per riduzioni forti, andrebbero ricontrollate le ipotesi del criterio di Bode.
- *Perché i poli in anello chiuso sono tre?* L ha tre poli (due di G, uno della rete).

---

## 7. Prestazioni in anello chiuso — blocco `%% Check prestazioni` [A]/[C]

**Riferimento**: carrello righe 190–215; Lab 4, slide 4–6; Lab 7, slide 13 (`esempio4_specifiche_dinamiche_soluzione.m`).

- `FF = LL/(1+LL)`, `SS = 1/(1+LL)`: funzioni di sensitività (Lab 6, slide 6).
- `[y_step,t_step] = step(WW*FF, T_simulation)`: risposta al gradino di ampiezza W, con condizioni iniziali nulle e senza disturbi, come chiede la traccia (carrello riga 199).
- Fasce con `patch`: rossa sopra y∞·(1 + S⋆/100), verdi fuori da ±5% dopo T⋆.

### Definizioni matematiche (Lab 4, slide 6)

Dati il valore asintotico y∞ e il massimo ymax della risposta al gradino:

- **Sovraelongazione percentuale**: S% = 100·(ymax − y∞)/y∞. Misura di quanto la risposta supera il valore di regime, in percentuale del valore di regime stesso.
- **Tempo di assestamento al 5%**: Ta,5 è il più piccolo istante tale che (1 − 0.05)·y∞ ≤ y(t) ≤ (1 + 0.05)·y∞ **per ogni** t ≥ Ta,5. Non basta entrare nella fascia: bisogna non uscirne più.

Con i nostri numeri: y∞ = W·F(0) = 5·10⁻³·6/7 = 4.286·10⁻³ m; ymax ≈ 5.025·10⁻³ m; quindi S% = 100·(5.025 − 4.286)/4.286 ≈ 17.25. La fascia del 5% è [4.071, 4.500]·10⁻³ m e la risposta vi resta da 0.205 s in poi.

### Il comando `stepinfo` (Lab 4, slide 5–6) [A]

```matlab
info_step = stepinfo(WW*FF, 'SettlingTimeThreshold', 0.05);
```

- Restituisce una struttura con le informazioni della risposta al gradino.
- `info_step.Overshoot` è S% secondo la definizione sopra.
- `info_step.SettlingTime` è il tempo di assestamento. La soglia di default è il 2%: con `'SettlingTimeThreshold', 0.05` diventa il 5%, come nella slide 6 del Lab 4 (lì con `epsilon/100`).

**Risultati**: S% = 17.25, Ta,5 = 0.205 s, |e∞| = 8.571·10⁻⁴ m.

### Differenze dal carrello

- Il carrello verifica S% e Ta **solo graficamente**. Noi aggiungiamo la misura numerica con `stepinfo` [C nell'uso, A nel comando].
- L'errore a regime è calcolato in modo esatto con S(0) [C], non con l'approssimazione di progetto.

### Su cosa soffermarsi: perché S% = 17% se Mf = 65°?

La stima ξ ≈ Mf/100 = 0.65 darebbe S% ≈ 7%. Ne otteniamo 17. Il motivo:

- la stima vale se F ha una coppia di poli complessi **dominanti**, cioè con ξωn molto più piccolo di tutti gli altri poli e zeri (Lab 5, slide 19);
- i nostri poli complessi hanno ξωn = 20, ma lo zero della rete è in −13.3: è più lento, quindi l'ipotesi non vale;
- uno zero a parte reale negativa più lento dei poli fa crescere la sovraelongazione. Il Lab 4, slide 29, lo mostra per un sistema con **poli reali** (caso τ > T1 > T2). Da noi i poli sono complessi: usiamo quel risultato come analogia qualitativa, non come formula delle slide.

Per questo la verifica finale si fa sulla risposta vera. Anche questa è una verifica numerica: `step` e `stepinfo` simulano la risposta su una griglia di istanti, quindi S% e Ta,5 sono noti con la precisione della simulazione, non in forma chiusa. Il margine sul limite è di 2.75 punti.

### Domande possibili

- *La specifica 3 è rispettata con poco margine: come lo aumenteresti?* Più margine di fase o una ωc⋆ diversa, riprogettando la rete con le stesse formule.
- *Perché la sovraelongazione è riferita a y∞ e non a W?* È la definizione (Lab 4, slide 6): si misura rispetto al valore di regime della risposta.

---

## 8. Disturbo in uscita e rumore di misura — blocchi `%% Check disturbo` [A]/[C]

**Riferimento**: carrello righe 217–250; Lab 7, `esempio2` e `esempio3`.

Come nel carrello [A]: simulazione con `lsim` di una sinusoide.

- d a 0.8 rad/s attraverso `SS`
- n a 500 rad/s attraverso `-FF` (il segno viene dallo schema: Y = −F·N)

In più [C]: il massimo di |S| e |F| su **tutta** la banda (vedi sezione 11.4).

| | Limite | Massimo in banda |
|---|---|---|
| \|S(jω)\|, ω ∈ [0, 0.8] | −10 dB | −16.90 dB |
| \|F(jω)\|, ω ∈ [500, 2000] | −30 dB | −42.64 dB |

Perché è utile: la mappatura usava |S| ≈ 1/|L| e |F| ≈ |L|. Qui si usano le funzioni vere S e F, valutate in 1000 pulsazioni della banda e non in una sola.

**Cosa è esatto e cosa no.** In ogni singola pulsazione il valore |S(jω)| è esatto (è la funzione vera, non un'approssimazione). Ma il massimo è preso su 1000 punti campionati, con passo 0.0008 rad/s per d e 1.5 rad/s per n: **non è una dimostrazione analitica** che il limite sia rispettato in ogni punto dell'intervallo continuo. È una verifica numerica, convincente perché S e F sono funzioni razionali regolari senza poli o zeri vicini all'asse immaginario in quelle bande, e perché il margine è ampio (6.9 dB e 12.6 dB). Una dimostrazione richiederebbe di studiare analiticamente |S(jω)| e |F(jω)| sulla banda, cosa che non abbiamo fatto.

### Domande possibili

- *Perché d si attenua e n anche, se sono lo stesso anello?* Disaccoppiamento frequenziale dei segnali (Parte 6, slide 15–16): d è in bassa frequenza, dove |L| ≫ 1 e |S| è piccolo; n è in alta frequenza, dove |L| ≪ 1 e |F| è piccolo. Vale sempre S + F = 1 (Parte 6, slide 14), quindi non si possono attenuare entrambi alla stessa pulsazione.
- *−16.9 dB cosa significa in pratica?* Un disturbo d di ampiezza D arriva in uscita con ampiezza al più D·10^(−16.9/20) ≈ 0.14·D.

---

## 9. Parti implementative [D]

| Scelta | Motivo |
|---|---|
| `modello;` in testa, niente `clear all; close all; clc` | parametri e G vengono da `modello.m`; lo script è richiamato da `test_lineare.m` e `test_nonlineare.m` |
| `figure(n); clf;` | `main.m` esegue `regolatore.m` due volte: senza `clf` le zone si sovrappongono |
| `exportgraphics` in `report/figs/` | convenzione del repository; nel Lab 1 (slide 22) il professore usa `print` |
| `1j` invece di `j` | evita conflitti se uno script usa `j` come variabile |
| `error(...)` | ferma anche gli script chiamanti |
| `R = RR; L = LL;` | nomi richiesti dal README |
| `findall` + `ylim` sulla figura di G | solo estetica: G sta a −83 dB e le zone verrebbero tagliate |

---

## 10. Domande trasversali

- *Perché la sintesi si fa su L e non direttamente su F?* Perché L = R·G è lineare in R: sul Bode, moltiplicare per R significa sommare moduli in dB e fasi. Con F = L/(1+L) non sarebbe così. Le slide definiscono il loop shaping come "dare forma" a L(jω) (Parte 7b, slide 1); la motivazione scritta qui è una nostra spiegazione, non una frase delle slide.
- *Cosa garantisce che il regolatore funzioni sul sistema vero, non lineare?* In teoria solo vicino all'equilibrio. In pratica lo verifica il punto 5: prova nominale sul non lineare con S% = 14.5% e Ta,5 = 0.200 s.
- *Dove sono le formule esatte, dove le approssimazioni e dove le verifiche numeriche?* Sono tre cose diverse:

  | Tipo | Cosa | Dove |
  |---|---|---|
  | **Formule esatte** | errore a regime (W⋆+D⋆)/(1+µ); M⋆ e φ⋆ da Ge(jωc⋆); formule di inversione per τ e ατ; \|F(jωc)\| = 1/(2 sin(Mf/2)); valore finale W·F(0) | sezioni 3, 5, 2.1 |
  | **Approssimazioni di progetto** | ξ ≈ Mf/100; Ta,5 ≈ 3/(ξωn) con ωn ≈ ωc; \|S\| ≈ 1/\|L\|; \|F\| ≈ \|L\|; vincolo conservativo µ ≥ 6 | sezioni 2 e 3 |
  | **Verifiche numeriche** | ωc e Mf con `margin`; poli con `pole` e `zero`; S% e Ta,5 con `stepinfo`; massimo di \|S\| e \|F\| su 1000 punti; attraversamenti su 20000 punti; simulazioni `lsim` | sezioni 6–8 |

  Le verifiche numeriche usano le funzioni vere (non le approssimazioni di progetto), ma su un numero finito di punti o con la precisione del calcolo: confermano il progetto, non sono dimostrazioni analitiche sull'intero intervallo continuo.
- *Hai usato strumenti di sintesi automatica?* No. La rete è calcolata con le formule di inversione; `margin`, `step`, `stepinfo`, `evalfr`, `lsim` servono solo a verificare.

---

## 11. Riepilogo delle differenze rispetto ai materiali del professore

### 11.1 Differenze teoriche

| Differenza | Nel materiale del professore | Da noi | Perché |
|---|---|---|---|
| Tempo di assestamento | Ta,1 ≈ 4.6/(ξωn), quindi ωc ≥ 460/(Mf⋆T⋆) (Parte 7a, slide 23) | Ta,5 ≈ 3/(ξωn), quindi ωc ≥ 300/(Mf⋆T⋆) | la traccia è al 5%; la formula al 5% è nel Lab 4, slide 20 |
| Margine di fase minimo | max tra 100ξ⋆ e il valore esplicito: nel carrello vince 100ξ⋆ | vince il valore esplicito (60° contro 45.6°) | specifiche diverse, stessa formula |
| Banda del disturbo d | parte da una pulsazione positiva (0.001) | parte da 0 | il punto più critico è ω = 0, perché \|G\| cresce leggermente in banda |
| Polo in alta frequenza | presente (`R_high_frequency`) | assente | n è già attenuato di 42.6 dB e R è già proprio |
| Errore a regime | vincolo conservativo µ ≥ (D+W)/e⋆ = 6 (carrello, riga 95) | progetto con lo stesso vincolo conservativo; verifica con la formula esatta (D+W)/(1+µ), che darebbe µ ≥ 5 | la formula esatta è nella Parte 6, slide 21 |
| Sovraelongazione | stimata da ξ ≈ Mf/100 | stima non accurata (7% contro 17% reali) | lo zero della rete è vicino ai poli: l'ipotesi di poli dominanti non vale (Lab 5, slide 19) |

Nessuna di queste cambia il metodo: sono lo stesso procedimento applicato a specifiche diverse.

### 11.2 Differenze numeriche (verifiche aggiuntive)

Nessuna di queste verifiche serve alla **sintesi**: sono tutte a valle, e togliendole il regolatore resta identico. Si dividono però in due gruppi.

**Gruppo 1 – conferme non necessarie** (né alla sintesi né alla verifica delle specifiche della traccia):

| Verifica | Nel carrello | Da noi |
|---|---|---|
| Scenario A o B | letto dal grafico | anche fase di Ge agli estremi dell'intervallo |
| Ipotesi del criterio di Bode | lette dal grafico | poli di L e conteggio degli attraversamenti |
| Stabilità in anello chiuso | dal margine di fase | anche poli di 1 + L |
| Realizzabilità di R | per costruzione | conteggio di poli e zeri di R |

**Gruppo 2 – necessarie per verificare le specifiche** (non per la sintesi): il progetto usa formule approssimate, quindi ogni specifica va controllata sul risultato.

| Specifica | Nel carrello | Da noi |
|---|---|---|
| 1. Errore a regime | non verificato a parte | (W⋆+D⋆)·\|S(0)\|, formula esatta |
| 2. Margine di fase | `margin(LL)` | uguale, più i valori numerici |
| 3–4. S% e Ta | fasce sul grafico di `step` | uguale, più `stepinfo` per avere i numeri |
| 5–6. Attenuazione di d e n | `lsim` a una sola pulsazione | uguale, più massimo di \|S\| e \|F\| su 1000 punti della banda |

Nel gruppo 2 la verifica in sé è necessaria; il modo in cui la facciamo è in parte quello del carrello [A] e in parte aggiuntivo [C]. Le aggiunte per le specifiche 5–6 sono verifiche numeriche campionate, non dimostrazioni sull'intera banda (sezione 8).

### 11.3 Differenze implementative

| Differenza | Nel carrello | Da noi | Perché |
|---|---|---|---|
| Inizio dello script | `clear all; close all; clc` e parametri | `modello;` | struttura del repository |
| Nomi finali | `RR`, `LL` | anche `R`, `L` | richiesti dal README |
| Figure | `figure(n)` | `figure(n); clf;` | lo script viene eseguito due volte da `main.m` |
| Salvataggio figure | nessuno (Lab 1: `print`) | `exportgraphics` | figure generate dal codice in `report/figs/` |
| Unità immaginaria | `j` | `1j` | evita conflitti con variabili `j` |
| Rete non valida | `fprintf` + `return` | `error(...)` | ferma anche gli script chiamanti |
| Figura di G | solo Bode | Bode con zone e asse allargato | la chiede il template della relazione |
| Stampa dei poli | — | `disp` | comando del Lab 1 |

### 11.4 Spiegazione dei comandi e dei procedimenti aggiuntivi

Sono spiegati assumendo solo quanto visto nel corso.

**Conteggio degli attraversamenti di 0 dB**

```matlab
omega_fine = logspace(-4,6,20000);
mag_LL = squeeze(bode(LL,omega_fine));
n_attraversamenti = sum(abs(diff(sign(mag_LL - 1))) > 0);
```

- `logspace(-4,6,20000)`: 20000 pulsazioni da 10⁻⁴ a 10⁶ rad/s, equispaziate in scala logaritmica (comando elencato nel Lab 1, slide 15). È la stessa scala dell'asse del Bode.
- `bode(LL, omega_fine)` **con un'uscita**: invece di disegnare, restituisce il modulo |L(jω)| in quelle pulsazioni, in scala lineare (non in dB). Nel Lab 5, slide 8, `bode` è presentato per ottenere i diagrammi; negli script del corso che abbiamo analizzato non l'abbiamo trovato usato con un'uscita numerica.
- `squeeze(...)`: `bode` restituisce una tabella a tre dimensioni (1×1×20000); `squeeze` elimina le dimensioni di lunghezza 1 e lascia un normale vettore.
- `mag_LL - 1`: positivo dove |L| > 1 (sopra 0 dB), negativo dove |L| < 1 (sotto 0 dB). Infatti 0 dB corrisponde a modulo 1.
- `sign(...)`: vale +1 dove l'argomento è positivo, −1 dove è negativo.
- `diff(...)`: differenza tra elementi consecutivi. Dove il segno non cambia vale 0; dove cambia vale ±2.
- `abs(...) > 0` e `sum(...)`: conta quante volte il segno cambia, cioè quante volte il modulo attraversa 0 dB.

Risultato: 1. È l'ipotesi 2 del criterio di Bode. I limiti del metodo (intervallo finito, numero finito di punti, tangenze) sono elencati nella sezione 6: è un controllo numerico, non una dimostrazione.

**Poli in anello chiuso**

```matlab
poli_cl = zero(1+LL);
disp(poli_cl);
```

- I poli di S = 1/(1+L) e F = L/(1+L) sono le radici di 1 + L(s) = 0, cioè gli **zeri** della funzione 1 + L (Parte 6, slide 14: il denominatore di tutte le funzioni di sensitività è lo stesso).
- `zero(...)` è il comando del Lab 4, slide 3. Si usa `zero(1+LL)` invece di `pole(FF)` perché `FF = LL/(1+LL)` è calcolata senza semplificazioni e MATLAB vi lascerebbe anche i poli di L, che si cancellano.
- Se tutti hanno parte reale negativa, il sistema retroazionato è asintoticamente stabile.

**Massimo di |S| e |F| in banda**

```matlab
omega_d_banda = linspace(omega_d_min,omega_d_MAX,1000);
mag_SS_d = zeros(size(omega_d_banda));
for ii = 1:length(omega_d_banda)
    mag_SS_d(ii) = abs(evalfr(SS,1j*omega_d_banda(ii)));
end
20*log10(max(mag_SS_d))
```

- `linspace(a,b,1000)`: 1000 valori equispaziati tra a e b, estremi inclusi (Lab 1, slide 15). Così ω = 0 è compreso.
- `evalfr(SS, 1j*omega)`: valore di S(jω) (Lab 5, slide 1); `abs` ne dà il modulo.
- Il ciclo `for` ripete il calcolo per ogni pulsazione (Lab 1, slide 26).
- `max` prende il caso peggiore e `20*log10` lo converte in dB (Lab 1, slide 12).
- La specifica è rispettata se il massimo è sotto −A_d dB. Stesso procedimento per F nella banda di n.

**Fase di Ge agli estremi dell'intervallo**

```matlab
arg_omega_c_min = rad2deg(angle(evalfr(GG_e,1j*omega_c_min)));
```

- Stessi comandi del carrello (riga 159), applicati a ωc,min e ωc,max invece che a ωc⋆.
- Serve a dire con un numero, e non solo dal grafico, che la fase è sotto −120° in tutto l'intervallo.

**Uscite ignorate di `margin`**

```matlab
[~, Mf_e, ~, omega_c_e] = margin(GG_e);
```

- `margin` restituisce quattro valori (Lab 7, slide 2). Il simbolo `~` dice a MATLAB di non salvare quelli che non servono.

**`exportgraphics`**

- Salva una figura su file: `exportgraphics(figure(2), percorso)`. Il formato dipende dall'estensione (qui `.pdf`).
- Sostituisce `print(fig, nome, '-dpdf')` del Lab 1, slide 22. È lo stesso comando usato in `modello.m`.

**`findall` e `ylim` sulla figura di G**

```matlab
assi_G = findall(figure(1),'Type','axes');
ylim(assi_G(end),[-200,50]);
```

- `bode` crea due grafici nella stessa figura (modulo e fase). `findall(..., 'Type','axes')` li restituisce entrambi; l'ultimo dell'elenco è quello del modulo.
- `ylim` (Lab 1, slide 20) ne fissa i limiti verticali. Solo estetica.

**`clf`, `1j`, `error`**

- `clf` cancella il contenuto della figura corrente (usato anche in `carrello_con_retroazione.m`, Parte 3).
- `1j` è l'unità immaginaria scritta come numero (Lab 1, slide 13, dove compare `1i`): a differenza di `j`, non può essere sovrascritta da una variabile.
- `error('...')` stampa il messaggio e interrompe l'esecuzione, anche degli script che hanno richiamato `regolatore.m`.

---

## Cosa non è coperto dal materiale del corso

Per trasparenza, ciò per cui **non** c'è un riferimento negli esempi del professore:

- il conteggio numerico degli attraversamenti di 0 dB (`bode` con uscita, `squeeze`, `sign`, `diff`);
- il calcolo del massimo di |S| e |F| in banda con un ciclo (i comandi `evalfr`, `linspace` e `for` sono del corso, l'uso no);
- `exportgraphics`, `findall`, `error`;
- la formula ωc ≥ 300/(Mf⋆·T⋆): le slide della Parte 7 riportano solo la versione con 460.

Nello zip dei materiali non c'è una "Parte 4" di teoria né una "Parte 8" di teoria; la parte 2a di teoria non è stata analizzata per questa guida (riguarda la modellistica in forma di stato, punti 1–2).
