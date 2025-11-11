clc; clear; close all;
%Assignment 2
%q2
% Parameters
N = 11;                     % Period in samples
n = 0:N-1;                  % One period index
% Define the signal x[n]
x = [8*ones(1,5), -8*ones(1,6)];  % [8 8 8 8 8 -8 -8 -8 -8 -8 -8]
% Compute DTFS coefficients a_k
a_k = zeros(1,N);
for k = 0:N-1
    a_k(k+1) = (1/N) * sum( x .* exp(-1j*2*pi*k*n/N) );
end
% Reconstruction over multiple periods
n_total = 0:30;              
x_recon = zeros(size(n_total));

for idx = 1:length(n_total)
    nn = n_total(idx);
    sum_val = 0;
    for k = 0:N-1
        sum_val = sum_val + a_k(k+1) * exp(1j*2*pi*k*nn/N);
    end
    x_recon(idx) = real(sum_val);
end
% Plot
stem(n_total, x_recon, 'bo', 'LineWidth', 1.5);
xlabel('n');
ylabel('x[n]');
title('DTFS Reconstruction of Periodic Signal');
grid on;
% Display coefficients
disp('DTFS Coefficients (a_k):');
disp(a_k);
