function L = fss_substrateLibrary()
%FSS_SUBSTRATELIBRARY  Predefined substrates.
%   VALUES ARE TYPICAL / REPRESENTATIVE FIGURES recalled from manufacturer datasheets. They were NOT
%   checked against datasheets in this project: verify (and edit) them before use. er and tand refer
%   to the frequency fRef [Hz]; real materials are dispersive (see fss_epsilonOfF).
%   Fields: name, er, tand, tTyp (mm, a common stock thickness), fRef (Hz), note.
L = struct('name', {}, 'er', {}, 'tand', {}, 'tTyp', {}, 'fRef', {}, 'note', {});
L(end+1) = mk('FR-4',               4.3,  0.025,  1.6,   1e9,  'Highly variable between vendors/lots (er 4.2-4.6, tand 0.015-0.025).');
L(end+1) = mk('Rogers RO4003C',     3.38, 0.0027, 0.813, 10e9, 'Process Dk at 10 GHz; "design Dk" in datasheet is 3.55. tand 0.0021 at 2.5 GHz.');
L(end+1) = mk('Rogers RO4350B',     3.48, 0.0037, 0.762, 10e9, 'Process Dk at 10 GHz; common thicknesses 0.508, 0.762, 1.524 mm.');
L(end+1) = mk('Rogers RT/duroid 5880', 2.20, 0.0009, 0.787, 10e9, 'PTFE/glass microfibre; thicknesses 0.254-3.18 mm.');
L(end+1) = mk('Taconic TLY-5',      2.20, 0.0009, 0.787, 10e9, 'PTFE/woven glass, similar to RT/duroid 5880.');
L(end+1) = mk('Taconic RF-35',      3.50, 0.0018, 0.762, 1.9e9, 'Ceramic-filled PTFE; tand quoted at 1.9 GHz.');
L(end+1) = mk('Alumina 96%',        9.4,  0.0006, 0.635, 10e9, 'Ceramic; er 9.4-9.9 and tand 1e-4 to 1e-3 depending on purity.');
L(end+1) = mk('PTFE (unfilled)',    2.10, 0.0002, 1.6,   10e9, 'Pure PTFE sheet.');
L(end+1) = mk('Kapton/Polyimide',   3.4,  0.008,  0.0508, 10e9, 'Flexible film. tand strongly dependent on humidity/frequency (0.002 at kHz, ~0.01 at GHz): verify.');
L(end+1) = mk('Free-standing (no substrate)', 1.0, 0.0, 0.0, 1e9, 'Sheet in air; thickness 0.');
L(end+1) = mk('Custom',             4.0,  0.02,   1.0,   1e9,  'Enter your own er, tand, thickness and reference frequency.');
end

function s = mk(n, er, td, t, fr, note)
s = struct('name', n, 'er', er, 'tand', td, 'tTyp', t, 'fRef', fr, 'note', note);
end
