# Malformed-call run against every remote (2026-12-09)

Method: in Studio Play on the branch head (`build/world1_1209.rbxl`, fresh memory-only profile), a script in the Client datamodel
called every remote under `ReplicatedStorage.Shared.Remotes` with 12 malformed argument sets: nothing, NaN, plus and minus
infinity, negatives, 1e308 and 2^53, a 20,000 character string, empty tables, nested tables, booleans, Instances (Workspace, the
player), a mixed set, and fractional and empty-string values.

- 68 RemoteFunctions and 64 RemoteEvents, 1,584 calls.
- Every RemoteFunction answered within 3 s (no handler hung).
- Server Output: no script error, no stack trace, no warning from the game.
- Profile afterwards: Scrap 0, 0 aliens, storage 0 / 160; the player was not kicked and dev commands still answered.

Limits: one client, one fresh profile, so handlers that return early on "nothing to act on" were not driven past that point with
bad values in later arguments; no valid-then-tampered sequences (a real catch with a forged timing, see AQ-14); no flood test of
the rate limits beyond 12 quick calls per remote. The reading audit is `2026-12-09_remote_security_audit.md`.

## Second run: a populated profile, valid ids mixed with bad values

Profile: 100,000 Scrap, 11 to 16 aliens (two species, some Grown), 2 Companion Tokens, 3 banked spins, 3 days played, 2 letters,
dailies finished, the Haunted Nebula season forced on with every row finished. Each of the 67 RemoteFunctions other than
`GetProfile` got 20 calls (and 30 more in a first attempt whose result was lost to a tool timeout) of 1 to 3 arguments drawn at
random (fixed seeds) from: three real alien uids, the station names, species ids, item, quest, season and power-up ids, tier
names, lists of uids (one with a repeat), 0, 1, 2, 3, 7, -1, 0.5, 1e9, 1e11, NaN, infinity, booleans, empty string and table, and
a 300 character string. After each remote the profile was pulled and Scrap and the alien count compared.
The script is `tools/studio/remote_fuzz_chunk.luau` (set FROM and TO, about 18 remotes per `execute_luau` call).

- No server script error, no stack trace, no handler hung.
- Calls that returned true, all of them ordinary play: `BuyStorageBay` (takes no argument; 20 calls bought levels for 89,954
  Scrap), `ClaimGift` (Welcome Week days 1 to 3, +346), `Spin` (the banked and free spins), `StationOptimize` (no argument),
  `UsePowerUp("LuckyCharm")`, `NotifyAskSeen` (marks the prompt seen, any answer but "yes" counts as no). Nothing else moved
  Scrap by more than passive income or changed the alien count.
- Settings afterwards hold only values in their allowed ranges.
- Side effect to know about: a script that calls `GetProfile` or `GetAliens` outside the game's own client code makes the client
  see a gap in the alien list numbers and re-pull the list ("alien list gap ... pulled the snapshot"). It heals itself.

Limits of this run: random draws, so a handler's deeper branches were reached only by luck (for example no `FuseSpecies` or
`ReleaseAliens` call happened to carry a valid first argument and a bad second one); 64 RemoteEvents only got the first run's
sets; single player. A targeted pass per remote, written from each handler's argument list, is the next step.

## Third run: duplication attempts (same call many times at once)

Same place, a profile with 20 aliens (8 seated), 2 banked spins, 1 Companion Token, 3 days played, the season finished, 61
minutes played. Each line fires the call N times in the same instant and compares the profile before and after.

