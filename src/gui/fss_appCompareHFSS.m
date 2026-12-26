function [state, cmp, text] = fss_appCompareHFSS(state, calibrate)
%FSS_APPCOMPAREHFSS  Button "Compare Analytical vs HFSS": resonance error and RMSE; optional calibration (category 2).
if nargin < 2, calibrate = false; end
if ~isfield(state, 'hf') || isempty(state.hf), error('fss:state', 'Import HFSS results first.'); end
d = state.cfg.design; if ~isempty(state.opt), d = state.opt.best.design; end
if isempty(d), error('fss:state', 'Generate the geometry first.'); end
cmp = fss_compareHFSS(state.cfg, d, state.hf, '', false);
if ishandle(cmp.fig), close(cmp.fig); end
L = {sprintf('%s vs %s', cmp.modelLabel, cmp.refLabel)};
for k = 1:size(cmp.res, 1), L{end+1} = sprintf('band %d: target %.3f GHz | model %.3f | reference %.3f | error %.1f MHz', k, cmp.res(k,1)/1e9, cmp.res(k,2)/1e9, cmp.res(k,3)/1e9, cmp.res(k,4)); end %#ok<AGROW>
L{end+1} = sprintf('S21 RMSE %.2f dB (max %.2f dB), S11 RMSE %.2f dB', cmp.rmse21, cmp.max21, cmp.rmse11);
if calibrate
    [cfgCal, cal] = fss_calibrateFromHFSS(state.cfg, d, state.hf);
    state.cfgCal = cfgCal;
    L{end+1} = sprintf('Calibration (category 2, empirical fit): S21 RMSE %.2f -> %.2f dB', cal.rmseBefore, cal.rmseAfter);
end
text = strjoin(L, char(10));
end
