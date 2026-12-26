function [state, text] = fss_appOptimize(state, quick, doMulti)
%FSS_APPOPTIMIZE  Button "Run Optimization": PSO + GA (+ optional PSO/GA seed comparison and Pareto sweep).
if nargin < 2, quick = false; end
if nargin < 3, doMulti = false; end
topo = fss_topologyInfo(state.cfg.topology);
if ~topo.supported, error('fss:unsupportedTopology', '%s: optimisation not available (no verified model).', topo.label); end
[ok, msgs] = fss_validateConfig(state.cfg);
if ~ok, error('fss:validation', '%s', strjoin(msgs, ' | ')); end
if isempty(state.cfg.design), [state, ~] = fss_appGenerate(state); end
state.cfg.opt.pso.verbose = false; state.cfg.opt.ga.verbose = false;
state.opt = fss_optimize(state.cfg, quick);
lines = {sprintf('Best optimiser: %s (J = %.4g; initial J = %.4g)', state.opt.bestName, state.opt.best.J, state.opt.initial.J)};
lines{end+1} = sprintf('PSO: J=%.4g, %d/%d specs PASS, %.1fs   |   GA: J=%.4g, %d/%d specs PASS, %.1fs', state.opt.pso.J, state.opt.pso.report.nPass, state.opt.pso.report.nTotal, state.opt.pso.time, state.opt.ga.J, state.opt.ga.report.nPass, state.opt.ga.report.nTotal, state.opt.ga.time);
lines = [lines, fss_reportString(['Optimised (' state.opt.bestName ')'], state.cfg, state.opt.best.design, state.opt.best.report)];
if doMulti
    state.cmpOpt = fss_compareOptimizers(state.cfg, state.cfg.opt.nSeeds, quick);
    state.pareto = fss_paretoSweep(state.cfg, state.cfg.opt.nPareto, quick);
    lines{end+1} = sprintf('Seed comparison done (%d seeds); Pareto sweep done (%d points, %d non-dominated).', state.cfg.opt.nSeeds, numel(state.pareto.lambda), sum(state.pareto.nondominated));
end
text = strjoin(lines, char(10));
end