| Attempt | Returned ok | Refusals | Effect |
|---|---|---|---|
| Release the same uid twice in one list | 0 of 1 | BadArgs | none |
| Release one uid, 10 at once | 1 | 8 RateLimited, 1 NotOwned | one alien released, paid once |
| Release a seated alien | 0 of 1 | InUse | none |
| Release with a mixed-key table | 1 | | only the array part is read; one alien released |
| Fuse one species, 10 at once | 2 | 8 NotEnough | two real fusions (8 copies consumed) |
| Spin, 10 at once (2 banked) | 2 | 8 RateLimited | two spins paid |
| Claim Welcome Week day 1, 10 at once | 1 | 6 RateLimited, 3 AlreadyClaimed | paid once |
| Claim a season row, 10 at once | 1 | 8 RateLimited, 1 Claimed | paid once |
| Claim playtime gift 1, 10 at once | 1 | 6 RateLimited, 3 AlreadyClaimed | paid once |
| Use a Companion Token, 10 at once (1 held) | 1 | 6 RateLimited, 3 NoToken | one slot |
| Buy a lure, 10 at once | 4 | 6 RateLimited | four lures, each charged 150 |
| Release all Common, 5 at once | 2 | 3 RateLimited | nothing left to release, nothing paid |

No reward or sale was paid more than once and nothing was created. No server script error.
Not covered: two players acting on each other (waves, mail, visits), a purchase receipt replay (needs live products), and
the save boundary (a claim, then a rejoin before the save), which needs a real data store.

## Fourth run: the capture bar

- `CaptureStart` on a spawn 86 studs away: TooFar. A second start while one is open: Busy.
- `CaptureHit` with a wrong token: no answer value (nil). With the right token and a stamp that is NaN, 10 s ahead, or 5 s
  back: Miss (the last ended the encounter, Fled). With a string for the stamp: nil.
- Computed stamp (the known weakness, AQ-14): the start result gives the client the sweep's start time, speed and zone
  centre, so a script works out the moment the bar crosses the centre, waits until that moment is inside the accepted window
  and sends it. Result: Perfect on 82 of 82 catches, Mossbop (Common) and Sparkfox (Rare), one tap each.
- Detection (D1): taps are judged in fixed blocks of 40 (`Config.SuspectPerfectWindow`), suspect at 97% Perfect or more. The
  first block held 3 deliberate misses and passed unflagged at about 92%. The next block, all Perfect, logged
  `analytics: event SuspectTiming value=100 window=40` and the warning "hit Perfect on 100% of their last 40 taps", once.
  Nothing is refused, by decision D1. A script that misses 2 taps in every 40 stays under the line.

This is a property of a timing game scored from a client stamp, not a bug in the handler; what to do about it is AQ-14.

## Fifth run: codes, settings, mail and daily quests (targeted)

Each handler was called with its documented good and bad cases (list in `docs/vault/08-log/2026-12-09.md`): every answer
matched the handler's documented reasons, a letter and a finished daily quest each paid once when claimed 10 times in one
instant, and no setting accepted a value outside its range. With this, the handlers that pay Scrap, items or aliens and have
been driven with valid state are: release, release-all, fuse, spin, Welcome Week, season, playtime, mail, daily and weekly
quests, codes, lures, the Storage Bay, the capture bar. Not yet driven with valid state: the Peddler (needs its ship landed
and the player beside it), outposts (need a second world), habitats and waves (the home place and a second player), module
payments with real materials, Robux receipts.

## Sixth run: pickups, module payment and the Peddler (with the character moved by script)

- `CollectMaterial`: TooFar from 77 studs; beside the node it pays one Wreck Plate; the same node again answers Taken; a second
  node claimed 10 times in one instant pays once.
- Modules: paying a later module out of order answers NotActive; `ModulePay("HullFrame")` 10 at once is paid once (60 Scrap),
  then AlreadyPaid; `ModuleInsertKey` puts in the 3 plates held in one call (allowed before the Scrap is paid), then
  AlreadyFull; the profile ends at 0 Scrap and 0 plates.
- Peddler: TooFar away from the ship; beside it NotEnoughScrap with none; an offer bought 10 times at once is bought once for its
  price (then AlreadyBought); offers 0, 4 and 1.5 are BadArgs.

