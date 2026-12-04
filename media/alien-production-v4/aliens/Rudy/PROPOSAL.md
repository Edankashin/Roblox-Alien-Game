# Rudy — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Reindazzle | Existing ID: Reindazzle | World: 2

Design intent: reindeer, icicle antlers, nose blinks

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Spark L3; legacy height: 3.42 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, antlers, four legs, nose, ruff, tail
- **Idle Signature:** Nose softly blinks; antlers shimmer in a wave
- **Locomotion:** Light reindeer trot with ruff bounce
- **Work Animation:** Nose and antler glint at job marker
- **Discovery Cue:** One red glint and two ice sparkles
- **Capture Reveal:** Antler branches light sequentially, soft frost ring
- **Audio Direction:** Hoof clicks, gentle bell
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare, Effects.luau): the lantern nose glows red and pulses every 2 s (the Light at Mouth), two frost sparkles wink over the antlers every 4 s (the Sparkle at Top) and fine frost glitter drifts off them at 2.5 a second (the Emitter at Top); it bobs gently; in the rig the icicles under each antler swing like chimes, the ears twitch and the ice-bell tail swings, and every 10 s it prances: a hop and a full turn, the ears up, the bell swished and the icicles rung

## v4 visual review
Native source: 306 × 187; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
