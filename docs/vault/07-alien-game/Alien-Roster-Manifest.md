---
tags: [alien-game, models]
up: "[[Alien-Game]]"
---
# Alien Roster Manifest

One row per roster entry for the v4 production package (`media/alien-production-v4/`, installed 2026-12-03, verify PASS 614 files). Lifecycle: SOURCE_AUDITED, MODEL_STAGED, MESH_RENDER_VERIFIED, RIG_VERIFIED, MOTION_PREVIEWED, FX_AUDIO_PREVIEWED, INTEGRATION_TESTED, PERFORMANCE_TESTED, OWNER_APPROVED, SHIPPED; or BLOCKED / REJECTED with a reason. Method and history: [[Alien-Game]], [[Decisions]], daily notes in `08-log`.

**Crosswalk.** The live registry `src/shared/data/Species.luau` has 35 ids; all 35 match the package's `existing_species_id` column one to one, none missing either way. Bob and the ten expansion concepts have no live id, world or job and stay unassigned. The "47" reported earlier was 46 entries plus the standalone approved Zapfinch picture (`Zapfinch-approved` in `tools/voxel/gen/hero_crops.json`), which is a second picture of Zapfinch, not a species.

**Reference gap.** 13 originals are full size (1254 px or 1536 x 1024); 33 originals are contact-sheet crops about 300 px wide. Every entry now has a generated candidate board (1448 x 1086 or larger) with front, side, back views and parts, but each is marked CANDIDATE_REVIEW_REQUIRED: a secondary guide until Ethan approves it against the original.

| Live id | Name | Tier | World | Original px | Board px | State |
|---|---|---|---|---|---|---|
| Mossbop | Moop | Common | 1 | 307x232 | 1448x1086 | MODEL_STAGED (`media/models-v2/Moop/round1`); board approved as target (B71) |
| Pebblet | Clod | Common | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Pebblet/`); board check: MATCH, no pedestal (B72) |
| Glimmo | Gloop | Common | 1 | 306x232 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Glimmo/`); board check: MATCH, drop the added smile (B72) |
| Twiglet | Sticks | Common | 1 | 307x232 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Twiglet/board1`); board check: MATCH, thinner antennae and legs as original (B72) |
| Puffpuff | Pip | Common | 1 | 306x232 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Puffpuff/`); board check: MATCH (B72) |
| Snailbyte | Gus | Uncommon | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Snailbyte/`); board approved as target (B71) |
| Buzzlebee | Bix | Uncommon | 1 | 310x232 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Buzzlebee/`); board check: MATCH, add the original's antennae (B72) |
| Lanternewt | Lumi | Uncommon | 1 | 307x211 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Lanternewt/`); board check: MATCH, smaller lantern, no extra glow nodes (B72) |
| Rocklobber | Boris | Rare | 1 | 306x211 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Rocklobber/`); board check: MATCH (B72) |
| Zapfinch | Zapfinch | Rare | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (not matching from side/back; `media/models-v2/Zapfinch/round14`); board approved as target (B71) |
| Sparkfox | Vixa | Rare | 1 | 1254x1254 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Sparkfox/board1`); target is the candidate board (B75, Ethan) |
| Thunderhog | Ruckus | Epic | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (generator build, not the sheet; `media/models-v2/Thunderhog/round4`); board approved as target (B71) |
| Gloomoth | Iris | Epic | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Gloomoth/board1`); board check: MATCH, no pedestal (B72) |
| Gaiabloom | Alora | Legendary | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED; board approved as target (B71) |
| Radish | Ra | Cosmic | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Radish/board1`); board check: MATCH, no pedestal (B72) |
| Panpipe | Puck | Secret | 1 | 307x211 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Panpipe/board1`); board check: MATCH, effects off, original's darker purple (B72) |
| Wisplet | Wick | Rare | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Wisplet/board1`); board check: MATCH, no pedestal or sparkles (B72) |
| Spookum | Boo | Epic | 1 | 306x211 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Spookum/`); board check: MATCH (B72) |
| Nebulyn | Murmur | Legendary | 1 | 310x211 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Nebulyn/`); board check: MATCH, sparkles and trailing clouds are effects (B72) |
| Flufflet | Mitt | Common | 2 | 307x187 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Flufflet/`); board check: MATCH (B72) |
| Snowbun | Mochi | Common | 2 | 306x187 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Snowbun/`); board check: MATCH (B72) |
| Pengoo | Waddles | Uncommon | 2 | 307x187 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Pengoo/`); board check: MATCH (B72) |
| Reindazzle | Rudy | Rare | 2 | 306x187 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Reindazzle/`); board check: MATCH, no added white spots (B72) |
| Drippo | Drip | Common | 2 | 310x187 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Drippo/`); board check: MATCH (B72) |
| Chipmole | Doug | Common | 2 | 307x188 | 1536x1024 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Chipmole/`); board check: MATCH, original lamp frame colour and claws (B72) |
| Flapsicle | Fidget | Uncommon | 2 | 306x188 | 1536x1024 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Flapsicle/board1`); board check: MATCH, restore ice wings and ear angle (B72) |
| Shellberg | Floe | Rare | 2 | 307x188 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Shellberg/`); board check: MATCH (B72) |
| Shimmerlynx | Vesper | Epic | 2 | 306x188 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair to poor by eye; `media/models-v2/Shimmerlynx/board1`); board check: MATCH, shards are effects; original rune and face (B72) |
| Kettlepuff | Kip | Common | 2 | 310x188 | 1536x1024 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Kettlepuff/board1`); target is the candidate board (B75, Ethan) |
| Toastoad | Bert | Uncommon | 2 | 249x206 | 1536x1024 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Toastoad/`); board check: MATCH, no added flowers; original toe and pupil colours (B72) |
| Emberchin | Sizz | Uncommon | 2 | 256x206 | 2560x1800 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Emberchin/board1`); target is the candidate board (B75, Ethan) |
| Capybubble | Naps | Rare | 2 | 257x206 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Capybubble/`); board check: MATCH, bubbles are effects; original body colour (B72) |
| Frostfang | Tundra | Epic | 2 | 256x206 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Frostfang/board1`); board check: MATCH, smaller mane, no green crystals (B72) |
| Skaddle | Ezekiel | Legendary | 2 | 257x206 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Skaddle/board1`); board check: MATCH, original wing size, no snow spray (B72) |
| Fenripup | Fenrir | Cosmic | 2 | 261x206 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Fenripup/board1`); board check: MATCH, no extra crystals (B72) |
| (none) | Bob | Secret | TBD | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye, pedestal still on; `media/models-v2/Bob/board1`); board approved with exclusions (B71); belt kept (B73) |
| (none) | Otis | Rare | TBD | 1536x1024 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Otis/board1`); target is the candidate board (B75, Ethan) |
| (none) | Kenshi | Epic | TBD | 1536x1024 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Kenshi/board1`); board check: MATCH, original horn height; emblem and visor to check (B72) |
| (none) | Opal | Legendary | TBD | 308x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair; gold rim band and four lanterns missing by eye; `media/models-v2/Opal/board1`); board approved in part; original governs band and lanterns (B71); target is the board only, colours included (B75) |
| (none) | Nobody | Secret | TBD | 1536x1024 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Nobody/board1`); board check: MATCH, no floor disc; shards are effects (B72) |
| (none) | Levi | Cosmic | TBD | 307x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Levi/board1`); target is the candidate board (B75, Ethan) |
| (none) | Kevin | Epic | TBD | 307x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair, shape only; boxy from the sides, purple where the original is blue and gold by eye; `media/models-v2/Kevin/board1`); board approved for shape only; original governs colour and parts (B71); target is the board only, colours included (B75) |
| (none) | Atlas | Legendary | TBD | 307x512 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Atlas/board1`); board check: MATCH, no grass base (B72) |
| (none) | Sol | Cosmic | TBD | 308x512 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Sol/board1`); board check: MATCH, sparkles off (B72) |
| (none) | Yuki | Legendary | TBD | 307x512 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Yuki/board1`); board check: MATCH (B72) |
| (none) | Sora | Cosmic | TBD | 307x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Sora/board1`); board check: MATCH, original red eyes and no green or mint tint (B72) |

