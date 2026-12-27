# Roster reconciliation, 2026-12-27 (Round 19C)

Sources: `media/alien-production-v4/roster_audit.csv` and `species_proposals.json` (the 46), `src/shared/data/Species.luau` (data rows), `assets/models/` and `data/ModelAssets.AssetIds` (uploaded models), `dev/models` and `dev/models19b` (dev Part models), `data/CandidateModels`. The 39 audited models are what `Services/Models.luau` puts in `ReplicatedStorage.Models`: the 35 non-prop `ModelAssets.AssetIds` plus the dev Part models Atlas, Kenshi, Kevin and Otis (Otis also a Round 13 candidate; Frostfang already uploaded). Derived by script on 2026-12-27; 39 names, matching the three `roster_audit_*.jpg` sheets.

## All 46 species

| # | Species ID | Display name | Rarity | Intended world | Data row | Model | In 39 audit | Status | Discrepancy |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Mossbop | Moop | Common | 1 (Verdant Wilds) | yes | yes | yes | rebuilt 19B, revised 19C |  |
| 2 | Pebblet | Clod | Common | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 3 | Glimmo | Gloop | Common | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 4 | Twiglet | Sticks | Common | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 5 | Puffpuff | Pip | Common | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 6 | Snailbyte | Gus | Uncommon | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 7 | Buzzlebee | Bix | Uncommon | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 8 | Lanternewt | Lumi | Uncommon | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 9 | Rocklobber | Boris | Rare | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 10 | Zapfinch | Zapfinch | Rare | 1 (Verdant Wilds) | yes | yes | yes | rebuilt 19B, revised 19C |  |
| 11 | Sparkfox | Vixa | Rare | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 12 | Thunderhog | Ruckus | Epic | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 13 | Gloomoth | Iris | Epic | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 14 | Gaiabloom | Alora | Legendary | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 15 | Radish | Ra | Cosmic | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 16 | Panpipe | Puck | Secret | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 17 | Wisplet | Wick | Rare | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 18 | Spookum | Boo | Epic | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 19 | Nebulyn | Murmur | Legendary | 1 (Verdant Wilds) | yes | yes | yes | audited, not rebuilt |  |
| 20 | Flufflet | Mitt | Common | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 21 | Snowbun | Mochi | Common | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 22 | Pengoo | Waddles | Uncommon | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 23 | Reindazzle | Rudy | Rare | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 24 | Drippo | Drip | Common | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 25 | Chipmole | Doug | Common | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 26 | Flapsicle | Fidget | Uncommon | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 27 | Shellberg | Floe | Rare | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 28 | Shimmerlynx | Vesper | Epic | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 29 | Kettlepuff | Kip | Common | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 30 | Toastoad | Bert | Uncommon | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 31 | Emberchin | Sizz | Uncommon | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 32 | Capybubble | Naps | Rare | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 33 | Frostfang | Tundra | Epic | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 34 | Skaddle | Ezekiel | Legendary | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 35 | Fenripup | Fenrir | Cosmic | 2 (Frostbyte) | yes | yes | yes | audited, not rebuilt |  |
| 36 | Bob | Bob | Secret | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |
| 37 | Otis | Otis | Rare | 3 (Neon Nexus, from Species row) | yes | yes | yes | rebuilt 19B, revised 19C | roster has no existing_species_id; id taken from source_key; model not in assets/models (dev Parts only, no upload) |
| 38 | Kenshi | Kenshi | Epic | 3 (Neon Nexus, from Species row) | yes | yes | yes | audited, not rebuilt | roster has no existing_species_id; id taken from source_key; model not in assets/models (dev Parts only, no upload) |
| 39 | Opal | Opal | Legendary | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |
| 40 | Nobody | Nobody | Secret | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |
| 41 | Levi | Levi | Cosmic | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |
| 42 | Kevin | Kevin | Epic | 3 (Neon Nexus, from Species row) | yes | yes | yes | audited, not rebuilt | roster has no existing_species_id; id taken from source_key; model not in assets/models (dev Parts only, no upload) |
| 43 | Atlas | Atlas | Legendary | 3 (Neon Nexus, from Species row) | yes | yes | yes | audited, not rebuilt | roster has no existing_species_id; id taken from source_key; model not in assets/models (dev Parts only, no upload) |
| 44 | Sol | Sol | Cosmic | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |
| 45 | Yuki | Yuki | Legendary | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |
| 46 | Sora | Sora | Cosmic | none assigned (TBD) | no | no | no | missing data and model | roster has no existing_species_id; id taken from source_key |

## Species data rows that are not in the 46

