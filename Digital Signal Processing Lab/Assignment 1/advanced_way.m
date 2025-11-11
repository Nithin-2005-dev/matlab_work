clc; clear; close all;

% --- Input signal ---
x = [8 8 8 8 8 -8 -8 -8 -8 -8 -8];   % one period
N = length(x);                       % period length

% --- DTFS computation ---
k = 0:N-1;                            % harmonic index
a_k = (1/N) * (x * exp(-1j*2*pi*(0:N-1)'*k/N));  % vectorized DTFS

% --- Reconstruction ---
n_total = 0:30;
x_recon = real(a_k * exp(1j*2*pi*k'*n_total/N));

% --- Plot ---
subplot(2,1,1); stem(k, real(a_k), 'filled'); title('DTFS Coefficients (Real)');
xlabel('k'); ylabel('Re(a_k)'); grid on;
subplot(2,1,2); stem(n_total, x_recon, 'filled'); title('Reconstructed Signal');
xlabel('n'); ylabel('x[n]'); grid on;
