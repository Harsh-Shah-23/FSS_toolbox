function cnd = fss_applyConductor(name)
%FSS_APPLYCONDUCTOR  Build cfg.conductor from a library entry (sigma, thickness, roughness all used by the loss model).
L = fss_conductorLibrary();
i = find(strcmpi({L.name}, name), 1);
if isempty(i), error('fss:conductor', 'Unknown conductor "%s". Valid: %s', name, strjoin({L.name}, '; ')); end
cnd.name = L(i).name; cnd.sigma = L(i).sigma; cnd.thickness_um = L(i).thickness_um;
cnd.roughness_um = 0; cnd.note = L(i).note;
end
