---
tags: [roblox-engine, engine, vfx, species]
aliases: [Species effects, Per-species VFX, SpeciesFx]
up: "[[Roblox-Engine]]"
---
# Species effects

Every alien has its own effect and idle motion, and the rarity ladder is visible in how much of it you see: a Common drops one soft mote now and then, a Secret wears everything, in the dark variant. Back to [[Roblox-Engine]]. The older tier aura (a point light and a glow sprite on a Rare or better wild spawn) is still the base layer; this adds on top of it.

## Where it lives

| What | File |
|---|---|
| The rows: `Species` (35), `Tiers` (the ladder), `Caps`, `Attach` (body regions), `Extras`, `Dark`, `Look`, `Motion`, `Reduced` | `src/shared/data/Effects.luau` |
| Types `EffectLayer`, `IdleMotion`, `SpeciesFx`, `TierFxRule`, `AttachPoint` | `src/shared/types/Types.luau` |
| The pure rules: `LayersFor` (the tier gate), `Resolve`, `PickActive`, the idle, beam, pulse and orbit clocks | `src/shared/EffectsMath.luau`, tested by `tests/Effects.spec.luau` |
| The drawing (client only) | `src/client/World/SpeciesFx.luau` |
| Callers | `WildRenderer`, `CampRenderer`, `CompanionRenderer` (followers and the mount), `HomeRenderer` (the aliens on display in a habitat) |
| `Config.VfxFxRecheckSeconds` | `src/shared/data/Config.luau` |
| The positional one-shot (`Builder.playSoundAt`) and the Sounds-level check (`Prefs.SoundOn`) | `src/client/UI/Builder.luau`, `src/client/Prefs.luau` |

Lengths in a layer are **fractions of the alien's height**, so one row fits a Tiny and a Huge of the same species and the data names no stud. The only studs and degrees are the idle amplitudes. Layers hang on **regions** (`Top`, `Back`, `BackL`, `BackR`, `Tail`, `Eyes`, `Mouth`, `Feet` ...), fractions of the alien's measured bounds, so a new model needs no new numbers.

## The tier gate

`EffectsMath.LayersFor(speciesId, tier)` takes the first `layersAllowed` of the species' layers (strongest first), holds them to 4 beams and 1 light, and adds a trail and an orbit for a tier whose rule asks for them if the species has none (in the species' own colour). Common and Uncommon draw 1, Rare 2, Epic 3, Legendary and up all of them; Legendary adds a ground ring, Cosmic an orbit and a trail, Secret the dark variant (colours sink toward `Dark.Color`, emitter glow shrinks so smoke reads as smoke). `rateScale`, `sizeScale` and `lightScale` grow up the ladder; lint (`tools/lint_data.py`) and the spec both fail a ladder that falls.

## Lightning: Beams

A `Beam` draws between two Attachments. Thunderhog's lightning is one Beam from `BackL` to `BackR` (the quills), `FaceCamera = true`, `LightEmission = 1`, `Segments = 8`. The bolt is not a texture: the bend is `CurveSize0` and `CurveSize1` redrawn at random, and the bolt only exists for `Look.BeamFlashSeconds` (0.18 s) once every `flicker` seconds (2 for Thunderhog), with `Look.BeamSteps` redraws inside a strike so it crackles. The strike is a pure function of `os.clock()` (`EffectsMath.BeamState`), each beam slid by its own offset so two beams on one alien do not flash together. Between strikes the Beam is `Enabled = false`. Static sparks are a separate Emitter on the same region. Both Attachments must sit on parts that move together, which they do: for a Model they are on one invisible `FxAnchor` part at the pivot.

## Emitters, lights and caps

- Rate is `layer.rate * rateScale`, then `min(that, cap)` per emitter: 100 a second on a device with a touch screen (`UserInputService.TouchEnabled`), 400 on desktop. Lint checks that the biggest data rate times the biggest `rateScale` is under the phone cap.
- Only the **nearest 12** aliens (`Caps.MaxActive`) within `Caps.ActiveDistance` of the camera draw their species layers; the rest keep the tier aura. The ranking reruns every `Config.VfxFxRecheckSeconds`, and **nothing is built for an alien until it ranks**, so a field of 100 far spawns costs a flag each. An alien that falls out has its layers switched off, not destroyed.
- One species light per alien (`Caps.MaxLights`), shadows off. The Wild aura light is a second one on the same alien.
- A hidden (blizzard) or still-silhouetted alien calls `SetShown(false)` and shows nothing: lightning off a dark shape would give the species away.

