function cfg = example_doubleRing_FR4()
%EXAMPLE_DOUBLERING_FR4  Dual-band band-stop, 3.5 / 5.8 GHz, FR-4, TE at 0 deg and TM at 30 deg,
%   with a demanding bandwidth (18 %) and stopband level (-25 dB): the initial design fails the TM-30 deg bandwidth.
cfg = fss_defaultConfig('doubleSquareRing', 'FR-4', 'Copper');
cfg.spec.stopDB = -25; cfg.spec.bwMinFrac = 0.18;
cfg.spec.conditions = struct('theta', {0, 30}, 'pol', {'TE', 'TM'});
cfg.opt.pso.nPop = 30; cfg.opt.pso.nIter = 80; cfg.opt.ga.nPop = 40; cfg.opt.ga.nGen = 60;
cfg.opt.weights.bandwidth = 25;      % emphasise the bandwidth shortfall (weights are user-adjustable)
cfg.outputDir = 'results/doubleRing_FR4';
end
