function ee = fss_epsEff(sub, f)
%FSS_EPSEFF  Effective permittivity loading the gap capacitances (vector over f).
%   'halfspace' : (eps'(f)+1)/2  - sheet on an air/dielectric interface (Langley-Parker; the
%                 quasi-static result for planar electrodes on a thick substrate).
%   'air'       : 1.      'manual' : sub.epsEffManual (e.g. fitted to HFSS: category-2 calibration).
%   LIMITATION: independent of thickness t (valid for t >> gap/period). No verified thin-substrate
%   formulation is implemented; the slab is modelled separately as a transmission-line section.
f = f(:).';
mode = fss_getField(sub, 'epsEffMode', 'halfspace');
switch lower(mode)
    case 'halfspace'
        if sub.t <= 0 || sub.er == 1
            ee = ones(size(f));
        else
            ee = (real(fss_epsilonOfF(sub, f)) + 1)/2;
        end
    case 'air',    ee = ones(size(f));
    case 'manual', ee = sub.epsEffManual*ones(size(f));
    otherwise, error('fss:epsEff', 'Unknown epsEffMode "%s".', mode);
end
end
