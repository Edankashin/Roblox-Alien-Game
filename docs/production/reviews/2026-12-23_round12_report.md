# Round 12 report (2026-12-23, R-ASK-021)

Directive: `docs/production/ROUND_12_DIRECTIVE.md`. Evidence labels used below: **SIM** (Python simulation), **RENDER** (Blender render), **STUDIO** (Roblox Studio play session on this Mac), **SPEC** (headless unit tests). No device test and no real-server test was run this round: the private QA experience is still unpublished.

Nothing was uploaded, published, bought or replaced. Production balance is unchanged; the two economy changes are development values that revert with one number each.

## Priority 1: model comparisons. BLOCKED

The Round 11 model package is not on this Mac. `~/Downloads` holds only `Catch-an-Alien-Round-11-Review.zip` (our own output from yesterday); there is no `Catch-an-Alien-Round-11.zip`, no extracted folder, no numbered duplicate, and Spotlight finds no other file named "Round-11" or "Round 11". The five `.crdownload` files in Downloads date from 2026-12-18. Nothing could be verified against a `SHA256SUMS` manifest and the Art decisions section could not be read.

Otis Round 10 stays the leading candidate and Frostfang (e) the baseline. The comparison is ready to run the moment the archive is present.

## Priority 2: economy

Full tables: `2026-12-23_economy_round12.md`; raw data `r12_data/`. All numbers **SIM** (20 seeds, 28 days, three worlds in sequence, queue on).

Applied for development testing:
- World 3 Scrap costs at 2x: `DevScrapScale = { [3] = 2 }` in `src/shared/data/Modules.luau`. Revert: 2 to 1.
- "Light Up Neon Nexus": a sixth World 3 part (`CityGrid`) between the Link Array and the Nexus Engine. It takes half of the Nexus Engine's price, so the combined cost is unchanged (2,000,000 at 2x, as two steps of 1,000,000).

Results:

| Question | Result (SIM) |
|---|---|
| Midpoint, 30 min/day player | longest stretch with nothing to buy 42 to 33 min; World 3 length unchanged (4.0 days) |
| Midpoint, continuous player | 108 to 98 min |
| Offline 25% vs 50%, 10 min/day player | World 3 takes 7.9 days at 25%, 4.2 at 50% |
| Offline 25% vs 50%, 30 min/day player | 5.5 days at 25%, 4.0 at 50% |
| Offline share of Scrap, 30 min/day | 67% at 25%, 81% at 50% |
| One day away is worth | 60 min of active play at 25%, 122 min at 50% |
| Active option "combo" (a catch pays 8 s of crew income; crew x1.25 for 90 s after a catch), 4 h at 50% | Scrap per active minute +77%; offline share 81% to 67%; a day away worth 59 min of play; World 3 continuous 6.6 h to 3.7 h |

Reading:
- Cutting the offline rate to 25% is the wrong lever. It nearly doubles World 3 for the 10-minute player and barely lowers the offline share. Raising what active play pays lowers the share by the same amount without punishing short sessions.
- The recommended setting is 4 h at 50% plus "combo". Its cost is speed: continuous play clears World 3 in 3.7 h, under the 6 to 7 h target, so costs would have to rise again (about 1.7x more, not yet simulated) or the catch bonus be halved. This is NOT built; it needs server code and a HUD chip.
- The midpoint improves rhythm only modestly, and the longest remaining save-up is now the Link Array (1,600,000), not the engine.

**STUDIO finding, important:** the milestone works (six parts complete, ship reaches 100%, launch offered) but its promised payoff does not show. Neon Nexus is already fully lit before any part is built (`r12_media/city/01` and `02` are the same view before and after all six parts and cannot be told apart). The "city comes alive" system only wakes a small prototype cluster (four lamps, two fans, one sign, one 12-window tower, a beacon), which is lost among the permanent neon. A real "Light Up Neon Nexus" needs the district to start dim and switch on, which is a world-art change. See decisions.

Also fixed on the way: the city system read the module table from the wrong place, so finished ship parts never counted toward the city at all.

## Priority 3: construction queue

Built: cancel a queued part before it starts; the refund is what the save recorded as paid (Scrap and key parts), not today's price.

