# Fin Design Notes

Rocket Fin Modal Study, Phase 1
Author: Casey Ayres
Last updated: YYYY-MM-DD

> Running record of how the test fins were designed and why. This becomes the
> Methods section of the final write-up.

---

## 1. Purpose

*1–3 sentences: what the test fins are for (FEA vs. tap-test comparison) and why
they're modeled on YJSP's fins.*

## 2. Source geometry (YJSP)

*Where the values came from (who, when, which file).*

| Parameter | YJSP range | As a ratio to root chord |
| --- | --- | --- |
| Root chord | 381–508 mm (15–20 in) | — |
| Tip chord | 101.6–203.2 mm (4–8 in) | tip/root 0.20–0.53 |
| Span | 101.6–487.7 mm (4–19.2 in) | span/root 0.20–1.28 |
| Sweep fraction | 0.5–1.0 | — |
| Thickness | 6.35–12.7 mm (1/4–1/2 in) | thickness/root 0.013–0.033 |

**Sweep fraction definition used:** *your assumed definition, and whether YJSP confirmed it.*

**Open questions for YJSP:**
- [ ] Which values does the current rocket actually use?
- [ ] Is the sweep fraction definition correct?
- [ ] Fin material?

## 3. Constraints and scaling

| Constraint | Limit | Reason |
| --- | --- | --- |
| Thickness | 1/16 in | Sheet stock |
| Root chord | ≤ 6 in | Fits clamp bars |
| First bending frequency | 30–150 Hz | Measurable with the rig |
| First three modes | < ~400 Hz | Arduino sampling limit |
| Sheet | 12 × 24 in | One sheet for all fins |

*Note how you scaled YJSP's shape to these limits.*

## 4. Hand-calc sizing

*Method (uniform cantilever beam, f ∝ h/L²), and link to the scripts:*
`matlab/cantilever_calcs.m`, `matlab/week3_vibration_examples.m`

| Design | Beam-theory f₁ | Spring-mass f₁ (no sensor) | With ~2 g sensor |
| --- | --- | --- | --- |
| A | | | |
| B | | | |
| C | | | |
| D | | | |
| F | | | |

*Note that beam theory ignores taper and sweep, so A, C, D, F get the same estimate.*

## 5. Design set

**Rule:** each design changes one parameter from another design.

| Design | Root | Tip | Span | Sweep frac | LE sweep | Changes | Qty |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A, baseline | 5.5 | 2.5 | 4.5 | 1.0 | 34° | (reference) | 3 |
| B, long span | 5.5 | 2.5 | 5.5 | 1.0 | 29° | Span | 1 |
| C, high taper | 5.5 | 1.25 | 4.5 | 1.0 | 43° | Tip chord | 1 |
| D, low sweep | 5.5 | 2.5 | 4.5 | 0.5 | 18° | Sweep frac | 1 |
| F, tapered swept | 5.5 | 2.5 | 4.5 | 1.5 | 45° | Sweep frac | 1 |
| E, unswept (FEA only) | 5.5 | 2.5 | 4.5 | ~0 | 0° | Sweep frac | 0 |

All dimensions in inches. 6061-T6, 1/16 in thick, 1 in tab along full root.

**What each comparison tests:**
- A vs. A: *…*
- A vs. B: *…*
- A vs. C: *…*
- Sweep series (E, D, A, F): *…*

## 6. Material and thickness

| Property (6061-T6) | Value | Source |
| --- | --- | --- |
| E | 68.9 GPa | |
| G | 26 GPa | |
| ρ | 2700 kg/m³ | |
| ν | 0.33 | |

*Why 1/16 in instead of scaled YJSP thickness (~1/8 in), and how that's
handled in the write-up.*

## 7. Clamp interface

- Bolts: 1/4-20 × 2.5 in, through-bolted with nuts and washers
- Holes: 3X Ø0.266 in, 2.000 in spacing, centered on root; 0.500 in above tab bottom
- Tab: 1.000 in tall, full root length
- Clamp bars: *material, size (link to clamp notes when designed)*
- Tightening routine: *order and torque, once decided*

## 8. CAD implementation

- File: `test_fin.SLDPRT` (Google Drive), configurations A–F
- Global variables: *list them*
- Sweep set by: `"sweep_frac" * ("root_chord" - "tip_chord")`
- Split line at root (`Clamp_split`) for FEA boundary condition
- **Lessons learned:**
  - *e.g., sweep_frac = 0 creates a zero-length dimension and breaks the sketch*
  - *e.g., check All vs. This Configuration before editing values*

## 9. Fabrication files

| File | Purpose | Notes |
| --- | --- | --- |
| `cad/fin_A_baseline.dxf` | Waterjet | Split line suppressed, inches, 1:1 |
| `cad/fin_A_baseline.step` | Ansys | Split line on |
| `cad/test_fin_drawing.pdf` | Reference drawing | 5 sheets |
| *… one row per file* | | |

**Makerspace notes:** *waterjet format, min hole size, part spacing, training
dates, anything staff told you.*

## 10. As-built measurements (fill in after fabrication)

| Fin | Design | Mass, CAD (g) | Mass, measured (g) | Thickness, measured (in, avg of 5) | Notes |
| --- | --- | --- | --- | --- | --- |
| A1 | A | | | | |
| A2 | A | | | | |
| A3 | A (spare) | | | | |
| B1 | B | | | | |
| C1 | C | | | | |
| D1 | D | | | | |
| F1 | F | | | | |

## 11. Decision log

| Date | Decision | Reason |
| --- | --- | --- |
| 2026-11-12 | Adopted YJSP sweep fraction parametrization | Match team's design study |
| 2026-11-12 | Added D and F for a sweep series | Sweep not captured by hand flutter equation |
| *…* | | |
