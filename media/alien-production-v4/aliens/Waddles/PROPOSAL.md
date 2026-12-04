# Waddles — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Pengoo | Existing ID: Pengoo | World: 2

Design intent: round penguin, tiny backpack, belly-slides everywhere

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L2; legacy height: 3.11 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, wings, feet, backpack, bedroll, head
- **Idle Signature:** Wings flap; pack shifts when leaning
- **Locomotion:** Waddle and brief belly slide where locomotion supports it
- **Work Animation:** Carry existing item; flipper brace
- **Discovery Cue:** Little slide mark on snow
- **Capture Reveal:** Belly slide into a cheerful flap
- **Audio Direction:** Snow scrape, penguin chirp
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Uncommon, two layers (Effects.luau): an Emitter sprays pixel snowflakes (EAF6FF) back from the Feet at 3 a second, and a Sparkle in ice blue (9FE3FF) glints at the Eyes every 5 s, the second colour; the idle bobs 0.1 studs every 1.1 s; no light; the flippers flap, the tuft sways, the pack bounces and it waddles in the rig

## v4 visual review
Native source: 307 × 187; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
