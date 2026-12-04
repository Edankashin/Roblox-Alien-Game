# Zapfinch — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Zapfinch | Existing ID: Zapfinch | World: 1

Design intent: bird, antenna crest

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Spark L3; legacy height: 3.46 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, wing pair, antenna pair, tail fan, feet
- **Idle Signature:** Antenna spark gap; tiny chirp; tail fans briefly
- **Locomotion:** Hopping with wing balance and antenna recoil
- **Work Animation:** Small arc synchronized with existing job motion
- **Discovery Cue:** Local grass tips crackle softly
- **Capture Reveal:** Tail opens, cyan-gold electrical ring, settles
- **Audio Direction:** Bright chirp, short electric crackle
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_CrestL, FX_CrestR, FX_Tail. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare), three layers in Effects.luau: a pale blue static beam flickers over the crest (Top to Back, six segments), a soft blue light pulses at the crest, and two pale sparks pop off the crest every 1.2 s; the game's own idle flaps the wings 15 degrees. The flourish (every 7 s) is a jolt: a hop with the wings flared, the zigzag antennae whipping, the tail fanning and a squash on landing

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Original standalone approved Zapfinch hero is authoritative; candidate fan/ornament shapes may be simplified. Match original intricate details.
