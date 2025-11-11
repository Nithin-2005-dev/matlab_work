xn = input('Enter x[n]: ');   % Example: [0.4 0.2 1.1 1.2 0.75]
hn = input('Enter h[n]: ');   % Example: [2 3 1 4 2]

Lx = length(xn);
Lh = length(hn);
N = Lx + Lh - 1;

% Zero-padding for easier computation
xn = [xn zeros(1, N - Lx)];
hn = [hn zeros(1, N - Lh)];

cn = zeros(1, N); % result initialization

for n = 1:N
    for k = 1:Lx
        if (n-k+1 > 0 && n-k+1 <= Lh)
            cn(n) = cn(n) + xn(k) * hn(n-k+1);
        end
    end
end

% Plotting
figure
subplot(3,1,1);
stem(0:Lx-1, xn(1:Lx), 'filled','LineWidth',1.5);
xlabel('n'); ylabel('x[n]');
title('Input signal x[n]');
grid on;

subplot(3,1,2);
stem(0:Lh-1, hn(1:Lh), 'filled','LineWidth',1.5);
xlabel('n'); ylabel('h[n]');
title('Impulse response h[n]');
grid on;

subplot(3,1,3);
stem(0:N-1, cn, 'filled','LineWidth',1.5);
xlabel('n'); ylabel('y[n]');
title('Output y[n] = Linear Convolution of x[n] and h[n]');
grid on;

disp('Linear Convolution Result:');
disp(cn);

sgtitle('Linear Convolution (Manual Implementation)');
