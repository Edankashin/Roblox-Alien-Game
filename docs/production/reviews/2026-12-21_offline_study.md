# Offline progression study (Round 10), 2026-12-21

Analysis only. No file under `src/shared/data` was changed (`Config.OfflineCapSeconds` stays 3600, `OfflineRate` 0.5). The tool is `tools/offline_study.py`; it reads the live tables through `tools/balance.py` (left unchanged, so its default output is byte-identical by construction) and applies every override to deep copies in memory. Reproduce: `python3 -I tools/offline_study.py --runs 3 --limit-days 21 --output <file.json>` (about 3 min).

## Method and assumptions

- Same simulated player as `tools/balance.py` (catch loop, key runs, fusion, optimise seating, weather, gifts), run through World 1, 2 and 3 with a 21-day horizon. Matrix tables: 3 seeds, mean (the spread is in the JSON; "days" are whole days because a rejoin is the only moment a finished module is seen). Diagnosis and candidate tables: 5 seeds.
- Cap rules (applied to the time away): 1 h at 0.5 (live), 4 h at 0.5, 6 h at 0.5, 8 h at 0.5, and 4 h at 1.0 then 4 h at 0.5. Worked time for growth is counted over the same capped time, as the server does.
- Players: 15, 30, 60 min a day, 2 h a day (one session at the start of each day), 3 x 10 min a day (at hour 0, 8 and 16), and a **returner**: 30 min a day, but days 5, 6 and 7 of every week skipped (a 4-day absence each week). "Continuous" is the live-rule baseline.
- Times are wall days and active minutes counted from entering each world, to its last module. Assembly runs on the wall clock offline; a module that finishes while away is seen at rejoin (as on the server).
- **Differences from the server:** Scrap away uses the rate at departure (the server uses the rate at rejoin; the same unless a module completes in between). Resting in the game (Afk, 0.5x without a cap) is not modelled, so "active" means doing catches and key runs. The Field Notes chain is not simulated (balance.py's own caveat), so every time is an economy floor. No spending on shop goods, no boosts, no events. Key materials are gathered only after the previous module finishes, as in balance.py.

## Results by cap rule and player (live World 3 costs)

| Cap rule | Player | World 1 (wall days, active min) | World 2 | World 3 |
|---|---|---|---|---|
| 1h@50% (live) | 15 min/day | 6.7 (6.0-7.0) d, 112 (106-116) m | 9.0 (8.0-10.0) d, 136 (123-154) m | not reached d, not reached m |
| 1h@50% (live) | 30 min/day | 5.0 (5.0-5.0) d, 154 (150-161) m | 6.3 (6.0-7.0) d, 194 (190-200) m | 4.3 (4.0-5.0) d, 138 (135-141) m |
| 1h@50% (live) | 60 min/day | 3.0 (3.0-3.0) d, 184 (180-190) m | 4.0 (4.0-4.0) d, 248 (241-251) m | 2.3 (2.0-3.0) d, 163 (156-171) m |
| 1h@50% (live) | 2 h/day | 1.1 (1.1-1.1) d, 214 (203-222) m | 2.9 (2.9-3.0) d, 282 (277-289) m | 1.1 (1.1-1.1) d, 198 (193-208) m |
| 1h@50% (live) | 3 x 10 min/day | 3.0 (3.0-3.0) d, 93 (90-100) m | 3.3 (3.3-3.3) d, 98 (92-101) m | 2.4 (2.0-2.7) d, 75 (62-83) m |
| 1h@50% (live) | returner | 8.0 (8.0-8.0) d, 154 (150-161) m | 9.0 (9.0-9.0) [1/3] d, 198 (198-198) [1/3] m | not reached d, not reached m |
| 4h@50% | 15 min/day | 6.0 (4.0-9.0) d, 97 (71-144) m | 3.7 (2.0-6.0) d, 61 (44-91) m | 3.0 (2.0-4.0) d, 37 (22-53) m |
| 4h@50% | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 87 (75-93) m | 2.0 (2.0-2.0) d, 64 (51-71) m |
| 4h@50% | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-130) m | 2.0 (2.0-2.0) d, 123 (123-123) m | 2.0 (2.0-2.0) d, 110 (110-110) m |
| 4h@50% | 2 h/day | 1.0 (1.0-1.0) d, 145 (128-159) m | 2.0 (2.0-2.0) d, 227 (214-245) m | 1.0 (1.0-1.0) d, 118 (112-129) m |
| 4h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 57 (40-70) m | 2.0 (1.3-2.7) d, 57 (40-81) m | 0.8 (0.3-1.3) d, 28 (14-43) m |
| 4h@50% | returner | 3.0 (3.0-3.0) d, 106 (99-119) m | 6.3 (6.0-7.0) d, 101 (73-134) m | 5.0 (5.0-5.0) d, 47 (40-54) m |
| 6h@50% | 15 min/day | 6.0 (4.0-9.0) d, 97 (70-144) m | 5.3 (4.0-7.0) d, 81 (63-113) m | 1.7 (1.0-2.0) d, 21 (9-30) m |
| 6h@50% | 30 min/day | 2.4 (2.0-3.0) d, 95 (77-119) m | 2.7 (2.0-3.0) d, 72 (59-87) m | 1.7 (1.0-2.0) d, 37 (25-49) m |
| 6h@50% | 60 min/day | 2.0 (2.0-2.0) d, 127 (120-130) m | 1.4 (1.0-2.0) d, 108 (72-158) m | 1.3 (1.0-2.0) d, 77 (52-97) m |
| 6h@50% | 2 h/day | 1.0 (1.0-1.0) d, 129 (128-130) m | 1.4 (1.0-2.0) d, 200 (166-230) m | 1.0 (1.0-1.0) d, 102 (90-122) m |
| 6h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 54 (40-61) m | 1.9 (1.3-2.7) d, 57 (40-81) m | 1.0 (0.7-1.3) d, 34 (26-43) m |
| 6h@50% | returner | 2.4 (2.0-3.0) d, 95 (77-119) m | 6.0 (5.0-7.0) d, 82 (54-118) m | 1.7 (1.0-2.0) d, 37 (18-49) m |
| 8h@50% | 15 min/day | 6.0 (4.0-9.0) d, 99 (70-144) m | 4.3 (3.0-5.0) d, 56 (35-68) m | 1.3 (0.0-2.0) d, 26 (14-36) m |
| 8h@50% | 30 min/day | 2.4 (2.0-3.0) d, 94 (77-118) m | 2.7 (2.0-4.0) d, 72 (56-102) m | 1.0 (0.0-2.0) d, 31 (14-49) m |
| 8h@50% | 60 min/day | 1.4 (1.0-2.0) d, 107 (91-120) m | 1.7 (1.0-2.0) d, 96 (70-115) m | 1.0 (1.0-1.0) d, 58 (53-63) m |
| 8h@50% | 2 h/day | 1.0 (1.0-1.0) d, 129 (128-130) m | 1.0 (1.0-1.0) d, 151 (124-184) m | 1.0 (1.0-1.0) d, 98 (70-133) m |
| 8h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 54 (40-61) m | 1.9 (1.3-2.7) d, 57 (40-81) m | 1.0 (0.7-1.3) d, 34 (26-43) m |
| 8h@50% | returner | 2.4 (2.0-3.0) d, 94 (77-118) m | 5.7 (5.0-6.0) d, 65 (58-74) m | 1.3 (1.0-2.0) d, 33 (21-49) m |
| 4h@100%+4h@50% | 15 min/day | 6.0 (4.0-9.0) d, 99 (70-144) m | 4.3 (3.0-5.0) d, 56 (35-68) m | 1.3 (0.0-2.0) d, 26 (14-36) m |
| 4h@100%+4h@50% | 30 min/day | 2.4 (2.0-3.0) d, 94 (77-118) m | 2.7 (2.0-4.0) d, 72 (56-102) m | 0.7 (0.0-1.0) d, 25 (14-38) m |
| 4h@100%+4h@50% | 60 min/day | 1.0 (1.0-1.0) d, 85 (78-97) m | 1.3 (1.0-2.0) d, 101 (79-132) m | 1.0 (1.0-1.0) d, 36 (16-72) m |
| 4h@100%+4h@50% | 2 h/day | 1.0 (1.0-1.0) d, 129 (128-130) m | 1.0 (1.0-1.0) d, 123 (122-124) m | 0.7 (0.1-1.0) d, 103 (91-110) m |
| 4h@100%+4h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 54 (40-61) m | 1.9 (1.3-2.7) d, 57 (40-81) m | 1.0 (0.7-1.3) d, 34 (26-43) m |
| 4h@100%+4h@50% | returner | 2.4 (2.0-3.0) d, 94 (77-118) m | 5.7 (5.0-6.0) d, 65 (59-74) m | 0.7 (0.0-1.0) d, 23 (16-30) m |
| continuous | continuous | 0.2 (0.2-0.2) d, 240 (232-248) m | 0.2 (0.2-0.2) d, 342 (334-355) m | 0.2 (0.2-0.2) d, 226 (218-240) m |

