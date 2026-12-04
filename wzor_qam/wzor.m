clear; clc; close all;

%% =========================================================================
%  KROK 1: WCZYTANIE PLIKU I SPRAWDZENIE ZNAKÓW
%  =========================================================================
tablica = textread('plik.txt', '%s');      % wczytanie słów z pliku
raw = double(cell2mat(tablica))';          % kody ASCII ułożone słowo po słowie
raw = raw(:)';                             % spłaszczenie do wektora wierszowego 1 x n
n = length(raw);                           % całkowita liczba znaków

% Podgląd w konsoli, jakie znaki są w pliku (odkomentuj na starcie labów):
% unikalne = unique(raw);
% disp(['Unikalne znaki: ', char(unikalne)]);
% disp(['Liczba unikalnych znakow: ', num2str(length(unikalne))]);


%% =========================================================================
%  KROK 2: MAPOWANIE KODÓW ASCII NA LICZBY Z ZAKRESU <0 ; 2^k - 1>
%  Wybierz (odkomentuj) TYLKO JEDEN z poniższych przypadków (A, B, C lub D)!
%  =========================================================================

% --- PRZYPADEK A: Jeden ciągły przedział ASCII ---
% Np. cyfry '0'-'7' (Lab 2a -> zakres <0;7>, k = 3 bity)
% Np. tylko małe litery 'a'-'z' (zakres <0;25>, k = 5 bitów)
x = raw - min(raw);
k = 3; % <--- USTAW LICZBĘ BITÓW NA ZNAK


% --- PRZYPADEK B: Znaki szesnastkowe HEX ('0'-'9' oraz 'a'-'f' / 'A'-'F') ---
% Zakres <0;15>, k = 4 bity (pasuje do przykładowego pliku treningowego)
% x = zeros(size(raw));
% mask_cyfry = (raw >= '0' & raw <= '9');
% mask_litery = (raw >= 'a' & raw <= 'f'); % dla wielkich liter zmień na 'A' i 'F'
% x(mask_cyfry) = raw(mask_cyfry) - double('0');        % 0..9
% x(mask_litery) = raw(mask_litery) - double('a') + 10; % 10..15
% k = 4;


% --- PRZYPADEK C: Wielkie i małe litery ('A'-'Z' oraz 'a'-'z') ---
% Zakres <0;51>, mieści się w <0;63>, k = 6 bitów (jak w Lab 2b)
% x = zeros(size(raw));
% mask_duze = (raw >= 'A' & raw <= 'Z');
% mask_male = (raw >= 'a' & raw <= 'z');
% x(mask_duze) = raw(mask_duze) - double('A');      % 0..25
% x(mask_male) = raw(mask_male) - double('a') + 26; % 26..51
% k = 6;


% --- PRZYPADEK D: Uniwersalny automat (gdyby trafił się nietypowy zestaw znaków) ---
% [unikalne, ~, idx] = unique(raw);
% x = (idx - 1)';
% k = ceil(log2(length(unikalne)));


%% =========================================================================
%  KROK 3: PARAMETRY SYMULACJI (DOSTOSUJ DO TREŚCI ZADANIA)
%  =========================================================================
SNR_range = 0:2:50; % zakres SNR [dB]
m = 3;              % na ile symboli dzielimy 1 znak w Podzadaniu 2

M1 = 2^k;           % Podzadanie 1: 1 znak -> 1 symbol
b = k / m;          % liczba bitów na 1 symbol w Podzadaniu 2
M2 = 2^b;           % Podzadanie 2: 1 znak -> m symboli
M3 = 2^(2*k);       % Podzadanie 3: 2 znaki -> 1 symbol

error_results_1 = zeros(1, length(SNR_range));
error_results_2 = zeros(1, length(SNR_range));
error_results_3 = zeros(1, length(SNR_range));


%% =========================================================================
%  PODZADANIE 1: 1 ZNAK ASCII -> 1 SYMBOL MODULACJI (M1 = 2^k)
%  =========================================================================
y1 = qammod(x, M1);

for i = 1:length(SNR_range)
    y_noise = awgn(y1, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M1);

    error = z - x;
    error_percentage = (nnz(error)/n) * 100;
    error_results_1(i) = error_percentage;
end


%% =========================================================================
%  PODZADANIE 2: 1 ZNAK ASCII -> m SYMBOLI MODULACJI (M2 = 2^(k/m))
%  =========================================================================
mask_b = 2^b - 1;
result2 = zeros(1, m * n);

for j = 1:m
    przesuniecie = (m - j) * b;
    result2(j:m:end) = bitand(bitshift(x, -przesuniecie), mask_b);
end

y2 = qammod(result2, M2);

for i = 1:length(SNR_range)
    y_noise = awgn(y2, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M2);

    z_unpacked = zeros(1, n);
    for j = 1:m
        przesuniecie = (m - j) * b;
        z_unpacked = z_unpacked + bitshift(z(j:m:end), przesuniecie);
    end

    error = z_unpacked - x;
    error_percentage = (nnz(error)/n) * 100;
    error_results_2(i) = error_percentage;
end


%% =========================================================================
%  PODZADANIE 3: 2 ZNAKI ASCII -> 1 SYMBOL MODULACJI (M3 = 2^(2k))
%  =========================================================================
mask_k = 2^k - 1;
result3 = bitshift(x(1:2:end), k) + x(2:2:end);

y3 = qammod(result3, M3);

for i = 1:length(SNR_range)
    y_noise = awgn(y3, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M3);

    z_unpacked = zeros(1, n);
    z_unpacked(1:2:end) = bitshift(z, -k);
    z_unpacked(2:2:end) = bitand(z, mask_k);

    error = z_unpacked - x;
    error_percentage = (nnz(error)/n) * 100;
    error_results_3(i) = error_percentage;
end


%% =========================================================================
%  KROK 4: WYKRES ZBIORCZY DLA WSZYSTKICH TRZECH MODULACJI
%  =========================================================================
figure;
plot(SNR_range, error_results_1, 'r-o', 'LineWidth', 1.5); hold on;
plot(SNR_range, error_results_2, 'g-s', 'LineWidth', 1.5);
plot(SNR_range, error_results_3, 'b-^', 'LineWidth', 1.5);
hold off;

grid on;
xlim([min(SNR_range), max(SNR_range)]);
ylim([0, 100]);
xlabel("SNR [dB]");
ylabel("STOPA BLEDU [%]");
title("Porównanie stopy błędów dla różnych modulacji QAM");
legend( ...
    sprintf('1 znak -> 1 symbol (QAM %d)', M1), ...
    sprintf('1 znak -> %d symbole (QAM %d)', m, M2), ...
    sprintf('2 znaki -> 1 symbol (QAM %d)', M3));