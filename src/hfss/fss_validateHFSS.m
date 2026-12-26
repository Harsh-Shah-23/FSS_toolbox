function cmp = fss_validateHFSS(cfg, design, hfssFile, calibrate, outdir, visible)
%FSS_VALIDATEHFSS  Import an HFSS export and compare it with the analytical response; optionally calibrate.
%   No HFSS results ship with this project: the user must supply the file.
if nargin < 4, calibrate = false; end
if nargin < 5, outdir = ''; end
if nargin < 6, visible = false; end
hf = fss_importHFSS(hfssFile);
cmp = fss_compareHFSS(cfg, design, hf, outdir, visible);
if calibrate
    [cfgCal, cal] = fss_calibrateFromHFSS(cfg, design, hf);
    cmp.calibrated = fss_compareHFSS(cfgCal, design, hf, outdir, visible);
    cmp.cal = cal; cmp.cfgCal = cfgCal;
end
end
