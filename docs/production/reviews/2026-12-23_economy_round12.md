# Economy, Round 12 (2026-12-23)

**Every number in this note is SIMULATION** (`tools/economy_r12.py`, 20 seeds per cell, 28-day horizon, 3 worlds in sequence, the free construction queue on). No Studio, device or server test was run. Raw data: `docs/production/reviews/r12_data/economy_r12.json` (the grid) and `economy_r12_catch8.json` (one option added after the first pass). Reproduce: `python3 -I tools/economy_r12.py --runs 20 --output <file>` (about 6 min on a busy machine). The sim is a floor for time (Field Notes and the rest of the game are not modelled; see `tools/offline_study.py`).

## What changed in the game data (the only changes)

1. `src/shared/data/Modules.luau`: `DevScrapScale = { [3] = 2 }` multiplies every World 3 module Scrap cost when the table is built ("dev testing, owner approved 2026-12-23"). **Revert: change the 2 to 1.** `Modules.DevScrapScale` is exported so a spec or tool can judge the unscaled rows. The Python tools read the unscaled rows and apply their own scale, so nothing is double counted.
2. New World 3 module `CityGrid`, "Light Up Neon Nexus", placed after the Link Array and before the Nexus Engine: 500,000 Scrap (1,000,000 at 2x), 5 Surge Cells (an Any node), 600 s assembly, Spark job. The Nexus Engine drops from 1,000,000 to 500,000: combined cost unchanged (1,000,000 live, 2,000,000 at 2x). Weights now .10/.12/.18/.20/.15/.25 (sum 1). Added with it: ship slot (`data/Camp`: a cyan deck-light ring over the hull), storage bonus 20 (`data/Storage`; a spec requires every module to have one), string `MODULE_CityGrid`.
3. City restoration: finishing CityGrid lights the whole city. `data/CityAlive` gets `GridModule` and `GridPoints` (PerModule 3 to 2 because six modules exist now); `CityAliveMath.Score` takes `gridLit`; `StageFor` takes `holdTop`, so the top stage (every window, roof beacon) needs this module and Field Notes alone stops one short. Driven by the profile's saved module state, which the client already receives.
4. A latent bug fixed in `CityAliveRenderer`: it read `Modules[Data.WorldId]` (nil), so no finished module ever counted toward the city. It now reads `Modules.Worlds[...]`.
5. Specs updated: `WorldRuleMath` (strictly rising costs no longer holds with a split; the 2.5 to 3.3 M target is judged unscaled), `TinkerMath` (six parts), `CityAliveMath` (grid cases). The full suite is 1577 passed, 0 failed; `./tools/analyze.sh` clean; data and string lints clean.

Not changed: `Config.OfflineCapSeconds`, the offline rate, any active reward, any other world.

## Where the longest saving stretch is

At 2x the Nexus Engine is the longest single saving (2,000,000) and the Link Array the next (1,600,000). The split makes it two 1,000,000 stretches, so the longest remaining stretch is the Link Array. Measured effect of the midpoint (T2, no other change): at 4 h and 50% the 30 min/day player's longest active stretch with nothing to buy drops from 42 to 33 min and the continuous player's from 108 to 98 min; for the 10 and 15 min/day players it is flat (18 to 20, 29 to 27) because their longest gap is a different module and they sleep through the Engine's 2 h assembly. World 3 time rises by 0 to 0.6 day for daily players (one more assembly and key run). **The midpoint helps the payoff rhythm and the city, not the total time.** To help the short-session player, the next cut should be the Link Array (1.6 M at 2x), not the Engine.

## Results

Definitions: *meaningful reward* = a module payment or a module completion (world arrivals, slot unlocks and first catches are not counted, so these frequencies are a floor). *Waiting* = active minutes spent earning toward something not yet affordable. *Return after a full day away* = the Scrap of one offline payout in minutes of that world's own active income. Short session = 10 and 15 min/day.

### T1. World 3 (2x), midpoint on: days / active minutes by offline rate and active option

