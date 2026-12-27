# R19C environment review 1 (independent)

Targets: Creek.png (stone gate with moss caps, root arch, lantern, glowing runes, stepping stones in water, berry bushes) and Crash.png (layered cliff islands with varied silhouettes, cascading waterfalls, cherry trees, flower clumps, grass tufts, boulders).

## 1. Damaging problems per capture

**pass1_falls** (waterfall approach)
- Both cliff walls are huge, tall, uniform grey brick slabs with thin 1-block grass lips on every ledge. Same texture, same step height, same lip. The target's stone is chunky 3-4 stud blocks with big moss overhangs and tone variation.
- The waterfall is a flat blue rectangle between two walls, far away and small. It has no lip, plunge pool, mist, rocks or framing, so it is not a destination. The target puts water in a stepped stone basin with props around it.
- Foreground tree is dark green stacked slabs plus a teal slab canopy. It has thin trunk and pasted layers, and its teal clashes with the greens around it.
- Small grey monument and signpost sit on a flat path with no base, moss or footing. Floating dark pad at left bottom (huge brown-grey slab) blocks the frame.
- Grass floor is a single saturated green checker with no tonal patches.

**pass1_falls_close**
- Foreground grass ledges are flat, pure saturated green slabs over bare grey-blue boxes with no texture. The target caps are lime and drippy with irregular edges.
- Left wall is a blurry blown-up brick texture, so surfaces read as wallpaper.
- Waterfall: two small floating slabs and white vertical bars read as a glitch, not water. Ledge slabs hover with no stone below them.
- Right-side tree is a lone teal wedge on a stick. Nothing grounds it.

**pass1_camp**
- A giant pure-green arch (rail-like boxes) dominates the right half. It is flat, unshaded, with no vine detail, roots or texture, and it reads as a placeholder. The target's arch has thick wavy roots and moss.
- Grass is saturated lime in huge flat checker with almost no tufts, flowers or dirt breaks. It is the biggest source of "oversaturated".
- Foreground yellow hex lamp and pink base are floating oversized blobs.
- Trees at distance are all the same dark-green stacked-slab recipe. The big camp tree is good in mass but has dangling green diamonds that look like confetti.
- Cliffs at far right are purple/grey stepped slabs with cyan balls: a different palette from the rest of the island.

**pass1_lake**
- Giant purple mushroom stem fills centre, a smooth untextured box with a neon pink slab. It looks like a pillar, not a plant. Its cap reads as a flat ceiling.
- Grass became dark teal-green with steep blocks; each grass cube has a dirt-brown "stud" dot repeated in a grid. This is a repeating pattern, and the terrain steps are all 1-block risers of the same size.
- Stone steps are pale lavender flat slabs, with no moss, edges or wear.
- Distant lake wall is a flat blue-grey brick wall with two thin waterfalls: again a flat backdrop.

**pass1_west**
- A huge dark grey slab fills the left half, with no texture or detail, only a hard bottom edge. It is a finished-side failure.
- Right wall is blurry pale-green brick, endless and flat, no ledge or moss, with no variation across 20+ studs.
- Grass floor is a dark green checker with zero decoration. Only the tree in the distance suggests place.

