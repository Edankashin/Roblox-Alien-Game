# Round 19C report (R-ASK-033), 2026-12-27

Directive: `docs/production/ROUND_19C_DIRECTIVE.md`. Everything is behind `Flags.Round19C` (needs `Round19B`), on only in the dev project files. Rollback: set `Round19C = false`; the 19B island, models, interface and cinematic come back unchanged (the 19B generated world is byte-identical, tested).

**Status: delivered for owner review, not complete.** `./tools/check.sh` passes (2,077 headless specs, 60 world-generator tests, lints, `analyze: clean`), but four independent reviewers still reject parts of every area. Their findings and what was done about them are below. Nothing was published or uploaded and no money was spent.

Owner build: `build/owner_r19c_default.rbxl` (19B and 19A owner builds kept). The owner's own Studio session on `owner_r19a_default.rbxl` was not touched.

## What "seen" means in this report

- **Seen**: opened in Studio Play on a 19C build by the coordinator and looked at in a capture or recording. Keyboard and mouse were sent through the Studio tool, not by a person's hand; no claim is made about how it feels to a player.
- **Headless only**: covered by specs, never looked at on screen.

## 1. Aliens

- Zapfinch, Moop and Otis revised four times with `tools/alien3d` (19B versions kept beside them). Moop has a curious approach and a grounded idle (`data/MoopCurious`). Mesh candidates grouped by animated component are in `media/models-v4/<Id>/mesh_candidate/` (Zapfinch 3,138 triangles in 6 meshes, Moop 2,371 in 7, Otis 6,834 in 2; internal faces removed, chamfers kept). No upload.
- Three independent blind comparisons (front, rear, side, three-quarter, gameplay distance, Codex size): `r19c_alien_blind_review_1.md`, `_2.md`, `_3.md`, sheets in `r19c_media/aliens/`.

| Species | Review 1 preferred | Review 2 preferred | Review 3 preferred | Verdict each time |
|---|---|---|---|---|
| Zapfinch | 19C | 19B | 19B | needs another pass |
| Moop | 19C | 19B | 19C | needs another pass |
| Otis | 19B | 19C | 19B | needs another pass |

- **Honest reading:** the reviewers do not agree with each other from round to round, so the revisions are not a clear improvement on the 19B models. Zapfinch's revised eyes read as goggles, Moop's flowers and cap are still weak, Otis's legs are stiff and its eyes small. None is ready to be called a development candidate beyond what 19B already was. The Moop picture on the Aliens card shows no face (seen).
- Not seen: Moop's curious approach and idle at close range in play (the one close capture landed in a burrow dip).
- Roster reconciliation: `docs/production/reviews/2026-12-27_roster_reconciliation.md` (46 on the roster, 39 audited, 7 with no model and no data row, each listed by ID, name, status and world).

## 2. Environment

- New variant `1R19C` and a written system: `docs/vault/06-art-pipelines/Verdant-Environment-Art-System.md` (tree families, rock, cliff relief, moss caps, roots, flowers, ground cover, water edges, foundations). Six passes: 24 legacy recipes recoloured and cut so no face is wider than 3.4 studs, pink cube flowers and FlowerPatch replaced by petal and lantern flowers, calmer greens, blue striped fall with wet rock wings, lip and stepping stones, stepped stone ribs with overhanging moss caps on every tall cliff face near the falls, stone-ring burrows. Island size (560 studs) and routes unchanged. Budgets not raised: ground 13,518 of 13,600, textures 31,953 of 32,000, scatter 1,645 of 1,800.
- Seen: camp overview, vine arch, lake, west view, falls approach and falls close (day only), after passes 3, 4 and 6. Comparison sheet `r19c_media/compare/environment_before_after.jpg`; all matched shots in `r19c_media/matched/` with `cameras.md`.
- Two independent reviews against `Creek.png` (`r19c_env_review_1.md`, `r19c_env_review_2.md`). Review 2 on the pass-5 captures: every complaint "partly fixed", the waterfall "not fixed". Pass 6 answered its top items (smooth rib planes replaced by stepped courses, thick moss caps, fall lip and stepping stones, stepped gate walls).
- **Still wrong after pass 6 (my own look):** the waterfall is still a narrow blue slot at the end of a gorge, not a destination; cliff bodies are still one grey brick in even courses; ground is one green with a hard edge to the teal lake biome; the Creek look of thick moss draped over chunky stone is only present on the new ribs. Not done: plunge pool and mist as a set piece, fewer background falls, ground blending, lit gate interior, moss caps on legacy arches. The worker's reason is the part and texture budgets, which were not raised.
- Not inspected: every landmark from several approach directions (only the six views above), night.

