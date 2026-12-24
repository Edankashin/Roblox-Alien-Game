# Economy Round 17: calibrated human-pace model, Life Pod price study, Crew Combo, wall audit, Trial A

**SIMULATION ONLY.** Nothing in this note is an observation of real players, and nothing here has been applied to the game. Every number below comes from `tools/economy_r17.py` (run with `python3 -I tools/economy_r17.py all --runs 80`), a compact model calibrated to one genuine fresh-save run. The model has not been verified against any other real play. Section 8 lists what was assumed and what is unverified. Charts are in `docs/production/reviews/r17_media/econ/` (`cumulative_scrap.png`, `milestones.png`).

## 0. Summary

- The old sim (tools/economy_r16.py) was about 3x too fast early on (Thrusters paid at 2.9 min against 8.4 real). The new model reproduces the observed first 12 minutes (first catch, Hull Frame, tutorial end, Thrusters) within 7% on timings, 17% on the tutorial balance and 2% on the tutorial crew income, once worker speed is scaled to 0.72 of the tables (`crew_eff`). Crew income at Thrusters done is still 38% too high. See section 1.
- Under that model, the live tables (Life Pod 45,000) give: Life Pod paid at about 65 active minutes, World 1 ship done at about 7 active hours, World 2 done at about 17.6 h, World 3 done at about 31 h (cumulative). That is for a non-paying player in one unbroken sitting. Section 4 lists 13 flagged walls.
- Life Pod price alone is a weak lever below about 12,500: with 9 Cave Crystals the key gate (crystals only at night, 3 nodes, 180 s respawn) holds Life Pod paid near 30 minutes whether it costs 7,500 or 10,000. Only `keyCount` 9 to 6 moves it (paid about 31 to 25 min at 7,500).
- The bigger walls are later: Nav Array (180,000 and 12 Storm Shards in rain), Engine Core (600,000 and the Warden chain), and everything from World 2 on, where the live Scrap prices are 5 to 20 times what the calibrated crew earns in the target time.
- Trial A (section 5) meets the owner targets in the model: Thrusters done at about 13 min, Life Pod paid 25 / done 28 min, Nav Array paid about 50 min, World 1 ship complete about 90 min (93 median [73 .. 163] in the trial table, 88 in the sensitivity seed set), World 2 about 2.1 h after arriving, World 3 about 2.4 h after arriving (3.3 h with the x1.4 World 3 variant).
- Crew Combo 30 s adds about 25% Scrap on top of crew income for a continuous player (20% of all Scrap), cuts the World 1 ship time by about 17%, and is only 4% of Scrap for a 25 min/day player (offline income is 77 to 80% of their Scrap).

## 1. Calibration

Observed (one genuine run, a non-paying player, ActiveBonus ON): first catch 1:10; Hull Frame paid 2:54, done about 3:20; tutorial complete about 6:10 holding 1,880 Scrap with crew income 156 Scrap/min; Thrusters paid 8:21, done about 11:50; then about 156/min idle (the 4.7 h figure is arithmetic on that rate, not an observation) and about 280/min in one short actively-catching stretch.

How the model works (details in the script docstring and `P` table): a 1-second-resolution clock with the 180 s day / 90 s night cycle and random weather; every action costs time (find and reach an alien about 17 s, catch UI about 9 s, a crew look every 6 catches about 14 s, travel between biomes 16 s, a key node 24 s, paying a part 14 s); the catch bar is a per-sweep hit probability scaled from the real zone widths; tier odds, luck (night +25%, pity +5% per Rare-less catch), overlays, size bands, fusion (4 duplicates per level), job rules (Gather commons only; slots 1, 2, 3 by Thrusters and Nav Array; Tinker in World 3), key-node respawns with night / rain / blizzard windows, the Field Notes chain (including the weather Epic) gating the Warden's Core, a queue of one part, offline income at 50% for up to 4 h, assembly on the wall clock at 1 + the station crew's speed. The tutorial is a scripted timeline whose dwell times are fitted to the observed run (so its first four rows are fitted by construction, not predicted).

### 1a. Fit used for everything below (crew_eff 0.72, ActiveBonus ON)

Runs: 100. Observed = the one genuine run; model = median over runs (p10 .. p90). fit = model median / observed - 1.

| quantity | observed | model median | p10 .. p90 | fit | basis |
|---|---|---|---|---|---|
| first catch | 1:10 | 1:09 | 1:04 .. 1:14 | -1% | scripted dwell (fitted) |
| Hull Frame paid | 2:54 | 2:44 | 2:37 .. 2:51 | -6% | scripted dwell (fitted) |
| Hull Frame done | 3:20 | 3:13 | 3:07 .. 3:20 | -3% | fitted dwell + 30 s assembly at 1x |
| tutorial end | 6:10 | 6:04 | 5:57 .. 6:14 | -1% | fitted (5 catches and the Forest walk) |
| Scrap held at tutorial end | 1,880 | 1555 | 1055 .. 2157 | -17% | predicted: codex, plates, gift, crew, bonus |
| crew income at tutorial end (Scrap/min) | 156 | 153 | 86 .. 217 | -2% | predicted: which species were caught |
| Thrusters paid | 8:21 | 8:56 | 7:58 .. 10:15 | +7% | predicted |
| Thrusters done | 11:50 | 12:36 | 10:23 .. 14:18 | +7% | predicted (420 s at the crew speed) |
| crew income when Thrusters done (Scrap/min) | 156 | 216 | 150 .. 302 | +38% | predicted: observed "156/min idle" after Thrusters |

Share of runs holding at least 1,880 Scrap at tutorial end: 22%; share with crew income >= 140/min: 53%.
Earn rate while actively catching, active minutes 7-11.5 (after the tutorial, slots still 1 per station: the stretch the observed ~280/min most plausibly describes); crew income + catch pay, no codex/quests, bonus ON, Scrap per minute: median 273, p10 .. p90 186 .. 372 (observed ~280 in one short stretch).
Earn rate while actively catching, active minutes 12-22 (after Thrusters complete (2 slots per station), crew growing); crew income + catch pay, no codex/quests, bonus ON, Scrap per minute: median 559, p10 .. p90 375 .. 795 (observed ~280 in one short stretch).
Catches per active minute over the first 26 active minutes: 0.95.

### 1b. Reading the fit

- Fitted by construction (scripted dwell): first catch, Hull paid, Hull done, tutorial end. Within 6%.
- Predicted: Scrap held at tutorial end is 17% under the observed 1,880 (the model median is 1,555; 22% of runs hold 1,880 or more). The observed run most likely had a lucky first-catch codex payout. Thrusters paid and done are +7%. Crew income at tutorial end is on target by the choice of `crew_eff`.
- Active earn rate 7 to 11.5 min: model 273 vs observed about 280 (a one-stretch figure), so the per-catch pay is about right.
- **Not within 15%:** crew income when Thrusters completes is 216 vs the observed 156 (+38%). The observed crew did not grow in the minutes after the tutorial; the model's does (it re-seats a Rare or better at once and looks at the crew every 6 catches). Scaling workers to 0.5 would fit that row but would then be about 30% low at tutorial end. Section 6 shows Trial A at 0.5, 0.72 and 1.0 so the effect is visible. The long-run crew growth is therefore the largest unverified quantity in this study.
- Nominal variant (tables as written, `crew_eff` 1.0) for comparison:

