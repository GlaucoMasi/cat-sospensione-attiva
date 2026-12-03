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

% con riferimento nullo il sistema deve restare nell'equilibrio
W = 0;
out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');
fprintf('W = 0: max |y_tilde| = %g m\n', max(abs(out.y_tilde.Data)));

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
