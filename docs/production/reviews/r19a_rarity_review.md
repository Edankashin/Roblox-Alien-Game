# Round 19A rarity review: is every habitat guaranteed a Rare?

## Answer for the owner

**No habitat is guaranteed a Rare or better alien, and none ever was.** Habitats only decide which species may live there (data/HabitatSpawns `homes`, tier-to-ring table `tierRings`). Whether a Rare appears is decided by the approved tier roll (data/Tiers shares, luck, weather and time conditions), and then only if a free spot exists.

- **A limit, not a guarantee:** `perHabitat` (Common 4, Uncommon 3) and `perHabitatDefault = 1` are MAXIMUMS of one tier living at one habitat. "One Rare or better per habitat" means "never two", not "always one".
- **Measured standing mix (last Studio run, 46 wild):** Secret 1, Rare 9, Uncommon 8, Common 28. Rare or better = 10 of 46 = 21.7%. The roll weights give Rare 15 + Epic 6 + Legendary 1.5 = 22.5%. So the snapshot matched the weights; my brief's "far above the roll weights" was wrong for that moment. Epic and Legendary rolls fall back down to Rare when the biome has none available, so Rare takes their share (World 1 Epic species need rain, night or a high ring), and the one Secret is the Alien of the Week path, not the tier roll.
- **The drift is real over time, though.** Reading the code: wild aliens are never culled while habitats are on (the far-cull is switched off), a caught or fled alien is replaced by a fresh roll, and a roll whose habitats are full is skipped (`return nil`, 18 "NoHabitat" skips). Players catch the nearby Commons and Uncommons, which leave and are re-rolled; Rares are far away, so they stay. Left running, the standing mix creeps toward one Rare-or-better in every habitat that allows one. A seeded simulation of that pressure (tests/HabitatQuota.spec.luau, 21 habitats, players catching Commons and Uncommons by preference, 6000 ticks): mean Rare-or-better share 36.8%, up to 21 of 21 habitats holding one. With the fix: 19.5 to 20.3%, at most 12 of 21 habitats.

## What changed (all behind Flags.Round19A; habitat spawning only runs when habitat rows are loaded)

1. **Standing quotas** (data/HabitatSpawns `quota`, pure maths in HabitatMath.Quotas / RareUpQuota / PickTier). A tier may stand at most ceil(share% x worldCap x headroom): Uncommon 16, Rare 9, Epic 4, Legendary 1, Cosmic 0 (1 during a shower), Secret 0 (roll), Common unlimited (the rest). Rare or better together: ceil(22.5% x 56) = 13, and at most `maxRareHabitatShare` 0.6 of the habitats (12 of 21), so a Rare in every habitat is impossible by rule. A roll for a full tier is drawn again among the tiers with room, by their own roll weights (luck included); a species choice that lands in a full tier by fallback closes that tier and rolls again. Nothing is rolled more often, only farther (existing ring table untouched). Quota headroom is 1.0; raising it needs a recorded decision. Luck changes how fast empty slots fill and turn over, not the ceiling.
2. **Rotation** (data `rotation`): a wild alien that has lived its lifetime (Common 1500 s, Uncommon 1200 s, Rare and up 900 s, Cosmic 600 s, each x0.75 to 1.25) and has no player within 70 studs leaves ("despawn", no respawn timer); the next roll takes the slot at the approved odds. At most 1 per tick, only while a player is online. Exempt: reserved aliens (the tutorial's trainee, Wardens), timed spawns, the Alien of the Week, season event aliens. A player within 70 studs protects it, so one being targeted or caught never vanishes (catching needs well under that distance).
3. **Common capacity scales with habitats** (HabitatMath.HabitatLimit): the per-habitat limit is max(data limit, ceil(tier quota / habitats of its kinds)), so few habitats raise the limit and Commons and Uncommons stop being the skipped tier. Rare or better keep one per habitat.
4. **Diagnostics**: Workspace.World.Wild attributes `HabitatQuotaRedraw`, `HabitatQuotaFallback`, `HabitatRotated`, `HabitatNoHabitat_<Tier>` added to the existing set; tools/studio/spawn_audit.luau returns the full report (counts by tier and species vs expected and quota, per-habitat occupants, share of habitats holding Rare or better, skipped-roll counters, distance of each alien to its habitat centre).

Rare-spot spawns (a named spot's own luck) and the weekly / season / shower paths keep their existing behaviour; they still count in the standing totals.

## Tutorial and near-camp guarantees kept
- The tutorial's ordinary Common (Moop) is placed by Tutorial through `Spawner.SpawnAt` with `reservedFor`: it is not a wild roll, takes no quota and never rotates (reserved are exempt). Its 5-second return after a flee is untouched.
- Commons still stand in groups of 2 to 3 (`groups`), never idle rows.

## Effect on progression
Quotas only restrict Rare-or-better and Uncommon above their expected share, and rotation only removes aliens no player is near. Near camp (rings 1 to 2) the catchable pool is Commons and Uncommons: 5 Common habitats in rings 1 and 2 (CloverHollow, CloverDell, DandelionRise, GlowcapGrove, MoonPoolBank) at up to 4 each = 20 Commons, unchanged or higher (the limit can only rise). Refill is still one roll per tick per player, so catches per minute near camp are unchanged by the quotas (limited by the player, not by supply). What changes: far Rares no longer pile up to one per habitat, so the Rare-or-better share a player meets stays at the approved ~22%, not ~37% to 100% of habitats. Rares meet the codex and ship-material pace the roll weights always intended; progression is not sped up. Expected cost: Rare finds are slightly rarer than in the drifted long session, not than the design.

## No approved decision changed
Untouched: data/Tiers (shares, catch odds, zones), data/Species, data/Spawns, data/LuckMath rules, pity, Config.SpawnMaxWild and the Round 17 trial economy, `tierRings`, `homes`, `groups`, `perHabitat`, `worldCap`. Only new data keys `quota` and `rotation` were added to data/HabitatSpawns.

## To check in Studio
Run tools/studio/spawn_audit.luau after about 10 minutes of play: Rare-or-better share near 22% (and never above 13 standing), under 60% of habitats holding one, `HabitatRotated` rising, no alien OUTSIDE its radius, Moop present near camp.
