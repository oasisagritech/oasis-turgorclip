# TurgorClip · Capacitive Leaf Hydration & Rehydration Sensor

**Concept (TRL 2)** · Leaf and gap channels: software checked on synthetic data only ([checks and limits](SOFTWARE-EVIDENCE.md)). No physical build, real data or field trial yet.

Crops & Water · Plant Bio-Signals & Physiology · Concept

Stage: Concept (TRL 2). Literature basis, parts list and test protocol published; next milestone is a bench build.

A padded clip records leaf capacitance, jaw spacing and surface temperature through the night. Paired leaf samples test whether the readings follow water loss and recovery after irrigation.

[Project page](https://oasisagritech.org/products/turgorclip/) · [Orchard study](https://oasisagritech.org/studies/orchard-plant-signals/)

## Measurement and evidence

Water content affects leaf dielectric properties. Thickness, geometry, salts and lighting also change capacitance. A second air-gap capacitor tracks jaw travel. Both measurements need species-specific comparison with leaf water status. Overnight recovery can reflect reduced transpiration or root uptake. A correlation with humidity cannot establish uptake from air. Afzal and colleagues found capacitance roughly constant at its minimum during dark periods, so whether night-time recovery is visible at all is the first thing to test. [Afzal et al., Leaf Thickness and Electrical Capacitance as Measures of Plant Water Status](https://elibrary.asabe.org/abstract.asp?AID=48335)

## Paired measurements

[Shoot Angle](https://github.com/oasisagritech/oasis-shoot-angle) records posture across plants while clips follow selected leaves without a camera. [Canopy Spectrum](https://github.com/oasisagritech/oasis-canopy-spectrum) records light changes; [SalinityEye](https://github.com/oasisagritech/oasis-salinityeye) helps identify salt-related shifts. Compare all against gravimetric water content. Paired kit readings are covariates. Use the independent references below for validation.

## Parts and cost

Owner target / estimated from common parts, bench check pending. Target $35–60 USD. Itemized planning estimate $44 per node, excluding freight, tax, reference meters used only for validation and paired Oasis kits. Local quotes and component characterization are pending.

| Part | Spec/Model | Qty | Est. unit USD | Sourcing notes |
| --- | --- | --- | --- | --- |
| Logger | ESP32-S3 DevKitC-1 | 1 | 8 | Choose a board with the named pins exposed |
| Storage | 3.3 V SPI microSD socket and 16 GB FAT32 card | 1 | 5 | Use a non-level-shifting socket |
| Clock | DS3231 and matching backup cell | 1 | 3 | 3.3 V pull-ups; use a non-charging holder for a primary cell |
| Housing | Shaded gasketed box with glands, wire, connectors and passives | 1 | 5 | Local electrical supplier; check sealing after drilling |
| Power | Regulated 5 V USB battery pack and lead | 1 | 7 | Check run time and always-on output under the real load |
| Converter | FDC1004 breakout | 1 | 9 | Mount at the hinge |
| Electrodes | Insulated two-sided PCB pads and copper gap plates | 1 | 3 | Local PCB shop |
| Clip | Parallel jaws, foam rim, leaf spring, cable support | 1 | 3 | Print in ASA or bend a small bracket |
| Temperature | 10 kΩ B3950 NTC and 10 kΩ 1% divider | 1 | 1 | Small bead at the pad edge |

## Wiring

```
ESP32-S3 DevKitC-1      Connection
5V / GND                Regulated 5 V input / common return
3V3                     RTC and SD logic, I²C sensors
GPIO8 / GPIO9           SDA / SCL, 4.7 kΩ pull-ups to 3.3 V total
GPIO12 / 11 / 13 / 10   SD SCK / MOSI / MISO / CS
DS3231                  I²C 0x68, VBAT to backup cell
```

FDC1004 I²C 0x50 at 3.3 V. CIN1 → insulated 6 × 6 mm leaf pad, opposite pad → ground. Start with 50 µm polyimide insulation on each pad. CIN2 → 8 × 8 mm air-gap plate on jaw extension, opposing plate → ground; use parallel plates with 0.5 mm stand-off when jaws close. Locate gap plates outside the leaf outline. SHLD1 to guard around CIN traces, keep lead under 3 cm. Size pads or set register CAPDAC after measuring offset if outside ±15 pF. Baseline code uses zero CAPDAC. NTC from GPIO4 to ground, fixed 10 kΩ from 3.3 V to GPIO4. Bond bead gently to leaf edge under clip.

Decouple each board locally with 100 nF and 10 µF. In saline conditions use sealed cable entries, drip loops and a shaded white outer shield. Rinse salt from the exterior with fresh water after disconnecting power. Keep exposed sensing surfaces and pressure ports clear of coating. Measure enclosure temperature and supply voltage at midday; suspend logging outside component ratings. Use the unit unplugged from mains during physiological measurements.

[FDC1004 registers and input range](https://www.ti.com/product/FDC1004)

## Offline acquisition

Use the Arduino IDE with **esp32 by Espressif Systems 3.x**, board ESP32S3 Dev Module, and install RTClib with its Adafruit BusIO dependency. Wire the named GPIOs and format the card FAT32. Open `firmware/turgorclip/turgorclip.ino` and upload. Use 115200 baud on USB. During the first eight seconds after reset send the current UTC Unix time in seconds with newline from a synchronized local computer. On later starts the backup clock supplies UTC. A fresh numbered CSV file opens each boot. The first column is UTC milliseconds anchored to a clock tick and advanced with the monotonic timer. Compare against the same offline master before and after each deployment. Store node ID, run filename, plot, plant and clock offsets together. Join other kits by corrected UTC and plant ID. Read the SD card on a local computer. No Wi-Fi setup, account or subscription is needed.

Single-shot capacitance pairs are separated by a 60 s light-sleep interval. Check measured quiescent load including SD and board regulator. The two capacitances and bead temperature are raw observables. Fit thickness and water-content calibration offline; values within 1% of converter limits require a smaller pad or documented CAPDAC adjustment.

## Bench and field tests

1. Measure open, empty closed and 2, 5 and 10 pF standards on each channel. Require error <0.3 pF after subtracting fixture offset. Verify reference jaw spacing with 0.1, 0.2, 0.4 and 0.8 mm shims; fit gap against reciprocal capacitance. Reject if maximum residual exceeds 0.05 mm.

2. Set preload with a scale to 0.05 N initially. Clip off the midrib, support cable and inspect after 2 h and 24 h alongside a sham clip. Stop on indentation lasting 10 minutes after removal, discoloration or tearing. Record the accepted force and pad area.

3. On six watered and six drying tomato plants, log once per minute across two nights and one rewatering. Pair three dawn/dusk readings per plant with independent micrometer thickness and destructive relative water content on adjacent leaves. Weigh fresh, float to stable turgid mass in darkness, dry to constant mass; RWC = 100(fresh−dry)/(turgid−dry).

4. Hold out whole plants. Compare temperature- and gap-adjusted prediction of RWC with time-of-day alone. Require lower held-out absolute error and a consistent sign of post-irrigation recovery. Repeat with a wetted plastic leaf and a misted leaf; flag condensation intervals. Use bagged, root-isolated controls and mass balance before claiming foliar uptake.

## Known limitations

Squeeze changes thickness. Dew and saline dust bridge pads; foam absorbs water. Thin wheat blades may leave much of the pad uncovered. Soil water potential and pressure-probe measurements are needed to interpret turgor quantitatively.

## Repository contents

- `BOM.csv`: parts with planning prices in USD
- `hardware/wiring.md`: connections
- `firmware/`: starter sketches, compiled on GitHub at every change; never run on hardware
- `protocol/validation.md`: bench and field tests, with pass criteria
- `sim/`: arithmetic model checks and a firmware type check (`python -m pytest -q sim`)
- `sample_data/schema.csv`: column header only; no observations exist

## What the design check found

No wiring or firmware fault was found; the FDC1004 register values were checked against its register layout. `sim/model.py` checks that the stated pad and gap sizes fall inside the converter's ±15 pF range for plausible leaf values. The open risk is scientific: the closest published study saw capacitance barely change in the dark.

## References

1. Afzal A, Duiker SW, Watson JE, Luthe D (2017). Leaf Thickness and Electrical Capacitance as Measures of Plant Water Status. *Transactions of the ASABE*. https://doi.org/10.13031/trans.12083
2. Hao Y, Hua Y, Li X, Gao X, Chen J (2021). Electrical Properties Predict Wheat Leaf Moisture. *Transactions of the ASABE*. https://doi.org/10.13031/trans.14210
3. Zimmermann D, Reuss R, Westhoff M, Geßner P, Bauer W, Bamberg E, Bentrup FW, Zimmermann U (2008). A novel, non-invasive, online-monitoring, versatile and easy plant-based probe for measuring leaf water status. *Journal of Experimental Botany*. https://doi.org/10.1093/jxb/ern171

## Cite
Haddad H. (2026). TurgorClip v0.3.0 [Software]. Oasis Agritech. https://doi.org/10.5281/zenodo.25200725

## Use of AI

Much of this repository (code, designs and documentation) was produced with generative AI tools, including Anthropic's Claude, OpenAI Codex and Google Gemini, under the direction of the author. Check anything here before you rely on it. See [AI-USE.md](.github/AI-USE.md) and [how generative AI was used](https://oasisagritech.org/pricing/#ai).

[`okh.toml`](okh.toml) lists where the parts list, build instructions and design files are, in the machine-readable Open Know-How format, so that open hardware search engines and reviewers (for example under DIN SPEC 3105) can find them.

## License

Software: MIT (`LICENSE`). Hardware design: CERN-OHL-P-2.0 (`LICENSE-HARDWARE.txt`). Documentation and data: CC BY 4.0 (`LICENSE-DOCS.txt`).

The [`LICENSES/`](LICENSES/) folder and [`REUSE.toml`](REUSE.toml) record which licence covers each file, in the machine-readable [REUSE](https://reuse.software/) format. Security problems: see [SECURITY.md](.github/SECURITY.md). Contributions: see [CONTRIBUTING.md](.github/CONTRIBUTING.md).

## 3D-printable parts

OpenSCAD source and STL files are in [`hardware/3d/`](hardware/3d/). [Turn them in 3D](https://oasisagritech.org/designs/turgorclip/). CAD only: not yet sliced, printed or fit-checked.
