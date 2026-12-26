function [J, info] = fss_cost(x, cfg, S)
%FSS_COST  Weighted multi-term cost (0 = all specs met), analytical model, all conditions in cfg.spec.conditions.
%   Terms (weights cfg.opt.weights): resonance (placement error, separation), bandwidth (shortfall),
%   level (stop depth + reflection / bandpass rejection), insertionLoss (pass window, low-pass /
%   in-band loss), fabrication, geometry (constraint violations, scaled by 0.1 mm).
%   x: vector in the topology's design-variable space (see fss_designSpec). S optional (designSpec).
if nargin < 3, S = fss_designSpec(cfg); end
sp = cfg.spec; W = cfg.opt.weights; info.valid = true;
design = S.toDesign(x); info.design = design;
fmax = sp.fRange(2); thMax = max([sp.conditions.theta]);
C = fss_geometryConstraints(cfg, design, fmax, thMax);
Tfab = sum((C.fab/1e-4).^2); Tgeo = sum((C.geom/1e-4).^2);
nbands = fss_topologyInfo(cfg.topology).nBands;
if ~C.hardValid
    J = 1e4 + 1e3*(sum(C.fab) + sum(C.geom))/1e-3; info.valid = false; info.J = J; return;
end
bp = strcmpi(sp.type, 'bandpass');
ft = [sp.f1 sp.f2]; ft = ft(1:nbands);
Tres = 0; Tbw = 0; Tlev = 0; Til = 0; bwSum = 0; nc = numel(sp.conditions);
for ic = 1:nc
    try
        m = fss_responseMetrics(cfg, design, sp.conditions(ic));
    catch
        J = 1e4; info.valid = false; info.J = J; return;
    end
    for k = 1:nbands
        e = (m.fres(k) - ft(k))/(sp.tolFrac*ft(k));
        if ~isfinite(e), e = 20; end
        Tres = Tres + min(e^2, 400);
        bwf = m.bwFrac(k); if ~isfinite(bwf), bwf = 0; end
        Tbw = Tbw + (max(0, sp.bwMinFrac - bwf)/sp.bwMinFrac)^2;  bwSum = bwSum + bwf;
        if bp
            Tlev = Tlev + (max(0, m.S11T(k) - sp.reflMaxDB)/5)^2;
            Til  = Til  + (max(0, sp.passDB - m.S21T(k))/3)^2;
        else
            Tlev = Tlev + (max(0, m.S21T(k) - sp.stopDB)/10)^2 + (max(0, sp.reflMinDB - m.S11T(k))/3)^2;
        end
    end
    Tres = Tres + 50*(nbands - min(nbands, m.nExtrema));
    if nbands == 2
        sep = m.sep; if ~isfinite(sep), sep = -1e9; end
        Tres = Tres + (max(0, sp.sepFrac*(sp.f2 - sp.f1) - sep)/(0.05*(sp.f2 - sp.f1)))^2;
        if bp
            iv = m.inter; if ~isfinite(iv), iv = 0; end
            Tlev = Tlev + (max(0, iv - sp.interRejectDB)/10)^2;
        else
            iv = m.inter; if ~isfinite(iv), iv = -60; end
            Til = Til + (max(0, sp.interPeakDB - iv)/5)^2;
        end
    end
    if bp, Tlev = Tlev + (max(0, m.S21low - sp.outRejectDB)/10)^2;
    else,  Til  = Til  + (max(0, sp.lowPassDB - m.S21low)/2)^2; end
end
Tres = Tres/nc; Tbw = Tbw/nc; Tlev = Tlev/nc; Til = Til/nc;
J = W.resonance*Tres + W.bandwidth*Tbw + W.level*Tlev + W.insertionLoss*Til + W.fabrication*Tfab + W.geometry*Tgeo;
info.J = J;
info.terms = struct('resonance',Tres,'bandwidth',Tbw,'level',Tlev,'insertionLoss',Til,'fabrication',Tfab,'geometry',Tgeo);
info.bwFracMean = bwSum/(nc*nbands);
info.Jacc = J - W.bandwidth*Tbw;            % accuracy objective used by the Pareto sweep
end
