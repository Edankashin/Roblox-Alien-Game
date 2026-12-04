# Catch an Alien: the creature pack (for design feedback)

A Roblox collection game. The player crash-lands on a planet, finds cute aliens in the wild, catches them with a timing-bar minigame, and the aliens work at camp to build a ship that flies to the next themed world. One currency (Scrap). World 1 is Verdant (meadow, forest, cave); World 2 is Frostbyte (snowfield, ice cave, geyser field).

This pack holds all **35 aliens**: the 3D models, the design spec of each, the renders, and the game data that says where and how each one lives in the game.

## What we want feedback on

1. **Look**: does each alien read as cute, clear and distinct from the others at Roblox size (2 to 3.5 studs, the player is 5)? Which designs are weakest?
2. **Rarity ladder**: do the rarer aliens look more special (detail, eyes, light, effects), without looking fiercer or bigger?
3. **Style consistency**: do all 35 look like one game (the block-cell style below)?
4. **Roster and placement**: names, concepts, which biome and time each appears in, jobs, and whether the World 1 and World 2 rosters feel balanced and varied.
5. **Build quality**: polygon counts, rig parts, textures and anything that would cause trouble in Roblox.

## The style rules (decided by the designer)

- **Blocky, built of block cells**: every surface is small square cells (0.125 stud each), each cell a slightly different shade of its colour, darker at block edges, with a material motif (moss, stone, metal, crystal, fur). The same cells dress the world and the UI.
- **Rarity is never height.** Every alien is 2 to 3.5 studs; a species' height is its character (a squat toad, a tall stag).
- **Rarity climbs by detail**: more blocks, trim and layered parts; eyes from a 28-design library (Commons simple, Legendary and up unique); idle animation with a blink for all, more clips and a signature flourish from Rare up; effects that grow by tier (Cosmic and Secret unmistakable).
- **Cuter or cooler, never fiercer.** Goofy eyes and an open mouth are kept.
- Rarity colours: Common grey, Uncommon green, Rare blue, Epic purple, Legendary gold, Cosmic pink, Secret dark.

## The roster

| Name | Id | World | Tier | Concept | Where and when | Camp jobs | Height (studs) | Blocks | Signature feature |
|---|---|---|---|---|---|---|---|---|---|
| Moop | `Mossbop` | 1 | Common | moss ball, eyes | Meadow, any time | Gather L1 | 2.87 | 12 | LeafR |
| Pebblet | `Pebblet` | 1 | Common | pebble with legs | Cave, any time | Gather L1 | 2.75 | 12 | Cairn |
| Glim | `Glimmo` | 1 | Common | jelly firefly | Forest, any time | Spark L1 | 2.5 | 10 | Bulb |
| Twiglo | `Twiglet` | 1 | Common | stick bug, leaf hat | Forest, any time | Gather L1 | 2.49 | 12 | Hat |
| Dandel | `Puffpuff` | 1 | Common | dandelion puff, face | Meadow, any time | Build L1 | 2.5 | 12 | Parachute |
| Snibble | `Snailbyte` | 1 | Uncommon | snail, metal shell | Cave, any time | Gather L2 | 2.75 | 20 | Shell |
| Buzzik | `Buzzlebee` | 1 | Uncommon | bee, tiny backpack | Meadow, daytime | Gather L2 | 2.58 | 19 | Backpack |
| Lantrin | `Lanternewt` | 1 | Uncommon | newt, glowing tail | Forest, night | Spark L2 | 2.75 | 19 | Lamp |
| Boulden | `Rocklobber` | 1 | Rare | crab, boulder claws | Cave, any time | Gather L3 | 3.12 | 109 | Claw |
| Zirrit | `Zapfinch` | 1 | Rare | bird, antenna crest | Forest, any time | Spark L3 | 3.46 | 85 | Crest |
| Vixa | `Sparkfox` | 1 | Rare | fox, glowing paintbrush tail | Meadow, any time | Build L3 | 3.1 | 84 | Brush |
| Voltus | `Thunderhog` | 1 | Epic | hedgehog, lightning quills | Meadow, rain | Spark L3, Build L3 | 3.45 | 120 | Crest |
| Iridia | `Gloomoth` | 1 | Epic | moth, crystal wings | Cave, night | Gather L3, Spark L4 | 3.46 | 120 | ForeWing |
| Gaira | `Gaiabloom` | 1 | Legendary | stag, tree antlers, flowers bloom where it steps | Meadow, quest reward (Field Notes chain) | Gather L5, Build L5, Spark L5 | 3.5 | 245 | Antler |
| Raddis | `Radish` | 1 | Cosmic | radiant radish, sun disk; echo of Ra | Meadow, meteor shower only | Gather L5, Build L5, Spark L5 | 3.5 | 184 | Sun0 |
| Syrinx | `Panpipe` | 1 | Secret | goat, reed pipes | Meadow, quest reward (Field Notes chain) | Gather L5, Build L5, Spark L5 | 3.5 | 213 | Pipe |
| Wispkin | `Wisplet` | 1 | Rare | will-o'-the-wisp, a floating lantern flame with a shy face | Forest, night | Spark L3 | 3.49 | 71 | Bail |
| Grin | `Spookum` | 1 | Epic | round ghost, pumpkin grin, drifts an inch off the ground | Cave, night | Gather L3, Spark L4 | 3.46 | 130 | Stem |
| Cosmoo | `Nebulyn` | 1 | Legendary | a small nebula cloud with two bright eyes and a trailing tail of stars | Meadow, quest reward (Field Notes chain) | Build L4, Spark L5 | 3.5 | 165 | Tail |
| Mitt | `Flufflet` | 2 | Common | snowball, knitted scarf, mitten ears | Snowfield, any time | Gather L1 | 2.5 | 12 | Scarf |
| Flurra | `Snowbun` | 2 | Common | snow bunny, snowball tail that keeps growing | Snowfield, any time | Build L1 | 2.47 | 11 | Ball |
| Pengoo | `Pengoo` | 2 | Uncommon | round penguin, tiny backpack, belly-slides everywhere | Snowfield, daytime | Gather L2 | 3.11 | 20 | Backpack |
| Blinkar | `Reindazzle` | 2 | Rare | reindeer, icicle antlers, nose blinks | Snowfield, any time | Spark L3 | 3.42 | 65 | Beam |
| Dreep | `Drippo` | 2 | Common | icicle drop, stubby legs, drips when nervous | IceCave, any time | Gather L1 | 2.5 | 10 | Tip |
| Digling | `Chipmole` | 2 | Common | mole, ice-pick claws, chips the floor | IceCave, any time | Build L1 | 2.38 | 12 | Pick |
| Eekle | `Flapsicle` | 2 | Uncommon | bat, icicle wings, hangs upside down from nothing | IceCave, night | Spark L2 | 2.88 | 19 | IceWing |
| Floe | `Shellberg` | 2 | Rare | tortoise, iceberg shell, nine-tenths hidden | IceCave, any time | Gather L3 | 3 | 73 | Peak |
| Aurelyx | `Shimmerlynx` | 2 | Epic | lynx, glowing aurora crest, purrs in colours | IceCave, night | Gather L3, Spark L4 | 3.42 | 105 | AuroraC |
| Kettlet | `Kettlepuff` | 2 | Common | kettle, steam puff ring, whistles when excited | GeyserField, any time | Spark L1 | 2.5 | 12 | Spout |
| Soakum | `Toastoad` | 2 | Uncommon | toad, pebble backpack, soaks till it wrinkles | GeyserField, any time | Gather L2 | 2.75 | 20 | PebblePack |
| Sizz | `Emberchin` | 2 | Uncommon | sea urchin, ember quills, hops between pools | GeyserField, any time | Spark L2 | 2.75 | 18 | EmberQuill |
| Snorzo | `Capybubble` | 2 | Rare | capybara, tangerine hat, snores bubbles | GeyserField, any time | Build L3 | 3.25 | 71 | Tangerine |
| Sabrek | `Frostfang` | 2 | Epic | sabre-tooth cub, icicle fangs, quill ruff, sneezes snowflakes | Snowfield, blizzard | Build L4, Spark L3 | 3.4 | 142 | Fang |
| Skadra | `Skaddle` | 2 | Legendary | snow owl, tiny skis, frosty crest; echo of Skadi | Snowfield, quest reward (Field Notes chain) | Gather L5, Build L5, Spark L5 | 3.43 | 207 | CrestC |
| Fenrir | `Fenripup` | 2 | Cosmic | puppy, glowing moon on its forehead; echo of Fenrir | Snowfield, meteor shower only | Gather L5, Build L5, Spark L5 | 3.5 | 210 | Crescent1 |
Wispkin, Grin and Cosmoo are limited Haunted Nebula event aliens. Every field, plus the catch numbers per tier and each alien's effects line, is in `roster.csv`.

