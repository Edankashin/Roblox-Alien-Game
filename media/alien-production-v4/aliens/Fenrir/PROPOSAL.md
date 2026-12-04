# Fenrir — Cosmic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Fenripup | Existing ID: Fenripup | World: 2

Design intent: puppy, glowing moon on its forehead; echo of Fenrir

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L5, Build L5, Spark L5; legacy height: 3.5 studs; ride: Sprint. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head/jaw, legs, layered ruff, tail, moon halo, chain
- **Idle Signature:** Ruff shifts; moon halo slowly cycles; quiet howl
- **Locomotion:** Powerful wolf gait with lunar tail motion
- **Work Animation:** Brace and move item; moon pulse at contact
- **Discovery Cue:** Subtle crescent glint and local low howl
- **Capture Reveal:** Crescent rises, moon phase arc traces silhouette; soft aurora wash
- **Audio Direction:** Lunar howl, resonant low chord
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 3.5 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
to the sky (Cosmic, Effects.luau): a moonlight glow over its head pulses every 6 s (the Light at Top), frost motes shed off the ring of moon phases (the Emitter at Phases), a ground ring of runes rolls out every 3 s and turns as it goes (the RingPulse at Feet), a held aura of pale moonlight (the Aura at Body), a low indigo mist breathes off its paws (the Emitter at Feet) and a violet trail streams from its tail while it moves (the Trail); every 20 s the howl (the flourish): a column of moonlight straight up from its head and a flare of twenty-four twinkles (the Pillar and Burst at Top); the crescent's rim, the tufts' and ears' tips, the flank runes, the leg marks, the tail's core, the mane's caught stars and the chain's broken ends glow and step through periwinkle, full-moon white and deep violet (the glow cycle); it breathes 3 percent; in the rig the silver crescent rocks behind its mane, the ring of moon phases turns against the mane, the broken chain swings, the ears flick and the forked tail wags, and the howl is a crouch, a hop into a full turn, a rear back with the ears up, the crescent flaring and the phases leaping

## v4 visual review
Native source: 261 × 206; dedicated candidate board: 1536 × 1024. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