## Model review, 2026-12-04 (cube models from generated meshes, `cubes_best/`)

Independent rubric review by three Sonnet reviewers from the six-view sheets (master prompt rubric, target 95, hard fail on missing signature anatomy or an unreadable face). **0 of 46 pass.** Every row stays MODEL_STAGED; none is MESH_RENDER_VERIFIED. Reports: `media/models-v2/review-cubes1/`. Folder names are under `media/models-v2/`. A figure-carved route (`tools/voxel/gen/hull_cubes.py`) is replacing these models; see [[2026-12-04]].

| Folder | Model, bake | Side-view outline overlap | Rubric total | Hard fail | Fix needed |
|---|---|---|---|---|---|
| Reindazzle | `multi3`, `bake4` | 0.85 | 88 | no | repaint only |
| Twiglet | `multi3`, `bake4` | 0.87 | 88 | no | repaint face; minor leg thicken |
| Puffpuff | `multi3`, `bake4` | 0.92 | 85 | no | repaint only |
| Otis | `multi3`, `bake4` | 0.88 | 84 | no | repaint only |
| Zapfinch | `multi3`, `bake4` | 0.81 | 84 | no | reshape crest; repaint inner oval and face |
| Pengoo | `multi3`, `bake4` | 0.89 | 83 | no | repaint only |
| Glimmo | `multi3`, `bake4` | 0.75 | 82 | no | repaint only |
| Capybubble | `multi3`, `bake4` | 0.91 | 81 | no | repaint only |
| Kettlepuff | `multi3`, `bake4` | 0.93 | 80 | no | repaint only |
| Drippo | `multi3`, `bake4` | 0.82 | 79 | no | repaint only; delete floating cubes |
| Pebblet | `multi3`, `bake4` | 0.92 | 79 | yes: Big green eye missing on the face | reshape: add eye; repaint |
| Wisplet | `multi3`, `bake3` | 0.79 | 79 | no | repaint face and frame; reshape wisps |
| Flapsicle | `multi3`, `bake4` | 0.89 | 77 | no | repaint only (eyes) |
| Lanternewt | `multi3`, `bake4` | 0.86 | 77 | no | repaint; slight reshape of front body width |
| Moop | `multi3`, `bake4` | 0.88 | 76 | no | reshape leaf; repaint |
| Opal | `multi3`, `bake4` | 0.82 | 76 | no | repaint; thicken ring |
| Toastoad | `multi3`, `bake4` | 0.94 | 76 | no | repaint eyes and mouth, clean vines |
| Spookum | `multi3`, `bake4` | 0.85 | 75 | no | repaint face, hat band, wings |
| Sparkfox | `multi3`, `bake4` | 0.84 | 74 | no | repaint armour, face, ear inner |
| Rocklobber | `multi3`, `bake4` | 0.81 | 73 | no | reshape: attach claws |
| Buzzlebee | `multi3`, `bake4` | 0.82 | 72 | no | repaint only (goggles, eyes, legs) |
| Atlas | `multi3`, `bake4` | 0.87 | 70 | no | repaint only |
| Gloomoth | `multi3`, `bake4` | 0.79 | 69 | no | repaint face; scale body/fluff |
| Shellberg | `multi3`, `bake4` | 0.87 | 69 | no | reshape shell crystals and tail, then repaint face |
| Snowbun | `multi3`, `bake4` | 0.82 | 69 | no | repaint only (face and ear inners), fix belly holes |
| Skaddle | `multi3`, `bake4` | 0.82 | 67 | no | reshape body volume and side wing; repaint scarf |
| Yuki | `multi3`, `bake4` | 0.65 | 67 | yes: Face unreadable (dark red/black smudge over head), eyes and mask lost | repaint face; rebuild head colouring |
| Emberchin | `multi3`, `bake4` | 0.77 | 66 | no | remove debris, reshape spikes, repaint |
| Shimmerlynx | `multi3_s7`, `bake4_s7` | 0.86 | 66 | yes: Face unreadable (smudged eyes, mouth) and ears lost in the crystal mane | repaint face and ears; reshape crystal shards |
| Bob | `multi3`, `bake4` | 0.89 | 64 | no | reshape belt-end loops/remove debris, then repaint |
| Kenshi | `multi3`, `bake4` | 0.81 | 64 | yes: Face unreadable: eyes missing, blank white under helmet | rebuild face; reshape legs |
| Nebulyn | `multi3`, `bake4` | 0.70 | 64 | no | reshape ring; repaint |
| Frostfang | `multi3`, `bake4` | 0.86 | 63 | no | reshape (crown/ruff volume), repaint |
| Panpipe | `multi3`, `bake4` | 0.73 | 60 | yes: Chime rack and tail detached/fragmented; front horns thin, wrong curl | rebuild rack, tail and horns |
| Gaiabloom | `multi3`, `bake4` | 0.73 | 58 | no | reshape head/legs, repaint |
| Flufflet | `multi3`, `bake4` | 0.93 | 56 | yes: Face noisy and barely readable; snowflake scarf tail missing | rebuild face + scarf tail, repaint |
| Radish | `multi3`, `bake3` | 0.78 | 53 | yes: Face (closed eyes, smile) unreadable; side silhouette and bead orbits lost | rebuild face and ornaments |
| Snailbyte | `multi3`, `bake4` | 0.91 | 53 | yes: Front face unreadable, eyestalks missing or merged in front, right and 3/4 views | rebuild head and eyestalks; repaint shell |
| Thunderhog | `multi3_s7`, `bake4_s7` | 0.85 | 53 | yes: Snout, tusks and lightning chest badge lost; face unreadable | rebuild face/snout/tusks; repaint spines |
| Kevin | `multi3`, `bake4` | 0.83 | 52 | yes: Orbiting ring broken into floating cube debris; body ring/band detail smeared; top view shattered | rebuild the ring part and clean debris, then repaint |
| Levi | `multi3`, `bake4` | 0.64 | 51 | yes: Crystal fan/feather mane lost; head reads as small spiky blob; wrong silhouette | rebuild mane and head |
| Sora | `multi3`, `bake4` | 0.73 | 51 | yes: Mane fan and face unreadable from the front; front/back views are a thin sliver | reshape/rebuild mane and head width |
| Fenripup | `multi3`, `bake4` | 0.72 | 49 | yes: Face unreadable; ruff, chest chain and fangs lost; tail wrong in size | rebuild (head/ruff/tail proportions) |
| Chipmole | `multi3`, `bake4` | 0.92 | 47 | yes: Face unreadable (eyes/nose missing, dark voids); holes through body in side views; claws wrong | rebuild (face, torso hollows, claws) |
| Nobody | `multi3`, `bake3` | 0.76 | 41 | yes: Glowing eyes and dark void face unreadable; speckled noise; golden crown/ring lost | rebuild |
| Sol | `multi3`, `bake4` | 0.61 | 37 | yes: Side views are a stacked mush: no head, beak, neck or long curling tail streamers; anatomy missing | rebuild (neck, head, beak, tail streamers); remove ground flame blob |

