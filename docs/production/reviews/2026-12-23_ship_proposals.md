# Ship art: audit and three proposals (Round 12, Priority 5)

2026-12-23. Art worker, read-only on `src/`. **Every image named here is a Blender render (Cycles, CPU) of a proposal built by `tools/ships/`. None is a Studio or in-game capture; nothing was imported, uploaded or replaced.** The only game captures referred to are the Round 11 launch frames in `r11_media/`.

- Plates: `docs/production/reviews/r12_media/ships/` (14 JPEGs, each under 200 KB).
- Sources: `tools/ships/specs.py` (the three ships as named primitives in Roblox studs, plus the contract check; no Blender needed), `tools/ships/build_ships.py` (Blender 5.2, `blender -b -P tools/ships/build_ships.py -- --only all`), `tools/ships/compose.py` (Pillow, lays out the plates).
- Editable geometry: `media/ships-r12/Verdant.blend`, `Frostbyte.blend`, `NeonNexus.blend` (about 130 KB each; one object per named primitive, one empty per module, bevels kept as live modifiers), `media/ships-r12/counts.json`, raw tiles in `media/ships-r12/tiles/`. Nothing is committed.

![Overview](r12_media/ships/all_overview.jpg)

## 1. Audit of the current ship

What the game builds (`src/client/World/CampRenderer.luau` `buildShip`, numbers from `src/shared/data/Camp.luau`):

| Piece | Instance | Shape and size (studs) | Offset from the slab's top |
|---|---|---|---|
| Landing slab | `ShipBase` | Block 12 x 0.5 x 20, `5B6472` | (it is the origin) |
| Module 1 (Hull Frame / Heat Shield / Circuit Hull) | Part named by module id | Block 10 x 4 x 16 | 0, 2, 0 |
| Module 2 (Thrusters / Ice Drill / Plasma Thrusters) | same | Block 8 x 3 x 3 | 0, 1.5, 9.5 |
| Module 3 (Life Pod / Cryo Pod / Holo Pod) | same | Ball 6 x 5 x 6 | 0, 6.5, -2 |
| Module 4 (Nav / Beacon / Link Array) | same | Cylinder 3 long, 1 across, lying along X | 0, 10.5, -5 |
| Module 5 (Engine Core / Frost Engine / Nexus Engine) | same | Ball 4 | 0, 2.5, 4.5 |

