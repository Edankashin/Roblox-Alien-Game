# Mochi — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Snowbun | Existing ID: Snowbun | World: 2

Design intent: snow bunny, snowball tail that keeps growing

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Build L1; legacy height: 2.47 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, ears, face, feet, snowball tail
- **Idle Signature:** Ear twitch; tail briefly puffs cosmetically
- **Locomotion:** Two-beat bunny hop with squash
- **Work Animation:** Nudge or carry existing prop
- **Discovery Cue:** A tiny snowball rolls nearby
- **Capture Reveal:** Hop, snow puff, smile
- **Audio Direction:** Soft hop thud, squeaky chirp
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Common, one layer (Effects.luau): a Burst of six pixel snowflakes (DDEBF7) puffs off the Tail every 9 s; the idle hops, a bob of 0.14 studs every 1 s; no light; the ears sway and twitch, the nose twitches and the snowball tail swells in the rig

## v4 visual review
Native source: 306 × 187; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
