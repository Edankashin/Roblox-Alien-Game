# Lessons

Reusable recipes and failed approaches. Add a dated line when something is learned; do not delete failures.

## Models (2026-12-07)
- **Board block size.** The boards draw detail at half the size of the big blocks. A model built at the big-block size looks out of focus beside the board. Use `pitch.py` and build at twice its row count (Pebblet 62 rows, not 31).
- **Best route so far:** `hullpaint.py`. Shape from the front and right outlines row by row, colour from the board cell each surface cube faces, a short hand recipe for what sticks out and for single cells. Minutes per iteration, no agent cost. Pebblet reached "decently accurate" (owner) in seven iterations.
- **Where it fails:** thin or fanned parts (Moop's leaves, Zapfinch's fan and wings) and boxy bodies (rings appear; raise `ROUND`). Opaque near-white pixels under a figure are read as cubes.
- **Whole-alien Sonnet workers** build too fine or too coarse and stop early. Not at the bar on Moop or Zapfinch.
- **One Sonnet builder per part, in parallel, with checkers** (two pilots, 9.2 million tokens): every part present and placed, but rounds made the model worse; builders overwrite each other.
- **The same with a score gate, one builder at a time** (two runs, 4.2 million tokens): never gets worse and the four side views converge, but it stops at "the same creature, crude face". Checkers list real defects; builders cannot close them.
- **A score that sees only four side views** leaves the shape from an angle unguarded. Add the hero picture, and weight the face.
- **Silhouette IoU passes early** and says nothing about look. Never treat it as the bar.
- **Opus on Zapfinch by hand** (20 rounds): right masses, wrong look. Intricate aliens need a different approach from hand-placed cubes.
- **Cost:** a 62-row Pebblet is 71,000 cubes and about 9,700 faces, four times the 31-row version. Budget before import.

## Studio
- An alien off screen is not animated; point the camera at it before judging motion.
- Frame probes in Studio on this Mac read about 15 fps with Blender open, flags on or off. Not a performance number.

## 2026-12-08 generator lessons
- One colour a cube is the cause of speckle and stripes on stepped surfaces. Colour belongs to the face: a side face shows the board cell of the view it faces. After that the straight-on views repeat the board cell for cell.
- Top and bottom faces have no view. Do not give them the cube's side colour (it smears into streaks); use the median of the nearest side faces.
- Front width times side depth is right only for a creature that is one round body. A creature made of parts (legs, tail, wings, horns) needs each part's width given by hand (VOLUMES, SHAPES); the outlines then carve the exact form. Twiglet went from a slab to a creature with nine volumes and one shape.
- Triangle count is a property of the shape once colour lives in a texture: 700 to 4,100 triangles for the models so far, against 13,000 as coloured quads.
- A model can be seen in Studio without any upload: EditableMesh and EditableImage built from a localhost payload.
- A shell wait loop that greps for a script name matches itself; wait on a file or a pid instead.
- A headless Blender render left across a Mac sleep hung for seven hours; use `caffeinate -i` for batches and a time limit a render.
- Two Blender batches at once make each three to five times slower on this Mac.


## Benchmark record: three model routes (T-MODEL-007)
Four aliens, three routes. Only numbers already written down are used. "not recorded" means nobody wrote it down; nothing is estimated.

Routes: **Gen** = 3D generator, then cubes (`media/models-v2/<Alien>/`: multi3, hull_*, bake4, cube logs). **Hand** = hand-placed cubes (`tools/voxel/hand/zapfinch_hand.py`, `bob.py`, `moop_hand.py`, `kit.py`, and the Sonnet pipeline for Pebblet). **Hull** = hullpaint recipes (`tools/voxel/hand/<alien>/recipe.py`, exports in `media/models-v3/<Alien>/export/`).

