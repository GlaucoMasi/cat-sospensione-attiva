% Punto 4: simulazione del sistema linearizzato con w, d e n.
% Usa FF e SS di regolatore.m. Lascia nel workspace i segnali e le risposte
% per il confronto con il sistema non lineare.
regolatore;

%% Segnali

% 70 s: oltre due periodi dell'armonico più lento di d (31.42 s)
% 1e-4 s: circa 31 campioni per periodo dell'armonico più veloce di n (3.14 ms)
T_finale = 70;
dt = 1e-4;
tt = (0:dt:T_finale)';

ww = WW*ones(size(tt));
dd = zeros(size(tt));
nn = zeros(size(tt));
for ii = 1:4
    dd = dd + 2.5e-4*sin(0.2*ii*tt);
    nn = nn + 5e-5*sin(500*ii*tt);
end

%% Simulazione: contributi di w, d, n e loro somma

yy_w = lsim(FF, ww, tt);
yy_d = lsim(SS, dd, tt);
yy_n = lsim(-FF, nn, tt);
yy   = yy_w + yy_d + yy_n;

% errore di inseguimento e forza di controllo (alle variazioni)
ee = ww - yy;
uu = lsim(RR*SS, ww - dd - nn, tt);

% regime: ultimo periodo dell'armonico più lento di d
regime = tt >= T_finale - 2*pi/0.2;
fprintf('Punto 4: max |e| a regime = %.4e m\n', max(abs(ee(regime))));
fprintf('Punto 4: max |y_d| a regime = %.4e m, max |y_n| a regime = %.4e m\n', ...
    max(abs(yy_d(regime))), max(abs(yy_n(regime))));
fprintf('Punto 4: max |delta u| = %.0f N\n', max(abs(uu)));

%% Attenuazione dei singoli armonici

for ii = 1:4
    mag_S = abs(evalfr(SS, 1j*0.2*ii));
    fprintf('d, omega = %.1f rad/s: ampiezza in uscita %.4e m, attenuazione %.2f dB\n', ...
        0.2*ii, 2.5e-4*mag_S, -20*log10(mag_S));
end
for ii = 1:4
    mag_F = abs(evalfr(FF, 1j*500*ii));
    fprintf('n, omega = %d rad/s: ampiezza in uscita %.4e m, attenuazione %.2f dB\n', ...
        500*ii, 5e-5*mag_F, -20*log10(mag_F));
end

%% Grafici

% nei grafici lunghi si disegna un punto ogni 50
ind_lungo = 1:50:length(tt);

% risposta con tutti i segnali
figura_risposta = figure('Position', [100 100 700 700]);

subplot(3,1,1);
hold on, grid on, zoom on
plot(tt(ind_lungo), ww(ind_lungo), 'k--');
plot(tt(ind_lungo), yy(ind_lungo), 'b');
legend('w(t)', '\delta y(t)', 'Location', 'southeast');
ylabel('[m]');
title('Risposta con tutti i segnali');

subplot(3,1,2);
hold on, grid on, zoom on
transitorio = tt <= 1.5;
plot(tt(transitorio), ww(transitorio), 'k--');
plot(tt(transitorio), yy_w(transitorio), 'r');
plot(tt(transitorio), yy(transitorio), 'b');
legend('w(t)', 'solo riferimento', 'tutti i segnali', 'Location', 'southeast');
ylabel('[m]');
title('Transitorio iniziale');

subplot(3,1,3);
hold on, grid on, zoom on
plot(tt(ind_lungo), ee(ind_lungo), 'b');
xlabel('t [s]');
ylabel('e(t) [m]');
title('Errore di inseguimento');

exportgraphics(figura_risposta, fullfile(cartella_figure, 'p4_risposta.pdf'), 'ContentType', 'vector');

% contributo del disturbo d
figura_disturbo = figure;

subplot(2,1,1);
plot(tt(ind_lungo), dd(ind_lungo), 'm');
grid on, zoom on;
ylabel('d(t) [m]');
title('Disturbo in uscita');

subplot(2,1,2);
plot(tt(ind_lungo), yy_d(ind_lungo), 'b');
grid on, zoom on;
xlabel('t [s]');
ylabel('y_d(t) [m]');
title('Contributo di d(t) all''uscita');

exportgraphics(figura_disturbo, fullfile(cartella_figure, 'p4_disturbo.pdf'), 'ContentType', 'vector');

% contributo del rumore n, negli ultimi 40 ms
figura_rumore = figure;
finale = tt >= T_finale - 0.04;

subplot(2,1,1);
plot(tt(finale), nn(finale), 'm');
grid on, zoom on;
ylabel('n(t) [m]');
title('Disturbo di misura');

subplot(2,1,2);
plot(tt(finale), yy_n(finale), 'b');
grid on, zoom on;
xlabel('t [s]');
ylabel('y_n(t) [m]');
title('Contributo di n(t) all''uscita');

exportgraphics(figura_rumore, fullfile(cartella_figure, 'p4_rumore.pdf'), 'ContentType', 'vector');
