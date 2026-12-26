# Round 19A directive (R-ASK-029, received 2026-12-25)

The owner's message, verbatim. The package it names (`Catch-an-Alien-Verdant-19A.zip`, folder `Verdant19A`) was
**not on the Mac when the directive arrived** (searched Downloads, Desktop, Documents and iCloud Drive); its
START-HERE.md is appended below once the package is found.

```
ROUND 19A — VERDANT REDESIGN, PLAYER UNDERSTANDING,
HUD QUALITY AND CREATURE HABITATS

I have personally played Round 18.

The game is improving, but the current visual execution,
tutorial clarity, environmental design and creature
behavior are substantially below my expectations.

My primary criticisms are:

- I still do not understand the overall purpose of
  the game as a new player.
- The objective icon looks extremely basic and
  is incorrectly positioned.
- The UI lacks professional artwork.
- The map feels too small.
- The outer map is excessively open.
- Aliens appear randomly placed in fields.
- Ground-based creatures appear to float.
- The environment lacks meaningful exploration.

These are owner-confirmed criticisms. Record them
in the permanent feedback ledger.

Locate:

~/Downloads/Catch-an-Alien-Verdant-19A.zip

If automatically extracted, locate Verdant19A.

Verify the archive, preserve a working copy in
reference/round19A/ and read START-HERE.md.

Inspect every supplied image, including Owner.webp,
Opening.png, Outer-loop.png and Shuttle.png.

The supplied Luau code is reference implementation
material. Adapt it to the actual project architecture.

The supplied spaceship icon is a real transparent
image asset. Use it where supported locally.
Do not upload anything without authorization.

Execute the complete instructions in the package.

OFFICIAL OWNER DECISIONS

1. Keep the opening area approachable and welcoming.

2. Expand the playable outer map by an initial
   experimental 30–40%, subject to measured
   traversal and performance.

3. Replace empty exposed fields with purposeful
   habitats, terrain, exploration routes, streams,
   forest paths, caves and elevated viewpoints.

4. Preserve open movement lanes without creating
   empty expanses.

5. Make alien discovery progressively more
   interesting with rarity.

6. Resolve unintended floating for every applicable
   Verdant creature.

7. Make the tutorial explicitly communicate why
   aliens are needed, how they help the player,
   what Scrap does and why the ship must be repaired.

8. Replace unfinished UI artwork and fix alignment.

9. Preserve our cream, plum, mint and golden
   visual identity.

10. Preserve the Round 17 development economy
    and Round 18 functional improvements.

I want substantial visual improvements, not another
round of minor color adjustments.

Use specialized agents for independent terrain,
creature behavior, UI, onboarding and technical
review tasks where efficient.

Use custom meshes, Blender, procedural geometry,
properly illustrated assets and reusable components
where appropriate.

Do not imitate professionally illustrated graphics
using crude arrangements of rectangular UI elements.

Inspect the game at ordinary player camera angles,
including after turning away from the intended
opening composition.

The world must remain compelling throughout
exploration.

Perform genuine unassisted playthroughs.

Capture the actual map from above before and after.

Measure accessible terrain, walking times, spawn
reachability and graphical performance.

Conduct an independent visual review using the
original concept art and the new reference package.

Identify remaining discrepancies and improve them
before preparing the owner review.

Do not consider the tutorial successful solely
because every programmed step can be completed.

Do not consider visual issues resolved simply
because the code runs.

Keep all changes reversible and local.

Do not publish, upload, spend money or alter
production data.

Preserve every outstanding task from previous rounds.

Return a verified review ZIP, matched screenshots,
map comparisons, gameplay evidence, remaining
criticisms and an updated playable owner build.

Leave Studio ready for my next personal playtest.
```


## Resume message, 2026-12-25 late (R-ASK-030), verbatim

The package arrived with this message. SHA-256 of all seven files verified against `SHA256SUMS`; archive and extracted copy preserved in `reference/round19A/` (git-ignored, like the earlier packages).

