function R = fss_checkSpecs(cfg, design)
%FSS_CHECKSPECS  PASS/FAIL of every specification, evaluated on the ACTUAL analytical response of
%   the given design for every condition (theta, pol) in cfg.spec.conditions, plus fabrication and
%   geometric constraints. Convergence of an optimiser is never used as evidence of success.
%   R.items : cell rows {name, value(str), requirement(str), pass(logical)}; R.allPass; R.warnings.
sp = cfg.spec; info = fss_topologyInfo(cfg.topology); nb = info.nBands;
ft = [sp.f1 sp.f2]; ft = ft(1:nb); bp = strcmpi(sp.type, 'bandpass');
items = {}; add = @(n, v, r, p) {n, v, r, logical(p)};
fmax = sp.fRange(2); thMax = max([sp.conditions.theta]);
C = fss_geometryConstraints(cfg, design, fmax, thMax);
if C.hardValid
    for ic = 1:numel(sp.conditions)
        cd = sp.conditions(ic);
        tag = sprintf('[%s %g deg] ', upper(cd.pol), cd.theta);
        try
            m = fss_responseMetrics(cfg, design, cd);
        catch err
            items(end+1,:) = add([tag 'EM evaluation'], err.message, 'must evaluate', false); %#ok<AGROW>
            continue;
        end
        for k = 1:nb
            b = sprintf('%sband %d: ', tag, k);
            err_ = (m.fres(k) - ft(k))/ft(k);
            items(end+1,:) = add([b 'resonance error'], sprintf('%.3f GHz (%+.2f %%)', m.fres(k)/1e9, 100*err_), sprintf('|err| <= %.1f %%', 100*sp.tolFrac), isfinite(err_) && abs(err_) <= sp.tolFrac); %#ok<AGROW>
            if bp
                items(end+1,:) = add([b 'insertion loss'], sprintf('%.2f dB', m.S21T(k)), sprintf('S21 >= %g dB', sp.passDB), m.S21T(k) >= sp.passDB); %#ok<AGROW>
                items(end+1,:) = add([b 'reflection'], sprintf('%.2f dB', m.S11T(k)), sprintf('S11 <= %g dB', sp.reflMaxDB), m.S11T(k) <= sp.reflMaxDB); %#ok<AGROW>
                thr = sp.edgeDBpass; cmp = '>=';
            else
                items(end+1,:) = add([b 'stopband level'], sprintf('%.2f dB', m.S21T(k)), sprintf('S21 <= %g dB', sp.stopDB), m.S21T(k) <= sp.stopDB); %#ok<AGROW>
                items(end+1,:) = add([b 'reflection'], sprintf('%.2f dB', m.S11T(k)), sprintf('S11 >= %g dB', sp.reflMinDB), m.S11T(k) >= sp.reflMinDB); %#ok<AGROW>
                thr = sp.edgeDB; cmp = '<=';
            end
            items(end+1,:) = add([b 'fractional bandwidth'], sprintf('%.2f %% (S21 %s %g dB)', 100*m.bwFrac(k), cmp, thr), sprintf('>= %.1f %%', 100*sp.bwMinFrac), isfinite(m.bwFrac(k)) && m.bwFrac(k) >= sp.bwMinFrac); %#ok<AGROW>
        end
        if nb == 2
            items(end+1,:) = add([tag 'band separation'], sprintf('%.3f GHz', m.sep/1e9), sprintf('>= %.3f GHz', sp.sepFrac*(sp.f2-sp.f1)/1e9), isfinite(m.sep) && m.sep >= sp.sepFrac*(sp.f2 - sp.f1)); %#ok<AGROW>
            if bp
                items(end+1,:) = add([tag 'rejection between bands'], sprintf('%.2f dB', m.inter), sprintf('S21 <= %g dB', sp.interRejectDB), isfinite(m.inter) && m.inter <= sp.interRejectDB); %#ok<AGROW>
            else
                items(end+1,:) = add([tag 'pass window between bands'], sprintf('%.2f dB', m.inter), sprintf('S21 >= %g dB', sp.interPeakDB), isfinite(m.inter) && m.inter >= sp.interPeakDB); %#ok<AGROW>
            end
        end
        if bp
            items(end+1,:) = add([tag 'rejection at ' sprintf('%.2f GHz', sp.fLowPass/1e9)], sprintf('%.2f dB', m.S21low), sprintf('S21 <= %g dB', sp.outRejectDB), m.S21low <= sp.outRejectDB); %#ok<AGROW>
        else
            items(end+1,:) = add([tag 'transparency at ' sprintf('%.2f GHz', sp.fLowPass/1e9)], sprintf('%.2f dB', m.S21low), sprintf('S21 >= %g dB', sp.lowPassDB), m.S21low >= sp.lowPassDB); %#ok<AGROW>
        end
    end
else
    items(end+1,:) = add('geometry validity', 'degenerate geometry (negative gap/opening)', 'valid', false);
end
vf = C.fab > 0; vg = C.geom > 0;
items(end+1,:) = add('fabrication constraints', iff(any(vf), strjoin(C.fabNames(vf), '; '), 'all satisfied'), 'all satisfied', ~any(vf));
items(end+1,:) = add('geometric constraints', iff(any(vg), strjoin(C.geomNames(vg), '; '), 'all satisfied'), 'all satisfied', ~any(vg));
R.items = items; R.allPass = all(cell2mat(items(:,4)));
R.nPass = sum(cell2mat(items(:,4))); R.nTotal = size(items, 1);
% model-validity warnings (not PASS/FAIL)
w = {}; c = fss_constants(); g = fss_geometrySI(cfg.topology, design);
if info.supported
    if g.p/(c.c0/fmax) > 0.5, w{end+1} = 'p/lambda > 0.5 at the top of the sweep: strip-grid formulas lose accuracy.'; end
    if C.metalFill > 0.5, w{end+1} = 'metal fill > 50 %: far from the sparse-grid regime assumed by the F-function.'; end
    if strcmpi(cfg.topology, 'doubleSquareRing'), w{end+1} = 'ring-to-ring coupling is an engineering approximation: calibrate with HFSS.'; end
    if thMax > 45, w{end+1} = 'oblique incidence > 45 deg: element values are fixed at normal incidence (qualitative only).'; end
else
    w{end+1} = 'UNSUPPORTED topology: no electromagnetic prediction available.';
end
R.warnings = w; R.category = 'analytical';
end

function s = iff(c, a, b)
if c, s = a; else, s = b; end
end