Runs: 100. Observed = the one genuine run; model = median over runs (p10 .. p90). fit = model median / observed - 1.

| quantity | observed | model median | p10 .. p90 | fit | basis |
|---|---|---|---|---|---|
| first catch | 1:10 | 1:09 | 1:04 .. 1:14 | -1% | scripted dwell (fitted) |
| Hull Frame paid | 2:54 | 2:44 | 2:37 .. 2:51 | -6% | scripted dwell (fitted) |
| Hull Frame done | 3:20 | 3:13 | 3:06 .. 3:20 | -3% | fitted dwell + 30 s assembly at 1x |
| tutorial end | 6:10 | 6:04 | 5:57 .. 6:14 | -1% | fitted (5 catches and the Forest walk) |
| Scrap held at tutorial end | 1,880 | 1770 | 1248 .. 2434 | -6% | predicted: codex, plates, gift, crew, bonus |
| crew income at tutorial end (Scrap/min) | 156 | 213 | 120 .. 302 | +37% | predicted: which species were caught |
| Thrusters paid | 8:21 | 8:35 | 7:58 .. 9:43 | +3% | predicted |
| Thrusters done | 11:50 | 11:48 | 9:50 .. 13:00 | -0% | predicted (420 s at the crew speed) |
| crew income when Thrusters done (Scrap/min) | 156 | 300 | 180 .. 420 | +92% | predicted: observed "156/min idle" after Thrusters |

Share of runs holding at least 1,880 Scrap at tutorial end: 41%; share with crew income >= 140/min: 64%.
Earn rate while actively catching, active minutes 7-11.5 (after the tutorial, slots still 1 per station: the stretch the observed ~280/min most plausibly describes); crew income + catch pay, no codex/quests, bonus ON, Scrap per minute: median 358, p10 .. p90 223 .. 505 (observed ~280 in one short stretch).
Earn rate while actively catching, active minutes 12-22 (after Thrusters complete (2 slots per station), crew growing); crew income + catch pay, no codex/quests, bonus ON, Scrap per minute: median 731, p10 .. p90 516 .. 999 (observed ~280 in one short stretch).
Catches per active minute over the first 26 active minutes: 0.95.

## 2. Life Pod price study (non-paying, ActiveBonus OFF, Crew Combo OFF, live Life Pod keys 9 and assembly 3,600 s)

"Active minutes" for the unbroken sitting; persona rows show active minutes and the calendar day (days elapsed). "blocked on Scrap" is the share of active time when the next part's Scrap was not there; "blocked on assembly" is when the one queued part was already full (always about 0: the queue slot absorbs it). Offline income is the 4 h cap at 50%.

### one unbroken sitting

| Life Pod price | Life Pod paid | Life Pod done | Nav Array paid | Engine Core paid | W1 ship done | Scrap left after LifePod / Nav / Engine paid | income split % crew / catch / codex / quests / offline | blocked on Scrap % of active | blocked on assembly % |
|---|---|---|---|---|---|---|---|---|---|
| 7,500 | 30 | 42 | 155 | 398 | 409 | 3844 / 901 / 1466 | 95 / 4 / 1 / 0 / 0 | 94 | 0 |
| 10,000 | 31 | 42 | 157 | 400 | 413 | 1430 / 959 / 1184 | 95 / 4 / 1 / 0 / 0 | 95 | 0 |
| 12,500 | 33 | 43 | 154 | 392 | 404 | 572 / 1007 / 1544 | 95 / 4 / 1 / 0 / 0 | 95 | 0 |
| 15,000 | 35 | 45 | 155 | 397 | 408 | 509 / 832 / 1341 | 95 / 4 / 1 / 0 / 0 | 95 | 0 |
| 20,000 | 40 | 48 | 162 | 400 | 411 | 480 / 1005 / 1438 | 95 / 4 / 1 / 0 / 0 | 95 | 0 |
| 45,000 (control) | 64 | 70 | 172 | 414 | 426 | 599 / 901 / 1367 | 95 / 4 / 1 / 0 / 0 | 95 | 0 |

### 10 min/day

| Life Pod price | Life Pod paid | Life Pod done | Nav Array paid | Engine Core paid | W1 ship done | Scrap left after LifePod / Nav / Engine paid | income split % crew / catch / codex / quests / offline | blocked on Scrap % of active | blocked on assembly % |
|---|---|---|---|---|---|---|---|---|---|
| 7,500 | 30 m / d2.0 | 32 m / d2.0 | 75 m / d7.0 | 101 m / d9.0 | 104 m / d9.0 | 107903 / 470931 / 206110 | 7 / 1 / 1 / 0 / 91 | 19 | 0 |
| 10,000 | 30 m / d2.0 | 32 m / d2.0 | 75 m / d7.0 | 102 m / d9.0 | 104 m / d9.0 | 105403 / 468431 / 233625 | 7 / 1 / 1 / 0 / 91 | 19 | 0 |
| 12,500 | 30 m / d2.0 | 32 m / d2.0 | 75 m / d7.0 | 102 m / d9.5 | 108 m / d9.5 | 102903 / 465931 / 231125 | 7 / 1 / 1 / 0 / 91 | 19 | 0 |
| 15,000 | 30 m / d2.0 | 32 m / d2.0 | 75 m / d7.0 | 102 m / d9.5 | 108 m / d9.5 | 100403 / 463431 / 228625 | 7 / 1 / 1 / 0 / 91 | 21 | 0 |
| 20,000 | 30 m / d2.0 | 32 m / d2.0 | 75 m / d7.0 | 102 m / d9.5 | 108 m / d9.5 | 95403 / 458431 / 223625 | 7 / 1 / 1 / 0 / 91 | 22 | 0 |
| 45,000 (control) | 30 m / d2.0 | 32 m / d2.0 | 75 m / d7.0 | 102 m / d9.5 | 108 m / d9.5 | 70403 / 433431 / 198625 | 7 / 1 / 1 / 0 / 91 | 31 | 0 |

### 25 min/day

| Life Pod price | Life Pod paid | Life Pod done | Nav Array paid | Engine Core paid | W1 ship done | Scrap left after LifePod / Nav / Engine paid | income split % crew / catch / codex / quests / offline | blocked on Scrap % of active | blocked on assembly % |
|---|---|---|---|---|---|---|---|---|---|
| 7,500 | 30 m / d1.0 | 42 m / d1.0 | 81 m / d3.0 | 127 m / d5.0 | 141 m / d5.0 | 59645 / 111618 / 81912 | 17 / 1 / 1 / 1 / 81 | 61 | 0 |
| 10,000 | 30 m / d1.0 | 42 m / d1.0 | 81 m / d3.0 | 127 m / d5.0 | 141 m / d5.0 | 57145 / 109118 / 93748 | 17 / 1 / 1 / 1 / 80 | 63 | 0 |
| 12,500 | 30 m / d1.0 | 42 m / d1.0 | 81 m / d3.0 | 127 m / d5.0 | 141 m / d5.0 | 54645 / 106618 / 91248 | 17 / 1 / 1 / 1 / 80 | 64 | 0 |
| 15,000 | 30 m / d1.0 | 42 m / d1.0 | 81 m / d3.0 | 127 m / d5.0 | 141 m / d5.0 | 52145 / 104118 / 88748 | 17 / 1 / 1 / 1 / 80 | 64 | 0 |
| 20,000 | 30 m / d1.0 | 42 m / d1.0 | 81 m / d3.0 | 127 m / d5.0 | 142 m / d5.0 | 47145 / 99118 / 112828 | 17 / 1 / 1 / 1 / 80 | 64 | 0 |
| 45,000 (control) | 30 m / d1.0 | 42 m / d1.0 | 84 m / d3.0 | 127 m / d5.0 | 142 m / d5.0 | 22606 / 92151 / 111851 | 17 / 1 / 1 / 1 / 80 | 66 | 0 |

