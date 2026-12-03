% Punto 5 (C): prove sul modello non lineare (nominale, solo d, tutti i segnali),
% regione di convergenza delle condizioni iniziali, range di ampiezze del riferimento.
regolatore;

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

% con riferimento nullo il sistema deve restare nell'equilibrio
W = 0;
out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
fprintf('W = 0: max |y_tilde| = %g m\n', max(abs(out.y_tilde.Data)));

% schema a blocchi per la relazione
print('-ssimulatore_nl', '-dpdf', fullfile(cartella_figure, 'p5_schema_nl.pdf'));

% prova nominale: gradino di riferimento di ampiezza W
W = 5e-3;
out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
t_nl = out.y_tilde.Time;
y_nl = squeeze(out.y_tilde.Data);

% S% e Ta,5% rispetto al valore finale raggiunto (ultimo campione)
info_nl = stepinfo(y_nl, t_nl, 'SettlingTimeThreshold', 0.05);
fprintf('non lineare: S%% = %.2f %%, Ta,5%% = %.3f s, e_inf = %g m\n', ...
    info_nl.Overshoot, info_nl.SettlingTime, W - y_nl(end));

figure;
plot(t_nl, y_nl, 'b');
grid on, zoom on;
xlabel('t [s]');
ylabel('y_{tilde} [m]');
title('Risposta al gradino del sistema non lineare');

% con -W la risposta deve essere speculare
W = -5e-3;
out_meno = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
fprintf('simmetria: picco con +W = %g m, con -W = %g m\n', ...
    max(y_nl), -min(out_meno.y_tilde.Data));
W = 5e-3;

% TODO: prove con d e n, confronto con il lineare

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
figure;
plot(DZ0(converge == 1), DV0(converge == 1), 'go');
hold on;
plot(DZ0(converge == 0), DV0(converge == 0), 'rx');
grid on, zoom on;
xlabel('\delta z_0 [m]');
ylabel('\delta v_0 [m/s]');
title('Condizioni iniziali che convergono all''equilibrio (w = 0)');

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

ok_W = (S_W <= 20) & (Ta_W <= 0.30);
if all(ok_W)
    fprintf('specifiche rispettate per tutte le ampiezze provate\n');
elseif ~ok_W(1)
    fprintf('specifiche non rispettate neanche con W = %.4f m\n', W_prova(1));
else
    fprintf('specifiche rispettate fino a W = %.4f m\n', W_prova(find(~ok_W, 1) - 1));
end

figure;
subplot(2,1,1);
semilogx(W_prova, S_W, 'b-o');
hold on;
semilogx(W_prova, 20*ones(size(W_prova)), 'r--');
grid on, zoom on;
ylabel('S%');
title('Prestazioni al variare dell''ampiezza del gradino');
subplot(2,1,2);
semilogx(W_prova, Ta_W, 'b-o');
hold on;
semilogx(W_prova, 0.30*ones(size(W_prova)), 'r--');
grid on, zoom on;
xlabel('W [m]');
ylabel('T_{a,5%} [s]');

W = 5e-3;

%% Smorzamento non lineare c(v)

% c(v) cresce con |v|: con gradini più grandi le velocità sono maggiori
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
