% Punto 3 (B): mappatura delle specifiche, regolatore statico Rs e dinamico Rd.
% Richiede G da modello.m. Deve lasciare nel workspace: R (= Rs*Rd), L (= R*G)
%
% Struttura e notazione seguono progetto_carrello_soluzione.m (laboratorio,
% Parte 8) e le slide Parte 7 (mappatura delle specifiche, loop shaping).
%
% Nei commenti: [A] ripreso dal materiale del corso, [B] adattato alla nostra
% traccia, [C] verifica aggiuntiva non presente negli esempi, [D] scelta
% implementativa (repository, figure, errori, compatibilita' con gli altri script).
%
% SPECIFICHE (traccia, punto 3)
%
% -) Errore a regime |e_inf| <= 1e-3 m in risposta a gradini
%       w(t) = W 1(t) e d(t) = D 1(t) con |W| <= 5e-3 m e |D| <= 1e-3 m
%
% -) M_f >= 60 gradi
%
% -) S% <= 20%
% -) Ta,5 <= 0.30 s
%
% -) Attenuazione di almeno 10dB per d(t)
%       con [omega_d_min, omega_d_MAX] = [0, 0.8]
%
% -) Attenuazione di almeno 30dB per n(t)
%       con [omega_n_min, omega_n_MAX] = [500, 2000]
% [D] il carrello definisce qui parametri, equilibrio e G: nel nostro repository
% li fornisce modello.m. Niente clear/close all: lo script e' richiamato dai test.
modello;

% solo per visualizzazione, pulsazione minima e massima
omega_plot_min = 1e-2;
omega_plot_max = 1e4;

s  = tf('s');
GG = G; % FdT del sistema linearizzato (modello.m), con la notazione del laboratorio

%% Specifiche
% [B] stessi nomi di progetto_carrello_soluzione.m (righe 56-80), valori della traccia

% ampiezze gradini
WW = 5e-3;
DD = 1e-3;

% errore a regime
e_star = 1e-3;

% attenuazione disturbo sull'uscita
A_d = 10;
omega_d_min = 0;
omega_d_MAX = 0.8;

% attenuazione disturbo di misura
A_n = 30;
omega_n_min = 500;
omega_n_MAX = 2000;

% Sovraelongazione massima e tempo d'assestamento al 5%
S_star = 20;
T_star = 0.30;

% Margine di fase
Mf_esp = 60;

%% Mappatura delle specifiche (zone proibite)

% [A] carrello righe 113-115; Parte 7a slide 23 (xi ~ Mf/100)
% Calcolo specifiche S% => Margine di fase
xi_star = abs(log(S_star/100))/sqrt(pi^2 + log(S_star/100)^2);
Mf_min  = max(xi_star*100,Mf_esp);

% Specifiche su d
% [B] la banda parte da 0, che in scala logaritmica non si puo' disegnare:
% la zona parte da omega_plot_min (nel carrello parte da omega_d_min)
Bnd_d_x = [omega_plot_min; omega_d_MAX; omega_d_MAX; omega_plot_min];
Bnd_d_y = [A_d; A_d; -150; -150];

% Specifiche su n
Bnd_n_x = [omega_n_min; omega_n_MAX; omega_n_MAX; omega_n_min];
Bnd_n_y = [-A_n; -A_n; 100; 100];

% Specifiche tempo d'assestamento (minima pulsazione critica)
% [B] il carrello usa 460 (Ta,1 ~ 4.6/(xi*omega_n)); la traccia chiede il 5%:
% Ta,5 ~ 3/(xi*omega_n) (laboratorio Parte 4, slide 20) con xi ~ Mf/100 e
% omega_n ~ omega_c (Parte 7a slide 13 e 23), quindi 300 al posto di 460
omega_Ta_min = 1e-4; % lower bound per il plot
omega_Ta_max = 300/(Mf_min*T_star); % omega_c >= 300/(Mf*T^*)
Bnd_Ta_x = [omega_Ta_min; omega_Ta_max; omega_Ta_max; omega_Ta_min];
Bnd_Ta_y = [0; 0; -150; -150];

% Specifiche sovraelongazione (margine di fase)
omega_c_min = omega_Ta_max;
omega_c_max = omega_n_min;

phi_up  = Mf_min - 180;
phi_low = -270; % lower bound per il plot

Bnd_Mf_x = [omega_c_min; omega_c_max; omega_c_max; omega_c_min];
Bnd_Mf_y = [phi_up; phi_up; phi_low; phi_low];

