# Client audit: leaks and per-frame cost (src/client)

Read-only; confirmed by reading code only. Paths are under /Users/edankashin/Roblox-Alien-Game/src/client.

## Findings (sorted by severity)

| # | Sev | File:line | What | Scales with | Smallest fix |
|---|-----|-----------|------|-------------|--------------|
| 1 | HIGH | World/WorldFx.luau:323-341 (inside `step`, RenderStepped at :389) | Every frame (unless Reduced Motion) it calls `CollectionService:GetTagged(WaterTag)` and `GetTagged(FallTag)`, then `part:GetChildren()` on each tagged part and writes `OffsetStudsU/V` on every Texture child, with no distance limit and no change check. Two table allocations per tagged part per frame, plus property writes on off-screen water. | per frame x water/waterfall parts in the world | Cache the Texture list per part (build from GetTagged + InstanceAdded/Removed signals, once). Update the offsets only for parts within a render distance of the camera, or at 20-30 Hz. |
| 2 | MEDIUM | UI/AliensScreen.luau:1581-1590, 1283-1308, 1828 | `refresh()` runs `rebuildGrid` on every "stations", "rate", "companions", "home" and "visit" push while the screen is open. It destroys every card and rebuilds all of them in one frame (buildCard, lines 877-1230, makes about 35+ instances per card). Only the thumbnails are virtualised (`syncCardViews`); the card frames are not. "rate" fires from RateChanged (State.luau:927). | per open and per push x owned aliens | Diff by uid (as HomeRenderer.redraw does): update the changed card in place (stamp, ink), and only create or destroy cards that appeared or went. Or build in batches of about 20 cards per frame on open. |
| 3 | MEDIUM | World/CompanionRenderer.luau:585-662, `groundAt` at :143 | One `Workspace:Raycast` per shown follower per frame, plus `FindFirstChildOfClass("Humanoid")` and `Players:GetPlayerByUserId` and `FindFirstChild` per owner per frame. Capped by `MaxRendered = 24` and `RenderDistance = 120`, so bounded, but up to 24 raycasts per frame. | per frame x shown companions (at most 24) | Raycast each follower every 3rd frame, or when the spot moved more than about 1 stud; cache the Humanoid/HipHeight per character. |
| 4 | LOW | World/Spectacle.luau:1422-1430 (`step`), `personalityTick` :1122 | Runs every frame for every tracked wild alien with no distance cull (WildRenderer culls its own bob, Spectacle does not): `feetOf` allocates a Vector3 and a magnitude is taken per alien. Beacon work (`stepBeacon`, :418-455) is capped at 2-4 beacons but writes 4 SetAttribute calls and a new NumberSequence every frame. | per frame x tracked aliens | Skip `personalityTick` beyond `SpawnCullDistance` or run it at 5 Hz. In `stepBeacon`, write the debug attributes only in Studio and only when changed; rebuild Transparency only when `shown` changed. |
| 5 | LOW | World/RigAnimator.luau:246 (`faceStep`) | `model:GetAttribute(SHADOWED)` per active alien per frame, and `gui.Enabled` is written every frame. Limited to the active (ranked) aliens. | per frame x active rigs | Compare before writing; or listen to `GetAttributeChangedSignal` once at Attach. |
| 6 | LOW | World/WorldFx.luau:313-320 | The ribbon branch calls `entry.part:GetChildren()` every frame and sets Beam curves. | per frame x ribbon entries | Cache the Beam list at build. |
| 7 | LOW | World/NodeRenderer.luau:205-222, World/SightingRenderer.luau:265-271, World/HomeRenderer.luau:583-604, World/CampRenderer.luau:596-609 | Each moves every record every frame (CFrame writes, Vector3/CFrame allocations) with no distance or visibility cull. NodeRenderer also calls `Place.Layout()` every frame. Counts are probably small (nodes, sightings, workers, home displays), so the cost is modest. | per frame x records | Hoist `Place.Layout().NodeSpinSeconds` out of onRender; add a flat-distance skip as WildRenderer does (nodes are the most numerous). |
| 8 | LOW | UI/Reveal.luau:1363, UI/AlienDetail.luau:367, UI/CodexScreen.luau:1218 | Viewport spin loops call `PivotTo` / `FeaturedCard.Spin` every RenderStepped while open. Properly disconnected on close. Cost only while those screens are open. | per frame while open | Optional: drop to 30 Hz on low-end devices. Not a leak. |

