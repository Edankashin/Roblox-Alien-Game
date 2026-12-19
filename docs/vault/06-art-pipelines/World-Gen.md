---
tags: [art-pipelines, pipeline, worlds]
aliases: [World gen, Generated worlds, Starhollow Forest]
up: "[[Art-Pipelines]]"
---
# World gen: both worlds built in block cells in the game

2026-10-21. Ethan: "Make sure the worlds look amazing too. They should all inhabit the aesthetic and theme of the world very well, and make exploring enjoyable and a super pleasing sight." Until today the in-game worlds were a baseplate with coloured patches; only the dioramas were in block cells ([[Blocky-Style]] "Environment"). Now the ground of World 1 and World 2 is generated from a hand-authored description and built in the game by the same rows the preview renders. The Forest region of World 1 is the Starhollow Forest ([[Decisions]] B48, from TikTok ZPLYSA3uR).

![World 1 in block cells: the hero three-quarter over the camp, the map from above, the waterfall nook, and the Starhollow by night](../../../media/studio/2026-10-21/ingame_world1_preview.jpg)

## The route

1. **Describe** a world in `tools/blocky/worlds/world<id>.json`: features applied in order (noise, edge ridge, hills, plateaus with ledges, basins, rivers with falls, wall rings, paths cut as stairs, rooms under the ground, roofs, decks, fixed props, scatter by rule, props along a path, icicles off cliff edges, rare spots, sights, effects). `kit.json` holds the ground kinds (tile keys, fallback colour and Material, spawn, tint), the block placeholder of every scatter prop and the budget.
2. **Generate**: `python3 -I tools/blocky/world_gen.py` writes `src/shared/data/WorldGen1.luau`, `WorldGen2.luau` and `WorldKit.luau`; `--report` prints the counts and the checks; `--check` fails when the committed data is stale. Standard library only, deterministic.
3. **Preview**: `bpyenv/bin/python tools/blender/world_preview.py -- --world 1 --out <scratch> --views top,hero,camp` (and `--night --views starhollow`); every placed prop stands as its exported block-cell mesh (`assets/models/props/<Name>/<Name>.glb`, the block placeholder only where none is exported; `--placeholders` for the old look), with the layout's landmarks at their yaw, the camp's ShipHull and stations, and the shrine. The sheets are `media/studio/2026-10-21/ingame_world1_preview_v2.jpg` and `ingame_world2_preview_v2.jpg` (the first ones, all placeholders, are `ingame_world1_preview.jpg` and `ingame_world2_preview.jpg`).
4. **Build**: `Services/Meadow` builds from `Shared/WorldGrid` at server start (skipped when `Workspace.World` exists; the home planet keeps the flat floor).

## The rules that made it work

- **A 2-stud grid in 1-stud steps.** A column is a 1-stud cap (the kind's top tile, its side tile pinned to the cap's top so the grass fringe shows) over a body (the body tile) only where a neighbour is two or more studs lower. A 1-stud step is walkable, so the meadow rolls without walls.
- **Greedy merge, and run under higher columns.** Equal columns merge into rectangles inside 100-stud chunks. A rectangle may run under a higher column whose four neighbours all reach its top: that volume is inside the ground, below every face anyone can see, so it never z-fights. This took World 1 from 5,900 caps to 3,000.
- **Contours cost parts.** Noise rounded to studs makes bands; a lower amplitude, a larger scale, a terraced edge ridge (4-stud steps) and a clean-up that removes one-cell slivers halved the count. Colour patches split merges too (a lighter-green paint cost 970 caps; dropped).
- **Paths cut in, never build up.** A path follows the ground but rises at most 0.4 studs a stud, cut as a trench into a hill (stairs), then every two touching path cells differ by one stud at most. Cut-only keeps both ends flush with the ground; a raised envelope left a step at the foot.
- **Reachability is a check.** From the camp, on foot (climb 1): the shrine, every landmark, every spot not marked `jump`; and no column is a trap (the camp is reachable from everywhere with a 6-stud jump). The build fails otherwise.
- **The camp contract.** The cap under the camp is `MeadowFloor` at the old floor top (clients read it); the camp is a flat green at height 0, radius 34. The camp deck over it is a solid with `walk` off, so the grid's surface at the camp stays the floor top, as it was under the old round pad ("The camp" below).
- **Water over a room is overhead.** The nook behind the waterfall is carved under the river: its water keeps its own bed, and the grid ignores water whose bed is above the column.
- **Props keep off the path.** A canopy scatter takes `pathGap` (no path column within 6 studs) or the crowns hide the path that should lead the eye.
- **Fallbacks.** A tile id of 0 means no Texture: the kind's colour and a fitting Material. A prop mesh that is not imported means its block placeholder from `WorldKit.Recipes`; collidable placeholder parts are queryable so the wild aliens' wander raycast sees trunks and rocks.

