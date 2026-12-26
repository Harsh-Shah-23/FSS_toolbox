# Dependencies

* **MATLAB R2016b or newer** (base MATLAB only) *or* **GNU Octave >= 8** (tested with 8.4). No toolboxes.
* Base functions used: `fzero`, `fminsearch`, `optimset`, `ellipke`, `interp1`, `polyfit`, `print`, `patch`, `uicontrol`, `uipanel`.
  No `detectImportOptions`, `readmatrix`, `arguments` blocks, `tiledlayout`, `exportgraphics`, `containers.Map`, Statistics or Optimization Toolbox calls.
* PNG export in headless Octave additionally needs gnuplot and ghostscript (`print -dpng`); MATLAB needs nothing.
* HFSS (optional, *not* used to produce any number in this repository): needed only to run the exported build script/guide.
