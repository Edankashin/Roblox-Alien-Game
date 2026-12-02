---
tags: [game-design, review, redesign]
aliases: [Redesign review, World redesign review]
up: "[[Game-Design]]"
---
# Redesign review, 2026-12-02: the world brief and the alien pack against the code

Ethan sent two packs on 2026-12-02 (kept in `media/redesign-2026-12/`; images resized to 1600 px, every `.png` became `.jpg`): the **world redesign brief** (`design/START_HERE.md`, eight preferred world boards, earlier boards) and the **alien design pack** (36 concept images, the approved Zapfinch benchmark, ten expansion aliens, proposed new names). He asked for a review against the code before anything is built: challenges, priorities, the calls that are his, and pushback where it is due. This note is that review. Nothing here is decided until it is in [[Decisions]].

## What the brief keeps (good, no conflict)

The loop (catch, assign, Scrap, build, launch, outpost), the world ids, species ids, saves, camp jobs and ship progression; worlds 0 to 2 built and 3 to 7 planned; Haunted Nebula as an overlay; one verb and one special weather per world; no-loss and no-upkeep pillars; existing approved alien designs preserved. All of that matches the code and [[Game-Design]].

## Where the brief and the live game disagree (Ethan's calls)

1. **The shop.** The brief: no paid luck, no pay-to-win speed, no paid random items, no paid traversal, cosmetics first and only after the playtest. The live shop (`data/Shop.luau`) sells **ServerLuck2x and 4x** (paid luck), **SpeedBurst x5** (paid speed), the **Explorer Pack with the Hoverboard** (paid traversal), **DirectRare and DirectEpic** (aliens for Robux; product ids 0, not live), and has **paid Spins** (off sale). Removing them is easy (rows in data); it also removes most of today's revenue design (B51). My view: the brief is right for a game whose audience is young and whose store page says Minimal. Pull paid luck and paid spins for good, move the Hoverboard out of the Explorer Pack into the earned starter mount, keep the convenience passes (slots, storage, auto-optimize, Starter Pack without the spins), and add cosmetics after the playtest.
2. **Names.** 26 of 35 aliens get new display names (Gaira to Alora, Skadra to Ezekiel, Raddis to Ra, Syrinx to Puck, Iridia to Iris, Voltus to Ruckus, and more) and five worlds change (Verdant Wilds, Neon Nexus, Pearlreef, The Eclipse, Starhaven). The shrines are named after the Wardens ("Shrine of Gaira", "Shrine of Skadra"), so the landmark names, Field Notes lines and the tutorial strings move too; ids never change, so saves are safe. My pushback: the Pantheon rule ([[Game-Design]] section 4: the top of each roster echoes a myth) is what Gaira (Gaia), Skadra (Skadi), Raddis (Ra), Syrinx and Fenrir carry; "Ezekiel" breaks it and reads as a person's name. Suggest taking the world names and the friendlier Common and Uncommon names, keeping the myth-echo names for Legendary and up, and dropping Ezekiel.
3. **Mounts.** The brief wants a dedicated mount slot apart from workers and companions, three movement classes (ground, water, glide/hover), and an earned starter mount early in Verdant. Today (`data/Mounts.luau`) a mount must be your following companion and only Epic and up with a `ride` trait can be ridden. The brief's version is better (riding never costs a perk or a worker). It needs a save-schema migration (a `mount` field), a new mount UI, and the starter mount's species or object. Ethan's calls: what the starter mount is (an alien or the hoverboard), and the milestone (I suggest the first ship module, about 10 minutes in, so the bored player has a goal they can see).
4. **The hoverboard.** Today it costs 5,000 Scrap or comes in the Explorer Pack; the brief makes a small earned hoverboard the Starhaven starter mount. Pick one.
5. **Verdant's look.** The brief says no ornamental blossom groves on Verdant (blossoms are Starhaven's) and asks for broad leaves, spiral ferns, glow bulbs, vines and root-and-ledge parkour. World 1 has 830 placed props today, many of them `BlossomTree`. That is a re-dress of a live world testers have seen; fine, but it is a week of work and it is a look change Ethan should approve on the pilot first.
6. **Pacing conflicts.** The brief notes the source has conflicting pacing targets (World 1 in 2 to 3 hours in [[Game-Design]] versus [[Balance-Report]]). Not resolved here, on purpose.

