clc; clear; close all;
s = tf('s');

% Plant
Gs = 5/((s+1)*(s+2)*(s+3));

% -------------------------
% Given / measured values
Ku = 12;              % ultimate gain (from your oscillation)
tp1 = 1.09;
tp2 = 2.97;
Pu = tp2 - tp1;       % ultimate period
fb=feedback(Gs*pid(Ku),1);
step(fb,1:0.01:50);
%% Ziegler-Nichols Closed-Loop tuning (use assignment table)
% P controller
Kp_P_cl = 0.5 * Ku;
Gc_P_cl = pid(Kp_P_cl);  % P

% PI controller (assignment: Ti = 3.3*Pu)
Kp_PI_cl = 0.45 * Ku;
Ti_PI_cl = 3.3 * Pu;
Ki_PI_cl = Kp_PI_cl / Ti_PI_cl;
Gc_PI_cl = pid(Kp_PI_cl, Ki_PI_cl);

% PID controller (assignment: Ti = 0.5*Pu, Td = 0.125*Pu)
Kp_PID_cl = 0.6 * Ku;
Ti_PID_cl = 0.5 * Pu;
Td_PID_cl = 0.125 * Pu;
Ki_PID_cl = Kp_PID_cl / Ti_PID_cl;
Kd_PID_cl = Kp_PID_cl * Td_PID_cl;
Gc_PID_cl = pid(Kp_PID_cl, Ki_PID_cl, Kd_PID_cl);

% Closed-loop systems
CL_P_cl   = feedback(Gc_P_cl * Gs, 1);
CL_PI_cl  = feedback(Gc_PI_cl * Gs, 1);
CL_PID_cl = feedback(Gc_PID_cl * Gs, 1);

% Step responses (plot together)
figure;
step(CL_P_cl, CL_PI_cl, CL_PID_cl);
legend('P (Z-N C/L)','PI (Z-N C/L)','PID (Z-N C/L)','Location','Best');
title('Step Responses — Ziegler-Nichols Closed-Loop Tuning');
grid on;