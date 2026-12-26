function g = fss_geometrySI(topology, design)
%FSS_GEOMETRYSI  Design (mm) -> SI struct with derived quantities, per topology.
%   Common: p. singleSquareLoop: d,w,gap,openIn.   doubleSquareRing: dOut,wOut,dIn,wIn,gOut,gIn,sRing,openIn.
%   circularRing: r,w,gap.  cross: L,w,gap.  jerusalemCross: L,w,cl,gap.   metalFill = metal area / p^2.
mm = 1e-3;
g.p = design.p*mm;
switch lower(topology)
    case 'singlesquareloop'
        g.d = design.d*mm; g.w = design.w*mm; g.gap = g.p - g.d; g.openIn = g.d - 2*g.w;
        g.metalFill = (g.d^2 - (g.d-2*g.w)^2)/g.p^2;
    case 'doublesquarering'
        g.dOut = design.dOut*mm; g.wOut = design.wOut*mm; g.dIn = design.dIn*mm; g.wIn = design.wIn*mm;
        g.gOut = g.p - g.dOut; g.gIn = g.p - g.dIn; g.sRing = (g.dOut - 2*g.wOut - g.dIn)/2;
        g.openIn = g.dIn - 2*g.wIn;
        g.metalFill = (g.dOut^2 - (g.dOut-2*g.wOut)^2 + g.dIn^2 - (g.dIn-2*g.wIn)^2)/g.p^2;
    case 'circularring'
        g.r = design.r*mm; g.w = design.w*mm; g.gap = g.p - 2*g.r; g.openIn = 2*(g.r - g.w);
        g.metalFill = pi*(g.r^2 - (g.r-g.w)^2)/g.p^2;
    case 'cross'
        g.L = design.L*mm; g.w = design.w*mm; g.gap = g.p - g.L; g.openIn = g.L;
        g.metalFill = (2*g.L*g.w - g.w^2)/g.p^2;
    case 'jerusalemcross'
        g.L = design.L*mm; g.w = design.w*mm; g.cl = design.cl*mm; g.gap = g.p - g.L; g.openIn = g.L;
        g.metalFill = (2*g.L*g.w - g.w^2 + 4*g.cl*g.w)/g.p^2;     % caps counted without overlap correction
    otherwise
        error('fss:topology', 'Unknown topology "%s".', topology);
end
end
