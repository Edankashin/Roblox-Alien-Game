# Economy, Round 11 (2026-12-22)

Owner items 4, 5 and 6 of `docs/production/ROUND_11_DIRECTIVE.md`. Builds on `docs/production/reviews/2026-12-21_offline_study.md` (not repeated here). Tool: `tools/economy_r11.py` (wraps `tools/offline_study.py` and `tools/balance.py`, both unchanged). Raw data: `docs/production/reviews/r11_data/economy_r11.json` (5 seeds, the tables below) and `economy_r11_20seeds.json` (20 seeds, the check column). Reproduce: `python3 -I tools/economy_r11.py --output <file.json>` (about 20 s) and `--runs 20`.

## Summary

1. **Offline cap applied for development testing:** `Config.OfflineCapSeconds = 14400` (was 3600), `OfflineRate` 0.5 unchanged. Revert by restoring 3600.
2. **World 3 costs: 2.0x, not 1.5x.** At 30 min a day World 3 takes 2.2 days at the live costs, 3.1 at 1.5x and 4.0 at 2.0x (target 4 to 5). Continuous play: 3.7 h, 5.0 h, 6.6 h (the 6 to 7 h target from Round 8). 1.5x misses both targets. Not applied: `data/Modules.luau` is unchanged.
3. **World 1 holds its target with the 4 h cap (2.8 to 3.1 days at 30 min a day; target 2 to 3). World 2 sits on the bottom edge of its target (2.8 to 3.0 days; target 3 to 4).** A World 2 cost of 1.25x would centre it (3.3 to 3.5 days). Recommendation: leave World 2 alone until a cold playtest, because the sim is a floor; keep 1.25x as the prepared value.
4. **The queue finding corrects yesterday's note.** The "13 to 15 minutes" was the total over all three worlds (about 13 sessions), not per session: 0.6 to 1.6 blocked minutes a session on average, 6 to 9 minutes in the worst session. Most of it comes from something the server already allowed and the Ship panel hid: key parts for the next module can be gathered at any time, but the panel showed a locked row with only a name and a padlock. What the server did refuse was paying the next module (`ModulePay` answered `NotActive`).
5. **Implemented locally: one free queued module** (`Config.ModuleQueueSlots = 1`). While a module assembles, the next one shows its Scrap price and key parts and takes both; it starts by itself when the one above finishes, also while the player is away. No save-schema change. Blocked time goes from 15 minutes to 0.2 for the short-session players; World 2 for the 15 min player drops from 5.1 to 3.9 days. The Ship panel change is **not yet seen in Studio**.

## A. Offline cap (applied, reversible)

| File | Change |
|---|---|
| `src/shared/data/Config.luau` | `OfflineCapSeconds = 14400`, commented "R11: owner-approved for reversible dev testing, was 3600; revert by restoring 3600" |
| `docs/GAME_DESIGN.md` (Offline accrual line) | "capped at 4 hours of income (Round 11 development test, was about 60 minutes)" |
| `docs/vault/01-game-design/Growth-Playbook.md` (Offline earnings row) | "50% for up to 4 h in the Round 11 development test, was 60 min" |

Checked and needing no change:

- `src/shared/Economy.luau` (`offlineScrap`) and `src/server/Services/Economy.luau` (`onLoaded`: Scrap and worked time away) read the constant.
- `tests/Economy.spec.luau` builds its cases from `Config.OfflineCapSeconds` (below, at, beyond): passes at 14400.
- `src/shared/strings/en.luau`: no string names the cap or an hour (`OFFLINE_*` lines say only "while you were away").
- `tools/balance.py`, `tools/progression_sim.py`: read the constant live. `balance.py`'s code and options are unchanged; its daily column will read the 4 h cap the next time someone regenerates `docs/vault/01-game-design/Balance-Report.md`. I did not regenerate it (it is a generated design note and still says 3600 s; regenerate it only if the cap is kept).
- `data/Afk.luau`, `Services/Afk.luau`, `Decisions.md` B4 name the constant, not a number. `data/Habitats` and `data/Outposts` have their own 24 h collect caps (untouched).
- Left as history: `docs/GAME_DESIGN.md` shop row "Longer offline shift (cap 60 to 180 min)" (a pass withdrawn on 2026-10-07) and Asks-Ledger row 3 ("a one-hour offline cap", a dated record).

What the cap does besides Scrap: aliens seated when the player leaves now gain up to 4 h of worked time per absence (growth: Grown at 2 h worked), so a first overnight absence can grow a crew a stage. That is in the sim.

Reference, the revert state (1 h cap, live costs, Round 10 behaviour; 5 seeds):

| Player | World 1 | World 2 | World 3 | Offline share of Scrap |
|---|---|---|---|---:|
| 15 min/day | 6.8 (6.0-8.0) d, 112 (103-121) m | 9.0 (8.0-10.0) d, 135 (117-154) m | 6.0 (6.0-6.0) [1/5] d, 83 (83-83) [1/5] m | 65% |
| 30 min/day | 5.0 (5.0-5.0) d, 157 (150-163) m | 6.4 (6.0-7.0) d, 194 (175-214) m | 4.4 (4.0-5.0) d, 136 (121-145) m | 49% |
| 60 min/day | 3.0 (3.0-3.0) d, 182 (180-190) m | 3.6 (3.0-4.0) d, 238 (217-251) m | 2.8 (2.0-4.0) d, 166 (145-193) m | 33% |
| 2 h/day | 1.1 (1.1-1.1) d, 214 (203-222) m | 2.9 (2.9-3.0) d, 280 (274-289) m | 1.2 (1.1-2.0) d, 204 (193-231) m | 18% |
| 3 x 10 min/day | 3.0 (3.0-3.0) d, 92 (90-100) m | 3.3 (3.0-3.3) d, 97 (91-101) m | 2.3 (2.0-2.7) d, 71 (62-83) m | 74% |
| returner | 8.0 (8.0-8.0) d, 157 (150-163) m | 9.0 (9.0-9.0) [2/5] d, 196 (195-198) [2/5] m | not reached d, not reached m | 46% |
| continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.1-0.2) d, 218 (197-240) m | 0% |