- **SPEC:** 11 new cases: cancel exactly at, one tick before and one tick after the automatic start; double cancel; offline start then cancel; refund not clamped. Exactly-once holds because settle-then-cancel is one profile update with no yield, and a cancelled part is unpaid again.
- **Inventory space:** key parts have no cap anywhere in the game, so a refund can never fail for space. Tested that nothing is clamped.
- **STUDIO** (`r12_media/queue/`): paid the Thrusters while the Hull Frame was assembling; they started by themselves when it finished. Paid the Life Pod behind them: the card read "Queued" with a red "Cancel order" button. First tap armed it ("Tap again"), second tap cancelled. Scrap returned to exactly 4,997,940 (5,000,000 minus the two parts still paid), the card went back to "Pay 45,000". A second cancel was refused (`NotQueued`); cancelling the part under construction was refused (`AlreadyStarted`).
- Disconnect and reconnect are covered by **SPEC** on the saved state only. A real disconnect on a real server was not tested.
- Two labels were clipped at the panel edge in Studio; shortened ("Queued: starts next", "Tap again: refund"). Not re-captured after the wording change.
- Gap, not built: a part ordered ahead with only the Scrap paid (key parts still missing) cannot be cancelled, because it is not yet "queued". The Scrap stays committed until the player adds the parts.
- Dev helper added: `/mats` (Studio only) grants the current world's key parts.

## Priority 4: world completion

- **Per-world statistics** (save schema 25, backward compatible): catches, perfect catches and active seconds are now kept per world. The card shows the world's own numbers.
- **Legacy saves:** nothing is backfilled. A world the player was in before the update gets a record marked partial; the card then says "since the update", and if nothing has been counted yet it shows lifetime totals labelled "in all worlds" rather than a false zero. **SPEC** covers a fresh save, a legacy save mid-world, a legacy launch with nothing tracked and a repeat launch.
- **STUDIO** (`r12_media/launch/07`): card on a fresh save: "Verdant Wilds complete! Aliens caught: 0, Species found here: 0 of 18, Time played: 2 min, Next stop: Frostbyte". The legacy wordings were not seen in Studio (Studio has no old save to load); they are spec-tested only.
- **World labels:** one gate hides every world-space label during a cinematic. **STUDIO:** 27 labels visible before launch, 0 during the lift, 29 after (two aliens had spawned meanwhile). The skip path and interruption paths are **SPEC** and code-read only.

### Launch effects (STUDIO, real launches)

A correction to Round 11 first: several of my Round 11 and early Round 12 frames were taken while my test script was returning mid-launch, which makes Studio reset the camera to the player's own view. Those frames show the ship from below, not the launch camera. Frame `05` is the true launch camera. The effect findings below hold from both views.

| Effect | Seen | Verdict |
|---|---|---|
| Trails: Rainbow, Cosmic (R11); Embers, Frost, Sparkle, Bubbles (R12) | all six shop trails | All visible day and night. All read as a flat coloured band behind the ship; Sparkle, Frost and Bubbles are pale. |
| Set trails (Verdant, Frost) | not seen | They reuse the Sparkle and Frost styles with other colours; no dev command grants set rewards. |
| Fanfares: Fireworks, Confetti (R11) | yes | Read well. |
| Star Burst | yes, night | Was a white blob left at the pad. Fixed this round: the cloud now travels with the ship and is smaller (`01` before, `02` after). |
| Streamers | yes, day and low graphics | Weak: pale puffs, and the sky-blue half of its colours vanishes against a day sky. |
| Golden Rain | yes, day | Weak: mostly hidden behind the trail. |
| Low graphics (quality level 1) | one launch | Trail fine; fanfare almost absent (Roblox thins particles at low quality). |
| Sound | every launch | Launch music plays (13 s track) and the lift-off stinger is triggered each launch; the stinger asset loads (1.8 s). I cannot hear it, so loudness and fit are unjudged. |

