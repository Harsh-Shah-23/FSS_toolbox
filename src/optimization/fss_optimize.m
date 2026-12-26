function res = fss_optimize(cfg, quick)
%FSS_OPTIMIZE  PSO and GA on the configured topology/specification (supported topologies only).
%   Seeds both optimisers with cfg.design. Best result = most specs passed, then lowest cost.
%   After the run the PASS/FAIL report of the ACTUAL response is attached; success is never inferred
%   from convergence.   res.initial, res.pso, res.ga, res.best, res.bestName.
if nargin < 2, quick = false; end
info = fss_topologyInfo(cfg.topology);
if ~info.supported
    error('fss:unsupportedTopology', '%s: no verified analytical model; optimisation not available.', info.label);
end
if isempty(cfg.design), cfg.design = fss_generateGeometry(cfg); end
S = fss_designSpec(cfg);
res.cfg = cfg; res.S = S;
res.initial.design = cfg.design; res.initial.report = fss_checkSpecs(cfg, cfg.design);
res.initial.J = fss_cost(S.fromDesign(cfg.design), cfg, S);
res.pso = fss_runOne(cfg, S, 'PSO', cfg.opt.pso.seed, true, quick);
res.ga  = fss_runOne(cfg, S, 'GA',  cfg.opt.ga.seed,  true, quick);
sc = @(r) [-r.report.nPass, r.J];
a = sc(res.pso); b = sc(res.ga);
if a(1) < b(1) || (a(1) == b(1) && a(2) <= b(2)), res.best = res.pso; res.bestName = 'PSO'; else, res.best = res.ga; res.bestName = 'GA'; end
end
