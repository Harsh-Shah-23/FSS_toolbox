function out = main(varargin)
%MAIN  Entry point.
%   main                      full workflow for the default example (double ring, FR-4)
%   main('<example>')         one of: doubleRing_FR4, singleLoop_RO4003C, doubleRing_bandpass_RO4350B,
%                             doubleRing_widebandFR4, jerusalemCross_geometryOnly, all
%   main(..., 'quick')        short optimiser runs (smoke test)
%   main('gui')               start the graphical interface
%   main('tests')             run the verification suites
%   Results -> results/<example>/, figures -> docs/figures/<example>/ . Predictions are analytical (category 1).
root = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(root, 'src'))); addpath(fullfile(root, 'examples')); addpath(fullfile(root, 'tests'));
quick = any(strcmpi(varargin, 'quick'));
args = varargin(~strcmpi(varargin, 'quick'));
if isempty(args), args = {'doubleRing_FR4'}; end
which_ = args{1}; out = [];
if strcmpi(which_, 'gui'), fss_gui(); return; end
if strcmpi(which_, 'tests'), out = fss_runAllTests(); return; end
names = {'doubleRing_FR4', 'singleLoop_RO4003C', 'doubleRing_bandpass_RO4350B', 'doubleRing_widebandFR4', 'jerusalemCross_geometryOnly'};
if strcmpi(which_, 'all'), sel = names; else, sel = {which_}; end
for k = 1:numel(sel)
    if ~any(strcmp(names, sel{k})), error('main:example', 'Unknown example "%s". Valid: %s, all, gui, tests', sel{k}, strjoin(names, ', ')); end
    cfg = feval(['example_' sel{k}]);
    out.(sel{k}) = fss_runWorkflow(cfg, sel{k}, struct('quick', quick, 'multi', true, 'visible', false));
end
end