fprintf('Mappatura: xi_star = %.4f, Mf_min = %.2f gradi\n', xi_star, Mf_min);
fprintf('Mappatura: omega_c in [%.2f, %.0f] rad/s\n', omega_c_min, omega_c_max);

%% Diagramma di Bode di G con specifiche
% [B] nel carrello la figura 1 e' il solo Bode di G; le zone proibite sono
% aggiunte perche' le chiede il template della relazione

figure(1); clf;
hold on;
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
patch(Bnd_n_x, Bnd_n_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
bode(GG,{omega_plot_min,omega_plot_max});
grid on; zoom on;
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);

% [D] G sta attorno a -83 dB: allarghiamo l'asse del modulo per vedere le zone
% (solo estetica della figura, non cambia nessun calcolo)
assi_G = findall(figure(1),'Type','axes');
ylim(assi_G(end),[-200,50]);

exportgraphics(figure(1), fullfile(cartella_figure, 'p3_bode_G_specifiche.pdf'));

%% Regolatore statico - proporzionale senza poli nell'origine
% [A] carrello righe 92-106; Parte 7a slide 22 e 25, Parte 7b slide 3

% valore minimo prescritto per L(0)
mu_s_error = (DD+WW)/e_star;
mu_s_dist  = 10^(A_d/20);

% guadagno minimo del regolatore ottenuto come L(0)/G(0)
G_0 = abs(evalfr(GG,0));
G_omega_d_MAX = abs(evalfr(GG,1j*omega_d_MAX));

RR_s = max(mu_s_error/G_0,mu_s_dist/G_omega_d_MAX);

% Sistema esteso
GG_e = RR_s*GG;

fprintf('Regolatore statico: da errore a regime %.1f, da disturbo d %.1f => RR_s = %.1f\n', ...
    mu_s_error/G_0, mu_s_dist/G_omega_d_MAX, RR_s);
% [C] solo stampa: |G| cresce leggermente in [0, omega_d_MAX], quindi il
% valore piu' conservativo per il disturbo d si ha in omega = 0
fprintf('Regolatore statico: da disturbo d valutato in omega = 0: %.1f\n', mu_s_dist/G_0);

%% Diagrammi di Bode di Ge con specifiche
% [A] carrello righe 109-149 (zone proibite con patch, margin su Ge)

figure(2); clf;
hold on;
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
patch(Bnd_n_x, Bnd_n_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);

% Plot Bode con margini di stabilità
margin(GG_e,{omega_plot_min,omega_plot_max});
grid on; zoom on;
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);

exportgraphics(figure(2), fullfile(cartella_figure, 'p3_bode_Ge_specifiche.pdf'));

% [C] Scenario: nel carrello si legge dal grafico. Qui stampiamo anche la fase
% di Ge agli estremi dell'intervallo ammissibile per omega_c: se resta sotto il
% vincolo siamo nello Scenario B (Parte 7b slide 14). Controllo non indispensabile.
[~, Mf_e, ~, omega_c_e] = margin(GG_e);
arg_omega_c_min = rad2deg(angle(evalfr(GG_e,1j*omega_c_min)));
arg_omega_c_max = rad2deg(angle(evalfr(GG_e,1j*omega_c_max)));
fprintf('Sistema esteso: omega_c = %.2f rad/s, Mf = %.2f gradi\n', omega_c_e, Mf_e);
fprintf('Sistema esteso: arg(Ge) = %.2f gradi in omega_c_min, %.2f gradi in omega_c_max (vincolo: >= %.2f)\n', ...
    arg_omega_c_min, arg_omega_c_max, phi_up);

%% Design del regolatore dinamico

% [A] carrello righe 152-177; formule di inversione Parte 7b slide 22-23
% [B] omega_c_star = 25 scelta nell'intervallo ammissibile; nessun polo in alta
% frequenza (R_high_frequency del carrello) perche' n e' gia' attenuato
% Scenario B: rete anticipatrice con formule di inversione (Parte 7b)
Mf_star = Mf_min+5;
omega_c_star = 25;

mag_omega_c_star = abs(evalfr(GG_e,1j*omega_c_star));
arg_omega_c_star = rad2deg(angle(evalfr(GG_e,1j*omega_c_star)));

M_star = 1/mag_omega_c_star;
phi_star = Mf_star - 180 - arg_omega_c_star;

