function fss_drawGeometry(ax, topology, design, nTile)
%FSS_DRAWGEOMETRY  Draw nTile x nTile cells (nTile = 1 or 3) into axes ax from the drawing primitives.
cu = [0.85 0.55 0.25]; prim = fss_geometryPrimitives(topology, design);
axes(ax); cla(ax); hold(ax, 'on'); h = (nTile - 1)/2;
for i = -h:h
    for j = -h:h
        for k = 1:numel(prim)
            p = prim(k); col = cu; if strcmp(p.op, 'subtract'), col = [1 1 1]; end
            if strcmp(p.type, 'rect')
                x = i*design.p + p.cx + p.sx/2*[-1 1 1 -1]; y = j*design.p + p.cy + p.sy/2*[-1 -1 1 1];
            else
                t = linspace(0, 2*pi, 121); x = i*design.p + p.cx + p.r*cos(t); y = j*design.p + p.cy + p.r*sin(t);
            end
            patch(x, y, col, 'EdgeColor', 'none', 'Parent', ax);
        end
    end
end
if nTile == 1
    rectangle('Position', [-design.p/2 -design.p/2 design.p design.p], 'EdgeColor', 'k', 'LineStyle', '--', 'Parent', ax);
    m = design.p/2*1.15;
else
    m = nTile/2*design.p*1.05;
end
axis(ax, 'equal'); axis(ax, [-m m -m m]); box(ax, 'on'); xlabel(ax, 'x [mm]'); ylabel(ax, 'y [mm]');
end
