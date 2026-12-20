# Milestone report, round 6 (R-ASK-015 section H), 2026-12-20

Evidence types are kept apart:
- **spec**: headless automated tests, 1431 passing;
- **sim**: in-memory simulation;
- **Studio**: gameplay in Roblox Studio, single player, in-memory profiles;
- **private server** and **device**: none yet.

## 1. World 3 (Neon Nexus) status

**Built and Studio-verified:**

| Item | What was verified | Evidence |
|---|---|---|
| Startup | Clean, with the PowerSurge world rule active | Studio |
| Vents | Five of them; CrossVent lands on its pad | Studio, 12-19 |
| Hidden arcade | Grate in the Undercity, three ducts, the room landing and the exit. Fixed today: the west wall looped every run back to the shaft | Studio |
| SkyZip | 114 studs in about 2.5 s | Studio |
| Kill plane | Returns a player to the nearest of 11 respawn pads in under 0.5 s | Studio |
| Jet Boost | Field Notes gear used as a double jump: about 26 studs, with a toast on cooldown | Studio |
| Zip prompts | CrossZip and FarmZip prompts exist | Studio |
| Field Notes and key materials | 5 quest steps; DataShard, SurgeCell, HephaestronCore | spec |
| Scrap modules | 200k to 1M, assembly 2 min to 2 h | spec |

- **Screenshots:** `r6_w3_jet_cooldown` (aerial over the plaza), `r6_w3_jet_cooldown2` (recharge toast), `w3_rooftop`.

**Not built or blocked:**
- **No aliens in World 3.** Nothing can be caught there, so it is not playable as a world. The approved package assigns no species to worlds 3 to 7. The owner must pick a roster option (below).
- **No music.** The row is wired with id 0. No Creator Store track was a clear fit, and none could be auditioned here.
- **No Roblox place.** `Worlds[3].placeId = 0` and `built = false`. `tools/publish.py` lists world3 but skips it until `built` is true.
- **Unfinished pieces:**
  - the Tinker job;
  - the Hephaestron warden species;
  - `Storage.ModuleBonus` rows;
  - the `balance.py` World 3 guard;
  - the hidden-spot codex.

## 2. Remaining worlds (4 to 7)

- **Status:** all unbuilt. The build order in `WORLD_ROADMAP.md` is 3, 5, 4, 6, 7.
- **Reusable systems now exist:**
  - the traversal generator (`world<N>.json` traversal block to `Traversal<N>.luau`);
  - WorldRules (luck and density by area);
  - Music rows per world;
  - publish gating on `built`.
- **Blocked on rosters.** Each world needs species from the owner.

## 3. Aliens

- **Totals.** Of 46 aliens, none is approved or complete, and none is verified one-to-one.
- **Review 8** (2026-12-20, 22 recoloured aliens, three blind reviewers, side and back views now shown):
  - PASS 5: Moop 86, Pebblet 86, Puffpuff 81, Reindazzle 81, Pengoo 80.
  - REDO 4: Radish 45, Frostfang 49, Wisplet 56, Atlas 58.
  - Mean 70.2.
- **Recolour pass (sidefill).** Kept for 21 aliens. A blind before/after test preferred the new version for 10, the old for 4, and saw no difference for 8; Bob was reverted. Smears on sides and backs are reduced, not gone.
- **What holds scores down:** shape faults, now visible from every side:
  - Wisplet's lantern swamps the face;
  - Radish's halo;
  - Chipmole's helmet;
  - Frostfang has no legs or tail.
  These need part rebuilds, not recolours.
- **Triangle cap.** Otis is over the cap (4,516 against 4,000).
- **Per-alien table:** `docs/vault/07-alien-game/Alien-Tracker.md`.

## 4. Security and purchases

- **Built (round 6, spec):**
  - product policy;
  - make-good for a one-time product paid twice;
  - owed parts saved as `pending:` keys and delivered on load;
  - server-side refusal of owned or off-sale prompts;
  - the cross-server RewardInbox, with idempotent claims;
  - Catch Rush pay for players who left and at shutdown;
  - a 6 s refusal reduced to 2 s for small overshoots.
- **Studio:**
  - the Shop shows Owned on passes;
  - Wardrobe buys are spent by the server (20,000 Scrap);
  - Set rewards are granted once.
- **Not verified:** real Robux receipts, cross-server delivery, DataStore throttling and teleport saves. These need a private Roblox server and real purchases, which need owner permission. No live products were created and nothing was published.

## 5. Progression past 10 h

- **Analysis** (12-19 review):
  - World 3 opens at about 10 to 14 h;
  - stations make 97% of Scrap;
  - the Peddler gift is negligible after 30 minutes.
- **Built this round:**
  - the Ship Wardrobe: 36 Scrap-only items, 6.2M Scrap in all;
  - mastery stars and Sets, cosmetic rewards only.

  Neither adds a currency, a timer or a streak.
- **Gaps:**
  - The Star 1 Set's +5% luck page is defined but nothing reads it.
  - Eggs and gifts do not count toward size bands.
  - Decal, Pose and Window Light Wardrobe items have no visuals yet.

## 6. Phone and tablet UI (Studio device simulator)

**Fixed today:**
- blank iPad Shop header;
- Peddler card text cut off at SE size;
- Wardrobe swatches invisible;
- the Wardrobe Menu row not appearing until a rejoin.

**Checked and fine:**
- the Shop pass card at SE size;
- Gifts Day 7 on iPad;
- the Peddler at both sizes.

**Device:** none.

## 7. Risks and unfinished work

- World 3 has no aliens, which blocks the world (see section 1).
- No real-device frame-rate numbers yet (Verdant and Frostbyte first).
- Model quality: mean about 70 and no approvals; four REDO models need geometry work.
- Purchase paths are untested with real receipts.
- The Wardrobe flag, trail and fanfare are not yet seen on the real hull mesh.

## 8. Owner actions

1. **World 3 roster:**
   - option 1: four expansion aliens plus about 9 new designs you approve;
   - option 2: all new designs;
   - option 3: you supply the art.
2. **World 3 place:** create it, then give its place id.
3. **Model uploads:** approve uploading the 21 recoloured exports (Open Cloud).
4. **Approvals:**
   - the StarterPack make-good content;
   - RadarMk1Unlock not being repeatable;
   - the Otis triangle-cap exception.
5. **Music:** audition a Neon Nexus track (brief in Music-Plan.md, NeonGridNight).
6. **Tests:**
   - real-phone frame rate;
   - a private-server purchase test with test products;
   - a two-player test.
7. **Publish**, when you are ready.

## 9. Critical assessment

- **Enjoyment.**
  - The first 10 minutes are much better: first catch at 48 s, hull step at 1:31.
  - The arcade, zip lines and Jet Boost give World 3 movement play that World 1 and 2 lack.
  - But a world with nothing to catch is a playground, not a level.
- **Visual distinctiveness.**
  - Neon Nexus reads as its own place: magenta sky, neon towers, a hover train.
  - The aliens are the weak point. At about 70/100, most read as their species at a glance but fall apart from the back.
- **Return value.**
  - Wardrobe and mastery give long-term goals with no pressure mechanics.
  - Both are only as good as their visuals, and three Wardrobe slots draw nothing yet.
  - The strongest return driver is still new worlds and new aliens, and both wait on the roster decision.
