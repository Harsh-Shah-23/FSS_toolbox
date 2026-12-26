function ok = fss_testExtended()
%FSS_TESTEXTENDED  Tests for the features added in the second iteration: topologies, materials, dispersion,
%   conductor model, ring coupling, bandpass complement, specification PASS/FAIL, optimisation tools,
%   HFSS calibration (SYNTHETIC data only), GUI input parsing and app actions.
c = fss_constants(); res = []; 
    function chk(name, cond, detail)
        res(end+1) = logical(cond);
        if cond, s = 'PASS'; else, s = 'FAIL'; end
        fprintf('  [%s] %-62s %s\n', s, name, detail);
    end
cfg = fss_defaultConfig('doubleSquareRing', 'FR-4', 'Copper'); d0 = struct('p',14,'dOut',13.2,'wOut',0.8,'dIn',10.0,'wIn',0.3); cfg.design = d0;
% --- topologies
T = fss_topologies(); sup = [T.supported];
chk('Five canonical topology names, 2 supported', numel(T) == 5 && sum(sup) == 2, strjoin({T.name}, ','));
chk('Topology lookup is case-insensitive (strcmpi)', strcmp(fss_topologyInfo('DOUBLEsquarering').name, 'doubleSquareRing'), '');
e = false; try, fss_topologyInfo('doublesquarerings'); catch, e = true; end
chk('Unknown topology name rejected', e, '');
for k = 1:5
    cf = fss_defaultConfig(T(k).name); [d, ~] = fss_generateGeometry(cf); C = fss_geometryConstraints(cf, d, 8e9, 0);
    pr = fss_geometryPrimitives(T(k).name, d); g = fss_geometrySI(T(k).name, d);
    chk(['Generator + primitives valid: ' T(k).name], C.hardValid && ~isempty(pr) && g.metalFill > 0 && g.metalFill < 1, sprintf('fill %.2f', g.metalFill));