### 60 min/day

| Life Pod price | Life Pod paid | Life Pod done | Nav Array paid | Engine Core paid | W1 ship done | Scrap left after LifePod / Nav / Engine paid | income split % crew / catch / codex / quests / offline | blocked on Scrap % of active | blocked on assembly % |
|---|---|---|---|---|---|---|---|---|---|
| 7,500 | 30 m / d0.0 | 42 m / d0.0 | 86 m / d1.0 | 181 m / d3.0 | 193 m / d3.0 | 3093 / 40274 / 149274 | 31 / 2 / 1 / 0 / 66 | 87 | 0 |
| 10,000 | 31 m / d0.0 | 42 m / d0.0 | 104 m / d1.0 | 182 m / d3.0 | 194 m / d3.0 | 727 / 58070 / 135084 | 30 / 2 / 1 / 0 / 67 | 89 | 0 |
| 12,500 | 35 m / d0.0 | 44 m / d0.0 | 95 m / d1.0 | 181 m / d3.0 | 194 m / d3.0 | 421 / 64352 / 144656 | 31 / 2 / 1 / 0 / 66 | 87 | 0 |
| 15,000 | 37 m / d0.0 | 45 m / d0.0 | 103 m / d1.0 | 182 m / d3.0 | 194 m / d3.0 | 461 / 59347 / 131149 | 31 / 2 / 1 / 0 / 66 | 89 | 0 |
| 20,000 | 42 m / d0.0 | 51 m / d0.0 | 108 m / d1.0 | 181 m / d3.0 | 194 m / d3.0 | 406 / 64549 / 121720 | 31 / 2 / 1 / 0 / 66 | 89 | 0 |
| 45,000 (control) | 60 m / d1.0 | 67 m / d1.0 | 121 m / d2.0 | 182 m / d3.0 | 196 m / d3.0 | 79961 / 102174 / 70671 | 31 / 2 / 1 / 0 / 65 | 85 | 0 |

Reading it:

