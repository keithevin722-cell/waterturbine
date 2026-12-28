// Splash housing for the Pelton wheel
// Motor bolts to the back plate, wheel sits on the shaft inside,
// up to 3 nozzles bolt to the walls aimed tangent to the 100 mm pitch circle.
// Bottom is open so spent water drains straight down.
// Units: mm.  Prints back-plate-down, no supports.  PETG.
//
// part = "housing" | "cover" | "plug" | "assembly" (preview with wheel + nozzles)

part      = "assembly";
motor     = "nema17";   // "nema17" or "775"

// ---- Geometry ----
wheel_r   = 57.7;       // wheel outer radius (from pelton_wheel.scad)
pcd_r     = 50;         // jet hits here
clearance = 10;         // wheel tip to wall
wall      = 3;
back_t    = 4;
D         = 34;         // back face to cover face
z_w       = 15;         // wheel mid-plane, from back face (NEMA17 24 mm shaft)
ports     = [1,1,1];    // [top, left, right] nozzle ports, 0 = solid wall

// ---- Hardware ----
jet_hole  = 6;
tap_d     = 2.8;        // self-tap M3 into PETG
fl_bolt   = 11;         // nozzle flange holes at ±11 mm
pad_t     = 2;          // extra wall thickness at ports
pad_w     = 36;
boss_d    = 9;          // cover screw bosses
tab_w     = 18;         // mounting feet
tab_t     = 4;
mount_d   = 4.5;        // #8 wood screw
cover_t   = 3;

$fn = 64;
a = wheel_r + clearance;   // inner half-width
o = a + wall;              // outer half-width
boss_xy = a - boss_d/2 + 1;

// Port frames: local +Z = outward wall normal, origin on inner wall face at jet axis.
// All jets drive the wheel clockwise as seen from the cover side.
module port_frame(i) {
    if (i == 0) translate([ pcd_r,  a, z_w]) rotate([-90,0,0]) children();  // top, jet down
    if (i == 1) translate([-a,  pcd_r, z_w]) rotate([0,-90,0]) children();  // left, jet right
    if (i == 2) translate([ a, -pcd_r, z_w]) rotate([0, 90,0]) children();  // right, jet left
}

module motor_cut() {
    if (motor == "nema17") {
        translate([0,0,-1]) cylinder(d=23, h=back_t+2);
        for (x=[-1,1], y=[-1,1]) translate([x*15.5, y*15.5, -1]) cylinder(d=3.4, h=back_t+2);
    } else { // 775
        translate([0,0,-1]) cylinder(d=18.5, h=back_t+2);
        for (x=[-1,1]) translate([x*14.5, 0, -1]) cylinder(d=4.4, h=back_t+2);
    }
}
shaft_hole = (motor == "nema17") ? 23 : 18.5;

module housing() {
    difference() {
        union() {
            // back plate
            translate([-o,-o,0]) cube([2*o, 2*o, back_t]);
            // top, left, right walls (bottom open)
            translate([-o,  a, 0]) cube([2*o, wall, D]);
            translate([-o, -o, 0]) cube([wall, 2*o, D]);
            translate([ a, -o, 0]) cube([wall, 2*o, D]);
            // cover screw bosses
            for (x=[-1,1], y=[-1,1]) translate([x*boss_xy, y*boss_xy, 0]) cylinder(d=boss_d, h=D);
            // drip lip around shaft hole
            difference() {
                cylinder(d=shaft_hole+6, h=back_t+2);
                translate([0,0,-1]) cylinder(d=shaft_hole, h=back_t+4);
            }
            // port pads (clipped to housing depth)
            intersection() {
                union() for (i=[0:2]) if (ports[i]==1) port_frame(i)
                    translate([-pad_w/2, -pad_w/2, 0]) cube([pad_w, pad_w, wall+pad_t]);
                translate([-200,-200,0]) cube([400,400,D]);
            }
            // mounting feet at the bottom of each side wall
            for (s=[-1,1]) translate([s>0 ? o : -o-tab_w, -o, 0]) cube([tab_w, tab_t, D]);
        }
        motor_cut();
        // ports: jet hole + 4 tapped holes (flange fits either way)
        for (i=[0:2]) if (ports[i]==1) port_frame(i) {
            translate([0,0,-1]) cylinder(d=jet_hole, h=wall+pad_t+2);
            for (x=[-1,1], y=[-1,1]) translate([x*fl_bolt, y*fl_bolt, -1]) cylinder(d=tap_d, h=wall+pad_t+2);
        }
        // cover screw holes
        for (x=[-1,1], y=[-1,1]) translate([x*boss_xy, y*boss_xy, D-12]) cylinder(d=tap_d, h=13);
        // foot screw holes (vertical in use)
        for (s=[-1,1], zz=[D*0.3, D*0.7])
            translate([s*(o+tab_w/2+1), -o-1, zz]) rotate([-90,0,0]) cylinder(d=mount_d, h=tab_t+2);
    }
}

module cover() {
    difference() {
        translate([-o,-o,0]) cube([2*o, 2*o, cover_t]);
        for (x=[-1,1], y=[-1,1]) translate([x*boss_xy, y*boss_xy, -1]) cylinder(d=3.4, h=cover_t+2);
    }
}

// blanks off an unused port
module plug() {
    difference() {
        translate([-15,-15,0]) cube([30,30,3]);
        for (x=[-1,1], y=[-1,1]) translate([x*fl_bolt, y*fl_bolt, -1]) cylinder(d=3.4, h=5);
    }
}

if (part == "housing") housing();
else if (part == "cover") cover();
else if (part == "plug") plug();
else {
    color("SteelBlue", 0.55) housing();
    color("White") translate([0,0,z_w]) {
        import("stl/pelton_wheel_top.stl");
        rotate([180,0,0]) import("stl/pelton_wheel_bottom.stl");
    }
    for (i=[0:2]) if (ports[i]==1) color("Orange") port_frame(i)
        translate([0,0,wall+pad_t]) import("stl/nozzle_2.7mm.stl");
    if (motor == "nema17") color("DimGray") translate([-21,-21,-40]) cube([42,42,40]);
}
