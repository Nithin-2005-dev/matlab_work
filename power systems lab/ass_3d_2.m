clc;
clear all;
close all;

% ========== 3-Bus Power System (Gauss-Seidel) ==========

% Bus data
% [Bus no.  V_init  delta   Pg   Qg   Pl   Ql   Type]
% Type: 1 = Slack, 2 = PQ, 3 = PV
Busdata = [
    1   1.0   0.0   0.0   0.0   0.0   0.0   1;    % Slack bus
    2   1.0   0.0   0.0   0.0   0.8   0.5   2;    % PQ bus
    3   1.0   0.0   0.5   0.0   0.0   0.0   3     % PV bus: P=0.5, |V|=1
];

% Line data [from  to  R  X]
linedata = [
    1   2   0    0.1;
    2   3   0    0.2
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
    for i = 2:nbus   % skip slack bus
        yv_sum = 0;
        for k = 1:nbus
            if i ~= k
                yv_sum = yv_sum + Y(i,k) * v(k);
            end
        end

        if type(i) == 2   % PQ bus
            v(i) = ( (P(i) - 1i*Q(i))/conj(v(i)) - yv_sum ) / Y(i,i);

        elseif type(i) == 3   % PV bus
            % Temporary update
            vtemp = ( (P(i) - 1i*Q(i))/conj(v(i)) - yv_sum ) / Y(i,i);
            % Enforce magnitude constraint
            v(i) = abs(Busdata(i,2)) * exp(1i*angle(vtemp));
            % Update Q using power balance
            Ii = 0;
            for k = 1:nbus
                Ii = Ii + Y(i,k)*v(k);
            end
            Si = v(i)*conj(Ii);
            Q(i) = -imag(Si);
        end
    end

    % Convergence check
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

%% Step 5: Convergence curve
figure;
plot(error_history,'o-','LineWidth',1.5);
xlabel('Iteration');
ylabel('Max Voltage Magnitude Change (pu)');
title('Convergence Curve - Gauss-Seidel (3-Bus System)');
grid on;

%% Step 6: Power flow calculations
fprintf('\n=== Line Power Flows ===\n');
for m = 1:nbranch
    i = fb(m);
    j = tb(m);
    Yij = -Y(i,j);  % line admittance

    Iij = (v(i) - v(j)) * Yij;   % current i -> j
    Iji = -Iij;                  % opposite direction

    Sij = v(i) * conj(Iij);      % power i -> j
    Sji = v(j) * conj(Iji);      % power j -> i
    Loss = Sij + Sji;            % total line loss

    fprintf('Line %d-%d:\n', i, j);
    fprintf('   P%d->%d = %.4f , Q%d->%d = %.4f\n', i, j, real(Sij), i, j, imag(Sij));
    fprintf('   P%d->%d = %.4f , Q%d->%d = %.4f\n', j, i, real(Sji), j, i, imag(Sji));
    fprintf('   Loss = %.4f + j%.4f\n\n', real(Loss), imag(Loss));
end

