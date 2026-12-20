# Model review 8: blind rescore of the 22 sidefilled aliens, and a blind before/after test (2026-12-20)

Evidence kind: independent visual review of offline Blender renders of the shipped exports (not in game, not on a device).

## Method

- **Rescore.** Three Sonnet reviewers who saw no earlier score scored the same rubric as reviews 5 to 7 (Sil /30, Parts /25, Face /20, Colour /15, Clean /10; PASS 80+, FIX 60 to 79, REDO under 60). Each sheet showed the approved reference and board above front, three-quarter, side and back renders of `media/models-v3/<A>/export/<A>.glb`. The middle score counts. The sheets and reviews are in the session scratchpad (rescore8/).
- **Before and after test.** Side and back renders of the export before sidefill (commit 10160e11) and after it, in random left/right order (seed 2026), judged blind by one reviewer for cleaner colouring.

## Scores

"Earlier" is the tracker's last score: review 6 (2026-12-09, three front-facing angles of older builds) or review 7 (2026-12-19) for Atlas, Capybubble, Drippo, Radish and Wisplet. Review 8 adds full side and back views, so the two columns are not a clean before/after.

| Alien | Earlier | A | B | C | Middle | Verdict | Change |
|---|---|---|---|---|---|---|---|
| Atlas | 61 | 52 | 58 | 60 | 58 | REDO | -3 |
| Bob | 79 | 80 | 77 | 77 | 77 | FIX | -2 |
| Buzzlebee | 76 | 78 | 78 | 78 | 78 | FIX | +2 |
| Capybubble | 77 | 65 | 63 | 63 | 63 | FIX | -14 |
| Chipmole | 76 | 65 | 64 | 63 | 64 | FIX | -12 |
| Drippo | 82 | 78 | 78 | 81 | 78 | FIX | -4 |
| Flufflet | 76 | 66 | 69 | 65 | 66 | FIX | -10 |
| Frostfang | 53 | 51 | 49 | 47 | 49 | REDO | -4 |
| Lanternewt | 74 | 73 | 74 | 78 | 74 | FIX | 0 |
| Moop | 82 | 86 | 86 | 83 | 86 | PASS | +4 |
| Pebblet | 82 | 86 | 84 | 86 | 86 | PASS | +4 |
| Pengoo | 83 | 80 | 80 | 77 | 80 | PASS | -3 |
| Puffpuff | 71 | 85 | 72 | 81 | 81 | PASS | +10 |
| Radish | 61 | 50 | 45 | 41 | 45 | REDO | -16 |
| Reindazzle | 79 | 78 | 82 | 81 | 81 | PASS | +2 |
| Rocklobber | 70 | 64 | 68 | 66 | 66 | FIX | -4 |
| Shellberg | 73 | 76 | 72 | 80 | 76 | FIX | +3 |
| Skaddle | 66 | 68 | 66 | 65 | 66 | FIX | 0 |
| Snowbun | 72 | 77 | 74 | 68 | 74 | FIX | +2 |
| Twiglet | 73 | 73 | 66 | 74 | 73 | FIX | 0 |
| Wisplet | 75 | 63 | 53 | 56 | 56 | REDO | -19 |
| Zapfinch | 67 | 68 | 67 | 65 | 67 | FIX | 0 |

- **Totals.** Mean 70.2 (earlier mean 73.1 for the same 22). 5 PASS, 13 FIX, 4 REDO.

## Before and after (blind)

| Preferred | Count | Aliens |
|---|---|---|
| After | 10 | Atlas (high), Buzzlebee, Capybubble, Chipmole, Drippo, Rocklobber, Snowbun (medium); Lanternewt, Moop, Skaddle (low) |
| Before | 4 | Bob (medium); Frostfang, Pebblet, Wisplet (low) |
| No difference | 8 | Flufflet, Pengoo, Puffpuff, Radish, Reindazzle, Shellberg, Twiglet, Zapfinch |

## Findings

- **Sidefill stays.** It is preferred or neutral for 18 of 22. Bob is reverted to its pre-sidefill export and removed from `tools/voxel/hand/sidefill.json`.
- **The drops are shape faults, now visible from every side.** All three reviewers name the same ones:
  - Wisplet: the lantern frame swamps the flame and face.
  - Radish: the halo is a shredded splash and the leaf crown a flat sheet.
  - Capybubble: the ears flare like a brim and the orange is lumpy.
  - Chipmole: the helmet is too big and the claws are streaky strips.
  - Flufflet: the headband swells into a cap.
  - Frostfang: the front reads as a narrow tower with no legs or tail.
  - Atlas: the satellites and rune cuffs are missing.
- **Smears remain.** Reviewers still name smears on side and back views. Sidefill reduces them but does not remove them; the cause is front colour carried through depth (hullpaint.py).
- **Not one-to-one.** No alien is verified one-to-one. Most references show the side and back only as small thumbnails, so those views are judged for plausibility.
