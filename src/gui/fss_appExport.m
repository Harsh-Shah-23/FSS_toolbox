function [files, text] = fss_appExport(state, outdir)
%FSS_APPEXPORT  Button "Export HFSS Dimensions": optimised design if available, otherwise the initial one.
if isempty(state.cfg.design), error('fss:state', 'Generate the initial geometry first.'); end
d = state.cfg.design; tag = 'initial';
if ~isempty(state.opt), d = state.opt.best.design; tag = 'optimised'; end
files = fss_exportHFSS(state.cfg, d, outdir, [state.cfg.topology '_' tag]);
text = sprintf('Exported (%s design) to %s:\n  %s', tag, outdir, strjoin(cellfun(@(x) x, files, 'UniformOutput', false), sprintf('\n  ')));
end
