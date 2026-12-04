function error_results = zad2c_2()
% QAM4
% Ma kodować jeden znak ASCII na dwa symbole modulacji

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
m = 2;             % na ile symboli dzielimy 1 znak
b = k / m;         % liczba bitów na 1 symbol (2 bity)
M = 2 ^ b;         % 1 znak -> 2 symbole (QAM 4)

error_results = zeros(1, length(SNR_range));

mask_b = 2 ^ b - 1;       % maska z 2 jedynkami na dwóch najmłodszych bitach (3)
result = zeros(1, m * n); % n znaków, każdy rozbijamy na 2 symbole

% Pakowanie: rozbicie każdego 4-bitowego znaku na dwa 2-bitowe symbole
for j = 1:m
    przesuniecie = (m - j) * b;
    result(j:m:end) = bitand(bitshift(x, -przesuniecie), mask_b);
end

y = qammod(result, M);

for i = 1:length(SNR_range)
    y_noise = awgn(y, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M);

    % Rozpakowanie: sklejenie dwóch 2-bitowych symboli z powrotem w jeden znak
    z_unpacked = zeros(1, n);
    for j = 1:m
        przesuniecie = (m - j) * b;
        z_unpacked = z_unpacked + bitshift(z(j:m:end), przesuniecie);
    end

    error = z_unpacked - x;
    error_percentage = (nnz(error) / n) * 100;
    error_results(i) = error_percentage;
end