- All three worlds share these five slots; only the colour changes (the Worlds 2 and 3 rows were added in R8 so that a repair showed anything at all). The ship of World 3 is the ship of World 1 in navy.
- A module is one `Part`. Unbuilt it is a ghost (`Transparency` 0.8), the one in progress pulses to 0.5, a finished one is solid and pops from 1.3 times its size (`snapIn` tweens `Size`). `OnModuleSnap` listeners get `(moduleId, part)`.
- Where a `ShipHull` prop was imported (`Camp.Props.ship`, a 12 x 20 x 1.25 landing deck, 228 triangles), it is parented under the slab and the slab turns invisible. The deck is 0.75 studs taller than the slab, so the module blocks stand sunk into it.
- Launch (`CampRenderer.LiftShip`, called by `LaunchSequence`): every ship part (the slab, the slab's descendants, each module part) is tweened 80 studs straight up over 4 s, Quad In, from remembered rest CFrames; `ResetShip` puts them back. The camera stands 40 studs to the side, 16 up, and climbs 0.4 of the rise (`Config.LaunchCamera*`). `ShipFocus` is the slab's position.
- Hangar (`HangarRenderer`): the trophy is `Camp.Props.ship` at `Home.HangarScale` (or a hull-sized grey block), with a ball for the pilot on top. Every world's trophy is the same object.

What is wrong with it, as a designer:

1. **The most expensive part is invisible.** The Engine Core (600,000 Scrap, 4 h) is a 4-stud ball centred inside the 4-stud-tall hull block: half a stud of it shows above the deck. The last, biggest purchase of each world changes almost nothing on screen.
2. **The array floats.** The cylinder sits at y 10.5 while the pod's top is at y 9: it hangs in the air 1.5 studs above nothing (visible in `r11_media/06`).
3. **The landing pad takes off.** The slab (and the imported deck) rises with the ship, so the launch shot is a box on a tray.
4. **Three worlds, one silhouette.** Arriving on Frostbyte or Neon Nexus, the player rebuilds the same box and ball. The names promise an Ice Drill and a Holo Pod; the screen shows a block and a ball.
5. **The flag floats.** `WardrobeFx.applyFlag` stands the pole at the slab's X and Z at the height of the highest part; the highest part is the array, 5 studs forward of that point.
6. **Paint reaches the pad.** `applyPaint` tints every part under the slab (the imported landing deck) as well as the body, so a paint job colours the tray.
7. No stage has a face, a light or anything that moves; nothing on the ship says "cute" in a game whose creatures all do.

## 2. Compatibility contract: what a replacement ship must expose

Read from `src/client/World/WardrobeFx.luau` and `src/shared/data/Wardrobe.luau`. "Body" is WardrobeFx's own term: the built module with the largest `Size` volume.

| Cosmetic | How it attaches today | What the new ship must give it |
|---|---|---|
| Paint (8) | `Color` of the body and of every part under the slab leans 55% to the paint; the base colour is kept in an attribute | One hull part per ship whose `Color` is the paint zone: untextured or grey-textured, a single colour slot. Trim, glass and lights are other parts. The paint part must be the largest module part by `Size` |
| Decal (6) | A 7 x 7 emblem of small parts on both X sides of the body, centred at -0.22 of its depth and half its height, at most 0.8 of its height, 0.1 off the face | The paint part's bounding box must be the hull's widest X, with a flat vertical side there. `specs.py` computes the rectangle and reports anything standing in it |
| WindowLight (1) | Three 1.1-stud panes on both X sides at +0.24 of the depth, 0.62 of the height, plus a PointLight; any part with "window" in its name is tinted | The same flat side, further aft; no module may stand in front of it |
| Flag (8) | Pole at the slab's X, Z, on the highest point of the ship | The tallest part on the centre line near z = 0 (the mast), so the pole stands on something |
| Trail (8) | Two attachments on the slab's underside, 6 to 10.8 studs apart on X; sparks from the underside centre | The slab stays as the (invisible) anchor and lifts with the ship; the engine's nozzle is on the belly at the centre, so the ribbon leaves the engine |
| Fanfare (5) | An attachment on the slab's top centre, burst 2 studs toward the camera | Nothing new; the slab |
| Pose (4) | Everything under the slab and every module part turns about the slab's top centre | Pivot at the slab's top centre; nothing that would clip the ground at 3 degrees of sway (all three clear it) |

Structure and budget:

- **Pivot and envelope**: origin at the slab's top centre, +Y up, nose to -Z. Body footprint within the 12 x 20 slab; total height under 14 studs (the launch camera frames 16 studs above the slab). Wings, pods and the drill may overhang the slab.
- **Names**: one Model or part per module, named by module id (`HullFrame`, `IceDrill`, `LinkArray`...), because `OnModuleSnap`, the ghost logic and `SetShipParts` key on it.
- **Budget**: under 6,000 triangles and 60 or so pieces a ship; the proposals use 872 to 1,716 triangles. One ship is on screen per player camp.
- **Collision**: the hull's box only (as today); everything else `CanCollide` false.

Renderer changes a mesh ship needs (none made; `src/` was read only). Small, all in `CampRenderer` and data:

1. A module may be a Model of several parts: ghost, pulse and solid must set `Transparency` on its descendants; `snapIn` must scale the Model (`ScaleTo`) instead of tweening one part's `Size`; `shipParts()` must lift descendants.
2. `Camp.Modules` rows gain a prop name per module per world, falling back to today's primitives where no prop exists.
3. The landing pad should stay on the ground: lift the slab invisible (it carries the trail and fanfare) and leave the deck. Paint should skip the deck.
4. `HangarRenderer` should place the world's own finished ship instead of one shared hull.
5. Optional, data only: per-ship `EmblemAlong` / `WindowAlong` overrides would free the hull from the flat-sided box. Without them every hull must keep a flat panel about 12 studs long, which is the main thing holding the silhouettes back (see section 4).

`python3 tools/ships/specs.py` re-runs the check. Result for all three: no module stands in the emblem or window zones; emblem overhang of the flat panel 0; window overhang 0.31 studs (Verdant, Neon Nexus: the last pane's edge meets the tail bevel) and 0 (Frostbyte).

## 3. The proposals

Common rules: a chunky bevelled body (one 0.45 bevel on the big masses, 0.12 to 0.4 on mid masses), eight-sided prisms instead of round cylinders, plain detail blocks, block cells in value only on the 0.25-stud world cell ([[Blocky-Style]] C2), one hero block per ship, one glow accent per module. Each world's pod is a different solid (dome, capsule, pyramid) and each array is the ship's tallest, most recognisable part.

### Verdant: the Sprout Hopper (World 1)

![Stages](r12_media/ships/verdant_a_stages.jpg)
![Views](r12_media/ships/verdant_b_views.jpg)

Idea: a friendly cream garden beetle with headlight eyes, leaf wings and a sprout for an antenna. First ship, so the simplest read.

1. **Hull Frame**: the cream body with a soft snout, two headlight eyes, green deck stripes and a leaf tail fin.
2. **Thrusters**: two leaf wings low on the rear flanks with an orange pod on each tip.
3. **Life Pod**: a stepped glass dome on the fore deck.
4. **Nav Array**: a mast amidships with a gold dish and a two-leaf sprout with a glowing bead (the hero).
5. **Engine Core**: a magenta stepped core on the aft deck, a stern vent and the belly nozzle.

Counts: **43 primitives, 1,332 triangles** (by module 1 to 5: 14, 10, 5, 7, 7 primitives; 296, 440, 252, 100, 244 triangles). Overall 18.1 x 12.2 x 19.4 studs (wide x tall x long).

### Frostbyte: the Icebreaker (World 2)

![Stages](r12_media/ships/frostbyte_a_stages.jpg)
![Views](r12_media/ships/frostbyte_b_views.jpg)

Idea: a polar sled with a screw drill for a nose and a lighthouse for a mast. Longest of the three; reads as "it bores through ice".

1. **Heat Shield**: the ice-white body on two navy runners, a leaning bow shield with two amber lamps, three overlapping roof plates.
2. **Ice Drill**: a four-step screw on the nose in two blues (the hero).
3. **Cryo Pod**: a horizontal frost-glass capsule in a cradle.
4. **Beacon Array**: a white mast with yards and an amber lantern, the world's one warm light.
5. **Frost Engine**: a turbine drum on the stern with a blue glow, a tail fin, the belly vent.

Counts: **38 primitives, 872 triangles** (by module 1 to 5: 11, 5, 6, 9, 7 primitives; 196, 204, 184, 108, 180 triangles). Overall 8.4 x 13.7 x 24.2 studs (wide x tall x long).

### Neon Nexus: the Halo Skiff (World 3)

![Stages](r12_media/ships/neonnexus_a_stages.jpg)
![Views](r12_media/ships/neonnexus_b_views.jpg)

Idea: a low dark hover-skiff, four pods at the corners like a drone, a gold gyro halo above. It hovers a quarter stud off the pad.

1. **Circuit Hull**: the navy skiff with chamfered ends, four hover pads, cyan traces on the deck, a visor light.
2. **Plasma Thrusters**: four upright pods on arms with pink rings and jets.
3. **Holo Pod**: a stepped cyan hologram pyramid over an emitter.
4. **Link Array**: two crossed gold rings on a mast with a glowing node (the hero).
5. **Nexus Engine**: a violet orb in a housing, twin fins, a stern vent, the belly emitter.

Counts: **67 primitives, 1,716 triangles** (by module 1 to 5: 20, 16, 5, 16, 10 primitives; 464, 640, 204, 192, 216 triangles). Overall 16.3 x 10.9 x 19.1 studs (wide x tall x long). At 67 primitives it is over the 60 aimed for; the triangle count is well inside the budget.

The sixth World 3 objective, "Light Up Neon Nexus", needs no ship part. Suggested ship echo: the deck traces and the visor are dark until the city is lit, then switch on (a material change on the hull's `Glow` slot), so the milestone is visible on the ship as well as in the city.

### Comparisons

![Silhouettes](r12_media/ships/all_c_silhouettes.jpg)

- Against today's ship, same camera, light and scale: `verdant_d_vs_current.jpg`, `frostbyte_d_vs_current.jpg`, `neonnexus_d_vs_current.jpg`. The "today" model is rebuilt to scale from `data/Camp.Modules` (the Ball is drawn at its smallest side, 5 studs, which is how Roblox draws a non-uniform Ball; if Studio shows otherwise the pod is 6).
- Paint: `verdant_e_paints.jpg`, `frostbyte_e_paints.jpg`, `neonnexus_e_paints.jpg` apply PaintSky, PaintSunset and PaintBerry with the `applyPaint` rule (base colour leaning 55% to the paint) to the hull zone only.

![Paint](r12_media/ships/verdant_e_paints.jpg)

Not rendered: decal, window, flag, trail, fanfare and pose. Their fit is checked numerically (section 2), not shown; that needs Studio.

## 4. What is weak in these proposals

Ranking, best first: **Frostbyte, Neon Nexus, Verdant.**

- **Frostbyte** has the clearest single idea (the drill) and the best side silhouette at 48 px. Weak: the body is a plain white brick between the drill and the drum, and the stern is heavy. The drill overhangs the slab by 4 studs, which needs a look at the camp's clearances.
- **Neon Nexus** has the most distinct outline from three-quarter and above (the four pods) and the gyro halo reads from both sides. Weak: it is the most pieces (67) for the least height; the dark hull against a night city will depend entirely on its neon; paint on a dark base gives muted colours (PaintSunset comes out brown), which is today's behaviour too, but a lighter base hull (`3A4468`) would be kinder to buyers of paint; the emblem is only 2.6 studs tall on a 3.2-stud hull.
- **Verdant** is the weakest. It is cute (the eyes carry it) but the outline is a loaf with things on top: at 48 px it is a lump with a twig. Stage 1 and stage 2 are too plain for the first two rewards of the game. It wants a rounder body and a bigger nose, which the flat-panel rule fights.
- **All three**: the flat 12-stud side panel that decals and windows need makes every hull a box. If the owner accepts per-ship emblem and window positions (change 5), a second pass could shape the hulls properly. The proposals are also toy-like rather than "polished": no cell texture pass with borders and grout (C3), no faces of panel seams, flat glass. Stages 1 and 2 are less exciting than stages 3 to 5 in every ship; the early stages are where a new player decides whether building is fun.
- **Not tested**: anything in Roblox. Colours, glow and scale under the game's lighting, the ghost and snap look on multi-part modules, and the launch shot are all unverified.
- One improvement pass was made after the first renders (camera moved closer; Verdant's cage removed and its sprout enlarged; Frostbyte's mast and lantern thickened and its camera aimed forward so the drill is not cropped; Neon's single ring, a blade from three-quarter, became two crossed rings). No further iterations.

## 5. Bringing a ship into Roblox

| Route | Upload | Pieces | Notes |
|---|---|---|---|
| A. MeshParts through the existing prop pipeline (`tools/blocky/export_models.py --props`, one MeshPart per colour slot per module) | **Yes: needs the owner's approval** (`tools/upload_assets.py` is gated) | 5 module Models, 2 to 4 MeshParts each; 1,332 / 872 / 1,716 triangles | Keeps bevels and the cell atlas. The specs would be rewritten as prop notes (boxes, wedges, `cone6`); the eight-sided prisms and tapered boxes need either a pipeline extension or a GLB export from the `.blend` files |
| B. Part-built from data, no upload | No | about 55 / 45 / 75 Parts | Feasible now: the specs are already boxes and prisms in studs, the same shape as `Camp.TinkerLook`. Boxes become Parts, prisms become Cylinders (round, not eight-sided), each tapered box becomes a Part plus WedgeParts or loses its taper. Loses the bevels, so it reads harder and more "default Roblox"; keeps silhouette, colour, neon and stages. Anchored client-side parts, no physics cost |
| C. B now, A later | Later | | Recommended: B proves stages, cosmetics and the launch shot in Studio with no approval needed; A replaces the look once a design is chosen |

Decisions for the owner: (1) which of the three directions to take forward, or a second pass with freer hulls (change 5); (2) approval to upload meshes when route A is reached; (3) whether the landing pad stays on the ground at launch.
