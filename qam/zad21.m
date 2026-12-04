function error_results = zad21()

SNR_range = 1:1:35;

x = readmatrix("input.txt");
x = x(:)';
n = length(x);

% unikalne = unique(x);
% disp(unikalne);

k = 2;
M = 2 ^ k;

error_results = zeros(1, length(SNR_range));
y = qammod(x, M);

for i = 1:length(SNR_range)
    y_noise = awgn(y, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M);

    error = z - x;
    error_percentage = (nnz(error) / n) * 100;
    error_results(i) = error_percentage;
end