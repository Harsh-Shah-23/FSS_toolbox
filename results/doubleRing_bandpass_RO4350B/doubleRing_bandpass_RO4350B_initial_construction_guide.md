# HFSS construction guide - Double square ring

Status of the numbers: dimensions come from the analytical model/heuristics; **no HFSS result has been used**.

## 1. Dimensions (mm)

- p = 11.1678
- dOut = 10.3678
- wOut = 0.6000
- dIn = 7.0031
- wIn = 0.4000
- t_sub = 0.7620

## 2. Materials

- Substrate Rogers RO4350B: er = 3.48, tand = 0.0037 (at 1e+10 Hz), thickness 0.762 mm
- Conductor Copper: sigma = 5.8e+07 S/m, thickness 35 um, RMS roughness 0 um

## 3. Geometry (cell centred at the origin, metal on z = 0, substrate z in [-t, 0])

1. Outer_outer: rectangle 10.3678 x 10.3678 mm centred at (0.0000, 0.0000) - add
2. Outer_inner: rectangle 9.1678 x 9.1678 mm centred at (0.0000, 0.0000) - subtract
3. Inner_outer: rectangle 7.0031 x 7.0031 mm centred at (0.0000, 0.0000) - add
4. Inner_inner: rectangle 6.2031 x 6.2031 mm centred at (0.0000, 0.0000) - subtract

"subtract" tools are removed from the preceding "add" body; consecutive "add" bodies without a subtract are united.

## 4. Boundaries and excitation

1. Assign the metal sheets Perfect E (or finite conductivity with thickness/roughness above).
2. Draw an air box above and below (>= lambda/4 at the lowest frequency); apply Master/Slave pairs (or Floquet unit-cell boundaries) to the four sides.
3. Floquet ports on top and bottom, modes TE00 and TM00 (or the polarization of the specification). De-embed to the sheet plane (z = 0).
4. Scan angle theta as in the specification (phi = 0).

## 5. Solution

Frequency sweep 1.50 - 8.00 GHz, adaptive frequency near the targets (f1 = 3.500 GHz, f2 = 5.800 GHz), delta S <= 0.02.

## 6. Export for comparison

Results > Create Modal Solution Data Report > Rectangular Plot, dB(S(1,1)) and dB(S(2,1)) vs frequency (Floquet mode ports), then Export to file (.csv); or Export Network Data (.s2p). Use fss_importHFSS / fss_compareHFSS.
