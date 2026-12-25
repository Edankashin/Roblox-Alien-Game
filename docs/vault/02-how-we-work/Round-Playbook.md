---
tags: [how-we-work, rounds, studio, playtest]
---

# Round Playbook

The running record of what works, what failed and what is still open across review rounds. Read this before starting a round; add to it before ending one. Related: [[How-We-Work]], [[Token-Economy]], [[Roblox-Engine]], [[UI-Playbook]], [[Studio-By-Script]].

## Techniques that work

### Building and opening a test place
- Flags stay `false` in the tree. A helper flips `FieldHud` and `ShipArt` on, runs analyze, builds `build/<name>.rbxl` with Rojo and restores the flags. Always confirm both read `false` afterwards.
- Studio cycle: stop play, save place, close place, wait about 6 to 10 s, list studios (the id changes), open place by file path, start play. Never reuse a studio id after a close.
- A dev world place starts a fresh save on World 1 data. Later worlds need `/world N` first and that is a shortcut to disclose.

### Driving the game
- **Click by instance path, never by pixel.** Captures are 1920 wide, the viewport is 1081. A pixel click from a capture misses (this caused a false "Codex does not open" report in Round 13).
- Stable paths: `PlayerGui.HUD.Panel.Action.Face` (context action), `CaptureBar.Dim` (the catch tap), `Reveal.Buttons.PlaceIt.Hit` / `KeepGoing.Hit`, `ShipScreen.Panel.Modules.Module<N>.Pay.Hit` / `.Add.Hit`, `<Screen>.Panel.Close.Hit`, `Tutorial.Hint.Tap`, `QuestsScreen.Panel.Steps.Step<N>.Claim.Hit`.
- Walking: follow `workspace.ClientWaypoint.Marker` with `PathfindingService` waypoints and `Humanoid:MoveTo`, jumping on Jump waypoints. A straight `MoveTo` loop sticks on ledges (lost 60 s in Round 15).
- Read the screen as text: collect every visible TextLabel per enabled ScreenGui. It is cheaper than a capture and catches clipped or stale strings.
- Device sizes: `StudioDeviceSimulatorService:SetDeviceAsync("R14_568x320" | "R14_667x375" | "R14_1024x768")` from the Edit datamodel while playing.
- Controller buttons: `user_keyboard_input` with `ButtonA`, `ButtonX`, `ButtonB` reaches ContextActionService bindings. The engine still reports the input type as Keyboard, so input-specific wording cannot be checked this way.
- Client errors: read `LogService:GetLogHistory()` filtered to errors (skip TexturePack and 429 lines). A blank interface after a build means a module failed to load: check this first.
- Catch taps cannot be timed by sight through the tools. Tap blind and say so: about half land. That is enough to see hit, miss and retry.

### Judging
- Play from a fresh save with no chat commands before saying anything about onboarding. Eight minutes reaches the second area. Staged saves hide first-run faults (Round 14 missed six that Round 15 found in eight minutes).
- For every screen ask what a player who knows nothing would read. "0/3 Wreck Plate" while holding three is correct to the code and wrong to the player.
- Save each capture into the round's media folder straight away with a name that states the finding.

### Delegating
- Sonnet workers with a complete brief, one set of files each, the other worker's files named as off limits. Both may add keys to `strings/en.luau`: tell them to add only, with small anchors.
- Workers run analyze and the headless tests; the coordinator checks every change in Studio. A worker's "done" is not a Studio result.

### Packaging
- Downscale captures to 1280 px, quality 72, before zipping. 72 frames and two clips came to 14 MB.
- `tools/review_zip.py` refuses files that contain the Mac account name. Scrub absolute paths from logs first.