## Model review, 2026-12-05 (figure-carved cube models, per-face colour, `hull_faces/`)

Third independent rubric review (`media/models-v2/review-faces1/`). **0 of 46 pass.** Columns give the three rounds: cube conversion of the generated mesh, figure-carved, figure-carved with per-face colour. Every row stays MODEL_STAGED. See [[2026-12-05]].

| Folder | Round 1 | Round 2 | Round 3 | Hard fail (round 3) | Straight views match | Top fault (round 3) |
|---|---|---|---|---|---|---|
| Pengoo | 83 | 66 | 84 | no | yes | Fix 3/4 smear only |
| Toastoad | 76 | 77 | 84 | no | yes | Fix 3/4 and top only |
| Flapsicle | 77 | 72 | 83 | no | yes | minor 3/4 ghosting; polish only |
| Spookum | 75 | 67 | 83 | no | yes | Fix 3/4 streaking only |
| Zapfinch | 84 | 70 | 82 | no | yes | Fix 3/4 and top streaking |
| Pebblet | 79 | 81 | 81 | no | yes | Fix 3/4 smear |
| Rocklobber | 73 | 79 | 81 | no | yes | Fix top and 3/4 |
| Capybubble | 81 | 83 | 80 | no | yes | 3/4 body streaked; remove stray white specks on back |
| Lanternewt | 77 | 69 | 80 | no | yes | Repair 3/4 smear and belly colour |
| Moop | 76 | 81 | 80 | no | yes | Fix 3/4 smear |
| Puffpuff | 85 | 76 | 80 | no | yes | Fix 3/4/top, restore stalk visibility |
| Twiglet | 88 | 57 | 80 | no | yes | Fix 3/4 projection fidelity |
| Kettlepuff | 80 | 73 | 79 | no | yes | Fix 3/4/top geometry (fill interior, solid lid), straights fine |
| Snowbun | 69 | 74 | 79 | no | yes | Fix 3/4 and top streaking |
| Buzzlebee | 72 | 75 | 78 | no | yes | 3/4 wings/goggles ghosted; clean up translucent wing noise |
| Flufflet | 56 | 79 | 78 | no | yes | 3/4 earmuff/scarf smeared; top garbage |
| Bob | 64 | 71 | 77 | yes: antenna bulbs lost (thin sticks, one cut off in side views); eye smeared and unreadable in 3/4 | yes | restore antenna bulbs; fix eye in 3/4 geometry |
| Reindazzle | 88 | 78 | 77 | yes: 3/4 antlers become blue cloud (count/shape unreadable), nose smeared | yes | Fix antler geometry in 3/4 |
| Shellberg | 69 | 66 | 77 | no | yes | Re-carve 3/4 and top consistency; sharpen crystal tips |
| Chipmole | 47 | 63 | 76 | no | yes | 3/4 helmet and claws smeared; back view lighter |
| Otis | 84 | 77 | 76 | no | no | Remove back artifacts, restore antenna tip, fix 3/4 |
| Thunderhog | 53 | 59 | 76 | no | yes | Re-carve 3/4; sharpen spikes and tusks |
| Drippo | 79 | 69 | 75 | no | yes | 3/4 smeared, raised arm lost; back noisy spiky edge |
| Opal | 76 | 79 | 75 | no | yes | Fix 3/4/top, separate tentacles |
| Skaddle | 67 | 49 | 74 | no | yes | Fix 3/4 fidelity; re-carve wings |
| Wisplet | 79 | 49 | 73 | no | no | Re-carve back handle and wisp tails; remove fused planes |
| Frostfang | 63 | 61 | 72 | no | yes | 3/4 crystal mane collapsed; sharpen crystals |
| Shimmerlynx | 66 | 58 | 72 | no | yes | Re-carve mane and clean base debris |
| Sora | 51 | 59 | 72 | no | yes | Re-carve 3/4 body curve; clean belly patches |
| Sparkfox | 74 | 73 | 72 | no | no | Re-carve back view and tail flame position |
| Atlas | 70 | 68 | 71 | no | yes | 3/4 smeared, glow core/moss lost; regenerate with multi-view-consistent carve |
| Snailbyte | 53 | 71 | 71 | no | no | Re-carve eyestalks and shell ring; clean debris |
| Glimmo | 82 | 71 | 69 | no | no | remove holes in side/back, fix 3/4 lantern |
| Radish | 53 | 62 | 69 | yes: 3/4 face unreadable, top fragmented, floating pieces mangled | yes | Rebuild 3/4 and top, tidy floating bits |
| Panpipe | 60 | 55 | 68 | yes: Horns malformed in back and 3/4 (tangled mass, one horn unreadable) | no | Rebuild horns and 3/4 |
| Levi | 51 | 55 | 67 | yes: 3/4 unreadable (head/horns/crystals fragmented); crystal frills noisy | yes | Rebuild 3/4 geometry; cleaner crystals |
| Kevin | 52 | 63 | 65 | yes: Tentacle-like strands/ring tails remain on model (owner: no tentacles); floating gems; 3/4 smeared | no | Remove strands/debris, rebuild 3/4 and top |
| Emberchin | 66 | 70 | 64 | no | no | spike fields fuse into streaks in 3/4, mouth gone; rebuild spikes as clean blocks |
| Kenshi | 64 | 70 | 64 | no | yes | 3/4 stray gold cone and smears; legs fewer/chunkier |
| Gloomoth | 69 | 66 | 63 | no | yes | fur and wings noisy, 3/4 jumbled; crystal drops fused |
| Nobody | 41 | 63 | 62 | yes: Halo ring broken/smeared, 3/4 incoherent, eyes muddy, floating cubes lost | no | Rebuild ring as clean tilted band; fix 3/4 |
| Fenripup | 49 | 50 | 61 | yes: 3/4 collapses to fur lump with no legs; tail crystal, horn and paws lost | no | rebuild geometry for legs/tail/ruff |
| Yuki | 67 | 57 | 59 | yes: Side views show head collapsed with horizontal spear-like debris line; back view shows face/ears, tail fan count unreadable; 3/4 noise | no | Rebuild head and nine tails; full re-carve |
| Sol | 37 | 47 | 57 | yes: Wings fragmented into detached slices with gaps in front/back; 3/4 is noise | no | Rebuild wings as connected volume; full re-carve |
| Gaiabloom | 58 | 57 | 46 | yes: 3/4 is a broken doubled box; antlers, face and tail unreadable | no | rebuild; thin antlers/face need new geometry |
| Nebulyn | 64 | 55 | not reviewed |  |  |  |

