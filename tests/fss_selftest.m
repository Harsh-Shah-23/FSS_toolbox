function ok = fss_selftest()
%FSS_SELFTEST  Core verification (carried over from the first version of this project, adapted to the new
%   call signatures): equations, limiting cases, power conservation, constraints, optimiser sanity,
%   numerical stability and HFSS file I/O. SYNTHETIC files are generated from the model itself and only test parsers.
c = fss_constants(); eta0 = c.eta0;
cfg = fss_defaultConfig('doubleSquareRing', 'FR-4', 'Copper');
d0 = struct('p',14,'dOut',13.2,'wOut',0.8,'dIn',10.0,'wIn',0.3); cfg.design = d0;
cfgL = cfg; cfgL.conductor.sigma = Inf; cfgL.substrate.tand = 0;            % lossless variants
cfgU = cfg; cfgU.model.coupling = false;                                    % uncoupled branches
cfgLU = cfgL; cfgLU.model.coupling = false;
res = []; names = {};
    function chk(name, cond, detail)
        res(end+1) = logical(cond); names{end+1} = name; %#ok<AGROW>
        if cond, s = 'PASS'; else, s = 'FAIL'; end
        fprintf('  [%s] %-60s %s\n', s, name, detail);
    end
% T1 static limit of F
p = 14e-3; w = 1e-3; F = fss_langleyF(p, w, 1e6); Fs = (p/1e6)*log(1/sin(pi*w/(2*p)));
chk('F -> (p/lam) ln csc(pi w/2p) as lambda -> inf', abs(F-Fs)/Fs < 1e-6, sprintf('rel.err %.1e', abs(F-Fs)/Fs));
% T2 quasi-static L, C equal X_L/w and B_C/w at very low f
ec = fss_circuitElements(cfgLU, d0, 1e5); w0 = 2*pi*1e5;
eL = abs(ec.XL(1)/w0/ec.Lstatic(1) - 1); eC = abs(ec.BC(1)/w0/ec.Cstatic(1) - 1);
chk('Lumped L, C consistent with F-based X_L, B_C (units)', eL < 1e-6 && eC < 1e-6, sprintf('%.1e / %.1e', eL, eC));
chk('L in nH range, C in 0.01-1 pF range', ec.Lstatic(1) > 1e-9 && ec.Lstatic(1) < 2e-8 && ec.Cstatic(1) > 1e-14 && ec.Cstatic(1) < 1e-12, sprintf('L=%.2f nH, C=%.3f pF', ec.Lstatic(1)*1e9, ec.Cstatic(1)*1e12));
% T3 power conservation (lossless, coupling ON and OFF)
f = linspace(0.5e9, 8e9, 400); worst = 0;
for cc = {cfgL, cfgLU}, for th = [0 30 60], for pl = {'TE', 'TM'}
    o = fss_evaluateEM(cc{1}, d0, f, th, pl{1}); worst = max(worst, max(abs(abs(o.S11).^2 + abs(o.S21).^2 - 1)));
end, end, end
chk('Lossless: |S11|^2+|S21|^2 = 1 (TE/TM, 0/30/60 deg, coupling on/off)', worst < 1e-9, sprintf('max dev %.1e', worst));
% T4 passivity with losses
mn = 1; for th = [0 45], for pl = {'TE', 'TM'}
    o = fss_evaluateEM(cfg, d0, f, th, pl{1}); mn = min(mn, min(o.absorp));