| Active option | Offline | 10 min/day | 15 min/day | 30 min/day | 60 min/day | continuous |
|---|---|---|---|---|---|---|
| none | 25% | 7.9 d / 82 m [19/20] | 8.3 d / 118 m | 5.5 d / 163 m | 3.8 d / 223 m | 6.6 h |
| none | 50% | 4.2 d / 45 m | 4.9 d / 69 m | 4.0 d / 114 m | 3.0 d / 184 m | 6.6 h |
| catch8 | 25% | 6.6 d / 69 m | 7.0 d / 100 m | 4.7 d / 139 m | 3.0 d / 178 m | 4.1 h |
| catch8 | 50% | 3.5 d / 39 m | 4.3 d / 62 m | 3.6 d / 104 m | 2.5 d / 147 m | 4.1 h |
| catch15 | 25% | 6.1 d / 64 m | 6.3 d / 89 m | 4.2 d / 125 m | 2.5 d / 157 m | 3.3 h |
| catch15 | 50% | 3.1 d / 35 m | 3.5 d / 51 m | 3.2 d / 96 m | 2.1 d / 128 m | 3.3 h |
| boost | 25% | 7.3 d / 77 m | 7.5 d / 105 m | 5.0 d / 147 m | 3.3 d / 201 m | 5.0 h |
| boost | 50% | 3.5 d / 38 m | 4.3 d / 62 m | 3.6 d / 108 m | 2.5 d / 146 m | 5.0 h |
| combo | 25% | 6.7 d / 70 m | 6.6 d / 97 m | 4.5 d / 135 m | 2.8 d / 170 m | 3.7 h |
| combo | 50% | 3.6 d / 39 m | 3.8 d / 55 m | 3.5 d / 103 m | 2.4 d / 141 m | 3.7 h |

### T2. Midpoint on vs off (no active change), World 3 days / longest active stretch between meaningful events (min, mean of per-run longest)

| Offline | Midpoint | 10 min/day | 15 min/day | 30 min/day | 60 min/day | continuous |
|---|---|---|---|---|---|---|
| 25% | without | 7.9 d / 26 m | 7.8 d / 32 m | 5.3 d / 52 m | 3.8 d / 62 m | 0.3 d / 108 m |
| 25% | with | 7.9 d / 23 m | 8.3 d / 35 m | 5.5 d / 44 m | 3.8 d / 59 m | 0.3 d / 98 m |
| 50% | without | 3.6 d / 18 m | 4.7 d / 29 m | 4.0 d / 42 m | 3.0 d / 64 m | 0.3 d / 108 m |
| 50% | with | 4.2 d / 20 m | 4.9 d / 27 m | 4.0 d / 33 m | 3.0 d / 61 m | 0.3 d / 98 m |

### T3. Offline share of Scrap income in World 3, and the return after a full day away (in minutes of that world's active play it equals), midpoint on

| Active option | Offline | 10 min/day | 15 min/day | 30 min/day | 60 min/day |
|---|---|---|---|---|---|
| none | 25% | 85% / 59 m | 80% / 58 m | 67% / 60 m | 50% / 59 m |
| none | 50% | 92% / 119 m | 89% / 114 m | 81% / 122 m | 66% / 123 m |
| catch8 | 25% | 76% / 33 m | 69% / 32 m | 53% / 33 m | 35% / 33 m |
| catch8 | 50% | 85% / 64 m | 82% / 63 m | 69% / 65 m | 53% / 68 m |
| catch15 | 25% | 69% / 24 m | 62% / 23 m | 44% / 24 m | 26% / 23 m |
| catch15 | 50% | 81% / 46 m | 76% / 46 m | 61% / 46 m | 44% / 48 m |
| boost | 25% | 79% / 40 m | 74% / 39 m | 58% / 40 m | 39% / 39 m |
| boost | 50% | 88% / 80 m | 84% / 78 m | 73% / 81 m | 57% / 79 m |
| combo | 25% | 73% / 29 m | 66% / 29 m | 49% / 29 m | 32% / 29 m |
| combo | 50% | 84% / 57 m | 80% / 58 m | 67% / 59 m | 50% / 57 m |

### T4. Meaningful rewards (payments + completions), World 3, midpoint on, 4 h at 50%