## Technical challenges

- **Detail versus phones.** The approved Zapfinch benchmark is roughly ten times today's detail: the current Zapfinch is 85 blocks and 1,230 triangles; the benchmark has hundreds of stepped cells, layered tail fans, trim rings and panels. Nine wild aliens on screen on a low-end phone at that density is the risk. Proposal: greedy-merged voxel meshes (one MeshPart per moving part, no Part per voxel, as the brief says) with **two levels of detail**: the full model for the reveal, the codex, the camp close-up and riding; a lighter field model (about 40% of the triangles) for wild aliens beyond 30 studs. Budget per field alien about 2,500 triangles, per close model about 8,000; to be profiled in Studio on the Mac.
- **26 of the 36 alien concepts are low-resolution crops** from a contact sheet (about 300 px). They are not enough to match hex codes, silhouettes and part sizes. The pack itself says to make full exploded sheets for them first. So the order is: build from the ten full sheets now; draw full sheets for the crops (and the seven expansion crops), Ethan approves each, then build.
- **World redesigns are big.** Each built world took weeks; worlds 3 to 7 are new places with new mechanics (transit loop, heat meter, swimming, gravity flips). The brief's own order (audit, pilot Verdant and Neon kits, starter mount, then one world at a time) is right; I would put Neon Nexus after the mount, since it is the first new place and the most systems-heavy.
- **Merged world meshes need Open Cloud uploads** (the key lives on the Mac). Building the kits works in the cloud (headless Blender 5.0.1 runs here now); uploading and Studio profiling do not.
- **Studio work needs the Mac.** The device emulator pass, the leave-at-the-worst-moment tests in a real client, frame-time profiling and publishing all run only where Studio is. The cloud session cannot reach the Mac's folder (see [[2026-12-02]]).

## Recommended order

1. Before the B59 publish: the leave-at-the-worst-moment audit and the four fake players (code-level, running now), fixes for anything critical, then `publish.py --apply`.
2. The shop calls (item 1 above), since they touch what is live.
3. Alien pilot: one alien per tier rebuilt to the benchmark with the part-by-part build and the three checkers (colour, silhouette, size), shown at equal scale with and without effects. Ethan approves; then the rest in batches.
4. The new aliens' worlds (below), full sheets for the crops.
5. The starter mount and the mount slot.
6. The Verdant re-dress pilot, then Neon Nexus.
7. Cosmetics shop after the playtest.

## The ten new aliens and Bob: where they fit (proposal)

| Alien | Tier | Fits | Why |
|---|---|---|---|
| Kenshi, samurai beetle | Epic | World 1 Forest (or Neon) | World 1 has only two non-event Epics; a beetle belongs in a forest. Playable now. |
| Yuki, nine-tailed fox | Legendary | World 2 Snowfield, a non-Warden Legendary through a Field Notes side chain | White and crimson on snow; World 2 has one Legendary (the Warden). Playable now. |
| Otis, octopus astronaut | Rare | Pearlreef (or Neon Undercity) | water creature in a suit |
| Kevin, floating eyeball | Epic | Neon Nexus Server Farm | a watching eye in a data centre |
| Atlas, stone titan | Legendary | Emberfall Obsidian Caves | basalt and a glowing core |
| Sol, molten phoenix | Cosmic | Emberfall, Ashfall star-born | the brief's prestige ride there |
| Opal, galaxy jellyfish | Legendary | Pearlreef Trench | brief: swim mount candidate |
| Levi, six-eyed leviathan | Cosmic | Pearlreef, King Tide star-born | brief: swim mount candidate |
| Sora, celestial dragon | Cosmic | Dreamdrift, Gravity Flip | brief: Dreamdrift prestige glider |
| Nobody, living void | Secret | The Eclipse | brief: the Eclipse secret encounter |
| Bob, ordinary orange cyclops | Secret (collector) | any world, through a Set (catch one of every Common) | the joke lands best when the reward for the most mundane task is the most mundane alien |

Aliens for unbuilt worlds go into `data/Species.luau` with `world` set and no spawn row, so the codex can show them as "coming soon" silhouettes, as the rest of the roster was before World 2.

## Questions for Ethan

See [[Decide-Now]] 58 to 61 when they are filed after his answers in chat (2026-12-02).
