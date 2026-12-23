# Round 13 report: model integration and gameplay QA (2026-12-23)

Directive: `docs/production/ROUND_13_DIRECTIVE.md` (R-ASK-022). Nothing was published. No live asset, experience or product was changed.

## 1. Decisions applied

- The supplied Round 11 Otis and Frostfang are the leading development candidates.
- Frostfang keeps its original Round 11 legs. The shortened-leg file stays at `media/models-v3/Frostfang/r12_fix/` for reference only.
- No geometry was changed this round. Every earlier candidate and rollback file is still in place.

## 2. Private import

Account check before upload: the upload key's creator is userId 1492992374, which owns the existing Otis and Frostfang cube assets and is the account logged in to Studio.

| File | New private asset id | Moderation |
|---|---|---|
| Otis, articulated (15 parts) | 101154926848954 | Approved |
| Otis, two-part (5 parts) | 119099557051782 | Approved |
| Frostfang, articulated (9 parts) | 84887939224965 | Approved |
| Frostfang, two-part (2 parts) | 70589382031793 | Approved |
| Otis palette image (made by Roblox from the upload) | 116133289421176 | Approved |
| Frostfang palette image (made by Roblox from the upload) | 131774076880685 | Approved |

- Record: `media/models-v3/candidate_asset_ids.json` (file hash, time, owner per asset). The live `asset_ids.json` was not touched.
- The four meshes are the supplied files regrouped only (joined and renamed parts, a half turn to the game's facing, one uniform scale to height 3). Front renders of the regrouped files are pixel-identical to the supplied ones; triangle counts are unchanged (3,938 and 3,970).
- Rollback: set `Enabled = false` in `src/shared/data/CandidateModels.luau`. Outside Studio the table is never read, so a published build would show the live models whatever the flag says. The six assets can be archived from the Creator Dashboard; nothing refers to them except that table.

## 3. Model integration in Studio

All of this was seen in Roblox Studio play sessions on this Mac (builds `build/r13_art_w1c.rbxl`, `r13_two_w1c.rbxl`, `r13_art_w3c.rbxl`). Frames are in `r13_media/`.

| Check | Result | Evidence |
|---|---|---|
| World exploration distance | Both read clearly at 40 studs with the normal camera: Frostfang as a white and ice-blue shape, Otis as purple under a ring. | `04` |
| Catch encounter | A wild Frostfang was caught through the real flow: Catch button, timing bar, reveal card, crew rate up. | `09`, `10`, `11` |
| Codex preview | Not captured. The Codex lists only the current world's species and would not open in the World 3 session. The Codex uses the same thumbnail view as the collection cards and the reveal card, which were both seen. | none |
| Collection display | Aliens panel shows both, facing the right way, with the canopy see-through. Frostfang sits small in its card because the long body is fitted by its diagonal. | `12` |
| Worker assignment | Four Frostfang worked the Treehouse Bench and walked between spots; an Otis worked the Charging Bench in World 3. | `13`, `16` |
| Day and night | Both hold their colours by day and at night (World 1), and under World 3 neon. | `02`, `03`, `07`, `16` |
| Low and high graphics | Quality level 1 and level 21 look the same on the models; only world glow and shadows change. | `05`, `06` |
| Glass transparency and sorting | The three canopy layers draw see-through with Otis visible inside, from near and far, with 40 Otis overlapping. No sorting faults seen. | `02`, `08` |
| Material and colour accuracy | Close to the Blender render. Differences: no glow on the cyan and lamp parts, canopy crack lines fainter, the cheek blush weaker, a green cast from the meadow's ambient light. | `plate_blender_vs_studio_*` |
| Collision and attachment | Feet sit on the ground at the scale used; nameplates sit above the head. Checked by placement and by eye, not with a collision test. | `09`, `13` |
| Animation and effects | Both rigs animate (section 4). The reveal burst and catch effects played over the candidate. Species idle effects were not judged. | clips, `11` |
| Many instances at once | 80 at once (40 of each), all animated, at 60 frames a second. | `08`, section 4 |

Three import problems were found and worked around in the game's installer, without touching the files:

1. The import gives each part a surface map that game scripts cannot read, with a glow map that points at a texture the upload never carried. With it in place the models drew untextured grey in most cases. The installer now puts the palette image on the mesh itself, as the current models have it.
2. The emission texture is dropped on import, so the lamp, screen and cyan lights do not glow.
3. Glass arrives opaque grey. The installer sets the three canopy layers' colour and transparency from a table.

## 4. Animation

Both versions were built and recorded. Component origins from the supplied files are kept as the pivots.

- Two-part: Otis moves the antenna group and bobs; Frostfang moves the head and bobs. Clip: `r13_media/anim_two_part.mp4`.
- Articulated: Otis has eight arms swaying out of step, a head tilt and slow look round, a scanning dish and a lamp pulse. Frostfang has a head, two ears, a tail and four legs, with a slow weight shift. Clip: `r13_media/anim_articulated.mp4`.

| 80 animated at once (40 Otis, 40 Frostfang), Studio on this Mac | Two-part | Articulated |
|---|---|---|
| Parts in the scene | 280 mesh parts | 960 mesh parts |
| Mean frame time | 17.6 ms | 16.7 ms |
| Worst frame in the sample | 132.8 ms (a Studio hitch; the empty scene had 87 ms in the same session) | 22.0 ms |
| Draw calls, before and with the 80 | 274 to 302 | 287 to 310 |
| Triangles added | about 316,000 | about 315,000 |

- Grouped animation keeps the personality at no measurable frame cost here: both variants sit on the 60 frames a second cap. Draw calls barely move because the parts share one palette image.
- The cost that does grow is instance count (3.4 times the parts). That matters for memory and for phones, and it was not measured on a device.
- Limits of this prototype: Frostfang "breathing" is a body bob, not a chest swell (the rig cannot scale one part of a mesh). Otis lamp "activity" is a size pulse, because the glow was lost on import. Motion is subtle at the catch camera's distance; amplitudes need a pass by eye.
- Recommendation: use the articulated version for both, provided a phone test agrees.

## 5. Gameplay

- **Neon Nexus restoration (kept in development).** Seen in Studio from one viewpoint: 354 neon parts lit on arrival with no modules, 2,220 after the ship completes (`14`, `15`). The per-module steps are unit-tested (8 specs) but were not watched one by one. There is no sound or message at each step yet. Revert with `Blackout = false` in `data/CityAlive`.
- **Active-play bonus (testing only).** Each wild catch pays 8 seconds of crew income and starts a 90-second 1.25 times crew boost. The "Crew x1.25" chip was seen in Studio after a catch (`13`). The rate line under the Scrap pill does not include the boost. A simulation of 12 runs per setting found no single World 3 scale that meets both the continuous and the 30-minutes-a-day targets. The production economy is not finalised; it waits on your review of the Round 12 evidence. Detail: `2026-12-23_active_bonus_round13.md`.
- **Ship proposals.** Unchanged and preserved for your review.

## 6. Ledger

- Audit: `2026-12-23_round13_ledger_audit.md` (154 tasks read).
- 34 stale or contradictory rows now carry a written disposition (each keeps its previous status in the row). None was deleted.
- 12 requests that had no task now have rows `T-R13-GAP-01` to `12`. Two of them were seen again in this round's frames: world labels drawing through the HUD buttons, and the Peddler banner over an open panel.
- Backlog after the round: 43 done, 35 in review, 26 ready, 25 blocked, 23 deferred, 8 verified, 4 in progress, 2 partial.

## 7. What was tested, simulated, blocked

- **Tested in Studio:** everything in section 3 except the Codex entry; both animation variants; 80-instance performance; the blackout at zero modules and at completion; the crew boost chip.
- **Tested headless:** 1,588 game specs and 892 Python tests pass; strict analysis is clean.
- **Simulated only:** active-play bonus pacing; the per-module blackout steps.
- **Not tested:** any phone or tablet; a real server; two players; the Codex entry for these two; species idle effects on the candidates; collision by test.
- **Blocked:** the private QA experience is still unpublished; no device is available here.

## 8. Remaining issues for the external modeler

No geometry was changed. These are carried from the Round 12 blind reviews and this round's import:

- Otis: the mouth placement, eye frames that read as goggles, a shallow dome, a white lamp.
- Frostfang: thin legs, a slim body, a stick-like tail, faceted surfaces.
- Both, for Roblox: bake the glow into the palette colours or supply it as separate small parts, because the emission texture does not survive import. Supply the canopy as separate objects named for their layer; their colour and transparency must be set in the game. A jaw cannot hinge unless it is its own object with its origin at the hinge.
- Frostfang's cheek blush and Otis's canopy crack lines are faint in the game; they need more contrast in the palette.

## 9. Recommendations

1. Adopt the articulated import for both, after one phone test.
2. Ask the modeler for the glow and glass changes above with the next art pass, so the installer workarounds can go.
3. Give the Neon Nexus restoration a sound and a short message per step before judging it.
4. Decide the active-play bonus only with the Round 12 economy evidence; as built it mostly inflates numbers.
5. Next build work with no decision needed: `T-R13-GAP-07`, `08`, `09`, `06`, `03`.

## 10. Development values to revert before any release

`CandidateModels.Enabled`, `ActiveBonus.Enabled`, `CityAlive.Blackout`, `Config.OfflineCapSeconds` (14400 back to 3600), `Modules.DevScrapScale[3]` (2 back to 1).

## 11. Needs the owner

- Two-part or articulated, after watching the two clips.
- Review of the Round 12 economy evidence.
- Ship direction from the preserved proposals.
- Whether to publish the private QA experience authorised in Round 9, and a phone to test on.
