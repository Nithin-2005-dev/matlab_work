clc; clear;
% Number of buses
n = input('Enter number of buses: ');
% Branch data input
branch_data = [];
while true
    str = input('Enter [from, to, admittance] or N to stop: ', 's');
    if strcmpi(str, 'N')
        break;
    end
    
    % Replace things like j0.4 with 0+0.4j so MATLAB parses it
    str = regexprep(str, '(?<=\s|^)(j)([0-9.]+)', '0+$2j');
    vals = str2num(str); %#ok<ST2NM>
    
    if isempty(vals)
        warning('Invalid input, try again.');
        continue;
    end
    branch_data = [branch_data; vals];
end
% Initialize Y-bus
Ybus = zeros(n,n);
% Process branch data 
for k = 1:size(branch_data,1)
    from = branch_data(k,1);
    to = branch_data(k,2);
    y = branch_data(k,3); % already admittance

    if to ~= 0
        Ybus(from,to) = Ybus(from,to) - y;
        Ybus(to,from) = Ybus(to,from) - y;
        Ybus(from,from) = Ybus(from,from) + y;
        Ybus(to,to) = Ybus(to,to) + y;
    else
        Ybus(from,from) = Ybus(from,from) + y; % shunt to ground
    end
end
% Display result 
disp('Y-bus Matrix:');
disp(vpa(Ybus,4));
