function [cfgCal, cal] = fss_calibrateFromHFSS(cfg, design, hf)
%FSS_CALIBRATEFROMHFSS  CATEGORY 2 (empirical calibration): fit the correction factors
%   cfg.calib.(kLo,kCo,kLi,kCi,kCm,kM) in [0.5, 2] so that the analytical S21 matches the imported data in
%   dB (fminsearch, log-parameterised, weak regularisation towards 1). The result is a FIT to the supplied
%   data for THIS geometry; it is not a physical derivation and need not transfer to other geometries.
%   Single loop: only kLo,kCo are fitted.  cal.rmseBefore/After report the S21 dB RMSE.
if strcmp(hf.category, 'synthetic'), warning('fss:calibrate', 'Calibrating against SYNTHETIC data (code test only).'); end
c = fss_constants(); g = fss_geometrySI(cfg.topology, design); cd = cfg.spec.conditions(1);
hi = min([max(hf.f), 0.95*c.c0/(g.p*(1 + sin(cd.theta*pi/180)))]); lo = max(min(hf.f), cfg.spec.fRange(1));
fg = linspace(lo, hi, 400); h21 = interp1(hf.f, hf.S21dB, fg, 'linear');
names = {'kLo','kCo','kLi','kCi','kCm','kM'};
nfit = 2; if strcmpi(cfg.topology, 'doubleSquareRing'), nfit = 6; end
tr = @(u) exp(0.7*tanh(u));
obj = @(u) misfit(cfg, design, cd, fg, h21, names(1:nfit), tr(u));
cal.rmseBefore = obj(zeros(1, nfit));
opts = optimset('TolX', 1e-4, 'TolFun', 1e-4, 'MaxIter', 800, 'MaxFunEvals', 1600, 'Display', 'off');
[u, ~] = fminsearch(obj, zeros(1, nfit), opts);
k = tr(u); cfgCal = cfg;
for i = 1:nfit, cfgCal.calib.(names{i}) = k(i); end
cfgCal.calibSource = sprintf('HFSS data: %s (%s)', fss_getField(hf, 'source', '?'), hf.category);
cal.k = cell2struct(num2cell(k(:)), names(1:nfit)', 1);
cal.rmseAfter = obj(u); cal.category = 'empirical calibration';
fprintf('Calibration (category 2): S21 RMSE %.2f -> %.2f dB; factors:', cal.rmseBefore, cal.rmseAfter);
for i = 1:nfit, fprintf(' %s=%.3f', names{i}, k(i)); end; fprintf('\n');
end

function J = misfit(cfg, design, cd, fg, h21, names, k)
for i = 1:numel(names), cfg.calib.(names{i}) = k(i); end
try
    o = fss_evaluateEM(cfg, design, fg, cd.theta, cd.pol);
    J = sqrt(mean((max(o.S21dB, -50) - max(h21, -50)).^2)) + 0.05*sum(log(k).^2);
catch
    J = 1e3;
end
end
