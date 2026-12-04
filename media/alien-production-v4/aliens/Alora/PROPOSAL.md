# Alora — Legendary

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Gaiabloom | Existing ID: Gaiabloom | World: 1

Design intent: stag, tree antlers, flowers bloom where it steps

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L5, Build L5, Spark L5; legacy height: 3.5 studs; ride: Sprint. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, neck/head, legs, antler branches, blossom clusters, foliage
- **Idle Signature:** Branches sway; one blossom opens and closes
- **Locomotion:** Graceful steps; ephemeral petals at contacts
- **Work Animation:** Foliage/vine gesture timed to existing job
- **Discovery Cue:** Nearby cosmetic petals bloom briefly
- **Capture Reveal:** Petal crown rises and resolves into warm tree silhouette
- **Audio Direction:** Wood creak, birdsong-like trill, bell
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 2.5 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
touches the ground (Legendary), six layers in Effects.luau: four pink petals orbit the crown half a stud out, a little flower of four yellow petals pops in each footprint every 2.4 s, a warm gold light pulses over the antlers, a green leaf drifts off its back every so often, and on the flourish the antlers shed a burst of eighteen pink petals while a pink ring rolls out over the ground from its hooves. The flourish (every 12 s) is a spring blessing: a hop and a full turn, the flower crown popping, the antler trees shaking, the ears flared and the butterfly leaping

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