## The camp: the cosy heart of each world

2026-10-21, the camp worker. The camp rendered as a blank cream disc on a pale square and the crash wreck as two grey boxes; now the camp is generator data in both worlds and the wreck a crashed little ship ([[CrashWreck]]).

![World 1's camp in block cells: the hero view and the camp close up, every prop as its exported mesh](../../../media/studio/2026-10-21/ingame_world1_preview_v2.jpg)

- **The deck**: a `solid` of kind `campDeck` (WoodPlank, C08A55) 24 studs square and `CampPadThickness` (0.4) tall at the origin, so the SpawnLocation stands on it exactly where it stood on the round pad. `Services/Meadow` draws no round `CampPad` when the generated ground has a solid of that height over the origin (`hasCampDeck`); the home planet keeps its disc.
- **The kerb**: eight `solid`s 2 studs wide and 0.75 tall round the deck (World 1 `stone`, World 2 `rock`), an opening 14 studs wide in the middle of each side: north to the Spark station and the north path, south to the ship (the hull is 12 wide), east and west to the Build and Gather stations. Deck and kerb have `walk` off (see the camp contract).
- **The ground paint**: a Path (World 2 trail) apron 32 studs square, walkways under the Gather and Build stations, a Stone (World 2 packed snow) bay under the ship's hull. Rectangles merge better than the old r18 circle: World 1 went from 4,255 ground parts to 4,251.
- **The dressing** (fixed `prop` rows; a `lift` row stacks a crate on a crate): lanterns (World 2 ice lanterns) at the four kerb corners and the bay's far corners; a `Campfire` with three `Log` seats north-east of the deck (World 2: the `HeaterLamp` with `FrozenLog` seats); `CampCrate` stacks by the ship bay; the `CampFlag` (the ShipHull's yellow and cyan) at the bay's south-west corner; flower patches (World 1); and the sights signpost east of the north path: a `SightPost` with three arms (`SignArmHigh`, `SignArmMid`, `SignArmLow`, each an arm along its local +X with a coloured diamond tip) placed at the post's point, each yawed at its sight (yaw = atan2(-dz, dx)): World 1 the Starhollow Forest (lavender), the waterfall (blue), the lookout (gold); World 2 the aurora ridge, the lake, the ice cave. Their `kit.json` recipes are the fallback until the meshes are uploaded; World 2's arms are `IceSignArmHigh`, `IceSignArmMid`, `IceSignArmLow`.
- **Kept clear** (a test, `test_the_camp_is_a_deck_with_a_kerb_and_keeps_its_gameplay_clear`): the stations and their worker slots, the spawn pad, the ship's hull and the Peddler's landing spot. It found the path signpost standing in the Build station (moved from x 18, z 6 to x 22, z 12); placing the wreck found the Peddler landing inside it (`data/Camp.PeddlerOffset` moved from x 26 to x -26, left of the camp).
- **The wreck** moved from x 24, z -10 to x 28, z -12 and turned to yaw 290 (`data/Meadow.luau`, `world1.json` landmarks and keepClear): the nose and its cracked dome face the camp, the furrow runs off east-south-east, its ground keeps off the camp apron and 6.8 studs from a path's centre line; a flat circle (x 31, z -13, r 13) levels the ground under it. Its smoke and sparks are effect rows (`WreckSmoke`, `WreckSparks` in `data/WorldFx`) at the note's emitter points; turning or moving the landmark means moving those two rows.

