"""Parallel-plate estimates for the TurgorClip pads (order of magnitude only)."""
EPS0 = 8.854e-12


def plate_pf(area_mm2, gap_mm, rel_perm):
    return EPS0 * rel_perm * area_mm2 * 1e-6 / (gap_mm * 1e-3) * 1e12


def leaf_pf(leaf_mm=0.3, leaf_perm=30.0, pad_mm2=36.0, film_mm=0.05, film_perm=3.4):
    """Leaf in series with one polyimide film on each pad."""
    leaf = plate_pf(pad_mm2, leaf_mm, leaf_perm)
    film = plate_pf(pad_mm2, film_mm, film_perm)
    return 1 / (1 / leaf + 2 / film)


def ntc_c(millivolts):
    import math
    r = 10000.0 * millivolts / (3300.0 - millivolts)
    return 1 / (1 / 298.15 + math.log(r / 10000) / 3950) - 273.15
