function [co, cross] = fss_polarizationMix(S_TE, S_TM, psi_deg)
%FSS_POLARIZATIONMIX  Co-/cross-polar transmission for linear polarisation at angle psi from TE (no TE-TM coupling
%   assumed: valid for the mirror-symmetric cells in a principal plane; magnitude-level only).
p = psi_deg*pi/180;
co = cos(p)^2*S_TE + sin(p)^2*S_TM;
cross = sin(p)*cos(p)*(S_TM - S_TE);
end
