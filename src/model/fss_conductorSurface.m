function [Rs, Xs, delta] = fss_conductorSurface(cnd, f)
%FSS_CONDUCTORSURFACE  Surface resistance Rs and internal surface reactance Xs [ohm/sq] and skin depth.
%   Finite-thickness surface impedance Zs = (1+j)/(sigma*delta) * coth((1+j) t/delta)
%   (-> 1/(sigma t) for t << delta, -> (1+j)/(sigma delta) for t >> delta).
%   Roughness: Hammerstad-Jensen factor K = 1 + (2/pi) atan(1.4 (Delta/delta)^2) multiplies Rs only
%   (Hammerstad & Jensen, IEEE MTT-S Digest 1980 - citation recalled, unverified; K -> 2 saturates).
%   cnd fields: sigma [S/m] (Inf = lossless), thickness_um (Inf allowed), roughness_um (RMS).
f = f(:).';
if ~isfinite(cnd.sigma)
    Rs = zeros(size(f)); Xs = Rs; delta = Rs; return;
end
c = fss_constants();
delta = sqrt(2./(2*pi*f*c.mu0*cnd.sigma));
t = fss_getField(cnd, 'thickness_um', Inf)*1e-6;
if isfinite(t)
    z = (1+1j)*t./delta;
    coth_z = (1 + exp(-2*z))./(1 - exp(-2*z));
else
    coth_z = 1;
end
Zs = (1+1j)./(cnd.sigma*delta).*coth_z;
rough = fss_getField(cnd, 'roughness_um', 0)*1e-6;
K = 1 + (2/pi)*atan(1.4*(rough./delta).^2);
Rs = real(Zs).*K;
Xs = imag(Zs);
end
