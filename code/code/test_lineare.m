% Punto 4 (A): simulazione del sistema linearizzato con w, d e n.
% Richiede regolatore.m, che a sua volta carica modello.m e parametri.m.
cartella_p4 = fileparts(mfilename('fullpath'));
run(fullfile(cartella_p4, 'regolatore.m'));
if ~exist('G', 'var') || ~exist('R', 'var')
    error('regolatore.m deve definire G e R prima di eseguire il punto 4.');
end

% Funzioni di trasferimento in anello chiuso (retroazione negativa).
L = R*G;
S = feedback(1, L);       % da disturbo di uscita a uscita
F = feedback(L, 1);       % da riferimento a uscita; da rumore a uscita: -F
H_u = feedback(R, G);     % R/(1+R*G), per la forza incrementale
if ~isstable(S) || ~isstable(F) || ~isstable(H_u)
    error('Anello chiuso non stabile: controllare il regolatore prima dei test.');
end

% Il periodo del disturbo piu lento e 2*pi/0.2 = 31.42 s.
% Il rumore piu veloce ha periodo 2*pi/2000 = 0.00314 s.
% 70 s coprono oltre due periodi lenti; dt risolve quello veloce con 31 campioni.
dt_p4 = 1e-4;
t_finale_p4 = 70;
t_p4 = (0:dt_p4:t_finale_p4).';
w_p4 = 5e-3*ones(size(t_p4));
d_p4 = zeros(size(t_p4));
n_p4 = zeros(size(t_p4));
for j_p4 = 1:4
    d_p4 = d_p4 + 2.5e-4*sin(0.2*j_p4*t_p4);
    n_p4 = n_p4 + 5e-5*sin(500*j_p4*t_p4);
end

% Condizioni iniziali incrementali nulle; interpolazione lineare dei segnali.
y_w_p4 = lsim(F, w_p4, t_p4, 'foh');
y_d_p4 = lsim(S, d_p4, t_p4, 'foh');
y_n_p4 = lsim(-F, n_p4, t_p4, 'foh');
y_p4 = y_w_p4 + y_d_p4 + y_n_p4;
e_p4 = w_p4 - y_p4;       % errore di inseguimento, senza sommare n all'uscita
du_p4 = lsim(H_u, w_p4-d_p4-n_p4, t_p4, 'foh');

% Verifiche nominali: si riferiscono al gradino senza d e n, non a y_p4.
info_p4 = stepinfo(F, 'SettlingTimeThreshold', 0.05);
[~, Mf_p4, ~, omega_c_p4] = margin(L);
e_gradini_max_p4 = abs(dcgain(S))*(5e-3 + 1e-3);

% Guadagni ai quattro armonici: valori di regime sinusoidale, non picchi totali.
omega_d_p4 = (0.2*(1:4)).';
omega_n_p4 = (500*(1:4)).';
guadagno_d_p4 = abs(squeeze(freqresp(S, omega_d_p4)));
guadagno_n_p4 = abs(squeeze(freqresp(F, omega_n_p4)));
armonici_p4 = table([repmat("d",4,1); repmat("n",4,1)], ...
    [omega_d_p4; omega_n_p4], ...
    [repmat(2.5e-4,4,1); repmat(5e-5,4,1)], ...
    [2.5e-4*guadagno_d_p4(:); 5e-5*guadagno_n_p4(:)], ...
    -20*log10([guadagno_d_p4(:); guadagno_n_p4(:)]), ...
    'VariableNames', {'Segnale','Omega_rad_s','Ampiezza_ingresso_m', ...
    'Ampiezza_uscita_regime_m','Attenuazione_dB'});

cartella_figure_p4 = fullfile(cartella_p4, '..', 'report', 'figs');
if ~isfolder(cartella_figure_p4)
    mkdir(cartella_figure_p4);
end

% Riduzione dei soli punti disegnati nella vista lunga, non della simulazione.
ind_lungo_p4 = 1:50:numel(t_p4);
ind_inizio_p4 = t_p4 <= 1.5;
ind_zoom_p4 = t_p4 >= t_finale_p4-0.04;

fig_p4 = figure('Color','w','Position',[100 100 900 750]);
tiledlayout(3,1,'TileSpacing','compact');
nexttile;
plot(t_p4(ind_lungo_p4),1e3*w_p4(ind_lungo_p4),'k--', ...
    t_p4(ind_lungo_p4),1e3*y_p4(ind_lungo_p4),'b');
