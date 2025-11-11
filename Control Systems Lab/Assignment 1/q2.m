%2q
%{
Given differential equations
x1'=x2
x2'=-x1-x2
%}
% Time span
tspan = [0 10];
% Initial conditions
x0 = [1; 1];
% Solve the system using ode45
[t, x] = ode45(@ode2, tspan, x0);
%2a
% Plot x1 and x2 vs time
figure;
plot(t, x(:,1), 'r--', 'LineWidth', 2); hold on;
plot(t, x(:,2), 'b', 'LineWidth', 2);
xlabel('Time (t)');
ylabel('States x_1 and x_2');
legend('x_1(t)', 'x_2(t)');
title('x_1 and x_2 vs time');
grid on;
%2b
% Plot x2 vs x1
figure;
plot(x(:,1), x(:,2), 'LineWidth', 2);
xlabel('x_1');
ylabel('x_2');
title('Phase Plot: x_2 vs x_1');
grid on;
