x=input('Enter the seq');
n=input('Enter the length of the sequence');
X=fft(x,n);
stem(X,'filled','LineWidth',1.5);
xlabel('N');
ylabel('Amplitude');
title('FAST FOURIER TRANSFORM');
display(X);