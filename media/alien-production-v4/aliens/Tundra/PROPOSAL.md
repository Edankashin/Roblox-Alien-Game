# Tundra — Epic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Frostfang | Existing ID: Frostfang | World: 2

Design intent: sabre-tooth cub, icicle fangs, quill ruff, sneezes snowflakes

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Build L4, Spark L3; legacy height: 3.4 studs; ride: Sprint. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, jaw, fangs, legs, mane groups, tail
- **Idle Signature:** Cold breath; quill ruff shifts; tiny sneeze
- **Locomotion:** Padded cub gait, short playful pounce
- **Work Animation:** Paw contact and brief cold mist
- **Discovery Cue:** Frost flecks around an existing spawn
- **Capture Reveal:** Thin ice shell effect cracks away, both tusks visible
- **Audio Direction:** Cub rumble, ice crack, sneeze
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.7 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
kept on the body (Epic, Effects.luau): every 12 s it sneezes, a burst of twenty snowflakes thrown forward off its muzzle that spin as they fall (the flourish Burst at Mouth), frost breath puffs forward off the muzzle twice a second (the Emitter at Mouth), a cool blue light on its body, snowflakes drift down off its back (the Emitter at Top) and a fang glints every 3 s (the Sparkle at Mouth); the two icicle fangs and the tail tip are lit ice; it breathes 4 percent; in the rig the ruff of quills bristles, the ears flick, the lit tail sways and the front paws knead, and the sneeze is the flourish: a wind-up squash with the ruff popped, then a hop and a full turn, ears flared and the tail swished

## v4 visual review
Native source: 256 × 206; dedicated candidate board: 1448 × 1086. Original tusk cropped; both tusks reconstructed, verify symmetry and ice mane.
