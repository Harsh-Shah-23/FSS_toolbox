function fig = fss_plotConvergence(histPSO, histGA, outdir, visible)
%FSS_PLOTCONVERGENCE  Best-so-far (left) and population mean (right) versus cost evaluations.
if nargin < 3, outdir = ''; end
if nargin < 4, visible = true; end
fig = fss_newfig(visible, 1000, 430);
a1 = subplot(1,2,1); fss_drawConvergence(a1, histPSO, histGA); title(a1, 'Convergence (best so far)');
subplot(1,2,2); semilogy(histPSO.nEval, max(histPSO.mean, 1e-8), 'b-', 'LineWidth', 1.5); hold on;
semilogy(histGA.nEval, max(histGA.mean, 1e-8), 'r--', 'LineWidth', 1.5); grid on;
xlabel('Cost evaluations'); ylabel('Mean population cost'); title('Population mean'); legend('PSO', 'GA');
fss_savefig(fig, outdir, 'convergence');
end
