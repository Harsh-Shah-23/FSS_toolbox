function [fm, dm] = fss_findMinima(f, y)
%FSS_FINDMINIMA  Interior local minima of y(f) on a uniform grid, parabola-refined.
%   Returns frequencies fm and refined minimum values dm (same units as y).
f = f(:); s = y(:);
i = find(s(2:end-1) < s(1:end-2) & s(2:end-1) <= s(3:end)) + 1;
fm = zeros(size(i)); dm = zeros(size(i));
for k = 1:numel(i)
    j = i(k); y1 = s(j-1); y2 = s(j); y3 = s(j+1); den = y1 - 2*y2 + y3;
    if den > 0, dl = max(-1, min(1, 0.5*(y1-y3)/den)); else, dl = 0; end
    fm(k) = f(j) + dl*(f(j+1)-f(j));
    dm(k) = min(y2, y2 - 0.25*(y1-y3)*dl);
end
end
