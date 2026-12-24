# Round 16 audio and VFX review (2026-12-23)

Scope: sound identity ("eyes closed"), the white-layer effect library, asset requests. No new asset ids, nothing uploaded, no species voices.

## 1. Audit: event, sound today, status

| Event | Sound today (Sounds key, asset) | Triggered at | Status before | New cue (data/SoundCues) |
|---|---|---|---|---|
| Button press | Click 15675032796, vol default | Builder.playSound(Sounds.Click) in every screen | shared by all buttons | Click (jitter 3%); Back = Click at 0.78 speed |
| Successful catch (Good) | CatchHit 15675055424 | CaptureBar.luau:969 | distinct | Catch |
| Perfect catch | Perfect 9048764474 | CaptureBar.luau:960 | distinct | Perfect = Perfect + CatchHit 1.5x + ToastDing 1.6x (brighter, longer) |
| Miss | Miss 15675075163 | CaptureBar.luau:980 | distinct | Miss |
| Wiggle (Good, failed roll) | Wiggle = id 0 | CaptureBar.luau:964 | silent | Wiggle = CatchHit at 0.7 speed, 0.6 vol (dull "not yet") |
| Fled | Fled 15675028888 | CaptureBar.luau:942 | distinct | Fled |
| New species discovery | none; Reveal stinger by tier only | Reveal.luau:2287 | silent (shares the tier stinger) | NewSpecies = Reveal.Uncommon + ToastDing 1.35x + GiftClaim 1.2x |
| Rare encounter (wild Rare+ appears) | Arrive.<tier> = id 0 | Spectacle (arrival hook) | silent | RareEncounter = BarOpen 0.8x + Banner 1.25x |
| Crew assignment | Mount = id 0 (hop), else Click | AliensScreen | shared (Click) | CrewAssign = PartSnap 1.5x + Click 1.2x |
| Scrap collection | ScrapTick 127645268874265 | Hud.luau:1648 | distinct but repeats | ScrapCollect: min gap 0.09 s, +-10% pitch, lowest priority (ducked first) |
| Ship part started | none | ShipScreen | silent | PartStart = PartSnap 0.75x + WheelTick 0.6x |
| Ship part complete | PartSnap 16480551554 (key part) | ShipScreen.luau:262 | shared with key-part snap | PartComplete = PartSnap + ToastDing 1.25x |
| Module complete | ModuleComplete 1844584698 | init.client.luau:903 | distinct | unchanged |
| Ship complete | ModuleComplete / Launch (stinger, separate) | init.client.luau:903, LaunchSequence | shared with module | ShipComplete = ModuleComplete 0.9x + Reveal.Legendary + Launch 1.1x, ducks lesser sounds 3.5 s |
| Legendary+ reveal | LegendaryRumble then Reveal.<tier> stinger | init.client.luau:397, Reveal.luau:2287 | distinct | LegendaryReveal (optional; ducks 2.5 s) |
| World arrival | Arrival 1838007773 defined, never played | none | silent | WorldArrival = Arrival + RestStart 0.7x + WheelStop 1.2x, ducks 2 s |

## 2. Policy (Shared/SoundPolicy.luau, numbers in data/SoundCues.Policy)

- Minimum interval per cue (default 0.05 s; Scrap 0.09 s). Cap of 6 simultaneous cues; cues at priority 60 and above ignore the cap.
- Random PlaybackSpeed variation per cue (`pitchJitter`), only on cues that repeat (Click, ScrapCollect).
- Master ceiling 1.6: a cue's layer volumes are scaled together so they never add past it.
- Ducking: a cue with `duck` (ShipComplete, LegendaryReveal, WorldArrival) sets a window; cues under priority 60 play at the duck level, under 20 (Scrap ticks) are dropped. Music bed ducking stays with MusicDirector.Stinger.
- Prefs: SoundCues.Play returns early when Prefs.SoundOn() is false; every layer plays through Builder.playSoundShaped, which uses the UI SoundGroup that Prefs.SetSoundVolume scales. Builder's per-id Limits still apply on top.
- Dev: set Workspace attribute `DevCuePreview` to a cue name (Studio only).

Call-site patches (files not owned; one line each, add `local SoundCues = require(script.Parent.Parent.World.SoundCues)` where needed, or use `Vfx.Cues` where Vfx is already required):
- CaptureBar.luau:960 `Builder.playSound(Sounds.Perfect)` -> `SoundCues.Play("Perfect")`; :964 Wiggle -> `SoundCues.Play("Wiggle")`; :969 -> `SoundCues.Play("Catch")`; :980 -> `SoundCues.Play("Miss")`; :942 -> `SoundCues.Play("Fled")`.
- Hud.luau:1648 `Builder.playSound(Sounds.ScrapTick)` -> `SoundCues.Play("ScrapCollect")`.
- ShipScreen.luau:262 `Builder.playSound(Sounds.PartSnap)` -> `SoundCues.Play("PartComplete")`; on a part being started add `SoundCues.Play("PartStart")`.
- init.client.luau:903 `Builder.playSound(Sounds.ModuleComplete)` -> `SoundCues.Play(if shipFinished then "ShipComplete" else "PartComplete")` (use the existing ship-finished state).
- Reveal.luau: on the first-ever catch of a species add `SoundCues.Play("NewSpecies")` after the stinger (no new top-level local: use `Vfx.Cues` or require inside the function).
- Arrival: where the world title shows, `SoundCues.Play("WorldArrival")`.

