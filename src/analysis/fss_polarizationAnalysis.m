function res = fss_polarizationAnalysis(cfg, design, angles, outdir, visible)
%FSS_POLARIZATIONANALYSIS  TE/TM response versus incidence angle and polarisation-angle mixing (analytical).
%   Limitation: element values are the normal-incidence ones; resonance frequencies do not shift with angle.
if nargin < 3 || isempty(angles), angles = [0 15 30 45 60]; end
if nargin < 4, outdir = ''; end
if nargin < 5, visible = true; end
info = fss_topologyInfo(cfg.topology);
if ~info.supported, error('fss:unsupportedTopology', 'Polarisation analysis needs an analytical model.'); end
f = linspace(cfg.spec.fRange(1), cfg.spec.fRange(2), 701); pols = {'TE', 'TM'};
fig = fss_newfig(visible, 1100, 450); col = lines(numel(angles));
ft = [cfg.spec.f1 cfg.spec.f2]; ft = ft(1:info.nBands); bp = strcmpi(cfg.spec.type, 'bandpass'); sg = 1 - 2*bp;
res.angles = angles; res.f = f; res.fres = nan(numel(angles), 2*info.nBands); res.S21 = cell(2, numel(angles));
for ip = 1:2
    subplot(1,2,ip); hold on; grid on; box on; lg = {};
    for ia = 1:numel(angles)
        try, o = fss_evaluateEM(cfg, design, f, angles(ia), pols{ip}); catch, continue; end
        res.S21{ip, ia} = o.S21;
        plot(f/1e9, o.S21dB, 'Color', col(ia,:), 'LineWidth', 1.4); lg{end+1} = sprintf('%d deg', angles(ia)); %#ok<AGROW>
        fm = fss_findMinima(f, sg*o.S21dB); used = false(size(fm));
        for b = 1:info.nBands
            if all(used), break; end
            d = abs(fm - ft(b)); d(used) = inf; [~, i] = min(d); used(i) = true; res.fres(ia, (ip-1)*info.nBands + b) = fm(i);
        end
    end
    ylim([-60 2]); xlabel('f [GHz]'); ylabel('|S_{21}| [dB]'); title([pols{ip} ' (analytical)']); legend(lg, 'Location', 'southeast');
end
fss_savefig(fig, outdir, 'incidence_TE_TM');
thm = 45; oTE = fss_evaluateEM(cfg, design, f, thm, 'TE'); oTM = fss_evaluateEM(cfg, design, f, thm, 'TM');
fig2 = fss_newfig(visible, 1100, 450); psis = [0 30 60 90]; cc = lines(4);
for k = 1:4
    [co, cr] = fss_polarizationMix(oTE.S21, oTM.S21, psis(k));
    subplot(1,2,1); hold on; plot(f/1e9, 20*log10(max(abs(co), 1e-6)), 'Color', cc(k,:), 'LineWidth', 1.4);
    subplot(1,2,2); hold on; plot(f/1e9, 20*log10(max(abs(cr), 1e-6)), 'Color', cc(k,:), 'LineWidth', 1.4);
end
lgd = arrayfun(@(p) sprintf('psi=%d', p), psis, 'UniformOutput', false);
for pn = 1:2, subplot(1,2,pn); grid on; ylim([-60 2]); xlabel('f [GHz]'); ylabel('dB'); legend(lgd, 'Location', 'southeast'); end
subplot(1,2,1); title(sprintf('Co-pol transmission, theta = %d deg', thm)); subplot(1,2,2); title('Cross-pol transmission');
fss_savefig(fig2, outdir, 'polarization_mixing');
end