- Dev builds: `tools/dev_build.sh <tag> [world]` runs analysis and the locals lint, then builds. Dev project files carry a `DevFlags` folder whose Bool attributes override `data/Flags` (Field HUD on). `--prod` builds the production configuration. A switch can also be set for one session in the Edit datamodel before Play (`DevFlags:SetAttribute("ShipArt", true)`).
- Build only after every worker has finished; a build made mid-edit can hold half a change.
- If captures time out and nothing animates, count `RenderStepped` for a second. Zero frames means the Mac display is asleep: `caffeinate -u -t 3` wakes it.
- `require` from the Studio tool returns a separate copy of a module, so its counters read zero. Watch instances and signals instead.
- Chat commands from the tool: wrap `SendAsync` in `task.spawn`; called directly it can hang the script until it times out.
- A recording stops at 30 seconds. Start it just before the moment that matters.
- Name a capture for what it shows, including when it shows a fault (`FOUND`), and keep the intermediate frames.
- A tap on plain content inside a panel reaches the backdrop button even when the panel is `Active`. The rule lives in `Builder.strayTap`.

### Playing as a player who owns nothing

- In Studio the creator account owns every live game pass, so a "fresh save" still has pass perks (walk speed 25.6, a higher Scrap rate). Round 16's first pace numbers were wrong for this reason. Dev builds now set `StudioNoPasses` in `DevFlags`; check `Humanoid.WalkSpeed` is 16 at the start of every genuine playthrough.
- The catch bar sweeps end to end in half a second. Synthetic presses cannot be timed from a script result; send several presses at uneven spacing (1.37 s, 1.63 s, 1.45 s) and read the result.
- The first click after switching the device simulator is swallowed. Click the Menu button twice.
- `require` from a Studio command gets a fresh copy of a module, so game state held in module tables (the profile, HUD state) is not visible; read the screen or instance attributes instead. A fresh copy is fine for exercising a module on a test model (RigAnimator on a clone, which only animates models that are on screen).
- An idle session opens the "Resting" card after a while; press a movement key before a capture.

### Measuring the economy by playing (Round 17)

- Check for contamination before trusting any pace: passes (`StudioNoPasses`), `ActiveBonus.Enabled`, walk speed (16 with no boots), and whether the crew seats are full. Round 16's "4.7 hours" came mostly from seats left empty after Thrusters, not from the price.
- Studio's game clock mostly advances while a tool call is running. To let game time pass, call `execute_luau` with a `task.wait` loop (a call over 120 s goes to the background and reports back). Standing still for two minutes opens "Resting" and halves crew income, so press a key every 10 s while waiting.
- Log the Scrap pill every 15 s from the client and mark each purchase. Any price can then be read off the same curve without replaying. Say which rows were played and which were read off.
- Play at least two runs. One Epic caught early is worth about +300 Scrap a minute and moved the Life Pod by four minutes.
- World 1 Cave: walk in through (-125, 1, -128) then (-141, 2, -143). A path straight to a crystal from outside ends on the cave roof.
- A dev flag can be flipped for one session without a rebuild: set the Bool attribute on `ReplicatedStorage.DevFlags` in the Edit datamodel, then press Play.
- Studio refuses synthetic gamepad presses as a gamepad (`GamepadEnabled` stays false). Controller prompts need a real controller.
- `save_place` before `close_place`, always; otherwise the close waits on a save prompt and times out.
- `tools/lint_data.py` cannot parse `not` in a data table. Build the table, then change the field in an `if` below it.

## Approaches that failed

