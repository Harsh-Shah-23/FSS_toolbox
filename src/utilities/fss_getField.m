function v = fss_getField(s, name, default)
%FSS_GETFIELD  s.(name) if it exists and is non-empty, otherwise default.
if isstruct(s) && isfield(s, name) && ~isempty(s.(name))
    v = s.(name);
else
    v = default;
end
end
