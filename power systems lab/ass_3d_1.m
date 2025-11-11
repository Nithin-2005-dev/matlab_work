
clc;
clear all;
close all;

% ========== 2-Bus Power System (Gauss-Seidel) ==========

% Bus data
% [Bus no.  V_init  delta   Pg   Qg   Pl   Ql   Type]
% Type: 1 = Slack, 2 = PQ
Busdata = [
    1   1.0   0.0   0.0   0.0   0.0   0.0   1;   % Slack bus
    2   1.0   0.0   0.0   0.0   0.8   0.5   2    % PQ bus
];

% Line data [from  to  R  X]
linedata = [
    1   2   0   0.1   % line between bus1 and bus2
];

%% Step 1: Form Y-bus
fb = linedata(:,1);
tb = linedata(:,2);
R  = linedata(:,3);
X  = linedata(:,4);

z = R + 1i*X;
y = 1./z;

nbus = max(max(fb), max(tb));
nbranch = length(fb);
Y = zeros(nbus,nbus);

for i=1:nbranch
    Y(fb(i),fb(i)) = Y(fb(i),fb(i)) + y(i);
    Y(tb(i),tb(i)) = Y(tb(i),tb(i)) + y(i);
    Y(fb(i),tb(i)) = Y(fb(i),tb(i)) - y(i);
    Y(tb(i),fb(i)) = Y(tb(i),fb(i)) - y(i);
end

disp('Y-bus matrix:')
disp(Y);

%% Step 2: Assign variables
v    = Busdata(:,2);
d    = Busdata(:,3);
Pg   = Busdata(:,4);
Qg   = Busdata(:,5);
Pl   = Busdata(:,6);
Ql   = Busdata(:,7);
type = Busdata(:,8);

P = Pg - Pl;   % Net active power
Q = Qg - Ql;   % Net reactive power

v = v .* exp(1i*d*pi/180);  % convert to complex voltages
vprev = v;
iter = 0;
tolerance = 1;
error_history = [];

%% Step 3: Gauss-Seidel Iteration
while (tolerance > 1e-4)
    for i = 2:nbus   % only PQ bus updates
        yv_sum = 0;
        for k = 1:nbus
            if i ~= k
                yv_sum = yv_sum + Y(i,k) * v(k);
            end
        end
        % PQ bus update
        v(i) = ( (P(i) - 1i*Q(i))/conj(v(i)) - yv_sum ) / Y(i,i);
    end

    tolerance = max(abs(abs(v) - abs(vprev)));
    error_history(end+1) = tolerance;
    vprev = v;
    iter = iter + 1;
end

%% Step 4: Results
disp('Final bus voltages:');
for i = 1:nbus
    fprintf('Bus %d: %.4f  %.4f°\n', i, abs(v(i)), rad2deg(angle(v(i))));
end
fprintf('Total iterations: %d\n', iter);

%% Step 5: Power flow calculation
Y12 = 1/(1i*0.1);
I12 = (v(1) - v(2)) * Y12;     % current from 1->2
S12 = v(1) * conj(I12);        % power from 1->2
S21 = v(2) * conj(-I12);       % power from 2->1
loss = S12 + S21;

fprintf('\nLine 1-2 power flow:\n');
fprintf('   P1->2 = %.4f, Q1->2 = %.4f\n', real(S12), imag(S12));
fprintf('   P2->1 = %.4f, Q2->1 = %.4f\n', real(S21), imag(S21));
fprintf('   Loss  = %.4f + j%.4f\n', real(loss), imag(loss));

%% Step 6: Convergence curve
figure;
plot(error_history,'o-','LineWidth',1.5);
xlabel('Iteration');
ylabel('Max Voltage Magnitude Change (pu)');
title('Convergence Curve - Gauss-Seidel (2-Bus System)');
grid on;
