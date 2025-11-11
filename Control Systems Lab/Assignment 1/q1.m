clc
clear all
%{
Given differential equation 
y''+2*zeta*omega*y'+omega^2*y=omega^2*u
where omega=2 rad/s
      zeta=o.5
      u=2sin(2t)
%}
%using ode45 to solve the given differential equation
[t_out,y_out]=ode45(@ode1,[0 10],[0 2]);
%1a
figure
%y_out contains two columns first colunm is y where as second column is y'
plot(t_out,y_out(:,1),'b-','LineWidth',2);
hold on
plot(t_out,2*sin(2*t_out),'r--',LineWidth=2);
title('Response of System: y(t) and Forcing Input u(t)');
xlabel('Time t (seconds)');
ylabel('Amplitude');
legend('y(t) - System Response', 'u(t) - Input Forcing',Location='northoutside');
grid on;

%%
%1b using u=2sin(2t)
t_out_simulink=out.simout.Time;
y_out_simulink=out.simout.Data(:,1);
u_out_simulink=out.simout.Data(:,2);
figure
plot(t_out_simulink,y_out_simulink,'b-','LineWidth',2);
hold on
plot(t_out_simulink,u_out_simulink,'r--',LineWidth=2);
title('Response of System: y(t) and Forcing Input u(t) using data from simulink');
xlabel('Time t (seconds)');
ylabel('Amplitude');
legend('y(t) - System Response from simulink', 'u(t) - Input Forcing from simulink',Location='northoutside');
grid on;
%%
%1c using u=step function
t_out_simulink=out.simout.Time;
y_out_simulink=out.simout.Data(:,1);
u_out_simulink=out.simout.Data(:,2);
figure
plot(t_out_simulink,y_out_simulink,'b-','LineWidth',2);
hold on
plot(t_out_simulink,u_out_simulink,'r--',LineWidth=2);
title('Response of System: y(t) and Forcing Input u(t) using data from simulink');
xlabel('Time t (seconds)');
ylabel('Amplitude');
legend('y(t) - System Response from simulink', 'u(t) - Input Forcing from simulink',Location='northoutside');
grid on;
%%
[t_out,y_out]=ode45(@ode1,[0 10],[0 2]);
%1c
figure
%y_out contains two columns first colunm is y where as second column is y'
plot(t_out,y_out(:,1),'b-','LineWidth',2);
hold on
plot(t_out,heaviside(t_out),'r--',LineWidth=2);
title('Response of System: y(t) and Forcing Input u(t)');
xlabel('Time t (seconds)');
ylabel('Amplitude');
legend('y(t) - System Response', 'u(t) - Input Forcing',Location='northoutside');
grid on;
