# Round 17 report: economy rebalancing, enjoyment, private alpha and release preparation

Date: 2026-12-24. Request: R-ASK-026 (`docs/production/ROUND_17_DIRECTIVE.md`). Branch `claude/alien-system-research`.

**Nothing was published, uploaded, purchased or changed live.** Every economy change in this round sits behind the new dev flag `EconTrial`, which is off in production places. Evidence in this report is of four kinds and each line says which: **played** (a genuine Studio run, fresh save, no commands, no passes, synthetic input by the coordinator), **staged** (a Studio session using dev commands, for technical checks only), **model** (`tools/economy_r17.py`, a simulation) and **code** (read and analysed, not seen running). No person has played this build and nothing has run on a phone, a controller or a real server.

## 1. What the wall really was

Round 16 reported a 4.7 hour idle wait for the Life Pod after about 12 minutes. Playing it again with the trial on showed four causes, in this order of size:

1. **Empty crew seats.** Thrusters doubles the seats at each station, but nothing filled them. In run 1 eight caught aliens stood idle for two and a half minutes until Optimize was pressed in the Aliens panel; income then went from +780 to +996 a minute. A new player has no reason to open that panel. This is why Round 16 saw income stuck at +156 a minute.
2. **The old active-play bonus was on in Round 16's runs** (`ActiveBonus.Enabled = true`), so those numbers were not a clean base either way.
3. **Price.** 45,000 against a crew earning a few hundred a minute.
4. **Nothing told the player what the next part needs.** The Life Pod needs 9 Cave Crystals, which exist only at night (3 per night). While Thrusters assembled, the goal card said only "Thrusters: building".

The night cycle, not the price, sets the earliest Life Pod: three nights are needed for nine crystals, so no price under about 12,500 changes the time for a player who catches as they go.

## 2. Economy comparison

### Milestones (played, trial on, Life Pod 10,000)

| Milestone | Owner target | Round 16 control (played, 45,000) | Run 1 (lucky: two Epics by minute 9) | Run 2 (unlucky: no Epic, several failed catches) |
|---|---|---|---|---|
| First catch | 0:30 to 1:00 | 1:10 | 0:47 | 0:50 |
| First worker | 1 to 3 min | with the first catch | 0:47 | 0:50 |
| Hull Frame paid | | 2:54 | 2:02 | 1:21 |
| Tutorial catches done | 4 to 7 min | 6:10 | 3:25 | 4:25 |
| Thrusters paid / done | done 10 to 15 min | 8:21 / 11:50 | 6:35 / about 10:10 | 6:04 / 7:47 |
| Nine Cave Crystals | | not reached | 17:39 | 17:22 |
| Life Pod paid | 20 to 30 min | about 4.7 h idle (arithmetic) | **18:09** | **22:16** |
| Life Pod done | | plus 60 min | 18:52 | about 32:16 (not waited out; see 5.1) |
| Scrap left after the Life Pod | | | 5,022 | 227 |
| Crew income at the Life Pod | | +156/min | +996/min | +720/min |
| Nav Array (30,000, 6 shards) | 35 to 50 min | | about 35:30 (estimate from 18,105 Scrap and all 6 shards at 26:59, +1,416/min) | not played |
| World 1 complete | 90 to 150 min | about 7 h (model) | not played | not played |

Logs with the balance every 15 seconds: `r17_media/run1_log.md`, `r17_media/run2_log.md`.

### Life Pod price read off the two played balance curves

