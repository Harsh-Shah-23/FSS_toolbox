function R = fss_parametricStudy(cfg, design, outdir, visible)
%FSS_PARAMETRICSTUDY  One-at-a-time sweeps of every design variable plus substrate t, er, tand (analytical model).
%   Resonances = extrema nearest the targets; sensitivity = slope of ln f_res versus ln parameter.
if nargin < 3, outdir = ''; end
if nargin < 4, visible = true; end
info = fss_topologyInfo(cfg.topology);
if ~info.supported, error('fss:unsupportedTopology', 'Parametric study needs an analytical model.'); end
cd = cfg.spec.conditions(1); f = linspace(cfg.spec.fRange(1), cfg.spec.fRange(2), 701);
ft = [cfg.spec.f1 cfg.spec.f2]; ft = ft(1:info.nBands); bp = strcmpi(cfg.spec.type, 'bandpass'); sg = 1 - 2*bp;
fn = fieldnames(design); names = [fn(:).'  {'t','er','tand'}];
mult = struct('geom', [0.92 0.96 1 1.04 1.08], 'wid', [0.5 0.75 1 1.5 2], 'sub', [0.5 0.75 1 1.5 2]);
n = numel(names); nr = 2; nc = ceil(n/2);
fig = fss_newfig(visible, 380*nc, 750);
R = struct('name', {}, 'values', {}, 'fres', {}, 'sens', {});
for k = 1:n
    nm = names{k};
    if any(strcmp(nm, {'t','er','tand'})), nom = cfg.substrate.(nm); mu = mult.sub; if nom == 0, nom = 1.6; end
    else, nom = design.(nm); if any(strcmp(nm, {'w','wOut','wIn'})), mu = mult.wid; else, mu = mult.geom; end, end
    vals = nom*mu; fres = nan(numel(vals), info.nBands);
    subplot(nr, nc, k); hold on; grid on; box on; cols = jet(numel(vals)); lg = {};
    for v = 1:numel(vals)
        d = design; c2 = cfg;
        if any(strcmp(nm, {'t','er','tand'})), c2.substrate.(nm) = vals(v); else, d.(nm) = vals(v); end
        C = fss_geometryConstraints(c2, d, cfg.spec.fRange(2), cd.theta);
        if ~C.hardValid || any(C.geom > 0), continue; end
        try, o = fss_evaluateEM(c2, d, f, cd.theta, cd.pol); catch, continue; end
        plot(f/1e9, o.S21dB, 'Color', cols(v,:), 'LineWidth', 1.3); lg{end+1} = sprintf('%.3g', vals(v)); %#ok<AGROW>
        fm = fss_findMinima(f, sg*o.S21dB); used = false(size(fm));
        for b = 1:info.nBands
            if all(used), break; end
            dd = abs(fm - ft(b)); dd(used) = inf; [~, i] = min(dd); used(i) = true; fres(v,b) = fm(i);
        end
    end
    ylim([-60 2]); xlabel('f [GHz]'); ylabel('|S_{21}| [dB]'); title(nm, 'Interpreter', 'none');
    if ~isempty(lg), legend(lg, 'Location', 'southeast', 'FontSize', 6); end
    sens = nan(1, info.nBands);
    for b = 1:info.nBands
        ok = isfinite(fres(:,b)) & vals(:) > 0;
        if nnz(ok) >= 2, p = polyfit(log(vals(ok)), log(fres(ok,b)), 1); sens(b) = p(1); end
    end
    R(end+1) = struct('name', nm, 'values', vals, 'fres', fres, 'sens', sens); %#ok<AGROW>
end
fss_savefig(fig, outdir, 'parametric_S21');
fig2 = fss_newfig(visible, 900, 420); S = cell2mat({R.sens}.'); bar(S); grid on;
set(gca, 'XTick', 1:numel(R), 'XTickLabel', {R.name}); ylabel('d ln f_{res} / d ln parameter');
legend(arrayfun(@(b) sprintf('band %d', b), 1:info.nBands, 'UniformOutput', false), 'Location', 'best');
title('Normalised sensitivity (analytical model)');
fss_savefig(fig2, outdir, 'sensitivity');
end
