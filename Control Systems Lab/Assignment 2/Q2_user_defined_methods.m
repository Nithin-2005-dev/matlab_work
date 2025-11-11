% Question 2
%{
    Given transfer function:
    Y(s)/R(s) = K*Wn^2 / (s^2 + 2*ζ*Wn*s + Wn^2)
%}
% Define parameters
C = 0.5;   % Damping factor ζ for underdamped system (0 < ζ < 1)
Wn = linspace(2,8,100);           % Natural frequency
K = 1;                            % Gain
d = 0.02;                         % 2% tolerance for Ts
figure
% Rise Time (Tr) vs natural frequency(Wn)
Tr = zeros(1,100);
for i = 1:100
    Tr(i) = (pi - acos(C)) / (Wn(i) * sqrt(1 - C^2));
end
subplot(2,2,1);
plot(Wn, Tr, 'b', 'LineWidth', 1.5);
title('Rise Time (Tr) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Rise Time Tr (s)');
grid on;

% Peak Time (Tp) vs natural frequency(Wn)
Tp = zeros(1,100);
for i = 1:100
    Tp(i) = pi / (Wn(i) * sqrt(1 - C^2));
end
subplot(2,2,2);
plot(Wn, Tp, 'r', 'LineWidth', 1.5);
title('Peak Time (Tp) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Peak Time Tp (s)');
grid on;

% Overshoot (Mp) vs natural frequency(Wn)
Mp = zeros(1,100);
for i = 1:100
    Mp(i) = exp((-pi * C) / sqrt(1 - C^2));
end
subplot(2,2,3);
plot(Wn, Mp, 'b', 'LineWidth', 1.5);
title('Overshoot (Mp) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Overshoot Mp');
grid on;

% Settling Time (Ts) vs natural frequency(Wn)
Ts = zeros(1,100);
for i = 1:100
    Ts(i) = log(1/d) / (C * Wn(i));
end
subplot(2,2,4);
plot(Wn, Ts, 'r', 'LineWidth', 1.5);
title('Settling Time (Ts) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Settling Time Ts (s)');
grid on;

sgtitle('Time Domain Characteristics vs natural frequency(Wn) using formulas');