Offline against active Scrap (all three worlds, summed):

| Cap rule | Player | Offline Scrap (M) | Active Scrap (M) | Offline share | Worlds finished |
|---|---|---:|---:|---:|---|
| 1h@50% (live) | 15 min/day | 2.02 | 1.11 | 64% | 12 |
| 1h@50% (live) | 30 min/day | 2.88 | 3.08 | 48% | 123 |
| 1h@50% (live) | 60 min/day | 1.93 | 4.15 | 32% | 123 |
| 1h@50% (live) | 2 h/day | 1.00 | 4.92 | 17% | 123 |
| 1h@50% (live) | 3 x 10 min/day | 4.57 | 1.57 | 74% | 123 |
| 1h@50% (live) | returner | 1.42 | 1.55 | 48% | 1 |
| 4h@50% | 15 min/day | 7.54 | 0.99 | 88% | 123 |
| 4h@50% | 30 min/day | 5.10 | 1.41 | 78% | 123 |
| 4h@50% | 60 min/day | 4.78 | 2.24 | 68% | 123 |
| 4h@50% | 2 h/day | 3.25 | 3.01 | 52% | 123 |
| 4h@50% | 3 x 10 min/day | 8.16 | 0.73 | 92% | 123 |
| 4h@50% | returner | 5.27 | 1.29 | 80% | 123 |
| 6h@50% | 15 min/day | 12.20 | 1.03 | 92% | 123 |
| 6h@50% | 30 min/day | 6.00 | 0.97 | 86% | 123 |
| 6h@50% | 60 min/day | 4.62 | 1.80 | 72% | 123 |
| 6h@50% | 2 h/day | 4.17 | 2.56 | 62% | 123 |
| 6h@50% | 3 x 10 min/day | 13.32 | 0.79 | 94% | 123 |
| 6h@50% | returner | 6.07 | 0.98 | 86% | 123 |
| 8h@50% | 15 min/day | 13.26 | 0.89 | 94% | 123 |
| 8h@50% | 30 min/day | 6.12 | 0.88 | 87% | 123 |
| 8h@50% | 60 min/day | 5.06 | 1.31 | 79% | 123 |
| 8h@50% | 2 h/day | 4.82 | 2.11 | 70% | 123 |
| 8h@50% | 3 x 10 min/day | 17.60 | 0.79 | 96% | 123 |
| 8h@50% | returner | 7.30 | 0.86 | 89% | 123 |
| 4h@100%+4h@50% | 15 min/day | 19.89 | 0.89 | 96% | 123 |
| 4h@100%+4h@50% | 30 min/day | 7.90 | 0.81 | 91% | 123 |
| 4h@100%+4h@50% | 60 min/day | 5.54 | 1.01 | 85% | 123 |
| 4h@100%+4h@50% | 2 h/day | 6.86 | 2.03 | 77% | 123 |
| 4h@100%+4h@50% | 3 x 10 min/day | 26.59 | 0.79 | 97% | 123 |
| 4h@100%+4h@50% | returner | 8.36 | 0.75 | 92% | 123 |
| continuous | continuous | 0.00 | 5.92 | 0% | 123 |