No HIGH finding scales with the number of wild aliens: the alien renderer is already well bounded (see below).

## Counts

HIGH 1, MEDIUM 2, LOW 5. No unbounded leak was found.

## Checked and found sound (do not change)

- WildRenderer (World/WildRenderer.luau): one RenderStepped connection; records beyond `SpawnCullDistance` or hidden are skipped before the bob, PivotTo or reveal check. The bob is a pure function of os.clock. Plate rescale is thresholded (`NameplateRescaleStep`). Plates are capped to the nearest `MaxShown`, judged 4x per second. `untrack` destroys the plate, light, glow and clone, cancels the glow tween and calls `fxCleanup`. The per-part `reservedConns` and `sizeConns` are disconnected in `unwatch`. The heater set is kept from ChildAdded/ChildRemoved, with no GetChildren per frame.
- SpeciesFx and RigAnimator: effects and rig work are ranked and limited to the nearest few "active" aliens (`VfxFxRecheckSeconds`). The RenderStepped connection is disconnected when the last alien is released (RigAnimator:426, SpeciesFx stopRunning). Each handle has a `Destroying` hook that releases it, and `Prefs.ParticleRate` and Reduced Motion are honoured.
- Spectacle: beacons capped (`MaxBeacons` 4, mobile 2) and presence capped (`MaxPresence`). Each one-shot RenderStepped connection (fadeHeld, shockwave, spiral, blink, hop) disconnects itself when its timer ends, and does not depend on the model surviving. `Spectacle.Untrack` removes the record from `list` and `records`, ends the arrival, and drops the presence, beacon and bubble.
- CompanionRenderer: candidate rows are pooled (`candidatePool`), the raycast filter list is rebuilt only when dirty, `owners` is cleared on PlayerRemoving (`clearOwner`), and companions are capped at `MaxRendered` 24.
- HomeRenderer.redraw, syncDisplays and CampRenderer.refreshWorkers diff by uid and rebuild only changed items. Teardown clears the worker table and calls `fxCleanup`.
- Sounds: `Builder.playSound` clones from a cached template, has per-id MaxInstances and MinGap limits, destroys the clone on Ended with a 30 s fallback, and `playSoundAt` uses Debris. Spectacle's looped tier-ambient sound is parented to a host that is destroyed with the presence. Ambience builds its loops once.
- UI screens: CodexScreen reuses a cell pool (`ensureCells`) rather than rebuilding. The AliensScreen thumbnails are virtualised with `ViewFit.Near` and destroyed when scrolled away. Toast destroys each CanvasGroup on dismiss. Hud gain flyers destroy their label on fade. Reveal `clearModel` disconnects the spin and destroys the model before each show. The GiftsScreen wheel's RenderStepped connection is disconnected in tween Completed. CaptureBar's RenderStepped is only while active.
- Polls are throttled: the init.client Heartbeat uses accumulators (action 0.x s, ship, biome, shower); Compass and RadarColumn tick on `UpdateSeconds` / `RadarRefreshSeconds` and stop when hidden; the RadarColumn animator Heartbeat stops itself when nothing moves; MusicDirector and LampDirector step only while something is moving; StateFx uses a fixed pool of emitters.
- `while true` loops (State.luau:1028, init.client:1410, WorldFx:384, LampDirector:191, WeatherFx:314, HangarRenderer:129, ShipCelebration:184) are process-lifetime singletons or throttled by task.wait with a long interval; none is created per alien or per open.
- Connection counts in State.luau, init.client.luau and ShopScreen are made once at start or build, not per open.

## Coordinator's disposition (2026-12-09)

