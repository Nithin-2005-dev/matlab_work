clc; clear; close all;

disp('===================== Question 2 =====================');
disp('G(s) = K / (s(s+1)(s+2))');
K_values = [0.5 1 2 4 7];

s = tf('s');
figure('Name','Question 2: Effect of K on Bode Plot','NumberTitle','off');
hold on; grid on;

colors = lines(length(K_values));

for i = 1:length(K_values)
    K = K_values(i);
    G = K / (s*(s+1)*(s+2));
    bode(G, {1e-2, 1e2});
end

legend(arrayfun(@(k) sprintf('K = %.1f', k), K_values, 'UniformOutput', false));
title('Question 2: Bode Plot for different K');
hold off;

% ---- Stability margins ----
disp('-------------------------------------------');
for i = 1:length(K_values)
    K = K_values(i);
    G = K / (s*(s+1)*(s+2));
    [GM, PM, Wcg, Wcp] = margin(G);
    fprintf('K = %.1f --> GM = %.2f dB, PM = %.2f°, Wcg = %.2f rad/s, Wcp = %.2f rad/s\n', ...
        K, 20*log10(GM), PM, Wcg, Wcp);
end
disp('-------------------------------------------');
