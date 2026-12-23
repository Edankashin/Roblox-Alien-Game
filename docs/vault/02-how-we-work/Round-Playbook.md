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

## Remaining work (carry forward, newest first)

Kept current in `docs/production/BACKLOG.json`; this is the human summary.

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
