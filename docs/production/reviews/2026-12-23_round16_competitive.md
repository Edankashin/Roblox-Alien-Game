# Round 16 competitive presentation review, 2026-12-23

Method and limits. Public web only (search plus page reads). I could not play the games, so in-game layouts below come from guides, wikis and press, and are marked **(guide)**. Roblox's own docs are the strongest sources. Where sources disagreed or I found nothing, I say so. Search coverage of Loomian Legacy, Dragon Adventures and Blox Fruits onboarding was thin; those games are mostly not cited.

## 1. First 60 seconds

| Pattern | Seen in | Source |
|---|---|---|
| Short scripted tutorial that ends with the player holding the first collectible: a starter egg is handed over, placed and hatched, then free play. | Adopt Me **(guide)** | [allthings.how](https://allthings.how/adopt-me-how-to-get-free-pets-without-robux/) (sources disagree on who hands the egg over) |
| Empty meter plus a one-time tutorial, then very small first quests (100 pollen for 200 honey, 250 for 400) that are sized to afford the first "egg" within minutes. | Bee Swarm Simulator **(guide, numbers may be stale)** | [allthings.how](https://allthings.how/bee-swarm-simulator-beginner-guide-hive-honey-and-black-bear-s-first-quests/), [wiki](https://bee-swarm-simulator.fandom.com/wiki/Black_Bear) |
| Start with a basic tool and one loop: catch, sell, buy a better tool. The minigame gets harder with rarer fish. | Fisch **(guide)** | [Destructoid](https://www.destructoid.com/fisch-roblox-beginners-guide/), [Sportskeeda](https://sportskeeda.com/roblox-news/roblox-fisch-a-beginner-s-guide) |
| Loop is one sentence: buy seed, plant, harvest, sell, repeat; shop restocks on a visible timer. | Grow a Garden **(press)** | [Sportskeeda](https://www.sportskeeda.com/roblox-news/why-grow-garden-popular), [PC Gamer](https://www.pcgamer.com/games/survival-crafting/i-played-the-roblox-hit-thats-pulled-in-10-billion-visits-and-while-im-not-sold-on-it-i-can-see-how-its-cultivated-a-mass-following) |

Roblox's own guidance ([onboarding](https://create.roblox.com/docs/production/game-design/onboarding), [techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques)):
- Teach controls on screen, teach the core loop, keep early level thresholds low so progress shows fast, give starter currency, end onboarding "with a moment of joy".
- Prefer contextual tutorials triggered by play (a combine tip appears when you hold two identical items) over long upfront ones.
- Timed hints: set the hint just after most testers finish the step (example: seed button found in about 10 s, hint at 11 s), show once, only to those who need it.
- Use spotlight, arrows and world signs; footprints or trails suggest a route without forcing it.
- Not stated by Roblox: a number of prompts or a recipe for the first reward. I found no verified prompt counts for any game.

## 2. HUD hierarchy on phones

- Roblox: default thumbstick and jump sit in the bottom corners; keep key info and buttons out of those areas ([position and size](https://create.roblox.com/docs/ui/position-and-size), [cross-platform](https://create.roblox.com/docs/ui/cross-platform-design)). A DevForum thread estimates the stick zone at 20-25% of screen width (community claim) ([thread](https://devforum.roblox.com/t/mobile-navigation-thumbstick-covers-important-game-uis/205611)).
- Roblox adaptive design: move less important buttons into a collapsible menu on small screens; use high contrast; avoid thin or decorative fonts; test on real devices ([adaptive design](https://create.roblox.com/docs/production/publishing/adaptive-design)).
- Common collection-game layout **(unverified, from general familiarity, not from a source I read)**: currency top or top-left, a column of menu buttons along one side edge, the primary action in a corner or centre-bottom. I could not source button counts at start or progressive unlock for any named game. Treat as a hypothesis to check by playing.

## 3. Feedback and juice

- Rarity is layered on a base ladder: Pet Simulator X/99 add golden, rainbow and (X) dark matter variants on top of base rarity, plus aura effects ([ProGameGuides](https://progameguides.com/roblox/all-pets-and-eggs-in-roblox-pet-simulator-x/), [GINX](https://www.ginx.tv/en/pet-sim-99-rng-event)). Fisch layers luck-driven mutations that visibly change the caught fish ([Dot Esports](https://dotesports.com/roblox/news/all-mutations-in-fisch-and-what-they-do)).
- Roblox's example: immediate feedback on every action (hit flashes, damage numbers, reward coins) so players know the action registered ([techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques)).
- I did not find a source describing the exact hatch-reveal staging or sound design of any game. Not verified.

## 4. Environment around spawn

Roblox says to put key instructions in the world where players look, and to use trails or footprints to suggest a path ([techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques)). I found no source analysing spawn sight lines or colour separation in the named games. Not verified; our own playthrough is the better evidence here.

## 5. Collection systems

| Pattern | Seen in | Source |
|---|---|---|
| A browse window with search, alphabetical sort and a pin for currently boosted items; each creature has tier, element, diet, rarity label. | Creatures of Sonaria | [wiki](https://creatures-of-sonaria-official.fandom.com/wiki/Main_Menu) |
| "Complete your Dragon Index for big rewards" is advertised on the game page; per-egg hatch odds are published. | Dragon Adventures | [Roblox page](https://www.roblox.com/games/89313853848590) (index layout not verified) |
| Hatch odds published per item (fan-compiled). | Pet Simulator X, Dragon Adventures | [Sportskeeda](https://www.sportskeeda.com/roblox-news/how-get-shadow-egg-dragon-adventures) |
| Pet Simulator index layout: not verified. Loomian Legacy: nothing found. | | |

## 6. Progression clarity

- Staircase presentation: each zone has a goal, a stop signal and one action ([DungeonPath guide](https://dungeonpath.com/posts/pet-simulator-99/complete-beginner-progression-guide/)). Third-party opinion, not official.
- Roblox says D7 depends on clear short, mid and long goals shown in the world or UI (quests, collections, season passes), and that Jailbreak highlights exclusive rewards in a bright colour ([retention](https://create.roblox.com/docs/production/analytics/retention), [onboarding](https://create.roblox.com/docs/production/game-design/onboarding)).
- Bee Swarm's early quests are sized to buy the next "egg", so the next goal is always one affordable purchase away **(guide)**.

## 7. Rewards and return incentives

| Pattern | Seen in | Pressure? |
|---|---|---|
| Daily login with a long streak; reports say a missed day resets or sets back the count and big rewards sit at the end. Reports conflict on the current design. | Adopt Me **(guide, conflicting)** [allthings.how](https://allthings.how/adopt-me-how-to-get-the-new-amethyst-penguin/) | High (loss framing) |
| Three daily tasks, finishing all gives a free egg. | Adopt Me **(guide)** | Medium |
| Shop restocks on a five-minute timer; rare stock is scarce. | Grow a Garden **(press)** | Medium to high (FOMO) |
| Limited-time event items and contests. | Grow a Garden, PS99 | High |
| Offline earnings with a cap: store leave time, pay on return. Glossary advice: cap it so returning feels good but active play still matters. Player complaints: big gains on return can feel hollow, and short offline caps annoy. | Idle games generally | Low if uncapped by ads or currency sales |

Weak sources: the offline-earnings notes come from SEO glossary pages and forum posts, not developer talks. I found no DevForum post on welcome-back screen design.

## 8. Roblox guidance summary

- D1 is driven by the core loop, first-time experience (tutorial, early rewards, time to first fun) and performance. D7 by progression. D30 by an "ending system": updates, trading, social ([retention](https://create.roblox.com/docs/production/analytics/retention)).
- Roblox publishes **no** benchmark numbers in that page; use the "similar games" comparison in your own dashboard. Third-party: GameAnalytics says games averaging 0-6 minute sessions sit below 10% D1 ([report](https://www.gameanalytics.com/cn/reports/2025-roblox-report)); a blog claims median D1 10.3% and D7 1.6% (unverified, [blog](https://earnaldo.com/blog/roblox-day-1-day-7-retention)).
- Experiments and Configs let you A/B hint timing and starting currency live ([onboarding](https://create.roblox.com/docs/production/game-design/onboarding)).
- Controller: every action must work with gamepad, keyboard and touch; UI must be focusable; prompts must change to match the active input ([adaptive design](https://create.roblox.com/docs/production/publishing/adaptive-design)). Xbox guidance: controller navigation is the default expectation and use about 1.5x UI scale for a 10-foot view ([console guidelines](https://create.roblox.com/docs/production/publishing/console-guidelines)).

## What this means for us

Ranked. Risk of copying: Low unless noted. Effort S/M/L.

| # | Change | Supported by | Effort | Copy risk |
|---|---|---|---|---|
| 1 | Time the first-catch hint from playtest data: show it once, a little after most testers finish the step, and only if they have not done it. Wire the delay to a config value. | Roblox techniques page | S | Low |
| 2 | Make the first session end on a deliberate joy moment: first ship part placed, with a short celebration and a visible "next part" card. | Roblox onboarding; Bee Swarm quest sizing | M | Low |
| 3 | Size the first three goals so each is reachable in about two minutes and each ends in a purchase or build step. Keep the numbers in data tables. | Bee Swarm (guide); Roblox "show progress fast" | S | Low |
| 4 | Keep the one-sentence loop on screen: "catch, crew earns Scrap, build the ship". Verify the objective card always shows exactly one next action. | Grow a Garden loop; Round 15 findings | S | Low |
| 5 | Teach features on discovery, not up front: the Aliens panel tip appears when the first alien is owned, the ship tip when the first plate is held. | Roblox contextual tutorials | M | Low |
| 6 | Add a trail or footprint line from spawn to the first creature and to the pad, fading after the step is done. | Roblox techniques (trails) | M | Low |
| 7 | Layer rarity with more than colour: border colour, shape or icon, a short reveal length that grows with rarity, and a distinct sound per tier. Colour alone fails for colour-blind players. | PS variants; Fisch mutations | M | Low if our own art |
| 8 | Collection book: search, filter by world and rarity, a clear "not yet found" silhouette, and a per-world completion bar with a ship-related reward (a decoration or hull colour), never currency sold. | Sonaria browse window; Dragon Adventures index reward | M | Low |
| 9 | Publish per-item odds in any random-reveal screen; we already require this. Show them in the book too. | Dragon Adventures; our policy | S | None |
| 10 | Test the HUD on phone with the stick-zone overlay: nothing important in the bottom-left corner or under the jump button; fold secondary buttons into one menu. Start with few buttons and unlock more as features appear. | Roblox position and size docs; adaptive design | M | Low |
| 11 | Controller pass on every new screen: focus order, input-aware prompts (extends Round 15 work). | Roblox adaptive design | M | None |
| 12 | Welcome-back card with a modest capped crew earnings total, shown as what the crew did ("your crew built 40 Scrap of progress"), not a bonus to chase. | Offline-earnings notes (weak) | M | Low |
| 13 | Run D1 funnel analytics for each tutorial step and A/B starter Scrap and hint delay with Roblox Experiments. | Roblox onboarding and retention docs | M | None |
| 14 | One bright "next big thing" highlight per world: the ship stage and what it unlocks. | Roblox season-pass highlight example | S | Low |

## Where we should deliberately differ

- **No streak pressure.** Adopt Me reports describe resets and end-of-cycle rewards that punish a missed day. Ours: a gentle "welcome back, here is what your crew did", no counters, no loss language, nothing lost for being away.
- **No restock FOMO.** Grow a Garden-style rotating timers push constant checking. Our shops stay stable and our events, if any, never remove content permanently.
- **Crew that visibly works.** Idle games show a number going up. We show the aliens doing jobs and the ship growing, so earnings are something you watch, not a figure to collect.
- **Ship as the spine.** The collection book supports the ship; most competitors make the pet book the end goal. Our progress bar is the ship and the next world, and the book rewards feed that.
- **Scrap is never sold.** No currency packs and no multiplier gamepasses on idle income.
- **Original look.** Microvoxel creatures, our own rarity icons and sounds, and our own layout. Use the patterns above, never another game's art, names, UI skin or layout.
