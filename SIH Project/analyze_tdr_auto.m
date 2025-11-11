function results = analyze_tdr_auto(varargin)
% ANALYZE_TDR_AUTO  Auto-detect TDR reflections & estimate RC with polarity.
% Usage:
%   results = analyze_tdr_auto('simout_var','simout', 'calib_peak',7.358, ...
%                              'v',2.98e8, 'total_length',5000, 'plot_on', true);
%
% Recognized name/value parameters:
%   'simout_var'   : name of variable in base workspace containing timeseries
%                    default: 'simout' (also accepts 'out' SimulationOutput)
%   'transmit_var' : name of transmit timeseries for matched filtering (optional)
%   'calib_peak'   : numeric calibration amplitude used to scale reflection coeff
%                    default: [] (auto fallback to peak of tx or max|y|)
%   'v'            : wave velocity in m/s (default 2.98e8)
%   'Ts'           : default sample spacing (used if no time vector) default 20e-9
%   'total_length' : fence length in meters (default 5000)
%   'plot_on'      : true/false (default true)
%   'peak_threshold_frac' : fraction of peak to set threshold (default 0.05)
%
% Returns results struct with fields:
%  .t, .y, .mf (processed envelope or matched filter), .detections (table)
%
% The function is robust to many simout formats (timeseries, Nx2 numeric,
% SimulationOutput containing timeseries, or struct(Time,Data)).

% ----------- parse inputs -----------
p = inputParser;
addParameter(p,'simout_var','simout',@(x)ischar(x)||isstring(x));
addParameter(p,'transmit_var','',@(x)ischar(x)||isstring(x));
addParameter(p,'calib_peak',[],@isnumeric);
addParameter(p,'v',2.98e8,@(x)isnumeric(x)&&x>0);
addParameter(p,'Ts',20e-9,@(x)isnumeric(x)&&x>0);
addParameter(p,'total_length',5000,@isnumeric);
addParameter(p,'plot_on',true,@islogical);
addParameter(p,'peak_threshold_frac',0.05,@isnumeric);
addParameter(p,'min_peak_dist_m',2,@isnumeric);
addParameter(p,'max_peaks',300,@isnumeric);
parse(p,varargin{:});
prm = p.Results;

results.params = prm;

% ----------- obtain simout object from base workspace -----------
sim_ts = [];
simname = char(prm.simout_var);

% If user passed the name of a SimulationOutput (e.g. 'out'), try to extract.
if evalin('base', sprintf('exist(''%s'',''var'')', simname))
    try
        candidate = evalin('base', simname);
    catch
        candidate = [];
    end
else
    candidate = [];
end

% Heuristics for extracting timeseries/data:
sim_ts = extract_candidate_timeseries(candidate, prm.Ts);

% If not found yet, try to find the first reasonable timeseries in workspace
if isempty(sim_ts)
            candidate = evalin('base', 'out');
            sim_ts = extract_candidate_timeseries(candidate.simout, prm.Ts);
end

if isempty(sim_ts)
    error('analyze_tdr_auto:NoSimout', 'Could not find a timeseries or Nx2 signal in workspace. Place your receive signal as "simout" timeseries or Nx2 array.');
end

% ----------- unpack time & data -----------
[t, y] = unpack_simout(sim_ts, prm.Ts);
t = t(:);
y = double(y(:));
nt = numel(t);
if nt < 3
    error('analyze_tdr_auto:ShortSignal', 'Signal too short.');
end
fs = 1/mean(diff(t));
results.t = t; results.y = y;
fprintf('Signal extracted: %d samples, fs=%.3e Hz, duration=%.6g s\n', nt, fs, t(end)-t(1));

% ----------- compute matched filter if tx provided, else envelope -----------
useMF = false; mf_out = [];
txsig = [];
if ~isempty(prm.transmit_var) && evalin('base',sprintf('exist(''%s'',''var'')',char(prm.transmit_var)))
    try
        tx = evalin('base', char(prm.transmit_var));
        [ttx, txd] = unpack_simout(tx, prm.Ts);
        txsig = double(txd(:));
        if numel(txsig)>1
            % matched filter conv (same length)
            y0 = y - mean(y(1:min(10,round(0.01*nt))));
            mf_raw = conv(y0, flipud(txsig),'same');
            Etx = max(sum(txsig.^2),1);
            mf_out = mf_raw / Etx;
            useMF = true;
            fprintf('Matched filter applied using transmit var "%s".\n', char(prm.transmit_var));
        end
    catch
        useMF = false;
    end
