function fig = fss_plotResponse(curves, cfg, ttl, outdir, visible, name)
%FSS_PLOTRESPONSE  S21 and S11 overlay figure. Curve labels must name the data category
%   ('(analytical LC)', '(calibrated LC)', '(HFSS)', '(SYNTHETIC)').
if nargin < 4, outdir = ''; end
if nargin < 5, visible = true; end
if nargin < 6, name = 'response'; end
fig = fss_newfig(visible, 1100, 450);
a1 = subplot(1,2,1); fss_drawResponse(a1, curves, cfg, 'S21'); title(a1, ['Transmission - ' ttl]);
a2 = subplot(1,2,2); fss_drawResponse(a2, curves, cfg, 'S11'); title(a2, ['Reflection - ' ttl]);
fss_savefig(fig, outdir, name);
end