## B. World 3 costs at 1.0x, 1.5x, 2.0x under the 4 h cap

Method: as the Round 10 study. Seven player types, 5 seeds (mean and range), 21-day horizon, 4 h at 50%. Days are wall days from arriving in the world to its last module (whole days for daily players, because a finished module is seen at the next visit); minutes are active minutes. "Longest wait between two purchases" is the longest stretch inside World 3 from one module payment to the next (the save-up the player sits through with nothing in the ship to buy); "longest blocked stretch" is the longest unbroken active time with the next module affordable and no way to pay for it. Two behaviours are shown: the local build with the queue (B1), and the Round 10 behaviour (B2), which is the pessimistic end of today's live rules.

### B1. Queue on (the local build)

| W3 cost | Player | World 1 | World 2 | World 3 | 20-seed mean days (W1 / W2 / W3) | Offline share of Scrap | Longest wait between two W3 purchases (active min; wall days) | Longest blocked stretch (min) |
|---|---|---|---|---|---|---:|---|---:|
| 1x | 15 min/day | 4.4 (3.0-6.0) d, 75 (57-101) m | 3.6 (3.0-6.0) d, 53 (35-88) m | 2.6 (2.0-3.0) d, 36 (33-39) m | 4.5 / 3.9 / 2.5 | 88% | 19 (15-32); 1.2 (1.0-2.0) | 0.3 |
| 1x | 30 min/day | 2.4 (2.0-3.0) d, 83 (70-104) m | 2.8 (2.0-3.0) d, 83 (63-91) m | 2.4 (2.0-3.0) d, 73 (53-81) m | 2.8 / 2.8 / 2.2 | 80% | 29 (23-30); 1.0 (1.0-1.0) | 0.2 |
| 1x | 60 min/day | 2.0 (2.0-2.0) d, 129 (128-130) m | 2.0 (2.0-2.0) d, 129 (121-152) m | 1.8 (1.0-2.0) d, 101 (82-112) m | 2.0 / 2.1 / 1.7 | 67% | 49 (33-59); 1.0 (1.0-1.0) | 0.1 |
| 1x | 2 h/day | 1.0 (1.0-1.0) d, 148 (130-190) m | 1.8 (1.1-2.0) d, 220 (181-243) m | 1.2 (1.0-1.9) d, 119 (112-129) m | 1.0 / 1.8 / 1.1 | 53% | 61 (48-74); 0.9 (0.9-1.0) | 0.1 |
| 1x | 3 x 10 min/day | 2.1 (1.3-3.0) d, 64 (41-99) m | 1.5 (1.3-1.7) d, 44 (40-50) m | 0.7 (0.3-1.3) d, 24 (10-43) m | 1.9 / 1.7 / 0.7 | 92% | 15 (5-35); 0.5 (0.0-1.3) | 0.3 |
| 1x | returner | 2.4 (2.0-3.0) d, 83 (70-104) m | 5.8 (5.0-6.0) d, 88 (63-104) m | 3.4 (2.0-6.0) d, 62 (49-84) m | 3.0 / 5.6 / 4.5 | 79% | 26 (19-32); 2.2 (1.0-4.0) | 0.2 |
| 1x | continuous | 0.2 (0.2-0.2) d, 238 (220-254) m | 0.2 (0.2-0.3) d, 335 (275-369) m | 0.1 (0.1-0.2) d, 214 (175-246) m | 0.2 / 0.2 / 0.2 | 0% | 61 (46-69); 0.0 (0.0-0.0) | 0.0 |
| 1.5x | 15 min/day | 4.4 (3.0-6.0) d, 75 (57-101) m | 3.6 (3.0-6.0) d, 53 (35-88) m | 3.8 (3.0-4.0) d, 52 (36-63) m | 4.5 / 3.9 / 3.6 | 88% | 21 (15-30); 1.2 (1.0-2.0) | 0.3 |
| 1.5x | 30 min/day | 2.4 (2.0-3.0) d, 83 (70-104) m | 2.8 (2.0-3.0) d, 83 (63-91) m | 3.2 (3.0-4.0) d, 88 (81-111) m | 2.8 / 2.8 / 3.1 | 81% | 30 (30-30); 1.0 (1.0-1.0) | 0.2 |
| 1.5x | 60 min/day | 2.0 (2.0-2.0) d, 129 (128-130) m | 2.0 (2.0-2.0) d, 129 (121-152) m | 2.2 (2.0-3.0) d, 137 (114-165) m | 2.0 / 2.1 / 2.3 | 65% | 57 (49-60); 1.0 (1.0-1.0) | 0.1 |
| 1.5x | 2 h/day | 1.0 (1.0-1.0) d, 148 (130-190) m | 1.8 (1.1-2.0) d, 220 (181-243) m | 1.4 (1.0-2.0) d, 193 (145-231) m | 1.0 / 1.8 / 1.4 | 47% | 83 (62-100); 1.0 (0.9-1.0) | 0.0 |
| 1.5x | 3 x 10 min/day | 2.1 (1.3-3.0) d, 64 (41-99) m | 1.5 (1.3-1.7) d, 44 (40-50) m | 1.2 (0.3-3.0) d, 39 (13-93) m | 1.9 / 1.7 / 1.0 | 92% | 24 (5-70); 0.8 (0.3-2.3) | 0.3 |
| 1.5x | returner | 2.4 (2.0-3.0) d, 83 (70-104) m | 5.8 (5.0-6.0) d, 88 (63-104) m | 5.8 (5.0-6.0) d, 81 (78-83) m | 3.0 / 5.6 / 6.0 | 79% | 31 (30-37); 4.0 (4.0-4.0) | 0.2 |
| 1.5x | continuous | 0.2 (0.2-0.2) d, 238 (220-254) m | 0.2 (0.2-0.3) d, 335 (275-369) m | 0.2 (0.2-0.2) d, 304 (265-338) m | 0.2 / 0.2 / 0.2 | 0% | 86 (75-97); 0.1 (0.1-0.1) | 0.0 |
| 2x | 15 min/day | 4.4 (3.0-6.0) d, 75 (57-101) m | 3.6 (3.0-6.0) d, 53 (35-88) m | 4.8 (4.0-5.0) d, 67 (52-81) m | 4.5 / 3.9 / 4.7 | 89% | 27 (17-33); 1.8 (1.0-2.0) | 0.3 |
| 2x | 30 min/day | 2.4 (2.0-3.0) d, 83 (70-104) m | 2.8 (2.0-3.0) d, 83 (63-91) m | 4.0 (3.0-6.0) d, 118 (81-191) m | 2.8 / 2.8 / 4.0 | 80% | 46 (30-108); 1.4 (1.0-3.0) | 0.2 |
| 2x | 60 min/day | 2.0 (2.0-2.0) d, 129 (128-130) m | 2.0 (2.0-2.0) d, 129 (121-152) m | 3.2 (3.0-4.0) d, 177 (169-201) m | 2.0 / 2.1 / 3.0 | 68% | 61 (60-63); 1.0 (1.0-1.0) | 0.0 |
| 2x | 2 h/day | 1.0 (1.0-1.0) d, 148 (130-190) m | 1.8 (1.1-2.0) d, 220 (181-243) m | 2.0 (2.0-2.0) d, 224 (196-232) m | 1.0 / 1.8 / 1.9 | 52% | 80 (77-89); 1.0 (0.9-1.0) | 0.0 |
| 2x | 3 x 10 min/day | 2.1 (1.3-3.0) d, 64 (41-99) m | 1.5 (1.3-1.7) d, 44 (40-50) m | 1.1 (0.7-1.7) d, 38 (23-54) m | 1.9 / 1.7 / 1.3 | 92% | 17 (10-20); 0.6 (0.3-0.7) | 0.3 |
| 2x | returner | 2.4 (2.0-3.0) d, 83 (70-104) m | 5.8 (5.0-6.0) d, 88 (63-104) m | 6.8 (6.0-7.0) d, 102 (81-112) m | 3.0 / 5.6 / 6.8 | 81% | 32 (29-41); 4.2 (4.0-5.0) | 0.2 |
| 2x | continuous | 0.2 (0.2-0.2) d, 238 (220-254) m | 0.2 (0.2-0.3) d, 335 (275-369) m | 0.3 (0.2-0.3) d, 376 (329-398) m | 0.2 / 0.2 / 0.3 | 0% | 106 (89-120); 0.1 (0.1-0.1) | 0.0 |

