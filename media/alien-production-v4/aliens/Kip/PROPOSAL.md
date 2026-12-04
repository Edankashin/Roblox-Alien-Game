# Kip — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Kettlepuff | Existing ID: Kettlepuff | World: 2

Design intent: kettle, steam puff ring, whistles when excited

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — review against original before implementing.

Legacy job: Spark L1; legacy height: 2.5 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, kettle body, lid, handle, feet, steam outlet
- **Idle Signature:** Lid rattles; steam ring rises occasionally
- **Locomotion:** Short kettle waddles with lid bounce
- **Work Animation:** Little steam puff at work marker
- **Discovery Cue:** One quiet whistle nearby
- **Capture Reveal:** Lid jiggle and tiny steam ring
- **Audio Direction:** Kettle whistle, ceramic tap
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Common, one layer (Effects.luau): a Burst of three white pixel puffs rises from the Top every 4 s; the idle breathes 3 percent every 2 s; no light; the lid rattles, the handle swings, the puff and the wisp bob over the spout in the rig

## v4 visual review
Native source: 310 × 188; dedicated candidate board: 1536 × 1024. Red kettle with cream face/spout, handle, lid and four feet; steam is cosmetic.
