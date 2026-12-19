# Simulated player review, 2026-12-19 (lane SIM, Round 5)

**This is not human playtesting and none of it is measured retention.** Every number is one of: (S) simulated from the data tables by `tools/econ_sim.py`, `tools/progression_sim.py` or `tools/balance.py` (run with `python3 -I`; balance.py output went to the scratchpad so no vault note was rewritten), (D) read straight from a data table or doc, or (H) a hand calculation from data using the sims' own assumptions. The sims use a bot that catches every 30 s (econ_sim) or a 60/15/25 Good/Perfect/Miss split (balance.py), never gets lost, never reads a screen and fuses at once. Real players are slower, so every time here is a floor. Only worlds 0 to 2 are `built = true` in `src/shared/data/Worlds.luau`; worlds 3 to 7 have `placeId = 0`. `Species.luau` holds 35 species, all in worlds 1 (19) and 2 (16).

## Sim outputs used

| Source | Result (S) |
|---|---|
| econ_sim, catch every 30 s, 1 slot | Hull Frame 0 min, Thrusters 11 m, Life Pod 1h02, Nav Array 2h44, Engine Core 6h03 |
| econ_sim, catch every 60 s | Thrusters 13 m, Life Pod 1h16, Nav Array 3h23, Engine Core 6h45 |
| econ_sim, slots at start 2 / 4 / 6 | Engine Core 5h49 / 4h48 / 4h04 |
| balance.py, continuous play | World 1: Hull 0.8 m, Thrusters 5.0, Life Pod 35, Nav Array 112, Engine Core 248 (4.1 h). World 2 (counted from arrival): Heat Shield 2 m, Ice Drill 30, Cryo Pod 88, Beacon Array 198, Frost Engine 355 (5.9 h) |
| progression_sim, one session a day | 20 min/day: World 1 launch day 10 (3.3 h played). 45 min: day 6 (4.0 h). 120 min: day 3 (5.3 h). 480 min: day 1 (6.2 h). 10 min/day: day 16 (2.7 h played), Scrap 72% offline, 25% stations while playing, 1% catches |
| balance.py C7, World 2 snapshot | stations 97.4% of Scrap per active hour, catches 2.2%, habitats 0.0%, outposts 0.0%, Catch Rush 0.1% |
| balance.py fusion / caught mix | median 499 fusions consume 86.8% of caught copies; Legendary is 0.10% of catches (wild share 1.5%); Cosmic and Secret 0 |

## Player timelines (simulated from data; active play time unless noted)

### 1. New and impatient
| Time | State | Doing | Next goal |
|---|---|---|---|
| 5 min | about 1 to 2 k Scrap, about 15 aliens, Hull Frame done (60 Scrap, D); Thrusters near (balance 5 m, econ 11 m) | tutorial, first catch about 77 s live (QA round 3), seating | Thrusters: 2,000 Scrap, 4 Glowroot, 420 s build |
| 30 min | Thrusters done, 2 slots per station | catch loop, waiting for night | Life Pod: 45,000 Scrap, 9 Cave Crystal (night), 3,600 s build |
| 1 h | Life Pod done (econ 1h02) or 25 min past it (balance) | same loop | Nav Array: 180,000 Scrap, 12 Storm Shard (rain) |
| 3 h | Nav Array done (balance 1h52, econ 2h44) | same loop | Engine Core: 600,000 Scrap + Warden Core |
| 10 h | World 1 launched (4.1 to 6.1 h), World 2 about 4 to 6 h in | | World 2 modules |

Wall: from about 35 min there is no new system or reward tier for 50 to 110 minutes. Module Scrap steps are 33x then 22x (60, 2,000, 45,000: D `Modules.luau`, balance.py outliers). Playing harder does not shorten it: econ_sim shows 41 to 45 min blocked by key material at Life Pod, Nav Array and Engine Core (conditional night and rain materials).

### 2. Casual collector (20 min/day)
progression_sim: launch day 10, 3.3 h played, free Scrap 3%. Welcome Week (D `Gifts.luau`: day 1 300 Scrap, 2 boosts, 3 Speed Burst x2, 4 1,500 Scrap, 5 two spins, 6 Glow Lure, 7 Epic Egg) is the hook. Rarer species need a condition (Night, Rain, Shower, Warden): Legendary is 0.10% of catches (S), about 1 per 1,000 catches, about 4 h of continuous play (H, 4.05 catches/min). Cosmic spawns only in a Meteor Shower (3 min every 2 h, 20% Cosmic, D `Config.luau`): a 20-minute session overlaps one about 19% of the time (H).

