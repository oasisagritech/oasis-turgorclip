from model import leaf_pf, ntc_c, plate_pf


def test_leaf_pads_inside_converter_range():
    assert all(0.5 < leaf_pf(t, e) < 15 for t in (0.15, 0.3, 0.8) for e in (5, 30, 60))


def test_gap_plates_inside_converter_range():
    assert all(plate_pf(64, 0.5 + shim, 1.0) < 15 for shim in (0.0, 0.1, 0.8))


def test_thermistor_midpoint_is_25_c():
    assert abs(ntc_c(1650) - 25.0) < 0.01
