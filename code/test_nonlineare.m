% Punto 5: prove sul modello non lineare (nominale, solo d, tutti i segnali),
% regione di convergenza delle condizioni iniziali, range di ampiezze del riferimento.
% Richiama test_lineare, da cui prende F, i segnali t_p4, d_p4, n_p4 e le risposte
% lineari y_d_p4 e y_p4 per il confronto.
test_lineare;

% parametri per dinamica_nl
p = struct('m', m, 'b', b, 'k', k, 'beta', beta, 'eta', eta, 'v0', v0, 'g', g);

%% Controllo della dinamica non lineare

% nell'equilibrio la derivata dello stato deve essere nulla
dot_x_e = dinamica_nl(xe, ue, p);
fprintf('f(xe,ue) = [%g; %g]\n', dot_x_e);

% confronto con f_modello di modello.m a velocità piccola, media e grande
v_prova = [0.05, 0.2, 1];
for ii = 1:length(v_prova)
    x_prova = [ze + 0.01; v_prova(ii)];
    differenza = norm(dinamica_nl(x_prova, ue, p) - f_modello(x_prova, ue));
    fprintf('v = %.2f m/s: differenza con f_modello = %g\n', v_prova(ii), differenza);
end

%% Simulazione del sistema non lineare (simulatore_nl.slx)

% scostamento della condizione iniziale dall'equilibrio (x0 = xe + dx0)
dx0 = [0; 0];

