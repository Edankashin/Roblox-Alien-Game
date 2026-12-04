# Floe — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Shellberg | Existing ID: Shellberg | World: 2

Design intent: tortoise, iceberg shell, nine-tenths hidden

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L3; legacy height: 3.0 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, legs, iceberg shell, shard sockets
- **Idle Signature:** Head peeks from shell; ice glints slowly
- **Locomotion:** Slow heavy turtle steps
- **Work Animation:** Brace shell and nudge existing resource
- **Discovery Cue:** Small ice shard glints near ground
- **Capture Reveal:** Iceberg facets light from base to peak, then fade
- **Audio Direction:** Low icy clink, gentle croak
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare, Effects.luau): a cold mist rolls off the back of the berg at 3 a second and sinks to pool at its feet (the Emitter at Back), a soft blue light over the shell pulses every 4.5 s (the Light at Top) and a white sparkle glints on the peak every 4 s (the Sparkle at Top); it breathes 2 percent, very slowly; in the rig the lit summit pennant waves, the front flippers paddle and the stub tail wags, and every 12 s it does a slow, proud pirouette: a small hop and a full turn, the pennant swished and the flippers out

## v4 visual review
Native source: 307 × 188; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