end
e = false; cfx = fss_defaultConfig('cross'); [dx, ~] = fss_generateGeometry(cfx);
try, fss_evaluateEM(cfx, dx, 1e9, 0, 'TE'); catch err, e = strcmp(err.identifier, 'fss:unsupportedTopology'); end
chk('Unsupported topology: EM evaluation refused (no fake numbers)', e, '');
e = false; try, fss_optimize(cfx, true); catch err, e = strcmp(err.identifier, 'fss:unsupportedTopology'); end
chk('Unsupported topology: optimisation refused', e, '');
% --- materials
SL = fss_substrateLibrary(); names = {SL.name};
need = {'FR-4','Rogers RO4003C','Rogers RO4350B','Rogers RT/duroid 5880','Alumina 96%','PTFE (unfilled)','Kapton/Polyimide','Custom'};
chk('Substrate library has the required materials', all(ismember(need, names)) && any(strncmp(names, 'Taconic', 7)), sprintf('%d entries', numel(SL)));
chk('Every substrate has er>=1, tand>=0, fRef>0', all([SL.er] >= 1) && all([SL.tand] >= 0) && all([SL.fRef] > 0), '');
CL = fss_conductorLibrary(); chk('Conductor library (Cu, Ag, Au, Al, custom)', numel(CL) == 5 && all([CL.sigma] > 1e7), '');
% --- dispersion
sb = cfg.substrate; sb.dispersion = 'wideband'; ep = fss_epsilonOfF(sb, sb.fRef);
chk('Wideband model reproduces er and tand at fRef', abs(real(ep) - sb.er) < 1e-9 && abs(-imag(ep)/real(ep) - sb.tand) < 1e-9, sprintf('%.4f %.4f', real(ep), -imag(ep)/real(ep)));
ep2 = fss_epsilonOfF(sb, [1e8 1e10]); chk('Wideband model: eps'' decreases with f, tand ~ constant (causal)', real(ep2(1)) > real(ep2(2)) && abs(imag(ep2(1))/real(ep2(1)) - imag(ep2(2))/real(ep2(2))) < 0.2*sb.tand, '');
ee = fss_epsEff(cfg.substrate, 3e9); chk('eps_eff halfspace = (er+1)/2', abs(ee - (cfg.substrate.er + 1)/2) < 1e-12, '');
% --- conductor
cn = struct('sigma', 5.8e7, 'thickness_um', Inf, 'roughness_um', 0); [Rs, ~, dl] = fss_conductorSurface(cn, 3e9);
chk('Skin depth and Rs (copper, 3 GHz)', abs(dl - sqrt(1/(pi*3e9*c.mu0*5.8e7))) < 1e-12 && abs(Rs - 1/(5.8e7*dl)) < 1e-9, sprintf('delta %.2f um, Rs %.4f ohm/sq', dl*1e6, Rs));
cn.thickness_um = 0.05; Rt = fss_conductorSurface(cn, 3e9); chk('Thin film: Rs -> 1/(sigma t)', abs(Rt*5.8e7*0.05e-6 - 1) < 0.01, sprintf('%.4f', Rt*5.8e7*0.05e-6));
cn.thickness_um = Inf; cn.roughness_um = 50; Rr = fss_conductorSurface(cn, 3e9); chk('Roughness (Hammerstad) saturates at factor 2', abs(Rr/Rs - 2) < 0.01, sprintf('%.3f', Rr/Rs));
cn.roughness_um = 0.5; Rr = fss_conductorSurface(cn, 3e9); chk('Roughness raises Rs by 1 < K < 2', Rr > Rs && Rr < 2*Rs, sprintf('K = %.3f', Rr/Rs));
cr = cfg; cr.conductor.roughness_um = 1; o1 = fss_evaluateEM(cfg, d0, 3.5e9, 0, 'TE'); o2 = fss_evaluateEM(cr, d0, 3.5e9, 0, 'TE');
chk('Roughness actually enters the circuit (R increases)', o2.ec.R(1) > o1.ec.R(1), '');
% --- inductive width factor option
c1w = cfg; c1w.model.wFactorL = 1; c2w = cfg; e2 = fss_circuitElements(c2w, d0, 3e9); e1 = fss_circuitElements(c1w, d0, 3e9);
chk('wFactorL option changes X_L (documented unresolved literature ambiguity)', e1.XL(1) > e2.XL(1)*1.0 && abs(e1.XL(1) - e2.XL(1)) > 1, sprintf('X_L %.1f (w) vs %.1f (2w) ohm', e1.XL(1), e2.XL(1)));
% --- coupling
cu = cfg; cu.model.coupling = false; f = linspace(1e9, 8e9, 300);
ecC = fss_circuitElements(cfg, d0, f); ecU = fss_circuitElements(cu, d0, f);
chk('Coupling elements positive, 0 < km < 1', all(ecC.Cm > 0) && ecC.km > 0 && ecC.km < 1, sprintf('Cm %.3f pF, km %.3f', ecC.Cm(1)*1e12, ecC.km));
ecZ = ecC; ecZ.Cm = 0*ecZ.Cm; ecZ.M = 0*ecZ.M; Yz = fss_sheetAdmittance(ecZ); w = 2*pi*f;
Yb = 1./(ecU.R(1,:) + 1j*(ecU.XL(1,:) + ecU.Xint(1,:)) - 1j./ecU.BC(1,:)) + 1./(ecU.R(2,:) + 1j*(ecU.XL(2,:) + ecU.Xint(2,:)) - 1j./ecU.BC(2,:));
chk('Cm = M = 0 reduces to two parallel series branches', max(abs(Yz - Yb)./abs(Yb)) < 1e-9, sprintf('%.1e', max(abs(Yz - Yb)./abs(Yb))));
oc = fss_evaluateEM(cfg, d0, f, 0, 'TE'); ou = fss_evaluateEM(cu, d0, f, 0, 'TE');
chk('Coupling changes the response (dual-band mode pulling)', max(abs(oc.S21dB - ou.S21dB)) > 3, sprintf('%.1f dB', max(abs(oc.S21dB - ou.S21dB))));
cm = cfg; cm.calib.kCm = 2; ecK = fss_circuitElements(cm, d0, 3e9); chk('Calibration factor kCm scales Cm', abs(ecK.Cm(1)/ecC.Cm(1)*1 - 2) < 1e-9 || abs(ecK.Cm/fss_circuitElements(cfg, d0, 3e9).Cm - 2) < 1e-9, '');
% --- bandpass complement
cb = cfg; cb.spec.type = 'bandpass'; cb.conductor.sigma = Inf; cb.substrate.tand = 0; ob = fss_evaluateEM(cb, d0, f, 30, 'TM');
chk('Bandpass (Booker complement): lossless power conservation', max(abs(abs(ob.S11).^2 + abs(ob.S21).^2 - 1)) < 1e-9, '');
cb.model.coupling = false; cs = cb; cs.spec.type = 'bandstop'; r = fss_resonances(cb, d0);
ob = fss_evaluateEM(cb, d0, r.fDisp(1)*(1 + 1e-7), 0, 'TE'); chk('Bandpass: full transmission at the branch resonance', ob.S21dB > -0.5, sprintf('%.3f dB', ob.S21dB));
% --- spec checking
R = fss_checkSpecs(cfg, d0); chk('checkSpecs returns items with logical PASS/FAIL', R.nTotal >= 10 && islogical(R.allPass), sprintf('%d/%d', R.nPass, R.nTotal));
cw = cfg; cw.spec.f1 = 3.0e9; Rw = fss_checkSpecs(cw, d0); chk('Wrong target frequency is reported as FAIL', ~Rw.allPass, sprintf('%d/%d PASS', Rw.nPass, Rw.nTotal));
bad = d0; bad.wOut = 0.05; Rb = fss_checkSpecs(cfg, bad); chk('Fabrication violation (0.05 mm line) reported as FAIL', ~Rb.items{end-1,4}, Rb.items{end-1,2});
cm2 = cfg; cm2.spec.conditions = struct('theta', {0, 30}, 'pol', {'TE', 'TM'}); Rm = fss_checkSpecs(cm2, d0);
chk('Multiple (theta, pol) conditions are all checked', Rm.nTotal > R.nTotal, sprintf('%d items', Rm.nTotal));
% --- validation messages
cv = cfg; cv.spec.f2 = 3e9; [okv, m] = fss_validateConfig(cv); chk('Validation: f2 < f1 rejected with message', ~okv && ~isempty(m), strjoin(m, ' | '));
cv = cfg; cv.substrate.er = 0.5; [okv, ~] = fss_validateConfig(cv); chk('Validation: er < 1 rejected', ~okv, '');
[okv, ~, wn] = fss_validateConfig(fss_defaultConfig('jerusalemCross')); chk('Validation: unsupported topology -> notice, not error', okv && ~isempty(wn), '');
% --- optimisation tools
cq = fss_defaultConfig('singleSquareLoop', 'Rogers RO4003C'); cq.spec.f1 = 2.45e9; cq.spec.fRange = [1e9 5e9]; cq.spec.fLowPass = 1e9;
cq.opt.pso.verbose = false; cq.opt.ga.verbose = false; cq.opt.nSeeds = 2; cq.opt.nPareto = 3;
Tc = fss_compareOptimizers(cq, 2, true); chk('PSO/GA seed comparison runs (2 seeds)', all(isfinite(Tc.J(:))) && size(Tc.J, 1) == 2, '');
P = fss_paretoSweep(cq, 3, true); chk('Pareto sweep returns a non-dominated set', any(P.nondominated), sprintf('%d points', sum(P.nondominated)));
Ro = fss_optimize(cq, true); chk('Optimiser report is computed from the actual response', isfield(Ro.best.report, 'items') && Ro.best.report.nTotal > 0, sprintf('%d/%d PASS', Ro.best.report.nPass, Ro.best.report.nTotal));
% --- weights drive the cost
cw1 = cfg; cw1.spec.bwMinFrac = 0.4; S = fss_designSpec(cw1); x = S.fromDesign(d0); J1 = fss_cost(x, cw1, S);
cw1.opt.weights.bandwidth = 5; J2 = fss_cost(x, cw1, S); cw1.opt.weights.bandwidth = 0; J3 = fss_cost(x, cw1, S);
chk('User weights change the cost (bandwidth term)', J2 > J1 && J1 > J3, sprintf('%.3g > %.3g > %.3g', J2, J1, J3));
% --- calibration with SYNTHETIC data
tmp = tempname; mkdir(tmp); ff = linspace(1e9, 8e9, 141); cal = cfg.calib; cal.kCo = 0.94; cal.kCi = 0.96; cs2 = cfg; cs2.calib = cal;
o = fss_evaluateEM(cs2, d0, ff, 0, 'TE'); fn = fullfile(tmp, 'SYNTHETIC_cal.csv'); fid = fopen(fn, 'w'); fprintf(fid, 'Freq [GHz],dB(S(1,1)),dB(S(2,1))\n'); fprintf(fid, '%.5f,%.5f,%.5f\n', [ff(:)/1e9 o.S11dB(:) o.S21dB(:)].'); fclose(fid);
hf = fss_importHFSS(fn); [cfgCal, cl] = fss_calibrateFromHFSS(cfg, d0, hf);
chk('Calibration reduces the mismatch to SYNTHETIC data', cl.rmseAfter < 0.5*cl.rmseBefore && ~isempty(cfgCal.calibSource), sprintf('%.2f -> %.2f dB', cl.rmseBefore, cl.rmseAfter));
cmp = fss_compareHFSS(cfg, d0, hf, '', false); if ishandle(cmp.fig), close(cmp.fig); end
chk('Comparison labels the reference as SYNTHETIC', ~isempty(strfind(cmp.refLabel, 'SYNTHETIC')), cmp.refLabel);
% --- HFSS export for every topology
allOK = true;
for k = 1:5
    cf = fss_defaultConfig(T(k).name); [d, ~] = fss_generateGeometry(cf); fl = fss_exportHFSS(cf, d, tmp, T(k).name);
    allOK = allOK && all(cellfun(@(x) exist(x, 'file') == 2, fl));
    txt = fileread(fl{3}); allOK = allOK && ~isempty(strfind(txt, 'CreateRectangle')) || ~isempty(strfind(txt, 'CreateCircle'));
end
chk('HFSS export (CSV, materials, script, guide) for all 5 topologies', allOK, '');
% --- GUI parsing and app actions
v = struct('topology','doubleSquareRing','substrateName','FR-4','dispersion','constant','conductorName','Copper','specType','bandstop','er','4.3','tand','0.025','tSub','1.6','fRef','1','sigma','5.8e7','cThick','35','cRough','0','f1','3.5','f2','5.8','fmin','1.5','fmax','8','tol','2','bwMin','3','stopDB','-20','passDB','-3','reflDB','-1','conditions','TE:0, TM:30','nPop','30','nIter','40','nSeeds','2','w_resonance','1','w_bandwidth','1','w_level','1','w_insertionLoss','0.5','w_fabrication','1','w_geometry','1','wMin','0.2','gMin','0.2','sMin','0.2','pMax','24');
[cg, er] = fss_guiParseInputs(v); chk('GUI input parser accepts valid input (2 conditions)', isempty(er) && numel(cg.spec.conditions) == 2, '');
v.er = 'abc'; [~, er] = fss_guiParseInputs(v); chk('GUI input parser reports invalid numbers', ~isempty(er), strjoin(er, ' | '));
st = fss_appState(cq); [st, t1] = fss_appGenerate(st); chk('App: Generate Initial Geometry', ~isempty(st.cfg.design) && ~isempty(t1), '');
[st, t2] = fss_appOptimize(st, true, false); chk('App: Run Optimization', ~isempty(st.opt) && ~isempty(t2), '');
[cv2, t3] = fss_appCompare(st); chk('App: Compare Initial vs Optimized', numel(cv2) == 2 && ~isempty(t3), '');
[fl, ~] = fss_appExport(st, tmp); chk('App: Export HFSS Dimensions', all(cellfun(@(x) exist(x, 'file') == 2, fl)), '');
[st, ~] = fss_appImport(st, fn); chk('App: Import HFSS Results (SYNTHETIC flagged)', strcmp(st.hf.category, 'synthetic'), '');
dd = st.opt.best.design; ff2 = linspace(1e9, 5e9, 101); oo = fss_evaluateEM(cq, dd, ff2, 0, 'TE'); fn2 = fullfile(tmp, 'SYNTHETIC_loop.csv');
fid = fopen(fn2, 'w'); fprintf(fid, 'Freq [GHz],dB(S(1,1)),dB(S(2,1))\n'); fprintf(fid, '%.5f,%.5f,%.5f\n', [ff2(:)/1e9 oo.S11dB(:) oo.S21dB(:)].'); fclose(fid);
[st, ~] = fss_appImport(st, fn2); [st, cm3, t4] = fss_appCompareHFSS(st, false); chk('App: Compare Analytical vs HFSS', isfield(cm3, 'rmse21') && cm3.rmse21 < 1 && ~isempty(t4), sprintf('RMSE %.2f dB (identical synthetic data, interpolation error of a coarse grid)', cm3.rmse21));
ok = all(res); fprintf('\n%d / %d extended tests passed.\n', sum(res), numel(res));
end