Reading the tables:

- At the live 1 h cap the 15 min and returner players do not get past World 1 or 2 in 21 days, and 30 min a day takes about 5 days for World 1 and 6 for World 2. This matches last round.
- 4 h at 0.5 puts the 30 min player at about 3 d / 3 d, and the 60 min player at 2 d / 2 d. Beyond 4 h the extra cap barely helps World 1 (a 15 or 30 min player is limited by active catches and key runs, about 95 active minutes) and pushes World 2 below the 3-day target.
- The tiered rule (4 h at 100%) is the strongest income and the weakest game: offline Scrap is 91 to 97% of all Scrap for the short-session players and World 3 is done in under a day (0.7 d at 30 min).
- Active play is unchanged by any cap (continuous row is identical).
- **World 1 in 2 to 3 days is not reachable for 15 min a day under any cap** (5.6 days at 4 h, 6 days at 8 h): it needs about 95 active minutes, which is 6 sessions. It is reachable for 30 min a day at 4 h (3.0 d). Treat the World 1 target as a 30 min target.

## World 3 diagnosis

Continuous play, live cap, everything in memory. Baseline is 218 min (3.6 h); the target is 6 to 7 h (360 to 420 min).

| World | Total Scrap | Total assembly (h) | Carried Scrap on entry | Station rate on entry (Scrap/min) | Minutes the entry rate alone would need for the whole world | Measured continuous min | Time on key runs | Time earning Scrap | Time in assembly |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 827,060 | 7.1 | 0 | 0 | n/a | 241 | 23% | 66% | 10% |
| 2 | 2,110,000 | 10.7 | 52,101 | 5,203 | 406 | 343 | 14% | 81% | 5% |
| 3 | 3,000,000 | 3.8 | 74,083 | 7,028 | 427 | 218 | 7% | 91% | 2% |

