function error_results = zad23()

SNR_range = 1:1:35;

x = readmatrix("input.txt");
x = x(:)';
n = length(x);

k = 2;
M = 2 ^ (4 * k);
mask_k = 2 ^ k - 1;

error_results = zeros(1, length(SNR_range));

result = bitshift(x(1:4:end), 3 * k) + bitshift(x(2:4:end), 2 * k) + bitshift(x(3:4:end), k) + x(4:4:end);
y = qammod(result, M);

for i = 1:length(SNR_range)
    y_noise = awgn(y, SNR_range(i), 'measured');
    z = qamdemod(y_noise, M);

    z_unpacked = zeros(1, n);
    z_unpacked(1:4:end) = bitshift(z, -3 * k);
    z_unpacked(2:4:end) = bitand(bitshift(z, -2 * k), mask_k);
    z_unpacked(3:4:end) = bitand(bitshift(z, -k), mask_k);
    z_unpacked(4:4:end) = bitand(z, mask_k);

    error = z_unpacked - x;
    error_percentage = (nnz(error) / n) * 100;
    error_results(i) = error_percentage;
end