- Pixel clicks from capture coordinates (see above).
- `get_console_output` in Studio: the output is huge and mostly TexturePack 429 lines. Do not call it.
- Mixing screen spaces. `AbsolutePosition` is measured from under the top bar; `WorldToViewportPoint` is not. Use `WorldToScreenPoint` with `AbsolutePosition`. See [[Roblox-Engine]].
- Weak-keyed tables keyed by Instances: entries vanish while the Instance is alive.
- Positioning a notice at a fixed height: it landed on the quest card. Hang it under the lowest visible objective plate.
- Judging a glow from a close-up. At 40 studs Otis is 27 px tall and the glow is gone.
- Trusting analysis and tests for "the client loads". Eight new locals in `UI/Reveal.luau` passed both and gave a blank screen in Studio (Luau's 200-locals limit). `tools/lint_locals.py` now guards it; still open the place after every build.
- Using the off-line Luau as a compile check: it rejects files Studio runs.
- A scripted walker in a straight line, and even path-finding, can strand itself in a hollow by the cliff on the way to Starhollow. Route via the spawn pad, then (60, 5, 50), then the marker.
- Long standalone `sleep` in the shell is blocked; `/bin/sleep` up to about 25 s works.

- Proving an effect by counting emitters: the layers are not emitters. Loop the preview and take a frame.
- Synthetic gamepad keys to test focus: Roblox stays in keyboard mode, so nothing is selected. Needs a real controller.
- `sips --out` into a folder that does not exist writes a file with the folder's name. Make the folder first.

## Hypotheses to test

- The tutorial arrow can point at a wild alien on a cliff top that has no walkable route (seen once in Round 16; confirm by hand, then make the tutorial prefer reachable ground).

- The player leaves at "need 42,813 Scrap" after the second ship part. Test: private QA funnel, share of players who pay Life Pod in the first session.
- Showing income rise with each catch makes the wall feel shorter. Test: a "+N/min" pop on assignment.
- A cream or orange Sprout Hopper reads from the spawn where the green one does not. Test: one frame each from the spawn pad.

## Regression checks to run every round

- Walk speed 16 on a fresh dev save (no pass perks).
- 568x320: Gifts panel shows both spin counts; an owned power-up stands beside the action button, not on it; the first notice starts below the goal plate.

- Fresh save, no commands, to the second ship part: time each step and compare with the Round 16 table.
- Tap row text inside the Ship panel: it must stay open.
- Ship panel at 568x320 shows three whole rows; at 667x375 four.
- Production configuration: no `DevFlags`, classic HUD, 0 client errors.
- `./tools/check.sh` ends "check: all of CI's steps pass".

## Remaining work (carry forward, newest first)

Kept current in `docs/production/BACKLOG.json`; this is the human summary.

- Round 17 (T-R17-NEXT, T-R17-ALPHA): QA publish (owner); play Worlds 2 and 3 with the trial prices; the empty-station rule; weather pity for rain materials; cliff-top spawns; controller, sound and device checks; Icebreaker and the other ship follow-ups.
- Round 16 (T-R16-NEXT, T-R16-SHIPS, T-R16-ALPHA): the Life Pod wall (owner decision); QA publish (owner); articulated Otis and Frostfang checks; Otis at 40 studs; Gifts panel at 568x320; cosmetics on the new ships; unwired sounds; a real controller and a real phone. Rows below from Round 15 that Round 16 closed: the instructions file, the key hint, the Ship panel layout, play past part 2, the recap card, wiring a prototype to the live ship.

- Round 15 instructions file was not in Downloads on 2026-12-23. The round ran from the owner's message alone. If the file appears, read it and reconcile.
- From Round 15 (T-R15-NEXT): first-alien staging; a key hint on the action button; Ship panel first-open layout; Boost chip clipped at 568x320; the module-complete moment after a held toast; landing-pad beam; flat hull block.
- Real controller test (synthetic key events pass); focus restoration.
- Play past ship module 2 with no shortcuts.
- Launch recap card on the existing transition.
- Animation checks for Otis and Frostfang: independent motion by transforms, collisions, canopy.
- Otis glow at 40 studs and by day.
- Live ship still looks like a flat slab from below; prototypes are not wired in.
- Real phone and real server tests; QA experience publish (needs the owner).
- Owner decisions: `FieldHud` default, two-part or articulated rig, active bonus variant, ship direction.

## Round 18 lessons (2026-12-25)

- Before judging a world's colour, check which weather look is active (`[AlienGame] weather:` in the log). A weekly look can tint everything.
- Record the arrival from the moment Play starts; a gap between the loading screen and the first shot only shows in a video sheet.
- Video capture needs free disk space; check `df -h /` before a round that needs recordings.
- The emulator device persists across Play in the same place and decides touch layouts at start: restart Play after setting it.
