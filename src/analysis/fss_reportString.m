function s = fss_reportString(label, cfg, design, R)
%FSS_REPORTSTRING  Text report: dimensions, circuit values, resonances/bandwidth and the PASS/FAIL table.
if nargin < 4, R = fss_checkSpecs(cfg, design); end
info = fss_topologyInfo(cfg.topology); L = {};
L{end+1} = sprintf('=== %s | %s | %s | %s [analytical LC model - not HFSS] ===', label, info.label, cfg.substrate.name, cfg.conductor.name);
fn = fieldnames(design); t = ' dimensions (mm):';
for k = 1:numel(fn), t = [t sprintf(' %s=%.3f', fn{k}, design.(fn{k}))]; end %#ok<AGROW>
L{end+1} = t;
if info.supported
    r = fss_resonances(cfg, design);
    for b = 1:numel(r.L)
        L{end+1} = sprintf(' branch %d: L=%.3f nH  C=%.4f pF  f0(static)=%.3f GHz  f0(disp.)=%.3f GHz', b, r.L(b)*1e9, r.C(b)*1e12, r.fStatic(b)/1e9, r.fDisp(b)/1e9); %#ok<AGROW>
    end
    if strcmpi(cfg.topology, 'doubleSquareRing')
        g = fss_geometrySI(cfg.topology, design); rc = fss_ringCoupling(g, cfg.conductor, 1);
        sb = cfg.substrate; ee = (sb.er + 1)/2; if sb.t <= 0 || sb.er == 1, ee = 1; end
        L{end+1} = sprintf(' ring coupling: Cm=%.3f pF  km=%.3f  (calib kCm=%.2f kM=%.2f)', rc.CmPerEps*ee*1e12, rc.km, cfg.calib.kCm, cfg.calib.kM);
    end
    for ic = 1:numel(cfg.spec.conditions)
        cd = cfg.spec.conditions(ic);
        try
            m = fss_responseMetrics(cfg, design, cd);
            L{end+1} = sprintf(' [%s %g deg] resonances %s GHz | depth %s dB | fractional BW %s %%', cd.pol, cd.theta, mat2str(m.fres/1e9, 4), mat2str(m.depth, 3), mat2str(100*m.bwFrac, 3)); %#ok<AGROW>
        catch err
            L{end+1} = sprintf(' [%s %g deg] response not available: %s', cd.pol, cd.theta, err.message); %#ok<AGROW>
        end
    end
else
    L{end+1} = [' NOTICE: ' info.note];
end
for k = 1:numel(R.warnings), L{end+1} = [' WARNING: ' R.warnings{k}]; end %#ok<AGROW>
for k = 1:size(R.items, 1)
    st = 'FAIL'; if R.items{k,4}, st = 'PASS'; end
    L{end+1} = sprintf('  [%s] %-44s %-30s (req: %s)', st, R.items{k,1}, R.items{k,2}, R.items{k,3}); %#ok<AGROW>
end
if R.allPass, v = 'ALL SPECS MET'; else, v = 'NOT ALL SPECS MET'; end
L{end+1} = sprintf(' SPECIFICATION SUMMARY: %d / %d PASS -> %s', R.nPass, R.nTotal, v);
s = L;
end
