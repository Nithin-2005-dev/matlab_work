% Question 1
%{
    Given transfer function:
    Y(s)/R(s) = K*Wn^2 / (s^2 + 2*ζ*Wn*s + Wn^2)
%}
% Define system parameters
Wn = 2;                % Natural frequency
K = 1;                 % Gain
zeta_values_abc = linspace(0, 1, 100);  
zeta_values_d = linspace(0.2, 1, 100);
% Preallocate arrays
Tr = zeros(1, length(zeta_values_abc));
Tp = zeros(1, length(zeta_values_abc));
Mp = zeros(1, length(zeta_values_abc));
Ts = zeros(1, length(zeta_values_d));

% Loop through each damping factor
for i = 1:100
    zabc = zeta_values_abc(i);
    zd = zeta_values_d(i);
    % Create transfer function: K*Wn^2 / (s^2 + 2*z*Wn*s + Wn^2)
    num_abc = [K*Wn^2];
    den_abc = [1, 2*zabc*Wn, Wn^2];
    num_d = [K*Wn^2];
    den_d = [1, 2*zd*Wn, Wn^2];
    sys_abc = tf(num_abc, den_abc);
    sys_d=tf(num_d,den_d);
    % Get time-domain characteristics
    info_abc = stepinfo(sys_abc);
    info_d = stepinfo(sys_d, 'SettlingTimeThreshold', d);

    if ~isnan(info_abc.RiseTime), Tr(i) = info_abc.RiseTime; end
    if ~isnan(info_abc.PeakTime), Tp(i) = info_abc.PeakTime; end
    if ~isnan(info_abc.Overshoot), Mp(i) = info_abc.Overshoot / 100; end
    if ~isnan(info_d.SettlingTime), Ts(i) = info_d.SettlingTime; end
end
figure
% Rise Time (Tp) vs Damping Factor
subplot(2,2,1);
plot(zeta_values_abc, Tr, 'b', 'LineWidth', 1.5);
title('Rise Time (Tr) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Rise Time Tr (s)');
grid on;
% Peak Time (Tp) vs Damping Factor
subplot(2,2,2);
plot(zeta_values_abc, Tp, 'r', 'LineWidth', 1.5);
title('Peak Time (Tp) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Peak Time Tp (s)');
grid on;

% Overshoot (Mp) vs Damping Factor
subplot(2,2,3);
plot(zeta_values_abc, Mp, 'b', 'LineWidth', 1.5);
title('Overshoot (Mp) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Overshoot Mp');
grid on;

% Settling Time (Ts) vs Damping Factor
subplot(2,2,4);
plot(zeta_values_d, Ts, 'r', 'LineWidth', 1.5);
title('Settling Time (Ts) vs Damping Factor (\zeta)');
xlabel('Damping Factor \zeta');
ylabel('Settling Time Ts (s)');
grid on;
sgtitle('Time Domain Characteristics vs Damping Factor (\zeta) using built in methods');