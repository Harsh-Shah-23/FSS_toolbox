function fss_setSeed(s)
%FSS_SETSEED  Seed the random generator (MATLAB rng or Octave rand state).
try
    rng(s);
catch
    rand('twister', s); randn('state', s); %#ok<RAND>
end
end
