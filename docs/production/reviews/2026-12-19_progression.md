# Progression and economy review, 2026-12-19 (lane ECON, Round 6)

Analysis only. No code was edited. Evidence labels: (S) simulated by `tools/balance.py`, `tools/progression_sim.py`, `tools/econ_sim.py` (run with `python3 -I`, balance output to the scratchpad), (D) read from a data table, (H) hand calculation from those, (R) reasoned from code or design. None of it is measured retention; every time is a floor because the bots never get lost, never read a screen and fuse at once. Builds on `2026-12-19_player_sims.md`.

## 1. Pace: time to each world

| Step | Active play, continuous | One session a day | Source |
|---|---|---|---|
| World 1 start to first catch | about 48 s live (round 5 Studio) | same | PROJECT_STATE |
| Hull Frame / Thrusters | 0.8 min / 5.0 min (balance), 1 / 12 min (econ_sim) | same day | S |
| World 1 launch (arrive World 2) | 4.1 h (balance), 6.0 h (econ_sim, progression_sim) | 20 min/day: day 10 (3.2 h played). 45 min: day 6 (4.0 h). 120 min: day 3 (5.2 h). 480 min: day 1 (6.0 h) | S |
| World 2 launch (arrive World 3) | +5.9 h (balance 355 min), so about 10 h total (603 min). econ_sim pace: 12 to 14 h | 45 min/day: about day 13 to 15 (H: 8 more days, offline income helps) | S, H |
| World 3 launch, if built like the pattern | World 2 to World 1 ratio is 1.57x (D `Modules.luau`, S balance), so 1.57 x 355 = about 9.3 h more, about 19 to 20 h cumulative | 45 min/day: about day 28 to 30 (H) | H |

Reading: the first world is paced well for a first week. The ratio compounds. If every world copies "1.5x the last", World 4 is 14 h and World 7 is 70 h of Scrap waiting. Recommendation: **flat 6 to 7 h per world from World 3** (the ship template stays five modules), and fill the time with things to do, not bigger walls. A flat 6.5 h W3 puts the arrival of World 4 at about 16.5 h cumulative.

Pattern numbers for a World 3 ship if copied (D `balance.py` proposal method, H): carried income 6,966 Scrap/min at the Frost Engine (S); 441 income-minutes x 6,966 = 3.07 M Scrap spread over weights 1..5 gives about 205 k, 410 k, 614 k, 819 k, 1.02 M, plus 72 k carried on the first gate. For a flat 6.5 h target, scale the pool to about 300 income-minutes (2.1 M: 140 k, 280 k, 420 k, 560 k, 700 k).

## 2. Enjoyable play versus grinding, by phase

"Enjoyable" means the player has a new thing to see, own or decide in that stretch. "Grind" means the same loop with no new information.

| Phase | Active time (S) | New things | Verdict |
|---|---|---|---|
| P0 tutorial to Hull Frame | 0 to 1 min | catch, seat, mount, ship | Enjoyable. Starter mount at once |
| P1 Hull to Thrusters | 1 to 5 min (balance) or 12 (econ) | 2nd slot, Glowroot, night/rain hints | Enjoyable, with a short gather chore |
| P2 Thrusters to Life Pod | 5 to 35 min | first night, Cave Crystal, Field Notes steps 1 to 3, first Rare, spins | Mostly enjoyable. Life Pod gate is 22x Thrusters |
| P3 Life Pod to Nav Array | 35 to 112 min (77 min) | rain, Storm Shards, Epics, Field Notes 4 | Half grind. Key materials are conditional; 41 to 45 min blocked by key (S econ) |
| P4 Nav Array to Engine Core | 112 to 248 min (136 min) | the Warden horn, finale, launch | Wall: 53 min to 2 h 29 blocked by Scrap (S econ). Grind |
| P5 World 2 early | 0 to 30 min | new biomes, 16 species, Heater rule | Enjoyable |
| P6 World 2 middle | 30 to 198 min | Cryo, Beacon | Wall: Cryo Pod to Beacon 110 min, Beacon to Engine 157 min. Grind |
| P7 after the Frost Engine | 603 min on | nothing | Dead end (D `Launch.luau` `NoNextWorld`) |

So about 55% of a 10 h run is a wall (P3 to P4 and P6, about 5.6 h of 10, H). The walls are Scrap-and-time gates with no sub-goals. World 3 must not copy this: put the milestone moments (new species tier, rule discovery, a landmark, a Field Notes step) between modules, about every 25 to 40 min.

