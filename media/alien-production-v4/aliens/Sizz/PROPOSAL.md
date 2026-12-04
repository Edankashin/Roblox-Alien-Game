# Sizz — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Emberchin | Existing ID: Emberchin | World: 2

Design intent: sea urchin, ember quills, hops between pools

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — review against original before implementing.

Legacy job: Spark L2; legacy height: 2.75 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, body, spine groups, feet, ember core
- **Idle Signature:** Spines gently pulse from center outward
- **Locomotion:** Bouncing sea-urchin hop
- **Work Animation:** Spine pulse at station contact
- **Discovery Cue:** A small ember flickers near existing spawn
- **Capture Reveal:** Warm ember ring and one hop
- **Audio Direction:** Tiny crackles, playful squeal
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Uncommon, two layers (Effects.luau): a Burst of one flickering ember sprite (FF7A2E) pops off the Back every 2 s, and a gold Sparkle (FFD25A) twinkles at the Top every 3 s, the second colour; the idle hops, a bob of 0.15 studs every 1 s; no light; the crown quill flickers, the side quills bristle, the pool ripples and a shed cinder bobs in it in the rig

## v4 visual review
Native source: 256 × 206; dedicated candidate board: 2560 × 1800. New deterministic modular voxel reconstruction; approximate inferred spines/eyes, proportions need visual owner approval; no rig or Roblox import test.
See `geometry_candidate/` for a provisional GLB, same-geometry orthographic images, isolated module renders, source script and measurements. Source art remains the visual authority; mesh is not rigged or game-tested.
