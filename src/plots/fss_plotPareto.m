function fig = fss_plotPareto(P, outdir, visible)
%FSS_PLOTPARETO  Accuracy cost versus mean fractional bandwidth (weighted-sum sweep).
if nargin < 2, outdir = ''; end
if nargin < 3, visible = true; end
fig = fss_newfig(visible, 700, 480); hold on; grid on; box on;
bw = -100*P.fbw;
plot(P.facc, bw, 'o', 'Color', [0.6 0.6 0.6], 'MarkerSize', 7);
nd = P.nondominated; [~, o] = sort(P.facc(nd)); a = P.facc(nd); b = bw(nd);
plot(a(o), b(o), 'b-s', 'LineWidth', 1.6, 'MarkerFaceColor', 'b');
ps = P.pass; if any(ps), plot(P.facc(ps), bw(ps), 'gx', 'MarkerSize', 12, 'LineWidth', 2); end
xlabel('accuracy cost f_{acc} (lower is better)'); ylabel('mean fractional bandwidth [%]');
title('Pareto sweep (analytical model)'); legend('all runs', 'non-dominated', 'ALL specs PASS', 'Location', 'best');
fss_savefig(fig, outdir, 'pareto');
end