```
Resume Round 19A from your existing progress.

I have downloaded the reference package.

Check:

~/Downloads/Catch-an-Alien-Verdant-19A.zip

Also check for an automatically extracted folder
named Verdant19A.

Verify all seven file checksums.

Read START-HERE.md and inspect every supplied
reference image and the Luau implementation examples.

Preserve the package permanently inside the project's
reference directory before continuing.

Do not restart completed work.

Continue all outstanding Round 19A tasks and compare
your existing implementation against the actual
reference package.

ADDITIONAL OWNER FEEDBACK

1. MAP SCALE

The 34% increase in accessible area is encouraging,
but reaching the edge in 11–16 seconds may still
make the world feel too small.

Evaluate the following experimental targets:

- 25–40 seconds from camp to outer destinations.
- 2–4 minutes for an interesting exploration loop.
- A meaningful discovery or visual landmark within
  roughly 15 seconds of exploration.

Preserve a compact and approachable starter area.

Avoid expanding empty terrain simply to increase size.

Consider future unlockable mounts when evaluating
world scale.

2. PERFORMANCE

Clarify the reported terrain part-count calculation.

23,580 divided by 13,687 is approximately 1.72,
rather than 2.1.

Report comparable measurements and identify the
most expensive terrain components.

Optimize repeated geometry, unnecessary parts,
decorative collisions, shadows, meshes, rendering
and distant detail.

Preserve visual quality.

3. ALIEN RARITY

Clarify whether every habitat is guaranteed a Rare
or better alien.

Do not guarantee rare encounters in every habitat
without reviewing their effect on rarity and progression.

Habitats should determine eligible species, while
appropriate probabilities, exploration and conditions
determine actual encounters.

Preserve existing approved rarity decisions.

4. TUTORIAL

Implement a clearly accessible How to Play entry
inside the Menu.

Explain:

- Why the player is stranded.
- Why aliens need to be caught.
- How catching works.
- How workers earn Scrap.
- How to construct ship components.
- How to discover new worlds.
- How to use collection and fusion features.

Use short visual explanations and contextual guidance.

5. VISUAL FIDELITY

The supplied Opening.png and Outer-loop.png are
important visual targets.

Compare them directly against actual Studio screenshots.

Do not assume that successful server checks mean
the visual implementation is satisfactory.

Inspect the illustrated icons at actual gameplay size.

Compare your existing icon against Shuttle.png.

Independently critique the terrain, vegetation,
lighting, environmental composition, creature
placement, UI and overall polish.

Implement targeted improvements following that review.

6. REMAINING VERIFICATION

Complete the unassisted playthrough, ground-contact
measurements, creature movement checks, mobile layouts,
performance comparisons and visual review.

Capture before-and-after screenshots from matched
camera positions, including views facing away from
the starter area.

If Studio becomes unavailable again, continue any
independent engineering and documentation work that
does not require the screen.

Do not publish, upload or spend money.

Prepare the complete review package and owner build.

Leave Studio ready for my personal playtest.

Do not start Round 19B yet.
```

## Package START-HERE.md, verbatim

````
# Round 19A | Verdant • Make the next step clear

Implement the changes in the existing local game. Read the Round 18 report, actual entry routing, OWNER_FEEDBACK.md, ROUND_19_21_PLAN.md and these references. No uploads, publishing, paid services, production changes or live data access. Keep local work reversible behind a development switch. Retain existing Round 17 trial pricing, intentional catch input, Leave, skip and accessibility settings. Preserve unrelated work. Use a single Studio driver. Budget disk space before recording. Prioritize matched stills. No deleting the owner’s files.

## Why we are changing the plan

The owner still feels lost. The sprout looks unfinished and hangs below the plate. Too many creatures float in plain sight. The outer areas feel both empty and too small. Record each issue separately. The prior report’s self-rating for clarity does not constitute owner acceptance. Pull Verdant habitat and outer map work into this round before restyling every distant menu. No rollout to other worlds.

Inspect the owner screenshot. Compare against the staged first frame after walking past Moop and rotating toward the field. Camera composition must survive player movement. A duplicate Moop label, a target hidden by props, and a label that belongs to another creature can look similar. Trace instance IDs before diagnosing. Confirm the guided target, prompt and highlight point to the same eligible entity. Hide other labels during the tutorial. Suppress world nameplates while catching and during reveals.

## 1 • Teach the reason for playing

Make an unassisted pass from the real start and from a direct World 1 start. Include skip, reduced motion and returning mid-quest. Confirm which version of the UI actually runs on each path. Preserve the player avatar. No forced camera after handoff.

- In arrival, show the place name briefly. At control handoff give the premise even if skipped: “Your ship crashed. Recruit aliens to repair it and fly to the next world.” Use the existing single objective area, no stacked popups. Let players revisit the goal from Menu.
- As Moop comes into view, one stable ship objective and one input prompt. “Repair your ship” / “Recruit Moop to earn Scrap”. If the player faces away, guide back to the actual reachable Moop. Entering range alone never starts a catch. Ensure the prompt cannot obscure Moop at close range. Give the animal an approachable resting pose. Don't lock the camera.
- Catch UI: one name, one timing instruction, one obvious success band. Check whether the gold center is a perfect catch before describing it. If yes use “Stop in green. Gold is perfect!” with shape cues and correct device binding. Keep Leave accessible. Use the cream, plum and mint ConsoleKit style here too.
- On first reveal, replace generic Continue with “Put Moop to work” only if that action opens the real assignment flow. If assignment is automatic show “See Moop at work” and direct the player to that station. Explain “Moop earns Scrap for ship repairs.” Make the one-time catch payout and ongoing rate visually distinct. No fake actions.
- On actual production show the worker, machine response and the real delta once. Introduce a compact “Scrap” counter at first earnings. Show the next step with live count. Highlight a real plate matching the torn hull stripe. After collecting, lead back to the actual repair interaction. Show the fitted panel, progress and what the repair enables. A returning player can recall the next goal without replaying a cinematic.

