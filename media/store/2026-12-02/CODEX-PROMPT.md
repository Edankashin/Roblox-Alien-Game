# Prompt for Codex: build the store thumbnails for Catch an Alien

Paste everything below the line into Codex, run from the root of this repository.

---

You are building store thumbnails for my Roblox game, **Catch an Alien**: players crash-land on alien planets, catch cute blocky aliens with a timing bar, and the aliens build them a ship that flies to the next world. Work in this repository. Do not change anything under `src/` or `assets/`; write only under `media/store/<today's date>/` and, if you need new scripts, under `tools/store/`.

## The one rule that matters

Every alien, prop and piece of terrain in a thumbnail must be the **real game asset**, imported from this repository and rendered in Blender. Nothing is drawn, repainted or regenerated. An image model may only add light and effects on top of a finished render, and must leave every creature's shape, face, colours and position exactly as rendered.

## What is in the repository

- `assets/models/<Species>/<Species>.glb` (and `.fbx`, `_atlas.png`): the real alien models, one folder per species (Mossbop, Sparkfox, Zapfinch, Gaiabloom, Radish and about 35 more). `assets/models/props/` holds the world props. `assets/models/README.md` explains the layout.
- `tools/blender/`: the scene scripts used so far (`blocky_scene.py`, `heroes_base.py`, `ladder_sheet.py`, `bar_shots.py`). Read them first and reuse them; run Blender headless with `blender -b --python <script> -- <args>`.
- `tools/store_blocky_compose.py`, `tools/store_title.py`: the 2D pass that adds the sky, the outline, the capture bar and the "Catch an Alien" title in Fredoka One (`assets/fonts`).
- `tools/store/finish.py`: a light-and-effects pass in code (glow, square light rays, bloom, square motes, vignette). Use it as the fallback if no image model is available.
- `media/store/2026-12-02/`: the last set (`thumb_1/2/5/7/8.png`, and `finished/` with effects). Use these as the baseline to beat, not as inputs.
- `src/shared/Theme.luau` and `docs/vault/05-ui-design/UI-Playbook.md`: the game's colours and UI look. `src/shared/data/Species.luau`: each alien's tier and world.

## Look

- Everything is built from small square cells, like tiny blocks. Effects must be blocky too: square sparkles, cube motes, stepped light rays, pixel-edged rings. No smooth lens flares, no soft painterly smoke, no realistic lightning.
- Bright, saturated and friendly, for kids and families. Never dark or scary.
- Rarity colours, exact: Common none, Uncommon `#57F96C`, Rare `#3B82F6`, Epic `#C026D3`, Legendary `#F59E0B`, Cosmic `#EC4899` with orange-gold light, Secret `#8B5CF6`. Rarer means more effect.
- 1920x1080, 16:9. It must still read at 400x225: one clear focal point, strong contrast between the hero and the background, nothing important in the bottom fifth or the outer 5%.
- The title "Catch an Alien" in Fredoka One, yellow with a thick navy outline, top third. No other text, numbers, logos or watermarks.

## Build these scenes (give me every one as its own option)

1. **The catch.** The player character in the foreground, seen over the shoulder, facing a Rare or Legendary alien in a sunny meadow; the game's capture bar at the bottom with the marker inside the green zone; a ring of square cells in the rarity colour under the alien.
2. **The rarity ladder.** Seven aliens on block pedestals rising left to right, one of each rarity from Common to Secret, each with a stronger glow than the one before.
3. **Worst and best.** One plain Common (Mossbop) on a low grass block on the left, the best alien in the game on a tall glowing plinth on the right with a light column. The contrast is the whole picture.
4. **The camp.** Aliens working around a half-built spaceship at the wooden camp, the player in front, a Rare alien bursting out of a square portal.
5. **One of your own.** Propose and build one more composition you think will get more clicks than the four above, and say why in one line.

For each scene: import the real models, pose and frame them (camera at the aliens' eye level or slightly below so they look big and friendly, the hero at about one third of the frame's width), light it with a warm key light and a rim light in the hero's rarity colour, and render with a transparent background plus a mask of the hero. Then run the 2D pass for sky, outline, bar and title.

## Effects pass

After each render is final, send it to an image generation model with this instruction, one image at a time: "Add light and effects only. Keep every creature, the player, the props, the terrain, the camera and all text exactly as they are: same shapes, positions, colours, faces and eyes. Add a soft rim light and glow in the hero's rarity colour (`<hex>`), stepped square light rays behind the hero, a few square sparkles and cube motes around it, gentle bloom on what already glows, light haze in the distance. Everything you add is made of small square cells. No new objects, no new text." If no image model is available, run `python3 -I tools/store/finish.py IN.png OUT.png --hero X,Y --colour RRGGBB` instead and say so.

Then check the result against the render: if any alien's shape, face or colour changed, or anything was added other than light and particles, reject it and redo that image with a stricter instruction or the code pass.

## Check your own work

- Open every output and look at it at full size and shrunk to 400x225. Fix anything that does not read at the small size.
- Confirm in writing, per image, which asset files were used.
- No clipped title, no creature cut by the frame edge, no element overlapping the capture bar.

## Deliver

- `media/store/<date>/thumb_<n>_<name>.png` (the clean render with the 2D pass) and `media/store/<date>/finished/thumb_<n>_<name>.jpg` (with effects), under 1 MB each.
- `media/store/<date>/choices.jpg`: one sheet with all options numbered, so I can pick.
- A short note `media/store/<date>/README.md`: for each option, the scene, the assets used, the effects route (image model or code), and your recommendation for the first slot with one sentence of reasoning.
- Do not upload anything to Roblox, do not commit audio, and do not touch `assets/`.