- Finding 1 (water and waterfall textures: every tagged part and its children walked every frame): verified and fixed in `src/client/World/WorldFx.luau`. The textures near the camera are collected every `BlockTiles.WaterRefreshSeconds` (2 s) within `BlockTiles.WaterAnimateStuds` (320) and only those are moved each frame. The path only runs once the water tile images have real asset ids (they are 0 until upload), so it has not been seen in Play; strict analysis is clean.
- Finding 2 (Aliens screen rebuilds every card on each push while open) and finding 3 (one raycast per shown companion per frame, capped at 24): not changed; tracked as T-PERF-002. Both need a frame-time measurement on a phone-sized profile before and after, which needs Studio.
- Low findings: left as listed; tidy-ups for T-PERF-002.
- No unbounded leak was found; the wild alien renderer, species effects, spectacle, sounds and toasts are culled, pooled or throttled.
- Finding 6 (ribbon sway listed the part's children every frame): fixed, the Beams are listed once per part.
- Finding 2, first step: the Aliens screen's five update topics now share one rebuild per frame (deferred), where each push rebuilt every card. The full fix (update changed cards only) still needs the frame-time measurement (T-PERF-002).
- Finding 3, first step (same day, later): a follower's ground ray is kept while its spot has moved less than `Companions.GroundRecastStuds` (0.2) and is younger than `GroundRecastSeconds` (0.5), so companions behind a player who stands still cast no rays (up to 24 a frame before). Walking still casts every frame, so slopes read the same. Strict analysis clean and the client boots clean with it; the follow itself has not been run, because no frame is drawn while the Mac's screen is locked (RenderStepped fired 0 times in a second).
- Finding 7, node renderer: World 1 has 16 material nodes (boot line), so its per-frame loop is 16 CFrame writes; left as is. Not counted: the home and camp renderers.
- Finding 2, measured and second step (2026-12-09, night). Clocked in Studio Play on a private copy of the client modules with a full storage (160 aliens, the pass owner's cap): opening the screen or any refresh rebuilds every card, about 135 ms and a tree of some 7,000 instances on this Mac (a phone will be several times slower). `rebuildGrid` now compares a signature of everything a card shows (each record's uid, species, level, overlay, size, station, habitat, following, riding, speed, name, growth stage and the growth chip's words, in order, plus the selection) with the grid standing, and skips the rebuild when they are equal. After: a refresh or a reopen that changes nothing 9 to 14 ms; one alien added, a full rebuild (about 150 ms) as before. Still open: a real change rebuilds all cards where it could touch one; that needs eyes on the grid's layout and stays under T-PERF-002. Not seen on screen (no frame is drawn while the Mac is locked); the cards are the same instances as before a skipped refresh, so there is nothing new to look at in that case.

## Screen open cost, clocked (2026-12-09, night)

Studio Play on this Mac, a private copy of each screen module with the profile mirror set (95 aliens, eight species), `os.clock` round `Open()`. Script time only: layout and drawing are not in it, and a phone is several times slower.

| Screen | First open | Reopen | Instances made |
|---|---|---|---|
| Aliens (160 aliens) | 145 ms | 9 to 14 ms unchanged (was 135), about 150 after a change | about 7,000 |
| Shop | 65 ms | 12 ms | 2,763 |
| Leaderboard | 38 ms | 0.3 ms | 1,638 |
| Codex | 37 ms | 10 ms | 1,715 |
| Star Chart | 28 ms | 2 ms | 1,093 |
| Mail | 23 ms | 0.3 ms | 936 |
| Settings | 21 ms | 1 ms | 912 |
| Gifts | 20 ms | 6 ms | 1,183 |
| Quests | 20 ms | 1 ms | 1,192 |
| Ship | 18 ms | 1 ms | 922 |
| Build | 8 ms | 0.5 ms | 368 |

Only the Aliens screen stands out, and only when its cards really change. Playtime could not be driven this way (it opened nothing).
- Finding 2, third step (2026-12-09, night): the grid now keeps every card whose signature is unchanged and only moves it (LayoutOrder); a changed card is built again, a card whose alien is gone is destroyed, and the selection's ink is set on the kept cards. Clocked the same way at 159 to 160 aliens: one alien added 31 ms, one released 20 ms (each was a full rebuild of about 150 ms), nothing changed 14 to 15 ms. After each step the grid held exactly one card per alien, none stray, no two with the same LayoutOrder. The first open still builds every card (124 to 215 ms across runs on this Mac). Not seen on screen: the kept cards' place in the grid after a reorder, the selection's ink and the model views near the window want one look by eye once the Mac is unlocked.
- Finding 2, independent review (2026-12-09, night): a Sonnet reviewer read the grid change against seven questions (inputs outside the signature, stale closures, one view and one tile per build, other clears, selection, thumbnails, removal during the walk) and confirmed no bug. Its one robustness point is taken: the grid's signature is now stored only after every card stands, and a card left half built by a failed pass is destroyed before its rebuild. Re-run at the non-paying cap: 59 to 60 aliens, first open 75 ms, unchanged 13 ms, one added 20 ms, one released 15 ms; one card per alien, none stray, none doubled.
