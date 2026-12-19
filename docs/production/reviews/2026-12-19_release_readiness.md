# Release readiness, round 5 (2026-12-19)

Owner request R-ASK-014. Nothing was published and no live monetization changed. Studio runs use in-memory profiles: no real
DataStore, no real Robux.

## Verdict

Not ready to publish yet. The code is much safer than it was this morning, and the first five minutes now hit their targets in
Studio. But the game ends after World 2: worlds 3 to 7 have scenery only, with no species, ship modules, quests or Roblox places.
That needs the owner's call (see "Needs the owner"). The owner's phone and two-person tests have not been done.

## Commits

- 1fe8f83b: ledger, R-ASK-014 and the T-R5 tasks.
- b4e01d0d: round 5 code (59 files, +2010/-172).
- This report and the state update follow in the next commit.

## What changed, with evidence

| Area | Change | Evidence | Status |
|---|---|---|---|
| Robux receipts | Multi-part products resume part by part (part marks in `shop.receipts`). `PurchaseGranted` comes only after a saved write. Receipts for the same player take turns. Buyer absent, profile not loaded, or player leaving: NotProcessedYet. | `tests/ReceiptMath.spec.luau` (9 specs); independent review found no fault | REVIEW: needs a real-Robux test in a private server (owner) |
| Saves | One write in flight per player plus one coalesced follow-up. Autosaves and SaveSoon defer when the UpdateAsync budget is under 8. Backoff capped at 8 s. `SaveFailed` and `SaveLockRefused` events. A new server retries a held lock for 30 s. | `SaveRetry` specs; review | REVIEW: budget and timing only testable against real DataStores |
| Offline credit | `PlayerData.GrantOffline`: one UpdateAsync on an absent player's key. Never written over a live lock, a newer-version save, or while this server's own leave save runs (review finding 1, fixed). | `RushPayKey` specs; review | REVIEW |
| Position checks | `MoveGuard` samples every character every 0.25 s and refuses position actions for 6 s after an impossible move (never kicks). It samples again inside each `CanAct`, which catches teleport, act and return (review finding 2, fixed). Drops are never judged (finding 3). Lag slack is 1 s (finding 4). Wired into catching, materials, shortcuts and the Peddler; outposts and mounts refuse in flight. | `tests/MoveMath.spec.luau` (13 specs: legitimate and exploit cases) | REVIEW: provisional speeds (glide 70, rise 130) |
| Catch Rush | A leaver's tally is kept. Places are ranked over everyone with a qualifying catch. A leaver is paid at settle by an offline write, or on rejoin, never twice (`rush:` key in the same write). No prize for taking part without a catch. | `RushMath` and `RushPayKey` specs | REVIEW |
| Peddler | The free 500 Scrap gift is claimable once per profile per UTC day (it was a random offer, not a welcome reward, per the docs). A 40 Scrap welcome offer shows until the first buy. Calmer wording ("Here for", "Back in a few minutes"). Shared schedule kept. | `PeddlerMath` and ProfileSchema v21 specs | REVIEW: four-card layout not yet seen on SE or iPad |
| Save schema | v20 to v21: the Peddler block, and old tutorial steps 1 and 2 restart at the first catch. | ProfileSchema specs | VERIFIED headless |
| First five minutes | Catch comes first: the trainee is about 21 studs ahead in the first view, outlined, no longer a dark silhouette. Plates sit at three fixed open points near camp. A beacon and "Your Ship" plate mark the real build pad. First-catch flourish ("Your first alien! Collection: 1" plus confetti). The opener is 2.6 s (was 4 s). | Studio, Verdant, a new player: catch hint on the first screen; first catch caught first try with blind taps, `FirstCatchSeconds=48` (was 155; includes test-tool latency); three plates done and the Hull Frame step reached at 1:31 game time (was 4:05) | VERIFIED in Studio (screens below) |
| Phone UI | Menu in two columns, clear of the thumbstick: all 9 rows on iPhone SE landscape (was 3 of 9). Aliens footer faces about 31 px. Close X larger. Gifts claim and tiles. Quests spacing. Peddler edge marker clear of the left column. Banners go under iPad panels. | Studio device simulator iPhone 7 (SE size) landscape: Menu and Aliens screens checked; `BlockMath` and `QuestListMath` specs | PARTLY VERIFIED: Shop pass card, Gifts "Egg" on iPad and the Peddler arrow not yet seen live |
| Simulations | 12 personas across 5 min to 10 h and returns. | `2026-12-19_player_sims.md` (simulated from data, not human playtests) | DONE |

