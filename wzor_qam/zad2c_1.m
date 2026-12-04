function error_results = zad2c_1()
% QAM16
% Ma kodować jeden znak ASCII na jeden symbol modulacji

SNR_range = 0:1:35;

tablica = textread('plik.txt', '%s'); % wczytanie słów z pliku
raw = double(cell2mat(tablica))';     % kody ASCII ułożone słowo po słowie
raw = raw(:)';                        % spłaszczenie do wektora wierszowego 1 x n
n = length(raw);                      % całkowita liczba znaków

x = zeros(size(raw));
mask_cyfry = (raw >= '0' & raw <= '9');               % gdzie stoją cyfry
mask_litery = (raw >= 'a' & raw <= 'f');              % dla wielkich liter zmień na 'A' i 'F'
x(mask_cyfry) = raw(mask_cyfry) - double('0');        % 0..9
x(mask_litery) = raw(mask_litery) - double('a') + 10; % 10..15
k = 4;

M = 2 ^ k; % 1 znak -> 1 symbol (QAM 16)

error_results = zeros(1, length(SNR_range));
y = qammod(x, M);

for i = 1:length(SNR_range)
    y_noise = awgn(y, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M);

    error = z - x;
    error_percentage = (nnz(error) / n) * 100;
    error_results(i) = error_percentage;
end