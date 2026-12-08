% Punto opzionale: animazione della sospensione controllata (sistema non lineare).
% Stessa struttura dell'animazione del carrello (laboratorio, Parte 3).
regolatore;

% parametri per dinamica_nl
p = struct('m', m, 'b', b, 'k', k, 'beta', beta, 'eta', eta, 'v0', v0, 'g', g);

%% Simulazione del sistema non lineare (simulatore_nl.slx)

% gradino di riferimento abbastanza ampio da vedersi nel disegno,
% dentro il range in cui il controllore resta efficace (punto 5)
W = 0.1;
dx0 = [0; 0];
d_in = [0 0; 1 0];
n_in = [0 0; 1 0];

out = sim('simulatore_nl', 'StopTime', '2', 'MaxStep', '1e-3');

% campioni equispaziati per l'animazione
TT = (0:0.01:2)';
YY = interp1(out.y_tilde.Time, squeeze(out.y_tilde.Data), TT);
UU = interp1(out.u.Time, squeeze(out.u.Data), TT);

% posizione della massa: z = ze + delta y (con d = 0)
ZZ = ze + YY;

%% plot con animazione

% parametri del disegno
z_base = -0.6;   % quota della base fissa [m]
h_massa = 0.1;   % altezza del blocco della massa [m]
l_massa = 0.3;   % larghezza del blocco della massa [m]
x_molla = -0.08; % ascissa della molla
x_smorz = 0.08;  % ascissa dello smorzatore

% inizializza figura
figure(1);
clf;
min_T = 0;
max_T = max(TT);
min_Y = min([YY; 0]);
max_Y = max([YY; W]);

for i = 1:length(TT)
    figure(1);
    clf;

    % aggiorna figura superiore
    subplot(2,1,1)
    plot(TT(1:i), YY(1:i), 'b');
    hold on;
    plot([min_T max_T], [W W], 'k--');
    axis([min_T max_T (min_Y-0.02) (max_Y+0.03)])
    title(['Evoluzione del sistema al tempo: ', num2str(TT(i), '%.2f'), ' [s]']);
    legend('Uscita \delta y(t)', 'Riferimento W', 'Location', 'southeast')
    grid on; box on;

    % aggiorna figura inferiore
    subplot(2,1,2)
    z_sotto = ZZ(i) - h_massa/2; % quota della faccia inferiore della massa

    % base fissa
    plot([-0.3 0.3], [z_base z_base], 'k', 'LineWidth', 4)
    hold on;

    % molla tra base e massa
    plot(x_molla + [0 0 0.02 -0.02 0.02 -0.02 0.02 -0.02 0 0], ...
        [z_base, z_base+0.05, linspace(z_base+0.1, z_sotto-0.1, 6), z_sotto-0.05, z_sotto], ...
        'r', 'LineWidth', 2)

    % smorzatore: cilindro attaccato alla base, pistone attaccato alla massa
    plot(x_smorz + [0 0], [z_base z_base+0.1], 'k', 'LineWidth', 2)
    plot(x_smorz + [-0.025 -0.025 0.025 0.025], [z_base+0.35 z_base+0.1 z_base+0.1 z_base+0.35], 'k', 'LineWidth', 2)
    plot(x_smorz + [0 0], [z_sotto-0.15 z_sotto], 'k', 'LineWidth', 2)
    plot(x_smorz + [-0.018 0.018], [z_sotto-0.15 z_sotto-0.15], 'k', 'LineWidth', 3)

    % massa
    patch([-l_massa/2 l_massa/2 l_massa/2 -l_massa/2], ...
        ZZ(i) + h_massa/2*[-1 -1 1 1], 'y')

    % riferimento: dove deve arrivare il centro della massa
    plot([-0.3 0.3], [ze+W ze+W], 'k--')

    axis equal
    axis([-0.3 0.3 z_base-0.02 ze+W+0.1])
    title(['Sospensione: u = ', num2str(UU(i), '%.0f'), ' N'])
    ylabel('z [m]')

    % pausa prima del prossimo frame
    pause(0.01);
end

% ultimo frame per la relazione
exportgraphics(figure(1), fullfile(cartella_figure, 'opz_animazione.pdf'), 'ContentType', 'vector');
