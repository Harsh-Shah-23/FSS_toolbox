function [cfg, errs] = fss_guiParseInputs(v)
%FSS_GUIPARSEINPUTS  Convert the GUI's text inputs (struct of strings) into a validated configuration.
%   Pure function (no graphics) so the input logic can be tested headless. Units in the GUI: frequencies GHz,
%   lengths mm, tolerance/bandwidth %, levels dB. errs lists every problem found (empty = OK).
errs = {};
cfg = fss_defaultConfig(v.topology, v.substrateName, v.conductorName);
n = @(key, label) numField(v, key, label);
    function x = numField(v, key, label)
        x = str2double(v.(key));
        if ~isfinite(x) && ~(strcmpi(strtrim(v.(key)), 'inf'))
            errs{end+1} = sprintf('"%s" is not a valid number: "%s".', label, v.(key)); x = NaN; %#ok<AGROW>
        end
    end
sb = cfg.substrate;
sb.er = n('er', 'er'); sb.tand = n('tand', 'tan delta'); sb.t = n('tSub', 'substrate thickness [mm]'); sb.fRef = 1e9*n('fRef', 'reference frequency [GHz]');
sb.dispersion = v.dispersion; sb.name = v.substrateName; cfg.substrate = sb;
cd = cfg.conductor; cd.sigma = str2double(v.sigma); if isnan(cd.sigma), errs{end+1} = 'Conductivity is not a valid number.'; end
cd.thickness_um = str2double(v.cThick); cd.roughness_um = n('cRough', 'roughness [um]'); cd.name = v.conductorName; cfg.conductor = cd;
sp = cfg.spec; sp.type = v.specType;
sp.f1 = 1e9*n('f1', 'f1 [GHz]'); sp.f2 = 1e9*n('f2', 'f2 [GHz]');
sp.fRange = 1e9*[n('fmin', 'fmin [GHz]'), n('fmax', 'fmax [GHz]')];
sp.tolFrac = n('tol', 'resonance tolerance [%]')/100; sp.stopDB = n('stopDB', 'stopband level [dB]'); sp.passDB = n('passDB', 'pass level [dB]');
sp.bwMinFrac = n('bwMin', 'minimum bandwidth [%]')/100; sp.reflMinDB = n('reflDB', 'reflection level [dB]');
sp.conditions = parseConditions(v.conditions, errs);
cfg.spec = sp;
cfg.lim.wMin = n('wMin', 'wMin [mm]'); cfg.lim.gMin = n('gMin', 'gMin [mm]'); cfg.lim.sMin = n('sMin', 'sMin [mm]'); cfg.lim.pMax = n('pMax', 'pMax [mm]');
w = cfg.opt.weights; wn = fieldnames(w);
for k = 1:numel(wn), w.(wn{k}) = n(['w_' wn{k}], ['weight ' wn{k}]); end
cfg.opt.weights = w;
cfg.opt.pso.nPop = round(n('nPop', 'population')); cfg.opt.ga.nPop = cfg.opt.pso.nPop;
cfg.opt.pso.nIter = round(n('nIter', 'iterations')); cfg.opt.ga.nGen = cfg.opt.pso.nIter;
cfg.opt.nSeeds = round(n('nSeeds', 'seeds'));
if ~isempty(errs), return; end
[ok, msgs] = fss_validateConfig(cfg);
if ~ok, errs = [errs, msgs]; end
end

function c = parseConditions(str, ~)
% "TE:0, TM:45" -> struct array theta/pol
parts = strsplit(strtrim(str), ',');
c = struct('theta', {}, 'pol', {});
for k = 1:numel(parts)
    t = strsplit(strtrim(parts{k}), ':');
    if numel(t) ~= 2, c = struct('theta', {}, 'pol', {}); return; end
    c(end+1) = struct('theta', str2double(t{2}), 'pol', upper(strtrim(t{1}))); %#ok<AGROW>
end
end
