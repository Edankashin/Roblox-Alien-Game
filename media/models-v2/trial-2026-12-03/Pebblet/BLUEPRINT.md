# Pebblet (Clod) blueprint
Frame: integer cells of 0.0625 studs. x = creature's right (+x), y up, feet y=0, z toward its back; it faces -z. Mirror about x=-0.5. Height 32 cells (Common). Hero faces front-right (we see its right/+x flank).
Parts (cells, inclusive):
- body: shell-2 ellipsoid centre (-0.5,13,0) radii (12,9,11.5): y 4..22. Rock grey, rows of rock_light/rock/rock_dark in 3-cell scallops; charcoal underside (y<=7).
- legs: FOUR stubby legs, boxes 4x6x4 at x +-(3..6)(+-), z -9..-6 front and z 5..8 back, y 0..5, charcoal/rock_dark; beige toe blocks 2x1x2 x2 per foot at y 0, z front of foot; moss cap on each leg top (y 4..5).
- eye (big, single): on the face's -x side (hero image-right): white 9x9 plate centre x=-5.5,y=15, 2 thick bulging out of the front; green iris 5x5, eye_dark ring, ink pupil 2x2, white highlight.
- wink: on +x side of face centre x=+5.5,y=16: ink arch ^ 6 wide, 2 thick, 1 high curve.
- mouth: wide open smile ink, x -5..4, y 8..12 (curved), pink tongue x -3..0 hangs y 5..10, pink_dark lower row.
- cheeks: two beige 3x3x3 blobs: x=+9..+11,y 9..11 front-side, x=-12..-10,y 10..12.
- cairn: grey slab ellipsoid centre (-0.5,25,0) radii (8,3,7) rock_light top/rock; beige pebble centre (-0.5,29.5,0) radii (4.5,2.5,4) ; a second beige stone on body upper-left (x +5, y 21, z 3) radii (5,2.5,4).
- emblem: raised beige spiral plate on +x flank centre y=12, z=1, 7x7.
- moss: crown ring and drips on top (y>=18, drips down 2-6 cells, 2-3 cell wide), patches on flanks, caps on legs. Colours moss/moss_light/moss_dark.
