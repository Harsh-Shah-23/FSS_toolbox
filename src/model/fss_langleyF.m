function [F, G] = fss_langleyF(p, w, lambda)
%FSS_LANGLEYF  Marcuvitz / Langley-Parker strip-grid function F(p,w,lambda), normal incidence.
%   F = (p/lambda) * ( ln csc(pi w/(2p)) + G ),   b = sin(pi w/(2p)),  A = 1/sqrt(1-(p/lambda)^2) - 1
%   G = 0.5 (1-b^2)^2 [ (1-b^2/4) 2A + 4 b^2 A^2 ] / [ (1-b^2/4) + b^2 (1+b^2/2-b^4/8) 2A + 2 b^6 A^2 ]
%   Used for the inductive grid (strip width 2w) and the capacitive grid (gap g) of a loop array.
%   Source: N. Marcuvitz, Waveguide Handbook (1951), as used in R.J. Langley, E.A. Parker,
%   Electron. Lett. 18(7), 1982 (equations recalled; see README for verification status).
%   Valid for w << p and p < lambda. p, w scalars [m], lambda scalar/array [m].
if ~(isscalar(p) && isscalar(w) && p > 0 && w > 0 && w < p)
    error('fss:langleyF', 'Need scalar 0 < w < p (metres). Got p=%g, w=%g.', p, w);
end
x = p ./ lambda;
if any(x(:) >= 1)
    error('fss:gratingLobe', 'p/lambda >= 1: formula invalid (grating lobes).');
end
b = sin(pi*w/(2*p));
A = 1 ./ sqrt(1 - x.^2) - 1;
num = (1 - b^2/4).*(2*A) + 4*b^2*A.^2;
den = (1 - b^2/4) + b^2*(1 + b^2/2 - b^4/8).*(2*A) + 2*b^6*A.^2;
G = 0.5*(1 - b^2)^2 .* num ./ den;
F = x .* (-log(b) + G);
end
