xn = input('Enter x[n]: '); % Example: [0.4 0.2 1.1 1.2 0.75]
hn = input('Enter h[n]: '); % Example: [2 3 1 4 2]

% Circular convolution requires specifying the length
N = max(length(xn), length(hn));  
cn = cconv(xn, hn, N);   % circular convolution of length N

figure

subplot(3,1,1);
stem(0:length(xn)-1, xn, 'filled','LineWidth',1.5);
xlabel('n');
ylabel('x[n]');
title('Input signal x[n]');
grid on;

subplot(3,1,2);
stem(0:length(hn)-1, hn, 'filled','LineWidth',1.5);
xlabel('n');
ylabel('h[n]');
title('Impulse response h[n]');
grid on;

subplot(3,1,3);
stem(0:N-1, cn, 'filled','LineWidth',1.5);
xlabel('n');
ylabel('c[n]');
title('Output c[n] (Circular Convolution)');
grid on;

sgtitle('Circular Convolution using cconv() in MATLAB');
