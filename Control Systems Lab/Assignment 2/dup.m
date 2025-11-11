% Q1 : Time Response vs Damping Ratio
% For: G(s) = gain*wn^2 / (s^2 + 2*zeta*wn*s + wn^2)

zeta_range = linspace(0, 1, 100);       % Damping ratio vector (under-damped)
zeta_for_ts = linspace(0.2, 1, 100);    % For settling time computation
wn0 = 2;                                % Natural freq
gain = 1;                               % System gain
eps = 0.02;                             % Settling band for ts

figure

% Compute Response Times
RT = zeros(1,100); PT = zeros(1,100); OS = zeros(1,100); ST = zeros(1,100);

for k = 1:100
    RT(k) = (pi - acos(zeta_range(k))) / (wn0 * sqrt(1 - zeta_range(k)^2)); % Rise time
    PT(k) = pi / (wn0 * sqrt(1 - zeta_range(k)^2));                         % Peak time
    OS(k) = exp((-pi*zeta_range(k))/sqrt(1-zeta_range(k)^2));               % Overshoot
    ST(k) = log(1/eps) / (zeta_for_ts(k) * wn0);                            % Settling time
end

subplot(2,2,1)
plot(zeta_range, RT, 'g', 'LineWidth', 1.5)
title('Rise Time vs Damping Ratio')
xlabel('Damping Ratio \zeta'), ylabel('Rise Time (s)'), grid on

subplot(2,2,2)
plot(zeta_range, PT, 'm', 'LineWidth', 1.5)
title('First Peak Time vs Damping Ratio')
xlabel('Damping Ratio \zeta'), ylabel('Peak Time (s)'), grid on

subplot(2,2,3)
plot(zeta_range, OS, 'b', 'LineWidth', 1.5)
title('Normalized Overshoot vs Damping Ratio')
xlabel('Damping Ratio \zeta'), ylabel('Normalized Overshoot'), grid on

subplot(2,2,4)
plot(zeta_for_ts, ST, 'k', 'LineWidth', 1.5)
title('2% Settling Time vs Damping Ratio')
xlabel('Damping Ratio \zeta'), ylabel('Settling Time (s)'), grid on

%%

% Q1 : Time Metrics vs Damping Ratio

omega_b = 2;              % Natural frequency setting
k_fac = 1;                % Gain
zetas = linspace(0,1,100);
zetas_ts = linspace(0.2,1,100);

epsil = 0.02; % Settling band

R_time = zeros(1,100); P_time = zeros(1,100); Oshoot = zeros(1,100); S_time = zeros(1,100);

for m = 1:100
    zeta1 = zetas(m);
    zeta2 = zetas_ts(m);
    num1 = [k_fac * omega_b^2];
    den1 = [1, 2*zeta1*omega_b, omega_b^2];
    num2 = [k_fac * omega_b^2];
    den2 = [1, 2*zeta2*omega_b, omega_b^2];
    sys1 = tf(num1, den1);
    sys2 = tf(num2, den2);
    inf1 = stepinfo(sys1);
    inf2 = stepinfo(sys2, 'SettlingTimeThreshold', epsil);
    if ~isnan(inf1.RiseTime), R_time(m) = inf1.RiseTime; end
    if ~isnan(inf1.PeakTime), P_time(m) = inf1.PeakTime; end
    if ~isnan(inf1.Overshoot), Oshoot(m) = inf1.Overshoot/100; end
    if ~isnan(inf2.SettlingTime), S_time(m) = inf2.SettlingTime; end
end

figure

subplot(2,2,1)
plot(zetas, R_time, 'c', 'LineWidth',1.5)
title('System Rise Time vs \zeta')
xlabel('Damping Ratio \zeta'), ylabel('Rise (s)'), grid on

subplot(2,2,2)
plot(zetas, P_time, 'b', 'LineWidth',1.5)
title('Time to First Peak vs \zeta')
xlabel('Damping Ratio \zeta'), ylabel('Peak (s)'), grid on

subplot(2,2,3)
plot(zetas, Oshoot, 'r', 'LineWidth',1.5)
title('Relative Overshoot vs \zeta')
xlabel('Damping Ratio \zeta'), ylabel('Overshoot'), grid on