### B2. Round 10 behaviour (keys gathered only after the module finishes, no ordering ahead)

| W3 cost | Player | World 1 | World 2 | World 3 | 20-seed mean days (W1 / W2 / W3) | Offline share of Scrap | Longest wait between two W3 purchases (active min; wall days) | Longest blocked stretch (min) |
|---|---|---|---|---|---|---:|---|---:|
| 1x | 15 min/day | 5.6 (4.0-9.0) d, 93 (71-144) m | 4.8 (2.0-9.0) d, 73 (44-133) m | 2.4 (1.0-4.0) d, 31 (13-53) m | 5.2 / 5.1 / 1.9 | 88% | 19 (6-45); 1.4 (1.0-3.0) | 8.3 |
| 1x | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 85 (75-93) m | 2.2 (2.0-3.0) d, 65 (51-82) m | 3.1 / 3.0 / 2.1 | 79% | 27 (19-30); 1.0 (1.0-1.0) | 8.6 |
| 1x | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.0 (2.0-2.0) d, 125 (120-136) m | 1.8 (1.0-2.0) d, 102 (88-110) m | 2.0 / 2.0 / 1.9 | 67% | 43 (35-48); 1.0 (1.0-1.0) | 0.6 |
| 1x | 2 h/day | 1.0 (1.0-1.0) d, 145 (128-159) m | 2.0 (2.0-2.0) d, 228 (214-245) m | 1.0 (1.0-1.0) d, 122 (110-144) m | 1.0 / 2.0 / 1.0 | 52% | 59 (53-71); 0.9 (0.9-0.9) | 2.5 |
| 1x | 3 x 10 min/day | 1.9 (1.3-2.0) d, 58 (40-70) m | 2.1 (1.3-2.7) d, 62 (40-81) m | 0.7 (0.3-1.3) d, 25 (14-43) m | 2.1 / 2.1 / 0.7 | 92% | 15 (4-35); 0.7 (0.3-1.3) | 8.3 |
| 1x | returner | 3.0 (3.0-3.0) d, 106 (99-119) m | 6.2 (6.0-7.0) d, 94 (73-134) m | 5.2 (5.0-6.0) d, 59 (40-100) m | 3.4 / 5.8 / 5.0 | 80% | 32 (23-49); 4.0 (4.0-4.0) | 8.6 |
| 1x | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.1-0.2) d, 218 (197-240) m | 0.2 / 0.2 / 0.2 | 0% | 63 (55-68); 0.0 (0.0-0.0) | 0.0 |
| 1.5x | 15 min/day | 5.6 (4.0-9.0) d, 93 (71-144) m | 4.8 (2.0-9.0) d, 73 (44-133) m | 2.8 (1.0-4.0) d, 37 (13-53) m | 5.2 / 5.1 / 2.8 | 88% | 19 (6-45); 1.4 (1.0-3.0) | 8.3 |
| 1.5x | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 85 (75-93) m | 3.0 (3.0-3.0) d, 81 (79-83) m | 3.1 / 3.0 / 3.1 | 81% | 31 (30-32); 1.0 (1.0-1.0) | 8.6 |
| 1.5x | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.0 (2.0-2.0) d, 125 (120-136) m | 2.4 (2.0-3.0) d, 139 (111-170) m | 2.0 / 2.0 / 2.5 | 67% | 57 (49-60); 1.0 (1.0-1.0) | 1.2 |
| 1.5x | 2 h/day | 1.0 (1.0-1.0) d, 145 (128-159) m | 2.0 (2.0-2.0) d, 228 (214-245) m | 1.1 (1.0-1.1) d, 192 (181-224) m | 1.0 / 2.0 / 1.2 | 44% | 81 (72-97); 1.0 (1.0-1.0) | 2.5 |
| 1.5x | 3 x 10 min/day | 1.9 (1.3-2.0) d, 58 (40-70) m | 2.1 (1.3-2.7) d, 62 (40-81) m | 0.6 (0.3-0.7) d, 23 (16-26) m | 2.1 / 2.1 / 0.8 | 92% | 11 (7-16); 0.5 (0.3-0.7) | 8.3 |
| 1.5x | returner | 3.0 (3.0-3.0) d, 106 (99-119) m | 6.2 (6.0-7.0) d, 94 (73-134) m | 6.2 (6.0-7.0) d, 85 (69-111) m | 3.4 / 5.8 / 5.8 | 80% | 31 (30-33); 4.0 (4.0-4.0) | 8.6 |
| 1.5x | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.2 (0.2-0.2) d, 305 (297-316) m | 0.2 / 0.2 / 0.2 | 0% | 84 (77-90); 0.1 (0.1-0.1) | 0.0 |
| 2x | 15 min/day | 5.6 (4.0-9.0) d, 93 (71-144) m | 4.8 (2.0-9.0) d, 73 (44-133) m | 3.4 (1.0-5.0) d, 46 (13-64) m | 5.2 / 5.1 / 3.6 | 89% | 19 (6-32); 1.6 (1.0-2.0) | 8.3 |
| 2x | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 85 (75-93) m | 3.8 (3.0-4.0) d, 104 (81-112) m | 3.1 / 3.0 / 3.9 | 81% | 30 (30-30); 1.0 (1.0-1.0) | 8.6 |
| 2x | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.0 (2.0-2.0) d, 125 (120-136) m | 3.0 (3.0-3.0) d, 170 (153-188) m | 2.0 / 2.0 / 3.0 | 68% | 60 (60-60); 1.0 (1.0-1.0) | 0.6 |
| 2x | 2 h/day | 1.0 (1.0-1.0) d, 145 (128-159) m | 2.0 (2.0-2.0) d, 228 (214-245) m | 2.0 (2.0-2.0) d, 229 (227-230) m | 1.0 / 2.0 / 2.0 | 53% | 88 (77-93); 1.0 (0.9-1.0) | 2.5 |
| 2x | 3 x 10 min/day | 1.9 (1.3-2.0) d, 58 (40-70) m | 2.1 (1.3-2.7) d, 62 (40-81) m | 1.0 (0.7-1.3) d, 36 (23-46) m | 2.1 / 2.1 / 1.1 | 92% | 20 (14-33); 0.7 (0.3-1.0) | 8.3 |
| 2x | returner | 3.0 (3.0-3.0) d, 106 (99-119) m | 6.2 (6.0-7.0) d, 94 (73-134) m | 6.4 (6.0-7.0) d, 93 (77-111) m | 3.4 / 5.8 / 6.5 | 80% | 31 (30-35); 4.0 (4.0-4.0) | 8.6 |
| 2x | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.3 (0.3-0.3) d, 411 (365-465) m | 0.2 / 0.2 / 0.3 | 0% | 115 (106-133); 0.1 (0.1-0.1) | 0.0 |

