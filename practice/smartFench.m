%% Smart Fence Simulation in Simulink
% Run this script in MATLAB. It will auto-build the model.

model = 'SmartFence';
new_system(model);
open_system(model);

%% Add Blocks
add_block('simulink/Sources/Pulse Generator',[model '/Pulse']);
set_param([model '/Pulse'], ...
    'Amplitude','100', ...        % Scaled down energizer voltage
    'Period','1', ...             % 1 Hz repetition
    'PulseWidth','0.025', ...     % 25 ms width (scaled pulse)
    'TimeOffset','0');

% RC Ladder (Fence line model: simple R and C)
add_block('simscape/Foundation/Electrical/Electrical Elements/Series RLC Branch',[model '/FenceRC']);
set_param([model '/FenceRC'], 'BranchType','RC', ...
    'Resistance','20', ...       % Total resistance (Ohm)
    'Capacitance','3e-8');       % Total capacitance (30 nF)

% Fault Switch (short circuit option)
add_block('simscape/Foundation/Electrical/Electrical Elements/Switch',[model '/FaultSwitch']);
set_param([model '/FaultSwitch'], ...
    'Ron','0.1', ...
    'Goff','1e-6');

% Fault Load (simulate illegal tap/load)
add_block('simscape/Foundation/Electrical/Electrical Elements/Resistor',[model '/TapLoad']);
set_param([model '/TapLoad'],'Resistance','200');

% Voltage & Current Measurements
add_block('simscape/Foundation/Electrical/Electrical Sensors/Voltage Sensor',[model '/Vmeas']);
add_block('simscape/Foundation/Electrical/Electrical Sensors/Current Sensor',[model '/Imeas']);

% Ground
add_block('simscape/Foundation/Electrical/Electrical Elements/Electrical Reference',[model '/Ground']);

% Scopes
add_block('simulink/Sinks/Scope',[model '/ScopeV']);
add_block('simulink/Sinks/Scope',[model '/ScopeI']);

%% Connect Blocks
add_line(model,'Pulse/1','FenceRC/1');
add_line(model,'FenceRC/2','Vmeas/1');
add_line(model,'Vmeas/2','Imeas/1');
add_line(model,'Imeas/2','FaultSwitch/1');
add_line(model,'FaultSwitch/2','TapLoad/1');
add_line(model,'TapLoad/2','Ground/1');

add_line(model,'Vmeas/1','ScopeV/1','autorouting','on');
add_line(model,'Imeas/1','ScopeI/1','autorouting','on');

%% Save and Run
save_system(model);
disp('Smart Fence model created. Open Simulink and run simulation.');
