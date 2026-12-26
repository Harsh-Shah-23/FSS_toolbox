function [state, text] = fss_appImport(state, file)
%FSS_APPIMPORT  Button "Import HFSS Results" (.s2p or CSV). Data are labelled with their category.
state.hf = fss_importHFSS(file);
text = sprintf('Imported %d points, %.3f-%.3f GHz from %s\nData category: %s', numel(state.hf.f), min(state.hf.f)/1e9, max(state.hf.f)/1e9, file, state.hf.category);
if strcmp(state.hf.category, 'synthetic'), text = [text ' (SYNTHETIC - not HFSS)']; end
end
