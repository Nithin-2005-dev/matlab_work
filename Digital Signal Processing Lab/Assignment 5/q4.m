x = input('Enter the sequence (row vector): ');

% Run recursive FFT
X = myFFT_recursive(x);

% Display results
disp('Recursive FFT result:');
disp(X);

% Plot results
N = length(X);
k = 0:N-1; % frequency bins

figure;

subplot(2,1,1);
stem(k, abs(X), 'filled');
title('Magnitude Spectrum of FFT');
xlabel('Frequency index (k)');
ylabel('|X(k)|');
grid on;

subplot(2,1,2);
stem(k, angle(X), 'filled');
title('Phase Spectrum of FFT');
xlabel('Frequency index (k)');
ylabel('∠X(k) [radians]');
grid on;

% ================= Recursive FFT Function =================
function X = myFFT_recursive(x)
    N = length(x);

    % Base case
    if N == 1
        X = x;
        return;
    end
    if mod(N,2) ~= 0
        error('Length of input must be a power of 2');
    end

    % Recursive calls: split even and odd parts
    X_even = myFFT_recursive(x(1:2:end));
    X_odd  = myFFT_recursive(x(2:2:end));

    % Combine results
    factor = exp(-2j*pi*(0:N/2-1)/N);
    X = [X_even + factor .* X_odd, ...
         X_even - factor .* X_odd];
end
