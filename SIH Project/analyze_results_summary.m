function summary = analyze_results_summary(results)
% ANALYZE_RESULTS_SUMMARY  Classify detected reflections into fault types.
% Takes results produced by analyze_tdr_auto and returns a table summary.
%
% Classification logic:
%  - Positive RC large  -> Open (positive reflection)
%  - Negative RC large  -> Short (negative reflection)
%  - Large |RC| medium  -> Theft (major break / high partial)
%  - Smaller |RC|       -> Partial / Weak
%
% Returns table with columns: distance_m, rc_est, peak_val, fault_type, note

if nargin<1 || ~isstruct(results) || ~isfield(results,'detections')
    error('Provide results struct from analyze_tdr_auto with .detections table.');
end
T = results.detections;
if isempty(T)
    fprintf('No detections to summarize.\n');
    summary = table();
    return;
end

% thresholds (tunable)
thr_open = 0.55;    % rc >= -> Open
thr_short = -0.25;  % rc <= -> Short
thr_theft = 0.35;   % |rc| >= -> Theft
thr_partial = 0.15; % |rc| >= -> Partial

n = height(T);
fault_type = strings(n,1);
note = strings(n,1);
severity = strings(n,1);

for k=1:n
    rc = T.rc_est(k);
    a = abs(rc);
    if rc >= thr_open
        fault_type(k) = "Open";
        note(k) = "Open-circuit (positive reflection)";
        severity(k) = "High";
    elseif rc <= thr_short
        fault_type(k) = "Short";
        note(k) = "Short-circuit (negative reflection)";
        if a > 0.6, severity(k)="High"; else severity(k)="Medium"; end
    elseif a >= thr_theft
        fault_type(k) = "Theft";
        note(k) = "Large partial or break (probable theft/break)";
        severity(k) = "High";
    elseif a >= thr_partial
        fault_type(k) = "Partial";
        note(k) = "Partial impedance mismatch / degradation";
        severity(k) = "Medium";
    else
        fault_type(k) = "Weak";
        note(k) = "Minor reflection";
        severity(k) = "Low";
    end
end

out = T(:,{'distance_m','rc_est','peak_val'});
out.fault_type = fault_type;
out.note = note;
out.severity = severity;

% pick primary fault = highest severity then largest |rc|
% severity order: High > Medium > Low
sevScore = zeros(n,1);
sevScore(out.severity=="High") = 3;
sevScore(out.severity=="Medium") = 2;
sevScore(out.severity=="Low") = 1;

[~, idxBest] = max(sevScore .* (1 + abs(out.rc_est)));
primary = out(idxBest(1),:);

fprintf('\n=== FAULT SUMMARY ===\n');
disp(out);
fprintf('\nPRIMARY FAULT: %s at %.2f m (rc=%.3f) -- %s\n', primary.fault_type{1}, primary.distance_m, primary.rc_est, primary.severity{1});

summary = out;
assignin('base','tdr_summary',summary);

end
