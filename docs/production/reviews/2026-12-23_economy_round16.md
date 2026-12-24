# Economy Round 16: every-third-catch crew burst, personas, cliffs

SIMULATION ONLY, not observation. `python3 -I tools/economy_r16.py --runs 16` (16 seeds a cell, 42-day horizon). Built on economy_r12 and the real tables in src/shared/data (Modules, Config, Species, Tiers, Spawns, Jobs, Gifts); World 3 at the dev 2.0x. No game number was changed. Baseline has NO active-play multiplier (data/ActiveBonus ignored). The model is an efficient, friction-free player; real first-timers are slower.

## Variant
After every third successful catch the crew pays X seconds of its current income. The counter only counts catches (never reset by a miss, flee, leaving or time away). Sizes B 20 s, C 45 s, D 90 s. Personas never spend Robux (the sim has no purchases). Offline: dev cap 4 h at 50%, and the 1 h cap for comparison.

## The Hull Frame 60 to Thrusters 2,000 jump (World 1)
The 33x price step costs little time in the model: Hull paid at 0.8 min, Thrusters paid at median 2.9 min (p10 2.2, p90 4.5), a 2.1 min gap, because the crew and the first-catch Codex payouts compound fast. A first-time playthrough reached 2,000 in about 8 min, so the model does NOT agree: it is about 2.8x faster. The difference is human friction (tutorial reading, walking, failed catches, finding the 4 Glowroot), not Scrap. Cutting Thrusters to 1,000 saves only 0.9 min in the model (2.9 to 2.0); to 600, 1.2 min. So do not cut Thrusters on this evidence; instead check the key and hint path in the next playthrough.

## The real cliff: Thrusters to LifePod
First sitting, no bonus, median active minutes between payments: Hull to Thrusters 2.1, Thrusters to LifePod 27.2 (p90 32), LifePod to NavArray 75, NavArray to EngineCore 128; World 2 and 3 gaps run 28 to 150. After the second part a player waits half an hour of play (22.5x price step), the first long dry spell. What-if (not applied): LifePod 20,000 gives a 13.6 min gap, 15,000 gives 12.0, 10,000 gives 11.0. Other cliffs: EngineCore 600,000 to HeatShield 60,000 is a drop (2.2 min gap, intended world-opening win); World 2 to 3 CircuitHull is 400,000 after a 1,000,000 ship (35 min gap).

## Waiting, gaps, offline (A none, 4 h cap / 1 h cap)
| persona | wait % of World 1 play | longest World 1 gap (med / worst min) | offline share of Scrap |
|---|---|---|---|
| child 10 min/day | 3.8 / 38 | 30 / 54 | 92 / 74 |
| typical 25 min/day | 23 / 46 | 36 / 89 | 82 / 54 |
| engaged 60 min/day | 52 / 66 | 58 / 60 (1 h cap 95 / 105) | 66 / 33 |
| returner 15 min/day | 8.9 / 38 | 33 / 62 | 89 / 66 |
Under the dev 4 h cap offline is two thirds to nine tenths of all Scrap, so short sessions barely wait; the engaged player waits half of play. At the live 1 h cap everyone waits 38 to 66% of play.

## Time to World 1 ship (median active min / calendar days, 4 h cap)
| persona | none | B 20 s | C 45 s | D 90 s |
|---|---|---|---|---|
| child | 55 m / 5.5 d | 60 / 6.0 | 60 / 6.0 | 55 / 5.5 |
| typical | 87 m / 3 d | 85 / 3 | 75 / 3 | 63 / 2 |
| engaged | 130 m / 2 d | 130 / 2 | 103 / 1 | 71 / 1 |
| returner | 66 m / 4 d | 66 / 4 | 73 / 4.5 | 60 / 4 |
World 3 ship (4 h): typical 278 m / 11 d none, 253 B, 228 C, 208 D; engaged 424 m / 7 d none, 322 C, 268 D. The burst is worth 10 / 20 / 34% of a typical player's Scrap at B / C / D (4 h cap), and a lot more at the 1 h cap. First-sitting Thrusters-to-LifePod gap: 27.2 none, 20.1 B, 15.4 C, 11.8 D. The child gains almost nothing (offline dominates), so the burst rewards active players without punishing anyone.

## Recommendations (not applied)
1. LifePod 45,000 to about 15,000 to 20,000 (12 to 14 min first-sitting gap), then rerun for NavArray (180,000) and EngineCore, which keep 75 and 128 min gaps.
2. Leave Thrusters at 2,000; test why the real run took 8 min (keys, hints) rather than lowering the price.
3. If an active-play reward is kept, 20 s every third catch (B) is the small, safe size (about 10% of Scrap, little change in pace); 45 s (C) is the lever that cuts typical waiting from 23% to 16% of play. 90 s speeds a typical player to World 3 by 25%: too fast without re-pricing. Reduce the dev 4 h cap only together with this decision.