grid on; ylabel('Spostamento [mm]');
legend('w','delta y','Location','best'); title('Risposta con tutti i segnali');
nexttile;
plot(t_p4(ind_inizio_p4),1e3*w_p4(ind_inizio_p4),'k--', ...
    t_p4(ind_inizio_p4),1e3*y_w_p4(ind_inizio_p4),'r', ...
    t_p4(ind_inizio_p4),1e3*y_p4(ind_inizio_p4),'b');
grid on; ylabel('Spostamento [mm]');
legend('w','Solo riferimento','Tutti i segnali','Location','best');
title('Transitorio iniziale');
nexttile;
plot(t_p4(ind_lungo_p4),1e3*e_p4(ind_lungo_p4),'b');
grid on; xlabel('Tempo [s]'); ylabel('Errore [mm]');
title('Errore di inseguimento e = w - delta y');
set(findall(fig_p4,'Type','axes'),'Color','w','XColor','k','YColor','k');
set(findall(fig_p4,'Type','text'),'Color','k');
exportgraphics(fig_p4,fullfile(cartella_figure_p4,'p4_risposta.pdf'), ...
    'ContentType','vector','BackgroundColor','white');

fig_p4 = figure('Color','w','Position',[120 120 900 600]);
tiledlayout(2,1,'TileSpacing','compact');
nexttile;
plot(t_p4(ind_lungo_p4),1e3*d_p4(ind_lungo_p4),'k');
grid on; ylabel('d [mm]'); title('Disturbo additivo in uscita');
nexttile;
plot(t_p4(ind_lungo_p4),1e3*y_d_p4(ind_lungo_p4),'b');
grid on; xlabel('Tempo [s]'); ylabel('Contributo in uscita [mm]');
title('Risposta al solo disturbo: S d');
set(findall(fig_p4,'Type','axes'),'Color','w','XColor','k','YColor','k');
set(findall(fig_p4,'Type','text'),'Color','k');
exportgraphics(fig_p4,fullfile(cartella_figure_p4,'p4_disturbo.pdf'), ...
    'ContentType','vector','BackgroundColor','white');

fig_p4 = figure('Color','w','Position',[140 140 900 600]);
tiledlayout(2,1,'TileSpacing','compact');
nexttile;
plot(t_p4(ind_zoom_p4),1e6*n_p4(ind_zoom_p4),'k');
grid on; ylabel('n [micrometri]'); title('Rumore di misura: zoom finale');
nexttile;
plot(t_p4(ind_zoom_p4),1e6*y_n_p4(ind_zoom_p4),'b');
grid on; xlabel('Tempo [s]'); ylabel('Contributo in uscita [micrometri]');
title('Risposta al solo rumore: -F n');
set(findall(fig_p4,'Type','axes'),'Color','w','XColor','k','YColor','k');
set(findall(fig_p4,'Type','text'),'Color','k');
exportgraphics(fig_p4,fullfile(cartella_figure_p4,'p4_rumore.pdf'), ...
    'ContentType','vector','BackgroundColor','white');

writetable(armonici_p4,fullfile(cartella_figure_p4,'p4_armonici.csv'));
fprintf('\nPUNTO 4 - parametri della simulazione: dt = %.1e s, durata = %.1f s\n', ...
    dt_p4,t_finale_p4);
fprintf('Margine di fase: %.4f gradi; attraversamento: %.4f rad/s\n',Mf_p4,omega_c_p4);
fprintf('Sovraelongazione nominale: %.4f %%\n',info_p4.Overshoot);
fprintf('Tempo di assestamento nominale al 5%%: %.6f s\n',info_p4.SettlingTime);
fprintf('Massimo errore a regime per i gradini W,D ammessi: %.6g m\n',e_gradini_max_p4);
fprintf('Massimo |errore| negli ultimi 31.42 s: %.6g m\n', ...
    max(abs(e_p4(t_p4 >= t_finale_p4-2*pi/0.2))));
fprintf('Massimo |delta u| nella simulazione: %.6g N\n',max(abs(du_p4)));
disp(armonici_p4);
fprintf('Figure e tabella salvate in: %s\n',cartella_figure_p4);
