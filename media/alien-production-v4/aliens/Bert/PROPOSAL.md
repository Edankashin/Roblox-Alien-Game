# Bert — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Toastoad | Existing ID: Toastoad | World: 2

Design intent: toad, pebble backpack, soaks till it wrinkles

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — review against original before implementing.

Legacy job: Gather L2; legacy height: 2.75 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, four legs, pebble backpack, face
- **Idle Signature:** Cheeks inflate; blink and pack jiggle
- **Locomotion:** Squat toad hops with heavy landings
- **Work Animation:** Brace and lift existing resource
- **Discovery Cue:** Small ripple or pebble plop
- **Capture Reveal:** Short hop through a small ripple
- **Audio Direction:** Low croak, water plop
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Uncommon, two layers (Effects.luau): an Emitter of white pixel puffs rises off the Back at 2 a second (the steaming pack), and a Burst of one pale blue bubble (A8E6FF) pops forward at the Mouth every 5 s, the second colour; the idle breathes 3 percent every 2.2 s; no light; the throat sac swells, the eye bumps lift, the pebbles jiggle and it rocks in the rig

## v4 visual review
Native source: 249 × 206; dedicated candidate board: 1536 × 1024. Green toad with pebble/vegetation backpack; verify rock and flower arrangement.
