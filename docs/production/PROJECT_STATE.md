# Project state

Last update: 2026-12-07 (evening), coordinator session on the Mac. Branch `claude/alien-system-research`, pushed.

## Milestone
V4 Milestone B is built behind flags (state machine, effects, comfort settings, Index, detail view, gallery, ship celebration). Milestone C (the 46 board-accurate models) is the work in hand: one alien (Pebblet) is close, none is reviewed, rigged, imported or approved. Milestones D to F have not started. The V5 contract arrived this evening; its ledger is being set up.

## What exists
- Code behind flags, all `false` in the repo: `AlienIndex`, `ShipCelebration`, `AlienStates`, `AlienDetail`, `CollectionGallery` (`src/shared/data/Flags.luau`). Analysis clean, 1253 tests at commit `992b1222`.
- Model pipeline in `tools/voxel/hand/` (README there is the manual):
  - `hullpaint.py` plus a short recipe per alien: shape from the board's outlines, colour from the board's cells. Best result so far.
  - `measure.py`, `pitch.py`, `score.py`, `gate.py`, `partsheet.py`, `sheet.py`, `render_cli.py`, `assembly.py`.
- Evidence: `media/models-v3/<Alien>/<tag>_sheet.jpg`. Pebblet `H7`, Moop `P2`, Zapfinch `P1`, Bob `r7`.
- Studio: `build/world1_flags1207.rbxl` open in Edit mode through the Studio MCP, today's sources pushed in, flags false.
- Live game: public for playtesting since 2026-11-04 on the older B46 models; nothing from this branch is published.

## In flight
- Nothing is running in the background when this note was written except the two ledger workers (requirements and model manifest), which write only under `docs/production/` and `tools/production/`.
- No Zapfinch or Thunderhog worker process is running. Three Thunderhog files under `media/models-v2/Thunderhog/` have uncommitted changes from an earlier session; they are left untouched.

## Blockers
- `DESKTOP_HANDOFF_MISSING`: the owner's Claude Desktop instructions for the whole-game audit are not in the repo. A Desktop session named "HANDOFF.md continuation" was open on the Mac at the time; it was not read. Ask the owner for an exported summary.
- Species audio: needs real assets with provenance from the owner (about 8 shared sounds and one chirp per family were asked for).
- Phone performance numbers: need a real phone.
- Publish of the earlier fixes: the owner runs `python3 -I tools/publish.py --apply`.

## Reviews in (2026-12-07 evening)
- Pebblet H7, independent Sonnet reviewer, V4 rubric: about 65 of 100, not staged-review-ready. Real points: fine cubes read as noise where the board has chunky blocks; eye is a flat disc that reads as a slab from the side; cheeks, tongue and moss drips too slight; stack stones not distinct. Measured, not real: "squat" (front outline width at seven heights matches the board within 0.03 of height; the impression comes from the hero camera and dark lower body). Response in progress: two-scale colouring (`TWO_SCALE`, `LINE_EVERY = 2`), tag H8.
- Index, favourites and ship-celebration remotes: sound. Secret row replicated to clients: T-SEC-001.