% disturbi d (sull'uscita) e n (sulla misura) come [t, valore]: nulli
d_in = [0 0; 1 0];
n_in = [0 0; 1 0];

% con riferimento nullo il sistema deve restare nell'equilibrio
W = 0;
out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
fprintf('W = 0: max |y_tilde| = %g m\n', max(abs(out.y_tilde.Data)));

% schema a blocchi per la relazione
print('-ssimulatore_nl', '-dpdf', fullfile(cartella_figure, 'p5_schema_nl.pdf'));

%% Prova nominale: gradino di riferimento senza disturbi

W = 5e-3;
out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
t_nl = out.y_tilde.Time;
y_nl = squeeze(out.y_tilde.Data);

% S% e Ta,5% rispetto al valore finale raggiunto (ultimo campione)
info_nl = stepinfo(y_nl, t_nl, 'SettlingTimeThreshold', 0.05);
fprintf('nominale, non lineare: S%% = %.2f %%, Ta,5%% = %.3f s, e_inf = %g m\n', ...
    info_nl.Overshoot, info_nl.SettlingTime, W - y_nl(end));

figura_nom = figure;
T_simulation = 2;
S_star = 20;
T_star = 0.30;
LV = y_nl(end);

% vincolo sovraelongazione
patch([0,T_simulation,T_simulation,0],[LV*(1+S_star/100),LV*(1+S_star/100),LV*2,LV*2],'r','FaceAlpha',0.3,'EdgeAlpha',0.5);
hold on;

% vincolo tempo di assestamento al 5%
patch([T_star,T_simulation,T_simulation,T_star],[LV*(1-0.05),LV*(1-0.05),0,0],'g','FaceAlpha',0.1,'EdgeAlpha',0.5);
patch([T_star,T_simulation,T_simulation,T_star],[LV*(1+0.05),LV*(1+0.05),LV*2,LV*2],'g','FaceAlpha',0.1,'EdgeAlpha',0.1,'HandleVisibility','off');

plot(t_nl, y_nl, 'b');

% stesso gradino sul sistema linearizzato
[y_lin, t_lin] = step(W*F, T_simulation);
info_lin = stepinfo(y_lin, t_lin, 'SettlingTimeThreshold', 0.05);
fprintf('nominale, lineare:     S%% = %.2f %%, Ta,5%% = %.3f s, e_inf = %g m\n', ...
    info_lin.Overshoot, info_lin.SettlingTime, W - y_lin(end));
plot(t_lin, y_lin, 'r--');
grid on, zoom on;
ylim([0,LV*2]);
xlabel('t [s]');
ylabel('\delta y [m]');
title('Prova nominale: gradino di riferimento W = 5 mm');
legend('Vincolo sovraelongazione', 'Vincolo tempo di assestamento', 'Risposta non lineare', 'Risposta linearizzata');
exportgraphics(figura_nom, fullfile(cartella_figure, 'p5_prova_nominale.pdf'), 'ContentType', 'vector');

%% Prova lenta con il solo disturbo d

% stesso d di test_lineare; d e' lento, basta un passo di 1e-2 s
W = 0;
d_in = [t_p4 d_p4];

out = sim('simulatore_nl', 'StopTime', num2str(t_finale_p4), 'MaxStep', '1e-2');
t_d = out.y_tilde.Time;
y_d = squeeze(out.y_tilde.Data);

% regime: ultimo periodo del disturbo piu' lento (2*pi/0.2 s), come in test_lineare
t_regime = t_finale_p4 - 2*pi/0.2;

% attenuazione di d: ampiezza di delta y a regime rispetto a quella di d
fprintf('solo d: max |d| = %g m, max |delta y| a regime = %g m (non lineare), %g m (lineare)\n', ...
    max(abs(d_p4)), max(abs(y_d(t_d >= t_regime))), max(abs(y_d_p4(t_p4 >= t_regime))));

% nei grafici lunghi si disegna un punto ogni 50 (ind_lungo_p4 di test_lineare)
figura_d = figure;
hold on, grid on, zoom on
plot(t_p4(ind_lungo_p4), d_p4(ind_lungo_p4), 'm');
plot(t_d, y_d, 'b');
plot(t_p4(ind_lungo_p4), y_d_p4(ind_lungo_p4), 'r--');
legend('d(t)', 'non lineare', 'linearizzato');
xlabel('t [s]');
ylabel('\delta y [m]');
title('Prova lenta con il solo disturbo d');
exportgraphics(figura_d, fullfile(cartella_figure, 'p5_prova_lenta.pdf'), 'ContentType', 'vector');

%% Prova con tutti i segnali (w, d, n)

% stessi w, d, n di test_lineare; n e' veloce, serve il passo dt_p4 = 1e-4 s
W = 5e-3;
d_in = [t_p4 d_p4];
n_in = [t_p4 n_p4];

out = sim('simulatore_nl', 'StopTime', num2str(t_finale_p4), 'MaxStep', num2str(dt_p4));
t_tutti = out.y_tilde.Time;
y_tutti = squeeze(out.y_tilde.Data);

% errore a regime: scostamento massimo di delta y da W dopo il transitorio
fprintf('tutti i segnali: max |W - delta y| a regime = %g m (non lineare), %g m (lineare)\n', ...
    max(abs(W - y_tutti(t_tutti >= t_regime))), max(abs(W - y_p4(t_p4 >= t_regime))));

figura_tutti = figure;
hold on, grid on, zoom on
plot(t_tutti(1:50:end), y_tutti(1:50:end), 'b');
plot(t_p4(ind_lungo_p4), y_p4(ind_lungo_p4), 'r--');
legend('non lineare', 'linearizzato', 'Location', 'southeast');
xlabel('t [s]');
ylabel('\delta y [m]');
title('Prova con tutti i segnali (w, d, n)');
exportgraphics(figura_tutti, fullfile(cartella_figure, 'p5_prova_tutti.pdf'), 'ContentType', 'vector');

% per le esplorazioni si torna a d = n = 0
d_in = [0 0; 1 0];
n_in = [0 0; 1 0];
W = 5e-3;

%% Esplorazione delle condizioni iniziali

% con w = 0 si parte da xe + dx0 e si guarda se y_tilde torna a zero
W = 0;
dz0_prova = linspace(-0.3, 0.3, 11);
dv0_prova = linspace(-3, 3, 11);
converge = zeros(length(dz0_prova), length(dv0_prova));

for ii = 1:length(dz0_prova)
    for jj = 1:length(dv0_prova)
        dx0 = [dz0_prova(ii); dv0_prova(jj)];
        out = sim('simulatore_nl', 'StopTime', '3', 'MaxStep', '1e-3');
        t_ic = out.y_tilde.Time;
        y_ic = squeeze(out.y_tilde.Data);
        % convergenza: |y_tilde| <= 1e-4 m nell'ultimo mezzo secondo
        converge(ii,jj) = max(abs(y_ic(t_ic >= 2.5))) <= 1e-4;
    end
end
fprintf('condizioni iniziali: convergono %d su %d\n', sum(converge(:)), numel(converge));

[DV0, DZ0] = meshgrid(dv0_prova, dz0_prova);
figura_ci = figure;
plot(DZ0(converge == 1), DV0(converge == 1), 'go');
hold on;
plot(DZ0(converge == 0), DV0(converge == 0), 'rx');
grid on, zoom on;
xlabel('\delta z_0 [m]');
ylabel('\delta v_0 [m/s]');
title('Condizioni iniziali che convergono all''equilibrio (w = 0)');
exportgraphics(figura_ci, fullfile(cartella_figure, 'p5_condizioni_iniziali.pdf'), 'ContentType', 'vector');

dx0 = [0; 0];

%% Range di ampiezze del riferimento

% gradini di ampiezza crescente: fino a dove valgono S% <= 20% e Ta,5% <= 0.30 s
W_prova = logspace(log10(5e-3), log10(0.5), 15);
S_W = zeros(size(W_prova));
Ta_W = zeros(size(W_prova));

for ii = 1:length(W_prova)
    W = W_prova(ii);
    out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
    info_W = stepinfo(squeeze(out.y_tilde.Data), out.y_tilde.Time, 'SettlingTimeThreshold', 0.05);
    S_W(ii) = info_W.Overshoot;
    Ta_W(ii) = info_W.SettlingTime;
    fprintf('W = %.4f m: S%% = %.2f %%, Ta,5%% = %.3f s\n', W, S_W(ii), Ta_W(ii));
end

figura_W = figure;
subplot(2,1,1);
semilogx(W_prova, S_W, 'b-o');
hold on;
semilogx(W_prova, 20*ones(size(W_prova)), 'r--');
grid on, zoom on;
ylim([0 max([S_W 25])]);
ylabel('S%');
title('Prestazioni al variare dell''ampiezza del gradino');
subplot(2,1,2);
semilogx(W_prova, Ta_W, 'b-o');
hold on;
semilogx(W_prova, 0.30*ones(size(W_prova)), 'r--');
grid on, zoom on;
xlabel('W [m]');
ylabel('T_{a,5%} [s]');
exportgraphics(figura_W, fullfile(cartella_figure, 'p5_range_W.pdf'), 'ContentType', 'vector');

W = 5e-3;

%% Smorzamento non lineare c(v)

% c(v) > b per v ~= 0 (crescita non monotona, per il sin^2, ma quadratica ad
% alte velocità): con gradini più grandi le velocità sono maggiori
% e il sistema non lineare è più smorzato del linearizzato (c(0) = b)
v_c = linspace(-1, 1, 500);
c_v = c_smorzamento(v_c);

figura_c = figure;
plot(v_c, c_v, 'b');
hold on;
plot(v_c, b*ones(size(v_c)), 'r--');
grid on, zoom on;
xlabel('v [m/s]');
ylabel('c(v) [N s/m]');
legend('c(v)', 'b = c(0)');
title('Coefficiente di smorzamento non lineare');
exportgraphics(figura_c, fullfile(cartella_figure, 'p5_smorzamento_c.pdf'), 'ContentType', 'vector');
