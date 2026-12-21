# Frostfang model method study (Round 8, lane B)

Benchmark: Frostfang (Tundra). Reference `media/alien-production-v4/aliens/Tundra/` (`approved_source.png`, `candidate_board.png`). All numbers below were measured with local tools (Python, numpy, Pillow, scipy, Blender). No paid service, upload or reviewer was used. No model was adopted; the export folders are untouched.

Evidence: `media/models-v3/Frostfang/r8_method/` (matched sheets `Frostfang_methods_sheet.png` and `Frostfang_methods_components.png`, `iou_table.json`, one GLB and atlas per method). Code: `tools/voxel/method/` (`ref_masks.py`, `render_views.py`, `iou.py`, `landmarks.py`, `streak.py`, `hullcore.py`, `threeq.py`, `comp.py`, `run_b.py`, `run_b3.py`, `run_cd.py`, `export2.py`, `sheet.py`, `rv.sh`). Working files are in the session scratchpad `r8method/`.

## 0. Why 80 passes and 95 is the target

The review rubric (`rescore8/RUBRIC.md`) bands a total of 80 or more as PASS, 60 to 79 as FIX, under 60 as REDO. That is a gate for "good enough to keep working on and to show", i.e. preliminary acceptance. The V5 contract target is 95 for production quality. The two were never the same bar; the r7 blind scores (64 to 74 middle score) are below even the preliminary gate. I did not find a written reason for choosing 80 beyond the rubric text.

## 1. Diagnosis

### 1.1 What the board actually shows (the reference is weaker than its label)

The "ORTHOGRAPHIC VIEWS (VERIFIED)" panel is an illustration, not a measured turnaround. Each figure is only 130 to 230 px wide; at 48 cubes tall that is about 3 px per cube, so an eye (6 px) is two cubes at best.

Figure extents (px, after segmenting each view, ground shadow removed):

| View | width | height or depth | ratio |
|---|---|---|---|
| front | 128 | 155 | w/h 0.826 |
| back | 120 | 156 | w/h 0.774 |
| right | 207 | 144 | l/h 1.438 |
| left | 208 | 145 | l/h 1.434 |
| top | 119 | 163 | w/d 0.735 |
| bottom | 125 | 206 | l/w 1.648 |

Internal contradictions (these cap what any method can reach):
- Crest height is 155 to 156 px in front and back but 144 to 145 px in both sides: 8 percent apart. The figures are separately scaled.
- Self-consistency after fitting each view to its own bounding box: front vs mirrored back IoU 0.955, right vs mirrored left 0.947, top vs bottom 0.82 (the top figure is 163 px deep, the bottom 206 px: the top view hides the tail under the mane).
- The 3/4 figures are drawn in perspective with no camera. I fitted an orthographic camera to the hull (azimuth 40, elevation 10 for 3/4 front; 70, 15 for 3/4 back; fit IoU 0.86 and 0.90). Every 3/4 number below uses these fitted cameras and is flattering.
- Hidden surfaces (underside, top of the mane, rear of the legs) have no colour data in any view.

I therefore do not claim side or back accuracy beyond what these small figures show. A side or back IoU is accuracy against the board's drawing, not against a truth.

### 1.2 Proportion error (calibration)

Studs, each model scaled to height 3.0.

| Model | W | L | W/H | L/H | error vs board W/H (0.83 front, 0.82 top) | error vs board L/H (1.437) |
|---|---|---|---|---|---|---|
| board | | | 0.83 | 1.437 | | |
| previous export | 1.882 | 4.235 | 0.627 | 1.412 | **-24 percent** | -2 percent |
| r7 candidate | 2.233 | 4.186 | 0.744 | 1.395 | **-10 percent** | -3 percent |

Both are too narrow. Width is the cause of "thin" in the front, back and top views.

### 1.3 Silhouette IoU against the board (uniform scale to the view's key dimension, centred; `iou.py`)

