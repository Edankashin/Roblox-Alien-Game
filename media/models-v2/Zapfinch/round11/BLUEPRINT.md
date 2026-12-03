# Zapfinch round 11 blueprint (one shared frame; every builder obeys it)

Frame: integer cells. x = the bird's right, y = up (feet on y=0), z = toward its back. The bird faces -z (beak points to -z). Symmetric about x: build one side and `mirror_x()` (cells x and -1-x mirror), unless told otherwise. Total height 54 cells.

What the bird IS (read ref/hero.jpg, ref/turnaround.jpg, ref/components.jpg): a plump round peacock-finch standing upright on two legs, a small head on top-front of the body, and a big PEACOCK FAN standing vertically BEHIND the body like a wall, spreading sideways (in x) and up. Seen from the front the fan is as wide as the bird is tall. Seen from the side the fan is thin.

Fixed positions (cells):
- LEGS: two pillars at x = 3..5 and mirrored, z 1..4, y 0..8. Feet: three toes forward to z -5 and a heel to z 6, y 0..1.
- BODY CORE: egg, centre (0, 18, -3), radii x 9.5, y 10.5, z 12 (so y 7.5..28.5, z -15..9). Chest is the -z end.
- HEAD: centre (0, 30, -11); box x -5..4, y 24..36, z -17..-6, rounded. BEAK: yellow wedge, z -23..-17, y 27..31, x -2..1, hooked down at the tip. EYES: on the head's two sides (the faces at x = 5 and x = -6), centre y 31, z -11, 7 cells across.
- ANTENNAE: two thin yellow stalks from the head top (y 36) rising up and back to y 43, z -6, each ending in a cyan 2x2x2 ball.
- FAN HUB: (0, 20, 9). The fan occupies z 6..13 ONLY (layers), x -27..26, y 8..54.
  - BACK LAYER (z 10..13): large cyan feathers radiating from the hub: three tall crest feathers up the middle to y 54 (x within +-10), side feathers reaching x = +-27 at y 15..42, lower feathers down to y 8 at x +-20. Feather tips are stepped/serrated. Each big feather carries a RING EYE near its tip: concentric squares yellow / cyan / yellow with a dark centre cell, about 7 cells across.
  - FRONT LAYER (z 6..9): smaller ornate YELLOW frames and feathers overlapping the back layer (reach about 70% as far), with cyan insets; four round WHITE MEDALLIONS (5 cells across, white ring, cyan centre) at about (+-13, 30) and (+-12, 14).
- BACK PANEL / TRIM (z 2..6, between body and fan): a tall white panel x -4..3, y 22..44 with a yellow frame 2 cells wide, a white puff (rounded blob 7x5x5) on top at y 44..49.
- WINGS: small decorative wings on the body sides at x = +-10..+-13, y 14..24, z -6..6: cyan feathers pointing back and down with a yellow leading edge and one white medallion.

Colours: ONLY the hexes in spec.json "palette". Vary shades in patterns of 2-4 cells (rows, scallops, rings), never per-cell noise.
Budget: all parts together under 16,000 cells. Parts should be hollow shells 2 cells thick where they are big (body, head).