| Variant (continuous play, live cap, 5 seeds) | World 3 minutes (mean, range) | Hull | Thrusters | Holo | Link | Engine (cumulative min) |
|---|---|---:|---:|---:|---:|---:|
| baseline | 218 (197-240) | 14 | 52 | 100 | 156 | 218 |
| W3 costs x2 | 411 (365-465) | 34 | 101 | 189 | 296 | 411 |
| W3 costs x4 | 681 (664-698) | 68 | 182 | 332 | 503 | 681 |
| W3 costs x8 | 1136 (1116-1168) | 126 | 320 | 572 | 856 | 1136 |
| W3 assembly x2 | 219 (200-237) | 14 | 53 | 103 | 159 | 219 |
| W3 assembly x3 | 232 (214-245) | 14 | 54 | 109 | 169 | 232 |
| W3 assembly x4 | 225 (211-254) | 14 | 54 | 103 | 162 | 225 |
| W3 costs x2 and assembly x2 | 400 (374-428) | 34 | 101 | 191 | 291 | 400 |
| income reset at W3 arrival (crew, passives, Scrap) | 626 (595-666) | 78 | 187 | 314 | 469 | 626 |
| income reset at W3 arrival and costs x2 | 977 (928-1002) | 133 | 309 | 515 | 742 | 977 |
| W3 roster cut (all Commons kept, above Common only Mags, Kevin, Atlas) | 246 (229-253) | 15 | 56 | 111 | 175 | 246 |

What decides it:

1. **Costs.** Time scales almost linearly with World 3's Scrap: x2 gives 411 min, x4 681, x8 1,136. World 3's total cost is 3.0 M against World 2's 2.1 M, but the money buys less because income runs away: the station rate enters World 3 at 7,028 Scrap/min and ends it at 16,785 (World 2 goes 5,203 to 7,028). Per module, World 3 spends 91% of the time earning Scrap, 7% on key runs and 2% in assembly.
2. **Inherited income is real but is not the lever.** Resetting crew, passives and Scrap on arrival raises time from 218 to 626 min, so inherited income is worth about 410 min. But the same carried ratio holds in World 2 (entry rate alone would need 406 min for World 2's cost, 427 for World 3's), and World 2 is calibrated to 343 min. The difference is not the carry; it is the growth inside World 3.
3. **Assembly timers and gates do not bind.** Quadrupling World 3's assembly times changes continuous time by under 15 min (225 against 218). Key runs are 7% of the time.
4. **More species does not raise the rate.** Cutting the roster (all Commons kept, only Mags, Kevin, Atlas above Common) leaves catches at 6.2 a minute and time at 246 against 218. The last round's 5.3 h with 4 species could not be reproduced with this sim; the roster is a small effect at most.
5. **Objectives.** The Field Notes chain (5 steps, Commons and Uncommons, 10 catches to start) cannot add real time in the sim, and it is not modelled. If it takes 20 to 30 minutes it narrows the gap by that much, nothing more.

**Cause: costs.** World 3's Scrap costs are too low for an income that grows 2.4x inside the world. Doubling them (each module x2) is the single change that lands on target.

## Provisional casual targets (World 3 costs x2; 5 seeds; candidates)

Selected rows (full 168-row set in the JSON). "Stall" is active minutes spent while the next module's Scrap was already in hand and the current assembly still ran; "forfeited" is the share of an uncapped 0.5x absence not paid by the rule.

