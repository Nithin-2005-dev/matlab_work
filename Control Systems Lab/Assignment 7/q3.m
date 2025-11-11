%% Bode Plot for G(s) = exp(-tau*s) / (s*(s+1)*(s+2))
clc; clear; close all;

s = tf('s');
G0 = 1 / (s*(s+1)*(s+2));    % Base transfer function

% Different delay values
tau_values = 0:0.5:2.5;      
colors = lines(length(tau_values));

% Frequency range (rad/s)
w = logspace(-2, 2, 1000);

figure('Name','Bode Plot with Varying Delay τ_d','NumberTitle','off');
hold on;

for i = 1:length(tau_values)
    tau = tau_values(i);
    % Create system with delay
    G = G0 * exp(-tau*s);
    
    % Compute frequency response manually to handle delay
    [mag, phase] = bode(G, w);
    mag = squeeze(mag);
    phase = squeeze(phase);
    
    % Plot magnitude
    subplot(2,1,1)
    semilogx(w, 20*log10(mag), 'LineWidth', 1.4, 'Color', colors(i,:)); hold on; grid on;
    title('Bode Magnitude Plot for Different \tau_d');
    ylabel('Magnitude (dB)');
    
    % Plot phase
    subplot(2,1,2)
    semilogx(w, phase, 'LineWidth', 1.4, 'Color', colors(i,:)); hold on; grid on;
    title('Bode Phase Plot for Different \tau_d');
    xlabel('Frequency (rad/s)');
    ylabel('Phase (deg)');
end

subplot(2,1,1);
legend(arrayfun(@(x) sprintf('\\tau_d = %.1f s', x), tau_values, 'UniformOutput', false), ...
       'Location', 'best');

subplot(2,1,2);
legend(arrayfun(@(x) sprintf('\\tau_d = %.1f s', x), tau_values, 'UniformOutput', false), ...
       'Location', 'best');

sgtitle('Effect of Increasing Delay (\tau_d) on Bode Plot of G(s) = e^{-\\tau_d s}/(s(s+1)(s+2))');