Source key. L02, L03, L04, L05, L07, L08, L09 = `docs/vault/08-log/2026-12-0N.md`. R1, R2, R3 = `docs/production/reviews/2026-12-08_models_independent.md`, `..._independent_2.md`, `2026-12-09_models_independent_3.md`. AB = `docs/production/reviews/2026-12-09_blind_ab_result.json` with `..._key.json`. V2 = `media/models-v2/<Alien>/<folder>/stats.json` or `cube.log`. EX = `media/models-v3/<Alien>/export/stats.json`. BC = `media/models-v2/best_cubes.json`. RV = `media/models-v2/review-<folder>/scores_all.json`. LS = this file, section "Models".

"Outline" is the outline number as recorded: IoU from `score.py` or the pilot's own overlap, or the fitter's `outline_agreement` (front, right, back, left) for Gen. They are not the same measure. The Gen reviewer score is the 12-05 panel (rubric, by eye, six-view sheets). The Hull and Hand reviewer scores are the independent reviews. The two panels do not agree on one scale (Zapfinch Gen 85, Hull 44 to 65), so do not compare a Gen score with a Hull score.

| Alien | Route | Outline | Triangles or faces | Rounds or attempts | Reviewer score | Outcome | Sources |
|---|---|---|---|---|---|---|---|
| Zapfinch | Gen | IoU 0.818 (round 7, voxelized mesh); silhouette 0.964 (13-round lead run); `outline_agreement` 1.00 / 0.977 / 0.979 / 0.973 (hull_hy5) | 26,012 tris (round 7); 48,174 tris (hull_hy5, best build) | Rounds 7 to 16 folders; 13 lead rounds; 5 builders and 3 checkers, 4 rounds in the pilot; 8 rubric reviews | 85 (hull_hy5, 12-05 panel) | Round 7 "not good enough to copy to the other 45", flat colour, no ring motifs. Later hull_hy5 scored best in the 12-05 panel but over any phone budget | L02, L03, V2 hull_hy5, BC, RV hy5 |
| Zapfinch | Hand | Overlap 0.80 to 0.86 a view (o20) | about 6,600 faces (o20) | 20 Opus rounds (o20); 4 Sonnet rounds before that | not recorded | Rejected: right masses, wrong look; fan is one mass, side views dark, "not close" | L07 lines for Zapfinch, LS |
| Zapfinch | Hull | not recorded | 2,572 tris (EX); 8,310 quads at P6 | P1 to P7 sheets on disk; 3 front attempts stopped at P6 | 44, 51, 65 (R1, R2, R3). Blind A/B old vs new: same | Kept, weakest of the four. 65 is a FIX, not a pass. Noisy speckle, stick legs, clumped fan | EX, L08, R1, R2, R3, AB |
| Bob | Gen | `bake4` mean overlap 0.89; `outline_agreement` 1.00 / 0.992 / 0.991 / 0.935 (hull_hy4) | 46,782 tris (hull_hy4, best build) | 8 rubric reviews; hull_hy3L, hy4, hy5 re-runs | 84 (hull_hy4); 12-05 earlier hard fails (antennae lost) | Best build kept as base only. Antennae lost in earlier rounds | L04, V2 hull_hy4, BC, RV hy4 |
| Bob | Hand | not recorded | about 1.7k merged faces, 10k cubes (r7) | 7 rounds, about 40 minutes (r1 to r7) | not recorded | Not approved. Coherent from 3/4 and top. Beak shape, eye and antennae off | L07 |
| Bob | Hull | not recorded | 3,502 tris (EX) | P1, P2 and A1, A2 sheets on disk; one fix round in round 3 | 78, 78, 77 (R1, R2, R3). Blind A/B old vs new: new slightly closer | Kept. FIX band. Streaked dome and eye white breaking up | EX, R1, R2, R3, AB |
| Moop | Gen | `outline_agreement` 1.00 / 1.00 / 0.985 / 0.981 (hull_hy4) | 35,116 tris (hull_hy4, best build) | 8 rubric reviews; hull_hy3L, hy4, hy5 re-runs | 92 (hull_hy4); 89 (hy3L) | Best 12-05 panel score of the four, but 35k triangles | V2 hull_hy4, BC, RV hy4, L05 |
| Moop | Hand | not recorded | not recorded | 8 Sonnet rounds | not recorded | Not close: built finer than the board's cube size, "clean cubes but not close" | L07 |
| Moop | Hull | not recorded | 2,534 tris (EX); 4,707 quads at P7 | P1 to P8 sheets on disk | 83, 79, 77 (R1, R2, R3). Blind A/B old vs new: old closer (slight) | Kept (the old recipe was restored after the blind check). FIX band. Noisy top, leaf is two slabs | EX, L08, L09, R1, R2, R3, AB |
| Pebblet | Gen | `bake4` mean overlap 0.92; `outline_agreement` 1.00 / 0.996 / 0.990 / 0.961 (hull_hy3) | 37,406 tris (hull_hy3, best build) | 8 rubric reviews | 91 (hull_hy3); 79 with a hard fail earlier (cubes1) | Recognisable, but 37k triangles | L04, V2 hull_hy3, BC, RV hy3 and cubes1 |
| Pebblet | Hand | Pilot 3 IoU 0.98 / 0.93 / 0.97 / 0.93 (front, right, back, left) | not recorded | 4 pipeline runs, 91 + 67 + 49 + 35 Sonnet agents, 13.4 million tokens | not recorded | Rejected: "never at the bar". Boxy body, slab of moss, crude face | L07 |
| Pebblet | Hull | IoU 1.00 / 0.92 / 0.95 / 0.93 (H5) | 3,474 tris (EX); 2,723 quads at H4 | 7 iterations (LS); H1 to H12 named in the logs | 82, 86, 84 (R1, R2, R3). Blind A/B old vs new: same | Kept. The only PASS of the four, in all three reviews. Pilot for the route | EX, L07, LS, R1, R2, R3, AB |