\* 3/4 columns use the fitted cameras above and no stronger claim.

| Model | Tris | front | left | right | back | top | bottom | mean of 6 | 3/4 front* | 3/4 back* |
|---|---|---|---|---|---|---|---|---|---|---|
| Previous (adopted export) | 3,390 | 0.68 | 0.81 | 0.82 | 0.72 | 0.67 | 0.77 | **0.74** | 0.76 | 0.82 |
| Current (r7 hand build) | 3,154 | 0.75 | 0.67 | 0.68 | 0.76 | 0.72 | 0.80 | **0.73** | 0.78 | 0.74 |
| (b) calibrated hull | 1,692 | 0.96 | 0.96 | 0.96 | 0.92 | 0.80 | 0.92 | **0.92** | 0.80 | 0.85 |
| (b+) hull + 3/4 carve | 6,106 | 0.96 | 0.95 | 0.95 | 0.92 | 0.80 | 0.92 | **0.92** | 0.85 | 0.89 |
| (c) components | 3,952 | 0.74 | 0.73 | 0.73 | 0.74 | 0.63 | 0.79 | **0.73** | 0.76 | 0.75 |
| (d) hybrid | 3,910 | 0.92 | 0.80 | 0.80 | 0.86 | 0.80 | 0.86 | **0.84** | 0.78 | 0.77 |

Finding: the r7 hand build is worse on both sides (0.67 and 0.68) than the old adopted export (0.81 and 0.82). The hand rebuild bought a better face and cleaner colour and paid for it in side mass: the mane became separate thin spikes, where the board draws a dense wedge of overlapping crystals from brow to rump. That is the "thin side view". LESSONS already warned that IoU "passes early and says nothing about look"; it is used here as a floor, not a bar.

### 1.4 Facial landmarks (front view, fractions of figure height from the floor / of figure width; `landmarks.py`)

| Landmark | board | r7 candidate | previous export | (d) hybrid |
|---|---|---|---|---|
| eye height | 0.575 | **0.495** (8 points low) | about 0.56 | 0.56 |
| eye spacing | 0.27 of width | **0.31** | not separable (speckle) | 0.24 |
| eye size (area / height squared) | 0.0025 | **0.0056** (2.2 times too big) | n/a | 0.0010 |
| nose height | 0.523 | **0.419** (10 points low) | 0.49 | 0.522 |
| fang tip height | 0.19 | **0.143** | 0.19 | not detectable (cream fangs lost, see 3) |
| fang spacing | 0.18 of width | **0.32** (1.8 times too far apart) | 0.29 | n/a |

So r7's face reads as friendly but is a different face: eyes and nose low and big, tusks splayed. These are hand-placed numbers; nothing in the r7 build measured them.

### 1.5 Where the streaks and noise come from

- Old pipeline (hullpaint, `media/models-v2` and `hand/<alien>/grid.npz` at commit 1fcb9650): of the exposed faces, 66 percent of side faces but only 34.5 percent of back and 37 percent of front faces carry a colour taken from a board view; the rest fall back to the cube's colour, painted from the front cell of that (column, row) and held through the whole depth. 34 percent of side faces and 65 percent of back faces are therefore front colour spread backwards: horizontal streaks.
- `deepen.py` is not a cause for Frostfang: `deepen.json` has entries for 7 aliens (Atlas, Wisplet, Radish, Snailbyte, Capybubble, Otis, Drippo) and none for Frostfang. `sidefill.py` is adopted for Frostfang already (median of nearby verified faces). I could not detect streaks on the adopted export with a horizontal/vertical gradient ratio (right view 0.97, board 0.90), so for Frostfang the old export's faults are shape (front width -24 percent, front IoU 0.68, two-slab body) more than streaks.
- Hand builds (r7): the grid has no per-face colour map at all (0 percent of faces verified from any view). Colour is chosen by hand per 2x2x2 block, and `B()` alternates every block by a 10 percent shade (a checker). That checker is uncorrelated with the board's structure and is what reads as "noisy". Measured contrast is not higher than the board's (front gradient 7.5 against 15.2), so the complaint is the pattern, not the amplitude; the numbers cannot prove this and the reviewers' word is the evidence.
- Hull method, first try: colouring each face by its own axis normal gave banding on every stair step of a slope in 3/4 views (step tops took top-view colour, step fronts front-view colour). Choosing the view by the smoothed surface normal (blurred occupancy gradient) fixed most of it (`paint2` in `hullcore.py`). This is the same cause as the 3/4 banding in the 2026-12-05 vault log ("FTH", "STAIR").

