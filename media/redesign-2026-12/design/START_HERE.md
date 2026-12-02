# Catch an Alien — World redesign and progression brief

Status: creative direction approved in conversation; implementation proposals, not tested or deployed. Read this file first. The original world source and creature reference files are supplied in optional companion ZIPs (World-Source-1/2 and Alien-Reference-1/2); they are not nested in this compact design pack. Concept PNGs were converted to high-quality JPEG at original pixel dimensions. This brief supersedes conflicting concept-board text, not existing source code. World IDs, species IDs, saves, camp jobs, ship progression and existing functionality must be preserved unless explicitly approved. Worlds 0–2 are built; 3–7 are planned. Haunted Nebula is a seasonal overlay, not a separate planet. Names are proposed display names only. All generated art is illustrative, not a measured map or Roblox asset. Boards may depict inconsistent titles, invented objects or mechanics: this brief takes precedence. Do not treat generated BEFORE panels as genuine screenshots; use original screenshots under before/ or source archive.

## Shared direction
Keep the catch → assign → Scrap → build ship → launch → outpost loop. Target roughly 80% familiar interaction and 20% planet-specific experiences as a design heuristic, not measured playtime. One core verb per planet, optional shortcuts and discoveries, a signature weather event, and a distinct silhouette/ecosystem. Keep accessible main routes on foot; optional parkour should be rewarding, not a progression tax. Maintain the approved Zapfinch-style detailed, connected voxel geometry, small stepped cells, color variation, soft lighting and mobile readability. Use modular merged meshes and tiled materials, not one Part per voxel. Distinct architecture and ecology are required; reserve common blossom trees for Starhaven, floating islands mainly for Dreamdrift and The Eclipse (preserve Verdant's existing Star Island), and monumental circular gateways for meaningful locations. Preserve camp station functions while adapting visual architecture. Keep contrast and empty catching spaces; limit effects on mobile. Use the original design performance budgets as baselines and profile in Studio rather than assuming the images are build-ready.

## Mounts and transport
Owner wants mounts unlockable through play and fewer free transport systems. Existing GDD already proposes rideable Cosmics; extend rather than replace that idea. Start with one guaranteed earned starter mount after an early Verdant milestone (timing to playtest). Later planets offer deterministic mount quests, codex milestones, Warden rewards or mastery challenges. Mounts are permanent unlocks; no fuel, decay or upkeep. Use a dedicated mount slot separate from worker assignment and companion roles; do not require sacrificing the alien's work output. Start with three reusable movement classes (ground, water, glide/hover), not a bespoke controller for each species. Keep speed gains modest and validate on mobile; no paid-only traversal, required mount purchases or access to exclusive progression. Free transit is limited to Neon Nexus's scenic loop and local environmental traversal (ice slides, geysers, currents, cloud pads); avoid global instant teleport networks. All mandatory locations have a viable free route. Add mount previews, clear quest progress, first-ride celebration, and a stable/showcase in Starhaven. Bob remains a unique ironic collectible, not a mandatory mount. Candidate mount assignments are proposals only; no rarity or species data changes in this pack.

## Reward and return design
Build satisfaction around genuine achievements, not compulsion. First session: clear tutorial catch, visible worker assignment, ship part assembly, preview of the earned mount. Every catch: clear sound/animation and codex NEW for first discoveries; rare tiers get distinctive but brief reveal and optional reduced motion. Every session: show offline Scrap and completed module progress, offer one achievable field note or mount milestone, and allow a natural stopping point. Weekly: rotating field research, optional weather discoveries, habitat decorations or mount cosmetics; let players catch up without losing streaks. Monthly: seasonal overlays (including Haunted Nebula), permanent collection memories and predictable reruns or alternative earned routes. Announce events with optional notifications and repeatable windows; avoid pressure to stay logged in or interrupt sleep. No punitive streaks, fake scarcity, near-miss manipulation, paid random rewards or escalating spend prompts. Keep the original no-loss, no-upkeep pillars. Existing random wild catches are gameplay, not purchased chances. Track onboarding completion, voluntary return, mount unlock completion, accessibility and player satisfaction; don't optimize for time spent or spending alone.

## Monetization proposals
Prioritize transparent fixed-price cosmetics: mount skins, trails, saddles, habitat decor, ship paint, emotes and optional cosmetic bundles. Preview exact contents before purchase, clearly separate earned and paid items, make purchase prompts dismissible, and retain strong earned alternatives. Avoid pay-to-win speed, paid luck boosts, paid event access, paid randomized items and artificial travel friction. Optional supporter bundle can be cosmetic only. No pricing or compliance claims are finalized: verify current Roblox creator policies, regional rules, parental controls and purchase eligibility before publishing. Do not implement monetization until core loop and mount controls are tested. Keep analytics privacy-conscious and suitable for young players.

## Build order and acceptance
1. Audit existing Layouts, Worlds, WorldGen, Spawns, Camp, Lighting, Weather, Home, Landmarks and props; document dependency/coordinate preservation. 2. Pilot Verdant and Neon Nexus modular kits; retain source screenshots and capture matched camera views in Studio. 3. Prototype one earned ground mount with mobile controls, server-authoritative unlocks, save persistence and safe dismount; test terrain, collision and reset. 4. Add Neon transit with walkable alternatives; then water/glide classes and world-specific optional mechanics. 5. Build remaining worlds individually and test accessibility, navigation, spawn visibility, performance and progression. 6. Add cosmetic storefront only after playtest. Verify no regressions to outposts, Warden gate, job slots, codex and saves; test on low-end phones. Ask owner before altering progression, map topology, prices, rarity or names in source. Original source includes conflicting pacing targets; do not silently resolve them. All reward timings, unlock thresholds and speed values require playtest.

## World briefs

### World 0: Starhaven (source: Home Planet)
- Identity: Personal sanctuary
- Art: Cream stone, warm wood, glass habitat domes, cultivated blossom trees; no wilderness-scale cliffs.
- Preserve: House grid, habitats, trophy hangar, visitor book, mailbox, spin kiosk and ship display.
- Gameplay: Customize habitats and display mount collection; visit friends. No required transport.
- Return rewards: Milestone garden decorations and permanent trophy plaques.
- Mount: A small earned starter hoverboard displayed in the hangar.


### World 1: Verdant (source: Verdant Crash Site)
- Identity: Pretty on the surface, alien underneath
- Art: Emerald terraces, broad striped leaves, spiral ferns, luminous bulbs, hanging vines; Starhollow uses giant fungi and moonlit flora. Avoid ornamental blossom groves.
- Preserve: Meadow, Forest/Starhollow, Cave, crashed ship, Shrine of Gaira, lookout, waterfall nook, crystal grotto, Star Island.
- Gameplay: Branching trails, optional root-and-ledge parkour, plants that open to reveal clues; maintain existing day/night and Rain.
- Return rewards: Field Notes and habitat discoveries; no compulsory precision jumps.
- Mount: Earn a ground mount through an exploration quest; possible Alora prestige skin.


### World 2: Frostbyte (source: Frostbyte)
- Identity: Crystal arctic frontier
- Art: Snow shelves, angular ice cliffs, sparse crystal pines, frozen reeds, warm amber shelters; no blossom trees.
- Preserve: Snowfield, Ice Cave, Geyser Field, Aurora Ridge, Shrine of Skadra, frozen lake and heater camp.
- Gameplay: Preserve blizzard concealment and 60-second heater reveal; ice slides and optional geyser boosts. No new mandatory cold meter.
- Return rewards: Blizzard encounters and hidden frozen nooks.
- Mount: Earn a snow sled or ice-skating mount through a ridge challenge.


### World 3: Neon Nexus (source: Neon Grid)
- Identity: Cyber city and futuristic playground
- Art: Stacked city blocks, server towers, neon conduits, engineered garden pods and holographic plants. No conventional trees.
- Preserve: Rooftops, Server Farm, Undercity, Data Spire concept; retain Tinker and Chase catch.
- Gameplay: A single free scenic hover-train loop with limited stops; walking routes always work. Rooftop parkour, power-routing shortcuts, chase encounters.
- Return rewards: Power Surge temporarily activates marked bonus paths; never required for paid access.
- Mount: Earn a hoverboard through rooftop exploration; personal mounts beat transit in flexibility, not mandatory access.


### World 4: Emberfall (source: Emberfall)
- Identity: Ancient volcanic frontier
- Art: Basalt columns, obsidian, lava channels, sparse ember shrubs and skeletal ash growth; cyan cooling stations. No decorative trees or floating islands.
- Preserve: Lava Fields, Obsidian Caves, Ash Forest, cooling vents and caldera.
- Gameplay: Retain heat meter; optional eruption-assisted platforms; overheating returns to safe vent with no lost progress.
- Return rewards: Ashfall reveals optional clues and species; telegraph hazards.
- Mount: Earn a basalt crawler via vent route challenge; Sol as a proposed rare prestige ride.


### World 5: Pearlreef (source: Tidepool)
- Identity: Bright reef above, mysterious trench below
- Art: Branching coral, sea fans, kelp ribbons, shell architecture, bioluminescent anemones; no land trees. Reef bright, trench dark but legible.
- Preserve: Reef, Kelp Forest, Trench, shell temple, trench beacon, observation dome.
- Gameplay: Swimming/diving, short current tunnels and bubble vents; fishing variant of familiar timing bar for select aliens.
- Return rewards: King Tide reveals optional pools; predictable fishing targets and collection milestones.
- Mount: Earn a swim mount; Opal and Levi are proposed candidates, subject to rig and balance tests.


### World 6: Dreamdrift (source: Dreamdrift)
- Identity: Celestial toybox surrealism
- Art: Cloud puffs, toy blocks, ribbons, giant music-box gears, crescent ornaments and upside-down architecture; no Verdant trees or grass-heavy fantasy islands.
- Preserve: Candy Cliffs, Cloud Sea, Music Box Hollow, celestial observatory.
- Gameplay: Telegraphed gravity flips, cloud bounce pads and optional musical puzzles; simple grounded route for core progression.
- Return rewards: Gravity Flip reveals short-lived alternate routes with repeatable opportunities.
- Mount: Earn a cloud glider; Sora is a proposed prestige mount (white, blue, gold).


### World 7: The Eclipse (source: The Void Hub)
- Identity: Majestic, eerie, fractured ancient realm
- Art: Obsidian/ivory ruins, enormous broken celestial ring, orbiting fragments, void roots and light fractures; no conventional foliage.
- Preserve: Gate biome, all-Warden gate, combined mechanic gauntlet, Nyxling finale.
- Gameplay: Short familiar traversal trials, safe resets, optional secret chambers; no new core game loop.
- Return rewards: Eclipse changes atmosphere and exposes repeatable optional routes; Nobody proposed Secret encounter.
- Mount: Earn an eclipse-themed mount through endgame mastery; no purchase bypass of Warden requirements.

## Seasonal overlay
Haunted Nebula changes sky, music, decor and event alien appearances; preserve it as an overlay. Do not duplicate The Eclipse architecture; use spectral lanterns and ghostly effects on existing regions.


## Compact upload note
The main design pack contains all preferred and earlier concept boards and the original before screenshots. Concept images now use .jpg extensions. Optional companion ZIPs contain the original source files with their paths preserved; extract both parts of each pair into the same directory if needed.
