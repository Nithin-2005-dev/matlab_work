function results = tdr_detector_final2(simIn, varargin)
% TDR_DETECTOR_FINAL2
% Improved classifier: excludes launch/EOL from global maxEnv and uses SNR-based acceptance.
%
% Usage:
%  res = tdr_detector_final2(out.simout, 'fs',50e6, 'L_total',5000, ...
%        'use_LC',true,'L_per_km',1.5e-3,'C_per_km',7.5e-9, ...
%        'minProm',3,'localRefineSamples',6,'t_launch_ignore',2e-6, ...
%        'snrThreshold',8,'relThreshold',0.12,'plotOn',true);
%
% Key new parameters:
%  - t_launch_ignore : time (s) to treat as 'launch region' and exclude from maxEnv
%  - snrThreshold : absolute SNR threshold for acceptance (env/medianNoise)
%  - relThreshold : relative-to-maxEnv (after excluding launch/EOL) threshold

% ---------------- parse inputs ----------------
p = inputParser;
addRequired(p,'simIn');
addParameter(p,'fs',50e6,@(x)isnumeric(x)&&isscalar(x)&&x>0);
addParameter(p,'L_total',5000,@(x)isnumeric(x)&&isscalar(x)&&x>0);
addParameter(p,'v_manual',[],@(x) isempty(x) || (isnumeric(x)&&isscalar(x)&&x>0));
addParameter(p,'use_LC',false,@islogical);
addParameter(p,'L_per_km',[],@(x) isempty(x) || (isnumeric(x) && isscalar(x) && x>0));
addParameter(p,'C_per_km',[],@(x) isempty(x) || (isnumeric(x) && isscalar(x) && x>0));
addParameter(p,'minProm',3,@(x)isnumeric(x)&&isscalar(x)&&x>0);
addParameter(p,'localRefineSamples',6,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'plotOn',true,@islogical);
addParameter(p,'verbose',true,@islogical);
addParameter(p,'eolIgnorePct',5,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'consistencyFactor',1.2,@(x)isnumeric(x)&&isscalar(x)&&x>1);
% NEW params
addParameter(p,'t_launch_ignore',2e-6,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'snrThreshold',8,@(x)isnumeric(x)&&isscalar(x)&&x>0);
addParameter(p,'relThreshold',0.12,@(x)isnumeric(x)&&isscalar(x)&&x>0);
parse(p,simIn,varargin{:});

fs = p.Results.fs;
L_total = p.Results.L_total;
v_manual = p.Results.v_manual;
use_LC = p.Results.use_LC;
L_per_km = p.Results.L_per_km;
C_per_km = p.Results.C_per_km;
minPromFactor = p.Results.minProm;
localRefineSamples = round(p.Results.localRefineSamples);
doPlot = p.Results.plotOn;
verbose = p.Results.verbose;
eolIgnorePct = p.Results.eolIgnorePct;
consistencyFactor = p.Results.consistencyFactor;
t_launch_ignore = p.Results.t_launch_ignore;
snrThreshold = p.Results.snrThreshold;
relThreshold = p.Results.relThreshold;

% ---------------- extract waveform/time -------------
if istimetable(simIn) || isstruct(simIn) || isa(simIn,'timeseries')
    if isstruct(simIn)
        if isfield(simIn,'simout') && (isstruct(simIn.simout) || isa(simIn.simout,'timeseries')), src = simIn.simout; else src = simIn; end
    else src = simIn; end
    if isa(src,'timeseries'), y = double(src.Data(:)); t = double(src.Time(:));
    elseif isfield(src,'Time') && isfield(src,'Data'), t = double(src.Time(:)); y = double(src.Data(:));
    elseif isfield(src,'time') && isfield(src,'signals') && isfield(src.signals,'values'), t = double(src.time(:)); y = double(src.signals.values(:));
    else error('Cannot extract Time/Data from simIn.'); end
else
    if ~isvector(simIn), error('Numeric simIn must be a vector.'); end
    y = double(simIn(:));
    N = numel(y);
    t = (0:N-1).' / fs;
end
N = numel(y); dt = 1/fs;
y = y - median(y);

% ---------------- compute v from LC if requested (no estimation) -----------
v_lc = [];
if use_LC
    if isempty(L_per_km) || isempty(C_per_km), error('use_LC true but L_per_km or C_per_km not provided.'); end
    L_m = L_per_km / 1000; C_m = C_per_km / 1000;
    v_lc = 1 / sqrt(L_m * C_m);
    if verbose, fprintf('Computed v_from_LC = %.10g m/s\n', v_lc); end
end

% ---------------- envelope & peaks ----------------
env = abs(hilbert(y));
noiseFloor = median(env);
promThreshold = max(minPromFactor * noiseFloor, 1e-12);
minDistSamples = max(1, round(0.5e-6 * fs));
[envPeaks, locEnv] = findpeaks(env, 'MinPeakProminence', promThreshold, 'MinPeakDistance', minDistSamples);
if isempty(locEnv)
    fallbackProm = max(1.5 * noiseFloor, 1e-12);
    [envPeaks, locEnv] = findpeaks(env, 'MinPeakProminence', fallbackProm, 'MinPeakDistance', minDistSamples);