## 2 • HUD and art

Use the new in-game concept for composition, not a flattened backdrop. Use the supplied shuttle PNG in an ImageLabel if permitted locally. No new asset upload. If the local image pipeline cannot display it, use text alone with recycled space, and report the missing asset binding. Center the icon inside one square with at least 8 design pixels above and below, preserve aspect ratio, remove the nested tile. Measure final AbsolutePosition, AbsoluteSize and text bounds for the rendered components. Test the longest message and both control sets. Keep focus visible for gamepad. Only show the catch button after a fresh valid target is in range. Clean up the discovery card's stray mint capsules, isolated asterisk and empty purple stripe. Keep Moop grounded on a small lit base. Make secondary button and primary action meaningful.

The attached Luau module is an optional pure helper, tested via Lua 5.4 only. Adapt to actual source, stage names, localization, action availability, current target and quest state. Do not make it a parallel source of truth. Use existing Theme.Console, ConsoleKit, DiscoveryCard, Behavior and WildBehavior where appropriate. Integrate tests in the project's harness. No filesystem calls in Roblox.

## 3 • Expand playable space, keep the starter loop compact

Measure current accessible footprint, normal no-pass walking times, sight lines and spawn counts first. Prototype roughly 30–40% more reachable outer ground as a reversible trial. Preserve camp distances and progression. Fit a winding loop around the existing perimeter with two ways back and three distinct habitat pockets. Build real new walkable area beyond the old edge. Do not stretch the lawn. Measure the actual delta. Give a sight, sound cue or fork every 10–15 seconds of ordinary movement as a trial. Keep primary routes accessible on foot. Reserve mount shortcuts, avoid compulsory parkour, preserve meaningful natural barriers.

- Root grove. Rolling ground and a crooked trunk block long sight lines. Small side dens, hanging flowers and a bend lead to a visible tail or paw prints. A species already assigned to Verdant trots out, sniffs and returns.
- Stream bend. Broad stones and a shallow crossing lead to a waterfall. Ripples or disturbed reeds reveal a native. Put a sheltered recess beside the falls. Keep weather and time clues accurate.
- Overlook. A switchback passes a rock arch, with an optional short jump route and a view back to the crash smoke. A side path reconnects near the tents. Check return route, respawn and traversal at normal speed. Avoid free teleportation.

Use current species data. Preserve odds, progression, capacity and quests. Give each Verdant alien a habitat and motion type. Commons visible around an activity, uncommon along detours, rare hinted behind a bend. No idle rows of exposed creatures. Maintain a reachable ordinary catch in the tutorial. Do not make both finding and catching punishing.

## 4 • Prove movement and placement

Check server spawn position, rig bounds, feet offset, runtime bob, slopes and state transitions separately. Use authored contact attachments or foot offsets, downward surface tests, slope limits and grounded idle/moving poses. Exclude self, invisible triggers, invalid props and nonwalkable surfaces. Check ground on traversal, not just spawn. Reserve hover for intentional flyers. Keep approximate targeting aligned with rendered body. Use cached validated spawn anchors and legal paths from relevant player areas. Reject unavailable or disconnected guided targets. Reacquire safely when occupied, caught or unreachable. Avoid pathfinding for every alien every frame. Test on slopes, steps, wet ground, cliff edge, low detail and multiple camera angles.

## 5 • Evidence before handoff

Capture before and after from spawn, the owner's reverse camera, catch, first discovery, assignment, first payout, hull repair and outer loop. Provide overhead maps with old/new accessible boundary and times. Verify at 568×320, 667×375 and desktop including UI bounds. Report true device vs emulated evidence. Check timings, memory and frame cost with moving aliens. Preserve rollback, run all checks and report unverified work. Keep the existing owner build intact and open a separate local build for a human playtest. No owner-confirmed checkbox until feedback. Carry the remaining Round 19–21 tasks including weather, UI, further art and independent QA forward.

Ask a fresh player without coaching: What are you trying to fix? How does Moop help? Where would you go next? Record their actual answer and where they stop. Leave these human results pending if nobody is present.

Reference scope: Owner.webp is the actual player view. Opening.png is an illustrative camera and HUD target. Preserve real voxel assets, player avatars and touch-safe Menu position. Outer-loop.png is a composition sketch, not a scale plan. Shuttle.png is the supplied icon. Test separately at 32 and 48 px.

````
