# Round 19A independent visual review

Reviewer: independent art/UX critic, stills only (no game run). Images: reference/round19A/Verdant19A/*, docs/production/reviews/r19a_media/{matched,terrain,ui}. I did not open Owner.webp or the before_2..7 images in detail; before_1 was used for the HUD comparison.

Blunt summary: the HUD took a real step toward the target. The world did not. The target is a lit, painterly, layered scene. The in-engine result is still a flat saturated green lawn with box cliffs and sparse props. The generator previews are better than the in-engine stills, so the island is closer to the plan than the screenshots suggest, but the stills are what a player sees.

## Scores

| Area | Score |
|---|---|
| 1 Opening view vs Opening.png | 4 |
| 2 HUD and objective plate | 7 |
| 3 Terrain shape and outer loop | 5 |
| 4 Vegetation and props | 4 |
| 5 Lighting and colour | 3 |
| 6 Composition facing away from camp | 4 |
| 7 Creature placement (as visible) | 4 |
| 8 Overall polish | 4 |

## 1. Opening view (4/10) - after_1_handoff vs Opening.png

- The camera framing now matches the target's structure: player rat from behind, tent left, ship centre-right, creature on the path, plate top right, Menu bottom right. It is a faithful copy of the layout.
- The Moop is tiny and sits at the far end of the path, beside the ship hull. In the target it is the hero, mid-frame, large, with a ground shadow. Here it reads as a yellow-outlined green speck. The "Moop / Common" label is the largest thing on it.
- No visible [E] Catch prompt. The target's bottom-centre green pill is absent. For a first-time player the call to action is missing from the frame.
- The ground is a vivid lime checker of 1-stud voxels, large and flat, with a plain two-tone brown path. The target has warm dirt, grass tufts, rocks and flowers breaking every foreground metre. The big empty foreground lawn is the worst thing in this frame.
- The ship is a white box with black dots and stripes and no smoke trail. The target ship is a detailed wreck. The ring/arch in the background is a good landmark, but the background reads as blue cliffs and floating blobs, not a rich valley.
- Versus before_1: nearly identical world. The only visible change is the HUD. The opening world did not improve.

## 2. HUD and objective plate (7/10)

- The plate now carries the supplied shuttle icon, the title, a one-line reason and a 0/5 chip. This answers "icon basic and mispositioned" (see shuttle_compare.png: the supplied icon is clearly better than the project's own drawn icons in rows 2-3, which look muddy and generic).
- Issues:
  - The icon is small, about 80 px in a 560 px plate, and sits in the plate's vertical middle with loose left padding. The target icon is larger and has a divider rule; the divider is gone here.
  - The text block is cramped against the chip: "Repair your ship" nearly touches the 0/5 pill.
  - The target plate is slimmer and cleaner with no chip. The chip is useful but adds clutter. Consider moving it under the subtitle as a thin progress bar.
  - The plate is cream with a thick plum bevel and a drop-shadow band. The target is flatter with a thin outline. Acceptable and consistent with the game's theme.
- The Scrap counter at top left is the same width as a plate but holds one digit, so it looks empty. Shrink it to content width.
- Menu button is fine and matches the target. The distance arrow with "14m/15m" (after_3, after_4) is white outlined text, readable. In after_3 it points at nothing visible.
- Fonts: Fredoka-style, outlined, consistent. Good.

## 3. Terrain shape and outer loop (5/10) - v3_map, v3_ob_*, v3_pocket_*, v3_cliff_overlook, after_4, after_5, after_6, after_7

What works:
- The island silhouette in v3_map is irregular with beaches, a lake and a stream, a huge improvement over a square. Roads fan out from a hub.
- The overlook in v3_cliff_overlook is the best single piece: stepped terraces, a switchback stair, a flagpole summit, and a rock arch on the left. It is recognisably the target's Overlook with arch.
- The Stream pocket (v3_pocket_stream) has a bridge, rock cairn and a dirt cut bank. Readable.

What does not:
- Pocket recognisability. Root grove (v3_pocket_root) is a pile of teal and green cubes seen from above with no visible tree arch, lanterns or hollow. The target's giant arching root tree with glowing bells is not there. Stream bend: no waterfall visible in any still, no recess with crystals. Overlook: the arch is there, but it is separate from the terraces and not part of the path.
- Flat lawns. after_5, after_1 and after_2 show wide, flat, uniform-green lawns with stepped micro-terraces that look like staircase-shaped lawn, not hills. v3_map shows large flat green regions between the hub spokes.
- Straight edges and box plateaus. after_7 (foreground): a tan/yellow rectangular block with a flat top, a plain box, the most egregious object in the whole set. The same yellow boxes appear in after_5 (a big yellow wall behind the gate), after_2 (left) and v3_ob_sw/ob_se (flat-topped yellow blocks). These look like unfinished placeholders. The north cliff in v3_ob_ne is a single straight blue wall with a long vertical brown strip: it reads as a wall, not a coast.
- The grey flat discs (v3_map bottom right, top left; after_6 top left) are circular flat plates that look like landing pads or holes. They are clearly out of style.
- after_6: the sea ends in a square (known; a ring was added later). The concentric blue rings around it look like a ripple graphic, not water. Fix with the far-sea ring and a fade to horizon.
- Loop is not legible from the ground. In the target the path winds up through three obvious stages. In the stills only the hub-to-gate brick road (after_5) is legible, and it is a dead-straight road with a fence on both sides, the opposite of the target's winding dirt trail.

## 4. Vegetation and props (4/10)

- Tree variety is fine (round teal, dark green, purple mushroom trees), and after_5's tall flower stalks and curled fern are charming silhouettes.
- Density is far below the target. Ground cover (grass tufts, ferns, small flowers, rocks) is sparse: in after_1, after_4 and after_5 the lawn is bare for tens of studs. The target has props every few metres.
- Trees in after_2 are brown trunks with flat green slabs, with little leaf cube detail and no vines. The target trees have cube-leaf clusters and vine fringes. The after_3 shot is inside a trunk (known).
- Props on the camp are good in concept (tent, workbench, crates), but the bright orange tent in after_1 has a boxy "mushroom" stack on top and the right-hand foreground prop (brown/yellow device with black rail) is unreadable. The black line crossing the right lawn in after_1 and after_2 looks like a cable or a bug.
- Lanterns and fences along the brick road in after_5 are the best prop work in the set.

## 5. Lighting and colour (3/10)

- Everything is a single saturated lime green under flat, shadowless daylight. Cliffs are a blue-grey that clashes with the lime: grass and rock have no shared midtone, so the island looks like Lego on a mat. The target has warm sun, golden rim light, soft depth haze, and a teal/cool distance.
- No visible fog or depth haze: far objects in after_2 and after_5 are as crisp and saturated as near ones, which flattens depth. The big yellow block in after_5 reads brighter than the gate it flanks.
- Shadows are nearly absent in after_1; contact shadows under props are missing. The target's sun-dappled canopy shadows are the main source of depth.
- The sky is a flat gradient with blocky clouds. Fine for the style but a giant pale moon/planet in after_7 is a cut-off, unlit disc.
- Bright spots (checker grass, yellow blocks) overpower the HUD and the creature.

## 6. Composition facing away from camp (4/10) - after_2, after_4, after_5

- after_2 (away): the camera sits on the ship's hull, so the lower third is a white slab; the middle distance is a nice tree-lined glade with a lit path and a purple mushroom grove at left. This is the best distant read, but the ship obstructs it.
- after_4 (east): a stepped green cliff left and a lawn right with a dirt edge. A floating world-label ("Needed for the ... frame: / Appears any time") overlaps text and is clipped mid-word, an error. The terrace edges are 1-stud staircases with exposed brown bits that look like a rendering seam.
- after_5 (south): the strongest composition: a brick road leads to a gated temple with banners, flanked by flowers. But the hall behind the gate is a flat olive wall with no windows or roof, and the road is straight. Black blobs on the grass: they read as errors (see 7).
- None of these views offers the target's "layers of discovery": nothing steps up, nothing frames a vista, nothing invites you around a bend.

## 7. Creature placement (4/10)

- The Moop in after_1 is on the path and outlined, but tiny and with no shadow, so it still looks a bit pasted. Grounding cannot be judged at this scale; "cannot tell from stills".
- Black blobs in after_5: they read as holes, burn marks or errors, not mystery. A pure black ovoid with no highlight, eyes or question mark looks like a rendering failure. A dark silhouette needs a rim light, a "?" tag, or a purple tint, plus a soft ground shadow.
- after_4 shows a grey rover-like object on the lawn and a green creature with "15m" under it; the creature is hard to read.
- Placement in habitats (clustered near trees, water) is plausible in v3_map but not demonstrable.

## 8. Overall polish (4/10)

The UI feels shippable; the 3D scene feels like a prototype. Specific polish bugs: clipped floating text in after_4, the black line in after_1/2, the yellow boxes, the grey discs, the square sea (known), the empty Scrap pill.

## Eight most valuable improvements (impact per unit of work)

1. Lighting pass in Lighting service: lower Brightness slightly, add warm Sun colour (about 255,236,200), turn on shadows, add Atmosphere (haze about 0.3, a blue-teal Color/Decay), and a light ColorCorrection (slight contrast, a touch less saturation). One script, biggest change across every still.
2. Break the flat lawns: scatter ground cover (grass tufts, flowers, small rocks, ferns) at 4-5x density in the hub radius and along the whole loop, and a Perlin-based dirt/lighter-green tint to the checker grass. Worst offenders: foreground of after_1, the plain lawns left of after_5 and the open meadow in after_7.
3. Delete or reshape the yellow box blocks (after_7 foreground, after_5 behind the gate, v3_ob_sw east side). Round the corners with two stepped rings, change the colour to match terraces, and cover the tops with trees and boulders.
4. Replace the two grey flat discs (v3_map top left and bottom right) with real hollows: a crater lake or a rocky outcrop with a rim and mid-height ring of boulders.
5. Fix the opening hero: enlarge the Moop about 2x, add a soft ground shadow, move it to 6-8 studs from the camera spot, and show the [E] Catch prompt pill in the target's mint-green style at bottom centre.
6. Make the three pockets recognisable: Root grove, add a giant arched root over the path with 3-4 glowing bell lanterns; Stream bend, a 3-step waterfall plus a mossy recess with cyan crystals; Overlook, route the switchback through the arch and place the flag-top shelter. Each is a single 40x40-stud build that can be checked in v3_pocket_*.
7. Make unseen creatures legible: tint the silhouettes deep purple instead of black, add a white rim outline, "?" billboard and a round ground shadow (after_5).
8. HUD tidying: widen the icon to about 100 px with a divider, move the 0/5 chip to a progress bar under the subtitle, shrink the Scrap pill to content, and clamp the world-label billboard so text can never clip (after_4).

Runner-ups: replace the dead-straight brick road with a gentle S-curve and mixed dirt; make the far sea a gradient to horizon instead of rings; add a smoke trail to the ship.

## Still clearly short of the target images

- Opening.png: no illustrative depth (no canopy shadows, bell lanterns, hanging vines), a plain ship, no smoke, a tiny hero creature, no catch prompt, large bare foreground.
- Outer-loop.png: no waterfalls, no cave with crystals, no hanging bridge, no root arch, no stepping stones in a pool, no lily pads; a winding trail that you can read at a glance does not exist; the colour palette (warm earth + teal canopy + blue water) is replaced by lime + blue-grey; scale of trees is far smaller than the heroes in the sketch.
- Both: the target has soft light and haze; the build has flat daylight and crisp voxels.

## The owner's eight criticisms

1. Purpose unclear - partly addressed. The plate says "Repair your ship / Recruit Moop to earn Scrap" with a 0/5 counter, clearer than "Verdant / Catch your first alien" (before_1). It still does not explain why the Moop matters; no tutorial arrow in frame in after_1.
2. Objective icon basic and mispositioned - addressed. The supplied icon is used, the plate is top right where the target has it. Minor size and spacing nits.
3. UI lacks professional artwork - partly addressed. The plate and the icon improved; the Scrap pill, Menu and the distance arrow are the same plain style. No illustrated HUD frames visible.
4. Map too small - addressed in plan (v3_map, after_6/7 show a large island); cannot tell from stills how long it takes to traverse. Large flat areas mean size may be padding.
5. Outer map too open - partly addressed. The cliffs, trees and pockets enclose some views (after_5, after_2), but after_4 and after_7 still show broad bare lawns.
6. Aliens stand randomly in fields - cannot tell from stills; the black blobs in after_5 sit in open grass beside plants, which suggests partial habitat tying at best.
7. Ground creatures float - cannot tell from stills. The Moop in after_1 shows no contact shadow, so unverified.
8. No meaningful exploration - partly addressed. v3_map shows a loop, pockets and a summit; no still shows a destination reward or a recognisable pocket from the ground. The overlook (v3_cliff_overlook) is the only convincing goal.