subplot(2,2,4)
plot(zetas_ts, S_time, 'm', 'LineWidth',1.5)
title('Settling Time (2%) vs \zeta')
xlabel('Damping Ratio \zeta'), ylabel('Settling Time (s)'), grid on

%%

% Q2 : Frequency Impact on Time Metrics
% G(s) = amp*w_n^2/(s^2+2*z*w_n*s+w_n^2)

zeta_0 = 0.5;                      % Damping ratio (fixed)
freqs = linspace(2,8,100);         % Natural frequency vector
gainz = 1;                         % Gain
epsilon2 = 0.02;                   % 2% settling band

% Arrays for time metrics
RT2 = zeros(1,100); PT2 = zeros(1,100); OS2 = zeros(1,100); ST2 = zeros(1,100);

for n = 1:100
    w = freqs(n);
    RT2(n) = (pi - acos(zeta_0))/ (w*sqrt(1-zeta_0^2));     % Rise time formula
    PT2(n) = pi/(w*sqrt(1-zeta_0^2));                       % Peak time formula
    OS2(n) = exp((-pi*zeta_0)/sqrt(1-zeta_0^2));            % Overshoot
    ST2(n) = log(1/epsilon2)/(zeta_0*w);                    % Settling time
end

figure

subplot(2,2,1)
plot(freqs, RT2, 'k', 'LineWidth',1.5)
title('Rise Time vs Natural Frequency')
xlabel('Natural Frequency (rad/s)'), ylabel('Rise (s)'), grid on

subplot(2,2,2)
plot(freqs, PT2, 'g', 'LineWidth',1.5)
title('Peak Occurrence vs Natural Frequency')
xlabel('Natural Frequency'), ylabel('Peak Time (s)'), grid on

subplot(2,2,3)
plot(freqs, OS2, 'b', 'LineWidth',1.5)
title('Overshoot vs Natural Freq')
xlabel('Natural Frequency'), ylabel('Overshoot'), grid on

subplot(2,2,4)
plot(freqs, ST2, 'r', 'LineWidth',1.5)
title('Settling Time (2%) vs Frequency')
xlabel('Natural Frequency'), ylabel('Settling Time (s)'), grid on

%%

% Q2 : Characteristic Times vs omega_n

wnv = linspace(2,8,100);      % Frequency vector
G = 1;                        % Gain
Z = 0.5;                      % Damping, constant here
d2 = 0.02;                    % Settling band

R2 = zeros(1,100); P2 = zeros(1,100); O2 = zeros(1,100); S2 = zeros(1,100);

for q = 1:100
    wf = wnv(q);
    numerator = [G*wf^2];
    denominator = [1 2*Z*wf wf^2];
    system = tf(numerator, denominator);
    tf_info = stepinfo(system, 'SettlingTimeThreshold', d2);
    if ~isnan(tf_info.RiseTime), R2(q) = tf_info.RiseTime; end
    if ~isnan(tf_info.PeakTime), P2(q) = tf_info.PeakTime; end
    if ~isnan(tf_info.Overshoot), O2(q) = tf_info.Overshoot / 100; end
    if ~isnan(tf_info.SettlingTime), S2(q) = tf_info.SettlingTime; end
end

figure
subplot(2,2,1)
plot(wnv, R2, 'r', 'LineWidth',1.5)
title('Rise Time vs \omega_n')
xlabel('Natural Frequency (rad/s)'), ylabel('Rise (s)'), grid on

subplot(2,2,2)
plot(wnv, P2, 'c', 'LineWidth',1.5)
title('First Peak vs Natural Frequency')
xlabel('Natural Frequency'), ylabel('Peak (s)'), grid on

subplot(2,2,3)
plot(wnv, O2, 'k', 'LineWidth',1.5)
title('Normalized Overshoot vs Freq')
xlabel('Natural Frequency'), ylabel('Overshoot'), grid on

subplot(2,2,4)
plot(wnv, S2, 'b', 'LineWidth',1.5)
title('2% Settle Time vs Freq')
xlabel('Natural Frequency'), ylabel('Settling Time (s)'), grid on
