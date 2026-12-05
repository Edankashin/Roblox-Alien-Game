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