### 1.6 Earlier visual-hull and multi-view attempts (media/models-v2, vault log 2026-12-04 to 06)

Hunyuan3D multi-view shape from the board's four straight figures, carved into cubes (`hull_hy3` to `hy5`, `multi3`, `bake4`), reached outline agreement 1.00 / 0.99 / 0.98 / 0.97 on Frostfang (front, right, back, left) but 62,000 to 69,000 triangles (`hull_hy5` 68,844), a review score of 83 with "three_quarter_matches: false", and the log's second stop report: straight views match, the 3/4 and top views do not "because the boards give no drawing of those surfaces", no free textured 3D-consistent colour source, median 50,000 triangles. They were dropped for weight and for the 3/4, not for the straight views. The calibrated hull here reaches the same straight-view agreement in 1,692 triangles, but meets the same 3/4 wall.

## 2. The methods (same budget: 4,000 triangles, cube style, same board)

Common frame (`hullcore.py`): 48 cubes tall, 69 long, 40 wide (the measured ratios), each board view cropped to its figure and stretched to that frame (an explicit assumption that resolves the 8 percent crest disagreement). Export through `export2.py` (a copy of `hand/export.py` without deepen and sidefill; faces merged by shape, one texel per cube face).

(a) Baseline: r7 hand build and, for the previous model, the adopted export. Unchanged.

(b) Calibrated visual hull (`run_b.py`). Occupancy is the intersection of the side silhouette (right and flipped left averaged), the front silhouette (front and mirrored back averaged) and the plan silhouette (bottom view). Each exposed face takes colour from the board view that sees it most squarely along the smoothed normal and can see it (not occluded in that view); faces no view sees take the median of their nearest painted faces of the same direction. Nothing is carried through depth. 1,692 triangles, one body part.
- Result: straight views 0.92 to 0.96, bottom 0.92, top 0.80, proportions equal to the board (W/H 0.833, L/H 1.437).
- Weakness: a hull cannot carve a concavity. The legs fuse into the belly, the mane is one dense solid and, from 3/4, the model is a rounded block (see the 3/4 columns). Adding the two 3/4 figures as extra carving views (b+, `run_b3.py`) lifted the fitted 3/4 IoU to 0.85 and 0.89 but changed the voxel count by only 5 percent and tripled the triangles (6,106, over budget), so it is not worth it.
- The face is mush: at 3 px per cube the eyes, nose and tusks of the board average into pale blocks.

