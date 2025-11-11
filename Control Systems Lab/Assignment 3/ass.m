clc; clear; close all;

s = tf('s');
G = 1/(s*(s+1)*(s+2));
T1 = feedback(G,1);

%% Case 1: Base System
figure;
h = stepplot(T1);
p = findobj(h,'Type','line');
set(p,'LineWidth',1.5,'Color','k');
title('Case 1: Base System Response');
grid on;

%% Case 2: Adding Zeros
z = [0.01 2 5];   % zeros at -1, -2, -5
figure;
h = stepplot(T1); hold on;
p = findobj(h,'Type','line'); set(p,'LineWidth',1.5,'Color','k');
for i = 1:length(z)
    Dz = (s+z(i))/z(i);
    Tz = feedback(G*Dz,1);
    stepplot(Tz);  % automatically adds another curve
end
legend('Base','Zero at -1','Zero at -2','Zero at -5');
title('Case 2: Responses with Zeros');
grid on;

%% Case 3: Adding Poles
poles = [0.8 3 6];
figure;
h = stepplot(T1); hold on;
p = findobj(h,'Type','line'); set(p,'LineWidth',1.5,'Color','k');
for i = 1:length(poles)
    Dp = 1/(s+poles(i));
    Tp = feedback(G*Dp,1);
    stepplot(Tp);
end
legend('Base','Pole at -1','Pole at -3','Pole at -6');
title('Case 3: Responses with Poles');
grid on;

%% Case 4: Adding Time Delays
dt = [0.2 0.5 10];
figure;
h = stepplot(T1); hold on;
p = findobj(h,'Type','line'); set(p,'LineWidth',1.5,'Color','k');
for i = 1:length(dt)
    Dd = exp(-s*dt(i));
    Td = feedback(G*Dd,1);
    stepplot(Td);
end
legend('Base','Delay=0.2s','Delay=0.5s','Delay=1s');
title('Case 4: Responses with Time Delays');
grid on;
