function [ok, msgs, warns] = fss_validateConfig(cfg)
%FSS_VALIDATECONFIG  Input validation with clear messages. ok = true when no error.
%   warns collects non-fatal notices (e.g. unsupported topology, extreme settings).
msgs = {}; warns = {}; c = fss_constants();
try
    info = fss_topologyInfo(cfg.topology);
catch err
    ok = false; msgs = {err.message}; return;
end
if ~info.supported, warns{end+1} = ['UNSUPPORTED topology: ' info.note]; end
sb = cfg.substrate; cn = cfg.conductor; sp = cfg.spec; L = cfg.lim;
isnum = @(x) isnumeric(x) && isscalar(x) && isfinite(x);
if ~isnum(sb.er) || sb.er < 1, msgs{end+1} = ('Substrate: er must be a finite number >= 1.'); end
if ~isnum(sb.tand) || sb.tand < 0, msgs{end+1} = ('Substrate: tan delta must be >= 0.'); end
if ~isnum(sb.t) || sb.t < 0, msgs{end+1} = ('Substrate: thickness must be >= 0 mm.'); end
if ~isnum(sb.fRef) || sb.fRef <= 0, msgs{end+1} = ('Substrate: reference frequency must be > 0.'); end
if sb.er > 1 && sb.t == 0, warns{end+1} = 'Substrate thickness is 0 while er > 1: the dielectric is ignored.'; end
if ~(isnumeric(cn.sigma) && isscalar(cn.sigma) && cn.sigma > 0), msgs{end+1} = ('Conductor: conductivity must be > 0 S/m (Inf = lossless).'); end
if ~(cn.thickness_um > 0), msgs{end+1} = ('Conductor: thickness must be > 0 um (Inf allowed).'); end
if ~isnum(cn.roughness_um) || cn.roughness_um < 0, msgs{end+1} = ('Conductor: RMS roughness must be >= 0 um.'); end
if ~any(strcmpi(sp.type, {'bandstop','bandpass'})), msgs{end+1} = ('Specification type must be bandstop or bandpass.'); end
if ~isnum(sp.f1) || sp.f1 <= 0, msgs{end+1} = ('Target frequency f1 must be > 0.'); end
if info.nBands == 2
    if ~isnum(sp.f2) || sp.f2 <= sp.f1, msgs{end+1} = ('Second target f2 must be greater than f1.'); end
end
if numel(sp.fRange) ~= 2 || sp.fRange(1) <= 0 || sp.fRange(2) <= sp.fRange(1), msgs{end+1} = ('Frequency range must be [fmin fmax] with 0 < fmin < fmax.'); end
if isempty(msgs)
    ft = [sp.f1 sp.f2]; ft = ft(1:info.nBands);
    if min(ft) < sp.fRange(1) || max(ft) > sp.fRange(2), msgs{end+1} = ('Frequency range must contain all target frequencies.'); end
    if sp.fLowPass < sp.fRange(1) || sp.fLowPass > min(ft), warns{end+1} = 'Low-frequency check point lies outside [fmin, f1]; it is used for the transparency/rejection spec.'; end
end
if sp.tolFrac <= 0 || sp.tolFrac > 0.5, msgs{end+1} = ('Resonance tolerance must be in (0, 0.5].'); end
if sp.bwMinFrac <= 0 || sp.bwMinFrac >= 1, msgs{end+1} = ('Minimum fractional bandwidth must be in (0, 1).'); end
if strcmpi(sp.type, 'bandstop') && sp.stopDB >= 0, msgs{end+1} = ('Stopband level must be negative (dB).'); end
if strcmpi(sp.type, 'bandpass') && sp.passDB >= 0, msgs{end+1} = ('Pass level (insertion-loss limit) must be negative (dB).'); end
if numel(sp.conditions) < 1, msgs{end+1} = ('At least one incidence condition is required.'); end
for k = 1:numel(sp.conditions)
    cd = sp.conditions(k);
    if ~isnum(cd.theta) || cd.theta < 0 || cd.theta >= 85, msgs{end+1} = (sprintf('Condition %d: incidence angle must be in [0, 85) deg.', k)); end
    if ~any(strcmpi(cd.pol, {'TE','TM'})), msgs{end+1} = (sprintf('Condition %d: polarization must be TE or TM.', k)); end
end
if L.wMin <= 0 || L.gMin <= 0 || L.sMin <= 0, msgs{end+1} = ('Fabrication limits wMin, gMin, sMin must be > 0 mm.'); end
if L.pMin >= L.pMax, msgs{end+1} = ('Period limits: pMin must be smaller than pMax.'); end
fn = fieldnames(cfg.opt.weights);
for k = 1:numel(fn), if cfg.opt.weights.(fn{k}) < 0, msgs{end+1} = (sprintf('Weight "%s" must be >= 0.', fn{k})); end, end
if isempty(msgs)
    thMax = max([sp.conditions.theta]);
    pGL = 0.95*c.c0/(sp.fRange(2)*(1 + sin(thMax*pi/180)))*1e3;
    if L.pMin >= pGL, msgs{end+1} = (sprintf('Frequency range too high: grating lobes for any period >= pMin (limit %.2f mm). Lower fmax or pMin.', pGL)); end
end
if cfg.opt.pso.nPop < 4 || cfg.opt.ga.nPop < 4, msgs{end+1} = ('Population sizes must be >= 4.'); end
ok = isempty(msgs);
end