end
if isempty(locEnv)
    warning('No envelope peaks detected. Returning empty.');
    results = struct('peaks',table(),'v_used',[],'v_est',[],'v_lc',v_lc,'summary','No peaks'); return;
end

% ---------------- refine signed amplitude ----------------
nPeaks = numel(locEnv);
signedAmp = zeros(nPeaks,1);
signedIdx = zeros(nPeaks,1);
for k=1:nPeaks
    idx = locEnv(k);
    lo = max(1, idx - localRefineSamples);
    hi = min(N, idx + localRefineSamples);
    [mx, imx] = max(y(lo:hi)); [mn, imn] = min(y(lo:hi));
    if abs(mn) > abs(mx)
        signedAmp(k) = mn; signedIdx(k) = lo + imn - 1;
    else
        signedAmp(k) = mx; signedIdx(k) = lo + imx - 1;
    end
end
tAll = (locEnv - 1) / fs;
envAtPeak = env(locEnv);

% ---------------- EOL detection only if allowed (same rules as before) ----
idx_eol = []; t_eol = []; v_est = [];
if isempty(v_manual) && ~use_LC
    startIdx = max(1, round((100-eolIgnorePct)/100 * N));
    candidates = find(locEnv >= startIdx);
    if ~isempty(candidates)
        [~,kmax] = max(envAtPeak(candidates));
        chosen = candidates(kmax);
        idx_eol = locEnv(chosen); t_eol = tAll(chosen);
        v_est = 2 * L_total / t_eol;
        if verbose, fprintf('EOL candidate at t=%.6g s -> v_est = %.6g m/s (estimation).\n', t_eol, v_est); end
    end
else
    if verbose && (~isempty(v_manual) || use_LC), fprintf('EOL-based estimation skipped (NO ESTIMATION) because v_manual or use_LC provided.\n'); end
end

% ---------------- choose velocity ----------------
if ~isempty(v_manual), v_used = v_manual; mode_str = 'v_manual (user) used exactly (NO ESTIMATION)';
elseif ~isempty(v_lc), v_used = v_lc; mode_str = 'v_from_LC used exactly (NO ESTIMATION)';
elseif ~isempty(v_est), v_used = v_est; mode_str = 'v_est (EOL-based ESTIMATION used)';
else error('No velocity available: provide v_manual or use_LC with L/C or allow EOL estimation.'); end

% warn if v_manual inconsistent with EOL
if ~isempty(v_manual) && ~isempty(t_eol)
    L_from_v = v_manual * t_eol / 2;
    if (L_from_v > L_total * consistencyFactor) || (L_from_v < L_total / consistencyFactor)
        warning('v_manual inconsistent with EOL: v_manual => L=%.1f m (expected %.1f m).', L_from_v, L_total);
    end
end

% ---------------- new: compute maxEnv excluding launch & EOL for rel normalization ----
isLaunch = tAll <= t_launch_ignore; % boolean per peak
isEOLpeak = false(nPeaks,1);
if ~isempty(idx_eol)
    isEOLpeak(locEnv == idx_eol) = true;
end
mask_for_max = ~(isLaunch | isEOLpeak);
if any(mask_for_max)
    maxEnvNoLaunch = max(envAtPeak(mask_for_max));
else
    maxEnvNoLaunch = max(envAtPeak); % fallback
end
if isempty(maxEnvNoLaunch) || maxEnvNoLaunch==0, maxEnvNoLaunch = 1e-12; end
relAmp = envAtPeak / maxEnvNoLaunch;

% compute SNR per-peak (env / medianNoise)
snrPerPeak = envAtPeak ./ (noiseFloor + eps);

% ---------------- classification using combined SNR/rel rules --------------
classes = cell(nPeaks,1);
for k = 1:nPeaks
    a = signedAmp(k);
    r = relAmp(k);
    s = snrPerPeak(k);
    % Acceptance rule: significant if SNR >= threshold OR relAmp >= relThreshold
    isSignificant = (s >= snrThreshold) || (r >= relThreshold);
    if isSignificant
        if a > 0
            classes{k} = 'Open (significant)';
        else
            classes{k} = 'Short (significant)';
        end
    else
        classes{k} = 'weak/reflection (likely noise)';
    end
end

% compute distances and clamp
distances_raw = (v_used .* tAll) / 2;
distances_clamped = min(max(distances_raw, 0), L_total);

% build table
T = table(locEnv(:), tAll(:), distances_raw(:), distances_clamped(:), signedAmp(:), envAtPeak(:), relAmp(:), snrPerPeak(:), classes(:), isEOLpeak(:), isLaunch(:), ...
    'VariableNames', {'idx','time_s','distance_m_raw','distance_m','signed_amp','env','relEnv','snr','classification','isEOLpeak','isLaunch'});

