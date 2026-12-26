function fss_ensureDir(d)
%FSS_ENSUREDIR  Create directory d if it does not exist.
if ~isempty(d) && ~exist(d, 'dir'), mkdir(d); end
end