end

if ~useMF
    % bandpass then envelope
    try
        fl = 1e3; fh = min(0.45*fs, fs/2 - 1);
        if fl < fh
            [b,a] = butter(3, [fl fh]/(fs/2));
            ybp = filtfilt(b,a,y);
        else
            ybp = y;
        end
    catch
        ybp = y;
    end
    mf_out = abs(hilbert(ybp));
end
results.mf = mf_out;

% ----------- set calibration factor -----------
calib_peak = prm.calib_peak;
if isempty(calib_peak)
    % if txsig exists, use its max absolute as calibration, else use max envelope
    if ~isempty(txsig)
        calib_peak = max(abs(txsig));
    else
        calib_peak = max(abs(y));
    end
    if calib_peak <= 0, calib_peak = 1; end
end
results.calib_peak = calib_peak;
fprintf('Using calib_peak = %.6g\n', calib_peak);

% ----------- detect peaks -----------
% threshold: combination of noise and peak fraction
baseN = max(5, min(round(0.01*nt), 1000));
mu0 = mean(mf_out(1:baseN)); sigma0 = std(mf_out(1:baseN));
thr_noise = mu0 + 6*sigma0;
thr_frac = prm.peak_threshold_frac * max(mf_out);
thr = max(thr_noise, thr_frac, 1e-6);
min_peak_samples = max(1, round((2 * prm.min_peak_dist_m / prm.v) * fs));
prom = max( (0.02*max(mf_out)), 3*sigma0 );

% try findpeaks, fallback if error
try
    [pks, locs] = findpeaks(mf_out, 'MinPeakHeight', thr, 'MinPeakDistance', min_peak_samples, 'MinPeakProminence', prom);
catch
    [locs, pks] = fallback_findpeaks(mf_out, thr, min_peak_samples);
end

% remove peaks that are within initial transmit guard (where TX baseline exists)
guard_s = 1e-7; % small guard
guard_samples = min(nt-1, round(guard_s / mean(diff(t))));
valid_idx = find(locs > guard_samples);
locs = locs(valid_idx); pks = pks(valid_idx);

if isempty(locs)
    warning('No peaks found above threshold.');
    results.detections = table([],[],[],[],[],'VariableNames',{'idx','time_s','distance_m','rc_est','peak_val'});
    return;
end

% limit peaks
if numel(locs) > prm.max_peaks
    locs = locs(1:prm.max_peaks); pks = pks(1:prm.max_peaks);
end

% ----------- refine peak times (quadratic interpolation) -----------
t_peaks = t(locs);
for ii=1:numel(locs)
    idx = locs(ii);
    if idx>1 && idx<nt
        y0 = mf_out(idx-1:idx+1);
        denom = (y0(1) - 2*y0(2) + y0(3));
        if denom~=0
            delta = 0.5*(y0(1)-y0(3))/denom;
            t_peaks(ii) = t(idx) + delta * mean(diff(t));
        end
    end
end

% ----------- distance & rc estimation (preserving sign) -----------
dists = (prm.v .* t_peaks) / 2;
rc_est = zeros(numel(locs),1);
for k=1:numel(locs)
    idx = locs(k);
    % signed local average of raw received signal (not envelope)
    local_val = mean(y(max(1,idx-2):min(nt,idx+2)));
    % scale by calib_peak (which should represent incident amplitude scale)
    rc_est(k) = local_val / max(abs(calib_peak), 1e-12);
end

% assemble detections table and sort by distance
T = table((1:numel(locs))', t_peaks, dists, rc_est, pks, ...
    'VariableNames',{'idx','time_s','distance_m','rc_est','peak_val'});
T = sortrows(T,'distance_m');

results.detections = T;

