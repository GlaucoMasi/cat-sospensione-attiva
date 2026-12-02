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

% TODO: prove sul non lineare
