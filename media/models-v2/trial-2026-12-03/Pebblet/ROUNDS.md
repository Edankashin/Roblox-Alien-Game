R0: IoU 0.705 (az 118). First build; camera wrong (face on edge). Moved to az 160 el 17.
R1: IoU 0.762. Body radii 12->15 x 13.5 (width/height 0.78 -> 0.94), cairn shrunk, face shrunk. Still: face blotchy, moss solid band.
R2: IoU 0.787. Size check: body low and wide, legs short. Body centre y 12.5, legs y0..3, cairn narrowed.
R3: IoU 0.800. Shape check bottom row 35-45% missing: added lower skirt ellipsoid, fatter legs, ragged moss drips, finer rock pattern.
R4: IoU 0.806. Colour check: moss/tongue hues off; eye resized. Rounder body test dropped IoU to 0.771 so reverted.
R5: IoU 0.800. Pink F5809A, eye 8 wide with 4x4 iris, moss mostly base hue. Still off: bottom corners missing 38%, shoulders extra, texture coarser than ref, emblem spiral unreadable.