## Idle motion without drift

The renderers write each alien's pivot **absolutely** every frame (the bob), and skip it for culled aliens. A tween on the pivot, or an offset added after the renderer, would be overwritten on a frame they run first and doubled on a frame they skip. So the renderer composes it: where it did `model:PivotTo(modelBase + lift)` it now calls `SpeciesFx.Place(model, modelBase + lift)`, which writes `pivot * idle offset` from `os.clock()` and a per-alien phase. Same clock, same pose, however many frames were skipped. Bob and Hover never go below the feet. A Flap swings the named `WingL` and `WingR` parts about hinges worked out from the pivot, also absolute; a model without those parts bobs instead. **Breathe is a rock about the feet with a little lift, not a scale**: `ScaleTo` every frame would also rescale every Attachment, emitter and Beam parented under the model and pile up float error. Spin does not turn an alien whose renderer owns its facing (camp, companions, mount, habitat displays: they all pass `keepFacing`).

## Sound

A species row may name a `sound` (a key of `data/Sounds`; no row does yet, so nothing is audible until the audio pass gives one a real id: a placeholder `rbxassetid://0` plays nothing and costs no budget). `SpeciesFx` plays it as a 3D one-shot at the alien through `Builder.playSoundAt` (the same UI sound group as every other cue, so the player's Sounds level applies, and `Prefs.SoundOn()` skips it entirely at level 0), full volume within `Look.SoundRollOffMin` studs and gone by `Look.SoundRollOffMax`. It plays only while the alien is **active** (among the nearest 12, shown) and **not under Reduced Motion's still glow**.

- **The beat.** `EffectsMath.SoundClock` picks it: the strike clock of the alien's first beam (so the sound lands with the bolt: same period and offset `BeamState` takes), else the start of its idle cycle (the motion's period, slid by the alien's phase), else `Look.SoundEverySeconds` for a Still. `SoundBeat` says which beat `now` falls in; the alien plays when that number changes. An alien that has just come up (or back into the nearest) waits for its next beat rather than playing on its first frame.
- **Per alien.** At most once per `Look.SoundEverySeconds` (8): `EffectsMath.SoundDue`. A beat that comes too soon is skipped, not queued.
- **Across aliens.** At most `Caps.MaxSoundsPerSecond` (2) start in any second: `EffectsMath.TakeSoundSlot` over one shared list of start times.
- A one-shot removes itself when it ends, and at the latest after `Look.SoundMaxSeconds` (a sound that never loads).

All pure parts are tested in `tests/Effects.spec.luau` ("the sound clock").

## Reduced Motion

`Prefs.ReducedMotion()` holds the idle motion and replaces every emitter, beam, trail and orbit with one still glow: the species' own light held steady (no pulse), or a light of `Reduced.GlowBrightness` in its first layer's colour. A change rebuilds on the next ranking.

## Left out, on purpose

- The reveal card and the Codex draw the alien in a ViewportFrame, where particles, beams and trails do not draw, so `SpeciesFx` is not attached there; the card's rays and glow stay UI.
- The Hangar draws a ship hull and the pilot's silhouette ball, no alien, so it has nothing to attach. `SightingRenderer` (the Warden walking the land) does not attach either.
- No species row has a `sound` yet (see Sound above).
- Sprites whose `Icons.Particles` id is still 0 (Ember, Glow, Ring, Sparkle, Star) draw as the soft default particle until uploaded; nothing needs to change when they are.
- Placeholder parts rolled onto their side (cylinders) keep "up" up for placement, but Breathe's rock needs a model.

Studio check: `docs/TESTING.md` "Species effects". Session notes: [[2026-10-15]].

## Alien states (behind `Flags.AlienStates`, off)
Logged in [[2026-12-07]]. A presentation state layer over the procedural rigs; there are no bones, Motor6Ds or Animator tracks on aliens, so a state is a small root-motion overlay, not a track.
- States: Idle, Move, Work, Interact, Inspect, Capture, Celebrate, Rest, each with a priority (Capture 5 > Celebrate 4 > Interact/Inspect 3 > Work 2 > Move/Rest 1 > Idle 0), loop or one-shot, and a return state. A one-shot returning to `Previous` goes back to the loop it interrupted (a cheering worker goes back to Work). `AlienStateMath.New(family)` is the machine (Request, Current, Cancel, Markers); `Overlay` gives dy, squash, pitch, roll, yaw, zero at both ends of a pass so a change never pops.
- Families (quadruped, biped, hopper, crawler, flyer, swimmer, multilegged, serpentine, anomaly) give each species its own overlay numbers; `data/AlienStates.Family` maps all 35 species (swimmer and serpentine have none yet).
- Markers: Footstep, WorkContact, Signature, CapturePeak, CaptureEnd, as fractions of one cycle; each fires once per cycle for animated models only.
- API on `World/RigAnimator`: `SetState(model, state) -> boolean`, `GetState(model) -> string?`, `OnMarker(cb(model, speciesId, marker)) -> disconnect`; all inert with the flag off. Studio `/state <Name>` sets every animated alien within 60 studs.
- Capture's 0.6 s here is only the squash beat; `data/Spectacle` still owns the catch timing.

## State effects and sockets (behind `Flags.AlienStates`, off)
Logged in [[2026-12-07]]. `client/World/StateFx` subscribes once to `RigAnimator.OnMarker`; recipes and budget are in `data/StateFx`, the pure parts (socket offsets, count scaling, budget gate) in `Shared/StateFxMath`.
- 2026-12-15: the state puffs had never been visible on the cube models, for two reasons, both fixed in `client/World/StateFx`. One: the socket offset is from the box's centre but was applied at the SpeciesFx anchor, which sits at the pivot (the feet), so every puff was half a height low and FX_Root was under the ground (measured y -0.3 to -0.8 with the ground at 0.5). The anchor now gives the facing only. Two: `Emit` in the same frame a part is moved spreads the burst along the move (here 5,000 studs from the park), so almost nothing lands at the target; the burst now waits two Heartbeats (`EMIT_AFTER_FRAMES`). Test picture: `media/studio/2026-12-15/r19_emit_same_frame_red_next_frame_blue.jpg`. Rule for any pooled emitter: move it, let one frame render, then `Emit`.
- Checking a burst without video: count a pooled part leaving its park over a few seconds (plays), read its position against the ground, and shoot a still right after a play; slowing `TimeScale` does not help when the pool clears the emitter on park.
- Sockets: a node named `FX_Work`, `FX_Capture` or `FX_Root` anywhere in the model (Attachment or part); else the `FxAnchor` frame with the bounds offset (work front-centre, capture centre, root bottom-centre); else the model's bounding box. Models do not carry the named nodes yet.
- Recipes: Footstep is a ground puff for quadruped, biped, crawler and multilegged, a bigger hop puff for hoppers, nothing for flyers and anomalies; WorkContact is a gold chip burst at the front for every family; Signature plays the species' own flourish (`SpeciesFx.Flourish`, not duplicated); CapturePeak is a rarity-tinted sparkle burst at the centre; CaptureEnd plays nothing. Counts 1 to 6, each with a cap.
- Budget: desktop 3 effects per frame, 30 per second, 10 pooled parts, 70 studs; phone 1, 10, 4, 45. A play with no free pooled part is dropped; parts are made once and parked below the world.
- Comfort: counts follow the Particles scale; with Flashes off a bright recipe plays unlit; under Reduced Motion only CapturePeak plays, as one soft sparkle.
- Roblox's own soft sprite only: no asset ids, no sounds. Studio steps: `docs/TESTING.md` "State effects". Frame cost: the Studio `/perf [seconds]` command (`World/PerfProbe`, `Shared/PerfMath`, `data/Perf`).

## Effects on the cube models (`data/EffectsCube`, behind `Flags.CubeModels`)
Logged in [[2026-12-14]]. The cube models come from other boards than the B46 models, so the props `data/Effects.Pieces` names (a ring, a halo, a comet, candles) are not parts of them and every such layer used to fall back to its body region.
- `data/EffectsCube.Points[species][point]` gives a point its own place on that species' cube model: a spot on a part (`part`, `spot`), written along the model's axes as fractions of the part's box. The part is a moving part of the `data/RigsCube` row, or `Body`, the static mesh every cube model has. 42 points on 18 species; a plain region can be moved too (Reindazzle's `Mouth` light rides the nose).
- `EffectsMath.PlaceOn(species, name, cube, hasPart)` reads it for a model with the `CubeModel` attribute and is `Place` otherwise. `World.SpeciesFx` turns the spot into the part's own space by a constant: every part of an imported cube model stands turned 180 degrees about Y against the export's axes (`EffectsCube.PartYawDegrees`; a part's own +Z is the face side, its own +X the alien's left; measured on 15 species in Play).
- Two things that do not work, both tried on 2026-12-14: (1) a point written against the whole model's bounds: the bounds are measured while the rig sways the parts, which moved Sparkfox's chest glow a quarter of its width; (2) reading a part's rest rotation from the model's pivot: the renderers turn and spin the parts against the pivot (Spookum's body stood 86 degrees off its pivot, Radish's 134), so the pivot says nothing about where a part faces. Anything that must sit on the body goes on the `Body` part in the part's own space.
- Measure, do not guess: `python3 -I tools/voxel/hand/fxsheet.py --data` draws each export from the front and the side with the effect grid, every moving part's box and every point of the table (output `media/models-v3/_fx/`). `tests/EffectsCube.spec.luau` fails when a cube species uses a piece that has no entry.

