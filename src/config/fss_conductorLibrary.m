function L = fss_conductorLibrary()
%FSS_CONDUCTORLIBRARY  Predefined conductors: conductivity [S/m], typical thickness [um] and a typical
%   RMS surface roughness [um] (informational: the loss model uses cfg.conductor.roughness_um, default 0).
%   Conductivities are standard handbook values (bulk, room temperature) - verify for plated/ED foils.
L = struct('name', {}, 'sigma', {}, 'thickness_um', {}, 'roughTyp_um', {}, 'note', {});
L(end+1) = mk('Copper',    5.8e7, 35,  1.0, 'Annealed bulk 5.8e7 S/m; ED foil is rougher (RMS ~0.5-2 um).');
L(end+1) = mk('Silver',    6.3e7, 10,  0.3, 'Bulk silver 6.3e7 S/m.');
L(end+1) = mk('Gold',      4.1e7, 5,   0.3, 'Bulk gold ~4.1e7 S/m.');
L(end+1) = mk('Aluminium', 3.5e7, 18,  0.5, 'Bulk aluminium ~3.5-3.8e7 S/m.');
L(end+1) = mk('Custom',    5.8e7, 35,  0.0, 'Enter your own values.');
end

function s = mk(n, sg, t, r, note)
s = struct('name', n, 'sigma', sg, 'thickness_um', t, 'roughTyp_um', r, 'note', note);
end
