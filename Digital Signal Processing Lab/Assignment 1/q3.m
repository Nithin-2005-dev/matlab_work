clc; clear;
% index range
n = -6:6;
% given sequence
x = [0 0 0 1 1 1 1 2/3 1/3 0 0 0 0];
% a) Graphical representation
figure;
stem(n, x, 'filled', 'LineWidth', 1.5);      % plot the sequence
title('Graphical Representation of x[n]');
xlabel('n'); ylabel('x[n]');
grid on;
% b) Sequential representation
disp('Sequential Representation:');
disp(x);
% c) Using δ[n], u[n], r[n]
% Using delta
d_t = (n == -3) + (n == -2) + (n == -1) + (n == 0) + (2/3)*(n == 1) + (1/3)*(n == 2);
% Using step
u_t = heaviside(n + 3) - (n/3).*heaviside(n) + ((n - 3)/3).*heaviside(n - 3);
u_t(4) = 1; % Adjusting specific value as in your code
% Using ramp
ramp = @(n) n .* heaviside(n);
r_t = ramp(n + 4) - ramp(n + 3) - (1/3)*ramp(n) + (1/3)*ramp(n - 3);

figure;
subplot(3,1,1);
stem(n, d_t, 'filled', 'LineWidth', 1.5);
title('Using Delta Impulses');
xlabel('n');
ylabel('Amplitude');
grid on;
subplot(3,1,2);
stem(n, u_t, 'filled', 'LineWidth', 1.5);
title('Using Step Functions');
xlabel('n');
ylabel('Amplitude');
grid on;
subplot(3,1,3);
stem(n, r_t, 'filled', 'LineWidth', 1.5);
title('Using Ramp Functions');
xlabel('n');
ylabel('Amplitude');
grid on;
sgtitle('Using δ[n], u[n], r[n]');
