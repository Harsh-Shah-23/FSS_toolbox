function rc = fss_ringCoupling(g, cnd, epsEff)
%FSS_RINGCOUPLING  Ring-to-ring coupling of the double square ring (ENGINEERING APPROXIMATION).
%   Mutual capacitance Cm : edge-coupled strips (coplanar-strip, CPS) per-unit-length capacitance
%       C' = eps0 * eps_eff * K(k')/K(k),  k = s/(s+2 w_m),  s = ring spacing, w_m = mean facing strip width,
%       times the facing length 2*(dIn - wIn) (the two arms parallel to E); K = complete elliptic integral
%       (conformal-mapping result for CPS, e.g. Simons, Coplanar Waveguide Circuits, Components and
%       Systems, 2001 / Garg-Bahl-Bozzi, Microstrip Lines and Slotlines; recalled, unverified).
%   Coupling coefficient km = M/sqrt(Lo Li) of the two parallel-arm bundles, from Grover partial
%       inductances of the isolated bars (fss_partialInductance). It is applied to the ARRAY inductances
%       Lo(f), Li(f): M(f) = km sqrt(Lo(f) Li(f)). This mixes isolated-filament ratios with array
%       inductances and is therefore approximate; calibrate with kCm, kM against HFSS (category 2).
%   Inputs: g (SI geometry from fss_geometrySI), cnd (conductor), epsEff (scalar or vector).
c = fss_constants();
s = g.sRing; wm = 0.5*(g.wOut + g.wIn);
k = s/(s + 2*wm);
[Kk, ~] = ellipke(k^2);
[Kkp, ~] = ellipke(1 - k^2);
Lc = 2*(g.dIn - g.wIn);
rc.CmPerEps = c.eps0*(Kkp/Kk)*Lc;           % multiply by eps_eff(f) [F]
rc.Cm = rc.CmPerEps*epsEff;
t = fss_getField(cnd, 'thickness_um', 35)*1e-6; if ~isfinite(t), t = 35e-6; end
[Lso, M] = fss_partialInductance(g.dOut, g.wOut, t);
[Lsi, ~] = fss_partialInductance(g.dIn,  g.wIn,  t);
yo = (g.dOut - g.wOut)/2; yi = (g.dIn - g.wIn)/2;
Loo = 0.5*(Lso + M(g.dOut, g.dOut, 2*yo));          % bundle of 2 equal-current parallel arms
Lii = 0.5*(Lsi + M(g.dIn,  g.dIn,  2*yi));
Moi = 0.5*(M(g.dOut, g.dIn, abs(yo-yi)) + M(g.dOut, g.dIn, yo+yi));
rc.km = max(0, min(0.95, Moi/sqrt(Loo*Lii)));
rc.Loo = Loo; rc.Lii = Lii; rc.Moi = Moi;
end