| Active option | Profile | Events in W3 | Longest gap between two (active min, mean of runs) | Longest wall wait (days) | Sessions with at least one event | Events per session | Median min to first event in a session | Active Scrap per active minute (World 3) |
|---|---|---|---|---|---|---|---|---|
| none | 10 min/day | 12.0 | 20 | 2.0 | 75% | 1.57 | 0.2 | 9498 |
| none | 15 min/day | 12.0 | 27 | 1.8 | 85% | 1.84 | 0.2 | 10243 |
| none | 30 min/day | 12.0 | 33 | 1.1 | 98% | 2.58 | 0.2 | 11395 |
| catch8 | 10 min/day | 12.0 | 16 | 1.7 | 75% | 1.68 | 0.2 | 16427 |
| catch8 | 15 min/day | 12.0 | 24 | 1.6 | 83% | 2.07 | 0.2 | 17706 |
| catch8 | 30 min/day | 12.0 | 33 | 1.1 | 96% | 2.63 | 0.2 | 18999 |
| catch15 | 10 min/day | 12.0 | 15 | 1.7 | 76% | 1.77 | 0.2 | 23067 |
| catch15 | 15 min/day | 12.0 | 17 | 1.2 | 94% | 2.13 | 0.2 | 25051 |
| catch15 | 30 min/day | 12.0 | 30 | 1.0 | 100% | 2.84 | 0.2 | 25177 |
| boost | 10 min/day | 12.0 | 15 | 1.6 | 80% | 1.64 | 0.2 | 13429 |
| boost | 15 min/day | 12.0 | 20 | 1.4 | 89% | 2.09 | 0.2 | 14529 |
| boost | 30 min/day | 12.0 | 32 | 1.1 | 99% | 2.75 | 0.2 | 16028 |
| combo | 10 min/day | 12.0 | 16 | 1.7 | 79% | 1.61 | 0.2 | 18601 |
| combo | 15 min/day | 12.0 | 20 | 1.3 | 90% | 2.06 | 0.2 | 19902 |
| combo | 30 min/day | 12.0 | 30 | 1.0 | 99% | 2.75 | 0.2 | 20135 |

### T5. Progression per world (days; hours for continuous), midpoint on, 4 h at 50%: today vs combo vs catch15

| Active option | Profile | World 1 | World 2 | World 3 |
|---|---|---|---|---|
| none | 10 min/day | 6.0 d | 5.7 d | 4.2 d |
| none | 15 min/day | 4.5 d | 3.9 d | 4.9 d |
| none | 30 min/day | 2.8 d | 2.8 d | 4.0 d |
| none | 60 min/day | 2.0 d | 2.1 d | 3.0 d |
| none | continuous | 4.0 h | 5.8 h | 6.6 h |
| combo | 10 min/day | 5.9 d | 6.4 d | 3.6 d |
| combo | 15 min/day | 4.4 d | 4.3 d | 3.8 d |
| combo | 30 min/day | 2.4 d | 2.6 d | 3.5 d |
| combo | 60 min/day | 1.4 d | 1.8 d | 2.4 d |
| combo | continuous | 2.6 h | 3.6 h | 3.7 h |
| catch15 | 10 min/day | 5.9 d | 6.4 d | 3.1 d |
| catch15 | 15 min/day | 4.4 d | 4.2 d | 3.5 d |
| catch15 | 30 min/day | 2.3 d | 2.6 d | 3.2 d |
| catch15 | 60 min/day | 1.1 d | 1.9 d | 2.1 d |
| catch15 | continuous | 2.4 h | 3.3 h | 3.3 h |

### T6. Waiting (active minutes spent earning toward something not yet affordable), World 3, midpoint on

| Active option | Offline | 10 min/day | 30 min/day | continuous |
|---|---|---|---|---|
| none | 25% | 66 m (81%) | 138 m (85%) | 378 m (95%) |
| none | 50% | 21 m (46%) | 94 m (82%) | 378 m (95%) |
| catch15 | 25% | 48 m (75%) | 103 m (82%) | 181 m (91%) |
| catch15 | 50% | 15 m (43%) | 78 m (81%) | 181 m (91%) |
| combo | 25% | 55 m (79%) | 116 m (86%) | 206 m (92%) |
| combo | 50% | 18 m (45%) | 85 m (83%) | 206 m (92%) |

