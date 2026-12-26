function P = fss_paretoSweep(cfg, nLambda, quick)
%FSS_PARETOSWEEP  Weighted-sum sweep for two competing objectives:
%   f_acc = accuracy cost (resonance + level + insertion loss + fabrication + geometry; bandwidth term excluded)
%   f_bw  = - mean fractional bandwidth (maximise bandwidth)
%   J(lambda) = (1-lambda) f_acc + lambda * 10 * f_bw ; one PSO run per lambda; non-dominated filter.
%   Weighted sums only find points on the convex part of the front (documented limitation).
if nargin < 2, nLambda = cfg.opt.nPareto; end
if nargin < 3, quick = false; end
if isempty(cfg.design), cfg.design = fss_generateGeometry(cfg); end
S = fss_designSpec(cfg); lam = linspace(0, 1, nLambda);
o = cfg.opt.pso; o.verbose = false; o.x0 = S.fromDesign(cfg.design);
if quick, o.nPop = 20; o.nIter = 30; end
P.lambda = lam; P.facc = zeros(nLambda,1); P.fbw = zeros(nLambda,1); P.designs = cell(nLambda,1); P.pass = false(nLambda,1);
for k = 1:nLambda
    o.seed = 200 + k;
    fun = @(x) paretoJ(x, cfg, S, lam(k));
    [x, ~] = fss_pso(fun, S.lb, S.ub, o);
    [~, inf_] = fss_cost(x, cfg, S);
    P.facc(k) = inf_.Jacc; P.fbw(k) = -inf_.bwFracMean; P.designs{k} = S.toDesign(x);
    P.pass(k) = fss_checkSpecs(cfg, P.designs{k}).allPass;
end
nd = true(nLambda,1);
for i = 1:nLambda
    for j = 1:nLambda
        if j ~= i && P.facc(j) <= P.facc(i) && P.fbw(j) <= P.fbw(i) && (P.facc(j) < P.facc(i) || P.fbw(j) < P.fbw(i)), nd(i) = false; end
    end
end
P.nondominated = nd;
fprintf('\nPareto sweep (%d lambda values): %d non-dominated points\n', nLambda, sum(nd));
for k = 1:nLambda
    fprintf('  lambda=%.2f  f_acc=%8.3g  mean fractional BW=%5.2f %%  %s%s\n', lam(k), P.facc(k), -100*P.fbw(k), iff(nd(k),'[non-dominated] ',''), iff(P.pass(k),'ALL-SPECS-PASS','specs not all met'));
end
end

function J = paretoJ(x, cfg, S, lam)
[~, i] = fss_cost(x, cfg, S);
if ~i.valid, J = 1e4; return; end
J = (1-lam)*i.Jacc + lam*10*(-i.bwFracMean);
end

function s = iff(c, a, b)
if c, s = a; else, s = b; end
end
