function info = fss_topologyInfo(name)
%FSS_TOPOLOGYINFO  Entry of fss_topologies for a name (case-insensitive); error if unknown.
T = fss_topologies();
i = find(strcmpi({T.name}, name), 1);
if isempty(i)
    error('fss:topology', 'Unknown topology "%s". Valid: %s', name, strjoin({T.name}, ', '));
end
info = T(i);
end