Triangle counts in EX are the live numbers. `2026-12-09_geometry_check.md` lists Bob 3,474 and Pebblet 3,480 from an earlier export of the same files; Zapfinch 2,260 and Moop 2,268 differ the same way. The log of 12-09 gives Pebblet 3,480 after the trim. Where two files disagree the EX file is used above.

### Lessons the numbers support
- **Hullpaint won on all four aliens on cost and on size.** 2,534 to 3,502 triangles against 35,116 to 48,174 for Gen. Hand runs cost 7 to 20 rounds or, for Pebblet, 13.4 million tokens; a Hull iteration took minutes and no agents.
- **Hullpaint won on look only where the creature is simple.** Pebblet passed all three reviews (82, 86, 84). Bob and Moop stayed at 77 to 83, in the FIX band. Zapfinch went 44, 51, 65 and is the one clear weak spot.
- **A high outline number said little.** Pebblet Hand reached IoU 0.98 front and was rejected. Gen shapes agree with the outline at 0.96 to 1.00 on almost every view, yet the Gen look needed 35k to 48k triangles and still had no ring motifs on Zapfinch. Outline is a gate, not a bar.
- **Scores from different panels do not line up.** The 12-05 Gen panel gave Zapfinch 85 and Moop 92. The independent reviews gave Zapfinch 44 to 65 and Moop 77 to 83. Judge a route only inside one panel, and use the blind A/B to keep or revert a change (Moop reverted, Bob kept, Zapfinch and Pebblet unchanged).
- **Records are thin where they matter.** 11 cells in the table say "not recorded", most of them for Hull outline numbers on Bob, Moop and Zapfinch and for Hand reviewer scores. Next time write `score.py` IoU, triangles and round count into one `stats.json` at every kept round.

## 2026-12-20: a triage bar drifted into an acceptance bar

From 2026-12-08 the model reviews used a shorter rubric with "PASS 80+" for speed. Reports then called models "PASS" though V5's bar is a weighted rubric at 95 with measured silhouette IoU, ratio and landmark checks. Fix: triage labels never say PASS; production reviews use `docs/production/reviews/RUBRIC_V5.md` with the measured checks attached. Lesson: when a faster proxy standard is introduced, name it as a proxy in every report that uses it, and keep the contract's standard visible beside it.