## Model review, 2026-12-05, fourth round (Hunyuan depth guide, `hull_hy2/`) and best build per alien

Fourth independent review (`media/models-v2/review-hy1/`). **0 of 46 pass.** Best build per alien (no hard fail first, then score) is recorded in `media/models-v2/best_cubes.json`. Every row stays MODEL_STAGED. See [[2026-12-05]].

| Folder | Round 3 (`hull_faces`) | Round 4 (`hull_hy2`) | Best build | Hard fail on best | Top fault on best |
|---|---|---|---|---|---|
| Pengoo | 84 | 91 | `hull_hy2` | no | Polish only: clean back buckles |
| Flapsicle | 83 | 90 | `hull_hy2` | no | Minor tweak: leg length and ear patches |
| Toastoad | 84 | 88 | `hull_hy2` | no | polish 3/4 face streaks and top |
| Pebblet | 81 | 87 | `hull_hy2` | no | Minor patch repair on back emblem and moss |
| Capybubble | 80 | 86 | `hull_hy2` | no | Minor clean-up pass on surface noise |
| Drippo | 75 | 84 | `hull_hy2` | no | Small geometry clean-up of spike and arm |
| Kettlepuff | 79 | 84 | `hull_hy2` | no | Clean voxel noise and 3/4 face projection; geometry is right |
| Reindazzle | 77 | 84 | `hull_hy2` | no | Clean 3/4 head and back tail |
| Puffpuff | 80 | 83 | `hull_hy2` | no | Light cleanup of noise and mouth colour |
| Spookum | 83 | 79 | `hull_faces` | no | Fix 3/4 streaking only |
| Zapfinch | 82 | 82 | `hull_hy2` | no | clean 3/4 face and crest |
| Otis | 76 | 81 | `hull_hy2` | no | Clean tentacle curls in 3/4 and back helmet |
| Rocklobber | 81 | 81 | `hull_hy2` | no | Fix legs and 3/4 claw shapes |
| Sparkfox | 72 | 81 | `hull_hy2` | no | clean 3/4 and top streaks, restore tail glow shape |
| Thunderhog | 76 | 81 | `hull_hy2` | no | clean 3/4 (fur noise, legs, tusks) |
| Glimmo | 69 | 80 | `hull_hy2` | no | Clean lantern stalk geometry, wing edges |
| Lanternewt | 80 | 77 | `hull_faces` | no | Repair 3/4 smear and belly colour |
| Moop | 80 | 79 | `hull_faces` | no | Fix 3/4 smear |
| Twiglet | 80 | 72 | `hull_faces` | no | Fix 3/4 projection fidelity |
| Shellberg | 77 | 79 | `hull_hy2` | no | re-fit/clean voxel patches (3/4 and top smoothing) |
| Snowbun | 79 | 68 | `hull_faces` | no | Fix 3/4 and top streaking |
| Sol | 57 | 79 | `hull_hy2` | no | clean 3/4 and top (feather mush) |
| Buzzlebee | 78 | 61 | `hull_faces` | no | 3/4 wings/goggles ghosted; clean up translucent wing noise |
| Flufflet | 78 | 78 | `hull_hy2` | no | Clean noise and back-face leakage |
| Kenshi | 64 | 78 | `hull_hy2` | no | Clean 3/4 and wing geometry |
| Snailbyte | 71 | 78 | `hull_hy2` | no | clean 3/4/top; restore eyestalks as stalks |
| Bob | 77 | 71 | `hull_faces` | yes: antenna bulbs lost (thin sticks, one cut off in side views); eye smeared and unreadable in 3/4 | restore antenna bulbs; fix eye in 3/4 geometry |
| Chipmole | 76 | 65 | `hull_faces` | no | 3/4 helmet and claws smeared; back view lighter |
| Frostfang | 72 | 76 | `hull_hy2` | no | Cleanup of 3/4 geometry and crystal separation |
| Opal | 75 | 76 | `hull_hy2` | no | Fix 3/4 dome rounding and ring continuity |
| Shimmerlynx | 72 | 76 | `hull_hy2` | no | remove ground fragment and clean 3/4/top geometry |
| Nobody | 62 | 74 | `hull_hy2` | no | Clean crown/ring voxels, fix 3/4 and top |
| Skaddle | 74 | 62 | `hull_faces` | no | Fix 3/4 fidelity; re-carve wings |
| Kevin | 65 | 73 | `hull_hy2` | yes: Ring/tentacle-like purple streaks still fused around body (owner: no tentacles); 3/4 is a smeared cylinder | Remove all ring remnants, re-carve 3/4 body to a sphere, rebuild side band |
| Wisplet | 73 | 65 | `hull_faces` | no | Re-carve back handle and wisp tails; remove fused planes |
| Emberchin | 64 | 72 | `hull_hy2` | no | Rebuild spikes as separate cones from the target; clean texture |
| Sora | 72 | 56 | `hull_faces` | no | Re-carve 3/4 body curve; clean belly patches |
| Atlas | 71 | 64 | `hull_faces` | no | 3/4 smeared, glow core/moss lost; regenerate with multi-view-consistent carve |
| Panpipe | 68 | 70 | `hull_hy2` | no | Rebuild rack and 3/4 head projection |
| Radish | 69 | 48 | `hull_faces` | yes: 3/4 face unreadable, top fragmented, floating pieces mangled | Rebuild 3/4 and top, tidy floating bits |
| Levi | 67 | 58 | `hull_faces` | yes: 3/4 unreadable (head/horns/crystals fragmented); crystal frills noisy | Rebuild 3/4 geometry; cleaner crystals |
| Gloomoth | 63 | 66 | `hull_hy2` | no | Rebuild crown, crystals, and body volume |
| Fenripup | 61 | 59 | `hull_faces` | yes: 3/4 collapses to fur lump with no legs; tail crystal, horn and paws lost | rebuild geometry for legs/tail/ruff |
| Yuki | 59 | 59 | `hull_hy2` | yes: Nine tails collapse to grey mush in 3/4 and back; head fragmented in side views (ears/snout streaks) | full re-carve of tails and head |
| Gaiabloom | 46 | 57 | `hull_hy2` | yes: 3/4 view: head and face unreadable, antlers smeared into a bar; halo star missing | Rebuild antlers, head and leaf coat as separate parts |
| Nebulyn | not reviewed | 53 | `hull_hy2` | yes: Back view is a rectangular box with torn ring; 3/4 mangled; head cube lost | Re-carve silhouette and rebuild ring |

