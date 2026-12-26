function out = fss_evaluateEM(cfg, design, f, theta_deg, pol)
%FSS_EVALUATEEM  CATEGORY 1 (analytical equivalent circuit) S-parameters of
%   [free space | FSS sheet | dielectric slab | free space] for the configured topology.
%   Sheet : shunt admittance (fss_circuitElements + fss_sheetAdmittance). For spec.type='bandpass' the
%           Booker complement is used: Y_c = 4/(eta0^2 Y)  (exact only for an infinitely thin PEC screen in
%           free space; approximate with a substrate and for oblique incidence - flagged in README).
%   Slab  : lossy transmission line, eps_c(f) = fss_epsilonOfF, kz = k0 sqrt(eps_c - sin^2 th),
%           Z_TE = eta0 k0/kz, Z_TM = eta0 kz/(k0 eps_c); ports eta0/cos th (TE), eta0 cos th (TM).
%   Oblique incidence: element values are the normal-incidence ones; TE/TM differ through the wave
%   impedances and slab propagation only (limitation: angular shift of resonances not predicted).
%   design.tSub (optional) overrides cfg.substrate.t [mm].
%   Output: S11,S21,S22 (complex), S11dB,S21dB, absorp, ec, category = 'analytical'.
if nargin < 4, theta_deg = 0; end
if nargin < 5, pol = 'TE'; end
c = fss_constants();
f = f(:).'; th = theta_deg*pi/180;
if theta_deg < 0 || theta_deg >= 89.5, error('fss:angle', 'theta must be in [0, 89.5) deg.'); end
sub = cfg.substrate; if isfield(design, 'tSub'), sub.t = design.tSub; end
g = fss_geometrySI(cfg.topology, design);
if max(f) >= 0.97*c.c0/(g.p*(1 + sin(th)))
    error('fss:gratingLobe', 'Sweep reaches grating-lobe onset (f >= %.2f GHz).', 0.97*c.c0/(g.p*(1+sin(th)))/1e9);
end
ec = fss_circuitElements(cfg, design, f);
Y = fss_sheetAdmittance(ec);
if strcmpi(cfg.spec.type, 'bandpass')
    Y = 4./(c.eta0^2*Y);
end
k0 = 2*pi*f/c.c0;
epsc = fss_epsilonOfF(sub, f);
kz = k0.*sqrt(epsc - sin(th)^2);
switch upper(pol)
    case 'TE', Z0 = c.eta0/cos(th); Zs = c.eta0*k0./kz;
    case 'TM', Z0 = c.eta0*cos(th); Zs = c.eta0*kz./(k0.*epsc);
    otherwise, error('fss:pol', 'pol must be ''TE'' or ''TM''.');
end
dl = kz*sub.t*1e-3;
a = cos(dl); b = 1j*Zs.*sin(dl); cc = 1j*sin(dl)./Zs; dd = cos(dl);
A = a; B = b; C = Y.*a + cc; D = Y.*b + dd;          % [1 0; Y 1] * slab
den = A + B/Z0 + C*Z0 + D;
out.f = f;
out.S21 = 2./den;
out.S11 = (A + B/Z0 - C*Z0 - D)./den;
out.S22 = (-A + B/Z0 - C*Z0 + D)./den;
out.S21dB = 20*log10(max(abs(out.S21), 1e-12));
out.S11dB = 20*log10(max(abs(out.S11), 1e-12));
out.absorp = 1 - abs(out.S11).^2 - abs(out.S21).^2;
out.ec = ec; out.Ysheet = Y; out.theta = theta_deg; out.pol = upper(pol);
out.category = 'analytical';
end
