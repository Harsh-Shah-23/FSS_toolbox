function fig = fss_plotOptimizerComparison(T, outdir, visible)
%FSS_PLOTOPTIMIZERCOMPARISON  Final cost per seed and mean +/- std for PSO and GA.
if nargin < 2, outdir = ''; end
if nargin < 3, visible = true; end
fig = fss_newfig(visible, 900, 420);
subplot(1,2,1); semilogy(T.seeds, max(T.J(:,1), 1e-8), 'bo-', T.seeds, max(T.J(:,2), 1e-8), 'rs--', 'LineWidth', 1.4); grid on;
xlabel('seed'); ylabel('final cost J'); legend('PSO', 'GA'); title('Final cost per seed');
subplot(1,2,2); mu = mean(T.J); sd = std(T.J);
bar(1:2, mu); hold on;
for q = 1:2, plot([q q], [max(mu(q)-sd(q), 0) mu(q)+sd(q)], 'k-', 'LineWidth', 1.6); end
set(gca, 'XTick', 1:2, 'XTickLabel', {'PSO', 'GA'}); grid on; ylabel('mean J +/- std');
title(sprintf('ALL-PASS runs: PSO %d/%d, GA %d/%d', sum(T.allPass(:,1)), size(T.J,1), sum(T.allPass(:,2)), size(T.J,1)));
fss_savefig(fig, outdir, 'optimizer_comparison');
end
