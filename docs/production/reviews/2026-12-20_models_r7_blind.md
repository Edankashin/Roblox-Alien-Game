# Round 7 model rebuilds: blind before/after (2026-12-20)

Method: for each alien, one sheet with the approved reference on top and two unlabelled rows (MODEL X, MODEL Y: front, three-quarter, side, back), order shuffled by a seeded draw (key kept by the coordinator). Three independent Sonnet reviewers, the rubric of review 8 (Sil /30, Parts /25, Face /20, Colour /15, Clean /10). Middle score counts. Evidence type: offline renders (Blender), not Studio. Nothing uploaded; the adopted exports in `media/models-v3/*/export/` are unchanged.

| Alien | Before (A, B, C, middle) | After (A, B, C, middle) | Preferred | Triangles before -> after |
|---|---|---|---|---|
| Radish (Ra) | 49, 48, 49: **49** | 74, 78, 74: **74** | after, 3 of 3 (high) | 5,028 -> 5,252 (cap 5,500) |
| Wisplet (Wick) | 54, 59, 64: **59** | 70, 71, 68: **70** | after, 3 of 3 (low to medium) | -> 3,992 |
| Atlas | 45, 46, 43: **45** | 70, 68, 69: **69** | after, 3 of 3 (high) | 1,982 -> 1,422 |
| Frostfang (Tundra) | 55, 56, 64: **56** | 67, 64, 61: **64** | after, 2 of 3 (medium, low) | 3,390 -> 3,154 |

Candidates were rebuilt part by part by hand (`tools/voxel/hand/<alien>/handbuild.py`) from measured reference views, not repainted. Reviewer notes on what still holds them under 80: side views too thin on Radish, Wisplet and Atlas (the hand builds skip the old depth pass), Wisplet's lantern frame too light, Atlas's face and flat stone, Frostfang's noisy front. A second round on these faults is running (Atlas t6 and Frostfang t6 done, Radish and Wisplet in progress).

Otis: 4,516 -> 3,972 triangles (cap 4,000) by aligning feature edges to the 2-cube block phase and thinning the helmet rim; renders before and after look the same (coordinator look, sheet `r7models/Otis/Otis_sheet.png`). No exception is needed. Its fidelity faults (tentacles, helmet cracks, collar gems) are untouched.

Adoption needs: the four aliens out of `tools/voxel/hand/deepen.json` (its moves distort hand builds), then the normal export. Not done: the owner asked that no model be replaced or uploaded yet.

## Round 2 (second pass on the reviewers' faults), blind round 1 vs round 2

Same method, fresh reviewers, sheets and key in `docs/production/reviews/r7_blind2/`. Scores are calibrated to this pair only (both models are new builds, so the absolute numbers run lower than in the before/after test, where the old model anchored the scale).

| Alien | Round 1 (A, B, C: middle) | Round 2 (A, B, C: middle) | Verdict | Kept |
|---|---|---|---|---|
| Radish | 67, 67, 62: 67 | 67, 66, 65: 66 | same (2 same, 1 for round 2) | round 2 (rounder body, side no longer a sliver) |
| Wisplet | 76, 77, 75: 76 | 73, 74, 77: 74 | round 1, 2 of 3 | round 1 |
| Atlas | 64, 64, 65: 64 | 65, 67, 67: 67 | round 2, 2 of 3 (low) | round 2 (t6) |
| Frostfang | 67, 64, 65: 65 | 70, 73, 70: 70 | round 2, 3 of 3 | round 2 (t6) |

None reaches 80. Kept candidates, with Otis, are in `media/models-v3/<Alien>/r7_candidate/` (GLB, atlas, stats, owner sheet with BEFORE and AFTER rows). Wisplet's builder script now makes round 2; the kept round 1 GLB is the candidate. Not adopted, not uploaded (owner, round 7).