![World 2's camp: the rock kerb, the packed-snow apron, the heater lamp with its frozen-log seats](../../../media/studio/2026-10-21/ingame_world2_preview_v2.jpg)

## What each world has

| | World 1 Verdant | World 2 Frostbyte |
|---|---|---|
| Ground | rolling meadow, terraced edge ridge, the highlands plateau with ledges, the lookout hill (terraced, stairs, deck, lanterns), the mesa, the pond with a stepped bed and sand shore | drifted snowfield, terraced edge, the packed-snow plateau (strata cliffs, ledges), the aurora ridge with the Shrine in a cove at its foot |
| Water | the spring, the river over the highlands, the waterfall into the pond (the nook behind it), the stream across the meadow with two bridges, cascades and stepping stones | the frozen lake (cracked ice, two open holes, the isle), the hot spring by the heater camp, warm pools in the Geyser Field, the frozen stream and the frozen waterfall (the ice nook behind it) |
| Regions | the Cave: a stone ring with a gap facing the camp, a roof with four light holes, the crystal grotto at its back; the Starhollow Forest (below) | the Ice Cave (ice ring, roof with light holes, the crystal hall); the Geyser Field (warm rock, cones, the vent) |
| Props | 830 placed: copses, flower fields, rocks, boulders, bushes, logs, reeds, lily pads, fences, lanterns, signposts | 415: pines, snow bushes, ice rocks, spires, drifts, frozen logs, icicles off cliff edges, ice lanterns, the heater lamp |
| Rare spots | Lookout 2, WaterfallNook 2.5, CrystalGrotto 3, LilyPond 1.5, MoonPool 2.5, GlowcapGrove 3 | AuroraRidge 2, FrozenFallNook 2.5, CrystalHall 3, HotSpring 1.75, LakeIsle 2 |

The rare spots: `Config.RareSpotShare` (12 percent) of the Spawner's top-ups near a free spot land in it, one alien at a time, and roll the tier with luck times the spot's luck (rarer, never bigger, B45).

## The Starhollow Forest (B48)

World 1's Forest region (the same circle, the same spawn tables) rebuilt from the layout and mood of ZPLYSA3uR in our block cells and our names: a pale lavender path (`MoonPath`, left untinted by the night so it glows) from the meadow to the **Star Island** floating 44 studs over the far end, its halo arch lit and a glowing fall (a beam and a stream of glowing drops, client side) into a glow pool; a dense `MoonTree` and `MoonTreeB` canopy on `MoonGrass`; the **Moon Pool** (`GlowWater`, Neon, in a `MoonPoolRing`) under a light shaft with sparkles; the **Giant Glowcaps** grove (white, pink, blue, 13 to 19 studs to the cap, a light each) with `GlowcapSmall` at their feet and `PathLantern`s along the path; a glowing waterfall off a cliff into a stream, seen from the **Waterfall Bridge** (`ArchBridge`), with `SteppingStone`s; `GlowFern` and `MossStone`. The four sights are named in `WorldGen1.Sights` (`SIGHT_*` strings, area `AREA_STARHOLLOW`). **Moonlit at any hour**: `data/Lighting.BiomeAlways = { Forest = "Night" }` makes LightingDirector count Night while the player stands in the Forest (the Night row, World 1's refinement and the Forest row merge, the ground tint with them) and hold this client's sky at `Config.NightClockTime`, handing the server's clock back on the way out; WeatherFx's night layers (fireflies, light drips) and WorldFx's night places run there too.

![World 2 in block cells](../../../media/studio/2026-10-21/ingame_world2_preview.jpg)

## Atmosphere and effects

- `data/Lighting`: World 1 a clear blue sky over a pale warm horizon, warm light on the tops, softer shadows, more saturation, gentle bloom and sun rays; World 2 a cold blue sky over a pale haze, cool tops, exposure eased for the snow, saturation kept; World 2's night is the teal aurora night, never darker than the plain Night.
- `data/WorldFx` and `World/WorldFx` (client only): mist at the falls, sparkle on water, petals, fireflies, block butterflies by day, glints in the grottoes, light shafts in the caves, lake mist, steam, flurries, aurora ribbons by night. Only the 4 nearest places run (60 particles at most), heavy weathers pause them, Reduced Motion keeps only still beams. A Pollen layer joins World 1's weather layers.

## Budget (data/WorldKit, held by tests)

| | World 1 | World 2 | Budget |
|---|---|---|---|
| Ground parts (caps, bodies, water, falls, solids, base) | 4,251 | 3,669 | 4,400 |
| Texture objects once every tile id is real | 10,258 | 8,744 | 10,500 |
| Props placed | 851 | 434 | 1,000 |
| Their placeholder parts | 3,150 | 1,550 | 4,200 |
| PointLights | 55 | 40 | 72 |
| Effect places | 23 | 17 | 24 |

