function cmp = fss_compareHFSS(cfg, design, hf, outdir, visible)
%FSS_COMPAREHFSS  Analytical response (category 1, or calibrated = category 2 if cfg.calibSource is set)
%   versus imported full-wave data (category 3). Reports resonance-frequency error and RMSE.
%   Uses the first condition of cfg.spec.conditions. If hf.category == 'synthetic' everything is labelled so.
if nargin < 4, outdir = ''; end
if nargin < 5, visible = true; end
c = fss_constants(); g = fss_geometrySI(cfg.topology, design); cd = cfg.spec.conditions(1);
fmaxOK = 0.95*c.c0/(g.p*(1 + sin(cd.theta*pi/180)));
lo = max(min(hf.f), 0.2e9); hi = min([max(hf.f), fmaxOK]);
fg = linspace(lo, hi, 1000);
o = fss_evaluateEM(cfg, design, fg, cd.theta, cd.pol);
h21 = interp1(hf.f, hf.S21dB, fg, 'linear'); h11 = interp1(hf.f, hf.S11dB, fg, 'linear');
cmp.f = fg; cmp.model = o; cmp.rmse21 = sqrt(mean((o.S21dB - h21).^2)); cmp.max21 = max(abs(o.S21dB - h21));
cmp.rmse11 = sqrt(mean((o.S11dB - h11).^2));
bp = strcmpi(cfg.spec.type, 'bandpass'); sg = 1 - 2*bp;
[fmM, ~] = fss_findMinima(fg, sg*o.S21dB); [fmH, ~] = fss_findMinima(fg, sg*h21);
nb = fss_topologyInfo(cfg.topology).nBands; ft = [cfg.spec.f1 cfg.spec.f2]; ft = ft(1:nb);
cmp.res = nan(nb, 4);                      % [target, analytical, HFSS, error MHz]
for k = 1:nb
    fM = nearest(fmM, ft(k)); fH = nearest(fmH, ft(k));
    cmp.res(k,:) = [ft(k) fM fH (fM - fH)/1e6];
end
cmp.category = hf.category; cmp.calibrated = ~isempty(fss_getField(cfg, 'calibSource', ''));
ref = 'HFSS full-wave (user data)'; if strcmp(hf.category, 'synthetic'), ref = 'SYNTHETIC data (NOT HFSS)'; end
mdl = 'analytical LC'; if cmp.calibrated, mdl = 'calibrated LC (HFSS-fitted)'; end
cmp.refLabel = ref; cmp.modelLabel = mdl;
fprintf('\n=== %s vs %s ===\n band  f_target[GHz]  f_model[GHz]  f_ref[GHz]  err[MHz]\n', mdl, ref);
for k = 1:nb, fprintf('  %d     %8.3f      %8.3f    %8.3f   %8.1f\n', k, cmp.res(k,1)/1e9, cmp.res(k,2)/1e9, cmp.res(k,3)/1e9, cmp.res(k,4)); end
fprintf(' S21 RMSE %.2f dB (max %.2f dB), S11 RMSE %.2f dB over %.2f-%.2f GHz\n', cmp.rmse21, cmp.max21, cmp.rmse11, lo/1e9, hi/1e9);
fig = fss_newfig(visible, 1100, 450);
subplot(1,2,1); plot(fg/1e9, o.S21dB, 'b-', fg/1e9, h21, 'r--', 'LineWidth', 1.6); grid on; ylim([-60 2]);
xlabel('f [GHz]'); ylabel('|S_{21}| [dB]'); legend(mdl, ref, 'Location', 'southeast'); title('Transmission');
subplot(1,2,2); plot(fg/1e9, o.S11dB, 'b-', fg/1e9, h11, 'r--', 'LineWidth', 1.6); grid on; ylim([-40 2]);
xlabel('f [GHz]'); ylabel('|S_{11}| [dB]'); title('Reflection');
fss_savefig(fig, outdir, 'comparison_analytical_vs_reference');
cmp.fig = fig;
end

function v = nearest(list, t)
if isempty(list), v = NaN; return; end
[~, i] = min(abs(list - t)); v = list(i);
end