Observation, not a handler fault: every distance check reads the character's position, and the character is moved by its own
client, so the script reached each node and the ship by setting its position (77 studs in one step) and the server accepted it.
A modified client can therefore stand "beside" any node, alien or the Peddler at once. It gains travel time only: what each
action pays, and how often, is still the server's. Whether to add a server-side movement check is a mechanics decision for the
owner (Roblox's own answer is its server-authority movement mode); recorded in the log, not queued as a defect.

## Seventh run: World 2 and the home place (same Studio window, Workspace attribute `WorldId` set to 2, then 0, then back to 1)

Both places boot with no script error (World 2: 460 props, heaters on, warden Skaddle; home: no spawns, nodes, Peddler or
Field Notes, home build on).

- Heater (World 2): NoBlizzard in clear weather; in a forced blizzard NotEnoughScrap with none; 10 calls at once place 2 (the
  limit), 150 Scrap each, the rest Limit or RateLimited.
- Outposts: NoOutpost before the player has moved on and for the current world; NoWorld for 9, 1.5 and a string; after two
  hours 10 collects at once pay once (the next answers TooSoon); two upgrades each charged.
- Home build: NotEnoughScrap, OffPlot (too far and negative cells), BadArgs (a turn of 7, a fractional cell), Unknown item,
  Taken on an occupied cell; 10 placements of one Bench on one cell place one; removing an item twice answers Unknown.
- Habitat: an alien that is not owned, a bench as the habitat, and a seated alien are refused; a habitat of capacity 3 takes
  three and answers Full for a fourth; a displayed alien cannot be released (InUse) or made to follow (Displayed); income for
  3 hours is paid once (a second settle pays nothing more) and 100 hours pays the 24 hour limit; removing a habitat brings its
  aliens back (no record stays marked displayed).

Not covered here: waves and visits (a second player), the look of any of it.

## Eighth run: Worlds 3 to 7 boot, and the end of the chain

| World | Boot | Props | Ground parts (budget 4,400) | Field Notes | Next place |
|---|---|---|---|---|---|
| 3 Neon Nexus | clean | 215 placeholders, 1 quest pillar | 1,097 | 0 steps, warden Hephaestron | not published |
| 4 Emberfall | clean | 181 placeholders | 2,851 | 0 steps, warden Vulcanine | not published |
| 5 Pearlreef | clean | 475 placeholders | 3,453 | 0 steps, warden Poseidolphin | not published |
| 6 Dreamdrift | clean | 206 placeholders | 2,488 | 0 steps, warden Morpheep | not published |
| 7 The Eclipse | clean | 173 placeholders | 2,428 | 0 steps, warden Nyxling | last world |

"Clean" means the server and the client start, the profile loads and Output has no script error, stack trace or infinite-yield
warning. Worlds 3 to 7 are block placeholders with no quest chain and no sighting, as their data says.

On World 7: `Launch` answers WrongWorld while the profile is on another world and NoNextWorld on the last world whether or not
the ship is complete. `FlyTo`: NoWorld for 8, -1 and 2.5; Locked for a world not unlocked (0 and 3 here); SameWorld for 7.

## Ninth run: companions, mounts, visiting, quests

- Follow: an alien not owned (NotOwned), a seated one (Seated) and a non-boolean flag (BadArgs) are refused; four follow on
  this account (3 base slots plus the +1 Companion pass), following one twice is harmless, a follower cannot be released
  (InUse). Tokens: NoToken with none; one token raises the slots to 5, the next answers MaxSlots and is not spent (2 of 3
  tokens still held); a sixth follower answers Full. Unfollowing twice is harmless.
- Ride: a Common follower answers NotRideable, a non-follower NotFollowing; getting off with nothing ridden is fine. A slot
  mount that is not in the table answers BadArgs.
- Visit: Self for one's own id; 0, 1.5 and a string are BadArgs. Wave with no visit: NotVisiting.
- Field Notes: `QuestClaim` paid step 1 once its objective was met by the granted aliens; `SoundHorn` without the horn: NoHorn.

## Tenth run: music state lines (Milestone 51a, by the client's Output)

| Command | Line printed |
|---|---|
| boot | `Music: VerdantDay`, once |
| `/night`, `/night`, `/day` | `VerdantNight` once, nothing for the repeat, `VerdantDay` |
| `/shower`, `/rush`, `/shower end`, `/rush end` | `MeteorShower`, nothing (the Shower keeps the mix), `CatchRush`, `VerdantDay` |
| `/afk`, `/shower`, `/shower end`, `/afk off` | `Resting`, `MeteorShower`, `Resting`, `VerdantDay` |
| `/season HauntedNebula`, `/season off` | `HauntedNebula`, `VerdantDay` |
| `/complete`, then Launch | `Launch`, `stinger Launch` |

On a brand-new profile the event commands print no music line: the tutorial holds the event banners and the music with them
until its banner step, as `eventMusic` in the client says. `/tutorial 8` first. The world bed returning after the launch was
not seen (no frame is drawn with the screen locked, and the sequence did not finish in the 25 seconds watched).

## Eleventh run: the screen-open analytics event (`UiOpened`, added 2026-12-09)

`UiOpened("Codex")` logs `event UiOpen value=1 screen=Codex` once. `"Nope"`, `42`, a table and no argument log nothing. Thirty
`"Aliens"` opens half a second apart log 20 (the session cap). Twenty `"Gallery"` calls in one instant log 2 (the rate limit).
No error. The client's path was then run through the same `UI/Screens` code with stand-in screens (a script cannot reach the game's own registry): opening the Codex logs once, opening it again while open logs nothing, opening the Ship (not a reported screen) logs nothing, and toggling the Codex open again logs once. Only the physical tap on the menu button is unseen.

