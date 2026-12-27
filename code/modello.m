% Punti 1-2: forma di stato, equilibrio, linearizzazione e G(s).
parametri;

% cartella in cui tutti gli script salvano le figure della relazione
cartella_figure = fullfile(fileparts(mfilename('fullpath')), '..', 'report', 'figs');

% figure sempre in tema chiaro, anche se MATLAB usa quello scuro (esiste da R2025a)
if ~isMATLABReleaseOlderThan('R2025a')
    impostazioni = settings;
    impostazioni.matlab.appearance.figure.GraphicsTheme.TemporaryValue = 'light';
end

%% Forma di stato: x = [z; v], ingresso u [N], uscita y = z [m]

c_smorzamento = @(v) b + beta*(v/v0).^2 + beta*eta*sin(eta*v/v0).^2;
f_modello = @(x,u) [x(2); -g - (k/m)*x(1) - c_smorzamento(x(2))*x(2)/m + u/m];

%% Coppia di equilibrio

xe = [ze; 0];
ue = m*g + k*ze;
ye = ze;

%% Sistema linearizzato

A = [0, 1; -k/m, -b/m];
B = [0; 1/m];
C = [1, 0];
D = 0;

%% Funzione di trasferimento da delta u a delta y

s = tf('s');
G = 1/(m*s^2 + b*s + k);

%% Diagramma di Bode

figure(1); clf;
bode(G,{1e-2,1e4});
grid on, zoom on;

exportgraphics(figure(1), fullfile(cartella_figure, 'p2_bode_G.pdf'));
