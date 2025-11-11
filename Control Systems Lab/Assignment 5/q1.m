clc; clear; close all;
s = tf('s');
% --- Plant
Gs = 5/((s+1)*(s+2)*(s+3));
step(Gs);
% --- Process reaction curve parameters (from your step test)
T = 0.377;                 % time constant
L = 1.77 - 0.377;          % delay
% Ziegler–Nichols Open Loop tuning
% --- P controller
Kp_P = T/L;
Gc_P = pid(Kp_P);          % only proportional
% --- PI controller
Kp_PI = 0.9*T/L;
Ti_PI = L/0.3;
Ki_PI = Kp_PI/Ti_PI;
Gc_PI = pid(Kp_PI, Ki_PI); % (Kp, Ki)

% --- PID controller
Kp_PID = 1.2*T/L;
Ti_PID = 2*L;
Td_PID = 0.5*L;
Ki_PID = Kp_PID/Ti_PID;
Kd_PID = Kp_PID*Td_PID;
Gc_PID = pid(Kp_PID, Ki_PID, Kd_PID);

%% Closed-loop systems
CL_P   = feedback(Gc_P*Gs, 1);
CL_PI  = feedback(Gc_PI*Gs, 1);
CL_PID = feedback(Gc_PID*Gs, 1);

%% Step responses
figure;
step(CL_P, CL_PI, CL_PID);
legend('P','PI','PID');
title('Step Responses with Z-N Open Loop Tuning');
grid on;