end, end
chk('Lossy: absorptance >= 0 (passive)', mn > -1e-12, sprintf('min A = %.1e', mn));
% T5 TE = TM at normal incidence
a = fss_evaluateEM(cfg, d0, f, 0, 'TE'); b = fss_evaluateEM(cfg, d0, f, 0, 'TM');
chk('TE = TM at normal incidence (4-fold symmetric cell)', max(abs(a.S21 - b.S21)) < 1e-12, sprintf('%.1e', max(abs(a.S21 - b.S21))));
% T6 t = 0 limit
c6 = cfgL; c6.substrate.t = 0; c6.substrate.er = 1; o = fss_evaluateEM(c6, d0, f, 0, 'TE'); S21ref = 2./(2 + o.Ysheet*eta0);
chk('Free-standing sheet: S21 = 2/(2+Y*eta0)', max(abs(o.S21 - S21ref)) < 1e-12, sprintf('%.1e', max(abs(o.S21 - S21ref))));
% T7 er = 1 slab transparent
c7 = cfgL; c7.substrate.er = 1; c7.substrate.t = 5; c8 = c7; c8.substrate.t = 0;
o1 = fss_evaluateEM(c7, d0, f, 40, 'TM'); o2 = fss_evaluateEM(c8, d0, f, 40, 'TM');
dv = max([max(abs(abs(o1.S21) - abs(o2.S21))), max(abs(o1.S11 - o2.S11))]);
chk('er = 1: slab only adds phase (|S21|, S11 unchanged)', dv < 1e-10, sprintf('%.1e', dv));
% T8 low frequency and nulls
o = fss_evaluateEM(cfg, d0, 1e6, 0, 'TE'); chk('f -> 0: S21 -> 0 dB (series C open)', o.S21dB > -0.01, sprintf('%.4f dB', o.S21dB));
r = fss_resonances(cfgLU, d0);
o = fss_evaluateEM(cfgLU, d0, [r.fDisp(1) r.fDisp(2)]*(1+1e-7), 0, 'TE');
chk('Uncoupled lossless S21 null at each branch resonance (< -60 dB)', all(o.S21dB < -60), sprintf('%.0f, %.0f dB', o.S21dB));
chk('Static (1/2pi sqrt(LC)) and dispersive f0 within 10 %', all(abs(r.fStatic./r.fDisp - 1) < 0.1), sprintf('%.3f/%.3f GHz', r.fStatic(1)/1e9, r.fDisp(1)/1e9));
% T9 trends
d2 = d0; d2.dOut = d2.dOut - 0.3; r2 = fss_resonances(cfgLU, d2);
chk('Smaller outer ring raises outer resonance', r2.fDisp(1) > r.fDisp(1), sprintf('%.3f -> %.3f GHz', r.fDisp(1)/1e9, r2.fDisp(1)/1e9));
c9 = cfgLU; c9.substrate.er = 9; r3 = fss_resonances(c9, d0);
chk('Higher er lowers both resonances', all(r3.fDisp < r.fDisp), sprintf('%.3f GHz', r3.fDisp(1)/1e9));
% T10 constraints and design <-> x
C = fss_geometryConstraints(cfg, d0, 8e9, 0);
chk('Initial design satisfies all constraints', ~any(C.fab > 0) && ~any(C.geom > 0) && C.hardValid, sprintf('sum viol %.1e m', sum(C.fab) + sum(C.geom)));
bad = d0; bad.dIn = bad.dOut - 2*bad.wOut - 0.1; Cb = fss_geometryConstraints(cfg, bad, 8e9, 0);
chk('Overlapping/too-close rings flagged', any(Cb.fab > 0) || ~Cb.hardValid, '');
S = fss_designSpec(cfg); x = S.fromDesign(d0); dd = S.toDesign(x);
chk('design <-> x round trip', abs(dd.dIn - d0.dIn) < 1e-12 && abs(dd.dOut - d0.dOut) < 1e-12, '');
% T11 guards
e1 = false; try, fss_evaluateEM(cfg, d0, 21e9, 0, 'TE'); catch, e1 = true; end
chk('Grating-lobe frequency rejected with error', e1, '');
e2 = false; try, fss_langleyF(1e-3, 2e-3, 0.1); catch, e2 = true; end
chk('Invalid geometry (w >= p) rejected', e2, '');
% T12 numerical stability
o = fss_evaluateEM(cfg, d0, linspace(1e6, 12e9, 3001), 0, 'TE');
chk('Finite S-parameters over 1 MHz - 12 GHz', all(isfinite(o.S21)) && all(isfinite(o.S11)), '');
% T13 optimiser sanity
sph = @(x) sum((x - [1 -2 0.5]).^2); lb = [-5 -5 -5]; ub = [5 5 5];
po = struct('nPop',30,'nIter',80,'w0',0.9,'w1',0.4,'c1',1.6,'c2',1.6,'seed',3,'verbose',false);
[~, fp] = fss_pso(sph, lb, ub, po);
go = struct('nPop',40,'nGen',80,'nElite',2,'pc',0.9,'etaC',15,'etaM',20,'tourn',3,'seed',3,'verbose',false);
[~, fg2] = fss_ga(sph, lb, ub, go);
chk('PSO minimises sphere (J < 1e-4)', fp < 1e-4, sprintf('J=%.1e', fp));
chk('GA minimises sphere (J < 1e-2)', fg2 < 1e-2, sprintf('J=%.1e', fg2));
% T14 optimiser on the FSS cost
q = cfg; q.opt.pso.nPop = 20; q.opt.pso.nIter = 30; q.opt.pso.verbose = false;
q.spec.bwMinFrac = 0.22; S = fss_designSpec(q); x0 = S.fromDesign(d0); J0 = fss_cost(x0, q, S);
po2 = q.opt.pso; po2.x0 = x0; [xb, Jb] = fss_pso(@(x) fss_cost(x, q, S), S.lb, S.ub, po2); [~, i2] = fss_cost(xb, q, S);
chk('FSS optimisation: bounds respected', all(xb >= S.lb - 1e-12) && all(xb <= S.ub + 1e-12), '');
chk('FSS optimisation: result valid and cost not worse', i2.valid && Jb <= J0, sprintf('J %.2f -> %.2f', J0, Jb));
% T15 HFSS I/O round trip (SYNTHETIC files: parser test only)
tmp = tempname; mkdir(tmp); ff = linspace(1e9, 8e9, 71); o = fss_evaluateEM(cfg, d0, ff, 0, 'TE');
fn1 = fullfile(tmp, 'SYNTHETIC_t.csv'); fid = fopen(fn1, 'w'); fprintf(fid, '"Freq [GHz]","dB(S(1,1)) []","dB(S(2,1)) []"\n'); fprintf(fid, '%.6f,%.6f,%.6f\n', [ff(:)/1e9 o.S11dB(:) o.S21dB(:)].'); fclose(fid);
h = fss_importHFSS(fn1);
chk('CSV (dB) import round trip', max(abs(h.S21dB - o.S21dB(:))) < 1e-4 && max(abs(h.f(:) - ff(:))) < 1, '');
chk('SYNTHETIC file is labelled synthetic (never "hfss")', strcmp(h.category, 'synthetic'), h.category);
fn2 = fullfile(tmp, 'SYNTHETIC_t2.csv'); fid = fopen(fn2, 'w'); fprintf(fid, 'Freq [GHz],re(S(1,1)),im(S(1,1)),re(S(2,1)),im(S(2,1))\n');
fprintf(fid, '%.6f,%.8f,%.8f,%.8f,%.8f\n', [ff(:)/1e9 real(o.S11(:)) imag(o.S11(:)) real(o.S21(:)) imag(o.S21(:))].'); fclose(fid);
h2 = fss_importHFSS(fn2); chk('CSV (re/im) import round trip', max(abs(h2.S21 - o.S21(:))) < 1e-6, '');
fn3 = fullfile(tmp, 'SYNTHETIC_t.s2p'); fid = fopen(fn3, 'w'); fprintf(fid, '# GHZ S MA R 50\n');
for k = 1:numel(ff), fprintf(fid, '%.6f %.8f %.4f %.8f %.4f %.8f %.4f %.8f %.4f\n', ff(k)/1e9, abs(o.S11(k)), angle(o.S11(k))*180/pi, abs(o.S21(k)), angle(o.S21(k))*180/pi, abs(o.S21(k)), angle(o.S21(k))*180/pi, abs(o.S22(k)), angle(o.S22(k))*180/pi); end
fclose(fid); h3 = fss_importHFSS(fn3); chk('Touchstone .s2p (MA) import round trip', max(abs(h3.S21 - o.S21(:))) < 1e-5, '');
ex = fss_exportHFSS(cfg, d0, tmp, 'tst');
chk('HFSS dimension/material/script/guide files written', all(cellfun(@(x) exist(x, 'file') == 2, ex)), '');
ok = all(res); fprintf('\n%d / %d tests passed.\n', sum(res), numel(res));
end
