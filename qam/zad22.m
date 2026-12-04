function error_results = zad22()

SNR_range = 1:1:35;

x = readmatrix("input.txt");
x = x(:)';
n = length(x);

k = 2;
M = 2 ^ (2 * k);
mask_k = 2 ^ k - 1;

error_results = zeros(1, length(SNR_range));

result = bitshift(x(1:2:end), k) + x(2:2:end);
y = qammod(result, M);

for i = 1:length(SNR_range)
    y_noise = awgn(y, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M);

    z_unpacked = zeros(1, n);
    z_unpacked(1:2:end) = bitshift(z, -k);
    z_unpacked(2:2:end) = bitand(z, mask_k);

    error = z_unpacked - x;
    error_percentage = (nnz(error) / n) * 100;
    error_results(i) = error_percentage;
end