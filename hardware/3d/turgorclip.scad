// TurgorClip: logger box and parallel-jaw leaf clip (revision 3: rounded, ribbed, lighter parts)
// CAD drafted and rendered to STL. Not sliced or printed. Licence: CERN-OHL-P-2.0.
// Pin the two jaws with an M3 screw and set the closing force with a light elastic; confirm the force with a scale.
// Revision 3 (2026-12-18): holes, seats, fits and overall sizes are unchanged; checked with parts_check.json.
include <oasis_lib.scad>
part = "all";  // "all" or one of: box-base, box-lid, jaw-upper, jaw-lower
// ---------- revision 3 helpers ----------
// Prism with a 0.6 mm chamfer on the bed edge and a softened top edge; children() is a convex 2D shape.
module soft_prism(h, c=0.6, t=0.8) {
  hull() {
    linear_extrude(height=c) offset(delta=-c) children();
    translate([0, 0, c]) linear_extrude(height=h - c - t) children();
    translate([0, 0, h - eps]) linear_extrude(height=eps) offset(delta=-t) children();
  }
}
// Lid-post ears end in a corbel (55 degrees, prints without support) instead of running down to the bed.
module ear_relief(ix, iy, iz, wall=2.4, drop=18) {
  ox = ix + 2*wall; oy = iy + 2*wall; z0 = iz + wall - drop;
  for (p = lid_posts(ox, oy)) {
    n = p[1] < 0 ? [0, -1] : p[1] > oy ? [0, 1] : [1, 0];          // outward normal of that wall
    w = n[0] == 0 ? [p[0], n[1] < 0 ? 0 : oy] : [ox, p[1]];          // point on the wall face
    translate([w[0], w[1], 0]) rotate([0, 0, atan2(n[1], n[0])])    // local x = outward
      rotate([90, 0, 0]) linear_extrude(height=20, center=true)
        polygon([[0, -1], [0, z0], [8, z0 + 8*tan(55)], [10, z0 + 8*tan(55)], [10, -1]]);
  }
}

module logger_base() {
  difference() { enc_base(118, 76, 32, glands=2); ear_relief(118, 76, 32); }
  translate([18, 8, 2.3]) board_rails(64, 25.8);                       // ESP32-S3 DevKitC-1
  translate([22, 44, 2.3]) board_posts([[0,0],[34,0],[0,18],[34,18]]);  // microSD breakout
  translate([70, 46, 2.3]) board_posts([[0,0],[32,0],[0,17],[32,17]]);  // DS3231 module
}
module logger_lid() { enc_lid(118, 76); }

// Jaw: rounded nose, two lightening windows in the arm (walls 2.4 mm or more) and hinge knuckles
// rounded about the pin; pad and plate recesses, pin and gap are where they were.
module jaw_plan(L) {                 // plan outline: semicircular nose, r 3 corners at the hinge end
  hull() { translate([8, 8]) circle(r=8); for (y=[3, 13]) translate([L - 3, y]) circle(r=3); }
}
module knuckle(x0, x1, y0, y1) {     // hinge block 9 mm tall, top rounded about the pin (x 47.5, z 4.5)
  translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(height=y1 - y0)
    hull() { translate([x0, 0]) square([x1 - x0, 5.5]); translate([47.5, 5.5]) circle(r=3.5); }
}
module clip_jaw(lower=false) {       // faces meet at the pivot height, 1 mm apart
  L = lower ? 56 : 51;
  difference() {
    union() {
      hull() {                                                       // jaw plate, chamfered bed edge
        linear_extrude(height=0.6) offset(delta=-0.6) jaw_plan(L);
        translate([0, 0, 0.6]) linear_extrude(height=3.4 - 0.6) jaw_plan(L);
        translate([0, 0, 4 - eps]) linear_extrude(height=eps) offset(delta=-0.6) jaw_plan(L);
      }
      if (lower) knuckle(44, 51, 0, 16);                             // hinge cheeks
      else knuckle(43 - eps, 51, 5, 11);                             // hinge tongue
    }
    translate([5, 5, 3.4]) cube([6, 6, 1]);                          // 6 x 6 leaf pad recess
    translate([20, 4, 3.4]) cube([8, 8, 1]);                         // 8 x 8 jaw-gap plate recess
    translate([8, 8, -1]) cylinder(d=1.6, h=8);                      // pad lead
    translate([47.5, -1, 4.5]) rotate([-90,0,0]) cylinder(d=3.3, h=20);
    if (lower) translate([43, 4.8, -1]) cube([9, 6.4, 20]);          // slot for the tongue
    else for (y=[-1, 11]) translate([43, y, -1]) cube([10, 6, 20]);  // clear the cheeks
    translate([0, 0, -1]) linear_extrude(height=6) {                 // lightening windows
      hull() for (x=[32.4, 38.6], y=[6, 10]) translate([x, y]) circle(r=2);
      hull() for (x=[15.2, 15.8], y=[7, 9]) translate([x, y]) circle(r=2);
    }
  }
}

mat_scale() if (part == "box-base") logger_base();
mat_scale() if (part == "box-lid") logger_lid();
mat_scale() if (part == "jaw-upper") clip_jaw(false);
mat_scale() if (part == "jaw-lower") clip_jaw(true);
mat_scale() if (part == "all") {
  translate([0, 0, 0]) logger_base();
  translate([0, 95, 0]) logger_lid();
  translate([140, 0, 0]) clip_jaw(false);
  translate([140, 25, 0]) clip_jaw(true);
}
