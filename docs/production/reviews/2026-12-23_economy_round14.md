# Active-play bonus, Round 14 simulation study (A none, B current, C proposed)

Task T-R14-ECONOMY. Simulation only: no file under `src/` was read for writing or changed, no Studio, nothing committed. Tool: `tools/economy_r14.py`, run as `python3 -I tools/economy_r14.py --runs 30` (standard library only, 55 s on 8 workers, seeds 0 to 29, output identical on a second run).

## The three variants
| | catch bonus | crew boost |
|---|---|---|
| A none | none | none |
| B current (`data/ActiveBonus.luau`) | 8 s of crew income per wild catch | x1.25 for 90 s after a catch |
| C proposed | 4 s of crew income per wild catch | x1.2 for 60 s after a catch |

## What is modelled, and the exact assumptions
- The game model is the Round 12/13 one (`tools/economy_r12.py` `R12Player`, built on `balance.py`, `offline_study.py`, `economy_r11.py`), reused unchanged, reading the live data tables. Same as Round 13: offline cap 4 h at 50% income, the "Light Up Neon Nexus" midpoint module on, the free construction queue (one module can be paid ahead), 28-day limit.
- The bonus is the Round 12/13 implementation: the catch bonus is `seconds x the crew's current Scrap per second` added at the catch; the boost multiplies online crew income while `now - last catch <= window` (a catch refreshes it, it never stacks); offline income is never boosted. The simulated player catches wild aliens all the time, so every catch pays.
- World 3 scale: 2.0x (today's development scale) is the main table. A second World 3 table at 3.5x is the sensitivity row (Round 13's table said about 3.5x to 4x holds continuous play at 6 to 7 h). World 1 and World 2 do not depend on the World 3 scale, so they are reported once.
- Patterns: continuous (no breaks); 30 min/day (one 30-minute session at the start of each day); 3 x 10 min/day (sessions at hours 0, 8 and 16 of each day). 30 runs per cell, all 27 cells finished in every run (30/30).
- Time to complete a world is measured from the moment the player enters that world (its first run in the world) to its last module finishing. "Play h" is active play time only; "calendar d" is wall-clock days including time away. The first column of a daily pattern is quantised: a player who plays once a day can only finish on a session day, so calendar days cluster on whole numbers and a "0.5 day" difference is not resolvable. With p10 to p90 that wide, treat differences of under one day in the daily patterns as noise.
- Offline %: Scrap from offline income divided by all Scrap earned in that world (offline + online, bonus included), pooled over the runs. Catch bonus %: the Scrap paid by the 4 s or 8 s bonus, same denominator. Boost %: the extra Scrap the multiplier added, same denominator. "Boost on % of play": the average over runs of the share of active play time the boost was running.
- Session gap, defined precisely: inside one play session, the stretch of active play between two consecutive "things to buy or do" events. Events are a ship-module payment (Scrap and key materials put into the active or queued module) and a module finishing while the player is playing. A session start, a session end and a world change each close the current stretch; a stretch ended by the session ending counts (it means "nothing to buy until I left"). Zero-length stretches (an event the instant the session opens, such as spending the offline income on return) are dropped. Measured per run, then pooled: "gap med" is the median stretch over all stretches in that world; "longest/run" is each run's longest stretch, median over runs; "worst" is the single longest stretch in any run.

## Assumed, not modelled
Buying station slots, upgrades or shop items (the sim has none, so real gaps are shorter or equal); the Field Notes chain; resting in game; any player behaviour other than "catch constantly and follow the module order"; how the bonus feels (no sim can say). The real catch rate depends on skill, spawns and the capture bar; the sim's catch cadence is the Round 12 one.

## Results (real tool output)
Columns: play h = hours of active play, median (p10 to p90); calendar d = days, median (p10 to p90); gap columns in active minutes.


