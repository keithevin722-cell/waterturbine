# waterturbine

Micro-hydro Pelton turbine for a small stream with **~20 ft of head**. Base flow is ~1 gpm and it rises a lot in rain.

## Layout

```
stream -> forebay pool (screen + overflow spillway) -> 1/2"–1" poly pipe down 20 ft
       -> valve -> manifold -> 1–4 nozzles -> Pelton wheel -> DC generator
       -> charge controller + dump load -> 12/24 V battery
```

## Files

| File | What |
|---|---|
| `pelton_wheel.scad` | Parametric wheel, 100 mm PCD, 20 split cups. `part="top"`/`"bottom"` prints two halves without supports; bolt them together with 4× M3. |
| `nozzle.scad` | Jet nozzle with a 1/2" barb inlet and an M3 flange. Print one per nozzle and open more as flow rises. |
| `housing.scad` | Splash housing. The motor (NEMA 17 or 775) bolts to the back, there are 3 tangential nozzle ports, the bottom is open for drainage, it has screw-down feet, and the front cover screws on. `part="assembly"` previews the whole unit. |
| `gcode/` | Ready-to-print CR-6 SE PETG files plus the slicer profile |
| `design_calc.py` | Sizing: `python3 design_calc.py <head_ft> <flow_gpm> [pcd_mm]` |

## Baseline numbers (20 ft, 1 gpm)

- Jet ~10.6 m/s, nozzle **~2.7 mm** (7/64" drill)
- Wheel **~930 rpm** under load
- **~1.5–2 W** electrical (~40 Wh/day); scales linearly with flow

## Print / build notes

- PETG, 4+ walls, 40%+ infill (nozzles 100%).
- Print the nozzle orifice slightly undersize and drill it to final size.
- Generator: 12–24 V brushed DC motor or a NEMA 17 stepper (5 mm D-shaft) plus a bridge rectifier.
- Aim each jet tangent to the PCD, hitting the splitter ridge square on.
- Close the pipe valve slowly to avoid water hammer.
- Next: housing/splash case and a nozzle manifold.