Studio evidence (Client captures, 2026-12-19): the opener with Skip; the first screen with the catch hint, the outlined Moop at 21 m
and the pad beacon; the catch bar; the reveal with "Your first alien! Collection: 1"; a plate step with plates in the open; the
SE-landscape Menu (2 x 5 grid); the SE-landscape Aliens screen.

## Automated tests

- `./tools/check.sh`: **check exit 0**, all CI steps pass. This covers analyze clean, data lint clean, UI lint, Python tool tests
  (OK, 31 skipped) and the studio queue.
- Headless Luau: **1355 passed, 0 failed** (82 spec files).

## Performance

Nothing new measured this round. The only numbers are from Studio on the Mac: Verdant builds 5,786 ground parts (budget 6,900) and
943 props. No real-phone frame rate exists in the repo. That is on the owner's checklist.

## Remaining risks (known)

- MoveGuard uses one global top speed (about 85 studs/s), so a slow speed hack under it is not caught. Per-player limits are a
  follow-up.
- Glide and rise speeds are provisional (no glider code yet).
- A `once` Robux product bought a second time stays NotProcessedYet forever. This is unchanged and needs the owner's decision
  (T-SAVE-001 finding 7).
- A Catch Rush leaver whose offline write fails and who never returns to that server loses the prize. This is rare: it needs a
  DataStore failure.
- Coverage gaps from QA round 4: hacker bursts on Peddler, Sightings, Seasons, HoverTrain, Habitats and DailyQuest remotes are
  still untested.

## Needs the owner

1. **The game ends after World 2.** Worlds 3 to 7 (Neon Nexus to The Eclipse) are scenery only. Choose one: build World 3's
   content next (species, spawns, modules, quests; you create the Roblox place), or publish with "More worlds coming" at the end
   of Frostbyte. I recommend building World 3 before a public launch. The simulation shows players hit the end at about 10 h with
   nothing left to spend Scrap on.
2. A second purchase of a `once` product (T-SAVE-001 finding 7), and mail that drops a letter carrying a reward (finding 9).

## Owner checklist (phone and humans)

- [ ] Real phone, Verdant and Frostbyte: frame rate in the camp and in dense flora (note the phone model).
- [ ] Real phone: catch bar timing feel, and the action button beside the jump button.
- [ ] Real phone: the first five minutes from a new account (the time to the first catch and to the Hull Frame).
- [ ] iPad: Gifts Day 7 label ("Egg"), the Peddler four-card row, banners under an open panel.
- [ ] Small phone: the Shop pass card ("+2 Slots on Every Station") and the Shop close button.
- [ ] Two people in one server: Catch Rush, with one leaving before the end and rejoining (the prize arrives once).
- [ ] Published private server: one real Robux purchase of a multi-part product, then rejoin (granted once, kept after rejoin).
- [ ] Published place: hop worlds quickly (World 1, then 2, then 1) and check Scrap and aliens survive.
- [ ] Decide item 1 above, then publish with `tools/publish.py --apply` when you choose. Not done by Claude.

## Next priorities

1. The owner's call on World 3, then build its content if chosen.
2. Run the owner checklist and fix what it finds.
3. The top improvements from the player simulations: rewards inside long material gates, quest, gift and Peddler rewards scaled by
   world, solo-completable quests.
4. Alien models: four models at the 5,500 cap (T-MODEL-010); the in-game look behind Flags.CubeModels (T-INT-001). Uploads stay
   gated on the owner.
5. Analytics: the onboarding funnel, first catch and save events exist. Add first upgrade and voluntary return once published
   (no retention numbers exist yet, and none are claimed).