### 3. Completionist
Wants all 35 species, Codex pages (+5% luck each, D `Luck.luau`), Elder growth (86,400 s seated, D `Growth.luau`), fusion to level 3 (8 copies per species, D `Fusion.luau`). Dead end: Secret has share 0 and never seats (S), Cosmic has share 0 outside showers. Offline worked time is capped at 3,600 s per absence (D `Config.OfflineCapSeconds`), so Elder needs resting in game (income 50% forever, D `Afk.luau`). After about 8 to 10 h the completionist has worlds 1 and 2 and nothing in worlds 3 to 7.

### 4. Free-to-play
Everything essential is Scrap and time. Free Scrap is 1 to 3% of total (S), so freebies are a hook, not the economy. Gear (Boots, Hoverboard, Radar, Glider) and lures are Scrap-priced (D `Shop.luau` Scrap category). Pass-only: extra station slots, companion slot 4, storage, AutoOptimize, Explorer Pack.

### 5. Paying (D `Shop.luau`, `docs/STORE-PAGE.md`; Scrap, Double Shift, Lucky Charm, mounts, Legendaries, event aliens are never sold)
| Product | Robux | What it changes |
|---|---|---|
| Starter Pack (once) | 199 | a chosen Rare, Boots, 5 Speed Burst, hover skin: small |
| SlotEveryStation1 + 2 | 399 + 799 (+3 slots together) | S: Engine Core 6h03 to 4h04 (-33%), Nav Array Scrap-blocked 53 m to 12 m; the key-material block stays (39 to 56 m). Biggest pay-to-progress item |
| Companion slot 4 / Storage / AutoOptimize / Explorer Pack | 249 / 149 / 299 / 399 | one perk slot / space only / convenience / gear also buyable with Scrap |
| Boosts | 9 to 99 | Scanner Pulse, Speed Burst x5, Steady Hands x3, Scrap Magnet x3: short power-ups, no gate skipped |
| Server Luck 2x / 4x | 249 / 999 | +1.0 / +3.0 luck for 15 min, whole server; marked `paidRandom` |
| Spins 1 / 5 / 12 | 49 / 199 / 399 | `offSale = true`; wheel has no dud, odds sum 100 (D `Spins.luau`) |

Five items are `productId = 0` and not sold (DirectRare, DirectEpic, AutoCollect, ModuleRush, RadarMk1Unlock). The rules hold: one currency, no Scrap for Robux, no random egg for Robux. The only pay-to-relieve is the slot passes, which sell time on the Scrap wall.

### 6. Explorer
Three biomes per world with day, night and weather species; weekly rotation (D `Weekly.luau`: Panpipe limited) and events. Travel aids exist (Starter mount at Hull Frame, Boots, Hoverboard, Radar). Problems from QA round 4 (not simulated): goals the player cannot see (wreck plates in the flora, a dead `CrashShip` that looks like the ship). After World 2 there is nothing to explore.

### 7. Social
Friend Boost +5% per friend up to 3 (D). The daily "catch with friend" quest (5 catches, 300 Scrap + spin) and weekly (15 catches, 2,000 Scrap + 2 spins) need a Roblox friend in the server, so a solo player can be dealt a card they cannot finish (D `DailyQuests.luau`: 1 of 8 daily and 1 of 7 weekly). Waves pay 5 Scrap each way, owner cap 100/day (D `Visiting.luau`). Referrals: inviter 500 Scrap + 2 spins up to 50 (about 25,000 Scrap, 100 spins; alt farming open, QA round 2). Group gift hidden while `Social.GroupId = 0`. There is no shared build goal: social value is play, not progress.

### 8. Returning after 1 day and after 7 days
Offline income = rate x 0.5 x min(away, 3,600 s) (D `Config.luau`), so one absence of 1 h or 7 days pays the same. At Life Pod pace (about 1,800 Scrap/min, balance) a return pays up to about 54,000 Scrap, roughly one module (H); at World 2 pace (5,100 to 7,000/min) up to about 150,000 to 210,000 (H). An assembly running when the player left finishes on the wall clock. Welcome Week unlocks by days played, never consecutive (`GIFTS_HINT` "No streak to lose"), so a 7-day absence loses nothing. Outposts cap at 24 h (D): level 1 returns 2,160 Scrap and 48 materials per absence of a day or more. Habitats cap at 24 h, 18 Scrap/h for three Commons. The daily quest set re-deals at UTC 00:00, so unclaimed quests are lost at rollover (D). A 10-min/day player gets 72% of Scrap offline (S).

