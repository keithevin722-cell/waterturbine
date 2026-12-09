// Parametric Pelton wheel for low-flow micro-hydro
// Defaults: ~20 ft (6.1 m) head, 1 gpm base flow, up to ~4 mm jets for storm flow
// Units: mm.  Print in PETG.
//
// part = "both"   -> full wheel (preview / single print with tree supports)
// part = "top"    -> upper half, flat splitter face on the bed
// part = "bottom" -> lower half, flipped so its flat face is on the bed
// Two halves bolt together with M3 screws — prints with no supports.

part        = "both";

// ---- Wheel ----
pcd         = 100;   // pitch circle diameter (jet centerline hits here)
n_cups      = 20;    // number of cups
cup_w       = 14;    // cup width, axial (≈3–3.5 × largest jet dia)
cup_l       = 13;    // cup length, radial
cup_depth   = 5;     // cavity depth
wall        = 1.2;   // cup wall thickness
notch_w     = 5;     // notch at cup tip so jet reaches next cup (0 = none)
notch_d     = 2.5;

// ---- Hub ----
disk_t      = 6;     // disk thickness
shaft_d     = 5.2;   // 5 mm motor/stepper shaft + clearance
shaft_flat  = 0.5;   // D-flat depth (0 = round bore)
hub_boss_d  = 16;
hub_boss_h  = 6;     // extra boss height each side
bolt_d      = 3.4;   // M3 clearance
bolt_r      = 18;    // bolt circle radius
n_bolts     = 4;

$fn = 64;
eps = 0.01;

R = pcd/2;
disk_r = R - cup_l/2 + 1;   // overlaps cup roots

// One cup. Local frame: radial = +X, opening faces +Y, axial = Z.
module cup_solid() {
    difference() {
        // outer shell: two ellipsoid halves side by side
        hull() for (s=[-1,1])
            translate([0,0,s*cup_w/4])
                scale([cup_l/2+wall, cup_depth+wall, cup_w/4+wall]) sphere(1);
        // keep only the back half (y <= 0)
        translate([-cup_l, 0, -cup_w]) cube([cup_l*2, cup_depth*3, cup_w*2]);
        // twin cavities -> splitter ridge at z = 0
        for (s=[-1,1])
            translate([0,0,s*cup_w/4])
                scale([cup_l/2, cup_depth, cup_w/4]) sphere(1);
        // tip notch
        if (notch_w > 0)
            translate([cup_l/2 - notch_d, -cup_depth-wall-1, -notch_w/2])
                cube([notch_d + wall + 1, cup_depth+wall+1+eps, notch_w]);
    }
}

module wheel() {
    difference() {
        union() {
            cylinder(r=disk_r, h=disk_t, center=true);
            cylinder(d=hub_boss_d, h=disk_t + 2*hub_boss_h, center=true);
            for (i=[0:n_cups-1])
                rotate([0,0,i*360/n_cups])
                    translate([R,0,0]) cup_solid();
        }
        // D-shaft bore
        difference() {
            cylinder(d=shaft_d, h=200, center=true);
            if (shaft_flat > 0)
                translate([shaft_d/2 - shaft_flat, -shaft_d, -100]) cube([shaft_d, shaft_d*2, 200]);
        }
        // bolt holes for joining halves
        for (i=[0:n_bolts-1])
            rotate([0,0,i*360/n_bolts + 45])
                translate([bolt_r,0,0]) cylinder(d=bolt_d, h=200, center=true);
    }
}

module half(top=true) {
    intersection() {
        wheel();
        translate([-200,-200, top ? 0 : -200]) cube([400,400,200]);
    }
}

if (part == "top")         half(true);
else if (part == "bottom") rotate([180,0,0]) half(false);
else                       wheel();
