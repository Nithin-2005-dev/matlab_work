clc; clear; close all;
s = tf('s');
wn = 2;                           % Natural frequency
zeta = 0.1:0.05:0.9;              % Damping ratio range

PM = zeros(size(zeta));
Mp = zeros(size(zeta));

for i = 1:length(zeta)
    % Open-loop transfer function
    G = wn^2 / (s*(s + 2*zeta(i)*wn));
    [Gm, Pm, Wcg, Wcp] = margin(G);
    PM(i) = Pm;

    % Maximum overshoot (in %)
    Mp(i) = exp((-pi*zeta(i)) / sqrt(1 - zeta(i)^2)) * 100;
end

% ====== Subplots ======
figure;

% (a) PM vs Mp
subplot(2,1,1);
plot(Mp, PM, 'o-b', 'LineWidth', 1.5);
xlabel('Maximum Overshoot M_p (%)');
ylabel('Phase Margin (deg)');
title('(a) Phase Margin vs Maximum Overshoot');
grid on;

% (b) PM vs zeta
subplot(2,1,2);
plot(zeta, PM, 's-r', 'LineWidth', 1.5);
xlabel('Damping Ratio (\zeta)');
ylabel('Phase Margin (deg)');
title('(b) Phase Margin vs Damping Ratio');
grid on;
%%
clc; clear; close all;
s = tf('s');
zeta = 0.5;
wn = 0.8:0.8:8;          % varying natural frequency

PM = zeros(size(wn));
GCF = zeros(size(wn));
WB = zeros(size(wn));
Tr = zeros(size(wn));

for i = 1:length(wn)
    G = wn(i)^2 / (s*(s + 2*zeta*wn(i)));

    % Frequency domain parameters
    [Gm, Pm, Wcg, Wcp] = margin(G);
    PM(i)  = Pm;
    GCF(i) = Wcp;

    % Bandwidth (approx) from Bode magnitude
    [mag,phase,w] = bode(G);
    mag = squeeze(mag);
    idx = find(20*log10(mag) <= -3, 1);
    if ~isempty(idx)
        WB(i) = w(idx);        % bandwidth frequency (rad/s)
    else
        WB(i) = NaN;
    end

    % Time-domain rise time (approx inverse to ωn)
    Tr(i) = 1.8/wn(i);
end

% ====== Subplots ======
figure;

% (a) PM vs wn
subplot(3,1,1);
plot(wn, PM, 'o-b','LineWidth',1.5);
xlabel('Natural Frequency \omega_n (rad/s)');
ylabel('Phase Margin (deg)');
title('(a) Phase Margin vs Natural Frequency');
grid on;

% (b) Bandwidth vs Rise Time
subplot(3,1,2);
plot(Tr, WB, 's-m','LineWidth',1.5);
xlabel('Rise Time T_r (s)');
ylabel('Bandwidth Frequency \omega_b (rad/s)');
title('(b) Bandwidth vs Rise Time');
grid on;

% (c) Gain Crossover vs Rise Time
subplot(3,1,3);
plot(Tr, GCF, 'd-r','LineWidth',1.5);
xlabel('Rise Time T_r (s)');
ylabel('Gain Crossover Frequency \omega_{gc} (rad/s)');
title('(c) Gain Crossover Frequency vs Rise Time');
grid on;
%%
clc; clear; close all;
s = tf('s');

K_vals = 0.1:0.4:5.5;

PM = zeros(size(K_vals));
Wgc = zeros(size(K_vals));   % gain crossover frequency
Wb  = zeros(size(K_vals));   % bandwidth frequency
Mp  = zeros(size(K_vals));
Tr  = zeros(size(K_vals));

for i = 1:length(K_vals)
    K = K_vals(i);
    G = K / (s*(s+1)*(s+2));

    % Get margins and crossover data
    [Gm, Pm, Wcg, Wcp] = margin(G);
    PM(i)  = Pm;
    Wgc(i) = Wcp;    % Gain crossover frequency

    % --- Estimate bandwidth (−3 dB point)
    [mag,~,w] = bode(G);
    mag = squeeze(mag);
    idx = find(20*log10(mag) <= -3,1);
    if isempty(idx)
        Wb(i) = NaN;
    else
        Wb(i) = w(idx);
    end

    % --- Approximate damping ratio from PM
    zeta = PM(i)/100;
    if zeta >= 1 || zeta <= 0
        Mp(i) = NaN;
    else
        Mp(i) = exp((-pi*zeta)/sqrt(1 - zeta^2))*100;  % overshoot %
    end

    % --- Approximate rise time (inverse to bandwidth)
    if isnan(Wb(i)) || Wb(i) == 0
        Tr(i) = NaN;
    else
        Tr(i) = 1.8 / Wb(i);
    end
end

% ======== Subplots ========
figure('Units','normalized','Position',[0.1 0.1 0.6 0.8]);

% (a) PM vs Mp
subplot(3,1,1);
plot(Mp, PM, 'o-b', 'LineWidth',1.5);
xlabel('Maximum Overshoot M_p (%)');
ylabel('Phase Margin (deg)');
title('(a) Phase Margin vs Maximum Overshoot');
grid on;

% (b) Bandwidth vs Rise Time
subplot(3,1,2);
plot(Tr, Wb, 's-m', 'LineWidth',1.5);
xlabel('Rise Time T_r (s)');
ylabel('Bandwidth \omega_b (rad/s)');
title('(b) Bandwidth vs Rise Time');
grid on;

% (c) Gain crossover vs Rise Time
subplot(3,1,3);
plot(Tr, Wgc, 'd-r', 'LineWidth',1.5);
xlabel('Rise Time T_r (s)');
ylabel('Gain Crossover Frequency \omega_{gc} (rad/s)');
title('(c) Gain Crossover Frequency vs Rise Time');
grid on;