### 9. Unlucky
H using balance.py's catch model (Good rolls `catchChance`, 3 sweeps a round, zones x0.85 per later round): per-encounter success about Common 98%, Uncommon 97%, Rare 94%, Epic 88%, Legendary about 58% (3 rounds). Cosmic is lower than this because its Good zone is 14% (D `Tiers.luau`); not computed. After 2 misses both zones widen x1.2 (D `HiddenKindnessZoneBonus`); tutorial trainees x1.6. Worst case is the gate clocks, not the odds: Storm Shards come only in rain (34% chance per weather roll, D `Worlds.luau`), Cave Crystals only at night (90 s of every 270 s), and a failed Warden fight blocks the horn for 900 s (D). Eggs: only Welcome Week day 7 (Epic), the 60-minute playtime gift (Rare) and the Peddler (Rare 2,500, Epic 9,000 Scrap); no egg is sold for Robux, so there is no unlucky-spender trap. Fusion is deterministic (4 copies per level).

### 10. Endgame (all eight worlds)
Not reachable. `Launch.luau` answers `NoNextWorld` for an unbuilt world and after World 2 there is none. A player who finishes World 2 (balance 4.1 + 5.9 = about 10 h active; econ_sim pace about 12 to 14 h) has no next world, no Scrap sink (Frost Engine pace about 6,900 Scrap/min against Scrap-priced items of 120 to a few thousand), no new species. The store page promises 35 aliens and two worlds, which the data matches.

### 11. Low-end mobile
D caps: `SpawnMaxWild` 80, `SpawnDensityTarget` 9, cull 180 studs, companions rendered 24 within 120 studs, beacons 4 (2 on mobile), `WeatherParticleMax` 200, `Perf.SlowFrameMs` 33. The 2026-12-09 client audit fixed its one high finding and left two medium (T-PERF-002: the Aliens screen rebuilds every card per push; one raycast per companion per frame). PROJECT_STATE blocker: "Phone performance numbers: need a real phone." No frame-time or memory number exists in the repo; this sim cannot supply one. Round 4's phone pass (iPhone 7, 16 Pro Max, iPad) found layout items: Menu drop shows 3 of 9 rows on an SE, Aliens footer faces 17 px, Aurora weather blows out the ground, night and rain come inside five minutes.

### 12. Adversarial (summary of Fake-Player-QA.md)
Four rounds (speedrunner, exploiter, kid, bored quitter; rounds 3 and 4 driven live in Studio). Fixed: leave-time losses (Legendary and above saved at once, launch saves, referral bank), Warden horn on leave, lure refunds, code burned on a failed payout, mash-to-confirm (`ConfirmTapMinSeconds` 0.8), Shop mash (`TapCooldownSeconds` 1.2), button on the jump button, trainee zones x1.6. Held: about 2,640 fuzzed calls produced nothing for nothing. Open: perfect-timing catch bot (server trusts the client stamp inside 0.45 s), the Peddler free 500-Scrap bundle farmable by server hopping, teleport trust, invite farming with alts, receipts granting in parts, Catch Rush prize lost on leave, a crash still loses up to 90 s.

## Findings by lens

**Dead ends.** (1) No World 3: play ends at about 10 h simulated. (2) No Scrap sink after the Frost Engine. (3) Secret and Cosmic cannot be caught on demand, so the Codex cannot be completed.

**Walls (over 15 min, nothing new).** World 1: Life Pod to Nav Array 50 to 110 min, Nav Array to Engine Core 135 min (balance) to 3h20 (econ_sim), with a 2h19 Scrap-blocked stretch. World 2: Cryo Pod to Beacon Array 110 min, Beacon to Frost Engine 157 min. Thrusters is a 5 to 11 minute grind right after the first quick module.

**Repetition.** One loop and one five-module template in every world; fusion consumes 86.8% of caught copies (S); the module camera pan is unskippable (QA round 1).

**Unclear objectives.** Hidden wreck plates and dark Moop; the Peddler's first visit leaves before a new player can pay; friend quests for solo players.

