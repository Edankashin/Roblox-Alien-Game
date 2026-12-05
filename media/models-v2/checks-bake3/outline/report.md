# Outline check, bake3 (script: outline.py, data: results.json, overlays: <Id>_outline.jpg)
Overlay: red = target only, blue = model only, grey = shared. IoU after best scale/offset. Note: ground rings/lines in the model render (Shimmerlynx, Gloomoth) were stripped; target soft shadows (Gloomoth) still count as red. Model views are hero-tilted vs target in a few cases, so hero IoU is the least reliable.

## Otis - NEAR (front .84, right .86, back .87, left .87, hero .85)
1. Front/hero: antenna on the right of the helmet is missing or detached (board has a tall antenna with cube tip at right; model has it centred on top instead, blue block top-centre). Back view has the antenna on the board at centre; model matches there.
2. Right/left/back: lower tentacles are splayed wider/lower; board tentacles hang tight under the body with curls tucked in, model has blue bulges at outer tentacle tips and red gaps between inner tentacles (tentacles fused or thicker, gaps between them filled/absent).
3. Front: outer tentacle curls tighter and shorter; red hooks inside curl show the board curl opens outward more.
4. Helmet bubble slightly smaller than board on the side views (red rim at upper left of right view). Ragged, shattered edge speckle on helmet/gold backpack. No big holes.

## Sparkfox - FAIL (front .84, right .82, back .64, left .81, hero .76)
1. Back view: the big flame tail on the board's right is largely missing (red 22% of figure); model tail is smaller/pushed to the side and flat. Front view shows same: tail behind right leg short (red at lower right).
2. Hero: board's left ear folds out sideways (big red wedge at left); model has an upright extra ear instead (blue spike top-left). Tail curl at right is also shifted.
3. Side views: ears lean back more on the board (red along ear back edge); model ears too upright and wide. Legs/feet: gap between legs on the board is a clear cut-out, model has holes/ragged speckles between the hind legs (back view white specks in the legs, front view blue fill between front legs).

## Wisplet - NEAR (front .81, right .79, back .77, left .79, hero .78)
1. Body core and handle match well. The wisp wisps (side smoke curls and bottom tail) are different: board has clean curved smoke trails, model has scattered detached fragments (blue islands at the sides and below the lantern) - broken and floating.
2. Hero: lower-left curl of smoke (red) missing in the model; model has blue bits on the opposite side.
3. Right/left: handle and top finial slightly thinner than board, and the lower tail is shorter/blobby.
4. Lantern body slightly wider in the middle (blue band along the sides in all views).

## Shimmerlynx - FAIL (front .75, right .77, back .82, left .77, hero .84)
1. Front view: crystal ruff is narrower. Board's left crystals fan out wide (large red wedges at left and bottom corners); model ruff is rounder and smaller, and the whole figure reads smaller on the sheet (model is about 80% of board size, so body is also smaller).
2. Legs/paws: in front/back the board has the broad paw block; model has red between the legs (missing chest fluff/belly mass below the ruff) and shorter, thinner legs; right/left show red under the belly (belly lower on the board) and blue at paw edges.
3. Right/left: crystal fan at the back of the head is lower and flatter on the board, taller on the model; tail curl on the board is thicker and its tip curls bigger (red along the outside of the curl).
4. Model render has a dark ground line/plane under every view (artifact, removed from the numbers).

## Gloomoth - FAIL (front .81, right .65, back .82, left .68, hero .71)
1. Right/left: board shows a large upright wing seen from the side (red 17% strip along the back); model's wing is missing from the side silhouette, so the wing is too thin/flat or turned (wing plane not facing the right way). This is the biggest single fault.
2. Hero: both antennae (feathery plumes) are missing/much smaller in the 3/4 view (big red plume shapes top), and the body's lower back/tail fluff (red wedge under the body) is missing.
3. Back view: the space between the antennae and head crown is filled on the board (red), model has gap; front view the dangling crystal charms are in different positions/lengths (red and blue pairs along the lower wing edge).
4. Model has a ground ring below the feet and a hanging stray; target soft shadow adds red in hero.

## Radish - FAIL (front .72, right .72, back .75, left .72, hero .77)
1. Front view: board has a big purple orb and chain at lower-left and a swinging chain at left plus another orb at right; model has small orbs hanging at both sides at shoulder height instead (red block lower-left is the missing big orb on a stick). Orb/chain placements differ in every view.
2. Right/left: the golden sun disc behind the radish is thicker and taller on the board (red along its inner edge); model sun is a thin plate and narrower, and the leaf crown is shorter.
3. Front/back: sun rays spikes are shorter than the board; top spike and side horizontal rays differ (red spikes top, blue ray stubs at sides).
4. Roots at the base: board has long curling feet roots splayed (red/blue mix at bottom); model feet are thinner and different. Shattered/torn texture at the radish bulb in hero view, small holes in side views.
