function ec = fss_circuitElements(cfg, design, f)
%FSS_CIRCUITELEMENTS  Frequency-dependent equivalent-circuit elements (category 1: analytical).
%   Per ring i (Langley-Parker, built on the Marcuvitz grid function F, see fss_langleyF):
%     X_L,i = eta0 (d_i/p) F(p, wfL*w_i, lambda)   (wfL = cfg.model.wFactorL, default 2)                 [ohm]   strip-grid inductive reactance
%     B_C,i = 4 (d_i/p) F(p, g_i, lambda) eps_eff(f) / eta0    [S]     gap capacitive susceptance
%     R_i + j X_int,i = Zs(f) * 4 (d_i - w_i) / w_i            conductor loss (skin depth, thickness, roughness)
%   L and C are INDEPENDENT closed-form functions of the geometry: the resonance is a RESULT of the circuit.
%   Double ring adds Cm (CPS edge coupling) and M = km*sqrt(Lo Li) (see fss_ringCoupling), cfg.model.coupling.
%   cfg.calib factors (kLo,kCo,kLi,kCi,kCm,kM) are category-2 empirical corrections (default 1).
%   Only singleSquareLoop and doubleSquareRing are supported.
c = fss_constants();
cal = cfg.calib;
wfL = fss_getField(cfg.model, 'wFactorL', 2);   % strip-width factor in X_L: F(p, wfL*w); 2 = recalled Langley-Parker form (sources disagree, see README)
f = f(:).'; lam = c.c0./f; w = 2*pi*f;
topo = lower(cfg.topology);
info = fss_topologyInfo(cfg.topology);
if ~info.supported
    error('fss:unsupportedTopology', '%s has no verified analytical model (geometry/HFSS export only).', info.label);
end
sub = cfg.substrate;
if isfield(design, 'tSub'), sub.t = design.tSub; end
g = fss_geometrySI(topo, design);
ee = fss_epsEff(sub, f);
[Rs, Xs, ~] = fss_conductorSurface(cfg.conductor, f);
ec.f = f; ec.epsEff = ee;
switch topo
    case 'singlesquareloop'
        ec.nBranch = 1;
        [XL, BC, R, Xi, Ls, Cs] = ring(g.p, g.d, g.w, g.gap, lam, ee, Rs, Xs, cal.kLo, cal.kCo, c, wfL);
        ec.XL = XL; ec.BC = BC; ec.R = R; ec.Xint = Xi; ec.Lstatic = Ls; ec.Cstatic = Cs;
        ec.Cm = zeros(size(f)); ec.M = zeros(size(f)); ec.km = 0;
    case 'doublesquarering'
        ec.nBranch = 2;
        [XLo, BCo, Ro, Xio, Lso, Cso] = ring(g.p, g.dOut, g.wOut, g.gOut, lam, ee, Rs, Xs, cal.kLo, cal.kCo, c, wfL);
        [XLi, BCi, Ri, Xii, Lsi, Csi] = ring(g.p, g.dIn,  g.wIn,  g.gIn,  lam, ee, Rs, Xs, cal.kLi, cal.kCi, c, wfL);
        ec.XL = [XLo; XLi]; ec.BC = [BCo; BCi]; ec.R = [Ro; Ri]; ec.Xint = [Xio; Xii];
        ec.Lstatic = [Lso Lsi]; ec.Cstatic = [Cso Csi];
        if fss_getField(cfg.model, 'coupling', true)
            rc = fss_ringCoupling(g, cfg.conductor, ee);
            ec.Cm = cal.kCm*rc.Cm; ec.km = rc.km;
            ec.M = cal.kM*rc.km*sqrt((XLo./w).*(XLi./w));
        else
            ec.Cm = zeros(size(f)); ec.M = zeros(size(f)); ec.km = 0;
        end
end
end

function [XL, BC, R, Xi, Ls, Cs] = ring(p, d, w, gap, lam, ee, Rs, Xs, kL, kC, c, wfL)
XL = kL*c.eta0*(d/p)*fss_langleyF(p, wfL*w, lam);
BC = kC*4*(d/p)*fss_langleyF(p, gap, lam).*ee/c.eta0;
lp = 4*(d - w)/w;                                   % mean path / width (number of squares)
R = Rs*lp;  Xi = Xs*lp;
Ls = kL*c.mu0*d/(2*pi)*(-log(sin(pi*wfL*w/(2*p))));                          % quasi-static (G -> 0)
Cs = kC*2*c.eps0*ee(1)*d/pi*(-log(sin(pi*gap/(2*p))));
end