**Weak rewards.** Catch Scrap 10 to 3,000 (D `Tiers.luau`) against stations at 5,000+/min: catches are 1 to 2.2% of Scrap (S). Daily quests pay 200 to 500 and weekly 800 to 2,500, against 600,000 for Engine Core. Peddler Epic egg 9,000 Scrap is under 2 minutes of World 2 income. Habitats (6 to 80 Scrap/h per alien) and outposts (90/h) are 0.0% of income.

**Features nobody would use for economy.** Habitat and outpost Scrap, wave Scrap, the group gift while `GroupId = 0`. Their value is cosmetic or materials.

**Economy imbalances.** Stations 97% of Scrap; rewards tuned for World 1 do not scale; World 1 step jumps 22x to 33x; World 2's first module is 1,000x the Hull Frame.

**Worlds that feel the same.** Loop and template are shared; differences are biomes, one weather rule each, `CatchVariants`. Five of seven worlds do not exist. PROJECT_STATE scores existing and planned world visuals 6.5 to 8 against a target of 8.5.

**Pressure on young players.** No streaks or missed-day punishments (Welcome Week by days played). Pressure that exists: daily quest set expires at UTC midnight; Vaulted limited species and events (Panpipe, Haunted Nebula); Peddler leaves after 90 s every 300 s; Catch Rush every 600 s loses the prize if you leave; Meteor Showers 3 min every 2 h; Server Luck is a public 15-minute timer; the Starter Pack is the HUD offer. Pay-to-relieve: the slot passes, 1,198 Robux for the pair. Server Luck is `paidRandom`; spins are off sale.

## Top 10 improvements (benefit / cost)

| # | Change | Evidence | Trade-off |
|---|---|---|---|
| 1 | Build World 3, or say plainly before the 5.9 h of World 2 that more worlds are coming, and add a mastery sink at the end | `Worlds.luau` worlds 3 to 7 `built=false`; `Launch.luau` `NoNextWorld`; about 10 h simulated to the end | Highest cost; a placeholder end is cheap but weaker |
| 2 | Add small rewards and a named sub-goal inside the long gates (Scrap pop or spin per key material and per finished assembly) | 50 to 110 min walls (balance 35 to 112 m, econ 1h02 to 2h44), 41 to 45 m blocked by key each | A few more sources; data only via existing grant code |
| 3 | Scale quest, gift and Peddler rewards by world | Quests 300 to 2,500 Scrap vs 5,100 to 7,000 Scrap/min; Epic egg 9,000 | Re-tune so World 2 keeps its 1.57x ratio (balance.py) |
| 4 | Make catching matter again: tie fusion and Codex progress to catches, raise catch Scrap | catches 2.2% of Scrap (S); 86.8% of copies fused away (S) | Speeds the curve; re-run progression_sim |
| 5 | Keep the slot passes honest: show them after the player has felt the wall, say they skip Scrap waiting only | Engine Core 6h03 to 4h04; Nav Array Scrap-blocked 53 to 12 m (S) | Lower conversion on the biggest product |
| 6 | Deal only solo-completable quests when no friend is in the server | 1 of 8 daily and 1 of 7 weekly need a friend (D) | Small server change; fewer social nudges |
| 7 | Make the Peddler reachable for new players, price the free 500-Scrap bundle above 0 | QA round 4 and round 2 open items | A per-player hold is a design change |
| 8 | Show objectives early: compass and radar for wreck plates, night crystals, Warden horn; remove the CrashShip decoy | QA round 4 "goals the player cannot see" | Art and UI work, no balance risk |
| 9 | Soften the clocks aimed at children: Catch Rush prize survives a disconnect, daily quests carry one day, no "leaves in 90 s" urgency copy | Catch Rush prize lost on leave; UTC rollover; Peddler 90 s | Less urgency, less FOMO |
| 10 | Measure a real phone (iPhone SE, iPad) and fix T-PERF-002 | no measured phone number; PROJECT_STATE blocker | Needs the Mac and a device |

## Limits of this simulation

- Bot catch and walk models give floors, not human times.
- progression_sim leaves out the Peddler, Catch Rush, showers, Friend Boost, fusion, growth, companions and Robux; balance.py models fusion with an optimistic automatic choice and no search time.
- Tutorial timings come from QA notes, not a sim. There is no data for worlds 3 to 7.
- Hand calculations (H) use the sims' own catch assumptions.
- Nothing here is measured retention, and none of it replaces watching real players.
