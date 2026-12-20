# Production model review rubric (V5 §3, §7)

Reviewer: did not build the model, sees no earlier scores or builder notes. Inputs: the approved reference and board; real renders of the model's geometry at matched orthographic views (front, left, right, back, top) and the three-quarter hero; isolated component renders; one in-game screenshot at normal player distance with VFX off.

Score against the reference:

| Criterion | Points | What counts |
|---|---|---|
| Silhouette | 25 | Outline in every view the reference shows; mass placement |
| Signature details | 20 | Every named signature component present and correctly shaped (a wrong or missing signature component is a hard fail) |
| Proportions | 15 | Width, depth and height ratios; component sizes relative to the body |
| Face | 15 | Eyes, mouth, nose, brows: placement, size, expression |
| Voxel fidelity | 10 | Cube scale and stepping like the board; clean surfaces; no smears, holes, stray cubes |
| Palette and materials | 10 | Colours from the board's palette in the right places; glow where the board glows |
| Technical compatibility | 5 | Within triangle cap, moving parts separate and named, pivot and facing correct |

Total /100. Target 95. Report every hard fail first. For each view, state whether the reference shows it clearly, as a small thumbnail, or not at all; do not reward or punish invented geometry in views the reference does not show.

Measured checks, attached by the coordinator (not the reviewer): silhouette IoU per matched view (target ≥ 0.90, aim ≥ 0.95), major component ratio errors (≤ 5%), landmark error (≤ 3% of extent), triangle count.
