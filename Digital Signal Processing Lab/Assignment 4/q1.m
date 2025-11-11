% Define input sequences
x1 = [1 2 2 0];   % First input sequence
x2 = [1 2 3 4];   % Second input sequence

% Step 1: Compute DFTs of both sequences
dft_x1 = fft(x1);   % DFT of x1
dft_x2 = fft(x2);   % DFT of x2

% Step 2: Multiply DFTs (property of convolution in frequency domain)
mul = dft_x1 .* dft_x2;

% Step 3: Take IFFT to get circular convolution result
cir_conv_with_dft = ifft(mul);

% Step 4: Direct circular convolution using cconv function
cir_conv_with_cconv = cconv(x1, x2, 4);

% Step 5: Display both results
disp('Circular Convolution using cconv:');
disp(cir_conv_with_cconv);
disp('Circular Convolution using DFT method:');
disp(cir_conv_with_dft);

% Step 6: Compute error between the two results
error_val = cir_conv_with_cconv - cir_conv_with_dft;

% Step 7: Plot results using subplot (only convolution results here)
n = 0:length(x1)-1;  % Index axis

figure;

% Subplot 1: Circular Convolution using cconv
subplot(2,1,1);
stem(n, real(cir_conv_with_cconv), 'b', 'filled', 'LineWidth', 1.5);
xlabel('n');
ylabel('Amplitude');
title('Circular Convolution using cconv');
grid on;

% Subplot 2: Circular Convolution using DFT (FFT+IFFT)
subplot(2,1,2);
stem(n, real(cir_conv_with_dft), 'r--', 'filled', 'LineWidth', 1.5);
xlabel('n');
ylabel('Amplitude');
title('Circular Convolution using DFT method (FFT + IFFT)');
grid on;

% Step 8: Plot error in a separate figure
figure;
stem(n, real(error_val), 'k-', 'LineWidth', 2);
xlabel('n');
ylabel('Error Value');
title('Error (Difference between cconv and DFT method)');
grid on;
