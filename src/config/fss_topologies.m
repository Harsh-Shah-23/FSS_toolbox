function T = fss_topologies()
%FSS_TOPOLOGIES  Canonical topology table. ONE name set used everywhere (match with strcmpi).
%   Fields: name, label, supported (analytical model available), nBands, vars (design fields, mm), note.
%   supported = false means "unsupported / geometry export only": geometry, plots and HFSS export
%   work, but NO electromagnetic prediction is made.
T = struct('name', {}, 'label', {}, 'supported', {}, 'nBands', {}, 'vars', {}, 'note', {});
T(1) = mk('singleSquareLoop', 'Single square loop', true, 1, {'p','d','w'}, ...
    'Langley-Parker square-loop circuit (Marcuvitz strip-grid L and C).');
T(2) = mk('doubleSquareRing', 'Double square ring', true, 2, {'p','dOut','wOut','dIn','wIn'}, ...
    'Two Langley-Parker loops + ring-to-ring coupling (engineering approximation, see README).');
T(3) = mk('circularRing', 'Circular ring', false, 1, {'p','r','w'}, ...
    'UNSUPPORTED: no verified closed-form L/C set implemented. Geometry and HFSS export only.');
T(4) = mk('cross', 'Cross (two crossed strips)', false, 1, {'p','L','w'}, ...
    'UNSUPPORTED: no verified closed-form L/C set implemented. Geometry and HFSS export only.');
T(5) = mk('jerusalemCross', 'Jerusalem cross', false, 1, {'p','L','w','cl'}, ...
    'UNSUPPORTED: no verified closed-form L/C set implemented. Geometry and HFSS export only.');
end

function s = mk(name, label, sup, nb, vars, note)
s = struct('name', name, 'label', label, 'supported', sup, 'nBands', nb, 'vars', {vars}, 'note', note);
end