## Blink on the cube models (`data/BlinkCube`, behind `Flags.CubeModels`)
- A cube model has no face plate, so the old blink (a flipbook or a squashed plate) has nothing to act on. Its blink is a **lid**: a thin client part in the colour of the skin round the eye, made by `World.RigAnimator` when it attaches a cube model, hidden, and shown over the eye on the blink's clock (`RigMath.LidShare`: half shut, shut, half shut over `Length`, every `Every` seconds, spread by the rig's own offset). The lid drops from the eye's top edge. It follows its host part's CFrame and size each frame it is shown, so it rides sways, squashes and scale. It stays under Reduced Motion (as the face plate's blink does), is never shown on a silhouette, and takes its host's transparency.
- The table is generated: `python3 -I tools/voxel/hand/eyesheet.py <Alien>` draws the export's front view with a 0.05 grid; the eye boxes read off it go in `tools/voxel/hand/eyes.json`; `--eyes tools/voxel/hand/eyes.json --write` finds for each box the part whose surface is nearest the viewer, the depth of that surface, and the colour of the ring of pixels round the box (a colour can be given by hand where the ring falls on an eye's frame or glow), draws the lids on the model (`<Alien>_lids.jpg`) and writes `src/shared/data/BlinkCube.luau`. About 15 seconds a model.
- Lids are parented to the model, not to their host: a part's children count as that part by name in `partsNamed`. They are made after the rig captures the body, so they are never posed as part of it.
- No lids, on purpose: Radish (its eyes are drawn shut), Thunderhog (a visor), Zapfinch (eyes on the sides of the head, not seen from the front).
- Seen 2026-12-14 with the clock slowed: Capybubble and Snailbyte (eyes on its moving stalks). Not yet seen: the rest, and the real 0.18 s speed on a phone.


