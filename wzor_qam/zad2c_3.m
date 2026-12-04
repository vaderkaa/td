function error_results = zad2c_3()
% QAM 256
% Ma kodować dwa znaki ASCII na jeden symbol modulacji

SNR_range = 0:1:35;

tablica = textread('plik.txt', '%s');      % wczytanie słów z pliku
raw = double(cell2mat(tablica))';          % kody ASCII ułożone słowo po słowie
raw = raw(:)';                             % spłaszczenie do wektora wierszowego 1 x n
n = length(raw);                           % całkowita liczba znaków

x = zeros(size(raw));
mask_cyfry = (raw >= '0' & raw <= '9');               % gdzie stoją cyfry
mask_litery = (raw >= 'a' & raw <= 'f');              % dla wielkich liter zmień na 'A' i 'F'
x(mask_cyfry) = raw(mask_cyfry) - double('0');        % 0..9
x(mask_litery) = raw(mask_litery) - double('a') + 10; % 10..15

k = 4;             % liczba bitów na 1 znak
M = 2 ^ (2 * k);   % 2 znaki -> 1 symbol (QAM 256)
mask_k = 2 ^ k - 1;  % maska z 4 jedynkami (15)

error_results = zeros(1, length(SNR_range));

% Pakowanie: dwa 4-bitowe znaki w jeden 8-bitowy symbol
result = bitshift(x(1:2:end), k) + x(2:2:end);

y = qammod(result, M);

for i = 1:length(SNR_range)
    y_noise = awgn(y, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M);

    % Rozpakowanie: podział każdego symbolu z powrotem na dwa znaki
    z_unpacked = zeros(1, n);
    z_unpacked(1:2:end) = bitshift(z, -k);
    z_unpacked(2:2:end) = bitand(z, mask_k);

    error = z_unpacked - x;
    error_percentage = (nnz(error) / n) * 100;
    error_results(i) = error_percentage;
end