tau = (M_star - cos(phi_star*pi/180))/(omega_c_star*sin(phi_star*pi/180));
alpha_tau = (cos(phi_star*pi/180) - 1/M_star)/(omega_c_star*sin(phi_star*pi/180));
alpha = alpha_tau / tau;

% [D] il carrello stampa un messaggio e fa return; qui error, cosi' anche gli
% script che richiamano regolatore.m si fermano. Parte 7b slide 18: tau > 0 e 0 < alpha < 1
if tau <= 0 || alpha <= 0 || alpha >= 1
    error('Rete anticipatrice non valida: tau = %g, alpha = %g (servono tau > 0 e 0 < alpha < 1)', tau, alpha);
end

fprintf('Rete anticipatrice: M_star = %.6f, phi_star = %.4f gradi, cos(phi_star) = %.6f, 1/M_star = %.6f\n', ...
    M_star, phi_star, cos(phi_star*pi/180), 1/M_star);
fprintf('Rete anticipatrice: tau = %.8f, alpha_tau = %.8f, alpha = %.6f\n', tau, alpha_tau, alpha);

RR_d = (1 + tau*s)/(1 + alpha * tau*s);

RR = RR_s*RR_d;

LL = RR*GG; % funzione di anello

% [B] stesso grafico del carrello (riga 181), in una figura a parte con le zone
figure(3); clf;
hold on;
patch(Bnd_d_x, Bnd_d_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
patch(Bnd_n_x, Bnd_n_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);
patch(Bnd_Ta_x, Bnd_Ta_y,'b','FaceAlpha',0.2,'EdgeAlpha',0);
margin(LL,{omega_plot_min,omega_plot_max});
grid on; zoom on;
patch(Bnd_Mf_x, Bnd_Mf_y,'g','FaceAlpha',0.2,'EdgeAlpha',0);

exportgraphics(figure(3), fullfile(cartella_figure, 'p3_bode_L_specifiche.pdf'));

%% Check stabilita', attraversamenti e realizzabilita'
% [C] blocco non presente nel carrello: controlli aggiuntivi, non servono al
% progetto. margin con uscite, pole e zero sono comandi del laboratorio
% (Parte 7 slide 2, Parte 4 slide 3).

[Ma_L, Mf_L, omega_pi_L, omega_c_L] = margin(LL);
fprintf('Check L: omega_c = %.4f rad/s, Mf = %.4f gradi (limite %g), Ma = %g\n', ...
    omega_c_L, Mf_L, Mf_esp, Ma_L);

% Verifica aggiuntiva delle due ipotesi del criterio di Bode (Parte 7a slide 7):
% 1) L senza poli a parte reale positiva; 2) un solo attraversamento di 0 dB.
% Negli esempi del corso il punto 2 si legge dal grafico; qui lo contiamo:
% bode con uscita restituisce |L| (non in dB) sulle pulsazioni di omega_fine,
% sign(|L| - 1) vale +1 sopra 0 dB e -1 sotto, diff e' diverso da zero dove
% il segno cambia, cioe' a ogni attraversamento.
omega_fine = logspace(-4,6,20000);
mag_LL = squeeze(bode(LL,omega_fine));
n_attraversamenti = sum(abs(diff(sign(mag_LL - 1))) > 0);
fprintf('Check L: max parte reale dei poli di L = %.4f, attraversamenti di 0 dB = %d, L(0) = %.4f\n', ...
    max(real(pole(LL))), n_attraversamenti, evalfr(LL,0));

% poli in anello chiuso (radici di 1 + L): conferma diretta della stabilita'
poli_cl = zero(1+LL);
fprintf('Check anello chiuso: poli\n');
disp(poli_cl);

% fisica realizzabilita' (Parte 7a slide 31): grado relativo del regolatore (poli - zeri) >= 0
fprintf('Check R: poli = %d, zeri = %d\n', length(pole(RR)), length(zero(RR)));

%% Check prestazioni in anello chiuso
% [A] carrello righe 190-215, con le fasce al 5% invece che all'1% [B]

% Funzione di sensitività complementare
FF = LL/(1+LL);

% Funzione di sensitività
SS = 1/(1+LL);

% [C] errore a regime esatto: e_inf = S(0)*(W - D) (Parte 6 slide 13 e 21),
% caso peggiore con |W| = WW, |D| = DD e segni discordi. Verifica la specifica 1
% senza l'approssimazione usata nel progetto.
e_inf = (WW+DD)*abs(evalfr(SS,0));
fprintf('Check errore a regime: |e_inf| = %.4e m (limite %.1e)\n', e_inf, e_star);

