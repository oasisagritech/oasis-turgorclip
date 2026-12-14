# Wiring and installation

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
