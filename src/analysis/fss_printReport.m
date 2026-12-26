function fss_printReport(label, cfg, design, R)
%FSS_PRINTREPORT  Print fss_reportString to the command window.
if nargin < 4, R = fss_checkSpecs(cfg, design); end
L = fss_reportString(label, cfg, design, R);
fprintf('\n'); for k = 1:numel(L), fprintf('%s\n', L{k}); end
end