## 3. First encounter and cinematic

- One ship model for flight, impact, wreck, repairs and launch (`WreckShipModel`), reshaped in pass 4 after the independent review: dark nose cone, large raked canopy, rounder hull with one stripe, banded fins, twin engines with collars, small hatch, larger bay (165 to 193 parts a stage).
- A striped hull plate is thrown at impact and lands at its pickup point (22, -8); specs check the landing within half a stud. The plate, Moop (-13.5, 5) and the wreck were moved apart after a clearance scan: the old plate point was inside a tent and Moop stood against crates.
- Camera shots are solved for line of sight (`CinematicMath.ClearView`); the Moop hold hides the avatar.
- Seen on the owner build (recording `r19c_media/cinematic/opening_owner_build.mp4`, sheet beside it): the whole opening plays; side pass, wide skid with smoke, ease to the wreck, a clear Moop shot with no avatar, then hand-over with Moop left, avatar centre, wreck right and the Catch prompt at the bottom. **Skip** seen: lands on the same hand-over state.
- Two faults found and fixed by watching: a safety check ended the arrival after 3 seconds of frame hitch (now 10), and then ended it because the character had not spawned yet (now only counts a character that was there and left).
- Independent review `r19c_cinematic_review_1.md` (on the pass-3 recording) rejected the ship silhouette, the impact beat and the Moop introduction; pass 4 answers it but **has not been reviewed again**.
- Not seen: Reduced Motion, return after interruption or rejoin, the plate's flight frame by frame, the new impact effects at full speed. Moop does not turn to face the camera. No sound work.

## 4. Gameplay and exploration

- Catch Rush introductory lock on in development: eligible after the first ship repair; existing eligible players keep it; a one-second loop re-reads eligibility. Trial economy values unchanged.
- Onboarding paths written and specced (another Common first, Zapfinch first, missed catch, Leave, skipped arrival, reconnect, exploring before Moop), "Catch" wording throughout.
- Discovery clues (`DiscoveryClues.luau`: footprints, disturbed plants, ripples, feathers).
- Spawn placement back to the plain 28-stud species rule with a roam clamp; the "habitat deferred" log is rate-limited.
- Seen in a fresh-profile play with no commands and no passes: Catch Moop on the first try, Leave line, exploring 200 studs before Moop, an Uncommon caught first, a miss after the first catch, three plates collected by holding E, the first paid repair through Assembling to Installed, and "Stream Bend stamp added to your Codex." on walking to the bend. Spacing on a short run: nearest same-species pair 31.5 studs, no violations.
- **Not seen:** the Catch Rush lock clearing after the repair (it read locked after the repair in the first build; the fix is headless only), clues on screen, a miss before the first catch, reconnect, the Stream Bend stamp inside the Codex screen, spacing over a long roam with night and respawns after the roam-clamp change, trainee placement. The console still printed three "habitat deferred" lines for Sparkfox in the last run.
- This was not one unbroken playthrough: the steps above were seen across several fresh sessions.

## 5. Interface

- Eight passes of cream, plum and mint: Aliens, Codex, alien detail, discovery card and Reveal, Gallery, Shop, Ship, Gifts, toasts, result pills, menu. UI Playbook updated in the same changes.
- Gifts wheel redesigned three times; final is a circular wheel with a name plaque and an odds plaque for each of the nine prizes, rarity edge colours and a hub Spin button (seen, `r19c_media/ui/wheel_final.jpg`; sheet `compare/wheel_and_encounter_before_after.jpg`).
- Seen at desktop size: menu (now carries Aliens and Ship under the console HUD), wheel before and after a spin, Ship panel unpaid, paid, assembling and completed, Codex caught and uncaught, Aliens screen (pass 6 state), catch bar, objective plate.
- Independent review `r19c_ui_review_1.md`: accepted none of the 12 screens as they were; its top items were passes 5 to 8.
- **Not seen:** anything at 568x320 or 667x375 (a spec checks sizes; no screen was opened at those sizes), the Aliens screen after pass 8, result pills, the toast lane, Ship queued and cancelled, alien detail, discovery card, Gallery, Release. **Not converted:** Star Chart and world card, Playtime, Wardrobe, Starter Pack, Peddler, Visit, Build. By the directive's own rule none of these is visually accepted.

