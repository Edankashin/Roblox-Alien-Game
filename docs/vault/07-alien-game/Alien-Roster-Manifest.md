# Alien Roster Manifest

One row per roster entry for the v4 production package (`media/alien-production-v4/`, installed 2026-12-03, verify PASS 614 files). Lifecycle: SOURCE_AUDITED, MODEL_STAGED, MESH_RENDER_VERIFIED, RIG_VERIFIED, MOTION_PREVIEWED, FX_AUDIO_PREVIEWED, INTEGRATION_TESTED, PERFORMANCE_TESTED, OWNER_APPROVED, SHIPPED; or BLOCKED / REJECTED with a reason. Method and history: [[Alien-Game]], [[Decisions]], daily notes in `08-log`.

**Crosswalk.** The live registry `src/shared/data/Species.luau` has 35 ids; all 35 match the package's `existing_species_id` column one to one, none missing either way. Bob and the ten expansion concepts have no live id, world or job and stay unassigned. The "47" reported earlier was 46 entries plus the standalone approved Zapfinch picture (`Zapfinch-approved` in `tools/voxel/gen/hero_crops.json`), which is a second picture of Zapfinch, not a species.

**Reference gap.** 13 originals are full size (1254 px or 1536 x 1024); 33 originals are contact-sheet crops about 300 px wide. Every entry now has a generated candidate board (1448 x 1086 or larger) with front, side, back views and parts, but each is marked CANDIDATE_REVIEW_REQUIRED: a secondary guide until Ethan approves it against the original.

| Live id | Name | Tier | World | Original px | Board px | State |
|---|---|---|---|---|---|---|
| Mossbop | Moop | Common | 1 | 307x232 | 1448x1086 | SOURCE_AUDITED; board approved as target (B71) |
| Pebblet | Clod | Common | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED |
| Glimmo | Gloop | Common | 1 | 306x232 | 1448x1086 | SOURCE_AUDITED |
| Twiglet | Sticks | Common | 1 | 307x232 | 1448x1086 | SOURCE_AUDITED |
| Puffpuff | Pip | Common | 1 | 306x232 | 1448x1086 | SOURCE_AUDITED |
| Snailbyte | Gus | Uncommon | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED; board approved as target (B71) |
| Buzzlebee | Bix | Uncommon | 1 | 310x232 | 1448x1086 | SOURCE_AUDITED |
| Lanternewt | Lumi | Uncommon | 1 | 307x211 | 1448x1086 | SOURCE_AUDITED |
| Rocklobber | Boris | Rare | 1 | 306x211 | 1448x1086 | SOURCE_AUDITED |
| Zapfinch | Zapfinch | Rare | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (not matching from side/back; `media/models-v2/Zapfinch/round14`); board approved as target (B71) |
| Sparkfox | Vixa | Rare | 1 | 1254x1254 | 1536x1024 | SOURCE_AUDITED |
| Thunderhog | Ruckus | Epic | 1 | 1254x1254 | 1448x1086 | MODEL_STAGED (generator build, not the sheet; `media/models-v2/Thunderhog/round4`); board approved as target (B71) |
| Gloomoth | Iris | Epic | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED |
| Gaiabloom | Alora | Legendary | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED; board approved as target (B71) |
| Radish | Ra | Cosmic | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED |
| Panpipe | Puck | Secret | 1 | 307x211 | 1536x1024 | SOURCE_AUDITED |
| Wisplet | Wick | Rare | 1 | 1254x1254 | 1448x1086 | SOURCE_AUDITED |
| Spookum | Boo | Epic | 1 | 306x211 | 1448x1086 | SOURCE_AUDITED |
| Nebulyn | Murmur | Legendary | 1 | 310x211 | 1536x1024 | SOURCE_AUDITED |
| Flufflet | Mitt | Common | 2 | 307x187 | 1448x1086 | SOURCE_AUDITED |
| Snowbun | Mochi | Common | 2 | 306x187 | 1448x1086 | SOURCE_AUDITED |
| Pengoo | Waddles | Uncommon | 2 | 307x187 | 1448x1086 | SOURCE_AUDITED |
| Reindazzle | Rudy | Rare | 2 | 306x187 | 1448x1086 | SOURCE_AUDITED |
| Drippo | Drip | Common | 2 | 310x187 | 1448x1086 | SOURCE_AUDITED |
| Chipmole | Doug | Common | 2 | 307x188 | 1536x1024 | SOURCE_AUDITED |
| Flapsicle | Fidget | Uncommon | 2 | 306x188 | 1536x1024 | SOURCE_AUDITED |
| Shellberg | Floe | Rare | 2 | 307x188 | 1448x1086 | SOURCE_AUDITED |
| Shimmerlynx | Vesper | Epic | 2 | 306x188 | 1536x1024 | SOURCE_AUDITED |
| Kettlepuff | Kip | Common | 2 | 310x188 | 1536x1024 | SOURCE_AUDITED |
| Toastoad | Bert | Uncommon | 2 | 249x206 | 1536x1024 | SOURCE_AUDITED |
| Emberchin | Sizz | Uncommon | 2 | 256x206 | 2560x1800 | SOURCE_AUDITED (package ships a provisional GLB: `aliens/Sizz/geometry_candidate/`) |
| Capybubble | Naps | Rare | 2 | 257x206 | 1448x1086 | SOURCE_AUDITED |
| Frostfang | Tundra | Epic | 2 | 256x206 | 1448x1086 | SOURCE_AUDITED |
| Skaddle | Ezekiel | Legendary | 2 | 257x206 | 1448x1086 | SOURCE_AUDITED |
| Fenripup | Fenrir | Cosmic | 2 | 261x206 | 1536x1024 | SOURCE_AUDITED |
| (none) | Bob | Secret | TBD | 1254x1254 | 1448x1086 | SOURCE_AUDITED; board approved with exclusions (B71) |
| (none) | Otis | Rare | TBD | 1536x1024 | 1536x1024 | SOURCE_AUDITED |
| (none) | Kenshi | Epic | TBD | 1536x1024 | 1536x1024 | SOURCE_AUDITED |
| (none) | Opal | Legendary | TBD | 308x512 | 1448x1086 | SOURCE_AUDITED; board approved in part; original governs band and lanterns (B71) |
| (none) | Nobody | Secret | TBD | 1536x1024 | 1536x1024 | SOURCE_AUDITED |
| (none) | Levi | Cosmic | TBD | 307x512 | 1448x1086 | SOURCE_AUDITED |
| (none) | Kevin | Epic | TBD | 307x512 | 1448x1086 | SOURCE_AUDITED; board approved for shape only; original governs colour and parts (B71) |
| (none) | Atlas | Legendary | TBD | 307x512 | 1536x1024 | SOURCE_AUDITED |
| (none) | Sol | Cosmic | TBD | 308x512 | 1536x1024 | SOURCE_AUDITED |
| (none) | Yuki | Legendary | TBD | 307x512 | 1536x1024 | SOURCE_AUDITED |
| (none) | Sora | Cosmic | TBD | 307x512 | 1448x1086 | SOURCE_AUDITED |