## How an alien lives in the game

- **Spawning** (`game-data/Spawns.luau`, `Tiers.luau`): the server picks a tier by its spawn share (Common 50, Uncommon 27, Rare 15, Epic 6, Legendary 1.5; Cosmic only during a Meteor Shower; Legendary and Secret come from quests), then a species of that tier available in the biome under the current condition (any time, day, night, rain or blizzard). About 9 wild aliens per player, none within 30 studs.
- **Catching** (`Tiers.luau`): a ticker runs across a bar with a Good zone and a smaller Perfect zone; tap inside. Rarer tiers have smaller zones, a faster ticker, a lower catch chance and up to three rounds (Legendary and up).
- **The reveal** (`Reveal.luau`): a caught alien gets a reveal moment sized to its tier.
- **Camp jobs** (`Jobs.luau`): each alien has one to three jobs (Gather makes Scrap, Build and Spark assemble ship parts) at a level; it is auto-assigned to its best station. Rarer aliens work faster.
- **Other**: duplicates fuse to level up (`Fusion.luau`, `Growth.luau`); some are rideable (`Mounts.luau`); one can follow you (`Companions.luau`); idle rigs and effects in `Rigs.luau` and `Effects.luau`.

## The files

- `models/<Id>/`: `<Id>.glb` and `<Id>.fbx` (same model; 1 unit = 1 stud, origin at the bottom centre, Y up, facing -Z), `<Id>_atlas.png` (the cell texture), `<Id>_face.png` (the eye sheet: open, half, closed), `<Id>_grey.png`, `<Id>.png` (a preview), `materials.json`, and `notes.md` (blocks, triangles, rig parts and pivots, eyes).
- `renders/<Id>/`: the design sheet (`_sheet`), a three-quarter render plain and with cells (`_tq`, `_tq_cells`), front, side and back (`_views`), the idle pose and, for some, the effects.
- `specs/<Id>.md`: the design spec for each alien (palette, parts table, eyes, effects, review status).
- `game-data/`: the game's data tables in Luau (species, tiers, spawns, rigs, effects, sizes, jobs, worlds and more).
- `design/`: the style rules (`Blocky-Style.md`), the pipeline, the roster redesign, names, effects, the hero aliens, and the full game design (`GAME_DESIGN.md`).
- `roster.csv`: one row per alien with every number.

Models are made in Blender from the specs with a script, and the designer approved this set for the game.