## Reading the tables

- **25% offline hurts exactly the players it should protect.** The 10 min/day player takes 7.9 days through World 3 at 25% against 4.2 at 50%, and a return after a day pays about 59 minutes of active play against 119. 25% also shrinks the offline share of income only slightly (92% to 85% for that player): nothing is gained for active play. Keep 4 h at 50%.
- **Active rewards barely speed up daily players, because their Scrap is mostly offline.** At 50%, the 30 min/day player is 81% offline; even the strongest option (15 s of crew income per catch) moves World 3 from 4.0 to 3.2 days. The continuous player is where it bites (6.6 h to 3.3 h). So "active play substantially more rewarding" shows up as Scrap per active minute (+77% to +120% in T4) and larger numbers per catch, not as a shorter calendar for dailies.
- **The return stays good.** With the recommended option, one full day away still pays 59 minutes of that world's active income (T3); it was 122 today because active income was low. The share of income that is offline for the 30 min/day player falls from 81% to 67%, which is the point.
- **Short sessions:** with any option, 79 to 90% of 10 and 15 min sessions contain a payment or completion (75 to 85% today). Most of the rest are the days when a queued module is still assembling.
- **Waiting:** 80 to 95% of active time in World 3 is "earning toward the next purchase" for every player; that is the shape of a Scrap game, and the combo only shortens it (30 min/day 94 to 85 min in World 3).

## Recommendation

Keep **4 h at 50%** (as set for dev testing) and add **"combo"**: each catch also pays 8 seconds of the crew's current Scrap income, and the crew earns x1.25 for 90 seconds after any catch (a visible HUD "Crew boost" chip while it lasts).

Why this and not the stronger ones:
- A flat per-catch price is under 1% of World 3 income, so catching feels worthless after World 1; scaling the catch to income keeps the number on screen meaningful in every world.
- The x1.25 window rewards continuing to catch without a sudden loss at the end of a session (it fades 90 s after the last catch) and does not touch offline income or assembly speed.
- It is the middle: +77% Scrap per active minute, offline share 81% to 67% (30 min/day), a day away worth about an hour of play.

Cost: World 3 is faster. 30 min/day: 4.0 to 3.5 days; 60 min/day 3.0 to 2.4; continuous 6.6 h to 3.7 h, below the 6 to 7 h target from Round 8; World 1 for the 60 min/day player 2.0 to 1.4 days. If those targets matter, the same change needs World 3 costs raised again (about 1.7x on top of the 2x) or the bonus cut to 4 s; the sim can price either. `catch15` alone is the strongest (continuous 3.3 h) and `boost` alone the weakest (5.0 h; the hidden multiplier is also the least visible to a player). Implementation needs server code (`Services/Economy` catch payout and a last-catch timestamp, not saved) and a HUD chip; none was written in this round.

## Critical notes

- **Repetitive:** the Nexus Engine's 2,000,000 save-up and its 2 h assembly in a row is the weakest stretch of the world; with the midpoint the player still waits through a 2 h assembly right before the launch. Consider a shorter final assembly (about 1 h) now that the lights-on moment is earlier.
- **Confusing:** the Ship panel will show six rows for World 3 and five for the rest; the "Modules 3 / 5" pill and the ship bar ticks are data driven, but the owner should look at it in Studio. Unverified: the ship slot ring versus the hull model, and the city stage change (code is spec-tested only, no Studio check was made).
- **Fuller city visual (not built, about 150 more lines):** a one-time "lights on" ripple that wakes elements in order along the street over 3 s, with a sign line reading the module's name, and a skyline glow raised through `LightingDirector`.
- **Changes needed in files I do not own:** none found. `ShipScreen`, `Hud` ship ticks, `Economy.shipPercent` and `ModuleQueue` iterate the module list; `Launch` completion was not read in full and should be checked by its owner for any hard-coded count of 5.
