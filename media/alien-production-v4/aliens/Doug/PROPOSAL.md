# Doug — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Chipmole | Existing ID: Chipmole | World: 2

Design intent: mole, ice-pick claws, chips the floor

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — review against original before implementing.

Legacy job: Build L1; legacy height: 2.38 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, front claws/picks, legs, tail, helmet light if confirmed
- **Idle Signature:** Sniffs, scratches ice; helmet tilts if approved
- **Locomotion:** Low mole shuffle, alternating claws
- **Work Animation:** Two chip strokes at actual work marker
- **Discovery Cue:** A small ice chip falls
- **Capture Reveal:** Tiny grit pop and proud head lift
- **Audio Direction:** Ice scratch, soft grunt
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Common, one layer (Effects.luau): a Burst of three ice-chip grit sprites (C9E6F5) kicks up at FrontL every 5 s; the idle bob is 0.1 studs every 0.9 s; no light; the picks rock and the tail wags in the rig

## v4 visual review
Native source: 307 × 188; dedicated candidate board: 1536 × 1024. Helmeted mining mole; original shows front cream claws and four feet; verify claw shape and existing scale.