## 3. Scrap generation versus spending, by phase

Station Scrap per minute at the end of each module (S balance): Hull 156, Thrusters 876, Life Pod 1,800, Nav Array 3,416, Engine Core 5,095, then World 2: 5,167, 5,359, 5,672, 6,966 at the Frost Engine.

| Phase | Scrap per min | What it is spent on | Sinks other than the ship (D) |
|---|---|---|---|
| P1 | 156 to 876 | Thrusters 2,000 | Boots 800, Lure1 150 |
| P2 | 876 to 1,800 | Life Pod 45,000 (25 min of income) | Hoverboard 5,000, Glider 15,000, Lure2 900, Lure3 4,000, habitat 600 to 800 |
| P3 | 1,800 to 3,400 | Nav Array 180,000 | outpost upgrades 600 and 1,500, house 40 to 450 per item |
| P4 | 3,400 to 5,100 | Engine Core 600,000 | same |
| P5 and P6 | 5,100 to 7,000 | World 2 modules, 2.11 M total | same |
| P7 | about 7,000 (418 k an hour) | nothing | none |

Every non-ship Scrap item in the game together costs under 40,000 Scrap (gear 20,800, lures per use, house and habitats under 6,000, outposts 2,100 per world): about 6 minutes of end-of-World-2 income. All spending is the ship. Stations make 97.4% of Scrap, catches 2.2% (10 to 3,000 Scrap per catch, D `Tiers.luau`), habitats and outposts 0.0% (S balance C7). The consequence: after the last module Scrap has no use, and during the walls catches feel worthless (a Rare catch pays 80 Scrap against 5,000 per minute from stations).

## 4. Upgrade value and pacing

| Upgrade | Cost (D) | Value | Verdict |
|---|---|---|---|
| Module slot growth (free with Thrusters, Nav Array) | free | 1 to 2 to 3 slots per station, raises income 2 to 3x | Great, already the pacing engine. Paid slot passes (1,198 Robux for the pair) cut Engine Core 6 h 03 to 4 h 04 (S): see section 7 |
| Fusion (4 copies, +level, max +2) | free | work speed up | Absorbs 86.8% of caught copies (S): copies have a destination, but catching itself is overshadowed |
| Growth Grown 2 h, Elder 24 h seated | free | +10% / +25% speed | Needs rest in-game (offline capped 3,600 s, D). Long, optional, fine |
| Companions (3 slots, perks 10 to 25%) | free to 1 pass | luck, zone, catch Scrap | Small, fine |
| Boots 800, Hoverboard 5,000, Glider 15,000 | Scrap | map speed | Cheap, bought early. No late gear |
| Lures 150 / 900 / 4,000 | Scrap | wider zone 4 / 8 / 12% | Cheap consumables. The only repeat sink, tiny |
| Outpost upgrade 600 then 1,500 | Scrap | 90 to 360 Scrap/h and materials | Output is 0.0% of income (S); only materials matter, and none of the gates need them yet |
| Habitats 600 to 800, house items 40 to 450 | Scrap | display, up to 5,760 Scrap per day at cap with Cosmics (S) | Cosmetic; the Scrap part is irrelevant |

Gap: nothing costs more than a lure after World 1 except modules. Upgrades are front-loaded, so World 2 has no purchases of its own.

## 5. Free-to-play pace

Free Scrap (Welcome Week, playtime gifts, quests, Peddler free bundle, referrals) is 1 to 3% of total (S progression_sim: 3% at 20 min/day, 1% at 120 min/day). A free player reaches the same worlds as a paying one; the one pay-to-progress item is the pair of slot passes: Engine Core 6 h 03 to 4 h 04 (-33%, S econ) and Nav Array's Scrap block 53 to 12 min. Gear, lures, the Explorer Pack are Scrap-purchasable. Verdict: fair on paper (no Scrap sold, no random item sold, spins off sale), but the slot passes sell exactly the walls in section 2, and a flat 6.5 h per world makes them less necessary and less of a shame. Show the pass after a player has met a wall, never on the first screen (carry-over from player_sims item 5).

## 6. Rare alien odds and expected time (S/H, 4.05 catches per min)

