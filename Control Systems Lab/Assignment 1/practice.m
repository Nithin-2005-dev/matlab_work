%dsolve command
syms t y(t)
eq1=diff(y)==y^2;
sol1=dsolve(eq1);
disp(sol1);
%%
eq2=diff(y)==y^2+1;
sol2=dsolve(eq2);
disp(sol2);
%%
syms x y(x)
eq=diff(y,x,2)+y==0;
sol=dsolve(eq,y(0)==0,y(2*pi)==0);
disp(sol);
%%
%ode45
  wn = 2; z = 0.1;
  u = @(t) 2*sin(2*t);
  f = @(t,x)[...
        x(2); ...
       -2*z*wn*x(2) - wn^2*x(1) + u(t)];

  tspan = [0 10];
  x0 = [0; 2];
  [T,X] = ode45(f, tspan, x0);

  Y = X(:,1);
  U = arrayfun(u, T);

  plot(T,Y,'b-','LineWidth',1.5), hold on
  plot(T,U,'r--','LineWidth',1)
  xlabel('Time (s)'), ylabel('Amplitude')
  legend('y(t)','u(t)'), grid on
%%
% Define the system of ODEs
% x1' = x2
% x2' = -x1 - x2
odefun = @(t, x) [x(2); -x(1) - x(2)];

% Time span and initial condition
tspan = [0 10];
y0 = [1; 1];

% Solve using ode45
[t, x] = ode45(odefun, tspan, y0);

% Plot x1(t) and x2(t) vs time
figure;
plot(t, x(:,1), 'b-', 'LineWidth', 2); hold on;
plot(t, x(:,2), 'r--', 'LineWidth', 2);
xlabel('Time (s)', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
ylabel('States', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
legend('x_1(t)', 'x_2(t)');
title('States vs Time', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
grid on;

% Phase-plane plot: x1 vs x2
figure;
plot(x(:,1), x(:,2), 'k-', 'LineWidth', 2);
xlabel('x_1', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
title('Phase Plane: x_1 vs x_2', 'FontSize', 16, 'FontName', 'Arial', 'FontWeight', 'bold');
grid on;