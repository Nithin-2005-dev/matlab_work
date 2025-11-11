x1_initial = input('Enter initial value of x1: ');
x2_initial = input('Enter initial value of x2: ');
tol = 1e-4;

% Initialize
x1_next = x1_initial + 100;
x2_next = x2_initial + 100;
error = max(abs(x1_initial - x1_next), abs(x2_initial - x2_next));
k = 1;

while error > tol
    % Store previous values
    x1_prev = x1_initial;
    x2_prev = x2_initial;

    % Iterative formulas
    x1_next = 10 / (1 + x2_prev);
    x2_next = 6 - x1_next;

    % Compute error
    error = max(abs(x1_next - x1_prev), abs(x2_next - x2_prev));

    % Update for next iteration
    x1_initial = x1_next;
    x2_initial = x2_next;

    k = k + 1;
end

fprintf('Number of iterations = %d\n', k);
fprintf('Value of x1 = %.6f\n', x1_next);
fprintf('Value of x2 = %.6f\n', x2_next);
