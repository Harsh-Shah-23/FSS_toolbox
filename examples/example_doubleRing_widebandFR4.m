function cfg = example_doubleRing_widebandFR4()
%EXAMPLE_DOUBLERING_WIDEBANDFR4  Same as the FR-4 double ring but with the Djordjevic-Sarkar wideband permittivity
%   model (eps'(f) and tand(f) follow a causal model anchored at the FR-4 values at 1 GHz).
cfg = fss_defaultConfig('doubleSquareRing', 'FR-4', 'Copper');
cfg.substrate.dispersion = 'wideband';
cfg.outputDir = 'results/doubleRing_widebandFR4';
end