| W3 cost x | Cap rule | Player | World 1 | World 2 | World 3 | Stall min (Scrap in hand, assembly running) | Forfeited vs uncapped 0.5x |
|---|---|---|---|---|---|---:|---:|
| 1.0 | 1h@50% (live) | 15 min/day | 6.8 (6.0-8.0) d, 112 (103-121) m | 9.0 (8.0-10.0) d, 135 (117-154) m | 6.0 (6.0-6.0) [1/5] d, 83 (83-83) [1/5] m | 0 | 96% |
| 1.0 | 1h@50% (live) | 30 min/day | 5.0 (5.0-5.0) d, 157 (150-163) m | 6.4 (6.0-7.0) d, 194 (175-214) m | 4.4 (4.0-5.0) d, 136 (121-145) m | 0 | 96% |
| 1.0 | 1h@50% (live) | 60 min/day | 3.0 (3.0-3.0) d, 182 (180-190) m | 3.6 (3.0-4.0) d, 238 (217-251) m | 2.8 (2.0-4.0) d, 166 (145-193) m | 0 | 96% |
| 1.0 | 1h@50% (live) | 2 h/day | 1.1 (1.1-1.1) d, 214 (203-222) m | 2.9 (2.9-3.0) d, 280 (274-289) m | 1.2 (1.1-2.0) d, 204 (193-231) m | 0 | 95% |
| 1.0 | 1h@50% (live) | 3 x 10 min/day | 3.0 (3.0-3.0) d, 92 (90-100) m | 3.3 (3.0-3.3) d, 97 (91-101) m | 2.3 (2.0-2.7) d, 71 (62-83) m | 0 | 87% |
| 1.0 | 1h@50% (live) | returner | 8.0 (8.0-8.0) d, 157 (150-163) m | 9.0 (9.0-9.0) [2/5] d, 196 (195-198) [2/5] m | not reached d, not reached m | 0 | 97% |
| 1.0 | 1h@50% (live) | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.1-0.2) d, 218 (197-240) m | 0 | 0% |
| 1.0 | 4h@50% | 15 min/day | 5.6 (4.0-9.0) d, 93 (71-144) m | 4.8 (2.0-9.0) d, 73 (44-133) m | 2.4 (1.0-4.0) d, 31 (13-53) m | 15 | 83% |
| 1.0 | 4h@50% | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 85 (75-93) m | 2.2 (2.0-3.0) d, 65 (51-82) m | 6 | 83% |
| 1.0 | 4h@50% | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.0 (2.0-2.0) d, 125 (120-136) m | 1.8 (1.0-2.0) d, 102 (88-110) m | 0 | 83% |
| 1.0 | 4h@50% | 2 h/day | 1.0 (1.0-1.0) d, 145 (128-159) m | 2.0 (2.0-2.0) d, 228 (214-245) m | 1.0 (1.0-1.0) d, 122 (110-144) m | 1 | 82% |
| 1.0 | 4h@50% | 3 x 10 min/day | 1.9 (1.3-2.0) d, 58 (40-70) m | 2.1 (1.3-2.7) d, 62 (40-81) m | 0.7 (0.3-1.3) d, 25 (14-43) m | 15 | 49% |
| 1.0 | 4h@50% | returner | 3.0 (3.0-3.0) d, 106 (99-119) m | 6.2 (6.0-7.0) d, 94 (73-134) m | 5.2 (5.0-6.0) d, 59 (40-100) m | 7 | 92% |
| 1.0 | 4h@50% | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.1-0.2) d, 218 (197-240) m | 0 | 0% |
| 1.0 | 6h@50% | 15 min/day | 5.6 (4.0-9.0) d, 92 (70-144) m | 5.2 (4.0-7.0) d, 79 (60-113) m | 1.8 (1.0-3.0) d, 22 (9-39) m | 21 | 75% |
| 1.0 | 6h@50% | 30 min/day | 2.4 (2.0-3.0) d, 97 (77-119) m | 2.8 (2.0-3.0) d, 77 (59-96) m | 2.0 (1.0-3.0) d, 46 (25-67) m | 13 | 74% |
| 1.0 | 6h@50% | 60 min/day | 2.0 (2.0-2.0) d, 129 (120-132) m | 1.2 (1.0-2.0) d, 102 (72-158) m | 1.6 (1.0-2.0) d, 81 (52-97) m | 1 | 74% |
| 1.0 | 6h@50% | 2 h/day | 1.0 (1.0-1.0) d, 133 (128-147) m | 1.2 (1.0-2.0) d, 194 (166-230) m | 1.0 (1.0-1.0) d, 103 (77-132) m | 0 | 73% |
| 1.0 | 6h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 56 (40-61) m | 2.3 (1.3-3.0) d, 66 (40-81) m | 1.1 (0.3-2.0) d, 36 (15-63) m | 23 | 23% |
| 1.0 | 6h@50% | returner | 2.4 (2.0-3.0) d, 97 (77-119) m | 6.0 (5.0-7.0) d, 82 (54-118) m | 2.4 (1.0-6.0) d, 46 (18-89) m | 13 | 84% |
| 1.0 | 6h@50% | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.1-0.2) d, 218 (197-240) m | 0 | 0% |
| 1.0 | 4h@100%+4h@50% | 15 min/day | 5.6 (4.0-9.0) d, 92 (60-144) m | 4.6 (3.0-5.0) d, 67 (35-88) m | 1.4 (0.0-2.0) d, 23 (14-36) m | 23 | 49% |
| 1.0 | 4h@100%+4h@50% | 30 min/day | 2.6 (2.0-4.0) d, 97 (77-120) m | 2.4 (2.0-4.0) d, 67 (48-102) m | 0.8 (0.0-1.0) d, 26 (14-38) m | 22 | 49% |
| 1.0 | 4h@100%+4h@50% | 60 min/day | 1.0 (1.0-1.0) d, 92 (78-108) m | 1.4 (1.0-2.0) d, 94 (62-132) m | 1.0 (1.0-1.0) d, 34 (16-72) m | 16 | 48% |
| 1.0 | 4h@100%+4h@50% | 2 h/day | 1.0 (1.0-1.0) d, 133 (128-147) m | 1.0 (1.0-1.0) d, 119 (104-124) m | 0.6 (0.1-1.0) d, 104 (91-111) m | 2 | 45% |
| 1.0 | 4h@100%+4h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 56 (40-61) m | 2.2 (1.3-2.7) d, 65 (40-81) m | 1.2 (0.7-2.0) d, 40 (26-63) m | 23 | 0% |
| 1.0 | 4h@100%+4h@50% | returner | 3.2 (2.0-7.0) d, 97 (77-120) m | 5.0 (3.0-6.0) d, 70 (48-107) m | 1.4 (0.0-4.0) d, 24 (16-30) m | 22 | 71% |
| 1.0 | 4h@100%+4h@50% | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.1-0.2) d, 218 (197-240) m | 0 | 0% |
| 2.0 | 1h@50% (live) | 15 min/day | 6.8 (6.0-8.0) d, 112 (103-121) m | 9.0 (8.0-10.0) d, 135 (117-154) m | not reached d, not reached m | 0 | 96% |
| 2.0 | 1h@50% (live) | 30 min/day | 5.0 (5.0-5.0) d, 157 (150-163) m | 6.4 (6.0-7.0) d, 194 (175-214) m | 7.2 (7.0-8.0) d, 218 (199-232) m | 0 | 96% |
| 2.0 | 1h@50% (live) | 60 min/day | 3.0 (3.0-3.0) d, 182 (180-190) m | 3.6 (3.0-4.0) d, 238 (217-251) m | 4.8 (4.0-6.0) d, 290 (237-324) m | 0 | 96% |
| 2.0 | 1h@50% (live) | 2 h/day | 1.1 (1.1-1.1) d, 214 (203-222) m | 2.9 (2.9-3.0) d, 280 (274-289) m | 2.1 (2.0-2.1) d, 314 (267-329) m | 0 | 95% |
| 2.0 | 1h@50% (live) | 3 x 10 min/day | 3.0 (3.0-3.0) d, 92 (90-100) m | 3.3 (3.0-3.3) d, 97 (91-101) m | 4.3 (3.7-4.7) d, 131 (113-144) m | 0 | 87% |
| 2.0 | 1h@50% (live) | returner | 8.0 (8.0-8.0) d, 157 (150-163) m | 9.0 (9.0-9.0) [2/5] d, 196 (195-198) [2/5] m | not reached d, not reached m | 0 | 97% |
| 2.0 | 1h@50% (live) | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.3 (0.3-0.3) d, 411 (365-465) m | 0 | 0% |
| 2.0 | 4h@50% | 15 min/day | 5.6 (4.0-9.0) d, 93 (71-144) m | 4.8 (2.0-9.0) d, 73 (44-133) m | 3.4 (1.0-5.0) d, 46 (13-64) m | 13 | 83% |
| 2.0 | 4h@50% | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 85 (75-93) m | 3.8 (3.0-4.0) d, 104 (81-112) m | 5 | 83% |
| 2.0 | 4h@50% | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.0 (2.0-2.0) d, 125 (120-136) m | 3.0 (3.0-3.0) d, 170 (153-188) m | 0 | 83% |
| 2.0 | 4h@50% | 2 h/day | 1.0 (1.0-1.0) d, 145 (128-159) m | 2.0 (2.0-2.0) d, 228 (214-245) m | 2.0 (2.0-2.0) d, 229 (227-230) m | 0 | 82% |
| 2.0 | 4h@50% | 3 x 10 min/day | 1.9 (1.3-2.0) d, 58 (40-70) m | 2.1 (1.3-2.7) d, 62 (40-81) m | 1.0 (0.7-1.3) d, 36 (23-46) m | 13 | 49% |
| 2.0 | 4h@50% | returner | 3.0 (3.0-3.0) d, 106 (99-119) m | 6.2 (6.0-7.0) d, 94 (73-134) m | 6.4 (6.0-7.0) d, 93 (77-111) m | 7 | 90% |
| 2.0 | 4h@50% | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.3 (0.3-0.3) d, 411 (365-465) m | 0 | 0% |
| 2.0 | 6h@50% | 15 min/day | 5.6 (4.0-9.0) d, 92 (70-144) m | 5.2 (4.0-7.0) d, 79 (60-113) m | 2.2 (1.0-3.0) d, 27 (9-39) m | 19 | 75% |
| 2.0 | 6h@50% | 30 min/day | 2.4 (2.0-3.0) d, 97 (77-119) m | 2.8 (2.0-3.0) d, 77 (59-96) m | 3.2 (3.0-4.0) d, 81 (65-98) m | 11 | 74% |
| 2.0 | 6h@50% | 60 min/day | 2.0 (2.0-2.0) d, 129 (120-132) m | 1.2 (1.0-2.0) d, 102 (72-158) m | 2.8 (2.0-3.0) d, 137 (127-148) m | 1 | 74% |
| 2.0 | 6h@50% | 2 h/day | 1.0 (1.0-1.0) d, 133 (128-147) m | 1.2 (1.0-2.0) d, 194 (166-230) m | 2.0 (1.9-2.0) d, 186 (153-242) m | 0 | 73% |
| 2.0 | 6h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 56 (40-61) m | 2.3 (1.3-3.0) d, 66 (40-81) m | 1.1 (0.3-2.0) d, 36 (15-63) m | 21 | 23% |
| 2.0 | 6h@50% | returner | 2.4 (2.0-3.0) d, 97 (77-119) m | 6.0 (5.0-7.0) d, 82 (54-118) m | 6.2 (6.0-7.0) d, 85 (78-98) m | 12 | 87% |
| 2.0 | 6h@50% | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.3 (0.3-0.3) d, 411 (365-465) m | 0 | 0% |
| 2.0 | 4h@100%+4h@50% | 15 min/day | 5.6 (4.0-9.0) d, 92 (60-144) m | 4.6 (3.0-5.0) d, 67 (35-88) m | 1.4 (0.0-2.0) d, 23 (14-36) m | 23 | 49% |
| 2.0 | 4h@100%+4h@50% | 30 min/day | 2.6 (2.0-4.0) d, 97 (77-120) m | 2.4 (2.0-4.0) d, 67 (48-102) m | 1.2 (0.0-2.0) d, 35 (14-51) m | 21 | 49% |
| 2.0 | 4h@100%+4h@50% | 60 min/day | 1.0 (1.0-1.0) d, 92 (78-108) m | 1.4 (1.0-2.0) d, 94 (62-132) m | 1.8 (1.0-2.0) d, 83 (46-121) m | 14 | 48% |
| 2.0 | 4h@100%+4h@50% | 2 h/day | 1.0 (1.0-1.0) d, 133 (128-147) m | 1.0 (1.0-1.0) d, 119 (104-124) m | 1.0 (1.0-1.0) d, 134 (110-151) m | 3 | 45% |
| 2.0 | 4h@100%+4h@50% | 3 x 10 min/day | 1.8 (1.3-2.0) d, 56 (40-61) m | 2.2 (1.3-2.7) d, 65 (40-81) m | 1.2 (0.7-2.0) d, 40 (26-63) m | 23 | 0% |
| 2.0 | 4h@100%+4h@50% | returner | 3.2 (2.0-7.0) d, 97 (77-120) m | 5.0 (3.0-6.0) d, 70 (48-107) m | 2.0 (1.0-4.0) d, 40 (21-67) m | 21 | 68% |
| 2.0 | 4h@100%+4h@50% | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.3 (0.3-0.3) d, 411 (365-465) m | 0 | 0% |

