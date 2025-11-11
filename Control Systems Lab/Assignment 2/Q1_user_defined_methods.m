% Question 1
%{
    Given transfer function:
    Y(s)/R(s) = K*Wn^2 / (s^2 + 2*ζ*Wn*s + Wn^2)
%}
% Define parameters
Cabc = linspace(0, 1, 100);   % Damping factor ζ for underdamped system (0 < ζ < 1)
Cd = linspace(0.2, 1, 100);       % Damping factor ζ for settling time
Wn = 2;                           % Natural frequency
K = 1;                            % Gain
d = 0.02;                         % 2% tolerance for Ts
figure
% Rise Time (Tr) vs Damping Factor
Tr = zeros(1,100);
for i = 1:100
    Tr(i) = (pi - acos(Cabc(i))) / (Wn * sqrt(1 - Cabc(i)^2));
end
subplot(2,2,1);
plot(Cabc, Tr, 'b', 'LineWidth', 1.5);
title('Rise Time (Tr) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Rise Time Tr (s)');
grid on;

% Peak Time (Tp) vs Damping Factor
Tp = zeros(1,100);
for i = 1:100
    Tp(i) = pi / (Wn * sqrt(1 - Cabc(i)^2));
end
subplot(2,2,2);
plot(Cabc, Tp, 'r', 'LineWidth', 1.5);
title('Peak Time (Tp) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Peak Time Tp (s)');
grid on;

% Overshoot (Mp) vs Damping Factor
Mp = zeros(1,100);
for i = 1:100
    Mp(i) = exp((-pi * Cabc(i)) / sqrt(1 - Cabc(i)^2));
end
subplot(2,2,3);
plot(Cabc, Mp, 'b', 'LineWidth', 1.5);
title('Overshoot (Mp) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Overshoot Mp');
grid on;

% Settling Time (Ts) vs Damping Factor
Ts = zeros(1,100);
for i = 1:100
    Ts(i) = log(1/d) / (Cd(i) * Wn);
end
subplot(2,2,4);
plot(Cd, Ts, 'r', 'LineWidth', 1.5);
title('Settling Time (Ts) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Settling Time Ts (s)');
grid on;

sgtitle('Time Domain Characteristics vs Damping Factor (\zeta) using formulas');