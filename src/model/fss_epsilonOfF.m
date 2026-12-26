function epsc = fss_epsilonOfF(sub, f)
%FSS_EPSILONOFF  Complex relative permittivity eps_c(f) = eps' - j eps''  (exp(+j w t) convention).
%   'constant'  : er (1 - j tand) at all frequencies.
%   'wideband'  : Djordjevic-Sarkar wideband Debye-type model (causal, ~constant tand over decades)
%                 eps(w) = einf + C ln[(wb + j w)/(wa + j w)]*(-1)... implemented as
%                 eps(w) = einf + C ln[(wHi + j w)/(wLo + j w)],  C and einf fixed so that
%                 eps'(fRef) = er and tand(fRef) = tand.  wLo, wHi from sub.dispFLow/dispFHigh.
%   Ref: A.R. Djordjevic et al., IEEE Trans. EMC 43(4), 662-667, 2001 (citation recalled, unverified).
f = f(:).';
er = sub.er; td = sub.tand;
mode = fss_getField(sub, 'dispersion', 'constant');
if er == 1 || td == 0 || strcmpi(mode, 'constant')
    epsc = er*(1 - 1j*td)*ones(size(f));
    return;
end
if ~strcmpi(mode, 'wideband'), error('fss:dispersion', 'Unknown dispersion model "%s".', mode); end
a = 2*pi*fss_getField(sub, 'dispFHigh', 1e12);
b = 2*pi*fss_getField(sub, 'dispFLow', 1e3);
w0 = 2*pi*fss_getField(sub, 'fRef', 1e9);
C = er*td/(atan(w0/b) - atan(w0/a));
einf = er - C*0.5*log((a^2 + w0^2)/(b^2 + w0^2));
if einf < 1, error('fss:dispersion', 'Wideband model gives eps_inf < 1; use constant dispersion.'); end
epsc = einf + C*log((a + 1j*2*pi*f)./(b + 1j*2*pi*f));
end