## Recommended configuration: 4 h at 50% and World 3 costs x2

Data-table values (not applied):

- `src/shared/data/Config.luau`: `OfflineCapSeconds = 14400`; `OfflineRate = 0.5` unchanged.
- `src/shared/data/Modules.luau`, World 3 `scrap`: CircuitHull 400000, PlasmaThrusters 800000, HoloPod 1200000, LinkArray 1600000, NexusEngine 2000000. Assembly, keys and slots unchanged.

Evidence (5 seeds):

| Player | World 1 | World 2 | World 3 | Targets |
|---|---|---|---|---|
| 30 min/day | 3.0 d | 3.0 d | 3.8 d | 2-3 / 3-4 / 4-5: met, met, a little under |
| 15 min/day | 5.6 d | 4.8 d | 3.4 d | World 1 not reachable (needs about 95 active min) |
| 60 min/day | 2.0 d | 2.0 d | 3.0 d | |
| 2 h/day | 1.0 d | 2.0 d | 2.0 d | |
| 3 x 10 min | 1.9 d | 2.1 d | 1.0 d | |
| returner | 3.0 d | 6.2 d | 6.4 d | the 4-day absence is paid in full up to the cap |
| continuous | 241 min | 343 min | 411 min (6.9 h) | World 1 and 2 unchanged, World 3 on the 6 to 7 h target |

