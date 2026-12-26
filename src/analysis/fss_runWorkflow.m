function out = fss_runWorkflow(cfg, name, opts)
%FSS_RUNWORKFLOW  Complete scripted workflow for one configuration; every number printed is category 1
%   (analytical) and every PASS/FAIL comes from the actual response. Outputs:
%     results/<name>/   log.txt, reports, HFSS export (CSV/py/guide), S-parameter CSV (analytical), results.mat
%     docs/figures/<name>/   PNG figures
%   opts: quick (short optimiser runs), multi (PSO/GA seed comparison + Pareto), visible, resultsDir, figDir.
if nargin < 3, opts = struct(); end
quick = fss_getField(opts, 'quick', false); multi = fss_getField(opts, 'multi', true); vis = fss_getField(opts, 'visible', false);
root = fss_projectRoot();
resDir = fss_getField(opts, 'resultsDir', fullfile(root, 'results', name));
figDir = fss_getField(opts, 'figDir', fullfile(root, 'docs', 'figures', name));
fss_ensureDir(resDir); fss_ensureDir(figDir);
diary off; logf = fullfile(resDir, 'log.txt'); if exist(logf, 'file'), delete(logf); end
diary(logf); diary on;
fprintf('##### %s | %s | %s #####\nAll predictions: analytical equivalent circuit (category 1). No HFSS data used.\n', name, cfg.topology, datestr(now));
[ok, msgs, warns] = fss_validateConfig(cfg);
if ~ok, diary off; error('fss:validation', '%s', strjoin(msgs, ' | ')); end
for k = 1:numel(warns), fprintf('NOTICE: %s\n', warns{k}); end
info = fss_topologyInfo(cfg.topology);
[cfg.design, ginfo] = fss_generateGeometry(cfg);
fprintf('Initial geometry: %s. %s\n', ginfo.method, ginfo.note);
out.cfg = cfg; out.name = name;
fss_plotGeometry(cfg.topology, cfg.design, figDir, vis, 'geometry_initial');
if ~info.supported
    C = fss_geometryConstraints(cfg, cfg.design, cfg.spec.fRange(2), 0); v = [C.fab; C.geom]; nm = [C.fabNames, C.geomNames];
    fprintf('UNSUPPORTED topology: no EM prediction. Fabrication/geometry feasibility: %s\n', iff(any(v > 0), ['VIOLATED: ' strjoin(nm(v > 0), '; ')], 'all satisfied'));
    out.files = fss_exportHFSS(cfg, cfg.design, resDir, [name '_initial']);
    diary off; save(fullfile(resDir, 'results.mat'), 'out'); return;
end
R0 = fss_checkSpecs(cfg, cfg.design); fss_printReport('Initial design', cfg, cfg.design, R0);
cd = cfg.spec.conditions(1); f = linspace(cfg.spec.fRange(1), cfg.spec.fRange(2), 801);
o0 = fss_evaluateEM(cfg, cfg.design, f, cd.theta, cd.pol);
c0 = struct('f', f, 'S21dB', o0.S21dB, 'S11dB', o0.S11dB, 'label', 'Initial (analytical LC)');
fss_plotResponse({c0}, cfg, 'initial design', figDir, vis, 'response_initial');
fprintf('\nParametric study ...\n'); out.param = fss_parametricStudy(cfg, cfg.design, figDir, vis);
for k = 1:numel(out.param), fprintf('  %-5s sensitivity d ln f/d ln x: %s\n', out.param(k).name, mat2str(out.param(k).sens, 3)); end
fprintf('\nOptimisation (PSO + GA) ...\n'); cfg.opt.pso.verbose = false; cfg.opt.ga.verbose = false;
out.opt = fss_optimize(cfg, quick);
fprintf('Initial J=%.4g | PSO J=%.4g (%d/%d PASS, %.1fs) | GA J=%.4g (%d/%d PASS, %.1fs) | best: %s\n', out.opt.initial.J, out.opt.pso.J, out.opt.pso.report.nPass, out.opt.pso.report.nTotal, out.opt.pso.time, out.opt.ga.J, out.opt.ga.report.nPass, out.opt.ga.report.nTotal, out.opt.ga.time, out.opt.bestName);
fss_printReport(['Optimised (' out.opt.bestName ')'], cfg, out.opt.best.design, out.opt.best.report);
fss_plotConvergence(out.opt.pso.hist, out.opt.ga.hist, figDir, vis);
curves = {c0};
for q = 1:2
    r = {out.opt.pso, out.opt.ga}; nm = {'PSO', 'GA'}; o = fss_evaluateEM(cfg, r{q}.design, f, cd.theta, cd.pol);
    curves{end+1} = struct('f', f, 'S21dB', o.S21dB, 'S11dB', o.S11dB, 'label', ['Optimised ' nm{q} ' (analytical LC)']); %#ok<AGROW>
end
fss_plotResponse(curves, cfg, 'initial vs optimised', figDir, vis, 'response_comparison');
fss_plotGeometry(cfg.topology, out.opt.best.design, figDir, vis, 'geometry_optimised');
if multi
    out.cmpOpt = fss_compareOptimizers(cfg, cfg.opt.nSeeds, true); fss_plotOptimizerComparison(out.cmpOpt, figDir, vis);
    out.pareto = fss_paretoSweep(cfg, cfg.opt.nPareto, true); fss_plotPareto(out.pareto, figDir, vis);
end
fprintf('\nTE/TM and incidence analysis (optimised design) ...\n');
out.pol = fss_polarizationAnalysis(cfg, out.opt.best.design, [0 15 30 45 60], figDir, vis);
out.files = fss_exportHFSS(cfg, out.opt.best.design, resDir, [name '_optimised']);
fss_exportHFSS(cfg, cfg.design, resDir, [name '_initial']);
ob = fss_evaluateEM(cfg, out.opt.best.design, f, cd.theta, cd.pol);
fid = fopen(fullfile(resDir, [name '_ANALYTICAL_S_optimised.csv']), 'w');
fprintf(fid, '# category 1: ANALYTICAL equivalent-circuit prediction (not HFSS)\nFreq [GHz],dB(S(1,1)),dB(S(2,1))\n');
fprintf(fid, '%.6f,%.4f,%.4f\n', [f(:)/1e9, ob.S11dB(:), ob.S21dB(:)].'); fclose(fid);
rep = fss_reportString('Optimised', cfg, out.opt.best.design, out.opt.best.report);
fid = fopen(fullfile(resDir, 'optimisation_report.txt'), 'w'); fprintf(fid, '%s\n', rep{:}); fclose(fid);
save(fullfile(resDir, 'results.mat'), 'out');
fprintf('\nFigures: %s\nResults: %s\n', figDir, resDir); diary off;
end

function s = iff(c, a, b)
if c, s = a; else, s = b; end
end
