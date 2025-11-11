N = input('Enter period: ');
xn = input('Enter x[n]: '); % e.g. [0.4 0.2 1.1 1.2 0.75]
hn = input('Enter h[n]: '); % e.g. [2 3 1 4 2]

% Zero-pad to length N (important if signals shorter than N)
xn = [xn zeros(1, N - length(xn))];
hn = [hn zeros(1, N - length(hn))];

cn = zeros(1, N);

for n = 1:N
    sum_val = 0;
    for k = 1:N
        m = mod(n - k, N) + 1;  % wrap-around for circular indexing
        sum_val = sum_val + xn(k) * hn(m);
    end
    cn(n) = sum_val;
end

figure

subplot(3,1,1);
stem(0:length(xn)-1, xn, 'filled','LineWidth',1.5);
xlabel('n'); ylabel('x[n]');
title('Input signal x[n]');
grid on;

subplot(3,1,2);
stem(0:length(hn)-1, hn, 'filled','LineWidth',1.5);
xlabel('n'); ylabel('h[n]');
title('Impulse response h[n]');
grid on;

subplot(3,1,3);
stem(0:N-1, cn, 'filled','LineWidth',1.5);
xlabel('n'); ylabel('c[n]');
title('Output c[n] (Circular Convolution)');
grid on;

disp('Circular convolution result:');
disp(cn);

sgtitle('Circular Convolution (Manual Implementation)');
