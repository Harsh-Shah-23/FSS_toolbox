function sub = fss_applySubstrate(name, tOverride)
%FSS_APPLYSUBSTRATE  Build cfg.substrate from a library entry (all values remain editable).
%   A material NAME alone is not trusted: the full property set is stored and shown to the user.
L = fss_substrateLibrary();
i = find(strcmpi({L.name}, name), 1);
if isempty(i), error('fss:substrate', 'Unknown substrate "%s". Valid: %s', name, strjoin({L.name}, '; ')); end
sub.name = L(i).name; sub.er = L(i).er; sub.tand = L(i).tand; sub.t = L(i).tTyp;
sub.fRef = L(i).fRef; sub.note = L(i).note;
sub.dispersion = 'constant';          % 'constant' | 'wideband' (Djordjevic-Sarkar)
sub.dispFLow = 1e3; sub.dispFHigh = 1e12;
sub.epsEffMode = 'halfspace';         % 'halfspace' | 'air' | 'manual'
sub.epsEffManual = 1;
if nargin > 1 && ~isempty(tOverride), sub.t = tOverride; end
end
