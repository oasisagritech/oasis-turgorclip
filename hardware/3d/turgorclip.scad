// TurgorClip: logger box and parallel-jaw leaf clip
// CAD drafted and rendered to STL. Not sliced or printed. Licence: CERN-OHL-P-2.0.
// Pin the two jaws with an M3 screw and set the closing force with a light elastic; confirm the force with a scale.
include <oasis_lib.scad>
part = "all";  // "all" or one of: box-base, box-lid, jaw-upper, jaw-lower
module logger_base() {
  enc_base(118, 76, 32, glands=2);
  translate([18, 8, 2.3]) board_rails(64, 25.8);                       // ESP32-S3 DevKitC-1
  translate([22, 44, 2.3]) board_posts([[0,0],[34,0],[0,18],[34,18]]);  // microSD breakout
  translate([70, 46, 2.3]) board_posts([[0,0],[32,0],[0,17],[32,17]]);  // DS3231 module
}
module logger_lid() { enc_lid(118, 76); }

module clip_jaw(lower=false) {       // faces meet at the pivot height, 1 mm apart
  difference() {
    union() {
      rbox(lower ? 56 : 51, 16, 4, 3);
      if (lower) translate([44, 0, 0]) cube([7, 16, 9]);              // hinge cheeks
      else translate([43 - eps, 5, 0]) cube([8, 6, 9]);               // hinge tongue
    }
    translate([5, 5, 3.4]) cube([6, 6, 1]);                          // 6 x 6 leaf pad recess
    translate([20, 4, 3.4]) cube([8, 8, 1]);                         // 8 x 8 jaw-gap plate recess
    translate([8, 8, -1]) cylinder(d=1.6, h=8);                      // pad lead
    translate([47.5, -1, 4.5]) rotate([-90,0,0]) cylinder(d=3.3, h=20);
    if (lower) translate([43, 4.8, -1]) cube([9, 6.4, 20]);          // slot for the tongue
    else for (y=[-1, 11]) translate([43, y, -1]) cube([10, 6, 20]);  // clear the cheeks
  }
}

if (part == "box-base") logger_base();
if (part == "box-lid") logger_lid();
if (part == "jaw-upper") clip_jaw(false);
if (part == "jaw-lower") clip_jaw(true);
if (part == "all") {
  translate([0, 0, 0]) logger_base();
  translate([0, 95, 0]) logger_lid();
  translate([140, 0, 0]) clip_jaw(false);
  translate([140, 25, 0]) clip_jaw(true);
}
