Nmax = 3000;
fft_time = zeros(1, Nmax);

for n = 1:Nmax
    x = rand(1,n);
    tic;
    fft(x);
    fft_time(n) = toc;
end

n = 1:Nmax;

bar(n, fft_time);
xlabel('N');
ylabel('Time in seconds');
title('FFT Execution Times');

% --- Fit y-axis tightly to data ---
ylim([0 max(fft_time)*1.1]);   % add 10% margin above max
