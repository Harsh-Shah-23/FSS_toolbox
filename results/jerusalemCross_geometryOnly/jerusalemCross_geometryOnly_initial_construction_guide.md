# HFSS construction guide - Jerusalem cross

Status of the numbers: dimensions come from the analytical model/heuristics; **no HFSS result has been used**.

**UNSUPPORTED: no verified closed-form L/C set implemented. Geometry and HFSS export only.**

## 1. Dimensions (mm)

- p = 11.4653
- L = 10.6653
- w = 0.6000
- cl = 2.6663
- t_sub = 0.7870

## 2. Materials

- Substrate Rogers RT/duroid 5880: er = 2.2, tand = 0.0009 (at 1e+10 Hz), thickness 0.787 mm
- Conductor Copper: sigma = 5.8e+07 S/m, thickness 35 um, RMS roughness 0 um

## 3. Geometry (cell centred at the origin, metal on z = 0, substrate z in [-t, 0])

1. Bar_x: rectangle 10.6653 x 0.6000 mm centred at (0.0000, 0.0000) - add
2. Bar_y: rectangle 0.6000 x 10.6653 mm centred at (0.0000, 0.0000) - add
3. Cap_xp: rectangle 0.6000 x 2.6663 mm centred at (5.0327, 0.0000) - add
4. Cap_xm: rectangle 0.6000 x 2.6663 mm centred at (-5.0327, 0.0000) - add
5. Cap_yp: rectangle 2.6663 x 0.6000 mm centred at (0.0000, 5.0327) - add
6. Cap_ym: rectangle 2.6663 x 0.6000 mm centred at (0.0000, -5.0327) - add

"subtract" tools are removed from the preceding "add" body; consecutive "add" bodies without a subtract are united.

## 4. Boundaries and excitation

1. Assign the metal sheets Perfect E (or finite conductivity with thickness/roughness above).
2. Draw an air box above and below (>= lambda/4 at the lowest frequency); apply Master/Slave pairs (or Floquet unit-cell boundaries) to the four sides.
3. Floquet ports on top and bottom, modes TE00 and TM00 (or the polarization of the specification). De-embed to the sheet plane (z = 0).
4. Scan angle theta as in the specification (phi = 0).

## 5. Solution

Frequency sweep 6.00 - 14.00 GHz, adaptive frequency near the targets (f1 = 10.000 GHz), delta S <= 0.02.

## 6. Export for comparison

Results > Create Modal Solution Data Report > Rectangular Plot, dB(S(1,1)) and dB(S(2,1)) vs frequency (Floquet mode ports), then Export to file (.csv); or Export Network Data (.s2p). Use fss_importHFSS / fss_compareHFSS.
