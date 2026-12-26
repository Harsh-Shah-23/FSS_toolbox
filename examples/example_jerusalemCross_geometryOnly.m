function cfg = example_jerusalemCross_geometryOnly()
%EXAMPLE_JERUSALEMCROSS_GEOMETRYONLY  UNSUPPORTED topology: geometry and HFSS export only (no EM prediction).
cfg = fss_defaultConfig('jerusalemCross', 'Rogers RT/duroid 5880', 'Copper');
cfg.spec.f1 = 10e9; cfg.spec.fRange = [6e9 14e9]; cfg.lim.pMax = 24;
cfg.outputDir = 'results/jerusalemCross_geometryOnly';
end
