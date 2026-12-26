function [state, text] = fss_appGenerate(state)
%FSS_APPGENERATE  Button "Generate Initial Geometry": validate, generate dimensions, check specs.
[ok, msgs, warns] = fss_validateConfig(state.cfg);
if ~ok, error('fss:validation', '%s', strjoin(msgs, ' | ')); end
[design, info] = fss_generateGeometry(state.cfg);
state.cfg.design = design; state.initial = design; state.opt = []; state.genInfo = info;
topo = fss_topologyInfo(state.cfg.topology);
lines = {};
for k = 1:numel(warns), lines{end+1} = ['NOTICE: ' warns{k}]; end %#ok<AGROW>
lines{end+1} = sprintf('Generation method: %s. %s', info.method, info.note);
if topo.supported
    lines = [lines, fss_reportString('Initial design', state.cfg, design)];
else
    lines{end+1} = 'No electromagnetic prediction for this topology (geometry and HFSS export only).';
    C = fss_geometryConstraints(state.cfg, design, state.cfg.spec.fRange(2), 0);
    v = [C.fab; C.geom]; n = [C.fabNames, C.geomNames];
    lines{end+1} = sprintf('Fabrication/geometry feasibility: %s', iff(any(v > 0), ['VIOLATED: ' strjoin(n(v > 0), '; ')], 'all satisfied'));
end
text = strjoin(lines, char(10));
end

function s = iff(c, a, b)
if c, s = a; else, s = b; end
end
