x=input('Enter the seq');
n=input('Enter the length of the sequence');
X=ifft(x,n);
stem(X,'filled','LineWidth',1.5);
xlabel('N');
ylabel('Amplitude');
title('INVERSE FAST FOURIER TRANSFORM');
display(X);