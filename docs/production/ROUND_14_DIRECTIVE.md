# Round 14 directive (R-ASK-023), received 2026-12-23

Owner message, verbatim:

> Continue Catch an Alien with Round 14.
>
> Locate Catch-an-Alien-Round-14-UI.zip in Downloads or its extracted directory.
>
> Verify that the package opens and read START-HERE.md in full before starting work.
>
> Preserve all previous master directives, the existing ledger, Round 13 models and unfinished tasks.
>
> Use the supplied interface prototype, artwork and Luau modules as the proposed design direction.
>
> Implement and improve the interface throughout the actual game, adapting it to the existing architecture.
>
> Do not blindly copy the prototype. Preserve existing gameplay, accessibility, controller support, mobile controls, transactions, progression and server authority.
>
> Conduct your own actual Studio playthrough.
>
> Evaluate the game from these perspectives:
>
> 1. A completely new Roblox player.
> 2. A young player with limited patience.
> 3. An experienced collection-game player.
> 4. A returning player.
> 5. A completionist.
> 6. A small-screen mobile player.
>
> Actively identify visual inconsistencies, unnecessary clicks, confusing interactions, weak animations, empty spaces, excessive clutter and unrewarding moments.
>
> Fix the issues you discover within the approved scope.
>
> Compare before and after screenshots from identical camera positions and gameplay states.
>
> Continue the articulated alien animation tests, glow restoration, Codex fixes, spaceship development, Neon Nexus restoration and economy simulations described in the supplied instructions.
>
> Use independent agents when they provide meaningful benefits. Avoid duplicated work.
>
> Keep development changes reversible.
>
> Do not publish, replace production assets, upload additional assets or change live monetization.
>
> Complete all available testing and produce a Round 14 review ZIP under 25 MB.
>
> Include actual gameplay screenshots, videos, UI comparisons, test results, unresolved problems and your own honest design criticisms.
>
> Ask me only when genuinely necessary.

## Supplied package

`~/Downloads/Catch-an-Alien-Round-14-UI.zip` (sha256 d9e65a78b7b0078d117b428709669c47dc1eae3175ac477beeea9e0e41d9d52b, 9 files, archive test clean). Working copy: `reference/round14/FieldUI/` (Git-ignored; the pack is not committed).

## START-HERE.md from the package, verbatim