% Risposta al gradino
figure(4); clf;

T_simulation = 2*T_star;
[y_step,t_step] = step(WW*FF, T_simulation);
plot(t_step,y_step,'b');
grid on, zoom on, hold on;

LV = evalfr(WW*FF,0);

% vincolo sovraelongazione
patch([0,T_simulation,T_simulation,0],[LV*(1+S_star/100),LV*(1+S_star/100),LV*2,LV*2],'r','FaceAlpha',0.3,'EdgeAlpha',0.5);

% vincolo tempo di assestamento al 5%
patch([T_star,T_simulation,T_simulation,T_star],[LV*(1-0.05),LV*(1-0.05),0,0],'g','FaceAlpha',0.1,'EdgeAlpha',0.5);
patch([T_star,T_simulation,T_simulation,T_star],[LV*(1+0.05),LV*(1+0.05),LV*2,LV*2],'g','FaceAlpha',0.1,'EdgeAlpha',0.1);

ylim([0,LV*2]);

Legend_step = ["Risposta al gradino"; "Vincolo sovraelongazione"; "Vincolo tempo di assestamento"];
legend(Legend_step);
xlabel('t [s]');
ylabel('\delta y(t) [m]');
title('Risposta al gradino w(t) = W 1(t)');

exportgraphics(figure(4), fullfile(cartella_figure, 'p3_gradino.pdf'));

% [C] il carrello verifica S% e Ta solo graficamente; qui li misuriamo con
% stepinfo e la soglia del 5% (comando del laboratorio Parte 4, slide 5-6)
info_step = stepinfo(WW*FF, 'SettlingTimeThreshold', 0.05);
fprintf('Check gradino: S%% = %.3f (limite %g), Ta,5 = %.4f s (limite %.2f)\n', ...
    info_step.Overshoot, S_star, info_step.SettlingTime, T_star);

%% Check disturbo in uscita

% [C] |S(j omega)| su tutta la banda di d: verifica la specifica 5 sulla S vera
% e non sull'approssimazione |S| ~ 1/|L| (evalfr: laboratorio Parte 5 slide 1)
omega_d_banda = linspace(omega_d_min,omega_d_MAX,1000);
mag_SS_d = zeros(size(omega_d_banda));
for ii = 1:length(omega_d_banda)
    mag_SS_d(ii) = abs(evalfr(SS,1j*omega_d_banda(ii)));
end
fprintf('Check d: max |S| in banda = %.3f dB (limite %g dB)\n', 20*log10(max(mag_SS_d)), -A_d);

figure(5); clf;

% [A] carrello righe 217-232
% Simulazione disturbo in uscita a pulsazione omega_d_MAX
omega_d = omega_d_MAX;
tt = 0:1e-2:50;
dd = DD*cos(omega_d*tt);
y_d = lsim(SS,dd,tt);
hold on, grid on, zoom on
plot(tt,dd,'m')
plot(tt,y_d,'b')
grid on
legend('d(t)','y_d(t)')
xlabel('t [s]');
ylabel('[m]');
title(sprintf('Disturbo in uscita a \\omega = %g rad/s', omega_d));

%% Check disturbo di misura

% [C] |F(j omega)| su tutta la banda di n: verifica la specifica 6 sulla F vera
% e non sull'approssimazione |F| ~ |L|
omega_n_banda = linspace(omega_n_min,omega_n_MAX,1000);
mag_FF_n = zeros(size(omega_n_banda));
for ii = 1:length(omega_n_banda)
    mag_FF_n(ii) = abs(evalfr(FF,1j*omega_n_banda(ii)));
end
fprintf('Check n: max |F| in banda = %.3f dB (limite %g dB)\n', 20*log10(max(mag_FF_n)), -A_n);

figure(6); clf;

% [A] carrello righe 234-250
% Simulazione disturbo di misura a pulsazione omega_n_min
omega_n = omega_n_min;
NN      = 1e-3; % ampiezza di prova
tt = 0:1e-5:0.1;
nn = NN*cos(omega_n*tt);
y_n = lsim(-FF,nn,tt);
hold on, grid on, zoom on
plot(tt,nn,'m')
plot(tt,y_n,'b')
grid on
legend('n(t)','y_n(t)')
xlabel('t [s]');
ylabel('[m]');
title(sprintf('Disturbo di misura a \\omega = %g rad/s', omega_n));

%% Uscite per gli altri script
% [D] nomi richiesti dal README del repository (file di competenza)

R = RR;
L = LL;