% ---------------- final summary ----------------
isWeak = contains(T.classification,'weak','IgnoreCase',true);
isFault = (~isWeak) & (~T.isEOLpeak);
faultIdx = find(isFault);

summaryLines = {};
summaryLines{end+1} = '===== FINAL TEST RESULT =====';
summaryLines{end+1} = sprintf('Velocity selection mode: %s', mode_str);
if ~isempty(t_eol), summaryLines{end+1} = sprintf('EOL (display) at t = %.6g s (sample %d).', t_eol, idx_eol); end
if ~isempty(v_manual), summaryLines{end+1} = sprintf('v_manual (user) = %.6g m/s (used exactly). NO ESTIMATION.', v_manual);
elseif ~isempty(v_lc), summaryLines{end+1} = sprintf('v_from_LC (computed) = %.6g m/s (used exactly). NO ESTIMATION.', v_lc);
elseif ~isempty(v_est), summaryLines{end+1} = sprintf('v_est (EOL-based) = %.6g m/s (used; ESTIMATION).', v_est); end

nSegments = 4; segLength = L_total / nSegments;
if isempty(faultIdx)
    summaryLines{end+1} = 'RESULT: OK — no significant faults detected (after EOL/launch removal).';
else
    summaryLines{end+1} = sprintf('RESULT: ALERT — %d significant reflection(s) detected:', numel(faultIdx));
    for ii = 1:numel(faultIdx)
        k = faultIdx(ii);
        d = T.distance_m(k); d = max(0,min(d,L_total));
        seg = min(nSegments, max(1, ceil(d/segLength)));
        cls = T.classification{k}; if iscell(cls), clsstr=cls{1}; else clsstr=char(cls); end
        summaryLines{end+1} = sprintf('  - %s at %.1f m (segment %d/%d)  [env=%.3g relAmp=%.3g snr=%.3g]', clsstr, d, seg, nSegments, T.env(k), T.relEnv(k), T.snr(k));
    end
end
summaryLines{end+1} = '==============================';
for i=1:numel(summaryLines), fprintf('%s\n', summaryLines{i}); end

% ---------------- plotting ----------------
if doPlot
    figure('Name','TDR detection final2','Units','normalized','Position',[0.05 0.05 0.85 0.7]);
    subplot(2,1,1); plot(t*1e6,y); grid on; title('Raw received signal'); xlabel('Time (\mus)'); ylabel('Signal'); xlim([0 t(end)*1e6]); hold on;
    for k=1:height(T)
        if T.signed_amp(k) > 0, plot(T.time_s(k)*1e6, T.signed_amp(k),'r.','MarkerSize',12); else plot(T.time_s(k)*1e6, T.signed_amp(k),'k.','MarkerSize',12); end
    end
    hold off;
    subplot(2,1,2); plot(t*1e6, env); hold on; grid on; title('Detected reflections (envelope)'); xlabel('Time (\mus)'); ylabel('Envelope'); xlim([0 t(end)*1e6]);
    scatter(T.time_s*1e6, T.env, 60, 'r','filled');
    for k=1:height(T)
        cls = T.classification{k}; if iscell(cls), clsstr=cls{1}; else clsstr=char(cls); end
        lab = sprintf('%.0fm\n%s\nrel=%.3g snr=%.1f', round(T.distance_m(k)), clsstr, T.relEnv(k), T.snr(k));
        text(T.time_s(k)*1e6, T.env(k)*1.02, lab, 'HorizontalAlignment','center','FontSize',8);
    end
    if ~isempty(idx_eol), try xline(t_eol*1e6,'--k','EOL','LabelOrientation','aligned','LabelHorizontalAlignment','center'); catch, yl=ylim; plot([t_eol t_eol]*1e6, yl,'--k'); text(t_eol*1e6, yl(2)*0.95, 'EOL'); end, end
    hold off;
end

% ---------------- return results ----------------
results = struct();
results.peaks = T;
results.v_used = v_used;
results.v_est = v_est;
results.v_lc = v_lc;
results.v_manual_provided = ~isempty(v_manual);
results.t_eol = t_eol;
results.idx_eol = idx_eol;
results.envelope = env;
results.t = t;
results.y = y;
results.summary = strjoin(summaryLines, sprintf('\n'));
end

% helper
function out = ternary(cond,a,b), if cond, out=a; else out=b; 
end
end
res = tdr_detector_final2(out.simout, 'fs',50e6, 'L_total',5000, ...
      'use_LC', true, 'L_per_km',1.5e-3, 'C_per_km',7.5e-9, ...
      'minProm', 3, 'localRefineSamples', 6, ...
      't_launch_ignore', 2e-6, 'snrThreshold', 8, 'relThreshold', 0.12, 'plotOn', true);