### World 1
| pattern | var | done | play h med (p10-p90) | calendar d med (p10-p90) | offline % | catch bonus % | boost % | boost on % of play | gap med min | gap longest/run (med) min | gap worst min |
|---|---|---|---|---|---|---|---|---|---|---|---|
| continuous | A none | 30/30 | 4.0 (3.7-4.3) | 0.17 (0.15-0.18) | 0.0 | 0.0 | 0.0 | 0 | 6.2 | 121.6 | 133.4 |
| continuous | B current | 30/30 | 2.6 (2.4-2.8) | 0.11 (0.10-0.12) | 0.0 | 29.3 | 13.4 | 100 | 6.5 | 72.8 | 82.9 |
| continuous | C proposed | 30/30 | 3.0 (2.7-3.2) | 0.13 (0.11-0.13) | 0.0 | 17.2 | 13.2 | 100 | 6.8 | 88.6 | 103.2 |
| 30 min/day | A none | 30/30 | 1.7 (1.2-1.9) | 3.01 (2.01-3.02) | 77.4 | 0.0 | 0.0 | 0 | 3.8 | 28.5 | 30.2 |
| 30 min/day | B current | 30/30 | 1.2 (1.2-2.0) | 2.01 (2.01-4.00) | 65.9 | 11.8 | 4.1 | 99 | 4.4 | 22.0 | 30.1 |
| 30 min/day | C proposed | 30/30 | 1.5 (1.2-2.0) | 3.00 (2.01-3.02) | 69.2 | 6.8 | 3.7 | 100 | 4.4 | 29.6 | 30.0 |
| 3 x 10 min/day | A none | 30/30 | 1.0 (0.8-1.4) | 2.00 (1.34-2.70) | 91.8 | 0.0 | 0.0 | 0 | 3.3 | 10.0 | 10.3 |
| 3 x 10 min/day | B current | 30/30 | 0.9 (0.7-1.3) | 1.67 (1.33-2.37) | 85.4 | 5.3 | 1.7 | 99 | 3.3 | 10.0 | 10.1 |
| 3 x 10 min/day | C proposed | 30/30 | 0.9 (0.8-1.3) | 1.67 (1.34-2.67) | 88.2 | 2.7 | 1.4 | 99 | 3.3 | 10.0 | 10.1 |

### World 2
| pattern | var | done | play h med (p10-p90) | calendar d med (p10-p90) | offline % | catch bonus % | boost % | boost on % of play | gap med min | gap longest/run (med) min | gap worst min |
|---|---|---|---|---|---|---|---|---|---|---|---|
| continuous | A none | 30/30 | 5.9 (5.5-6.2) | 0.25 (0.23-0.26) | 0.0 | 0.0 | 0.0 | 0 | 7.0 | 144.4 | 159.4 |
| continuous | B current | 30/30 | 3.6 (3.3-3.8) | 0.15 (0.14-0.16) | 0.0 | 30.2 | 13.6 | 100 | 7.4 | 86.7 | 95.7 |
| continuous | C proposed | 30/30 | 4.3 (4.0-4.6) | 0.18 (0.16-0.19) | 0.0 | 17.2 | 13.5 | 100 | 7.7 | 104.7 | 115.9 |
| 30 min/day | A none | 30/30 | 1.5 (1.1-1.6) | 3.00 (2.00-3.00) | 79.3 | 0.0 | 0.0 | 0 | 3.3 | 25.9 | 30.3 |
| 30 min/day | B current | 30/30 | 1.2 (1.0-1.6) | 2.01 (2.00-3.00) | 65.6 | 12.4 | 4.2 | 100 | 3.3 | 20.8 | 30.2 |
| 30 min/day | C proposed | 30/30 | 1.2 (1.0-1.6) | 2.98 (2.00-3.00) | 71.2 | 6.5 | 3.6 | 100 | 2.9 | 24.6 | 30.2 |
| 3 x 10 min/day | A none | 30/30 | 0.8 (0.7-1.2) | 1.67 (1.30-2.33) | 92.0 | 0.0 | 0.0 | 0 | 2.8 | 10.0 | 10.1 |
| 3 x 10 min/day | B current | 30/30 | 0.8 (0.7-1.2) | 1.67 (1.33-2.37) | 85.3 | 5.7 | 1.7 | 99 | 2.8 | 10.0 | 10.1 |
| 3 x 10 min/day | C proposed | 30/30 | 0.8 (0.7-1.2) | 1.67 (1.33-2.37) | 87.9 | 3.0 | 1.4 | 99 | 2.8 | 10.0 | 10.1 |

