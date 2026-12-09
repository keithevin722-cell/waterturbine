#!/usr/bin/env python3
"""Pelton micro-hydro sizing.  Usage: python3 design_calc.py [head_ft] [flow_gpm] [pcd_mm]"""
import math, sys

head_ft  = float(sys.argv[1]) if len(sys.argv) > 1 else 20
flow_gpm = float(sys.argv[2]) if len(sys.argv) > 2 else 1
pcd_mm   = float(sys.argv[3]) if len(sys.argv) > 3 else 100

g, Cv, eff = 9.81, 0.97, 0.5          # nozzle velocity coeff, overall water-to-wire efficiency
H = head_ft * 0.3048                  # m (net head; subtract pipe friction if long run)
Q = flow_gpm * 3.785e-3 / 60          # m^3/s

v_jet  = Cv * math.sqrt(2 * g * H)
d_jet  = math.sqrt(4 * Q / (math.pi * v_jet)) * 1000
u      = 0.46 * v_jet                 # optimal bucket speed
rpm    = u / (math.pi * pcd_mm / 1000) * 60
p_hyd  = 1000 * g * Q * H
p_out  = p_hyd * eff

print(f"Head {head_ft} ft ({H:.2f} m), flow {flow_gpm} gpm ({Q*1000:.3f} L/s)")
print(f"Jet velocity   {v_jet:.1f} m/s")
print(f"Nozzle dia     {d_jet:.2f} mm ({d_jet/25.4:.3f} in)")
print(f"Cup width      >= {3.2*d_jet:.1f} mm")
print(f"Wheel speed    {rpm:.0f} rpm at {pcd_mm:.0f} mm PCD (no load ~{rpm/0.46:.0f})")
print(f"Hydraulic      {p_hyd:.1f} W")
print(f"Electrical     ~{p_out:.1f} W  (~{p_out*24:.0f} Wh/day)")
