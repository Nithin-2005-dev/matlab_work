range = input("Enter range: ");
shift = -input("Enter shift: ");

n = -range : range;                 % n-axis from -range to +range
delta_n = zeros(1, length(n));      % initialize with zeros

% find the index where n = shift
idx = find(n == shift);
if ~isempty(idx)
    delta_n(idx) = 1;               % set the delta at the shifted position
end

stem(n, delta_n);                   % plot
xlabel('n');
ylabel('\delta[n - shift]');
title('Shifted Unit Impulse');
