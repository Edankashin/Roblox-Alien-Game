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
| Sparkfox | Vixa | Rare | 1 | 1254x1254 | 1536x1024 | MODEL_STAGED (cube build from the original sheet, poor by eye; `media/models-v2/Sparkfox/orig1`; target is the original, B74); board check: CONFLICT: board is a chibi flame-tail fox; original is tall with paintbrush tail, forehead gem, cheek fins, white paws (B72) |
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
| Kettlepuff | Kip | Common | 2 | 310x188 | 1536x1024 | MODEL_STAGED (cube build from the original sheet, fair by eye; `media/models-v2/Kettlepuff/orig1`; target is the original, B74); board check: CONFLICT: mouth, lid knob, handle and steam differ from original (B72) |
| Toastoad | Bert | Uncommon | 2 | 249x206 | 1536x1024 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Toastoad/`); board check: MATCH, no added flowers; original toe and pupil colours (B72) |
| Emberchin | Sizz | Uncommon | 2 | 256x206 | 2560x1800 | MODEL_STAGED (cube build from the original sheet, poor by eye; `media/models-v2/Emberchin/orig1`; target is the original, B74) (package ships a provisional GLB: `aliens/Sizz/geometry_candidate/`); board check: CONFLICT: the provisional mesh has a round body, 2 feet not 4, spines over the face, no ember dots (B72) |
| Capybubble | Naps | Rare | 2 | 257x206 | 1448x1086 | MODEL_STAGED (board cube build round 1, good by eye; `media/models-v2/Capybubble/`); board check: MATCH, bubbles are effects; original body colour (B72) |
| Frostfang | Tundra | Epic | 2 | 256x206 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Frostfang/board1`); board check: MATCH, smaller mane, no green crystals (B72) |
| Skaddle | Ezekiel | Legendary | 2 | 257x206 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Skaddle/board1`); board check: MATCH, original wing size, no snow spray (B72) |
| Fenripup | Fenrir | Cosmic | 2 | 261x206 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Fenripup/board1`); board check: MATCH, no extra crystals (B72) |
| (none) | Bob | Secret | TBD | 1254x1254 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair by eye, pedestal still on; `media/models-v2/Bob/board1`); board approved with exclusions (B71); belt kept (B73) |
| (none) | Otis | Rare | TBD | 1536x1024 | 1536x1024 | MODEL_STAGED (cube build from the original sheet, poor by eye; `media/models-v2/Otis/orig1`; target is the original, B74); board check: CONFLICT: board lacks the dish, top light and cracks; tentacles changed (B72) |
| (none) | Kenshi | Epic | TBD | 1536x1024 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Kenshi/board1`); board check: MATCH, original horn height; emblem and visor to check (B72) |
| (none) | Opal | Legendary | TBD | 308x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair; gold rim band and four lanterns missing by eye; `media/models-v2/Opal/board1`); board approved in part; original governs band and lanterns (B71) |
| (none) | Nobody | Secret | TBD | 1536x1024 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Nobody/board1`); board check: MATCH, no floor disc; shards are effects (B72) |
| (none) | Levi | Cosmic | TBD | 307x512 | 1448x1086 | MODEL_STAGED (cube build from the original sheet, poor by eye; `media/models-v2/Levi/orig1`; target is the original, B74); board check: CONFLICT: original is a blocky whale; board is a horned dragon serpent (B72) |
| (none) | Kevin | Epic | TBD | 307x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, fair, shape only; boxy from the sides, purple where the original is blue and gold by eye; `media/models-v2/Kevin/board1`); board approved for shape only; original governs colour and parts (B71) |
| (none) | Atlas | Legendary | TBD | 307x512 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Atlas/board1`); board check: MATCH, no grass base (B72) |
| (none) | Sol | Cosmic | TBD | 308x512 | 1536x1024 | MODEL_STAGED (board cube build round 1, fair by eye; `media/models-v2/Sol/board1`); board check: MATCH, sparkles off (B72) |
| (none) | Yuki | Legendary | TBD | 307x512 | 1536x1024 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Yuki/board1`); board check: MATCH (B72) |
| (none) | Sora | Cosmic | TBD | 307x512 | 1448x1086 | MODEL_STAGED (board cube build round 1, poor by eye; `media/models-v2/Sora/board1`); board check: MATCH, original red eyes and no green or mint tint (B72) |
