# Colour check, bake3 (Otis, Sparkfox, Wisplet, Shimmerlynx, Gloomoth, Radish)

Method: colour_check.py (numpy+PIL). Figures masked (border-connected near-white removed), cropped to bbox, resized to 256 px, k-means 10 in Lab. Heat map = 12x12 mean dE76 over overlapping figure area. Note: heat maps read red almost everywhere (mean dE 23-62) because the model and board silhouettes differ in size/pose, so cell-wise compare is dominated by shape misregistration; the palette tables and eyeballing carry the verdicts. Images: <Id>_colour.jpg (rows: target, model, heat). Palette tables: tables.md (full numbers; the "model share on target colour" column assigns model pixels to the nearest target colour and is the fair share comparison).

## Verdicts and faults

### Otis: near
1. All views: the helmet glass is sharper blue-white and the purple head shows through as blotchy; the board glass is a soft pale blue. Model has an extra light-blue #80c7e4 (6%) vs board #9ab2df, and a lilac #a088cb (6%).
2. Front: face is smaller and darker; eyes are amber on the board, but in the model they are half hidden by the visor rim/glass and read dark with thin amber. Cheek blush faint.
3. Front/hero: the helmet gold ring and ear-pods are thinner and speckled with white/cyan stray voxels; the board's are solid chunky gold. Back/right gold backpack has loose white/cyan speckle.
4. Tentacles: board has bright magenta (#c665df) tips next to deep purple; model merges these into one mid purple #943db8 (23.9% vs 16.4%), so lighter violet is missing and the pink-tip ring pattern is blurrier.
5. Hero: gold/white noise around the visor and back module (texture speckle).
Palette otherwise matches (pink, gold, brown, dark purple within dE 2-6). Mostly a shape and texture-noise problem rather than a hue problem.

### Sparkfox: near
1. Hero 3/4: model tail flame rim and ear edges show scattered white/cyan speckle; tail is washed mixed orange-white rather than clean yellow core with cyan wisps. (Worst view, dE 56.)
2. Back: texture holes/white specks across the back and tail base; board is a clean orange.
3. Teal parts: armour chest and ear inner cyan are duller (#4d737a vs #448ea1 mid-teal share fine) and cream fur/chest tan (#c5a07c vs board pale #d5b5a3 cream) slightly browner/darker.
4. Front: face muzzle white is greyer; head is wider (shape).
Orange, yellow, cyan, brown all within dE 1-5, no missing or extra colours.

### Wisplet: near
1. Hero 3/4: lantern body is shattered; rim/handle gold broken, blue body speckled with white; face readable but washed out.
2. Back view: board back has a plain pale body and no ember wisp over the dome top; model shows the front-like cream swirl and gold ring ok but blue bands differ (board back shows teal roof, model similar). Colour is largely right; difference is mostly shape (board is wider flatter lantern in side views).
3. Body blue: board has three distinct blues (#b3eef9 pale, #93c9f7, #6da5f4); model collapses the light ones into #85baec (17% vs 10%) and #e1f1f2, so highlight cyan-white gradient is flatter; extra olive #9ba16f/#ddcd65 (5-6%) at gold edges, a dirty yellow-green not on the board.
4. Wisps: model smoke fragments are detached blue dots, board is continuous curls (shape).
5. Roof teal slightly lighter (#3eadad vs #30999b).

### Shimmerlynx: near
1. Right/left tail: board tail is bright violet #7750ea with a magenta (#e461fa) bright tip share 7%; the model uses a single #a955f1 for both (10%), so the tail is a bit more uniform magenta-violet and lacks the deep indigo #422e71 (11.9% vs 5.9%) in ears, inner face and crest shadows (dark ears are paler in the model).
2. Front/hero: crystal mane is paler/greener cyan with few magenta tips; board crystals grade cyan to hot pink at the tips, model tips are pinker but fewer. Pale chest fur good.
3. Body purple: model #c17ee7 vs board #a06cd5, lighter and pinker (dE 9).
4. Hero: a thin ground-plane line and grey artefact under the model (not a colour fault of the alien). Front: model is much smaller and narrower (shape).

### Gloomoth: near
1. Palette is the closest of all (all main colours dE under 3; none missing or extra), so the faults are in detail. Right/left: model wings are folded back and fragmented with white streak artefacts; the board shows the wing broadly with yellow/orange border and green-yellow edge colours. Model's gold/yellow edge trim is thinner and the board's multicolour (yellow, green, orange) trim on side view is mostly lost.
2. Tassel crystals: board has pink/cyan drops, the model has fewer, paler ones; blue (#6d9bf1 target vs #8192d1) greyer.
3. Hero/front: face blue eyes are visible and match; dark purple (#5730a0) is a bit lighter (#623ca5).
4. Side views: a thin grey ring (ground) under the model.
Mostly a shape/wing-pose fault, not colour.

### Radish: near
1. Front/hero: the board's front halo disc is deep purple with a pale star, with the sun rays behind it; the model keeps this, but the hero view is broken, with the body right side torn into shards and missing pixel patches.
2. Side views: the model body is a washed lighter pink/white lower half with tan smears; extra #d58a8c salmon 11% and the deep magenta #b14e7e (11.5%) becomes dark wine #87345c (7%); bright pink #d036a4 share drops 14.9% to 8.2%, so the body is less saturated and the crimson shading is darker.
3. Yellows: board has two golds (#f9c21a and lemon #f0e93c 11.6%); model has only one #f3cb29 (23.6%), so the lemon highlight tone is lost and halo reads one flat gold.
4. Leaves: model leaves are brighter lime (#89c643) vs board mid green (#63af43). 
5. Front: board's purple dangling blossom at lower left is a thing the model lacks (shape/prop), and the model has small purple blossoms either side on the figure that are fine.
