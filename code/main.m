% Esegue tutto il progetto nell'ordine giusto.
% test_lineare non e' chiamato qui: lo richiama gia' test_nonlineare, che usa
% i suoi risultati per il confronto (chiamarlo anche qui lo eseguirebbe due volte).
clear; close all; clc;
test_nonlineare;
animazione;
