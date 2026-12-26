function [curves, text] = fss_appCompare(state)
%FSS_APPCOMPARE  Button "Compare Initial vs Optimized": response curves (analytical) and dimension table.
if isempty(state.opt), error('fss:state', 'Run the optimisation first.'); end
cfg = state.cfg; cd = cfg.spec.conditions(1); f = linspace(cfg.spec.fRange(1), cfg.spec.fRange(2), 801);
o1 = fss_evaluateEM(cfg, state.initial, f, cd.theta, cd.pol);
o2 = fss_evaluateEM(cfg, state.opt.best.design, f, cd.theta, cd.pol);
curves = {struct('f', f, 'S21dB', o1.S21dB, 'S11dB', o1.S11dB, 'label', 'Initial (analytical LC)'), ...
          struct('f', f, 'S21dB', o2.S21dB, 'S11dB', o2.S11dB, 'label', ['Optimised ' state.opt.bestName ' (analytical LC)'])};
fn = fieldnames(state.initial); L = {sprintf('%-8s %10s %10s', 'dim (mm)', 'initial', 'optimised')};
for k = 1:numel(fn), L{end+1} = sprintf('%-8s %10.3f %10.3f', fn{k}, state.initial.(fn{k}), state.opt.best.design.(fn{k})); end %#ok<AGROW>
L{end+1} = sprintf('specs PASS: initial %d/%d -> optimised %d/%d', state.opt.initial.report.nPass, state.opt.initial.report.nTotal, state.opt.best.report.nPass, state.opt.best.report.nTotal);
text = strjoin(L, char(10));
end
