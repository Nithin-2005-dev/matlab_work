s = tf('s');

%% q1
figure;
Gs = 1/(s+1);
rlocus(Gs);
sgrid;
title('Root Locus - Q1: 1/(s+1)');

%% q3
figure;
Gs = 1/((s+1)*(s+2)*(s+3));
rlocus(Gs);
sgrid;
title('Root Locus - Q3: 1/((s+1)(s+2)(s+3))');

%% q5
figure;
Gs = (s+0.5)/(s*(s+1)*(s+2));
rlocus(Gs);
sgrid;
title('Root Locus - Q5: (s+0.5)/(s(s+1)(s+2))');

%% q7
figure;
Gs = (s-4)/((s+1)*(s+2)*(s+3));
rlocus(Gs);
sgrid;
title('Root Locus - Q7: (s-4)/((s+1)(s+2)(s+3))');

%% q9
figure;
Gs = 1/s^2;
rlocus(Gs);
sgrid;
title('Root Locus - Q9: 1/s^2');

%% q11
figure;
Gs = (s+1)/(s^2*(s+9));
rlocus(Gs);
sgrid;
title('Root Locus - Q11: (s+1)/(s^2(s+9))');

%% q13
figure;
Gs = 1/(s*(s^2+4*s+5));
rlocus(Gs);
sgrid;
title('Root Locus - Q13: 1/(s(s^2+4s+5))');

%% q15
figure;
Gs = 1/(s*(s+3)*(s^2+2*s+2));
rlocus(Gs);
sgrid;
title('Root Locus - Q15: 1/(s(s+3)(s^2+2s+2))');

%% q17
figure;
Gs = 1/(s*(s+2)*(s^2+2*s+5));
rlocus(Gs);
sgrid;
title('Root Locus - Q17: 1/(s(s+2)(s^2+2s+5))');

%% q19
figure;
Gs = (s^2+2*s+4)/(s^2*(s+2)*(s+1));
rlocus(Gs);
sgrid;
title('Root Locus - Q19: (s^2+2s+4)/(s^2(s+2)(s+1))');
