%plant
s = tf('s');
G = 1/(s*(s+1));
%%
figure;
rlocus(G);
title('Root Locus of Uncompensated System');
%%
sd=-1+1.95i;
k=1/(1/(sd*(sd+1)))*(sd+3.758)/(sd+2);
disp(k);