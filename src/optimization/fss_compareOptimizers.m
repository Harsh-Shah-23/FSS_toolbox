function T = fss_compareOptimizers(cfg, nSeeds, quick)
%FSS_COMPAREOPTIMIZERS  PSO vs GA over several random seeds (random starts, no seeding with cfg.design).
%   T: struct with J (nSeeds x 2: PSO, GA), nPass, allPass (logical), time, nEval, designs. PASS/FAIL comes from
%   fss_checkSpecs on each result, not from convergence.
if nargin < 2, nSeeds = cfg.opt.nSeeds; end
if nargin < 3, quick = false; end
S = fss_designSpec(cfg); algos = {'PSO','GA'};
cfg.opt.pso.verbose = false; cfg.opt.ga.verbose = false;
T.J = zeros(nSeeds,2); T.nPass = zeros(nSeeds,2); T.allPass = false(nSeeds,2); T.time = zeros(nSeeds,2);
T.nEval = zeros(nSeeds,2); T.designs = cell(nSeeds,2); T.nTotal = 0;
for s = 1:nSeeds
    for a = 1:2
        r = fss_runOne(cfg, S, algos{a}, 100 + s, false, quick);
        T.J(s,a) = r.J; T.nPass(s,a) = r.report.nPass; T.allPass(s,a) = r.report.allPass;
        T.time(s,a) = r.time; T.nEval(s,a) = r.hist.nEval(end); T.designs{s,a} = r.design; T.nTotal = r.report.nTotal;
    end
end
T.algos = algos; T.seeds = 100 + (1:nSeeds);
fprintf('\nPSO vs GA over %d seeds (random starts):\n', nSeeds);
fprintf('  %-4s  J mean +/- std   J best    specs passed (mean/%d)  runs ALL-PASS   time[s]   evals\n', 'alg', T.nTotal);
for a = 1:2
    fprintf('  %-4s  %8.3g +/- %-8.3g %8.3g   %6.1f              %d/%d           %6.1f   %d\n', algos{a}, mean(T.J(:,a)), std(T.J(:,a)), min(T.J(:,a)), mean(T.nPass(:,a)), sum(T.allPass(:,a)), nSeeds, mean(T.time(:,a)), round(mean(T.nEval(:,a))));
end
end