## Model route (2026-12-08, evening)
- Route: `tools/voxel/hand/hullpaint.py` with one recipe an alien; guide `tools/voxel/hand/RECIPE_GUIDE.md`; one step `tools/voxel/hand/iterate.sh <Alien> <tag>`; whole roster `batch.py`; game file `export.py` (colour in a 256 atlas, one mesh a moving part on its pivot).
- All 46 have a first pass (tag A2); picture of the roster: `media/models-v3/overview_A2.jpg`. Round one-body aliens come out recognisable; aliens made of parts come out as slabs until their recipe gives each part a volume.
- Hand recipes so far: Pebblet (7 parts, 4,102 triangles, eye disc is the FacePlate), Moop, Zapfinch (still poor from the front), Twiglet (parts as volumes, 972 triangles).
- In Studio: Pebblet and Moop were built as EditableMesh from the export and looked right; nothing saved, nothing uploaded.
- Wave 1 of Sonnet recipe workers (one alien each, eight runs at most): Sparkfox, Fenripup, Lanternewt, Reindazzle, Panpipe, Skaddle. Their recipes are in `tools/voxel/hand/<alien>/recipe.py`; coordinator reviews each before the next wave.
- Wave 1 result after two or three rounds each (coordinator's eye, no independent review): good Reindazzle; fair Skaddle (64 rows), Lanternewt (tail stands like a neck); poor Sparkfox, Fenripup, Panpipe (third round at 68 rows). Hand recipes added: Kettlepuff, Buzzlebee, Flapsicle, Capybubble (all read well). Wave 2 workers: Frostfang, Shimmerlynx, Snailbyte.
- Generator since wave 1: `"inflate"` (pillowed volumes), `FILL`, `CRUMBS` (loose pieces under 8 cubes dropped), `batch.py --finish` (rebuild, export, preview, `media/models-v3/overview_export.jpg`).
- Open limit: a volume has one width for all its rows; workers asked twice for a width that changes along a part (leaning ears, tapering bodies, curled tails in depth). Not built.
- 2026-12-08 late: all 46 have a recipe pass and an export; `media/models-v3/overview_export.jpg` shows each board beside its game file. Coordinator's grading: 21 close, 16 recognisable but simplified, 9 not yet the board's creature (Fenripup, Gaiabloom, Gloomoth, Levi, Sora, Sparkfox, Thunderhog, Yuki, Zapfinch); list in the vault log of that day. Generator options added that day: inflate, span_to, FILL, CRUMBS, RINGS, painted parts (paint, keep, mix), STAMP, CALM.
- Independent review 1 (`docs/production/reviews/2026-12-08_models_independent.md`): 8 pass, 18 fix, 20 redo, 42 of them scored from the overview only. After it: `FINE = 4` (board pixels per cube face in the export texture, no extra triangles) switched on in all 46 and everything rebuilt; six painted aliens run with `PAINT = False`. Review 2 (every model opened at full size) writes `docs/production/reviews/2026-12-08_models_independent_2.md`.
- Fix round 3 (2026-12-08/09): every FIX and REDO alien from review 2 had a worker pass from its review line. New generator parts: SPIKES (square, step, colour_to), mix on fine texture, keep with mix, NO_GREEN (Sora), palette 160 everywhere. Method lessons in `tools/voxel/hand/RECIPE_GUIDE.md`: plates not bars for fans; colour is free, shape is not. All 46 at or under 4,000 triangles after this round (verify in the rebuild). Review 3 to follow: `docs/production/reviews/2026-12-09_models_independent_3.md`.
- Review 3 and blind A/B (2026-12-09): review 3 gives 5 pass, 36 fix, 5 redo, mean 69.3, but absolute scores have about 7 points of reviewer noise (identical models scored 6 to 7 lower). Blind before/after against the reference: new closer 25, old closer 10, same 11; seven reverted to pre-round recipes (alternates in `tools/voxel/hand/_round3_alternates/`). All 46 under 4,000 triangles (Pebblet trimmed to 3,480). Sora texture has 0 green texels.
- Honest position: most models are recognisable and in the 60 to 79 band, not yet "as faithful as technically possible". Remaining faults: texture noise from the generated side views, thin parts, spike clusters. Next gains: merge best parts for Yuki, Thunderhog, Frostfang; cleaner side views; PARTS for rigs.
- 2026-12-09 later: Yuki, Thunderhog, Frostfang merged from best parts. Geometry check `tools/voxel/hand/geomcheck.py` passes on all 46. Rig split done on 44 of 46 (161 moving parts; Kevin and Levi none; staging rows `media/models-v3/rig_rows.json`, table `docs/production/reviews/rig_parts_table.md`). Release and rollback plan drafted: `docs/production/RELEASE_PLAN.md` (13 open questions for the owner; schema 20 has no down-migration).
- Next: posed check of the parts; FacePlate and blink for the 45 without one; landmark error in score.py; cleaner side views for the noisy models.
- 2026-12-09 end of block: backlog T-MODEL-003, -007, -008, T-LAUNCH-002, T-BOARD-003 are in REVIEW; T-MODEL-005 VERIFIED. No agents or background jobs running (the localhost payload server for the Studio test was stopped; restart with `python3 -m http.server 8791 --bind 127.0.0.1` in the scratchpad `serve` folder, or rebuild the payloads with export.py).
- Blocked on the owner: open a place in Studio (in-engine check of FINE textures and parts); AQ-2 triangle cap (Levi, Kenshi and Kevin lose parts at 4,000); new side views for the noisy models (may need paid generation); the 13 questions in RELEASE_PLAN.md; uploads (ids stay 0).
- 2026-12-09 hand repaint round: ten weak aliens repainted by hand, blind A/B kept 2 (Fenripup, Nobody) and restored 8. Lesson: flat repaint loses to the board's texture; a filter does nothing. Recipe rounds of this kind have stopped paying. Studio still has no place open (checked again). FacePlate and blink for 45 aliens deferred until a model can be seen in-engine (a squashed eye block shows the body's cut face behind it; needs a look before 45 recipes change).
- 2026-12-09 night: six blind A/B rounds run. Rejected outright: median filter, flat repaint (2 of 10 kept), flat-patch texture (0 of 46), hero texture. Kept: shape fixes on Sol, Glimmo, Kevin; added parts on Shimmerlynx, Atlas, Capybubble, Snailbyte, Snowbun, Sora. Working rule (in RECIPE_GUIDE): add missing shapes, never replace or repaint what the board gave; decide every change by blind A/B on the whole set touched. Next add-only candidates from review 3: Kenshi (face, wing veins), Toastoad (shell flowers, legs), Twiglet (longer body), Thunderhog (tusks, eyes), Levi (feather mane; needs the higher cap), Gloomoth (fluffy chest).
- 2026-12-09 late: after a net blind check against review 3 and a three-judge vote, Capybubble, Emberchin, Fenripup, Radish, Yuki are back on their review-3 recipes. Tonight's surviving improvements: Sol, Glimmo, Kevin (shape), Shimmerlynx, Atlas, Snailbyte, Snowbun, Sora, Flufflet, Kenshi, Thunderhog, Toastoad (added parts), Nobody (light calming). Rule: three blind judges, majority, unless a single judge says clear or large. No moving parts on Kevin, Levi, Yuki (cap or shape): AQ-2 would fix Levi and Yuki.
- 2026-12-09 third add-only batch (three judges, majority): kept Kettlepuff (cream spout), Opal (continuous gold ring), Spookum (gold hat band), all 3 of 3; restored Lanternewt, Shellberg (3 of 3 against), Zapfinch, Moop, Twiglet (no visible gain). Rejected recipes in `tools/voxel/hand/_round7_alternates/`.
- 2026-12-09 fourth add-only batch: kept Panpipe (thick horns, 3 of 3); restored Chipmole, Nebulyn, Reindazzle (0 of 3), Otis (1 of 3); Rocklobber needed nothing. Preview camera fixed: it cut off 13 wide models at the frame edge (review 3's 'clipped claw' was this); `preview_glb.py` now zooms out to fit, all previews uncropped.
- 2026-12-09 uncropped re-check: Yuki (bells version, parts back), Shellberg (shards), Nebulyn (ring round the body) now in after three-judge votes on full-frame renders; Chipmole, Otis, Gloomoth additions stay rejected. No moving parts only on Kevin, Levi. Open: re-cut Nebulyn ring parts.
- 2026-12-09 review 4 (uncropped): 7 PASS / 30 FIX / 9 REDO, mean 68.7, flat against review 3; faults are now mostly wrong shape and surface noise. Shape-fix batch 2 (three judges): kept Shimmerlynx (chunky mane crystals, 3 of 3), Emberchin (side spikes, 2 of 3), Frostfang (tall ice crystals, 2 of 3); restored Atlas, Gaiabloom, Opal (1 of 3 each; Opal's version also lost its tentacle parts at the cap).
- 2026-12-09 shape/add batch 3 (three judges): kept Spookum (green stem, 3 of 3), Rocklobber (legs, 2 of 3); restored Thunderhog (0 of 3), Snowbun, Sol, Sparkfox, Zapfinch (judged the same, so the extra triangles were not worth it).
- 2026-12-09 face batch 1 (three judges): kept Twiglet, Buzzlebee (3 of 3), Chipmole (2 of 3). Cause found: side views paint eye cells onto the head's flanks as streaks; FILL with a colour test removes them. Flufflet, Lanternewt, Skaddle faces already matched the board, unchanged.
- 2026-12-09 face batch 2 (three judges): kept Kenshi (mask and both eyes), Pengoo, Toastoad (eye streaks cleared), all 3 of 3; restored Bob (0 of 3), Snailbyte (1 of 3), Sora, Thunderhog (same); Capybubble needed nothing. Face fixes standing: 6 of 14 aliens checked.
- 2026-12-09 face batch 3 and retry: kept Flapsicle (3 of 3) and Puffpuff (narrow fill, 2 of 3); Drippo rejected twice (0 of 3 both times), Nebulyn and Glimmo eye faults are geometry, left. Face fixes standing: Twiglet, Chipmole, Buzzlebee, Kenshi, Pengoo, Toastoad, Flapsicle, Puffpuff. All 46 faces have now been looked at once (11 complex ones too small to tell).
- 2026-12-09 T-AUDIO-002 to REVIEW: audit found Music, Sounds (effects) and Ambience already saved separately; UI cues could stack, now limited per cue by `Sounds.Limits` in `Builder.playSound` (analyze clean, not yet heard in Studio). Owner decision: a separate Alerts volume (new saved key, schema migration).
- 2026-12-09 parts batch 5 (three judges, three angles): kept Capybubble (round orange fruit, 3 of 3), Gloomoth (antennae and hanging crystals, 2 of 3), Pebblet (flank spiral, 2 of 3, slight); restored Fenripup (ruff read as wing blobs, 0 of 3). Kevin's thicker ring does not fit the cap (needs about 1,100 to 1,700 more triangles): a fourth AQ-2 case with Levi, Yuki, Radish.
- 2026-12-09 parts batch 6 (three judges, three angles): all five kept. Atlas shoulder boulders (3 of 3), Gaiabloom halo (3 of 3), Otis helmet glass (3 of 3), Sol beak and eyes (2 of 3), Sora round pearl (2 of 3). All votes slight; Atlas and Otis judges named differences other than the edited part, so treat those two as weak.
- AQ-2 recommendation (owner's call): 4,000 for ordinary aliens, about 6,000 for Legendaries.
- Known open: pose and proportions of long-bodied and four-legged Legendaries; five models over 4,000 triangles (Panpipe 5,100, Snailbyte 4,834, Opal 4,278, Zapfinch 4,116, Pebblet 4,102); twenty models use a 1024 texture (memory check wanted); `tools/studio/build_export_test.luau` multiplies the atlas by 4 and must not do that for 512 and 1024 atlases.

## Next ready tasks
1. Act on review 2: fix rounds for FIX models, a different body layout for the REDO ones; trim the five over-cap models; see one FINE model in Studio.
2. One independent rubric review of the best five.
3. PARTS for each alien from its Rigs.luau row; rewrite Rigs pivots from `export/stats.json`; FBX and `assets/models` layout only after the owner approves replacing the current models.
4. Thirty models on screen in Studio for a frame-time number; owner agrees the triangle cap (AQ-2).

## How to resume
Read `docs/production/README.md`, this note, `BACKLOG.json` (READY tasks), then the last heading of the newest `docs/vault/08-log/` note.
