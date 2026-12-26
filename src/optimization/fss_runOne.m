function r = fss_runOne(cfg, S, algo, seed, useInit, quick)
%FSS_RUNONE  One optimiser run ('PSO' or 'GA'); returns design, cost, history, time and the PASS/FAIL report
%   computed from the actual analytical response of the result.
fun = @(x) fss_cost(x, cfg, S);
x0 = [];
if useInit && ~isempty(cfg.design), x0 = S.fromDesign(cfg.design); end
tic;
if strcmpi(algo, 'PSO')
    o = cfg.opt.pso; o.seed = seed; if quick, o.nPop = 20; o.nIter = 30; end
    if ~isempty(x0), o.x0 = x0; end
    [x, J, h] = fss_pso(fun, S.lb, S.ub, o);
else
    o = cfg.opt.ga; o.seed = seed; if quick, o.nPop = 24; o.nGen = 25; end
    if ~isempty(x0), o.x0 = x0; end
    [x, J, h] = fss_ga(fun, S.lb, S.ub, o);
end
r.algo = upper(algo); r.seed = seed; r.x = x; r.J = J; r.hist = h; r.time = toc;
r.design = S.toDesign(x);
r.report = fss_checkSpecs(cfg, r.design);
[~, r.info] = fss_cost(x, cfg, S);
end
