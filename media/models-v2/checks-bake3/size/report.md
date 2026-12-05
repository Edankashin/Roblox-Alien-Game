# Size / proportion check, bake3 (script: size_check.py, raw: metrics.json, images <Id>_size.jpg)
Caveat: masks include ground shadows/lines (Shimmerlynx, Gloomoth, Radish models), cropped board art (Radish right/back), and stray wisps (Wisplet), so profile numbers are indicative; verdicts rest on eyes + numbers.
AR = box width/height, model vs board (diff %). Cons = front box width / right box width, board vs model.

| Alien | front AR b/m | right AR b/m | back AR b/m | hero AR b/m | Cons b/m | Verdict |
|---|---|---|---|---|---|---|
| Otis | 1.21/1.08 (-11%) | 1.00/1.01 | 1.10/1.18 (+8%) | 1.17/1.02 (-13%) | 1.21/1.07 | near |
| Sparkfox | 0.58/0.57 | 0.87/0.96 (+10%) | 0.66/0.56 (-16%) | 0.87/0.73 (-16%) | 0.67/0.59 | near |
| Wisplet | 0.65/0.75 (+15%) | 0.34/0.38 (+12%) | 0.41/0.73 (mask artifact) | 0.66/0.60 (-9%) | 1.90/1.96 | near |
| Shimmerlynx | 0.94/0.86 (-9%) | 1.11/1.05 (-5%) | 0.97/0.86 (-11%) | 0.99/0.92 (-8%) | 0.85/0.81 | near |
| Gloomoth | 1.40/1.38 | 0.67/0.56 (-16%) | 1.52/1.29 (-16%) | 1.06/1.20 (+13%) | 2.08/2.44 | fail |
| Radish | 0.72/0.78 (+8%) | 0.53/0.44 (-16%) | 0.66/0.78 | 0.62/0.73 (+17%) | 1.36/1.76 | fail |

## Otis (near)
1. Front/hero: whole figure about 11-13% too narrow; the curled tentacles do not splay out as far as the board's.
2. Front: headphones/ear cups and helmet ring sit tighter to the dome; the helmet dome reads slightly smaller relative to tentacles.
3. Side: model dome is a little smaller and less bulged back behind the visor than the board.
4. Back: model +8% wider (tentacle span and backpack).
5. Antenna and tentacle height match well.

## Sparkfox (near)
1. Hero: 16% too narrow; the board's left ear flares out sideways, the model's ears both stand upright and bunch together; tail fluff smaller.
2. Legs look shorter and stubbier relative to body; head looks larger vs torso in front view.
3. Side: model about 10% deeper front to back (body/tail longer); back view 16% narrower (ears closer, hips narrower).
4. Tail size and ear height match in side view.

## Wisplet (near)
1. Front: lantern cage and wisps about 15% wider relative to height; the handle arch looks narrower/shorter than the board's.
2. Side: model 12% deeper; the cage cap and body look fatter front to back.
3. Hero: model 9% narrower, cage squatter; bottom smoke tail shorter and fragmented, loose wisps scattered further out than the board's.
4. Back column board mask failed (ignore the +80%).

## Shimmerlynx (near)
1. Everywhere about 5-11% narrower: crystal mane/fan spreads less (front 9%, back 11%), crystal spikes shorter.
2. Head and cheek crystal ruff look smaller relative to the body; legs thinner in front view.
3. Side: body about 5% shorter front to back, the tail curl matches well.
4. Consistency ratio near (0.81 vs 0.85); no thin/deep problem.

## Gloomoth (fail)
1. Side: model 16% too thin front to back (ratio 2.44 vs 2.08); the board's big upright wing and fluffy chest have far more depth, the model's body and wing are slim and slumped.
2. Back: wings and body 16% narrower and the lower wing lobes with crystal tassels are shorter.
3. Hero: 13% too wide and flat; wing too broad against body, body too small.
4. Front matches well (AR 1.40 vs 1.38); antenna feathers shorter in side view.

## Radish (fail)
1. Side: turnip body much shallower front to back (cons 1.76 vs 1.36, side AR -16%): board body is round, model reads flatter and thinner; sun disc also thinner.
2. Front/hero: turnip squashed, wider than tall (front +8%, hero +17%); sun halo and leaves look smaller relative to body.
3. Dangling orbs sit high and wide beside the sun in the model; the board's hang low on left with arm/chain, lower tassels shorter.
4. Root feet shorter than the board's. Board right/back cells are cropped, so side numbers are partly artifact.
