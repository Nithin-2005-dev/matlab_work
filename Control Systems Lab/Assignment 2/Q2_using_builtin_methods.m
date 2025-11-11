% Question 2
%{
    Given transfer function:
    Y(s)/R(s) = K*Wn^2 / (s^2 + 2*ζ*Wn*s + Wn^2)
%}
% Define system parameters
Wn = linspace(2,8,100); % Natural frequency
K = 1;                 % Gain
C=0.5;
% Preallocate arrays
Tr = zeros(1, 100);
Tp = zeros(1, 100);
Mp = zeros(1, 100);
Ts = zeros(1, 100);

% Loop through each damping factor
for i = 1:100
    W = Wn(i);
    % Create transfer function: K*Wn^2 / (s^2 + 2*z*Wn*s + Wn^2)
    num = [K*W^2];
    den = [1, 2*C*W, W^2];
    sys = tf(num, den);
    % Get time-domain characteristics
    info = stepinfo(sys,'SettlingTimeThreshold',d);

    if ~isnan(info.RiseTime), Tr(i) = info.RiseTime; end
    if ~isnan(info.PeakTime), Tp(i) = info.PeakTime; end
    if ~isnan(info.Overshoot), Mp(i) = info.Overshoot / 100; end
    if ~isnan(info.SettlingTime), Ts(i) = info.SettlingTime; end

end
% Rise Time (Tr) vs natural frequency(Wn)
subplot(2,2,1);
plot(Wn, Tr, 'b', 'LineWidth', 1.5);
title('Rise Time (Tr) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Rise Time Tr (s)');
grid on;

% Peak Time (Tp) vs natural frequency(Wn)
subplot(2,2,2);
plot(Wn, Tp, 'r', 'LineWidth', 1.5);
title('Peak Time (Tp) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Peak Time Tp (s)');
grid on;

% Overshoot (Mp) vs natural frequency(Wn)
subplot(2,2,3);
plot(Wn, Mp, 'b', 'LineWidth', 1.5);
title('Overshoot (Mp) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Overshoot Mp');
grid on;

% Settling Time (Ts) vs natural frequency(Wn)
subplot(2,2,4);
plot(Wn, Ts, 'r', 'LineWidth', 1.5);
title('Settling Time (Ts) vs natural frequency(Wn)');
xlabel('natural frequency(Wn)');
ylabel('Settling Time Ts (s)');
grid on;

sgtitle('Time Domain Characteristics vs natural frequency(Wn) using buit in methods');