%% ===================== Question 1 =====================
clc; clear; close all;
disp('===================== Question 1 =====================');
disp('G(s) = 1/s');

num = [1];
den = [1 0];
G = tf(num, den);

% Calculate margins
[GM, PM, Wcg, Wcp] = margin(G);
fprintf('Gain Margin (dB): %.2f dB\n', 20*log10(GM));
fprintf('Phase Margin (deg): %.2f°\n', PM);
fprintf('Gain Crossover Frequency (rad/s): %.2f\n', Wcg);
fprintf('Phase Crossover Frequency (rad/s): %.2f\n\n', Wcp);

% Plot
figure('Name','Question 1: Bode and Nyquist','NumberTitle','off');
subplot(1,2,1); bode(G); grid on; title('Question 1: Bode Plot');
subplot(1,2,2); nyquist(G); grid on; title('Question 1: Nyquist Plot');
%% ===================== Question 3 =====================
disp('===================== Question 3 =====================');
disp('G(s) = 1 / ((s + 1)(s + 2))');

num = [1];
den = conv([1 1], [1 2]);
G = tf(num, den);

[GM, PM, Wcg, Wcp] = margin(G);
fprintf('Gain Margin (dB): %.2f dB\n', 20*log10(GM));
fprintf('Phase Margin (deg): %.2f°\n', PM);
fprintf('Gain Crossover Frequency (rad/s): %.2f\n', Wcg);
fprintf('Phase Crossover Frequency (rad/s): %.2f\n\n', Wcp);

figure('Name','Question 3: Bode and Nyquist','NumberTitle','off');
subplot(1,2,1); bode(G); grid on; title('Question 3: Bode Plot');
subplot(1,2,2); nyquist(G); grid on; title('Question 3: Nyquist Plot');


%% ===================== Question 5 =====================
disp('===================== Question 5 =====================');
disp('G(s) = 1 / (s (s + 1)(s + 2))');

num = [1];
den = conv([1 0], conv([1 1], [1 2]));
G = tf(num, den);

[GM, PM, Wcg, Wcp] = margin(G);
fprintf('Gain Margin (dB): %.2f dB\n', 20*log10(GM));
fprintf('Phase Margin (deg): %.2f°\n', PM);
fprintf('Gain Crossover Frequency (rad/s): %.2f\n', Wcg);
fprintf('Phase Crossover Frequency (rad/s): %.2f\n\n', Wcp);

figure('Name','Question 5: Bode and Nyquist','NumberTitle','off');
subplot(1,2,1); bode(G); grid on; title('Question 5: Bode Plot');
subplot(1,2,2); nyquist(G); grid on; title('Question 5: Nyquist Plot');


%% ===================== Question 7 =====================
disp('===================== Question 7 =====================');
disp('G(s) = 100 / ((s + 2)(s^2 + 4))');

num = [100];
den = conv([1 2], [1 0 4]);
G = tf(num, den);

[GM, PM, Wcg, Wcp] = margin(G);
fprintf('Gain Margin (dB): %.2f dB\n', 20*log10(GM));
fprintf('Phase Margin (deg): %.2f°\n', PM);
fprintf('Gain Crossover Frequency (rad/s): %.2f\n', Wcg);
fprintf('Phase Crossover Frequency (rad/s): %.2f\n\n', Wcp);

figure('Name','Question 7: Bode and Nyquist','NumberTitle','off');
subplot(1,2,1); bode(G); grid on; title('Question 7: Bode Plot');
subplot(1,2,2); nyquist(G); grid on; title('Question 7: Nyquist Plot');


%% ===================== Question 9 =====================
disp('===================== Question 9 =====================');
disp('G(s) = (10(s - 1)) / (s (s + 2))');

num = 10 * [1 -1];
den = conv([1 0], [1 2]);
G = tf(num, den);

[GM, PM, Wcg, Wcp] = margin(G);
fprintf('Gain Margin (dB): %.2f dB\n', 20*log10(GM));
fprintf('Phase Margin (deg): %.2f°\n', PM);
fprintf('Gain Crossover Frequency (rad/s): %.2f\n', Wcg);
fprintf('Phase Crossover Frequency (rad/s): %.2f\n\n', Wcp);

figure('Name','Question 9: Bode and Nyquist','NumberTitle','off');
subplot(1,2,1); bode(G); grid on; title('Question 9: Bode Plot');
subplot(1,2,2); nyquist(G); grid on; title('Question 9: Nyquist Plot');
