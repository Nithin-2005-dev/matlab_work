% Define frequency
f = 5;                     

% Define time axis with small step (continuous time)
t = 0:0.01:2;               

% Define first signal y1 = cos(2πt) + cos(8πt) + cos(12πt)
y1 = cos(2*pi*t) + cos(8*pi*t) + cos(12*pi*t);

% Plot y1 with dashed line and thick width
plot(t, y1, '--', 'LineWidth', 2); 
hold on;   % keep the figure for more plots

% Define second signal y2 = 3cos(2πt)
y2 = 3*cos(2*pi*t);

% Plot y2 with solid line
plot(t, y2, 'LineWidth', 2); 
hold on;

% Sampling period (T = 1/f)
T = 1/f;                    

% Define sampling instants (discrete time points)
tn = 0:T:2;                  

% Sampled signal values (y1 at tn)
yn = cos(2*pi*tn) + cos(8*pi*tn) + cos(12*pi*tn);

% Plot sampled points as black stars
plot(tn, yn, '*', 'Color', 'black', 'LineWidth', 4); 

% Add labels and title
xlabel('Time (s)');
ylabel('Amplitude');
title('Continuous and Sampled Signals f=5KHz');

% Add legend for clarity
legend('y1 = cos(2\pi t) + cos(8\pi t) + cos(12\pi t)', ...
       'y2 = 3cos(2\pi t)', ...
       'Sampled points', ...
       'Location', 'northoutside');

% Release hold so further plots start fresh
hold off; 