| Target | Rule (D) | Per-encounter chance | Expected active time |
|---|---|---|---|
| Any Rare | 15% of spawns, catch 75% | about 12% of catches | the first inside 10 min |
| Epic (Thunderhog needs Rain, Gloomoth needs Night, Cave) | 6% of spawns, catch 60% | 1.5% of caught mix (S) | about 1 per 17 min of continuous play when its condition runs; Rain is 34% of weather rolls (D `Worlds.luau`), Night is 90 s of every 270 s |
| Legendary (the Warden) | quest-only in effect: wild Legendary share 1.5%, 0.10% of catches (S) | 3 rounds, about 58% per encounter (H, prior sim) | about 1 per 1,000 catches wild, about 4 h; the Field Notes finale gives it on a guarantee |
| Cosmic (Radish, Fenripup) | 20% of spawns during a Meteor Shower only, 3 min every 2 h (D) | catch about 35% (3 rounds, zone 14%, H guess) | about 12 catches per shower, about 2.4 Cosmic encounters, 0.8 caught. A 20 min session overlaps a shower 19% of the time (H): about 1 Cosmic per 5 to 6 days at 20 min/day, about 2.5 h of continuous play |
| Secret (Panpipe) | share 0; weekly rotation 5% of spawns while current | n/a | Only in its week. No on-demand route; the Codex cannot be completed |

Findings: Epic and Legendary are healthy. Cosmic is on a server clock so a solo player cannot choose when; with one Cosmic per world and about 1 per week for a casual player, that is acceptable, provided a missed week costs nothing. The Secret tier has no permanent route (Chimeras as Set rewards in the design are not built). That is the completionist dead end.

## 7. Mount unlocks

Starter mount at Hull Frame (about 1 min, D `Mounts.luau`, speed 1.3). Companion mounts need a species with `ride` (Epic 1.6, Legendary 1.92, Cosmic 2.24): Thunderhog, Frostfang (Epics, first within an hour once their weather runs), Gaiabloom and Skaddle (Legendary, the Warden catches around 4 h and 10 h), Radish and Fenripup (Cosmic, days). Hoverboard 1.6 at 5,000 Scrap with Codex 50% (D `Gear.luau`). Worlds 3 to 7 have traversal names (Glide, Swim, Climb, Hover) and a JetBoost row (`unlock = "World3FieldNotes"`) but no mount species. Verdict: mounts are a good reward ladder in worlds 1 and 2; each later world needs its own Epic, Legendary and Cosmic mount; roster is the blocker (section in WORLD_ROADMAP).

## 8. Completionist goals and the endgame

Existing: Codex pages (+5% luck each, D `Luck.luau`), fusion to level 3 (4 copies), Elder growth (24 h), size bands (Tiny to Huge, 3% each ends), overlays (Shiny 5%, Gold 1.5%, Crystal 0.3%), gallery of favourites, gear. Missing: any visible aggregate (stars, sets, completion percent), any reward beyond +5% luck, any permanent Secret route.

After the ship is done (today): nothing but launch, and after World 2, nothing. A player's remaining loops are wave greeting, Catch Rush (0.1% of Scrap), seasons, weekly drops, visiting. Section 10 proposes the long-term loop.

## 9. The Peddler's free 500 Scrap gift (round 5)

Facts (D `Peddler.luau`, `Config.luau`, `Services/Peddler.luau`): a visit every 300 s from a server's boot (first at 20 s), 90 s long, three distinct offers drawn by weight without replacement from eight (total weight 101), `ScrapBundleSmall` (price 0, 500 Scrap) weight 10, claimable once per profile per UTC day (`freeDay`, saved, so server hopping cannot farm it).

| Quantity (H, exact weighted draw) | Value |
|---|---|
| Chance the free offer is among a visit's three | 33.8% |
| Chance of at least one free offer in 1 visit / 2 / 4 / 12 visits (5 / 10 / 20 / 60 min in the server) | 34% / 56% / 81% / 99% |
| Mean wait for it | 2.95 visits, about 15 min in the server |
| Hard cap | 500 Scrap per day, 15,000 a month |

Share of Scrap (H, per hour of play at that rate, if claimed):