**pass1_handover** (player's first view, the best frame)
- Grass is still a saturated uniform checker; the path is a clean brown ribbon with straight edges.
- Plant tufts are bright green angular "spider" shapes, repeated and unshaded; flowers are tiny cubes on stalks (pink/blue/white), which is still cubes on sticks.
- Boulders are grey wedges with no moss or ground contact. They look dropped on.
- Ship wreck is clean white with no soil, scorch or trench, so it does not read as crashed. The target has a dirt furrow, debris and a dented hull.
- Camp tent roofs and tree house work, but nothing connects them (no fence, rope props, ground wear).

## 2. Before versus current

Improved:
- The ugly orange-brown dirt side faces with speckles on the cliffs are gone; stone is now cohesive and cooler. Falls reads calmer.
- Dark-green speckled foliage arch in the camp is replaced by a flat green one (no noise), though still bad.
- Lake grass is no longer teal with purple flecks, and cliff dirt layers are less loud. Handover is the strongest view: path, wreck, camp read together.
- Waterfall has some sparkle texture and floating ledge slabs.

Worse:
- Falls lost its warm earthy contrast, so the whole scene is grey-green monotone, and the walls are now more repetitive.
- Camp arch lost its leaf texture and is now a flat green primitive.
- Lake and falls_close surfaces became even flatter and more saturated; the lake grass darkened to dull teal.
- West is essentially unchanged: a slab wall and a slab face.

## 3. Twelve changes, ranked

1. Replace uniform brick walls with a three-tone stone: base grey, darker lower third, and every 6-10 studs a protruding block (2x2x2 to 4x3x3) so the face has bulges and recesses. Randomise ledge heights; never repeat the same step height twice in a row.
2. Make every grass cap a lip: a 1-stud-thick lime slab overhanging the stone by 1 stud, with 2-4 small cubes hanging down at random lengths (1-3 studs) and one irregular notch along the edge.
3. Desaturate and vary the ground: three greens (olive, mid, lime) in 6-12 stud patches, plus dirt and pale-green blotches near paths and rocks. Keep the lime for caps only.
4. Rebuild the waterfall as a destination: a notch in the cliff 12 studs wide, 3 stepped falls of different widths, a stone basin of boxes with a moss rim, white foam cubes at the base, 2-3 stepping stones, and two pillars with a cyan diamond as in Creek.png. Place it where the player's path ends.
5. Make trees in three silhouettes: round-clump (5-7 offset cubes), tall narrow (stacked shrinking cubes), and broad flat umbrella. Vary trunk thickness (1.5 to 4 studs), give each trunk two root wedges, and lean tall ones by 5 degrees. Mix two foliage greens plus occasional pink.
6. Flowers become clumps: 5-9 stems of mixed height 1-3 studs, with each blossom a flat plus-shaped group of 4 petal cubes around a yellow centre, plus two leaf wedges. Place in patches near rocks and path edges, never singly.
7. Grass tufts: replace bright "spider" wedges with 3-5 thin tapered blades of two greens, leaning outward, in clusters of 3-6 at boulder bases and path edges.
8. Rocks: clusters of 3 (one large, two small), each a box rotated 10-25 degrees with a moss cap cube on top and 30 percent buried in soil. Add dark-grey and warm-grey variants.
9. Give every structure a footing and finished sides: a stone plinth one step wider than the object, a moss cap, and back/side faces that match the front. Remove or add fascia to any unadorned slab (the dark west slab, the camp arch).
10. Rebuild the camp arch as roots: 3 brown cylinders 2-3 studs thick, curved by chaining angled segments, with hanging leaf cubes and moss caps; add a lantern on a chain.
11. Crash site: a dirt furrow 6 studs wide trailing behind the hull, scattered rubble cubes, scorched dark-grey patches, a bent wing lying separately, and smoke. Dent the hull with 2 darker panels.
12. Break the paths: path edges get irregular dirt tiles, stepping stones, and wooden edging cubes; no straight 20-stud ribbons. Lake stone steps get moss and uneven lengths.

## 4. Verdict per owner complaint

- Repetitive horizontal cliff layers: not fixed (colour improved, structure identical).
- Flat walls: not fixed (west and falls_close are worse).
- Oversaturated grass: partly (lake darker, camp/handover still lime).
- Uniform trees: partly (camp tree and one lake mushroom varied, but the dark slab recipe dominates).
- Unnatural terrain transitions: not fixed (hard slab edges, 1-block lip repeated).
- Pink cubes on sticks: not fixed (handover still shows cubes on stalks).
- Waterfall not a destination: not fixed.
- Structures without support, depth, finished sides: not fixed (arch, slab, lamp).
- Isolated decorations instead of a system: partly (handover camp reads as a place; elsewhere nothing connects).