### World 3 at World 3 scale 2x
| pattern | var | done | play h med (p10-p90) | calendar d med (p10-p90) | offline % | catch bonus % | boost % | boost on % of play | gap med min | gap longest/run (med) min | gap worst min |
|---|---|---|---|---|---|---|---|---|---|---|---|
| continuous | A none | 30/30 | 6.7 (6.1-7.3) | 0.28 (0.25-0.31) | 0.0 | 0.0 | 0.0 | 0 | 36.6 | 98.9 | 120.0 |
| continuous | B current | 30/30 | 3.8 (3.4-4.3) | 0.16 (0.14-0.18) | 0.0 | 39.4 | 11.9 | 100 | 16.4 | 54.9 | 78.3 |
| continuous | C proposed | 30/30 | 4.6 (4.2-4.8) | 0.19 (0.17-0.20) | 0.0 | 25.2 | 12.3 | 100 | 21.4 | 67.0 | 93.9 |
| 30 min/day | A none | 30/30 | 1.8 (1.6-2.1) | 3.99 (3.00-4.00) | 81.0 | 0.0 | 0.0 | 0 | 0.8 | 29.8 | 30.1 |
| 30 min/day | B current | 30/30 | 1.7 (1.3-1.9) | 3.01 (2.99-3.99) | 66.6 | 13.2 | 3.9 | 100 | 1.0 | 29.7 | 30.1 |
| 30 min/day | C proposed | 30/30 | 1.8 (1.5-2.2) | 3.99 (3.00-4.10) | 71.2 | 7.3 | 3.5 | 100 | 0.9 | 29.8 | 30.1 |
| 3 x 10 min/day | A none | 30/30 | 0.7 (0.4-1.1) | 1.34 (0.67-2.00) | 91.7 | 0.0 | 0.0 | 0 | 0.6 | 10.0 | 10.1 |
| 3 x 10 min/day | B current | 30/30 | 0.7 (0.4-0.9) | 1.33 (0.67-1.67) | 84.0 | 6.4 | 1.8 | 99 | 0.6 | 10.0 | 10.1 |
| 3 x 10 min/day | C proposed | 30/30 | 0.7 (0.5-0.9) | 1.34 (0.97-1.67) | 87.3 | 3.3 | 1.5 | 99 | 0.6 | 10.0 | 10.1 |

### World 3 at World 3 scale 3.5x
| pattern | var | done | play h med (p10-p90) | calendar d med (p10-p90) | offline % | catch bonus % | boost % | boost on % of play | gap med min | gap longest/run (med) min | gap worst min |
|---|---|---|---|---|---|---|---|---|---|---|---|
| continuous | A none | 30/30 | 10.5 (9.9-11.5) | 0.44 (0.41-0.48) | 0.0 | 0.0 | 0.0 | 0 | 61.1 | 159.9 | 189.8 |
| continuous | B current | 30/30 | 6.0 (5.4-6.5) | 0.25 (0.22-0.27) | 0.0 | 39.4 | 11.9 | 100 | 33.1 | 86.2 | 107.4 |
| continuous | C proposed | 30/30 | 7.4 (6.6-7.9) | 0.31 (0.27-0.33) | 0.0 | 25.3 | 12.3 | 100 | 39.7 | 107.7 | 126.3 |
| 30 min/day | A none | 30/30 | 2.8 (2.4-3.3) | 5.99 (4.99-6.99) | 80.5 | 0.0 | 0.0 | 0 | 0.9 | 30.0 | 30.1 |
| 30 min/day | B current | 30/30 | 2.4 (2.1-2.9) | 4.99 (4.00-5.99) | 66.2 | 13.4 | 4.0 | 100 | 1.3 | 30.0 | 30.2 |
| 30 min/day | C proposed | 30/30 | 2.6 (2.3-2.9) | 5.01 (4.99-5.99) | 71.9 | 7.1 | 3.4 | 100 | 1.2 | 30.0 | 30.2 |
| 3 x 10 min/day | A none | 30/30 | 1.2 (0.9-1.5) | 2.34 (1.67-2.70) | 91.9 | 0.0 | 0.0 | 0 | 1.1 | 10.1 | 10.1 |
| 3 x 10 min/day | B current | 30/30 | 1.2 (0.9-1.4) | 2.33 (1.67-2.70) | 84.6 | 6.1 | 1.8 | 99 | 1.2 | 10.1 | 10.2 |
| 3 x 10 min/day | C proposed | 30/30 | 1.2 (0.9-1.5) | 2.33 (1.67-2.74) | 87.7 | 3.2 | 1.5 | 99 | 1.2 | 10.1 | 10.2 |