Reading it (30 min a day, the casual target; 20-seed means in brackets):

| | World 1 (target 2 to 3 d) | World 2 (target 3 to 4 d) | World 3 (target 4 to 5 d) | World 3 continuous (target 6 to 7 h) |
|---|---|---|---|---|
| 1.0x | 2.4 to 3.0 (2.8 to 3.1) | 2.8 to 3.0 (2.8 to 3.0) | 2.2 to 2.4 (2.1 to 2.2) | 3.7 h |
| 1.5x | same | same | 3.0 to 3.2 (3.1) | 5.0 h |
| 2.0x | same | same | 3.8 to 4.0 (3.9 to 4.0) | 6.6 h |

- **1.5x does not reach either World 3 target** (3.1 days, 5.0 h). **2.0x reaches the bottom of both** (4.0 days, 6.6 h).
- The price of 2.0x is the save-up before the last module: the longest wait between two World 3 purchases grows from about 29 active minutes (one session) to 46 (range 30 to 108; one seed needed three days) for the 30 min player, and from 61 to 106 minutes for continuous play. For the 15 min player it is 27 minutes, about two visits. That is the stretch to fill with something to do (see "What the sim does not model").
- Offline share of Scrap does not move with the cost scale: 79 to 81% at 30 min a day, 88 to 89% at 15 min, 92% at 3 x 10 min, 44 to 53% at 2 h. It was 49% at 30 min under the 1 h cap. The 4 h cap makes this an idle game for short-session players; that is the owner's approved test, and the number to watch in a playtest.
- The 15 min player finishes World 3 at 2.0x in 4.7 days with the queue (3.6 without). World 1 stays at 4.5 to 5.2 days for that player under any cap (it needs about 75 to 95 active minutes); the World 1 target is a 30 min target.
- The 3 x 10 min player is the fastest wall-clock player by far (World 3 at 2.0x in 1.1 days): three absences a day each collect up to 4 h. If that pattern turns out to be common, the cap is paying per visit, not per day; a daily ceiling would be the fix, not a cost change. Not proposed now.

