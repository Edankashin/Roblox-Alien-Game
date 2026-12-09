# Rig import readiness: what breaks if the staged rig rows replace `data/Rigs` today

2026-12-09 (night). Method: `media/models-v3/Rigs.staged.luau` copied over `src/shared/data/Rigs.luau` in the working tree, then `./tools/analyze.sh`, `python3 -I tools/lint_data.py` and the Python tool tests run, and the real file put back with `git checkout` (nothing committed, the open place untouched). The staged file type-checks (`analyze: clean`). Everything below has to be settled before the swap; none of it blocks the upload proof (AQ-16).

## Findings

1. **Effects hang on parts the new models do not have: 71 layer ends on 16 aliens.** `data/Effects` names pieces (a ring, a halo, a comet) that ride a moving part of the old model. The new cube models carry those props inside the body or do not have them, so the data lint refuses the rows. Per alien, either the prop becomes its own part in the recipe (it then moves and the effect rides it), or the piece is re-hung on the body at a fixed point (it then stands still relative to the body). That choice is per prop and needs the model on screen. At runtime nothing breaks meanwhile: `World.SpeciesFx` puts a piece whose part is missing on its `region` (the nearest body region, `data/Effects` pieces table), which is how the old blockouts are drawn today. So this is a lint failure and a loss of motion on those effects, not an error in play. Note too that the pieces describe the old designs (Capybubble's bubble ring, for one, is not in the new reference, which wears a fruit); the reference's own direction per alien is in `media/alien-production-v4/ALL_46_ANIMATION_VFX.md` (Idle Signature, Discovery Cue, Capture Reveal), so the re-hang is partly a re-authoring to those.

| Alien | Old parts the effects want (layer ends) | Moving parts the new model has |
|---|---|---|
| Capybubble | ring (3) | earR, earL, leafL, legFR, legFL, legBR, legBL |
| Fenripup | halo (5), phases (1) | earR, earL, tail, mane |
| Frostfang | crownL (4) | legFR, legFL, legBR, legBL, tailR, tuskR, tuskL |
| Gaiabloom | cape (3) | antlerR, antlerL, earR, earL, legFR, legFL, legBR, legBL, tail |
| Nebulyn | comet (5) | ring, gem |
| Panpipe | eclipse (5), echoR (1), shards (1) | pipesR, tail |
| Radish | sunstone (6) | halo, legR, legL, pendant |
| Rocklobber | geodeL (3) | clawR, clawL |
| Shellberg | shardsR (3) | footR, footL |
| Shimmerlynx | tailR (5) | legFR, legFL, legBR, legBL, tail, crestL, crestR |
| Skaddle | halo (4) | wingR, wingL |
| Sparkfox | paletteL (3) | earR, earL, tailR |
| Spookum | candles (5) | armR, armL |
| Thunderhog | cloudR (4), charge (2) | legFR, legFL, legBR, legBL |
| Wisplet | glass (3) | floatR, floatL, tipR |
| Zapfinch | arc (5) | legR, legL, wingR, wingL, tail |

2. **No face rows.** The staged rows carry no `face` (the FacePlate and blink decision in T-MODEL-003 is open); the current 35 rows all have one, and `tests/RigMath.spec.luau` expects one on every row. Until decided, the new aliens would not blink.
3. **Mossbop has a current row and no staged row; Moop is staged.** If Moop replaces Mossbop the species id changes, which touches saved profiles (owner approval, a migration). If Mossbop stays, it needs a model.
4. **Eleven staged aliens are not species in the game yet** (Atlas, Bob, Kenshi, Kevin, Levi, Nobody, Opal, Otis, Sol, Sora, Yuki). Their rig rows are harmless on their own; making them catchable is new species data (tiers, spawns, jobs), which is an economy change for the owner.
5. **Two generator tests assume `tools/blocky/rigs.py` writes the file** (`test_blocky_b46` "rigs luau is up to date", `test_upload_blocky` "the fill has nothing to change"). After the swap the generator of record is `tools/voxel/hand/rigluau.py`; those tests and the face-image fill step must move with it.

## What is already safe

- All 162 staged parts exist in the exports with the same pivots (`tools/tests/test_rig_rows_match_exports.py`).
- Every clip and move kind in the staged file is one `Shared/RigMath` plays.
- All 46 build in Studio as split models with pivots and the three FX sockets (T-MODEL-004).

## The reference's proposed rig modules against the staged moving parts

`media/alien-production-v4/ALL_46_ANIMATION_VFX.md` proposes rig modules per alien (proposals, not requirements). Set beside the 162 staged parts:

- **No model splits its head, jaw or eyelid** (proposed for about twenty). Heads are one piece with the body in every build; a blink waits on the face decision above.
- **Legs or feet are parts on 17 aliens and missing on five whose legs stand clear in the model** (Reindazzle, Sparkfox, Fenripup, Panpipe, Chipmole) and on Rocklobber (eight proposed), Buzzlebee and the footed commons (Flufflet, Snowbun, Kettlepuff). Deliberately low priority: the rig has one always-on loop and no walk cycle, so a leg part only gets a three degree shift of weight (`rigrows.py`'s note). Worth adding only if a walk state is built.
- **One of a pair** where the reference pose hides the other: Glimmo (one wing), Drippo (one arm).
- **Proposed and absent:** Levi (no parts; fins and tail wait on the triangle cap, AQ-2), Sol's tail feathers and crest, Sora's spine, mane and ribbon, Kenshi's wings and shell halves, Thunderhog's quill groups, Otis's tentacles (only the antenna moves), Yuki's nine tails (one part), Bob's limbs (the antennae move instead).
- **Present as proposed:** wings on 8 aliens (Buzzlebee, Flapsicle, Glimmo, Gloomoth, Pengoo, Skaddle, Sol, Zapfinch), ears where they stand free, tails, rings (Kevin, Nebulyn, Nobody), Radish's halo and pendant, Opal's five tentacles, Atlas's arms and legs.
