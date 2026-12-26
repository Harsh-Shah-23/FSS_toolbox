function prim = fss_geometryPrimitives(topology, design)
%FSS_GEOMETRYPRIMITIVES  Ordered list of drawing primitives (mm), unit cell centred at the origin.
%   Each primitive: type ('rect'|'circle'), op ('add'|'subtract'), name, cx, cy, sx, sy (rect size)
%   or r (circle radius). Applied in order: used by plots and by the HFSS export for ALL topologies.
mk = @(t, op, nm, cx, cy, sx, sy, r) struct('type', t, 'op', op, 'name', nm, 'cx', cx, 'cy', cy, 'sx', sx, 'sy', sy, 'r', r);
prim = struct('type', {}, 'op', {}, 'name', {}, 'cx', {}, 'cy', {}, 'sx', {}, 'sy', {}, 'r', {});
d = design;
switch lower(topology)
    case 'singlesquareloop'
        prim(end+1) = mk('rect', 'add',      'Loop_outer', 0, 0, d.d, d.d, 0);
        prim(end+1) = mk('rect', 'subtract', 'Loop_inner', 0, 0, d.d-2*d.w, d.d-2*d.w, 0);
    case 'doublesquarering'
        prim(end+1) = mk('rect', 'add',      'Outer_outer', 0, 0, d.dOut, d.dOut, 0);
        prim(end+1) = mk('rect', 'subtract', 'Outer_inner', 0, 0, d.dOut-2*d.wOut, d.dOut-2*d.wOut, 0);
        prim(end+1) = mk('rect', 'add',      'Inner_outer', 0, 0, d.dIn, d.dIn, 0);
        prim(end+1) = mk('rect', 'subtract', 'Inner_inner', 0, 0, d.dIn-2*d.wIn, d.dIn-2*d.wIn, 0);
    case 'circularring'
        prim(end+1) = mk('circle', 'add',      'Ring_outer', 0, 0, 0, 0, d.r);
        prim(end+1) = mk('circle', 'subtract', 'Ring_inner', 0, 0, 0, 0, d.r-d.w);
    case 'cross'
        prim(end+1) = mk('rect', 'add', 'Bar_x', 0, 0, d.L, d.w, 0);
        prim(end+1) = mk('rect', 'add', 'Bar_y', 0, 0, d.w, d.L, 0);
    case 'jerusalemcross'
        prim(end+1) = mk('rect', 'add', 'Bar_x', 0, 0, d.L, d.w, 0);
        prim(end+1) = mk('rect', 'add', 'Bar_y', 0, 0, d.w, d.L, 0);
        e = d.L/2 - d.w/2;
        prim(end+1) = mk('rect', 'add', 'Cap_xp', e, 0, d.w, d.cl, 0);
        prim(end+1) = mk('rect', 'add', 'Cap_xm', -e, 0, d.w, d.cl, 0);
        prim(end+1) = mk('rect', 'add', 'Cap_yp', 0, e, d.cl, d.w, 0);
        prim(end+1) = mk('rect', 'add', 'Cap_ym', 0, -e, d.cl, d.w, 0);
    otherwise
        error('fss:topology', 'Unknown topology "%s".', topology);
end
end
