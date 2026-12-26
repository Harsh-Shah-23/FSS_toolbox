function C = fss_geometryConstraints(cfg, design, fmax, thetaMax)
%FSS_GEOMETRYCONSTRAINTS  Topology-specific constraint violations (metres; 0 = satisfied).
%   C.fab  : fabrication limits (min width/gap/spacing/opening, period range)  -> names C.fabNames
%   C.geom : geometric validity (no grating lobe up to fmax, fill factor, element ordering) -> C.geomNames
%   C.hardValid : false when the geometry is degenerate (negative gaps etc.): the EM model must not be called.
%   lim fields (mm): wMin,gMin,sMin,openMin,pMin,pMax,fillMax.
c = fss_constants(); mm = 1e-3; L = cfg.lim;
g = fss_geometrySI(cfg.topology, design);
pGL = 0.95*c.c0/(fmax*(1 + sin(thetaMax*pi/180)));
v = @(x) max(0, x);
switch lower(cfg.topology)
    case 'singlesquareloop'
        fab = [L.wMin*mm - g.w; L.gMin*mm - g.gap; L.openMin*mm - g.openIn];
        fabN = {'width >= wMin','gap to neighbour >= gMin','opening >= openMin'};
        geom = [g.metalFill - L.fillMax];  geomN = {'metal fill <= fillMax'};
        hard = g.gap > 0 && g.openIn > 0 && g.w > 0 && 2*g.w < g.p;
    case 'doublesquarering'
        fab = [L.wMin*mm - g.wOut; L.wMin*mm - g.wIn; L.gMin*mm - g.gOut; L.sMin*mm - g.sRing; L.openMin*mm - g.openIn];
        fabN = {'outer width >= wMin','inner width >= wMin','outer gap >= gMin','ring spacing >= sMin','inner opening >= openMin'};
        geom = [g.metalFill - L.fillMax];  geomN = {'metal fill <= fillMax'};
        hard = g.gOut > 0 && g.sRing > 0 && g.openIn > 0 && g.wOut > 0 && g.wIn > 0 && 2*g.wOut < g.p && 2*g.wIn < g.p;
    case 'circularring'
        fab = [L.wMin*mm - g.w; L.gMin*mm - g.gap; L.openMin*mm - g.openIn];
        fabN = {'width >= wMin','gap to neighbour >= gMin','opening >= openMin'};
        geom = [g.metalFill - L.fillMax];  geomN = {'metal fill <= fillMax'};
        hard = g.gap > 0 && g.openIn > 0 && g.w > 0;
    case 'cross'
        fab = [L.wMin*mm - g.w; L.gMin*mm - g.gap];
        fabN = {'arm width >= wMin','gap to neighbour >= gMin'};
        geom = [3*g.w - g.L; g.metalFill - L.fillMax];  geomN = {'arm length >= 3 w','metal fill <= fillMax'};
        hard = g.gap > 0 && g.w > 0 && g.L > g.w;
    case 'jerusalemcross'
        fab = [L.wMin*mm - g.w; L.gMin*mm - g.gap; L.wMin*mm - (g.cl - g.w)/2];
        fabN = {'arm width >= wMin','gap to neighbour >= gMin','cap overhang >= wMin'};
        geom = [3*g.w - g.L; g.cl - 0.6*g.L; g.metalFill - L.fillMax];
        geomN = {'arm length >= 3 w','cap length <= 0.6 L','metal fill <= fillMax'};
        hard = g.gap > 0 && g.w > 0 && g.L > g.w && g.cl > g.w;
    otherwise
        error('fss:topology', 'Unknown topology "%s".', cfg.topology);
end
fab = [fab; L.pMin*mm - g.p; g.p - L.pMax*mm];  fabN = [fabN, {'period >= pMin','period <= pMax'}];
geom = [geom; g.p - pGL];                          geomN = [geomN, {'no grating lobe in sweep'}];
C.fab = v(fab); C.fabNames = fabN; C.geom = v(geom); C.geomNames = geomN;
C.hardValid = hard && g.p < 0.99*c.c0/fmax;
C.metalFill = g.metalFill;
end
