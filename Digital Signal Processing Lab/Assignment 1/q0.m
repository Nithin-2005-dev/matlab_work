clc; clear; close all;

n = -3:1:7;

% unit step
u_t = heaviside(n);
u_t(4) = 1;
subplot(3,2,1);
stem(n, u_t, 'filled', 'LineWidth', 1.5);
ylabel('u(t)');
xlabel('n');
title('unit step signal');

% unit ramp
r_t = n .* u_t;
subplot(3,2,2);
stem(n, r_t, 'filled', 'LineWidth', 1.5);
ylabel('r(t)');
xlabel('n');
title('unit ramp signal');

% unit impulse
d_t = (n == 0);
subplot(3,2,3);
stem(n, d_t, 'filled', 'LineWidth', 1.5);
ylabel('d(t)');
xlabel('n');
title('unit impulse signal');

% exponential wave
e_t = exp(n);
subplot(3,2,4);
stem(n, e_t, 'filled', 'LineWidth', 1.5);
ylabel('e(t)');
xlabel('n');
title('exponential wave');

% sine wave
n = -3:0.5:7;
s_t = sin(n);
subplot(3,2,5);
stem(n, s_t, 'filled', 'LineWidth', 1.5);
ylabel('s(t)');
xlabel('n');
title('sine wave');

% cosine wave
c_t = cos(n);
subplot(3,2,6);
stem(n, c_t, 'filled', 'LineWidth', 1.5);
ylabel('c(t)');
xlabel('n');
title('cosine wave');

sgtitle('GENERATION OF BASIC SIGNALS');