- Unbroken sitting: Life Pod paid 30 min at 7,500, 31 at 10,000, 33 at 12,500, 35 at 15,000, 40 at 20,000, 64 at 45,000. Below about 10,000 the Cave Crystal gate (9 crystals, night only) is binding, not Scrap (Trial A cuts it to 6). Life Pod done adds 8 to 12 minutes of assembly (3,600 s at 1 + the Spark crew's speed).
- Even at 7,500 the later parts do not move: Nav Array paid about 155 min and the World 1 ship about 6.9 h, because those prices (180,000 and 600,000) dominate. A Life Pod price change is a Life Pod change only.
- The personas show how little active time matters to a daily player. At 10 min/day, Life Pod is paid after 30 active minutes (the third day) at every price including 45,000: offline income is 91% of their Scrap and the crystals are the gate; Nav Array follows on day 8 (75 active min), the Engine Core on day 10 and the World 1 ship on day 10 to 10.5. At 25 min/day: Life Pod on day 2, Nav Array day 4, ship day 6 (offline 80% of Scrap). At 60 min/day: Life Pod 30 min (day 1) at 10,000 or less but 60 min (day 2) at 45,000, ship on day 4 (offline 65%). Offline income makes the live price of Life Pod nearly irrelevant to these players; the price of Nav Array and Engine Core is what sets their days.

## 3. Crew Combo

Rule simulated: every 3rd genuine successful wild catch pays X seconds of the crew's baseline (unboosted) Scrap per second, one payout capped per world. The counter only counts catches (misses and flees do not reset it). ActiveBonus is OFF.

One unbroken sitting, active minutes. combo % = Scrap the combo paid as a share of all Scrap earned up to the World 1 ship; inflation = combo Scrap as a share of the Scrap the player would have earned without it.

| Life Pod price | combo s | Life Pod paid | Life Pod done | Nav Array paid | Engine Core paid | W1 ship done | combo % of Scrap | Scrap inflation (combo Scrap / other Scrap) | W1 ship time vs combo 0 | active income % (catch+codex+combo+quests) | offline % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 10,000 | 0 | 31 | 43 | 157 | 400 | 411 | 0.0 | +0% | +0% | 5 | 0 |
| 10,000 | 15 | 31 | 41 | 147 | 360 | 372 | 11.3 | +13% | -10% | 16 | 0 |
| 10,000 | 30 | 31 | 41 | 140 | 331 | 343 | 20.2 | +25% | -17% | 25 | 0 |
| 10,000 | 60 | 30 | 40 | 122 | 308 | 318 | 26.0 | +35% | -23% | 30 | 0 |
| 45,000 | 0 | 65 | 71 | 172 | 414 | 426 | 0.0 | +0% | +0% | 5 | 0 |
| 45,000 | 15 | 61 | 67 | 158 | 372 | 384 | 11.2 | +13% | -10% | 16 | 0 |
| 45,000 | 30 | 59 | 65 | 153 | 344 | 355 | 20.1 | +25% | -17% | 25 | 0 |
| 45,000 | 60 | 53 | 60 | 134 | 319 | 331 | 26.1 | +35% | -22% | 30 | 0 |

Persona 25 min/day, Life Pod 10,000: combo against none.

| combo s | Life Pod done (m / day) | W1 ship done (m / day) | combo % of Scrap | offline % |
|---|---|---|---|---|
| 0 | 43 / d1.0 | 142 / d5.0 | 0.0 | 80 |
| 30 | 42 / d1.0 | 140 / d5.0 | 4.1 | 77 |

Caps. A payout is `X x crew rate`, so it grows with the crew. At 30 s in Trial A the payouts were, median / p99 / max: World 1 519 / 1,068 / 1,326, World 2 1,127 / 1,570 / 1,744, World 3 2,289 / 3,364 / 3,759 Scrap (see the table in section 6). **Proposed caps per payout: World 1 1,500; World 2 2,500; World 3 5,000** (about 1.4 to 1.6x the p99 at 30 s; the study used these). They never bind for the modelled crew; they exist to stop a mount, power-up or fusion-heavy outlier crew turning the combo into a multiplier. If the owner wants a tighter bound, 2.5x the p90 (section 6 table) is looser, not tighter. If the combo size is raised to 60 s the caps must scale (World 3 payouts would reach about 7,000).

Recommendation: **30 s**. It is about 25% on top of the other Scrap for an unbroken player (15 s is 13%, 60 s is 35%), and the active player reaches the World 1 ship about 17% sooner than without it. For a 25 min/day player it is 4% of Scrap, so it cannot be mistaken for the main economy. Trial A meets the owner targets even without it (Trial A, no Combo: World 1 ship about 98 min, World 3 done at 7.0 h cumulative), so the combo is a reward lever, not a load-bearing one.

## 4. Wall audit (live tables, one unbroken sitting, ActiveBonus OFF, Combo OFF, World 3 at the 2x dev scale)

Columns: "next-to-pay" is when the part becomes the next to buy; "key collect time" is key gate open minus next-to-pay; "key wait after Scrap" is the extra wait when the keys arrived after the Scrap; "assembly real" is assembly start to done at the crew speed of the moment (not the 1x table value). World 3 Scrap is the effective value (rows x 2).

| part | Scrap | keys | asm s | next-to-pay (m) | Scrap gate open (m) | key gate open (m) | key collect time (m) | paid (m) | gap from previous payment (m) | key wait after Scrap (m) | assembly real (m) | wall flag |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1:HullFrame | 60 | 3 x WreckPlate | 30 | 0.0 | 2.5 | 2.5 | 2.5 | 2.7 | 2.7 | 0.0 | 0.5 |  |
| 1:Thrusters | 2,000 | 4 x Glowroot | 420 | 2.7 | 9.3 | 7.9 | 5.1 | 9.6 | 6.8 | 0.0 | 4.1 |  |
| 1:LifePod | 45,000 | 9 x CaveCrystal | 3600 | 9.6 | 63.5 | 30.7 | 21.4 | 63.7 | 53.4 | 0.0 | 6.2 | GAP>15 |
| 1:NavArray | 180,000 | 12 x StormShard | 7200 | 63.7 | 174.7 | 111.8 | 47.6 | 174.9 | 109.2 | 0.0 | 11.1 | GAP>15 ASM>10 |
| 1:EngineCore | 600,000 | 1 x WardenCore | 14400 | 174.9 | 410.9 | 174.9 | 0.0 | 411.1 | 235.3 | 0.0 | 11.3 | GAP>15 ASM>10 |
| 2:HeatShield | 60,000 | 5 x IcePlate | 90 | 424.1 | 432.9 | 426.2 | 2.0 | 433.2 | 8.9 | 0.0 | 0.1 |  |
| 2:IceDrill | 150,000 | 5 x GeyserPearl | 630 | 433.2 | 489.0 | 436.5 | 3.3 | 489.2 | 54.3 | 0.0 | 0.5 | GAP>15 |
| 2:CryoPod | 300,000 | 8 x FrostCore | 5400 | 489.2 | 583.4 | 506.9 | 18.1 | 583.6 | 96.5 | 0.0 | 4.5 | GAP>15 |
| 2:BeaconArray | 600,000 | 8 x BlizzardShard | 10800 | 583.6 | 760.6 | 623.1 | 38.4 | 760.9 | 177.7 | 0.0 | 8.3 | GAP>15 |
| 2:FrostEngine | 1,000,000 | 1 x SkaddleCore | 21600 | 760.9 | 1037.9 | 760.9 | 0.0 | 1038.2 | 281.7 | 0.0 | 11.8 | GAP>15 ASM>10 |
| 3:CircuitHull | 400,000 | 5 x DataShard | 120 | 1051.9 | 1128.3 | 1053.9 | 1.9 | 1128.5 | 76.4 | 0.0 | 0.1 | GAP>15 |
| 3:PlasmaThrusters | 800,000 | 4 x SurgeCell | 420 | 1128.5 | 1257.7 | 1130.5 | 2.0 | 1257.9 | 134.1 | 0.0 | 0.2 | GAP>15 |
| 3:HoloPod | 1,200,000 | 6 x SurgeCell | 2400 | 1257.9 | 1431.5 | 1262.1 | 3.8 | 1431.8 | 163.9 | 0.0 | 0.9 | GAP>15 |
| 3:LinkArray | 1,600,000 | 8 x DataShard | 3600 | 1431.8 | 1622.5 | 1435.2 | 3.4 | 1622.7 | 187.3 | 0.0 | 1.3 | GAP>15 |
| 3:CityGrid | 1,000,000 | 5 x SurgeCell | 600 | 1622.7 | 1726.3 | 1626.1 | 3.3 | 1726.6 | 107.8 | 0.0 | 0.2 | GAP>15 |
| 3:NexusEngine | 1,000,000 | 1 x HephaestronCore | 7200 | 1726.6 | 1830.1 | 1726.6 | 0.0 | 1830.4 | 99.7 | 0.0 | 2.2 | GAP>15 |

Flagged (gap from the previous payment > 15 active minutes, real assembly > 10 minutes, key wait > 5 minutes after the Scrap was there):

- 1:LifePod: gap 53.4 m, assembly 6.2 m, key wait 0.0 m  [GAP>15]
- 1:NavArray: gap 109.2 m, assembly 11.1 m, key wait 0.0 m  [GAP>15 ASM>10]
- 1:EngineCore: gap 235.3 m, assembly 11.3 m, key wait 0.0 m  [GAP>15 ASM>10]
- 2:IceDrill: gap 54.3 m, assembly 0.5 m, key wait 0.0 m  [GAP>15]
- 2:CryoPod: gap 96.5 m, assembly 4.5 m, key wait 0.0 m  [GAP>15]
- 2:BeaconArray: gap 177.7 m, assembly 8.3 m, key wait 0.0 m  [GAP>15]
- 2:FrostEngine: gap 281.7 m, assembly 11.8 m, key wait 0.0 m  [GAP>15 ASM>10]
- 3:CircuitHull: gap 76.4 m, assembly 0.1 m, key wait 0.0 m  [GAP>15]
- 3:PlasmaThrusters: gap 134.1 m, assembly 0.2 m, key wait 0.0 m  [GAP>15]
- 3:HoloPod: gap 163.9 m, assembly 0.9 m, key wait 0.0 m  [GAP>15]
- 3:LinkArray: gap 187.3 m, assembly 1.3 m, key wait 0.0 m  [GAP>15]
- 3:CityGrid: gap 107.8 m, assembly 0.2 m, key wait 0.0 m  [GAP>15]
- 3:NexusEngine: gap 99.7 m, assembly 2.2 m, key wait 0.0 m  [GAP>15]

Ship complete, active hours (median [p10 .. p90]): W1 7.05 h [6.58 .. 7.46] (n=80/80); W2 17.52 h [16.45 .. 18.69] (n=80/80); W3 30.55 h [28.36 .. 32.88] (n=80/80)

Findings:

- **Scrap is the wall for every part from Life Pod on** (13 flags). Gaps of 53 (Life Pod), 109 (Nav Array) and 235 (Engine Core) minutes in World 1, 54 to 282 minutes in World 2, 76 to 187 in World 3. World 3's six parts at 6.0 M effective Scrap are 13 hours of the 31.
- **Keys are a secondary wall at the live price, the primary wall once Scrap is cheap.** Cave Crystals: 21 minutes to collect 9 (night only, 3 nodes, 180 s respawn). Storm Shards: 48 minutes to collect 12 (rain only). Frost Cores 18 min, Blizzard Shards 38 min. Surge Cells and Data Shards (always available) are about 2 to 4 minutes.
- **Assembly walls (> 10 real minutes):** Nav Array (11.1), Engine Core (11.3), Frost Engine (11.8). Nothing else exceeds 10 minutes; Beacon Array is close (8.3).
- **The Warden chain is a wall in the model** that no price table fixes: the Field Notes weather Epic (Thunderhog in Rain, Frostfang in Blizzard) is the slow step, about 38 to 50 minutes after the steps before it, and the Warden fight is 3 Legendary rounds (the model puts one attempt at roughly 35%, a model estimate, with a 15 min retreat after a failure). In Trial A the Engine Core's key collect time is about 40 min and the Frost Engine's 17 to 39 min. The p90 of the World 1 ship time is 163 min against a median of 94 for this reason. Suggested: WardenRetreatSeconds 900 to 300 (a 40-run test: World 1 Core paid about 91 to 82 min, World 2 no change, so a weak lever) and a guaranteed first weather-Epic spawn once the step is active (not simulated).

## 5. Trial A

Design method: Scrap prices set so a median Trial A + Combo 30 s player has just earned the cumulative price at target moments (active minutes since arriving in the world: Life Pod 22, Nav Array 46, Engine Core 88; World 2 and 3 parts every 26 to 28 minutes after a short first part), iterated nine times against the sim (`design` section of the script), then rounded to clean numbers; the World 3 values were hand-adjusted upward about 20% after the loop (the loop's World 3 values oscillated between runs). Assembly seconds are shortened so the real assembly (at the crew speed of the time) is 1 to 4 minutes late, 4 minutes at most for Thrusters. keyCount cut only where a gate was itself a wall (crystals 9 to 6, Storm Shards 12 to 6, Frost Cores 8 to 6, Blizzard Shards 8 to 5; checked in section 2 and the sensitivity run). Hull Frame (60) and Thrusters (2,000, 420 s, 4 Glowroot) are unchanged.

World 3 values are **effective** Scrap (after `DevScrapScale` 2). With the scale kept at 2, write half of each into the data rows; or set the scale to 1 and write the effective values.

| world | part id | scrap (effective) | assemblySeconds | keyCount (live to Trial A) | live scrap | live assemblySeconds |
|---|---|---|---|---|---|---|
| 1 | HullFrame | 60 | 30 | 3 (unchanged) | 60 | 30 |
| 1 | Thrusters | 2000 | 420 | 4 (unchanged) | 2000 | 420 |
| 1 | LifePod | 7500 | 900 | 9 to 6 | 45000 | 3600 |
| 1 | NavArray | 20000 | 1500 | 12 to 6 | 180000 | 7200 |
| 1 | EngineCore | 70000 | 1800 | 1 (unchanged) | 600000 | 14400 |
| 2 | HeatShield | 40000 | 90 | 5 (unchanged) | 60000 | 90 |
| 2 | IceDrill | 60000 | 300 | 5 (unchanged) | 150000 | 630 |
| 2 | CryoPod | 70000 | 900 | 8 to 6 | 300000 | 5400 |
| 2 | BeaconArray | 75000 | 1500 | 8 to 5 | 600000 | 10800 |
| 2 | FrostEngine | 85000 | 2100 | 1 (unchanged) | 1000000 | 21600 |
| 3 | CircuitHull | 100000 | 90 | 5 (unchanged) | 400000 | 120 |
| 3 | PlasmaThrusters | 160000 | 240 | 4 (unchanged) | 800000 | 420 |
| 3 | HoloPod | 170000 | 900 | 6 (unchanged) | 1200000 | 2400 |
| 3 | LinkArray | 170000 | 1200 | 8 (unchanged) | 1600000 | 3600 |
| 3 | CityGrid | 110000 | 300 | 5 (unchanged) | 1000000 | 600 |
| 3 | NexusEngine | 170000 | 2100 | 1 (unchanged) | 1000000 | 7200 |

(Live World 3 Scrap is shown effective, rows x 2. Life Pod at the owner's 10,000 start instead of 7,500: paid 27 min, done 31 min, Nav Array about 53 min, World 1 ship about 96 min; see the sensitivity table.)

Paste-ready Luau for `src/shared/data/Modules.luau` (World 1 and 2 values are literal; World 3 values are the rows to write if `DevScrapScale` stays 2, i.e. half of the effective values; World 3's `CityGrid` midpoint objective stays in place):

```lua
-- World 1 (only the changed fields)
LifePod    = { scrap = 7500,   keyCount = 6, assemblySeconds = 900 },
NavArray   = { scrap = 20000,  keyCount = 6, assemblySeconds = 1500 },
EngineCore = { scrap = 70000,  assemblySeconds = 1800 },
-- World 2
HeatShield  = { scrap = 40000, assemblySeconds = 90 },
IceDrill    = { scrap = 60000, assemblySeconds = 300 },
CryoPod     = { scrap = 70000, keyCount = 6, assemblySeconds = 900 },
BeaconArray = { scrap = 75000, keyCount = 5, assemblySeconds = 1500 },
FrostEngine = { scrap = 85000, assemblySeconds = 2100 },
-- World 3 rows with DevScrapScale = 2 kept (effective value is double)
CircuitHull     = { scrap = 50000, assemblySeconds = 90 },    -- effective 100000
PlasmaThrusters = { scrap = 80000, assemblySeconds = 240 },   -- effective 160000
HoloPod         = { scrap = 85000, assemblySeconds = 900 },   -- effective 170000
LinkArray       = { scrap = 85000, assemblySeconds = 1200 },  -- effective 170000
CityGrid        = { scrap = 55000, assemblySeconds = 300 },   -- effective 110000
NexusEngine     = { scrap = 85000, assemblySeconds = 2100 },  -- effective 170000
```

Targets against the model (Trial A + Combo 30 s, unbroken sitting, median [p10 .. p90]):

| owner target | model | met? |
|---|---|---|
| Thrusters done within 10 to 15 min | 13 [10 .. 15] | yes (unchanged price; the 420 s assembly at the crew's speed is 4 min) |
| Life Pod within 20 to 30 min | paid 25 [21 .. 29], done 28 [24 .. 33] | yes |
| next major part within 35 to 50 min | Nav Array paid 50 [41 .. 66], done 53 | yes, at the top of the band |
| World 1 ship complete 90 to 150 active min | 93 [73 .. 163] (88 in the sensitivity seed set) | yes at the median; the p90 is the Warden chain |
| no gap over about 25 min in worlds 2 to 3 | 16 to 28 min between payments; Beacon Array 27.4, Holo Pod 28.1, Plasma Thrusters 27.3 | about 25: three gaps are 27 to 28 |
| World 2 about 2 to 3 h | 2.1 h after arriving (cumulative 3.7 h) | yes |
| World 3 about 3 to 4 h | 2.4 h after arriving (cumulative 6.1 h); 3.3 h with the World 3 x1.4 variant | below the band, see reasoning |

Reasoning on the targets. (1) Six World 3 parts over 3 to 4 hours is a 30 to 40 minute gap per part, which breaks the 25 minute rule unless intermediate objectives exist; either keep World 3 at about 2.5 h with 25 to 28 minute gaps (Trial A) or accept 33 to 38 minute gaps (the x1.4 variant) and fill them with the Field Notes steps and a CityGrid-like midpoint. I chose the shorter, tighter version for the table and give the longer one as a variant: a 25 min/day player spends 3 to 4 days on a 2.5 h world anyway. (2) The 90 to 150 minute World 1 target is only partly under Scrap control; the weather-Epic and Warden steps give a p90 of 2.7 h whatever the prices. (3) World 1 ship at crew_eff 1.0 is 88 min and at crew_eff 0.5 it is 108 (median 88 at the 0.72 fit in that seed set); the owner's band holds across that range. (4) Under the live tables the same player needs 7 hours for World 1, 17.6 h for World 2 and 31 h for World 3 (cumulative) in one sitting: the live Scrap prices from World 2 on are 1.5 to 12 times (World 2) and 2.5 to 6 times (World 3) what Trial A asks.

Trial A against control (live tables), World 1 to 3, one unbroken sitting, ActiveBonus OFF:

Milestones: active minutes, median [p10 .. p90].

| part | control paid | control done | Trial A + Combo 30 s paid | Trial A + Combo 30 s done | Trial A, no Combo, paid |
|---|---|---|---|---|---|
| 1:HullFrame | 3 [3 .. 3] | 3 [3 .. 3] | 3 [3 .. 3] | 3 [3 .. 3] | 3 [3 .. 3] |
| 1:Thrusters | 9 [8 .. 12] | 13 [11 .. 15] | 9 [8 .. 11] | 13 [10 .. 15] | 9 [8 .. 12] |
| 1:LifePod | 67 [52 .. 78] | 74 [59 .. 88] | 25 [21 .. 29] | 28 [24 .. 33] | 25 [22 .. 30] |
| 1:NavArray | 178 [156 .. 211] | 190 [166 .. 221] | 50 [41 .. 66] | 53 [44 .. 71] | 53 [46 .. 66] |
| 1:EngineCore | 415 [383 .. 453] | 427 [394 .. 465] | 91 [71 .. 162] | 93 [73 .. 163] | 100 [80 .. 192] |
| 2:HeatShield | 437 [403 .. 475] | 437 [403 .. 475] | 105 [87 .. 167] | 105 [87 .. 167] | 118 [96 .. 197] |
| 2:IceDrill | 490 [456 .. 535] | 490 [456 .. 535] | 129 [109 .. 171] | 130 [109 .. 171] | 145 [123 .. 201] |
| 2:CryoPod | 588 [545 .. 635] | 593 [550 .. 640] | 156 [134 .. 184] | 157 [135 .. 185] | 173 [149 .. 213] |
| 2:BeaconArray | 768 [709 .. 821] | 776 [716 .. 831] | 185 [163 .. 224] | 187 [164 .. 225] | 207 [180 .. 246] |
| 2:FrostEngine | 1044 [980 .. 1125] | 1057 [993 .. 1138] | 219 [185 .. 300] | 220 [186 .. 301] | 247 [209 .. 342] |
| 3:CircuitHull | 1134 [1065 .. 1212] | 1135 [1065 .. 1213] | 238 [208 .. 304] | 238 [208 .. 304] | 271 [236 .. 347] |
| 3:PlasmaThrusters | 1270 [1185 .. 1348] | 1270 [1185 .. 1348] | 265 [233 .. 318] | 265 [233 .. 318] | 306 [272 .. 363] |
| 3:HoloPod | 1443 [1348 .. 1538] | 1444 [1348 .. 1540] | 294 [262 .. 347] | 295 [262 .. 348] | 338 [306 .. 396] |
| 3:LinkArray | 1643 [1515 .. 1745] | 1644 [1517 .. 1746] | 321 [289 .. 374] | 323 [290 .. 375] | 367 [341 .. 428] |
| 3:CityGrid | 1756 [1609 .. 1872] | 1756 [1609 .. 1872] | 339 [304 .. 390] | 339 [304 .. 390] | 388 [360 .. 449] |
| 3:NexusEngine | 1858 [1694 .. 1980] | 1860 [1695 .. 1982] | 363 [325 .. 419] | 364 [326 .. 420] | 423 [390 .. 480] |

Ship complete (active hours, median [p10 .. p90]):

- control: W1 7.12 h [6.56 .. 7.76] (n=80/80); W2 17.61 h [16.55 .. 18.96] (n=80/80); W3 31.00 h [28.26 .. 33.05] (n=80/80)
- Trial A + Combo 30 s: W1 1.56 h [1.22 .. 2.73] (n=80/80); W2 3.68 h [3.11 .. 5.02] (n=80/80); W3 6.07 h [5.44 .. 7.00] (n=80/80)
- Trial A, no Combo: W1 1.70 h [1.36 .. 3.24] (n=80/80); W2 4.14 h [3.50 .. 5.72] (n=80/80); W3 7.07 h [6.52 .. 8.01] (n=80/80)

Trial A + Combo 30 s wall audit:

| part | Scrap | keys | asm s | next-to-pay (m) | Scrap gate open (m) | key gate open (m) | key collect time (m) | paid (m) | gap from previous payment (m) | key wait after Scrap (m) | assembly real (m) | wall flag |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1:HullFrame | 60 | 3 x WreckPlate | 30 | 0.0 | 2.5 | 2.5 | 2.5 | 2.8 | 2.8 | 0.0 | 0.5 |  |
| 1:Thrusters | 2,000 | 4 x Glowroot | 420 | 2.8 | 8.7 | 7.9 | 5.2 | 8.9 | 6.1 | 0.0 | 4.1 |  |
| 1:LifePod | 7,500 | 6 x CaveCrystal | 900 | 8.9 | 22.2 | 23.3 | 14.3 | 24.6 | 15.1 | 0.7 | 3.0 | GAP>15 |
| 1:NavArray | 20,000 | 6 x StormShard | 1500 | 24.6 | 46.2 | 45.7 | 20.1 | 49.7 | 25.2 | 0.0 | 3.3 | GAP>15 |
| 1:EngineCore | 70,000 | 1 x WardenCore | 1800 | 49.7 | 89.2 | 89.1 | 39.8 | 91.1 | 40.8 | 0.0 | 1.7 | GAP>15 |
| 2:HeatShield | 40,000 | 5 x IcePlate | 90 | 94.3 | 105.1 | 96.4 | 2.0 | 105.3 | 10.4 | 0.0 | 0.1 |  |
| 2:IceDrill | 60,000 | 5 x GeyserPearl | 300 | 105.3 | 129.0 | 108.6 | 3.4 | 129.2 | 21.5 | 0.0 | 0.3 | GAP>15 |
| 2:CryoPod | 70,000 | 6 x FrostCore | 900 | 129.2 | 155.4 | 142.9 | 13.7 | 155.9 | 24.8 | 0.0 | 1.0 | GAP>15 |
| 2:BeaconArray | 75,000 | 5 x BlizzardShard | 1500 | 155.9 | 180.8 | 179.4 | 23.5 | 185.0 | 27.4 | 0.0 | 1.6 | GAP>15 |
| 2:FrostEngine | 85,000 | 1 x SkaddleCore | 2100 | 185.0 | 206.3 | 211.2 | 17.4 | 219.1 | 23.2 | 0.0 | 1.3 | GAP>15 |
| 3:CircuitHull | 100,000 | 5 x DataShard | 90 | 221.9 | 237.0 | 223.9 | 2.0 | 237.7 | 16.0 | 0.0 | 0.1 | GAP>15 |
| 3:PlasmaThrusters | 160,000 | 4 x SurgeCell | 240 | 237.7 | 264.4 | 239.8 | 1.8 | 265.2 | 27.3 | 0.0 | 0.1 | GAP>15 |
| 3:HoloPod | 170,000 | 6 x SurgeCell | 900 | 265.2 | 293.5 | 268.9 | 3.9 | 293.8 | 28.1 | 0.0 | 0.8 | GAP>15 |
| 3:LinkArray | 170,000 | 8 x DataShard | 1200 | 293.8 | 321.2 | 297.2 | 3.3 | 321.5 | 26.6 | 0.0 | 1.0 | GAP>15 |
| 3:CityGrid | 110,000 | 5 x SurgeCell | 300 | 321.5 | 338.7 | 325.0 | 3.4 | 338.9 | 17.1 | 0.0 | 0.2 | GAP>15 |
| 3:NexusEngine | 170,000 | 1 x HephaestronCore | 2100 | 338.9 | 362.4 | 338.9 | 0.0 | 362.7 | 25.3 | 0.0 | 0.9 | GAP>15 |

Flagged:
- 1:LifePod: gap 15.1 m, assembly 3.0 m, key wait 0.7 m [GAP>15]
- 1:NavArray: gap 25.2 m, assembly 3.3 m, key wait 0.0 m [GAP>15]
- 1:EngineCore: gap 40.8 m, assembly 1.7 m, key wait 0.0 m [GAP>15]
- 2:IceDrill: gap 21.5 m, assembly 0.3 m, key wait 0.0 m [GAP>15]
- 2:CryoPod: gap 24.8 m, assembly 1.0 m, key wait 0.0 m [GAP>15]
- 2:BeaconArray: gap 27.4 m, assembly 1.6 m, key wait 0.0 m [GAP>15]
- 2:FrostEngine: gap 23.2 m, assembly 1.3 m, key wait 0.0 m [GAP>15]
- 3:CircuitHull: gap 16.0 m, assembly 0.1 m, key wait 0.0 m [GAP>15]
- 3:PlasmaThrusters: gap 27.3 m, assembly 0.1 m, key wait 0.0 m [GAP>15]
- 3:HoloPod: gap 28.1 m, assembly 0.8 m, key wait 0.0 m [GAP>15]
- 3:LinkArray: gap 26.6 m, assembly 1.0 m, key wait 0.0 m [GAP>15]
- 3:CityGrid: gap 17.1 m, assembly 0.2 m, key wait 0.0 m [GAP>15]
- 3:NexusEngine: gap 25.3 m, assembly 0.9 m, key wait 0.0 m [GAP>15]

Income split % (Trial A + Combo 30 s): crew 76.2, combo 18.3, codex 2.7, catch 2.2, quests 0.6
Income split % (control): crew 97.7, catch 1.7, codex 0.5, quests 0.1
Blocked on Scrap, % of active time: control 98, Trial A + Combo 83

Charts: docs/production/reviews/r17_media/econ/cumulative_scrap.png and docs/production/reviews/r17_media/econ/milestones.png

Charts: `docs/production/reviews/r17_media/econ/cumulative_scrap.png` (cumulative Scrap, median, log scale, control against Trial A + Combo 30 s; each curve stops where fewer than half the runs are still going) and `docs/production/reviews/r17_media/econ/milestones.png` (the active hour at which each part is paid).

## 6. Sensitivity and persona checks

All Trial A rows use Crew Combo 30 s unless they say otherwise; `crew_eff` scales every worker's speed; "slower / faster player" change the time to find and reach an alien and the catch UI.

| variant | Thrusters done | Life Pod paid | Life Pod done | Nav Array paid | W1 ship done | W2 ship done (cum. h) | W3 ship done (cum. h) |
|---|---|---|---|---|---|---|---|
| Trial A, calibrated model (crew_eff 0.72) | 13 [11 .. 15] | 25 [21 .. 28] | 28 [24 .. 34] | 50 [41 .. 62] | 88 [71 .. 166] | 3.7 [3.1 .. 5.8] | 6.2 [5.5 .. 7.4] |
| Trial A, Life Pod 10,000 instead of 7,500 | 13 [11 .. 15] | 27 [22 .. 31] | 31 [24 .. 36] | 53 [40 .. 67] | 96 [70 .. 176] | 3.6 [3.0 .. 5.5] | 6.1 [5.4 .. 7.3] |
| Trial A, crew_eff 1.0 (tables as written) | 12 [10 .. 13] | 23 [20 .. 27] | 26 [22 .. 32] | 44 [36 .. 60] | 88 [61 .. 180] | 3.3 [2.5 .. 5.4] | 5.0 [4.4 .. 6.7] |
| Trial A, crew_eff 0.5 (pessimistic) | 14 [12 .. 16] | 27 [22 .. 31] | 31 [25 .. 37] | 58 [43 .. 66] | 108 [87 .. 165] | 4.3 [3.8 .. 5.3] | 7.6 [6.9 .. 8.7] |
| Trial A, slower player (find 26 s, UI 14 s) | 13 [11 .. 15] | 28 [23 .. 32] | 31 [26 .. 36] | 53 [45 .. 65] | 101 [79 .. 197] | 4.0 [3.3 .. 6.1] | 6.7 [6.1 .. 8.0] |
| Trial A, faster player (find 11 s, UI 6 s) | 13 [10 .. 14] | 23 [19 .. 26] | 26 [22 .. 30] | 46 [37 .. 62] | 82 [67 .. 149] | 3.2 [2.8 .. 5.0] | 5.5 [4.9 .. 6.5] |
| Trial A, Combo 0 s | 13 [11 .. 15] | 26 [22 .. 31] | 29 [24 .. 36] | 54 [42 .. 64] | 98 [78 .. 194] | 4.0 [3.5 .. 5.4] | 7.0 [6.3 .. 7.9] |
| Trial A, Combo 15 s | 13 [11 .. 15] | 26 [21 .. 30] | 29 [24 .. 34] | 51 [43 .. 64] | 94 [77 .. 165] | 3.9 [3.3 .. 5.6] | 6.5 [5.9 .. 7.6] |
| Trial A, Combo 60 s | 13 [10 .. 14] | 24 [21 .. 27] | 27 [24 .. 33] | 47 [40 .. 64] | 84 [66 .. 191] | 3.4 [2.8 .. 5.4] | 5.5 [4.9 .. 7.1] |
| Trial A with World 3 Scrap x1.4 (the 3-4 h reading) | 13 [11 .. 15] | 25 [21 .. 28] | 28 [24 .. 34] | 50 [41 .. 62] | 88 [71 .. 166] | 3.7 [3.1 .. 5.8] | 7.0 [6.2 .. 8.2] |
| control (live tables) | 13 [11 .. 15] | 65 [49 .. 79] | 72 [56 .. 90] | 175 [155 .. 212] | 423 [396 .. 460] | 17.7 [16.2 .. 18.7] | 30.1 [27.8 .. 32.5] |
| control, crew_eff 1.0 | 12 [10 .. 14] | 55 [42 .. 65] | 60 [46 .. 72] | 144 [125 .. 180] | 332 [308 .. 368] | 13.5 [12.9 .. 14.3] | 24.0 [22.6 .. 25.5] |

Combo payout sizes (uncapped, Scrap) at Combo 30 s in Trial A, and the cap proposal:

| world | payouts per run (median) | median payout | p90 | p99 | max | proposed cap (about 2.5x the p90, rounded) | share of payouts the cap would clip |
|---|---|---|---|---|---|---|---|
| W1 | 38 | 519 | 893 | 1,068 | 1,326 | 2,000 | 0.0% |
| W2 | 54 | 1,127 | 1,395 | 1,570 | 1,744 | 3,500 | 0.0% |
| W3 | 64 | 2,289 | 2,711 | 3,364 | 3,759 | 7,000 | 0.0% |

Personas, Trial A + Combo 30 s vs Trial A no Combo vs control, World 1 only (wall days to the ship):

| persona | variant | Life Pod done (m / day) | Nav Array paid (m / day) | W1 ship done (m / day) | combo % | offline % |
|---|---|---|---|---|---|---|
| 10 min/day | control | 36 / d2.5 | 70 / d6.0 | 103 / d9.0 | 0.0 | 91 |
| 10 min/day | Trial A | 28 / d2.0 | 43 / d4.0 | 67 / d6.0 | 0.0 | 90 |
| 10 min/day | Trial A + Combo 30 | 28 / d2.0 | 42 / d4.0 | 67 / d6.0 | 1.8 | 88 |
| 25 min/day | control | 41 / d1.0 | 80 / d3.0 | 141 / d5.0 | 0.0 | 80 |
| 25 min/day | Trial A | 28 / d1.0 | 43 / d1.0 | 80 / d3.0 | 0.0 | 80 |
| 25 min/day | Trial A + Combo 30 | 27 / d0.5 | 47 / d1.0 | 75 / d2.0 | 3.7 | 76 |
| 60 min/day | control | 67 / d1.0 | 118 / d1.0 | 194 / d3.0 | 0.0 | 66 |
| 60 min/day | Trial A | 29 / d0.0 | 52 / d0.0 | 80 / d1.0 | 0.0 | 65 |
| 60 min/day | Trial A + Combo 30 | 28 / d0.0 | 48 / d0.0 | 83 / d1.0 | 6.7 | 60 |

How to read the sensitivity: across a 0.5 to 1.0 crew factor and a 40% change in player pace, Life Pod paid moves 23 to 28 min and Nav Array paid 44 to 58 min, because the early parts are paced by the key gates and the tutorial. The late-world totals move more (World 3 done 5.0 to 7.6 h cumulative). Trial A at any of these settings stays several times faster than the live tables (control World 3 done 24 to 31 h cumulative).

## 7. Open items for the owner

1. Pick the Life Pod number: the model supports 7,500 (paid 25, done 28 min) or 10,000 (paid 27, done 31 min) once keyCount is 6; with keyCount 9 neither can land under 30 min whatever the price.
2. The Warden chain (weather Epic, then the 3-round Legendary fight with a 15 minute retreat) is the largest single wall and no price table touches it. Two cheap options: WardenRetreatSeconds 900 to 300, and a guaranteed first Epic spawn in the special weather once Field Notes step 4 is active.
3. Decide whether to keep `DevScrapScale` 2 for World 3 or fold it into the rows (the table above gives both).
4. ActiveBonus is going away: Trial A was designed and tested with it OFF.
5. Record a second real run (and a longer one) before trusting anything past minute 12; see the caveats.

## 8. Caveats (what was assumed and what is unverified)

- **One observation.** The calibration is one run. Its timings, balance and income are a single sample from a distribution the model puts at p10 .. p90 of the ranges shown; the first four fitted rows were tuned to it by construction. Nothing after minute 12 of real play has been observed at all.
- **Crew growth after Thrusters is the largest unknown.** The model's crew at Thrusters done is 38% above the observed 156/min and its growth afterwards (about 0.8 to 0.95 catches per active minute, auto-seat in open slots, a crew look every 6 catches, a fusion whenever 4 duplicates exist, Optimize on a Rare or better) is an assumption. `crew_eff` 0.72 is a blunt multiplier standing in for idle, unseated and unfused workers; it fits the tutorial-end income and nothing else.
- **Player model.** Catch skill is a per-sweep hit probability scaled by the zone width (Common good 0.80, perfect 0.25), not measured. Walking, UI and mgmt times are single constants. Locomotion upgrades (Boots, Jet Boost), Radar, lures and power-ups, Peddler, spins, mail, meteor showers, Cosmic and Secret aliens, mounts, rest/AFK, the Alien Index and group friends boosts are not modelled; each only helps a player.
- **Growth stages** (+10% speed after 2 h seated, +25% after a day) and **companion perks** are not modelled; they make late play slightly faster than shown.
- **Field Notes**: counters accrue from arriving in the world for every step (one reading of "progress by objective id"); the craft step is a flat 35 s; the Epic-in-weather step uses the real spawn tables and weather chance (0.34 rain, 0.3 blizzard). The Warden fight is the Legendary tier table with the same skill model; if a real Warden encounter is easier, the wall in section 4 shrinks.
- **Key gating** is modelled as walking trips to nodes with real respawn times and conditions; the player pre-collects only for the next part (no look-ahead), which makes the weather and night gates slightly worse than a human who gathers everything seen.
- **Offline** is 50% of the unboosted crew rate for up to 4 h (the dev setting), once a day; assembly runs on the wall clock while away (the offline summary says it does).
- **Persona quests** are assumed: 600 x min(1, minutes/25) Scrap a day from daily quests for sessions of 10 min or more, 2,500 a week for 25 min or more, Welcome Week day 1 (300) and day 4 (1,500). The real quest pool depends on the deal.
- **Crew Combo** counts every successful catch as genuine (the model has no idle catches); an exploit that makes catches cheap would multiply the combo, which is what the cap is for.
- **Trial A** was tuned against this model's median; its p10 .. p90 spread is wide in World 1 (73 to 163 min for the ship) and World 2 (cumulative 3.1 to 5.0 h). The values are a trial table, not a finished balance.
- **World 3** uses effective (post-2x-scale) Scrap throughout.
- The earlier tools (economy_r12, r16) and their reports are untouched; this model does not reproduce their numbers and is not meant to.

## 9. Coordinator addendum, same day: what was applied and what play showed

- Applied behind the dev flag `EconTrial` (off in production): `src/shared/data/EconomyTrial.luau`. World 1 follows Trial A except Nav Array stays at 6 shards and 30,000. Worlds 2 and 3 were set about a third above Trial A, because two genuine runs were faster than this model's calibration run.
- Played (two runs, no passes, no commands): Life Pod paid at 18:09 and 22:16 against this model's 25 to 31 minutes. The model is slow mainly because its calibration run had the crew seats left empty after Thrusters; the game now fills them.
- The header's "nothing here has been applied" was true when the note was written and is no longer true for the trial flag. Production tables are unchanged.
