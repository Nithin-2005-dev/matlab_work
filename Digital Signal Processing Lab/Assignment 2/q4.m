% Define sampling frequency
f = 10;                     

% Define continuous time axis
t = 0:0.01:2;               

% First signal: y1(t) = cos(2πt) + cos(8πt) + cos(12πt)
y1 = cos(2*pi*t) + cos(8*pi*t) + cos(12*pi*t);

% Plot y1 with dashed line
plot(t, y1, '--', 'LineWidth', 2); 
hold on;

% Second signal: y2(t) = cos(2πt) + 2cos(8πt)
y2 = cos(2*pi*t) + 2*cos(8*pi*t);

% Plot y2 with solid line
plot(t, y2, 'LineWidth', 2); 
hold on;

% Sampling period
T = 1/f;                    

% Sampling instants
tn = 0:T:2;                  

% Sampled version of y1 at discrete points tn
yn = cos(2*pi*tn) + cos(8*pi*tn) + cos(12*pi*tn);

% Plot sampled points as black stars
plot(tn, yn, '*', 'Color', 'black', 'LineWidth', 4); 

% Add labels, title, and legend
xlabel('Time (s)');
ylabel('Amplitude');
title('Comparison of Continuous Signals and Sampled Points f=10KHz');
legend('y1 = cos(2\pi t) + cos(8\pi t) + cos(12\pi t)', ...
       'y2 = cos(2\pi t) + 2cos(8\pi t)', ...
       'Sampled points of y1', ...
       'Location', 'northoutside');

hold off;
