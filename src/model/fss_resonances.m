function res = fss_resonances(cfg, design)
%FSS_RESONANCES  Uncoupled branch resonances of the rings (category 1), lossless, frequency-dependent F.
%   fStatic : 1/(2 pi sqrt(L C)) with quasi-static L, C.   fDisp : root of X_L(f) - 1/B_C(f) = 0.
%   With ring coupling the S21 nulls differ from these values; use fss_responseMetrics for nulls.
c = fss_constants();
cfg0 = cfg; cfg0.conductor.sigma = Inf; cfg0.model.coupling = false;
ec = fss_circuitElements(cfg0, design, 1e9);
res.fStatic = 1./(2*pi*sqrt(ec.Lstatic.*ec.Cstatic));
res.L = ec.Lstatic; res.C = ec.Cstatic;
g = fss_geometrySI(cfg.topology, design);
res.fDisp = nan(size(res.fStatic));
for b = 1:ec.nBranch
    fun = @(ff) netX(cfg0, design, ff, b);
    lo = 0.2*res.fStatic(b); hi = min(5*res.fStatic(b), 0.97*c.c0/g.p);
    try
        if sign(fun(lo)) ~= sign(fun(hi)), res.fDisp(b) = fzero(fun, [lo hi]); end
    catch
        res.fDisp(b) = NaN;
    end
end
end

function X = netX(cfg0, design, f, b)
ec = fss_circuitElements(cfg0, design, f);
X = ec.XL(b,:) - 1./ec.BC(b,:);
end
