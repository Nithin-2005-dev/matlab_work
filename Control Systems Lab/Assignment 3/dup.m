clc; clear all; close all;

s = tf('s');
G = 1/(s*(s+1)*(s+2));
T0 = feedback(G,1);

%% Case 1: Base System
figure;
[y,t] = step(T0);
plot(t,y,'k','LineWidth',1.5); 
title('Case 1: Base System Response');
xlabel('Time (s)'); ylabel('Amplitude');
grid on;

%% Case 2: Introducing Zeros
zeros_to_add = [0.01 2 5];   % locations
figure; hold on;
step(T0); 
for k = 1:numel(zeros_to_add)
    Dz = (s+zeros_to_add(k))/zeros_to_add(k);
    sys = feedback(G*Dz,1);
    step(sys);
end
legend('Base','Zero at -0.01','Zero at -2','Zero at -5');
title('Case 2: Effect of Zeros');
grid on;

%% Case 3: Introducing Poles
extra_poles = [0.8 3 6];
figure; hold on;
step(T0);
for k = 1:numel(extra_poles)
    Dp = 1/(s+extra_poles(k));
    sys = feedback(G*Dp,1);
    step(sys);
end
legend('Base','Pole at -0.8','Pole at -3','Pole at -6');
title('Case 3: Effect of Poles');
grid on;

%% Case 4: Adding Delays
delays = [0.2 0.5 1];   % fixed small delays
figure; hold on;
step(T0);
for k = 1:numel(delays)
    delay_tf = exp(-s*delays(k));
    sys = feedback(G*delay_tf,1);
    step(sys);
end
legend('Base','Delay = 0.2s','Delay = 0.5s','Delay = 1s');
title('Case 4: Effect of Time Delays');
grid on;