> # Catch an Alien   /   Round 14 UI trial
>
> Open Neon-Nexus.html locally in a modern browser. Landscape works best. All resources are embedded. Nothing is saved or sent. This is a UI prototype with a drawn skyline and two original Blender renders from your Round 11 sources. Timers, funds, catch scoring, inventory and the end screen are illustrative. The test funds button advances the sample balance to make the second purchase possible. The sample Crew indicator is illustrative, with no payout or timer logic. The Collection tab here is a cross-world inventory. The actual per-world Codex remains separate.
>
> Try Catch Otis, stop on the striped area, open the collection and view each alien. Open Ship and power the city. Continue with test funds, queue the engine and cancel before eight seconds. Requeue, wait, launch and replay. In Menu, try the Peddler test and close the menu. The “×” and Escape return to exploration.
>
> ## What is ready to try
>
> FieldHUD14.rbxmx contains a Folder with two ModuleScripts and a Studio-only example LocalScript. It is the same code as Roblox/. Use either form once. In a **blank local test place**, insert the folder under StarterPlayerScripts and play. The example tests HUD layout, a simulated context action, notification hold and ship percentage. Menu hides the HUD for two seconds to imitate a panel. No external assets, game data, purchases or permissions needed. The sample uses text buttons where icons are unavailable. It is unverified in Studio. Never copy the preview LocalScript into the real game.
>
> The HTML screens are interaction references. The Luau implementation covers the exploration HUD and shared presentation policy. It leaves the current game's catch control, inventory, Codex, ship panel and launch code to their existing owners. Run node check.cjs for deterministic state tests using a stub DOM and canvas. Run texlua check.lua or lua check.lua for pure Lua policy tests and syntax parsing. Neither suite runs Roblox or verifies browser rendering.
>
> ## Paste into Claude Code with the extracted directory attached
>
> Continue from the current ledger, preserving ed5cfd84 and all newer work. Read this file and inspect the two modules. Integrate only on a reversible local dev flag, default off. Keep all Round 13 candidate IDs, existing rigs, rollback, controls, server scoring, rewards, progression, permissions and purchase paths. No new uploads, publication, live data, balance changes or paid product work. Keep all unrelated changes intact. Do not commit the whole reference pack.
>
> 1. Record current captures on the same camera and save in Verdant, Frostbyte and Neon Nexus. Find the actual entry points for the HUD, context actions, panel stack, gamepad focus, labels, Peddler, reveal, travel, Codex and launch. Record a reproduction of the World 3 Codex failure before fixing it. Trace input capture, menu wiring, current-world filter, species lookup and nil thumbnails separately. Test Otis in World 3 and Frostfang in World 2 plus an empty and locked page. A collection screenshot cannot establish Codex success.
> 2. Mount the two ModuleScripts as siblings in the project’s client UI. Use one HUD instance under PlayerGui, or adapt the project's existing widgets to this layout. Never double-render controls. Supply the existing icon IDs. Map Aliens, Ship, Menu and Context to the same existing input handlers. Keep Shop, gifts, crew details, boosts, quests, travel and Settings reachable from Menu, preserving badges and hotkeys. Preserve the tutorial arrow and accessible touch jump. Retain the old HUD if initialization fails. On compact layouts with only Menu, test access to every hidden action. On teardown destroy the instance and restore the old HUD. Never hide another GUI indiscriminately.
> 3. Call update on each relevant change using the FULL current state. Provide scrapLabel, worldLabel, objective, fraction (actual weighted 0–1 progress), verb (nil when unavailable), travel, cinematic, reveal, catching and panel. Keep labels short and localize. Trigger notify with a stable event ID, text and remaining seconds. Call tick on the existing UI heartbeat about 5 times per second. Suppress the original banner when routing to this inbox. Hold notices during catch, reveal, modal, launch or travel. Discard expired offers. Verify no stale notice on skip, respawn or failed travel. Route important failure messages to the relevant panel immediately.
> 4. In the existing label renderer cache reserved() once per layout or visibility change. Append jump, stick, tutorial, quest and catch control bounds. Convert projected world labels and GUI bounds to a common pixel coordinate space including insets once. Use FieldPolicy.labelAllowed(state, rect, reserved, isTarget) before displaying each label. Rectangles contain x, y, w, h. Preserve existing visibility rules for secrets, distance and occlusion. Check menu, launch, respawn and camera changes. No per-label frame connections.
> 5. Adapt the existing Ship rows using moduleState with done, building, queued, paid, canCancel, materialsFull and locked from server-backed state. Keep separate currency and material requirements. Suppress paid material actions. Show amounts in the cancel confirmation. Prevent duplicate submits pending the server reply. Test auto-start racing cancellation, exact refund and rejoin. Never copy the demo funds or timer into the game. The first four Neon modules total 60%, City Grid 75%, Engine 100%. Show all six steps on Halo Skiff. Keep landing pad on the ground. Use per-ship decal anchors. Prototype Icebreaker first, then Halo Skiff and a new rocket silhouette for Sprout Hopper. No uploads.
> 6. Preserve the existing catch zone and input mapping. Add hatching, an outline, a high-contrast marker, one instruction and a readable miss cue. Use the real success event for the reveal. Respect reduced motion. Keep recently caught alien, rarity, owned count and next action in focus. Preserve filters and scroll on return. Never expose an undiscovered secret. Keep the launch recap on the existing transition with verified per-world counts, proper partial-save labels and no new mandatory wait.
> 7. Keep the Round 13 articulated version as the Studio candidate, two-part as fallback. Check independent motion with actual transforms. Validate collisions and canopy from both sides. Prototype a small client-only warm lamp accent and luminous screen with existing parts. No new textures. Confirm visibility at 40 studs, at 96 px, by day and night. Check 1, 20 and 80 instances for frame times and memory, including mobile when available. Keep gameplay visibility and collision unchanged. Maintain a bright walking route in the blackout. Record matched city frames for all six upgrades. Hold economy tuning. Separately simulate 4 s plus 1.2× for 60 s versus the current 8 s plus 1.25× for 90 s and no bonus, all at four hours and 50%. Report session gaps and offline share alongside completion. Do not change live values.
> 8. Play the actual loop from a fresh save through a missed catch, retry, reveal, assignment, repair, queued cancellation, requeue and launch. Use staged saves for later worlds and disclose each shortcut. Interrupt with a Peddler alert, death, skip and a blocked travel attempt. Use 568×320, 667×375, tablet, desktop and gamepad. Check focus restoration and safe areas. Record failures and fix locally before retesting. Distinguish Studio, device and server tests. Never publish QA without separate permission. Run full CI and return a review ZIP under 25 MB with matching before and after views, clips, ledger changes and rollback instructions.
>
> ## Design notes
>
> Scrap gold #FFCE49 marks immediate actions. Mint #5BF5E1 indicates confirmed progress. Use ink #090D2B and panel navy #17274D to separate text from the city. Always pair color with text or shape. Retain each world's environment palette. Prioritize the alien, current objective and a single context action. Keep paid offers accessible without allowing them to obscure play.
>
> Comparisons used for interaction design
> - https://www.roblox.com/games/16732694052/Fisch
> - https://www.playadopt.me/news/quality-of-life-improvements
> - https://www.biggames.io/post/pet-simulator-99-update-19
> - https://create.roblox.com/docs/ui/position-and-size

## Standing limits restated

- No publish, no replacement of production assets, no further uploads, no change to live monetization, no balance change to live values.
- Integration only behind a reversible local development flag, default off.
- The Round 13 candidate ids, rigs and rollback stay as they are.
