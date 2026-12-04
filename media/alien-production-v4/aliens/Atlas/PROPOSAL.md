# Atlas — Legendary

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Atlas | Existing ID: UNASSIGNED — reconcile with live registry | World: TBD

Design intent: Stone titan with floating shoulders and luminous chest core

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: not assigned; legacy height: not assigned studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, chest core, floating shoulders, fists, legs, rock fragments
- **Idle Signature:** Detached shoulder rocks orbit subtly; orange core pulses
- **Locomotion:** Slow weighty steps, fists follow with inertia
- **Work Animation:** Two-handed lift at job contact, dust puff
- **Discovery Cue:** A few floating pebbles and gentle local rumble
- **Capture Reveal:** Rocks assemble around orange core, then settle
- **Audio Direction:** Deep stone grind, low resonant thud
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Core, FX_HandL, FX_HandR. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 2.5 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## v4 visual review
Native source: 307 × 512; dedicated candidate board: 1536 × 1024. Preserve original detached mossy stone shoulders/fists and ORANGE chest core; reject alternate cyan-core tree titan.
