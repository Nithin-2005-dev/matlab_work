% Solution of nonlinear algebraic equations using Gauss-Seidel (GS) Method
% with acceleration factor
% Take user input for initial guesses
x1_initial = input("Enter initial x1: ");  
x2_initial = input("Enter initial x2: ");
% Set the convergence criterion
error = 0.001;
%Set the acceleration factor
alpha=1.25;
% Initialize previous values for comparison in first iteration
x1_prev = x1_initial;
x2_prev = x2_initial;
% Initialize arrays to store values of x1, x2, and iterations
x1_vals = [];
x2_vals = [];
iterations = [];
% Store initial values
x1_vals(1) = x1_initial;
x2_vals(1) = x2_initial;
iterations(1) = 0;
% Initialize loop counter
i = 2;
% Arrays to store error at each iteration
error_x1 = [];
error_x2 = [];
% Start Gauss-Seidel iteration loop
while true
    % Gauss–Seidel update for x1
    x1_gs = 10 / (1 + x2_prev);  % normal GS formula
    x1_next = (1 - alpha) * x1_prev + alpha * x1_gs;
    % Gauss–Seidel update for x2
    x2_gs = 6 - x1_next;         % normal GS formula
    x2_next = (1 - alpha) * x2_prev + alpha * x2_gs;
    % Store computed x1 and x2 values
    x1_vals(i) = x1_next;
    x2_vals(i) = x2_next;
    % Store current iteration number
    iterations(i) = i - 1;
    % Compute errors for x1 and x2
    error_x1(i) = abs(x1_next - x1_prev);
    error_x2(i) = abs(x2_next - x2_prev);
    % Check if both errors are below the given tolerance — if so, stop iteration
    if abs(x1_next - x1_prev) < error && abs(x2_next - x2_prev) < error
        break;
    end
    % Update previous values for next iteration
    x1_prev = x1_next;
    x2_prev = x2_next;
    % Increment iteration counter
    i = i + 1;
end
% Display results after convergence
fprintf('Converged in %d iterations\n', i-1);
fprintf('x1 = %.4f\n', x1_next);
fprintf('x2 = %.4f\n', x2_next);
%---------------------- PLOTTING ----------------------%
% Plot x1 and x2 vs iterations to show convergence
figure
plot(iterations, x1_vals, 'r', 'LineWidth', 2);   % x1 in red
hold on;
plot(iterations, x2_vals, 'b--', 'LineWidth', 2); % x2 in dashed blue
xlabel('Iterations');
ylabel('x1 and x2 values');
title('Convergence of x1 and x2');
legend('x1', 'x2');
grid on;
% Plot error in x1 and x2 vs iterations
figure
plot(iterations, error_x1, 'r', 'LineWidth', 2);   % x1 error in red
hold on;
plot(iterations, error_x2, 'b--', 'LineWidth', 2); % x2 error in dashed blue
xlabel('Iterations');
ylabel('x1 and x2 errors');
title('Errors vs Iterations');
legend('Error of x1', 'Error of x2');
grid on;