### Round 8 and 9 (2026-12-15): what looking at all 32 changed
- Lid colour is the commonest colour of a 12 px ring round the eye box (bins of 32 a channel), not the median of a 5 px ring: the median mixed skin with the eye's rim and gave grey lids on white faces (Skaddle, Pengoo, Frostfang) and cream on yellow (Lanternewt).
- Each box grows 8% of its own size on every side (`GROW` in `eyesheet.py`), so no sliver of the eye shows past the lid.
- No lids for a species whose eyes are painted shut: Drippo and Wisplet left the table (30 species now). Pebblet keeps one lid; its other eye is a painted wink.
- Judge lids with a far, narrow camera (16 studs, field of view 18). A camera 3.5 studs from the body centre stands about a stud from the face of a deep model and makes every lid look twice its size and pushed to the edges; half of round 8's "too big" verdicts were that.
- A hidden lid waits inside its host part at a sliver's size (since 2026-12-15, see the next line); read its place only while it is shut.
- A client part added to an alien's model counts in `GetBoundingBox` and in SpeciesFx's measured bounds even when it is transparent. The open blink lids were left at the origin, so a model measured 12 x 5 x 46 studs and the body-region effects (feet, motes, back) hung 3 to 5 studs off the alien. An open lid now waits inside its host part (`RigAnimator.buildLids`, `hideLids`). Any future helper part in the model must stay inside the alien or be named in the bounds' skip list.
- A Beam layer (lightning, a flourish Pillar) is on only while it strikes: Zapfinch's arc is on for about 0.18 s, ten times in 12 s, and a Pillar for its `lifetime` at the build and each flourish. A still mostly misses the arc and, taken at the build, shows the Pillar as a white sheet over the head. Count `Beam.Enabled` over frames to check one.
- A Light's range is in heights: Radish (5.7 studs tall with its disc) gets 25.5 studs at brightness 2.4 from `range = 4.5`, enough to wash the ground and nearby glass yellow. Look at the surroundings, not only the alien, when judging a light.
- Effects build 4 to 7 s after a `/spawn`; a list read at 3 s is short. Only the aliens inside the effect budget get any.