| Phase | Income per hour | 500 as a share |
|---|---|---|
| First 30 min (P1 to P2, about 27,000 Scrap) | 27 k | 1.9% (but 25% of Thrusters' 2,000) |
| Life Pod (1,800/min) | 108 k | 0.46% |
| Engine Core (5,095/min) | 306 k | 0.16% |
| Frost Engine (6,966/min) | 418 k | 0.12% |
| A 10 min per day player, whose Scrap is 72% offline (S) | n/a | about 1 to 2% of a day |

Verdict: it matters only in the first 5 to 10 minutes, where a free 500 is a quarter of the first real purchase (Thrusters), and it vanishes against any later income. It does not distort the economy and cannot be farmed (once a day, per profile, server-side). Two soft concerns: (a) a new player is in the server only a few minutes before the first visit window ends, so the intro offer (Lure1 at 40) matters more than the 500; (b) the free offer does not come on a predictable clock, so a short-session player sees it about half the time. Recommendation: **keep it as is, do not scale it with the world** (a larger free daily grant would push the daily-return pressure the design avoids). Optionally let the Peddler guarantee the free bundle in a profile's first visit each UTC day so every session of 5 minutes or more can find it, which is a one-line change in the draw (a forced slot, not more weight). Verify in Studio that a claimed offer shows as "claimed today" rather than as a normal buy. Do not raise its amount; do raise the late-game sinks (section 10), because the free gift is not the problem, the empty end is.

## 10. Sustainable long-term progression: ideas scored

Scale 1 to 5. Value = player value; Cost = build cost (5 is cheap); Risk (5 is safe: economy, moderation, pressure on young players); Fit = fit with the game (one currency, cute collection, server authority).

| Idea | Value | Cost (touch) | Risk | Fit | Total | Notes |
|---|---|---|---|---|---|---|
| A. Ship Wardrobe: hull paint, decals, trails, flags, launch fanfare, pilot pose, cockpit trinkets, bought with Scrap | 5 | 3: new data table, one server service, one ShipScreen tab, ship render hook, saves field (migration), strings. Reuses ShipScreen, ship model, Launch cinematic, Shop purchase path | 5 (cosmetic, one currency, no timers) | 5 | 18 | The real late sink. Section 11 |
| B. Species mastery stars and Sets (Codex) | 5 | 3: a `mastery` counter in the profile, data table, Codex UI row, rewards via existing grant path. Reuses Codex, Sizes, Overlays, Growth | 5 | 5 | 18 | Gives the Codex a target. Rewards cosmetic, never power |
| C. Secret spots and wonders log (per world, scanner hint) | 4 | 3 to 4: Landmarks rows, one prop per spot, a scanner hint, a codex page. Needs world pieces | 5 | 5 | 17 | Cheap per world, reason to explore. Design has it |
| D. Trophy plinths in the home (earned by mastery) and habitat themes | 4 | 4: HomeBuild rows, Habitats already exist | 5 | 5 | 18 | Extends B, so build after B |
| E. Visit and "Ship show" (friends view a ship and a gallery) | 3 | 4: Visiting exists, add a ship display | 3 (moderation of display names and visitors) | 4 | 14 | Social without a goal; later |
| F. Optional expeditions as active mini-adventures (a rift run, a dive, a rooftop chase) | 4 | 1: new variants, rewards, per-world content | 4 | 4 | 13 | Only in the W7 gauntlet, not as a system |
| G. Expeditions as timed away missions | 2 | 2 | 2 (waiting, return pressure) | 2 | 8 | Rejected |
| H. Seasonal cosmetic rewards (existing Seasons tracks give wardrobe items) | 4 | 5 after A | 4 (FOMO: keep events non-exclusive, past items return by the vault rotation) | 5 | 18 | Cheap once A exists |
| I. Cosmetic Robux packs for the Wardrobe | 3 | 4 | 2 (spending pressure for children) | 3 | 12 | Not now; if ever, flat priced, no random, never exclusive |
| J. Prestige or rebirth (reset worlds for a multiplier) | 2 | 2 | 1 | 1 | 6 | Rejected |
| K. Leaderboards for Scrap or time | 2 | 4 | 2 (comparison pressure) | 2 | 10 | Rejected |

Rejected for stated reasons: G adds waiting and a reason to come back on a clock; I and any "limited, Robux only" cosmetics add spending pressure on young players and risk the "never sell Scrap, no second premium currency" rule if Wardrobe items become a store; J punishes the progress players have made (a reset is a loss); K invites comparison and rank pressure; any "mastery stars as currency" idea is a second currency in disguise; streaks, login multipliers and decay (upkeep fees, cosmetic wear) are punishment for a break and are already excluded by Welcome Week's design. Aliens needing "feeding" is excluded by `Growth.luau`'s design.

## 11. Top 3 to build now, with numbers

### 1. Ship Wardrobe (late Scrap sink and the purpose of earning after the ship is done)

- Slots: Hull Paint (color set), Decal, Engine Trail, Flag, Launch Fanfare, Pilot Pose, Window Light. Unlock tiers by price; no random drops; no World gating except that some items belong to a world's theme and appear in its Star Chart shop (buy once, keep forever).
- Prices (Scrap), absolute, so late worlds' bigger income makes them relatively cheaper, which is fair: Tier 1 paints 20,000 (about 3 minutes of end-of-World-2 income, 12 at Life Pod); Tier 2 decals and flags 60,000 to 90,000; Tier 3 trails and fanfares 200,000 to 350,000 (30 to 50 minutes); Tier 4 "Golden hull" and full pilot sets 1,000,000 (2.4 h of Frost Engine income, about 1 h at a projected World 5 income). A 36-item catalog totals about 6 million Scrap, about 14 h of end-of-World-2 income, about 8 h at World 5 income (H). It is optional and never gates a module.
- Absorbs 100% of idle income after the last module and part of it during walls, so a player with 100,000 spare Scrap in a wall has something to want.
- Touches: `src/shared/data/ShipWardrobe.luau` (items, prices, slot), `Types.luau` and strings, `ProfileSchema.luau` (`wardrobe = { owned = {}, equipped = {} }`, a migration), a server service (buy, equip, server-checks Scrap), the ShipScreen tab, ship model apply. About 8 files; a spec for the pure price and ownership logic. No second currency, no timers.
- Risk: low. Check the price-to-income pacing in `tools/balance.py` as a new scenario.

### 2. Species mastery stars with Sets

- Each species has three stars on a card in the Codex: Star 1 caught (exists), Star 2 caught in all non-event size bands that are labelled (Tiny, Big, Huge, D `Sizes.luau`; Normal and Small are free), Star 3 reached Elder (24 h seated, D `Growth.luau`) or fused to level 3. Sets: one per biome per world (a page): all species at Star 1 pays the existing +5% luck page; all at Star 2 pays a Wardrobe item; all at Star 3 pays a home trophy plinth and a name frame.
- No Scrap, no power beyond the existing +5% luck; rewards are items already designed as cosmetics. The Secret tier becomes obtainable through a Set (as GAME_DESIGN intends: Chimera as a Set reward) so the Codex can be completed.
- Touches: `Profile.mastery` counters (catches per species, bands seen), `data/Mastery.luau`, `CodexScreen`, grant path (reuse `Gifts.GrantRewards`). About 6 to 8 files. One spec.
- Risk: low. Counters count free catches only. No decay, no streak.

### 3. Secret spots log and wonders (explorer progression)

- Each world gets 3 secret spots (a hollow, a ledge, a sealed cave) listed in the Codex as "?" entries, revealed by a Scanner Pulse hint and by walking. Each pays a one-time reward: Wardrobe item or lure bundle; the sixth reveals the world's Secret-set hint.
- Touches: `Landmarks.luau` rows plus one prop each (reuses the pieces pipeline), a codex page, a profile set of found ids. 4 to 6 files per world, mostly data.
- Value: gives the player a reason to walk, answers "goals the player cannot see" in reverse (hidden on purpose, never required).

Build order: 1, then 2, then 3 (3 can follow each new world). Add the Wardrobe items as rewards for existing Seasons tracks and Field Notes finales (cheap once 1 exists). Tune quests and the Peddler in Round 7 using a world scale of 1 (W1), 2 (W2), 3 (W3) multiplying only lure and spin counts, not Scrap, so quests stop being "small Scrap" and start being "a useful item".

## 12. Other recommendations

1. Quests: do not raise Scrap; pay items (a Wardrobe piece from a weekly, a Star Lure, a spin) because Scrap rewards cannot compete with 7,000 Scrap/min. Deal solo-completable quests when no friend is online (player_sims item 6).
2. Walls: add a named sub-goal and a reward in every module gap (a spin or lure bundle on each key material set; cap at about 5 per world) so the 77 min and 136 min stretches have visible pulses.
3. Catches: raise catch Scrap on Rare and above only if World 3's data test shows the catch share under 5% (today 2.2%); more important is that a catch moves a Codex star (idea 2) so catching has a purpose beside Scrap.
4. Slot passes: keep, say plainly they skip Scrap waiting only; a flat 6.5 h world makes them cheaper in relief than in the 6 h Engine Core wall.
5. Re-run `tools/progression_sim.py` and `tools/balance.py` after adding World 3's `Modules` rows, with a third scenario for the Wardrobe.

## Limits

No human data. Cosmic catch chance is a hand estimate. World 3 to 7 times are projections from the World 2 pattern. The Wardrobe catalog is a proposal, not tuned; its prices should be set in `tools/balance.py` first.
