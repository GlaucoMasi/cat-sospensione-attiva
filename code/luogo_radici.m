% Punto opzionale: luogo delle radici del sistema con e senza rete anticipatrice.
regolatore;

%% Specifiche nel piano complesso

% con due poli c.c. dominanti: Ta,5 ~ -ln(0.05)/(xi*omega_n) => Re(s) <= ln(0.05)/T_star
re_max = log(0.05)/T_star;

% S% <= S_star => xi >= xi_star => angolo con il semiasse reale negativo <= arccos(xi_star)
phi_max = acos(xi_star);
fprintf('Zona ammessa: Re(s) <= %.2f, angolo <= %.1f gradi\n', re_max, rad2deg(phi_max));

%% Asintoti del luogo di L (3 poli, 1 zero)

pp = pole(LL);
zz = zero(LL);
x_a = real(sum(pp) - sum(zz))/(length(pp) - length(zz));
fprintf('Asintoti di L: +-90 gradi, x_a = %.2f\n', x_a);

%% Punti di incrocio sull'asse reale: punti stazionari di gamma(x) = -D(x)/N(x)

NN_L = poly(zz);
DD_L = poly(pp);
fprintf('Punti stazionari di gamma(x):\n');
disp(roots(conv(polyder(DD_L),NN_L) - conv(DD_L,polyder(NN_L))));

%% Poli in anello chiuso per k = 1 (regolatore progettato)

poli_e = pole(feedback(GG_e,1));
poli_L = pole(feedback(LL,1));
fprintf('k = 1, solo regolatore statico: poli\n');
disp(poli_e);
fprintf('k = 1, con rete anticipatrice: poli\n');
disp(poli_L);

%% Effetto dello zero sulla sovraelongazione

% stessi poli e stesso guadagno statico di F, senza lo zero della rete
FF_no_zero = minreal(FF)/(1 + tau*s);
info_no_zero = stepinfo(minreal(FF_no_zero), 'SettlingTimeThreshold', 0.05);
fprintf('S%% con lo zero = %.2f, senza lo zero = %.2f\n', info_step.Overshoot, info_no_zero.Overshoot);

%% Grafici

% zona vietata: a destra di re_max oppure fuori dal settore di apertura phi_max
im_plot = 60;
re_plot = -im_plot/tan(phi_max);
Bnd_x = [re_plot; re_max; re_max; re_plot; 20; 20];
Bnd_y = [im_plot; -re_max*tan(phi_max); re_max*tan(phi_max); -im_plot; -im_plot; im_plot];

figura_luogo = figure;

subplot(2,1,1);
hold on;
patch(Bnd_x, Bnd_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
rlocus(GG_e);
plot(real(poli_e), imag(poli_e), 'ks', 'MarkerFaceColor', 'k');
axis([-100 20 -im_plot im_plot]);
xlabel('Re s');
ylabel('Im s');
title('Solo regolatore statico: k G_e(s)');

subplot(2,1,2);
hold on;
patch(Bnd_x, Bnd_y,'r','FaceAlpha',0.2,'EdgeAlpha',0);
rlocus(LL);
plot(real(poli_L), imag(poli_L), 'ks', 'MarkerFaceColor', 'k');
axis([-100 20 -im_plot im_plot]);
xlabel('Re s');
ylabel('Im s');
title('Con rete anticipatrice: k L(s)');

exportgraphics(figura_luogo, fullfile(cartella_figure, 'opz_luogo_radici.pdf'), 'ContentType', 'vector');
