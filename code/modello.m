% Punti 1-2 (A): forma di stato, equilibrio, linearizzazione e G(s).
run(fullfile(fileparts(mfilename('fullpath')), 'parametri.m'));

% Stato x = [z; v], ingresso u [N], uscita y = z [m].
c_smorzamento = @(v) b + beta*(v/v0).^2 + beta*eta*sin(eta*v/v0).^2;
f_modello = @(x,u) [x(2); -g - (k/m)*x(1) - c_smorzamento(x(2))*x(2)/m + u/m];
h_modello = @(x,u) x(1);

% Equilibrio: ve = 0, ue = m*g + k*ze.
xe = [ze; 0];
ue = m*g + k*ze;
ye = h_modello(xe, ue);

% Jacobiani nell'equilibrio
A = [0, 1; -k/m, -b/m];
B = [0; 1/m];
C = [1, 0];
D = 0;

% FdT da delta U a delta Y
G = tf(1, [m, b, k]);

% Diagramma di Bode di G e salvataggio per la relazione.
cartella_modello = fileparts(mfilename('fullpath'));
cartella_figure = fullfile(cartella_modello, '..', 'report', 'figs');
if ~isfolder(cartella_figure)
    mkdir(cartella_figure);
end
percorso_bode = fullfile(cartella_figure, 'p2_bode_G.pdf');
omega_bode = logspace(-2, 4, 1000);
[modulo_G, fase_G] = bode(G, omega_bode);
figura_bode = figure('Visible', 'off', 'Color', 'w', ...
    'Position', [100, 100, 850, 600]);
tiledlayout(figura_bode, 2, 1, 'TileSpacing', 'compact');
nexttile;
semilogx(omega_bode, 20*log10(squeeze(modulo_G)), 'LineWidth', 1.3);
grid on;
ylabel('Modulo [dB, rif. 1 m/N]');
title('Diagramma di Bode di G(s)');
nexttile;
semilogx(omega_bode, squeeze(fase_G), 'LineWidth', 1.3);
grid on;
xlabel('Pulsazione [rad/s]');
ylabel('Fase [gradi]');
% Colori leggibili anche con MATLAB in tema scuro.
set(findall(figura_bode, 'Type', 'axes'), 'Color', 'w', ...
    'XColor', 'k', 'YColor', 'k', 'GridColor', [0.65, 0.65, 0.65]);
set(findall(figura_bode, 'Type', 'text'), 'Color', 'k');
exportgraphics(figura_bode, percorso_bode, 'ContentType', 'vector', ...
    'BackgroundColor', 'white');
close(figura_bode);