## Headline: 30 minutes a day (calendar days, median; offline share of all Scrap)
| world | A none | B current | C proposed |
|---|---|---|---|
| World 1 | 3.0 d, 77.4% offline | 2.0 d, 65.9% | 3.0 d, 69.2% |
| World 2 | 3.0 d, 79.3% | 2.0 d, 65.6% | 3.0 d, 71.2% |
| World 3 at 2x | 4.0 d, 81.0% | 3.0 d, 66.6% | 4.0 d, 71.2% |
| World 3 at 3.5x | 6.0 d, 80.5% | 5.0 d, 66.2% | 5.0 d, 71.9% |

Continuous play, World 3, play hours: at 2x A 6.7, B 3.8, C 4.6; at 3.5x A 10.5, B 6.0, C 7.4.

## Answers
**Does C keep the feel of being rewarded while inflating less than B?** On the numbers, C inflates clearly less and still pays for catching. Continuous play is shortened by about 30% under C against about 43% under B (World 3, either scale), and the whole bonus (catch plus boost) is about 10.8% of a 30-min/day player's World 3 Scrap under C against 17.1% under B (7.3 + 3.5 and 13.2 + 3.9 from the table). In every daily cell C sits between A and B. The simulation cannot say whether 4 s feels like a reward: it only says the payout is half of B's. Be careful with one finding: the boost is on for 99 to 100% of play time in every active cell for both B and C, because a player who keeps catching never lets it lapse. So neither boost is an event the player feels; both are a permanent raise of 25% (B) or 20% (C) while playing. All of the "feel" has to come from the per-catch payout. C halves that, so if the 8 s bonus was what made catches feel good, C is a risk; the sim cannot test it.

**Where each variant breaks the two Round 13 targets** (World 3: continuous play about 6 to 7 h; the 30 min/day player about 4 days):
| variant | World 3 at 2x | World 3 at 3.5x |
|---|---|---|
| A none | meets both (6.7 h, 4.0 d) | too slow on both (10.5 h, 6.0 d) |
| B current | too fast on both (3.8 h, 3.0 d) | continuous meets (6.0 h); daily too slow (5.0 d) |
| C proposed | continuous too fast (4.6 h); daily meets (4.0 d) | continuous just over (7.4 h); daily too slow (5.0 d) |

Round 13's point stands for C as well: no single scale meets both targets, because the bonus helps the continuous player far more than the daily one (continuous play cut by 30 to 43%, the 30 min/day player by 0 to 1 day). With C, a scale between 2x and 3.5x (about 3x, not simulated here) is the likely place where continuous play lands near 6 to 7 h; the daily player would then sit near 4 to 5 days.

**Session gaps.** The gap measure barely separates the variants. For the daily patterns the longest stretch per run is the whole session (29.7 to 30.0 min for 30-min sessions, 10.0 to 10.1 min for the 10-minute ones) in A, B and C alike: the typical run has at least one session in World 3 with nothing to buy or finish, because modules cost more than a short session earns and the offline income is spent the moment the session opens (a zero-length gap, not counted). That is a finding about the economy, not about the bonus. For continuous play the bonus shortens the empty stretches simply by making the player richer (World 3 at 2x: longest-per-run median 98.9 min in A, 54.9 in B, 67.0 in C). The median stretch (0.6 to 1.3 min in World 3 daily patterns) is dominated by a payment followed by a completion a moment later and says little.

**Recommendation.** Prefer C over B as the starting point: it keeps a visible per-catch payout and cuts the inflation by roughly a third on continuous play and by about 40% of the bonus Scrap on the daily player. Then pick the World 3 scale for C by simulation (try 2.5x, 3x, 3.25x) rather than carrying over the scale chosen for B, and decide what the bonus is for. If it is a feel tool, the always-on boost is wasted: a short, strong, visible boost that actually lapses (not tested here) would be felt more at a smaller total cost than a long weak one. If it is a pacing tool, the offline share is the lever to watch: it falls from about 81% (A) to 71% (C) and 67% (B) for the 30 min/day player, so the bonus does shift reward toward playing, as intended.

**Evidence still missing.** (1) Real catch cadence and the real share of catches that pay: the sim catches nonstop. (2) Whether 4 s and 1.2x are noticeable in play: only a Studio playtest or a player test answers this. (3) The 3x and nearby scale runs for C and a boost that lapses. (4) Slot, upgrade and shop purchases in the gap measure. (5) Larger runs for the daily patterns, whose calendar days are quantised. (6) Nothing here tests the server path of the bonus; it was untested in Studio at Round 13 and is untested here.
