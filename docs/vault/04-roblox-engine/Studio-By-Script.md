---
tags: [roblox-engine, engine, testing]
aliases: [Studio by script, Headless Studio checks]
up: "[[Roblox-Engine]]"
---
# Studio by script

How to check server behaviour in Studio when nobody is at the Mac (screen locked, so no frame is drawn). Found 2026-12-09; results of the first use are in [[Exploit-Review]] and `docs/production/reviews/2026-12-09_remote_fuzz.md`.

## What works and what does not

- Works: `execute_luau` in the Edit, Server and Client datamodels, `start_stop_play`, the Output log. `task.wait` runs (it follows Heartbeat).
- Hangs while the screen is locked: `screen_capture`, mouse and keyboard input, and anything waiting on `RenderStepped`. Do not work around the lock; it is the owner's.
- Tweens do not advance either: after `/night` the clock changed but the tweened Lighting values stayed where they were. Read only values that are set outright.
- A fresh profile's tutorial holds the event banners and the event music; send `/tutorial 8` before testing Showers, Rushes or seasons.
- An `execute_luau` call that runs past about two minutes loses its result (the script keeps running). Split long runs into chunks.
- `require` from `execute_luau` returns a fresh copy of a ModuleScript, so a service's state cannot be read that way. Read state through the game's own remotes (`GetProfile`) or its Output lines.
- An unpublished local file has no DataStore or MemoryStore: profiles are memory-only whatever `Config.UseDataStoreInStudio` says. Save behaviour needs a published test place.

## Opening the place

Studio restarts itself for updates and comes back with no place. With one Studio process running and no place open: `rojo build default.project.json -o build/<name>.rbxl && open build/<name>.rbxl` hands the file to that process (never a second process, never a force-quit). Other worlds in the same window: `workspace:SetAttribute("WorldId", N)` in Edit, then Play (0 is the home place); set it back to 1 afterwards.

## Driving the game

- Dev commands: from the Client datamodel, `TextChatService.TextChannels.RBXGeneral:SendAsync("/scrap 1000")` inside `task.spawn`, then `task.wait(1.3)`. `SendAsync` does not return while no frame is drawn, so never call it bare; spawned, several commands fit in one call.
- Remotes: `ReplicatedStorage.Shared.Remotes.<Name>:InvokeServer(...)` inside `task.spawn` with a wait loop and a timeout, so a handler that never answers shows up as "no answer" instead of hanging the call.
- Duplication attempts: fire the same call 10 times in one instant from `task.spawn`, then compare the profile before and after.
- Position: the script may set `HumanoidRootPart.CFrame` to stand beside a node, an alien or the Peddler (the server accepts it; see [[Exploit-Review]]).
- Client modules: `require` gives a fresh copy, which is a way in as well as a limit. A UI or world module that keeps its own state (`UI/Screens`, `UI/Builder`) can be required from the Client datamodel and driven with stand-ins (a fake screen, a hidden Part), and what it sends reaches the real server. Used for the screen-open event and the 3D sound limit on 2026-12-09.
- Reading results: the newest `~/Library/Logs/Roblox/*Studio*_last.log`, lines tagged `CreatorOutput`, `CreatorWarning`, `CreatorError`, from the last "Joining game" line on.
- Analytics lines (`[AlienGame] analytics: event ...`, Studio print mode) are in the same log; a reader that filters them out for quiet will hide them, so grep the raw log when the event is the thing under test.
- Calling `GetProfile` or `GetAliens` by script bumps the alien list number, so the game's own client reports "alien list gap" and re-pulls. Harmless; expect the line.
- A purchase call (`PromptPurchase`) opens Roblox's test prompt in Studio. Avoid it in scripted runs.

The mixed-argument script is `tools/studio/remote_fuzz_chunk.luau`.

## The Studio player owns every pass (found 2026-12-09)

The account Studio signs in with is the game's creator, and `UserOwnsGamePassAsync` answers true for all six live passes. A fresh profile in Play therefore has storage cap 160, two extra slots per station, the fourth companion slot, AutoOptimize and the Explorer Pack. To test a non-paying player's limit, send `/pass <id> off` first (works for the flag passes StorageBoost and AutoOptimize; one-time grants such as slots and gear stay for the session). Check with the `GetPurchases` remote.

For a whole session as a non-paying player (slots and gear included), set `Flags.StudioNoPasses = true` in the open place before Play (never in the repo): the server then skips the pass check in Studio and prints a line saying so.
- A scripted `GetProfile` (or `GetAliens`) pull advances the server's alien-list delta number (`AlienSync.Baseline`), so the game's own client then prints `alien list gap ... pulled the snapshot` at its next delta. That line is the test's doing, not a fault; the recovery it shows is the designed one.
- A MeshPart made with `AssetService:CreateMeshPartAsync(Content.fromObject(editableMesh))` stands at the origin and keeps its geometry where the vertices were written; `ExtentsCFrame` and `ExtentsSize` give the real place, `Size` the mesh's size. Several parts written in one model space therefore line up with no re-centring, and `PivotOffset` can be the rig pivot in model space as it is (checked on all 46 split exports, 2026-12-09, `tools/studio/build_export_test.luau`).
- While the Mac's screen is locked, client tweens do not advance at all: a 0.3 s `TweenService` tween on a PlayerGui frame was still `Playing` at its start value 1.5 s later (2026-12-09). Anything the client removes when a tween completes (toasts, banners, panel close) therefore stays, so instance counts in PlayerGui cannot be read as a leak test in such a session. `task.wait`, `task.delay`, remotes and the client Heartbeat do run. The server is unaffected.
- In Studio's log file a script's `warn` lines are tagged `FLog::CreatorWarning`, not `CreatorOutput`, so a filter on `CreatorOutput` alone hides every warning (mine did until 2026-12-09). Read both. Over that whole day's runs the warnings were only the expected ones (DataStore and MemoryStore unavailable in an unpublished place, CollisionFidelity outside a plugin) plus `aliens: Bay refresh skipped: the screen is closed but still drawn`, which fires here because a close tween never completes under a locked screen. No script error lines at all.
- Measured 2026-12-09 with the screen locked, client side over 3 s: Heartbeat, PreSimulation, PostSimulation and PreAnimation run at 60 a second; `RenderStepped`, `PreRender` and `BindToRenderStep` callbacks run 0 times; the camera's `ViewportSize` is 1 by 1. So nothing driven from the render step happens (World.RigAnimator, alien states, the camera, anything tweened), and no layout can be judged (every AbsoluteSize hangs on a 1 by 1 viewport). What still works: remotes, state, timers, instance counts, server logic.

