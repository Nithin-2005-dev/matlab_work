%% --- Study Simscape Multibody Output ---
% This script analyzes the rotational measurement output from your Simulink model.
% It performs filtering, FFT analysis, and computes angular velocity and acceleration.
%% --- Load Simulation Output ---
% Make sure your Simulink model saves output as: "out.simout"
data = out.simout;                 % Simulink 'To Workspace' block variable
t = data.Time;                     % Time (s)
angle = data.Data(:,1);       % Angular position (rad or deg)

%% --- Signal Information ---
Fs = 1 / mean(diff(t));            % Sampling frequency (Hz)
Fn = Fs / 2;                       % Nyquist frequency
duration = t(end) - t(1);

fprintf('Sampling Frequency: %.2f Hz\n', Fs);
fprintf('Signal Duration: %.2f s\n', duration);

%% --- Plot Original Signal ---
figure;
plot(t, angle, 'LineWidth', 1.3);
xlabel('Time (s)');
ylabel('Angle');
title('Raw Rotation Measurement');
grid on;

%% --- Low-Pass Filter Design ---
cutoff = 2;                        % Low-pass cutoff frequency (Hz)
[b, a] = butter(4, cutoff / Fn, 'low');
angle_filt = filtfilt(b, a, angle);

fprintf('Filter Cutoff: %.2f Hz\n', cutoff);

%% --- Plot Filtered Signal ---
figure;
plot(t, angle, 'b', 'LineWidth', 0.8); hold on;
plot(t, angle_filt, 'r', 'LineWidth', 1.5);
legend('Raw Signal', 'Filtered Signal');
xlabel('Time (s)');
ylabel('Angle');
title('Raw vs. Filtered Angle');
grid on;

%% --- FFT Analysis (Frequency Content) ---
N = length(angle);
Y = fft(angle);
f = (0:N-1)*(Fs/N);

figure;
plot(f(1:floor(N/2)), abs(Y(1:floor(N/2)))/N, 'LineWidth', 1.3);
xlabel('Frequency (Hz)');
ylabel('Amplitude');
title('Frequency Spectrum (FFT)');
xlim([0 Fn]);
grid on;

%% --- Compute Angular Velocity and Acceleration ---
omega = gradient(angle_filt, t);        % Angular velocity (rad/s)
alpha = gradient(omega, t);             % Angular acceleration (rad/s^2)

%% --- Plot Angular Velocity ---
figure;
plot(t, omega, 'm', 'LineWidth', 1.3);
xlabel('Time (s)');
ylabel('Angular Velocity (rad/s)');
title('Angular Velocity');
grid on;

%% --- Plot Angular Acceleration ---
figure;
plot(t, alpha, 'g', 'LineWidth', 1.3);
xlabel('Time (s)');
ylabel('Angular Acceleration (rad/s^2)');
title('Angular Acceleration');
grid on;

%% --- Summary ---
disp('✅ Analysis complete!');
disp('Plots generated for:');
disp('- Raw and Filtered Angle');
disp('- Frequency Spectrum (FFT)');
disp('- Angular Velocity and Acceleration');
