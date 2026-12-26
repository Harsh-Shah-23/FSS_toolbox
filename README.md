# FSS Design and Optimisation - analytical equivalent-circuit workbench (MATLAB / Octave)

Design, analyse and optimise frequency selective surfaces (FSS) with a literature-based **equivalent-circuit (LC) model**,
PSO/GA optimisation with spec-driven PASS/FAIL reporting, a GUI, and an HFSS hand-off/validation workflow.

> **Every S-parameter in this repository is an ANALYTICAL equivalent-circuit prediction (category 1).**
> **No HFSS result has been used, generated or imitated anywhere.** The HFSS import/compare/calibration code has only been
> exercised with files generated from the model itself and named `SYNTHETIC_*` (the importer labels them `synthetic`).

## Three kinds of data (kept separate in code, plot labels and outputs)

| Category | Meaning | Where it appears |
|---|---|---|
| 1. Analytical | Equivalent-circuit prediction from closed-form L, C, R, coupling | everything produced by `fss_evaluateEM`; legends say "(analytical LC)" |
| 2. Empirical calibration | Correction factors `cfg.calib.(kLo,kCo,kLi,kCi,kCm,kM)` or `epsEffManual` **fitted to HFSS data you supply** | `fss_calibrateFromHFSS`; legends say "(calibrated LC)"; `cfg.calibSource` records the file |
| 3. Full-wave HFSS | Data exported from HFSS and imported by you | `fss_importHFSS` (`category = 'hfss'`; `'synthetic'` for test files) |

## Contents

