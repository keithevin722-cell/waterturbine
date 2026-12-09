// Pelton jet nozzle with hose barb inlet and bolt-on flange
// Units: mm.  Print upright (orifice up), PETG, 100% infill.
// Print the orifice ~0.2 mm undersize, then drill to final size for a clean jet.

orifice_d    = 2.7;   // 1 gpm @ 20 ft -> ~2.7 mm (7/64" drill)
land_len     = 4;     // straight section after the cone (~1.5 × orifice)
cone_angle   = 30;    // included convergence angle, degrees
inlet_d      = 9;     // internal bore at inlet
barb_od      = 13.5;  // for 1/2" ID poly tubing
barb_len     = 20;
n_barbs      = 3;
flange_w     = 30;
flange_t     = 4;
bolt_d       = 3.4;   // M3
bolt_space   = 22;
print_undersize = 0.2;

$fn = 64;

od_body   = inlet_d + 6;
cone_len  = ((inlet_d - orifice_d)/2) / tan(cone_angle/2);
body_len  = cone_len + land_len;
od        = orifice_d - print_undersize;

difference() {
    union() {
        // hose barb (bottom)
        for (i=[0:n_barbs-1])
            translate([0,0,i*barb_len/n_barbs])
                cylinder(d1=barb_od, d2=barb_od-2.5, h=barb_len/n_barbs);
        // flange
        translate([-flange_w/2, -flange_w/2, barb_len]) cube([flange_w, flange_w, flange_t]);
        // body + tapered tip
        translate([0,0,barb_len]) cylinder(d=od_body, h=flange_t + cone_len);
        translate([0,0,barb_len + flange_t + cone_len])
            cylinder(d1=od_body, d2=orifice_d + 3, h=land_len);
    }
    // inlet bore
    translate([0,0,-1]) cylinder(d=inlet_d, h=barb_len + flange_t + 1.01);
    // convergence cone
    translate([0,0,barb_len + flange_t]) cylinder(d1=inlet_d, d2=od, h=cone_len + 0.01);
    // land / orifice
    translate([0,0,barb_len + flange_t + cone_len]) cylinder(d=od, h=land_len + 1);
    // flange bolts
    for (s=[-1,1]) translate([s*bolt_space/2, s*bolt_space/2, barb_len - 1])
        cylinder(d=bolt_d, h=flange_t + 2);
}
