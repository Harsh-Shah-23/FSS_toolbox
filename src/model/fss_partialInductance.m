function [Ls, Mfun] = fss_partialInductance(len, w, t)
%FSS_PARTIALINDUCTANCE  Self partial inductance of a straight rectangular bar and a mutual-inductance handle.
%   Ls = mu0 len/(2 pi) [ ln(2 len/(w+t)) + 0.5 + 0.2235 (w+t)/len ]   (Grover/Rosa bar formula, len >> w)
%   Mfun(l1, l2, r): mutual inductance of two parallel centred filaments of lengths l1, l2 at distance r:
%   M = mu0/(4 pi) [ g(a2-b1) - g(a2-b2) - g(a1-b1) + g(a1-b2) ],  g(z) = z asinh(z/r) - sqrt(z^2+r^2)
%   (Grover, Inductance Calculations, 1946). Used only for the ring-to-ring coupling COEFFICIENT.
c = fss_constants();
Ls = c.mu0*len/(2*pi)*(log(2*len/(w+t)) + 0.5 + 0.2235*(w+t)/len);
Mfun = @(l1, l2, r) mutual(c.mu0, l1, l2, r);
end

function M = mutual(mu0, l1, l2, r)
g = @(z) z.*asinh(z/r) - sqrt(z.^2 + r^2);
a1 = -l1/2; a2 = l1/2; b1 = -l2/2; b2 = l2/2;
M = mu0/(4*pi)*(g(a2-b1) - g(a2-b2) - g(a1-b1) + g(a1-b2));
end