1. [Features](#features) 2. [Supported geometries](#supported-geometries) 3. [Materials](#materials) 4. [EM theory](#electromagnetic-model)
5. [Specifications and optimisation](#specifications-and-optimisation) 6. [Architecture](#architecture) 7. [Installation and execution](#installation-and-execution)
8. [GUI](#gui) 9. [Example workflow and plots](#example-design-workflow-and-sample-plots) 10. [HFSS workflow](#hfss-workflow)
11. [Testing status](#testing-status) 12. [Assumptions and limitations](#assumptions-and-limitations) 13. [References](#references-verification-status) 14. [Future work](#future-work) 15. [License](#license)

## Motivation
Full-wave FSS design is slow. A fast circuit model is useful for first dimensions, parametric studies and optimiser searches, *provided its
limits are stated*. This project keeps that discipline: dimensions it produces are **starting points for HFSS**, and PASS/FAIL is always computed
from the actual modelled response, never from optimiser convergence.

## Features
* Five topology names, used identically everywhere (`strcmpi` matching): `singleSquareLoop`, `doubleSquareRing`, `circularRing`, `cross`, `jerusalemCross`.
* Per-topology parameterisation, initial-dimension generator, constraints, drawing primitives, HFSS export.
* Independent closed-form L and C (resonance comes out of the circuit), ring-to-ring coupling, substrate loading, finite-thickness/rough conductor loss,
  frequency-dependent permittivity, TE/TM oblique incidence, band-stop and (approximate) band-pass.
* Spec-driven cost with user weights; PSO and GA; multi-seed PSO-vs-GA comparison; weighted-sum Pareto sweep; PASS/FAIL after every run.
* GUI with the six requested actions; scripted workflow (`main`); static call trace; 78 automated checks.

## Supported geometries

| Topology | Parameters (mm) | Model status | What works |
|---|---|---|---|
| `singleSquareLoop` | p, d, w | **Supported** (Langley-Parker/Marcuvitz) | geometry, EM model, optimisation, HFSS export |
| `doubleSquareRing` | p, dOut, wOut, dIn, wIn | **Supported** (two loops + coupling; coupling is an *engineering approximation*) | same |
| `circularRing` | p, r, w | **Unsupported: geometry/HFSS export only** | rule-of-thumb start (circumference ~ lambda_eff), plots, constraints, export |
| `cross` | p, L, w | **Unsupported: geometry/HFSS export only** | rule-of-thumb start (span ~ lambda_eff/2), plots, constraints, export |
| `jerusalemCross` | p, L, w, cl | **Unsupported: geometry/HFSS export only** | rule-of-thumb start, plots, constraints, export |

For unsupported topologies `fss_evaluateEM`, `fss_optimize` and the parametric/polarisation tools raise `fss:unsupportedTopology`; the GUI shows a red notice and disables the EM buttons.
No reliable closed-form L/C set could be verified for them in this project (a thickness-dependent literature formulation for square loops exists, see References, but its geometry index was not verifiable).
Rule-of-thumb starting sizes are heuristics and may violate fabrication limits (e.g. the cross example exceeds `pMax`): the feasibility report says so.

## Materials
`fss_substrateLibrary`: FR-4, Rogers RO4003C, RO4350B, RT/duroid 5880, Taconic TLY-5 and RF-35, alumina 96 %, PTFE, Kapton/polyimide, free-standing, custom - each with er, tan delta, a typical thickness and
the frequency the values refer to (`fRef`). **These are representative datasheet-style numbers recalled without checking datasheets: verify before use.** The GUI loads them into editable fields; the model
only uses what is in those fields (a name alone is never used).
`fss_conductorLibrary`: copper, silver, gold, aluminium, custom - conductivity, thickness [um] and RMS roughness [um] are all used by the loss model.

## Electromagnetic model
Sheet = shunt admittance, in front of a lossy slab, between two free-space ports (ABCD).

**Rings** (Langley & Parker; Marcuvitz grid function), per ring *i* with period *p*, side *d<sub>i</sub>*, strip *w<sub>i</sub>*, gap *g<sub>i</sub>*:
```
F(p,w,lambda) = (p/lambda) [ ln csc(pi w / 2p) + G ],  G = 0.5(1-b^2)^2 [ (1-b^2/4)2A + 4 b^2 A^2 ] / [ (1-b^2/4) + b^2(1+b^2/2-b^4/8)2A + 2 b^6 A^2 ]
b = sin(pi w/2p),  A = 1/sqrt(1-(p/lambda)^2) - 1
X_L,i = eta0 (d_i/p) F(p, wfL*w_i, lambda)                 L is a closed-form function of geometry only
B_C,i = 4 (d_i/p) F(p, g_i, lambda) eps_eff(f) / eta0       C is a closed-form function of geometry and substrate only
quasi-static:  L = mu0 d/(2 pi) ln csc(pi wfL w/2p),   C = (2 eps0 eps_eff d/pi) ln csc(pi g/2p)
```
`wfL = cfg.model.wFactorL` (default 2). **Unresolved:** the F/G function, the `d/p` factor and the capacitor form were confirmed against independent printed sources;
the inductive strip-width argument is `2w` in my recollection of Langley-Parker and in one independent source (static L = mu0 D/2pi ln(1/sin(pi w/D))), but `w` in two other
sources (a 2021 paper and a student thesis code). The option makes the choice explicit; `kLo` can absorb the difference. Check against the original paper.

**Double ring**: nodes A (sheet), n1, n2 (ring bodies): series (R + jwL) branches with mutual inductance M to A, gap capacitances C1, C2 from n1, n2 to the reference, and a mutual
capacitance Cm between n1 and n2. `Y = 1' Yl (Yl+Yc)^-1 Yc 1` (derivation in `fss_sheetAdmittance`); with Cm = M = 0 it reduces exactly to two parallel series branches (tested).
* `Cm = eps0 eps_eff K(k')/K(k) * 2(dIn - wIn)`, `k = s/(s + 2 w_m)` (edge-coupled coplanar strips, elliptic integrals; `s` = ring spacing).
* `M = km sqrt(L_o L_i)`, `km` from Grover partial inductances (self bar formula and parallel-filament mutual) of the two parallel-arm bundles.
* **This coupling is an engineering approximation** - it is not the circuit of the 1983 double-square paper (whose details were not available to me). With it the S21 nulls are strongly pulled
  from the isolated-ring resonances (e.g. 4.7/10.7 GHz uncoupled -> 3.5/5.8 GHz coupled in the example), so **HFSS calibration (`kCm`, `kM`, `kLi`, `kCi`) is essential**.

**Substrate loading**: `eps_eff = (eps'(f)+1)/2` (planar structure on a dielectric half-space); the slab is also a transmission-line section. Not thickness dependent: **substrate thickness and tan delta barely move the nulls**
(visible in the sensitivity plot). A thickness-dependent formulation (Costa-Monorchio-Manara) was not implemented because its geometry index N could not be verified.
**Dielectric dispersion**: `constant` or `wideband` (Djordjevic-Sarkar; anchored to er, tan delta at `fRef`, band 1 kHz-1 THz). Used consistently in the slab and in eps_eff.
**Conductor**: `Zs = (1+j)/(sigma delta) coth((1+j) t/delta)` (skin depth and finite thickness); roughness multiplies Rs by `1 + (2/pi) atan(1.4 (Delta/delta)^2)` (Hammerstad-Jensen); `R = Rs 4(d-w)/w`, internal reactance included. The ring path model is an estimate.
**Oblique incidence**: element values fixed at normal incidence; TE/TM enter through `Z0 = eta0/cos(th)` (TE), `eta0 cos(th)` (TM) and the slab `kz`. **Resonance frequencies therefore do not shift with angle in this model** (real surfaces do, esp. TM).
**Band-pass**: Booker complement `Y_c = 4/(eta0^2 Y)` (exact only for an infinitely thin PEC screen in free space; approximate with a substrate).
Lossless power conservation, reciprocity-consistent ABCD, limiting cases and trends are tested.

## Specifications and optimisation
`cfg.spec` drives both the model and the optimiser: band-stop/band-pass, f1/f2, frequency range, resonance tolerance, stop/pass level, bandwidth threshold and minimum fractional bandwidth,
reflection level, pass window between bands, low-frequency transparency (or rejection), band separation, and a **list of (theta, polarisation) conditions** that are all evaluated.
Design variables are topology specific (`fss_designSpec`) and their bounds come from the fabrication limits (`cfg.lim`: wMin, gMin, sMin, openMin, pMin/pMax, grating-lobe limit).
Weights (`cfg.opt.weights`): resonance, bandwidth, level, insertionLoss, fabrication, geometry. PSO (inertia weight) and GA (tournament, SBX, polynomial mutation, elitism) are implemented here.
`fss_compareOptimizers` runs both over several random seeds; `fss_paretoSweep` runs a weighted-sum sweep (accuracy cost vs mean fractional bandwidth; finds only the convex part of a front).
After every run `fss_checkSpecs` evaluates PASS/FAIL per specification and condition from the actual response, plus fabrication/geometric feasibility. Optimiser "best" = most specs passed, then lowest cost.

## Architecture
```
main.m                    entry point (examples, gui, tests)
src/config/               defaults, validation, topologies, substrate/conductor libraries
src/geometry/             generator, design variables+bounds, constraints, drawing primitives
src/model/                F-function, permittivity, conductor, coupling, circuit elements, sheet admittance, S-parameters
src/analysis/             metrics, spec checking/report, parametric, polarisation, workflow
src/optimization/         cost, PSO, GA, runner, seed comparison, Pareto
src/hfss/                 export (CSV, materials, script, guide), import, compare, calibrate
src/plots/                figure and axes-drawing functions
src/gui/                  fss_gui.m (GUI only) + fss_app* actions (calculation layer) + input parser
src/utilities/            one helper per file
examples/                 five sample configurations
tests/                    fss_selftest, fss_testExtended, fss_traceCalls, fss_runAllTests
docs/figures, docs/call_trace.md, results/     outputs generated by running the code
```
Every function is its own file; there are no duplicated helpers; no function is named `deg2rad`/`rad2deg`. `docs/call_trace.md` lists, per entry point (main, GUI, examples, tests),
the functions it reaches; the tracer reports 79 files, 0 unresolved calls, 0 cross-file local-function calls.

## Installation and execution
```matlab
cd FSS_DualBand
main('tests')              % 78 checks + call trace  (expect: ALL TESTS PASSED)
main                       % full workflow, default example (double ring on FR-4)  ~45 s
main('singleLoop_RO4003C') % other examples: doubleRing_bandpass_RO4350B, doubleRing_widebandFR4, jerusalemCross_geometryOnly, all
main('doubleRing_FR4','quick')   % short optimiser runs
main('gui')                % graphical interface
```
Scripted use:
```matlab
addpath(genpath('src')); addpath('examples');
cfg = fss_defaultConfig('doubleSquareRing', 'Rogers RO4003C', 'Copper');
cfg.spec.f1 = 3.5e9; cfg.spec.f2 = 5.8e9;
cfg.spec.conditions = struct('theta', {0, 30}, 'pol', {'TE', 'TM'});
cfg.design = fss_generateGeometry(cfg);
res = fss_optimize(cfg);                       % PSO + GA
fss_printReport('best', cfg, res.best.design, res.best.report);   % PASS/FAIL per spec
```
Outputs: `results/<example>/` (`log.txt`, `optimisation_report.txt`, `*_ANALYTICAL_S_optimised.csv`, HFSS CSV/script/guide, `results.mat`) and `docs/figures/<example>/*.png`.

## GUI
`fss_gui` has input sections (topology, substrate with editable properties, conductor, specification incl. "TE:0, TM:30"-style conditions, optimisation weights, fabrication limits) and the buttons
**Generate Initial Geometry, Run Optimization, Compare Initial vs Optimized, Export HFSS Dimensions, Import HFSS Results, Compare Analytical vs HFSS**. Outputs: geometry (3x3), S21/S11, convergence, all dimensions with a feasibility report, resonances/bandwidth/PASS-FAIL report text.
Input is validated (`fss_validateConfig`, messages in a dialog); unsupported topologies show a notice. The GUI file contains only graphics code; each button calls `fss_appGenerate / fss_appOptimize / fss_appCompare / fss_appExport / fss_appImport / fss_appCompareHFSS`, which are tested without graphics.
Tick "Pareto + PSO/GA seeds" to include the multi-objective sweep and the seed comparison in a run.

## Example design workflow and sample plots
`main('doubleRing_FR4')`: dual-band stop 3.5/5.8 GHz on FR-4 (1.6 mm), copper, TE at 0 deg and TM at 30 deg, stop <= -25 dB, fractional bandwidth >= 18 %, bandwidth weight 25.
Real output of this run (analytical model): the generator places the nulls at 3.500/5.800 GHz (`p=10.80, dOut=10.00, wOut=0.60, dIn=6.96, wIn=0.40` mm) but the TM-30 deg bandwidth is 16.8 % -> **23/24 specs PASS**.
PSO then reaches `p=10.93, dOut=10.18, wOut=0.65, dIn=6.91` with TM-30 deg bandwidth 18.2 % -> **24/24 PASS**; GA (same seeds/budget class) stays at 23/24. Over 5 random seeds with a short budget:
PSO 1/5 runs all-pass (mean J 0.12), GA 0/5 (mean J 1.15). These statements describe the analytical model only.

| | |
|---|---|
| ![geometry](docs/figures/doubleRing_FR4/geometry_optimised.png) | ![response](docs/figures/doubleRing_FR4/response_comparison.png) |
| ![convergence](docs/figures/doubleRing_FR4/convergence.png) | ![parametric](docs/figures/doubleRing_FR4/parametric_S21.png) |
| ![TE/TM](docs/figures/doubleRing_FR4/incidence_TE_TM.png) | ![pareto](docs/figures/doubleRing_FR4/pareto.png) |

Other examples (all in `docs/figures/` and `results/`): single loop RO4003C 2.45 GHz (7/7), band-pass double ring RO4350B (12/13: the 1.5 GHz rejection requirement fails, -5.7 dB vs -6 dB, and is reported as FAIL),
wideband-dispersion FR-4 (13/13), Jerusalem cross (geometry only). The Pareto point at lambda = 1 is degenerate (accuracy ignored) and is shown for completeness.

## HFSS workflow
1. `fss_exportHFSS` (or the GUI button) writes, for **every topology**: `*_dimensions.csv`, `*_materials.csv` (substrate and conductor exactly as used), `*_hfss_build.py`, `*_construction_guide.md`.
   The Python script draws substrate and metal sheets and assigns Perfect E; it was **never run in HFSS** (no HFSS available) - its API calls are from memory and must be reviewed. The guide gives the manual route (boundaries, Floquet ports, sweep, export).
2. Simulate in HFSS, export `.s2p` or CSV (`dB(S(1,1))`, `dB(S(2,1))`, or mag / re+im).
3. `hf = fss_importHFSS(file)`; `cmp = fss_compareHFSS(cfg, design, hf, outdir)` -> resonance error per band (MHz), S21/S11 RMSE; or `fss_validateHFSS(cfg, design, file, true)`.
4. `fss_calibrateFromHFSS` fits `kLo,kCo,kLi,kCi,kCm,kM` (category 2). A fit to one geometry need not transfer; re-simulate after changing dimensions.
**No real HFSS results were used for anything in this project unless you provide them.**

## Testing status
* **Run in GNU Octave 8.4 (Linux, headless, gnuplot toolkit):** `main('tests')`: 28 core + 50 extended checks pass, call trace clean; all five examples run end to end and the figures/CSV in `docs/` and `results/` come from those runs.
* **GUI:** the controls build and the callbacks of Generate / Run Optimization / Compare were triggered programmatically in Octave; no window was inspected visually. The input parser and every `fss_app*` action are tested without graphics. File/folder dialogs (export, import buttons) are untested.
* **Not run:** MATLAB itself (written for R2016b+ base MATLAB, not executed there); HFSS (script, guide and any comparison with real data); real measured data.
* The HFSS importer/calibration were tested only with `SYNTHETIC_*` files generated from the model.

## Assumptions and limitations
1. Analytical equivalent circuit: normal-incidence element values, no angular resonance shift, no higher-order Floquet modes, no finite metal-thickness fringing, strip-grid validity (w << p, p < lambda).
2. Double-ring coupling is approximate (see above). Dual-band nulls are sensitive to it: expect noticeable errors versus HFSS until calibrated.
3. Substrate thickness is not part of the capacitance loading (see above). tan delta has almost no effect on null frequency.
4. The `2w` versus `w` inductive-width ambiguity is unresolved (option `wFactorL`).
5. Conductor loss uses a mean-path estimate; roughness by Hammerstad-Jensen only.
6. Band-pass = Booker complement (approximate with substrate / oblique incidence).
7. Optimisation of a model-valid design does not imply a valid HFSS design; weighted-sum Pareto finds only convex-front points; different seeds give different (equally valid) geometries.
8. Material and conductor library values are unverified typical figures.
9. Specs in the examples are illustrative and were chosen for the demonstration.

## Future work
Thickness-dependent eps_eff once N is verifiable; oblique-incidence element values (Lee & Langley); verified models for circular rings, crosses and Jerusalem crosses; verified double-square circuit of the 1983 paper; HFSS-in-the-loop validation with real data; MATLAB CI.

## References (verification status)
Verified in this session against publisher/repository records:
* R.J. Langley, E.A. Parker, "Equivalent circuit model for arrays of square loops," Electronics Letters 18(7), 294-296, 1982, doi:10.1049/el:19820201 (existence/pages verified; the exact original equations were *not* read - see the unresolved width factor).
* R.J. Langley, E.A. Parker, "Double-square frequency-selective surfaces and their equivalent circuit," Electronics Letters 19(17), 675-677, 1983, doi:10.1049/el:19830460 (existence verified; abstract only - my coupling is *not* their circuit).
* A.R. Djordjevic, R.M. Biljic, V.D. Likar-Smiljanic, T.K. Sarkar, "Wideband frequency-domain characterization of FR-4 and time-domain causality," IEEE Trans. EMC 43(4), 662-667, 2001, doi:10.1109/15.974647 (default 1 kHz-1 THz band matches published use).
* E. Hammerstad, O. Jensen, "Accurate models for microstrip computer-aided design," IEEE MTT-S Int. Microwave Symp. Digest, 1980, pp. 407-409, doi:10.1109/MWSYM.1980.1124303 (roughness factor attribution confirmed by a solver manual).
* The F/G expressions and `4(d/p) eps_eff F(p,g)` structure were cross-checked against two independent printed reproductions (E.P. dos Santos et al., J. Microw. Optoelectron. Electromagn. Appl. 20(2), 2021, doi:10.1590/2179-10742021v20i21004; a Universidad de Zaragoza thesis annex); they disagree with each other on the `w`/`2w` argument.
* F. Costa, A. Monorchio, G. Manara, "Efficient analysis of frequency-selective surfaces by a simple equivalent-circuit model," IEEE Antennas Propag. Mag. 54(4), 35-48, 2012 (existence confirmed only through citations in other papers).

**Cited from memory, NOT verified in this session:** N. Marcuvitz, *Waveguide Handbook* (McGraw-Hill, 1951); B.A. Munk, *Frequency Selective Surfaces: Theory and Design* (Wiley, 2000); F.W. Grover, *Inductance Calculations* (Van Nostrand, 1946);
R.N. Simons, *Coplanar Waveguide Circuits, Components and Systems* (Wiley, 2001) and K.C. Gupta/R. Garg/I. Bahl/P. Bhartia texts for coplanar-strip capacitance; H.G. Booker's complementary-screen relation (J. IEE, 1946); C.K. Lee, R.J. Langley, IEE Proc. H 132, 1985 (oblique incidence).
The coplanar-strip capacitance and the Grover bar/filament formulas are used as recalled; their forms were checked only by limiting cases and dimensional tests.

## License
This project contains no `LICENSE` file: the archive supplied for this iteration did not contain one, and choosing a license is the owner's decision. Add your own `LICENSE` before publishing.
