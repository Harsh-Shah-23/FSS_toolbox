function cfg = example_singleLoop_RO4003C()
%EXAMPLE_SINGLELOOP_RO4003C  Single-band band-stop at 2.45 GHz on Rogers RO4003C (0.813 mm), TE normal incidence.
cfg = fss_defaultConfig('singleSquareLoop', 'Rogers RO4003C', 'Copper');
cfg.spec.f1 = 2.45e9; cfg.spec.fRange = [1e9 5e9]; cfg.spec.fLowPass = 1.0e9; cfg.spec.bwMinFrac = 0.10;
cfg.outputDir = 'results/singleLoop_RO4003C';
end
