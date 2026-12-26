function c = fss_constants()
%FSS_CONSTANTS  Physical constants (SI): c0, mu0, eps0, eta0.
c.c0 = 299792458;
c.mu0 = 4e-7*pi;
c.eps0 = 1/(c.mu0*c.c0^2);
c.eta0 = sqrt(c.mu0/c.eps0);
end
