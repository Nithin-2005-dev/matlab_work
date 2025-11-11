Fm = 10;
w = 2*pi;                     % angular frequency

% Time domain
t = 0:0.01:2*pi;
Fa = Fm*cos(w*t);
Fb = Fm*cos(w*t - 2*pi/3);
Fc = Fm*cos(w*t + 2*pi/3);

% Angle domain
theta = 0:0.01:2*pi;
fa = Fm*cos(w*t) .* cos(theta);
fb = Fm*cos(w*t - 2*pi/3) .* cos(theta - 2*pi/3);
fc = Fm*cos(w*t + 2*pi/3) .* cos(theta + 2*pi/3);
plot(theta, fa, 'r', 'LineWidth', 1.5); hold on;
%plot(theta, fb, 'g', 'LineWidth', 1.5);
%plot(theta, fc, 'b', 'LineWidth', 1.5);
xlabel('\theta (radians)');
ylabel('Amplitude');
title('fa (function of w\theta)');
legend('fa');
grid on;
