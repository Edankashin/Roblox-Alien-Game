# Geometry check of the 46 game exports, 2026-12-09

- `python3 -I tools/voxel/hand/geomcheck.py` on all 46 exports: 46 pass, 0 fail (normals, duplicate faces, watertight, UVs, bounds, budget all 46/46).
- Watertight: divergence volume agrees across x/y/z (worst spread 7.2e-15) and every axis ray through the cube grid alternates in/out and closes; no quad is off the cube grid, none covered twice.
- Sanity: removing two triangles, flipping one winding or adding a copy of one triangle in Pebblet each make the matching check fail, so the zero failures are real. The exporter is not wrong anywhere the checks look.

| Alien | normals | dupfaces | watertight | uvs | bounds | budget | note |
|---|---|---|---|---|---|---|---|
| Atlas | pass | pass | pass | pass | pass | pass | tris 1678, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Bob | pass | pass | pass | pass | pass | pass | tris 3474, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Buzzlebee | pass | pass | pass | pass | pass | pass | tris 2040, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Capybubble | pass | pass | pass | pass | pass | pass | tris 740, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Chipmole | pass | pass | pass | pass | pass | pass | tris 2226, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Drippo | pass | pass | pass | pass | pass | pass | tris 1384, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Emberchin | pass | pass | pass | pass | pass | pass | tris 1194, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Fenripup | pass | pass | pass | pass | pass | pass | tris 2798, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Flapsicle | pass | pass | pass | pass | pass | pass | tris 1580, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Flufflet | pass | pass | pass | pass | pass | pass | tris 1900, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Frostfang | pass | pass | pass | pass | pass | pass | tris 2654, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Gaiabloom | pass | pass | pass | pass | pass | pass | tris 2740, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Glimmo | pass | pass | pass | pass | pass | pass | tris 868, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Gloomoth | pass | pass | pass | pass | pass | pass | tris 1700, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Kenshi | pass | pass | pass | pass | pass | pass | tris 3626, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Kettlepuff | pass | pass | pass | pass | pass | pass | tris 1008, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Kevin | pass | pass | pass | pass | pass | pass | tris 3706, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Lanternewt | pass | pass | pass | pass | pass | pass | tris 898, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Levi | pass | pass | pass | pass | pass | pass | tris 3992, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Moop | pass | pass | pass | pass | pass | pass | tris 2268, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Nebulyn | pass | pass | pass | pass | pass | pass | tris 1194, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Nobody | pass | pass | pass | pass | pass | pass | tris 1802, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Opal | pass | pass | pass | pass | pass | pass | tris 3702, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Otis | pass | pass | pass | pass | pass | pass | tris 3078, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Panpipe | pass | pass | pass | pass | pass | pass | tris 3824, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Pebblet | pass | pass | pass | pass | pass | pass | tris 3480, h 3.000, min y -6.7e-09, x/z off 0.0/0.0% |
| Pengoo | pass | pass | pass | pass | pass | pass | tris 478, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Puffpuff | pass | pass | pass | pass | pass | pass | tris 1588, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Radish | pass | pass | pass | pass | pass | pass | tris 3786, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Reindazzle | pass | pass | pass | pass | pass | pass | tris 2264, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Rocklobber | pass | pass | pass | pass | pass | pass | tris 1850, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Shellberg | pass | pass | pass | pass | pass | pass | tris 802, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Shimmerlynx | pass | pass | pass | pass | pass | pass | tris 2820, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Skaddle | pass | pass | pass | pass | pass | pass | tris 2552, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Snailbyte | pass | pass | pass | pass | pass | pass | tris 2526, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Snowbun | pass | pass | pass | pass | pass | pass | tris 1020, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Sol | pass | pass | pass | pass | pass | pass | tris 2372, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Sora | pass | pass | pass | pass | pass | pass | tris 3192, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Sparkfox | pass | pass | pass | pass | pass | pass | tris 2678, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Spookum | pass | pass | pass | pass | pass | pass | tris 1122, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Thunderhog | pass | pass | pass | pass | pass | pass | tris 2172, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Toastoad | pass | pass | pass | pass | pass | pass | tris 1662, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Twiglet | pass | pass | pass | pass | pass | pass | tris 972, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Wisplet | pass | pass | pass | pass | pass | pass | tris 2594, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Yuki | pass | pass | pass | pass | pass | pass | tris 3802, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |
| Zapfinch | pass | pass | pass | pass | pass | pass | tris 2260, h 3.000, min y 0.0e+00, x/z off 0.0/0.0% |

Limits: the ray test works on whole merged quads (a missing half-quad shows only in the volume test); zero-area UV count is 0 everywhere (UVs are inset 0.02 texel).

Note 2026-12-09: the triangle counts in this report were taken before the rig split; cutting moving parts adds triangles. Current counts are in each `export/stats.json`; rerun `python3 -I tools/voxel/hand/geomcheck.py` for the current result (46 pass after the split).