Streaming: neither project file sets `StreamingEnabled`; the ground is in chunk Models (Default), every prop an Atomic Model, the landmarks Persistent, so the place works either way. If the Mac measures the Textures as too heavy on a phone, the fallback is one `MaterialVariant` per tile (no Texture objects; the sides then wear the top tile).

## Open

- The Mac check (job 43 in [[Overnight]], TESTING "Generated worlds in block cells").
- The tile ids (B47's upload fills `data/BlockTiles` rows); then the Texture alignment on body sides (`OffsetStudsV`) wants a look.
- The night ground tint tweens every ground part (about 4,000) and does not reach Textures; to measure on a phone.
- The compass or a hint naming the sights reads `WorldGen1.Sights` (not wired yet); the camp signpost's arms carry no text yet (a label per arm from the `SIGHT_*` strings).
- The camp's placeholders are block-cell props since 2026-10-22 ([[Campfire]], [[CampCrate]], [[CampFlag]], [[SightPost]], the arms [[SignArmHigh]], [[SignArmMid]], [[SignArmLow]]; World 2's arms are their own names, [[IceSignArmHigh]], [[IceSignArmMid]], [[IceSignArmLow]], since each board carries its sight's name), with [[GrottoCrystal]]: no block placeholder is left. A mesh keeps its recipe's PointLight (`Services/Meadow`). The campfire still wants ember particles (World 1 has one effect place left).
- The Mac check of the camp and the wreck (job 48, TESTING "The camp and the crash site").

## Dressing a world to its board (2026-12-16)

1. Look at the board (`media/redesign-2026-12/design/concepts/preferred/`) and list its pieces; the brief (`media/redesign-2026-12/design/START_HERE.md`) wins over the board's text.
2. Write the pieces in `tools/blocky/worlds/pieces/w<N>.py` with the helpers of `shape.py` (box, turn, blade, arc). They become `data/WorldKit<Group>`. See them on a lawn: `blender -b --factory-startup -P tools/blocky/world_shot.py -- --world N --pieces all --out DIR`.
3. Shape the ground and place the pieces in `worlds/world<N>.json`; the hero view is what the player sees from the spawn, which looks along -Z over the ship pad.
4. Cameras are in `worlds/shots/w<N>.json`; render, put beside the board, fix the biggest difference, repeat.
5. `python3 -I tools/blocky/world_gen.py --report --worlds N` must print no PROBLEM line (budgets, every place reachable, no traps).
- A ground kind may borrow a neutral tile and tint it (`data/BlockTiles` Borrow): the kind's `color`, `sideColor` and `bodyColor` are then the colours seen. No upload needed.
- A waterfall sheet stands at a river's joint: put the joint on an even stud so the sheet covers the cliff's face.
- A recipe with an imported mesh (`data/ModelAssets` PropNames) is not counted in the parts budget.

## Skies, light and tints (2026-12-16)

- **Sky without an upload**: `World.SkyDome` draws `data/Skies` with handle adornments on one invisible part. They take no light and show at every graphics level. A far part or a SurfaceGui is culled at the low levels.
- An adornment with Transparency above 0 is drawn before the opaque ones and disappears behind them. Mix the colour with the sky behind it instead.
- Each adornment is one draw call. Keep the counts in `Skies.Build.Full` and `Light` (touch devices).
- **Bloom**: keep Intensity near 0.35 and Threshold near 1.6 in a world with many Neon blocks. Intensity 1 at a threshold under 1 washes the place white.
- **Lamps**: set an attachment's `CFrame` relative to its holder, not `WorldCFrame` before it has a parent. The second puts every lamp at the map centre.
- **Tints**: `Texture.Color3` values above 1 work, so a dark borrowed tile can be made pale.
- A world's pictures in Blender (`tools/blocky/worlds/shot.sh`) settle shape and layout. Light, sky and bloom have to be judged in Studio.
- **Neon colours** go through `Shared/NeonTone` (`data/NeonLook`): Neon lights a pale colour up to white, so the block is given a deeper, dimmer one and reads as its hex.
- **The ground is matte**: a part under a tile takes `BlockTiles.TexturedMaterial` (Plaster). SmoothPlastic mirrors every lamp as a white smear at night.
- **One grass picture, many greens**: a kind whose `top` is a Borrow key (VerdantGrass, HavenGrass) takes its own `color`. A kind that names the uploaded tile itself always shows the picture's colour, whatever its `color` says.
- A second body turned 45 degrees sticks out past the first one's front by a fifth: never put a door or a sign on the square face behind it.
- **Camp lanes**: the stations, their worker rows, the ship pad, the Peddler's spot and the view from the spawn stay empty. `CAMP_LANES` in `world_gen.py` holds them and `World.clear_camp()` drops any prop that lands there, so place camp dressing outside 24 studs or check that it survived.
- **Stone in a recipe is matte**: Slate, Rock, Basalt, Granite and Limestone become Plaster (`CLEAN`), because Roblox's own stone pictures clash with flat blocks.
- **Round shapes**: a cone of single square tiers reads as a pyramid. Three crossed slabs per tier (full by half, 0.8 by 0.8, half by full) read as round; let the slope steepen toward the top (`volcano_far` in `pieces/w4.py`).
- **A front that faces +Z is in shade** (the camp side of most set pieces). Cloth and signs there need a lit face to show their colour.
- **What the spawn sees**: the player's first view reaches about 60 studs. A set piece from the board belongs inside that, or the world scores low however much stands behind the hills.
- A prop's scale stays between 0.5 and 2 (Sky pieces 3); a test holds it.

### What made the worlds match (2026-12-16)

- Shade light decides the colours. Most faces seen from camp are in shade, so `Ambient` and `OutdoorAmbient` tint them. Keep the three channels within about 30 of each other, or pink turns mauve and violet stone turns blue.
- Put one or two cliffs of 16 to 20 studs within 60 studs of the spawn, with a fall. Relief only at the rim reads as a flat field.
- Sample the board's colours, then go a little darker: the game shows them brighter.
- A ground kind may be overridden in `pieces/wN.py`, which wins over `kit.json`. Change it there.
- A flat landmark (a star, a sign) must face the spawn; check its yaw from the spawn's side.
- Never edit `ModelAssets.luau` by hand: it is generated, and a textured mesh ignores its colour.
- Cliffs of 25 to 38 studs near camp read better than the 16 to 20 above, if the 30 studs around the spawn stay flat (a test holds that).
- Measure light instead of guessing: compare the median brightness of the board's hero picture with a capture. Both Verdant and Frostbyte were about 0.1 too bright.
- A ground kind whose tile keeps its own colour ignores the kind's colour. Give it a borrowed tile in `BlockTiles` (VerdantPath, FrostShade).
- Big glowing shapes need paler colours than small ones; a deep violet at 16 studs reads as a neon sign.
- Props with an uploaded mesh do not count in the parts budget. Fine-grained paint costs ground parts: raise `noiseScale` to save some.

### Rounds 11 to 13 of the board scores (2026-12-18 to 2026-12-19)

- Big land shapes raise scores; extra props do not. Terraces round the camp moved Starhaven from 7.5 to 8, where a crag pass and more props had not moved any world.
- A terrace whose top and walls are the same kind (grass on grass) does not read as a step. Give its walls a stone kind (`ledgeKind`).
- The camp's `flat` circle cuts terrain placed after it inside its radius, so put terraces outside it or before it in the feature list.
- The `crag` feature breaks a plain cliff face into ledges, overhangs and boulders. It helps close up; reviewers did not notice it from the two review cameras.
- Every solid costs 6 textures. Wobbly plateau edges add many solids, so set `wobble` to 0 when textures are near the 12800 budget.
- HavenBlossom costs 46 parts against HavenTree's 22. Swap trees for blossom only on the rim, where few trees stand.
- Starhaven's hangar pads are placed by the server at a fixed height (`Meadow.luau`), so do not raise the hangar floor.
- White steam does not show against snow. Frostbyte's `Steam` is now denser, taller and faintly blue, with rate times lifetime held at `PerEmitterMax`.
- Place the things a board shows in front of the two review cameras (spawn: (0,12,22) looking at -z; above: (16,40,56) looking at (-4,10,-40)). Geysers and terraces behind them scored nothing. Related: [[Map-Dressing]].
- After round 14 (2026-12-19): rebuilding four worlds' land and sky in view moved one world by half a point. Reviewers now name density and depth the board paints (dense canopies, deep drops, crowded skylines), which the part and texture budgets (placeholderParts 4900, textures 12800) do not leave room for. Further gains likely need a budget decision measured on a real phone, not more rearranging.

### Round 15: per-world budgets and module size (2026-12-19)

- **Per-world caps**: a world json may carry `budgets` (any of the kit's keys); `world_budgets(desc, kit)` in `world_gen.py` lays it over `kit.json` budgets and `check_world` uses the result. Verdant carries a trial raise of about 30% (groundParts 6900, textures 16600, placeholderParts 6400, scatter 1430). It stays only if the owner's real-phone frame-rate check passes; deleting the key undoes it. In Studio the trial took Verdant from 233 to 250 draw calls at spawn and 292 to 303 from above.
- **Module size**: the bigger Verdant pushed `WorldGen1.luau` to 184,729 characters, past the 180,000 lint (Studio refuses a Source of 200,000; see [[Blocky-Style]]). `flat_rows` now writes number rows without a space after the commas, which took it to 139,677 with no data change. If a world grows past that, split its rows over two modules the way `emit_kit` splits the kit.
- Worker renders (`shot.sh`) show lava as dull orange; in Studio the lava kind glows. Judge lava in Studio captures.

### Round 16: the piece method for worlds (2026-12-19)
- Worlds now use the alien method: one builder per hero piece (`tools/blocky/worlds/pieces/wN_<piece>.py`, which overrides the same recipe name in `wN.py`; `load_kit` loads `wN.py`, then the `wN_*.py` files in name order), then three blind checkers (colour, shape, size) on a pair image (board crop | render), then a composition pass per world.
- Render a single piece with `world_shot.py --world N --pieces <Recipe> --yaw D`. It frames that piece, lights it with **neutral light on grey ground** (`--worldlight` keeps the world's sky), and stands a **tan 5-stud player figure** beside it. Under Emberfall's magenta sky, blue-grey stone rendered plum and the colour checker blamed the recipes. Without a figure, the size checkers contradicted each other from round to round ("make the habitat 2x bigger", then "it is 2.5x too big").
- **Run one Blender render at a time.** Four renders started at once produced wrong images: the old builds, a green lawn and the world's light.
- **Checker noise:** after about two rounds, single-crop scores move about ±1 and fixes start to contradict each other (volcano: "widen and flatten", then "raise and narrow"). Pass on only fixes that two or more checkers agree on, and colour fixes only when two rounds agree. The boards are lit by coloured skies, so judge final colour in Studio under the world's own light. Then move to composition and the blind whole-world review, which is the score that counts.
- Hero piece scores went from 3–5 (round 15 diagnosis) to about 6–8 after two or three rounds.

### Round 17: terrain colour and the camp-cut check (2026-12-19)
- **Camp cut is a PROBLEM now**: `clear_camp` removes any prop inside the camp lanes, and it used to do so silently (Starhaven's hangar was missing from every build). `f_prop` records hand placements in `world.placed`, and `check_world` reports each one the camp step removed: "camp: placed X at (x, z) enters the camp and was taken out; move it in the JSON".
- **Tint × tile**: in Studio a ground kind's screen colour is about the tile texture's mean colour times its tint / 255, scaled by the light (Verdant at 15:00: 0.76, 0.81, 1.04 per channel). VerdantRock's tile is periwinkle (131,130,197), so a violet tint doubles the violet: 6A5686 gave about (58,50,123), the "purple pyramid" every reviewer named. Pick a tint by measuring the board's surface colour (PIL median) and dividing by the tile mean. Blender's piece renders draw the flat tint without the tile, so judge ground colour only in Studio.
- **`hang` takes `scale`** (props are capped at 2.0 by the tests): far walls need drapes at scale 2 to read from the spawn.
- Round 16 blind scores (middle of three, worlds 0 to 7): 8, 6.5, 7.5, 8, 7.5, 7, 7, 7.5. After the piece method the reviewers stopped faulting pieces and named flat monotone walls and floors in every world, so round 17 is terrain, one worker per world ([[2026-12-19]]).
- Round 17 scores (terrain pass): 7.5, 6.5, 7, 7.5, 7, 7, 6.5, 7. From round 9 to round 17 the blind middle score has stayed between 6.5 and 8 for every world, whatever the method, with moves of about ±0.5: treat a half-point move as noise. Captures need the display awake (`caffeinate -d -u`); a sleeping display makes screen_capture time out.
