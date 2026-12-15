# TurgorClip · software checks

15 December 2026 · Stage: Concept (TRL 2). These are software checks on synthetic data, not a hardware or field result.

**Tested function** — Leaf and gap channels. All inputs are synthetic.

## Result

5 automated tests passed. Synthetic capacitance codes decoded to +2.25 and −0.75 pF. The missing-ready case produced missing values, followed by recovery. The desktop build runs the actual setup and loop functions with synthetic peripheral responses and a virtual clock. Hardware throughput, analog behavior and board toolchain compatibility remain unverified.

## Repeat the run

Run from this project directory using Python 3.13 and pytest. Use NumPy for sensor models and signal simulations, Pillow for AquaGreen, Node.js for browser parity and Drumline, and a C++17 compiler for firmware replay. The combined package includes the tested versions.

```
python -m pytest -q
python sim/host/replay.py synthetic
```

## Evidence still needed

Calibrate spacing, temperature and hydration response on real leaves.

Base revision before this release: [e9acd3677d](https://github.com/oasisagritech/oasis-turgorclip/commit/e9acd3677db116a14794139170d0953f131e0bf8). See [test log](software-evidence/run.txt).
