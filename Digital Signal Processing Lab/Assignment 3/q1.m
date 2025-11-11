xn=input('enter x[n]:'); %input first signal (e.g:- say [0.4 0.2 1.1 1.2 0.75])
hn=input('enter h[n]:'); %input second signal (e.g: say [2 3 1 4 2])
cn=conv(xn,hn); %convolution of x[n] and h[n]
figure
subplot(3,1,1);
stem(0:length(xn)-1,xn,'filled','LineWidth',1.5);
xlabel('n');
ylabel('x[n]');
title('input signal x[n]');
grid on
subplot(3,1,2);
stem(0:length(hn)-1,hn,'filled','LineWidth',1.5);
xlabel('n')
ylabel('h[n]');
title('Impulse response h[n]');
grid on;
subplot(3,1,3);
stem(0:length(cn)-1,cn,'filled','LineWidth',1.5);
ylabel('c[n]');
xlabel('n');
title('Output c[n] = x[n] * h[n]');
grid on;
sgtitle('Linear convolution using conv function in matlab');