## 3. Effect recipes (data/FxLayers.luau, Shared/FxLayerMath.luau, World/FxLayers.luau)

Layers: ring (expanding), sparks (burst), glow (one soft pulse, never opaque, capped at 7 studs), motes (rising), energy (writhing beam, omitted under Reduced Motion). Textures: Icons.Particles PixelRing, PixelSpark, PixelHalo, PixelMote, PixelSparkle (soft default sprite when the id fails). All drawn white and tinted by `tintMix` toward the tier colour.

| Recipe | Layers | Seconds | Particle budget |
|---|---|---|---|
| Common | ring, 6 sparks | 0.45 | 10 |
| Uncommon | ring, 10 sparks | 0.5 | 16 |
| Rare | + glow | 0.8 | 28 |
| Epic | 2 rings, sparks, glow, motes | 1.35 | 44 |
| Legendary | + energy beam | 1.8 | 64 |
| Cosmic | bigger, longer | 2.4 | 80 |
| Secret | Cosmic shape, dark tint | 2.4 | 80 |
| Bob | 1 small ring, 3 sparks, 0.35 s, never more | 0.35 | 4 |

Comfort: Particles setting scales counts (min 1 per layer); Reduced Motion drops the beam and halves counts; Flashes off softens the glow and stretches it to 1.6 s. A live budget of 160 particles and 8 live stages drops the heaviest layers or the play.
Bob is not in Species.luau yet; `SpeciesRecipes.Bob = "Bob"` keys on the species id "Bob" via FxLayerMath.RecipeName(speciesId, tier).

API: `FxLayers.Play(recipeOrTier, CFrame | BasePart | Attachment, tint?) -> boolean`. Preview: set Workspace attribute `DevFxPreview` to a tier or "Bob" (Studio only); plays 12 studs in front of the camera and clears itself.
Later wiring (one line each): CaptureBar catch success `Vfx.Fx.Play(info.tier, alienRoot.CFrame, alienColor)`; Reveal.luau at the reveal moment `Vfx.Fx.Play(FxLayerMath.RecipeName(info.speciesId, info.tier), rootCFrame, tierColor)`.

## 4. Asset requests (nothing below is required to run; each replaces a stand-in)

Sounds (all one-shots, mono WAV 44.1 kHz, no species voices, target -14 LUFS short-term, peak under -1 dBFS; upload via the normal Creator Store path by the Mac session):
1. `NewSpecies` stinger, 1.6 s. Prompt: "Bright three-note ascending glockenspiel and soft chime sparkle, magical discovery, warm, friendly, no vocals, ends clean."
2. `RareEncounter` cue, 1.0 s. Prompt: "Short rising whoosh with a shimmering bell hit, mysterious but cute, no vocals."
3. `CrewAssign` snap, 0.5 s. Prompt: "Two quick cheerful pops, like a button clipping into a toy, light wood-and-plastic, no vocals."
4. `PartStart` click-clack, 0.7 s. Prompt: "Mechanical latch engaging then a low soft hum starting, toy-workshop feel, no vocals."
5. `ShipComplete` flourish, 4 s. Prompt: "Triumphant short orchestral toy-fanfare with rocket-engine rumble swelling under it, cartoon, uplifting, no vocals."
6. `WorldArrival` whoosh-landing, 2.5 s. Prompt: "Soft descent whoosh into a gentle landing thump with a calm shimmering chord, cozy, no vocals."
7. `Wiggle` thud, 0.4 s. Prompt: "Soft rubbery wobble, two bounces, cute, no vocals."

Textures (PNG, white on transparent, 256 x 256 unless noted, no colour, premultiplied alpha edges soft; tinted by code):
1. `fx_ring`: thin round ring, 6% stroke, soft 2 px feather, centred.
2. `fx_glow`: round soft radial falloff, centre alpha 1 to 0 at the edge, no visible edge.
3. `fx_spark`: 4-point star with long thin vertical and horizontal arms, soft core.
4. `fx_mote`: small soft dot with faint halo, 128 x 128.
5. `fx_energy`: seamless vertical wisp strip for a beam, 64 x 512, wavy S-curve, soft edges (tileable along length).
Current stand-ins: the Pixel sprites in data/Icons.Particles (blocky style) and the engine soft sprite.

## 5. Not done / untested
Nothing is wired into other files; everything is untested in Studio (see the verification list in the report).