## 6. Performance

Five cameras, `tools/studio/perf_five.luau`, owner build, workers idle, the owner's second Studio window in Play on the same Mac (as in every earlier reading).

| Camera | Shadow tris 19A | 19B | 19C | Draws 19A | 19B | 19C | 19B median / p95 ms | 19C median / p95 ms |
|---|---|---|---|---|---|---|---|---|
| Camp | 613,059 | 644,365 | 654,823 | 315 | 308 | 306 | 16.6 / 17.9 | 23.5 / 28.2 |
| Falls | 340,159 | 396,609 | 406,515 | 115 | 123 | 87 | 16.6 / 35.1 | 18.2 / 30.2 |
| Glade | 230,741 | 308,253 | 286,443 | 130 | 124 | 117 | 16.6 / 17.6 | 16.4 / 20.1 |
| Lake | 381,699 | 336,085 | 323,533 | 177 | 165 | 169 | 16.7 / 18.4 | 19.7 / 29.3 |
| Overlook | 716,607 | 751,679 | 705,009 | 691 | 658 | 711 | 16.6 / 17.5 | 24.8 / 54.1 |

Memory 5,326 MB (19B 5,101). Workspace parts 29,247 (19B 29,551). Shadow-casting parts 18,415 (19B 19,633).

- Geometry counts are level or lower, but **frame time at camp, lake and the overlook is worse than the 19B reading and I have not found why.** It may be load from the second Studio window or the new cinematic and effect code at camp; one reading cannot tell. This is an open regression, not an exception: no budget was raised and none is asked for.
- Alien shadow cost fixed: only the six largest opaque volumes of a model cast (was 95 to 134 casters a model).

## Earlier reading (before any 19C change)

Script: `tools/studio/perf_five.luau`. Five worker processes were running on the Mac at the time, so frame times are rough; draw calls and shadow triangles are not affected by load.

| Camera | 19A shadow tris | 19B first reading | 19B after cut | 19A draws | 19B draws now | p95 ms now |
|---|---|---|---|---|---|---|
| Camp | 613,059 | 690,985 | 644,365 | 315 | 308 | 17.9 |
| Falls | 340,159 | 434,423 | 396,609 | 115 | 123 | 35.1 (one spike; median 16.6) |
| Glade | 230,741 | 328,809 | 308,253 | 130 | 124 | 17.6 |
| Lake | 381,699 | 349,315 | 336,085 | 177 | 165 | 18.4 |
| Overlook | 716,607 | 799,965 | 751,679 | 691 | 658 | 17.5 |

Memory 5,101 MB, workspace parts 29,551, shadow-casting parts 19,633.

Camp and lake frame-time regressions: not reproduced. Median frame time is 16.6 to 16.7 ms (the display's refresh) at every camera, and p95 at camp and lake is 17.9 and 18.4 ms. The earlier 26.9 and 25.9 ms readings were taken while the full check was running, so they were most likely load on the Mac, not the scene. This is an inference from one clean-ish reading, not a proof.

Shadow casters within 90 studs: camp has Scatter 1,817, Ground 806, one Moop 190 (two models of 95 parts, every part casting), ShipBase 137; lake has Scatter 1,128, Ground 710, Zapfinch 134, Moop 95. So each new alien costs as many shadow casters as a small building. Fix in progress: only the few largest volumes of an alien cast.


## Remaining issues, in the order I would take them

1. Waterfall as a real destination (pool, mist, approach) and cliff body material; needs either budget decisions from the owner or a merge of cliff parts to free parts.
2. Find the camp, lake and overlook frame-time cost with the second Studio window closed.
3. Open every interface screen at 568x320 and 667x375; convert the seven screens not yet done.
4. Second independent cinematic review on the pass-4 ship and effects; watch Reduced Motion and rejoin.
5. Aliens: the block-part route has stopped improving in blind review. Recommendation: pick the 19B or 19C version of each from the blind sheets yourself, and decide whether to authorise the mesh route (needs an upload, not granted).
6. One unbroken fresh-save playthrough to the first repair and on to the Catch Rush unlock, by a person.
7. A `git stash` entry made by a worker early in the round is still present and was left untouched.
