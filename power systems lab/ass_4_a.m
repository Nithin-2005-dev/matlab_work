clc; clear; close all;

% =========================
% Economic Load Dispatch (ELD) using Lambda Iteration
% Problem 4(a)
% =========================

% Generator cost coefficients
a = [510 310 18];            % Constant cost term
b = [7.2 7.85 7.97];         % Linear cost term
c = [0.00142 0.00194 0.0082];% Quadratic cost term

% Load demand (MW)
Pdemand = 800;

% Sensitivity factor dP/dλ
dP_dLambda = sum(1./(2*c));

% Initialization
numGen = length(a);          % Number of generators
Pg = zeros(numGen,1);        % Power generation (MW)
lambda = 6.0;                % Initial guess for lambda
tol = 0.01;                  % Convergence tolerance
iter = 1;                    % Iteration counter
mismatch = 100;              % Initial power mismatch

lambda_history = [];         % To store lambda per iteration
cost_history = [];           % To store total cost per iteration

% Display header
fprintf('Iter\t Lambda\t\t P1(MW)\t\t P2(MW)\t\t P3(MW)\t\t Total Cost ($/hr)\n')

% =========================
% Iterative Lambda Process
% =========================
while(abs(mismatch) > tol)
    totalGen = 0;
    
    % Calculate generation of each unit
    for g = 1:numGen
        Pg(g) = (lambda - b(g)) / (2*c(g));
        totalGen = totalGen + Pg(g);
    end
    
    % Power mismatch
    mismatch = Pdemand - totalGen;
    
    % Compute cost of each generator
    fuelCost = zeros(numGen,1);
    for g = 1:numGen
        fuelCost(g) = a(g) + b(g)*Pg(g) + c(g)*(Pg(g)^2);
    end
    
    % Store history for plotting
    cost_history(end+1) = sum(fuelCost);
    lambda_history(end+1) = lambda;
    
    % Print iteration details
    fprintf('%d\t\t %.4f\t\t %.2f\t\t %.2f\t\t %.2f\t\t %.2f\n', ...
        iter, lambda, Pg(1), Pg(2), Pg(3), sum(fuelCost));
    
    % Update lambda
    lambda = lambda + mismatch/(2*dP_dLambda);
    
    iter = iter + 1;
end

% =========================
% Plot Convergence
% =========================
figure;
plot(cost_history,'o-b','LineWidth',1.5,'MarkerSize',6);
xlabel('Iteration');
ylabel('Total Fuel Cost ($/hr)');
title('Convergence of Total Fuel Cost vs Iteration (4a)');
grid on;

% =========================
% Final Results
% =========================
disp('---------------- Final Results ----------------');
disp(['Final Lambda        = ', num2str(lambda)]);
disp(['Final Total Cost    = ', num2str(cost_history(end))]);
disp('Final Generator Outputs (MW):');
disp(Pg);
