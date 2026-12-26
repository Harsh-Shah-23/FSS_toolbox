function S = fss_designSpec(cfg)
%FSS_DESIGNSPEC  Topology-specific optimisation variables, bounds (from the fabrication limits) and mappings.
%   S.vars : variable names (mm).  S.lb, S.ub : bounds.  S.toDesign(x) / S.fromDesign(design).
%   double ring : x = [p gOut wOut sRing wIn]  (dOut = p-gOut, dIn = dOut-2 wOut-2 sRing: rings cannot overlap)
%   single loop : [p g w]  (d = p-g)    circular ring: [p g w] (r = (p-g)/2)
%   cross       : [p g w]  (L = p-g)    Jerusalem cross: [p g w cl]
%   cfg.opt.optThickness appends substrate thickness tSub [mm] (bounds lim.tMin..tMax).
c = fss_constants(); L = cfg.lim;
fmax = cfg.spec.fRange(2);
thMax = max([cfg.spec.conditions.theta]);
pGL = 0.95*c.c0/(fmax*(1 + sin(thMax*pi/180)))*1e3;           % mm
pU = min(L.pMax, pGL);
switch lower(cfg.topology)
    case 'doublesquarering'
        S.vars = {'p','gOut','wOut','sRing','wIn'};
        S.lb = [L.pMin L.gMin L.wMin L.sMin L.wMin];
        S.ub = [pU L.gMax L.wMax L.sMax L.wMax];
        S.toDesign = @(x) struct('p',x(1),'dOut',x(1)-x(2),'wOut',x(3),'dIn',x(1)-x(2)-2*x(3)-2*x(4),'wIn',x(5));
        S.fromDesign = @(d) [d.p, d.p-d.dOut, d.wOut, (d.dOut-2*d.wOut-d.dIn)/2, d.wIn];
    case 'singlesquareloop'
        S.vars = {'p','g','w'};
        S.lb = [L.pMin L.gMin L.wMin]; S.ub = [pU L.gMax L.wMax];
        S.toDesign = @(x) struct('p',x(1),'d',x(1)-x(2),'w',x(3));
        S.fromDesign = @(d) [d.p, d.p-d.d, d.w];
    case 'circularring'
        S.vars = {'p','g','w'};
        S.lb = [L.pMin L.gMin L.wMin]; S.ub = [pU L.gMax L.wMax];
        S.toDesign = @(x) struct('p',x(1),'r',(x(1)-x(2))/2,'w',x(3));
        S.fromDesign = @(d) [d.p, d.p-2*d.r, d.w];
    case 'cross'
        S.vars = {'p','g','w'};
        S.lb = [L.pMin L.gMin L.wMin]; S.ub = [pU L.gMax L.wMax];
        S.toDesign = @(x) struct('p',x(1),'L',x(1)-x(2),'w',x(3));
        S.fromDesign = @(d) [d.p, d.p-d.L, d.w];
    case 'jerusalemcross'
        S.vars = {'p','g','w','cl'};
        S.lb = [L.pMin L.gMin L.wMin 2*L.wMin]; S.ub = [pU L.gMax L.wMax 6];
        S.toDesign = @(x) struct('p',x(1),'L',x(1)-x(2),'w',x(3),'cl',x(4));
        S.fromDesign = @(d) [d.p, d.p-d.L, d.w, d.cl];
    otherwise
        error('fss:topology', 'Unknown topology "%s".', cfg.topology);
end
if fss_getField(cfg.opt, 'optThickness', false)
    S.vars{end+1} = 'tSub'; S.lb(end+1) = L.tMin; S.ub(end+1) = L.tMax;
    base = S.toDesign; baseF = S.fromDesign; n = numel(S.vars);
    S.toDesign = @(x) setfield(base(x(1:n-1)), 'tSub', x(n)); %#ok<SFLD>
    S.fromDesign = @(d) [baseF(d), fss_getField(d, 'tSub', cfg.substrate.t)];
end
end