### Worlds 1 and 2 with the 4 h cap

World 1 does not undershoot: 2.8 to 3.1 days at 30 min a day (20 seeds), 2.0 at 60 min, about 100 active minutes. World 2 is on the edge: 2.8 to 3.0 days at 30 min, 2.0 at 60 min.

| W2 cost | Behaviour | Player | World 1 | World 2 | World 3 | 20-seed mean days (W1 / W2 / W3) |
|---|---|---|---|---|---|---|
| 1.0x | legacy | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.0 (3.0-3.0) d, 85 (75-93) m | 3.8 (3.0-4.0) d, 104 (81-112) m | 3.1 / 3.0 / 3.9 |
| 1.0x | legacy | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.0 (2.0-2.0) d, 125 (120-136) m | 3.0 (3.0-3.0) d, 170 (153-188) m | 2.0 / 2.0 / 3.0 |
| 1.0x | legacy | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.2 (0.2-0.2) d, 343 (334-355) m | 0.3 (0.3-0.3) d, 411 (365-465) m | 0.2 / 0.2 / 0.3 |
| 1.0x | queue | 30 min/day | 2.4 (2.0-3.0) d, 83 (70-104) m | 2.8 (2.0-3.0) d, 83 (63-91) m | 4.0 (3.0-6.0) d, 118 (81-191) m | 2.8 / 2.8 / 4.0 |
| 1.0x | queue | 60 min/day | 2.0 (2.0-2.0) d, 129 (128-130) m | 2.0 (2.0-2.0) d, 129 (121-152) m | 3.2 (3.0-4.0) d, 177 (169-201) m | 2.0 / 2.1 / 3.0 |
| 1.0x | queue | continuous | 0.2 (0.2-0.2) d, 238 (220-254) m | 0.2 (0.2-0.3) d, 335 (275-369) m | 0.3 (0.2-0.3) d, 376 (329-398) m | 0.2 / 0.2 / 0.3 |
| 1.25x | legacy | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 3.6 (3.0-4.0) d, 104 (88-123) m | 4.0 (4.0-4.0) d, 114 (109-131) m | 3.1 / 3.5 / 3.9 |
| 1.25x | legacy | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 2.6 (2.0-3.0) d, 171 (155-183) m | 2.8 (2.0-3.0) d, 164 (148-184) m | 2.0 / 2.6 / 2.8 |
| 1.25x | legacy | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.3 (0.3-0.3) d, 421 (408-426) m | 0.3 (0.3-0.3) d, 394 (365-404) m | 0.2 / 0.3 / 0.3 |
| 1.25x | queue | 30 min/day | 2.4 (2.0-3.0) d, 83 (70-104) m | 3.4 (3.0-4.0) d, 103 (87-120) m | 4.0 (3.0-5.0) d, 110 (92-142) m | 2.8 / 3.3 / 4.0 |
| 1.25x | queue | 60 min/day | 2.0 (2.0-2.0) d, 129 (128-130) m | 2.4 (2.0-3.0) d, 152 (120-184) m | 2.8 (2.0-3.0) d, 152 (115-172) m | 2.0 / 2.5 / 2.8 |
| 1.25x | queue | continuous | 0.2 (0.2-0.2) d, 238 (220-254) m | 0.3 (0.3-0.3) d, 436 (417-454) m | 0.3 (0.3-0.3) d, 399 (372-436) m | 0.2 / 0.3 / 0.3 |
| 1.5x | legacy | 30 min/day | 3.0 (3.0-3.0) d, 106 (99-119) m | 4.2 (4.0-5.0) d, 124 (118-134) m | 4.0 (3.0-5.0) d, 113 (100-140) m | 3.1 / 4.0 / 4.0 |
| 1.5x | legacy | 60 min/day | 2.0 (2.0-2.0) d, 130 (130-132) m | 3.0 (3.0-3.0) d, 186 (176-213) m | 3.0 (2.0-4.0) d, 174 (117-210) m | 2.0 / 3.1 / 2.9 |
| 1.5x | legacy | continuous | 0.2 (0.2-0.2) d, 241 (232-248) m | 0.4 (0.3-0.4) d, 504 (478-538) m | 0.3 (0.2-0.3) d, 377 (330-422) m | 0.2 / 0.4 / 0.3 |
| 1.5x | queue | 30 min/day | 2.4 (2.0-3.0) d, 83 (70-104) m | 4.2 (4.0-5.0) d, 127 (117-140) m | 3.6 (3.0-4.0) d, 99 (81-125) m | 2.8 / 4.0 / 3.8 |
| 1.5x | queue | 60 min/day | 2.0 (2.0-2.0) d, 129 (128-130) m | 3.0 (3.0-3.0) d, 189 (180-211) m | 2.6 (2.0-3.0) d, 153 (128-169) m | 2.0 / 3.1 / 2.9 |
| 1.5x | queue | continuous | 0.2 (0.2-0.2) d, 238 (220-254) m | 0.4 (0.3-0.4) d, 506 (478-550) m | 0.3 (0.2-0.3) d, 369 (332-398) m | 0.2 / 0.4 / 0.3 |

