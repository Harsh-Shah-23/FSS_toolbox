function fss_drawConvergence(ax, histPSO, histGA)
%FSS_DRAWCONVERGENCE  Best-so-far cost of PSO and GA versus evaluations into axes ax.
axes(ax); cla(ax);
semilogy(ax, histPSO.nEval, max(histPSO.best, 1e-8), 'b-', 'LineWidth', 1.6); hold(ax, 'on');
semilogy(ax, histGA.nEval, max(histGA.best, 1e-8), 'r--', 'LineWidth', 1.6); grid(ax, 'on');
xlabel(ax, 'Cost evaluations'); ylabel(ax, 'Best cost J'); legend(ax, 'PSO', 'GA');
end