## Best cube build per alien after seven review rounds, 2026-12-05

From the sixth review (`hull_hy3`, all 46) and the seventh (`hull_hy3L`, 19 weakest). **0 of 46 at 95; no hard fails on the chosen builds.** Source of truth: `media/models-v2/best_cubes.json`. Every row stays MODEL_STAGED. See [[2026-12-05]].

| Folder | Best build | Total | Straight views match | 3/4 matches | Fix named by the reviewer |
|---|---|---|---|---|---|
| Flapsicle | `hull_hy3L` | 92 | yes | yes | Minor cleanup only. |
| Twiglet | `hull_hy3L` | 92 | yes | yes | Minor cleanup only. |
| Kettlepuff | `hull_hy3` | 91 | yes | yes | Clean spout end, fill lid |
| Moop | `hull_hy3` | 91 | yes | yes | Clean leaf blocks in 3/4 |
| Pebblet | `hull_hy3` | 91 | yes | yes | Sharpen eye ring and tongue |
| Pengoo | `hull_hy3` | 91 | yes | yes | Clean beak and bedroll specks |
| Shellberg | `hull_hy3` | 91 | yes | yes | Sharpen crystal faces |
| Snowbun | `hull_hy3` | 91 | yes | yes | Fix 3/4 texture streaks, add feet cubes |
| Lanternewt | `hull_hy3` | 89 | yes | yes | Delete floor slab under body |
| Reindazzle | `hull_hy3` | 89 | yes | yes | Clean antler branches, separate nose from eyes |
| Chipmole | `hull_hy3` | 88 | yes | yes | Separate claw fingers and nose colour |
| Toastoad | `hull_hy3` | 88 | yes | yes | Clean vine cubes |
| Flufflet | `hull_hy3` | 87 | yes | yes | Denoise fluff, redo snowflake |
| Puffpuff | `hull_hy3` | 87 | yes | yes | Denoise clumps, restore mouth block |
| Kevin | `hull_hy3` | 86 | yes | yes | Drop or solidify the ring remnants (no tentacles) |
| Rocklobber | `hull_hy3` | 86 | yes | yes | Trim leg strays, clean ember cubes |
| Capybubble | `hull_hy3` | 85 | yes | yes | Sharpen nose block and leaf cubes |
| Opal | `hull_hy3` | 85 | yes | yes | Define tentacle tips; thicken ring |
| Buzzlebee | `hull_hy3L` | 84 | yes | no | Thicken wings into clean slabs, clean 3/4 legs. |
| Drippo | `hull_hy3` | 84 | yes | yes | Add sparkle cubes, clean spike |
| Glimmo | `hull_hy3` | 84 | yes | no | Solidify lure bulb and stalk, trim wing fringe |
| Snailbyte | `hull_hy3` | 83 | yes | no | Close shell outer ring, remove white gaps |
| Sparkfox | `hull_hy3` | 83 | yes | yes | Clean aura cubes and leg bands |
| Frostfang | `hull_hy3` | 82 | yes | no | Sharpen crystal spikes and tusks in 3/4 |
| Sol | `hull_hy3L` | 82 | yes | no | Clean 3/4 feather volumes. |
| Spookum | `hull_hy3` | 82 | yes | no | Sharpen hat tip and face in 3/4, trim base |
| Bob | `hull_hy3L` | 81 | yes | no | Re-fit eye depth so it is a flat cube disc. |
| Emberchin | `hull_hy3` | 81 | yes | no | Rebuild spikes as separate sticks; remove stray dots |
| Otis | `hull_hy3` | 81 | yes | no | Rebuild antenna and separate tentacles in 3/4 |
| Kenshi | `hull_hy3` | 80 | yes | no | Separate wing and leg masses in 3/4 |
| Shimmerlynx | `hull_hy3` | 80 | yes | no | Remove ground/fused patch; clean ruff |
| Levi | `hull_hy3L` | 79 | yes | no | Fix 3/4 depth for head and fins. |
| Thunderhog | `hull_hy3` | 79 | yes | no | Sharpen quill rows and tusks in 3/4, trim foot strays |
| Gloomoth | `hull_hy3L` | 78 | yes | no | Flatten wings in 3/4, tidy antenna feathers. |
| Nobody | `hull_hy3L` | 78 | yes | no | Re-fit 3/4 ring and body. |
| Panpipe | `hull_hy3L` | 78 | yes | no | Separate chime bar; clean horns and rear. |
| Zapfinch | `hull_hy3` | 78 | yes | no | Separate head from fan, clean feather eyes |
| Wisplet | `hull_hy3L` | 77 | yes | no | Clear handle fill, clean back/3/4. |
| Atlas | `hull_hy3L` | 75 | yes | no | Fix 3/4 depth fill so fists and shoulders stay cubic. |
| Sora | `hull_hy3` | 74 | yes | no | Rebuild 3/4 coil, sharpen antlers and orb |
| Fenripup | `hull_hy3L` | 73 | yes | no | Rebuild mane and head carve for 3/4. |
| Nebulyn | `hull_hy3L` | 72 | no | no | Rebuild ring as clean tilted band. |
| Radish | `hull_hy3` | 72 | yes | no | Solidify leaf crown, place orbit orbs as clusters |
| Gaiabloom | `hull_hy3L` | 71 | yes | no | Fix front face fill, clean antlers. |
| Skaddle | `hull_hy3L` | 69 | yes | no | Solid wing slabs; clean 3/4 and top. |
| Yuki | `hull_hy3L` | 69 | yes | no | Remove stray spike; rebuild 3/4 tails. |

