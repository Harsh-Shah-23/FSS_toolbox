function fig = fss_plotGeometry(topology, design, outdir, visible, name)
%FSS_PLOTGEOMETRY  Unit cell and 3x3 array figure (all topologies).
if nargin < 3, outdir = ''; end
if nargin < 4, visible = true; end
if nargin < 5, name = 'geometry'; end
fig = fss_newfig(visible, 1000, 480);
a1 = subplot(1,2,1); fss_drawGeometry(a1, topology, design, 1); title(a1, sprintf('%s unit cell (p = %.2f mm)', topology, design.p));
a2 = subplot(1,2,2); fss_drawGeometry(a2, topology, design, 3); title(a2, '3 \times 3 array');
fss_savefig(fig, outdir, name);
end
