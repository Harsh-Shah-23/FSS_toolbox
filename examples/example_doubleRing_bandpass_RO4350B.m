function cfg = example_doubleRing_bandpass_RO4350B()
%EXAMPLE_DOUBLERING_BANDPASS_RO4350B  Dual-band BAND-PASS (aperture ring = Booker complement of the metal ring,
%   approximate), 3.5 / 5.8 GHz, RO4350B. Substrate-loaded complement: treat as qualitative (see README).
cfg = fss_defaultConfig('doubleSquareRing', 'Rogers RO4350B', 'Copper');
cfg.spec.type = 'bandpass'; cfg.spec.passDB = -3; cfg.spec.bwMinFrac = 0.03; cfg.spec.edgeDBpass = -3;
cfg.spec.reflMaxDB = -6; cfg.spec.interRejectDB = -6; cfg.spec.outRejectDB = -6; cfg.spec.sepFrac = 0.6;
cfg.outputDir = 'results/doubleRing_bandpass_RO4350B';
end
