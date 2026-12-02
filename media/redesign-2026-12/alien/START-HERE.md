# Catch an Alien — concept redesign reference pack

Use this alongside the existing project, not as a replacement for production assets. 35 existing species plus proposed Bob. No meshes, scripts, rarity values or spawn rates have been modified.

## Authority and priority
- `references/Zapfinch-approved-original.webp` is the owner-selected visual benchmark. Follow it over any generated discrepancies.
- `original/specs/` and `original/roster.csv` preserve existing anatomy, jobs, tiers, VFX and technical constraints. Existing IDs are immutable.
- `roster-redesign.csv` maps proposed display names to existing IDs. Names are proposals, not applied changes.
- `concepts/` contains one image per species. Nine existing species and Bob have full design sheets; 26 have preliminary low-resolution crops from a generated contact sheet. Do not treat generated labels, turnaround views, part counts or dimensions as exact engineering drawings. Use the original specs to resolve conflicting information.

## Art direction
Build contiguous small square cells (0.125 stud nominal grid), stepped silhouettes, expressive eyes and varied faces. Use joined geometry and texture detail rather than thousands of separate Roblox Parts. Keep original height rules (2–3.5 studs) and performance targets from the source. Commons: simple shape and one feature, no elaborate aura. Uncommon: two-tone anatomy and a distinctive feature. Rare: Zapfinch benchmark, layered silhouette and signature effect. Epic: more complex anatomy and dynamic effects. Legendary: majestic shape and unique flourish. Cosmic: impossible materials, orbiting structures and striking animation. Secret: truly distinctive or surprising. Preserve each species' original element and biome. Effects are separate from the body geometry; test rarity readability with effects turned off.

## Bob
New collector Secret proposal, not present in the original roster. Keep orange, single green eye, tiny limbs and goofy expression. The full sheet is a draft; remove elaborate jewelry, halo and pedestal from the actual character to emphasize the joke. Rare reveal and collection status can distinguish Bob without altering his mundane appearance. Spawn method, odds and jobs remain undecided.

## Implementation request for Claude
Review source specs and individual concept references. Rebuild one representative per tier first, compare at equal in-game scale with and without VFX, then apply to remaining species. Keep rig parts, pivots, materials, collision, existing IDs and gameplay data compatible. Generate full individual exploded views for preliminary crops before treating them as approved model references. Do not overwrite existing assets until owner reviews.

## Expansion concepts (owner liked the visual direction)
See `expansion/START-HERE.md` and `expansion/roster.csv` for ten additional creatures. Existing 36 concepts remain unchanged.
