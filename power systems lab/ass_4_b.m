clc; clear; close all;

% =========================
% Economic Load Dispatch (ELD) using Lambda Iteration
% Problem 4(b) - With Generator Limits
% =========================

% Generator cost coefficients
a = [510 310 18];             % Constant cost term
b = [7.2 7.85 7.97];          % Linear cost term
c = [0.00142 0.00194 0.00482];% Quadratic cost term

% Generator limits (MW)
Pmin = [150 100 50];
Pmax = [600 400 200];

% Load demand (MW)
Pdemand = 800;

% Initialization
numGen = length(a);           % Number of generators
Pg = zeros(numGen,1);         % Power outputs (MW)
lambda = 6.0;                 % Initial guess for lambda
tol = 0.01;                   % Convergence tolerance
iter = 1;                     % Iteration counter
mismatch = 100;               % Initial mismatch

lambda_history = [];          % Store lambda per iteration
cost_history   = [];          % Store total cost per iteration

% Display header
fprintf('Iter\t Lambda\t\t P1(MW)\t\t P2(MW)\t\t P3(MW)\t\t Total Cost ($/hr)\n')

% =========================
% Iterative Lambda Process (with limits)
% =========================
while(abs(mismatch) > tol && iter <= 20)
    totalGen = 0;
    
    % Calculate generation for each unit
    for g = 1:numGen
        Pg(g) = (lambda - b(g)) / (2 * c(g));
        
        % Enforce generator limits
        if Pg(g) < Pmin(g)
            Pg(g) = Pmin(g);
        elseif Pg(g) > Pmax(g)
            Pg(g) = Pmax(g);
        end
        
        totalGen = totalGen + Pg(g);
    end
    
    % Power mismatch
    mismatch = Pdemand - totalGen;
    
    % Compute generation cost for each unit
    fuelCost = zeros(numGen,1);
    for g = 1:numGen
        fuelCost(g) = a(g) + b(g)*Pg(g) + c(g)*(Pg(g)^2);
    end
    
    % Store history
    cost_history(end+1)   = sum(fuelCost);
    lambda_history(end+1) = lambda;
    
    % Print iteration details
    fprintf('%d\t\t %.4f\t\t %.2f\t\t %.2f\t\t %.2f\t\t %.2f\n', ...
        iter, lambda, Pg(1), Pg(2), Pg(3), sum(fuelCost));
    
    % Sensitivity factor dP/dλ
    dP_dLambda = sum(1 ./ (2*c));
    
    % Update lambda
    lambda = lambda + mismatch / (dP_dLambda);
    
    iter = iter + 1;
end

% =========================
% Plot Convergence
% =========================
figure;
plot(cost_history,'o-b','LineWidth',1.5,'MarkerSize',6);
xlabel('Iteration');
ylabel('Total Fuel Cost ($/hr)');
title('Convergence of Total Fuel Cost vs Iteration (4b - With Limits)');
grid on;

% =========================
% Final Results
% =========================
disp('---------------- Final Results ----------------');
disp(['Final Lambda        = ', num2str(lambda)]);
disp(['Final Total Cost    = ', num2str(cost_history(end))]);
disp('Final Generator Outputs (MW):');
disp(Pg);