## Facts from 2026-12-14
- **Play runs at 15 frames a second when Studio is not the frontmost app.** `osascript -e 'tell application "RobloxStudio" to activate'` before timing anything.
- **Reopening a build without a dialog:** stop Play, `save_place`, `close_place`, wait 8 seconds, `list_roblox_studios` (the id changes), `open_place` with the new file.
- **Device emulator by script:** `StudioDeviceSimulatorService:SetDeviceAsync(id)` in Edit, before Play (ids from `GetDeviceListAsync`, match on `GetDeviceInfoAsync(id).Name`); 667x375 is "iPhone 7". `SetOrientationAsync` errors on a non-mobile device. `StopSimulationAsync()` afterwards.
- **`user_mouse_input` x and y are GUI coordinates** (an element's `AbsolutePosition` plus half its size, read in the Client datamodel), not screenshot pixels: a screenshot is scaled and includes the top inset (58 px in the emulator), so a point read off the picture lands too low.
- **`execute_luau` in the Client datamodel does read `PlayerGui`** during Play (the device skill says it cannot): `AbsoluteSize`, `TextBounds` and `TextFits` are how the text faults were found. Modules required there are a second copy, so call the game's own code through the UI, not `require`.


## Fact from 2026-12-15
- `execute_luau` in the Client datamodel resets a Scriptable camera to Custom when it runs (Output: "The execute_luau changed camera type. Resetting from Scriptable back to Custom"). To measure a cinematic, start it and sample the camera inside one call; a second call during the flight ends it.
- The rig animator skips aliens that are off screen. To measure a rig's motion from a script, point the camera at the models first (a RenderStepped camera inside the same call), or every part reads as still.

## Imported palette meshes (2026-12-23)
- A mesh uploaded through Open Cloud with a palette texture arrives as MeshParts with a `SurfaceAppearance` and an empty `TextureID`. A game script cannot read `SurfaceAppearance.ColorMap` ("lacking capability Plugin"); `execute_luau` can.
- If the GLB had an emission texture, the import leaves an `EmissiveMaskContent` that points at nothing and the part often draws untextured grey. Setting `MeshPart.TextureID` to the palette image and destroying the `SurfaceAppearance` fixes it; keep the image id in a data table.
- Glass materials arrive opaque grey with no colour; set Color, Transparency and Material per part name.
- `settings().Rendering.QualityLevel` can be read and set from `execute_luau` for low and high graphics checks.
- Each `execute_luau` call gets its own copy of a required module; keep one in `_G` to use the same copy across calls.

## Taps in the device simulator (2026-12-28)

- In a simulated phone (568x320) a click sent with x and y arrives as a touch 20 px above the y sent, and buttons are hit in GUI coordinates (`AbsolutePosition`), not where the capture shows them. To tap a button: x = centre of `AbsolutePosition.X`, y = centre of `AbsolutePosition.Y` + 20.
- A click sent by instance path uses the centre without the 20 px, so a button under about 40 px tall (the cinematic Skip pill, 36 px) is missed by a pixel or two while taller ones work. A missed tap is the tool, not the game: check with `GuiButton.Activated` before calling a button broken.
- **A running `execute_luau` changes camera behaviour (found 2026-12-28).** If `CameraType` changes while a Client `execute_luau` call is running, the Assistant puts it back and prints `The execute_luau changed camera type. Resetting from ... back to ...`. So never have a script running while judging a cinematic or a camera hand-over: start a video capture, wait with `/bin/sleep` in the shell, stop the capture, then read the game's own console lines. A per-frame logging script is exactly the thing that causes the fault it is looking for.
- `StudioDeviceSimulatorService` taps: the first tap on a screen's Close after it opens is sometimes not delivered; check `ScreenGui.Enabled` before assuming it closed (a following tap on Menu then closes the screen, and only the next one opens the menu). The Friends row raises `SocialService:PromptGameInvite`; in Studio the sheet cannot be dismissed by script and the menu stops opening until Play restarts.


- 2026-12-28: tap coordinates in the device simulator are the GuiObject's `AbsolutePosition` centre exactly; the earlier "20 px" offset is wrong. `instance_path` taps can miss there.
- `save_place` before `close_place` overwrites the `.rbxl`: rebuild the place after closing, not before.
- Leave about 6 s between stopping and starting Play. Studio refuses requests to local addresses. Video capture fails when the disk is nearly full.
- Scripted walking must run after the player's controls (`BindToRenderStep` at Input + 5), or the controls reset the move every frame.
