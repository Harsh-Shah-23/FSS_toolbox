function fss_drawResponse(ax, curves, cfg, kind)
%FSS_DRAWRESPONSE  Draw S21 or S11 (kind = 'S21' | 'S11') of several curves into axes ax. Labels carry the data category.
axes(ax); cla(ax); hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
col = lines(max(numel(curves), 1)); sty = {'-','--','-.',':'};
for k = 1:numel(curves)
    c = curves{k}; if strcmp(kind, 'S21'), y = c.S21dB; else, y = c.S11dB; end
    plot(ax, c.f/1e9, y, sty{mod(k-1,4)+1}, 'Color', col(k,:), 'LineWidth', 1.6);
end
yl = [-60 2]; ylim(ax, yl);
nb = fss_topologyInfo(cfg.topology).nBands; ft = [cfg.spec.f1 cfg.spec.f2]; ft = ft(1:nb);
for t = ft, plot(ax, [t t]/1e9, yl, 'k:'); end
xlabel(ax, 'Frequency [GHz]'); ylabel(ax, ['|' kind '| [dB]']);
if strcmp(kind, 'S21'), legend(ax, cellfun(@(c) c.label, curves, 'UniformOutput', false), 'Location', 'southeast'); end
end