## Twelfth run: the 3D sound limit (`Builder.playSoundAt`, `data/Sounds` Limits.Positional), counted in Play

Ten starts of one cue in one instant: 1 starts. Ten more 0.1 s apart: 3 more start, 4 sounds on the part, the limit. A
different cue at that moment still starts; a silent id never does. After the 3 second lifetime no sound is left and the cue
starts again. Destroying a host with a sound on it gives its count back (the next six starts give 4). Nothing was heard:
the Mac's screen is locked.

## Thirteenth run: a first session by the real path (no dev command until the end)

A brand-new profile on World 1, driven only through the remotes a player's client uses, with the character moved by script.

1. Three catches (Mossbop, Puffpuff, Mossbop), each tap sent when the ticker was on the zone: all Perfect, all Caught; the
   aliens were seated by themselves (Gather and Build); Scrap 0 to 171.
2. Three Wreck Plates collected (the tutorial's first step, now met: step 1 to 2).
3. Hull Frame: pay (60 Scrap) true, pay again AlreadyPaid; one key insert takes all three plates, the next answers
   AlreadyFull. 30 seconds of assembly later the module carries `completedAt`.
4. The tutorial, done out of order on purpose (catches before plates, the module built before its step): the next Mossbop
   catch moves step 2 to 4 (the "start the Hull Frame" step is already met and is skipped), a Puffpuff to 5, three more
   catches to 7 (the "finish the Hull Frame" step skipped the same way), standing in the Forest finishes it.
5. Analytics, in order: funnel steps T1 to T7 then Done, each once; `FirstCatchSeconds` 32; `ModuleComplete` HullFrame;
   `FirstModuleSeconds` 74; no `FirstShipSeconds` (right: one module of five).
6. After the tutorial a forced Meteor Shower prints its music line at once (the banner hold is released).

No script error. So the core loop (catch, earn, gather, pay, build) and the whole onboarding hold on the server by the
real path, in any order. Unseen: every hint, arrow and panel of it.

## 14. World 1 Field Notes, the whole chain by the real path (fresh profile)

Driven from the client through the real remotes (`CaptureStart`/`CaptureHit`, `CollectMaterial`, `ShopBuy`, `SoundHorn`, `QuestClaim`); dev chat commands only set the conditions (`/night`, `/rain`, `/clear`, `/scrap`, `/spawn`). All pass, no error or warning in the log.

| Step | What was done | Result |
|---|---|---|
| 1 | five Common catches | progress 5; claim true, Boots granted; a second claim `NotComplete` |
| 2 | one catch at night, one Cave Crystal collected | both objectives 1; claim true |
| 3 | Glow Lure bought (`ShopBuy lure Lure2`), Zapfinch (Rare) caught | both objectives 1; claim true, one spin banked |
| 4 | Thunderhog (Epic) caught in clear weather, then in rain | clear: no progress; rain: 1; claim true, Warden Horn in items |
| 5 | horn by day; at night away from the shrine; at night at the shrine; again | `NotNight`; `TooFar`; true, Gaiabloom (Legendary) 7 studs away; `Active` |
| 5 | claim before the catch; Gaiabloom caught (three rounds); claim | `NotComplete`; progress 1; claim true |
| end | claim again; horn again | `Done`; `WrongStep` |

The horn stays in the items by design (`data/Quests` HornItem, never consumed). Not seen: any of the screens, the shrine scene, the Warden's entrance (screen locked).

## 15. World 2 Field Notes, the whole chain by the real path (fresh profile)

Same method as section 14, place booted as World 2. All pass, no error in the log.

| Step | What was done | Result |
|---|---|---|
| 1 | eight catches | progress 8; claim true |
| 2 | one catch at night, one Frost Core collected | both 1; claim true |
| 3 | Glow Lure bought, Reindazzle (Rare) caught | both 1; claim true |
| 4 | Frostfang (Epic) in clear weather, then in the blizzard | clear: no progress; blizzard: 1; claim true |
| 5 | horn by day; at night at the shrine; claim before the catch; Skaddle (Legendary) caught in three rounds; claim; claim again | `NotNight`; true; `NotComplete`; progress 1; true; `Done` |

Worlds 3 to 7 have no chain in `data/Quests` yet.

## 16. Server soak, World 1 (about five minutes, one player)

A sampler on the server logged every 30 s while the client sent 108 event commands (night, rain, shower, rush, sighting, their ends, day, clear, nine times round) and moved the character round a 160-stud ring nine times so spawns were placed and culled.

| Seconds | Workspace instances | Wild aliens | Other (ServerStorage, ReplicatedStorage, Players) | Server Lua heap | Heartbeat |
|---|---|---|---|---|---|
| 2 | 23,658 | 9 | 1,627 | 11.8 MB | 60/s |
| 92 | 23,666 | 16 | 1,627 | 9.7 MB | 60/s |
| 182 | 23,662 | 12 | 1,627 | 8.7 MB | 60/s |
| 273 | 23,665 | 16 | 1,627 | 9.2 MB | 60/s |

Flat on every count (ten samples, workspace within 10 instances, heap between 8.7 and 9.7 MB after the first), no error or warning in the log. Limits: one player, five minutes, Studio; it says nothing about a full server or about hours.

## 17. Storage cap by real catches, and a caveat on every Studio run

**Caveat found.** The Studio account is the game's creator, and Roblox answers that it owns all six live passes (`GetPurchases`: SlotEveryStation1, SlotEveryStation2, CompanionSlot4, AutoOptimize, ExplorerPack, StorageBoost). So every "fresh profile" run in sections 13 to 16 played as a full pass owner: storage cap 160, two extra slots on every station, the Explorer Pack's hoverboard. None of those runs tested a pass-gated limit, so their results stand, but a fresh profile here is not a non-paying player. `/pass <id> off` drops a flag pass for the session (StorageBoost, AutoOptimize); the one-time grants of the slot and gear passes stay.

**Cap with the pass on** (first try): the count stopped at 160 (60 + 100), further grants paid Scrap only.

**Cap with `/pass StorageBoost off`** (fresh session; `StorageChanged` pushed cap 60):

| Step | Result |
|---|---|
| 58 aliens by `/dupes`, then two real catches | 59, 60 |
| two more real catches at 60 | Caught, no record written, `overflowScrap` 5 each, count stays 60; codex and catch pay as usual |
| `ReleaseAliens` with three unseated uids | true, gained 15, count 57 |
| the same three again | `NotOwned` |
| one real catch | Caught, record written, count 58 |

**A non-paying start, with the new switch.** `Flags.StudioNoPasses` (false in the repo; Studio only) makes `Monetization.checkPasses` skip the ownership question, so the creator's account starts with no pass. With it on in the open place only: `GetPurchases` shows no purchase and no pass; gear is radar 0, no boots, no hoverboard, no glider; every station has one slot; no companion. Six real catches: all Caught, two seated (Gather and Build; Spark stays empty until an alien with that job is caught, as `seatNewcomer` is written). Boot line: `Monetization: Flags.StudioNoPasses is on, <name> starts with no pass`. The flag was set back to false in the open place.

## 18. A first session as a non-paying player (`Flags.StudioNoPasses` on in the open place)

Same real path as the thirteenth run, in the tutorial's order, on a profile with no pass, no gear and one slot per station.

| Step | Result |
|---|---|
| first catch (Mossbop) | Caught, Scrap 0 to 76; funnel T1; `FirstCatchSeconds` 47 |
| three Wreck Plates | collected; Scrap 138 by then (one Gather worker) |
| second catch | Caught, Scrap 160 |
| Hull Frame | `ModulePay` true (60), `ModuleInsertKey` true (3 plates); `completedAt` set within about 30 s with one Build worker; `ModuleComplete`, `FirstModuleSeconds` 82 |
| five more catches | all Caught; 7 aliens, Scrap 308; Gather and Build each hold their one worker, Spark empty (no alien with that job yet) |
| funnel | T1 to T5 in order, once each (the Forest step was not walked this time) |

No script error (the log's only error lines are the engine's avatar mesh and HTTP noise). The first loop and its pacing are the same for a player who owns nothing: the extra slots and the Explorer Pack did not carry the earlier run.

## 19. Pass gates as a player who owns no pass (`Flags.StudioNoPasses` on in the open place)

Earlier runs could not test these, because the Studio account owns every pass.

| Gate | What was done | Result |
|---|---|---|
| Station slots (SlotEveryStation1, 2) | ten aliens granted, then `StationOptimize` | every station 1 of 1 before and after; no remote assigns a worker by hand, so the server's slot count is the only way in |
| Companion slots (CompanionSlot4) | `SetCompanion(uid, true)` on five aliens | two accepted, one `Seated` (a station worker), a third accepted, then `Full` at three; token slots 0 |
| Storage (StorageBoost) | section 17 | cap 60 |
| `GetPurchases` | | no purchase, no pass |

Not tested: Auto Optimize (it has no remote; the pass only changes what the server does after a catch) and the Explorer Pack's gear beyond the profile showing none.

## 20. Gear by Scrap as a player who owns no pass

| Call | Result |
|---|---|
| `ShopBuy gear Boots` with 0 Scrap | `NotEnoughScrap` |
| with 100,000 Scrap: Boots (800), Hoverboard (5,000) | true, true; Scrap down by exactly the price each |
| Glider, JetBoost | `Locked` (no launch yet; no rule yet) |
| Radar1 (1,500), again | true, `AlreadyOwned` |
| Radar2, Radar3 | `Locked` |

Boots and the Hoverboard are buyable from the first minute although `data/Gear` lists unlocks for them ("FieldNotes1", "Codex50"). That is as written in `Services/Shop` ("their unlock is an alternative route, not a requirement"), not a hole. Side note: `/dupes` counts toward the Field Notes catch objective (it goes through the grant path); that is a dev command and no player route.

## 21. A full storage from the server's side (160 aliens, pass owner)

| Measure | Value |
|---|---|
| Profile as JSON, empty | 2,135 bytes |
| Profile as JSON, 160 aliens | 33,987 bytes (aliens 31,007; one record 146 bytes, its uid also being its key) |
| `AliensDelta` pushes while 160 were granted | 223 pushes, 101,682 bytes in all (about 640 bytes a grant, seat changes included) |
| Server heartbeat with the 160 seated or stored | 60.0 a second over 10 s, longest gap 20.8 ms; Lua heap 6.4 MB |

The saved profile is about 200 bytes an alien, so even several times this count is far under the DataStore's 4 MB a key. One player in Studio.

## 22. Ship celebration receipts (`ShipCelebrated`, `ShipNotice`), flag on in the open place only

| Call | Result |
|---|---|
| Before the ship is complete: `ShipNotice()`, `ShipCelebrated("ship:1")` | nil, false; no receipt on the profile |
| Right after `/complete`: `ShipNotice()`, then again | `ship:1` once, then nil |
| `ShipCelebrated` with 1, true, `"ship:2"`, `"ship:0"`, `"ship:1 "`, a 5,000 character string, a table, nothing | false every time |
| `ShipCelebrated("ship:1")`, and again | true, true (the receipt is one flag, written again) |
| Eight calls in a row | true, five refused by the rate limit (2 a second), then true, true |
| Profile afterwards | `shipCelebrated = { "ship:1": true }` and nothing else changed |

Nothing is granted on either remote, so the worst a client can do is mark its own finished ship as celebrated.

## 23. Every feature flag on at once (open place only; all off again after)

`AlienIndex`, `ShipCelebration`, `AlienStates`, `AlienDetail` and `CollectionGallery` set true together, World 1, one player.

| Check | Result |
|---|---|
| Boot | clean: no error or warning line in the Output |
| `SetFavorite` for three caught species | true each; `favorites` on the profile holds exactly those three |
| Index (the Codex with the flag), 8 species caught | first open 45 ms and 1,930 instances, reopen 4 ms |
| Detail view on a caught species | 9 ms, 277 instances; on an unknown id it opens nothing and does not error |
| Gallery with three favourites | 13 ms, 322 instances |
| `StationOptimize` with alien states on, 12 seated, 8 s watched | no error line |

Script time only, on private copies of the screen modules; none of it was seen on screen. One line did appear, `client: alien list gap (had delta 28, got 30); pulled the snapshot`: that is this test's own `GetProfile` pulls, each of which advances the server's delta number without the game's client hearing of it. The client recovered as designed.

## 24. Assembly effect clean-up and the Shop's real-currency lines (T-QA-008, the scriptable half)

| Check | Result |
|---|---|
| `/complete` on a fresh profile (five modules at once), `Workspace.ClientVfx` on the game's own client | peak 108 instances in the first 4 s, 0 at 4 s and at 7 s: nothing is left behind |
| Shop as the pass owner (private copy of the screen, purchases pulled from the server) | 7 about-lines, each the price times 0.0124875 rounded to the cent: Starter Pack 199 "about $2.49"; Scanner Pulse x1 9 "$0.11"; Speed Burst x5 49 "$0.61"; Steady Hands x3 79 "$0.99"; Scrap Magnet x3 99 "$1.24"; Server Luck x2 249 "$3.11"; Server Luck x4 999 "$12.48". No about-line on any owned pass |
| `/pass ExplorerPack off`, purchases pulled again | the Explorer Pack tile gains "about $4.98"; `/pass ExplorerPack` and it is gone again |

Not covered: the look (one line, centred, nothing cut off at 667x375), and the tap targets. The three Spins tiles are not on the shelf at all: `data/Shop` marks them `offSale = true`, so step 3 of that test section has nothing to show until they go on sale. `docs/TESTING.md` lists 15 launch tiles; the Scanner Pulse tile (R$ 9) is newer than that list.

## 25. Client soak, World 1 (about three and a half minutes, weather, day and night, shower, rush and sighting cycled three times)

| Measure | Start | End |
|---|---|---|
| Client Lua heap | 11.9 MB | 8.7 to 10.5 MB throughout (no climb) |
| Workspace instances seen by the client | 24,298 | 24,336 (24,371 while a sighting stood; back down when it ended) |
| PlayerScripts instances | 117 | 117 |
| PlayerGui instances | 2,176 | 2,610 |

The PlayerGui growth is all in the Toasts layer (120 to 245) and is not evidence of a leak: with the screen locked no client tween advances (a 0.3 s probe tween was still at its start after 1.5 s), and toasts and banners are removed when their exit tween completes. The crash opener's banner was still standing for the same reason. The toast layer's clean-up therefore has to be counted again in a session that draws frames; everything that does not hang on a tween held flat.