% ----------- plotting -----------
if prm.plot_on
    figure('Name','TDR Analysis','Units','normalized','Position',[0.05 0.05 0.85 0.75]);
    subplot(3,1,1);
    plot(t*1e6, y); xlabel('Time (\mus)'); ylabel('Signal'); title('Raw received signal'); grid on;
    subplot(3,1,2);
    plot(t*1e6, mf_out); hold on;
    plot(t(locs)*1e6, mf_out(locs),'ro','MarkerFaceColor','r');
    xline((2*prm.total_length/prm.v)*1e6,'--k','EOL');
    xlabel('Time (\mus)'); ylabel('Matched filter / Envelope'); title('Detected reflections'); grid on;
    subplot(3,1,3);
    if ~isempty(T)
        bar(T.distance_m, abs(T.peak_val));
        xlabel('Distance (m)'); ylabel('Peak val'); title('Reflections (distance vs peak)'); grid on;
    else
        plot([]); title('No reflections detected');
    end
end

end

% ----------------------
% Helper: extract candidate timeseries robustly
function sim_ts = extract_candidate_timeseries(candidate, default_Ts)
sim_ts = [];
try
    if isempty(candidate), return; end
    % If it's a Simulink.SimulationOutput (older or newer), try to extract first timeseries
    if isa(candidate, 'Simulink.SimulationOutput') || isstruct(candidate)
        % try getVariableNames -> some MATLAB versions have it
        try
            names = candidate.getVariableNames();
            for i=1:numel(names)
                try
                    val = candidate.get(names{i});
                    if ~isempty(val)
                        if isa(val,'timeseries') || (isnumeric(val) && (size(val,2)>=1))
                            sim_ts = val; return;
                        elseif isstruct(val) && isfield(val,'Time') && isfield(val,'Data')
                            sim_ts = val; return;
                        end
                    end
                catch
                end
            end
        catch
            % fallback: some SimulationOutput implement properties
            try
                props = fields(candidate);
                for i=1:numel(props)
                    val = candidate.(props{i});
                    if isa(val,'timeseries') || (isnumeric(val) && (size(val,2)>=1))
                        sim_ts = val; return;
                    elseif isstruct(val) && isfield(val,'Time') && isfield(val,'Data')
                        sim_ts = val; return;
                    end
                end
            catch
            end
        end
    end

    % If candidate is timeseries, numeric array, or struct(Time,Data), return it
    if isa(candidate,'timeseries') || (isstruct(candidate) && isfield(candidate,'Time') && isfield(candidate,'Data')) || isnumeric(candidate)
        sim_ts = candidate;
    else
        sim_ts = [];
    end
catch
    sim_ts = [];
end
end

% ----------------------
% Helper: unpack_simout
function [tvec, yvec] = unpack_simout(sim_ts, default_Ts)
tvec=[]; yvec=[];
try
    if isa(sim_ts,'timeseries')
        tvec = sim_ts.Time(:); yvec = sim_ts.Data; return;
    end
catch
end
if isstruct(sim_ts) && isfield(sim_ts,'Time') && isfield(sim_ts,'Data')
    tvec = sim_ts.Time(:); yvec = sim_ts.Data; return;
end
if isnumeric(sim_ts)
    [r,c] = size(sim_ts);
    if c>=2
        tvec = sim_ts(:,1); yvec = sim_ts(:,2); return;
    else
        yvec = sim_ts(:); tvec = (0:length(yvec)-1)' * default_Ts; return;
    end
end
% fallback: try to use object property Values
try
    if isobject(sim_ts) && isprop(sim_ts,'Values')
        vals = sim_ts.Values;
        if isa(vals,'timeseries')
            tvec = vals.Time(:); yvec = vals.Data; return;
        elseif isnumeric(vals) && size(vals,2)>=2
            tvec = vals(:,1); yvec = vals(:,2:end); return;
        end
    end
catch
end
error('unpack_simout: unsupported simout format');
end

% ----------------------
% Helper: fallback_findpeaks (simple)
function [idx, vals] = fallback_findpeaks(env, thr, min_samples)
idx = []; vals = [];
N = numel(env);
for i=2:N-1
    if env(i) > thr && env(i) > env(i-1) && env(i) >= env(i+1)
        idx(end+1)=i; vals(end+1)=env(i); %#ok<AGROW>
    end
end
if isempty(idx), return; end
% enforce min distance
keep = true(size(idx));
last = idx(1);
for k=2:numel(idx)
    if idx(k)-last < min_samples
        if vals(k) > vals(k-1)
            keep(k-1) = false; last = idx(k);
        else
            keep(k) = false;
        end
    else
        last = idx(k);
    end
end
idx = idx(keep); vals = vals(keep);
end
