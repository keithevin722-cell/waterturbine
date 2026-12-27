// Pelton jet nozzle with hose barb inlet and bolt-on flange
// Units: mm.  Prints flange-down with NO overhangs (jet exits the flange face).
// PETG, 100% infill. Orifice prints ~0.2 mm undersize: drill to final size.

orifice_d    = 2.7;   // 1 gpm @ 20 ft -> ~2.7 mm (7/64" drill)
land_len     = 4;     // straight orifice section (~1.5 × orifice)
cone_angle   = 30;    // included convergence angle, degrees
inlet_d      = 8;     // internal bore (leaves 1.5 mm barb wall)
barb_od      = 13.5;  // for 1/2" ID poly tubing
barb_len     = 20;
n_barbs      = 3;
flange_w     = 30;
flange_t     = 4;
bolt_d       = 3.4;   // M3
bolt_space   = 22;
print_undersize = 0.2;

$fn = 64;

od_body  = inlet_d + 6;
cone_len = ((inlet_d - orifice_d)/2) / tan(cone_angle/2);
body_h   = land_len + cone_len;
od       = orifice_d - print_undersize;
ridge    = barb_len / n_barbs;
step     = 1.25;              // ridge height, printed as a 45° chamfer

difference() {
    union() {
        // flange on the bed
        translate([-flange_w/2, -flange_w/2, 0]) cube([flange_w, flange_w, flange_t]);
        // body around orifice + cone
        cylinder(d=od_body, h=body_h);
        // barb on top: each ridge = 45° flare out, then taper in toward the tip
        for (i=[0:n_barbs-1]) translate([0,0,body_h + i*ridge]) {
            cylinder(d1=barb_od-2*step, d2=barb_od, h=step);
            translate([0,0,step]) cylinder(d1=barb_od, d2=barb_od-2*step, h=ridge-step);
        }
    }
    // orifice (exits bottom face)
    translate([0,0,-1]) cylinder(d=od, h=land_len + 1.01);
    // convergence cone (widens upward -> self-supporting)
    translate([0,0,land_len]) cylinder(d1=od, d2=inlet_d, h=cone_len + 0.01);
    // inlet bore
    translate([0,0,body_h]) cylinder(d=inlet_d, h=barb_len + 1);
    // flange bolts
    for (s=[-1,1]) translate([s*bolt_space/2, s*bolt_space/2, -1])
        cylinder(d=bolt_d, h=flange_t + 2);
}
