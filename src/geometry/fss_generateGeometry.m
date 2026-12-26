function [design, info] = fss_generateGeometry(cfg)
%FSS_GENERATEGEOMETRY  Initial dimensions (mm) for cfg.topology, per-topology generator.
%   singleSquareLoop / doubleSquareRing (SUPPORTED): fabrication-limit-based defaults for widths, gaps
%       and ring spacing, then the period is tuned with the analytical model so that the circuit
%       resonance(s) fall on the target(s) (the resonance is an OUTPUT of the model, not an input).
%   circularRing / cross / jerusalemCross (UNSUPPORTED): rule-of-thumb sizing from the effective
%       wavelength (ring circumference ~ lambda_eff, cross/JC arm span ~ lambda_eff/2, Munk 2000 style
%       rules of thumb; NOT verified, no EM prediction) - a starting point for HFSS only.
%   info.method, info.note describe how the numbers were obtained.
c = fss_constants();
sp = cfg.spec; L = cfg.lim; I = cfg.init;
sub = cfg.substrate;
ee = 1; if sub.t > 0 && sub.er > 1, ee = (sub.er + 1)/2; end
lamEff = @(f) c.c0/f/sqrt(ee)*1e3;                         % mm
w = max(I.w, 1.5*L.wMin);  gp = max(I.g, 1.5*L.gMin);
info.method = 'rule of thumb'; info.note = 'Heuristic starting point; HFSS tuning required.';
switch lower(cfg.topology)
    case 'singlesquareloop'
        fun = @(p) loopRes(cfg, struct('p',p,'d',p-gp,'w',w)) - sp.f1;
        p = bracketSolve(fun, L.pMin, L.pMax);
        design = struct('p',p,'d',p-gp,'w',w);
        info.method = 'analytical model (fzero on period)'; info.note = 'Resonance from the circuit; verify in HFSS.';
    case 'doublesquarering'
        % outer ring alone for f1 as starting point, then 2-D refinement of [p, sRing] with the coupled model
        cs = cfg; cs.topology = 'singleSquareLoop';
        fun = @(p) loopRes(cs, struct('p',p,'d',p-gp,'w',w)) - sp.f1;
        p0 = bracketSolve(fun, L.pMin, L.pMax);
        x0 = [p0*1.15, max(I.s, 1.5*L.sMin)];
        cost = @(x) doubleCost(cfg, x, gp, w, max(I.wIn, 1.5*L.wMin));
        opts = optimset('TolX', 1e-3, 'TolFun', 1e-6, 'MaxIter', 400, 'Display', 'off');
        best = x0; bj = cost(x0);
        for k = 1:4
            xs = x0.*[1+0.12*(k-1) 1+0.3*(k-2)];
            [xx, jj] = fminsearch(cost, xs, opts);
            if jj < bj, bj = jj; best = xx; end
        end
        wIn = max(I.wIn, 1.5*L.wMin); p = best(1); s = best(2); dOut = p - gp;
        design = struct('p',p,'dOut',dOut,'wOut',w,'dIn',dOut-2*w-2*s,'wIn',wIn);
        info.method = 'analytical model (fminsearch on [p, ring spacing])';
        info.note = sprintf('Coupled-model fit residual J=%.3g (nulls placed on targets when J ~ 0).', bj);
    case 'circularring'
        r = lamEff(sp.f1)/(2*pi); p = max(2*r + gp, L.pMin);
        design = struct('p',p,'r',r,'w',w);
    case 'cross'
        Lc = 0.5*lamEff(sp.f1); p = Lc + gp;
        design = struct('p',p,'L',Lc,'w',w);
    case 'jerusalemcross'
        Lc = 0.45*lamEff(sp.f1); p = Lc + gp;
        design = struct('p',p,'L',Lc,'w',w,'cl',0.25*Lc);
    otherwise
        error('fss:topology', 'Unknown topology "%s".', cfg.topology);
end
end

function f0 = loopRes(cfg, d)
r = fss_resonances(cfg, d); f0 = r.fDisp(1);
if ~isfinite(f0), f0 = 1e12; end
end

function x = bracketSolve(fun, lo, hi)
pp = linspace(lo, hi, 60); v = nan(size(pp));
for k = 1:numel(pp), try, v(k) = fun(pp(k)); catch, end, end %#ok<*CTCH>
i = find(isfinite(v(1:end-1)) & isfinite(v(2:end)) & sign(v(1:end-1)) ~= sign(v(2:end)), 1);
if isempty(i), [~, j] = min(abs(v)); x = pp(j); return; end
x = fzero(fun, [pp(i) pp(i+1)]);
end

function J = doubleCost(cfg, x, gp, w, wIn)
p = x(1); s = x(2); dOut = p - gp; dIn = dOut - 2*w - 2*s;
if s < cfg.lim.sMin || dIn - 2*wIn < cfg.lim.openMin || p < cfg.lim.pMin || p > cfg.lim.pMax
    J = 1e3 + 100*(abs(min(s - cfg.lim.sMin, 0)) + abs(min(dIn - 2*wIn - cfg.lim.openMin, 0)) + abs(p - min(max(p, cfg.lim.pMin), cfg.lim.pMax))); return;
end
d = struct('p',p,'dOut',dOut,'wOut',w,'dIn',dIn,'wIn',wIn);
f = linspace(cfg.spec.fRange(1), cfg.spec.fRange(2), 321);
try
    o = fss_evaluateEM(cfg, d, f, 0, 'TE');
catch
    J = 1e3; return;
end
if strcmpi(cfg.spec.type, 'bandpass'), y = -o.S21dB; else, y = o.S21dB; end
fm = fss_findMinima(f, y);
if numel(fm) < 2, J = 100 + (2 - numel(fm)); return; end
[~, i1] = min(abs(fm - cfg.spec.f1)); d2 = abs(fm - cfg.spec.f2); d2(i1) = inf; [~, i2] = min(d2);
J = ((fm(i1) - cfg.spec.f1)/cfg.spec.f1)^2 + ((fm(i2) - cfg.spec.f2)/cfg.spec.f2)^2;
end