World 2 at 1.25x gives 3.3 to 3.5 days at 30 min (7.2 h continuous, up from 5.8 h); 1.5x gives 4.0 days (8.5 h continuous), the top of the window and longer than World 3, which breaks the "each world a little longer" order. So if World 2 moves, 1.25x is the value: HeatShield 75,000, IceDrill 187,500, CryoPod 375,000, BeaconArray 750,000, FrostEngine 1,250,000.

### Recommendation (one)

**Apply World 3 x2.0 after a cold playtest confirms the direction; leave Worlds 1 and 2 as they are; keep World 2 x1.25 as the prepared value if the playtest shows World 2 under 3 days at 30 min a day.** Values for `src/shared/data/Modules.luau` World 3 `scrap`: CircuitHull 400,000, PlasmaThrusters 800,000, HoloPod 1,200,000, LinkArray 1,600,000, NexusEngine 2,000,000. Assembly, keys and slots unchanged. No save migration (costs are data; a module already paid stays paid).

Why not move World 2 now: the sim is a floor. World 2 has the Field Notes chain, a night material, a blizzard material and Skaddle's fight; all of that adds real time the sim leaves out, and World 2 at 2.8 to 3.0 days needs only a few hours of that to be inside 3 to 4. World 3's gap is too large for that to close (2.2 days against 4 to 5).

