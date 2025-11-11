%% Parameters
fs = 44100;            % Sampling frequency (Hz)
delayTime = 0.3;       % Delay in seconds
gain = 0.5;            % Echo gain (0 < gain < 1)

%% Load audio
[x, fs] = audioread('input.wav');  % Mono or stereo
x = x(:,1);                        % Use first channel if stereo

%% Circular buffer setup
delaySamples = round(delayTime * fs);  % Convert delay time to samples
buffer = zeros(delaySamples, 1);       % Circular buffer
bufferIndex = 1;                        % Write position in buffer

y = zeros(size(x));                     % Output audio

%% Process samples
for n = 1:length(x)
    delayedSample = buffer(bufferIndex);      % Get delayed sample
    y(n) = x(n) + gain * delayedSample;      % Add echo
    buffer(bufferIndex) = x(n);              % Store current sample in buffer
    bufferIndex = bufferIndex + 1;
    if bufferIndex > delaySamples
        bufferIndex = 1;                     % Wrap around
    end
end

%% Normalize output
y = y / max(abs(y));

%% Play audio
sound(y, fs);

%% Plot original vs echoed signal
t = (0:length(x)-1)/fs;  % Time vector

figure;
plot(t, x, 'b', 'LineWidth', 1);
hold on;
plot(t, y, 'r', 'LineWidth', 1);
xlabel('Time (s)');
ylabel('Amplitude');
title('Original Signal (Blue) and Echoed Signal (Red)');
legend('Original', 'Echoed');
grid on;
xlim([0 min(5, t(end))]); % Zoom into first 2 seconds for clarity