## Current best cube build per alien (after eight review rounds), 2026-12-05

Supersedes the tables above. **0 of 46 at 95.** Source of truth: `media/models-v2/best_cubes.json`. Every row stays MODEL_STAGED; none is MESH_RENDER_VERIFIED or OWNER_APPROVED. See [[2026-12-05]].

| Folder | Best build | Total | Straight views match | 3/4 matches | Worst view | Fix named by the reviewer |
|---|---|---|---|---|---|---|
| Flapsicle | `hull_hy3L` | 92 | yes | yes | three_quarter | Minor cleanup only. |
| Moop | `hull_hy4` | 92 | yes | yes | top | Thicken leaf |
| Twiglet | `hull_hy3L` | 92 | yes | yes | three_quarter | Minor cleanup only. |
| Kettlepuff | `hull_hy3` | 91 | yes | yes | three_quarter | Clean spout end, fill lid |
| Pebblet | `hull_hy3` | 91 | yes | yes | top | Sharpen eye ring and tongue |
| Pengoo | `hull_hy3` | 91 | yes | yes | top | Clean beak and bedroll specks |
| Shellberg | `hull_hy3` | 91 | yes | yes | top | Sharpen crystal faces |
| Snowbun | `hull_hy3` | 91 | yes | yes | three_quarter | Fix 3/4 texture streaks, add feet cubes |
| Puffpuff | `hull_hy4` | 90 | yes | yes | top | Clean rim |
| Toastoad | `hull_hy4` | 90 | yes | yes | top | Clean top |
| Capybubble | `hull_hy4` | 89 | yes | yes | top | Clean cheek patch; flatten top |
| Flufflet | `hull_hy4` | 89 | yes | yes | top | Clean scarf and top bands |
| Lanternewt | `hull_hy3` | 89 | yes | yes | three_quarter | Delete floor slab under body |
| Reindazzle | `hull_hy3` | 89 | yes | yes | top | Clean antler branches, separate nose from eyes |
| Chipmole | `hull_hy3` | 88 | yes | yes | top | Separate claw fingers and nose colour |
| Kevin | `hull_hy3` | 86 | yes | yes | three_quarter | Drop or solidify the ring remnants (no tentacles) |
| Rocklobber | `hull_hy3` | 86 | yes | yes | back | Trim leg strays, clean ember cubes |
| Snailbyte | `hull_hy4` | 86 | yes | yes | top | Fill shell gaps |
| Sparkfox | `hull_hy4` | 86 | yes | yes | three_quarter | Clean ears |
| Drippo | `hull_hy4` | 85 | yes | yes | three_quarter | Smooth arm; fill foot gap |
| Emberchin | `hull_hy4` | 85 | yes | no | three_quarter | Remove white specks; rebuild spike columns |
| Opal | `hull_hy3` | 85 | yes | yes | top | Define tentacle tips; thicken ring |
| Bob | `hull_hy4` | 84 | yes | yes | three_quarter | Clean eye-region voxels; thicken tail ring |
| Buzzlebee | `hull_hy3L` | 84 | yes | no | top | Thicken wings into clean slabs, clean 3/4 legs. |
| Glimmo | `hull_hy3` | 84 | yes | no | three_quarter | Solidify lure bulb and stalk, trim wing fringe |
| Shimmerlynx | `hull_hy4` | 84 | yes | no | three_quarter | Delete ground slab and block |
| Zapfinch | `hull_hy4` | 84 | yes | yes | top | Clean fan |
| Frostfang | `hull_hy4` | 83 | yes | no | three_quarter | Separate tusks and crest crystals |
| Sol | `hull_hy4` | 83 | yes | no | three_quarter | Clean feather rows |
| Spookum | `hull_hy4` | 83 | yes | no | three_quarter | Clean face patch |
| Thunderhog | `hull_hy4` | 83 | yes | no | three_quarter | Sharpen face |
| Otis | `hull_hy4` | 82 | yes | no | three_quarter | Rebuild tentacles |
| Nebulyn | `hull_hy4` | 81 | no | no | back | Rebuild ring as clean band |
| Kenshi | `hull_hy3` | 80 | yes | no | three_quarter | Separate wing and leg masses in 3/4 |
| Levi | `hull_hy3L` | 79 | yes | no | three_quarter | Fix 3/4 depth for head and fins. |
| Gloomoth | `hull_hy3L` | 78 | yes | no | three_quarter | Flatten wings in 3/4, tidy antenna feathers. |
| Nobody | `hull_hy3L` | 78 | yes | no | three_quarter | Re-fit 3/4 ring and body. |
| Panpipe | `hull_hy3L` | 78 | yes | no | back | Separate chime bar; clean horns and rear. |
| Wisplet | `hull_hy3L` | 77 | yes | no | three_quarter | Clear handle fill, clean back/3/4. |
| Atlas | `hull_hy3L` | 75 | yes | no | three_quarter | Fix 3/4 depth fill so fists and shoulders stay cubic. |
| Sora | `hull_hy3` | 74 | yes | no | three_quarter | Rebuild 3/4 coil, sharpen antlers and orb |
| Fenripup | `hull_hy3L` | 73 | yes | no | three_quarter | Rebuild mane and head carve for 3/4. |
| Radish | `hull_hy3` | 72 | yes | no | three_quarter | Solidify leaf crown, place orbit orbs as clusters |
| Skaddle | `hull_hy4` | 72 | no | no | top | Solidify wings |
| Gaiabloom | `hull_hy3L` | 71 | yes | no | three_quarter | Fix front face fill, clean antlers. |
| Yuki | `hull_hy3L` | 69 | yes | no | three_quarter | Remove stray spike; rebuild 3/4 tails. |
