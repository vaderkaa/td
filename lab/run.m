clear; clc; close all;

% Wywołanie funkcji dla poszczególnych podzadań
error_results_1 = zad2c_1(); % QAM 16 (1 znak -> 1 symbol)
error_results_2 = zad2c_2(); % QAM 4  (1 znak -> 2 symbole)
error_results_3 = zad2c_3(); % QAM 256 (2 znaki -> 1 symbol)

SNR_range = 0:1:35;

% Rysowanie wszystkich wykresów w jednym oknie
figure;
plot(SNR_range, error_results_1, 'r-o');
hold on;
plot(SNR_range, error_results_2, 'g-s');
plot(SNR_range, error_results_3, 'b-^');
hold off;

grid();
xlim([0, 35]);
ylim([0, 100]);
xlabel("SNR [dB]");
ylabel("STOPA BLEDU [%]");
title("Porownanie stopy bledow dla QAM 16, QAM 4 i QAM 256");
legend("QAM 16 (1 znak -> 1 symbol)", "QAM 4 (1 znak -> 2 symbole)", "QAM 256 (2 znaki -> 1 symbol)");