error_results_1 = zad21();
error_results_2 = zad22();
error_results_3 = zad23();

SNR_range = 1:1:35;

figure;
plot(SNR_range, error_results_1, 'g-s');
hold on;
plot(SNR_range, error_results_2, 'r-o');
plot(SNR_range, error_results_3, 'b-^');
hold off;

grid();
xlim([1, 35]);
ylim([0, 100]);
xlabel("SNR [dB]");
ylabel("STOPA BLEDU [%]");
title("Porownanie sredniej stopy bledow dla QAM 4, QAM 16 i QAM 256");
legend("QAM 4 (1 cyfra -> 1 symbol)", "QAM 16 (2 cyfry -> 1 symbol)", "QAM 256 (4 cyfry -> 1 symbol)");