| Price | Run 1 | Run 2 |
|---|---|---|
| 7,500 | 18:09 (crystals are the gate) | 18:45 |
| 10,000 (played) | 18:09 | 22:16 |
| 12,500 | 18:09 | about 25:30 |
| 15,000 | 18:09 | about 29:00 |
| 20,000 | about 21:40 | about 36:00 |
| 45,000 (control, with this round's fixes) | about 39 min, then 60 min assembly | about 71 min, then 60 min assembly |

Only the 10,000 row was played; the others are read from the same curves (run 2's rows past 10,000 extend the last income rate and are estimates). **Recommendation: keep 10,000.** 7,500 buys nothing for a normal run; 15,000 and up put the unlucky player past the 30 minute target.

### Crew Combo (model for the comparison; 30 s built and played)

Every third genuine wild catch pays some seconds of the crew's baseline income. The count is in the save and never expires; a miss changes nothing; only real catches count; the payout is written in the same save update as the catch; no HUD element was added (one toast).

| Combo | Extra Scrap, unbroken play | World 1 ship time | Share of Scrap for a 25 min/day player |
|---|---|---|---|
| None | 0 | base | 0 |
| 15 s | +13% | 10% sooner | |
| **30 s (built)** | +25% | 17% sooner | 4% |
| 60 s | +35% | 23% sooner | |

Source: `2026-12-24_economy_round17.md` section 3 (model). Caps per payout 1,500 / 2,500 / 5,000 by world. Played: toasts of +60, +150, +180, +300, +498 and +708 Scrap across the two runs, each two seconds after the catch card. The old active-play bonus is off wherever the trial is on, so the two never stack; in production places it is exactly as before.

Not yet seen: the count surviving a rejoin on a real server (code and unit tests only).

### Later walls (model, then trial values; nothing past the World 1 Life Pod was played)

The model flags 13 walls in the live tables: Nav Array 180,000 with 12 rain-only shards, Engine Core 600,000, and every World 2 and World 3 part (5 to 20 times what the crew earns in the target time, with assemblies up to 6 hours). Trial values in `src/shared/data/EconomyTrial.luau`: World 1 Nav Array 30,000 and 6 shards, Engine Core 90,000; World 2 50,000 to 150,000; World 3 150,000 to 300,000; no assembly over 35 minutes. Because the played runs were faster than the model's calibration, the World 2 and 3 values were set about a third above the model's proposal. **These are unplayed guesses and the first thing private QA should measure.**

Progression curves: `r17_media/econ/cumulative_scrap.png`, `r17_media/econ/milestones.png` (model).

## 3. What changed (all reversible)

| Change | Switch | Seen |
|---|---|---|
| Trial prices, assembly times, shard count | `EconTrial` (dev and QA places) | played |
| Crew Combo, 30 s | `EconTrial` | played |
| New crew seats fill themselves with waiting aliens (nobody seated is moved) and a toast says so | `EconTrial` | played, run 2: +240 to +360/min the moment Thrusters finished |
| Goal card looks one part ahead while a part assembles, and names the condition ("find 9 Cave Crystal at night") | `FieldHud` | played, run 2 |
| Goal card says why a part builds slowly and what to catch ("Hull Frame builds slowly: catch a Build alien (Meadow)") | `FieldHud` | staged |
| HUD ship percent now matches the Ship panel | `FieldHud` | played |
| Tutorial arrow prefers aliens and parts on the player's level (a cliff-top alien counts as further away) | `FieldHud` | code only: not exercised in play |
| One thin outline on the nearest wild alien within 45 studs; green inside catch range | `FieldHud` | staged, Worlds 2 and 3 |
| Sprout Hopper hull cream instead of green | `ShipArt` (off everywhere by default) | staged, matched screenshots 12 and 13 |
| QA places never read production game pass ownership | QA universe only | code |
| QA diagnostics (`[QA]` log lines) | Studio and QA places only | staged: join, milestones, catch attempts and results, frame times |
| Forced articulated-model failure for testing | `FailArtModels` (set by hand) | staged |

Production configuration: `build/r17_final_prod.rbxl` built; the same configuration (`r17_c_prod`) was run in Studio: no `DevFlags` folder, all four flags read false, live prices unchanged (Life Pod 45,000), Crew Combo off, old HUD, zero errors. That is also the Field HUD rollback check.

## 4. Moment to moment (played, both runs)

| Minutes | Doing | Working toward | Verdict |
|---|---|---|---|
| 0 to 2 | Catch Moop, pick up 3 Wreck Plates, pay the Hull | First ship part | Good: a goal every 30 seconds |
| 2 to 5 | Tutorial catches, daily gift, first spin | Thrusters | Good, but run 2 lost about a minute to an arrow pointing at an alien on a cliff top (fix coded) |
| 5 to 8 | Glowroot in the Forest, pay Thrusters | Thrusters | Good. Longest walk of the run (about 150 studs each way) |
| 8 to 18 | Catch, visit the Cave each night for 3 crystals | Life Pod | **Weakest stretch.** Two waits of 3 minutes for night with little else to aim at; catching still pays, but the card only says "at night" |
| 18 to 22 | Wait for Scrap (run 2) or pay at once (run 1) | Life Pod | Depends entirely on whether an Epic was caught |
| 22 to 32 | Life Pod assembling | Nav Array | Run 2: ten minutes at x1.0 because no Spark alien had been caught. Storm Shards need rain; run 1 had no rain for 6.5 minutes |

Walking in run 1: 236 s of 1,620 s (15%), 3,085 studs. Longest stretch without a new goal: about 4 minutes (run 1, Scrap in hand, waiting for the third night); about 5 minutes (run 2, crystals in hand, waiting for Scrap).

Likely quitting points: (1) the second and third wait for night; (2) a part assembling slowly with no explanation (now explained on the card); (3) waiting for rain with all Scrap in hand.

Visual criticisms: the Cave Crystal props are so bright they hide the avatar (`09_...jpg`); many aliens spawn on cliff tops (y 16 to 70) where they cannot be reached; the avatar stands between the camera and the alien during a catch (`08`, `11`); station name signs draw over nearby aliens at 40 studs (`05`); the "Alien of the Week" chip and the weather chip overlap in World 2 (`11`); the long goal line is small at phone sizes (not measured this round).

## 5. Findings that need a decision or more work

1. **A part can assemble with nobody at its station.** Run 2's Life Pod sat at x1.0 for ten minutes because no Spark alien had been caught (all Spark aliens live in the Forest). The card now says so. A design fix (a guaranteed Spark alien in the tutorial, or a minimum crew speed) is the owner's call.
2. **Income variance is large.** One Epic caught early (Gloomoth, in the Cave at night) is worth about +300 a minute. Run 1 and run 2 differ by four minutes at the Life Pod for that reason alone.
3. **Weather gates stall.** Storm Shards need rain (34% chance per weather change). Suggest a pity rule: rain within N minutes once the Nav Array is the goal. Not built.
4. **Targets.** Thrusters finishes at 8 to 10 minutes, ahead of the 10 to 15 target; that felt right in play and I would move the target rather than slow it. The Life Pod target of 20 to 30 holds for both runs as paid; as *done* it holds only when the player has a Spark crew.

## 6. Visual and technical checks

| Item | Result |
|---|---|
| Otis at 40 studs, size 1.25 | staged, matched screenshots `05` and `06`: no gain. Size left as approved |
| Otis at 40 studs, outline | staged, `07` and `10`: findable. Built as the contextual outline (no added glow) |
| Otis lighter helmet rim | **Not done.** The rim is part of the uploaded texture; changing it needs a new upload, which is not authorised |
| Otis distinctive motion | **Not changed.** Motion cannot be judged from stills; needs film or a person |
| Catch targeting, articulated Otis (World 3) | staged: prompt, bar and catch all normal |
| Catch targeting, articulated Frostfang (World 2) | staged: caught (`11`) |
| Forced articulated load failure | staged: both models logged the refusal and loaded the two-part version; the fallback Otis was targeted and the bar opened (`08`) |
| Sounds at zero | staged: nine sound starts over two encounters, none audible (the UI group is at volume 0). Music and Ambience have their own sliders and were left on |
| Reduced Motion | staged: setting accepted, a session with catches ran with no errors. The amount of motion was not measured |
| Controller prompts and focus | **Blocked.** Studio does not accept synthetic gamepad presses as a gamepad (`GamepadEnabled` false). Needs a real controller |
| Ship panel interactions | played: pay, add parts, close, in both runs with no failure |
| World arrival feedback | **Blocked.** Teleports do not run from a local Studio place; needs the published QA places |
| Tutorial targets on unreachable ground | code only (see section 3) |
| Remaining UI clipping | one new overlap found (World 2 chips), not fixed |
| Production configuration startup | staged: clean (section 3) |
| Sprout Hopper complete on the pad | staged: 122 parts, no errors, recoloured |
| Icebreaker, cosmetics on the new ship, active pulse, snap effect, collider after flight, lift film | **Not done this round.** The new ships stay off in QA places until each has been looked at |
| Sounds | Cannot be heard through the tools. Every cue needs a person: Click, Back, Catch, Perfect, Miss, Wiggle, Fled, NewSpecies, RareEncounter, CrewAssign, ScrapCollect, PartStart, PartComplete, ShipComplete, world arrival |

## 7. Private alpha

- Four QA places build: `build/qa_world0.rbxl` to `qa_world3.rbxl` (Field HUD and the trial economy on; new ships off). `tools/qa_projects.py --check` passes.
- Isolation audit (code): `2026-12-24_round17_isolation_audit.md`. Data stores, messaging and receipts are per universe; teleports, Robux prompts, dev commands and analytics are guarded in code; the one leak (pass ownership) is closed in code.
- Owner steps, checklists and rollback: `PRIVATE_ALPHA_CHECKLIST.md`, `QA_EXPERIENCE.md`; phone (10 minutes), controller and two-player checklists: `ALPHA_TEST_SCRIPTS.md` sections 9 to 11; diagnostics: `QA_DIAGNOSTICS.md`.
- Release readiness, with P0 / P1 / P2 and the five stages: `RELEASE_READINESS.md`.

## 8. Verification

`./tools/check.sh` ends "check: all of CI's steps pass"; 1,782 headless tests pass, none fail; `analyze: clean`. Passing tests are not counted as verification of any feature above; each row says how it was seen.

## 9. Remaining defects

- P1: World 2 and 3 trial prices unplayed. A part can assemble with an empty station. Weather can stall the Nav Array. Aliens spawn on unreachable cliff tops. Combo count across a rejoin unseen on a server. No device, controller or sound check.
- P2: Cave Crystal glare; avatar in front of the alien during a catch; station signs over aliens; World 2 chip overlap; Otis rim; Icebreaker and the other ship follow-ups; "Resting" starts after about two minutes without input and halves crew income, which a waiting player may not expect.

## 10. Recommendations

1. Publish the four QA places privately and play run 1's route on a phone; the first number to check is Life Pod paid between 18 and 25 minutes.
2. Adopt for players, after QA: Life Pod 10,000, seats that fill themselves, the look-ahead goal card. These three removed the wall; the combo is a bonus on top.
3. Decide the empty-station rule (finding 5.1) before World 2 is tuned, because every later part has the same risk.
4. Add a weather pity rule for rain and blizzard materials.
5. Play Worlds 2 and 3 with the trial values before trusting them.

## 11. Owner actions

1. Publish `build/qa_world0..3.rbxl` as "Catch an Alien - Private QA" (private, steps in `PRIVATE_ALPHA_CHECKLIST.md`) and send the universe and place ids.
2. Run the phone, controller and two-player checklists.
3. Listen to the sound cues listed in section 6.
4. Add the lint step to the GitHub workflow (`WORKFLOW_CHANGE_PENDING.md`).
5. Decide: trial economy for players, Crew Combo length, Field HUD, new ships, the empty-station rule.