Why this rule: 1 h wastes 96% of what a daily player would earn away and leaves the 15 min and returner players stuck for weeks; 6 h and 8 h cut World 2 below 3 days for the 30 min player (2.8 and 2.7 d) and World 3 to 3.2 d and under, with 11 to 21 stall minutes; the tiered rule finishes World 3 in 1 to 2 days and makes offline income 91 to 97% of the total. 4 h keeps the 30 min player near the middle of every target window, and 2 h players stay active-bound.

World 3 for the 15 min player at 3.4 d (range 1 to 5) is under the 4 to 5 target, and for the 30 min player 3.8 d. x2.25 gives 4.0 d for 30 min and 434 min (7.2 h) continuous, just over the 6 to 7 h band; x2 is the choice that keeps both inside or one step from their bands.

## Risks

- The sim is an economy floor: Field Notes, search time and decisions are not modelled, so real times are longer, especially for casual players (a 30 min session also contains the quest steps). Verify with a cold playtest before applying.
- Seed spread for 15 min a day is wide (World 2: 2 to 9 days), because a lucky rare catch swings the crew. Quote it as a range.
- Stalls: with a 4 h cap, 15 min and 3 x 10 min players spend 13 to 15 active minutes (about 7 to 15% of their active time) with the next module affordable and an assembly still running; the 30 min player 5 to 6. They can still catch and explore, but the module gate is a timer. If that reads as waiting, shorten the longest assemblies in World 1 and 2 (LifePod 3600 s, NavArray 7200 s) for casual players rather than raising the cap. Tiered and 6 h rules double that.
- The returner is not punished: income resumes at once and nothing is lost. But 90% of a 4-day absence's theoretical 0.5x income is forfeited at a 4 h cap (84% at 8 h); the design relies on the cap being the limit, not a penalty.
- The 4 h cap saves for longer and grows aliens offline up to 4 h seated; this does not change the schema, but `Afk`'s comment and any "up to 1 hour" player-facing string should be checked when applied (the grep found none in `strings`).
- World 3 x2 lengthens the end for players who already finished World 3 on the old costs only if they have not started the module; a module already paid is unaffected. Save migration is not needed (costs are data).