| Species ID | Display name | Rarity | World | Model | Status |
|---|---|---|---|---|---|
| Dot | Dot | Common | 3 (Neon Nexus) | no | extra (not in the 46) |
| Mags | Mags | Uncommon | 3 (Neon Nexus) | no | extra (not in the 46) |
| Nori | Nori | Common | 3 (Neon Nexus) | no | extra (not in the 46) |
| Benny | Benny | Common | 3 (Neon Nexus) | no | extra (not in the 46) |
| Lou | Lou | Uncommon | 3 (Neon Nexus) | no | extra (not in the 46) |
| Voltwisp | Vivi | Rare | 3 (Neon Nexus) | no | extra (not in the 46) |
| Gryph | Gryph | Legendary | 3 (Neon Nexus) | no | extra (not in the 46) |
| Thothbyte | Thothbyte | Cosmic | 3 (Neon Nexus) | no | extra (not in the 46) |
| Hephaestron | Hepha | Legendary | 3 (Neon Nexus) | no | extra (not in the 46) |

## Discrepancies

1. **7 of the 46 were not audited** (no model installed, no data row): Bob (Secret), Opal (Legendary), Nobody (Secret), Levi (Cosmic), Sol (Cosmic), Yuki (Legendary), Sora (Cosmic). All have world TBD in the roster and no `Species.luau` row, so they cannot spawn.
2. **Audited models not in the 46 by ID: none.** All 39 audited models map to a roster row. Four of them (Atlas, Kenshi, Kevin, Otis) have roster world "TBD" but a World 3 (Neon Nexus) data row, and no `existing_species_id` in the CSV; Atlas, Kenshi, Kevin and Otis models exist only as dev Part models (Otis also as a candidate), not as uploaded `assets/models` folders.
3. **Name mismatches (display name vs species ID):** the CSV uses the short display names in 34 rows where the ID differs: Moop/Mossbop, Clod/Pebblet, Gloop/Glimmo, Sticks/Twiglet, Pip/Puffpuff, Gus/Snailbyte, Bix/Buzzlebee, Lumi/Lanternewt, Boris/Rocklobber, Vixa/Sparkfox, Ruckus/Thunderhog, Iris/Gloomoth, Alora/Gaiabloom, Ra/Radish, Puck/Panpipe, Wick/Wisplet, Boo/Spookum, Murmur/Nebulyn, Mitt/Flufflet, Mochi/Snowbun, Waddles/Pengoo, Rudy/Reindazzle, Drip/Drippo, Doug/Chipmole, Fidget/Flapsicle, Floe/Shellberg, Vesper/Shimmerlynx, Kip/Kettlepuff, Bert/Toastoad, Sizz/Emberchin, Naps/Capybubble, Tundra/Frostfang, Ezekiel/Skaddle, Fenrir/Fenripup. `Species.luau` already carries these as `name`, so the data and roster agree (checked by script: no tier or world disagreement for any of the 34). The ID is what models, data and assets are keyed by; the model folder and the in-game name differ, so every audit sheet and review must say both (Moop is `Mossbop`).
4. **Species data rows beyond the 46 (extras):** Dot (Dot), Mags (Mags), Nori (Nori), Benny (Benny), Lou (Lou), Voltwisp (Vivi), Gryph (Gryph), Thothbyte (Thothbyte), Hephaestron (Hepha). Voltwisp is displayed as "Vivi" (fullName Voltwisp). Of these, none has a model; Dot and Mags carry "DEV ART" placeholder shapes; Gryph, Thothbyte and Hephaestron (the Warden) have no model either. They are World 3 content outside the 46-species roster.
5. **World TBD in the roster for 11 species** (Bob, Otis, Kenshi, Opal, Nobody, Levi, Kevin, Atlas, Sol, Yuki, Sora). Species rows place Otis, Kenshi, Kevin, Atlas in World 3 (Neon Nexus); the other 7 (the unaudited ones) have no world, no biome and no row.
6. **Rebuilt under the Alien 3D Standard:** Zapfinch (World 1, Rare), Mossbop/Moop (World 1, Common), Otis (World 3, Rare): 19B rebuilt them, 19C revises them (this round, behind `Flags.Round19C`). The other 36 audited models are older and still unreviewed against the standard; the 7 unaudited have no model at all.
7. Otis appears with an "approved source" at `media/alien-production-v4/aliens/Otis/` but the CSV world is TBD while the data row says World 3; one of the two should be corrected in the next roster pass (the data row is the live one).

Status counts: rebuilt 3, audited not rebuilt 36, missing model 0 with a data row, missing data and model 7 (total 46).
