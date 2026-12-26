function Y = fss_sheetAdmittance(ec)
%FSS_SHEETADMITTANCE  Shunt admittance of the sheet from the circuit elements.
%   One branch : Y = 1/(R + jXL + jXint - j/BC).
%   Two rings  : nodes A (sheet), n1, n2 (ring bodies), 0 (reference):
%       A-n1, A-n2 : series (R + jwL) with mutual inductance M (impedance matrix Zl)
%       n1-0, n2-0 : gap capacitances C1, C2;   n1-n2 : mutual capacitance Cm
%       Y = 1' Yl (Yl+Yc)^-1 Yc 1,   Yl = inv(Zl),  Yc = jw [C1+Cm, -Cm; -Cm, C2+Cm]
%   With Cm = M = 0 this reduces exactly to two parallel series-RLC branches (tested).
w = 2*pi*ec.f;
nz = @(z) z + (abs(z) < 1e-12)*1e-12;   % numerical guard against exact zeros
if ec.nBranch == 1
    Z = ec.R(1,:) + 1j*(ec.XL(1,:) + ec.Xint(1,:)) - 1j./ec.BC(1,:);
    Y = 1./nz(Z);
    return;
end
C1 = ec.BC(1,:)./w;  C2 = ec.BC(2,:)./w;  Cm = ec.Cm;
Z11 = ec.R(1,:) + 1j*(ec.XL(1,:) + ec.Xint(1,:));
Z22 = ec.R(2,:) + 1j*(ec.XL(2,:) + ec.Xint(2,:));
Z12 = 1j*w.*ec.M;
dZ = nz(Z11.*Z22 - Z12.^2);
Y11 = Z22./dZ;  Y22 = Z11./dZ;  Y12 = -Z12./dZ;
S11 = Y11 + 1j*w.*(C1 + Cm);  S22 = Y22 + 1j*w.*(C2 + Cm);  S12 = Y12 - 1j*w.*Cm;
dS = nz(S11.*S22 - S12.^2);
v1 = 1j*w.*C1;  v2 = 1j*w.*C2;                     % Yc*[1;1]
z1 = (S22.*v1 - S12.*v2)./dS;
z2 = (-S12.*v1 + S11.*v2)./dS;
Y = (Y11 + Y12).*z1 + (Y12 + Y22).*z2;
end