One fix applied (fanfare follows the ship, size 3 to 2.2, speed 0.55 to 0.7). I stopped there under the one-correction rule. The honest state: two of five fanfares and three of six trails are not worth their 200,000 to 350,000 Scrap price yet, and the cause is the art (Roblox's default sparkle particle and a flat ribbon), not the numbers.

Seen once and not reproduced: "The Peddler has landed!" banner over a launch (`04`). The code path holds banners during a launch, so this may have been caused by my staged back-to-back launches. Open.

## Priority 5: ship art

Full audit and contract: `2026-12-23_ship_proposals.md`. Plates: `r12_media/ships/` (14 images, all **RENDER**, labelled on the image). Editable sources: `tools/ships/` and `media/ships-r12/*.blend`. Nothing was imported into Studio and no ship asset was replaced.

Audit of today's ship (code read, and to-scale recreation in the plates):
- All three worlds build the same five primitive slots; only the colour changes.
- The Engine Core, the most expensive part, is a ball sunk into the hull with half a stud showing.
- The array cylinder and the flag pole float above the hull.
- The landing slab lifts off with the ship, and paint tints the landing deck as well as the hull.

Proposals (each part is one of that world's module names, so every construction stage adds something nameable):

| Ship | Idea | Primitives | Triangles |
|---|---|---|---|
| Verdant "Sprout Hopper" | rounded stone hull, bubble pod, leaf mast, side thruster | 43 | 1,332 |
| Frostbyte "Icebreaker" | ice-drill nose, cryo tank, beacon lantern, tail fin | 38 | 872 |
| Neon Nexus "Halo Skiff" | dark hover skiff, four thruster pods, gyro halo | 67 | 1,716 |

Compatibility: a checker in `tools/ships/specs.py` confirms each ship keeps what the cosmetics need (the slab as the invisible anchor for trail, fanfare and pose; one paint part that is the largest hull part with flat sides for decals and windows; the tallest part on the centre line for the flag; the nozzle on the belly centre). Only paint was rendered; the other slots are checked by numbers.

My judgement:
- All three beat today's ship clearly, and the three silhouettes differ from each other, which today's do not.
- Frostbyte is the strongest. Neon Nexus is distinctive but busy and its dark hull mutes paint colours. Verdant is the weakest: it reads as a little van with things on top, not as a ship that flies, and its first two stages are plain.
- None of the three says "rocket" at a glance. For a launch celebration I would push each one more vertical or give it a clear nose and engine before building it in the game.
- The flat side panel the decals need makes every hull boxy. Per-ship emblem positions would free the shapes.

Routes into the game: (A) uploaded meshes keep the bevels but need your upload approval; (B) built from Parts in code with no upload, about 55 / 45 / 75 Parts, losing bevels and tapers. Recommended: B first to prove the stages and cosmetics in Studio, then A. Either route needs small changes to how the camp builds and lifts the ship.

## Critical design notes

1. **The city milestone is named for something the world cannot show.** Either dim Neon Nexus at arrival and light it in stages (strongest option, a world-art task), or rename the milestone to what it does.
2. **Offline income is the game for casual players** (81% of Scrap at 30 min/day). That makes catching, the core activity, feel optional. The active bonus fixes the feel but speeds the game; decide which matters more before tuning costs again.
3. **Cosmetics that cost a third of a ship part should be unmistakable.** Streamers, Golden Rain and the pale trails need their own particle art.
4. **Ship panel: a full, greyed "Add Glowroot" button stays on a part that is already paid and assembling.** It reads as something still to do. Hide it once both gates are paid.
5. **World labels draw through the HUD** (the Peddler's plate sits behind the Shop and Aliens buttons in `city/03`). Cosmetic, but it is in every screenshot.
6. **The final assembly is still two hours** right after the lights-on step. With the midpoint in place it could drop to one.

## Checks

- `./tools/analyze.sh`: clean.
- `./tools/test.sh`: 1,577 passed, 0 failed (96 specs).
- `./tools/check.sh`: "check: all of CI's steps pass".
- Studio sessions: World 1 build (effects, queue, card, labels) and World 3 build (six parts, city). Studio's own "Failed to upload TexturePack ... 429" lines appear on local files as before; nothing was uploaded by this work.

## Decisions for the owner

1. The Round 11 model package: it is not on this Mac. Where is it?
2. "Light Up Neon Nexus": dim the city at arrival so the milestone visibly lights it (world-art work), or keep the city as is and rename the milestone?
3. Active-play bonus ("combo"): build it for development testing, accepting that World 3 costs need another pass afterwards?
4. Ship art: which proposals go forward, and as uploaded meshes (needs your upload approval later) or Part-built with no upload?
