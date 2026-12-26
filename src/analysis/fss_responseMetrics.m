function [m, out] = fss_responseMetrics(cfg, design, cond, grid)
%FSS_RESPONSEMETRICS  Evaluate the analytical response for one condition (theta, pol) and extract
%   resonances, depth, bandwidth, levels at the targets, reflection, pass-window and separation.
%   bandstop : resonances = S21 minima;  bandpass : resonances = S21 maxima.
%   m fields: fres, depth, bw, bwFrac (per band), S21T, S11T (at exact targets), S21low, inter, sep, nExtrema.
%   Category 1 (analytical) data only.
sp = cfg.spec; info = fss_topologyInfo(cfg.topology); nb = info.nBands;
ft = [sp.f1 sp.f2]; ft = ft(1:nb);
if nargin < 4 || isempty(grid), grid = linspace(sp.fRange(1), sp.fRange(2), cfg.opt.nGrid); end
fx = [ft, sp.fLowPass];
out = fss_evaluateEM(cfg, design, [grid fx], cond.theta, cond.pol);
ng = numel(grid);
s21 = out.S21dB(1:ng); s11 = out.S11dB(1:ng);
m.S21T = out.S21dB(ng+1:ng+nb); m.S11T = out.S11dB(ng+1:ng+nb); m.S21low = out.S21dB(ng+nb+1);
bp = strcmpi(sp.type, 'bandpass');
if bp, y = -s21; thr = sp.edgeDBpass; else, y = s21; thr = sp.edgeDB; end
[fm, dm] = fss_findMinima(grid, y);
if bp, dm = -dm; end
m.nExtrema = numel(fm);
m.fres = nan(1, nb); m.depth = nan(1, nb); m.bw = nan(1, nb); m.bwFrac = nan(1, nb);
used = false(size(fm));
for k = 1:nb
    if isempty(fm) || all(used), continue; end
    d = abs(fm - ft(k)); d(used) = inf; [~, i] = min(d); used(i) = true;
    m.fres(k) = fm(i); m.depth(k) = dm(i);
    [~, ic] = min(abs(grid - fm(i)));
    m.bw(k) = bandwidthAround(grid, s21, ic, thr, bp);
    m.bwFrac(k) = m.bw(k)/ft(k);
end
m.sep = NaN; m.inter = NaN;
if nb == 2 && all(isfinite(m.fres))
    m.sep = m.fres(2) - m.fres(1);
    if m.sep > 0
        sel = grid > m.fres(1) & grid < m.fres(2);
        if any(sel)
            if bp, m.inter = min(s21(sel)); else, m.inter = max(s21(sel)); end
        end
    end
end
m.grid = grid; m.S21dB = s21; m.S11dB = s11;
end

function bw = bandwidthAround(f, y, ic, thr, passMode)
if passMode, ok = y >= thr; else, ok = y <= thr; end
if ~ok(ic), bw = 0; return; end
lo = ic; while lo > 1 && ok(lo-1), lo = lo - 1; end
hi = ic; while hi < numel(f) && ok(hi+1), hi = hi + 1; end
if lo > 1, flo = f(lo-1) + (thr - y(lo-1))/(y(lo) - y(lo-1))*(f(lo) - f(lo-1)); else, flo = f(1); end
if hi < numel(f), fhi = f(hi) + (thr - y(hi))/(y(hi+1) - y(hi))*(f(hi+1) - f(hi)); else, fhi = f(end); end
bw = max(0, fhi - flo);
end
