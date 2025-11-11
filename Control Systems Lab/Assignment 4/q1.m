clc; clear; close all;

s = tf('s');
G = 1/(s^2 + 2*s + 4);    % given plant

t = 0:0.01:10;            % time vector for simulations

%% Case 1: Vary Kp (KI=0, KD=0)
Kp_values = [1 3 5 10];   % 4 values
figure; hold on; grid on;
for Kp = Kp_values
    C = pid(Kp,0,0);          % controller = Kp
    sys_cl = feedback(C*G,1); % closed loop
    step(sys_cl,t);
end
legend(arrayfun(@(k) sprintf('Kp=%g',k), Kp_values, 'UniformOutput', false));
title('Case 1: Effect of varying Kp');
xlabel('Time (s)'); ylabel('Output');

%% Case 2: Vary Ki (Kp=2, KD=0)
Ki_values = [1 3 5 10];   % 4 values
figure; hold on; grid on;
for Ki = Ki_values
    C = pid(2,Ki,0);          % controller = 2 + Ki/s
    sys_cl = feedback(C*G,1);
    step(sys_cl,t);
end
legend(arrayfun(@(k) sprintf('Ki=%g',k), Ki_values, 'UniformOutput', false));
title('Case 2: Effect of varying Ki (Kp=2)');
xlabel('Time (s)'); ylabel('Output');

%% Case 3: Vary Kd (Kp=4, Ki=5)
Kd_values = [0.1 0.5 1 2]; % 4 values
figure; hold on; grid on;
for Kd = Kd_values
    C = pid(4,5,Kd);          % controller = 4 + 5/s + Kd*s
    sys_cl = feedback(C*G,1);
    step(sys_cl,t);
end
legend(arrayfun(@(k) sprintf('Kd=%.2f',k), Kd_values, 'UniformOutput', false));
title('Case 3: Effect of varying Kd (Kp=4, Ki=5)');
xlabel('Time (s)'); ylabel('Output');