(c) Independent components (`comp.py`, `run_cd.py c`). Head (skull, snout, jaw ruff, ears), two fangs, torso, four identical legs (foot pads and centres read from the bottom view: pad about 9 by 9.6 cubes at x = 20 plus or minus 10.4, y = 16 and 48), tail block, and 10 mane rows (tip heights from the side silhouette's top contour, widths from the front view). Each is its own volume and its own rig part (head, legFR/FL/BR/BL, tailR, body). Colours sampled from the board as in (b). 3,952 triangles.
- Result: good 3D structure (separate legs, tail, head; correct belly gap) but silhouette IoU no better than the baseline (0.73), because parametric shapes drift from the silhouette and the mane shards are thinner than the board's mass. I tuned shard width, rows and head roundness to meet the budget, not to the IoU; further tuning of the shapes would raise IoU but is exactly the incremental hand loop the owner wants to stop.

(d) Hybrid (`run_cd.py d` with `HULLMANE=1 ROWSTEP=10`). Rounded visual hull (cross-section rounded by a superellipse over the side silhouette's height) for the torso and the dense mane wedge between the head and the tail, measured components for head, fangs, ears, four legs, tail and a few mane shards. 3,910 triangles, 7 rig parts.
- Result: mean 0.84, front 0.92, back 0.86, top 0.80; sides 0.80 (the component head and the rounded cross-section cost 0.15 against the pure hull). This is the best balance of structure, rigging and silhouette.
- Weakness shared with (b): muddy face and a block-like 3/4.

## 3. My eye on the sheets (not a blind review)

- By measured shape the hull wins clearly in the straight views, and (d) is second. By eye, in the straight views (b) and (d) read as the board's creature at the right width, which neither the export nor r7 does.
- By eye the r7 candidate still has the best face: eyes, brow and tusks are legible, the others are not. The hull and hybrid heads are the weakest part of every new method (see `Frostfang_methods_components.png`, head columns): the board's face is only about 60 by 50 px.
- The 3/4 look of (b) is a loaf and (c) and (d) look more like a stocky quadruped, but none of them reaches the board's 3/4 figure: the board's mane is glossy translucent crystals with soft shading, ours are flat-shaded nearest-sampled cubes.
- Therefore no method clearly wins on both numbers and eye. I did not apply a method to Otis (the instruction was to do so only if a method clearly wins; helmet dome and curled tentacles are also the cases a silhouette hull cannot do).
- Not done: independent blind review, in-game and VFX-off screenshots (Studio belongs to the coordinator), Otis.

## 4. Recommendation

1. Stop incremental hand rebuilds of whole aliens. Measure first (`ref_masks.py`, `iou.py`) and put IoU and landmark fractions in every candidate's `stats.json`, as LESSONS already asked.
2. Use a calibrated hull for volume (body, mane, tail, legs) because it is deterministic and reaches 0.92 to 0.96 on the straight views in under 2,000 triangles, then spend the remaining budget on what the hull cannot do. For Frostfang: take (d) as the base for the body, and rebuild the head as its own part at twice the grid resolution with the measured landmarks (eyes at 0.575 of height and 0.27 of width apart, nose 0.523, fang tips 0.19, spacing 0.18), the face as hand-drawn sprites, and the tusks as the board draws them.
3. In the r7 build, widen to W/H 0.82 and replace the separate mane spikes by a dense wedge; move eyes, nose and tusks to the measured landmarks; replace `B()` block checker tone by colour read from the board. Expect the side IoU to return from 0.67 to about 0.8.
4. Colour by the view that sees a face squarely along the smoothed normal (`paint2`), never by carrying a front cell through depth, and choose the view per face, not per cube.
5. Do not repeat generator-based multi-view (Hunyuan route): 69,000 triangles and the same 3/4 failure.

## 5. What a 95 would need that cubes and these references cannot give

- A consistent reference. The board contradicts itself (crest 8 percent, top vs bottom 0.82) and gives one 3/4 view in perspective per side. A 95 judged against the hero figure needs true orthographic turnarounds from one model, or a 3D source.
- Resolution of the reference. About 3 px per cube means the face, tusks, emblem and crystal facets are guessed, not read. A reviewer comparing the hero image will see exactly those.
- Surface qualities. The hero shows translucent faceted crystal with gradient and sheen; a nearest-sampled cube atlas has flat colour per face. Cubes and a 4,000 triangle cap can show the mass and the palette, not the material.
- Budget. The board's specification asks for "premium dense voxel detail, intricate like Zapfinch". Our best generator route that carried that detail was 62,000 to 69,000 triangles and still scored 83.
- Hidden surfaces. Underside, rear of the mane and the inside of the legs have no colour data in any view; they are filled from neighbours, not read.

Honest ceiling: with these inputs I expect a well-built candidate to reach the high 70s to mid 80s from the front and side views and to stay lower from 3/4. A 95 is not reachable by method alone.

## 6. Reproduce

```
python3 -I tools/voxel/method/ref_masks.py                         # board masks (scratch folder)
/Applications/Blender.app/Contents/MacOS/Blender -b --python tools/voxel/method/render_views.py -- <glb> <outdir> <prefix>
python3 -I tools/voxel/method/iou.py <renders> <prefix>
python3 -I tools/voxel/method/run_b.py <outdir>                    # (b)
python3 -I tools/voxel/method/run_cd.py c <outdir>                 # (c)
ROWSTEP=10 HULLMANE=1 python3 -I tools/voxel/method/run_cd.py d <outdir>   # (d)
python3 -I tools/voxel/method/sheet.py <outdir> "label|prefix|tris" ...
```
Environment variable `R8` points at the scratch folder that holds `refmask_*.npy`.

## Addendum: method (e), hull plus hand head (2026-12-20, later)
- Built by `tools/voxel/method/run_e.py`. The (b) hull body sits on a 2x grid and the head is its own `head` part, re-carved at 2x. The hand-placed parts sit at the measured landmarks: eyes, brows, nose, muzzle, two tusks, ears lined with pink, and a ruff.
- Mean IoU over six views is 0.917, against (b)'s 0.919. The three-quarter views score 0.81 front and 0.85 back. 3,550 triangles.
- A fresh blind V5 reviewer, who saw no earlier scores, gave (b) 62 and (e) 74.
  - The most-wrong part is still the tusks: short and splayed, where the board has long thin ivory sabres.
  - The three-quarter head still reads as a box.
- Next: two long thin curved ivory prongs from the muzzle corners, about one head-height long with a clear gap between them (reviewer's estimate +6 to +8 points), then round off the head's corners in the three-quarter view.
- Sheets: `media/models-v3/Frostfang/r8_method/Frostfang_methods_sheet_e.png` and `Frostfang_head_closeup_e.png`.

## Addendum 2: method (f) rejected; strategy change (Round 9)
- (f) changed the tusks (long, tapered, curved), added brow overhang, eye sockets and stepped cheeks, and rounded the head corners. IoU stayed the same (mean 0.9165), at 3,768 triangles.
- Blind V5 review on the same sheet: **(e) 74, (f) 67.**
  - (f)'s tusks run past the chin and hang as ragged strips at the three-quarter view.
  - The face picks up noise.
  - Both methods still fail the three-quarter check: the head reads as a box with pasted-on details.
- The "seam and banding" in (e)'s renders came from Blender's sun shadows, not the model. Sheets now render with flat light (`NOSHADOW=1`).
- Diagnosis: the stall is structural. A visual hull carved from the six straight views keeps every corner that none of those views sees, so the three-quarter head stays a cube however the features are painted on. Adding features to the front does not fix it.
- Next strategy, (g):
  - Carve the head volume also from the board's three-quarter front and back silhouettes; method b3's three-quarter carve does this.
  - Model the muzzle and cheeks as their own rounded volume, protruding in front of the eye plane, with a cream chin ruff, and raised pointed ear prisms.
  - Keep (e)'s face features, with tusks between (e)'s and (f)'s length (about 0.6 of a head height) and clean edges.
  - Same IoU and triangle gates.

## Addendum 3: method (g) rejected; the silhouette family has stalled (Round 9)
- (g) adds a head carve from the board's three-quarter front and back silhouettes (b3's cameras), a recessed forehead and cheeks, taller ears, tusks at 0.6 of a head height and a small cream ruff.
  - Mean IoU 0.9167; three-quarter front 0.816 and three-quarter back 0.861 (both up 0.009 on e). 3,694 triangles.
  - The carve removes little: the head's corners already lie inside the fitted three-quarter outline, and the excess is the mane spikes.
- Blind V5 review, (e) against (g) on one sheet: **(e) 76, (g) 72.** The carve leaves seams and stray cubes, and the tusks are skinny and broken.
- Scores so far: (b) 62 to 66, (e) 74 and 76, (f) 67, (g) 72. Three strategies inside the silhouette-carving family have topped out around 75. The reviewers name the same failure every time: the three-quarter head is a box with a face on it, because the volume between the views is never modelled.
- **Decision (coordinator, Round 9):**
  - Stop iterating this family, as the directive requires.
  - (e) stays the best Frostfang candidate.
  - Do not apply the method to Otis, since it is not validated at 95.
- **Next strategy (h), not started:** sculpt the head as a smooth 3D volume, then voxelize it, instead of carving it from silhouettes.
  - Build the volume in Blender from primitives: a skull ellipsoid, a muzzle capsule, cheek spheres, tusk curves and ear cones, sized at the measured landmarks.
  - Voxelize it at 2x.
  - Colour it per face from the board.
  - Keep (b)'s body.
  - This models the volume the silhouettes cannot see.
  - It costs about one Blender session per species, so it applies only to the heroes that need it.

## Addendum 4: method (h) rejected; is the triangle budget the limit? (Round 9)
- (h) was built without Blender: numpy implicit primitives, with the skull, muzzle and wedge at 1x (hull grid). Only the ears, tusks and features are at 2x, because a 2x skull alone cost about 4,700 triangles. Cheek spheres and brow ridges were dropped for the budget.
  - Mean IoU 0.9125, three-quarter front 0.815, 3,198 triangles.
- Blind V5 review: **(e) 78, (h) 66.** The eyes are lost, the face smears, and the three-quarter view shows streaks.
- Running tally for (e): 74, 76, 78 across three independent reviewers. It is the best Frostfang candidate.
- Finding: the exporter already merges faces by shape (export2 `shape_quads`), so a rounded 2x head costs triangles by nature, since every curve step is another face. Both hand rounding (f) and the sculpt (h) were cut back to fit 4,000. The budget may be the binding constraint, not the method.
- Next experiment (i): (e)'s face features and paint on a full 2x sculpted head (skull, muzzle, cheeks, brows, chin ruff, ears and thick forward tusks), with the budget raised to 6,000 for this one test. If (i) scores clearly above (e), the owner decides whether hero species may exceed 4,000 (Roblox meshes allow far more; the cost is memory per spawn). If it doesn't, the budget isn't the problem and the board references are the ceiling.

## Addendum 5: (i) rejected; the budget is not the limit; Frostfang stops here (Round 9)
- (i): (e)'s face on a full 2x sculpted head, with a 6,000 cap for this test. 5,604 triangles; mean IoU 0.9115; the right view is 0.011 below (e), just over the 0.010 gate.
- Blind V5 review: **(e) 74, (i) 66.** The side and three-quarter muzzle smear to cream, the tusks are malformed side-on, and the eyes and brows are lost away from the front.
- **Conclusion:** 40% more triangles did not help, so the budget is not what holds the head back. Across eight builds and six blind reviewers, (e) stays best at 74 to 78. Every reviewer names the three-quarter head.
- **Decision (coordinator, Round 9):** stop Frostfang iterations, per the directive's "not unlimited iterations".
  - (e) is the Frostfang candidate for the dev override.
  - The 95 target is not reachable from these inputs. The ceiling is the input: the board's orthographic views disagree with each other by about 3 px per cube, and they show no three-quarter head in detail.
  - Paths to 95, each an owner decision:
    1. Better references: one clean three-quarter head turnaround per hero (front, three-quarter, side) that agree with each other.
    2. A hand sculpt by an artist (Blockbench or Blender), with the pipeline only colouring and exporting.
    3. Accept about 78 for dev and keep (e).
  - Otis stays blocked until one of these is chosen, since none of the eight methods transfers at 95.
