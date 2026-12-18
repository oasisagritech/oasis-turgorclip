# TurgorClip: 3D-printable parts

Logger box and parallel-jaw leaf clip. Pin the two jaws with an M3 screw and set the closing force with a light elastic; confirm the force with a scale.

**Status:** CAD available: drafted in OpenSCAD and rendered to STL. Not sliced, printed or fit-checked.

Source: `turgorclip.scad` (OpenSCAD 2021.01 or later). Board and sensor sizes are nominal: measure yours and edit the source before printing.

| File | Size X × Y × Z (mm) | Solid volume, before (cm³) | Revision 3 (cm³) | Saved |
|---|---|---|---|---|
| `stl/box-base.stl` | 129.8 × 94.8 × 34.4 | 60.7 | 57.5 | 5% |
| `stl/box-lid.stl` | 129.8 × 94.8 × 5.35 | 25.9 | 25.7 | 1% |
| `stl/jaw-upper.stl` | 51 × 16 × 9 | 3.1 | 2.5 | 19% |
| `stl/jaw-lower.stl` | 56 × 16 × 9 | 3.5 | 2.9 | 17% |
| **All** | | 93.1 | 88.5 | 5% |

**Revision 3 (2026-12-18).** Logger box: the lid-post ears now end in a 55-degree corbel instead of running to the bed, with the shared revision 3 soft edges (rbox_soft, post_ear); lid softened. Jaws: semicircular nose, two lightening windows in the arm and hinge knuckles rounded about the pin. Hole sizes and positions, seats, fits and overall sizes are unchanged (checked with `parts_check.json` and the shared checker); about 5% less plastic overall. Status is unchanged: CAD only, not sliced or printed.

3D view: https://oasisagritech.org/designs/turgorclip/

Licence: CERN-OHL-P-2.0 (hardware).
