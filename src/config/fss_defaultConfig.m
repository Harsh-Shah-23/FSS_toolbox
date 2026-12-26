function cfg = fss_defaultConfig(topology, substrateName, conductorName)
%FSS_DEFAULTCONFIG  Complete configuration struct (lengths in mm, frequencies in Hz).
%   cfg = fss_defaultConfig('doubleSquareRing', 'FR-4', 'Copper');
%   cfg.design is empty until fss_generateGeometry(cfg) is called (or the user supplies one).
if nargin < 1, topology = 'doubleSquareRing'; end
if nargin < 2, substrateName = 'FR-4'; end
if nargin < 3, conductorName = 'Copper'; end
info = fss_topologyInfo(topology);
cfg.topology  = info.name;
cfg.substrate = fss_applySubstrate(substrateName);
cfg.conductor = fss_applyConductor(conductorName);
% ---- electromagnetic specification (drives both the model and the optimiser)
sp.type      = 'bandstop';           % 'bandstop' | 'bandpass' (bandpass = Booker complement, approximate)
sp.f1        = 3.5e9;
sp.f2        = 5.8e9;                % ignored for single-band topologies
sp.fRange    = [1.5e9 8e9];          % sweep used for reporting and optimisation
sp.tolFrac   = 0.02;                 % allowed resonance error (fraction of target)
sp.stopDB    = -20;                  % bandstop: S21 at target must be <= this
sp.passDB    = -3;                   % bandpass: S21 at target must be >= this (insertion loss limit)
sp.edgeDB    = -10;                  % bandwidth threshold (S21 <= edgeDB for stop, >= -3 dB passes handled via passDB)
sp.edgeDBpass = -3;                  % bandpass bandwidth threshold
sp.bwMinFrac = 0.03;                 % minimum fractional bandwidth at the threshold
sp.reflMinDB = -1;                   % bandstop: |S11| at target must be >= this (reflective)
sp.reflMaxDB = -10;                  % bandpass: |S11| at target must be <= this
sp.interPeakDB = -3;                 % bandstop: pass window between the two bands must reach this
sp.interRejectDB = -10;              % bandpass: rejection between bands must be <= this
sp.fLowPass  = 1.5e9;  sp.lowPassDB = -3;     % bandstop: transparent below band 1
sp.outRejectDB = -10;                % bandpass: rejection at fLowPass
sp.sepFrac   = 0.8;                  % measured band separation >= sepFrac*(f2-f1)
sp.conditions = struct('theta', 0, 'pol', 'TE');   % struct array: all are modelled/optimised/checked
cfg.spec = sp;
cfg.model = struct('coupling', true, 'wFactorL', 2);   % wFactorL: 2 (recalled Langley-Parker) or 1 (printed in two secondary sources) - unresolved
cfg.calib = struct('kLo',1,'kCo',1,'kLi',1,'kCi',1,'kCm',1,'kM',1);   % category-2 (HFSS) calibration factors
% ---- fabrication / geometry limits (mm)
cfg.lim = struct('wMin',0.2,'gMin',0.2,'sMin',0.2,'openMin',0.5,'pMin',6,'pMax',24, ...
                 'wMax',3,'gMax',3,'sMax',3,'tMin',0.05,'tMax',3.2,'fillMax',0.75);
% ---- initial geometry heuristics (mm)
cfg.init = struct('g',0.8,'w',0.6,'s',0.8,'wIn',0.4);
% ---- optimisation
cfg.opt.optThickness = false;
cfg.opt.nGrid = 351;
cfg.opt.weights = struct('resonance',1,'bandwidth',1,'level',1,'insertionLoss',0.5,'fabrication',1,'geometry',1);
cfg.opt.pso = struct('nPop',40,'nIter',100,'w0',0.9,'w1',0.4,'c1',1.6,'c2',1.6,'seed',1,'verbose',true);
cfg.opt.ga  = struct('nPop',60,'nGen',80,'nElite',2,'pc',0.9,'etaC',15,'etaM',20,'tourn',3,'seed',2,'verbose',true);
cfg.opt.nSeeds = 5;
cfg.opt.nPareto = 7;
cfg.design = [];
cfg.outputDir = '';
end