Challenge to the plan: doubling a price is the cheapest way to make World 3 longer and the least interesting. World 3 is already about nine tenths Scrap-earning time (Round 10 diagnosis: 91%); at 2.0x there is a 46 to 106 minute stretch before the Nexus Engine in which the ship offers nothing. Before the costs become permanent, World 3 wants one mid-world Scrap sink or goal inside that stretch (a station upgrade, the Storage Bay's next levels, a Gadget Nook recipe), so the time is spent on choices instead of on waiting.

### What the sim does not model

- **Field Notes** (the quest chain and the Warden's gate beyond "catch the special species, then win the fight at night"): real time is longer, mostly in Worlds 1 and 2.
- **Shop and other Scrap sinks**: Storage Bay levels, Peddler goods, wardrobe. A player who spends there finishes later.
- **Events and bonuses**: Meteor Shower aside (modelled as a spawn condition), no Catch Rush rewards, no weekly or seasonal quests, no daily quests, no playtime gifts beyond Welcome Week Scrap and eggs, no Friend Boost, no power-ups, no spins. These add Scrap, so they shorten times; `docs/GAME_DESIGN.md` puts the free rewards under 3% of a player's Scrap.
- **Resting in the game** (0.5x with no cap while the game is open): a player who leaves the game open overnight is not capped at 4 h.
- **Human time**: search, reading, menus, missed taps beyond the fixed 60/15/25 hit rates, getting lost. The sim's player is an efficient bot that also re-seats its crew perfectly.
- **Server details**: offline Scrap uses the rate at departure (the server uses the rate at rejoin); in queue mode the sim re-seats the crew when a module finishes away (the server does not).
- Seed spread is wide for the 15 min player (World 2: 3 to 6 days). Quote ranges, not means.

## C. The construction queue and needless idle time

### What the code allowed before this round

| Question | Answer | Where |
|---|---|---|
| Buy or queue the next module while one assembles? | **No.** `ModulePay` and `ModuleInsertKey` took only the active module (the first unfinished one); anything else answered `NotActive`. | `src/server/Services/Economy.luau` (`onModulePay`, `onModuleInsertKey`) |
| Gather the next module's key parts during assembly? | **Yes.** Collecting a node has no module gate; parts sit in `inventory.keyMaterials`. The Warden's Core also drops into the inventory. | `src/server/Services/Materials.luau`, `Catching.luau` |
| Did the player know what the next module needs? | **No.** The Ship panel drew every later module as a locked row: number, name, padlock. No price, no part. | `src/client/UI/ShipScreen.luau` |
| Is Scrap lost while blocked? | No. There is no Scrap cap; income keeps piling up. | |
| Any queue, second build slot, rush or speed-up? | **None.** `ModuleRush` is a row in `data/Shop.luau` (59 Robux, `productId = 0`) with no grant behind it, so the shelf hides it. | `src/shared/data/Shop.luau`, `ShelfMath` |
| Does assembly run offline? | Yes, for the one module already started. When it finishes while the player is away, the bench stands empty until the next visit. | `Economy.progressAt`, `onLoaded` |

So the dead time had two parts: a player who did not know what to gather next (the panel), and Scrap in hand with no way to commit it (the server), which also left the bench empty for the rest of an absence.

### How much idle time (live costs, 4 h cap)

Three behaviours: **legacy** is the Round 10 sim (the player only catches during assembly; in effect a player who follows the panel). **pregather** is the best a player could do under the old server rules (gathers the next parts during assembly, cannot pay). **queue** is the local build. "Blocked" means: a module is assembling, another follows, its Scrap is in hand (and in pregather its parts too), and nothing can be done with it.

| Player | Behaviour | Blocked min, whole run (5 seeds; 20 seeds) | Share of active time | Per session, mean (W1 / W2 / W3) | Worst single session (W1 / W2 / W3) | Longest blocked stretch | Hours away with an empty bench although Scrap and keys were in hand (W1 / W2 / W3) | Days W1 / W2 / W3 (20 seeds) |
|---|---|---:|---:|---|---|---:|---|---|
| 15 min/day | legacy | 15.0; 11.8 | 7.6% | 0.6 / 1.6 / 1.5 | 8 / 6 / 6 | 8.3 | 0.0 / 0.0 / 0.0 | 5.2 / 5.1 / 1.9 |
| 15 min/day | pregather | 1.8; 2.7 | 1.1% | 0.2 / 0.2 / 0.1 | 4 / 3 / 1 | 4.3 | 2.4 / 7.1 / 0.0 | 4.5 / 4.3 / 2.6 |
| 15 min/day | queue | 0.2; 0.2 | 0.1% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.3 | 1.2 / 1.2 / 0.0 | 4.5 / 3.9 / 2.5 |
| 30 min/day | legacy | 5.8; 4.5 | 2.3% | 1.3 / 0.0 / 0.3 | 9 / 0 / 2 | 8.6 | 1.2 / 0.0 / 0.0 | 3.1 / 3.0 / 2.1 |
| 30 min/day | pregather | 1.1; 0.7 | 0.5% | 0.3 / 0.0 / 0.0 | 6 / 0 / 0 | 5.5 | 2.3 / 1.2 / 1.2 | 2.8 / 2.8 / 2.2 |
| 30 min/day | queue | 0.0; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.2 | 2.3 / 1.2 / 1.2 | 2.8 / 2.8 / 2.2 |
| 60 min/day | legacy | 0.2; 0.4 | 0.1% | 0.0 / 0.0 / 0.1 | 0 / 0 / 1 | 0.6 | 0.0 / 0.0 / 0.0 | 2.0 / 2.0 / 1.9 |
| 60 min/day | pregather | 0.0; 0.1 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.1 | 0.0 / 0.0 / 0.0 | 2.0 / 2.1 / 1.7 |
| 60 min/day | queue | 0.0; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.1 | 0.0 / 0.0 / 0.0 | 2.0 / 2.1 / 1.7 |
| 2 h/day | legacy | 0.9; 0.9 | 0.2% | 0.0 / 0.2 / 0.4 | 0 / 2 / 1 | 2.5 | 0.0 / 0.0 / 0.0 | 1.0 / 2.0 / 1.0 |
| 2 h/day | pregather | 0.3; 0.2 | 0.1% | 0.0 / 0.0 / 0.3 | 0 / 0 / 1 | 0.8 | 0.0 / 0.0 / 1.1 | 1.0 / 1.8 / 1.1 |
| 2 h/day | queue | 0.1; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.1 | 0.0 / 0.0 / 1.1 | 1.0 / 1.8 / 1.1 |
| 3 x 10 min/day | legacy | 15.4; 15.9 | 10.6% | 0.6 / 1.3 / 1.6 | 8 / 6 / 0 | 8.3 | 0.0 / 0.4 / 0.0 | 2.1 / 2.1 / 0.7 |
| 3 x 10 min/day | pregather | 1.9; 3.1 | 1.3% | 0.1 / 0.1 / 0.4 | 1 / 4 / 0 | 3.9 | 0.8 / 1.2 / 0.0 | 1.9 / 1.9 / 0.7 |
| 3 x 10 min/day | queue | 0.2; 0.2 | 0.2% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.3 | 0.0 / 0.0 / 0.0 | 1.9 / 1.7 / 0.7 |
| returner | legacy | 7.1; 5.0 | 2.7% | 1.3 / 0.5 / 0.2 | 9 / 7 / 1 | 8.6 | 1.2 / 0.0 / 0.0 | 3.4 / 5.8 / 5.0 |
| returner | pregather | 1.1; 0.7 | 0.5% | 0.3 / 0.0 / 0.0 | 6 / 0 / 0 | 5.5 | 2.3 / 4.8 / 0.0 | 3.0 / 5.6 / 4.3 |
| returner | queue | 0.0; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.2 | 2.3 / 4.8 / 0.0 | 3.0 / 5.6 / 4.5 |
| continuous | legacy | 0.0; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.0 | 0.0 / 0.0 / 0.0 | 0.2 / 0.2 / 0.2 |
| continuous | pregather | 0.0; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.0 | 0.0 / 0.0 / 0.0 | 0.2 / 0.2 / 0.2 |
| continuous | queue | 0.0; 0.0 | 0.0% | 0.0 / 0.0 / 0.0 | 0 / 0 / 0 | 0.0 | 0.0 / 0.0 / 0.0 | 0.2 / 0.2 / 0.2 |

- Correction to the Round 10 note: the 13 to 15 minutes are the total over the whole run. For the 15 min player that is 12 to 15 minutes over about 14 sessions: 0.6 to 1.6 minutes a session on average, concentrated in about one session per world (up to three for 3 x 10 min) where 6 to 9 minutes of a 15 minute visit are blocked (7.6% of all active time; 10.6% for 3 x 10 min). The 30 min player has one bad session in World 1 (9 minutes, behind the Life Pod and Nav Array). Players at 60 min and up are not affected.
- Knowing what to gather removes most of it (15.0 to 1.8 minutes), because the blocked minutes turn into key runs. It also makes World 1 about a day shorter for the 15 min player (5.2 to 4.5 days).
- Paying ahead removes the rest (1.8 to 0.2 minutes; worst session 4 minutes to 0) and stops the bench standing empty: for the 15 min player in World 2, 7.1 h away per run with Scrap and parts in hand and nothing assembling become 1.2 h, and World 2 goes from 4.3 to 3.9 days. For the 30 min player the queue changes no day count; it only removes the blocked minutes.
- The small remainder of "empty bench" hours under the queue is the sim's player running out of session on the walk back to the ship.

### The change (implemented locally)

**One free queued module.** While the active module assembles (both gates paid), the next module opens: the panel shows its card with the same Pay and Add buttons, and the server accepts both. Once its two gates are paid it is queued, and it starts at the exact moment the module above finishes, also offline (a long absence can finish both). It is free, the same for everyone, cannot be bought, and adds no timer: nothing waits that did not wait before. `Config.ModuleQueueSlots = 0` turns it off and restores the old rule exactly.

Why this and not the alternatives: letting parts be gathered during assembly was already true (it needed showing, which the same card does). A second build slot running in parallel would shorten every world and is the classic paid upsell; not wanted. Shortening the long assemblies (yesterday's fallback) changes pacing for everyone to fix a problem only short sessions have.

| File | What |
|---|---|
| `src/shared/data/Config.luau` | `ModuleQueueSlots = 1` |
| `src/shared/ModuleQueue.luau` (new) | Pure rules: `Slots`, `LastOpenIndex`, `PayableIndex`, `IsQueued`, `FinishTime`, `Settle` (advances the chain to a clock time; an order starts at the finish time of the module before it) |
| `src/server/Services/Economy.luau` | `onModulePay` and `onModuleInsertKey` accept the active module or one that can be ordered ahead (`payableModule`); only the active module's clock starts with a payment. `snapshotModules` calls `ModuleQueue.Settle` (every income tick, seating change and the offline settlement), so an order starts by itself. The Tutorial hears a queue start; the first-module and first-ship analytics stay once-only when one settlement finishes two modules. `activeModule` removed (unused). |
| `src/client/UI/ShipScreen.luau` | The module after an assembling one is drawn as a second open card (blue accent) with Pay, the part count and Add; status "Order ahead: starts after the one above", then "Queued: starts after the one above". The "Finish the module above first" hint moves to the first truly locked row. |
| `src/shared/ShipMath.luau` | `WithOpenRows`: two open cards need a taller canvas; every row keeps its pixel size and the list scrolls. |
| `src/shared/strings/en.luau` | `SHIP_QUEUE_OPEN`, `SHIP_QUEUE_OPEN_SHORT`, `SHIP_QUEUED`, `SHIP_QUEUED_SHORT` |
| `tests/ModuleQueue.spec.luau` (new, 11 cases), `tests/ShipMath.spec.luau` (+1) | Which module takes payment; one slot only; progress before the time is up; the old rule without an order; an order starting at the finish time, not when the server looks; a long absence finishing two and stopping at the first unpaid one; idempotence; a paid module never stranded when the slots are turned off; zero speed. |
| `docs/vault/04-roblox-engine/Exploit-Review.md` | The `ModulePay` and `ModuleInsertKey` rows name the new rule. |

**Save schema: no change, no migration.** An order is an existing `ModuleProgress` (`scrapPaid`, `keyPaid` full, `started` false) on the module after the active one. Old saves have no such record and behave as before. If the slots are set back to 0 while a player has an order, the order is not lost: when it becomes the active module, `Settle` starts it at once.

Server authority: the client still sends a module id and nothing else; the server decides whether that module takes payment, the amounts, and when a clock starts. An exploiter can at most do what the button does. Rate limits and the in-flight refusal are unchanged. Paying ahead is final, like paying the active module (no cancel, no refund).

Design consequences to know:

- Scrap paid ahead is committed. A player who orders the Nav Array cannot spend that Scrap on a Storage Bay level. That is a choice, not a trap, but the card should stay clear about it; the status line says when it starts.
- The offline summary can now list two finished modules (`OFFLINE_LINE_MODULES` already handles a count).
- With the queue, the 3 x 10 min player finishes World 2 in 1.7 days. The queue rewards exactly the short-session pattern the 4 h cap already favours.

### Not verified, to do before this is called done

- **The Ship panel has not been seen in Studio.** Analysis and specs pass, but the second open card, the scroll position and the phone layout need a look at iPhone SE and iPad in the device emulator (two cards plus three compact rows are 1.3 list-heights; on iPhone SE the list already scrolled).
- A Studio run of the flow: pay and start module 2; open the panel: module 3 shows as "Order ahead"; add parts and pay: "Queued"; `/complete` or wait: module 3 starts with a full timer and no tap; leave with a short module assembling and one queued, rejoin later: both finished, or the second partly done, and the welcome-back lists them.
- Multi-client: one player's order does not show on another's ship.

## Tests

- `./tools/analyze.sh`: `analyze: clean`.
- Headless specs: 1,545 passed, 1 failed. The failure is `tests/LaunchStats.spec.luau` ("module returned nil"), a file the other session is writing; it is not part of this work. All `ModuleQueue`, `ShipMath` and `Economy` cases pass.
- `tools/lint_data.py`, `lint_strings.py`, `lint_remotes.py`, `lint_ui.py`: clean. `lint_vault.py` fails on a broken `[[Studio-MCP]]` link in `08-log/2026-12-21.md` (there before this work).
- `./tools/check.sh` was run once and stops at the spec failure above.

## How to revert

- Offline cap: `OfflineCapSeconds = 3600` in `src/shared/data/Config.luau` (and the two doc lines in section A).
- Queue, off without removing code: `ModuleQueueSlots = 0`. Full removal: revert `src/server/Services/Economy.luau`, `src/client/UI/ShipScreen.luau`, `src/shared/ShipMath.luau`, the four `SHIP_QUEUE*` strings, the Config line, and delete `src/shared/ModuleQueue.luau` and `tests/ModuleQueue.spec.luau`.
- World 3 and World 2 costs: nothing to revert (not applied).

## Open decisions for the owner

1. World 3 x2.0: apply after a cold playtest, or now for the development build?
2. World 2: leave, or x1.25?
3. Keep the free queue at one slot? (Recommended: yes, and never sell a second one; `ModuleRush` in `data/Shop.luau` should then be dropped or redefined.)
4. A mid-World 3 goal for the 46 to 106 minute save-up before the Nexus Engine.
5. If 3 x 10 min a day is a common pattern in playtests: a daily ceiling on offline Scrap.
